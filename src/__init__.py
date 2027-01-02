# Blender render engine: exports the scene as world-space triangles and path traces it with the bundled OptiX binary.
import addon_utils, bpy, bmesh, concurrent.futures, functools, gpu, math, mmap, numpy, os, struct, subprocess, tempfile
import hashlib, operator, time, types, weakref, _cycles
import ctypes, gc, importlib.util, sys, threading
import contextlib, io
from gpu_extras.presets import draw_texture_2d
from mathutils import Color, Matrix, Vector
from mathutils.bvhtree import BVHTree
from bl_ui.properties_data_camera import classes as CAMERA_PANELS
from bpy_extras import anim_utils

SUN_FAR = 1e9  # A sun's sphere's distance, of its angle: short of FK's POW32, its rays' reach, where lamps dim
BOX_MARGIN = 0.01  # Of the world's box past what it holds: of their extent's diagonal, floored at 1
# A world's fog goes on past the scene as without an end, as Cycles': along a ray by so many mean free paths, exp(-32),
# or until no more depth than that is left ahead, short of SUN_FAR: a fog of less than FOG_DEPTHS / FOG_FAR ends there
FOG_DEPTHS, FOG_LEAST, FOG_FAR = 32, 1e-4, 1e8
SUN_MIN_ANGLE = 1e-4  # Blender's parallel sun of angle 0 as the smallest disk, which delivers the same irradiance
SPREAD_ZERO = math.radians(5)  # An area light's spread of 0, a parallel beam no light sample meets, as 5 degrees
# Directions evenly over the sphere, a Fibonacci lattice's 64, over which a light reading its incoming direction emits
SPHERE = [numpy.array((math.sqrt(1 - z * z) * math.cos(k * math.pi * (3 - math.sqrt(5))), math.sqrt(1 - z * z)
    * math.sin(k * math.pi * (3 - math.sqrt(5))), z)) for k in range(64) for z in [1 - (2 * k + 1) / 64]]
VIEWPORT_SAMPLES = 4  # Per redraw, one where a sample takes longer than SLOW_SAMPLE seconds
SLOW_SAMPLE = 0.25
RENDER_SAMPLES = 64  # At most, per update of a final render
MOMENTS, MOMENT_SAMPLES = 64, 16  # Of a shutter a final render blurs over, more where each has so many samples
SLOTS = 32  # Values a program keeps for reuse, as the shader's
SHALLOW = 40, 16  # The values on the stack and those kept that a scene's module has room for, but for one marked DEEP
MAX_BOUNCES = 30  # Of a path with ReSTIR or of Bidirectional at most: FlexKernels' LAST_VERTEX, past which none goes
KIND_BOUNCES = 31  # The most of one kind the walk counts, from which on it limits none
# Operations of two operands whose step takes a constant one as its own value, flagged IMMEDIATE, and LEFT if the first
IMMEDIATES = ('ADD', 'SUBTRACT', 'MULTIPLY', 'DOT_PRODUCT', 'MAXIMUM', 'LOGARITHM', 'DIVIDE', 'POWER', 'MINIMUM',
    'LESS_THAN', 'MODULO', 'ARCTAN2', 'CROSS_PRODUCT')
CODE, CLEAR_CLOSURE, IMMEDIATE, LEFT = 255, 1 << 8, 1 << 31, 1 << 30
# Of those, one whose operand is kept in a slot reads it there, flagged FROM, and FIRST if the first, its slot in bits 8
# on; any step keeping its result in a slot, flagged KEEP, its slot in bits 13 on
FROM, FIRST, KEEP = 1 << 29, 1 << 28, 1 << 27
LAST = 1 << 26  # Of the step ending the mapped normal of a caster of manifold sampling, where its derivatives stop
DYNAMIC = 1 << 25  # Payload changes by frame: native code reads it from scene.ops instead of baking a literal
LEVELS = numpy.arange(256, dtype='u1')
BINARY = os.path.join(os.path.dirname(__file__), 'renderer')
MODIFIED = os.path.getmtime(__file__)
# numpy.resize(x, 3), at a fraction of its cost: a scalar or vector repeated or cut to three values of its type
TRIPLES_AT = {1: numpy.zeros(3, int), 2: numpy.array((0, 1, 0)), 3: numpy.arange(3)}
def triple(x):
    a = x.ravel() if type(x) is numpy.ndarray else numpy.asarray(x).ravel()
    return a[TRIPLES_AT[a.size]] if a.size in TRIPLES_AT else a[:3].copy() if a.size else numpy.zeros(3, a.dtype)

def logarithm(a, b):  # Of a to the base b, zero where undefined as Blender's
    with numpy.errstate(all='ignore'):
        return numpy.where((a > 0) & (b > 0) & (b != 1), numpy.log(a) / numpy.log(b), 0)

def divide(a, b):  # Zero where undefined, of 3-vectors or rows of them
    return numpy.divide(a, b, out=numpy.zeros(numpy.broadcast_shapes(numpy.shape(a), numpy.shape(b), (3,))),
        where=b != 0)

def dot(a, b):  # Of 3-vectors as numpy's, of rows of them each, kept as a column
    return numpy.dot(a, b) if numpy.ndim(a) < 2 and numpy.ndim(b) < 2 else (a * b).sum(-1, keepdims=True)

def power(a, b):  # Of a to the power of b, zero where undefined as Blender's on the GPU
    with numpy.errstate(all='ignore'):
        return numpy.where(b == 0, 1, numpy.where((a == 0) | (a < 0) & (b != numpy.trunc(b)), 0, numpy.power(a, b)))

def to_hsv(c):  # RGB to HSV, as Cycles', of a color or rows of them
    c = numpy.asarray(c); c = triple(c) if c.ndim < 2 else c
    high, delta = c.max(-1), numpy.ptp(c, -1)
    with numpy.errstate(all='ignore'):
        d = (high[..., None] - c) / delta[..., None]
        h = numpy.select((c[..., 0] == high, c[..., 1] == high), (d[..., 2] - d[..., 1], 2 + d[..., 0] - d[..., 2]),
            4 + d[..., 1] - d[..., 0]) / 6
        gray = (high == 0) | (delta == 0)
        return numpy.stack((numpy.where(gray, 0, h + (h < 0)), numpy.where(gray, 0, delta / high), high), -1)

def from_hsv(c):  # HSV to RGB, as Cycles', of a color or rows of them
    c = numpy.asarray(c); h, s, v = (triple(c) if c.ndim < 2 else c).T
    i, f = numpy.divmod(numpy.where(h == 1, 0, 6 * h), 1)
    p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
    rows = numpy.stack(((v, t, p), (q, v, p), (p, v, t), (p, q, v), (t, p, v), (v, p, q)))
    return numpy.where(s == 0, v, numpy.take_along_axis(rows, numpy.where((i >= 0) & (i < 5), i, 5).astype(int)[None,
        None], 0)[0]).T

def to_hsl(c):  # RGB to HSL, as Cycles'
    c = triple(c)
    high, low = max(c), min(c)
    l, delta = min(1, (high + low) / 2), high - low
    if not delta: return numpy.array((0, 0, l))
    h = (c[1] - c[2]) / delta + 6 * (c[1] < c[2]) if c[0] == high else (c[2] - c[0]) / delta + 2 if c[1] == high \
        else (c[0] - c[1]) / delta + 4
    return numpy.array((h / 6, delta / (2 - high - low) if l > 0.5 else delta / (high + low), l))

def from_hsl(c):  # HSL to RGB, as Cycles'
    h, s, l = triple(c)
    n = numpy.clip((abs(h * 6 - 3) - 1, 2 - abs(h * 6 - 2), 2 - abs(h * 6 - 4)), 0, 1)
    return (n - 0.5) * (1 - abs(2 * l - 1)) * s + l

# Image coordinates (u, v) of a direction; with rows, v sky()'s row instead, row k of 257 at elevation
# fraction e = 2 v - 1: e = (k / 128 - 1)^3 => k = 128 (1 + e^(1/3)), at (k + 0.5) / 257
def equirectangular(d, rows=0):
    d = triple(d)
    v = 0.5 + math.atan2(d[2], math.hypot(*d[:2])) / math.pi
    v = (0.5 + 128 * (1 + numpy.cbrt(2 * v - 1))) / 257 if triple(rows)[0] else v
    return numpy.array((0.5 - math.atan2(d[1], d[0]) / (2 * math.pi), v, 0))

def mirror_ball(d):  # Image coordinates of a direction on a mirror ball, as Cycles'
    d = triple(d)
    d = d / (numpy.linalg.norm(d) or 1) - (0, 1, 0)
    d = d / (2 * math.sqrt(max(-0.5 * d[1], 0)) or 1)
    return numpy.array((0.5 * (d[0] + 1), 0.5 * (d[2] + 1), 0))

# Steps of a program in the shader's order, operations named as Blender's with their functions; a surface's end sums its
# emission, and a mark of its specular tint passes it on. MEDIUM, CURVES, WORLD, SKY, PANORAMA and WORLD_PATH steps past
# every program's end, of a scene whose media vary from point to point, so the renderer tracks those it fills alone, of
# one with strands, of one whose world has a volume, of one whose world it samples by its luminance, of a panoramic
# camera and of one whose world reads Light Path, which its sky samples then ask per lobe
OPS = {'END': lambda *surface: numpy.sum(triple(surface[4])), **dict.fromkeys(('PUSH', 'UV', 'NORMAL', 'IMAGE',
    'ALPHA', 'NORMAL_MAP')), 'ADD': numpy.add, 'SUBTRACT': numpy.subtract, 'MULTIPLY': numpy.multiply,
    'DOT_PRODUCT': dot, 'MAXIMUM': numpy.maximum, 'LOGARITHM': logarithm,
    'MULTIPLY_ADD': lambda a, b, c: a * b + c, **dict.fromkeys(('IMAGE_LINEAR', 'ALPHA_LINEAR')),
    'DIVIDE': divide, 'SNAP': lambda a, b: numpy.floor(divide(a, b)) * b, **dict.fromkeys(('GENERATED', 'NOISE',
    'IMAGE_CUBIC', 'ALPHA_CUBIC')), 'POWER': power, 'EXPONENT': numpy.exp,
    'MINIMUM': numpy.minimum, 'LESS_THAN': lambda a, b: (a < b) * 1.0, 'FLOOR': numpy.floor,
    'MODULO': lambda a, b: numpy.fmod(a, b, out=numpy.zeros(numpy.broadcast_shapes(numpy.shape(a), numpy.shape(b),
        (3,))), where=b != 0), 'SINE': numpy.sin, 'COSINE': numpy.cos,
    'TANGENT': numpy.tan, 'ARCSINE': lambda a: numpy.arcsin(numpy.clip(a, -1, 1)),
    'ARCCOSINE': lambda a: numpy.arccos(numpy.clip(a, -1, 1)), 'ARCTANGENT': numpy.arctan, 'ARCTAN2': numpy.arctan2,
    'SINH': numpy.sinh, 'COSH': numpy.cosh, 'TANH': numpy.tanh, 'CROSS_PRODUCT': numpy.cross, 'RGB_TO_HSV': to_hsv,
    'HSV_TO_RGB': from_hsv, 'RGB_TO_HSL': to_hsl, 'HSL_TO_RGB': from_hsl,
    'ROTATE': lambda v, k, a: v * numpy.cos(a) + numpy.cross(k, v) * numpy.sin(a)
        + k * dot(k, v) * (1 - numpy.cos(a)), 'EQUIRECTANGULAR': equirectangular, 'MIRROR_BALL': mirror_ball,
    **dict.fromkeys(('POSITION', 'INCOMING', 'BACKFACING', 'DIELECTRIC', 'LIGHT_PATH', 'WHITE_NOISE', 'VORONOI',
    'MAGIC', 'BRICK', 'OBJECT', 'VERTEX_COLOR', 'VERTEX_ALPHA', 'OBJECT_INFO', 'CAMERA_POINT', 'WINDOW',
    'TRANSFORM', 'BOX', 'SHIFT', 'SHIFTED', 'BUMP')), 'MIXED_METAL': lambda metallic: metallic,
    **dict.fromkeys(('LOAD', 'ANIMATED', 'BAKED')),
    'SPECULAR': lambda tint: tint, 'TRANSLUCENT': lambda color: color, 'SHEEN': lambda color: color, 'INSTANCER': None,
    'ANISOTROPIC': lambda anisotropy: anisotropy, 'MEDIUM': None, 'CURVES': None, 'HAIR_INFO': None,
    'HAIR': lambda level: level, 'PHASE': lambda g: g, 'WORLD': None, 'GRID': None, 'VELVET': lambda v: v,
    'SKY': None, 'TOON': lambda toon: toon, 'SELECT': lambda c, a, b: numpy.where(c != 0, a, b), 'PANORAMA': None,
    'DISPERSION': lambda k: k, 'WORLD_PATH': None, 'TRIANGLE': None, 'NOISE_EXTRA': None,
    'COAT': lambda coat: coat, 'LOOP': None, 'CARRIED': None, 'NEXT': None, 'GUIDED': None, 'DLSS_GUIDED': None, 'FOOTPRINT': None,
    'LAMP': None, 'CLOSURES': None, 'IES': None, 'CAMERA_MEDIUM': None, 'MANIFOLD': None, 'DENSE': lambda density: density,
    'ROUGH_GLASS': lambda share: share, 'METAL': lambda metallic: metallic, 'RAY_LENGTH': lambda length: length,
    'FILM': None, 'PASSED': None,
    'ROUGH_DIFFUSE': lambda roughness: roughness, 'VEILED': None, 'SUBSURFACE': lambda g: g, 'OCCLUSION': None,
    'THIN': lambda k: k, 'FOG_SKY': None, 'UNSEEN': None, 'RELIEF': None,
    'SHADOWLESS': None, 'DEEP': None, 'MAPPED_CASTER': None, 'SUNWARD': None, 'LAMP_POINT': None, 'LAYERED': None,
    'NOISE3': None}
NAMES = [*OPS]  # Of each step by its code, and back
CODES = {name: code for code, name in enumerate(OPS)}
MARKS = ('SPECULAR', 'TRANSLUCENT', 'SHEEN', 'ANISOTROPIC', 'HAIR', 'PHASE', 'VELVET', 'TOON', 'DISPERSION', 'COAT',
    'DENSE', 'ROUGH_GLASS', 'METAL', 'RAY_LENGTH', 'SUBSURFACE', 'ROUGH_DIFFUSE', 'THIN', 'MIXED_METAL')
# Light Path's length, bounces and transparent passes, marked, as straight passes only then are told from bounces; and
# those bounces by an output no node has, as a lamp's or the world's limit asks them: bidirectional tracing, which holds
# light to its limit itself, tells that read from a node's
RAY_LENGTH, RAY_DEPTH, RAY_PASSES, LIGHT_DEPTH = (('RAY_LENGTH', ('LIGHT_PATH', output)) for output in (8, 9, 12, 10))
# Surface: expressions of its normal, albedo, metallic, roughness, emissive, transparency, ior, specular tint, specular
# level, coverage, absorption, density, scattering color, translucent color, sheen color and roughness, and anisotropy,
# its rotation and tangent, the last six of which a program carries only marked
GRAY = [('NORMAL',), 0.8, 0, 0.5, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0.5, 0, 0, 0]
BLACK = [('NORMAL',), 0, 0, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0.5, 0, 0, 0]
# Of those, the ones shading isn't linear in: normal (bumps, displacement, normal maps), roughness, ior, specular level
# (an ior), absorption, density, scattering color, sheen roughness, anisotropy, its rotation and tangent, whose filtered
# values don't shade as their texels do: read at level 0, as are those of attributes not affine in their reads (curves,
# ramps, powers of a texel), and emission and coverage, which light sampling and shadow rays read with no cone, one
# value for both
UNFILTERED = (0, 3, 4, 6, 8, 9, 10, 11, 12, 15, 16, 17, 18)
# Of those and the volume's emission after them, the ones a varying medium reads at points inside, which have no UV:
# absorption, density, scattering color and emission, shaded live and never baked over UV space
LIVE = (10, 11, 12, 19)
LAYERS = None, 0, 0, 0, 0
# Albedo, metallic, roughness, emissive, its strength, transparency and ior per shader node, each the name of an input
# or a constant; an ior of 1 reflects nothing specularly, as Cycles' diffuse shaders. Volume shaders on surfaces
# reflect nothing, and rays pass through a portal without a position or direction; any other shader is diffuse. The
# Translucent BSDF's color, which its diffuse lobe transmits, is the surface's translucent color, and the Sheen BSDF's
# color the surface's sheen color, over a black base.
# Inputs of theirs counting within 0 and 1 alone, as Cycles', but the sheen's weight, which has no most
SHARES = {'Alpha', 'Metallic', 'Roughness', 'Transmission Weight', 'Subsurface Weight', 'Sheen Weight',
    'Sheen Roughness', 'Coat Weight', 'Coat Roughness', 'Diffuse Roughness'}
SHADERS = {'BSDF_PRINCIPLED': ('Base Color', 'Metallic', 'Roughness', 'Emission Color', 'Emission Strength',
        'Transmission Weight', 'IOR'), 'BSDF_METALLIC': ('Base Color', 1, 'Roughness', 0, 0, 0, 1.5),
    'EEVEE_SPECULAR': ('Base Color', 0, 'Roughness', 'Emissive Color', 1, 'Transparency', 1.5),
    **dict.fromkeys(('PRINCIPLED_VOLUME', 'VOLUME_ABSORPTION', 'VOLUME_SCATTER', 'VOLUME_COEFFICIENTS',
        'BSDF_TRANSLUCENT', 'BSDF_SHEEN'), (0, 0, 1, 0, 0, 0, 1)),
    **dict.fromkeys(('BSDF_RAY_PORTAL', 'BSDF_TRANSPARENT'), ('Color', 0, 0, 0, 0, 1, 1)),
    'BSDF_GLOSSY': ('Color', 1, 'Roughness', 0, 0, 0, 1.5), 'BSDF_GLASS': ('Color', 0, 'Roughness', 0, 0, 1, 'IOR'),
    'BSDF_REFRACTION': ('Color', 0, 'Roughness', 0, 0, 1, 'IOR'),
    'EMISSION': (0, 0, 1, 'Color', 'Strength', 0, 1), 'BACKGROUND': (0, 0, 1, 'Color', 'Strength', 0, 1),
    'SUBSURFACE_SCATTERING': ('Color', 0, 'Roughness', 0, 0, 0, 'IOR')}
# Absorption color, density and scattering color per volume shader node; any other absorbs and scatters nothing
VOLUMES = {'VOLUME_ABSORPTION': ('Color', 'Density', 0), 'VOLUME_SCATTER': (1, 'Density', 'Color'),
    'PRINCIPLED_VOLUME': ('Absorption Color', 'Density', 'Color'),
    'VOLUME_COEFFICIENTS': (0, 1, 'Scatter Coefficients')}
# Luminance of a color and mean of a vector, as Blender converts them to values
WEIGHTS = {'RGBA': numpy.array((0.2126, 0.7152, 0.0722)), 'VECTOR': numpy.full(3, 1 / 3)}
# Blender's panels the engine shows, those whose settings it reads; lights and an object's visibility, which it reads in
# part, it draws in panels of its own. A feature that reads a setting shows its panel.
PANELS = (
    # A material's node tree: its surface, its volume, its displacement under Bump or Both, and its pass index
    'EEVEE_MATERIAL_PT_context_material', 'EEVEE_MATERIAL_PT_surface', 'EEVEE_MATERIAL_PT_volume',
    'EEVEE_MATERIAL_PT_displacement', 'EEVEE_MATERIAL_PT_settings', 'MATERIAL_PT_custom_props', 'MATERIAL_PT_animation',
    'EEVEE_WORLD_PT_surface', 'WORLD_PT_context_world', 'WORLD_PT_animation', 'WORLD_PT_custom_props',  # Its surface
    # A mesh as evaluated: its modifiers' and shape keys' result, UV maps, color attributes and texture space
    'DATA_PT_context_mesh', 'DATA_PT_shape_keys', 'DATA_PT_uv_texture', 'DATA_PT_vertex_colors',
    'DATA_PT_mesh_attributes', 'DATA_PT_texture_space', 'DATA_PT_mesh_animation', 'DATA_PT_custom_props_mesh',
    'DATA_PT_vertex_groups', 'DATA_PT_remesh', 'DATA_PT_customdata',
    'DATA_PT_context_light', 'DATA_PT_light_animation', 'DATA_PT_custom_props_light',
    # The output: its format, file and frames, the compositor's work on it, its color management, and simplify
    'RENDER_PT_format', 'RENDER_PT_output', 'RENDER_PT_frame_range', 'RENDER_PT_post_processing',
    'RENDER_PT_color_management', 'RENDER_PT_color_management_advanced', 'RENDER_PT_color_management_curves',
    'RENDER_PT_color_management_white_balance', 'RENDER_PT_color_management_working_space',
    'RENDER_PT_output_color_management', 'RENDER_PT_simplify', 'RENDER_PT_simplify_render',
    'RENDER_PT_simplify_viewport',
    *(panel.__name__ for panel in CAMERA_PANELS if panel.__name__ != 'DATA_PT_camera_stereoscopy'))  # One view
# Cycles' Light Paths panels, whose settings light_paths() reads: shown by their own sets of engines, as their base's
# set is all of Cycles' panels'
LIGHT_PATH_PANELS = ('CYCLES_RENDER_PT_light_paths', 'CYCLES_RENDER_PT_light_paths_max_bounces')
SCENE, REQUEST, UPDATE, STEPS = range(4)  # Kinds of what the renderer is piped
STRANDS = 2  # An instance's flag in place of whether in world space: of strands, in its object's space

def span(node):  # Of the points of a curves node's curves
    curves = node.mapping.curves
    return min(curve.points[0].location[0] for curve in curves), max(curve.points[-1].location[0] for curve in curves)

# A curves node's mapping as Blender's tables read its points: rebuilt from them, which sorts them by x, while they're
# in order; once keyed points cross, Blender's tables keep their order, so its table stays as built
def rebuilt(mapping):
    ordered = all(a.location[0] <= b.location[0] for curve in mapping.curves for a, b in zip(curve.points,
        curve.points[1:]))
    mapping.update() if ordered else mapping.initialize()
    return mapping

# Hosek and Wilkie's sky model: its XYZ dataset (hosek_wilkie.LICENSE), the one Cycles reads, by channel, ground albedo,
# turbidity, coefficient and Bezier point over the cube root of the sun's elevation
HOSEK_WILKIE = numpy.load(os.path.join(os.path.dirname(__file__), 'hosek_wilkie.npy'))

# A Hosek-Wilkie sky node's radiance in scene linear as Blender's node, at the directions of an equirectangular image's
# columns and of rows from the nadir up, uniform in the cube root of the elevation, where the radiance turns fastest;
# below the horizon its zenith angle held at the horizon's and its angle to the sun the direction's
def sky(node, width=512, height=257):
    sun = numpy.array(node.sun_direction) / numpy.linalg.norm(node.sun_direction)
    x = (max(math.asin(sun[2]), 0) / (math.pi / 2)) ** (1 / 3)
    t, a = min(max(node.turbidity, 1), 10), node.ground_albedo
    low = min(int(t), 9)  # Between the turbidities low and low + 1, numbered from 1
    config = sum(wa * wt * HOSEK_WILKIE[:, i, j] for i, wa in enumerate((1 - a, a))
        for j, wt in ((low - 1, low + 1 - t), (low, t - low))) \
        @ (numpy.array((1, 5, 10, 10, 5, 1)) * (1 - x) ** numpy.arange(5, -1, -1) * x ** numpy.arange(6))
    phi, up = numpy.meshgrid((0.5 - (numpy.arange(width) + 0.5) / width) * 2 * math.pi,
        (numpy.arange(height) / (height - 1) * 2 - 1) ** 3 * math.pi / 2)
    cos_theta = numpy.maximum(numpy.sin(up), math.sin(0.001))  # Of the zenith angle, at most 90 degrees less 0.001
    gamma = numpy.arccos(numpy.clip(numpy.cos(up) * (numpy.cos(phi) * sun[0] + numpy.sin(phi) * sun[1])
        + numpy.sin(up) * sun[2], -1, 1))
    c = config[:, :, None, None]
    radiance = (1 + c[:, 0] * numpy.exp(c[:, 1] / (cos_theta + 0.01))) * (c[:, 2] + c[:, 3] * numpy.exp(c[:, 4] * gamma)
        + c[:, 5] * numpy.cos(gamma) ** 2 + c[:, 6] * (1 + numpy.cos(gamma) ** 2) / (1 + c[:, 8] ** 2 - 2 * c[:, 8]
        * numpy.cos(gamma)) ** 1.5 + c[:, 7] * numpy.sqrt(cos_theta)) * c[:, 9] * (2 * math.pi / 683)
    return numpy.concatenate((numpy.maximum(scene_linear(radiance.transpose(1, 2, 0)), 0), numpy.ones((height, width,
        1))), -1)

# Blender 5.3's Multiple Scattering sky (intern/sky/source/sky_multiple_scattering.cpp, MIT, by Fernando Garcia Linan
# and the Blender Authors): its table of XYZ radiance off the sun's azimuth, at elevations l |l| pi / 2 of l = 2 v - 1,
# read as its node's shader reads it into an equirectangular image in scene linear, once per settings, and its sun's
# disc as a sun lamp. Atmosphere in km, 4 wavelengths
EARTH, ATMOSPHERE = 6371, 6471
SUN_IRRADIANCE, SPECTRAL_XYZ = numpy.array((1.679, 1.828, 1.986, 1.307)), numpy.array(((53.386917738564668023,
    22.981337506691024754, 0), (43.904844466369358263, 71.347795700053393866, 0.102506867965741307),
    (1.6137278251608962005, 18.422960591455485011, 31.742921188390805758),
    (20.762668673810577145, 2.3614213523314368527, 110.48009643252140334)))

def sphere(o, d, radius):  # Distance along d from o to the sphere about the earth's center, else -1
    b, c = (o * d).sum(-1), (o * o).sum(-1) - radius ** 2
    root = numpy.sqrt(numpy.maximum(b * b - c, 0))
    return numpy.where(c > 0, numpy.where((b > 0) | (b * b < c), -1, -b - root), -b + root)

def atmosphere(h, air, aerosol, ozone):  # Molecular and aerosol scattering and extinction at altitudes h
    aerosols = 1.3681e20 * (numpy.exp(-h / 0.73) + 2e6 / 1.3681e20)[..., None] * aerosol
    log = numpy.log(numpy.maximum(h, 1e-4))
    molecular = (6.605e-3, 1.067e-2, 1.842e-2, 3.156e-2) * numpy.exp(-0.07771971 * h ** 1.16364243)[..., None] * air
    return molecular, aerosols * (1.5908e-22, 1.7711e-22, 2.0942e-22, 2.4033e-22), molecular + aerosols * (
        1.5908e-22 + 2.8722e-24, 1.7711e-22 + 4.6168e-24, 2.0942e-22 + 7.9706e-24, 2.4033e-22 + 1.3578e-23) \
        + (3.472e-25, 3.914e-25, 1.349e-25, 11.03e-27) * (334.5 * 3.78547397e20 * numpy.exp(-(log - 3.22261) ** 2
        * 5.55555555 - log))[..., None] * ozone

def transmitted(c, n, *density):  # To the sun at zenith cosines c from normalized altitudes n, in 64 steps
    c, n = numpy.broadcast_arrays(numpy.asarray(c, 'd'), numpy.asarray(n, 'd'))
    d = numpy.stack((-numpy.sqrt(numpy.maximum(1 - c * c, 0)), 0 * c, c), -1)
    o = numpy.stack((0 * n, 0 * n, EARTH + 100 * n), -1)
    step = sphere(o, d, ATMOSPHERE)[..., None] / 64
    return numpy.exp(-sum(atmosphere(numpy.maximum(numpy.linalg.norm(o + d * (s + 0.5) * step, axis=-1) - EARTH, 0),
        *density)[2] * step for s in range(64)))

def looked(lut, c, n):  # The transmittance table's bilinear read
    x, y = 255 * numpy.clip(c * 0.5 + 0.5, 0, 1), 63 * numpy.clip(n, 0, 1)
    x1, y1 = x.astype(int), y.astype(int)
    x2, y2, fx, fy = numpy.minimum(x1 + 1, 255), numpy.minimum(y1 + 1, 63), (x - x1)[..., None], (y - y1)[..., None]
    bottom = lut[y1, x1] + fx * (lut[y1, x2] - lut[y1, x1])
    return bottom + fy * (lut[y2, x1] + fx * (lut[y2, x2] - lut[y2, x1]) - bottom)

def simplified(elevation, rotation):  # Into [-pi/2, pi/2], the rotation turned to keep the sun, as the node's
    elevation = math.fmod(elevation, 2 * math.pi)
    if abs(elevation) >= math.pi: elevation -= math.copysign(2 * math.pi, elevation)
    if abs(elevation) >= math.pi / 2:
        elevation, rotation = math.copysign(math.pi, elevation) - elevation, rotation + math.pi
    return elevation, 2 * math.pi - math.fmod(math.fmod(rotation, 2 * math.pi) + 2 * math.pi, 2 * math.pi)

scene_linear = lambda xyz: xyz @ numpy.array([Color(axis).from_xyz_d65_to_scene_linear() for axis in numpy.eye(3)])

@functools.cache
def scattered_sky(elevation, rotation, altitude, *density, width=1024, height=512):
    elevation, rotation = simplified(elevation, rotation)
    lut = transmitted(*numpy.meshgrid(numpy.arange(256) / 255 * 2 - 1, numpy.arange(64) / 63), *density)
    h = min(max(altitude, 1), 99999) / 1000
    sun = numpy.array((-math.cos(elevation), 0, math.sin(elevation)))
    azimuth, l = numpy.meshgrid(2 * math.pi * (numpy.arange(256) + 0.5) / 512, (numpy.arange(128) + 0.5) / 64 - 1)
    up = numpy.copysign(l * l, l) * math.pi / 2
    rays = numpy.stack((numpy.cos(up) * numpy.cos(azimuth), numpy.cos(up) * numpy.sin(azimuth), numpy.sin(up)), -1)
    origin = numpy.array((0, 0, EARTH + h))
    ground = sphere(origin, rays, EARTH)
    dt = numpy.where(ground < 0, sphere(origin, rays, ATMOSPHERE), ground)[..., None] / 64
    c = -rays @ sun
    phases = (3 / (16 * math.pi) * (1 + c * c))[..., None], (0.36 / (4 * math.pi) / (1.64 + 1.6 * c) ** 1.5)[..., None]
    radiance, passed = 0, 1
    for i in range(64):
        x = origin + rays * (i + 0.5) * dt
        r = numpy.linalg.norm(x, axis=-1)
        n, cosine = numpy.maximum(r - EARTH, 0) / 100, x @ sun / r
        molecular, aerosol, extinction = atmosphere(n * 100, *density)
        toward = looked(lut, cosine, n)
        multiple = 0.02 * numpy.array((0.217, 0.347, 0.594, 1)) / (1 + 5 * numpy.exp(-17.92 * cosine))[..., None] \
            + (0.5 * (1 - numpy.sqrt(numpy.maximum(1 - (EARTH / r) ** 2, 0))) * 0.3 / math.pi * cosine)[..., None] \
            * looked(lut, cosine, 0 * n) * looked(lut, 1 + 0 * n, 0 * n) / looked(lut, 1 + 0 * n, n)
        s = SUN_IRRADIANCE * (molecular * (phases[0] * toward + multiple) + aerosol * (phases[1] * toward + multiple))
        step = numpy.exp(-dt * extinction)
        radiance, passed = radiance + passed * (s - s * step) / numpy.maximum(extinction, 1e-7), passed * step
    table = radiance @ SPECTRAL_XYZ
    table = numpy.concatenate((table, table[:, ::-1]), 1)
    a, e = numpy.meshgrid((0.5 - (numpy.arange(width) + 0.5) / width) * 2 * math.pi,
        ((numpy.arange(height) + 0.5) / height - 0.5) * math.pi)
    x = ((numpy.arctan2(numpy.cos(e) * numpy.cos(a), numpy.cos(e) * numpy.sin(a)) + math.pi + rotation)
        / (2 * math.pi)) * 512 - 0.5
    y = (numpy.sqrt(abs(e) / (math.pi / 2)) * numpy.sign(e) * 0.5 + 0.5) * 128 - 0.5
    i, j = numpy.floor(x).astype(int), numpy.floor(y).astype(int)
    fx, fy = (x - i)[..., None], (y - j)[..., None]
    texel = lambda j, i: table[numpy.clip(j, 0, 127), i % 512]  # Rows extended, columns repeated, as the node's sampler
    xyz = (1 - fy) * ((1 - fx) * texel(j, i) + fx * texel(j, i + 1)) + fy * ((1 - fx) * texel(j + 1, i)
        + fx * texel(j + 1, i + 1))
    return numpy.concatenate((scene_linear(xyz), numpy.ones((height, width, 1))), -1)

def scattered_sun(node, emission):  # The instance of a sun lamp of the sky's sun's disc and size, above the horizon:
    # its irradiance, limb darkened by 0.8 on the mean, of its bottom's and top's radiance, as the sky's color through
    # the world's emission
    elevation, rotation = simplified(node.sun_elevation, node.sun_rotation)
    if not node.sun_disc or elevation <= math.asin(EARTH / (EARTH + node.altitude / 1000)) - math.pi / 2: return None
    size = max(node.sun_size, 0.0005)
    irradiance = scene_linear(SUN_IRRADIANCE * transmitted(numpy.cos(math.pi / 2 - elevation + numpy.array((size,
        -size)) / 2), min(max(node.altitude, 1), 99999) / 1e5, node.air_density, node.aerosol_density,
        node.ozone_density).mean(0) @ SPECTRAL_XYZ) * node.sun_intensity * 0.8
    def swapped(e, color, made):  # The emission with the sky's reads the color
        if isinstance(e, tuple) and id(e) not in made:
            made[id(e)] = color if e[0] in READS and getattr(e[-1], 'type', None) == 'TEX_SKY' and e[-1] == node \
                else (e[0], *(swapped(x, color, made) for x in e[1:]))
        return made[id(e)] if isinstance(e, tuple) else e
    light = types.SimpleNamespace(type='SUN', angle=size, energy=1, exposure=0, normalize=True, color=(1, 1, 1),
        use_temperature=False, use_nodes=False, shadow_soft_size=0, use_shadow=True, emission=('SUBTRACT',
        swapped(emission, irradiance, {}), swapped(emission, numpy.zeros(3), {})))
    up = Vector((-math.cos(elevation) * math.sin(rotation), math.cos(elevation) * math.cos(rotation),
        math.sin(elevation)))
    return types.SimpleNamespace(is_instance=False, matrix_world=up.to_track_quat('Z', 'Y').to_matrix().to_4x4(),
        object=types.SimpleNamespace(name=node.name, name_full=node.name, type='LIGHT', data=light,
        hide_render=False, particle_systems=[], instance_type='NONE', parent=None, show_instancer_for_render=True,
        modifiers=[], material_slots=[], visible_camera=True, visible_shadow=True, color=(1, 1, 1, 1), pass_index=0),
        persistent_id=())

class Folded:  # A sky table of an expression of one sky read alone: its values at the texels of the read's table, as
    type = 'TEX_SKY'  # shaded() takes them, read in its place; evaluated where taken, so an update reads its nodes anew
    def __init__(self, expression, read): self.expression, self.read, self.tables, self.values = expression, read, {}, 0
    def texels(self):
        # Its last values while its nodes' tables are the last ones, its expression alike by its key
        last, self.tables = self.tables, {original(e[-1]): numpy.array(table(e[-1])) for e in walked([self.expression])
            if e[0] in READS and not isinstance(e[-1], ImageRead)}
        if last and all(numpy.array_equal(last.get(node), held) for node, held in self.tables.items()):
            return self.values
        expression, read, made = self.expression, self.read, {}  # Of each part once, as shaded() memoizes them; every
        # read of a sky is that one, though it may be another tuple of its key
        swapped = lambda e: made.get(id(e)) or made.setdefault(id(e), ('IMAGE_LINEAR', ('UV',), read[-1]) if e[0] in
            READS and getattr(e[-1], 'type', None) == 'TEX_SKY' else (e[0], *map(swapped, e[1:]))) if isinstance(e,
            tuple) else e
        h, w = texels_of(read[-1], cache := {None: None})[0].shape[:2]
        uv = numpy.stack(numpy.meshgrid((numpy.arange(w) + 0.5) / w, (numpy.arange(h) + 0.5) / h), -1).reshape(-1, 2)
        self.values = numpy.concatenate((shaded(swapped(expression), uv, cache, {}).reshape(h, w, 3), numpy.ones((h, w,
            1))), -1)
        return self.values

def skied(expression, memo):  # The expression with each largest part a function of one sky read alone read from a
    # table of that part's values in its place, so a sky's colour chain costs one read
    def alone(e):  # The sky read e is a function of alone, else None, or () of none
        if not isinstance(e, tuple): return ()
        if id(e) not in memo:
            parts = [alone(part) for part in e[1:]]
            reads = {expression_key(r): r for r in parts if r}
            memo[id(e)] = e if e[0] in READS and getattr(e[-1], 'type', None) == 'TEX_SKY' else None if not (e[0] in
                READS or e[0] == 'UNASSOCIATE' or callable(OPS.get(e[0]))) or None in parts or len(reads) > 1 \
                else next(iter(reads.values()), ())  # Inputs, noise and animated values are not the sky's
        return memo[id(e)]
    read = alone(expression)
    if read and read is not expression:  # One table of each chain, its programs' and its bakes' alike, kept by updates,
        folded = FOLDED.setdefault(expression_key(expression), Folded(expression, read))  # read from its latest
        folded.expression, folded.read = expression, read  # expression, whose nodes are the evaluated copy's now
        return 'IMAGE_LINEAR', read[1], folded
    if not isinstance(expression, tuple) or read is not None: return expression
    if ('parts', id(expression)) not in memo:  # Each part once, and unchanged where it reads no sky, so shared parts
        parts = [skied(part, memo) for part in expression[1:]]  # stay shared
        memo['parts', id(expression)] = expression if all(a is b for a, b in zip(parts, expression[1:])) \
            else (expression[0], *parts)
    return memo['parts', id(expression)]

TABLES = {}  # Of each node's original, its table, once an export
def table(node):  # Colors of a wavelength, blackbody, ramp or curves node, RGB curves after the combined curve, or sky
    if (key := original(node)) in TABLES: return TABLES[key]
    if node.type == 'TEX_SKY': colors = node.texels() if isinstance(node, Folded) else sky(node) \
        if node.sky_type == 'HOSEK_WILKIE' else scattered_sky(node.sun_elevation, node.sun_rotation, node.altitude,
        node.air_density, node.aerosol_density, node.ozone_density)
    elif node.type == 'WAVELENGTH': colors = [(*numpy.array(Color(xyz).from_xyz_d65_to_scene_linear()) / 2.52, 1)
        for xyz in CIE]
    elif node.type in ('BLACKBODY', 'PRINCIPLED_VOLUME'):
        colors = [(*Color(xyz / xyz[1]).from_xyz_d65_to_scene_linear(), 1) for xyz in radiated()]
    elif node.type == 'VALTORGB': colors = [node.color_ramp.evaluate(i / 255) for i in range(256)]
    elif node.type == 'TEX_IES': colors = profile(node)
    else:
        mapping, curves = rebuilt(node.mapping), [*node.mapping.curves]
        rgb = node.type == 'CURVE_RGB'
        colors = [[*(mapping.evaluate(curve, mapping.evaluate(curves[3], x) if rgb else x) for curve in (curves * 3)[
            :3]), 1] for x in numpy.linspace(*span(node), 256)]
    TABLES[key] = colors
    return colors

# How steep a table is: the largest change from a texel to the next, were it so over all its width, by its largest
# value: 1 for a ramp from black at 0 to white at 1. Values too, along 128 lines of 64 steps, each noise going
# its own way there within 0.1 to 0.9, and a coordinate, slower across a surface than a noise, a quarter as far a step
STRIDE = 0.00625
def strolled(k, noise):  # Of the kth part that varies
    random, step = numpy.random.default_rng(k), STRIDE if noise else STRIDE / 4
    starts = random.permuted(numpy.tile(numpy.arange(128), (3, 1)), axis=1) / 127 * ((0.8 if noise else 1) - 64 * step)
    way = numpy.where(random.random((3, 128, 1)) < 0.5, numpy.arange(65), numpy.arange(65)[::-1])
    values = (starts[..., None] + way * step + 0.1 * noise).reshape(3, -1).T
    return values[:, [0, 0, 0]] if noise else values
HARD = 'LESS_THAN', 'FLOOR', 'SNAP', 'MODULO'  # Steps that cut, as a table does, where a noise crosses their edge
def steepness(node, alpha):
    colors = numpy.array(table(node))[..., 3:] if alpha else numpy.array(table(node))[..., :3]
    return max(abs(numpy.diff(colors, axis=k)).max(initial=0) * n for k, n in enumerate(colors.shape[:-1])) / (
        abs(colors).max() or 1)
def steepest_by_noise(values):
    values = numpy.nan_to_num(values, posinf=0, neginf=0)
    return abs(numpy.diff(values.reshape(128, 65, 3), axis=1)).max() / STRIDE / (abs(values).max() or 1)

LIBC = ctypes.CDLL(None if os.name == 'posix' else 'msvcrt')  # strtod and strtol, which read an IES file's numbers
LIBC.strtod.restype, LIBC.strtol.restype = ctypes.c_double, ctypes.c_long
# Of an IES Texture node, its file or text read and processed as Cycles' IESFile does, in its float arithmetic, then as
# floats four to a texel: the counts of horizontal and vertical angles; whether the horizontal ones, the first vertical
# one and the last wrap, in bits 0 to 2; the angles in radians; per horizontal angle its intensities by vertical angle.
# None where Cycles reads none, which reads 100 in every direction.
def profile(node):
    if node.mode == 'INTERNAL':
        text = ''.join(line.body + '\n' for line in node.ies.lines).encode() if node.ies else b''
    else:
        path = bpy.path.abspath(node.filepath, library=node.id_data.library)
        text = b''
        if node.filepath and os.path.isfile(path):
            with open(path, 'rb') as file: text = file.read()
    raw = text.replace(b',', b' ')
    buffer, end, ended = ctypes.create_string_buffer(raw), ctypes.c_void_p(), raw.split(b'\0')[0]  # Read as strstr
    base, at, errors = ctypes.addressof(buffer), ended.find(b'\nTILT='), []
    if at < 0: return None
    def read(parse, *radix):  # A number on, as the parser's get_double or get_long; none at the end or after an error
        nonlocal at
        if at is None or at >= len(raw) or raw[at] == 0: return errors.append(at) or 0
        value = parse(ctypes.c_void_p(base + at), ctypes.byref(end), *radix)
        at = end.value - base if end.value != base + at else errors.append(at)
        return 0 if at is None else value
    if raw.startswith(b'\nTILT=INCLUDE', at):  # Its tilt skipped
        at += 13
        read(LIBC.strtod)
        for _ in range(2 * ctypes.c_int(read(LIBC.strtol, 10)).value):
            if errors: break
            read(LIBC.strtod)
    else:  # Past its line
        at = ended.find(b'\n', at + 1)
        at = None if at < 0 else at
    if at is None or at >= len(raw) or raw[at] == 0: return None
    at += 1
    read(LIBC.strtol, 10), read(LIBC.strtod)  # Lamps and lumens per lamp
    factor = read(LIBC.strtod)
    v_count, h_count, kind = (ctypes.c_int(read(LIBC.strtol, 10)).value for _ in range(3))
    if kind not in (1, 2, 3): return None
    read(LIBC.strtol, 10), read(LIBC.strtod), read(LIBC.strtod), read(LIBC.strtod)  # Units, width, length, height
    factor *= read(LIBC.strtod)  # Ballast factor
    factor *= read(LIBC.strtod)  # Ballast-lamp photometric factor
    read(LIBC.strtod)  # Input watts
    factor *= 0.0706650768394  # Candela to W/sr: 4 pi / 177.83
    if errors or v_count < 1 or h_count < 1: return None
    f = numpy.float32
    v = [f(read(LIBC.strtod)) for _ in range(v_count)]
    h = [f(read(LIBC.strtod)) for _ in range(h_count)]
    rows = [numpy.array([factor * read(LIBC.strtod) for _ in range(v_count)], 'f') for _ in range(h_count)]
    if errors: return None
    close = lambda a, b: abs(f(a) - f(b)) < f(1e-4)
    if kind == 1:  # Type C: to 0 to 360 degrees, mirroring a quadrant or half, closing a gap at 360 evenly spaced
        if close(h[0], 90): h = [a - f(90) for a in h]
        if len(h) == 1: h, rows = [f(0), f(360)], rows * 2
        for half in (90, 180):
            if close(h[-1], half): h, rows = h + [f(2 * half) - a for a in h[-2::-1]], rows + rows[-2::-1]
        if close(h[0], 0) and not close(h[-1], 360) and (close(h[-1] - h[-2], f(360) - h[-1])
                or close(h[1] - h[0], f(360) - h[-1])):
            h, rows = h + [f(360)], rows + rows[:1]
    if kind == 3:  # Type A: -90 to 90 degrees to 270 to 90, mirrored about 0 if it starts there
        v = [a + f(90) for a in v]
        h, rows = [f(180) - a for a in h[::-1]] + ([f(180) + a for a in h[1:]] if close(h[0], 0) else []), \
            rows[::-1] + (rows[1:] if close(h[0], 0) else [])
    if kind == 2:  # Type B: its axes swapped, each mirrored about 0 if it starts there, else shifted by 90 degrees
        rows, h, v = [*numpy.array(rows).T], v, h
        if close(h[0], 0): h, rows = [f(90) - a for a in h[:0:-1]] + [f(90) + a for a in h], rows[:0:-1] + rows
        else: h = [a + f(90) for a in h]
        if close(v[0], 0): v, rows = [f(90) - a for a in v[:0:-1]] + [f(90) + a for a in v], [
            numpy.concatenate((row[:0:-1], row)) for row in rows]
        else: v = [a + f(90) for a in v]
    h, v = (numpy.array(a, 'f') * (f(math.pi) / f(180)) for a in (h, v))
    wraps = int(h[0] < f(1e-7) and h[-1] > f(2 * math.pi) - f(1e-7)) | int(v[0] < f(1e-7)) << 1 \
        | int(v[-1] > f(math.pi) - f(1e-7)) << 2
    packed = numpy.concatenate(([len(h), len(v), wraps], h, v, *rows)).astype('f')
    return numpy.concatenate((packed, numpy.zeros(-len(packed) % 4, 'f'))).reshape(-1, 4)

def decode(srgb):  # sRGB to linear
    return numpy.where(srgb <= 0.04045, srgb / 12.92, ((srgb + 0.055) / 1.055) ** 2.4)

def chunks(n):  # Slices over n values, whole texels, about one per thread
    step = -(-n // os.cpu_count() // 16) * 16
    return [slice(i, i + step) for i in range(0, n, step)]

def counted(levels):  # Counts of each level by channel of RGBA8 texels, sorted
    return [numpy.diff(numpy.sort(levels[c::4], kind='stable').searchsorted(LEVELS), append=len(levels) // 4)
        for c in range(4)]

EXTENSIONS = 'REPEAT', 'EXTEND', 'CLIP', 'MIRROR'
AHEAD = {}  # Of each image whose file is read ahead of Blender, its File once converted, None where Blender is to read
class File:  # A PNG or JPEG of 8 bits a channel, as texture() takes an image and its node, of Blender's very pixels
    type, extension, is_float = 'TEX_IMAGE', 'REPEAT', False
    def __init__(self, path, alpha_mode, is_data, colorspace):
        self.path, self.alpha_mode, self.image = path, alpha_mode, self
        self.colorspace_settings = types.SimpleNamespace(is_data=is_data, name=colorspace)
    def read(self):  # Decoded and converted, in a thread
        import OpenImageIO as oiio
        config = oiio.ImageSpec()
        config['oiio:UnassociatedAlpha'] = 1
        if not (file := oiio.ImageInput.open(self.path, config)): return oiio.geterror() and None  # Else printed late
        self.file_format = {'png': 'PNG', 'jpeg': 'JPEG'}.get(file.format_name())
        if not self.file_format or file.spec().format != oiio.UINT8 or (levels := file.read_image(oiio.UINT8)) is None:
            return None
        self.size, n = (file.spec().width, file.spec().height), file.spec().nchannels
        self.levels = numpy.full((*self.size[::-1], 4), 255, 'u1')
        self.levels[..., :3] = (levels := levels.reshape(*self.size[::-1], n)[::-1])[..., :3 if n > 2 else 1]
        if n in (2, 4): self.levels[..., 3] = levels[..., -1]
        self.converted = (width, height, _), held = texture(self, {}, texels := [])[1:], *texels
        self.steepest = pool.submit(steepest, laid(held, width, height))  # Beside the export, which may ask for them
        del self.levels
        return self
def decoded(image): return image in AHEAD and AHEAD[image].result() or image  # Its File, or itself: its size and format

# Of an image user, the number of its sequence's file at a frame of the scene, as Blender's BKE_image_user_frame_get()
def pictured(user, frame):
    at, count = frame - user.frame_start + 1, user.frame_duration
    return count and user.frame_offset + ((at - 1) % count + 1 if user.use_cyclic else min(max(at, 0), count))
FRAMES, SHOWN = {}, set()  # Of each image sequence and number its Frame, which a kept engine's next exports take again,
# and those this export reads; the others' pixels go, as those of all once a render is done
def freed(kept=()):
    for key in FRAMES.keys() - kept: FRAMES.pop(key).values = None  # Which a kept engine's textures hold as their key
    for uid in MOVIES.keys() - {uid for uid, _ in SHOWN}: MOVIES.pop(uid).close()
MOVIES, SLOW = {}, {}  # Of each movie shown its Movie; of one whose frame took over a second to decode, what is said
class Movie:  # Read by Blender apart from the user's data and open for its next frame, as one opened anew decodes again
    # from its last key frame on, which may be its first
    def __init__(self, path, settings):
        self.settings, self.held = settings, bpy.data.temp_data()
        data = self.held.__enter__()
        self.texture, self.room = data.textures.new('movie', 'IMAGE'), 2 ** 30
        self.texture.image = data.images.load(path)
    def close(self): self.held.__exit__(None, None, None)
    def show(self, number):  # Its image's pixels that frame's; those Blender decoded before go past 1 GiB of them
        image, self.texture.image_user.frame_current, began = self.texture.image, number, time.monotonic()
        if self.room < 0:
            image.buffers_free()
            self.room = 2 ** 30
        self.texture.evaluate((0, 0, 0))
        self.room -= 4 * image.size[0] * image.size[1]
        if (took := time.monotonic() - began) > 1:
            SLOW[self] = f"frame {number} of the movie '{os.path.basename(image.filepath)}' took {took:.1f} s to decode"
class Frame:  # A file of an image sequence or a movie's frame, as texture() takes an image, read apart from the user's;
    # no size where it is missing; another once its file is written anew or its image's settings change
    source, is_dirty, is_float, size, values = 'FILE', False, False, (0, 0), None
    pixels = property(lambda self: self)
    def __init__(self, image, number):
        self.alpha_mode, self.movie = image.alpha_mode, image.source == 'MOVIE'
        with bpy.data.temp_data() as data:
            (user := data.textures.new('frame', 'IMAGE').image_user).frame_current = number
            self.path = image.filepath_from_user(image_user=user)
        self.key = image.session_uid, number, *self.now(image)
        if os.path.isfile(self.path): self.values = self.load()
    def now(self, image):
        return os.path.isfile(self.path) and os.path.getmtime(self.path), image.filepath, image.alpha_mode, \
            image.colorspace_settings.name
    def load(self):
        uid, number, *settings = self.key
        if self.movie:
            if uid in MOVIES and MOVIES[uid].settings != settings: MOVIES.pop(uid).close()
            if uid not in MOVIES: MOVIES[uid] = Movie(self.path, settings)
            return self.taken(MOVIES[uid].texture.image, lambda: MOVIES[uid].show(number))
        with bpy.data.temp_data() as data: return self.taken(data.images.load(self.path))
    def taken(self, read, show=lambda: None):  # Its pixels of the image read, a movie's once shown; set
        # where it differs alone, as Blender then reads it again
        colors, name = read.colorspace_settings, self.key[-1]
        if read.alpha_mode != self.alpha_mode: read.alpha_mode = self.alpha_mode
        if name and colors.name != name: colors.name = name  # Else its file's own, as of an image never read
        show()
        self.colorspace_settings = types.SimpleNamespace(name=colors.name, is_data=colors.is_data)
        self.size, self.is_float, values = (*read.size,), read.is_float, numpy.empty(len(read.pixels), 'f')
        read.pixels.foreach_get(values)
        return values
    def __eq__(self, other): return isinstance(other, Frame) and self.key == other.key
    def __hash__(self): return hash(self.key)
    def __len__(self): return 4 * self.size[0] * self.size[1]
    def foreach_get(self, values): values[:] = self.load() if self.values is None else self.values
class Framed:  # An image node whose image is its sequence's Frame
    def __init__(self, node):
        key = node.image.session_uid, pictured(node.image_user, SIDE['frame'])
        if key not in FRAMES or FRAMES[key].key[2:] != FRAMES[key].now(node.image):
            FRAMES[key] = Frame(node.image, key[1])
        self.node, self.image = node, FRAMES[key]
        SHOWN.add(key)
    def __getattr__(self, name): return getattr(self.node, name)
def sequenced(node): return Framed(node) if node.image and node.image.source in ('SEQUENCE', 'MOVIE') else node

# First texel, width, height, its top byte the extension and above it whether RGBA8 and, in bit 29, sRGB, and linear
# mean of an image node's image or of a node's color table, added as linear floats at first use; those Blender reads as
# k / 255 exactly as RGBA8, four texels to a float4, which the shader decodes to the same floats and from sRGB, before
# it filters them
# A node's original, by which tables are keyed: the evaluated copy's nodes move whenever Blender copies a material anew
original = lambda node: node.id_data.original.nodes[node.name] if getattr(node, 'id_data', None) is not None \
    and node.id_data.is_evaluated else node

def texture(source, textures, texels):
    if isinstance(source, ImageRead): source = source.node
    if isinstance(source, Grid) and source not in textures:  # Halves, eight to a texel
        textures[source] = (sum(map(len, texels)) // 4, source.size[0], source.size[1] | source.size[2] << 16,
            numpy.full(4, source.values.mean()))
        halves = source.values.astype(numpy.float16)
        texels.append(numpy.concatenate((halves, numpy.zeros(-len(halves) % 8, halves.dtype))).view('f'))
    if isinstance(source, (Grid, Bake)): return textures[source]
    ramp = source.type not in ('TEX_IMAGE', 'TEX_ENVIRONMENT')
    key = original(source) if ramp else (source.image, getattr(source, 'extension', 'REPEAT'))
    if ramp: SOURCES[key] = source  # The latest evaluated node of the table, which reading it again reads
    if key not in textures and not ramp and (file := decoded(source.image)) is not source.image:  # Converted ahead
        (width, height, mean), converted = file.converted
        textures[key] = (sum(map(len, texels)) // 4, width, height | EXTENSIONS.index(key[1]) << 24, mean)
        texels.append(converted)
    if key not in textures:
        image = source if ramp else source.image
        exact = isinstance(image, File)  # Its levels, else floats
        pixels = image.levels if exact else numpy.array(table(source), 'f') if ramp else numpy.empty(len(image.pixels),
            'f')
        if not (ramp or exact): image.pixels.foreach_get(pixels)
        if not ramp and image.alpha_mode == 'NONE': pixels.reshape(-1, 4)[:, 3] = 1
        width, height = (pixels.shape[-2], pixels.size // 4 // pixels.shape[-2]) if ramp else image.size  # A sky's 2D
        pixels = pixels.ravel()
        srgb = not (ramp or image.is_float or image.colorspace_settings.is_data) and \
            image.colorspace_settings.name == 'sRGB'
        straight = not ramp and image.alpha_mode == 'STRAIGHT' and not image.colorspace_settings.is_data
        levels = numpy.zeros(-(-len(pixels) // 16) * 16, 'u1')  # Rounded, in whole float4s: read only where they are
        # k / 255 exactly. Colors associated by alpha, as Cycles keeps them, in linear light: in RGBA8 exactly by alphas
        # of 0 and 1 alone, a byte image's texels being k / 255 exactly
        def part(s):  # Of its texels, in a thread, the count of each level by channel, None where not exact in RGBA8
            texels = levels[:len(pixels)][s]
            if exact: texels[:] = pixels[s]
            else: numpy.add(pixels[s] * 255, numpy.float32(0.5), out=texels, casting='unsafe')
            if image.is_float and not numpy.array_equal(texels * (numpy.float32(1) / numpy.float32(255)), pixels[s]) \
                or straight and ((texels[3::4] > 0) & (texels[3::4] < 255)).any(): return None
            if straight: texels.reshape(-1, 4)[texels[3::4] == 0, :3] = 0
            return counted(texels)
        parts = [] if ramp else chunks(len(pixels))  # The first alone, which most images not exact fail at
        counts = [*map(part, parts[:1])]
        if None not in counts: counts += pool.map(part, parts[1:])
        packed = not ramp and None not in counts
        if packed:  # Its mean in linear light by the count of each level, decoding no texel
            k = numpy.arange(256) / 255
            mean = numpy.array([sum(channel) @ (decode(k) if srgb and i < 3 else k) for i, channel in
                enumerate(zip(*counts))]) / (len(pixels) // 4)
        else:
            if exact: pixels = pixels * numpy.float32(1 / 255)
            rgb = pixels.reshape(-1, 4)[:, :3]  # Decoded in parts in threads
            if srgb: list(pool.map(lambda s: rgb.__setitem__(s, decode(rgb[s])), chunks(len(rgb))))
            if straight: pixels.reshape(-1, 4)[:, :3] *= pixels.reshape(-1, 4)[:, 3:]
            mean = pixels.reshape(-1, 4).mean(0)
        if source.type == 'TEX_IES':  # A profile's, its intensities'
            mean = numpy.full(4, pixels[3 + int(pixels[0]) + int(pixels[1]):][:int(pixels[0] * pixels[1])].mean())
        extension = key[1] if not ramp else 'EXTEND' if source.type == 'TEX_SKY' else 'REPEAT'  # A sky's poles apart
        textures[key] = (sum(map(len, texels)) // 4, width, height | EXTENSIONS.index(extension) << 24
            | packed << 26 | (packed and srgb) << 29, mean)
        texels.append(levels.view('f') if packed else pixels)
    return textures[key]

class Key(tuple):  # An expression's key, of its parts' keys: equal keys made one by a table and each hashed once, as a
    # tuple's hash and compare would walk its parts, which are shared, once per use
    def __new__(cls, parts, table):
        key = tuple.__new__(cls, parts)
        key.hash = tuple.__hash__(key)
        return table.setdefault(key, key)
    def __hash__(self): return self.hash

class Animated(tuple):  # ('ANIMATED', value) with stable provenance so equal sources CSE while distinct sockets never alias
    def __new__(cls, value, source):
        node = tuple.__new__(cls, ('ANIMATED', value))
        node.source = source
        return node

KEYS = {}  # Expression keys interned across calls of an export so equal keys share identity
# Recursions over resolve()'s expressions, whose parts are shared, take each part once per outermost call: memo by its
# id, which the parts keep as they outlive the call, made by that call and passed down; keys made one in table, by
# default KEYS, so keys built in separate calls compare equal by identity instead of walking shared subtrees
def expression_key(expression, memo=None, table=None):
    if type(expression) is str: return expression
    if isinstance(expression, tuple):
        if expression[0] == 'ANIMATED' and not isinstance(expression[1], tuple):
            return 'ANIMATED', expression.source if isinstance(expression, Animated) else id(expression)
        memo = {} if memo is None else memo
        if id(expression) not in memo: memo[id(expression)] = expression, Key([expression_key(part, memo, table)
            for part in expression], KEYS if table is None else table)
        return memo[id(expression)][1]
    if isinstance(expression, ImageRead): return expression.key
    if type(expression) in (int, float): return (float(numpy.float32(expression)),) * 3
    if isinstance(expression, (int, float, numpy.number, numpy.ndarray)):
        return tuple(triple(expression).astype('f').tolist())
    return original(expression) if isinstance(expression, bpy.types.Node) else expression

class ImageRead:  # Samples Cycles can merge share whether their alpha is read
    def __init__(self, node, point):
        self.node = node
        self.key = (node.image, node.interpolation, node.projection, getattr(node, 'projection_blend', 0),
            getattr(node, 'extension', 'REPEAT'), expression_key(fold(point)))

class Bake:  # Texture the bake pass fills with a unit's value
    pass

class Grid:  # A fluid domain's grid: its values, x fastest, its resolution, and its point in [0, 1] over its box; of a
    # color channel premultiplied by its alpha grid, that grid and the range of its straight values where alpha is not 0
    def __init__(self, values, size, point, over=None, dynamic=False):
        self.values, self.size, self.point, self.over, self.dynamic = values, size, point, over, dynamic
        if over: self.straight = tuple(numpy.full(3, f(numpy.append(values[over.values > 0] / over.values[over.values
            > 0], 0))) for f in (numpy.min, numpy.max))

PLACED = 'POSITION', 'CAMERA_POINT', 'WINDOW', 'SHIFT', 'BUMP', 'FOOTPRINT', 'OCCLUSION'  # Steps that read the position
READS = ('IMAGE', 'ALPHA', 'IMAGE_LINEAR', 'ALPHA_LINEAR', 'IMAGE_CUBIC', 'ALPHA_CUBIC', 'BAKED')
# Steps affine in their operands, by which of these vary: a unit of them alone commutes with interpolating its reads
AFFINE = {'ADD': lambda a, b: True, 'SUBTRACT': lambda a, b: True, 'MULTIPLY': lambda a, b: not (a and b),
    'DOT_PRODUCT': lambda a, b: not (a and b), 'DIVIDE': lambda a, b: not b, 'UNASSOCIATE': lambda color, alpha: True,
    'MULTIPLY_ADD': lambda a, b, c: not (a and b), 'ROTATE': lambda vector, axis, angle: not (axis or angle)}
POINTS = ('GENERATED', 'UV')  # What units read: undeformed, so no motion bakes them again; the UV alone, over UV space
# Steps reading what a Bump's shift moves (Shading.at()), and loops' carried values, which may: a height of none bends
# no normal
MOVED = ('UV', 'GENERATED', 'OBJECT', 'POSITION', 'VERTEX_COLOR', 'VERTEX_ALPHA', 'CAMERA_POINT', 'WINDOW', 'FOOTPRINT',
    'CARRIED', 'OCCLUSION')
# Steps whose derivatives along the point and the length of the segment arriving the renderer takes (its slope()), of
# which a caster's mapped or bumped normal is made for SMS
SLOPED = ('NORMAL', 'UV', 'POSITION', 'GENERATED', 'OBJECT', 'VERTEX_COLOR', 'VERTEX_ALPHA', 'ADD', 'SUBTRACT',
    'MULTIPLY', 'DIVIDE', 'DOT_PRODUCT', 'CROSS_PRODUCT', 'MAXIMUM', 'MINIMUM', 'LESS_THAN', 'FLOOR', 'MULTIPLY_ADD',
    'SELECT', 'TRANSFORM', 'NORMAL_MAP', 'NOISE', 'SHIFT', 'SHIFTED', 'BUMP',
    'IMAGE_LINEAR', 'IMAGE_CUBIC')
SLOPES, SLOPE_SLOTS = 10, 4  # Values on the stack, and slots, it follows them through, as the shader's
# Largest bumpiness() of a caster: past it SMS's trials, whose solutions grow with it, cost more than they save. None as
# yet: a noise's bump of strength 0.34 left a block of the floor 87 % of noise after 15 s on an RTX 3060, paths 3.2 %
CASTER_BUMPINESS = 0
# Marks of a material's faces: a caster of manifold sampling, one of a mapped or bumped normal, and glass whose bent
# normal leaves its caustics to paths, which fog's aim at the sun through it
CASTER, MAPPED, BENT, DEPTH_CLEAR = 64, 256, 32768, 524288
READ_COSTS = {'IMAGE_LINEAR': 5, 'IMAGE_CUBIC': 17}  # Texel fetches of the reads a unit over UV space may take
# Largest change of an expression of math on the point inputs per unit of one of them, as its derivative halfway along
# all, the noises in it held (their frequencies count of their own); infinite unless it's a function of the inputs
JACOBIANS = {}  # Of each expression's key, input and point, its Jacobian's norm, once an export
def jacobian(expression, input, around=0.5):
    if (key := (expression_key(expression), input, around)) in JACOBIANS: return JACOBIANS[key]
    def at(value):
        def replace(e):
            if e == (input,): return value
            if len(e) == 1 and e[0] in POINTS or e[0] in ('NOISE', 'NOISE3'): return numpy.full(3, 0.5)
            if e[0] == 'SHIFTED': return mapped(e[2], replace, {})
        return replace
    values = [fold(mapped(expression, at(numpy.full(3, around) + 1e-3 * step), {}))
        for step in (*numpy.eye(3), numpy.zeros(3))]
    JACOBIANS[key] = math.inf if any(isinstance(value, tuple) for value in values) else max(numpy.linalg.norm(
        triple(value) - triple(values[3])) for value in values[:3]) * 1e3
    return JACOBIANS[key]

# How strongly bumps curve a normal, of its steps: over their noises' octaves the root of the summed squares of strength,
# distance and share times squared frequency, per unit of the point; infinite of any other height, 0 of no bump
def bumpiness(steps):
    curved = 0
    for _, _, height, _, _, factors in (e for e in steps if e[0] == 'BUMP'):
        if not isinstance(height, tuple) or height[0] != 'NOISE' or isinstance(factors, tuple) or any(isinstance(
                x, tuple) for x in height[2:4]): return math.inf
        detail, roughness, lacunarity = triple(height[2])
        octave = numpy.arange(min(max(detail, 0), 15) // 1 + 1)
        curved += abs(triple(factors)[:2].prod()) * min(jacobian(height[1], x) for x in ('OBJECT', *POINTS)) ** 2 * (
            numpy.linalg.norm(roughness ** octave * lacunarity ** (2 * octave)) / (roughness ** octave).sum())
    return curved

# An object's adjugate, its sign that of no mirroring: normals and faces, crossed in the object, stay outward through it
def adjugate(matrix):
    return numpy.array(matrix.to_3x3().adjugated(), 'f') * numpy.float32(-1 if matrix.is_negative else 1)

# Largest change of a point input per unit of its triangles' UVs, its corners' values as values and theirs as uvs: of
# its derivative along the UVs, by its Frobenius norm, the 90th percentile over the triangles that have area in UV,
# weighted by that area as their texels are: a sliver's derivative is only as exact as its UVs' last bits, which
# Blender's threads leave to chance, so slivers must not decide it
# Points through an object's transform and normals through its adjugate, normalized, as the renderer expands instances:
# in doubles, term by term in this order, which numpy's products, by BLAS kernels of their own, don't keep to
def transformed(points, matrix):
    p, m = points.reshape(-1, 3).astype('d'), numpy.array(matrix, 'f').astype('d')
    return numpy.stack([p[:, 0] * m[j, 0] + p[:, 1] * m[j, 1] + p[:, 2] * m[j, 2] + m[j, 3] for j in range(3)], 1)

def turned(normals, matrix):
    n, a = normals.reshape(-1, 3).astype('d'), adjugate(matrix).astype('d')
    v = numpy.stack([n[:, 0] * a[0, j] + n[:, 1] * a[1, j] + n[:, 2] * a[2, j] for j in range(3)], 1)
    return v / numpy.sqrt(v[:, :1] * v[:, :1] + v[:, 1:2] * v[:, 1:2] + v[:, 2:3] * v[:, 2:3])

def extent(points):  # The corners of the box of points, by column: a reduce over rows of three takes them one at a time
    return [numpy.array([f(points[..., k]) for k in range(3)]) for f in (numpy.min, numpy.max)]

def stretch(values, uvs):
    edges = lambda a: numpy.stack((a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]), 2)
    area = numpy.abs(numpy.linalg.det(edges(uvs)))
    flat = area > 1e-12
    norms = numpy.linalg.norm(edges(values)[flat] @ numpy.linalg.inv(edges(uvs)[flat]), axis=(1, 2))
    order = numpy.argsort(norms)
    return flat.any() and norms[order][numpy.searchsorted(numpy.cumsum(area[flat][order]), 0.9 * area[flat].sum())]

# Whether a material's tree is trivial, as Bendik's rule has it, and so bakes nothing: its links only from flat Image
# Textures, Normal Maps, UV Maps, Texture Coordinates' UV, Mappings that change nothing, reroutes and a shader, not a
# group, neither mixing, adding nor coated
def trivial(material):
    return bool(material and material.node_tree) and all(link.is_muted or not link.is_valid or (node := link.from_node)
        .type in ('NORMAL_MAP', 'UVMAP', 'REROUTE') or node.type == 'TEX_IMAGE' and node.projection == 'FLAT'
        or node.type == 'TEX_COORD' and link.from_socket.name == 'UV' or node.type == 'MAPPING' and node.vector_type
        != 'NORMAL' and all(not s.is_linked and tuple(s.default_value) == (float(s.name == 'Scale'),) * 3
        for s in node.inputs[1:] if s.enabled) or link.from_socket.type == 'SHADER' and node.type not in (
        'MIX_SHADER', 'ADD_SHADER', 'GROUP') and not ((coat := node.inputs.get('Coat Weight')) and (coat.is_linked
        or coat.default_value)) for link in material.node_tree.links)

# What an expression is as a unit baked over its object's UVs, its operands' first, into table by its id; for all of a
# surface before its cut, which meets each expression once, by the scales of its point inputs along them (none: no such
# unit): its image reads' kinds, points' keys, sizes and extensions; whether it's affine in them (None: not); its cost
# (None for any other step or input, a specular mark, kept live around what of its tint bakes, or a nearest or
# clipped read, which a unit over UV space can't measure); its point
# inputs; and the texels across the UVs it needs, eight per period of its noises' finest octave of at least a 256th of
# the first's amplitude, as gradient noise holds more than its frequency and distortion adds to it (two left Fog of
# tokyo's 0.1% bright); how steep it is by its noises, None without one; and by its tables no noise looks up, None
# without a table or a cut of a noise: both but for a Bump's; and the texels it needs times up to 2 where few octaves
# bend its noises more between two texels than three of half the amplitude each, as an edge shows it.
def summarize(expression, table, scales):
    if not isinstance(expression, tuple): return set(), False, 1, set(), 0, None, None, 0
    if id(expression) in table: return table[id(expression)]  # A part shared, summarized already
    name, *operands = expression
    parts = [summarize(operand, table, scales) for operand in operands]
    read, sub = name in READS and isinstance(operands[-1], ImageRead), parts[:-1] if name in READS else parts
    node, kind = read and operands[-1].node, name.replace('ALPHA', 'IMAGE')
    reads = {(kind, expression_key(operands[0]), tuple(decoded(node.image).size), getattr(node, 'extension',
        'REPEAT'))} if read else set().union(*(part[0] for part in sub))
    flags = [part[1] for part in sub]
    affine = read or (None if None in flags else any(flags) and (name in AFFINE and AFFINE[name](*flags) or None))
    points = None if name not in (*POINTS, *READS, 'NOISE', 'UNASSOCIATE') and not OPS.get(name) or read and (kind
        not in READ_COSTS or getattr(node, 'extension', '') == 'CLIP') or name in MARKS \
        or any(part[2] is None for part in parts) \
        else READ_COSTS[kind] if read else {'NOISE': 80}.get(name, 1) + sum(part[2] for part in parts)
    inputs = ({name} & {*POINTS}).union(*(part[3] for part in parts))
    along = lambda: sum(jacobian(operands[0], input) * scales[input] for input in parts[0][3] & scales.keys())
    need = max([0, *(part[4] for part in parts), *([max(decoded(node.image).size) * along()] if scales and read
        else [])])
    bent = max([0, *(part[7] for part in parts)])
    if scales and name == 'NOISE':
        detail, roughness, lacunarity = (0, 1, 1) if isinstance(operands[1], tuple) else triple(operands[1])
        lacunarity = max(1, abs(lacunarity))  # Below 1 the first octave is the finest
        rate = roughness * lacunarity if 'BUMP' in scales else roughness  # Under a bump of its gradient, at twice the
        octaves = detail if rate >= 1 else min(detail, math.log(1 / 256) / math.log(max(rate, 1e-3)))  # samples
        need = math.inf if isinstance(operands[1], tuple) else max(need, (16 if 'BUMP' in scales else 8) * lacunarity
            ** octaves * along())
        amplitudes = abs(roughness) ** numpy.arange(int(max(octaves, 0)) + 1)
        bend = (amplitudes * lacunarity ** (2 * (numpy.arange(len(amplitudes)) - octaves))).sum() / amplitudes.sum()
        bent = max(bent, need * max(1, 2 * math.sqrt(bend)))
    steeps, tables = ([part[k] for part in parts if part[k] is not None] for k in (5, 6))
    steep, tables = max(steeps, default=None), max(tables, default=None)
    if scales and 'BUMP' not in scales:
        cache, values = table.setdefault('values', ({None: None}, {}))  # Of its parts by their ids, as the table
        if name == 'NOISE':  # What bends its point is beside it to what reads it
            if tables is not None: tables = max(tables, steep or 0)
            steep, values[id(expression)] = 0, strolled(len(values), True)
        elif name in POINTS: values[id(expression)] = strolled(len(values), False)
        else:
            looked = name in READS and not read
            if steep is not None and points is not None and not reads:
                steep = steepest_by_noise(shaded(expression, numpy.zeros((128 * 65, 2)), cache, values))
            elif looked and steep is not None: steep = max(steep, steepness(operands[-1], name.startswith('ALPHA')))
            if looked or name in HARD and (steep or 0) > 3.1:
                tables = max(tables or 0, steepness(operands[-1], name.startswith('ALPHA')) if looked and steep is None
                    else 6 if name in HARD else 0)
    table[id(expression)] = reads, affine, points, inputs, need, steep, tables, bent
    return table[id(expression)]

def channel(expression, k):  # Of an expression, its kth channel when constant whatever its parts that vary: a product
    # with a constant zero there zero, sums of such and constants summed; None otherwise
    if not isinstance(expression, tuple): return float(triple(expression)[k])
    name, *operands = expression
    if name == 'MULTIPLY' and any(not isinstance(o, tuple) and triple(o)[k] == 0 for o in operands): return 0.0
    parts = [channel(o, k) for o in operands] if name in ('ADD', 'MULTIPLY') else [None]
    return None if None in parts else sum(parts) if name == 'ADD' else parts[0] * parts[1]

# Of an expression of a medium, the box its value lies in, per channel, the boxes of its point inputs given: by interval
# arithmetic, each read within its texels whatever its point (a ramp's colors, a float image's, bytes' 0 to 1); infinite
# where no rule bounds it, which a step past it that clamps still bounds
def image_texels(node):  # Of an image read in a medium, texels its texels' values lie between: a float image's own,
    # read in place, as its list of pixels runs to gigabytes, a byte image's 0 to 1; without an image, black; the alpha
    # of one without 1, as texture() pipes it; clipped, the 0 the renderer reads outside it too
    image = node.image
    texels = numpy.zeros((1, 4)) if not image else numpy.array(((0,) * 4, (1,) * 4), 'd')
    if image and image.is_float: image.pixels.foreach_get(texels := numpy.empty(len(image.pixels), 'f'))
    texels = texels.reshape(-1, 4)
    if image and image.alpha_mode == 'NONE': texels[:, 3] = 1
    return numpy.concatenate((texels, numpy.zeros((1, 4)))) if getattr(node, 'extension', '') == 'CLIP' else texels
# Of the renderer's fractalVoronoi(), whose operands' boxes these are, over n axes at randomness r, h = (1 + r) / 2.
# Along an axis some cell's point lies within h of any place, that of its own cell or the next, whatever the cells draw;
# F1 is at most the metric's length of h along each. F2 takes the next cell along one axis, best the one where it adds
# least: at most the length of (h, h, ..), (1, r, ..) or (1 + r / 2, r / 2, ..), under an exponent below 1 of the
# largest of each. A radius is half a point's way to its next, at most half of the latter two.
# A distance e to the edge, of the nearest point a, |a| away: a is the nearest of the places e from here too, but for
# points within 0.01 of a, which the renderer skips. The one straight away from a has a point within the length of (h,
# .., max(h, e)) => e + |a| <= sqrt((n - 1) h^2 + max(h, e)^2) + 0.01. The bisector to a point v lies (|v|^2 - |a|^2) /
# (2 |v - a|) <= (|v| + |a|) / 2 away; v is F2's, or, where neighbors' points may meet, of two cells 2 apart along an
# axis the one not at a, |v|^2 <= 4 + (n - 1) h^2. Summed, 3 e <= |v| + 0.01 + sqrt((n - 1) h^2 + max(h, e)^2)
def voronoi_bounds(point, kind, extra, fractal, shape):
    at = lambda box, k: [v[..., k:k + 1] for v in box]
    feature, metric, output, n = (int(at(*option)[0].flat[0]) for option in ((kind, 0), (kind, 1), (extra, 2),
        (shape, 2)))
    metric = 0 if feature > 2 else metric
    r, least = numpy.clip(at(extra, 0)[1], 0, 1), at(kind, 2)[0] if metric == 3 else numpy.array((2.0, 1.0, 1)[metric])
    length = lambda u, w: numpy.maximum(u, w * (n > 1)) if metric == 2 else (u ** least + (n - 1) * w ** least) ** (
        1 / least)
    half, spread = (1 + r) / 2, numpy.maximum(length(1, r), length(1 + r / 2, r / 2))
    if feature == 4: return 0 * r, spread / 2
    near, next = length(half, half), numpy.where(least >= 1, numpy.maximum(length(half, half), spread),
        length(1 + r / 2, half))
    if feature == 3:
        far = numpy.where(r < 0.99, next, length(2, half)) + 0.01
        near = numpy.where(far + near <= 3 * half, (far + near) / 3, (3 * far + numpy.sqrt(far * far + 8 * (n - 1)
            * half * half)) / 8) if n > 1 else numpy.maximum(0.5, (2 + r) / 4)  # 1D: between two midpoints
    near = numpy.where(least > 0, next if feature == 1 else near, math.inf)
    # Blended, F1 lies under each cell's and by the smoothness s at most below, colors and points by s / (1 + 3 s)
    s = numpy.clip(at(extra, 1)[1] / 2, 0, 0.5) * (feature == 2)
    # Octaves average where normalized, by the farthest distance, else sum by their amplitudes; an edge's never grow
    detail, roughness = numpy.clip(at(fractal, 0)[1], 0, 15), numpy.clip(at(fractal, 1)[1], 0, 1)
    farthest, stretch, single = at(shape, 0), at(fractal, 2)[0], (detail == 0) | (roughness == 0)
    octaves = numpy.where(single | (stretch > 0), 1, math.inf) if feature == 3 else sum(numpy.where(k
        <= numpy.ceil(detail), numpy.where(k <= detail, 1, detail % 1) * roughness ** k, 0) for k in range(16))
    if output > 1:  # A cell's point, about its place, by octave closer
        reach = (-3 - s / (1 + 3 * s), 2 + r) if feature == 2 else (-numpy.minimum(near, 2), numpy.minimum(near, 1 + r))
        closer = numpy.where(single, 1, numpy.where(stretch > 0, numpy.minimum(stretch, 1) ** numpy.ceil(detail), 0))
        place = point if output == 2 else at(point, 0) if n == 1 else at(shape, 1)
        within = numpy.arange(3) < n * (n > 1) if output == 2 else n in (1, 4)
        return [numpy.where(within, a + b / closer, 0) for a, b in zip(place, reach)]
    scale = numpy.where(farthest[0] > 0, (octaves if feature == 3 else 1) / (1 if output else farthest[0]),
        numpy.where((farthest[1] <= 0) | output, octaves, math.inf))
    return (-s / (1 + 3 * s) * scale, scale) if output else (-s * scale, near * scale)

def clamped_one(expr, boxes, memo):  # Mask where a [0, 1]-clamped expression is provably exact 1.0f past float32 slack
    inner = None
    match expr:
        case ('SUBTRACT', one, ('MAXIMUM', zero, ('SUBTRACT', one2, inner_e))) if not any(isinstance(v, tuple)
                for v in (one, zero, one2)) and alike(one, 1) and alike(zero, 0) and alike(one2, 1):
            inner = inner_e
        case ('MINIMUM', inner_e, one) | ('MINIMUM', one, inner_e) if not isinstance(one, tuple) and alike(one, 1):
            inner = inner_e
    return (bounds(inner, boxes, memo)[0] >= 1.0 + 2.0 ** -14) if inner is not None else False

PERLIN3_GRAD = numpy.array([[1, 1, 0], [-1, 1, 0], [1, -1, 0], [-1, -1, 0], [1, 0, 1], [-1, 0, 1], [1, 0, -1],
    [-1, 0, -1], [0, 1, 1], [0, -1, 1], [0, 1, -1], [0, -1, -1], [1, 1, 0], [0, -1, 1], [-1, 1, 0], [0, -1, -1]], 'f')
PERLIN3_CORNERS = numpy.array([(i & 1, i >> 1 & 1, i >> 2) for i in range(8)], 'f')
PERLIN3_PAIRS = (([0, 2, 4, 6], [1, 3, 5, 7], 1, 2), ([0, 1, 4, 5], [2, 3, 6, 7], 0, 2), ([0, 1, 2, 3], [4, 5, 6, 7],
    0, 1))
PERLIN3_OCTAVES = 2
def jenkins3(x, y, z):  # 32-bit lookup3 hash matching common.h jenkins(3, x, y, z)
    a = numpy.uint32(0xdeadbf08) + x.astype(numpy.uint32)
    b = numpy.uint32(0xdeadbf08) + y.astype(numpy.uint32)
    c = numpy.uint32(0xdeadbf08) + z.astype(numpy.uint32)
    rot = lambda v, k: (v << numpy.uint32(k)) | (v >> numpy.uint32(32 - k))
    c ^= b; c -= rot(b, 14); a ^= c; a -= rot(c, 11); b ^= a; b -= rot(a, 25); c ^= b; c -= rot(b, 16)
    a ^= c; a -= rot(c, 4); b ^= a; b -= rot(a, 14); c ^= b; c -= rot(b, 24)
    return c
def perlin3_octave_bounds(p_lo, p_hi):  # Provably conservative bound on noise(p, 0, 3) over boxes [p_lo, p_hi]
    upsample = p_lo.ndim == 4 and p_lo.shape[0] == p_lo.shape[1] == p_lo.shape[2] > 32 and p_lo.shape[0] % 2 == 0
    if upsample:
        m = p_lo.shape[0] // 2
        p_lo, p_hi = p_lo.reshape(m, 2, m, 2, m, 2, 3).min((1, 3, 5)), p_hi.reshape(m, 2, m, 2, m, 2, 3).max((1, 3, 5))
    shape = p_lo.shape[:-1]
    lo, hi = p_lo.reshape(-1, 3), p_hi.reshape(-1, 3)
    out_lo, out_hi = numpy.full(len(lo), -1.018), numpy.full(len(lo), 1.018)
    eps = 2.0 ** -18 * numpy.maximum(numpy.maximum(numpy.abs(lo), numpy.abs(hi)), 1.0)
    lo_w, hi_w = lo - eps, hi + eps  # Outward float32 coordinate margin before lattice floor
    safe = (numpy.isfinite(lo_w).all(1) & numpy.isfinite(hi_w).all(1) & (numpy.abs(lo_w) < 99999.0).all(1)
        & (numpy.abs(hi_w) < 99999.0).all(1))
    c0 = numpy.where(safe[:, None], numpy.floor(lo_w), 0.0).astype(numpy.int32)
    c1 = numpy.where(safe[:, None], numpy.floor(hi_w), 0.0).astype(numpy.int32)
    idx = numpy.flatnonzero(safe & (c1 - c0 <= 1).all(1) & (hi_w - lo_w <= 0.55).all(1))
    if len(idx):
        lo_e, hi_e, c0_e, c1_e = lo_w[idx], hi_w[idx], c0[idx], c1[idx]
        gmin, gmax = c0_e.min(0), c1_e.max(0)
        gshape = gmax - gmin + 2
        use_lut = int(gshape[0]) * int(gshape[1]) * int(gshape[2]) <= 65536
        if use_lut:
            gx, gy, gz = numpy.meshgrid(*(numpy.arange(gmin[k], gmax[k] + 2, dtype=numpy.int32) for k in range(3)),
                indexing='ij')
            vlut = PERLIN3_GRAD[jenkins3(gx, gy, gz) & numpy.uint32(15)]
            sx, sy, sz = gshape - 1
            cube_gv = numpy.stack([vlut[ci & 1:sx + (ci & 1), ci >> 1 & 1:sy + (ci >> 1 & 1), ci >> 2:sz + (ci >> 2)]
                for ci in range(8)], 3)
        fade = lambda t: t * t * t * (t * (t * numpy.float32(6.0) - numpy.float32(15.0)) + numpy.float32(10.0))
        fade_d = lambda t: numpy.float32(30.0) * (t * (numpy.float32(1.0) - t)) ** 2
        lerp = lambda al, ah, bl, bh, ul, uh: (numpy.minimum(al + (bl - al) * ul, al + (bl - al) * uh),
            numpy.maximum(ah + (bh - ah) * ul, ah + (bh - ah) * uh))
        best_lo, best_hi = numpy.full(len(idx), numpy.inf, 'f'), numpy.full(len(idx), -numpy.inf, 'f')
        for start in range(0, len(idx), 8192):
            end = min(start + 8192, len(idx))
            lo_c, hi_c, c0_c, c1_c = lo_e[start:end], hi_e[start:end], c0_e[start:end], c1_e[start:end]
            blo, bhi = best_lo[start:end], best_hi[start:end]
            for mask in range(8):
                ox, oy, oz = mask & 1, mask >> 1 & 1, mask >> 2
                if mask == 0: sub, ix, iy, iz = slice(None), c0_c[:, 0], c0_c[:, 1], c0_c[:, 2]
                else:
                    sub = numpy.flatnonzero((c0_c[:, 0] + ox <= c1_c[:, 0]) & (c0_c[:, 1] + oy <= c1_c[:, 1])
                        & (c0_c[:, 2] + oz <= c1_c[:, 2]))
                    if not len(sub): continue
                    ix, iy, iz = c0_c[sub, 0] + ox, c0_c[sub, 1] + oy, c0_c[sub, 2] + oz
                base = numpy.column_stack((ix, iy, iz))
                a = numpy.clip((lo_c[sub] - base).astype('f') - numpy.float32(1e-6), 0.0, 1.0)
                b = numpy.clip((hi_c[sub] - base).astype('f') + numpy.float32(1e-6), 0.0, 1.0)
                gv = cube_gv[ix - gmin[0], iy - gmin[1], iz - gmin[2]] if use_lut else numpy.stack([PERLIN3_GRAD[
                    jenkins3(ix + (ci & 1), iy + (ci >> 1 & 1), iz + (ci >> 2)) & numpy.uint32(15)] for ci in range(8)], 1)
                c, hw, ul, uh = numpy.float32(0.5) * (a + b), numpy.float32(0.5) * (b - a), fade(a), fade(b)
                gc = numpy.sum(gv * (c[:, None, :] - PERLIN3_CORNERS), -1)
                gr = numpy.sum(numpy.abs(gv) * hw[:, None, :], -1)
                def trilerp(vl, vh):
                    x00 = lerp(vl[:, 0], vh[:, 0], vl[:, 1], vh[:, 1], ul[:, 0], uh[:, 0])
                    x10 = lerp(vl[:, 2], vh[:, 2], vl[:, 3], vh[:, 3], ul[:, 0], uh[:, 0])
                    x01 = lerp(vl[:, 4], vh[:, 4], vl[:, 5], vh[:, 5], ul[:, 0], uh[:, 0])
                    x11 = lerp(vl[:, 6], vh[:, 6], vl[:, 7], vh[:, 7], ul[:, 0], uh[:, 0])
                    return lerp(*lerp(*x00, *x10, ul[:, 1], uh[:, 1]), *lerp(*x01, *x11, ul[:, 1], uh[:, 1]),
                        ul[:, 2], uh[:, 2])
                lo1, hi1 = trilerp(gc - gr, gc + gr)
                fd_l = numpy.minimum(fade_d(a), fade_d(b))
                fd_h = numpy.where((a <= 0.5) & (b >= 0.5), numpy.float32(1.875), numpy.maximum(fade_d(a), fade_d(b)))
                p_lo_b, p_hi_b, slack = numpy.empty_like(a), numpy.empty_like(a), numpy.zeros(len(a), 'f')
                for k, (i0, i1, o1, o2) in enumerate(PERLIN3_PAIRS):
                    t1l, t1h = trilerp(gv[:, :, k], gv[:, :, k])
                    dc, dr = gc[:, i1] - gc[:, i0], numpy.sum(numpy.abs(gv[:, i1, :] - gv[:, i0, :]) * hw[:, None, :], -1)
                    b0 = lerp(dc[:, 0] - dr[:, 0], dc[:, 0] + dr[:, 0], dc[:, 1] - dr[:, 1], dc[:, 1] + dr[:, 1],
                        ul[:, o1], uh[:, o1])
                    b1 = lerp(dc[:, 2] - dr[:, 2], dc[:, 2] + dr[:, 2], dc[:, 3] - dr[:, 3], dc[:, 3] + dr[:, 3],
                        ul[:, o1], uh[:, o1])
                    bl, bh = lerp(*b0, *b1, ul[:, o2], uh[:, o2])
                    fl, fh = fd_l[:, k], fd_h[:, k]
                    p0, p1, p2, p3 = bl * fl, bl * fh, bh * fl, bh * fh
                    lk = t1l + numpy.minimum(numpy.minimum(p0, p1), numpy.minimum(p2, p3))
                    uk = t1h + numpy.maximum(numpy.maximum(p0, p1), numpy.maximum(p2, p3))
                    ak, bk = a[:, k], b[:, k]
                    both = (lk < 0.0) & (uk > 0.0)
                    denom = numpy.where(both, uk - lk, numpy.float32(1.0))
                    p_lo_b[:, k] = numpy.where(lk >= 0.0, ak, numpy.where(uk <= 0.0, bk, (uk * ak - lk * bk) / denom))
                    p_hi_b[:, k] = numpy.where(lk >= 0.0, bk, numpy.where(uk <= 0.0, ak, (uk * bk - lk * ak) / denom))
                    slack += numpy.where(both, (-lk * uk / denom) * (bk - ak), numpy.float32(0.0))
                def eval_s(p):
                    g, u = numpy.sum(gv * (p[:, None, :] - PERLIN3_CORNERS), -1), fade(p)
                    x00, x10 = g[:, 0] + (g[:, 1] - g[:, 0]) * u[:, 0], g[:, 2] + (g[:, 3] - g[:, 2]) * u[:, 0]
                    x01, x11 = g[:, 4] + (g[:, 5] - g[:, 4]) * u[:, 0], g[:, 6] + (g[:, 7] - g[:, 6]) * u[:, 0]
                    y0 = x00 + (x10 - x00) * u[:, 1]
                    return y0 + (x01 + (x11 - x01) * u[:, 1] - y0) * u[:, 2]
                lo1, hi1 = numpy.maximum(lo1, eval_s(p_lo_b) - slack), numpy.minimum(hi1, eval_s(p_hi_b) + slack)
                blo[sub] = numpy.minimum(blo[sub], numpy.float32(0.9820) * lo1 - numpy.float32(1e-4))
                bhi[sub] = numpy.maximum(bhi[sub], numpy.float32(0.9820) * hi1 + numpy.float32(1e-4))
        out_lo[idx], out_hi[idx] = numpy.maximum(best_lo.astype('d'), -1.018), numpy.minimum(best_hi.astype('d'), 1.018)
    out_lo, out_hi = out_lo.reshape(shape), out_hi.reshape(shape)
    if upsample:
        out_lo = out_lo.repeat(2, 0).repeat(2, 1).repeat(2, 2)
        out_hi = out_hi.repeat(2, 0).repeat(2, 1).repeat(2, 2)
    return out_lo, out_hi
def fbm3_bounds(p_lo, p_hi, params, kind):  # Exact low-octave + conservative tail bound for 3D Perlin fBm
    detail, roughness, lacunarity = min(max(float(params[0]), 0.0), 15.0), max(float(params[1]), 0.0), float(params[2])
    octaves, rmd = int(detail), detail - math.floor(detail)
    sum_lo, sum_hi = numpy.zeros(p_lo.shape[:-1]), numpy.zeros(p_lo.shape[:-1])
    scale, amp, maxamp = 1.0, 1.0, 0.0
    for i in range(octaves + 1):
        if i < PERLIN3_OCTAVES and scale != 0.0 and amp != 0.0:
            olo, ohi = perlin3_octave_bounds(numpy.minimum(p_lo * scale, p_hi * scale),
                numpy.maximum(p_lo * scale, p_hi * scale))
        else: olo, ohi = -1.018, 1.018
        sum_lo += olo * amp; sum_hi += ohi * amp; maxamp += amp; amp *= roughness; scale *= lacunarity
    w_lo, w_hi = (0.5 * sum_lo / maxamp + 0.5, 0.5 * sum_hi / maxamp + 0.5) if kind == 0 else (sum_lo, sum_hi)
    if rmd != 0.0:
        n_lo, n_hi = (0.5 * (sum_lo - 1.018 * amp) / (maxamp + amp) + 0.5, 0.5 * (sum_hi + 1.018 * amp)
            / (maxamp + amp) + 0.5) if kind == 0 else (sum_lo - 1.018 * amp, sum_hi + 1.018 * amp)
        w_lo, w_hi = w_lo * (1.0 - rmd) + n_lo * rmd, w_hi * (1.0 - rmd) + n_hi * rmd
    margin = 2.0 ** -15 * (1.0 if kind == 0 else maxamp + (amp if rmd != 0.0 else 0.0))
    return w_lo - margin, w_hi + margin

@numpy.errstate(all='ignore')
def bounds(expression, boxes, memo):
    if not isinstance(expression, tuple):
        value = triple(numpy.asarray(expression, 'd'))
        return value, value
    keys = memo.setdefault('_keys', {})
    mk = expression_key(expression, keys)
    if mk is None: mk = id(expression)
    if mk in memo: return memo[mk]
    name, *operands = expression
    parts = [] if name in (*READS, 'UNASSOCIATE', 'IES', 'MULTIPLY') or name in boxes or name == 'GRID' \
        and 'CELL' not in boxes else [bounds(o, boxes, memo) for o in operands[:1]] if name == 'GRID' else \
        [bounds(o, boxes, memo) for o in operands[1:3]] if name == 'NOISE' else [bounds(o, boxes, memo) for o in
        operands]  # A noise's range whatever its point, a grid's its point's in a majorant cell
    unbounded = numpy.full(3, -math.inf), numpy.full(3, math.inf)
    hull = lambda *values: (numpy.min(c := numpy.broadcast_arrays(*values), 0), numpy.max(c, 0))
    def product(a, b):
        if (a[0] >= 0).all() and (b[0] >= 0).all() and numpy.isfinite(a[1]).all() and numpy.isfinite(b[1]).all():
            return a[0] * b[0], a[1] * b[1]
        return hull(*(numpy.where((x == 0) | (y == 0), 0, x * y) for x in a for y in b))
    pick = lambda where, a, b: tuple(numpy.where(where, x, y) for x, y in zip(a, b))
    zeroed = lambda where, box: pick(where, hull(*box, 0), box)  # The box, 0 in it too there
    # Its ends moved out by the renderer's rounding, a few steps of a float, where one step past them jumps
    rounded = lambda box: tuple(v + k * 2.0 ** -21 * abs(v) for v, k in zip(box, (-1, 1)))
    if name in boxes: box = boxes[name]
    elif name in READS and name != 'BAKED':
        source = operands[-1]
        if isinstance(source, ImageRead):  # Without an image, black
            texels = image_texels(source.node)
        else: texels = numpy.array(table(source), 'd').reshape(-1, 4)  # A sky's 2D
        texels = texels[:, 3:].repeat(3, 1) if name.startswith('ALPHA') else texels[:, :3]
        box = texels.min(0), texels.max(0)
    elif name == 'UNASSOCIATE':  # Its color over its alpha, both filtered by the same weights, none negative (linear's
        # or B-splines'), a blend of the straight colors of texels not clear or 0 where all are, as divide() makes it;
        # or, its alpha unread, as emit() takes it, its color associated, between 0 and those
        texels = image_texels(operands[0][-1].node)
        texels = numpy.concatenate((texels[texels[:, 3] > 0, :3], numpy.zeros((1, 3))))
        box = texels.min(0), texels.max(0)
    elif name == 'GRID' and 'CELL' in boxes:  # In a majorant cell: the exact trilinear footprint {floor(p), floor(p) + 1}
        # with outward float32 slack, plus 0 where any read leaves the grid (its outside reads 0)
        size = numpy.array(operands[1].size)
        values = operands[1].values.reshape(size[::-1])
        rows = numpy.broadcast_arrays(*parts[0])  # Of one cell, or a grid/rows of many (majorant_cells())
        low, high = (v.reshape(-1, 3) for v in rows)
        lo_p, hi_p = (numpy.clip(v * size - 0.5, -2, size + 1) for v in (low, high))
        lo = numpy.clip(numpy.floor(lo_p - 2.0 ** -20 * numpy.maximum(numpy.abs(lo_p), 1.0)), -1, size).astype(int)
        hi = numpy.clip(numpy.floor(hi_p + 2.0 ** -20 * numpy.maximum(numpy.abs(hi_p), 1.0)), -2, size).astype(int)
        near, far = numpy.clip(lo, 0, size), numpy.clip(hi + 2, 0, size)
        past = (lo < 0).any(1) | (hi >= size - 1).any(1) | (near >= far).any(1)
        m = round(len(near) ** (1 / 3))
        if m > 1 and m ** 3 == len(near):
            ns, fs = near.reshape(m, m, m, 3), far.reshape(m, m, m, 3)
            sep = ((ns[..., 0] == ns[:1, :1, :, 0]).all() and (fs[..., 0] == fs[:1, :1, :, 0]).all()
                and (ns[..., 1] == ns[:1, :, :1, 1]).all() and (fs[..., 1] == fs[:1, :, :1, 1]).all()
                and (ns[..., 2] == ns[:, :1, :1, 2]).all() and (fs[..., 2] == fs[:, :1, :1, 2]).all())
        else: sep = False
        if sep:
            def red(a, ranges, fn, axis):
                shape = list(a.shape)
                shape[axis] = len(ranges)
                out = numpy.empty(shape, a.dtype)
                for k, (s, e) in enumerate(ranges):
                    out[(slice(None),) * axis + (k,)] = fn(a[(slice(None),) * axis + (slice(s, e),)], axis=axis) if e > s else 0
                return out
            rz, ry, rx = ([*zip(ns[:, 0, 0, 2], fs[:, 0, 0, 2])], [*zip(ns[0, :, 0, 1], fs[0, :, 0, 1])],
                [*zip(ns[0, 0, :, 0], fs[0, 0, :, 0])])
            lo_v = red(red(red(values, rz, numpy.min, 0), ry, numpy.min, 1), rx, numpy.min, 2)
            hi_v = red(red(red(values, rz, numpy.max, 0), ry, numpy.max, 1), rx, numpy.max, 2)
            reached = numpy.column_stack((lo_v.ravel(), hi_v.ravel())).astype('d')
        else:
            def reach(x, y, z, right, top, back):
                reached = values[z:back, y:top, x:right]
                return (reached.min(), reached.max()) if reached.size else (0, 0)
            reached = numpy.array([reach(*row) for row in numpy.concatenate((near, far), 1).tolist()], 'd')
        reached = numpy.where(past, (numpy.minimum(reached[:, 0], 0), numpy.maximum(reached[:, 1], 0)),
            reached.T).T
        box = tuple(numpy.repeat(reached[:, k:k + 1], 3, -1).reshape(rows[0].shape) for k in (0, 1))
    elif name == 'IES':  # Cubic in each angle by weights of absolute sum at most 5 / 4, clamped at 0
        box = numpy.zeros(3), numpy.full(3, 25 / 16 * numpy.abs(table(operands[1])[1:]).max())
    elif name == 'GRID':  # Its voxels, and the 0 read past its faces
        box = numpy.full(3, min(operands[1].values.min(), 0)), numpy.full(3, max(operands[1].values.max(), 0))
    elif name == 'DIVIDE' and isinstance(operands[0], tuple) and operands[0][0] == 'GRID' and operands[0][2].over:
        box = operands[0][2].straight  # A premultiplied grid over its alpha: a blend of its straight values, or 0
    elif name == 'ADD':
        box = parts[0][0] + parts[1][0], parts[0][1] + parts[1][1]
        match [e if isinstance(e, tuple) and e[0] == 'MULTIPLY' else ('MULTIPLY', 1, e) for e in operands]:
            case (_, a, ('SUBTRACT', one, t)), (_, b, u) if u is t and not isinstance(one, tuple) and (triple(one) == 1
                    ).all():  # a (1 - t) + b t, a mix, linear in each
                a, b, t = (bounds(e, boxes, memo) for e in (a, b, t))
                box = hull(*(x * (1 - w) + y * w for x in a for y in b for w in t))
    elif name == 'SUBTRACT':
        box = parts[0][0] - parts[1][1], parts[0][1] - parts[1][0]
        # a - floor(a + c) in -c + [0, 1], a - snap(a - c, d) in c + [0, d], as d is not 0, within the rounding of a
        near = 2.0 ** -21 * numpy.maximum(*map(abs, parts[0]))
        match operands:
            case a, ('FLOOR', e) if e is a: box = numpy.maximum(box[0], -near), numpy.minimum(box[1], 1 + near)
            case a, ('FLOOR', ('ADD', e, c)) if e is a and not isinstance(c, tuple):
                box = numpy.maximum(box[0], -triple(c) - near), numpy.minimum(box[1], 1 - triple(c) + near)
            case a, ('SNAP', (_, *rest) as e, d) if not isinstance(d, tuple) and triple(d).all() and (e is a or e[0]
                    == 'SUBTRACT' and rest[0] is a):
                start = (0, 0) if e is a else bounds(e[2], boxes, memo)
                box = numpy.maximum(box[0], start[0] + numpy.minimum(triple(d), 0) - near), numpy.minimum(box[1],
                    start[1] + numpy.maximum(triple(d), 0) + near)
    elif name == 'MULTIPLY':  # Its factors; e times max(e, c)^a of the same e (c > 0, a >= -1 constants) and
        # smoothstep / smootherstep polynomials of the same t in [0, 1] rising in it, so bounded as one function
        flat = lambda e: flat(e[1]) + flat(e[2]) if isinstance(e, tuple) and e[0] == 'MULTIPLY' else [e]
        factors, box = flat(expression), (numpy.ones(3), numpy.ones(3))
        keys = [expression_key(f) for f in factors]  # Of the factors not yet bounded; the same expression built
        # apart (two reads of one grid) of one key
        for i, f in enumerate(factors):
            match f:
                case ('POWER', ('MAXIMUM', e, c), a) if keys[i] is not None and expression_key(e) in keys and \
                        tuple not in map(type, (c, a)) and (triple(c) > 0).all() and (triple(a) >= -1).all():
                    keys[i] = keys[keys.index(expression_key(e))] = None
                    box = product(box, [numpy.maximum(x, triple(c)) ** triple(a) * x for x in bounds(e, boxes, memo)])
                case ('SUBTRACT', c, ('MULTIPLY', e, d)) if keys[i] is not None and not isinstance(c, tuple) and \
                        not isinstance(d, tuple) and alike(c, 3) and alike(d, 2) and (key := expression_key(e)) \
                        is not None and len(slots := [j for j, k in enumerate(keys) if k == key]) >= 2:
                    low, high = bounds(e, boxes, memo)
                    if (low >= 0).all() and (high <= 1).all():
                        keys[i] = keys[slots[0]] = keys[slots[1]] = None
                        # Outward float32 roundoff; 0 when high == 0 or clamped provably to 1
                        slack = numpy.where(clamped_one(e, boxes, memo), 0.0, 16 * 2 ** -24 * high * high)
                        box = product(box, (numpy.maximum(0.0, low * low * (3 - 2 * low) - slack),
                            high * high * (3 - 2 * high) + slack))
                case ('ADD', ('MULTIPLY', a, ('SUBTRACT', ('MULTIPLY', b, c), d)), e) if keys[i] is not None and \
                        not any(isinstance(v, tuple) for v in (c, d, e)) and alike(c, 6) and alike(d, 15) and \
                        alike(e, 10) and (key := expression_key(a)) is not None and key == expression_key(b) and \
                        len(slots := [j for j, k in enumerate(keys) if k == key]) >= 3:
                    low, high = bounds(a, boxes, memo)
                    if (low >= 0).all() and (high <= 1).all():
                        keys[i] = keys[slots[0]] = keys[slots[1]] = keys[slots[2]] = None
                        # Outward float32 roundoff; 0 when high == 0 or clamped provably to 1
                        slack = numpy.where(clamped_one(a, boxes, memo), 0.0, 128 * 2 ** -24 * high ** 3)
                        box = product(box, (numpy.maximum(0.0, low ** 3 * (low * (6 * low - 15) + 10) - slack),
                            high ** 3 * (high * (6 * high - 15) + 10) + slack))
        for b in (bounds(f, boxes, memo) for f, k in zip(factors, keys) if k is not None): box = product(box, b)
        match operands:  # A projection of a, u (a . u) of a unit u, in (a -+ |a|) / 2
            case b, ('DIVIDE', ('DOT_PRODUCT', a, c), ('DOT_PRODUCT', d, _)) if b is c is d:
                low, high = bounds(a, boxes, memo)
                reach = numpy.linalg.norm(numpy.maximum(abs(low), abs(high)), axis=-1, keepdims=True)
                box = numpy.maximum(box[0], (low - reach) / 2), numpy.minimum(box[1], (high + reach) / 2)
    elif name == 'WHITE_NOISE': box = numpy.zeros(3), numpy.ones(3)
    elif name == 'BRICK':  # Its tint a noise within [0, 1] by the bias, clamped, and its mortar
        tint = [numpy.clip(v[..., 2:] + k, 0, 1) for k, v in enumerate(parts[1])]
        box = [numpy.concatenate((v, 0 * v + k, 0 * v), -1) for k, v in enumerate(tint)]
    elif name == 'MAGIC':  # 1 / 2 less a sine, of depth above 0 by the distortion d, over 2 d, or a whole one of no d
        (_, depth, low), (_, _, high) = (numpy.split(v, 3, -1) for v in parts[1])
        near = numpy.where(low * high > 0, numpy.minimum(abs(low), abs(high)), 0)
        reach = numpy.where(depth > 0, 0.5, numpy.where((low == 0) & (high == 0), 1, 0.5 / near))
        box = numpy.broadcast_arrays(0.5 - reach, 0.5 + reach, parts[1][0])[:2]
    elif name == 'VORONOI': box = [numpy.broadcast_arrays(v, parts[0][0])[0] for v in voronoi_bounds(*parts)]
    elif name in ('MAXIMUM', 'MINIMUM'):
        most = numpy.maximum if name == 'MAXIMUM' else numpy.minimum
        box = most(parts[0][0], parts[1][0]), most(parts[0][1], parts[1][1])
        match operands:  # Of a value and its negative, its magnitude
            case a, ('SUBTRACT', zero, b) if name == 'MAXIMUM' and b is a and not isinstance(zero, tuple) and not \
                    triple(zero).any(): box = numpy.maximum(box[0], 0), box[1]
    elif name == 'POWER':  # Monotone in a base above 0 and in its exponent; of one below by a constant exponent on
        # either side of 0, by any other, whole but for rounding, 0 or its magnitude's of either sign; unbounded about
        # a base 0 by an exponent below 0
        (low, high), (least, most) = parts
        ends, varying = [(x, y) for x in parts[0] for y in parts[1]], (low < 0) & isinstance(operands[1], tuple)
        box = pick(varying, hull(*(sign * power(abs(x), y) for x, y in ends for sign in (1, -1))), hull(*(power(x, y)
            for x, y in ends)))
        box = pick((low <= 0) & (high >= 0) & (least < 0), unbounded, zeroed((low < 0) & (high >= 0) | varying, box))
    elif name == 'LOGARITHM':  # Of what a float holds above 0, 2^-149 at least, and 0 where undefined; near a base 1
        # unbounded
        (low, high), (least, most) = parts
        logs, bases = ([numpy.log(numpy.maximum(v, 2.0 ** -149)) for v in part] for part in (parts[0], parts[1]
            if not isinstance(operands[1], tuple) else rounded(parts[1])))
        box = zeroed((low <= 0) | (least <= 0), product(logs, (1 / bases[1], 1 / bases[0])))
        box = pick((high <= 0) | (most <= 0) | (bases[0] == 0) & (bases[1] == 0), (0, 0), pick((bases[0] <= 0) &
            (bases[1] >= 0), unbounded, box))
    elif name == 'NOISE':  # Proven faded-gradient suprema per dimension (1D: 1.0, 2D: 0.9998, 3D: 1.0177, 4D: 1.2825)
        # with outward float32 margin; normalized fBm within half of that about 0.5, unnormalized by amplitudes summed;
        # its dimensions a constant of vector(w, dimensions, 0) as noise() makes it
        dims = channel(operands[3], 1)
        dims = int(dims) if dims is not None else None
        bound = (1.001, 1.001, 1.018, 1.285)[dims - 1] if dims in (1, 2, 3, 4) else None
        def ranged(params, least, extra):
            kind = int(extra[2]) if least[2] == extra[2] else 2
            roughness, octaves = max(params[1], 0), math.ceil(min(max(params[0], 0), 15)) + 1
            amplitudes = sum(roughness ** k for k in range(octaves))
            return (-math.inf, math.inf) if bound is None or kind > 1 else (0.5 - bound / 2, 0.5 + bound / 2) \
                if kind == 0 else (-bound * amplitudes, bound * amplitudes)
        if ('CELL' in boxes and dims == 3 and parts[0][0].ndim == 1 and parts[0][1].ndim == 1
                and (parts[0][0] == parts[0][1]).all() and parts[1][0].ndim == 1 and parts[1][1].ndim == 1
                and parts[1][0][2] == parts[1][1][2] and int(parts[1][1][2]) in (0, 1)):
            p_lo, p_hi = numpy.broadcast_arrays(*bounds(operands[0], boxes, memo))
            lo_n, hi_n = fbm3_bounds(p_lo, p_hi, parts[0][1], int(parts[1][1][2]))
            box = numpy.repeat(lo_n[..., None], 3, -1), numpy.repeat(hi_n[..., None], 3, -1)
        elif parts[0][1].ndim == 1 and parts[1][0].ndim == 1 and parts[1][1].ndim == 1:
            lo_r, hi_r = ranged(parts[0][1], parts[1][0], parts[1][1])
            box = numpy.full(3, lo_r), numpy.full(3, hi_r)
        else:
            rows = numpy.broadcast_arrays(parts[0][1], *parts[1])  # Of one cell, or a row each of many
            ranges = [*map(ranged, *(v.reshape(-1, 3) for v in rows))]
            box = tuple(numpy.repeat(numpy.array(ranges)[:, k:k + 1], 3, -1).reshape(rows[0].shape) for k in (0, 1))
    elif name == 'DOT_PRODUCT':
        def collapse(lo, hi):
            if lo.ndim != 4: return lo, hi
            sl = tuple(slice(0, 1) if lo.shape[a] > 1 and (lo == lo[(slice(None),) * a + (slice(0, 1),)]).all()
                and (hi == hi[(slice(None),) * a + (slice(0, 1),)]).all() else slice(None) for a in range(3))
            return lo[sl], hi[sl]
        axis = next(((1 - j, int(nz[0]), c[nz[0]]) for j, o in enumerate(operands) if not isinstance(o, tuple)
            and len(nz := numpy.flatnonzero(c := triple(o))) == 1), None)
        if axis is not None:
            lo, hi = collapse(*(v[..., axis[1]:axis[1] + 1] for v in parts[axis[0]]))
            lo, hi = (lo * axis[2], hi * axis[2]) if axis[2] >= 0 else (hi * axis[2], lo * axis[2])
            box = numpy.repeat(lo, 3, -1), numpy.repeat(hi, 3, -1)
        else:
            low, high = product(*parts)
            if operands[0] is operands[1]: low = numpy.where(numpy.sign(parts[0][0]) == numpy.sign(parts[0][1]), low, 0)
            lo, hi = collapse(low.sum(-1, keepdims=True), high.sum(-1, keepdims=True))
            box = numpy.repeat(lo, 3, -1), numpy.repeat(hi, 3, -1)
    elif name in ('SINE', 'COSINE'):  # Its values at the ends and at the extrema between, two of which span [-1, 1]
        f, c = (numpy.sin, math.pi / 2) if name == 'SINE' else (numpy.cos, 0)
        low, high = parts[0]
        first, last = numpy.ceil((low - c) / math.pi), numpy.floor((high - c) / math.pi)
        within = hull(f(low), f(high), *(f(numpy.where(k <= last, c + k * math.pi, low)) for k in (first, first + 1)))
        box = pick(high - low < 2 * math.pi, within, (-1, 1))
    elif name == 'DIVIDE':  # 0 by a divisor 0, next to which unbounded; a vector by its length within 1
        low, high = parts[1]
        if low.ndim == 1 and high.ndim == 1 and (low == high).all() and (low > 0).all() and numpy.isfinite(low).all():
            box = parts[0][0] / low, parts[0][1] / low
        else:
            none = (low <= 0) & (high >= 0)
            inverse = pick(none, (numpy.where(low < 0, -math.inf, numpy.where(high > 0, 1 / high, 0)), numpy.where(high > 0,
                math.inf, numpy.where(low < 0, 1 / low, 0))), (1 / high, 1 / low))
            box = zeroed(none, product(parts[0], inverse))
        match operands:
            case a, ('POWER', ('DOT_PRODUCT', b, c), e) if a is b is c and not isinstance(e, tuple) and triple(e)[0] \
                    == 0.5: box = numpy.maximum(box[0], -1), numpy.minimum(box[1], 1)
    elif name == 'FLOOR': box = tuple(map(numpy.floor, rounded(parts[0])))
    elif name in ('EXPONENT', 'ARCSINE', 'ARCTANGENT', 'SINH', 'TANH'): box = tuple(map(OPS[name], parts[0]))
    elif name == 'ARCCOSINE': box = tuple(map(OPS[name], parts[0][::-1]))
    elif name == 'COSH': box = hull(*map(numpy.cosh, parts[0]), numpy.cosh(numpy.clip(0, *parts[0])))
    elif name == 'TANGENT':  # Between two of its poles, else unbounded, as next to one, which rounding may pass
        between = [numpy.floor((v + k * 1e-6 * (1 + abs(v))) / math.pi + 0.5) for v, k in zip(parts[0], (-1, 1))]
        box = pick(between[0] == between[1], tuple(map(numpy.tan, parts[0])), unbounded)
    elif name == 'ARCTAN2':  # At its corners, but for a box over the half line x < 0, where it jumps
        (low, high), left = parts[0], parts[1][0]
        box = pick((left <= 0) & (low <= 0) & (high >= 0), (-math.pi, math.pi), hull(*(numpy.arctan2(y, x)
            for y in parts[0] for x in parts[1])))
    elif name == 'MULTIPLY_ADD': box = tuple(a + b for a, b in zip(product(*parts[:2]), parts[2]))
    elif name == 'SNAP':  # floor(a / b) b, monotone in a, its quotient rounded either way; b varying, in (a - b, a]
        (low, high), (least, most) = parts
        steps = [*map(numpy.floor, rounded(hull(divide(low, least), divide(high, least))))]
        box = pick(least == most, product(steps, parts[1]), zeroed((least <= 0) & (most >= 0), (low
            - numpy.maximum(most, 0), high - numpy.minimum(least, 0))))
    elif name == 'MODULO':  # Of a's sign, no larger than either; within one period of a constant b by its ends; of
        # whole numbers, floors summed, 1 less than b at most
        (low, high), (least, most) = parts
        whole = lambda e: (triple(e) % 1 == 0).all() if not isinstance(e, tuple) else e[0] == 'FLOOR' or e[0] in (
            'ADD', 'SUBTRACT', 'DOT_PRODUCT') and all(map(whole, e[1:]))
        reach, periods = numpy.maximum(numpy.maximum(abs(least), abs(most)) - all(map(whole, operands)), 0), [
            numpy.trunc(v) for v in rounded(hull(*(divide(v, least) for v in parts[0])))]
        box = pick((least == most) & (least != 0) & (periods[0] == periods[1]), tuple(numpy.fmod(v, least)
            for v in parts[0]), (numpy.clip(low, -reach, 0), numpy.clip(high, 0, reach)))
    elif name == 'CROSS_PRODUCT':
        turned = lambda box, k: [numpy.roll(v, -k, -1) for v in box]
        (a, b), (c, d) = (product(turned(parts[0], i), turned(parts[1], 3 - i)) for i in (1, 2))
        box = a - d, b - c
    elif name == 'ROTATE':  # About a unit axis: linear in its vector by a constant angle, else no longer than it
        if any(isinstance(o, tuple) for o in operands[1:]):
            reach = numpy.linalg.norm(numpy.maximum(*map(abs, parts[0])), axis=-1, keepdims=True)
            box = numpy.broadcast_arrays(-reach, reach, parts[0][0])[:2]
        else:
            columns = [product([v[..., k:k + 1] for v in parts[0]], 2 * (OPS[name](axis, *map(triple, operands[1:])),))
                for k, axis in enumerate(numpy.eye(3))]
            box = tuple(map(sum, zip(*columns)))
    elif name in ('RGB_TO_HSV', 'RGB_TO_HSL'):  # Its hue within 1, its saturation too of a color none negative, of HSL
        # none above 1, for HSV 1 - min / max
        (least, high), (low, most) = ([v.min(-1) for v in parts[0]], [v.max(-1) for v in parts[0]])
        zero, one = numpy.zeros_like(low), numpy.ones_like(low)
        if name == 'RGB_TO_HSV':
            value, positive = (low, most), least >= 0
            tints = (1 - numpy.where(low > 0, numpy.minimum(high / low, 1), 1),
                1 - numpy.where(most > 0, least / most, 1))
        else:
            value, positive = [numpy.minimum((least + low) / 2, 1), numpy.minimum((high + most) / 2, 1)], (least >= 0) \
                & (most <= 1)
            tints = zero, one
        box = [numpy.stack(v, -1) for v in zip((zero, one), pick(positive, tints, (-math.inf, math.inf)), value)]
    elif name in ('HSV_TO_RGB', 'HSL_TO_RGB'):  # v (1 - s w), and l + (w - 1 / 2) s (1 - |2 l - 1|), over w in [0, 1]
        s, v = ([x[..., k:k + 1] for x in parts[0]] for k in (1, 2))
        if name == 'HSV_TO_RGB':
            faded = product(s, (numpy.zeros(1), numpy.ones(1)))
            box = product(v, (1 - faded[1], 1 - faded[0]))
        else:
            most = numpy.maximum(*map(abs, s)) / 2
            box = hull(*(l + sign * most * abs(1 - abs(2 * l - 1)) for l in (*v, numpy.clip(0.5, *v))
                for sign in (1, -1)))
        box = [numpy.repeat(x, 3, -1) for x in box]
    elif name == 'LESS_THAN': box = numpy.zeros(3), numpy.ones(3)  # A comparison
    elif name == 'SELECT': box = numpy.minimum(parts[1][0], parts[2][0]), numpy.maximum(parts[1][1], parts[2][1])
    else: box = unbounded
    memo[mk] = pick(numpy.isnan(numpy.broadcast_arrays(*box)).any(0), unbounded, box) if numpy.isnan(box[0]).any() \
        or numpy.isnan(box[1]).any() else box
    return memo[mk]

# Of the volume of a material filling an instance, varying from point to point (any of its absorption, density and
# scattering color not a constant) or emitting, which the renderer gathers tracking it: the largest extinction it
# reaches, (scatter + 1 - absorption) density as the renderer makes it, inside the boxes its point inputs span, 0 for
# one neither, its constant one in a cell; for one no rule bounds, an error naming the material, as the renderer tracks
# such a volume under that bound and no guess; of one emitting, at least as many collisions across its points as
# GLOW_COLLISIONS, as each gathers its emission
GLOW_COLLISIONS = 4
def limitless(material, boxes):  # Of such a volume, the first node of no largest value of those it is made of, as words
    def first(socket):  # Its node where its value is limitless and none of its inputs' is
        link = fed(socket)
        if not link or socket.type != 'SHADER' and all(numpy.isfinite(v).all() for v in bounds(fold(unanimated(resolve(
                socket))), boxes, {})): return None
        inner = next(filter(None, map(first, link.from_node.inputs)), None)
        return inner or (link.from_node if socket.type != 'SHADER' else None)
    node = first(material.node_tree.get_output_node('CYCLES').inputs['Volume'])
    return f": node '{node.name}' reaches any value, so limit it by a Clamp node after it" if node else ''
def medium(material, boxes):
    absorption, density, scatter, glow = map(unanimated, MEDIA.get(media_key(material), (0, 0, 0, 0)))
    extinction = 'SUBTRACT', ('ADD', scatter, 1), absorption  # Over the density
    # Principled Volume's, s + k max(0, 1 - s) of its color s and k = 1 - A, bounded as max(s, k + s (1 - k)): equal
    # for k in [0, 1], above it elsewhere, of s once, so tight for a constant k, where its parts bounded apart lose that
    # it absorbs what it does not scatter, twice its extinction for a varying color absorbing nothing
    match absorption:
        case ('SUBTRACT', 1, ('MULTIPLY', ('SUBTRACT', 1, a), ('MAXIMUM', 0, ('SUBTRACT', 1, s)))):
            extinction = 'MAXIMUM', s, ('ADD', ('SUBTRACT', 1, a), ('MULTIPLY', s, a))
    absorption, density, scatter, glow = (fold(part) for part in (absorption, density, scatter, glow))
    if 'CELL' not in boxes and not any(isinstance(part, tuple) for part in (absorption, density, scatter)) and \
            not nonzero(glow): return 0.0
    box = bounds(('MULTIPLY', fold(extinction), density), boxes, {})
    if not all(numpy.isfinite(v).all() for v in box): raise ValueError('Flex: the volume of material '
        f"'{material.name}' has no largest density to track it under{limitless(material, boxes)}")
    # An extinction bounded to one gray value is the medium's own, constant, proven so by the bound's conservatism: the
    # renderer, told so by its sign, draws free flights from it exactly
    whole = boxes.get('WHOLE', boxes['POSITION'])  # A cell's: its volume's whole box
    glow_box = bounds(glow, boxes, {}) if nonzero(glow) else None
    least = numpy.where(((glow_box[0] != 0) | (glow_box[1] != 0)).any(-1), GLOW_COLLISIONS / numpy.linalg.norm(whole[1]
        - whole[0]), 0.0) if glow_box is not None else 0.0
    low, high = numpy.broadcast_arrays(*box)  # Of one box, or a row each of many cells' (majorant_cells())
    exact = (low == high).all(-1) & (high == high[..., :1]).all(-1) & (high[..., 0] > 0)
    kinds = numpy.where(exact, -high[..., 0], numpy.maximum(high.max(-1), least))
    return float(kinds) if kinds.ndim == 0 else kinds

# Of a varying volume's materials over its box (as medium() takes it) and its object's matrix: the largest extinction
# in each of MAJORANT_CELLS^3 cells of its generated box, x fastest, after that box's corners and their count per axis,
# which the renderer tracks its volume under cell by cell; each cell's world box that of its corners, its emission's
# least collisions the whole's. By twice as many per axis where these save tries of a collision enough for what they
# add: a ray's mean way through a box of sides a, b, c is 4 V / S = 2 / (1 / a + 1 / b + 1 / c), on which it walks
# as many cells as an axis has, and tries as many collisions as its cells' mean bound times that way
MAJORANT_CELLS, CELL_TRIES = 16, 1 / 64  # The latter: what a cell more has to save
def majorant_cells(materials, boxes, matrix, count=None):
    n, (olow, ohigh), (glow, ghigh) = 2 * MAJORANT_CELLS, boxes['OBJECT'], boxes['GENERATED']
    matrix = numpy.array(matrix)
    at = numpy.indices((n, n, n))[::-1].transpose(1, 2, 3, 0)  # Each cell's boxes, (z, y, x, 3), x fastest
    (low, high), generated = (tuple(least + k / n * (most - least) for k in (at, at + 1)) for least, most in (
        (olow, ohigh), (glow, ghigh)))
    # Exact affine box of matrix[:3, :3] @ p + matrix[:3, 3] over [low, high]: center +- |A| @ half
    a, t = matrix[:3, :3].T, matrix[:3, 3]
    wc, wh = 0.5 * (low + high) @ a + t, 0.5 * (high - low) @ numpy.abs(a)
    cell = {'POSITION': (wc - wh, wc + wh), 'OBJECT': (low, high), 'CELL': True, 'GENERATED': generated,
        'WHOLE': boxes['POSITION']}
    # Every cell's at once, each material's expressions folded and bounded once over the grid
    cells = numpy.max([numpy.broadcast_to(numpy.abs(medium(m, cell)), (n, n, n)).ravel() for m in materials], 0)
    coarse = cells.reshape((MAJORANT_CELLS, 2) * 3).max((1, 3, 5)).ravel()
    way = 2 / (1 / numpy.maximum(numpy.linalg.norm(matrix[:3, :3], axis=0) * (ohigh - olow), 1e-9)).sum()
    if count == MAJORANT_CELLS or count is None and (coarse.mean() - cells.mean()) * way <= CELL_TRIES * \
            MAJORANT_CELLS: n, cells = MAJORANT_CELLS, coarse
    return numpy.concatenate((glow, ghigh, (n,), cells)).astype('f')

ANALYTIC_FLOATS = 20  # Trailing descriptor on cells when cells[6] < 0 for exact 1D/cylindrical analytic media
ANALYTIC_SPACES = {'POSITION': 0, 'OBJECT': 1, 'GENERATED': 2}

# Prove from folded volume AST (never by material name) that extinction/scatter/phase are constant, glow is zero, no
# animated nodes exist, and density is scale * exact 1D clamped-power or smoothstep/smootherstep ramp(s) with optional
# perpendicular cylinder envelope; return immutable 20-float descriptor or None
def analytic_medium(materials):
    if not materials: return None
    scalar = lambda e: None if isinstance(e, tuple) else (float(v[0]) if numpy.isfinite(
        v := triple(numpy.asarray(e, 'd'))).all() and v[0] == v[1] == v[2] else None)
    def match_affine(e):
        match e:
            case ('DOT_PRODUCT', p, vec) | ('DOT_PRODUCT', vec, p) if not isinstance(vec, tuple):
                v = triple(numpy.asarray(vec, 'd'))
                nz = [k for k in range(3) if v[k] != 0]
                if len(nz) != 1 or not numpy.isfinite(v).all(): return None
                k, a = nz[0], float(v[nz[0]])
                if isinstance(p, tuple) and len(p) == 1 and p[0] in ANALYTIC_SPACES:
                    return ANALYTIC_SPACES[p[0]], k, a, 0.0
                match p:
                    case ('SUBTRACT', (src,), c) if src in ANALYTIC_SPACES and not isinstance(c, tuple):
                        cv = triple(numpy.asarray(c, 'd'))
                        return (ANALYTIC_SPACES[src], k, a, -a * float(cv[k])) if numpy.isfinite(cv).all() else None
                    case ('ADD', (src,), c) | ('ADD', c, (src,)) if src in ANALYTIC_SPACES and not isinstance(c, tuple):
                        cv = triple(numpy.asarray(c, 'd'))
                        return (ANALYTIC_SPACES[src], k, a, a * float(cv[k])) if numpy.isfinite(cv).all() else None
            case ('ADD', x, c) | ('ADD', c, x) if (s := scalar(c)) is not None:
                return (r[0], r[1], r[2], r[3] + s) if (r := match_affine(x)) else None
            case ('SUBTRACT', x, c) if (s := scalar(c)) is not None:
                return (r[0], r[1], r[2], r[3] - s) if (r := match_affine(x)) else None
            case ('SUBTRACT', c, x) if (s := scalar(c)) is not None:
                return (r[0], r[1], -r[2], s - r[3]) if (r := match_affine(x)) else None
            case ('MULTIPLY', x, c) | ('MULTIPLY', c, x) if (s := scalar(c)) is not None and s != 0:
                return (r[0], r[1], r[2] * s, r[3] * s) if (r := match_affine(x)) else None
            case ('DIVIDE', x, c) if (s := scalar(c)) is not None and s != 0:
                return (r[0], r[1], r[2] / s, r[3] / s) if (r := match_affine(x)) else None
            case ('MULTIPLY_ADD', x, c, d) if (sc := scalar(c)) is not None and sc != 0 and (sd := scalar(d)) is not None:
                return (r[0], r[1], r[2] * sc, r[3] * sc + sd) if (r := match_affine(x)) else None
        return None
    def match_radial(e):
        match e:
            case ('POWER', ('DOT_PRODUCT', a, b), half) if expression_key(a) == expression_key(b) and alike(half, 0.5):
                match a:
                    case ('MULTIPLY', diff, mask) | ('MULTIPLY', mask, diff) if not isinstance(mask, tuple):
                        mv = triple(numpy.asarray(mask, 'd'))
                        zs, os_ = [k for k in range(3) if mv[k] == 0], [k for k in range(3) if mv[k] == 1]
                        if len(zs) != 1 or len(os_) != 2: return None
                        axis, a_i, b_i = zs[0], (zs[0] + 1) % 3, (zs[0] + 2) % 3
                        if isinstance(diff, tuple) and len(diff) == 1 and diff[0] in ANALYTIC_SPACES:
                            return ANALYTIC_SPACES[diff[0]], axis, 0.0, 0.0, 1.0, 0.0
                        match diff:
                            case ('SUBTRACT', (src,), c) if src in ANALYTIC_SPACES and not isinstance(c, tuple):
                                cv = triple(numpy.asarray(c, 'd'))
                                return (ANALYTIC_SPACES[src], axis, float(cv[a_i]), float(cv[b_i]), 1.0, 0.0) \
                                    if numpy.isfinite(cv).all() else None
                            case ('ADD', (src,), c) | ('ADD', c, (src,)) if src in ANALYTIC_SPACES and not isinstance(c, tuple):
                                cv = triple(numpy.asarray(c, 'd'))
                                return (ANALYTIC_SPACES[src], axis, -float(cv[a_i]), -float(cv[b_i]), 1.0, 0.0) \
                                    if numpy.isfinite(cv).all() else None
            case ('ADD', x, c) | ('ADD', c, x) if (s := scalar(c)) is not None:
                return (*r[:5], r[5] + s) if (r := match_radial(x)) else None
            case ('SUBTRACT', x, c) if (s := scalar(c)) is not None:
                return (*r[:5], r[5] - s) if (r := match_radial(x)) else None
            case ('MULTIPLY', x, c) | ('MULTIPLY', c, x) if (s := scalar(c)) is not None and s != 0:
                return (*r[:4], r[4] * s, r[5] * s) if (r := match_radial(x)) else None
            case ('DIVIDE', x, c) if (s := scalar(c)) is not None and s != 0:
                return (*r[:4], r[4] / s, r[5] / s) if (r := match_radial(x)) else None
        return None
    def match_clamped(e):
        match e:
            case ('SUBTRACT', o1, ('MAXIMUM', z1, ('SUBTRACT', o2, ('MAXIMUM', z2, x)))) if not any(isinstance(v, tuple)
                    for v in (o1, z1, o2, z2)) and alike(o1, 1) and alike(z1, 0) and alike(o2, 1) and alike(z2, 0):
                return x, 0.0, 1.0
            case ('MINIMUM', ('MAXIMUM', x, lo), hi) | ('MINIMUM', hi, ('MAXIMUM', x, lo)) | (
                    'MINIMUM', ('MAXIMUM', lo, x), hi) | ('MINIMUM', hi, ('MAXIMUM', lo, x)) | (
                    'MAXIMUM', ('MINIMUM', x, hi), lo) | ('MAXIMUM', lo, ('MINIMUM', x, hi)) | (
                    'MAXIMUM', ('MINIMUM', hi, x), lo) | ('MAXIMUM', lo, ('MINIMUM', hi, x)):
                lo_s, hi_s = scalar(lo), scalar(hi)
                if lo_s is not None and hi_s is not None and lo_s < hi_s: return x, lo_s, hi_s
        return None
    flat = lambda x: flat(x[1]) + flat(x[2]) if isinstance(x, tuple) and x[0] == 'MULTIPLY' else [x]
    def match_smooth_poly(e):
        fs = flat(e)
        ks = [expression_key(x) for x in fs]
        if len(fs) == 3:
            for i, f in enumerate(fs):
                match f:
                    case ('SUBTRACT', c, ('MULTIPLY', u, d)) if not any(isinstance(v, tuple) for v in (c, d)) and \
                            alike(c, 3) and alike(d, 2) and (ku := expression_key(u)) is not None and \
                            all(ks[j] == ku for j in range(3) if j != i): return 3, u
        if len(fs) == 4:
            for i, f in enumerate(fs):
                match f:
                    case ('ADD', ('MULTIPLY', u, ('SUBTRACT', ('MULTIPLY', v, c), d)), k10) if not any(isinstance(x, tuple)
                            for x in (c, d, k10)) and alike(c, 6) and alike(d, 15) and alike(k10, 10) and \
                            (ku := expression_key(u)) is not None and ku == expression_key(v) and \
                            all(ks[j] == ku for j in range(4) if j != i): return 5, u
        return None
    def parse_factor(f):
        match f:
            case ('MAXIMUM', g, z) | ('MAXIMUM', z, g) if scalar(z) == 0.0: f = g
        inner = cl[0] if (cl := match_clamped(f)) is not None and cl[1] <= 0.0 and cl[2] >= 1.0 else f
        flipped, poly_e = False, inner
        match inner:
            case ('SUBTRACT', one, p) if not isinstance(one, tuple) and alike(one, 1): flipped, poly_e = True, p
            case ('ADD', one, ('MULTIPLY', p, m1)) | ('ADD', ('MULTIPLY', p, m1), one) | (
                    'ADD', one, ('MULTIPLY', m1, p)) | ('ADD', ('MULTIPLY', m1, p), one) if not any(
                    isinstance(v, tuple) for v in (one, m1)) and alike(one, 1) and alike(m1, -1): flipped, poly_e = True, p
        if (sp := match_smooth_poly(poly_e)) is not None:
            k, u_expr = sp
            if (ucl := match_clamped(u_expr)) is None or ucl[1] != 0.0 or ucl[2] != 1.0: return None
            if (aff := match_affine(ucl[0])) is not None:
                space, axis, a, b = aff
                if a < 0: a, b, flipped = -a, 1.0 - b, not flipped
                return ('ramp', space, axis, k, flipped, -b / a, (1.0 - b) / a)
            if flipped and (rad := match_radial(ucl[0])) is not None:
                space, axis, ca, cb, a, b = rad
                if a > 0 and -b / a >= 0: return ('rad', space, axis, k, ca, cb, -b / a, (1.0 - b) / a)
            return None
        pow_e, p_exp = f, 1.0
        if isinstance(f, tuple) and f[0] == 'POWER':
            if (pe := scalar(f[2])) is None or pe < 0: return None
            pow_e, p_exp = f[1], pe
        if (cl := match_clamped(pow_e)) is not None and cl[1] >= 0.0 and (aff := match_affine(cl[0])) is not None:
            return ('pow', aff[0], aff[1], aff[2], aff[3], cl[1], cl[2], p_exp)
        return None
    descs = []
    for material in materials:
        raw, phase_raw = MEDIA.get(media_key(material)), MEDIA_PHASE.get(media_key(material))
        if raw is None or phase_raw is None or any(e[0] == 'ANIMATED' for e in walked((*raw, phase_raw))): return None
        absorption, density, scatter, glow = (fold(part) for part in raw)
        phase_s = scalar(fold(phase_raw))
        if nonzero(glow) or phase_s is None or isinstance(absorption, tuple) or isinstance(scatter, tuple) or \
                not isinstance(density, tuple): return None
        abs_c, sca_c = triple(numpy.asarray(absorption, 'd')), triple(numpy.asarray(scatter, 'd'))
        if not (numpy.isfinite(abs_c).all() and numpy.isfinite(sca_c).all()): return None
        scale, parsed = 1.0, []
        for f in flat(density):
            if (s := scalar(f)) is not None: scale *= s
            elif (pf := parse_factor(f)) is not None: parsed.append(pf)
            else: return None
        if not parsed or scale <= 0: return None
        space, axis = parsed[0][1], parsed[0][2]
        if any(p[1] != space or p[2] != axis for p in parsed): return None
        pows, ramps, rads = ([p for p in parsed if p[0] == k] for k in ('pow', 'ramp', 'rad'))
        if len(rads) > 1 or (pows and ramps): return None
        if pows:
            if any(p[:7] != pows[0][:7] for p in pows[1:]): return None
            _, _, _, a, b, lo, hi, _ = pows[0]
            axial_kind, ax = 1, (a, b, lo, hi, sum(p[7] for p in pows), 0.0)
        elif ramps:
            if len({r[3] for r in ramps}) != 1: return None
            rising, falling = [r for r in ramps if not r[4]], [r for r in ramps if r[4]]
            if len(rising) > 1 or len(falling) > 1: return None
            u0, u1 = (rising[0][5], rising[0][6]) if rising else (-1e30, -1e30)
            u2, u3 = (falling[0][5], falling[0][6]) if falling else (1e30, 1e30)
            if u1 > u2: return None
            axial_kind, ax = (2 if ramps[0][3] == 3 else 3), (u0, u1, u2, u3, 0.0, 0.0)
        else: axial_kind, ax = 2, (-1e30, -1e30, 1e30, 1e30, 0.0, 0.0)
        rad_kind, rd = (1 if rads[0][3] == 3 else 2, rads[0][4:8]) if rads else (0, (0.0, 0.0, -1.0, -1.0))
        sigma_s, sigma_t = sca_c * scale, (sca_c + 1.0 - abs_c) * scale
        if (sigma_s < 0).any() or (sigma_t < 0).any() or not (sigma_t > 0).any(): return None
        flags = axis | (space << 2) | (axial_kind << 4) | (rad_kind << 7)
        descs.append(numpy.array((*sigma_t, *sigma_s, phase_s, float(flags), *ax, *rd, float(sigma_t.max()), 0.0), 'f'))
    return descs[0] if all(numpy.array_equal(d, descs[0]) for d in descs[1:]) else None

# Of the materials filling a volume, over its boxes and by its object's matrix: its largest extinction as medium() has
# it, and its majorant cells, where it varies or stands alone
def bounded(materials, boxes, matrix, alone=False, count=None):
    kinds = [medium(material, boxes) for material in materials]
    if any(kinds):  # One varying, all are tracked under one bound: the constant ones' in it, as in cells
        kinds = [kind or medium(m, {**boxes, 'CELL': True}) for kind, m in zip(kinds, materials)]
    exact = kinds and kinds[0] < 0 and kinds.count(kinds[0]) == len(kinds)  # As all its volumes are, alike
    kind = kinds[0] if exact else max([0, *map(abs, kinds)])
    if kind > 0:
        cells = majorant_cells(materials, boxes, matrix, count)
        if (desc := analytic_medium(materials)) is not None:
            cells = numpy.concatenate((cells[:6], (-cells[6],), cells[7:], desc)).astype('f')
        return kind, cells
    # A constant volume alone: its box's cells alike, which bound where it adds
    n = count or MAJORANT_CELLS
    return kind, numpy.concatenate((*boxes['GENERATED'], (n,), numpy.full(n ** 3, abs(kind))), dtype='f') \
        if alone else None

# Whether a volume of a new bound is tracked rightly under the one it was piped with: where neither varies or one is
# drawn exactly, the same alone; else where it has as many cells and none reaches past its own, and not so far below
# that it slows the walk
BOUND_SLACK = 4
def holds_bound(new, piped):
    (kind, cells), (most, walls) = new, piped
    if min(kind, most) <= 0: return kind == most
    if not (most <= BOUND_SLACK * kind and kind <= most and len(cells) == len(walls) and cells[6] == walls[6]):
        return False
    end = 7 + abs(int(cells[6])) ** 3
    return bool((cells[:end] <= walls[:end]).all() and numpy.array_equal(cells[end:], walls[end:]))

def same_majorant(new, piped):  # Whether new bound fits in place of piped's sign class and majorant cell buffer
    (kind, cells), (most, walls) = new, piped
    return (kind > 0) == (most > 0) and (kind == 0) == (most == 0) and (cells is None) == (walls is None) \
        and (cells is None or len(cells) == len(walls) and cells[6] == walls[6])

def same_grids(new_map, old_map, textures, replaced=(), values=False):  # Whether grids fit in place (and match values)
    return old_map is not None and new_map.keys() == old_map.keys() and all(len(new_map[k]) == len(old_map[k])
        and all((old_g in textures or old_g in replaced) and -(-len(new_g.values) // 8) == -(-len(old_g.values) // 8)
        and (not values or new_g.size == old_g.size and numpy.array_equal(new_g.values, old_g.values))
        for old_g, new_g in zip(old_map[k], new_map[k])) for k in old_map)

# The box a world's fog of an extinction fills about the scene's, low to high: of the ends of rays out of that, along
# each axis, a little aside of it, as a fog may vary by height, and over the sphere, whose steps each are a tenth longer
# than the last, the fog of one the middle of its bounds there
def fog_box(extinction, low, high):
    axes = numpy.concatenate((numpy.eye(3), -numpy.eye(3)))
    rays = numpy.concatenate(((axes[:, None, None] + numpy.multiply.outer((0, 0.01, 0.03, 0.1, 0.3), axes)).reshape(-1,
        3), SPHERE))
    rays /= numpy.linalg.norm(rays, axis=1, keepdims=True)
    starts = (low + high) / 2 + rays * numpy.min((high - low) / 2 / numpy.maximum(abs(rays), 1e-9), 1, keepdims=True)
    steps = numpy.append(0, numpy.geomspace(FOG_FAR / 2 ** 40, FOG_FAR, 291))
    points = starts[:, None] + rays[:, None] * steps[:, None]
    ends = numpy.sort((points[:, :-1], points[:, 1:]), 0).reshape(2, -1, 3)
    fog = bounds(extinction, dict.fromkeys(('POSITION', 'OBJECT', 'GENERATED'), ends), {})
    width = numpy.diff(steps)[:, None]
    least, most = (numpy.clip(numpy.broadcast_to(v, ends[0].shape).reshape(len(rays), -1, 3), 0,
        2 * FOG_DEPTHS / width) * width for v in fog)
    done = numpy.cumsum((least + most) / 2, 1) >= FOG_DEPTHS
    most[numpy.cumsum(done, 1) > 1] = 0  # Past its end
    count = (numpy.cumsum(most[:, ::-1], 1)[:, ::-1] > FOG_LEAST).sum(1).max(1)
    reached = points[numpy.arange(len(rays)), count]
    return numpy.minimum(low, reached.min(0)), numpy.maximum(high, reached.max(0))

BAKE_TOLERANCE = 2 ** -9  # Most a bake over UV space strays from shading live: a fifth of its test's seed floor (0.011)

def laid(held, width, height):  # Texels as the export holds them, by row and column
    return (held.view('u1') if height >> 26 & 1 else held)[:width * (height & 0xFFFFFF) * 4].reshape(height & 0xFFFFFF,
        width, 4)

def texels_of(source, cache):  # An image's or table's texels as the export holds them (read alone in an update,
    # cache[None] None), and what filters texels taken of them as the renderer: linear, associated; once an image
    if (key := source.image if source.type in ('TEX_IMAGE', 'TEX_ENVIRONMENT') else source) not in cache:
        first, width, height, _ = texture(source, *(stores := cache[None] or ({}, [])))
        held = stores[1][numpy.searchsorted(numpy.cumsum([*map(len, stores[1])]) // 4, first, 'right')]
        scale = numpy.float32(1 / 255) if height >> 26 & 1 else 1
        # RGBA8 as k / 255; from sRGB, a packed image's alone, each level decoded once and looked up
        linear = decode(numpy.arange(256, dtype='u1') * scale).__getitem__ if height >> 29 & 1 else lambda c: c * scale
        filtered = lambda c: numpy.concatenate((linear(c[..., :3]), c[..., 3:] * scale), -1)
        cache[key] = laid(held, width, height), filtered
    return cache[key]

ROWS = ('RGB_TO_HSV', 'HSV_TO_RGB', 'RGB_TO_HSL', 'HSL_TO_RGB', 'EQUIRECTANGULAR', 'MIRROR_BALL')  # Steps of one vector
def shaded(expression, uv, cache, memo):  # Values, as shaded, of math and linear reads of the UV at rows of UVs
    if not isinstance(expression, tuple): return numpy.broadcast_to(triple(expression), (len(uv), 3))
    if id(expression) not in memo:
        name, *operands = expression
        if name == 'UV': value = numpy.column_stack((uv, numpy.zeros(len(uv))))
        elif name == 'UNASSOCIATE': value = shaded(operands[0], uv, cache, memo)  # As emit() reads it unweighed
        elif name in READS:
            source = operands[-1].node if isinstance(operands[-1], ImageRead) else operands[-1]
            texels, filtered = texels_of(source, cache)
            x, y = (shaded(operands[0], uv, cache, memo)[:, :2] * texels.shape[1::-1] - 0.5).T
            i, j = numpy.floor(x).astype(int), numpy.floor(y).astype(int)
            # Repeated, mirrored over the image and its reflection as the GPU reads it, or extended
            extension = getattr(source, 'extension', 'REPEAT')
            at = lambda k, n: k % n if extension == 'REPEAT' else numpy.minimum(k % (2 * n), 2 * n - 1 - k % (2 * n)) \
                if extension == 'MIRROR' else numpy.clip(k, 0, n - 1)
            c = [filtered(texels[at(j + k // 2, texels.shape[0]), at(i + k % 2, texels.shape[1])]) for k in range(4)]
            x, y = (x - i)[:, None], (y - j)[:, None]
            value = blended(c, x, y)
            value = value[:, 3:] if name.startswith('ALPHA') else value[:, :3]
        else:
            parts = [shaded(part, uv, cache, memo) if isinstance(part, tuple) else triple(part)[None]
                for part in operands]
            value = OPS[name](*parts) if name not in ROWS[2:] else [OPS[name](*row) for row in zip(
                *numpy.broadcast_arrays(*parts))]
        value = numpy.asarray(value, 'f8')
        memo[id(expression)] = value if value.shape == (len(uv), 3) else numpy.broadcast_to(value, (len(uv), 3))
    return memo[id(expression)]

def sampled(expression, uv, cache):  # As shaded(), each part once at the same rows whichever units of a cut it is in
    return shaded(expression, uv, cache, cache['values'].setdefault(uv.tobytes(), {}))

def blended(c, x, y): return (c[0] * (1 - x) + c[1] * x) * (1 - y) + (c[2] * (1 - x) + c[3] * x) * y

def strays(expression, low, span, sizes, cache):  # Per size of texels a bake over the domain may take, whether it,
    qs = [numpy.random.default_rng(0).random((64, 2)) * size - 0.5 for size in sizes]  # read back linearly, strays
    points = [low + numpy.concatenate([numpy.floor(q) + (k % 2, k // 2) + 0.5 for k in range(4)] + [q + 0.5]) / size
        * span for q, size in zip(qs, sizes)]  # past BAKE_TOLERANCE from shading live, at 64 points: around each the
    c = sampled(expression, numpy.concatenate(points), cache).reshape(len(sizes), 5, 64, 3)  # texels baked; of all
    xys = [(q - numpy.floor(q)).T[..., None] for q in qs]  # sizes in one evaluation
    return [(abs(blended(c, x, y) - c[4]) > BAKE_TOLERANCE)
        .any() for c, (x, y) in zip(c, xys)]

def steepest(texels):  # Of an image, in its own UV, four points about each of 32 corners amid four texels: the
    # steepest, by the channel its four are farthest apart in, of the 16 blocks of 16 x 16 that have the steepest, and
    # of 16 others
    steep, at = [], []
    for j in range(0, max(len(texels) - 1, 1), 256):  # In rows of blocks, how steep and where
        v = 0
        for c in numpy.ascontiguousarray(texels[j:j + 257].transpose(2, 0, 1)):  # A channel in one run, for speed
            high, low = (f(c[:, 1:], c[:, :-1]) for f in (numpy.maximum, numpy.minimum))
            v = numpy.maximum(v, numpy.maximum(high[1:], high[:-1]) - numpy.minimum(low[1:], low[:-1]))
        v = numpy.pad(v, [(0, -n % 16 if n else 16) for n in v.shape])
        v = v.reshape(len(v) // 16, 16, -1, 16).swapaxes(1, 2)
        across, v = v.shape[1], v.reshape(-1, 256)
        k, n = v.argmax(1), numpy.arange(len(v))
        steep.append(v[n, k]), at.append(numpy.stack((n % across * 16 + k % 16, j + n // across * 16 + k // 16), 1) + 1)
    order = numpy.argsort(-numpy.concatenate(steep).astype('f4'), kind='stable')
    order = numpy.r_[order[:16], numpy.random.default_rng(0).permutation(order[16:])[:16]]
    about = (0, 0), (0.25, 0.25), (-0.25, -0.25), (0.25, -0.25)
    return (numpy.concatenate(at)[order, None] + about).reshape(-1, 2) / texels.shape[1::-1]

def torn(expression, low, span, size, reads, lattice, cache):  # Whether a bake of the size over the domain, read back
    # linearly, strays by what one sees, 8 BAKE_TOLERANCE, from shading live where an image it reads is steepest, as a
    # small mark or a cut lies between few texels: around each point the texels baked. The seam of a gradient of the UV
    # alone, which no image tells of, and a mark in an image of one row or column aren't looked for
    uv = []
    for e in {e[-1].node.image: e for e in reads}.values():
        _, _, o, s, *_ = lattice if lattice[3] is not None else image_lattice(e, cache)
        if s is None: continue
        if (key := ('steepest', file := decoded(e[-1].node.image))) not in cache:
            cache[key] = file.steepest.result() if isinstance(file, File) else steepest(texels_of(e[-1].node, cache)[0])
        uv.append((cache[key] - o) / s)
    if not uv: return False
    q = ((uv := numpy.concatenate(uv)) - low) / span * size - 0.5
    x, y = (q - numpy.floor(q)).T[..., None]
    c = sampled(expression, numpy.concatenate([low + (numpy.floor(q) + (k % 2, k // 2) + 0.5) / size * span for k in
        range(4)] + [uv]), cache).reshape(5, -1, 3)
    return (abs(blended(c, x, y) - c[4]) > 8 * BAKE_TOLERANCE).any()

def image_lattice(expression, cache):  # Of a unit of the UV alone, what uv_domain() takes of it whatever its UVs:
    # whether it has noise, and of the image lattice its reads share its origin and step in the UV, texels a UV and
    # whether it repeats with the UV, else None for those; None where noise and reads mix
    reads, noise, memo = [], [], {}
    def walk(e):
        if isinstance(e, tuple) and id(e) not in memo:
            memo[id(e)] = (reads if e[0] in READS and isinstance(e[-1], ImageRead) else noise if e[0] == 'NOISE'
                else []).append(e) or [*map(walk, e[1:])]
    if walk(expression) or reads and noise: return None
    p = (point := reads and reads[0][1]) and sampled(point, numpy.array(((0, 0), (1, 0), (0, 1))), cache)  # At 3 UVs
    o, s = point and p[0, :2], point and numpy.array((p[1, 0], p[2, 1])) - p[0, :2]
    if not (point and s.all() and len({(tuple(decoded(r[-1].node.image).size), expression_key(r[1])) for r in reads})
            == 1):
        return reads, noise, None, None, None, False
    base = abs(s) * decoded(reads[0][-1].node.image).size  # Texels a UV; repeating with the UV where shading shows it
    q = numpy.random.default_rng(1).random((8, 2))
    return reads, noise, o, s, base, (base == numpy.round(base)).all() and all(numpy.allclose(sampled(expression, q,
        cache), sampled(expression, q + d, cache)) for d in numpy.eye(2))

def uv_domain(expression, uvs, need, cache, keys):  # Of a unit of the UV alone: the low corner, span and texels of
    # the domain its bake covers, and whether it repeats there; aligned, with an odd count of samples a texel, to the
    # texels of the image lattice its reads share, so their filtering's kinks are samples, and as fine as keeps it
    # within BAKE_TOLERANCE of shading live, measured at points of it (noise alone: eight samples per period); None
    # where 4K can't, or noise and reads mix, which can't be measured here; empty where torn(), its parts still baked
    key = 'odd', expression_key(expression, keys)  # Its samples a texel, as measured for another object of it
    if (key, 'lattice') not in cache: cache[key, 'lattice'] = image_lattice(expression, cache)  # Once an export
    if cache[key, 'lattice'] is None: return None
    reads, noise, o, s, base, repeat = lattice = cache[key, 'lattice']
    low, high = (numpy.array((f(uvs[:, 0]), f(uvs[:, 1]))) for f in (numpy.min, numpy.max))  # By column: a reduce
    span = (high - low).clip(1e-6)  # over rows of two runs one row at a time
    if base is None: base = numpy.full(2, max(64, need))
    else:
        low = -o / s + numpy.floor((low + o / s) * base) / base  # The corner of a texel at or below its UVs
        span = numpy.ones(2) if repeat else numpy.ceil((high - low) * base).clip(1) / base
    sized = lambda k: numpy.ceil((span * base).clip(max=4097) * (k or 0) - 1e-6).astype(int)  # Past 4K, however far
    tried = [] if noise or key in cache else [k for k in range(1, 9, 2) if not (sized(k) > 4096).any()]
    # As measured for another object of it over the same domain
    measured = key, low.tobytes(), span.tobytes(), tuple(tried)
    if measured not in cache:
        cache[measured] = dict(zip(tried, strays(expression, low, span, [*map(sized, tried)], cache) if tried else []))
    stray = cache[measured]
    for k in [cache[key]] if key in cache else range(1, 9, 2):
        size = sized(k)
        if k == 0: return ()
        if not k or (size > 4096).any(): return None
        if noise or key in cache or not stray[k]:
            if reads and key not in cache and torn(expression, low, span, size, reads, lattice, cache):
                cache[key] = 0
                return ()
            return cache.setdefault(key, k) and (numpy.r_[cache.setdefault((key, 'low'), low) if repeat else low, 0],
                numpy.r_[span, 1], size, repeat)  # Repeating, at the first object's corner, as it was baked there
    cache[key] = None

# A light's emission a unit away summed over its channels, as a hint takes it; reading the incoming direction, its
# mean over the sphere's directions where that folds to constants; none only where it emits none wherever, else at
# least the floor, as a light the light tree drops is never sampled
def lamp_power(emission, floor):
    over = [fold(mapped(emission, lambda e, d=d: d if e == ('INCOMING',) else None, {})) for d in SPHERE] \
        if marks(emission, 'INCOMING') else [()]
    power = numpy.sum(numpy.mean([triple(e) for e in over], 0) if not any(isinstance(e, tuple) for e in over)
        else triple(emit(emission, [], {}, [], (), {})))
    return max(power, floor) if isinstance(fold(emission), tuple) else power

# A light's expression, its transforms between object and world, modes 0 to 5, by the light's matrix as constants
def axed(expression, matrix, memo):
    def change(e):
        if e[0] != 'TRANSFORM' or e[2] >= 6: return None
        v, mode, m, t = axed(e[1], matrix, memo), e[2], numpy.array(matrix.to_3x3()), numpy.array(matrix.translation)
        if mode == 3: v = 'SUBTRACT', v, t
        v = vector(*(('DOT_PRODUCT', v, row) for row in (m.T if mode == 5 else m if mode < 2 else numpy.linalg.inv(m).T
            if mode == 2 else numpy.linalg.inv(m))))
        return normalize(v) if mode in (2, 5) else ('ADD', v, t) if mode == 0 else v
    return mapped(expression, change, memo)

# What a lamp's nodes read of the place its light comes from, as Cycles': its point in its object's space, the normal of
# an area light's face, of a ball or toward the point lit, and its UV, where a picture lies: over an area light's face,
# a spot's cone, a sun's disc or around a point light; a sun's point is the unit direction it shines along
def lamp_place(light, matrix, ball):
    aim, away = (vector(*(('DOT_PRODUCT', v, numpy.array(row)) for row in matrix.inverted_safe().to_3x3()))
        for v in (('INCOMING',), ('SUBTRACT', ('POSITION',), numpy.array(matrix.translation))))
    z = numpy.array(matrix.to_3x3().col[2].normalized())
    own = numpy.eye(3)
    if light.type == 'AREA':
        size = light.size, light.size_y if light.shape in {'RECTANGLE', 'ELLIPSE'} else light.size, 1
        uv = clamp(('ADD', 0.5, ('DIVIDE', away, numpy.array(size))))
    elif light.type == 'POINT':
        x, y, up = (('DOT_PRODUCT', normalize(away if ball else aim), axis) for axis in own)
        uv = vector(('ADD', 0.5, ('DIVIDE', ('ARCTAN2', x, y), -2 * math.pi)), ('SUBTRACT', 1, ('DIVIDE',
            ('ARCCOSINE', up), math.pi)), 0)
    elif light.type == 'SUN' and not light.angle: uv = 0.5  # A parallel sun shines its picture's middle, as Blender's
    else:
        uv = 'ADD', 0.5, ('DIVIDE', aim, ('MULTIPLY', ('DOT_PRODUCT', aim, own[2]), -2 * math.tan(light.spot_size / 2))
            if light.type == 'SPOT' else ('MULTIPLY', length(('SUBTRACT', z, ('INCOMING',))),
            -2 * math.sin(max(light.angle, SUN_MIN_ANGLE) / 4)))
    return {'UV': ('MULTIPLY', uv, own[0] + own[1]), 'OBJECT': away, 'GENERATED': away, 'NORMAL': -z
        if light.type == 'AREA' else normalize(('SUBTRACT', ('POSITION',), numpy.array(matrix.translation)))
        if ball and light.type != 'SUN' else ('INCOMING',)}

def mapped(expression, change, memo):  # The expression, or a surface, its parts changed where change gives a value
    if isinstance(expression, list): return [mapped(part, change, memo) for part in expression]  # (not None), each
    if not isinstance(expression, tuple): return expression  # shared part once and shared still
    if id(expression) not in memo:
        if (changed := change(expression)) is not None: memo[id(expression)] = changed
        elif isinstance(expression, Animated): memo[id(expression)] = expression
        else: memo[id(expression)] = expression[0], *(mapped(part, change, memo) for part in expression[1:])
    return memo[id(expression)]

def moved_to(expression, point, memo, leaf='UV'):  # The expression, or a surface, with its UV (or another leaf) at the
    return mapped(expression, lambda e: point if e[0] == leaf else None, memo)  # point

def met(expression, shadow):  # The expression, or a surface, as shadow rays read it, or with 0 as all others do
    return fold(mapped(expression, lambda e: shadow if e[0] == 'LIGHT_PATH' and e[1] == 1 else None, {}))

def alpha_reads(expression, seen=None):  # Image samples whose alpha contributes to the resolved surface, each part
    seen = set() if seen is None else seen  # shared entered once
    if id(expression) in seen: return
    seen.add(id(expression))
    if isinstance(expression, list):
        for part in expression: yield from alpha_reads(part, seen)
    elif isinstance(expression, tuple):
        name, *operands = expression
        if name in ('ALPHA', 'ALPHA_LINEAR', 'ALPHA_CUBIC') and isinstance(operands[-1], ImageRead):
            yield operands[-1].key
        for part in operands[:1] if name == 'UNASSOCIATE' else operands: yield from alpha_reads(part, seen)

def differentiated(expression, seen=None, height=False):  # Images read in a Bump's heights, which it differentiates
    seen = set() if seen is None else seen
    if (id(expression), height) in seen: return
    seen.add((id(expression), height))
    if isinstance(expression, ImageRead) and height: yield expression.node.image
    elif isinstance(expression, (list, tuple)):
        bump = isinstance(expression, tuple) and expression[0] == 'BUMP'
        for k, part in enumerate(expression): yield from differentiated(part, seen, height or bump and 2 <= k <= 4)

def mark_unfiltered(expression, memo):  # Copies an expression with its image reads marked at level 0
    if isinstance(expression, ImageRead):
        if getattr(expression, 'unfiltered', False): return expression
        if id(expression) not in memo:
            copy = object.__new__(ImageRead)
            copy.node, copy.key, copy.unfiltered = expression.node, expression.key, True
            memo[id(expression)] = copy
        return memo[id(expression)]
    if not isinstance(expression, (list, tuple)): return expression
    if id(expression) not in memo:
        parts = [mark_unfiltered(part, memo) for part in expression]
        memo[id(expression)] = type(expression)(parts) if any(a is not b for a, b in zip(parts, expression)) else expression
    return memo[id(expression)]

# Appends the steps of an expression to ops, operands first, a surface's seven before an end; returns its value under
# textures of their mean. Without slots it counts in uses each expression met at the point it is read at, a height
# shifted by a bump read at its shift, entering none twice; with them those met again are kept in a slot and loaded.
def marks(expression, name):  # Whether the expression holds an operation of the name
    return isinstance(expression, tuple) and (expression[0] == name or any(marks(x, name) for x in expression[1:]))

NOISE3_AXES = tuple(numpy.array(axis, 'f') for axis in ((1, 0, 0), (0, 1, 0), (0, 0, 1)))
MOVED_BUMP = set(MOVED) | {'BUMP'}
def lower_bump_noise3(surface):  # Fuse 3-point BUMP 3D fBm (type 0) triples bottom-up into NOISE3 and share shift-0 reads
    is_fbm3d = lambda e: isinstance(e, tuple) and e[0] == 'NOISE' and len(e) == 5 and not isinstance(e[3], tuple) \
        and not isinstance(e[4], tuple) and int(triple(e[4])[1]) == 3 and int(triple(e[3])[2]) == 0
    moves_memo, noise_memo, replacements = {}, {}, {}
    def has_moved(e):
        if not isinstance(e, tuple): return False
        if id(e) not in moves_memo:
            moves_memo[id(e)] = False if e[0] == 'SHIFTED' else e[0] in MOVED_BUMP or any(has_moved(x) for x in e[1:])
        return moves_memo[id(e)]
    def has_fbm3d(e):
        if not isinstance(e, tuple): return False
        if id(e) not in noise_memo:
            noise_memo[id(e)] = (is_fbm3d(e) and has_moved(e[1])) or (e[0] not in ('BUMP', 'SHIFTED')
                and any(has_fbm3d(x) for x in e[1:]))
        return noise_memo[id(e)]
    def expand(e, memo):
        if not isinstance(e, tuple) or not has_moved(e): return e, e, e
        if id(e) in memo: return memo[id(e)]
        if e[0] in MOVED_BUMP:
            res = e, ('SHIFTED', ('SHIFT', 1), e), ('SHIFTED', ('SHIFT', 2), e)
        elif is_fbm3d(e):
            p0, p1, p2 = expand(e[1], memo)
            par0, par1, par2 = expand(e[2], memo)
            if expression_key(par0) == expression_key(par1) == expression_key(par2):
                n3 = 'NOISE3', p0, p1, p2, par0
                res = tuple(('DOT_PRODUCT', n3, ax) for ax in NOISE3_AXES)
                replacements.setdefault(expression_key(e), res[0])
            else:
                res = tuple(('NOISE', pk, prk, e[3], e[4]) for pk, prk in zip((p0, p1, p2), (par0, par1, par2)))
        else:
            parts = [expand(a, memo) for a in e[1:]]
            res = tuple((e[0], *(p[k] for p in parts)) for k in range(3))
        memo[id(e)] = res
        return res
    def rewrite_bumps(e, memo):
        if not isinstance(e, tuple): return e
        if id(e) in memo: return memo[id(e)]
        if isinstance(e, Animated): memo[id(e)] = e; return e
        if e[0] == 'BUMP' and len(e) == 6:
            _, norm, h, sh1, sh2, fac = e
            if (isinstance(sh1, tuple) and sh1[0] == 'SHIFTED' and sh1[1] == ('SHIFT', 1)
                    and isinstance(sh2, tuple) and sh2[0] == 'SHIFTED' and sh2[1] == ('SHIFT', 2)
                    and expression_key(h) == expression_key(sh1[2]) == expression_key(sh2[2])
                    and has_fbm3d(h) and not any(n[0] in ('LOOP', 'CARRIED') for n in walked([h]))):
                h0, h1, h2 = expand(h, {})
                res = 'BUMP', rewrite_bumps(norm, memo), h0, h1, h2, rewrite_bumps(fac, memo)
                memo[id(e)] = res
                return res
        res = e[0], *(rewrite_bumps(a, memo) for a in e[1:])
        memo[id(e)] = res
        return res
    memo = {}
    out = [rewrite_bumps(a, memo) for a in surface]
    if not replacements: return surface
    def sub_shift0(e, smemo):
        if not isinstance(e, tuple): return e
        if id(e) in smemo: return smemo[id(e)]
        if isinstance(e, Animated) or e[0] == 'SHIFTED': smemo[id(e)] = e; return e
        if is_fbm3d(e) and (rep := replacements.get(expression_key(e))) is not None:
            smemo[id(e)] = rep; return rep
        res = e[0], *(sub_shift0(a, smemo) for a in e[1:])
        smemo[id(e)] = res
        return res
    smemo = {}
    return [sub_shift0(a, smemo) for a in out]

SPILL_COSTS = {'NOISE': 300, 'NOISE3': 750, 'NOISE_EXTRA': 200, 'VORONOI': 200, 'OCCLUSION': 200, 'LOOP': 500, 'BUMP': 80,
    'GRID': 60, 'IMAGE_CUBIC': 60, 'ALPHA_CUBIC': 60, 'IMAGE': 40, 'ALPHA': 40, 'IMAGE_LINEAR': 40,
    'ALPHA_LINEAR': 40, 'SHIFTED': 40, 'LAYERED': 40, 'EQUIRECTANGULAR': 40, 'IES': 40, 'BAKED': 30}
# Keys are made once in keys, a memo of expression_key passed down, which both passes of a program share.
def emit(expression, ops, textures, texels, alphas, uses, slots=None, shift=None, keys=None, costs=None):
    keys = {} if keys is None else keys
    if isinstance(expression, list): expression = 'END', *expression
    if not isinstance(expression, tuple):
        ops.append((1, *triple(expression).astype('f').view('I')))
        return expression
    if expression[0] == 'ANIMATED' and not isinstance(expression[1], tuple):
        ops.append((1 | DYNAMIC, *triple(expression[1]).astype('f').view('I')))
        return expression[1]
    name, *operands = expression
    key = shift, expression_key(expression, keys)
    if name != 'SHIFT' and key in (uses if slots is None else slots):
        if slots is None: uses[key][0] += 1
        else: ops.append((CODES['LOAD'], slots[key], 0, 0))
        return uses[key][1]
    if name == 'UNASSOCIATE':
        return emit(('DIVIDE', *operands) if operands[1][-1].key in alphas else operands[0], ops, textures, texels,
            alphas, uses, slots, shift, keys, costs)
    before = costs[None] if costs is not None else 0
    if name in ('LOOP', 'CARRIED'):  # ('LOOP', j, n, k, k first values, k bodies): the first values carried, the bodies
        # run 1 to n times on their CARRIED values, ('CARRIED', i, tag), until carried 0's x is not 0; its value carried
        # j. Refused: n under 1, k over SLOTS, j not under k, a loop in a body (the interpreters keep one loop's state),
        # a tag another loop of the program has (its bodies' parts would be shared)
        if name == 'LOOP':
            tags = {e[2] for e in walked(operands[3 + operands[2]:]) if e[0] == 'CARRIED'}
            if operands[1] < 1 or not 0 <= operands[0] < operands[2] <= SLOTS or any(e[0] == 'LOOP' for e in walked(
                    operands[3:])) or any(keys.setdefault(('loop', tag), id(expression)) != id(expression)
                    for tag in tags):
                raise ValueError('Flex: a loop step of no run, too many or no such values, nested or of a shared tag')
            for k, part in enumerate(operands[3:]):
                emit(part, ops, textures, texels, alphas, uses, slots, shift, keys, costs)
                if k + 1 == operands[2]: ops.append((CODES['LOOP'], operands[1], operands[2], 0))
            ops.append((CODES['NEXT'], 0, operands[2], 0))
        ops.append((CODES['CARRIED'], operands[0], 0, 0))
        if slots is None: uses[key] = [1, numpy.ones(3)]
        elif uses[key][0] > 1:
            slots[key] = len(slots); ops[-1] = (*ops[-1], None, slots[key])
            if costs is not None: costs[slots[key]], costs[None] = costs[None] - before + SPILL_COSTS.get(name, 1), before
        elif costs is not None: costs[None] += SPILL_COSTS.get(name, 1)
        return numpy.ones(3)
    source = operands[-1] if name in (*READS, 'GRID') else None
    payload = texture(operands.pop(), textures, texels) if name in (*READS, 'GRID', 'IES') else (0, 0, 0,
        numpy.ones(4))
    if name == 'EQUIRECTANGULAR' and len(operands) > 1: payload = operands.pop(), 0, 0, numpy.ones(4)  # Its rows'
    # In bits 20 on of its width, log2 of how far its point moves per unit of the UVs in 64ths, by which its mip level
    # follows the ray's cone; reads not by the UVs or not affine in them, and those of UNFILTERED attributes, at level
    # 0; a point baked over the UVs as the math it bakes, a node-computed UV such as (s, 1 - t) filtered as the UV is
    if name in ('IMAGE_LINEAR', 'ALPHA_LINEAR') and slots is not None:
        point = mapped(operands[0], lambda e: getattr(e[2], 'source', None) if e[0] == 'BAKED' else None, {})
        scale = 0 if getattr(source, 'unfiltered', False) or not math.isclose(*(jacobian(point, 'UV', around)
            for around in (0.25, 0.75)), rel_tol=1e-3) else jacobian(point, 'UV')
        payload = (payload[0], payload[1] | (min(max(round(64 * math.log2(scale)), -2047), 2047) if 0 < scale < math.inf
            else -2048) % 4096 << 20, *payload[2:])
    dyn = lambda x: isinstance(x, tuple) and x[0] == 'ANIMATED' and not isinstance(x[1], tuple)
    own = next((k for k in (1, 0) if name in IMMEDIATES and (not isinstance(operands[k], tuple) or dyn(operands[k]))),
        None)  # Its constant (or dynamic constant)
    held = [slots.get((shift, expression_key(operand, keys))) if slots is not None and name in IMMEDIATES and k != own
        and isinstance(operand, tuple) and operand[0] != 'SHIFT' else None for k, operand in enumerate(operands)]
    kept = next((k for k in (1, 0) if name in IMMEDIATES and held[k] is not None), None)  # Its operand in a slot
    values = [(operand[1] if dyn(operand) else operand) if k == own else uses[shift, expression_key(operand, keys)][1]
        if k == kept else emit(operand, ops, textures, texels, alphas, uses, slots, operands[0] if name == 'SHIFTED'
        and k else shift, keys, costs) for k, operand in enumerate(operands)]
    code = CODES[name] | (own is not None) * (IMMEDIATE | LEFT * (own == 0)) | (kept is not None) * (FROM
        | FIRST * (kept == 0)) | DYNAMIC * (own is not None and dyn(operands[own])
        or name == 'GRID' and getattr(source, 'dynamic', False))
    ops.append((code, *(payload[:3] if own is None else triple(values[own]).astype('f').view('I')))
        + (() if kept is None else (held[kept], None)))
    if name == 'LIGHT_PATH': return float(values[0] in (8, 9))  # Of no ray, length and depth one, as lights' samples
    value = OPS[name](*values) if OPS[name] else triple(payload[3][3:] if 'ALPHA' in name else payload[3][:3])
    if costs is not None:
        if name == 'NOISE' and not isinstance(operands[1], tuple) and not isinstance(operands[2], tuple):
            detail = min(max(float(triple(values[1])[0]), 0), 15)
            costs[None] += 100 * (int(detail) + 1 + (float(triple(values[2])[2]) < 5 and detail != int(detail)))
        elif name == 'NOISE3' and not isinstance(operands[3], tuple):
            detail = min(max(float(triple(values[3])[0]), 0), 15)
            costs[None] += 250 * (int(detail) + 1 + (detail != int(detail)))
        else: costs[None] += SPILL_COSTS.get(name, 1)
    if slots is None: uses[key] = [1, value]
    elif name != 'SHIFT' and uses[key][0] > 1:
        slots[key] = len(slots)
        ops[-1] = (*ops[-1][:4], ops[-1][4] if len(ops[-1]) > 4 else None, slots[key])  # Kept by its step
        if costs is not None: costs[slots[key]], costs[None] = costs[None] - before, before
    return value

PUSHES = ('PUSH', 'LOAD', 'CARRIED', 'UV', 'GENERATED', 'OBJECT', 'CAMERA_POINT', 'WINDOW', 'VERTEX_COLOR',
    'VERTEX_ALPHA', 'FOOTPRINT', 'NORMAL', 'POSITION', 'INCOMING', 'BACKFACING')
POPS = {'TRANSFORM': 1, 'SHIFTED': 1, 'BUMP': 4, 'MULTIPLY_ADD': 2, 'SELECT': 2, 'NOISE': 3, 'NOISE_EXTRA': 3,
    'BRICK': 3, 'MAGIC': 1, 'VORONOI': 4, 'WHITE_NOISE': 1, 'SNAP': 1, 'BOX': 1, 'DIELECTRIC': 1, 'ROTATE': 2,
    'OCCLUSION': 1, 'LAYERED': 5, 'NOISE3': 3}
def deep(ops):  # Whether a program of the steps, ended by END each, puts more on the stack or keeps more than SHALLOW,
    # or has a loop, whose carried values take the last slots
    effect = numpy.zeros(256, int)
    effect[[CODES[name] for name in PUSHES]] = 1
    for name, count in POPS.items(): effect[CODES[name]] = -count
    words, texels = numpy.array([op[0] for op in ops], 'i8') & 0xffffffff, numpy.array([op[1] for op in ops], 'i8')
    codes = words & CODE
    if (codes == CODES['LOOP']).any(): return True
    net, own = effect[codes], numpy.isin(codes, [CODES[name] for name in IMMEDIATES])
    net[own] = (words[own] & IMMEDIATE != 0).astype(int) + (words[own] & FROM != 0) - 1
    held = numpy.append(0, numpy.cumsum(net))
    begun = numpy.maximum.accumulate(numpy.where(numpy.append(True, codes == 0), numpy.arange(len(held)), 0))
    slots = numpy.where(words & KEEP, words >> 13 & 31, numpy.where(codes == CODES['LOAD'], texels, 0))
    return bool((held - held[begun]).max() > SHALLOW[0] or slots.max() >= SHALLOW[1])

def fold(expression, memo=None):  # The expression with its operations on constants alone computed, as the shader would
    memo = {} if memo is None else memo
    if isinstance(expression, list): return [fold(attribute, memo) for attribute in expression]
    if not isinstance(expression, tuple): return expression
    if id(expression) not in memo: memo[id(expression)] = folded(expression, memo)
    return memo[id(expression)]

def walked(expressions):  # The steps of the expressions, each once
    seen, pending = {}, [e for e in expressions if isinstance(e, tuple)]
    while pending:
        e = pending.pop()
        if id(e) not in seen: seen[id(e)] = e; pending += [p for p in e[1:] if isinstance(p, tuple)]
    return seen.values()

def ran(j, n, k, *parts):  # A loop's value carried at its end, of constant first values run as the shader runs it
    if n < 1: return None
    carried = list(parts[:k])
    put = lambda e, memo: e if not isinstance(e, tuple) else memo[id(e)] if id(e) in memo else memo.setdefault(id(e),
        carried[e[1]] if e[0] == 'CARRIED' else (e[0], *(put(p, memo) for p in e[1:])))
    for _ in range(int(n)):
        carried = (lambda memo: [fold(put(part, memo)) for part in parts[k:]])({})
        if any(isinstance(c, tuple) for c in carried): return None
        if triple(carried[0])[0] != 0: break
    return carried[j]

def alike(value, number):  # Whether a constant is the number in every channel, which numpy takes far longer to tell
    return value == number if type(value) in (int, float) else {*numpy.asarray(value).ravel().tolist()} == {number}

def folded(expression, memo):
    if isinstance(expression, Animated): return expression
    name, *operands = [fold(part, memo) if isinstance(part, tuple) else part for part in expression]
    varying = any([isinstance(x, tuple) for x in operands])
    if name == 'LOOP' and not any(isinstance(x, tuple) for x in operands[3:3 + operands[2]]) and (value := ran(
            *operands)) is not None: return value
    if not varying and name != 'UNASSOCIATE' and name not in MARKS and OPS[name]:
        return OPS[name](*(triple(operand) for operand in operands))
    if name in ('ADD', 'SUBTRACT', 'MULTIPLY', 'DIVIDE'):
        for i, value in enumerate(operands):
            if isinstance(value, tuple): continue
            if (name in ('ADD', 'MULTIPLY') or i == 1) and alike(value, 1 if name in ('MULTIPLY', 'DIVIDE') else 0):
                return operands[1 - i]
    # A rotation by no angle, as a mapping's at its defaults; a product with zero, and zero divided, zero where
    # undefined as Blender's
    if name == 'ROTATE' and not isinstance(operands[2], tuple) and not numpy.any(operands[2]): return operands[0]
    # A bump of a height its shifted points read the same: its normal, as op_BUMP bends it by no difference
    if name == 'BUMP' and not any(e[0] in MOVED for e in walked(operands[1:4])): return operands[0]
    if name == 'MULTIPLY' and any([not isinstance(value, tuple) and alike(value, 0) for value in operands]) \
            or name == 'DIVIDE' and not isinstance(operands[0], tuple) and alike(operands[0], 0):
        return numpy.zeros(3)
    return name, *operands

def unanimated(value, memo=None):  # The expression with its animated values, which its cut keeps from bakes, as
    memo = {} if memo is None else memo  # constants
    return mapped(value, lambda e: unanimated(e[1], memo) if e[0] == 'ANIMATED' else None, memo)

def fold_dynamic(expression, memo=None):  # Like fold(), collapsing animated+constant ops into ('ANIMATED', value)
    memo = {} if memo is None else memo
    if isinstance(expression, list): return [fold_dynamic(part, memo) for part in expression]
    if not isinstance(expression, tuple): return expression
    if id(expression) in memo: return memo[id(expression)]
    name, *operands = [fold_dynamic(part, memo) if isinstance(part, tuple) else part for part in expression]
    is_dyn = lambda x: isinstance(x, tuple) and x[0] == 'ANIMATED' and not isinstance(x[1], tuple)
    if name == 'ANIMATED':
        result = operands[0] if isinstance(operands[0], tuple) else expression
    elif all(not isinstance(x, tuple) or is_dyn(x) for x in operands) and name != 'UNASSOCIATE' \
            and name not in MARKS and OPS[name]:
        val = OPS[name](*(triple(x[1] if is_dyn(x) else x) for x in operands))
        result = Animated(val, (name, *(x.source if isinstance(x, Animated) else ('id', id(x)) if is_dyn(x) else
            expression_key(x) for x in operands))) if any(map(is_dyn, operands)) else val
    elif name == 'LOOP' and not any(isinstance(x, tuple) for x in operands[3:3 + operands[2]]) \
            and (value := ran(*operands)) is not None:
        result = value
    else:
        result = None
        if name in ('ADD', 'SUBTRACT', 'MULTIPLY', 'DIVIDE'):
            for i, value in enumerate(operands):
                if isinstance(value, tuple): continue
                if (name in ('ADD', 'MULTIPLY') or i == 1) and alike(value, 1 if name in ('MULTIPLY', 'DIVIDE') else 0):
                    result = operands[1 - i]
                    break
        if result is None:
            if name == 'ROTATE' and not isinstance(operands[2], tuple) and not numpy.any(operands[2]): result = operands[0]
            elif name == 'BUMP' and not any(e[0] in MOVED for e in walked(operands[1:4])): result = operands[0]
            elif name == 'MULTIPLY' and any(not isinstance(v, tuple) and alike(v, 0) for v in operands) \
                    or name == 'DIVIDE' and not isinstance(operands[0], tuple) and alike(operands[0], 0):
                result = numpy.zeros(3)
            else: result = name, *operands
    memo[id(expression)] = result
    return result

def nonzero(value):  # Whether a value resolved is an expression or a constant not zero, its animated ones as constants
    return isinstance(unanimated(value), tuple) or numpy.any(unanimated(value))

def coated(a, b):  # Two surfaces of one shape: one without a coat given the other's of weight 0, so a coat mixes in by
    # its weight, else none; one without hair, velvet or toon a mark of none, and without dispersion the other's. A
    # velvet sheen and another, two toons apart, one lobe each, or two dispersions apart, one wavelength, refused
    velvet = lambda x: len(x) > 21 and marks(x[21], 'VELVET')
    dispersed = lambda x: len(x) > 23 and marks(x[23], 'DISPERSION')
    parted = lambda x: dispersed(x) or len(x) > 23 and marks(x[23], 'THIN')  # Or a sheet, in its place
    if all(len(x) > 14 and nonzero(x[14]) for x in (a, b)) and velvet(a) != velvet(b):
        raise ValueError("Flex: a material mixes a Sheen BSDF of Ashikhmin's velvet with another sheen, which Flex's "
            'one sheen lobe cannot draw')
    if all(len(x) > 22 and marks(x[22], 'TOON') for x in (a, b)) and repr(a[22]) != repr(b[22]):
        raise ValueError('Flex: a material mixes Toon BSDFs of both components or of other Size or Smooth, which '
            "Flex's one toon lobe cannot draw")
    if all(map(dispersed, (a, b))) and repr(a[23]) != repr(b[23]):
        raise ValueError('Flex: a material mixes Principled BSDFs of other dispersion, which the one wavelength of '
            "Flex's paths cannot draw")
    def shaped(x, y):
        x = [*x, *(None, 0, 0, 0, 0, 0)[len(x) - 19:max(len(x), len(y)) - 19]]
        if len(x) > 19 and not x[19] and len(y) > 19 and y[19]: x[19] = [*y[19][:9], 0]
        if dispersed(y) and not dispersed(x) or parted(y) and not parted(x): x[23] = y[23]
        return x
    return shaped(a, b), shaped(b, a)

def joined(a, b, wa, wb):  # Two hair marks of shares wa and wb as one, their tables' entries so blended; or the one
    entries = {1 + first: entry for entry, first in HAIRS.items()}
    ea, eb = (entries.get(m[1][1]) if isinstance(m, tuple) and m[0] == 'HAIR' else None for m in (a, b))
    if ea is None or eb is None: return b if ea is None else a  # Hair mixed with no hair stays hair
    entry = [float((wa * x + wb * y) / (wa + wb)) for x, y in zip(ea, eb)]
    entry[6] = 16 if entry[5] else 1
    HAIRS.setdefault(entry := tuple(entry), sum(other[6] for other in HAIRS))
    return 'HAIR', ('ADD', 1 + HAIRS[entry], (a if ea[6] > 1 else b)[1][2] if entry[6] > 1 else 0)

def hairy(surface, a, b, wa, wb):  # The surface of a and b, its hair theirs joined; added, albedo and tint summed to 1
    if len(surface) > 20:
        surface[20] = joined(a[20], b[20], wa, wb)
        if surface[20] and wa == wb == 1: surface[1], surface[7] = (('MINIMUM', ('ADD', a[k], b[k]), 1) for k in (1, 7))
    return surface

def media(a, b, factor):  # Two surfaces whose volumes add or mix as light meets them: where their densities differ, of
    # density 1 and coefficients per unit length; their asymmetries weighed by what each scatters, an approximation: one
    # Henyey-Greenstein phase of the two's mean cosine, not the two phases
    if not SIDE['volume']: return a, b
    if repr(fold(a[11])) != repr(fold(b[11])): a, b = ([*x[:10], ('SUBTRACT', 1, ('MULTIPLY', x[11], ('SUBTRACT', 1,
        x[10]))), 1, ('MULTIPLY', x[11], x[12]), *x[13:]] for x in (a, b))
    if not any(nonzero(fold(x[16])) for x in (a, b)): return a, b
    scattered = [('DOT_PRODUCT', ('MULTIPLY', x[11], x[12]), WEIGHTS['VECTOR']) for x in (a, b)]
    return ([*x[:16], ('DIVIDE', ('MULTIPLY', x[16], s), mix(*scattered, factor)), *x[17:]]
        for x, s in zip((a, b), scattered))

def mix(a, b, factor):  # Expression of a fading into b, surfaces attribute by attribute
    if isinstance(a, list):
        a, b = media(*coated(a, b), factor)
        f = 0.5 if isinstance(factor, tuple) else float(numpy.mean(factor))  # A varying factor joins hair halfway
        faded, iors = [None if x is None else x if k == 23 and x is y else mix(x, y, factor)  # One dispersion or sheet
            for k, (x, y) in enumerate(zip(a, b))], [fold(x[6]) for x in (a, b)]
        # One constant IOR stays it at any factor, no sum a last bit off: a Transparent's 1, which bends no light
        if not any(isinstance(ior, tuple) for ior in iors) and numpy.all(numpy.equal(*iors)): faded[6] = iors[0]
        return hairy(faded, a, b, 1 - f, f)
    if isinstance(a, tuple) and a == ('NORMAL',) and b == ('NORMAL',): return a
    return 'ADD', ('MULTIPLY', a, ('SUBTRACT', 1, factor)), ('MULTIPLY', b, factor)

def added(a, b):  # Of an add shader: two surfaces summed, attribute by attribute where they add, else averaged, but
    # a surface reflecting and passing nothing (no albedo, transmission, translucency or sheen, IOR 1: an Emission's)
    a, b = media(*coated(a, b), 0.5)  # takes the other's attributes whole
    bare = [not SIDE['volume'] and all(not nonzero(fold(x[k])) for k in (1, 5, 13, 14)) and numpy.all(fold(x[6]) == 1)
        for x in (a, b)]  # Volumes add by media() alone
    kept = lambda x, y: y if bare == [True, False] else x if bare == [False, True] else mix(x, y, 0.5)
    return hairy([None if x is None else x if k == 23 and x is y else kept(x, y) if k in (0, 2, 3, 7, 8, 10, 12,
        *range(15, 20), 23, 24) else ('SUBTRACT', ('ADD', x, y), 1) if k in (6, 9) else ('ADD', x, y)
        for k, (x, y) in enumerate(zip(a, b))], a, b, 1, 1)

def clamp(value):
    return 'SUBTRACT', 1, ('MAXIMUM', 0, ('SUBTRACT', 1, ('MAXIMUM', 0, value)))

def absolute(value):
    return 'MAXIMUM', value, ('SUBTRACT', 0, value)

def fraction(value):
    return 'SUBTRACT', value, ('FLOOR', value)

def length(vector):
    return 'POWER', ('DOT_PRODUCT', vector, vector), 0.5

# Instancer and object attributes the export reads, by name and type their index; the Attribute node's outputs of one:
# its color, vector, factor and alpha, as Cycles reads them, of the float4 its instance's info names
INSTANCER, IDS = {}, {}  # Of an instancer's levels by its name and their outer ids, its instances' rows by id
def instanced(key, index):
    k = 2 * INSTANCER[key]
    return (('INSTANCER', k), ('INSTANCER', k), ('DOT_PRODUCT', ('INSTANCER', k), WEIGHTS['VECTOR']),
        ('INSTANCER', k + 1))[index]

def owned(block, name):  # A data-block's property as the float4 Cycles reads, a custom one of the name, else the one at
    # its path; None where that isn't of up to four numbers
    value = block[name] if name in block else functools.reduce(lambda x, key: getattr(x, key, None), name.split('.'),
        block)
    if isinstance(value, (bool, int, float)): return [float(value)] * 3 + [1]
    parts = [*value] if hasattr(value, '__len__') and 0 < len(value) < 5 else ['']
    return parts + [0, 0, 0, 1][len(parts):] if all(type(part) in (int, float) for part in parts) else None

def instancer(instance):  # Its instancer attributes, float4 each, in Cycles' order: its particles' settings' property;
    # each level of geometry nodes' instances, from the outermost, an inner level's overriding an outer's; its
    # instancer's, object's and mesh's own property, all an object that is no instance has; zeros where none has one
    holder = parent = instance.parent or instance.object
    path = [i for i in reversed(instance.persistent_id) if instance.is_instance and i != 0x7FFFFFFF]
    while path and holder.instance_type == 'COLLECTION':  # An Empty's, the object it instances, of whose nodes they are
        holder = holder.instance_collection.all_objects[path.pop(0)]
    geometry, level, read = len(path) > 1 and holder.evaluated_geometry(), (holder.name,), {}
    for i in path[:-1]:  # But its mesh, the last
        points = geometry.instances_pointcloud()
        if not points: break
        if level not in IDS:  # Its ids, Blender's of instances of an id attribute, else their indices
            ids = numpy.arange(len(points.points), dtype='i')
            if 'id' in points.attributes: points.attributes['id'].data.foreach_get('value', ids)
            IDS[level] = dict(zip(ids.tolist(), range(len(ids))))
        level, i = (*level, i), IDS[level].get(i)
        if i is None: break
        for name, _ in INSTANCER:
            if name in points.attributes:
                item = points.attributes[name].data[i]
                v = next(getattr(item, key) for key in ('color', 'vector', 'value') if hasattr(item, key))
                v = [*v] if hasattr(v, '__len__') else [float(v)] * 3
                read[name] = (*(v + [0, 0])[:3], v[3] if len(v) > 3 else 1)
        geometry = geometry.instance_references()[points.attributes['.reference_index'].data[i].value]
        if not isinstance(geometry, bpy.types.GeometrySet): break
    def found(name, kind):  # Of type Object its object's and mesh's alone
        if kind == 'INSTANCER':
            yield instance.particle_system and owned(instance.particle_system.settings, name)
            yield read.get(name)
            yield owned(parent, name)
        yield from (owned(block, name) for block in (instance.object, instance.object.data))
        yield (0,) * 4
    return numpy.array([next(filter(None, found(*key))) for key in INSTANCER], 'f')

def normalize(vector):  # Zero for zero, as Blender's
    return 'DIVIDE', vector, length(vector)

def refract(a, b, eta):  # Of a through a surface along b, zero under total internal reflection, as Blender's
    n, cosine = normalize(b), ('DOT_PRODUCT', a, normalize(b))
    k = 'SUBTRACT', 1, ('MULTIPLY', ('MULTIPLY', eta, eta), ('SUBTRACT', 1, ('MULTIPLY', cosine, cosine)))
    return 'MULTIPLY', ('SUBTRACT', ('MULTIPLY', a, eta), ('MULTIPLY', n, ('ADD', ('MULTIPLY', eta, cosine),
        ('POWER', ('MAXIMUM', k, 0), 0.5)))), ('SUBTRACT', 1, ('LESS_THAN', k, 0))

def smooth(a, b, c):  # Smooth minimum of a and b by c, as Blender's
    h = 'DIVIDE', ('MAXIMUM', ('SUBTRACT', c, absolute(('SUBTRACT', a, b))), 0), c
    return 'SUBTRACT', ('MINIMUM', a, b), ('MULTIPLY', ('MULTIPLY', ('MULTIPLY', h, h), h), ('MULTIPLY', c, 1 / 6))

# Operations of math and vector math nodes composed of the shader's: their expressions of the operands, as Blender's
COMPOSITES = {'SQRT': lambda a: ('POWER', ('MAXIMUM', a, 0), 0.5),
    'INVERSE_SQRT': lambda a: ('DIVIDE', 1, ('POWER', ('MAXIMUM', a, 0), 0.5)), 'ABSOLUTE': absolute,
    'GREATER_THAN': lambda a, b: ('LESS_THAN', b, a),
    'SIGN': lambda a: ('SUBTRACT', ('LESS_THAN', 0, a), ('LESS_THAN', a, 0)),
    'COMPARE': lambda a, b, c: ('SUBTRACT', 1, ('LESS_THAN', ('MAXIMUM', c, 2 ** -23), absolute(('SUBTRACT', a, b)))),
    'SMOOTH_MIN': smooth, 'SMOOTH_MAX': lambda a, b, c: ('SUBTRACT', 0, smooth(('SUBTRACT', 0, a),
        ('SUBTRACT', 0, b), c)), 'ROUND': lambda a: ('FLOOR', ('ADD', a, 0.5)),
    'CEIL': lambda a: ('SUBTRACT', 0, ('FLOOR', ('SUBTRACT', 0, a))),
    'TRUNC': lambda a: ('SUBTRACT', a, ('MODULO', a, 1)), 'FRACT': fraction, 'FRACTION': fraction,
    'FLOORED_MODULO': lambda a, b: ('MULTIPLY', ('SUBTRACT', a, ('SNAP', a, b)), ('LESS_THAN', 0, absolute(b))),
    'WRAP': lambda a, b, c: ('ADD', c, ('MULTIPLY', ('SUBTRACT', ('SUBTRACT', a, ('SNAP', ('SUBTRACT', a, c),
        ('SUBTRACT', b, c))), c), ('LESS_THAN', 0, absolute(('SUBTRACT', b, c))))),
    'PINGPONG': lambda a, b: absolute(('SUBTRACT', ('MULTIPLY', fraction(('DIVIDE', ('SUBTRACT', a, b),
        ('MULTIPLY', b, 2))), ('MULTIPLY', b, 2)), b)),
    'RADIANS': lambda a: ('MULTIPLY', a, math.pi / 180), 'DEGREES': lambda a: ('MULTIPLY', a, 180 / math.pi),
    'PROJECT': lambda a, b: ('MULTIPLY', b, ('DIVIDE', ('DOT_PRODUCT', a, b), ('DOT_PRODUCT', b, b))),
    'REFLECT': lambda a, b: ('SUBTRACT', a, ('MULTIPLY', normalize(b), ('MULTIPLY', ('DOT_PRODUCT', a, normalize(b)),
        2))), 'REFRACT': refract,
    'FACEFORWARD': lambda a, b, c: ('MULTIPLY', a, ('SUBTRACT', ('MULTIPLY', ('LESS_THAN', ('DOT_PRODUCT', c, b), 0),
        2), 1)), 'DISTANCE': lambda a, b: length(('SUBTRACT', a, b)), 'LENGTH': length,
    'SCALE': lambda a, b: ('MULTIPLY', a, b), 'NORMALIZE': normalize}

def screen(t, a, b):
    return 'SUBTRACT', 1, ('MULTIPLY', ('ADD', ('SUBTRACT', 1, t), ('MULTIPLY', t, ('SUBTRACT', 1, b))),
        ('SUBTRACT', 1, a))

def overlay(t, a, b):
    return mix(screen(t, a, ('SUBTRACT', ('MULTIPLY', b, 2), 1)), ('MULTIPLY', a, ('ADD', ('SUBTRACT', 1, t),
        ('MULTIPLY', ('MULTIPLY', t, 2), b))), ('LESS_THAN', a, 0.5))

def burn(t, a, b):
    tmp = 'ADD', ('SUBTRACT', 1, t), ('MULTIPLY', t, b)
    return 'MULTIPLY', clamp(('SUBTRACT', 1, ('DIVIDE', ('SUBTRACT', 1, a), tmp))), ('LESS_THAN', 0, tmp)

def dodge(t, a, b):
    tmp = 'SUBTRACT', 1, ('MULTIPLY', t, b)
    return 'MULTIPLY', mix(1, ('MINIMUM', ('DIVIDE', a, tmp), 1), ('LESS_THAN', 0, tmp)), ('LESS_THAN', 0, absolute(a))

def saturated(color):  # One where the color has a saturation, else zero
    return 'LESS_THAN', 0, absolute(('DOT_PRODUCT', ('RGB_TO_HSV', color), numpy.eye(3)[1]))

def recolor(color, hsv, mask):  # The color with the components of its HSV the mask selects taken from hsv
    return 'HSV_TO_RGB', mix(('RGB_TO_HSV', color), hsv, mask)

# Blends of color mix nodes besides fading into an operation's result: their expressions of the factor and the colors,
# as Cycles'
BLENDS = {'DARKEN': lambda t, a, b: mix(a, ('MINIMUM', a, b), t),
    'LIGHTEN': lambda t, a, b: mix(a, ('MAXIMUM', a, b), t),
    'DIFFERENCE': lambda t, a, b: mix(a, absolute(('SUBTRACT', a, b)), t),
    'EXCLUSION': lambda t, a, b: ('MAXIMUM', mix(a, ('SUBTRACT', ('ADD', a, b), ('MULTIPLY', ('MULTIPLY', a, b), 2)),
        t), 0), 'SCREEN': screen, 'OVERLAY': overlay,
    'SOFT_LIGHT': lambda t, a, b: mix(a, ('MULTIPLY', a, ('ADD', ('MULTIPLY', ('SUBTRACT', 1, a), b), screen(1, a, b))),
        t), 'LINEAR_LIGHT': lambda t, a, b: ('ADD', a, ('MULTIPLY', t, ('SUBTRACT', ('MULTIPLY', b, 2), 1))),
    'DIVIDE': lambda t, a, b: mix(a, ('ADD', ('DIVIDE', a, b), ('MULTIPLY', a, ('SUBTRACT', 1, ('LESS_THAN', 0,
        absolute(b))))), t), 'BURN': burn, 'DODGE': dodge,
    'HUE': lambda t, a, b: mix(a, mix(a, recolor(a, ('RGB_TO_HSV', b), numpy.eye(3)[0]), t), saturated(b)),
    'COLOR': lambda t, a, b: mix(a, mix(a, recolor(a, ('RGB_TO_HSV', b), numpy.array((1, 1, 0))), t), saturated(b)),
    'SATURATION': lambda t, a, b: mix(a, recolor(a, mix(('RGB_TO_HSV', a), ('RGB_TO_HSV', b), t), numpy.eye(3)[1]),
        saturated(a)),
    'VALUE': lambda t, a, b: recolor(a, mix(('RGB_TO_HSV', a), ('RGB_TO_HSV', b), t), numpy.eye(3)[2])}

def blend(node, inputs, index):  # Of a mix node: its inputs faded into one another or blended as its colors
    kind = getattr(node, 'blend_type', 'MIX') if getattr(node, 'data_type', 'RGBA') == 'RGBA' else 'MIX'
    if kind in BLENDS: return BLENDS[kind](*inputs[:3])
    return mix(inputs[1], (kind, *inputs[1:]) if OPS.get(kind) else inputs[2], inputs[0])

def between(value, a, b):  # Clamped to the range from a to b, either the larger, as Blender's
    return 'MINIMUM', ('MAXIMUM', value, ('MINIMUM', a, b)), ('MAXIMUM', a, b)

# Of a map range node, clamping as a clamp node of the range it maps to, of values from none to zero, as Cycles'
def map_range(node, inputs, index):
    value, low, high, to_low, to_high, *steps = inputs
    t, kind = ('DIVIDE', ('SUBTRACT', value, low), ('SUBTRACT', high, low)), node.interpolation_type
    if kind == 'STEPPED': t = 'MULTIPLY', ('DIVIDE', ('FLOOR', ('MULTIPLY', t, ('ADD', steps[0], 1))), steps[0]), \
        ('LESS_THAN', 0, steps[0])
    if kind in ('SMOOTHSTEP', 'SMOOTHERSTEP'): t = clamp(t)
    if kind == 'SMOOTHSTEP': t = 'MULTIPLY', ('MULTIPLY', t, t), ('SUBTRACT', 3, ('MULTIPLY', t, 2))
    if kind == 'SMOOTHERSTEP': t = 'MULTIPLY', ('MULTIPLY', ('MULTIPLY', t, t), t), ('ADD', ('MULTIPLY', t,
        ('SUBTRACT', ('MULTIPLY', t, 6), 15)), 10)
    value = 'ADD', to_low, ('MULTIPLY', t, ('SUBTRACT', to_high, to_low))
    # Mapped from no range a number is 0 before it is clamped, but To Min where all is constant, as Cycles folds it
    ranged = fold(('ADD', ('LESS_THAN', low, high), ('LESS_THAN', high, low)))
    if node.data_type == 'FLOAT' and (isinstance(ranged, tuple) or not numpy.all(ranged)) and any(isinstance(fold(
            unanimated(input)), tuple) for input in inputs): value = 'MULTIPLY', value, ranged
    return between(value, to_low, to_high) if node.clamp else value

def hue_saturation(hue, saturation, value, factor, color):  # Of a hue saturation value node, as Cycles'
    hsv = 'RGB_TO_HSV', color
    hsv = 'ADD', ('ADD', ('MULTIPLY', fraction(('ADD', hsv, ('ADD', hue, 0.5))), numpy.eye(3)[0]),
        ('MULTIPLY', clamp(('MULTIPLY', hsv, saturation)), numpy.eye(3)[1])), ('MULTIPLY', ('MULTIPLY', hsv, value),
        numpy.eye(3)[2])
    return 'MAXIMUM', mix(color, ('HSV_TO_RGB', hsv), factor), 0

# Of a black body at 256 temperatures evenly apart in 1/T, from T unbounded to 800 K, its radiance per wavelength as CIE
# XYZ: by Planck's law, against Rayleigh-Jeans' 1 / wavelength^4 at the first, in scale alone, which colors lose
def radiated():
    wavelengths = numpy.arange(380, 781, 5) * 1e-9
    x = numpy.linspace(0, 1 / 800, 256)[:, None] * RADIATION / wavelengths  # hc / (wavelength k T)
    return numpy.where(x > 0, x / numpy.expm1(numpy.maximum(x, 1e-30)), 1) / wavelengths ** 4 @ numpy.array(CIE)
RADIATION = 6.62607015e-34 * 299792458 / 1.380649e-23  # hc / k in m K, of SI's exact Planck, light and Boltzmann

def blackbody(t, node):  # Of a black body at the temperature, its color in scene linear of luminance 1, 800 K's below
    point = 'ADD', ('MULTIPLY', ('DIVIDE', 800, ('MAXIMUM', t, 800)), 255 / 256), 0.5 / 256  # Along its table in 1/T
    return 'MAXIMUM', ('IMAGE_LINEAR', point, node), 0

# CIE 1931 XYZ color matching functions at 5 nm intervals, 380 to 780 nm, as Cycles'
CIE = ((0.0014, 0.0000, 0.0065), (0.0022, 0.0001, 0.0105), (0.0042, 0.0001, 0.0201),
    (0.0076, 0.0002, 0.0362), (0.0143, 0.0004, 0.0679), (0.0232, 0.0006, 0.1102),
    (0.0435, 0.0012, 0.2074), (0.0776, 0.0022, 0.3713), (0.1344, 0.0040, 0.6456),
    (0.2148, 0.0073, 1.0391), (0.2839, 0.0116, 1.3856), (0.3285, 0.0168, 1.6230),
    (0.3483, 0.0230, 1.7471), (0.3481, 0.0298, 1.7826), (0.3362, 0.0380, 1.7721),
    (0.3187, 0.0480, 1.7441), (0.2908, 0.0600, 1.6692), (0.2511, 0.0739, 1.5281),
    (0.1954, 0.0910, 1.2876), (0.1421, 0.1126, 1.0419), (0.0956, 0.1390, 0.8130),
    (0.0580, 0.1693, 0.6162), (0.0320, 0.2080, 0.4652), (0.0147, 0.2586, 0.3533),
    (0.0049, 0.3230, 0.2720), (0.0024, 0.4073, 0.2123), (0.0093, 0.5030, 0.1582),
    (0.0291, 0.6082, 0.1117), (0.0633, 0.7100, 0.0782), (0.1096, 0.7932, 0.0573),
    (0.1655, 0.8620, 0.0422), (0.2257, 0.9149, 0.0298), (0.2904, 0.9540, 0.0203),
    (0.3597, 0.9803, 0.0134), (0.4334, 0.9950, 0.0087), (0.5121, 1.0000, 0.0057),
    (0.5945, 0.9950, 0.0039), (0.6784, 0.9786, 0.0027), (0.7621, 0.9520, 0.0021),
    (0.8425, 0.9154, 0.0018), (0.9163, 0.8700, 0.0017), (0.9786, 0.8163, 0.0014),
    (1.0263, 0.7570, 0.0011), (1.0567, 0.6949, 0.0010), (1.0622, 0.6310, 0.0008),
    (1.0456, 0.5668, 0.0006), (1.0026, 0.5030, 0.0003), (0.9384, 0.4412, 0.0002),
    (0.8544, 0.3810, 0.0002), (0.7514, 0.3210, 0.0001), (0.6424, 0.2650, 0.0000),
    (0.5419, 0.2170, 0.0000), (0.4479, 0.1750, 0.0000), (0.3608, 0.1382, 0.0000),
    (0.2835, 0.1070, 0.0000), (0.2187, 0.0816, 0.0000), (0.1649, 0.0610, 0.0000),
    (0.1212, 0.0446, 0.0000), (0.0874, 0.0320, 0.0000), (0.0636, 0.0232, 0.0000),
    (0.0468, 0.0170, 0.0000), (0.0329, 0.0119, 0.0000), (0.0227, 0.0082, 0.0000),
    (0.0158, 0.0057, 0.0000), (0.0114, 0.0041, 0.0000), (0.0081, 0.0029, 0.0000),
    (0.0058, 0.0021, 0.0000), (0.0041, 0.0015, 0.0000), (0.0029, 0.0010, 0.0000),
    (0.0020, 0.0007, 0.0000), (0.0014, 0.0005, 0.0000), (0.0010, 0.0004, 0.0000),
    (0.0007, 0.0002, 0.0000), (0.0005, 0.0002, 0.0000), (0.0003, 0.0001, 0.0000),
    (0.0002, 0.0001, 0.0000), (0.0002, 0.0001, 0.0000), (0.0001, 0.0000, 0.0000),
    (0.0001, 0.0000, 0.0000), (0.0001, 0.0000, 0.0000), (0.0000, 0.0000, 0.0000))

def wavelength(node, inputs, index):  # Cycles' spectral color, clamped after interpolation in scene linear
    value = inputs[0]
    point = 'ADD', ('MULTIPLY', clamp(('DIVIDE', ('SUBTRACT', value, 380), 400)), 80 / 81), 0.5 / 81
    colors = numpy.array(table(node))[:, :3]
    color = 'ADD', ('IMAGE_LINEAR', point, node), ('MULTIPLY', ('MINIMUM', ('SUBTRACT', value, 380), 0),
        (colors[1] - colors[0]) / 5)
    return 'MULTIPLY', ('MAXIMUM', color, 0), ('MULTIPLY', ('LESS_THAN', 375, value), ('LESS_THAN', value, 780))

# Conversions of colors from RGB into the modes of separate and combine color nodes and back
MODES = {'RGB': (lambda c: c, lambda c: c), 'HSV': (lambda c: ('RGB_TO_HSV', c), lambda c: ('HSV_TO_RGB', c)),
    'HSL': (lambda c: ('RGB_TO_HSL', c), lambda c: ('HSL_TO_RGB', c))}

def euler(vector, rotation, inverse=False):  # Turned by Blender's XYZ Euler angles, or back
    for k in (2, 1, 0) if inverse else (0, 1, 2):
        angle = 'DOT_PRODUCT', rotation, numpy.eye(3)[k]
        vector = 'ROTATE', vector, numpy.eye(3)[k], ('SUBTRACT', 0, angle) if inverse else angle
    return vector

def mapping(node, inputs, index):  # Of a mapping node, as Cycles'
    vector, *location, rotation, scale = inputs
    if node.vector_type == 'TEXTURE': return 'DIVIDE', euler(('SUBTRACT', vector, *location), rotation, True), scale
    if node.vector_type == 'NORMAL': return normalize(euler(('DIVIDE', vector, scale), rotation))
    vector = euler(('MULTIPLY', vector, scale), rotation)
    return ('ADD', vector, *location) if location else vector

# Of a vector transform node, through the world, normals normalized by every transform, as Cycles'
def vector_transform(node, inputs, index):
    v, kind, spaces = inputs[0], ('POINT', 'VECTOR', 'NORMAL').index(node.vector_type), (node.convert_from,
        node.convert_to)
    camera = lambda v, mode: normalize(('TRANSFORM', v, mode)) if kind == 2 else ('TRANSFORM', v, mode)
    if spaces[0] == 'CAMERA' != spaces[1]: v = camera(upright(v), 8 + min(kind, 1))  # Into the world
    if spaces[0] == 'OBJECT' != spaces[1]: v = 'TRANSFORM', v, kind
    if spaces[1] == 'OBJECT' != spaces[0]: v = 'TRANSFORM', v, 3 + kind  # Out of it
    if spaces[1] == 'CAMERA' != spaces[0]: v = upright(camera(v, 6 + min(kind, 1)))
    return v

def vector_rotate(node, inputs, index):  # Of a vector rotate node about its center, as Cycles'
    vector, center, *rotation = inputs
    if node.rotation_type == 'EULER_XYZ':
        return 'ADD', euler(('SUBTRACT', vector, center), rotation[0], node.invert), center
    axis = normalize(rotation[0]) if node.rotation_type == 'AXIS_ANGLE' else numpy.eye(3)['XYZ'.index(
        node.rotation_type[0])]
    angle = ('SUBTRACT', 0, rotation[-1]) if node.invert else rotation[-1]
    if node.rotation_type == 'AXIS_ANGLE': angle = 'MULTIPLY', angle, ('LESS_THAN', 0, length(rotation[0]))
    return 'ADD', ('ROTATE', ('SUBTRACT', vector, center), axis, angle), center

# Whether a material's shading reads its mesh's MikkTSpace tangent: the renderer reads it in op_NORMAL_MAP, which a
# tangent-space Normal Map and a Tangent node along the UV map make, and in op_HAIR, the hair BSDFs'; through its
# groups, muted nodes too. None, an empty slot's gray, reads none
def reads_tangent(material, seen=None):
    tree = material if isinstance(material, bpy.types.NodeTree) else material and material.node_tree
    seen = seen or set()
    if tree is None or tree in seen: return False
    seen.add(tree)
    return any(node.type == 'NORMAL_MAP' and node.space == 'TANGENT' or node.type == 'TANGENT' and
        node.direction_type == 'UV_MAP' or node.type in ('BSDF_HAIR', 'BSDF_HAIR_PRINCIPLED') or node.type == 'GROUP'
        and reads_tangent(node.node_tree, seen) for node in tree.nodes)

def tangent_maps(material):  # UV map names of connected tangent-space Normal Map and UV Tangent nodes
    output = material and material.node_tree and material.node_tree.get_output_node('CYCLES')
    maps, seen = [], set()
    def walk(socket, groups):
        if not (link := linked_by(socket)) or (key := (link.from_socket, groups)) in seen: return
        seen.add(key)
        node = link.from_node
        if node.mute or node.type == 'REROUTE':
            for passed in passing(link): walk(passed, groups)
        elif node.type == 'SHADERTORGB': return
        elif node.type == 'GROUP_INPUT':
            if groups: walk(groups[-1].inputs[[*node.outputs].index(link.from_socket)], groups[:-1])
        elif node.type == 'GROUP':
            if node.node_tree and node not in groups and (inner := inside_of(node)):
                walk(inner.inputs[[*node.outputs].index(link.from_socket)], (*groups, node))
        else:
            if node.type == 'NORMAL_MAP' and node.space == 'TANGENT' or node.type == 'TANGENT' and \
                    node.direction_type == 'UV_MAP':
                maps.append(node.uv_map)
            for inp in node.inputs:
                if inp.enabled: walk(inp, groups)
    if output:
        for inp in output.inputs: walk(inp, ())
    return maps

# Of a tangent node, as Cycles': radial about an axis through the middle of the generated points, turned into the
# surface's plane, or the active UV map's MikkTSpace tangent; in the world
def tangent(node, inputs, index):
    return ('NORMAL_MAP', numpy.array((1, 0.5, 0.5))) if node.direction_type == 'UV_MAP' else ('CROSS_PRODUCT', (
        'NORMAL',), normalize(('CROSS_PRODUCT', radial(node.axis), ('NORMAL',))))

def radial(axis):  # About y the other way round, as Cycles'
    return 'TRANSFORM', ('CROSS_PRODUCT', numpy.diag((1, -1, 1))['XYZ'.index(axis)], ('SUBTRACT', ('GENERATED',),
        0.5)), 2

def vector(x, y, z):
    return 'ADD', ('ADD', ('MULTIPLY', x, numpy.eye(3)[0]), ('MULTIPLY', y, numpy.eye(3)[1])), \
        ('MULTIPLY', z, numpy.eye(3)[2])

def hashed(*keys):  # Jenkins' hash of up to three keys in [0, 1], as Cycles'
    v = [(0xdeadbeef + (len(keys) << 2) + 13 + key) & 0xFFFFFFFF for key in (*keys, 0, 0)[:3]]
    for t, s, k in ((2, 1, 14), (0, 2, 11), (1, 0, 25), (2, 1, 16), (0, 2, 4), (1, 0, 14), (2, 1, 24)):
        v[t] = ((v[t] ^ v[s]) - (v[s] << k | v[s] >> 32 - k)) & 0xFFFFFFFF
    return v[2] / 0xFFFFFFFF

# Cycles' random offset of noise of the dimensions by the seed, of its point and W, added to them: Jenkins' hash of the
# seed, with each axis but in one dimension, as floats
def offset(seed, dimensions, point, w):
    bits = lambda value: struct.unpack('<I', struct.pack('<f', value))[0]
    shifts = [100 + 100 * hashed(bits(seed), *[bits(axis)] * (dimensions > 1)) for axis in range(dimensions)]
    return ('ADD', point, numpy.array((shifts + [0, 0])[:3])), ('ADD', w, shifts[3] if dimensions == 4 else 0)

# The link an input takes its value by, if any, as Blender: none that is muted, or invalid, which closes a cycle, nor
# one through reroutes and muted nodes that begins at none, nor through them and groups at a Shader to RGB, which
# Cycles, having no such node, leaves out with its links
def fed(socket, groups=()):
    link = linked_by(socket)
    if not link or severed(socket, groups): return None
    if not (link.from_node.type == 'REROUTE' or link.from_node.mute): return link
    return link if any(fed(passed, groups) for passed in passing(link)) else None

EXPORT_CACHE = threading.local()  # Thread-local per-export link index, color names and resolve memo
def export_cache(name): return getattr(EXPORT_CACHE, name, None)
class ExportScope:  # Scopes per-export caches cleanly per thread without leaking across standalone test edits
    def __init__(self, resolved=False): self.resolved = resolved
    def __enter__(self):
        self.prev = export_cache('links'), export_cache('colors'), export_cache('resolved')
        if self.prev[0] is None: EXPORT_CACHE.links = {}
        if self.prev[1] is None:
            EXPORT_CACHE.colors = {a.name for mesh in bpy.data.meshes for a in mesh.color_attributes}
        if self.resolved: EXPORT_CACHE.resolved = {}
    def __exit__(self, *_): EXPORT_CACHE.links, EXPORT_CACHE.colors, EXPORT_CACHE.resolved = self.prev

def has_color_attribute(name):  # Whether any mesh in the scene has a color attribute of the name
    if (colors := export_cache('colors')) is not None: return name in colors
    return any(name in mesh.color_attributes for mesh in bpy.data.meshes)

def linked_by(socket):
    if socket.is_output: return None
    if (links := export_cache('links')) is not None and hasattr(socket, 'as_pointer'):
        tree = socket.id_data
        table = links.get(key := tree.as_pointer())
        if table is None:
            table = {}
            for link in tree.links:
                if link.is_valid and not link.is_muted: table.setdefault(link.to_socket.as_pointer(), link)
            links[key] = table
        return table.get(socket.as_pointer())
    return next((link for link in socket.links if link.is_valid and not link.is_muted), None)

def passing(link):  # The inputs a reroute or muted node passes on as the output linked
    return [passed.from_socket for passed in link.from_node.internal_links if passed.to_socket == link.from_socket] \
        if link.from_node.mute else [link.from_node.inputs[0]]

def severed(socket, groups):
    if not (link := linked_by(socket)): return False
    node = link.from_node
    if node.mute or node.type == 'REROUTE': return any(severed(passed, groups) for passed in passing(link))
    if node.type == 'SHADERTORGB': return bool(skipped(node, value=True))
    index = [*node.outputs].index(link.from_socket) if node.type in ('GROUP', 'GROUP_INPUT') else 0
    if node.type == 'GROUP_INPUT': return bool(groups) and severed(groups[-1].inputs[index], groups[:-1])
    inner = node.type == 'GROUP' and node.node_tree and inside_of(node)
    return bool(inner) and severed(inner.inputs[index], (*groups, node))

def inside_of(node): return next((inner for inner in node.node_tree.nodes if inner.type == 'GROUP_OUTPUT'
    and inner.is_active_output), None)

def point_of(node, value, default=('GENERATED',)):  # A texture node's point: its vector input's value where linked
    return value if fed(node.inputs[0], SIDE['groups']) else default

def skyward(node, inputs):  # A sky node's direction: its vector's, which a sun disc disables, else the generated point,
    # as Blender's engines', or in the world, by whose tree its outermost group or itself lies, the ray's
    free = ('POSITION',) if (*SIDE['groups'], node)[0].id_data == SIDE['world'] else ('GENERATED',)
    return point_of(node, (*inputs, free)[0], free)

# Of a noise texture node of 1D to 4D points, at the generated point without a vector, as Cycles': its fractal, the
# type of which the renderer numbers, at the point distorted by signed noise, for its color also at two offsets
def noise(node, inputs, index):
    get, dimensions, point, w = placed_by(node, inputs, node.noise_dimensions)
    kind = 'UNNORMALIZED' if node.noise_type == 'FBM' and not node.normalize else node.noise_type
    kind = ('FBM', 'UNNORMALIZED', 'MULTIFRACTAL', 'HETERO_TERRAIN', 'HYBRID_MULTIFRACTAL',
        'RIDGED_MULTIFRACTAL').index(kind)
    fractal = lambda p, w, params=vector(get('Detail'), get('Roughness'), get('Lacunarity')), extra=vector(
        get('Offset', 0), get('Gain', 0), kind): ('NOISE', p, params, extra, vector(w, dimensions, 0))
    at = lambda seed, p, w, *kind: fractal(*offset(seed, dimensions, p, w), *kind)  # Offset by the seed
    point, w, distortion = ('MULTIPLY', point, get('Scale')), ('MULTIPLY', w, get('Scale')), get('Distortion')
    if nonzero(distortion):
        signed = [at(seed, point, w, numpy.array((0, 0, 1)), numpy.array((0, 0, 1))) for seed in range(dimensions)]
        point = 'ADD', point, ('MULTIPLY', vector(*(signed + [0, 0])[:3]), distortion)
        if dimensions == 4: w = 'ADD', w, ('MULTIPLY', signed[3], distortion)
    if not index: return fractal(point, w)
    return vector(fractal(point, w), at(dimensions, point, w), at(dimensions + 1, point, w))

# Of a white noise texture node, its value or color, as Cycles'
def white_noise(node, inputs, index):
    return 'WHITE_NOISE', inputs[0], vector(int(node.noise_dimensions[0]), index, inputs[1] if len(inputs) > 1 else 0)

# Of a Voronoi texture node's distance, color, position or W, as Cycles' fractal of 1D to 4D points, at the generated
# point without a vector, normalized by the farthest distance its metric makes; or its distance to edges or n-sphere
# radius
def voronoi(node, inputs, index):
    get, dimensions, point, w = placed_by(node, inputs, node.voronoi_dimensions)
    metric = 0 if dimensions == 1 else ('EUCLIDEAN', 'MANHATTAN', 'CHEBYCHEV', 'MINKOWSKI').index(node.distance)
    feature = ('F1', 'F2', 'SMOOTH_F1', 'DISTANCE_TO_EDGE', 'N_SPHERE_RADIUS').index(node.feature)
    farthest = ('POWER', dimensions, ('DIVIDE', 1, get('Exponent'))) if metric == 3 else (dimensions ** 0.5,
        dimensions, 1)[metric]
    farthest = 'MULTIPLY', ('ADD', 0.5, ('MULTIPLY', 0.5, clamp(get('Randomness')))), ('MULTIPLY', 1 if feature > 2
        else farthest, (2 if feature == 1 else 1) * (node.normalize and feature < 4))
    output = ('Distance', 'Color', 'Position', 'W').index(node.outputs[index].name.replace('Radius', 'Distance'))
    value = ('VORONOI', ('MULTIPLY', point, get('Scale')), vector(feature, metric, get('Exponent', 1)),
        vector(get('Randomness'), get('Smoothness', 0), output), vector(get('Detail', 0),
        get('Roughness', 0), get('Lacunarity', 0)), vector(farthest, ('MULTIPLY', w, get('Scale')), dimensions))
    return ('DIVIDE', value, get('Scale')) if output > 1 else value

def placed_by(node, inputs, dimensions):
    get = dict(zip((socket.name for socket in node.inputs if socket.enabled), inputs)).get
    return get, int(dimensions[0]), *((vector(get('W'), 0, 0), 0) if dimensions == '1D' else (point_of(node,
        get('Vector')), get('W', 0)))

def magic(node, inputs, index):  # Of a magic texture node at the generated point without a vector, as Cycles'
    color = 'MAGIC', point_of(node, inputs[0]), vector(inputs[1], node.turbulence_depth, inputs[2])
    return ('DOT_PRODUCT', color, WEIGHTS['VECTOR']) if index else color

def brick(node, inputs, index):  # Of a brick texture node at the generated point without a vector, as Cycles'
    p, color1, color2, mortar, scale, size, smooth, bias, width, height = inputs
    f = 'BRICK', ('MULTIPLY', point_of(node, p), scale), vector(size, smooth, bias), \
        vector(width, height, node.offset), numpy.array((node.offset_frequency, node.squash, node.squash_frequency))
    tint, factor = ('DOT_PRODUCT', f, numpy.eye(3)[0]), ('DOT_PRODUCT', f, numpy.eye(3)[1])
    return factor if index else mix(mix(color1, color2, tint), mortar, factor)

eased = lambda t: ('MULTIPLY', ('MULTIPLY', t, t), ('SUBTRACT', 3, ('MULTIPLY', t, 2)))
def gradient(node, inputs, index):  # Of a gradient texture node at the generated point without a vector, as Cycles'
    p = point_of(node, inputs[0])
    x, y = ('DOT_PRODUCT', p, numpy.eye(3)[0]), ('DOT_PRODUCT', p, numpy.eye(3)[1])
    r = 'MAXIMUM', ('SUBTRACT', 0.999999, length(p)), 0
    return clamp({'LINEAR': x, 'QUADRATIC': ('MULTIPLY', ('MAXIMUM', x, 0), ('MAXIMUM', x, 0)),
        'EASING': eased(clamp(x)),
        'DIAGONAL': ('MULTIPLY', ('ADD', x, y), 0.5),
        'RADIAL': ('ADD', ('DIVIDE', ('ARCTAN2', y, x), 2 * math.pi), 0.5), 'SPHERICAL': r,
        'QUADRATIC_SPHERE': ('MULTIPLY', r, r)}[node.gradient_type])

def checker(node, inputs, index):  # Of a checker texture node at the generated point without a vector, as Cycles'
    p, color1, color2, scale = inputs
    p = 'MULTIPLY', ('ADD', ('MULTIPLY', point_of(node, p), scale), 1e-6), 0.999999
    factor = absolute(('MODULO', ('DOT_PRODUCT', ('FLOOR', p), numpy.ones(3)), 2))  # Whether the floors' sum is odd
    return factor if index else mix(color2, color1, factor)

def wave(node, inputs, index):  # Of a wave texture node at the generated point without a vector, as Cycles'
    p, scale, distortion, detail, detail_scale, roughness, phase = inputs
    p = 'MULTIPLY', ('ADD', ('MULTIPLY', point_of(node, p), scale), 1e-6), 0.999999
    if node.wave_type == 'BANDS': n = 'DOT_PRODUCT', p, numpy.eye(3)['XYZ'.index(node.bands_direction)] * 20 \
        if node.bands_direction != 'DIAGONAL' else numpy.full(3, 10)
    else: n = 'MULTIPLY', length(('MULTIPLY', p, numpy.ones(3) - numpy.eye(3)['XYZ'.index(node.rings_direction)]
        if node.rings_direction != 'SPHERICAL' else 1)), 20
    n = 'ADD', n, phase
    if nonzero(distortion): n = 'ADD', n, ('MULTIPLY', distortion, ('SUBTRACT',
        ('MULTIPLY', ('NOISE', ('MULTIPLY', p, detail_scale), vector(detail, roughness, 2), numpy.zeros(3),
        numpy.array((0, 3, 0))), 2), 1))
    if node.wave_profile == 'SIN': return 'ADD', 0.5, ('MULTIPLY', 0.5, ('SINE', ('SUBTRACT', n, math.pi / 2)))
    n = 'DIVIDE', n, 2 * math.pi
    return fraction(n) if node.wave_profile == 'SAW' else ('MULTIPLY', absolute(('SUBTRACT', n, ('FLOOR', ('ADD', n,
        0.5)))), 2)

def transform(matrix, point, dynamic=False):  # The point by the affine matrix
    wrap = (lambda v: ('ANIMATED', v)) if dynamic else (lambda v: v)
    return 'ADD', vector(*(('DOT_PRODUCT', point, wrap(numpy.array(row[:3]))) for row in matrix[:3])), \
        wrap(numpy.array(matrix.translation))

def facing(normal):  # Turned toward the incoming direction on the backs of faces, as Cycles' shading normals
    return 'MULTIPLY', normal, ('SUBTRACT', 1, ('MULTIPLY', ('BACKFACING',), 2))

MIRRORED = [False]  # Whether the scene is being exported for a camera mirrored by a negative scale
def upright(point, up=0):  # A point the renderer reads in its camera, which a mirrored one has upside down (ask()), as
    # the scene's camera has it, up the height of what it lies in: a window's 1
    return ('ADD', ('MULTIPLY', point, numpy.array((1.0, -1, 1))), numpy.array((0.0, up, 0))) if MIRRORED[0] else point

def coordinates(node, inputs, index):  # Of a texture coordinate node, as Cycles'
    if index == 3: return transform(node.object.matrix_world.inverted(), ('POSITION',)) if node.object else ('OBJECT',)
    reflection = 'SUBTRACT', ('MULTIPLY', facing(('NORMAL',)), ('MULTIPLY', ('DOT_PRODUCT', facing(('NORMAL',)),
        ('INCOMING',)), 2)), ('INCOMING',)
    return {0: ('GENERATED',), 1: ('TRANSFORM', facing(('NORMAL',)), 5), 4: upright(('CAMERA_POINT',)),
        5: upright(('WINDOW',), 1), 6: reflection}.get(index) or resolve(node.outputs[index])

# Of a bump node: the normal bent by the gradient of its height, there and at points along the triangle, whatever
# filter width, as Cycles'
def bump(node, inputs, index):
    strength, distance, _, height, normal = inputs
    return 'BUMP', normal, height, ('SHIFTED', ('SHIFT', 1), height), ('SHIFTED', ('SHIFT', 2), height), \
        vector(strength, ('MULTIPLY', distance, -1 if node.invert else 1), 0)

# Of a displacement node: its normal by its height above the midlevel, in object space along the normal there, whose
# length the object's scale then stretches, as Cycles'
def displacement(node, inputs, index):
    height, midlevel, scale, normal = inputs
    along = ('TRANSFORM', normal, 5) if node.space == 'OBJECT' else normal
    moved = 'MULTIPLY', along, ('MULTIPLY', ('SUBTRACT', height, midlevel), scale)
    return ('TRANSFORM', moved, 1) if node.space == 'OBJECT' else moved

# Of a gamma node: a channel of 0 or below as it is; white for no gamma where either input varies, as Cycles' shader has
# it, but not of two constants, which it folds channel by channel
def gamma(node, inputs, index):
    raised = mix(inputs[0], ('POWER', *inputs), ('LESS_THAN', 0, inputs[0]))
    varies = any(isinstance(fold(unanimated(value)), tuple) for value in inputs)
    return mix(raised, 1, ('SUBTRACT', 1, ('LESS_THAN', 0, absolute(inputs[1])))) if varies else raised

# Of a light falloff node: its strength by the ray's length to the power of the output's index, smoothed toward the
# ray's start; by no ray (the lights pass's), a unit away, where every output is its strength; without an end that alone
def light_falloff(node, inputs, index):
    if SIDE['length'] == FLT_MAX: return inputs[0]
    distance = mix(1, RAY_LENGTH, ('LESS_THAN', 0, RAY_LENGTH))
    (strength, smooth), squared = inputs, ('MULTIPLY', distance, distance)
    strength = ('MULTIPLY', strength, ('POWER', distance, index)) if index else strength
    return ('MULTIPLY', strength, ('DIVIDE', squared, ('ADD', smooth, squared))) if nonzero(smooth) else strength

def known(tree):  # Every node of the tree one Flex renders, its groups' within; else a light's tree is left as main's
    return all(node.type in NODES or node.type in ('OUTPUT_LIGHT', 'GROUP_INPUT', 'GROUP_OUTPUT', 'FRAME')
        or node.type == 'GROUP' and known(node.node_tree) or any(output.type == 'SHADER' for output in node.outputs)
        for node in tree.nodes)

# Of an ambient occlusion node: the share of its samples' rays about the normal that meet nothing within its distance,
# of 0 the world's, inward where inside. Its samples, not one, as what follows need not be linear in the share
def occlusion(node, inputs, index):
    color, distance, normal = inputs
    if not isinstance(distance, tuple) and not triple(distance).any(): distance = SIDE['distance']
    share = 'OCCLUSION', ('MULTIPLY', facing(normal), -1 if node.inside else 1), vector(distance, node.only_local,
        node.samples)
    return share if index else ('MULTIPLY', color, share)

def fresnel(node, inputs, index):  # Of a fresnel node, as Cycles'
    eta = 'MAXIMUM', inputs[0], 1e-5
    return 'DIELECTRIC', ('DOT_PRODUCT', ('INCOMING',), facing(inputs[1])), mix(eta, ('DIVIDE', 1, eta),
        ('BACKFACING',))

def layer_weight(node, inputs, index):  # Of a layer weight node, as Cycles'
    blend, cosine = inputs[0], ('DOT_PRODUCT', ('INCOMING',), facing(inputs[1]))
    if not index:
        eta = 'MAXIMUM', ('SUBTRACT', 1, blend), 1e-5
        return 'DIELECTRIC', cosine, mix(('DIVIDE', 1, eta), eta, ('BACKFACING',))
    blend = 'MINIMUM', ('MAXIMUM', blend, 0), 1 - 1e-5
    exponent = mix(('DIVIDE', 0.5, ('SUBTRACT', 1, blend)), ('MULTIPLY', blend, 2), ('LESS_THAN', blend, 0.5))
    return 'SUBTRACT', 1, ('POWER', absolute(cosine), exponent)

def lookup(node, f, k):  # Component k of a curves node's colors f along them, beyond them extended or extrapolated
    inside = 'DOT_PRODUCT', ('IMAGE_LINEAR', ('ADD', ('MULTIPLY', clamp(f), 255 / 256), 0.5 / 256), node), \
        numpy.eye(3)[k]
    if node.mapping.extend != 'EXTRAPOLATED': return inside
    colors = numpy.array(table(node))[:, k]
    below = 'SUBTRACT', colors[0], ('MULTIPLY', f, (colors[0] - colors[1]) * 255)
    above = 'ADD', colors[255], ('MULTIPLY', ('SUBTRACT', f, 1), (colors[255] - colors[254]) * 255)
    return mix(mix(inside, above, ('LESS_THAN', 1, f)), below, ('LESS_THAN', f, 0))

def curves(node, inputs, index):  # Of an RGB, vector or float curves node, each channel along its curve, as Cycles'
    factor, value = inputs
    if node.type == 'CURVE_FLOAT' and not any(isinstance(fold(v), tuple) for v in inputs):
        rebuilt(node.mapping)
        looked = node.mapping.evaluate(node.mapping.curves[0], float(triple(fold(value))[0]))
        return mix(value, between(looked, node.mapping.clip_min_y, node.mapping.clip_max_y)
            if node.mapping.use_clip else looked, factor)
    low, high = span(node)
    f = 'DIVIDE', ('SUBTRACT', value, low), high - low
    looked = lookup(node, f, 0) if node.type == 'CURVE_FLOAT' else vector(*(lookup(node, ('DOT_PRODUCT', f,
        numpy.eye(3)[k]), k) for k in range(3)))
    return mix(value, looked, factor)

# Of a normal map node, as Cycles': its strength scaling the normal in tangent space, else fading into it
def normal_map(node, inputs, index):
    strength, color = inputs
    if node.space == 'TANGENT':
        if getattr(node, 'convention', 'OPENGL') == 'DIRECTX':  # Its green the other way
            color = 'ADD', ('MULTIPLY', color, numpy.array((1, -1, 1))), numpy.array((0, 1, 0))
        color = 'ADD', ('MULTIPLY', ('SUBTRACT', color, 0.5), vector(strength, strength, clamp(strength))), \
            ('MULTIPLY', ('SUBTRACT', 1, clamp(strength)), numpy.array((0, 0, 0.5)))
        return 'NORMAL_MAP', ('ADD', color, 0.5)
    color = normalize(('MULTIPLY', ('SUBTRACT', ('MULTIPLY', color, 2), 1), numpy.array((1, -1, -1))
        if 'BLENDER' in node.space else 1))
    if 'OBJECT' in node.space: color = 'TRANSFORM', color, 2
    return normalize(mix(('NORMAL',), color, ('MAXIMUM', strength, 0)))

# Color or alpha of an image node at its vector, projected and extended, pink when missing, of an environment node along
# its projected direction, by default its position's from the world's origin, as Blender's. Cycles dissociates colors
# from their alpha where reading it unless the image packs channels, ignores its alpha, which is one then, or holds data.
def image(node, inputs, index):
    name, node = node.image and node.image.name, sequenced(node)
    if name and isinstance(node, Framed) and not node.image:
        SKIPPED[f"missing files of the image '{name}' (pink)"] = True
    if not (node.image and decoded(node.image).size[0]): return numpy.array((1, 0, 1))
    source = ImageRead(node, point_of(node, inputs[0], ('UV',)))
    point = point_of(node, inputs[0], ('UV',))
    if node.type == 'TEX_ENVIRONMENT':
        point = node.projection, point_of(node, inputs[0], ('POSITION',))
    elif node.projection in ('SPHERE', 'TUBE'):  # Around the center of the unit cube
        x, y, z = (('DOT_PRODUCT', ('SUBTRACT', ('MULTIPLY', point, 2), 1), axis) for axis in numpy.eye(3))
        around = ('ADD', 0.5, ('DIVIDE', ('ARCTAN2', x, y), -2 * math.pi)), ('ADD', ('MULTIPLY', z, 0.5), 0.5)
        if node.projection == 'SPHERE': around = around[0], ('SUBTRACT', 1, ('DIVIDE', ('ARCCOSINE', ('MULTIPLY', z,
            COMPOSITES['INVERSE_SQRT'](('ADD', ('ADD', ('MULTIPLY', x, x), ('MULTIPLY', y, y)), ('MULTIPLY', z, z))))),
            math.pi))
        point = vector(*around, 0)
    elif node.projection == 'BOX':  # Of a sample along each axis of the object, by Cycles' weights of the normal
        normal = 'TRANSFORM', facing(('NORMAL',)), 5
        weights = 'BOX', normal, node.projection_blend
        x, y, z, nx, ny, nz = (('DOT_PRODUCT', v, axis) for v in (point, normal) for axis in numpy.eye(3))
        flip = lambda c, n, positive: mix(c, ('SUBTRACT', 1, c), ('LESS_THAN', 0, n) if positive
            else ('LESS_THAN', n, 0))
        uvs = (flip(y, nx, False), z), (flip(x, ny, True), z), (flip(y, nz, True), x)
        terms = [('MULTIPLY', ('DOT_PRODUCT', weights, axis), sample(source, index, vector(u, v, 0)))
            for axis, (u, v) in zip(numpy.eye(3), uvs)]
        return 'ADD', ('ADD', terms[0], terms[1]), terms[2]
    return sample(source, index, point)

def sample(source, index, point):  # Of an image node at a point, as Cycles reads images
    node = source.node
    read = lambda name: (name + {'Linear': '_LINEAR', 'Cubic': '_CUBIC', 'Smart': '_CUBIC'}.get(node.interpolation,
        ''), point, source)
    if index or node.image.alpha_mode in (
            'CHANNEL_PACKED', 'NONE') or node.image.colorspace_settings.is_data: return read(('IMAGE', 'ALPHA')[index])
    return 'UNASSOCIATE', read('IMAGE'), read('ALPHA')

# The nodes resolved exactly: the expression of an output by its index, given those of the node's enabled inputs. An
# image is read at the UV without a vector and is pink when missing; mixes blend plainly unless by an operation. Added
# shaders sum their iors' excess over 1, as Cycles sums their reflections. Of UV maps only the active one is known.
NODES = {'NORMAL_MAP': normal_map, 'REROUTE': lambda node, inputs, index: inputs[0],
    'TEX_IMAGE': image,
    'VALTORGB': lambda node, inputs, index: (('ALPHA' if index else 'IMAGE')
        + ('_LINEAR' if node.color_ramp.interpolation != 'CONSTANT' else ''),
        ('ADD', ('MULTIPLY', clamp(inputs[0]), 255 / 256), 0.5 / 256), node),
    'INVERT': lambda node, inputs, index: mix(inputs[1], ('SUBTRACT', 1, inputs[1]), inputs[0]),
    'GAMMA': gamma,
    'BRIGHTCONTRAST': lambda node, inputs, index: ('MAXIMUM', ('ADD', ('MULTIPLY', inputs[0], ('ADD', 1, inputs[2])),
        ('SUBTRACT', inputs[1], ('MULTIPLY', inputs[2], 0.5))), 0),
    'RGBTOBW': lambda node, inputs, index: ('DOT_PRODUCT', inputs[0], WEIGHTS['RGBA']),
    'BLACKBODY': lambda node, inputs, index: blackbody(inputs[0], node),
    'TEX_SKY': lambda node, inputs, index: ('IMAGE_LINEAR', ('EQUIRECTANGULAR', skyward(node, inputs),
        *(1,)[:node.sky_type == 'HOSEK_WILKIE']), node) if node.sky_type in ('HOSEK_WILKIE', 'MULTIPLE_SCATTERING')
        else skipped(node, node.sky_type, 0),
    # Along its direction, sky()'s rows, or scattered_sky()'s equirectangular image; other skies black
    'WAVELENGTH': wavelength,
    'HUE_SAT': lambda node, inputs, index: hue_saturation(*inputs),
    # HSL's Saturation is infinite where the largest and smallest channel add to 0 or 2, as Cycles has it, and zero times
    # that no number: held to 1, the most a Hue and a Lightness are, for those two
    'SEPARATE_COLOR': lambda node, inputs, index: ('DOT_PRODUCT', ('MINIMUM', MODES['HSL'][0](inputs[0]), 1)
        if node.mode == 'HSL' and index != 1 else MODES[node.mode][0](inputs[0]), numpy.eye(3)[index]),
    'COMBINE_COLOR': lambda node, inputs, index: MODES[node.mode][1](NODES['COMBXYZ'](node, inputs, index)),
    'CURVE_RGB': curves, 'CURVE_VEC': curves, 'CURVE_FLOAT': curves,
    'MIX': blend, 'MAP_RANGE': map_range, 'CLAMP': lambda node, inputs, index: between(*inputs)
        if node.clamp_type == 'RANGE' else ('MINIMUM', ('MAXIMUM', inputs[0], inputs[1]), inputs[2]),
    'ADD_SHADER': lambda node, inputs, index: added(*inputs),
    'MATH': lambda node, inputs, index: (node.operation, *inputs) if OPS.get(node.operation)
        else COMPOSITES[node.operation](*inputs) if node.operation in COMPOSITES else inputs[0],
    'SEPXYZ': lambda node, inputs, index: ('DOT_PRODUCT', inputs[0], numpy.eye(3)[index]),
    'COMBXYZ': lambda node, inputs, index: vector(*inputs),
    'MAPPING': mapping, 'VECTOR_ROTATE': vector_rotate, 'VECT_TRANSFORM': vector_transform, 'TANGENT': tangent,
    'TEX_COORD': coordinates, 'CAMERA': lambda node, inputs, index: (normalize(upright(('CAMERA_POINT',))),
        ('DOT_PRODUCT', ('CAMERA_POINT',), numpy.eye(3)[2]), length(('CAMERA_POINT',)))[index],
    'NEW_GEOMETRY': lambda node, inputs, index: {0: ('POSITION',), 1: facing(('NORMAL',)), 4: ('INCOMING',),
        6: ('BACKFACING',)}.get(index) or resolve(node.outputs[index]),
    'FRESNEL': fresnel, 'LAYER_WEIGHT': layer_weight, 'BUMP': bump, 'LIGHT_FALLOFF': light_falloff,
    # Its direction, which its Normal output stores, or the cosine of its input to it, of length 1 both
    'NORMAL': lambda node, inputs, index: ('DOT_PRODUCT', normalize(inputs[0]), normalize(resolve(node.outputs[0])))
        if index else normalize(resolve(node.outputs[0])),
    'AMBIENT_OCCLUSION': occlusion,
    'DISPLACEMENT': displacement,
    'VERTEX_COLOR': lambda node, inputs, index: ('VERTEX_ALPHA',) if index else ('VERTEX_COLOR',),
    'OBJECT_INFO': lambda node, inputs, index: ('OBJECT_INFO', index),
    'HAIR_INFO': lambda node, inputs, index: ('HAIR_INFO', index),
    'ATTRIBUTE': lambda node, inputs, index: ('UV',) if node.attribute_name == 'surface_uv_coordinate' and index < 2
        else instanced(key, index) if (key := (node.attribute_name, node.attribute_type)) in INSTANCER
        else read if node.attribute_type == 'GEOMETRY' and (read := grid(node.attribute_name, ('color', 'color',
        'float', 'alpha')[index])) is not None
        else (('VERTEX_COLOR',), ('VERTEX_COLOR',), ('DOT_PRODUCT', ('VERTEX_COLOR',),
        WEIGHTS['VECTOR']), ('VERTEX_ALPHA',))[index] if node.attribute_type == 'GEOMETRY' and has_color_attribute(
        node.attribute_name) else resolve(node.outputs[index]),
    'VOLUME_INFO': lambda node, inputs, index: grid(('color', 'density', 'flame', 'temperature')[index],  # A fluid
        'color' if index == 0 else 'float') or 0,  # domain's grids by name; 0 elsewhere
    'LIGHT_PATH': lambda node, inputs, index: {8: SIDE['length'], 9: RAY_DEPTH, 12: RAY_PASSES}.get(index) or (
        ('LIGHT_PATH', index) if index in (0, 1, 2, 3, 5, 6) else resolve(node.outputs[index])),
    'TEX_NOISE': noise, 'TEX_WHITE_NOISE': white_noise, 'TEX_GRADIENT': gradient, 'TEX_CHECKER': checker,
    'TEX_WAVE': wave, 'TEX_VORONOI': voronoi, 'TEX_MAGIC': magic, 'TEX_BRICK': brick,
    # Its strength by its profile along its vector, without one the incoming direction in object space, as Cycles'
    'TEX_IES': lambda node, inputs, index: ('MULTIPLY', inputs[1], 100 if table(node) is None else ('IES',
        point_of(node, inputs[0], ('TRANSFORM', ('INCOMING',), 5)), node))}
NODES |= {'TEX_ENVIRONMENT': NODES['TEX_IMAGE'], 'MIX_SHADER': NODES['MIX'], 'MIX_RGB': NODES['MIX'],
    'VECT_MATH': NODES['MATH']}

def oso(node):  # A Script node's bytecode: the one its update stored, else its script compiled by Blender's own OSL
    if node.bytecode: return node.bytecode
    with tempfile.TemporaryDirectory() as folder:
        source, compiled = os.path.join(folder, 'script.osl'), os.path.join(folder, 'script.oso')
        if node.mode == 'EXTERNAL': source = bpy.path.abspath(node.filepath, library=node.id_data.library)
        else: open(source, 'w').write(node.script.as_string())
        if not _cycles.osl_compile(source, compiled): raise ValueError(f"Flex: the script of node '{node.name}' does not "
            'compile')
        return open(compiled).read()

def program(text):  # Of OSO bytecode: per symbol its kind, type and values; its main code's steps, operands and jumps,
    # and the number of its first step, as jumps number the steps of every code section in order
    symbols, steps, main, first, count = {}, [], False, 0, 0
    for line in text.split('\n'):
        fields, words = line.split('\t'), line.split('%')[0].split()
        if line.startswith('code '):
            main = line == 'code ___main___'
            if main: first = count
        elif fields[0] in ('param', 'oparam', 'local', 'temp', 'global', 'const'):
            given = fields[3] if len(fields) > 3 and not fields[3].startswith('%') else ''
            symbols[fields[2]] = fields[0], fields[1], given[1:-1] if given.startswith('"') else [*map(float,
                given.split())]
        elif line.startswith('\t') and words:
            count += 1
            if main: steps.append((words[0], [w for w in words[1:] if not w.lstrip('-').isdigit()],
                [int(w) for w in words[1:] if w.lstrip('-').isdigit()]))
    return symbols, steps, first
SOCKETS = {'float': 'NodeSocketFloat', 'int': 'NodeSocketInt', 'string': 'NodeSocketString', 'color': 'NodeSocketColor',
    'point': 'NodeSocketVector', 'vector': 'NodeSocketVector', 'normal': 'NodeSocketVector',
    'closure color': 'NodeSocketShader'}  # The socket of each parameter type, as Cycles' (oslquery's) make them

# OSL's steps on values as the expressions the Math and Vector Math nodes make of the same operations, OSL's own where
# it differs from theirs: mod floored, logarithms of base e by default and of FLT_MIN at most, smoothstep 1 from its
# upper edge on
# Derivative of an expression along the direction t at the hit, by each step's chain rule: of a constant or a value
# constant over the triangle 0, of the position t, of a step constant between its jumps 0; steps without a rule refused.
# A term of a zero derivative is left out, not kept as a step on a per-hit value (dot(P, 0)) that never folds. Each
# shared part derived once and its derivative shared, by memo, as mapped and fold do: a program's DAG not a tree
def derivative(e, t, refused, memo=None):
    if not isinstance(e, tuple) or e[0] in ('TRIANGLE', 'FOOTPRINT', 'LESS_THAN', 'FLOOR'): return 0
    memo = {} if memo is None else memo
    if id(e) not in memo: memo[id(e)] = e, chain_rule(e, t, refused, memo)  # e kept, its id not reused
    return memo[id(e)][1]

def chain_rule(e, t, refused, memo):
    d, op, a = lambda x: derivative(x, t, refused, memo), e[0], e[1:]
    zero = lambda x: not isinstance(x, tuple) and not numpy.any(x)
    add = lambda x, y: x if zero(y) else y if zero(x) else ('ADD', x, y)
    sub = lambda x, y: x if zero(y) else ('SUBTRACT', 0, y) if zero(x) else ('SUBTRACT', x, y)
    step = lambda op, x, y: 0 if zero(x) or zero(y) else (op, x, y)  # Of a zero factor 0
    product = lambda a, b: add(step('MULTIPLY', d(a), b), step('MULTIPLY', a, d(b)))
    rules = {'POSITION': lambda: t, 'ADD': lambda: add(d(a[0]), d(a[1])),
        'SUBTRACT': lambda: sub(d(a[0]), d(a[1])), 'MULTIPLY': lambda: product(*a),
        'MULTIPLY_ADD': lambda: add(product(a[0], a[1]), d(a[2])),
        'DIVIDE': lambda: (lambda n: 0 if zero(n) else ('DIVIDE', n, ('MULTIPLY', a[1], a[1])))(
            sub(step('MULTIPLY', d(a[0]), a[1]), step('MULTIPLY', a[0], d(a[1])))),
        **{op: (lambda op: lambda: add(step(op, d(a[0]), a[1]), step(op, a[0], d(a[1]))))(op) for op in (
            'DOT_PRODUCT', 'CROSS_PRODUCT')},
        'SINE': lambda: step('MULTIPLY', ('COSINE', a[0]), d(a[0])),
        'COSINE': lambda: step('MULTIPLY', ('SUBTRACT', 0, ('SINE', a[0])), d(a[0])),
        'EXPONENT': lambda: step('MULTIPLY', e, d(a[0])),
        'LOGARITHM': lambda: step('DIVIDE', d(a[0]), ('MULTIPLY', a[0], math.log(fold(a[1])))),
        'POWER': lambda: step('MULTIPLY', ('MULTIPLY', a[1], ('POWER', a[0], ('SUBTRACT', a[1], 1))), d(a[0])),
        'MAXIMUM': lambda: either(('LESS_THAN', a[0], a[1]), d(a[1]), d(a[0])),
        'MINIMUM': lambda: either(('LESS_THAN', a[0], a[1]), d(a[0]), d(a[1])),
        'MODULO': lambda: d(a[0]),
        'SELECT': lambda: either(a[0], d(a[1]), d(a[2]))}
    either = lambda c, x, y: 0 if zero(x) and zero(y) else ('SELECT', c, x, y)
    if op not in rules or op in ('POWER', 'LOGARITHM') and isinstance(fold(a[1]), tuple):  # Of a varying exponent or
        refused(f'the derivative of {op}')  # base too
    return rules[op]()
# The footprint's frame at the hit, as Cycles' make_orthonormals of the face's normal toward the ray: a = (1, 1, 1) x N
# unless N lies along (1, 1, 1), then (-1, 1, 1) x N, made unit, b = N x a => a x b = N
FRAME = (lambda n: (lambda c: (lambda a: (a, ('CROSS_PRODUCT', n, a)))(normalize(('SELECT', ('DOT_PRODUCT', c, c), c,
    ('CROSS_PRODUCT', numpy.array([-1.0, 1, 1]), n)))))(('CROSS_PRODUCT', numpy.ones(3), n)))(('TRIANGLE', 0))
# OSL's derivatives as Cycles' compact ones, over the hit's footprint, of width w (FOOTPRINT) along FRAME's tangents:
# Dx(e) = w D(e, t1), Dy(e) = w D(e, t2) => filterwidth(e) = sqrt(Dx(e)^2 + Dy(e)^2), area(p) = |Dx(p) x Dy(p)|,
# calculatenormal(p) = Dx(p) x Dy(p), of P w^2 N, the face's normal toward the ray, as Cycles'; of a zero D 0, no
# step
DX, DY = ((lambda t: lambda e, d: (lambda g: g if isinstance(g, (int, float)) and g == 0 else ('MULTIPLY',
    ('FOOTPRINT',), g))(d(e, t)))(t) for t in FRAME)
DERIVED = {'Dx': DX, 'Dy': DY, 'filterwidth': lambda e, d: (lambda x, y: COMPOSITES['SQRT'](('ADD', ('MULTIPLY', x, x),
    ('MULTIPLY', y, y))))(DX(e, d), DY(e, d)), 'area': lambda p, d: length(('CROSS_PRODUCT', DX(p, d), DY(p, d))),
    'calculatenormal': lambda p, d: ('CROSS_PRODUCT', DX(p, d), DY(p, d))}
LOWERED = {'add': 'ADD', 'sub': 'SUBTRACT', 'mul': 'MULTIPLY', 'div': 'DIVIDE', 'fmod': 'MODULO', 'min': 'MINIMUM',
    'max': 'MAXIMUM', 'floor': 'FLOOR', 'pow': 'POWER', 'exp': 'EXPONENT', 'sin': 'SINE', 'cos': 'COSINE',
    'tan': 'TANGENT', 'asin': 'ARCSINE', 'acos': 'ARCCOSINE', 'atan': 'ARCTANGENT', 'atan2': 'ARCTAN2', 'sinh': 'SINH',
    'cosh': 'COSH', 'tanh': 'TANH', 'dot': 'DOT_PRODUCT', 'cross': 'CROSS_PRODUCT', 'lt': 'LESS_THAN'}
SMOOTHSTEP = lambda e0, e1, x: ('ADD', ('MULTIPLY', (lambda t: ('MULTIPLY', ('MULTIPLY', t, t), ('SUBTRACT', 3,
    ('MULTIPLY', t, 2))))(clamp(('DIVIDE', ('SUBTRACT', x, e0), ('SUBTRACT', e1, e0)))), ('LESS_THAN', x, e1)),
    ('SUBTRACT', 1, ('LESS_THAN', x, e1)))
OSL = {**{name: (lambda op: lambda *a: (op, *a))(op) for name, op in LOWERED.items()},
    'neg': lambda a: ('SUBTRACT', 0, a), 'mod': COMPOSITES['FLOORED_MODULO'], 'abs': absolute, 'fabs': absolute,
    'sign': COMPOSITES['SIGN'], 'ceil': COMPOSITES['CEIL'], 'trunc': COMPOSITES['TRUNC'],
    'step': lambda e, x: ('SUBTRACT', 1, ('LESS_THAN', x, e)), 'smoothstep': SMOOTHSTEP, 'mix': mix,
    'sqrt': COMPOSITES['SQRT'], 'inversesqrt': COMPOSITES['INVERSE_SQRT'], 'exp2': lambda a: ('POWER', 2, a),
    **{name: (lambda base: lambda a: ('LOGARITHM', ('MAXIMUM', a, FLT_MIN), base))(base) for name, base in
        (('log', math.e), ('log2', 2), ('log10', 10))},
    'radians': COMPOSITES['RADIANS'], 'degrees': COMPOSITES['DEGREES'],
    'length': length, 'distance': COMPOSITES['DISTANCE'], 'normalize': normalize, 'gt': COMPOSITES['GREATER_THAN'],
    'le': lambda a, b: ('SUBTRACT', 1, ('LESS_THAN', b, a)), 'ge': lambda a, b: ('SUBTRACT', 1, ('LESS_THAN', a, b)),
    'eq': lambda a, b: ('SUBTRACT', 1, ('ADD', ('LESS_THAN', a, b), ('LESS_THAN', b, a))),
    'neq': lambda a, b: ('ADD', ('LESS_THAN', a, b), ('LESS_THAN', b, a)), 'assign': lambda a: a,
    'select': lambda a, b, c: ('SELECT', c, b, a), 'backfacing': lambda: ('BACKFACING',),
    'luminance': lambda c: ('DOT_PRODUCT', c, WEIGHTS['RGBA']),
    'round': lambda a: (lambda m: ('MULTIPLY', COMPOSITES['SIGN'](a), ('ADD', ('FLOOR', m), ('SUBTRACT', 1, (
        'LESS_THAN', ('SUBTRACT', m, ('FLOOR', m)), 0.5)))))(absolute(a)),  # Half away from 0, its fraction tested
    # apart from its floor, as C's roundf: |x| + 0.5 rounds 0.49999997 up in a float
    'hypot': lambda *a: COMPOSITES['SQRT'](functools.reduce(lambda s, x: ('ADD', s, ('MULTIPLY', x, x)), a[1:],
        ('MULTIPLY', a[0], a[0])))}
INTS = {'assign': lambda a: a, 'add': int.__add__, 'sub': int.__sub__, 'mul': int.__mul__, 'neg': int.__neg__,
    'div': lambda a, b: int(a / b) if b else 0, 'lt': int.__lt__, 'gt': int.__gt__, 'le': int.__le__, 'ge': int.__ge__,
    'eq': int.__eq__, 'neq': int.__ne__}  # On constants alone, as C's
TRIPLES = ('color', 'point', 'vector', 'normal')
FLT_MIN = 1.1754944e-38  # OSL's logarithms clamp their argument up to it
FLT_MAX = 3.4028235e38  # The length of a ray without an end, to a sun or the world, as Cycles'
PROGRAMS = {}  # Of each Script node met in an export, by its pointer, its bytecode's program: compiled once an export
LOOPS = 1024  # Iterations a loop unrolls at most
DEPTH = 200  # Steps a script's output may lie deep, the exporter's walks of expressions recursing per step
# The shading point's globals: P, N and I as the Geometry node gives them, OSL's I pointing in, against Incoming; time
# at the shutter's middle, Flex having no motion blur; Ng, u, v, dPdu and dPdv of the hit's triangle
GLOBALS = {'P': ('POSITION',), 'N': facing(('NORMAL',)), 'I': ('MULTIPLY', ('INCOMING',), -1), 'time': 0.5,
    'Ng': ('TRIANGLE', 0), 'u': ('DOT_PRODUCT', ('TRIANGLE', 1), numpy.eye(3)[0]), 'v': ('DOT_PRODUCT', ('TRIANGLE', 1),
    numpy.eye(3)[1]), 'dPdu': ('TRIANGLE', 2), 'dPdv': ('TRIANGLE', 3)}
# Of getattribute, the attributes Flex exports by Blender's names: the Texture Coordinate, Object Info and Light Path
# nodes' outputs
ATTRIBUTES = {'geom:generated': ('GENERATED',), 'geom:uv': ('UV',), **{f'object:{name}': ('OBJECT_INFO', k)
    for name, k in (('location', 0), ('color', 1), ('alpha', 2), ('index', 3), ('random', 5))}, 'NDC': ('WINDOW',),
    'path:ray_length': RAY_LENGTH, 'path:ray_depth': RAY_DEPTH, 'path:transparent_depth': RAY_PASSES}
# Of a closure, the node drawing it: its type, its inputs by Blender's names, defaults and order, and its arguments'
# inputs by name; the closure's weight its Color; a normal argument of N the node's own, unlinked
NORMAL, TANGENT, SMOOTH = ('Normal', 'VECTOR', 0), ('Tangent', 'VECTOR', 0), ('Roughness', 'VALUE', 0)
SOCKETS_OF = {'EMISSION': (('Color', 'RGBA', 1), ('Strength', 'VALUE', 1)),
    'BACKGROUND': (('Color', 'RGBA', 0.8), ('Strength', 'VALUE', 1)),
    'BSDF_DIFFUSE': (('Color', 'RGBA', 0.8), SMOOTH, NORMAL),
    'BSDF_TRANSLUCENT': (('Color', 'RGBA', 0.8), NORMAL),
    'BSDF_GLOSSY': (('Color', 'RGBA', 0.8), ('Roughness', 'VALUE', 0.5), ('Anisotropy', 'VALUE', 0),
        ('Rotation', 'VALUE', 0), NORMAL, TANGENT),
    'BSDF_REFRACTION': (('Color', 'RGBA', 1), SMOOTH, ('IOR', 'VALUE', 1.45),
        NORMAL),
    'BSDF_GLASS': (('Color', 'RGBA', 1), SMOOTH, ('Anisotropy', 'VALUE', 0),
        ('Rotation', 'VALUE', 0), ('IOR', 'VALUE', 1.5), NORMAL, TANGENT,
        ('Thin Film Thickness', 'VALUE', 0), ('Thin Film IOR', 'VALUE', 1.33)),
    'BSDF_TRANSPARENT': (('Color', 'RGBA', 1),),
    'BSDF_SHEEN': (('Color', 'RGBA', 0.8), ('Roughness', 'VALUE', 0.5), NORMAL),
    'BSDF_TOON': (('Color', 'RGBA', 0.8), ('Size', 'VALUE', 0.5), ('Smooth', 'VALUE', 0), NORMAL),
    'BSDF_METALLIC': (('Base Color', 'RGBA', 0.8), ('Roughness', 'VALUE', 0.5), ('Anisotropy', 'VALUE', 0),
        ('Rotation', 'VALUE', 0), NORMAL, TANGENT, ('Edge Tint', 'RGBA', 1)),
    'SUBSURFACE_SCATTERING': (('Color', 'RGBA', 0.8), ('Scale', 'VALUE', 1), ('Radius', 'VECTOR', 1),
        ('IOR', 'VALUE', 1.4), ('Roughness', 'VALUE', 1), ('Anisotropy', 'VALUE', 0), NORMAL),
    'VOLUME_COEFFICIENTS': (('Absorption Coefficients', 'VECTOR', 0), ('Scatter Coefficients', 'VECTOR', 0),
        ('Anisotropy', 'VALUE', 0), ('Emission Coefficients', 'VECTOR', 0))}
def conductance(n, k):  # A conductor's reflectance at normal incidence, by its complex IOR
    k = 'MULTIPLY', k, k
    return 'DIVIDE', ('ADD', ('MULTIPLY', ('SUBTRACT', n, 1), ('SUBTRACT', n, 1)), k), \
        ('ADD', ('MULTIPLY', ('ADD', n, 1), ('ADD', n, 1)), k)
named = lambda *names: lambda a: dict(zip(names, a))
BSSRDF = {'ior': 'IOR', 'anisotropy': 'Anisotropy', 'roughness': 'Roughness'}  # Of bssrdf's options, their inputs
CLOSURES = {'emission': ('EMISSION', lambda a: {}), 'background': ('BACKGROUND', lambda a: {}),
    'diffuse': ('BSDF_DIFFUSE', named('Normal')),
    'oren_nayar': ('BSDF_DIFFUSE', named('Normal', 'Roughness')),
    'translucent': ('BSDF_TRANSLUCENT', named('Normal')),
    'reflection': ('BSDF_GLOSSY', lambda a: {'Normal': a[0], 'Roughness': 0}),
    'refraction': ('BSDF_REFRACTION', named('Normal', 'IOR')),
    'transparent': ('BSDF_TRANSPARENT', lambda a: {}),
    'sheen_bsdf': ('BSDF_SHEEN', named('Normal', 'Color', 'Roughness')),
    'oren_nayar_diffuse_bsdf': ('BSDF_DIFFUSE', named('Normal', 'Color', 'Roughness')),
    'translucent_bsdf': ('BSDF_TRANSLUCENT', named('Normal', 'Color')),
    'transparent_bsdf': ('BSDF_TRANSPARENT', lambda a: {}), 'uniform_edf': ('EMISSION', named('Color')),
    'ashikhmin_velvet': ('BSDF_SHEEN', named('Normal', 'Roughness')),
    **{f'{part}_toon': ('BSDF_TOON', named('Normal', 'Size', 'Smooth')) for part in ('diffuse',
        'glossy')},
    # conductor_bsdf(N, U, alpha x and y, IOR, extinction, distribution) and microfacet_f82_tint(distribution, N, U,
    # alpha x and y, F0, F82) by the Metallic BSDF of the F82 model, its Base Color the conductor's reflectance at
    # normal incidence or F0, as Flex draws a physical conductor; bssrdf(method, N, radius, albedo, its options) and
    # subsurface_bssrdf(N, albedo, radius, anisotropy) by the Subsurface Scattering node of scale 1
    'conductor_bsdf': ('BSDF_METALLIC', lambda a: {'Normal': a[0], 'Roughness': ('POWER', a[2], 0.5),
        'Base Color': conductance(a[4], a[5])}),
    'microfacet_f82_tint': ('BSDF_METALLIC', lambda a: {'Normal': a[1], 'Roughness': ('POWER', a[3], 0.5),
        'Base Color': a[5], 'Edge Tint': a[6]}),  # Its F82 tint as the surface's specular tint, as Principled's
    'bssrdf': ('SUBSURFACE_SCATTERING', lambda a: {'Normal': a[1], 'Radius': a[2], 'Color': a[3], 'Scale': 1,
        **{BSSRDF[o]: v for o, v in zip(a[4::2], a[5::2])}}),
    'subsurface_bssrdf': ('SUBSURFACE_SCATTERING', lambda a: {'Normal': a[0], 'Color': a[1], 'Radius': a[2],
        'Anisotropy': a[3], 'Scale': 1}),
    # absorption() and henyey_greenstein(g) of a medium together by one Volume Coefficients node, their weights
    # summed as its coefficients per unit length
    **dict.fromkeys(('absorption', 'henyey_greenstein', 'coefficients'), ('VOLUME_COEFFICIENTS', lambda a: {
        'Absorption Coefficients': a[0], 'Scatter Coefficients': a[1], 'Anisotropy': a[2]})),
    # microfacet(distribution, N, U, alpha x and y, eta, refract): reflection, refraction or both by refract; Blender's
    # roughness the root of alpha
    'microfacet': (lambda a: ('BSDF_GLOSSY', 'BSDF_REFRACTION', 'BSDF_GLASS')[a[6]],
        lambda a: {'Normal': a[1], 'Roughness': ('POWER', a[3], 0.5), **({'IOR': a[5]} if a[6] else {})})}
# Of a closure, its node's options other than a Multiscatter GGX distribution: the Sheen BSDF's and Toon BSDF's
OPTIONS = {'ashikhmin_velvet': {'distribution': 'ASHIKHMIN', 'sigma': True},  # Its Roughness a sigma, past 1 too
    'diffuse_toon': {'component': 'DIFFUSE'}, 'glossy_toon': {'component': 'GLOSSY'},
    'conductor_bsdf': {'fresnel_type': 'F82'}, 'microfacet_f82_tint': {'fresnel_type': 'F82'},
    'coefficients': {'phase': 'HENYEY_GREENSTEIN'}}
NODES['GIVEN'] = lambda node, inputs, index: node.value  # A closure's argument, as an input linked to its value
def linked(source):  # A stand-in input linked to the output of a stand-in node
    taker = Default(source.outputs[0].name, source.outputs[0].type, None)
    taker.links = [types.SimpleNamespace(is_valid=True, is_muted=False, from_socket=source.outputs[0],
        from_node=source)]
    return taker
def surfaced(closures):  # Of a script's closure value, its weighted closures, the surface the nodes drawing them make
    media = [c for c in closures if c[0] in ('absorption', 'henyey_greenstein')]  # Where the first was, of one
    if media:  # asymmetry
        summed = lambda name: functools.reduce(lambda a, w: ('ADD', a, w), [1 if w is None else w for n, _, w in media
            if n == name] or [0])
        gs = [a[0] for n, a, _ in media if n == 'henyey_greenstein'] or [0]
        if any(g is not gs[0] and (isinstance(g, tuple) or isinstance(gs[0], tuple) or numpy.any(g != gs[0]))
                for g in gs): raise ValueError("Flex: a script's Henyey-Greenstein closures differ in asymmetry")
        at = next(k for k, c in enumerate(closures) if c is media[0])
        closures = [c for c in closures if all(c is not m for m in media)]
        closures.insert(at, ('coefficients', (summed('absorption'), summed('henyey_greenstein'), gs[0]), None))
    surfaces = []
    for name, operands, weight in closures:
        kind, named = CLOSURES[name]
        kind, given = kind(operands) if callable(kind) else kind, named(operands)
        color = 'Base Color' if kind == 'BSDF_METALLIC' else 'Color'  # The input the weight tints
        given[color] = given.get(color, 1) if weight is None else ('MULTIPLY', given[color], weight) if (
            color in given) else weight  # None: unweighted
        node = types.SimpleNamespace(type=kind, mute=False, name=f'{name} closure', internal_links=[],
            **{'distribution': 'MULTI_GGX', **OPTIONS.get(name, {})},
            outputs=[Default('BSDF', 'SHADER', None)], inputs=Inputs(
            Default(n, t, d) if n not in given or n == 'Normal' and given[n] is GLOBALS['N'] else linked(
            types.SimpleNamespace(type='GIVEN', mute=False, outputs=[Default(n, t, None)], inputs=Inputs(),
            value=given[n] if isinstance(given[n], tuple) else triple(given[n]))) for n, t, d in SOCKETS_OF[kind]))
        surfaces.append(resolve(linked(node)))
    return functools.reduce(added, surfaces) if surfaces else BLACK
# Of noise(), each op's own kind, periodic ones by a p, and the kinds Flex draws: Perlin's by the Noise texture at no
# detail, unnormalized (signed) or normalized (in [0, 1]); "hash" by the White Noise texture of the coordinates' bits,
# "cell" of their floors; a color or vector of either texture's color
NOISES = {'noise': 'uperlin', 'snoise': 'perlin', 'cellnoise': 'cell', 'hashnoise': 'hash', 'pnoise': 'uperlin',
    'psnoise': 'perlin'}
NOISE_KINDS = {'perlin': 1, 'snoise': 1, 'uperlin': 0, 'noise': 0, 'hash': None, 'cell': None}
# The kinds the renderer's rarer noises draw, by its kind number: the periodic gradient noises, simplex and the sparse
# convolution, "gabor", and the latter's options with their defaults
PERIODIC_KINDS, EXTRA_KINDS = {'perlin': 0, 'snoise': 0, 'uperlin': 1, 'noise': 1}, {'simplex': 2, 'usimplex': 3,
    'gabor': 4}
GABOR_OPTIONS = {'anisotropic': 0, 'direction': numpy.array((1.0, 0, 0)), 'bandwidth': 1.0, 'impulses': 16,
    'do_filter': 1}
# Of texture(), its interpolations and wraps as the Image Texture node's, OSL's default smart cubic and periodic
TEXTURE_INTERPOLATIONS = {'linear': 'Linear', 'closest': 'Closest', 'cubic': 'Cubic', 'smartcubic': 'Smart'}
TEXTURE_WRAPS = {'periodic': 'REPEAT', 'default': 'REPEAT', 'clamp': 'EXTEND', 'black': 'CLIP', 'mirror': 'MIRROR'}
SPACES = {'common': 'WORLD', 'world': 'WORLD', 'object': 'OBJECT', 'shader': 'OBJECT', 'camera': 'CAMERA'}
# Of raytype(), the Light Path node's output of each ray type Flex tells apart, refraction its transmission
RAYS = {'camera': 0, 'shadow': 1, 'diffuse': 2, 'glossy': 3, 'reflection': 5, 'refraction': 6}

# Of spline(), each basis's step between segments and matrix, as OSL's (constant's none: the knot after its segment's)
SPLINES = {'catmull-rom': (1, ((-1 / 2, 3 / 2, -3 / 2, 1 / 2), (1, -5 / 2, 2, -1 / 2), (-1 / 2, 0, 1 / 2, 0),
    (0, 1, 0, 0))), 'bezier': (3, ((-1, 3, -3, 1), (3, -6, 3, 0), (-3, 3, 0, 0), (1, 0, 0, 0))),
    'bspline': (1, ((-1 / 6, 3 / 6, -3 / 6, 1 / 6), (3 / 6, -1, 3 / 6, 0), (-3 / 6, 0, 3 / 6, 0),
    (1 / 6, 4 / 6, 1 / 6, 0))),
    'hermite': (2, ((2, 1, -2, 1), (-3, -2, 3, -1), (0, 1, 0, 0), (1, 0, 0, 0))),
    'linear': (1, ((0, 0, 0, 0), (0, 0, 0, 0), (0, -1, 1, 0), (0, 1, 0, 0))), 'constant': (1, None)}
class Elements:  # An array's values, element by element
    def __init__(self, items): self.items = items
class Entries(Elements):  # A matrix's 16 values, row by row: points are rows, by it from the right, as OSL's
    pass

def depth(values, stacked=False):  # Of the values, the deepest step's depth from its deepest leaf, counted without
    # recursion; or the most values the steps have on the stack at once, at most
    deep, pending = {}, [value for value in values if isinstance(value, tuple)]
    while pending:
        waiting = [p for p in pending[-1][1:] if isinstance(p, tuple) and id(p) not in deep]
        if waiting: pending += waiting
        else:
            e = pending.pop()
            deep[id(e)] = max((k + deep.get(id(p), 1) for k, p in enumerate(e[1:])), default=1) if stacked else 1 + max(
                (deep[id(p)] for p in e[1:] if isinstance(p, tuple)), default=0)
    return max(deep.values(), default=0)

def translated(node, inputs, scope=None):  # Of a Script node, its outputs by name as expressions of its inputs: its
    # main code run on expressions in order, its globals and attributes those of the scope (else a shading point's);
    # what that cannot express is refused by name
    globals_, attributes = scope or (GLOBALS, {**ATTRIBUTES, 'NDC': upright(ATTRIBUTES['NDC'], 1),
        'path:ray_length': SIDE['length']})
    if node.as_pointer() not in PROGRAMS: PROGRAMS[node.as_pointer()] = program(oso(node))
    symbols, steps, first = PROGRAMS[node.as_pointer()]
    def refused(what):
        raise ValueError(f"Flex: the script node '{node.name}' uses {what}, which Flex does not translate")
    # Its inputs by name; an int parameter's fixed at export an int, as OSL's int steps on constants take it
    given = {socket.identifier: int(numpy.ravel(fold(value))[0]) if socket.type == 'INT' and not isinstance(
        fold(value), tuple) else socket.default_value if socket.type == 'STRING' else value
        for socket, value in zip([s for s in node.inputs if s.enabled], inputs)}
    values = {}
    for name, (kind, type, v) in symbols.items():
        if kind == 'param' and name in given: values[name] = given[name]
        elif kind == 'global' and name in globals_: values[name] = globals_[name]
        elif kind != 'global' and type == 'closure color': values[name] = []  # None, a sum of weighted closures
        elif kind != 'global' and type in ('float', 'int', 'string', *TRIPLES):
            values[name] = v if type == 'string' else (int(v[0]) if v else 0) if type == 'int' else \
                triple(numpy.array(v or [0.0])) if type in TRIPLES else (v[0] if v else 0.0)
        elif kind != 'global' and type == 'matrix':  # Its 16 values, else 1 on its diagonal, else 0
            values[name] = Entries(v if len(v) == 16 else [*numpy.eye(4).ravel() * (v[0] if v else 0)])
        elif kind != 'global' and type.split('[')[0] in ('float', 'int', *TRIPLES) and type.endswith(']') and type[
                :-1].split('[')[1].isdigit():  # An array of a size, its elements as given, else 0
            base, size = type[:-1].split('[')
            width = 3 if base in TRIPLES else 1
            values[name] = Elements([triple(numpy.array(v[width * k:width * k + 3] or [0.0])) if base in TRIPLES
                else (int(v[k]) if v else 0) if base == 'int' else (v[k] if v else 0.0) for k in range(int(size))])
    # Of an HSV or HSL color, its hue wrapped into [0, 1), as OSL's color() and transformc wrap it
    hue = lambda c, space: c if space == 'RGB' else ('SUBTRACT', c, vector(('FLOOR', ('DOT_PRODUCT', c,
        numpy.eye(3)[0])), 0, 0))
    booleans = {}  # The values comparisons made, 0 or 1, by their identity, whichever names hold them
    def known(name):  # Whether a value fixed at export is not 0, None for one that varies per hit
        value = fold(values[name])
        return None if isinstance(value, tuple) else bool(numpy.any(value))
    # Of each function entered and the shader, the returns and exits taken per hit: each its kind, where it was taken
    # (none taken before it) and the values then, which the scope's end chooses there
    scopes = [[]]
    alive = lambda: functools.reduce(lambda a, e: ('MULTIPLY', a, ('SUBTRACT', 1, e[1])), sum(scopes, []), 1)
    def left(kind, where, then):  # A break, continue, return or exit taken per hit
        scopes[-1].append((kind, ('MULTIPLY', alive(), where), then))
    weighted = lambda closures, factor: [(n, a, factor if w is None else ('MULTIPLY', w, factor))
        for n, a, w in closures]
    def chosen(where, value, otherwise):  # Value where the condition, 0 or 1, holds, else otherwise: closures weighted
        return weighted(value, where) + weighted(otherwise, ('SUBTRACT', 1, where)) if isinstance(value, list) else (
            type(value)([a if a is b else chosen(where, a, b) for a, b in zip(value.items, otherwise.items)])
            if isinstance(value, Elements) else ('SELECT', where, value, otherwise))  # by it and by 1 - it, as a Mix
        # Shader by it mixes them; arrays element by element
    def ended(entries):  # The scope's end: its values chosen where each was taken
        for kind, where, then in entries:
            for name, value in then.items():
                if value is not values[name]: values[name] = chosen(where, value, values[name])
    def closed(kind):
        entries = scopes.pop()
        ended([e for e in entries if e[0] == kind])
        scopes[-1] += [e for e in entries if e[0] != kind]
    def lowered(at, jumps, started, outer, count):  # A loop too deep unrolled as a LOOP step tagged by node and place:
        # carried after 2 flags, stopped and returned, what it changes per hit that a body, later step or output reads,
        # packed last, at most 3; its body run once, alike at 2 iterations; its breaks and returns per hit flagged
        thens = [then for scope, before in zip(scopes, outer) for _, _, then in scope[len(before):]]  # Its exits'
        final, tag = dict(values), f'{node.as_pointer()} {at}'
        changed = [n for n in values if any(v[n] is not started[n] and not isinstance(v[n], int) for v in (values,
            *thens))]
        later = [n for n in changed if symbols[n][0] == 'oparam' or any(n in a for _, a, _ in steps[jumps[3] - first:])]
        def built(names):  # Its bodies carrying the names, at iterations 0 and 1, else None
            bodies = []
            for k in (0, 1):
                values.clear(), values.update(started)
                scopes[:] = [list(scope) for scope in outer] + [[]]
                for _ in range(k): run(jumps[0], jumps[1]), run(jumps[1], jumps[2]), run(jumps[2], jumps[3])
                values.update({n: ('CARRIED', 2 + i, tag) for i, n in enumerate(names)})
                scopes[-1] = []
                run(jumps[0], jumps[1])
                scopes.append([])
                end = run(jumps[1], jumps[2])
                inner = scopes.pop()
                ended([e for e in inner if e[0] == 'continue'])
                exits = [e for e in inner if e[0] != 'continue'] + scopes.pop()
                if end or any(e[0] == 'exit' for e in exits): return
                run(jumps[2], jumps[3])
                new = {n: values[n] for n in names}
                for _, where, then in exits: new = {n: ('SELECT', where, then[n], v) for n, v in new.items()}
                taken = lambda kinds: functools.reduce(lambda a, e: ('MAXIMUM', a, e[1]), [e for e in exits
                    if e[0] in kinds], ('CARRIED', 2 - len(kinds), tag))
                kept = [('SELECT', ('CARRIED', 0, tag), ('CARRIED', 2 + i, tag), new[n]) for i, n in enumerate(names)]
                outs = [taken(('return',))] * any(e[0] == 'return' for e in exits) + [kept[names.index(n)]
                    for n in later]
                bodies.append([taken(('break', 'return')), taken(('return',)), *kept, vector(*(outs + [0, 0, 0])[:3])])
            return bodies if [*map(expression_key, bodies[0])] == [*map(expression_key, bodies[1])] else None
        # Its ints counting per iteration carried too, those its bodies read kept below, as a body reading its counter
        changed += [n for n in values if isinstance(final[n], int) and final[n] != started[n]]  # varies by it
        bodies = built(changed) if len(later) <= 2 and all(symbols[n][1] in ('float', 'int') for n in later) and not \
            any(isinstance(final[n], (list, str, Elements)) for n in changed) else None
        needed, reads = set(later), lambda b: {e[1] - 2 for e in walked([b]) if e[0] == 'CARRIED' and e[1] > 1}
        while bodies and (more := set().union(*(reads(bodies[0][2 + changed.index(n)]) for n in needed), *map(reads,
                bodies[0][:2])) - {changed.index(n) for n in needed}): needed |= {changed[i] for i in more}
        names = [n for n in changed if n in needed]
        bodies = bodies and built(names)
        values.clear(), values.update(final)
        scopes[:] = [list(scope) for scope in outer]
        if not bodies or any(e[0] == 'LOOP' for e in walked(bodies[0])): return
        loop = ('LOOP', 2 + len(names), count, 3 + len(names), 0, 0, *(started[n] for n in names), 0, *bodies[0])
        returns = bodies[0][1][0] != 'CARRIED'  # Whether it returns per hit
        values.update({n: ('DOT_PRODUCT', loop, numpy.eye(3)[i + returns]) for i, n in enumerate(later)})
        if returns: left('return', ('DOT_PRODUCT', loop, numpy.eye(3)[0]), dict(values))
    def run(start, stop):  # Steps start to stop as OSL runs them: an if by its condition, loops unrolled; 'break',
        k = start  # 'continue', 'return' or 'exit' where one ends them early
        while k < stop:
            at, (op, args, jumps) = k, steps[k - first]
            k = jumps[-1] if op in ('if', 'for', 'while', 'dowhile', 'functioncall') else k + 1
            if op in ('break', 'continue', 'return', 'exit'): return op
            if op == 'if' and known(args[0]) is not None:
                end = run(at + 1, jumps[0]) if known(args[0]) else run(jumps[0], jumps[1])
                if end: return end
            elif op == 'if':  # Both branches, what either changes chosen per hit by its condition; one that returns or
                before, c = dict(values), values[args[0]]  # exits left there, the other going on; a condition not a
                where = c if id(c) in booleans else OSL['neq'](c, 0)  # comparison's 0 or 1 made one
                end = run(at + 1, jumps[0])
                taken = dict(values)
                values.update(before)
                otherwise = run(jumps[0], jumps[1])
                if end: left(end, where, taken)
                if otherwise: left(otherwise, ('SUBTRACT', 1, where), dict(values))
                if end and otherwise:  # Each hit left: by the one leaving least, the others masked as taken
                    return next(kind for kind in ('continue', 'break', 'return', 'exit') if kind in (end, otherwise))
                if otherwise: values.update(taken)
                if not (end or otherwise): ended([(None, where, taken)])
            elif op in ('for', 'while', 'dowhile'):  # Init, then condition, body and step, the body first in dowhile's
                outer = [list(scope) for scope in scopes]
                run(at + 1, jumps[0])
                started = dict(values)
                scopes.append([])  # Its breaks per hit, chosen at its end, and each body's continues at the body's
                end = None
                for count in range(LOOPS + 1):
                    if op != 'dowhile' or count:
                        run(jumps[0], jumps[1])
                        if known(args[0]) is None: refused('loops whose count varies per hit')
                        if not known(args[0]): break
                        if count == LOOPS: refused(f'loops of more than {LOOPS} iterations')
                    scopes.append([])
                    end = run(jumps[1], jumps[2])
                    closed('continue')
                    if end in ('break', 'return', 'exit'): break
                    run(jumps[2], jumps[3])
                closed('break')
                if end in ('return', 'exit'): return end
                if op != 'dowhile' and not end and depth([v for n, v in values.items() if v is not started[n]]) > DEPTH:
                    lowered(at, jumps, started, outer, count)
            elif op == 'functioncall':  # Its body, where it returns per hit chosen at its end; an exit kept on
                scopes.append([])
                end = run(at + 1, jumps[0])
                entries = scopes.pop()
                ended([e for e in entries if e[0] == 'return'])
                scopes[-1] += [e for e in entries if e[0] == 'exit']
                if end == 'exit': return end
            if op in ('if', 'for', 'while', 'dowhile', 'functioncall', 'useparam', 'end'): continue
            for name in args:
                if name not in values: refused(f"{symbols[name][1]} {name}" if symbols[name][0] != 'global' else
                    f"the global {name}")
            kinds, operands = [symbols[name][1] for name in args], [values[name] for name in args[1:]]
            # Per-hit ints are values, whole where C's int steps truncate: a value made an int, a quotient and a
            # remainder; a comparison's int, 0 or 1, a value; per hit, components and bits of ints refused
            per_hit = [k == 'int' and not isinstance(o, int) for k, o in zip(kinds[1:], operands)]
            if any(per_hit) and op in ('compref', 'compassign', 'bitand', 'bitor', 'xor', 'compl', 'shl', 'shr'):
                refused('int values')
            if op == 'compref': values[args[0]] = 'DOT_PRODUCT', operands[0], numpy.eye(3)[operands[1]]
            elif op == 'compassign':
                e = numpy.eye(3)[operands[0]]
                values[args[0]] = 'ADD', ('MULTIPLY', values[args[0]], 1 - e), ('MULTIPLY', operands[1], e)
            elif op in ('construct', *TRIPLES) and kinds[0] in TRIPLES and all(o == 'rgb' or kinds[0] == 'color'
                    and o in ('hsv', 'hsl') for o in operands if isinstance(o, str)):  # Of 3 values or of 1, in RGB, a
                parts = [o for o in operands if not isinstance(o, str)]  # color's in HSV or HSL too
                space = next((o.upper() for o in operands if isinstance(o, str)), 'RGB')
                values[args[0]] = MODES[space][1](hue(vector(*parts) if len(parts) == 3 else parts[0], space))
            elif op == 'closure':  # A closure of weight 1, its arguments as given; one Flex lacks refused by name
                name, given = operands[0], operands[1:]
                if name not in CLOSURES: refused(f'the closure {name}')
                isotropic = lambda x, y: x is y or not (isinstance(x, tuple) or isinstance(y, tuple) or numpy.any(
                    x != y))
                if name == 'microfacet' and (not isinstance(given[6], int) or not isotropic(given[3], given[4])):
                    refused('an anisotropic microfacet or one refracting per hit')
                alpha = {'conductor_bsdf': 2, 'microfacet_f82_tint': 3}.get(name)  # Its first alpha's argument
                if alpha and (not isotropic(*given[alpha:alpha + 2]) or len(given) > 7):
                    refused(f'an anisotropic {name} or its options')
                if name == 'bssrdf' and set(given[4::2]) - set(BSSRDF): refused(f'the bssrdf options {given[4::2]}')
                if name == 'reflection' and len(given) > 1 and numpy.any(fold(given[1])): refused('a reflection by eta')
                values[args[0]] = [(name, given, None)]
            elif op == 'mul' and 'closure color' in kinds:  # Its closures weighted by the factor
                closures, factor = operands if isinstance(operands[0], list) else operands[::-1]
                values[args[0]] = weighted(closures, factor)
            elif op == 'add' and 'closure color' in kinds: values[args[0]] = operands[0] + operands[1]
            elif op == 'assign' and 'closure color' in kinds: values[args[0]] = operands[0]
            elif 'closure color' in kinds: refused(f'the step {op} on closures')
            elif op in NOISES:  # Of a named or the op's own kind, as Flex's Noise or White Noise texture of 1 to 4D
                named, periodic, color = isinstance(operands[0], str), op[0] == 'p', kinds[0] in TRIPLES
                kind, given = (operands[0], operands[1:]) if named else (NOISES[op], operands)
                shape = tuple('triple' if k in TRIPLES else k for k in kinds[1 + named:])
                start = shape.index('string') if 'string' in shape else len(shape)  # Of any options, the first name
                options, given, shape = dict(zip(given[start::2], given[start + 1::2])), given[:start], shape[:start]
                half = len(shape) // 2 if periodic else len(shape)  # The coordinates, then any periods alike
                dims = {('float',): 1, ('float', 'float'): 2, ('triple',): 3, ('triple', 'float'): 4}.get(
                    shape[:half]) if not periodic or shape[:half] == shape[half:] else None
                if kinds[0] not in ('float', *TRIPLES) or dims is None: refused(f'{op} of a {kinds[0]} or of {shape}')
                extra = PERIODIC_KINDS.get(kind) if periodic else EXTRA_KINDS.get(kind)  # The renderer's rarer noise's
                if kind not in NOISE_KINDS and kind not in EXTRA_KINDS or periodic and NOISE_KINDS.get(kind, 0) is not \
                        None and extra is None: refused(f'the noise "{kind}"{" periodic" * periodic}')
                options = {**GABOR_OPTIONS, **{o: fold(v) for o, v in options.items()}} if kind == 'gabor' else options
                if options and kind != 'gabor' or set(options) - set(GABOR_OPTIONS) or kind == 'gabor' and (dims > 3 or
                        options['anisotropic'] not in (0, 1) or options['do_filter'] != 0):
                    refused(f'the noise "{kind}" of options {options}, other than an unfiltered, not hybrid gabor')
                if color and extra is not None: refused(f'a color or vector of the noise "{kind}"')
                periods = [fold(t) for t in given[half:]]  # Constant whole numbers of at least 1, as the rows test
                if any(isinstance(t, tuple) or numpy.any(numpy.asarray(t) < 1) or numpy.any(numpy.asarray(t) % 1)
                        for t in periods): refused('a period not a constant whole number of at least 1')
                if extra is not None:  # With the periods of a periodic, or a gabor's direction, bandwidth, impulses
                    point = given[0] if dims > 2 else vector(given[0], given[1] if dims == 2 else 0, 0)  # and whether
                    periods = [*given[half:], 0, 0][:2] if periodic and dims < 3 else []  # anisotropic
                    values[args[0]] = ('NOISE_EXTRA', point, vector(given[1] if dims == 4 else 0, dims, extra),
                        (given[half] if dims > 2 else vector(*periods, 0)) if periodic else options['direction']
                        if kind == 'gabor' else numpy.zeros(3), vector(given[half + 1] if dims == 4 else 0, 0, 0)
                        if periodic else vector(options['bandwidth'], options['impulses'], options['anisotropic'])
                        if kind == 'gabor' else numpy.zeros(3))
                else:
                    if kind == 'cell': given = [('FLOOR', g) for g in given[:half]] + given[half:]
                    # Of a periodic noise, its coordinates wrapped into [0, period), as by the Wrap math node
                    if periodic: given = [COMPOSITES['WRAP'](g, t, 0) for g, t in zip(given, given[half:])]
                    point = given[0] if dims > 2 else vector(given[0], given[1] if dims == 2 else 0, 0)
                    w = given[1] if dims == 4 else 0
                    fractal = lambda p, w: ('NOISE', p, numpy.array((0, 0.5, 2.0)), numpy.array((0, 0,
                        NOISE_KINDS[kind])), vector(w, dims, 0))
                    at = lambda seed: fractal(*offset(seed, dims, point, w))
                    values[args[0]] = ('WHITE_NOISE', point, vector(dims, int(color), w)) if NOISE_KINDS[kind] is None \
                        else vector(fractal(point, w), at(dims), at(dims + 1)) if color else fractal(point, w)
            elif op in ('texture', 'environment') and isinstance(operands[0], str):  # As an Image Texture node of the
                # file and options, an environment() as an Environment Texture node, equirectangular along its direction
                # turned to OSL's latlong lookup, y up: Blender's (x, y, z) its (z, x, y)
                at = 3 if op == 'texture' else 2  # Each option's name and the variable holding its value
                options = dict(zip(operands[at::2], args[at + 2::2]))
                named = {o: values[a] for o, a in options.items() if o != 'alpha'}
                if set(options) - {'interp', 'wrap', 'alpha'} or not all(map(isinstance, named.values(), [str] * len(
                        named))) or named.get('interp', 'smartcubic') not in TEXTURE_INTERPOLATIONS or named.get('wrap',
                        'periodic') not in TEXTURE_WRAPS:
                    refused(f'texture options {options} other than a constant interp, wrap and alpha')
                path = bpy.path.abspath(operands[0])
                stand = types.SimpleNamespace(type='TEX_IMAGE' if op == 'texture' else 'TEX_ENVIRONMENT',
                    name=f'{op} of {path}', projection='FLAT' if op == 'texture' else 'EQUIRECTANGULAR',
                    image=on_main(lambda: bpy.data.images.load(path, check_existing=True), f"the image '{path}'"),
                    projection_blend=0, inputs=[linked(types.SimpleNamespace(type='GIVEN', mute=False, outputs=[
                        Default('Vector', 'VECTOR', None)]))],
                    interpolation=TEXTURE_INTERPOLATIONS[named.get('interp', 'smartcubic')],
                    extension=TEXTURE_WRAPS[named.get('wrap', 'periodic')])
                point = vector(operands[1], ('SUBTRACT', 1, operands[2]), 0) if op == 'texture' else vector(*(
                    ('DOT_PRODUCT', operands[1], numpy.eye(3)[k]) for k in (2, 0, 1)))  # t
                # down the image
                read = image(stand, [point], 0)
                values[args[0]] = ('DOT_PRODUCT', read, numpy.eye(3)[0]) if kinds[0] == 'float' else read
                if 'alpha' in options: values[options['alpha']] = image(stand, [point], 1)
            elif op == 'getattribute' and len(operands) == 2:  # Of the shading point, found at export: 1, else refused;
                # a mesh's color attribute of the name as the Attribute node reads it
                colored = scope is None and has_color_attribute(operands[0])
                if operands[0] not in attributes and not colored: refused(f"getattribute of '{operands[0]}'")
                values[args[0]], values[args[2]] = 1, attributes[operands[0]] if operands[0] in attributes else (
                    'VERTEX_COLOR',) if kinds[2] in TRIPLES else ('DOT_PRODUCT', ('VERTEX_COLOR',),
                    WEIGHTS['VECTOR'])
            elif (op == 'matrix' or op == 'assign' and kinds[0] == 'matrix' and not isinstance(operands[0], Entries)) \
                    and not any(isinstance(o, str) for o in operands):  # Of 16 values, or 1 on its diagonal
                values[args[0]] = Entries(operands if len(operands) == 16 else [operands[0] if k % 5 == 0 else 0.0
                    for k in range(16)])
            elif op in ('mxcompref', 'mxcompassign') and all(isinstance(o, int) for o in operands[
                    op == 'mxcompref':][:2]):  # An element at a row and column known at export
                if op == 'mxcompref': values[args[0]] = operands[0].items[4 * operands[1] + operands[2]]
                else: values[args[0]] = Entries([operands[2] if k == 4 * operands[0] + operands[1] else e
                    for k, e in enumerate(values[args[0]].items)])
            elif 'matrix' in kinds[1:] and op in ('mul', 'div', 'neg', 'transpose'):  # Its products, quotients by a
                a, b = (*operands, None)[:2]  # value and the like, a matrix's product with one as matrices'; not by
                if op == 'div' and isinstance(b, Entries) or op == 'div' and not isinstance(a, Entries):  # its inverse
                    refused('a division by a matrix')
                values[args[0]] = Entries([a.items[4 * (k % 4) + k // 4] for k in range(16)] if op == 'transpose' else [
                    functools.reduce(lambda s, t: ('ADD', s, t), (('MULTIPLY', a.items[k // 4 * 4 + i], b.items[4 * i
                    + k % 4]) for i in range(4))) for k in range(16)] if op == 'mul' and isinstance(a, Entries) and
                    isinstance(b, Entries) else [OSL[op](*(o.items[k] if isinstance(o, Entries) else o
                    for o in operands)) for k in range(16)])
            elif op in ('transform', 'transformv') and isinstance(operands[0], Entries):  # A point, its w divided out,
                m, p = operands[0].items, operands[1]  # or a vector by the matrix
                row = lambda j: ('DOT_PRODUCT', p, vector(m[j], m[4 + j], m[8 + j]))
                moved = [row(j) if op == 'transformv' else ('ADD', row(j), m[12 + j]) for j in range(3)]
                w = 1 if op == 'transformv' else fold(('ADD', row(3), m[15]))
                values[args[0]] = vector(*moved) if not isinstance(w, tuple) and numpy.all(w == 1) else (
                    'DIVIDE', vector(*moved), w)
            elif op in ('transform', 'transformv', 'transformn') and all(isinstance(o, str) for o in operands[:-1]):
                spaces = [SPACES.get(o) or refused(f"the space '{o}'") for o in ('common', *operands[:-1])[-2:]]
                values[args[0]] = vector_transform(types.SimpleNamespace(vector_type=('POINT', 'VECTOR', 'NORMAL')[
                    ('transform', 'transformv', 'transformn').index(op)], convert_from=spaces[0], convert_to=spaces[1]),
                    [operands[-1]], 0)
            elif op == 'raytype' and operands[0] in RAYS: values[args[0]] = 'LIGHT_PATH', RAYS[operands[0]]
            elif op in ('printf', 'warning', 'error'): continue  # Messages, which Flex prints none of
            elif op == 'sincos':  # Its sine and cosine into its outputs
                values[args[1]], values[args[2]] = ('SINE', values[args[0]]), ('COSINE', values[args[0]])
            elif op == 'transformc' and all(o in ('rgb', 'hsv', 'hsl') for o in operands[:-1]):  # From RGB unless named
                source, target = ('rgb', *operands[:-1])[-2:]
                values[args[0]] = MODES[target.upper()][0](MODES[source.upper()][1](hue(operands[-1], source.upper())))
            elif op == 'spline' and operands[0] in SPLINES and all(isinstance(o, int) for o in operands[2:-1]):
                # Its segment's cubic at the value, as OSL's: of [0, 1] scaled to its segments, one per hit as by ifs
                step, basis = SPLINES[operands[0]]
                knots = operands[-1].items[:operands[2] if len(operands) > 3 else None]
                if len(knots) < 4: refused('a spline of fewer than 4 knots')  # Of no segment, as OSL's take
                count = (len(knots) - 4) // step + 1
                x = ('MULTIPLY', clamp(operands[1]), count)
                horner = lambda k: functools.reduce(lambda r, row: ('ADD', ('MULTIPLY', r, ('SUBTRACT', x, k)), row), [
                    functools.reduce(lambda a, c: ('ADD', a, ('MULTIPLY', row[c], knots[k * step + c])), range(1, 4),
                    ('MULTIPLY', row[0], knots[k * step])) for row in basis])
                values[args[0]] = functools.reduce(lambda a, k: ('SELECT', ('LESS_THAN', x, k), a, knots[k + 1] if basis
                    is None else horner(k)), range(1, count), knots[1] if basis is None else horner(0))
            elif 'string' in kinds: refused(f'strings in {op}')
            elif op == 'aref':  # Its element at the index, clamped as OSL's: at one per hit, the last at or below it
                items, index = operands[0].items, operands[1]
                values[args[0]] = items[min(max(index, 0), len(items) - 1)] if isinstance(index, int) else \
                    functools.reduce(lambda a, k: ('SELECT', ('LESS_THAN', k - 0.5, index), items[k], a),
                    range(1, len(items)), items[0])
            elif op == 'aassign':  # Its element at the index set: at one per hit, each where it is the element's
                index, value = operands
                values[args[0]] = Elements([value if k == index else e for k, e in enumerate(values[args[0]].items)]
                    if isinstance(index, int) else [('SELECT', OSL['eq'](index, k), value, e)
                    for k, e in enumerate(values[args[0]].items)])
            elif op == 'arraylength': values[args[0]] = len(operands[0].items)
            elif kinds[0] == 'int' and op in ('assign', 'div', 'mod') and not all(isinstance(o, int) for o in operands):
                value = {'assign': lambda a: a if kinds[1] == 'int' else COMPOSITES['TRUNC'](a), 'mod': lambda a, b:
                    ('MODULO', a, b), 'div': lambda a, b: COMPOSITES['TRUNC'](('DIVIDE', a, b))}[op](*operands)
                values[args[0]] = value if isinstance(fold(value), tuple) else int(numpy.ravel(fold(value))[0])
            elif op in INTS and operands and all(isinstance(o, int) for o in operands):
                values[args[0]] = int(INTS[op](*operands))
            elif op in DERIVED and len(operands) == 1:  # Over the hit's footprint, as OSL's derivatives
                values[args[0]] = DERIVED[op](operands[0], lambda e, t: derivative(e, t, refused))
            elif op in OSL and not (op in ('lt', 'gt', 'le', 'ge', 'eq', 'neq') and set(kinds[1:]) & {*TRIPLES,
                    'matrix'}):
                values[args[0]] = OSL[op](*operands)
            else: refused(f'the step {op}')
            if not isinstance(values[args[0]], list) and not any(isinstance(o, tuple) for o in operands):  # Constants
                values[args[0]] = fold(values[args[0]])  # at once, so a loop of them grows no deeper
            if op in ('lt', 'gt', 'le', 'ge', 'eq', 'neq'): booleans[id(values[args[0]])] = values[args[0]]
    run(first, first + len(steps))
    ended(scopes[0])
    outputs = {name: surfaced(values[name]) if type == 'closure color' else values[name] if name in values else
        refused(f'{type} outputs') for name, (kind, type, _) in symbols.items() if kind == 'oparam'}
    if depth(outputs.values()) > DEPTH: refused(f'a computation deeper than {DEPTH} steps')
    return outputs
NODES['SCRIPT'] = lambda node, inputs, index: translated(node, inputs)[node.outputs[index].identifier]

# Expression of what a socket receives, a surface for a shader: a constant, or a step followed by its operands. groups
# are the group nodes entered on the way; a node that is muted or not resolved exactly passes its input on.
def animated(socket):  # Whether the socket's value is keyframed or driven, which the interpreter runs per frame
    data, path = socket.id_data.animation_data, socket.path_from_id('default_value')
    bag = data and data.action and anim_utils.action_get_channelbag_for_slot(data.action, data.action_slot)
    return bool(data and (data.drivers.find(path) or bag and bag.fcurves.find(path)))

def animated_id(block):  # Whether a datablock or object has animation, drivers, constraints, or an animated parent
    data = getattr(block, 'animation_data', None)
    bag = data and data.action and anim_utils.action_get_channelbag_for_slot(data.action, data.action_slot)
    if data and (data.drivers or bag and bag.fcurves or data.nla_tracks): return True
    return isinstance(block, bpy.types.Object) and (bool(block.constraints)
        or block.parent is not None and animated_id(block.parent))

def floating(value):  # Whether it reads a float image, whose pixels its bounds take, too many to at each export
    return any(isinstance(x, ImageRead) and x.node.image and decoded(x.node.image).is_float for e in walked([value])
        for x in e[1:])

def unit(socket, groups):  # Whether its value stays within 0 and 1, by the output linked, or by its bounds
    link = fed(socket, groups)
    node, name = (link.from_node, link.from_socket.name) if link and not link.from_node.mute else (None, '')
    if node and (node.type == 'FRESNEL' or node.type == 'LAYER_WEIGHT' and not node.inputs['Normal'].is_linked or
        (node.type, name[:3]) in (('NEW_GEOMETRY', 'Bac'), ('LIGHT_PATH', 'Is ')) or node.type == 'TEX_IMAGE' and
        node.image and node.image.source == 'FILE' and decoded(node.image).file_format in ('PNG', 'JPEG') and not
        node.image.is_dirty and node.image.colorspace_settings.name in ('sRGB', 'Non-Color')): return True
    if node and node.type == 'MIX' and node.clamp_factor and node.data_type in ('FLOAT', 'RGBA') and node.blend_type \
            == 'MIX':  # Between its two
        return all(unit(input, groups) for input in node.inputs if input.enabled and input.name in 'AB')
    value = fold(resolve(socket, groups))
    if floating(value): return False
    box = bounds(value, {}, {})
    return (box[0] >= 0).all() and (box[1] <= 1).all()

SKIPPED = {}  # Nodes and outputs Flex does not know, as read, and settings that change a picture and it passes over, by
# the words the render's report names them in
KINDS = 'diffuse', 'glossy', 'transmission', 'volume_scatter'  # Of rays an object may be hidden from
# The passes a final render gives beside its picture, by the view layer's setting: name, channels and kind, as Blender's
# own engine has them
PASSES = {'use_pass_z': ('Depth', 'Z', 'VALUE'), 'use_pass_emit': ('Emission', 'RGB', 'COLOR')}
BODILESS = 'CAMERA', 'EMPTY'  # Objects no ray meets
def veil(ob):  # The kinds an object or a lamp is hidden from, as bits 10 to 13 of its materials' rows
    return ob.type not in BODILESS and sum(1024 << k for k, kind in enumerate(KINDS) if not getattr(ob,
        'visible_' + kind, True))  # The sky's sun and the world's box, stand-ins, from none
def unread(depsgraph):  # Of the scene's such settings, those it has; motion blur's and passes a final render's alone
    render, layer = depsgraph.scene.render, getattr(depsgraph, 'view_layer', None)
    texts = ['transparent glass of the film'] * (render.film_transparent and depsgraph.scene.cycles.film_transparent_glass)
    masked = {ob: [f"the holdout of '{ob.name}'"] * (ob.is_holdout or ob.holdout_get(view_layer=layer)) + [
        f"the shadow catcher '{ob.name}'"] * ob.is_shadow_catcher for ob in (layer.objects if layer else ())
        if ob.type not in (*BODILESS, 'LIGHT')}  # A holdout's own or its collection's; lamps mark catchers they light
    if any(masked.values()):  # Of those drawn alone
        drawn = {instance.object.original for instance in depsgraph.object_instances}
        texts += [text for ob, said in masked.items() if ob.original in drawn for text in said]
    if depsgraph.mode == 'RENDER':
        texts += [f'the pass {p.name}' for p in (layer.bl_rna.properties if layer else ()) if
            p.identifier.startswith('use_pass_') and not p.default and p.identifier not in PASSES
            and getattr(layer, p.identifier)]
        if layer:
            texts += [f"the shader AOV '{aov.name}'" for aov in layer.aovs if aov.is_valid]
            texts += [f"the light group '{group.name}'" for group in layer.lightgroups]
        viewer = depsgraph.scene.camera  # A panorama's eyes are apart one way for all its directions
        texts += ['spherical stereo'] * bool(render.use_multiview and render.views_format == 'STEREO_3D' and viewer and
            optics(viewer).type == 'PANO' and viewer.data.stereo.use_spherical_stereo)
        if render.use_motion_blur:  # An object is blurred whole or not, line by line of the picture alike
            texts += [f"the motion blur of the shape of '{ob.name}' switched off" for ob in depsgraph.scene.objects
                if ob.cycles.use_motion_blur and not ob.cycles.use_deform_motion]
            texts += ['rolling shutter'] * (depsgraph.scene.cycles.rolling_shutter_type != 'NONE')
            texts += [f"the motion blur within volume '{ob.name}'" for ob in depsgraph.scene.objects if ob.type ==
                'VOLUME' and ob.data.is_sequence or any(m.type == 'FLUID' and m.fluid_type == 'DOMAIN'
                for m in ob.modifiers)]
    return dict.fromkeys(texts, True)
def telling(depsgraph, updates):  # The depsgraph, reporting those updates in place of its own
    return types.SimpleNamespace(updates=updates, **{name: getattr(depsgraph, name, None) for name in ('scene',
        'scene_eval', 'mode', 'object_instances', 'view_layer')})
def skipped(node, output='', value=None):  # The value read in its place, recorded
    tree = getattr(original(node), 'id_data', None)
    owner = next((owner for owner in (*bpy.data.materials, *bpy.data.worlds, *bpy.data.lights) if owner.node_tree
        == tree), tree)
    SKIPPED[f"'{node.name}'" + (f' ({output})' if output else '') + (f" of '{owner.name}'" if owner else '')] = True
    return value

# UV maps, colors and any other of a mesh's attributes a material reads by name, in the 6 numbers its triangles' corners
# carry: their UVs' (0, 1), unless it reads the map marked for rendering too, and their color's (2 to 5), but for those
# it reads of the color marked for rendering. A name all its meshes mark for rendering is that map or color. Of each
# material that names any, as the export finds them: per node type, name and output what it reads, None without room or
# of a kind not carried, and per name and part (0 its value, 1 and 2 its alpha, 1 or 0 of a mesh without it) its numbers
# Of a material that runs out of them, an attribute of one value on all its meshes is that constant, and those varying
# least, still without room, their mean, ('MEAN', value), named in the report; a gray color takes one number
CARRIED, SIZES = {}, {'FLOAT': 1, 'INT': 1, 'INT8': 1, 'BOOLEAN': 1, 'FLOAT2': 2, 'FLOAT_VECTOR': 3, 'FLOAT_COLOR': 4,
    'BYTE_COLOR': 4}
def nodes_of(material):  # Its nodes not muted, and its groups', each group once
    trees = [material.node_tree] if material and material.node_tree else []
    for tree in trees:
        for node in getattr(tree, 'nodes', ()):  # None in a stand-in's
            if node.mute: continue
            if node.type == 'GROUP' and node.node_tree and node.node_tree not in trees: trees.append(node.node_tree)
            yield node

def world_trees(world):  # The world's node tree and those of its active groups, by original
    if not (world and world.node_tree): return set()
    trees = [world.node_tree]
    for tree in trees:
        for node in getattr(tree, 'nodes', ()):
            if not node.mute and node.type == 'GROUP' and node.node_tree and node.node_tree not in trees:
                trees.append(node.node_tree)
    return {getattr(tree, 'original', tree) for tree in trees}

def asked_name(node):  # The name it reads by, '' without
    return node.uv_map if node.type == 'UVMAP' else node.layer_name if node.type == 'VERTEX_COLOR' else \
        node.attribute_name if node.type == 'ATTRIBUTE' and node.attribute_type == 'GEOMETRY' else ''

def carrying(material): return CARRIED.get(getattr(material, 'original', None), ({}, [], set()))

def carried(material, meshes, spread={}):  # Per mesh its marked UV map and color and its attributes' sizes, 0 of one
    # not carried; per name the least, largest and mean of its attribute's values, as fours() gives them, and whether
    # each is gray, where run out
    reads, wants, asked, uv, color = {}, {}, {}, False, set()  # color: the outputs read, alpha 1
    unit = lambda k: ('VERTEX_ALPHA',) if k == 5 else ('DOT_PRODUCT', ('VERTEX_COLOR',) if k > 1 else ('UV',),
        numpy.eye(3)[k - 2 if k > 1 else k])
    whole = lambda at: ('UV',) if at == [0, 1] else ('VERTEX_COLOR',) if at == [2, 3, 4] else ('MULTIPLY',
        ('VERTEX_COLOR',), numpy.array((1, 1, 0))) if at == [2, 3] else vector(*map(unit, at), *[0] * (3 - len(at)))
    for node in nodes_of(material):
        name, linked = asked_name(node), {k for k, output in enumerate(node.outputs) if output.is_linked}
        if node.type == 'SCRIPT': uv, color = True, {0, 1}
        if node.type == 'TEX_COORD' and node.outputs['UV'].is_linked or node.type == 'TEX_IMAGE' and not \
                fed(node.inputs['Vector']) or name == 'surface_uv_coordinate' or node.type == 'UVMAP' and linked \
                and not name: uv = True
        elif node.type == 'VERTEX_COLOR' and not name: color |= linked
        elif name and linked: asked[node.type, name] = linked | asked.get((node.type, name), set())
    for (kind, name), linked in asked.items():
        outputs = {'UVMAP': 1, 'VERTEX_COLOR': 2, 'ATTRIBUTE': 4}[kind]  # The last its alpha, but of a UV Map node
        sizes = {sizes[name] for *_, sizes in meshes if name in sizes}
        lacking, value = any(name not in sizes for *_, sizes in meshes), None
        if outputs != 2 and meshes and all(marked == name for marked, *_ in meshes): uv, value = True, [0, 1]
        elif outputs > 1 and sizes and all(marked == name or marked is None and name not in held for _, marked, held in
                meshes) and not (lacking and outputs == 4 and 3 in linked):  # Its alpha 1 there, a column's without 0
            color, value = color | {k // (outputs - 1) for k in linked}, [2, 3, 4]
        elif sizes and 0 not in sizes and not (name in spread and numpy.array_equal(*spread[name][:2])):
            if linked - {outputs - 1} or outputs == 1: wants[name, 0] = 1 if name in spread and spread[name][3] else \
                min(max(sizes), 3) if len(sizes) == 1 else 3
            if outputs > 1 and outputs - 1 in linked and (4 in sizes or outputs == 2 and lacking):
                wants[name, 1 + (outputs == 2)] = 1
        asked[kind, name] = outputs, sizes, value
    free, places = {k for k in range(6) if not (uv if k < 2 else k // 5 in color)}, {}
    varied = {name: (most - least).sum() for name, (least, most, *_) in spread.items()}
    for (name, part), size in sorted(wants.items(), key=lambda want: (-varied.get(want[0][0], 0), -want[1], want[0])):
        at = next((at for at in ([2, 3, 4], [0, 1], [2, 3], [4, 5]) if len(at) == size and free.issuperset(at)),
            sorted(free)[-size:])
        if len(at) == size: places[name, part], free = at, free - {*at}
    for (kind, name), (outputs, sizes, value) in asked.items():
        at = value or places.get((name, 0))
        lone = sizes == {1} or not value and name in spread and spread[name][3]  # One number, each of its components
        read = at and (unit(at[0]) if lone else whole(at))
        for k in range(outputs):
            if 0 in sizes: reads[kind, name, k] = None
            elif k == outputs - 1 and k:
                at = places.get((name, 1 + (outputs == 2)))
                reads[kind, name, k] = ('VERTEX_ALPHA',) if value == [2, 3, 4] else at and unit(at[0]) if (name, 1 + (
                    outputs == 2)) in wants else int(outputs == 4 or bool(sizes))
            else: reads[kind, name, k] = 0 if not sizes else read if k < 2 or not read or lone else \
                unit(at[0]) if sizes == {2} else None if 2 in sizes else ('DOT_PRODUCT', read, numpy.full(3,
                1 / 3))
            if value or name not in spread or 0 in sizes or kind == 'UVMAP' and uv: continue
            least, most, mean, _ = spread[name]
            same = numpy.array_equal(least, most) and not (outputs == 2 and lacking)
            four = least if same else mean
            four = four[3] if k == outputs - 1 and k else four[:3] if k < 2 else four[0] if sizes == {2} else \
                four[:3].mean()
            if same or reads[kind, name, k] is None: reads[kind, name, k] = four if same else ('MEAN', four)
    return reads, [(name, part, at) for (name, part), at in places.items()], {name for name, _ in wants if len(places) <
        len(wants)}

def sized(layer): return layer and layer.domain != 'EDGE' and SIZES.get(layer.data_type) or 0

# Names Cycles gives values of its own where a mesh has no such attribute, which Flex doesn't
STANDARD = {'N', 'P', 'generated', 'uv', 'tangent', 'undeformed', 'undisplaced', 'pointiness', 'random_per_island',
    'curve_intercept', 'curve_length', 'curve_random', 'particle', 'radius', 'shadow_transparency'}

def fours(layer):  # An attribute's values, per element 4 numbers as Cycles' Attribute node reads them: one number
    # thrice, two and 0, three, each alpha 1, or a color; none of another kind
    if not (size := sized(layer)): return None
    values = numpy.empty((len(layer.data), size), {'INT': 'i', 'INT8': 'b', 'BOOLEAN': '?'}.get(layer.data_type, 'f'))
    layer.data.foreach_get('value' if size == 1 else 'color' if size == 4 else 'vector', values.ravel())
    full = numpy.zeros((len(values), 4), 'f')
    full[:, 3], full[:, :3 if size == 1 else size] = 1, values
    return full

def fill(columns, places, values):  # Of a material's corners or strands, their 6 numbers, with what it reads by name
    for name, part, at in places:
        full = values(name)
        columns[:, at] = part == 1 if full is None else full[:, 3:] if part else full[:, :len(at)]
    return columns

def reading(kind, plain):  # Of a node type reading by name, what the export found for the material resolved
    def read(node, inputs, index):
        key = kind, asked_name(node), index
        if SIDE['volume'] or key not in SIDE['reads'] or GRIDS and key[1] in GRIDS['names']: return plain(node, inputs,
            index)
        value = SIDE['reads'][key]
        if isinstance(value, tuple) and value[0] == 'MEAN': return skipped(node, key[1], value[1])
        return skipped(node, key[1], ('UV',) if kind == 'UVMAP' else int(index == 3)) if value is None else value
    return read
NODES.update({kind: reading(kind, NODES.get(kind, lambda *_: ('UV',))) for kind in ('UVMAP', 'VERTEX_COLOR',
    'ATTRIBUTE')})

def animated_source(socket, groups):  # Stable provenance key for an animated socket within its group stack
    return socket.id_data.as_pointer(), socket.path_from_id('default_value'), tuple(g.as_pointer() for g in groups)

def resolve(socket, groups=()):
    link = fed(socket, groups)
    if not link and socket.type == 'SHADER': return BLACK
    if not link:  # A virtual socket has no value; an animated one is left to the interpreter, never baked
        value = triple(getattr(socket, 'default_value', 0))
        value = Animated(value, animated_source(socket, groups)) if hasattr(socket, 'default_value') and animated(
            socket) else value
        if hasattr(socket, 'node') and socket.node.type == 'NORMAL': return value  # Its own, not the surface's normal
        named = {'Normal': ('NORMAL',), 'Coat Normal': ('NORMAL',), 'UV': ('UV',), 'Tangent': radial('Z')}
        if socket.is_output and socket.node.type in NODES and socket.name not in named and not (socket.node.type ==
                'ATTRIBUTE' and (SIDE['volume'] or not socket.node.attribute_name)):  # A volume of no such grid: 0
            skipped(socket.node, socket.name)
        return named.get(socket.name, value)
    node, output = link.from_node, link.from_socket
    cache = export_cache('resolved')
    key = (output.as_pointer(), tuple(g.as_pointer() for g in groups), SIDE['volume'], SIDE['length']) if (
        cache is not None and output.type != 'SHADER' and hasattr(output, 'as_pointer')) else None
    if key is not None and key in cache:
        value = cache[key]
        if socket.type in ('VALUE', 'BOOLEAN') and output.type in WEIGHTS: return 'DOT_PRODUCT', value, WEIGHTS[output.type]
        if socket.type == 'SHADER' and not isinstance(value, list): return [*BLACK[:4], value, *BLACK[5:]]
        return value
    index = [*node.outputs].index(output)
    # An input an option hides reads as under the option showing it, the closest Flex renders: Subsurface Scattering's
    # IOR and roughness, which Christensen-Burley and Random Walk (Skin) hide, as Random Walk reads them
    hidden = ('IOR', 'Roughness') if node.type == 'SUBSURFACE_SCATTERING' else ()
    def get(name, default=0):
        if name not in node.inputs and name not in hidden: return default
        input = next(input for input in node.inputs if input.name == name)
        value = resolve(input, groups)
        if name not in SHARES or hasattr(node, 'sigma') or not input.is_linked or unit(input, groups) or \
                name != 'Alpha' and floating(value):
            return value  # A float image's as it is, but an Alpha's: its limit would bake it anew, where it's plain
        return fold(('MAXIMUM', 0, value) if name == 'Sheen Weight' else clamp(value))
    if node.type == 'GROUP_INPUT': value = resolve(groups[-1].inputs[index], groups[:-1])
    elif node.mute or not (node.type in NODES or node.type == 'GROUP' or output.type == 'SHADER'):
        if not node.mute and node.type not in ('VALUE', 'RGB'): skipped(node)
        value = ([resolve(passed.from_socket, groups) for passed in node.internal_links if passed.to_socket == output]
            or [resolve(output)])[0]
    elif node.type == 'GROUP':
        inner = inside_of(node)
        value = resolve(inner.inputs[index], (*groups, node))
    elif node.type in NODES:
        inputs = [resolve(input, groups) for input in node.inputs if input.enabled]
        # A shader mix's factor too, but one within 0 and 1
        if node.type == 'MIX_RGB' or node.type == 'MIX' and node.clamp_factor or node.type == 'MIX_SHADER' and \
                not unit(node.inputs[0], groups): inputs[0] = clamp(inputs[0])
        SIDE['groups'] = groups
        value = NODES[node.type](node, inputs, index)
        if node.type in ('MATH', 'MIX_RGB') and node.use_clamp or node.type == 'MIX' and node.data_type == 'RGBA' \
                and node.clamp_result:
            value = clamp(value)
    else:  # Alpha covers a share of the shader, emitting by it; the rest passes rays straight through, as in Cycles
        if node.type in ('HOLDOUT', 'LIGHT_ACCUMULATION', 'BSDF_RAY_PORTAL'): skipped(node)
        albedo, metallic, roughness, emissive, strength, transparency, ior, absorption, density, scatter = (get(source)
            if isinstance(source, str) else source for source in SHADERS.get(node.type, ('Color', 0, 1, 0, 0, 0, 1))
            + VOLUMES.get(node.type, (1, 0, 0)))
        if SIDE['film'] and node.type in ('BSDF_GLASS', 'BSDF_REFRACTION', 'BSDF_PRINCIPLED') and nonzero(transparency) \
                and not nonzero(fold(('SUBTRACT', ior, 1))):  # A Transparent to the walk, where Blender's film stops at glass
            skipped(node, 'an IOR of 1, clear on a transparent film')
        if node.type == 'BSDF_REFRACTION' and nonzero(fold(('SUBTRACT', ior, 1))):  # Rendered by Glass's unified BSDF
            skipped(node, 'Fresnel reflection, rendered as Glass BSDF')
        if node.type in ('BSDF_PRINCIPLED', 'BSDF_GLASS') and nonzero(get('Thin Film Thickness')):
            skipped(node, 'Thin Film')
        if node.type in ('BSDF_TRANSPARENT', 'BSDF_RAY_PORTAL'):  # Crossed once per hit, tinted by its color there,
            albedo = 'MULTIPLY', albedo, albedo  # as Cycles: squared, a crossing at IOR 1 taking the albedo's root
        if node.type == 'BSDF_METALLIC' and node.fresnel_type == 'PHYSICAL_CONDUCTOR':  # Its reflectance at normal
            albedo = conductance(get('IOR'), get('Extinction'))  # incidence, by its complex IOR
        # Hair renders by Chiang's far field, which the loader bakes per material and Random Roughness level (HAIRS):
        # Huang's fitted onto it, its roughness both ways, its lobes' weights R, TT, TRT and the rest by its Reflection,
        # Transmission and Secondary Reflection, no coat, its aspect ratio round; Blender's old Hair BSDF as Chiang of
        # its RoughnessU and V, its Reflection lobe R tinted by its color through nothing (u = 0), its Transmission
        # no R, its color absorbed. Its albedo is the fiber's transmittance u = e^(-2 sigma) per channel, sigma per hit:
        # of its color at the radial roughness, its absorption, or its melanin, both varied by the strand's random number,
        # eumelanin's and pheomelanin's coefficients and its tint's, by the formulas Cycles' source reads them with
        hair, legacy, huang, hair_tint = node.type in ('BSDF_HAIR_PRINCIPLED', 'BSDF_HAIR'), node.type == 'BSDF_HAIR', \
            getattr(node, 'model', None) == 'HUANG', 1
        if hair:
            random = get('Random') if 'Random' in node.inputs and node.inputs['Random'].is_linked else ('HAIR_INFO', 5)
            fit, x, form = 0.245, ('MULTIPLY', get('RoughnessV' if legacy else 'Roughness' if huang else
                'Radial Roughness'), ('ADD', 1, ('MULTIPLY', ('SUBTRACT', ('MULTIPLY', random, 2), 1),
                get('Random Roughness')))), getattr(node, 'parametrization', 'COLOR')
            for c in (5.574, -10.73, 2.532, -0.215, 5.969): fit = 'MULTIPLY_ADD', fit, x, c
            sigma = get('Absorption Coefficient') if form == 'ABSORPTION' else ('POWER', ('DIVIDE', ('LOGARITHM',
                get('Color'), math.e), fit), 2)
            if form == 'MELANIN':  # Its amount from the input's perceptually linear one, varied before the logarithm
                tint = 'DIVIDE', ('LOGARITHM', get('Tint'), math.e), fit
                melanin = 'MULTIPLY', get('Melanin'), ('ADD', 1, ('MULTIPLY', ('SUBTRACT', ('MULTIPLY', random, 2), 1),
                    clamp(get('Random Color'))))
                melanin = 'MULTIPLY', -1, ('LOGARITHM', ('MAXIMUM', ('SUBTRACT', 1, melanin), 1e-4), math.e)
                sigma = 'ADD', ('MULTIPLY', melanin, mix(numpy.array((0.506, 0.841, 1.653)),
                    numpy.array((0.343, 0.733, 1.924)), get('Melanin Redness'))), ('MULTIPLY', tint, tint)
            albedo, roughness = ('EXPONENT', ('MULTIPLY', sigma, -2)), 1
            if form in ('COLOR', 'MELANIN'):  # A color or tint of 0 absorbs all
                albedo = 'MULTIPLY', albedo, ('LESS_THAN', 0, get('Color' if form == 'COLOR' else 'Tint'))
            if legacy: albedo, hair_tint = (0, get('Color')) if node.component == 'Reflection' else (albedo, 0)
            # Its table: roughness, radial roughness, offset, coat, IOR, Random Roughness, levels and lobe weights, at
            # their values unlinked; its strand's level by its random number, uniform in its square root
            at = lambda name: float(node.inputs[name].default_value)
            entry = (at('RoughnessU'), at('RoughnessV'), at('Offset'), 0, 1.55, 0, 1, 1, 1, 1, 1) if legacy else (
                at('Roughness'), at('Roughness' if huang else 'Radial Roughness'), at('Offset'), 0 if huang else
                at('Coat'), at('IOR'), at('Random Roughness'), 16 if at('Random Roughness') else 1, *((at('Reflection'),
                at('Transmission'), *[at('Secondary Reflection')] * 2) if huang else (1, 1, 1, 1)))
            HAIRS.setdefault(entry, sum(other[6] for other in HAIRS))
            hair = 'HAIR', ('ADD', 1 + HAIRS[entry], ('MINIMUM', 15, ('FLOOR', ('MULTIPLY', 16, ('POWER', random, 0.5))))
                if entry[6] > 1 else 0)
        # Whether its grids of color and density are read, which Blender does where its density isn't a constant of 0 or
        # below, an animated one as it stands
        thick = node.type == 'PRINCIPLED_VOLUME' and (isinstance(still := fold(unanimated(density)), tuple)
            or numpy.max(still) > 0)
        if thick and (read := grid(node.inputs['Color Attribute'].default_value, 'color')):
            scatter = 'MULTIPLY', scatter, read  # Its scattering color times its grid of that name
        if node.type == 'PRINCIPLED_VOLUME':  # Absorbs what it does not scatter by the absorption color, not its root
            absorption = 'SUBTRACT', 1, ('MULTIPLY', ('SUBTRACT', 1, absorption),
                ('MAXIMUM', 0, ('SUBTRACT', 1, scatter)))
        if thick and (read := grid(node.inputs['Density Attribute'].default_value, 'float')):
            density = 'MULTIPLY', density, read  # Its density times its grid of that name
        if node.type == 'VOLUME_COEFFICIENTS':  # Its coefficients per unit length as they are, of density 1, emitting
            absorption = 'SUBTRACT', 1, get('Absorption Coefficients')  # in a volume alone, isotropic for now
            emissive, strength = (get('Emission Coefficients'), 1) if SIDE['volume'] else (0, 0)
        # In a volume it emits per unit length by its emission and by a black body's radiance at its temperature,
        # STEFAN_BOLTZMANN T^4 / PI, linear in its intensity, by BLACKBODY_UNIT, colored by blackbody(); neither by its
        # density, none at 0 K or below; on a surface nothing
        if node.type == 'PRINCIPLED_VOLUME' and SIDE['volume']:
            emissive, strength, t = get('Emission Color'), get('Emission Strength'), ('MAXIMUM', 0, get('Temperature'))
            if read := grid(node.inputs['Temperature Attribute'].default_value, 'float'):  # Times its grid, 0 or more
                t = 'MAXIMUM', 0, ('MULTIPLY', get('Temperature'), ('MAXIMUM', 0, read))
            if nonzero(intensity := get('Blackbody Intensity')):
                radiance = 'MULTIPLY', STEFAN_BOLTZMANN * BLACKBODY_UNIT / math.pi, ('POWER', t, 4)
                emissive = 'ADD', ('MULTIPLY', emissive, strength), ('MULTIPLY', ('MULTIPLY', get('Blackbody Tint'),
                    blackbody(t, node)), ('MULTIPLY', intensity, radiance))
                strength = 1
        # Subsurface scattering as the medium its share transmitted enters: of mean free path the radius by the scale
        # per channel, its albedo that of a deep slab giving back that color; on closed meshes alone, as an open one, a
        # leaf, would fill the space behind it, and keeps its diffuse. Behind a face of index n, which sends most of
        # what arrives from within back again, a slab of albedo a returns that color of an even light entering where
        # sqrt(1 - a) = (1 - color) / (1 + (2.861 n^2 + 0.246 n - 1.856) color^0.886), fitted to Chandrasekhar's exact
        # solution with Fresnel's equations: off by 0.008 of the color at most from n 1 to 2.5
        sss = node.type == 'SUBSURFACE_SCATTERING'
        subsurface = 1 if sss else get('Subsurface Weight')
        # A thin sheet where Thin Wall is above 0, which only what passes light shows; solid elsewhere
        thin = fold(('LESS_THAN', 0, get('Thin Wall'))) if nonzero(subsurface) or nonzero(transparency) else 0
        solid, color, passing, within = fold(('SUBTRACT', 1, thin)), albedo, transparency, subsurface
        subsurface = subsurface if sss else fold(('MULTIPLY', subsurface, ('MULTIPLY', ('SUBTRACT', 1, metallic),
            ('SUBTRACT', 1, passing))))
        radius = fold(('MAXIMUM', 0, ('MULTIPLY', get('Radius' if sss else 'Subsurface Radius'), get('Scale' if sss
            else 'Subsurface Scale')))) if nonzero(subsurface) and nonzero(solid) else 0
        sss_share = 0
        if nonzero(radius) and sealed():  # Of no radius it stays the diffuse it is the limit of
            path, entering = ('MAXIMUM', 1e-4, radius), within
            if isinstance(radius, tuple):  # There alone, where an image gives one, seen from outside: light within leaves
                subsurface, entering = (fold(('MULTIPLY', x, ('MAXIMUM', ('BACKFACING',), ('LESS_THAN', 1e-4,
                    ('DOT_PRODUCT', radius, numpy.ones(3)))))) for x in (subsurface, within))
            index = 'MAXIMUM', 1, ior
            bent = fold(('SUBTRACT', ('MULTIPLY', index, ('ADD', 0.246, ('MULTIPLY', 2.861, index))), 1.856))
            single = 'SUBTRACT', 1, ('POWER', ('DIVIDE', ('SUBTRACT', 1, albedo), ('ADD', 1, ('MULTIPLY', bent, (
                'POWER', albedo, 0.886)))), 2)
            # A channel of no radius beside others walks the least free path to its color, as near the diffuse
            # FlexKernels tints what refracts by the albedo, which the medium's color carries here alone
            sss_share = subsurface
            if not nonzero(fold(('SUBTRACT', 1, sss_share))): transparency, albedo = 1, 1
            else: transparency, albedo = mix(passing, 1, entering), mix(albedo, 1, sss_share)
            absorption = 'SUBTRACT', 1, ('DIVIDE', ('SUBTRACT', 1, single), path)
            density, scatter = 1, ('DIVIDE', single, path)
        # The specular level scales the reflectance at normal incidence of the share not transmitted, as Cycles'; a
        # tint or level off Blender's defaults marks the tint, the shader compiling both out for scenes marking none
        tint, factor = get('Edge Tint' if node.type == 'BSDF_METALLIC' and node.fresnel_type == 'F82' else
            'Specular Tint', hair_tint), get('Specular IOR Level', 0.5)  # Hair's its R lobe's tint
        factor = fold(('MAXIMUM', 0, factor))  # A linked one may be below 0
        level = mix(('MULTIPLY', factor, 2), 1, passing)
        if any(isinstance(x, tuple) or numpy.any(x != y) for x, y in ((tint, 1), (factor, 0.5))):
            tint = 'SPECULAR', tint
        # Blender's sheen over the base by its weight and tint, or the Sheen BSDF's alone, marked where there is one
        sheen = get('Sheen Weight')
        dye = fold(('MAXIMUM', 0, get('Color' if node.type == 'BSDF_SHEEN' else 'Sheen Tint', 1)))  # No most
        sheen = ('SHEEN', dye) if node.type == 'BSDF_SHEEN' else nonzero(sheen) and ('SHEEN', ('MULTIPLY', sheen,
            dye)) or 0
        # Its anisotropy, Principled's and the Metallic BSDF's by their aspect, the Glossy and Glass BSDFs' mapped onto
        # it, the sign swapping the axes, as Cycles maps both; turned about the normal from the tangent, marked where
        # there is one
        principled = node.type == 'BSDF_PRINCIPLED'
        anisotropy = get('Anisotropic' if principled else 'Anisotropy')
        glossy = between(anisotropy, -0.99, 0.99)
        anisotropy = nonzero(anisotropy) and ('ANISOTROPIC', ('DIVIDE', ('MULTIPLY', glossy, ('SUBTRACT', 2,
            absolute(glossy))), -0.9) if node.type in ('BSDF_GLOSSY', 'BSDF_GLASS') else between(anisotropy, 0, 1)) or 0
        if node.type in VOLUMES:  # A volume's is its phase's Henyey-Greenstein asymmetry, short of ±1, where its
            phase = getattr(node, 'phase', 'HENYEY_GREENSTEIN')
            if phase != 'HENYEY_GREENSTEIN': skipped(node, phase)
            g = fold(between(get('Anisotropy', 0), -0.999, 0.999))  # density is 0 / 0; none at 0 nor of another phase
            anisotropy = g if nonzero(g) and phase == 'HENYEY_GREENSTEIN' else 0
        # Transmitting and refracting by the share of the energy not metallic, as Cycles' shaders mix it. A volume
        # shader's Alpha is its Draine phase's α, which covers nothing
        alpha = 1 if hasattr(node, 'phase') else get('Alpha', 1)
        # Its emission toward the view, by what its own coat and sheen pass, both over it; seen from within, neither is
        glow, weight = ('MULTIPLY', ('MULTIPLY', emissive, strength), alpha), get('Coat Weight')
        if (nonzero(weight) or sheen) and nonzero(fold(glow)):
            passed = ('LAYERED', get('Normal'), vector(weight, get('Coat Roughness'), get('Coat IOR')),
                get('Coat Tint'), get('Coat Normal'), sheen and sheen[1], get('Sheen Roughness'))
            if nonzero(inner := fold(('MULTIPLY', transparency, solid))):
                passed = 'SELECT', ('MULTIPLY', ('BACKFACING',), ('LESS_THAN', 0, inner)), 1, passed
            glow = 'MULTIPLY', glow, passed
        value = [get('Normal', ('NORMAL',)), albedo, metallic, roughness,
            glow, ('MULTIPLY', transparency, ('SUBTRACT', 1,
            metallic)), ('ADD', 1, ('MULTIPLY', ('SUBTRACT', ior, 1), ('SUBTRACT', 1, metallic))),
            tint, level, alpha, absorption, density, scatter,
            ('TRANSLUCENT', get('Color')) if node.type == 'BSDF_TRANSLUCENT' else 0, sheen,
            get('Roughness' if node.type == 'BSDF_SHEEN' else 'Sheen Roughness', 0.5), anisotropy,
            get('Anisotropic Rotation' if principled else 'Rotation'), get('Tangent')] + ([None, hair] if hair else [])
        if node.type in ('BSDF_TRANSPARENT', 'BSDF_RAY_PORTAL'): SIDE['cleared'].add(id(value))
        if node.type == 'BSDF_SHEEN' and node.distribution == 'ASHIKHMIN':  # Its velvet, marked, after a hair of none
            value += [None, 0, ('VELVET', 1)]
        # A toon lobe marked by weight, Size and Smooth, the glossy's weight negative, after a hair and velvet of none
        if node.type == 'BSDF_TOON':
            w = 1 if node.component == 'DIFFUSE' else -1
            value += [None, 0, 0, ('TOON', vector(w, ('MULTIPLY', w, get('Size')), ('MULTIPLY', w, get('Smooth'))))]
        # A coat follows as the surface of a clear dielectric covering by its weight, emitting nothing of its own
        if nonzero(weight):
            value.append([get('Coat Normal'), get('Coat Tint'), 0, get('Coat Roughness'), 0, 1, get('Coat IOR'), 1, 1,
                weight])
        # Its wavelengths spread by k = Scale / Abbe where it transmits, marked, after a coat, or none, and a hair,
        # velvet and toon of none; none of an Abbe number of 0 or below
        dispersion = principled and fold(('DIVIDE', between(get('Transmission Dispersion Scale'), 0, 1),
            ('MAXIMUM', get('Transmission Dispersion Abbe Number'), 0)))
        if nonzero(dispersion) and nonzero(get('Transmission Weight')) and nonzero(solid):
            value += [None][len(value) - 19:] + [0, 0, 0, ('DISPERSION', dispersion)]
        # Its diffuse's roughness after a coat, hair, velvet, toon and dispersion or none, where it has a diffuse
        rough = get('Roughness' if node.type == 'BSDF_DIFFUSE' else 'Diffuse Roughness')
        if nonzero(rough) and nonzero(fold(('MULTIPLY', ('SUBTRACT', 1, metallic), ('SUBTRACT', 1, transparency)))):
            value += [*LAYERS[len(value) - 19:], rough]
        # With partial Transmission and a Specular IOR Level linked or not 0.5, split dielectric and glass so that it
        # scales only the dielectric reflection before nonlinear Fresnel, matching Cycles; Specular Tint tints both
        if principled and not nonzero(thin) and not (nonzero(radius) and sealed()) and nonzero(passing) \
                and nonzero(fold(('SUBTRACT', 1, passing))) and nonzero(fold(('SUBTRACT', 1, metallic))) \
                and (isinstance(factor, tuple) or numpy.any(factor != 0.5)):
            def lobe(met, tr, ind, sp_tint, sp_lev, keep_disp=False, keep_rough=False):
                part = value[:]
                part[2], part[5], part[6], part[7], part[8] = met, tr, ind, sp_tint, sp_lev
                if not keep_disp and len(part) > 23: part[23] = 0
                if not keep_rough and len(part) > 24: part[24] = 0
                return part
            dielectric = fold(('SUBTRACT', 1, metallic))
            parts = [
                (fold(('MULTIPLY', dielectric, ('SUBTRACT', 1, passing))),
                    lobe(0, 0, ior, tint, ('MULTIPLY', factor, 2), keep_rough=True)),
                (fold(('MULTIPLY', dielectric, passing)),
                    lobe(0, 1, ior, tint, 1, keep_disp=True))]
            if nonzero(metallic): parts.append((metallic, lobe(1, 0, 1, tint, 1)))
            SIDE['parts'] = parts
        sss_parts = None
        if nonzero(sss_share) and nonzero(fold(('SUBTRACT', 1, sss_share))):
            bright = ('MULTIPLY', factor, 2)
            w_glass = fold(('MULTIPLY', ('SUBTRACT', 1, metallic), passing))
            w_diff = fold(('SUBTRACT', ('SUBTRACT', ('SUBTRACT', 1, metallic), w_glass), sss_share))
            # Volume-scattered SSS rays (BACKFACING & !Is_Transmission) exit solely through SSS; when glass is also
            # present, clear glass rays hitting a backface keep glass weight while routing SSS share to opaque diffuse
            # so glass never exits through the albedo=1 SSS lobe, matching Cycles two-face transmission
            if nonzero(w_glass):
                back_glass = ('MULTIPLY', ('BACKFACING',), ('LIGHT_PATH', 6))
                exiting = ('MULTIPLY', ('BACKFACING',), ('SUBTRACT', 1, ('LIGHT_PATH', 6)))
                stay = ('SUBTRACT', 1, exiting)
                w_sss_lobe = fold(('ADD', ('MULTIPLY', sss_share, ('SUBTRACT', 1, ('BACKFACING',))), exiting))
                w_diff_lobe = fold(('ADD', ('MULTIPLY', w_diff, stay), ('MULTIPLY', sss_share, back_glass)))
                w_glass_lobe = fold(('MULTIPLY', w_glass, stay))
                w_metal_lobe = fold(('MULTIPLY', metallic, stay))
            else:
                exiting = ('BACKFACING',)
                stay = ('SUBTRACT', 1, exiting)
                w_sss_lobe = mix(sss_share, 1, exiting)
                w_diff_lobe = fold(('MULTIPLY', w_diff, stay))
                w_glass_lobe = 0
                w_metal_lobe = fold(('MULTIPLY', metallic, stay))
            def lobe(alb, met, tr, ind, lev, keep_disp=False, keep_rough=False, keep_sss=False):
                part = value[:]
                part[1], part[2], part[5], part[6], part[8] = alb, met, tr, ind, lev
                if not keep_sss: part[10], part[11], part[12] = 1, 0, 0
                if not keep_disp and len(part) > 23 and marks(part[23], 'DISPERSION'): part[23] = 0
                if not keep_rough and len(part) > 24: part[24] = 0
                return part
            sss_parts = [(w_sss_lobe, lobe(1, 0, 1, ior, bright, keep_sss=True))]
            if nonzero(w_diff_lobe): sss_parts.append((w_diff_lobe,
                lobe(color, 0, 0, ior, bright, keep_rough=True)))
            if nonzero(w_glass_lobe): sss_parts.append((w_glass_lobe, lobe(color, 0, 1, ior, 1, keep_disp=True)))
            if nonzero(w_metal_lobe): sss_parts.append((w_metal_lobe, lobe(color, 1, 0, 1, bright)))
            if not nonzero(thin): SIDE['parts'] = sss_parts
        # Thin Wall, by Blender's manual a slab of no thickness, its layers mirrored around the base, as OpenPBR, which it
        # names, has it: its subsurface reflects (1 - g) / 2 of the color diffusely and passes (1 + g) / 2; its
        # transmission is two faces of reflectance F, a passed from one to the other, light going between them:
        # T = a (1 - F)^2 (1 + (a F)^2 + ...) = a (1 - F)^2 / (1 - (a F)^2), straight on, R = F + a F T, 1 - T at a = 1
        # => a white mirror's share r = 2 F / (1 + F), its color R / r = (1 + F) / 2 (1 + a T),
        #    beside a Transparent's 1 - r, its color T / (1 - r) = a (1 - F^2) / (1 - (a F)^2)
        # Rough, in the Transparent's place FlexKernels' sheet, a dispersion below 0: its reflection's lobe mirrored
        # through it, of a narrower alpha. Facets of slopes m on both faces, each of alpha, turn a ray met at c by
        # g = sqrt((n^2 - 1 + c^2) / c^2) - 1 times their difference, a reflection by 2 m. GGX's long tails: half the
        # differences lie within 1.67 alpha, not sqrt(2) alpha => alpha_t = 1.67 alpha g / 2, the ratio of medians,
        # alpha_t^2 = 0.7 (alpha g)^2; steep ones by less, 1 / alpha_t^2 + 8 / |n - 1|, fitted beside it to the medians
        # of rays traced through two faces of n 1.2 to 2, roughness 0.2 to 1, c 1 to 0.4: 8 % off on the mean, 26 % at
        # most; too wide for n nearer 1, whose few degrees are up to 1.7 times those traced at 1.05
        if nonzero(thin):
            cosine = 'DOT_PRODUCT', ('INCOMING',), value[0]
            f, squared = ('DIELECTRIC', cosine, ior), ('MULTIPLY', cosine, cosine)
            g = 'SUBTRACT', ('POWER', ('DIVIDE', ('ADD', ('SUBTRACT', ('MULTIPLY', ior, ior), 1), squared), squared),
                0.5), 1
            wide = 'MULTIPLY', ('MULTIPLY', ('POWER', roughness, 4), ('MULTIPLY', g, g)), 0.7  # Of small slopes
            wide = 'DIVIDE', wide, ('ADD', 1, ('DIVIDE', ('MULTIPLY', wide, 8), absolute(('SUBTRACT', ior, 1))))
            clear = 'DIVIDE', ('MULTIPLY', color, ('SUBTRACT', 1, ('MULTIPLY', f, f))), ('SUBTRACT', 1, ('POWER', (
                'MULTIPLY', color, f), 2))
            r = 'DIVIDE', ('MULTIPLY', 2, f), ('ADD', 1, f)
            mirror = 'MULTIPLY', ('DIVIDE', ('ADD', 1, f), 2), ('ADD', 1, ('MULTIPLY', color, ('MULTIPLY', clear, (
                'SUBTRACT', 1, r))))
            through = 'MULTIPLY', within, ('DIVIDE', ('ADD', 1, between(get('Subsurface Anisotropy'), -1, 1)), 2)
            part = lambda *base, translucent=0: [value[0], *base[:3], value[4], *base[3:], alpha, 1, 0, 0, translucent,
                *value[14:20]]
            bright, row = ('MULTIPLY', factor, 2), part(('MULTIPLY', clear, clear), 0, 0, 1, 1, 1, 1)
            shares = [(1, row)]
            if nonzero(roughness) and nonzero(passing):
                row = part(row[1], 0, ('POWER', wide, 0.25), 1, ior, 1, 1)
                shares = [(1, row + [None][len(row) - 19:] + [0, 0, 0, ('THIN', -1)])]
            diffuse = part(('MULTIPLY', color, ('SUBTRACT', 1, through)), 0, roughness, 0, ior, tint, bright,
                translucent=nonzero(within) and ('TRANSLUCENT', ('MULTIPLY', color, through)) or 0)
            if nonzero(rough): diffuse += [*LAYERS[len(diffuse) - 19:], rough]  # On both sides
            for share, side in ((r, part(mirror, 1, roughness, 0, 1, 1, 1)), (('SUBTRACT', 1, passing), diffuse),
                    (metallic, part(color, 1, roughness, 0, 1, tint, bright)), (solid, value)):  # Each over those
                # before it by its share
                added_parts = [(('MULTIPLY', share, w), x) for w, x in sss_parts] if side is value and sss_parts \
                    else [(share, side)]
                shares = [*((('MULTIPLY', w, ('SUBTRACT', 1, share)), x) for w, x in shares), *added_parts]
                row = [x if x is y else mix(x, y, share) for x, y in zip(row, side)]
            SIDE['parts'], value = shares, row + value[len(row):]
            if len(shares[0][1]) > 23 and not (len(value) > 23 and marks(value[23], 'DISPERSION')):  # As a whole a sheet too, where rough, so as to ask for no code of rough glass
                value += LAYERS[len(value) - 19:]
                value[23] = 'THIN', -1
    if hasattr(output, 'default_value') and animated(output):  # As of a value node
        value = ('ANIMATED', value) if isinstance(value, tuple) else Animated(value, animated_source(output, groups))
    if key is not None and not isinstance(value, list): cache[key] = value
    if socket.type in ('VALUE', 'BOOLEAN') and output.type in WEIGHTS: return 'DOT_PRODUCT', value, WEIGHTS[output.type]
    if socket.type == 'SHADER' and not isinstance(value, list): value = [*BLACK[:4], value, *BLACK[5:]]  # Emits it
    return value

def closed(ob, mesh):  # Whether the object is a closed mesh, each edge shared by two faces
    if ob.type != 'MESH': return False
    edges = numpy.empty(len(mesh.loops), 'i')
    if len(edges): mesh.attributes['.corner_edge'].data.foreach_get('value', edges)  # The loops' edges, read whole
    return bool(numpy.all(numpy.bincount(edges, minlength=len(mesh.edges)) == 2))
def around(instance, ob):  # An object's bounds in the world
    corners = [instance.matrix_world @ Vector(c) for c in ob.bound_box]
    return numpy.min(corners, 0), numpy.max(corners, 0)

def shaded_fog(fogs, sheets):  # Whether every volume that scatters, given by its bounds, whether a closed body that
    # passes no shadow ray bounds it, and its media, is in such a one or right under a clear sheet that passes none, as
    # sea under its surface: the sheet's bounds as wide and long, no more than a tenth of the volume's height off its
    # top; or lies within another's bounds that is. By bounds alone, which a hole in the sheet escapes: there the sky
    # lights the fog by its phase rays alone, right but noisier
    def under(low, high):
        slack = 1e-3 * (high - low)[:2]
        return any((a[:2] <= low[:2] + slack).all() and (b[:2] >= high[:2] - slack).all()
            and abs(a[2] - high[2]) <= (high - low)[2] / 10 for a, b in sheets.values())
    fogs = [fog for *fog, media in fogs.values() if any(nonzero(MEDIA.get(key, (0,) * 4)[2]) for key in media)]
    held = [(low, high) for low, high, sealed in fogs if sealed or under(low, high)]
    return all(any((a <= low + 1e-3 * (high - low)).all() and (b >= high - 1e-3 * (high - low)).all() for a, b in held)
        for low, high, _ in fogs)

# Of the object whose material shade() resolves: whether it is closed, and whether its subsurface scattering asked
SEALING = {'closed': True, 'asked': False}
STEFAN_BOLTZMANN = 5.670374419e-8  # W / (m^2 K^4), CODATA 2018
BLACKBODY_UNIT = 1e-6  # Blender's unit scale of a volume's Blackbody Intensity 1
HAIRS = {}  # Of each hair table, by its entry, its first level
FOLDED = {}  # Of each sky's folded chain, by its expression's key, its table, until a full export
SOURCES = {}  # Of each node's table, by its original, the evaluated node it was last read from
MEDIA = {}  # Of each material shade() resolved, its volume's absorption, density, scattering color and emission
MEDIA_PHASE = {}  # Of each material shade() resolved, its volume's phase asymmetry (None for non-volume/SSS)
GRIDS = {}  # Of the fluid domain shaded, its name and its grids by Cycles' attribute names
media_key = lambda material: (material, GRIDS[None]) if GRIDS else material  # MEDIA's key, a domain's its own
GRID_WAIT = 120  # Seconds a render's job waits for the main thread to read a volume's grids, as a script holds it
def reading():  # Whether this thread is inside lattice(), whose temporary IDs make Blender update viewports
    frame = sys._getframe(1)
    while frame and frame.f_code is not lattice.__code__: frame = frame.f_back
    return bool(frame)
# f() on the main thread, where a grid's read makes IDs: at once there, else by a timer the job waits for
def on_main(f, what):
    if threading.current_thread() is threading.main_thread(): return f()
    done, out = threading.Event(), []
    # The read, then a timer after it, which Blender runs in order and whether or not the read raised, ending the wait
    bpy.app.timers.register(lambda: (out.append(f()), None)[1])
    bpy.app.timers.register(lambda: (done.set(), None)[1])
    if not done.wait(GRID_WAIT): raise RuntimeError(f"Flex: reading {what} did not finish: the main "
        'thread did not answer, as while a script waits on this render')
    if not out: raise RuntimeError(f"Flex: reading {what} failed, as Blender's console shows")
    return out[0]
# The evaluated grid, saved and reloaded, read per active voxel or tile (value, index, extent) by Grid To Points
def lattice(ob, name):
    # Its own file: Blender caches volumes by path
    path = os.path.join(bpy.app.tempdir, f'flex grid {time.time_ns()}.vdb')
    ob.data.grids.save(path)
    scene, tree = bpy.data.scenes.new('flex grid'), bpy.data.node_groups.new('flex grid', 'GeometryNodeTree')
    (source := bpy.data.objects.new('flex grid', bpy.data.volumes.new('flex grid'))).data.filepath = path
    tree.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    info, get, points, verts, out = (tree.nodes.new(t) for t in ('GeometryNodeObjectInfo', 'GeometryNodeGetNamedGrid',
        'GeometryNodeGridToPoints', 'GeometryNodePointsToVertices', 'NodeGroupOutput'))
    info.inputs['Object'].default_value, get.inputs['Name'].default_value = source, name
    vector = ob.data.grids[name].data_type == 'VECTOR_FLOAT'  # Its three components, else its value
    get.data_type = points.data_type = 'VECTOR' if vector else 'FLOAT'
    tree.links.new(info.outputs['Geometry'], get.inputs['Volume'])
    tree.links.new(get.outputs['Grid'], points.inputs[0])
    geometry = points.outputs['Points']
    for field, kind in (('Value', 'FLOAT_VECTOR' if vector else 'FLOAT'), ('X', 'INT'), ('Y', 'INT'), ('Z', 'INT'),
        ('Extent', 'INT')):
        store = tree.nodes.new('GeometryNodeStoreNamedAttribute')
        store.data_type, store.inputs['Name'].default_value = kind, field.lower()
        tree.links.new(geometry, store.inputs['Geometry']), tree.links.new(points.outputs[field], store.inputs['Value'])
        geometry = store.outputs['Geometry']
    tree.links.new(geometry, verts.inputs['Points']), tree.links.new(verts.outputs['Mesh'], out.inputs[0])
    holder = bpy.data.objects.new('flex grid', bpy.data.meshes.new('flex grid'))
    scene.collection.objects.link(holder)
    holder.modifiers.new('flex grid', 'NODES').node_group = tree
    scene.view_layers[0].update()
    evaluated = holder.evaluated_get(scene.view_layers[0].depsgraph).data
    count = len(evaluated.vertices)  # None of a grid without an active voxel, read as one voxel of 0: no medium
    read = {field: numpy.zeros((max(count, 1), 3) if vector and field == 'value' else max(count, 1), kind) + (field
        == 'extent')
        for field, kind in (('value', 'f'), ('x', 'i'), ('y', 'i'), ('z', 'i'), ('extent', 'i'))}
    for field, values in (read.items() if count else ()):
        evaluated.attributes[field].data.foreach_get(('value', 'vector')[values.ndim - 1], values.ravel())
    # Below its clipping, empty: a volume object's as set, a volume a mesh's geometry nodes make its own
    clipping = (ob.original.data if ob.original.type == 'VOLUME' else ob.data).render.clipping
    if not vector: read['value'][read['value'] < clipping] = 0
    mesh, volume = holder.data, source.data
    bpy.data.objects.remove(holder), bpy.data.meshes.remove(mesh), bpy.data.node_groups.remove(tree)
    bpy.data.objects.remove(source), bpy.data.volumes.remove(volume), bpy.data.scenes.remove(scene), os.remove(path)
    # Removing them left every view layer's objects unread; an animation's next frame, whose scene Blender copies so,
    # crashes, unless read again here
    for layer in (layer for scene in bpy.data.scenes for layer in scene.view_layers): layer.objects.active
    return read
GRID_CELLS = 512 ** 3  # Most voxels of a volume's grid over its active index box, which renders dense
oversized = lambda volume, name, size: (size.prod() > GRID_CELLS or size[2] >= 4096) and (f"Flex: the grid '{name}' "
    f"of volume '{volume}' spans {size[0]} x {size[1]} x {size[2]} voxels; Flex renders at most {GRID_CELLS} over a "
    "grid's active box, fewer than 4096 deep")  # A grid step packs its depth in 12 bits
GRID_STEPS = 1, 2, 4, 8  # Voxels a dense cell spans per axis, the fewest that fit; tiles span 8 or more, aligned
# The voxels and tiles read, dense over their active index box, in the caller's thread; of a grid too wide, a step's
# cube of voxels averaged per cell
def dense(read, volume, name):
    index = numpy.column_stack((read['x'], read['y'], read['z']))
    high = (index + read['extent'][:, None]).max(0)
    span = lambda step: -(-high // step) - index.min(0) // step  # Cells over the active box, aligned to the step
    step = next((step for step in GRID_STEPS if not oversized(volume, name, span(step))), None)
    if not step: raise ValueError(oversized(volume, name, high - index.min(0)))
    if step > 1: print(f"Flex: the grid '{name}' of volume '{volume}' renders averaged over {step}^3 voxels a cell")
    low, size = index.min(0) // step * step, span(step)
    values = numpy.zeros((*size[::-1], *read['value'].shape[1:]), 'f')
    one, (x, y, z) = read['extent'] == 1, ((index - low) // step).T
    if step == 1: values[z[one], y[one], x[one]] = read['value'][one]  # Voxels at once, then tiles, whose voxels all
    else: numpy.add.at(values, (z[one], y[one], x[one]), read['value'][one] / step ** 3)  # hold its value
    for k in numpy.flatnonzero(~one):
        e = read['extent'][k] // step
        values[z[k]:z[k] + e, y[k]:y[k] + e, x[k]:x[k] + e] = read['value'][k]
    return values.reshape(size.prod(), *read['value'].shape[1:]), low, size, step
# index = matrix_object⁻¹ · p, voxel k centred at index k, dense cell k − low centred at (k − low + 0.5) / size
# => point = (index − low + 0.5) / size; of cells a step of voxels wide, (index − low + 0.5) / (size · step)
def volume_grid(ob, name, frame, lattices):
    if lattices.get((ob.name, name), (None,))[0] != frame:  # Read anew on another frame
        values, low, size, step = read = dense(on_main(lambda: lattice(ob, name),
            f"the grids of volume '{ob.name}'"), ob.name, name)
        dyn = bool(getattr(ob.data, 'is_sequence', False))
        wrap = (lambda v: ('ANIMATED', v)) if dyn else (lambda v: v)
        point = transform(ob.data.grids[name].matrix_object.inverted(), ('OBJECT',), dyn)
        point = 'DIVIDE', ('ADD', ('SUBTRACT', point, wrap(low)), 0.5), wrap(size * step)
        lattices[ob.name, name] = frame, read, [Grid(channel, size.tolist(), point, dynamic=dyn) for channel in
            values.reshape(len(values), -1).T]
    return lattices[ob.name, name][2]
# The corners of an object's box, a volume object's half a voxel wider each way, as far as filled_box() may pass it, but
# of a grid averaged over several, by less than the margin of the world's box, which asks
def cornered(ob):
    corners = numpy.array(ob.bound_box)
    if ob.type == 'VOLUME':
        ob.data.grids.load()
        reach = numpy.max([numpy.abs(numpy.array(grid.matrix_object)[:3, :3]).sum(1) / 2 for grid in ob.data.grids], 0,
            initial=0)
        corners += numpy.sign(corners - corners.mean(0)) * reach
    return corners
# The box a volume object is filled in, as Blender's: a whole voxel past the last ones of the grids its materials read,
# over which those, read between voxels, fall to 0; without a read its own box, which is rounded up to blocks of 8
def filled_box(ob, frame, lattices):
    GRIDS.update(fluid(ob, (ob.name, 1), frame, lattices))
    SIDE['volume'], ends = True, []
    for material in GRIDS['fillers'] or [None]: filler_of(material)  # Reads them, each once an export
    SIDE['volume'] = False
    for name in (name for name in GRIDS['names'] if name in GRIDS):
        values, first, size, step = lattices[ob.name, name][1]
        if size.prod() == 1 and not values.any(): continue  # Of no active voxel
        x, y, z = zip(first - (step + 1) / 2, first + size * step + (step - 1) / 2)  # By their voxels' index
        ends += [ob.data.grids[name].matrix_object @ Vector((a, b, c)) for a in x for b in y for c in z]
    GRIDS.clear()
    return extent(numpy.array(ends or ob.bound_box))
# That box as a mesh: 12 triangles' corners, flat normals, no UVs or colors, and the texture space of the object's own
# box, past which its generated points may run
def boxed(ob, low, high):
    start, end = extent(numpy.array(ob.bound_box))
    corners = numpy.array([(i & 1, i >> 1 & 1, i >> 2) for i in range(8)], 'f')  # Faces of -z, z, -y, y, -x, x
    faces = numpy.array(((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)))
    vertex, n = faces[:, (0, 1, 2, 0, 2, 3)].ravel(), 36
    normal = numpy.repeat(numpy.array([[0, 0, -1], [0, 0, 1], [0, -1, 0], [0, 1, 0], [-1, 0, 0], [1, 0, 0]], 'f'), 6, 0)
    tangent = numpy.repeat(numpy.array([[1, 0, 0, 1]] * 4 + [[0, 1, 0, 1]] * 2, 'f'), 6, 0).reshape(-1, 3, 4)
    points = low + corners * (high - low)
    return points.ravel(), vertex, numpy.arange(n), numpy.zeros(n // 3, 'i'), normal.ravel(), numpy.zeros(2 * n, 'f'), \
        tangent, numpy.zeros((n, 4), 'f'), (points - start) / numpy.where(end > start, end - start, 1), \
        ((start + end) / 2, (end - start) / 2)
# Of an object in the world its name and what a volume object's density and emission are divided by: in its own Space,
# Object, its matrix's length of (1, 1, 1) / sqrt(3), the root of the mean of its scales' squares, any way a ray goes;
# to six digits, so that instances turned share a row
def spanned(ob, matrix):
    wide = (matrix.to_3x3() @ Vector((1, 1, 1))).length / math.sqrt(3) if ob.type == 'VOLUME' and ob.data.render.space \
        == 'OBJECT' else 1
    return ob.name, float(f'{max(wide, 1e-9):.6g}')
def fluid(ob, own, frame, lattices):  # Of a gas domain or a volume object, spanned(), grids' names and how one is read
    if ob.type == 'VOLUME':
        ob.data.grids.load()
        # Its materials as Blender counts them, by its evaluated data: out of geometry nodes, their one. Of its grids the
        # integer ones too, which Get Named Grid reads as float
        return {None: own, 'fillers': [slot.material for slot in ob.material_slots][:len(ob.data.materials)],
            'names': [g.name for g in ob.data.grids if g.data_type in ('FLOAT', 'VECTOR_FLOAT', 'INT')],
            'read': lambda name: volume_grid(ob, name, frame, lattices)}
    domain = next((m.domain_settings for m in ob.modifiers if m.type == 'FLUID' and m.fluid_type == 'DOMAIN'
        and m.domain_settings.domain_type == 'GAS'), None)
    if not domain: return {}
    # The box the evaluated (adaptive) domain spans
    low, high = extent(numpy.array(ob.bound_box))
    point = 'DIVIDE', ('SUBTRACT', ('OBJECT',), ('ANIMATED', low)), ('ANIMATED', high - low)
    # Heat at the simulation's resolution, the others at the noise's; color as RGBA, RGB premultiplied
    def read(name):
        values = numpy.empty(len(getattr(domain, name + '_grid')), 'f')
        getattr(domain, name + '_grid').foreach_get(values)
        size = (numpy.array(domain.domain_resolution) * (domain.noise_scale if domain.use_noise and name != 'heat'
            else 1)).tolist()
        alpha = name == 'color' and Grid(values[3::4], size, point, dynamic=True)
        return [Grid(values[k::4], size, point, alpha, dynamic=True) for k in range(3)] + [alpha] if alpha \
            else [Grid(values, size, point, dynamic=True)]
    return {None: own, 'names': ('density', 'flame', 'heat', 'temperature', 'color'), 'read': read}
def grid(name, kind):  # Of the domain or volume shaded, its grid of that name, read once, as a float, color or alpha
    if not GRIDS or name not in GRIDS['names']: return None
    if name not in GRIDS: GRIDS[name] = GRIDS['read'](name)
    reads = [('GRID', channel.point, channel) for channel in GRIDS[name]]
    if len(reads) == 1: return reads[0] if kind != 'alpha' else 1
    # A vector grid's components; a domain's color interpolated, then unpremultiplied
    color = vector(*reads) if len(reads) == 3 else vector(*(('DIVIDE', read, reads[3]) for read in reads[:3]))
    alpha = reads[3] if len(reads) == 4 else 1
    return alpha if kind == 'alpha' else color if kind == 'color' else ('DOT_PRODUCT', color, WEIGHTS['VECTOR'])
# A shader socket's closures as Cycles keeps them: each (its weight, its surface), a Mix Shader's sides weighed by
# 1 - factor and factor, its factor clamped, an Add Shader's both kept; no shader, an emission and a holdout none, as
# the surface's own emission stands
def closures(socket, groups=(), weight=1):
    link = fed(socket, groups)
    if not link: return []
    node, output = link.from_node, link.from_socket
    if node.type == 'GROUP_INPUT':
        return closures(groups[-1].inputs[[*node.outputs].index(output)], groups[:-1], weight)
    if node.type == 'REROUTE': return closures(node.inputs[0], groups, weight)
    if node.mute: return next((closures(passed.from_socket, groups, weight) for passed in node.internal_links
        if passed.to_socket == output), [])
    if node.type == 'GROUP':
        inner = inside_of(node)
        return closures(inner.inputs[[*node.outputs].index(output)], (*groups, node), weight)
    if node.type == 'MIX_SHADER':
        factor = clamp(resolve(node.inputs[0], groups))
        return [*closures(node.inputs[1], groups, ('MULTIPLY', weight, ('SUBTRACT', 1, factor))),
            *closures(node.inputs[2], groups, ('MULTIPLY', weight, factor))]
    if node.type == 'ADD_SHADER': return [*closures(node.inputs[0], groups, weight), *closures(node.inputs[1],
        groups, weight)]
    if node.type in ('EMISSION', 'HOLDOUT') or output.type != 'SHADER': return []  # A color emits it
    SIDE['parts'] = None
    whole = resolve(socket, groups)
    return [(('MULTIPLY', weight, w), part) for w, part in SIDE['parts']] if SIDE['parts'] else [(weight, whole)]
# Attributes a smooth Diffuse has as BLACK has them, light not linear in them or a lobe of its own
UNEVEN = 2, 3, 6, 7, 8, 15, 16, 19, 21, 22, 24
# Of those of any weight, several each with its Alpha a in its weight w, as Cycles weighs them: its surface covering
# whole at w a, all beside one Transparent of the sum of w (1 - a); and each one's Alpha, which its colors associate by.
# So one alone, an Emission or none having the rest of the weight, that transmits, as the row would transmit by the
# weight's root too, or is of UNEVEN attributes, which the row would fade by the weight, beside a black Diffuse of that
# rest where still alone; but by weights of 0 and 1 alone, a side each, the row does as well, and a subsurface keeps it,
# whose light would meet the black Diffuse again on its way out, as does hair
def weighed(closures):
    some = lambda value: isinstance(value, list) or isinstance(fold(value), tuple) or numpy.any(fold(value))
    has = lambda part, k: len(part) > k and part[k] is not None and some(part[k] if k > 18 else ('SUBTRACT', part[k],
        BLACK[k]))
    closures = [(weight, part, part[9]) for weight, part in closures if some(weight)]
    lone = len(closures) == 1 and not some(closures[0][1][11]) and (some(closures[0][1][5]) or not has(closures[0][1],
        20) and any(has(closures[0][1], k) for k in UNEVEN)) and any(
        some(('MULTIPLY', side, ('SUBTRACT', 1, side))) for side in (moved_to(closures[0][0], side, {}, 'BACKFACING')
        for side in (0, 1)))
    if (lone or len(closures) > 1) and any(some(('SUBTRACT', 1, alpha)) for *_, alpha in closures):
        clear = 0
        for weight, _, alpha in closures: clear = 'ADD', clear, ('MULTIPLY', weight, ('SUBTRACT', 1, alpha))
        blank = [('NORMAL',), 1, 0, 0, 0, 1, *BLACK[6:]]
        SIDE['cleared'].add(id(blank))
        copied = []
        for weight, part, alpha in closures:
            row = [*part[:9], 1, *part[10:]]
            if id(part) in SIDE['cleared']: SIDE['cleared'].add(id(row))
            copied.append((('MULTIPLY', weight, alpha), row, alpha))
        closures = [closure for closure in (*copied, (clear, blank, 0)) if some(closure[0])]
    if lone and len(closures) == 1: closures.append((('SUBTRACT', 1, closures[0][0]), BLACK, 1))
    return closures

# Whether resolve() resolves a material's Volume socket, where volume shaders emit; what it reads by name;
# the groups around the node it makes the value of; a thin sheet's weighted closures, as resolve() tells closures(); and
# the length of the ray and the scene's frame
SIDE = {'volume': False, 'reads': {}, 'groups': (), 'distance': 10, 'film': False, 'parts': None, 'cleared': set(),
    'length': RAY_LENGTH, 'frame': 0, 'world': None}
def endless(socket):  # A sun's or the world's surface, by rays without an end
    SIDE['length'] = FLT_MAX
    with ExportScope(resolved=True): surface = resolve(socket)
    SIDE['length'] = RAY_LENGTH
    return surface
def sealed():
    SEALING['asked'] = True
    return SEALING['closed']

# The material's surface as its row: the row of its surface, filled by its volume; black without an output; passing
# rays straight through without a surface shader
class Default:  # An input at its value, linked to nothing, as resolve() reads it
    links, is_output, enabled, id_data = (), False, True, types.SimpleNamespace(animation_data=None)
    def __init__(self, name, type, value): self.name, self.type, self.default_value = name, type, value
    def path_from_id(self, prop): return prop
    @property
    def is_linked(self): return bool(self.links)
class Inputs(list):  # A node's inputs, by order and by name
    def __contains__(self, name): return any(input.name == name for input in self)
    def __getitem__(self, key): return next(i for i in self if i.name == key) if isinstance(key, str) else \
        super().__getitem__(key)
# The default volume, Principled Volume's defaults as stand-in sockets, for a volume object no Volume output fills
DEFAULT_VOLUME = Default('Volume', 'SHADER', None)
DEFAULT_VOLUME.links = [types.SimpleNamespace(is_valid=True, is_muted=False, from_socket=DEFAULT_VOLUME,
    from_node=types.SimpleNamespace(type='PRINCIPLED_VOLUME', mute=False, outputs=[DEFAULT_VOLUME], inputs=Inputs(
    Default(*input) for input in (('Color', 'RGBA', (0.5, 0.5, 0.5, 1)), ('Color Attribute', 'STRING', ''),
    ('Density', 'VALUE', 1), ('Density Attribute', 'STRING', 'density'), ('Anisotropy', 'VALUE', 0),
    ('Absorption Color', 'RGBA', (0, 0, 0, 1)), ('Emission Strength', 'VALUE', 0), ('Emission Color', 'RGBA',
    (1, 1, 1, 1)), ('Blackbody Intensity', 'VALUE', 0), ('Blackbody Tint', 'RGBA', (1, 1, 1, 1)),
    ('Temperature', 'VALUE', 1000), ('Temperature Attribute', 'STRING', 'temperature')))))]
def divided(value, by):  # A volume's density or glow by a number above 0: within the constants it is made of, the
    # nearest where one of several factors takes it, so that its program has no step more; else, or where that would
    # part what it shares within itself, by a step
    value, memo = fold(value), {}
    def within(e):  # The steps made anew and the quotient, None where no constant takes the number
        if not isinstance(e, tuple): return 0, fold(('DIVIDE', e, by))
        if id(e) not in memo:
            name, *parts = e
            inner = [*map(within, parts[:1] if name == 'DIVIDE' else parts if name in ('MULTIPLY', 'ADD', 'SUBTRACT',
                'MINIMUM', 'MAXIMUM') else ())]
            if name in ('MULTIPLY', 'DIVIDE'):
                k = min(range(len(inner)), key=lambda k: inner[k][0] if inner[k] else math.inf)
                inner = [part if i == k else (0, parts[i]) for i, part in enumerate([*inner, (0,)][:2])]
            memo[id(e)] = (1 + sum(part[0] for part in inner), (name, *(part[1] for part in inner))) if inner and all(
                inner) else None
        return memo[id(e)]
    inner = within(value)
    return inner[1] if inner and len(walked([inner[1]])) <= len(walked([value])) else ('DIVIDE', value, by)
# Whether what fills a material reads a grid, a product with 0 folded as Blender's
def reads_grid(filled): return any(e[0] == 'GRID' for e in walked([fold(unanimated(e)) for e in (*filled[10:13],
    filled[4], filled[16])]))
# Of a volume object's material what fills it: its Volume output's, the default volume where none is linked
def filler_of(material):
    output = material and material.node_tree.get_output_node('CYCLES')
    return resolve(output.inputs['Volume'] if output and output.inputs['Volume'].is_linked else DEFAULT_VOLUME)
def filler_medium(material, wide):  # As the attributes of a surface it fills, over its object's wide; None of nothing
    # A volume object is the grids its materials read, as Blender's: where they read none, nothing
    filled = filler_of(material)
    if not reads_grid(filled) and not any(reads_grid(filler_of(other)) for other in GRIDS['fillers']
            if other != material): return None
    if wide != 1: filled = [*filled]; filled[11], filled[4] = divided(filled[11], wide), divided(filled[4], wide)
    return filled
def fog_of(ob, matrix, frame, lattices):  # A volume object's medium in its own points
    material, own = ob.material_slots[0].material if ob.material_slots else None, spanned(ob, matrix)
    GRIDS.update(fluid(ob, own, frame, lattices)), SIDE.update(volume=True)
    with ExportScope(resolved=True): fog = filler_medium(material, own[1])
    GRIDS.clear(), SIDE.update(volume=False)
    return fog
def fog_in(fog, host, matrix, dynamic=False):  # A medium of host in points of matrix: p' = host^-1 matrix p, its own info and axes
    ob, own, raw, attrs = host
    dyn = dynamic or animated_id(ob) or ob.type == 'VOLUME' and bool(getattr(ob.data, 'is_sequence', False))
    wrap = (lambda v: ('ANIMATED', v)) if dyn else (lambda v: v)
    point, (low, high) = transform(own.inverted_safe() @ matrix, ('OBJECT',), dyn), extent(numpy.array(ob.bound_box))
    material, info = ob.material_slots[0].material if ob.material_slots else None, numpy.array(raw)
    info = info[:3], info[3:6], info[6], info[7], float(material.pass_index) if material else 0, info[8]
    points = {'OBJECT': point, 'GENERATED': ('DIVIDE', ('SUBTRACT', point, wrap(low)),
        wrap(numpy.where(high > low, high - low, 1)))}
    return mapped(axed(fog, own, {}), lambda e: wrap(info[int(e[1])]) if e[0] == 'OBJECT_INFO' else (attrs[e[1] // 2][3]
        if e[1] % 2 else attrs[e[1] // 2][:3]) if e[0] == 'INSTANCER' else points.get(e[0]), {})
# Six ray visibility bits: camera, shadow, diffuse, glossy, transmission, volume scatter
ray_mask = lambda ob: ob.visible_camera | ob.visible_shadow << 1 | (15 & ~(veil(ob) // 1024)) << 2
def sphered(key, matrix, box):  # A box of an instance's space, its low and high, and a sphere round it in the world
    low, high = box
    return key, matrix, box, matrix @ Vector((low + high) / 2), sum(axis.length * half for axis, half in zip(
        matrix.to_3x3().col, (high - low) / 2))
def nearby(a, b): return (a[3] - b[3]).length <= a[4] + b[4]  # Whether two such spheres meet
def box_in(host, other):  # The box over that of other in the space of host
    return extent(transformed(numpy.stack(numpy.meshgrid(*zip(*other[2])), -1).reshape(-1, 3),
        host[1].inverted_safe() @ other[1]))
def box_holds(host, other):  # Whether the one box holds the other: |p' - middle| <= half
    low, high = host[2]
    return nearby(host, other) and all((abs(p - (low + high) / 2) <= (high - low) * 0.500001).all()
        for p in box_in(host, other))
def overlaps(a, b):  # Whether two boxes meet along each axis of both
    over = lambda low, high, start, end: (low < end).all() and (start < high).all()
    return nearby(a, b) and over(*a[2], *box_in(a, b)) and over(*b[2], *box_in(b, a))
def crosses(a, b):  # Whether two boxes overlap, neither strictly inside the other
    return overlaps(a, b) and box_holds(a, b) == box_holds(b, a)
def overlap_groups(boxes):  # Connected components of boxes that overlap or hold one another
    groups = []
    for box in boxes:
        hit = [g for g in groups if any(overlaps(box, other) or box_holds(box, other) or box_holds(other, box)
            for other in g)]
        groups = [g for g in groups if g not in hit] + [[box, *(other for g in hit for other in g)]]
    return groups
def joined_boxes(boxes):  # Groups of boxes, each with the one over all in its first's space, until none crosses another
    groups = [([box], box) for box in boxes]
    while pair := next(((a, b) for k, b in enumerate(groups) for a in groups[:k] if any(crosses(x, y)
            for x in (*a[0], a[1]) for y in (*b[0], b[1]))), None):
        (a, whole), (b, other) = pair
        groups = [group for group in groups if group[0] is not a and group[0] is not b]
        groups.append((a + b, sphered(whole[0], whole[1], extent(numpy.concatenate([whole[2], box_in(whole, other)])))))
    return groups
def cropped(fog, low, high, dynamic=False):  # A medium of density and glow 0 but where |p - middle| < half
    wrap = (lambda v: ('ANIMATED', v)) if dynamic else (lambda v: v)
    inside = 'LESS_THAN', absolute(('SUBTRACT', ('OBJECT',), wrap((low + high) / 2))), wrap((high - low) / 2)
    return [('MULTIPLY', ('LESS_THAN', 2.5, ('DOT_PRODUCT', inside, 1)), x) if k in (4, 11) else x
        for k, x in enumerate(fog)]
# Media summed, sigma = sum sigma_i, each scattering by its own phase: at a point one i for all, by P_i = m_i / sum m,
# m the mean of sigma_s over the channels => sigma_s' = sigma_s,i / P_i, sigma_t kept: a' = a - s + s'
def scattering(whole, fogs):
    parts = [('MULTIPLY', fog[11], fog[12]) for fog in fogs]
    means = [('DOT_PRODUCT', part, WEIGHTS['VECTOR']) for part in parts]
    total, scatter, asymmetry = functools.reduce(lambda a, b: ('ADD', a, b), means), 0, 0
    # A hash of the point on a grid of 2^18 a side, i the last with u sum m >= sum_(j < i) m_j
    left = 'MULTIPLY', total, ('WHITE_NOISE', ('FLOOR', ('MULTIPLY', ('GENERATED',), 2 ** 18)), vector(3, 0, 0))
    for fog, part, mean in zip(fogs, parts, means):
        past = 'LESS_THAN', left, 0
        scatter, asymmetry = mix(('DIVIDE', part, mean), scatter, past), mix(fog[16], asymmetry, past)
        left = 'SUBTRACT', left, mean
    scatter = 'DIVIDE', ('MULTIPLY', scatter, total), whole[11]
    return [('ADD', ('SUBTRACT', whole[10], whole[12]), scatter), whole[11], scatter], asymmetry
def order_factors(e):  # Order volume density MULTIPLY factors cheap -> GRID -> NOISE/VORONOI for native zero-guards
    if not isinstance(e, tuple) or e[0] != 'MULTIPLY': return e
    flat = lambda x: flat(x[1]) + flat(x[2]) if isinstance(x, tuple) and x[0] == 'MULTIPLY' else [x]
    factors = flat(e)
    def rank(f):
        ops = {n[0] for n in walked([f])} if isinstance(f, tuple) else set()
        if ops & {'SHIFT', 'SHIFTED', 'LOOP', 'CARRIED', 'BUMP', 'OCCLUSION'}: return None
        return 2 if ops & {'NOISE', 'VORONOI', 'NOISE_EXTRA'} else 1 if 'GRID' in ops else 0
    ranks = [rank(f) for f in factors]
    if None in ranks or max(ranks) == 0: return e
    groups = [[f for f, r in zip(factors, ranks) if r == k] for k in (0, 1, 2)]
    parts = [functools.reduce(lambda a, b: ('MULTIPLY', a, b), g) for g in groups if g]
    return functools.reduce(lambda a, b: ('MULTIPLY', a, b), parts)
# filler: a volume object's, spanned()'s: no surface, and the default volume where no Volume output is linked
def shade(material, program, filler=False):
    with ExportScope(resolved=True): return _shade(material, program, filler)
def _shade(material, program, filler=False):
    SIDE['reads'] = carrying(material)[0]
    output = material and material.node_tree.get_output_node('CYCLES')
    if not output and not filler: return program(BLACK)
    filling = output.inputs['Volume'] if output and output.inputs['Volume'].is_linked else filler and DEFAULT_VOLUME
    surface = resolve(output.inputs['Surface']) if output and not filler else BLACK
    # Its volume, or the medium its subsurface scattering fills
    SIDE['volume'] = True
    filled = filling and (filler_medium(material, filler) if filler else resolve(filling))
    fogs = GRIDS.get('fogs', ())
    if fogs: filled = functools.reduce(added, fogs)
    SIDE['volume'] = False
    volume, glow = (filled[10:13], filled[4]) if filled else (surface[10:13], 0)
    MEDIA[media_key(material)] = *volume, glow
    if len(fogs) > 1: volume, filled[16] = scattering(filled, fogs)
    if filled: volume = volume[0], order_factors(volume[1]), volume[2]
    MEDIA_PHASE[media_key(material)] = filled[16] if filled else None
    # Its phase's asymmetry, marked, or FlexKernels' PHASE_SUBSURFACE of a subsurface's medium, marked too, else none
    phase = nonzero(filled[16]) and ('PHASE', filled[16]) if filled else nonzero(fold(surface[11])) and ('SUBSURFACE',
        ('PHASE', 2 ** -11))
    # Displacement as a Bump of its height along the normal, as Flex moves no geometry
    displaced = lambda surface: surface
    if output and output.inputs['Displacement'].is_linked:
        height = 'DOT_PRODUCT', resolve(output.inputs['Displacement']), ('NORMAL',)
        if getattr(material, 'displacement_method', 'BUMP') != 'BUMP':
            SKIPPED[f"the displacement of '{material.name}' (drawn as a bump)"] = True
        displaced = lambda surface: moved_to(surface, ('BUMP', ('NORMAL',), height, *(('SHIFTED', ('SHIFT', k),
            height) for k in (1, 2)), vector(1, 1, 0)), {}, 'NORMAL')
    surface = displaced(surface)
    if filling and (filler or not output.inputs['Surface'].is_linked): surface = [*BLACK[:9], 0, *BLACK[10:]]
    def composed(surface, own=False):  # Its base and the attributes its program leaves
        # A coat over it drawn by FlexKernels' coat lobe: its weight, roughness and IOR marked, then its tint and
        # normal; two coats mixed, one lobe of their values mixed
        coat = surface[19] if len(surface) > 19 and surface[19] else None
        # FlexLight's BSDF transmits apart from metallic reflection: its transmission is the share transmitted of the
        # share not metallic, its ior that of the share not metallic
        base = surface[:10]
        metallic, share = base[2], base[5]
        base[5] = 'DIVIDE', share, ('SUBTRACT', 1, metallic)
        base[6] = 'ADD', 1, ('DIVIDE', ('SUBTRACT', base[6], 1), ('SUBTRACT', 1, metallic))
        # Its diffuse's roughness marked beside its roughness, where it has any
        if len(surface) > 24 and nonzero(fold(surface[24])): base[3] = 'ROUGH_DIFFUSE', vector(base[3], surface[24], 0)
        # It transmits the surface's translucent color diffusely and carries its sheen, anisotropy, hair and coat;
        # filled by its volume's emission, its phase's asymmetry and its sheen's velvet mark. Its hair, phase, velvet,
        # toon, dispersion and coat after the glow, as far as the last there
        vol = surface[10:13] if own else volume
        ph = (nonzero(fold(surface[11])) and ('SUBSURFACE', ('PHASE', 2 ** -11))) if own else phase
        marked = [surface[20] if len(surface) > 20 else 0, ph or 0, *(surface[k] if len(surface) > k else 0
            for k in (21, 22, 23)), *((('COAT', vector(coat[9], coat[3], coat[6])), coat[1], coat[0]) if coat else ())]
        while marked and not marked[-1]: marked.pop()
        return base, [*base, *vol, *surface[13:19], glow, *marked]
    base, attribute = composed(surface)
    # Its closures, where its Mix and Add Shaders keep more than one of weight not 0: each one's surface and weight
    # programs first, which the CLOSURES steps starting its own program name, with their count
    SIDE['cleared'] = set()
    mixed = weighed(closures(output.inputs['Surface']) if output and not filler else ())
    # Where shadow rays meet one closure alone, whole, and all others one, as by Is Shadow Ray, the row blended by those
    # weights is each one's for its rays: no mix, its normal the others', so that glass so mixed can cast caustics
    lone = lambda shadow: sorted(-1 if isinstance(weight, tuple) else float(triple(weight)[0]) for weight in (met(
        weight, shadow) for weight, *_ in mixed)) == [*[0] * (len(mixed) - 1), 1]
    depth_clear = len(mixed) == 1 and id(mixed[0][1]) in SIDE['cleared']
    if len(mixed) > 1 and not any(len(part) > 20 and part[20] for _, part, _ in mixed) and lone(0) and lone(1):
        depth_clear = any(id(part) in SIDE['cleared'] and (isinstance(w := met(weight, 0), tuple) or numpy.any(w))
            for weight, part, _ in mixed)
        mixed, attribute[0] = (), met(attribute[0], 0)
    prefix, shut = [], True  # Shut: every closure opaque, a shadow ray then passing none of the mix
    # Under coats of a mean weight of 0.1 FlexKernels weighs a mix's metal as it does alone, by the facet drawn
    summed = lambda values: functools.reduce(lambda a, b: ('ADD', a, b), values, 0)
    coats = fold(('SUBTRACT', summed(('MULTIPLY', weight, part[19][9] if len(part) > 19 and part[19] else 0)
        for weight, part, _ in mixed), ('MULTIPLY', 0.1, summed(weight for weight, *_ in mixed))))
    viewed = isinstance(coats, tuple) or not numpy.all(coats >= 0)
    for weight, part, alpha in mixed if len(mixed) > 1 else ():
        parts = composed(displaced(part), own=not filled)[1]
        # Its normal not shaded: its slot keeps its material and weight, the walk bends it by the row's. Its other
        # reads of a key its normal reads stay at level 0, as when they loaded the normal's
        memo, seen = {}, {}
        normal = {expression_key(e, memo) for e in walked(parts[:1]) if e[0] in READS}
        if normal:
            parts[1:] = [mapped(part, lambda e: mark_unfiltered(e, seen) if e[0] in READS and expression_key(
                e, memo) in normal else None, {}) for part in parts[1:]]
        parts[0] = ('NORMAL',)
        reads = [*parts, alpha]
        closure = program(program(parts, reads, emitted=False), reads, cut=False, mixed=viewed)
        shut = shut and bool(closure[2] & 1)
        prefix.append((CODES['CLOSURES'] | (CLEAR_CLOSURE if id(part) in SIDE['cleared'] else 0), closure[1],
            program([*BLACK[:4], weight, *BLACK[5:]])[1], len(mixed)))
    whole = attribute[:]  # Covering whole, its closures' Alphas in their weights
    if prefix and any(nonzero(fold(('SUBTRACT', 1, alpha))) for *_, alpha in mixed): whole[9] = 1
    # Cut first, so the bakes the cut makes come before the row
    row = program(program(whole, attribute, emitted=False), attribute, cut=False, prefix=prefix, shut=shut,
        depth_clear=depth_clear)
    # Light sampling reads the emission alone, its colors associated as in the row's program
    return *row, program([*BLACK[:4], base[4], *BLACK[5:]], [*base, *volume])[1]

class Boxed:  # The world as its box's material: its volume, behind faces passing rays straight
    def __init__(self, world):
        bare = types.SimpleNamespace(links=(), type='SHADER', is_output=False, is_linked=False)
        inputs = {'Surface': bare, 'Volume': world.node_tree.get_output_node('CYCLES').inputs['Volume'],
            'Displacement': bare}
        self.name, self.pass_index = world.name, 0
        self.node_tree = types.SimpleNamespace(get_output_node=lambda target: types.SimpleNamespace(inputs=inputs))

BACKENDS = (('OPTIX', ''), ('VULKAN', '-vulkan'))  # The renderer of each, by the suffix of its binary
runnable = ()  # The backends whose renderer starts on this machine, which register finds
refusals = {}  # Of the others, why, in the words their renderer ended with
def refusal(backend): return f'Flex: {dict(OPTIX="OptiX", VULKAN="Vulkan")[backend]} is chosen in the add-on\'s ' \
    f'preferences, but no graphics card here starts it: {refusals[backend]}'
dlss = 2  # Its DLSS, which register finds: 0 runs, 1 built with it but this machine lacks it, 2 built without
def noises():  # The directory the blue-noise tensors are stored in, the add-on's user data
    try: return bpy.utils.extension_path_user(__package__, create=True)
    except ValueError: return bpy.utils.user_resource('DATAFILES', path='flex', create=True)
def device():  # The backend picked, which its render says where it doesn't run; until one is, the default or what runs
    preferences = bpy.context.preferences.addons[__package__].preferences
    return preferences.device if preferences.is_property_set('device') or preferences.device in runnable \
        or not runnable else runnable[0]

# Whether the point lies in the closed mesh of the BVH: a ray up from it crosses it an odd number of times, stepping a
# float's precision past each crossing
def holding(tree, i, centers):  # Whether the mesh holds the box center of another, smaller volume
    return any(j != i and size < centers[i][2] and inside(tree, center) for j, (center, _, size, _) in centers.items())
def parent_of(i, centers, volumes, lone):  # The innermost larger volume of its kind holding its box's center, or None
    return min((j for j, (_, _, size, mask) in centers.items() if size > centers[i][2] and (j in lone) == (i in lone)
        and centers[i][3] and (centers[i][3] & mask) == centers[i][3] and inside(volumes[j][0], centers[i][0])),
        key=lambda j: centers[j][2], default=None)
def standing(lone, centers, volumes):  # Volumes still alone (not holding another) and each volume's enclosing parent
    lone = {i for i in lone if centers[i][1] or not holding(volumes[i][0], i, centers)}
    return lone, {i: p for i in centers if (p := parent_of(i, centers, volumes, lone)) is not None}
def shelled(tree, triangles, slots):  # Of each triangle, whether most of 32 of its slot's, evenly spaced, are enclosed
    # (a slot covering both shells takes its majority's side)
    inner = numpy.zeros(len(triangles), bool)
    for slot in numpy.unique(slots):
        faces = numpy.flatnonzero(slots == slot)
        inner[faces] = enclosed(tree, triangles[faces[numpy.linspace(0, len(faces) - 1, min(32, len(faces))).astype(
            int)]]).mean() > 0.5
    return inner
def enclosed(tree, triangles):  # Of each triangle, whether past it along its normal every axis meets the mesh again
    a, b, c = triangles[:, 0], triangles[:, 1], triangles[:, 2]
    normal = numpy.cross(b - a, c - a)
    normal /= numpy.maximum(numpy.linalg.norm(normal, axis=1, keepdims=True), 1e-30)
    axes = [Vector(v) for v in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]
    return numpy.array([all(tree.ray_cast(Vector(p), d)[0] is not None for d in axes)
        for p in ((a + b + c) / 3 + 1e-4 * normal).tolist()], bool)
def inside(tree, point):
    crossings = 0
    while (hit := tree.ray_cast(point, (0, 0, 1)))[0] is not None:
        crossings, point = crossings + 1, hit[0] + Vector((0, 0, 1e-5 + 1e-6 * abs(hit[0].z)))
    return crossings % 2 == 1

# A scene's quality settings of the viewport or of renders, by their names after flex_
def quality(scene, viewport): return types.SimpleNamespace(**{name[5:]: getattr(scene, PREFIXES[viewport] + name[5:])
    for name in QUALITY})

# The scene's Cycles light paths, which the viewport and renders share, as Blender holds them: the bounces of a path,
# at most MAX_BOUNCES where ReSTIR resamples it, then of its diffuse, glossy, transmission, volume and transparent ones,
# each at most KIND_BOUNCES
def light_paths(scene, restir=False):
    c = scene.cycles
    return min(c.max_bounces, MAX_BOUNCES if restir else c.max_bounces), *(min(getattr(c, name), KIND_BOUNCES) for name
        in ('diffuse_bounces', 'glossy_bounces', 'transmission_bounces', 'volume_bounces', 'transparent_max_bounces'))

# The light rays per sample the renderer traces of those asked: rounded down to whole bundles of 64, at least one
def light_rays(count): return max(64, min(count, 1 << 29) // 64 * 64)

# The scene's settings of the renderer, in its order, for an output of width x height, which denoises on OptiX alone;
# the viewport denoises every result, with DLSS at its Upscale Mode where it runs, else not at all, as Cycles, which
# DLSS does from 32 x 32; then whether it traces bidirectionally, as asked (ask() decides against the scene,
# unidirectional()), whether the film is transparent, giving the passes of a render's view layer 1 and the bits of
# the alpha from which on they tell a surface, the bounces of its light rays, at most the scene's Total bounces
def settings(scene, viewport, device, width, height, layer=None):
    q = quality(scene, viewport)
    chosen = viewport and scene.flex_preview_denoiser == 'DLSS'
    upscaled = chosen and device == 'OPTIX' and q.denoise and not dlss and min(width, height) >= 32
    bounces, *limits = light_paths(scene, q.restir)
    return q.restir, q.decorrelation, q.neighbors, bounces, q.paths, (device == 'OPTIX') * q.denoise * (
        0 if chosen and not upscaled else 1 + viewport + upscaled), 1 << q.noise_size.bit_length() - 1, *limits, \
        q.manifold * q.manifold_guesses, q.light_paths and 1 | light_rays(q.light_path_count) << 2, \
        scene.render.film_transparent, 1 + struct.unpack('I', struct.pack('f', layer.pass_alpha_threshold))[0] if any(
        getattr(layer, name, False) for name in PASSES) else 0, min(q.light_bounces, bounces), [*UPSCALES].index(
        scene.flex_preview_denoising_upscale_quality) if upscaled else 0, width, height

# What bidirectional tracing cannot trace as path tracing does, where a scene has it, path tracing then traced in its
# place: strands, subsurface scattering, a program reading the Light Path node (Light Falloff's too, by the ray's
# length) but for its Is Shadow Ray, an object hidden from any kind of ray (but a lamp, which camera rays may see or not
# in both) or a lamp casting none, an orthographic, panoramic or custom camera, and DLSS's frames, whose samples all sit
# at one offset
SHADOW_RAY, LIMITED = (int(numpy.float32(k).view('I')) for k in (1, 10))  # Its output's number, and LIGHT_DEPTH's, as
# pushed before Light Path's step
FALLBACKS = ('hair, subsurface scattering, Light Path nodes but for Is', 'Shadow Ray, Light Falloff nodes, objects '
    'hidden from kinds', 'of rays, lamps without shadows, orthographic, panoramic', 'and custom cameras, and DLSS')

# The scene's samples of a view and of one reusing the last one's reservoirs, then the distance and the cosine of the
# angle its camera moves and turns at most from the last one's to reuse them and continue its denoised sequence; a view
# following none jumps, and whether the view is a frame of an animation reusing samples, whose reservoirs persist, or 3
# of a still, which no view follows
def sampling(scene, viewport, follows, animating=False):  # A frame's later moments end it with 2 in place of that
    q = quality(scene, viewport)
    return q.samples, q.reuse_samples if q.restir and q.reuse else q.samples, q.jump_distance if follows else -1, \
        math.cos(q.jump_angle), animating and q.reuse if viewport or animating else 3

# The moments a frame's motion blur samples its shutter at, in a shuffled order: per moment the samples of the frame
# done once it ends, its frame and subframe. Each is drawn at random within the share of the shutter's light its samples
# are of all, by the shutter's curve, so the mean over them is that over the shutter, however few they are. A single
# picture shows what moves as so many copies, which more samples past MOMENTS * MOMENT_SAMPLES bring closer together. A
# shutter reaching over a marker that switches the camera is open on the frame's side of it alone
def moments(scene):
    render, samples = scene.render, scene.flex_samples
    if not render.use_motion_blur or not render.motion_blur_shutter: return []  # A shutter of 0 is the frame's instant
    many = min(samples, max(MOMENTS, samples // MOMENT_SAMPLES))
    ends, random = numpy.arange(many + 1) * samples // many, numpy.random.default_rng(scene.frame_current % 2 ** 32)
    # Alike every time the frame is rendered
    counts = numpy.diff(ends)
    curve, x = render.motion_blur_shutter_curve, numpy.linspace(0, 1, 257)
    curve.initialize()
    open = numpy.maximum([curve.evaluate(curve.curves[0], at) for at in x], 0)
    light = numpy.append(0, numpy.cumsum(open[1:] + open[:-1]))
    now, shutter = scene.frame_current + scene.frame_subframe, render.motion_blur_shutter
    start = now - shutter * {'START': 0, 'CENTER': 0.5, 'END': 1}[render.motion_blur_position]
    cuts = [marker.frame for marker in scene.timeline_markers if marker.camera]
    low, high = numpy.interp([(max((cut for cut in cuts if cut <= now), default=start) - start) / shutter,
        (min((cut for cut in cuts if cut > now), default=start + shutter) - start) / shutter], x, light)
    frames = start + shutter * numpy.interp(low + (high - low) * (ends[:-1] + random.random(len(counts)) * counts)
        / samples, light, x)
    order = random.permutation(len(counts))
    return [(int(end), int(frame // 1), float(frame % 1)) for end, frame in zip(counts[order].cumsum(), frames[order])]

PANORAMAS = ('EQUIRECTANGULAR', 'EQUIANGULAR_CUBEMAP_FACE', 'MIRRORBALL', 'FISHEYE_EQUIDISTANT', 'FISHEYE_EQUISOLID',
    'FISHEYE_LENS_POLYNOMIAL', 'CENTRAL_CYLINDRICAL')  # Blender's panoramas, numbered from 1 in the renderer

# A camera's panorama on a width x height image: its number, 0 for none, its eight parameters (a range of directions
# over u and v, or a fisheye's field of view, focal length or polynomial and frame, zeros past them) and shift; a
# custom camera's the number after them, its program's first step (lensing) and no shift
CUSTOM = len(PANORAMAS) + 1
# The camera data of an object looked through, which may be any: Blender hands out the matrices of one that is no camera
# (a lamp's lens as wide as its spot, another's 35 mm, without a shift) and clips a render of it as here, but a viewport
# by its own clips; its data are no camera's
def optics(ob): return ob.data if ob.type == 'CAMERA' else types.SimpleNamespace(type='PERSP', clip_start=0.1,
    clip_end=100, dof=types.SimpleNamespace(use_dof=False))

def framed(data, width, height):
    across = data.sensor_fit == 'HORIZONTAL' or data.sensor_fit == 'AUTO' and width >= height
    fit = data.sensor_height if data.sensor_fit == 'VERTICAL' else data.sensor_width
    return (fit, fit * height / width) if across else (fit * width / height, fit)

def panorama(camera, width, height, lensing=0, mirrored=False):  # Of a mirrored one upside down, as ask() has it
    data = camera and optics(camera)
    if data and data.type == 'CUSTOM': return CUSTOM, lensing, *[0.0] * 9
    if not data or data.type != 'PANO': return 0, *[0.0] * 10
    radius = data.central_cylindrical_radius
    # A fisheye's frame in millimetres: the sensor's width or height along the side its fit names, the larger by
    # default, the other side by the image's aspect
    frame = framed(data, width, height)
    low, high, bottom, top = (data.latitude_min, data.latitude_max, data.central_cylindrical_range_v_min,
        data.central_cylindrical_range_v_max)
    if mirrored: low, high, bottom, top = -high, -low, -top, -bottom
    ranges = {'EQUIRECTANGULAR': (data.longitude_min - data.longitude_max, -data.longitude_min,
        low - high, math.pi / 2 - low), 'CENTRAL_CYLINDRICAL': (
        -data.central_cylindrical_range_u_min, -data.central_cylindrical_range_u_max,
        bottom / radius, top / radius),
        # Equidistant: its field of view across its circle stretched over the whole frame, two radii each way (an
        # ellipse on a non-square image)
        'FISHEYE_EQUIDISTANT': (data.fisheye_fov, 0, 2, 2),
        'EQUIANGULAR_CUBEMAP_FACE': (),  # The forward face, a right angle each way, no setting of its own
        'MIRRORBALL': (0, 0, 2, 2),  # Mirror ball: its disc stretched over the whole frame too
        'FISHEYE_EQUISOLID': (data.fisheye_fov, data.fisheye_lens, *frame),  # Its field of view and focal length
        # Lens polynomial: its coefficients k0 to k4, the angle off forward at a radius in millimetres their
        # polynomial's negative (Blender's defaults upright), the frame, and its field of view, past whose half it sees
        # nothing
        'FISHEYE_LENS_POLYNOMIAL': (*(getattr(data, f'fisheye_polynomial_k{i}') for i in range(5)), *frame,
            data.fisheye_fov)}
    if data.panorama_type not in ranges:
        raise ValueError(f"Flex: the {data.bl_rna.properties['panorama_type'].enum_items[data.panorama_type].name} "
            'panorama is not supported')
    parameters = ranges[data.panorama_type]
    return PANORAMAS.index(data.panorama_type) + 1, *parameters, *[0.0] * (8 - len(parameters)), data.shift_x, \
        -data.shift_y if mirrored else data.shift_y

def lens(camera):  # Its thin lens: radius in scene units, focus depth, blades, rotation and anamorphic ratio; an
    # orthographic one's radius 1 / (2 f-stop), its rays of one scene unit to one at every depth as of a focal length 1;
    # none of a custom one, whose script has it (lensed())
    if camera is None or optics(camera).type == 'CUSTOM' or not optics(camera).dof.use_dof:
        return 0, 0, 0, 0, 1
    dof = camera.data.dof
    distance = dof.focus_distance
    target = dof.focus_object
    if target:
        matrix = target.matrix_world
        bone = target.pose and target.pose.bones.get(dof.focus_subtarget)
        if bone: matrix = matrix @ bone.matrix
        distance = abs((camera.matrix_world.normalized().inverted() @ matrix).translation.z)
    return (1 if camera.data.type == 'ORTHO' else camera.data.lens * 1e-3) / (2 * max(dof.aperture_fstop, 1e-5)), \
        max(distance, 1e-5), \
        dof.aperture_blades if dof.aperture_blades >= 3 else 0, dof.aperture_rotation, dof.aperture_ratio

# Of a custom camera on a width x height image, its script's outputs as a program's surface: the rays' direction in
# the normal's place, their origin in the albedo's and throughput in the emission's, all in the camera's space (x
# right, y up, z forward), of the raster point (P) in [0, 1]^2 and three uniforms (N) its sample draws; its cam:
# attributes the camera's: the frame in millimetres as a fisheye's, focus and aperture as an orthographic one's lens,
# without depth of field focused at the least, 1e-5, and a point on the aperture of N's first two, as the renderer's
# aperture() has it: at radius sqrt(N.x) and angle 2 pi N.y, or of its blades
def script(data):  # What a custom camera runs: its bytecode, else its text or file
    return data.custom_bytecode_hash or data.custom_shader and data.custom_shader.as_string(), data.custom_filepath

thin = lambda camera: types.SimpleNamespace(type='CAMERA', data=types.SimpleNamespace(type='ORTHO',  # A custom
    dof=camera.data.dof), matrix_world=camera.matrix_world)  # camera's as a thin lens, its radius of no focal length
def lensed(camera, width, height, aspect=(1, 1)):
    data = camera.data
    frame = framed(data, width * aspect[0], height * aspect[1])
    radius, focus, blades, rotation, ratio = lens(thin(camera))
    sample = ('INCOMING',)
    r, turn, y = ('POWER', ('DOT_PRODUCT', sample, numpy.eye(3)[0]), 0.5), ('DOT_PRODUCT', sample, numpy.eye(3)[1]), 0
    if blades:  # A blade's triangle, turned to its place
        sector, half = ('MULTIPLY', turn, blades), math.pi / blades
        turn = 'DIVIDE', ('ADD', ('FLOOR', sector), rotation / (2 * half)), blades
        y = 'MULTIPLY', r, ('MULTIPLY', ('SUBTRACT', ('MULTIPLY', ('SUBTRACT', sector, ('FLOOR', sector)), 2), 1),
            math.sin(half))
        r = 'MULTIPLY', r, math.cos(half)
    c, s = ((name, ('MULTIPLY', turn, 2 * math.pi)) for name in ('COSINE', 'SINE'))
    attributes = {'cam:sensor_size': numpy.array((*frame, 0.0)), 'cam:image_resolution': numpy.array((width, height,
        0.0)), 'cam:focal_distance': max(focus, 1e-5), 'cam:aperture_size': radius, 'cam:aperture_aspect_ratio': ratio,
        'cam:aperture_position': ('MULTIPLY', vector(('SUBTRACT', ('MULTIPLY', r, c), ('MULTIPLY', y, s)), ('ADD', (
        'MULTIPLY', r, s), ('MULTIPLY', y, c)), 0), numpy.array((radius / ratio, radius, 0)))}
    values = dict(data.cycles_custom)
    inputs = [types.SimpleNamespace(identifier=name, enabled=True, type='STRING' if isinstance(value, str) else 'INT'
        if isinstance(value, int) else 'FLOAT', default_value=value) for name, value in values.items()]
    stand = types.SimpleNamespace(name=f'camera {data.name}', bytecode=data.custom_bytecode if data.custom_mode ==
        'INTERNAL' else '', mode=data.custom_mode, filepath=data.custom_filepath, script=data.custom_shader,
        id_data=data, inputs=inputs, as_pointer=lambda: hash(script(data)))
    outputs = translated(stand, [numpy.array(v, 'd') if isinstance(v, tuple) or hasattr(v, '__len__') and not
        isinstance(v, str) else v for v in values.values()], ({'P': upright(('POSITION',), 1), 'N': sample},
        attributes))
    surface = list(BLACK)
    surface[0], surface[1] = upright(outputs['direction']), upright(outputs['position'])
    surface[4] = outputs['throughput']
    return surface

OUT_OF_MEMORY = 2, -2, 7807  # CUDA's, Vulkan's and OptiX's error where a device's memory is full
LAUNCH_FAILED = 719, -4  # CUDA's and Vulkan's of a launch: for want of memory where its stacks take more than is free
STACKS = 8192  # MiB, theirs where the renderer doesn't tell them
HUNG = 7050, 'VULKAN'  # The Vulkan renderer's of a launch the driver ended, as the card didn't answer any more
# What an engine's render raises, as of a scene the export refuses, is its report's too, without which Blender would save a
# blank picture or, into OpenEXR, crash; and a viewport's export, which tells it over the view if its renderer is gone
class Reported:
    def __init__(self, engine): self.engine = engine
    def __enter__(self): pass
    def __exit__(self, kind, error, trace):
        if isinstance(error, BrokenPipeError): self.engine.stopped(b'')  # Its renderer gone while written to
        elif error:
            self.engine.lacking = 0  # Its next render starts a renderer, as this one may await the rest of a scene
            text = f'{error}' if f'{error}'.startswith('Flex') else f'Flex: {error!r}'
            self.engine.report({'ERROR'}, text)
            if self.engine in viewports: self.engine.update_stats('', text)  # Over it, whose last picture is gone

# A render that lacks memory beside rendered viewports ends their renderers and starts anew; until its job is done they
# show their last picture, then start again
viewports, yielding = weakref.WeakSet(), weakref.WeakSet()  # The viewports' engines, and those of them that yielded
takers = []  # The input and process of each renderer of the render they yielded to
undenoised = set()  # The scenes of the running job whose denoiser lacked memory: its frames to come go without it, too
renderers = []  # Every renderer that may still run: its engine, weakly, and its process

# Cosine of the tight world-space cone about -z enclosing a spot light under non-uniform scale, reflection and shear,
# with an outward float32 margin covering axis/dot quantization (including near 0) and strictly below 1 for nonzero cones
def spot_cone(matrix, spot_size):
    cols = numpy.array(matrix.to_3x3(), 'f8').T
    cz_len = float(numpy.linalg.norm(cols[2]))
    if not cz_len: return -1.0
    z = cols[2] / cz_len
    h = spot_size / 2
    c, s = math.cos(h), math.sin(h)
    a = cols[:2] @ z
    p = cols[:2] - numpy.outer(a, z)
    g00, g01, g11 = float(p[0] @ p[0]), float(p[0] @ p[1]), float(p[1] @ p[1])
    span = math.hypot(g00 - g11, 2 * g01)
    sigma_max = math.sqrt(max(0.5 * (g00 + g11 + span), 0.0))
    along_min = cz_len * c - s * math.hypot(float(a[0]), float(a[1]))
    if along_min > 0: bound = min(1.0, along_min / math.hypot(along_min, s * sigma_max))
    elif along_min < 0:
        sigma_min = math.sqrt(max(0.5 * (g00 + g11 - span), 0.0))
        bound = max(-1.0, along_min / math.hypot(along_min, s * sigma_min))
    else: bound = 0.0 if s * sigma_max > 0 else -1.0
    if s * sigma_max > 0 and not (a[0] == 0 and a[1] == 0 and g01 == 0 and g00 == g11 == cz_len * cz_len):
        bound = max(-1.0, bound - 1e-5)
    packed = numpy.float32(bound)
    if float(packed) > bound: packed = numpy.nextafter(packed, numpy.float32(-1.0))
    if s * sigma_max > 0: packed = min(packed, numpy.nextafter(numpy.float32(1.0), numpy.float32(0.0)))
    return float(packed)

class Flex(bpy.types.RenderEngine):
    bl_idname = 'FLEX'
    bl_label = 'Flex'
    bl_use_shading_nodes_custom = False  # The Shader Editor offers Blender's shading nodes, which the engine resolves

    def update_script_node(self, node):  # A Script node's bytecode, compiled anew, an internal one's kept as Cycles
        # keeps it, and its sockets: its parameters' and outputs' of the types Cycles gives them, set to their defaults
        if node.mode == 'INTERNAL' and not (node.script and node.script.as_string().strip()): return  # As Cycles, none
        node.bytecode = ''
        text = oso(node)
        if node.mode == 'INTERNAL': node.bytecode, node.bytecode_hash = text, hashlib.md5(text.encode()).hexdigest()
        symbols = program(text)[0]
        for sockets, kind in ((node.inputs, 'param'), (node.outputs, 'oparam')):
            wanted = {name: (SOCKETS[type], v) for name, (k, type, v) in symbols.items() if k == kind
                and type in SOCKETS}
            for socket in [s for s in sockets if s.identifier not in wanted or wanted[s.identifier][0] != s.bl_idname]:
                sockets.remove(socket)
            for name, (idname, v) in wanted.items():
                if name in sockets: continue
                socket = sockets.new(idname, name, identifier=name)
                if v and kind == 'param': socket.default_value = (*v, 1) if idname == 'NodeSocketColor' else v \
                    if idname in ('NodeSocketVector', 'NodeSocketString') else int(v[0]) if idname == 'NodeSocketInt' \
                    else v[0]

    def update_custom_camera(self, cam):  # A custom camera's bytecode, compiled anew, an internal one's kept as
        # Blender's own engine keeps it, and its parameters as it makes them: each new one at its default, the rest kept
        if cam.custom_mode == 'INTERNAL' and not (cam.custom_shader and cam.custom_shader.as_string().strip()): return
        cam.custom_bytecode = ''
        text = oso(types.SimpleNamespace(bytecode='', mode=cam.custom_mode, filepath=cam.custom_filepath, id_data=cam,
            script=cam.custom_shader, name=f'camera {cam.name}'))
        if cam.custom_mode == 'INTERNAL': cam.custom_bytecode, cam.custom_bytecode_hash = text, \
            hashlib.md5(text.encode()).hexdigest()
        wanted = {name: (type, v) for name, (k, type, v) in program(text)[0].items() if k == 'param'
            and type in SOCKETS and type != 'closure color'}
        for name in [name for name in cam.cycles_custom.keys() if name not in wanted]: del cam.cycles_custom[name]
        kind = lambda x: x.__class__ if isinstance(x, (str, int, float)) else len(x)  # One of another made anew
        for name, (type, v) in wanted.items():
            value = v if type == 'string' else int(v[0]) if type == 'int' else v[0] if type == 'float' else v
            if name not in cam.cycles_custom or kind(cam.cycles_custom[name]) != kind(value):
                cam.cycles_custom[name] = value

    def __init__(self, source):  # Blender calls it twice: with the engine it made, then with this instance itself
        super().__init__(source)
        if source is self: return
        self.visible = None  # Names of the instances the renderer was last started on, none before
        self.tints = {}  # Of each object the renderer was last started on, its color and pass index
        self.skipped = set()  # Of SKIPPED, those reported
        self.fallen = []  # Why the last view was path traced where bidirectional tracing was asked, as reported
        self.slots = {}  # First triangle, triangle count and key of each instance exported, by its index
        self.varying = set()  # Of those, the ones whose volume varies: their bounds, made where they are, made anew
        self.nests = {}  # Of each volume object, the names of those whose media its rows hold too
        self.limits = {}  # Of each volume, what its bound hangs on and that as piped, which a value may move
        self.texspaces = {}  # Of each volume, its texture space center and half-extents as last piped
        self.alone = set()  # Of those, the volumes alone, which the camera's second slot may start in
        self.parents = {}  # Of each volume, the innermost larger one of its kind holding it
        self.stood = set(), {}  # Raw volumes alone by material and each volume's box center, size and mask
        self.volumes = {}  # Of each instance exported filling a volume, by its index: its triangles' BVH in the world and
        # its first triangle of a material filling it
        self.box = 2 ** 32 - 1  # The instance of the world's box, none without a world volume
        self.held = None  # Of the world's box: what it holds but the camera, and its extent
        self.mirrored = False  # Whether the view last asked for is, by its camera's negative scale
        self.upended = False  # Whether the scene last piped was exported for such a view
        self.facing = None  # Whether a viewport's view is one, none of a render, whose scene's camera tells
        self.panoramic = False  # Whether the scene's camera is panoramic, which a step tells the renderer
        self.denoising = 0  # Its views' denoising (settings), whose guides steps tell the renderer to compile in
        self.manifold = 0  # Its views' starting guesses of caustics' specular manifold sampling, 0 where off
        self.custom, self.lensing = False, 0  # Of its custom camera: what its program holds; the program's first step
        self.shape = None  # Of the scene last piped: its steps' codes, rows' programs, opacity and emission, textures
        self.meshed = False, 0, False, False, {}, {}  # What its meshes held: a volume of no surface, strands, any
        # volume, fog a sky's light samples reach whatever covers it, its volumes and the sheets that may cover them
        self.kept = {}  # Of the scene last piped, the rows a later export may take again, by their keys
        self.cuts, self.placed, self.piped = {}, [], 0  # Of the scene last piped: what each row was cut over, each
        # unit's place (first texel of tiles, key, texture, program's hint and steps, value, its tables' values), as
        # updates of values have changed them since; texels piped before bakes
        self.texture = None  # The viewport's view as last traced
        self.memory = (0, 0)  # Renderer allocations: used and peak in MiB
        self.regenerated = 0  # The view's samples the renderer ran in regenerating launches, as last answered
        self.waved = 0  # Of the view's samples, those it ran in waves, as last answered
        self.temporals = 0  # Of the view's samples, those that reused reservoirs, as last answered
        self.wave_modules = 0  # The wave modules the renderer began since it started, as last answered
        self.following = None  # The frame after the last one rendered, which reuses its reservoirs in an animation
        self.shared = open(os.memfd_create('flex'), 'rb', 0)  # In memory file the renderer leaves its sums in
        self.mapped = None  # Its map as last read, kept while the sums' size holds: a new one faults its pages in anew
        # No renderer before restart(), as Blender makes engines to ask them the passes alone (update_render_passes)
        self.process = self.lacking = None

    # The engine keeps the renderer's pipes, taken off the Popen, kept for whether it still runs: once the engine drops
    # them, the renderer reads the end of its input and exits.
    def spawn(self):
        if (pending := getattr(self, 'pending', None)) and isinstance(pending[0], threading.Thread): pending[0].join()
        self.pending = None
        if (requests := getattr(self, 'requests', None)) and hasattr(requests, 'closed') and not requests.closed:
            with contextlib.suppress(OSError, ValueError): requests.close()
        self.device = device()  # That of the renderer, which the preference may change since
        self.pace = 0  # Seconds a sample of the viewport's last redraw, none before
        self.count = 0  # Samples traced in the current view by this renderer
        self.lacking = None  # Once it stopped, the MiB of GPU memory the viewport's next one awaits, 0 for none
        self.ending = ''  # The scene of a render whose last sample is asked, its denoiser following, the others in
        end = time.monotonic() + 10  # Those of engines Blender freed end first, as at a render of another scene before:
        while any(not engine() and process.poll() is None for engine, process in renderers) and time.monotonic() < end:
            time.sleep(0.01)  # their memory is the card's again only then
        # Through a shell, which ends as a renderer that stopped does where the system can't start it
        process = subprocess.Popen(('sh', '-c', 'exec "$0" "$@"', BINARY + '-vulkan' * (self.device == 'VULKAN'),
            str(self.shared.fileno()), str(os.getpid())) + ('headless',) * bpy.app.background,
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, pass_fds=(self.shared.fileno(),),
            env={**os.environ, 'FLEX_NOISE': noises()})
        self.requests = process.stdin
        self.answers = process.stdout
        process.stdin = process.stdout = None
        self.process = process
        renderers[:] = [*(entry for entry in renderers if entry[1].poll() is None), (weakref.ref(self), process)]

    # A renderer on the device the preference changed to since, as an engine persistent data keeps may see, or after one
    # that stopped or was ended, piped the whole scene, with no reservoirs of a frame before to reuse; an engine's first
    def restart(self, force=False):
        if not self.process: self.spawn()
        elif force or self.device != device() or self.lacking is not None or self.process.poll() is not None:
            self.spawn()
            self.visible = self.following = None
            self.update_stats('', '')  # What was said over a viewport of the one before

    def told(self, depsgraph):  # What it reports as changed, but for what stays as at the frame over a shutter
        still = vars(self).get('still', ())
        return [update for update in depsgraph.updates if update.id.original not in still]

    # Starts the renderer on the exported scene when what it renders changed. Blender also reports selection, scene
    # settings and cameras, which need none. Objects that only moved or deformed update their triangles in place, as
    # FlexLight updates the slots of its instances, while they keep their count and the key of their materials: camera
    # visibility and those of their slots.
    # keeping: whether a later export of this engine may take this one's rows again, as a kept engine's
    # frame: at a moment of a shutter the frame it is of, whose volume grids it keeps
    def start(self, depsgraph, keeping=False, frame=None):
        with ExportScope(): return Flex._start(self, depsgraph, keeping, frame)
    def _start(self, depsgraph, keeping=False, frame=None):
        # Each instance by its object's name, and each object's looks, its camera and shadow visibility and its slots'
        # materials, which an update of moves or of the steps alone keeps as last piped: any of them changed, all anew.
        # Read as the instances are iterated, past which an instance's object is not valid
        # And the attributes its materials read by name, which its triangles carry, and the maps their tangents follow;
        # then the world's name, of which Blender reports nothing once it is taken off, what each collection holds and
        # how far its instances are off, and the files of the image sequences shown, whose next frame it doesn't report
        # either: in a viewport of those refreshed by themselves
        world = depsgraph.scene_eval.world
        shading = {material: [*nodes_of(material)] for material in bpy.data.materials}
        most = depsgraph.scene.cycles.max_bounces  # A path's bounces, under which the limits of lamps
        # and the world lie
        limit = lambda light: light.cycles.max_bounces if light.cycles.max_bounces < most else None
        def numbers(found):  # Of IDs, as a library's may bear the name of one here
            uids = numpy.empty(len(found), 'I')
            found.foreach_get('session_uid', uids)
            return uids.tobytes()
        visible = [], {}, {}, {material.name: maps for material in bpy.data.materials if (maps := tangent_maps(
            material))}, world and (world.name, limit(world)), {
            held.session_uid: (*held.instance_offset, held.hide_viewport, *map(numbers, (held.objects, held.children)))
            for held in bpy.data.collections}, []
        naming, meshes = {material: (names, []) for material, nodes in shading.items() if (names := {*map(asked_name,
            nodes)} - {''})}, set()
        trees = (*bpy.data.node_groups, *(material.node_tree for material in (*bpy.data.materials, *bpy.data.worlds)))
        INSTANCER.clear(), INSTANCER.update((key, k) for k, key in enumerate(sorted({(node.attribute_name,
            node.attribute_type) for tree in (*trees, *(light.node_tree for light in bpy.data.lights)) if tree
            for node in tree.nodes if node.type == 'ATTRIBUTE' and node.attribute_type in ('INSTANCER', 'OBJECT')})))
        tints = {}  # Each object's color and pass index, which its info tells: another, piped with it as if it moved
        # Whether some object or lamp is hidden from the camera, some from other kinds of rays, some object from shadow
        # rays, and some lamp casts no shadow, each asked, as two may bear one name
        unseen = veiled = unshadowed = shadowless = False
        dark = lambda ob: ob.type == 'LIGHT' and not ob.data.use_shadow
        for instance in depsgraph.object_instances:
            ob = instance.object
            visible[0].append(ob.name)
            unseen |= not ob.visible_camera
            veiled = veiled or bool(veil(ob))
            unshadowed = unshadowed or not ob.visible_shadow and ob.type not in (*BODILESS, 'LIGHT')
            shadowless = shadowless or dark(ob)
            if ob.name not in visible[1]:  # Its materials' pass indices, whether renders hide it or its instancer and a
                # lamp's shadow too, whose animation Blender reports as a change of shading alone
                slots = [slot.material for slot in ob.material_slots]
                visible[1][ob.name] = (ob.visible_camera, ob.visible_shadow, *(m and m.name for m in slots), *(m and
                    m.pass_index for m in slots), ob.hide_render, ob.show_instancer_for_render, ob.type == 'LIGHT'
                    and ob.data.use_shadow, ob.type == 'LIGHT' and limit(ob.data), veil(ob))
                tints[ob.name] = *ob.color, ob.pass_index
            # And what the nodes ask of it, its data, its instancer, which may be hidden, and its particles' settings
            for block in (ob, ob.data, instance.parent, (system := instance.particle_system) and system.settings) if \
                    INSTANCER else ():
                if block and (key := (block.id_type, block.name_full)) not in tints:
                    tints[key] = [owned(block, name) for name, _ in INSTANCER]
            # Each mesh of an object, as geometry nodes instance several under its name
            if naming and ob.data and (at := (ob.name, ob.data.as_pointer())) not in meshes:
                meshes.add(at)
                own = ob.data if ob.type in ('MESH', 'CURVES') else None
                color = getattr(own and own.color_attributes, 'render_color_index', -1)  # Curves mark none
                for names, found in (naming[slot.material.original] for slot in ob.material_slots if slot.material
                        and slot.material.original in naming):
                    found.append((next((layer.name for layer in own.uv_layers if layer.active_render), None)
                        if ob.type == 'MESH' else None, own.color_attributes[color].name if color >= 0 else None,
                        {name: sized(own.attributes.get(name)) for name in names if own and (name in own.attributes or
                        name in STANDARD)}))
        shown = {name for looks in visible[1].values() for name in looks[2:]}
        self.at = SIDE['frame'] = depsgraph.scene.frame_current if frame is None else frame
        visible[-1].extend((owner.name, node.name, pictured(node.image_user, self.at)) for owner, nodes in (
            *((material, nodes) for material, nodes in shading.items() if material.name in shown), *((owner, nodes_of(
            owner)) for owner in (world, *bpy.data.lights) if owner)) for node in nodes if node.type in ('TEX_IMAGE',
            'TEX_ENVIRONMENT') and node.image and node.image.source in ('SEQUENCE', 'MOVIE') and (depsgraph.mode
            == 'RENDER' or node.image_user.use_auto_refresh))
        CARRIED.clear(), CARRIED.update((material, carried(material, found)) for material, (_, found) in naming.items())
        visible[2].update((material.name, places) for material, (_, places, _) in CARRIED.items())
        # Of those that ran out of numbers, their attributes' values, read once more over their meshes
        short, meshes = {material: {name: [] for name in names} for material, (*_, names) in CARRIED.items() if
            names}, set()
        for instance in depsgraph.object_instances if short else ():
            ob = instance.object
            if not ob.data or (at := (ob.name, ob.data.as_pointer())) in meshes: continue
            meshes.add(at)
            for material in {slot.material.original for slot in ob.material_slots if slot.material} & short.keys():
                for name, values in short[material].items():
                    full = fours(ob.data.attributes.get(name) if ob.type in ('MESH', 'CURVES') else None)
                    if full is None or not len(full): full = numpy.array([(0, 0, 0, 1)], 'f')
                    values.append((full.min(0), full.max(0), full.sum(0, 'd'), len(full),
                        (full[:, 1:3] == full[:, :1]).all()))
        for material, attributes in short.items():
            spread = {name: (numpy.min([v[0] for v in values], 0), numpy.max([v[1] for v in values], 0), sum(v[2]
                for v in values) / sum(v[3] for v in values), all(v[4] for v in values)) for name, values in
                attributes.items()}
            CARRIED[material] = carried(material, naming[material][1], spread)
            visible[2][material.name] = CARRIED[material][1], [(name, *map(numpy.ndarray.tolist, spread[name][:3]))
                for name in sorted(spread)]
        references = {node.object.name for tree in trees if tree for node in tree.nodes
            if node.type == 'TEX_COORD' and node.object}
        told = Flex.told(self, depsgraph)
        changed = {update.id.name for update in told}
        # Kept: each volume grid read and its frame; read anew on another frame or once a volume's geometry changed
        lattices = vars(self).setdefault('lattices', {})
        if frame is None and any(update.is_updated_geometry and (isinstance(update.id, bpy.types.Volume) or
                getattr(update.id, 'type', '') == 'VOLUME') for update in told): lattices.clear()
        viewer = depsgraph.scene_eval.camera
        viewer, stands = vars(self).get('eye') or (viewer, viewer and viewer.matrix_world)
        panoramic = bool(viewer and optics(viewer).type in ('PANO', 'CUSTOM'))
        # A custom camera's script, settings and image, which its program holds
        render = depsgraph.scene_eval.render
        resolution = [render.resolution_x * render.resolution_percentage // 100, render.resolution_y
            * render.resolution_percentage // 100]
        aspect = (render.pixel_aspect_x, render.pixel_aspect_y) if depsgraph.mode == 'RENDER' else (1, 1)
        custom = panoramic and viewer.data.type == 'CUSTOM' and (*script(viewer.data), viewer.data.custom_mode,
            repr(dict(viewer.data.cycles_custom)), *resolution, *aspect,
            viewer.data.sensor_width, viewer.data.sensor_height, viewer.data.sensor_fit,
            *(getattr(viewer.data.dof, k) for k in ('use_dof', 'focus_distance', 'aperture_fstop', 'aperture_blades',
                'aperture_rotation', 'aperture_ratio')),
            lens(thin(viewer))[1])  # Its focus object's depth too, which moves with it and with the camera
        mirrored = vars(self).get('facing')
        if mirrored is None: mirrored = bool(viewer) and stands.determinant() < 0
        same = visible == self.visible and not references & changed and panoramic == self.panoramic \
            and custom == self.custom and mirrored == self.upended
        # A camera that moved or changed changes no step, as each request carries it, unless it changed the world's box,
        # which holds its near plane's center: neither its object nor its data geometry
        near = viewer and stands @ Vector((0, 0, -optics(viewer).clip_start))
        unmoved = lambda: bool(self.held and near) and all(map(numpy.array_equal, (numpy.minimum(self.held[0], near),
            numpy.maximum(self.held[1], near)), self.held[2:]))  # The box as exported, the center where it is now
        camera = lambda update: (isinstance(update.id, bpy.types.Camera)
            or getattr(update.id, 'type', '') == 'CAMERA') and (self.box == 2 ** 32 - 1 or unmoved())
        # Blender reports a Grease Pencil at every frame, of which Flex draws only what geometry nodes make or instance
        updates = [update for update in told if not isinstance(update.id, bpy.types.GreasePencil) and (
            getattr(update.id, 'type', '') != 'GREASEPENCIL' or any(m.type == 'NODES' for m in update.id.modifiers))]
        if same and all(isinstance(update.id, (bpy.types.Scene, bpy.types.Collection)) or camera(update)
                for update in updates) and (self.box == 2 ** 32 - 1 or not near or unmoved()):
            return
        # Of other data, what changed in its shading alone, as an Action's evaluation tags its users' at every frame:
        # steps the update of moves pipes after it
        retags = [update for update in updates if not isinstance(update.id, (bpy.types.Scene,
            bpy.types.Camera, bpy.types.Object, bpy.types.Action, bpy.types.Image, bpy.types.Collection))
            and not update.is_updated_geometry and not update.is_updated_transform]
        vol_updates = [update for update in updates if isinstance(update.id, bpy.types.Volume)
            and update.is_updated_geometry]
        vol_ok = bool(vol_updates) and not self.nests and all(getattr(u.id, 'is_sequence', False) for u in vol_updates)
        # Collection updates from lattice() are safe once same verified collection membership, offsets and visibility
        moved = same and all(isinstance(update.id, (bpy.types.Scene, bpy.types.Camera, bpy.types.Object,
            bpy.types.Action, bpy.types.Collection)) or update in retags or vol_ok and update in vol_updates
            or frame is not None and update.is_updated_geometry for update in updates) and (not retags
            or tints != self.tints or vol_ok or any((update.is_updated_transform or frame is not None
            and update.is_updated_geometry) and not camera(update) and not isinstance(update.id, bpy.types.Collection)
            for update in updates)) and changed  # At a moment
        vol_insts = set()
        if moved and vol_ok:
            vol_ids = {u.id.original for u in vol_updates}
            vol_insts = {k for k, x in enumerate(depsgraph.object_instances) if x.object.type == 'VOLUME'
                and x.object.data and x.object.data.original in vol_ids}
            moved = moved | {x.object.name for k, x in enumerate(depsgraph.object_instances) if k in vol_insts}
        # of a shutter their data too, as shape keys bend them, no material of a face changing within one
        # Materials' values alone changed, as an animated one's by frame: the steps go anew, while they keep their shape
        # Blender 5.3 also flags an object's geometry where only a value of its material changed: not geometry where the
        # mesh it shows is its data itself, by no modifier or parent another, and that changed in its shading alone
        data = {update.id.original: update.is_updated_geometry for update in updates}
        calm = {update.id for update in updates if not update.is_updated_geometry}
        # Nor of a collection, as lattice() makes Blender tell of all: what each holds and its offset are in visible
        geometric = lambda update: update.is_updated_geometry and not camera(update) and not (
            isinstance(update.id, bpy.types.Object) and update.id.data in calm
            or isinstance(update.id, bpy.types.Collection))
        bent = {update.id.name for update in updates if isinstance(update.id, bpy.types.Object) and geometric(update)} \
            if moved else ()  # Asked of an update of moves alone
        shaded = same and self.shape and len(updates) and not moved and all(not (geometric(update)
            or update.is_updated_transform and not camera(update) or isinstance(update.id, bpy.types.Image))
            for update in updates)
        self.visible, self.tints = None, tints  # Until piped: an export that raises exports anew next
        renewed = {update.id.original for update in updates}  # What Blender evaluated anew
        # The files of its materials' images, read ahead in threads, as Blender decodes one after another; Blender reads
        # those of other kinds, packed, tiled or missing, edited or decoded already, and those whose alpha it changes
        AHEAD.clear(), SHOWN.clear()
        images = {} if moved or shaded or not importlib.util.find_spec('OpenImageIO') else dict.fromkeys(node.image
            for material in bpy.data.materials if material.name in shown for node in nodes_of(material)
            if node.type == 'TEX_IMAGE' and node.image)
        reader = functools.cache(lambda *file: readers.submit(File(*file).read))  # Once each, as images may share it
        AHEAD.update({image: reader(image.filepath_from_user(), image.alpha_mode, image.colorspace_settings.is_data,
            image.colorspace_settings.name)
            for image in images if image.source == 'FILE' and image.alpha_mode in ('STRAIGHT', 'CHANNEL_PACKED')
            and not (image.packed_file or image.has_data or image.is_dirty or image.use_multiview
            or image.use_deinterlace)})
        self.panoramic, self.custom, self.upended = panoramic, custom, mirrored
        MIRRORED[0] = mirrored
        scene = depsgraph.scene_eval
        SIDE['distance'] = scene.world.light_settings.distance if scene.world else 10  # Blender's default
        SIDE['film'] = depsgraph.scene.render.film_transparent
        SIDE['world'] = scene.world and scene.world.node_tree
        SIDE.update(length=RAY_LENGTH, reads={})  # Else a surface's still whose refused script ended the last export
        # Per object, after none for a scene without triangles, in the renderer's order: vertices, normals, texture
        # coordinates (the points in the mesh's texture space), object coordinates (the points in the object's space),
        # UVs, colors of the render color attributes (zero without, as Cycles' missing ones), MikkTSpace tangents and
        # their handedness in object space, and per triangle its material's pass index: once per object's mesh and
        # materials of all its instances, its vertices and normals in object space but of a light's or under an update
        columns = [[numpy.empty((0, *shape), 'f')] for shape in (*[(3, 3)] * 4, (3, 2), (3, 4), (3, 4), ())]
        materials, entries, instances = [], {}, []  # A row per triangle of each mesh, as each object's mesh by its key
        # (its first triangle, count and whether in world space), and per instance its mesh, transform and adjugate and
        # its object's location, color, pass index, random number and axes, as Cycles' object info node tells
        def informed(instance, ob):  # Its location, color, alpha, pass index and random number, as Cycles' object info
            # node tells: not instanced, by Jenkins' hash of its name's; an instance's its id, unsigned, which Python
            # hands signed, and its color its instancer's
            return [*instance.matrix_world.translation, *(instance.parent if instance.is_instance else ob).color,
                ob.pass_index, instance.random_id % 2 ** 32 / 0xFFFFFFFF if instance.is_instance else hashed(
                functools.reduce(lambda h, c: (h * 37 + c) & 0xFFFFFFFF, ob.name.encode(), 0), 0)]
        def record(i, instance, ob, entry, media=((0,) * 6, 0), seen=None):  # An instance exported, of the object's
            # mesh entry, and of one filling a volume its texture space and largest extinction, 0 unless it varies, and
            # where it varies its majorant cells' first
            matrix, (first, tint) = instance.matrix_world, attributed(i, instance)
            instances.append((*entry, numpy.concatenate((numpy.array(matrix, 'f')[:3].ravel(),
                adjugate(matrix).ravel(), [*informed(instance, ob), *numpy.array(matrix.to_3x3()).T.ravel()],
                numpy.array([first], 'u4').view('f'), numpy.array((*media[0], media[1]), 'f'),
                numpy.array([media[2] if len(media) > 2 else 2 ** 32 - 1, 2 ** 32 - 1], 'u4').view('f')),
                dtype='f')))  # No parent as yet
            slots.append((i, entry[1], (ob.visible_camera if seen is None else seen[0], spanned(ob, matrix),
                [slot.material and slot.material.name for slot in ob.material_slots], tint)))
        ops, hints, relief = [], {}, {}  # Steps of all programs; the light power hint of each by its first; those
        # whose normal a bump, a normal map or a displacement turns
        aside, tilings = ([], {}), {}  # The bakes' steps and hints, apart, which the renderer frees once baked; tiles
        HAIRS.clear(), PROGRAMS.clear(), SKIPPED.clear(), SKIPPED.update(unread(depsgraph))
        if vars(self).get('still') and not (moved or shaded):  # Exported whole, where they are at this moment
            SKIPPED['the motion blur switched off on objects'] = True
        # The tables an update of values takes on from this engine's last export, not another's or an update of moves'
        global FOLDED, SOURCES, KEYS
        FOLDED, SOURCES, KEYS = self.tables if shaded else ({}, {}, {})
        textures = dict(self.shape[2]) if shaded else {}  # First texel, width, height and mean per image and ramp
        texels = [numpy.ones(4, 'f')]  # Linear floats after a white texel: the renderer loads no empty array
        majorants = [numpy.zeros(1, 'f')]  # The varying volumes' majorant cells, after a 0 for the same reason
        # Instancer and object attributes read by name, each instance's float4 of each after a row of zeros for those
        # without: its info names its first
        IDS.clear(), JACOBIANS.clear(), TABLES.clear()
        attributes = [numpy.zeros(4 * len(INSTANCER), 'f')]
        def attributed(i, instance):  # The first of its instancer attributes, the zeros' without and of the world's
            # box, and all their values
            values = instancer(instance).ravel() if INSTANCER and i > -2 ** 31 else attributes[0]
            return values.any() and (attributes.append(values) or len(attributes) - 1) * len(INSTANCER), values.tolist()
        derived = set()  # Images a Bump differentiates, kept floats
        baked, bakes, units, summaries, placed, again = [0], [], {}, {}, [], []  # Texels baked after those piped, each
        # bake's program, each unit's texture, what each expression of the surface the cut takes is as a unit, each
        # unit's place, and the bakes to run again. A unit's texture's steps, and the end before its program with its
        # first texel and size, count from the baked texels, as halves two to a texel, flagged in their height's bit 28.
        lent = lambda key: key in units and textures[units[key]][:3]  # Its texture, of a unit baked already
        lendings = {}  # Of each unit the row being shaded takes, by its key, what lent() told as it was first asked for
        images, keys = {None: None if shaded else (textures, texels)}, {}  # Images units over UVs read; parts' keys, a
        # memo of expression_key's for the export, holding its parts as it does, its keys made one with the last's
        current = {}  # Of the object whose materials are shaded: the triangles of the material, their UVs, the scales
        # of its point inputs along them if they lie in [0, 1] without overlap, the bakes made over them
        places = self.placed if shaded else []  # The last export's units, which an update of values keeps in place
        def bake(expression, memo=None):  # Each part once per outermost call, as the recursions above
            if isinstance(expression, Animated): return expression
            memo = {} if memo is None else memo
            if id(expression) not in memo: memo[id(expression)] = baking(expression, memo)
            return memo[id(expression)]
        # Steps of an object's own scalars (its alpha, pass indices, random number) or a vertex's alpha against
        # constants alike in every channel: 0 or 1, equal in all three, so a chain live only for at most two of them
        # equals, at every point, its bake with each step at 0 or 1 selected by the steps live
        alive, leaves, found = [], {}, {}  # The variants kept while summaries holds their ids; per id, as below
        ALIKE = {'ADD', 'SUBTRACT', 'MULTIPLY', 'DIVIDE', 'MULTIPLY_ADD', 'MAXIMUM', 'MINIMUM', 'LESS_THAN', 'POWER',
            'LOGARITHM', 'EXPONENT', 'FLOOR', 'SNAP', 'DOT_PRODUCT', 'SELECT'}  # Channels alike in, alike out
        def leaf(x):  # Whether an expression varies only by such scalars, and by one
            if not isinstance(x, tuple): return None if len(set(triple(x))) > 1 else False
            if leaves.get(id(x), (None,))[0] is not x:  # Each part once, kept with it, as ids are reused
                parts = [leaf(part) for part in x[1:]] if x[0] in ALIKE else [None]
                leaves[id(x)] = x, x[0] == 'VERTEX_ALPHA' or x[0] == 'OBJECT_INFO' and not isinstance(x[1], tuple) and \
                    triple(x[1])[0] >= 2 or None if x[0] in ('OBJECT_INFO', 'VERTEX_ALPHA') else None if None in \
                    parts else any(parts)
            return leaves[id(x)][1]
        def stepwise(x):  # Its steps as above, outermost, by id
            if not isinstance(x, tuple): return {}
            if found.get(id(x), (None,))[0] is not x:
                found[id(x)] = x, {id(x): x} if x[0] == 'LESS_THAN' and leaf(x) else {k: v for part in x[1:] for k, v
                    in stepwise(part).items()}
            return found[id(x)][1]
        def substituted(x, values, memo):  # Each part once, as shared
            if not isinstance(x, tuple): return x
            if id(x) not in memo:  # The same where no step is in it
                parts = [substituted(part, values, memo) for part in x[1:]]
                memo[id(x)] = values[id(x)] if id(x) in values else x if all(map(operator.is_, parts, x[1:])) else \
                    (x[0], *parts)
            return memo[id(x)]
        def stepped(expression, memo):  # Its select between such variants, each baked whole; None where not
            if not 0 < len(stepwise(expression)) <= 2: return None
            stepping, variants = list(stepwise(expression).values()), []
            for k in range(1 << len(stepping)):
                variant = substituted(expression, {id(s): float(k >> i & 1) for i, s in enumerate(stepping)}, {})
                alive.append(variant)
                if (summarize(variant, summaries, current.get('scales'))[2] or 0) < 10: return None
                variants.append(variant)
            whole = {'whole': True}  # Each baked whole, none in part, or the chain as today
            variants = [bake(variant, whole) for variant in variants]
            if any(variant[0] != 'BAKED' for variant in variants): return None
            for s in stepping: variants = [('SELECT', s, b, a) for a, b in zip(variants[::2], variants[1::2])]
            return variants[0]
        SCALAR = ALIKE | {'NOISE', 'MODULO', 'SINE', 'COSINE', 'TANGENT', 'ARCSINE', 'ARCCOSINE', 'ARCTANGENT',
            'ARCTAN2', 'SINH', 'COSH', 'TANH', 'ANIMATED'}
        def scalar(x, seen):  # Whether all three channels of an expression are identical
            if not isinstance(x, tuple): return len(set(triple(x))) == 1
            if id(x) not in seen:
                seen[id(x)] = x[0] in ('NOISE', 'DOT_PRODUCT') or x[0] in SCALAR and all(
                    scalar(p, seen) for p in x[1:])
            return seen[id(x)]
        def baking(expression, memo):  # A unit of math, ramps, noise and linear reads on the point inputs, costing two
            # reads, baked up to 4K and read at the UV: of generated points without reads over its object's UVs, as
            # fine as its frequencies need; of the UV alone over UV space as uv_domain() plans it, once for every object
            # where it repeats with the UV. Never affine in one image's read: it would only bake that texture again
            nonlocal ops, hints
            reads, affine, cost, inputs, need, steep, tables, bent = summaries[id(expression)] if isinstance(
                expression, tuple) else (set(), False, None, set(), 0, None, None, 0)
            # Of a noise and a table what is steep, a ramp over less than a fifth of the noise's range, a cut of it or a
            # sky's horizon, is live, as no bake holds its edge, and what it takes of the noise 8 times finer, as its
            # error shows there; what is steeper than a ramp over half the range 2.5 times finer: at most one point in a
            # thousand is off by over 2 % then. To 2K at most, 32 MiB; by fixed factors, as each other size pipes a
            # viewport's scene anew, at every step of a ramp dragged
            fine, sharp = steep is not None and memo.get('fine', False), lambda part: part[6] is not None and max(
                part[5] or 0, part[6]) > 5.1
            worst = max(steep, tables or 0) if steep is not None and (fine or tables is not None) else 0
            live = worst > 5.1
            if live: need = math.inf
            elif fine or worst > 2: need = max(need, min((8 if fine else 2.5) * bent, 2048))
            uvs = current.get('uv', numpy.empty((0, 3, 2))).reshape(-1, 2)
            # An image's read is never one, but a ramp's or curves' lookup, a read of its table, is a step as others
            unit = isinstance(expression, tuple) and expression[0] != 'UNASSOCIATE' and not (expression[0] in READS
                and isinstance(expression[-1], ImageRead)) and not (affine and len(reads) == 1) and (cost or 0) >= 10 \
                and current.get('scales')
            domain = unit and inputs == {'UV'} and len(uvs) > 0 and uv_domain(expression, uvs, need, images, keys)
            # Of a need without a bound, as a noise's of varying octaves, past 4K, so live
            size = numpy.array(domain[2]) if domain else numpy.full(2, int(-(-min(max(64, round(need, 6)), 4097)
                // 16) * 16)) if unit and 'GENERATED' in (current.get('scales') or ()) and not reads and inputs \
                and need else None
            if size is None or (size > 4096).any():
                if isinstance(expression, tuple) and expression[0] == 'BUMP': return bumped(*expression[1:], memo)
                if memo.get('whole'): return expression  # Baked whole or not at all
                if variant := stepped(expression, memo): return variant  # Baked by the steps it's live for
                if not isinstance(expression, tuple) or domain != () and summaries[id(expression)][1] is None and len(
                        summaries[id(expression)][0]) == 1:  # Inexact on one image, live whole: baked parts add fetches
                    return expression  # Else as its operands are, but the alpha read an unassociation divides by
                if live and not fine and not any(sharp(summaries[id(part)]) for part in expression[1:] if isinstance(
                        part, tuple)): memo = memo.setdefault('finer', {'fine': True})  # Steep by this step itself
                elif live and not fine and expression[0] != 'UNASSOCIATE':
                    finer, out = memo.setdefault('finer', {'fine': True}), [None] * len(expression[1:])
                    for k, part in enumerate(expression[1:]):
                        if isinstance(part, tuple) and sharp(summaries[id(part)]): out[k] = bake(part, memo)
                    return (expression[0], *(finer[id(part)] if o is None and id(part) in finer else
                        bake(part, memo) if o is None else o for o, part in zip(out, expression[1:])))
                return (expression[0], *(bake(part, memo) for part in expression[1:])) \
                    if expression[0] != 'UNASSOCIATE' else (expression[0], bake(expression[1], memo), expression[2])
            point = ('DIVIDE', ('SUBTRACT', ('UV',), domain[0]), domain[1]) if domain else ('UV',)
            # A fine scalar bake splits x = hi + lo across R and G of its RGBA16F texel so a hard cut stays exact
            packed = fine and scalar(expression, {})
            v = summaries.get('values', ({}, {}))[1].get(id(expression)) if packed else None
            peak = float(abs(numpy.nan_to_num(v, posinf=0, neginf=0)).max()) if v is not None else 1.0
            split = 2.0 ** min(max(9 - math.ceil(math.log2(max(peak, 1e-6))), -8), 14) if packed else 0.0
            read_of = lambda unit: ('DOT_PRODUCT', ('BAKED', point, unit), numpy.array((1.0, 1.0, 0.0))) if packed \
                else ('BAKED', point, unit)
            key = None if domain and domain[3] else tuple(numpy.r_[domain[0], domain[1]]) if domain else int(
                current['triangles'][0]), expression_key(expression, keys), *(('split', split) if packed else
                (True,) if fine else ())
            lendings.setdefault(key, lent(key))
            if key in units:  # Baked over the same UVs,
                current['made'] += [units[key]] * (key[0] is not None)  # its row the object's own unless repeating
                return read_of(units[key])
            t = current['uv'][:0 if domain else None] * size[0]  # Over UV space none: the bake pass takes every texel
            low, high = (numpy.clip((f(f(t[:, 0], t[:, 1]), t[:, 2]) + d) // 16, 0, size[0] // 16 - 1).astype(int)
                for f, d in ((numpy.minimum, -1), (numpy.maximum, 1)))  # The 16 x 16 tiles of texels each triangle's
            # UVs reach, a texel off its edges included; of its corners pairwise, as a reduce over three runs per row
            n = (high - low + 1).prod(1)
            k, j = numpy.arange(n.sum()) - numpy.repeat(n.cumsum() - n, n), numpy.repeat(numpy.arange(len(n)), n)
            width = high[j, 0] - low[j, 0] + 1
            tiles = numpy.stack((current['triangles'][j], low[j, 0] + k % width, low[j, 1] + k // width, 0 * j), 1)
            source = expression  # Over the UVs, as a read whose point it is sees through it to its mip level
            if domain:  # Over UV space the texels' own UVs, the bake pass baking texel by texel
                expression = moved_to(expression, ('ADD', ('MULTIPLY', ('UV',), domain[1]), domain[0]), {})
            if packed:
                hi = 'MINIMUM', ('MAXIMUM', ('MULTIPLY', ('FLOOR', ('MULTIPLY', expression, split)), 1 / split),
                    -65504.0), 65504.0
                expression = 'SELECT', numpy.array((1.0, 0.0, 0.0)), hi, ('SELECT', numpy.array((0.0, 1.0, 0.0)),
                    ('SUBTRACT', expression, hi), 0)
            # In an update of values the last export's unit, its steps and value again unless its expression changed or
            # what its tables hold, whose nodes its key names alone; its steps and hint among the bakes'
            ramps = [step[-1] for step in walked([expression]) if step[0] in READS and not isinstance(step[-1],
                ImageRead)]
            values = [numpy.array(table(ramp), 'f').tobytes() for ramp in ramps]
            (ops, hints), outer = aside, (ops, hints)
            tile, last, units[key], steps, value, read = places[len(bakes)] if len(bakes) < len(places) else (
                sum(map(len, texels)) // 4, None, Bake(), None, None, None)
            units[key].source = source
            ops.append((0, tile, len(tiles), 0))
            texels.append(tiles.astype('u4').view('f').ravel())
            if len(tiles): tilings[tile] = texels[-1]  # No empty list, whose number once piped may be another's too
            ops.append((0, baked[0], size[0], size[1] | 1 << 28))
            if last == key and read == values:
                for ramp in ramps: texture(ramp, textures, texels)  # Read from now, as Blender freed the last's nodes
                hints[len(ops)] = steps[0]
                bakes.append(len(ops))
                ops.extend(steps[1])
            else:
                bakes.append(program([GRAY[0], expression, *GRAY[2:]], cut=False)[1])
                value = triple(emit(expression, [], textures, texels, set(), {}))
                if last: again.append(bakes[-1])
            placed.append((tile, key, units[key], (hints[bakes[-1]], ops[bakes[-1]:]), value, values))
            current['made'].append(bakes[-1])
            textures[units[key]] = (baked[0], size[0], size[1] | 1 << 28 | bool(domain and domain[3]) << 29,
                numpy.array((*value, 1)))
            baked[0] += -(-size.prod() // 2)
            ops, hints = outer
            return read_of(units[key])
        # A Bump's heights as its height's gradient along its one point input, baked whole, at its shifted points, its
        # height at its own point no matter; where no gradient bakes, its height baked on its images' lattice, else all
        def bumped(normal, height, first, second, factors, memo):  # live, as a bake's texels differ none between points
            # a bump shifts by less than one
            inputs = isinstance(height, tuple) and summaries[id(height)][2] is not None and summaries[id(height)][3]
            if inputs and len(inputs) == 1 and (point := next(iter(inputs))) in (current.get('scales') or ()):
                scales = {**current['scales'], 'BUMP': 1}  # Central differences a quarter texel apart
                step = scales[point] / 4 / max(64, summarize(height, {}, scales)[4])
                shifted = lambda d: moved_to(height, ('ADD', (point,), d), {}, point)
                gradient = fold(vector(*(('DIVIDE', ('SUBTRACT', shifted(e * step), shifted(-e * step)), 2 * step)
                    if k < 2 or point != 'UV' else 0 for k, e in enumerate(numpy.eye(3)))))
                summarize(gradient, summaries, scales)
                if (read := bake(gradient, {'whole': True}))[0] == 'BAKED':
                    return 'BUMP', bake(normal, memo), 0, *(('DOT_PRODUCT', read, ('SUBTRACT', ('SHIFTED', ('SHIFT',
                        k), (point,)), (point,))) for k in (1, 2)), bake(factors, memo)
            seen = {}  # Of images alone, its texels' own gradient as live has it: the height baked on their lattice
            noisy = lambda e: isinstance(e, tuple) and (seen[id(e)] if id(e) in seen else seen.setdefault(id(e), e[0] ==
                'NOISE' or any(map(noisy, e[1:]))))
            if isinstance(height, tuple) and summaries[id(height)][0] and not noisy(height):
                return 'BUMP', *(bake(part, memo) for part in (normal, height, first, second, factors))
            return 'BUMP', bake(normal, memo), height, first, second, bake(factors, memo)
        # Counted, then emitted keeping what it uses again, its colors associated as in the surface reads, its units
        manifold = getattr(self, 'manifold', 0)  # Bound as a plain int so program()'s closure never keeps self alive
        def program(surface, reads=None, cut=not moved, emitted=True, prefix=(), shut=True, mixed=False,
                depth_clear=False):  # baked, but
            # in an update of moves: its bakes the last's; with emitted false only cut; prefix the steps it starts with,
            # shut where its closures are all opaque; mixed one of a mix, whose metal FlexKernels weighs by the view
            surface = [skied(attribute, memo) for memo in [{}] for attribute in surface]  # Skies' chains read once
            surface, alpha, uses, slots, keyed = fold(surface), set(alpha_reads(reads or surface)), {}, {}, {}
            derived.update(differentiated(surface))
            seen, table = {}, {}  # Reads of attributes shading isn't linear in, or not affine in reads
            surface = [mark_unfiltered(attribute, seen) if k % len(GRAY) in UNFILTERED
                or summarize(attribute, table, None)[1] is None else attribute for k, attribute in enumerate(surface)]
            if cut:  # Its expressions as units, all, then its units cut
                summaries.clear()
                images['values'] = {}  # Of its parts by their ids, as the summaries
                for attribute in surface: summarize(attribute, summaries, current.get('scales'))
                surface = [attribute if k in LIVE else bake(attribute) for k, attribute in enumerate(surface)]
            if not emitted: return surface
            surface, first = fold_dynamic(surface), len(ops)
            if not isinstance(surface[0], tuple) or surface[0] != ('NORMAL',): relief[first] = True  # A constant's too
            # Its volume's density, or its subsurface scattering's: scenes marking none compile media out
            plain = surface
            has_val = lambda v: isinstance(v, tuple) or numpy.any(v)
            if has_val(surface[11]): surface = [*surface[:11], ('DENSE', surface[11]), *surface[12:]]
            # Its share transmitted where it is rough too, and its metal: code compiled for a scene marking neither leaves
            # out what rough glass and metal alone need; brushed metal's facets pass light on as rough glass's do, and a
            # sheet has no inside to meet its facets again from, nor has a Transparent, whose IOR of 1 bends no light
            has = lambda k, name: len(surface) > k and marks(surface[k], name)
            bends = not has(24, 'THIN') and has_val(fold_dynamic(('SUBTRACT', surface[6], 1)))
            if has_val(surface[3]) and (has_val(surface[5]) and bends
                    or has_val(surface[2]) and has(16, 'ANISOTROPIC')):
                surface = [*surface[:5], ('ROUGH_GLASS', surface[5]), *surface[6:]]
            if mixed and (isinstance(surface[2], tuple) or numpy.all(surface[2] >= 1)):  # Whole, or where painted so
                surface = [*surface[:2], ('MIXED_METAL', surface[2]), *surface[3:]]
            if has_val(surface[2]): surface = [*surface[:2], ('METAL', surface[2]), *surface[3:]]
            # Its translucent color, sheen and anisotropy only marked: scenes without them run programs that compile
            # them out
            for most, k, *names in ((28, 25, 'COAT'),  # Its coat
                    (25, 24, 'DISPERSION', 'THIN'),  # Its dispersion
                    (24, 23, 'TOON'),  # Its toon
                    (23, 22, 'VELVET'),  # Its velvet
                    (22, 21, 'PHASE'),  # Its phase's asymmetry
                    (21, 20, 'HAIR'),  # Its hair too
                    (20, 19),  # Its volume's emission too
                    (19, 16, 'ANISOTROPIC'), (16, 14, 'SHEEN'), (14, 13, 'TRANSLUCENT')):
                if len(surface) == most and not (any(marks(surface[k], name) for name in names) if names else
                        has_val(surface[k])): surface = surface[:k]
            scalar = lambda k: (lambda x: None if isinstance(x, tuple) else numpy.float32(triple(x)[0]))(
                plain[k][1] if isinstance(plain[k], tuple) and plain[k][0] == 'ROUGH_DIFFUSE' else plain[k])
            glass_like = (not prefix and not has(16, 'ANISOTROPIC') and not has(25, 'COAT') and (
                any(e[0] == 'LIGHT_PATH' and e[1] == 1 for e in walked(surface))
                or scalar(9) == 1 and scalar(5) not in (None, 0) and scalar(6) not in (None, 1)
                and scalar(3) is not None and scalar(3) <= 0.15))
            if not glass_like: surface = lower_bump_noise3(surface)
            emit(surface, [], textures, texels, alpha, uses, keys=keyed)
            load = CODES['LOAD']
            # The slots a step reads, by a LOAD or as its operand, and keeps its result in, numbered once per value
            reads = lambda op: [op[1]] if op[0] == load else [op[4]] if len(op) > 4 and op[4] is not None else []
            keeps = lambda op: [op[5]] if len(op) > 4 and op[5] is not None else []
            # Each value kept for reuse takes the lowest slot free from its store to its last load, as the steps run
            # straight through, so a program needs only as many slots as it keeps values at once; while that is more
            # than SLOTS, the value kept longest of those live at the most crowded step is computed again where read
            while True:
                del ops[first:]
                slots.clear()
                costs = {None: 0}
                emitted = emit(surface, ops, textures, texels, alpha, uses, slots, keys=keyed, costs=costs)
                last = {slot: k for k, op in enumerate(ops[first:], first) for slot in reads(op)}
                ends = [k for k in range(first, len(ops)) if ops[k][0] == CODES['NEXT']]  # Each loop's: what it
                for start, end in zip([k for k in range(first, len(ops)) if ops[k][0] == CODES['LOOP']], ends):
                    last.update({s: end for s, k in last.items() if start < k < end})  # reads kept to its last run
                carried = max([op[2] for op in ops[first:] if op[0] == CODES['LOOP']], default=0)
                taken, renamed, stored, crowded = set(), {}, {}, set()
                for k in range(first, len(ops)):
                    for slot in keeps(ops[k]):
                        renamed[slot] = min(set(range(len(taken) + 1)) - taken)
                        taken.add(renamed[slot]), stored.update({slot: k})
                    if len(taken) > len(crowded): crowded = {s for s in stored if last[s] >= k}
                    for slot in reads(ops[k]):
                        if last[slot] == k: taken.discard(renamed[slot])
                if len(crowded) <= SLOTS - carried:  # The last slots its loops' carried values'
                    ops[first:] = [(code, renamed[op[0]], 0, 0) if code == load else (code | (op[3] is not None and
                        renamed[op[3]] << 8) | (op[4] is not None and KEEP | renamed[op[4]] << 13), *op[:3])
                        if len(op) > 3 else (code, *op) for code, *op in ops[first:]]
                    break
                slot_key = {slot: key for key, slot in slots.items()}
                spilled = min(crowded, key=lambda s: (costs[s] * max(1, uses[slot_key[s]][0] - 1),
                    -(last[s] - stored[s])))
                uses[slot_key[spilled]][0] = 1
            ops[first:first] = prefix
            # Opaque where it covers and passes nothing whatever the point: coverage 1, and ior not 1 or transparency 0;
            # a mix where its closures each are, its row's blended ior passing for none of theirs
            opaque = scalar(9) == 1 and (scalar(6) not in (None, 1) or scalar(5) == 0) and (not prefix or shut)
            hints[first] = max(emitted, 1e-6 if isinstance(fold(unanimated(surface[4])), tuple) else 0)
            solid = opaque and scalar(5) == 0 and not has(13, 'TRANSLUCENT') and not has(20, 'HAIR')
            # A caster of manifold sampling, whose paths through it the walk drops for SMS's: only where SMS evaluates
            # the very BSDF the walk would there, whatever the point: one closure covering whole, of transmission,
            # ior, dispersion and low roughness constant, isotropic and uncoated, its normal its mesh's or mapped or bumped
            # by steps the renderer differentiates, reading of the Light Path the camera's and shadow rays' flags and the
            # ray's length alone: SMS sums x's lobes, their kinds; as paths meet it, whatever shadow rays do
            raw = surface[0]  # As its steps are emitted
            if any(e[0] == 'LIGHT_PATH' and e[1] == 1 for e in walked(surface)):
                surface, plain = met(surface, 0), met(plain, 0)
            glassy = (not prefix and scalar(9) == 1 and scalar(5) not in (None, 0) and scalar(6) not in (None, 1)
                and scalar(3) is not None and scalar(3) <= 0.15 and isinstance(surface[0], tuple)
                and not has(16, 'ANISOTROPIC') and not has(25, 'COAT')
                and not any(e[0] == 'LIGHT_PATH' and e[1] not in (0, 1, 8) or e[0] == 'DISPERSION' and isinstance(
                    e[1], tuple) for e in walked(surface)))
            unbent, bent = surface[0] == ('NORMAL',) if glassy else False, [*walked([raw])]
            # Its noises' scales and kinds and its bumps' strengths constant, two bumps at most, none in another's
            # height, their bumpiness low; marked while the setting is off too, for a request that switches it on
            sloped = (glassy and not unbent and all(e[0] in SLOPED and not (e[0] == 'NOISE'
                and any(isinstance(x, tuple) for x in e[2:4]) or e[0] == 'BUMP' and isinstance(e[5], tuple))
                for e in bent) and depth([raw], True) <= SLOPES and any(e[0] in ('NORMAL_MAP', 'BUMP')
                for e in bent) and len({id(e) for e in bent if e[0] == 'BUMP'}) <= 2 and not any(f[0] == 'BUMP'
                for e in bent if e[0] == 'BUMP' for f in walked(e[2:5])) and bumpiness(bent) <= CASTER_BUMPINESS)
            if sloped:  # Its normal's steps, the first, and their slots
                emit(raw, steps := [], textures, texels, alpha, uses, {}, keys=keyed)
                end = first + len(steps) - 1
                sloped = all(not code & KEEP or code >> 13 & 31 < SLOPE_SLOTS for code, *_ in ops[first:end + 1])
                if sloped: ops[end] = (ops[end][0] | LAST, *ops[end][1:])
            caster = glassy and (unbent or sloped)
            if spare := glassy and not caster: aimed[first] = scalar(6)
            # One that shadow rays pass otherwise than paths, by Is Shadow Ray: lights past it are their samples' alone
            # A mix by its closures' programs too, and their weights'
            steps = lambda at: ops[at:next(k for k in range(at, len(ops)) if ops[k][0] & CODE == CODES['END'])]
            told = any(op[0] & CODE == CODES['LIGHT_PATH'] and push[1] == SHADOW_RAY for at in (first, *(k for step in
                prefix for k in step[1:3])) for push, op in zip(steps(at), steps(at)[1:]))
            return hints[first], first, int(opaque) | (CASTER * int(caster)) | (128 * int(solid)) | (
                MAPPED * int(sloped)) | (512 * int(told)) | (BENT * int(spare)) | (DEPTH_CLEAR * int(depth_clear))
        aimed = {}  # The IOR of each glass whose bent normal leaves its caustics to paths, by its first step
        rows = {None: program(GRAY)}  # Rows of the surface each material renders; an empty slot renders gray
        subsurface = set()  # Materials whose subsurface scattering asked for their object's closedness: on open objects
        variant = lambda material: (material, None) if material in subsurface and not SEALING['closed'] else material
        # An object's slots; a volume object without any, one empty slot the default volume fills
        slotted = lambda ob: ob.material_slots or [types.SimpleNamespace(material=None)] * (ob.type == 'VOLUME')
        # A kept engine's rows: recorded as shaded, keyed once piped, taken again where key and places match
        listed = lambda p: ('LIST', *map(listed, p)) if isinstance(p, list) else p
        digest = lambda a: a is not None and hashlib.sha1(numpy.ascontiguousarray(a).tobytes()).digest()
        def keyed(material, filler, closed, sealed, cut):
            output = material and material.node_tree and material.node_tree.get_output_node('CYCLES')
            SIDE['reads'] = carrying(material)[0]
            with ExportScope(resolved=True):
                parts = [resolve(output.inputs[name]) if output.inputs[name].is_linked and not SIDE.update(volume=name ==
                    'Volume') else None for name in ('Surface', 'Volume', 'Displacement')] if output else None
            SIDE.update(volume=False, reads={})
            return (material, filler, closed, sealed, tuple(INSTANCER.items()), digest(cut.get('uv')),
                digest(cut.get('triangles')), repr(cut.get('scales')), parts and expression_key(listed(parts)))
        # Whether Blender evaluated it anew, freeing the nodes its row holds: by its name or that of a tree it reads, a
        # group's within a group too, as it tells of a group alone where what changed in it is no part of its result
        stale = lambda material: material and not renewed.isdisjoint(tree.original for tree in (material,
            material.node_tree, *(node.node_tree for node in nodes_of(material) if node.type == 'GROUP')) if tree)
        spots = lambda: (len(ops), len(aside[0]), len(bakes), len(placed), baked[0])
        heard = lambda: (derived, subsurface, SKIPPED)  # What rows tell of themselves, two of them the same at times
        ledgers = lambda: (*heard(), hints, relief, aimed, aside[1], tilings, units, textures)
        kept, spans = self.kept if shaded else {}, []
        # Its row, apart for open objects of a material with subsurface scattering
        def shaded_row(material, filler=False):
            recording, at = (shaded or keeping) and not GRIDS, spots()
            context = recording and (material, filler, SEALING['closed'], material in subsurface, dict(current))
            key = shaded and recording and keyed(*context)
            # Not where its nodes were evaluated anew: a ramp's or curves' values are no part of its key. Nor where a
            # unit it took of a row before holds another's now, or one it baked is such a row's now
            if key in kept and kept[key][0] == at and not stale(material) and all(lent(unit) == place for unit, place
                    in kept[key][1].items()):
                _, _, made, row, baked[0], lists, own = kept[key]
                for target, items in zip((ops, aside[0], bakes, placed), lists): target.extend(items)
                for target, items in zip(ledgers(), own): target.update(items)
                current.get('made', []).extend(made)
                spans.append((key, context, kept[key]))
                return row
            hairs, others, count = dict(HAIRS), [ledger.copy() for ledger in heard()], len(current.get('made', ()))
            for ledger in heard(): ledger.clear()
            SEALING['asked'] = False
            lendings.clear()
            row = shade(material, program, filler)
            SIDE['reads'] = {}
            if SEALING['asked']: subsurface.add(material)
            own = [ledger.copy() for ledger in heard()]
            for ledger, other, said in zip(heard(), others, own):
                ledger.clear(), ledger.update(other), ledger.update(said)
            if recording and HAIRS == hairs: spans.append((key, context, (at, dict(lendings), current.get('made', [])[
                count:], row, spots(), own)))
            return row
        # This export's rows by key, all each holds, as an update of steps lays it down again: a scene's at its final
        # texels; not which of a row's bakes ran again, as taken again it has none to
        def recorded():
            rows = {}
            for key, context, record in spans:
                if len(record) == 6:
                    at, borrowed, made, row, end, own = record
                    span = lambda k, given: given[at[k]:end[k]]
                    within = lambda k, ledger: {i: ledger[i] for i in range(at[k], end[k]) if i in ledger}
                    new = span(3, placed)
                    steps = [(0, t, w, h & ~(3 << 30)) if c == 0 and not h >> 28 & 1 else (c, t, w, h) for c, t, w, h
                        in span(1, aside[0])]
                    record = at, borrowed, made, row, end[4], [span(0, ops), steps, span(2, bakes), new], [*own,
                        *(within(0, ledger) for ledger in (hints, relief, aimed)), within(1, aside[1]),
                        {t: tilings[t] for c, t, w, h in steps if c == 0 and w and not h >> 28 & 1}, {unit: bake
                        for _, unit, bake, *_ in new}, {bake: textures[bake] for _, _, bake, *_ in new}]
                rows[key or keyed(*context)] = record
            return rows
        slots, volumes = [], {}  # Index, triangle count and key of each instance exported; BVHs of those filling volumes
        lone, centers, blocks = set(), {}, {}  # Of those, the volumes alone, whose medium adds to the one around it;
        # their boxes' centers and whether volume objects; their rows, which a linked duplicate or strands don't pipe
        varying = set()  # Those whose volume varies, bounded inside where they are: moved, exported anew
        limits = {}  # Of each volume, the slots filling it, its boxes, whether it stands alone and its bound as piped
        texspaces, rebounded = {}, {}  # Each volume's texture space; stationary volumes rebounded in place in shaded
        gridded = {}  # Of each of a gas domain or volume object, its grids read, by name
        grid_tables, replaced = [], {}  # Updated VDB channels to stream in STEPS; old->new Grid map
        vol_shaded = {u.id.original for u in told if isinstance(u.id, bpy.types.Volume)} if shaded else set()
        # For the mark of fog that samples the sky: the volumes and media, the clear sheets that pass no shadow ray and
        # their meshes, and whether any object passes one that it stops for a path's ray: by casting no shadow or by its
        # program, not a cutout or a lamp, which both kinds of rays pass alike
        fogs, sheets, clear, leaks = {}, {}, set(), []
        cuts = {}  # What each material of each object was cut over
        members = functools.cache(lambda collection: {name for ob in collection.all_objects for name in (ob.name, *(
            members(ob.instance_collection) if ob.instance_type == 'COLLECTION' and ob.instance_collection else ()))})
        points, segments, hairs, bounds, roots, spaces = [numpy.empty((0, 4), 'f')], [], [], [], [], {}  # Strands:
        # their points in their object's space and radius; per segment its first point and strand, material and bounds;
        # per strand its first point, point count, random number, root's UV and color; per object its texture space
        # Opaque in bit 0; hidden from shadows in bit 1, an object's or a light's casting none, which bit 2 marks too;
        # one filling a volume in bit 3 instead, its faces met by shadow rays, which pass it and its medium whole
        tabled = lambda shades, ob, filling=False, seen=None: numpy.array([(*row[:2], not (ob.visible_camera if seen is
            None else seen[0]), (veil(ob) if seen is None else seen[2] | seen[3]) | (8 if filling else 2 | dark(ob)
            << 2 | int(row[2]) & 128 if not (ob.visible_shadow if seen is None else seen[1]) or dark(ob) else
            int(row[2]) & ~(64 * ((veil(ob) if seen is None else seen[2]) % 8192 > 0))),
            row[3] if len(row) > 3 else row[1]) for row in shades])  # Per slot a material, no caster (64) where hidden
        # from rays of surfaces
        pathed = lambda ob: [(system, m) for m in ob.modifiers if ob.type == 'MESH' and m.type == 'PARTICLE_SYSTEM'
            and (system := m.particle_system).settings.type == 'HAIR' and system.settings.render_type == 'PATH'
            and (m.show_render if depsgraph.mode == 'RENDER' else m.show_viewport)]  # Its hair shown as paths
        def hair(i, instance, ob):  # An object's strands, of its particle hair rendered as paths and its curves
            SEALING['closed'] = False
            shades = [rows[variant(material)] if variant(material) in rows else current.update(scales=None, made=[])
                or rows.setdefault(variant(material), shaded_row(material)) for material in [slot.material
                for slot in ob.material_slots] or [None]]
            current.clear()
            leaks.append(not ob.visible_shadow or any(int(row[2]) & 512 for row in shades))
            if shaded or (key := ('STRANDS', ob.name)) in entries:  # Its rows alone, or its strands piped once
                return shaded or record(~i, instance, ob, entries[key], media=spaces[key])
            paths, counts, index, uvs, colors = [], [], [], [], []  # Per path or object its points and radius, per
            # strand its count, material's slot, and at its root the UV and color of the surface it grows from
            for system, modifier in pathed(ob):  # As evaluated
                settings = system.settings
                places = carrying(ob.material_slots[settings.material - 1].material if 0 < settings.material <= len(
                    ob.material_slots) else None)[1]
                def rooted(name, particle, k):  # The UV at a strand's root in the map of the name, zero without it
                    at = next((n for n, layer in enumerate(ob.data.uv_layers) if (layer.name == name if name else
                        layer.active_render)), None if name else 0)
                    return system.uv_on_emitter(modifier, particle=particle, particle_no=k, uv_no=at) \
                        if ob.data.uv_layers and at is not None else (0, 0)
                def four(name, particle, k):  # As fours(), at a strand's root the UV map or color of the name, if any
                    layers = ob.data.color_attributes
                    return numpy.array([(*rooted(name, particle, k), 0, 1)]) if name in ob.data.uv_layers else \
                        numpy.array([(*system.mcol_on_emitter(modifier, particle=particle, particle_no=k,
                        vcol_no=layers.find(name)), 1)]) if name in layers else None
                # Of the render's steps in a render, children alone if any, but parents shown too
                steps = 2 ** (settings.render_step if depsgraph.mode == 'RENDER' else settings.display_step) + 1 \
                    + settings.kink_extra_steps * (settings.kink == 'SPIRAL')  # A spiral's curl, after them
                parents, children, strands = len(system.particles), len(system.child_particles), []
                for k in [*(range(parents) if not children or settings.use_parent_particles else ()),
                        *range(parents, parents + children)]:  # In the world of the original, its steps up to its own
                    # end, past which a shorter child's are the origin
                    co = numpy.array([system.co_hair(ob, particle_no=k, step=s) for s in range(steps)])
                    n = int(numpy.argmin(numpy.append(co[1:].any(1), False))) + 1
                    strands.append(co[:n])
                    counts.append(n)
                    index.append(settings.material - 1)
                    particle = system.particles[min(k, parents - 1)]  # A child's by its number, its parent iterated past
                    uvs.append(rooted('', particle, k))
                    colors.append((*system.mcol_on_emitter(modifier, particle=particle, particle_no=k, vcol_no=max(
                        ob.data.color_attributes.render_color_index, 0)), 1) if ob.data.color_attributes else (0,) * 4)
                    six = fill(numpy.array([(*uvs[-1], *colors[-1])]), places, lambda name: four(name, particle, k))
                    uvs[-1], colors[-1] = six[0, :2], six[0, 2:]
                if not strands: continue
                # Moved into its space, half as thick as the way from a strand's root to each point says by its shape
                at, long = transformed(numpy.concatenate(strands), ob.matrix_world.inverted()), [*map(len, strands)]
                last = numpy.repeat(numpy.cumsum(long) - 1, long)
                way = numpy.linalg.norm(numpy.diff(at, axis=0, prepend=at[:1]), axis=1).cumsum()
                way -= way[last - numpy.repeat(long, long) + 1]
                left = 1 - way / numpy.where(way[last], way[last], 1)
                paths.append(numpy.column_stack((at, (settings.tip_radius + (settings.root_radius
                    - settings.tip_radius) * left ** (1 + settings.shape if settings.shape < 0 else 1 / (1
                    - settings.shape) if settings.shape < 1 else numpy.inf)) * settings.radius_scale / 2
                    * (numpy.arange(len(at)) < last + (not settings.use_close_tip)))))
            if ob.type == 'CURVES' and len(ob.data.curves):  # Its points by curve and their radius (Blender's default
                # without), its own space
                curves, offsets = ob.data, numpy.empty(len(ob.data.curves) + 1, 'i')
                read = lambda name, n, value, kind='f': (a := numpy.full(n, value, kind), name in curves.attributes
                    and curves.attributes[name].data.foreach_get('value' if curves.attributes[name].data_type
                    in ('FLOAT', 'INT') else 'vector', a))[0]  # By its type: per curve, a Float2 is no value either
                curves.curve_offset_data.foreach_get('value', offsets)
                paths.append(numpy.column_stack((read('position', 3 * len(curves.points), 0).reshape(-1, 3),
                    read('radius', len(curves.points), 0.005)))), counts.append(numpy.diff(offsets))
                index.append(read('material_index', len(curves.curves), 0, 'i'))
                uvs.append(read('surface_uv_coordinate', 2 * len(curves.curves), 0).reshape(-1, 2))
                def begun(layer, name, n):  # Of its curve, or its root's
                    points = layer and layer.domain == 'POINT'
                    values = numpy.zeros(n * len(curves.points if points else curves.curves), 'f')
                    if layer: layer.data.foreach_get(name, values)
                    return values.reshape(-1, n)[offsets[:-1] if points else slice(None)]
                colors.append(begun(curves.color_attributes[curves.color_attributes.render_color_index]
                    if curves.color_attributes else None, 'color', 4))
                six = numpy.column_stack((uvs[-1], colors[-1]))
                def rooted(name, of):  # As fours(), of the curves given
                    layer = curves.attributes.get(name)
                    full = fours(layer)
                    return full if full is None else full[offsets[:-1][of] if layer.domain == 'POINT' else of]
                for k, slot in enumerate(ob.material_slots):  # And what its materials read by name
                    of = index[-1] == k
                    six[of] = fill(six[of], carrying(slot.material)[1], lambda name: rooted(name, of))
                uvs[-1], colors[-1] = six[:, :2], six[:, 2:]
            count = numpy.hstack([[], *counts]).astype('I')  # Per strand its points
            strand = numpy.repeat(numpy.arange(len(count), dtype='I'), count)
            p = numpy.concatenate([numpy.empty((0, 4)), *paths], dtype='f')
            segment = numpy.flatnonzero(strand[:-1] == strand[1:]).astype('I')  # Of each two points of a strand, by its
            box = [f(p[:-1, :3] + sign * p[:-1, 3:], p[1:, :3] + sign * p[1:, 3:])[segment] for sign, f in ((-1,
                numpy.minimum), (1, numpy.maximum))]  # first; its spheres' bounds
            entries[key] = sum(map(len, segments)), len(segment), STRANDS
            segments.append(numpy.column_stack((segment + sum(map(len, points)), strand[segment]
                + sum(map(len, hairs)))))
            bounds.append(numpy.hstack(box))
            roots.append(numpy.column_stack((numpy.zeros((len(count), 2)), numpy.random.default_rng(0).random(len(
                count), 'f'), numpy.zeros(len(count)), numpy.vstack([numpy.empty((0, 2)), *uvs]), numpy.zeros((len(
                count), 2)), numpy.vstack([numpy.empty((0, 4)), *colors]))).astype('f'))
            roots[-1].view('I')[:, :2] = numpy.column_stack((numpy.cumsum(count) - count + sum(map(len, points)),
                count))  # As bits, which Blender would flush to 0 through floats, as denormals
            low, high = (p[:, :3].min(0), p[:, :3].max(0)) if ob.type == 'CURVES' and len(p) else (numpy.array(
                ob.data.texspace_location) - ob.data.texspace_size, numpy.array(ob.data.texspace_location)
                + ob.data.texspace_size) if ob.type == 'MESH' else (numpy.zeros(3), numpy.ones(3))
            spaces[key] = ((*(low + high) / 2, *(high - low) / 2), 0)  # Its generated points' texture space
            points.append(p)
            hairs.append(tabled(shades, ob)[numpy.minimum(numpy.hstack([[], *index]).astype('i'), len(shades) - 1)])
            record(~i, instance, ob, entries[key], media=spaces[key])  # Apart from its emitter's mesh
        output = scene.world and scene.world.node_tree.get_output_node('CYCLES')
        SIDE['volume'] = True  # The world's volume, boxed where it has any extinction, (s + 1 - a) d
        filled = output and output.inputs['Volume'].is_linked and resolve(output.inputs['Volume'])
        SIDE['volume'] = False
        suns = [sun for node in (output.id_data.nodes if output else ()) if node.type == 'TEX_SKY'  # Its skies' suns'
            and node.sky_type == 'MULTIPLE_SCATTERING' and node.sun_disc  # discs, lamps
            and (sun := scattered_sun(node, endless(output.inputs['Surface'])[4]))]
        pointed = False  # Whether a lamp reads the point its light comes from
        swung = []  # The lamps moved whose programs hold their axis or area, whose steps go after the update of moves
        lights, lit, named = [], [], []  # Per point, spot or area light its rows, as renderer.h lists them, its
        # material and its object's full name and instance
        thinned = not moved and filled and fold(unanimated(('MULTIPLY', ('SUBTRACT', ('ADD', filled[12], 1), filled[10]),
            filled[11])))  # The world's extinction, its animated values as constants
        box = nonzero(thinned) and Boxed(scene.world)
        # Of what the box holds: the camera's near-plane center, where its rays and its medium's test start
        # Read of all again as some moved, for whether the box as exported is still theirs
        holds = box or moved and self.box != 2 ** 32 - 1
        corners = [near] if holds and near else []
        def held(instance, ob):  # An object's bounds, a light's by its size
            light = ob.type == 'LIGHT' and ob.data
            r = light and max(light.shadow_soft_size, getattr(light, 'size', 0), getattr(light, 'size_y', 0), 0.01)
            corners.extend([instance.matrix_world.translation + Vector((x, y, z)) * r for x in (-1, 1) for y in (-1, 1)
                for z in (-1, 1)] if light else [instance.matrix_world @ Vector(c) for c in cornered(ob)])
        # A volume object within or overlapping others takes their media too, split by ray visibility where they differ
        GRIDS.clear()  # Else a refused export's still
        hidden = lambda x, ob: ob.hide_render and not (x.is_instance and x.parent.instance_type not in ('VERTS',
            'FACES') and not (x.parent.instance_type == 'COLLECTION' and ob.name in members(
            x.parent.instance_collection))) or not (x.is_instance or ob.show_instancer_for_render) and (
            ob.particle_systems or ob.instance_type in ('VERTS', 'FACES')) or not x.is_instance and ob.parent and \
            ob.parent.instance_type in ('VERTS', 'FACES')
        clouds = {i: (ob, x.matrix_world.copy(), informed(x, ob), instancer(x) if INSTANCER else None)
            for i, x in enumerate(depsgraph.object_instances) if (ob := x.object).type == 'VOLUME' and not hidden(x, ob)
            and x.matrix_world.determinant()} if bpy.data.volumes and not moved else {}
        now = self.at if shaded else scene.frame_current if frame is None else frame
        fogs_of = {k: fog_of(ob, mat, now, lattices) for k, (ob, mat, *_) in clouds.items()} if len(clouds) > 1 else {}
        filled_of = {}
        box_of = lambda k: filled_of.get(clouds[k][0].name) or filled_of.setdefault(clouds[k][0].name,
            filled_box(clouds[k][0], now, lattices))
        spheres = {k: sphered(k, clouds[k][1], box_of(k)) for k, fog in fogs_of.items() if fog}
        plans, nests = {}, {}
        def plan_group(boxes, rmask=None, vmask=0, pass_shad=True):  # Joins overlapping boxes and records host entries
            joined_of = joined_boxes(boxes)
            cut = {b[0] for group, _ in joined_of if len(group) > 1 for b in group}
            for group, whole in joined_of:
                names = [b[0] for b in group]
                outer = [b[0] for others, ob_box in joined_of if others is not group and box_holds(ob_box, whole)
                    for b in others]
                if rmask is None and not vmask and pass_shad and len(names + outer) == 1: continue
                host, all_names = names[0], names + outer
                if rmask is None and not vmask and pass_shad:
                    for name in names[1:]: plans[name] = []
                slot = host if not plans.get(host) else 2 ** 30 + len(nests)
                seen = ((False, pass_shad, vmask, 131072) if vmask or not pass_shad else None if rmask is None else (
                    bool(rmask & 1), bool(rmask & 2), sum(1024 << b for b in range(4) if not rmask >> (b + 2) & 1),
                    65536))
                spec = host, tuple(all_names[1:]), whole[2] if len(names) > 1 else None, frozenset(cut & set(
                    all_names)), seen
                plans.setdefault(host, []).append((slot, spec))
                nests[slot] = host, spec[1], spec[3], seen
        for comp in overlap_groups([*spheres.values()]):
            masks = {ray_mask(clouds[b[0]][0]) for b in comp}
            if len(masks) == 1:
                plan_group(comp)
                continue
            for b in comp: plans[b[0]] = []
            shad = {b[0] for b in comp if ray_mask(clouds[b[0]][0]) & 2}
            by_rays, by_veil, by_pass = {}, {}, {}
            for r in range(6):
                sub = tuple(b[0] for b in comp if ray_mask(clouds[b[0]][0]) >> r & 1)
                if sub: by_rays[sub] = by_rays.get(sub, 0) | 1 << r
            for sub, rmask in by_rays.items():
                veiled = veiled or (rmask & 60) != 60
                unseen = unseen or not (rmask & 1)
                plan_group([spheres[k] for k in sub], rmask)
            for b in range(4):
                diff = tuple(x[0] for x in comp if x[0] in shad and not ray_mask(clouds[x[0]][0]) >> (b + 2) & 1)
                if diff: by_veil[diff] = by_veil.get(diff, 0) | 1024 << b
                passed = tuple(x[0] for x in comp if x[0] not in shad and ray_mask(clouds[x[0]][0]) >> (b + 2) & 1)
                if passed: by_pass[passed] = by_pass.get(passed, 0) | 1024 << b
            for sub, vmask in by_veil.items(): plan_group([spheres[k] for k in sub], vmask=vmask)
            for sub, pmask in by_pass.items(): plan_group([spheres[k] for k in sub], vmask=15360 ^ pmask,
                pass_shad=False)
        if shaded and nests != self.nests: return self.start(depsgraph, keeping, frame)
        def expanded():  # Each instance once, or its volume's combined/split copies while the depsgraph instance lives
            for i, x in enumerate(x for instances in (depsgraph.object_instances, suns) for x in instances):
                if i in plans:
                    if holds: held(x, x.object)
                    for j, spec in plans[i]: yield j, x, spec
                else: yield i, x, None
        for i, instance, spec in expanded():
            ob = instance.object
            if ob.type == 'CURVES' or pathed(ob):  # Its strands: anew when it moved
                if moved and (ob.name in moved or instance.is_instance and instance.parent.name in moved):
                    if ~i not in self.slots or ob.name in bent: return self.start(depsgraph, keeping, frame)
                    record(~i, instance, ob, (0, self.slots[~i][1], STRANDS))  # Its transform and info alone
                    for column in columns: column.append(column[0])
                if not moved and not (ob.hide_render and not instance.is_instance): hair(i, instance, ob)
                if ob.type == 'CURVES':
                    holds and not (ob.hide_render and not instance.is_instance) and held(instance, ob)
                    continue
            # Hidden from renders as Blender's are: an object by its setting, though particles' and geometry nodes'
            # instances of it are kept, nested in collection instances too, whose members it isn't; an instancer of
            # particles, vertices or faces unless shown in renders; and the children a vertex or face instancer
            # instances, but as its instances. A curve's, text's, surface's or metaball's own entry: the mesh it
            # evaluates to follows as an instance. An area light that is a portal, which emits nothing
            if hidden(instance, ob) or ob.type not in {'MESH', 'LIGHT', 'VOLUME'} \
                or ob.type == 'LIGHT' and ob.data.type == 'AREA' and ob.data.cycles.is_portal:
                continue
            if holds and not (ob.type == 'LIGHT' and ob.data.type == 'SUN') and not spec: held(instance, ob)
            if moved and ob.name not in moved and not (instance.is_instance and instance.parent.name in moved): continue
            # One that moved as it is, its mesh in its object's space: its transform and info alone
            if moved and ob.type != 'LIGHT' and i in self.slots and i not in self.volumes and not {ob.name,
                    instance.is_instance and instance.parent.name} & bent and not data.get(getattr(ob.data, 'original',
                    None)):
                record(i, instance, ob, (0, self.slots[i][1], False))
                if i in self.meshed[5]: sheets[i] = around(instance, ob)
                for column in columns: column.append(column[0])
                continue
            host, outer, grow, cut, seen = spec if spec else (i, (), None, (), None)
            dyn_ob = animated_id(ob) or ob.type == 'VOLUME' and bool(getattr(ob.data, 'is_sequence', False))
            part = lambda k: cropped(fogs_of[k], *box_of(k), dyn_ob or animated_id(clouds[k][0])
                or clouds[k][0].type == 'VOLUME' and bool(getattr(clouds[k][0].data, 'is_sequence', False))) \
                if k in cut else fogs_of[k]
            summed = {'fogs': [part(host)] * bool(fogs_of.get(host)) + [fog_in(part(k), clouds[k],
                instance.matrix_world, dyn_ob) for k in outer]} if outer else {}
            if shaded and ob.type != 'LIGHT':  # Its rows alone, cut over its UVs as the last export's, of its grids
                SEALING['closed'], own = closed(ob, ob.data), (*spanned(ob, instance.matrix_world),
                    *((i, *outer) if outer else ()))
                if i in self.gridded:
                    if ob.type == 'VOLUME' and ob.data and ob.data.original in vol_shaded:
                        new_fluid = fluid(ob, own, self.at, lattices)
                        new_map = {name: new_fluid['read'](name) for name in self.gridded[i]
                            if name in new_fluid['names']}
                        if not same_grids(new_map, self.gridded[i], textures, replaced):
                            return self.start(depsgraph, keeping, frame)
                        for name, old_ch in self.gridded[i].items():
                            for old_g, new_g in zip(old_ch, new_map[name]):
                                if old_g not in replaced:
                                    first = textures.pop(old_g)[0]
                                    textures[new_g] = (first, new_g.size[0], new_g.size[1] | new_g.size[2] << 16,
                                        numpy.full(4, new_g.values.mean()))
                                    grid_tables.append((first, new_g))
                                    replaced[old_g] = new_g
                        gridded[i] = new_map
                        GRIDS.update({**new_fluid, **new_map, **summed})
                    else:
                        GRIDS.update({**fluid(ob, own, self.at, lattices), **self.gridded[i], **summed})
                for slot in slotted(ob):  # Of those the last export cut, not its linked duplicates'
                    if variant(slot.material) in rows and not GRIDS or (slot.material, own) in rows \
                        or (slot.material, own) not in self.cuts: continue
                    current.update(self.cuts[(slot.material, own)], made=[])
                    row = shaded_row(slot.material, ob.type == 'VOLUME' and own[1])
                    rows[(slot.material, own) if current['made'] or GRIDS or current['scales'] is None
                        else variant(slot.material)] = row
                held_bound = True  # Of a volume whose material was evaluated anew: the one it is piped with
                if i in self.limits and any(stale(slot.material) for x in (ob, *(clouds[k][0] for k in outer))
                        for slot in x.material_slots):
                    filled, boxes, alone, piped = self.limits[i]
                    now_bound = bounded([slotted(ob)[k].material for k in filled], boxes, instance.matrix_world,
                        alone, abs(int(piped[1][6])) if piped[1] is not None else None)
                    held_bound = holds_bound(now_bound, piped)
                    if not held_bound and same_majorant(now_bound, piped) and i in self.texspaces:
                        limits[i], rebounded[i], held_bound = (filled, boxes, alone, now_bound), (self.texspaces[i],
                            now_bound), True
                current.clear(), GRIDS.clear()
                if not held_bound: return self.start(depsgraph, keeping, frame)
                continue
            key = ob.type != 'LIGHT' and not moved and (ob.data and ob.data.as_pointer(), ob.visible_camera,
                ob.visible_shadow, veil(ob), tuple(slot.material for slot in ob.material_slots), *outer)
            if key in entries:  # Another instance of a mesh, or another object linking it, with the same materials:
                # its mesh and materials piped once
                record(i, instance, ob, entries[key])
                if key in clear: sheets[i] = around(instance, ob)
                continue
            if ob.type == 'VOLUME':  # The box it is filled in, as boxed() makes it
                sides = grow if grow is not None else filled_box(ob, now, lattices)
                sealing, (co, vertex, loops, index, normal, uv, tangent, color, orco, space) = False, boxed(ob, *sides)
            elif ob.type != 'LIGHT':  # Per corner of its triangles: index, vertex, normal (smooth, sharp or custom), UV
                mesh = ob.to_mesh()
                sealing = closed(ob, mesh)  # Read while the evaluated mesh lives
                # Generated coordinates of the undeformed mesh, through the orco layer Cycles reads, which the mesh
                # loses when triangulated; of a mesh its modifiers only deform, the same vertices in the same order,
                # its original's, which a depsgraph evaluated for no render, as the viewport's first, holds no such layer
                # of; of others, which make vertices of their own, that layer, if any
                rest = ob.original.data if ob.original.type == 'MESH' and len(ob.original.data.vertices) \
                    == len(mesh.vertices) else mesh
                orco = numpy.empty(3 * len(mesh.vertices), 'f')
                rest.vertices.foreach_get('co' if rest is not mesh else 'undeformed_co', orco)
                orco = (orco.reshape(-1, 3) - rest.texspace_location) / (2 * numpy.array(rest.texspace_size)) + 0.5
                space = numpy.array(rest.texspace_location), numpy.array(rest.texspace_size)  # Read while it lives
                totals = numpy.empty(len(mesh.polygons), 'i')  # Corners per face, by their firsts, read at once
                mesh.polygons.foreach_get('loop_start', totals)
                totals = numpy.diff(totals, append=len(mesh.loops))
                if (totals > 4).any():
                    bm = bmesh.new()
                    bm.from_mesh(mesh)
                    # By the mesh's own fill, which Cycles triangulates n-gons by, without BMesh's beautify
                    bmesh.ops.triangulate(bm, faces=[face for face in bm.faces if len(face.verts) > 4],
                        ngon_method='EAR_CLIP')
                    bm.to_mesh(mesh)
                    bm.free()
                loops, index = (numpy.empty(n * len(mesh.loop_triangles), 'i') for n in (3, 1))
                co, vertex = numpy.empty(3 * len(mesh.vertices), 'f'), numpy.empty(len(mesh.loops), 'i')
                normal, uv = numpy.empty(3 * len(mesh.loops), 'f'), numpy.zeros(2 * len(mesh.loops), 'f')
                if (totals == 3).all(): loops = numpy.arange(len(loops), dtype='i')  # As Blender's, whose read is slow
                else: mesh.loop_triangles.foreach_get('loops', loops)
                mesh.loop_triangle_polygons.foreach_get('value', index)  # Each triangle's face, then its material index
                faces = numpy.zeros(len(mesh.polygons), 'i')
                if 'material_index' in mesh.attributes:
                    mesh.attributes['material_index'].data.foreach_get('value', faces)
                polygon, index = index, faces[index]
                mesh.vertices.foreach_get('co', co)
                if len(vertex): mesh.attributes['.corner_vert'].data.foreach_get('value', vertex)  # None without faces
                mesh.corner_normals.foreach_get('vector', normal)
                # Corners without a normal, a sliver's: their face normal, from their triangle's corners: no renderer
                # reads a zero one
                none = (normal[::3] == 0) & (normal[1::3] == 0) & (normal[2::3] == 0)
                zero = numpy.flatnonzero(none[loops])
                p = co.reshape(-1, 3)[vertex[loops.reshape(-1, 3)[zero // 3]]]
                face = numpy.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
                norms = numpy.linalg.norm(face, axis=1, keepdims=True)  # Zero-area faces fall back to +Z, not NaN
                normal.reshape(-1, 3)[loops[zero]] = numpy.where(norms > 0, face / numpy.where(norms > 0, norms, 1),
                    (0, 0, 1))
                render = next((layer for layer in mesh.uv_layers if layer.active_render), None)  # As Cycles renders
                if render: render.uv.foreach_get('vector', uv)
                others = {name: (layer.domain, fours(layer)) for name in {name for slot in slotted(ob)
                    for name, *_ in carrying(slot.material)[1]} if sized(layer := mesh.attributes.get(name))}
                reading = any(map(reads_tangent, (slot.material for slot in slotted(ob))))  # Else no tangents
                if reading and not render:  # Cycles makes default tangents from spherical coordinates of the positions
                    p = co.reshape(-1, 3)[vertex]
                    lengths = numpy.linalg.norm(p, axis=1)
                    sphere = numpy.column_stack((numpy.where(numpy.any(p[:, :2], axis=1),
                        0.5 - numpy.arctan2(p[:, 0], p[:, 1]) / (2 * math.pi), 0), numpy.where(lengths > 0,
                        1 - numpy.arccos(numpy.clip(p[:, 2] / numpy.maximum(lengths, 1e-30), -1, 1)) / math.pi, 0)))
                    (render := mesh.uv_layers.new()).uv.foreach_set('vector', sphere.ravel())
                tangent = numpy.zeros((len(loops) // 3, 3, 4), 'f')  # Read by none of its materials: zero
                if reading:  # Its MikkTSpace tangents, read by its shading
                    def tangents(name):  # Along the map of the name
                        if mesh.polygons: mesh.calc_tangents(uvmap=name)  # Of faces, which curves without a bevel lack
                        tangent, sign = numpy.empty(3 * len(mesh.loops), 'f'), numpy.empty(len(mesh.loops), 'f')
                        mesh.loops.foreach_get('tangent', tangent)
                        mesh.loops.foreach_get('bitangent_sign', sign)
                        return numpy.column_stack((tangent.reshape(-1, 3), sign))[loops].reshape(-1, 3, 4)
                    tangent = tangents(render.name)  # The UVs exported, but where a slot's normal or tangent map names another
                    for k, slot in enumerate(slotted(ob)):
                        if not (index == k).any(): continue
                        maps = list(dict.fromkeys(m or render.name for m in tangent_maps(slot.material)))
                        name = next((m for m in maps if m in mesh.uv_layers), render.name)
                        if len(maps) > 1:
                            SKIPPED[f"multiple tangent UV maps of '{slot.material.name}' ({', '.join(maps)}; using '{name}')"] = True
                        if name != render.name: tangent[index == k] = tangents(name)[index == k]
                color = numpy.zeros((len(loops), 4), 'f')
                if (layer := mesh.color_attributes.render_color_index) >= 0:
                    attribute = mesh.color_attributes[layer]
                    values = numpy.empty((len(attribute.data), 4), 'f')
                    attribute.data.foreach_get('color', values.ravel())
                    color = values[vertex[loops] if attribute.domain == 'POINT' else loops]
                ob.to_mesh_clear()
            if ob.type != 'LIGHT':
                filled = numpy.flatnonzero(numpy.isin(index, [k for k, slot in enumerate(slotted(ob)) if ob.type
                    == 'VOLUME' or slot.material and (out := slot.material.node_tree.get_output_node('CYCLES'))
                    and out.inputs['Volume'].is_linked]))
                if filled.size and instance.matrix_world.is_negative:  # In world space: its faces' corners turned round
                    loops, tangent = loops.reshape(-1, 3)[:, ::-1].ravel(), tangent[:, ::-1]
                    color = color.reshape(-1, 3, 4)[:, ::-1].reshape(-1, 4)
                corner = vertex[loops]  # Rows of three gathered by take(), several times as fast as by an index
                point = co.reshape(-1, 3).take(corner, 0).reshape(-1, 3, 3)
                normal = normal.reshape(-1, 3).take(loops, 0)
                if filled.size:
                    positions = transformed(co, instance.matrix_world)
                    normals = turned(normal, instance.matrix_world)
                    volumes[i] = BVHTree.FromPolygons(positions.tolist(), corner.reshape(-1, 3).tolist(),
                        all_triangles=True), int(filled[0])
                    positions = positions.take(corner, 0).reshape(-1, 3, 3)
                uv = uv.reshape(-1, 2).take(loops, 0).reshape(-1, 3, 2)
                orco = orco.take(corner, 0).reshape(-1, 3, 3)
                color = color.reshape(-1, 3, 4)
                numbers = [*uv.reshape(-1, 2).T, *color.reshape(-1, 4).T]  # The six of each corner
                for k, slot in enumerate(slotted(ob)) if ob.type != 'VOLUME' else ():
                    if not (carries := carrying(slot.material)[1]): continue
                    own = slice(None) if (index == k).all() else numpy.repeat(index == k, 3).nonzero()[0]  # Its corners
                    for name, part, at in carries:
                        domain, full = others.get(name, ('', None))
                        if domain: full = full.take((corner if domain == 'POINT' else loops if domain == 'CORNER' else
                            numpy.repeat(polygon, 3))[own], 0)
                        for c, n in zip([3] if part else range(3), at):
                            numbers[n][own] = part == 1 if full is None else full[:, c]
                SEALING['closed'] = sealing
                GRIDS.clear()
                own = *spanned(ob, instance.matrix_world), *((i, *outer) if outer else ())
                GRIDS.update({**fluid(ob, own, now, lattices), **summed})
                for slot in slotted(ob):  # Of a material with units baked over this object's UVs or filling a
                    # domain's grids, its own row
                    if variant(slot.material) in rows and not (GRIDS and (slot.material or ob.type == 'VOLUME')) \
                            or (slot.material, own) in rows:
                        continue
                    mask = numpy.isin(index, [k for k, other in enumerate(slotted(ob))
                        if other.material == slot.material])
                    t = uv[mask]
                    flat = numpy.abs((t[:, 1, 0] - t[:, 0, 0]) * (t[:, 2, 1] - t[:, 0, 1]) - (t[:, 1, 1] - t[:, 0, 1])
                        * (t[:, 2, 0] - t[:, 0, 0])).sum() / 2
                    # Nothing over them where a color or another attribute, no UV map, takes their numbers
                    laid = all(at == [0, 1] or at[0] > 1 for *_, at in carrying(slot.material)[1])
                    current.update(triangles=sum(slot[1] for slot in slots) + numpy.nonzero(mask)[0], uv=t, made=[],
                        scales=laid and not trivial(slot.material) and {'UV': 1, **(not moved and 0 < flat <= 1
                        and 0 <= t.min() and t.max() <= 1 and {'GENERATED': stretch(orco[mask], t)} or {})}
                        if math.isfinite(flat) else None)  # Live over UVs of inf or NaN, by a row its own
                    cuts[(slot.material, own)] = dict(current)
                    row = shaded_row(slot.material, ob.type == 'VOLUME' and own[1])
                    rows[(slot.material, own) if current['made'] or GRIDS or current['scales'] is None
                        else variant(slot.material)] = row
                current.clear()
                if GRIDS: gridded[i] = {name: GRIDS[name] for name in GRIDS['names'] if name in GRIDS}
                shades = [rows.get((slot.material, own), rows.get(variant(slot.material)))
                    for slot in slotted(ob)] or [rows[None]]
            if ob.type == 'LIGHT':  # Lights shine down -z
                light = ob.data
                # A sphere's radius, unscaled as Cycles', else an area light's half axes, x and y, in the world, its
                # front facing -(a x b), and the area of either; a sun's sphere SUN_FAR away along +z, never
                # as large: at 180 degrees rounding would take the scene into it, all around lit
                radius = SUN_FAR * min(math.sin(max(light.angle, SUN_MIN_ANGLE) / 2), 1 - 1e-6) if light.type == 'SUN' \
                    else max(light.shadow_soft_size, 0.01) * (light.type != 'AREA')
                size = (light.size, light.size_y if light.shape in {'RECTANGLE', 'ELLIPSE'} else light.size) \
                    if light.type == 'AREA' else (0, 0)
                a, b = (numpy.array(instance.matrix_world.to_3x3().col[k]) * size[k] / 2 for k in (0, 1))
                b *= math.copysign(1, instance.matrix_world.determinant())
                z = numpy.array(instance.matrix_world.to_3x3().col[2].normalized())
                face = numpy.cross(a, b)  # Its normal, tilted off z where it is sheared
                tilt = math.atan2(numpy.linalg.norm(numpy.cross(face, z)), numpy.dot(face, z))
                ellipse = light.type == 'AREA' and light.shape in {'DISK', 'ELLIPSE'}
                # Soft falloff: a point or spot light's disk facing the point lit, as Cycles', flagged as an ellipse is
                soft = light.type in {'POINT', 'SPOT'} and light.use_soft_falloff
                area = 4 * math.pi * radius ** 2 or numpy.linalg.norm(face) * (math.pi if ellipse else 4)
                # Sun irradiance, else watts, by the exposure; unless normalized, by Cycles' area of the light as well:
                # a sphere's, 4 of a point; a sun's of its angle, 1 of a parallel one; the area light's
                radiance = light.energy * 2 ** light.exposure \
                    * (1 / (math.pi * math.sin(max(light.angle, SUN_MIN_ANGLE) / 2) ** 2) if light.type == 'SUN'
                    else 1 / math.pi / area)
                if not light.normalize:
                    radiance *= area if light.type == 'AREA' else (math.pi * math.sin(light.angle / 2) ** 2 or 1) \
                        if light.type == 'SUN' else 4 * math.pi * light.shadow_soft_size ** 2 or 4
                dyn_light = not isinstance(light, types.SimpleNamespace) and (animated_id(light) or animated_id(ob))
                wrap_l = (lambda v: ('ANIMATED', v)) if dyn_light else (lambda v: v)
                emission = wrap_l(radiance * numpy.array(light.color)
                    * (numpy.array(light.temperature_color) if light.use_temperature else 1))
                if light.use_nodes and light.node_tree and known(light.node_tree) and (out :=
                    light.node_tree.get_output_node('CYCLES')):  # By its nodes, as Cycles', unless one is unknown
                    emission = 'MULTIPLY', emission, (endless if light.type == 'SUN' else resolve)(
                        out.inputs['Surface'])[4]
                # Its nodes' transforms between object and world and the place on it by its matrix, and its object's
                # info, which its program holds as constants; a ball of no radius takes its ray's direction for a normal
                asked = {e[0] if e[0] != 'TRANSFORM' or e[2] < 6 else '' for e in walked([emission])}
                axial = asked & {'OBJECT_INFO', 'TRANSFORM', 'UV', 'OBJECT', 'GENERATED', 'NORMAL', 'INSTANCER'}
                place = lamp_place(light, instance.matrix_world, not soft and light.shadow_soft_size) if axial else {}
                info = numpy.array(informed(instance, ob))
                info = info[:3], info[3:6], info[6], info[7], 0, info[8]  # By output; no material's pass index
                emission = mapped(axed(emission, instance.matrix_world, {}),
                    lambda e: info[int(e[1])] if e[0] == 'OBJECT_INFO' else instancer(instance)[e[1] // 2][
                    3 * (e[1] % 2):][:3] if e[0] == 'INSTANCER' else place.get(e[0]), {})
                if isinstance(light, types.SimpleNamespace):  # A sky's sun, through the world's emission
                    emission = 'MULTIPLY', emission, moved_to(light.emission, ('MULTIPLY', ('INCOMING',), -1), {},
                        'POSITION')  # Whose position is the direction toward it
                pointed = pointed or any(e[0] in PLACED for e in walked([emission]))
                shaped, unshaped = 1, emission
                # Spot cone and area spread on the direction emitted, as Cycles'
                if light.type == 'SPOT':
                    local = vector(*(('DOT_PRODUCT', ('INCOMING',), wrap_l(numpy.array(row)))
                        for row in instance.matrix_world.inverted().to_3x3()))
                    cosine, edge = ('DOT_PRODUCT', normalize(local), -numpy.eye(3)[2]), math.cos(light.spot_size / 2)
                    shaped = 'LESS_THAN', wrap_l(edge), cosine
                    if light.spot_blend:
                        t = clamp(('MULTIPLY', ('SUBTRACT', cosine, wrap_l(edge)),
                            wrap_l(1 / ((1 - edge) * light.spot_blend))))
                        shaped = eased(t)
                if light.type == 'AREA' and light.spread < math.pi:
                    cosine = 'DOT_PRODUCT', ('INCOMING',), wrap_l(-z)
                    half = (light.spread or SPREAD_ZERO) / 2
                    tangent = 'DIVIDE', length(('CROSS_PRODUCT', ('INCOMING',), wrap_l(-z))), cosine
                    # None behind the light or along its plane, where the tangent turns negative
                    shaped = 'MULTIPLY', ('MAXIMUM', ('MULTIPLY', ('SUBTRACT', wrap_l(math.tan(half)), tangent),
                        wrap_l(1 / (math.tan(half) - half) if half > 0.05 else 3 / half ** 3)), 0), shaped
                    # A sheared one's face isn't across its axis and shows behind it too, where the tangent is negative
                    if tilt > 1e-5: shaped = 'MULTIPLY', ('LESS_THAN', 0, cosine), shaped
                # None past its limit of bounces: its light samples ask it at the depth of the ray after their surface
                last = None if isinstance(light, types.SimpleNamespace) else limit(light)
                if last is not None: shaped = 'MULTIPLY', ('LESS_THAN', LIGHT_DEPTH, last + 1.5), shaped
                if isinstance(shaped, tuple): emission = 'MULTIPLY', emission, shaped
                # Its rows, its power that of its emission unshaped a unit away, as a hint takes
                # it, and its cone along -z, an area light's sin^2 of the angle about its face's normal it shines within,
                # its half spread and the face's tilt off its axis, and its emission; moved, its rows alone, but a spot's
                # or a shaped area light's, whose program holds its axis: its steps too
                name = ob.name_full, *instance.persistent_id
                if moved and (light.type == 'SPOT' or light.type == 'AREA' and light.spread < math.pi or axial
                        or light.type == 'AREA' and light.normalize and name in self.named and not math.isclose(
                        numpy.linalg.norm(face), numpy.linalg.norm(numpy.cross(*(row[:3] for row in
                        self.lights[4 * self.named.index(name) + 1:][:2]))), rel_tol=1e-6)):  # Scaled: another radiance
                    swung.append(types.SimpleNamespace(id=light, is_updated_geometry=False,
                        is_updated_transform=False))
                lights += [(*(SUN_FAR * z if light.type == 'SUN' else instance.matrix_world.translation), radius),
                    (*a, ellipse or soft), (*b, math.pi * lamp_power(unanimated(unshaped),
                    1e-3 * radiance * sum(light.color)) * area),
                    (*-z, spot_cone(instance.matrix_world, light.spot_size) if light.type == 'SPOT' else math.sin(min(
                        (light.spread or SPREAD_ZERO) / 2 + tilt, math.pi / 2)) ** 2 if light.type == 'AREA' else -1)]
                named.append(name)
                if not moved:
                    lit.append(tabled([program([*BLACK[:4], emission, *BLACK[5:]])], ob))
                    if last is not None: lit[-1][:, 3] += last + 1 << 15  # Which bidirectional tracing reads there
                continue
            passes = numpy.array([slot.material and slot.material.pass_index or 0 for slot in ob.material_slots] or [0])
            world = i in volumes  # In world space: filling a volume, kept apart
            entry = (sum(map(len, columns[0])), len(index), world)
            # Triangles, normals turned as the faces turn (by the renderer for those in object space), a material of its
            # row each
            for column, array in zip(columns, (positions if world else point, (normals if world else
                normal).reshape(-1, 3, 3), orco, point, uv, color, tangent,
                passes[numpy.minimum(index, len(passes) - 1)])): column.append(array)
            alone = [ob.type == 'VOLUME' or not ((out := slot.material and slot.material.node_tree.get_output_node(
                'CYCLES')) and out.inputs['Surface'].is_linked) for slot in slotted(ob)] or [ob.type == 'VOLUME']
            materials.append(tabled(shades, ob, i in volumes and not (ob.visible_shadow if seen is None else seen[1]),
                seen)[index])
            if veil(ob) and ob.type == 'MESH' and not closed(ob, ob.data): materials[-1][:, 3] += 16384  # Bit 14: open
            stops = [int(row[2]) & 1 for row in shades]
            leaks.append(not ob.visible_shadow or any(int(row[2]) & 512 for row in shades))
            if all(stops) and not leaks[-1] and not all(int(row[2]) & 128 for row in shades):
                clear.add(key), sheets.update({i: around(instance, ob)})
            if i in volumes:  # A volume alone, no surface bounding it: bit 16, its faces the walk's second slot's alone
                materials[-1][:, 3] += numpy.array([16 * a + 262144 * (a and not s) for a, s in zip(alone, stops)])[
                    numpy.minimum(index, len(alone) - 1)]  # Bits unset as yet
                lone.update((i,) * all(alone)), blocks.update({i: materials[-1]})
                low, high = extent(positions)
                mask = ray_mask(ob) if seen is None else 0 if seen[3] & 131072 else seen[0] | seen[1] << 1 | (
                    15 & ~(seen[2] // 1024)) << 2
                centers[i] = (low + high) / 2, ob.type == 'VOLUME', float(numpy.prod(high - low)), mask
                # Of one a surface bounds, its inner shell's faces, bit 32, by material slot: past most of 32 of the
                # slot's faces, every axis meets the same mesh again (a cavity it encloses), which leaving through them
                # enters, none; its other faces enter the medium enclosing it. Judged per slot by majority: a slot
                # covering both shells takes its majority's side, its other faces entering the wrong medium
                if not all(alone): materials[-1][:, 3] += 32 * shelled(volumes[i][0], positions, index)
            if key and not world: entries[key] = entry  # Not under an update, which pipes each mesh moved
            media = ((0,) * 6, 0)
            if i in volumes:  # Its volumes' bound inside its points: in the world, its object and their generated
                # points
                inside = extent(co.reshape(-1, 3))
                spaced = [(k - space[0]) / (2 * space[1]) + 0.5 for k in inside]
                boxes = {'POSITION': (low, high), 'OBJECT': inside, 'GENERATED': (numpy.minimum(*spaced),
                    numpy.maximum(*spaced))}
                filled = [k for k in sorted(set(index.tolist())) if k < len(slotted(ob))
                    and (slotted(ob)[k].material or ob.type == 'VOLUME')]
                filling = [slotted(ob)[k].material for k in filled]
                prev = self.limits.get(i) if moved else None
                kind, cells = bounded(filling, boxes, instance.matrix_world, all(alone),
                    abs(int(prev[3][1][6])) if prev and prev[3][1] is not None else None)
                limits[i], texspaces[i] = (filled, boxes, all(alone), (kind, cells)), (*space[0], *space[1])
                media = texspaces[i], kind
                if cells is not None: media = *media, sum(map(len, majorants))
                if cells is not None: majorants.append(cells)
                if kind: varying.add(i)
                fogs[i] = low, high, sealing and all(stops) and not any(alone), [*map(media_key, filling)]
            GRIDS.clear()
            record(i, instance, ob, entry, media, seen)
        if holds and not corners: corners.append(Vector())  # The world's volume alone: a box about the origin
        # Of the box, the extent of what it holds but the camera's near plane's center, and its own (both before its
        # margin): a camera that moves that center within the first leaves the box as it is
        extents = None
        if holds and not shaded:
            rest = numpy.reshape(corners[bool(near):], (-1, 3))
            extents = numpy.min(rest, 0, initial=numpy.inf), numpy.max(rest, 0, initial=-numpy.inf), \
                numpy.min(corners, 0), numpy.max(corners, 0)
        resized = False  # Whether a value moved the walls of the box of a constant fog, which go before the steps
        if box:  # A margin past all it holds, out to where its fog ends, which another extinction moves; a value may
            # turn its medium's kind too, from constant to emitting
            if shaded and not self.held: return self.start(depsgraph, keeping, frame)  # None as exported
            rows[box], (low, high) = shaded_row(box), (extents or self.held)[2:]
            margin = BOX_MARGIN * max(numpy.linalg.norm(high - low), 1)
            low, high = fog_box(thinned, low - margin, high + margin)
            boxes = dict.fromkeys(('POSITION', 'OBJECT', 'GENERATED'), (low, high))
            kind, cells = self.fog[1] if shaded and not stale(scene.world) else bounded([box], boxes,
                Matrix.Identity(4), count=abs(int(self.fog[1][1][6])) if shaded and self.fog[1][1] is not None else None)
            resized = shaded and self.fog[0] != (*low, *high)
            held_fog = self.fog[1] if shaded else (kind, cells)
            if resized and kind: return self.start(depsgraph, keeping, frame)
            if shaded and not holds_bound((kind, cells), self.fog[1]):
                if not same_majorant((kind, cells), self.fog[1]) or -2 ** 31 not in self.slots:
                    return self.start(depsgraph, keeping, frame)
                rebounded[-2 ** 31], held_fog = ((0.5,) * 6, (kind, cells)), (kind, cells)
            self.fog = (*low, *high), held_fog
        if box and (resized or not shaded):  # Its triangles in the world, generated points over it
            cube = bmesh.new()
            bmesh.ops.create_cube(cube, size=1, matrix=Matrix.LocRotScale(Vector((low + high) / 2), None,
                Vector(high - low)))
            bmesh.ops.triangulate(cube, faces=cube.faces[:])
            cube.normal_update()
            positions = numpy.array([[vertex.co for vertex in face.verts] for face in cube.faces], 'f')
            normals = numpy.array([[face.normal] * 3 for face in cube.faces], 'f')
            cube.free()
            # Varying or emitting, tracked by its majorant cells as an object's; its generated points then the world's
            # own, as Blender's, and it the parent of the volumes in it, which leaving them enters
            i = -2 ** 31  # Apart from the objects' indices and their strands'
            media = (*(low + high) / 2, *(high - low) / 2), kind
            if kind:
                media, centers[i] = ((0.5,) * 6, kind, *(sum(map(len, majorants)),) * (kind > 0)), ((low + high) / 2,
                    False, numpy.inf, 63)
                varying.add(i), kind > 0 and majorants.append(cells)
            entry, index = (sum(map(len, columns[0])), len(positions), True), numpy.zeros(len(positions), 'i')
            for column, array in zip(columns, (positions, normals, positions if kind else (positions - low) / (high
                - low), positions, *(numpy.zeros((len(positions), 3, n), 'f') for n in (2, 4, 4)), index)):
                column.append(array)
            ob = types.SimpleNamespace(name=box.name, type='MESH', visible_camera=True, visible_shadow=True,
                color=(1, 1, 1, 1), pass_index=0, material_slots=[types.SimpleNamespace(material=box)])
            if not shaded: materials.append(tabled([rows[box]], ob)[index])
            volumes[i] = BVHTree.FromPolygons(positions.reshape(-1, 3).tolist(),
                numpy.arange(len(positions) * 3).reshape(-1, 3).tolist()), 0
            record(i, types.SimpleNamespace(is_instance=False, matrix_world=Matrix.Identity(4)), ob, entry, media)
        # Update on stdin: slot count; per slot its first triangle and triangle count, then its arrays as in a scene, its
        # object's info and its transform's rows and adjugate; then the lamps moved: their count, each its number, rows
        def pipe(moves, bounds=()):
            self.volumes.update(volumes), self.limits.update(limits), self.texspaces.update(texspaces)
            faced = [k for k, slot in enumerate(slots) if slot[1]]  # One without triangles has the next one's number
            self.requests.writelines((struct.pack('<2I', UPDATE, len(faced)), *(array for k in faced for array in (
                struct.pack('<2I', self.slots[slots[k][0]][0], len(columns[0][k + 1])),
                *(column[k + 1].astype('f') for column in columns[:8]), instances[k][3][21:40].astype('f'),
                instances[k][3][:21].astype('f'))), struct.pack('<I', len(moves)),
                *(struct.pack('<I', j) + numpy.array(rows, 'f').tobytes() for j, rows in moves.items()),
                struct.pack('<I', len(bounds)), *(part for i, space, (kind, cells) in bounds for part in (
                struct.pack('<I7fI', self.slots[i][0], *space, kind, 0 if cells is None else len(cells)),
                *([] if cells is None else [cells.astype('f')])))))
        if moved:
            # Majorants update in place while sign class and cell count stay the same; anything else exports anew
            moved_ids = {i for i, *_ in slots}
            nested_ids = {k for slot, (host, outer, *_) in self.nests.items() for k in (slot, host, *outer)}
            if moved_ids & nested_ids: return self.start(depsgraph, keeping, frame)
            if bpy.data.volumes and volumes:
                vol_obs = [(i, ob, x.matrix_world.copy()) for i, x in enumerate(depsgraph.object_instances)
                    if (ob := x.object).type == 'VOLUME' and not hidden(x, ob) and x.matrix_world.determinant()]
                if len(vol_obs) > 1 and any(k in moved_ids for k, *_ in vol_obs) and any(len(comp) > 1 and any(
                        b[0] in moved_ids for b in comp) for comp in overlap_groups([sphered(k, mat,
                        filled_box(ob, now, lattices)) for k, ob, mat in vol_obs])):
                    return self.start(depsgraph, keeping, frame)
            changed_vols = varying | (self.varying & moved_ids) | {i for i in limits
                if limits[i][3][1] is not None}
            if not all(i in self.limits and i in limits and same_majorant(limits[i][3], self.limits[i][3])
                    for i in changed_vols) or not all(same_grids(new_map, self.gridded.get(i), self.shape[2],
                    values=i not in vol_insts) for i, new_map in gridded.items()) or not all(self.slots.get(i, ())[1:]
                    == (count, key) for i, count, key in slots) or holds and not all(map(numpy.array_equal, extents[2:],
                    self.held[2:])):  # Or the world's box is another
                return self.start(depsgraph, keeping, frame)
            if not set(named) <= set(self.named): return self.start(depsgraph, keeping, frame)  # A new lamp
            if volumes:  # Nor which volume holds which: anew where one that moved changes it
                stood = self.stood[0] - centers.keys() | lone, {**self.stood[1], **centers}
                if standing(*stood, {**self.volumes, **volumes}) != (self.alone, self.parents):
                    return self.start(depsgraph, keeping, frame)
                self.stood = stood
            moves = {self.named.index(key): lights[4 * k:4 * k + 4] for k, key in enumerate(named)}  # By number
            pipe(moves, [(i, texspaces[i], limits[i][3]) for i in limits if limits[i][3][0] != 0
                or limits[i][3][1] is not None])
            for j, rows in moves.items(): self.lights[4 * j:4 * j + 4] = rows
            self.visible, self.held = visible, extents
            if not self.meshed[3] and (fogs or sheets):  # The mark of fog that samples the sky, which steps hold
                was = shaded_fog(*self.meshed[4:])
                self.meshed[4].update(fogs), self.meshed[5].update(sheets)
                if scene.world and shaded_fog(*self.meshed[4:]) != was: swung.append(types.SimpleNamespace(
                    id=scene.world, is_updated_geometry=False, is_updated_transform=False))
            if vol_ok and gridded:
                swung.extend(types.SimpleNamespace(id=u.id, is_updated_geometry=False, is_updated_transform=False)
                    for u in vol_updates)
            if retags or swung: self.start(telling(depsgraph, [*retags, *swung]), keeping, frame)
            return
        if shaded and lights != self.lights: return self.start(depsgraph, keeping, frame)  # Lights anew
        surface = endless(output.inputs['Surface']) if output else BLACK
        # The grid the world bakes over: its largest Environment Texture's, else 1024 x 512; none where its emission is
        # the same every way or its light is not sampled
        sizes = [tuple(node.image.size) for node in map(sequenced, (node for node in output.id_data.nodes if
            node.type == 'TEX_ENVIRONMENT')) if node.image and node.image.size[0]] if output else []
        grid = max(sizes, key=lambda size: size[0] * size[1], default=(1024, 512)) if output and \
            scene.world.flex_sample_light and isinstance(fold(surface)[4], tuple) else (0, 0)
        last = scene.world and limit(scene.world)
        if last is not None:  # As a lamp's, its light none past its limit of bounces, seen from the first surface at 2
            surface = (*surface[:4], ('MULTIPLY', surface[4], ('LESS_THAN', LIGHT_DEPTH, last + 2.5)),
                *surface[5:])
        world_path = (grid[0] or last is not None) and any(marks(x, 'LIGHT_PATH') for x in surface)  # Its sky samples
        # asked per lobe, and by a light path at its own depth
        world = program(surface)
        materials += [[(*world[:2], 0, last + 1 << 15 if last is not None else 0, world[1])], *lit]
        self.lensing = program(lensed(viewer, *resolution, aspect))[1] if custom else 0  # The custom camera's, run per sample
        marked = lambda bit, rows=rows.values(): any(int(row[2]) & bit for row in rows)
        casting = marked(CASTER) and manifold != 0
        for key, row in rows.items() if manifold else ():
            if int(row[2]) & BENT and (material := key[0] if isinstance(key, tuple) else key):
                SKIPPED[f"High Fidelity Caustics of '{material.name}' (path traced, for its bent normal)"] = True
        shape = [op[0] for op in ops + aside[0]], [(row[1], row[2], row[0] > 0, *row[3:]) for row in rows.values()], \
            textures
        self.rays = any(op[0] & CODE == CODES['LIGHT_PATH'] and push[1] not in (SHADOW_RAY, LIMITED)  # Past Is Shadow Ray
            for steps in [ops + aside[0]] for push, op in zip(steps, steps[1:]))
        self.framed = any(op[0] & CODE in (CODES['WINDOW'], CODES['FOOTPRINT']) for op in ops + aside[0])  # By its frame
        if not shaded:  # The texels the materials' programs read first, then those only bakes read, flagged in bit 30;
            starts = numpy.cumsum([0, *map(len, texels)])[:-1] // 4  # the images they read apart, by their index,
            read = {texel for code, texel, _, height in ops if NAMES[code & CODE] in (*READS, 'GRID', 'IES')  # in 31
                and not height >> 28 & 1}
            image = {entry[0]: entry[1:3] for key, entry in textures.items() if isinstance(key, tuple)}  # Width, height
            apart = [1 if k > 0 and first not in read else 2 if first in image and len(entry) else 0  # An empty entry
                for k, (first, entry) in enumerate(zip(starts, texels))]  # shares its first with the next: no image
            def compact(pixels):  # A float image's texture in the smallest format exact for it, or that its read
                parts = chunks(len(pixels))  # rounds to within an ulp: 16-bit UNORM where Blender read k * (1 / 65535),
                for form, scale, texels in ((3, numpy.float32(65535), numpy.empty(len(pixels), 'u2')),  # its hardware
                        (2, numpy.float32(1), numpy.empty(len(pixels), numpy.float16))):  # read the correctly rounded
                    # k / 65535; halves where exact. Its parts in threads, once the first is: each of its own format, as
                    # some still run on when one was not exact
                    def exact(s, form=form, scale=scale, texels=texels):
                        texels[s] = numpy.rint(pixels[s] * scale) if form == 3 else pixels[s]
                        return numpy.array_equal(texels[s] * (1 / scale), pixels[s])
                    if all(map(exact, parts[:1])) and all(pool.map(exact, parts[1:])): return texels, form
                return pixels, 0
            # Filtered in hardware, 16-bit UNORM errs by up to half its ulp and halves round to halves, which a Bump's
            # differences magnify: the images it differentiates keep floats
            derived = {entry[0] for key, entry in textures.items() if isinstance(key, tuple) and key[0] in derived}
            formats = {first: compact(entry) for first, entry, side in zip(starts, texels, apart)  # Bits 26 and 27: 2
                if side == 2 and not image[first][1] >> 26 & 1 and first not in derived}  # halves, 3 16-bit UNORM
            form = lambda first: formats[first][1] << 26 if first in formats else 0
            chained = {texel for code, texel, width, _ in ops if NAMES[code & CODE] in ('IMAGE_LINEAR', 'ALPHA_LINEAR')
                and width >> 20 != 2048}  # Read by a ray's cone at some level: a mip chain, flagged in bit 31 of width
            dyn_grids = {texel for code, texel, _, _ in ops if code & DYNAMIC and NAMES[code & CODE] == 'GRID'}
            at, counts = {}, [0, 0, 0]
            order = sorted(range(len(texels)), key=lambda k: apart[k] == 0 and len(texels[k]) > 0
                and starts[k] in dyn_grids)
            for k in order:
                first, entry, side = starts[k], texels[k], apart[k]
                at[first], counts[side] = (counts[side], side), counts[side] + (len(entry) // 4 if side < 2 else 1)
            def relocated(ops):  # Of their reads' and tiles' firsts, those piped apart flagged
                return [(code, at[texel][0], width, height | at[texel][1] << 30 | form(texel))
                    if (code == 0 or NAMES[code & CODE] in (*READS, 'GRID', 'IES')) and not height >> 28 & 1
                    else (code, texel, width, height)
                    for code, texel, width, height in ops]
            ops[:], aside[0][:] = relocated(ops), relocated(aside[0])
            placed = [(at[tile][0], key, unit, (hint, relocated(steps)), *rest)
                for tile, key, unit, (hint, steps), *rest in placed]
            tilings = {at[tile][0]: tiles for tile, tiles in tilings.items()}
            textures.update({key: (*at[entry[0]][:1], entry[1], entry[2] | at[entry[0]][1] << 30 | form(entry[0]),
                entry[3])
                for key, entry in textures.items() if not isinstance(key, Bake)})
            images = [(numpy.concatenate((formats[first][0], numpy.zeros(-len(entry) % 8, formats[first][0].dtype)))
                .view('f') if form(first) else entry, (image[first][0] | (first in chained) << 31, image[first][1]
                | form(first)))  # 16-bit: two
                for first, entry, side in zip(starts, texels, apart) if side == 2]  # texels to a float4
            texels = [texels[k] for k in order if not apart[k]] + [
                entry for entry, side in zip(texels, apart) if side == 1]
        piped, rows = self.piped if shaded else counts[0], len(ops)
        runs, reruns = [k + rows for k in bakes], [k + rows for k in again]  # The bakes' steps after the materials'
        ops = [(code, texel + piped, width, height & ~(1 << 28)) if (code == 0 or NAMES[code & CODE] in READS)
            and height >> 28 & 1 else (code, texel, width, height) for code, texel, width, height in ops + aside[0]]
        if not shaded: self.meshed = bool(varying or lone), sum(map(len, hairs)), bool(volumes), \
            bool(box or any(leaks)), fogs, sheets
        sole, strands, media, bared, fogs, sheets = self.meshed  # Steps alone read no mesh: as in the scene last piped
        bared = bared or not shaded_fog(fogs, sheets)  # But whether a volume scatters, as its value now has it
        ops += [(CODES[name], 0, 0, 0) for name, any in (('MEDIUM', sole),
            ('CURVES', strands), ('WORLD', box), ('SKY', grid[0]), ('PANORAMA', panoramic),
            ('WORLD_PATH', world_path), ('GUIDED', self.denoising), ('DLSS_GUIDED', self.denoising == 3),
            ('LAMP', lights), ('LAMP_POINT', pointed), ('CAMERA_MEDIUM', media or box), ('DENSE', media or box),
            ('MANIFOLD', casting), ('FILM', depsgraph.scene.render.film_transparent),
            ('PASSED', depsgraph.mode == 'RENDER' and any(getattr(depsgraph.view_layer, p) for p in PASSES)),
            # An object hidden from shadow rays alone still hides a mapped sky from a glossy lobe's light sample, and a
            # light from a caustic's; past those a scene of such pays for no mark
            ('VEILED', veiled or unshadowed and grid[0]),
            ('FOG_SKY', bared and grid[0] and (media or box or any(op[0] & CODE == CODES['DENSE'] for op in ops))),
            # An object hidden from shadow rays, a surface that tells them, or a lamp casting none, whose light passes
            # them where a path that meets it is blocked
            ('SHADOWLESS', unshadowed or shadowless or marked(512)),
            ('UNSEEN', lights and unseen), ('RELIEF', relief), ('DEEP', deep(ops)),
            ('MAPPED_CASTER', casting and marked(MAPPED))) if any]
        # What caustics alone ask of a scene, in width, piped while they are off too, in height, as switching them pipes
        # nothing: the light hidden from theirs, and the IOR the first bent glass has, for the direction alone
        ops += [(CODES[name], value, 1, int(manifold != 0)) for name, value, any in (
            ('VEILED', 0, unshadowed and marked(CASTER) and not veiled and not grid[0]),
            ('SUNWARD', int(numpy.float32(next(iter(aimed.values()), 0)).view('I')), grid[0] and marked(BENT))) if any]
        if shaded:  # Steps on stdin: their count, then the steps as in a scene, while their codes, the rows and the
            if shape[:2] != self.shape[:2] or len(textures) != len(self.shape[2]) or [*HAIRS] != self.hairs or any(
                # textures, and hair tables, keep their shape,
                    textures[key][:3] != entry[:3] for key, entry in self.shape[2].items() if isinstance(key, Bake)) \
                    or any(entry[2] >> 26 & 2 for key, entry in textures.items()  # and no image a Bump now
                    if isinstance(key, tuple) and key[0] in derived) \
                    or any(height >> 30 & 1 and NAMES[code & CODE] in (*READS, 'GRID', 'IES')  # differentiates stays
                    for code, _, _, height in ops[:rows]):  # compacted, nor does a pixel read what only bakes did
                return self.start(depsgraph, keeping, frame)
            read = {texel for code, texel, *_ in ops if NAMES[code & CODE][:5] in ('IMAGE', 'ALPHA')}  # The tables
            tables = {key: [] for key, entry in textures.items()
                if not isinstance(key, (tuple, Bake, Grid)) and entry[0] in read}
            # read, rebuilt from their evaluated nodes; their means, which the hints take, as the renderer has them
            means = {key: texture(SOURCES[key], {}, tables[key])[3] for key in tables}
            if any((means[key] != textures[key][3]).any() for key in tables):
                self.shape[2].update({key: (*textures[key][:3], means[key]) for key in tables})
                self.visible = visible  # The same scene: start() pipes its steps again
                return self.start(depsgraph, keeping, frame)
            # Then per table its first texel, texel count and texels, until a count of 0, those only bakes read flagged
            # in bit 31, and with bakes to run again their images, as piped, and tiles; per program its first step and
            # light power hint, until a first of 2^32 - 1; then the count and programs of the bakes to run again; then
            # the world's grid where the world or a node group it uses changed, else none, its last bake kept
            worlds = world_trees(scene.world)
            world_id = scene.world and getattr(scene.world, 'original', scene.world)
            regrid = grid if any(isinstance(update.id, bpy.types.World)
                and getattr(update.id, 'original', update.id) == world_id
                or isinstance(update.id, bpy.types.NodeTree) and getattr(update.id, 'original', update.id) in worlds
                for update in told) else (0, 0)
            def anew(key):  # An image only bakes read, read again as piped
                texture(types.SimpleNamespace(type='TEX_IMAGE', image=key[0], extension=key[1]), {}, data := [])
                return data
            def pack_grid(g):  # Halves, eight to a float4 texel, matching texture()
                halves = g.values.astype(numpy.float16)
                return numpy.concatenate((halves, numpy.zeros(-len(halves) % 8, halves.dtype))).view('f')
            tables = [(entry[0] | (entry[2] >> 30 & 1) << 31, sum(map(len, tables[key])) // 4, tables[key])
                for key, entry in textures.items() if key in tables] + [(entry[0] | 1 << 31, len(data[0]) // 4, data)
                for key, entry in textures.items() if again and isinstance(key, tuple) and entry[2] >> 30 & 1
                for data in [anew(key)]] + [
                (first | 1 << 31, len(tiles) // 4, [tiles]) for first, tiles in tilings.items() if again] + [
                (first, len(packed) // 4, [packed]) for first, g in grid_tables for packed in [pack_grid(g)]]
            if resized or rebounded: pipe({}, [(i, space, bound) for i, (space, bound) in rebounded.items()])
            self.requests.writelines((struct.pack('<2I', STEPS, len(ops)), numpy.array(ops, 'I'), *(part for first,
                width, data in tables for part in (struct.pack('<2I', first, width), *data)), struct.pack('<2I', 0, 0),
                numpy.array([*hints.items(), (2 ** 32 - 1, 0)], 'u4, f4'), struct.pack('<I', len(reruns)),
                numpy.array(reruns, 'I'), struct.pack('<2I', *regrid)))
            self.visible, self.kept, self.placed = visible, recorded(), placed
            if gridded: self.gridded, self.shape = {**self.gridded, **gridded}, (*self.shape[:2], textures)
            return
        self.shape, self.hairs = shape, [*HAIRS]
        self.shadowless = shadowless  # A lamp casting no shadow, which bidirectional tracing can't skip
        firsts = numpy.cumsum([0] + [count for _, count, _ in slots])
        self.slots = {i: (int(first), count, key) for (i, count, key), first in zip(slots, firsts)}
        self.volumes, self.varying, self.gridded, self.limits, self.nests = volumes, varying, gridded, limits, nests
        self.texspaces = texspaces
        self.box = len(slots) - 1 if box else 2 ** 32 - 1
        # A mesh's volume alone holding another volume bounds that one's medium (water around glass): no longer alone
        index = {i: k for k, (i, *_) in enumerate(slots)}
        self.stood = lone, centers
        self.alone, self.parents = standing(lone, centers, volumes)
        for i in lone - self.alone:
            numpy.subtract(blocks[i][:, 3], 16, blocks[i][:, 3], where=blocks[i][:, 3] % 32 >= 16)
        # Of each volume, the innermost larger other of its kind (alone or not) holding its box's center: its parent,
        # the key of its first triangle filling one, which leaving the volume enters
        for i, parent in self.parents.items():
            instances[index[i]][3][-1:] = numpy.array([self.slots[parent][0] + volumes[parent][1]], 'u4').view('f')
        self.held, self.cuts, self.placed, self.piped = extents, cuts, placed, piped
        self.tables = FOLDED, SOURCES, KEYS
        materials = numpy.concatenate(materials)
        # Scene on stdin: triangle, step, texel, baked texel and bake counts, the steps of the materials' programs and
        # the texels only bakes read, mesh triangle, instance and image counts; the steps of 4 integers, first, as the
        # renderer compiles from them while the rest loads; per instance its mesh's first triangle, count and whether in
        # world space, its 12 transform, 9 adjugate and 19 info floats; per triangle of the meshes 9 vertex, 9 normal, 9
        # generated, 9 object, 6 UV, 12 color and 12 tangent floats, its material's pass index, a material of its
        # emission, program, hidden flag, opaque flag and emission program (then the world's); of strands
        # the point and segment counts, per point its position and radius, per segment its first point and strand and
        # its bounds, per strand its first point, point count, random number, root's UV and color, and per segment its
        # strand's material; then the texels and the programs of the bakes; then each image's width and height, RGBA8
        # in its bit 26, and its texels; the hair tables' count and entries after the steps, baked as the rest loads;
        # last the instancer attributes and the world's grid
        self.requests.writelines((struct.pack('<11I', SCENE, firsts[-1], len(ops), piped, baked[0], len(bakes), rows,
            counts[1], sum(map(len, columns[0])), len(instances), counts[2]), numpy.array(ops, 'I'),
            struct.pack('<I', len(HAIRS)), numpy.array([*HAIRS], 'f'),
            *(part for first, count, world, values in instances for part in (numpy.array((first, count, world), 'I'),
            values))))
        for column in columns:  # Each mesh's part as read, let go once written: no copy of all the triangles at once
            while column: self.requests.write(numpy.ascontiguousarray(column.pop(0), 'f'))
        self.requests.writelines((struct.pack('<I', len(lights) // 4), numpy.array(lights, 'f'),
            struct.pack('<I', sum(map(len, majorants))), *majorants,
            numpy.hstack((materials[:, :1].astype('f').view('I'), materials[:, 1:].astype('I'))),
            struct.pack('<3I', sum(map(len, points)), sum(map(len, segments)), sum(map(len, hairs))), *points,
            *segments, *bounds, *roots, *(
            table[segment[:, 1]] for rows in [numpy.concatenate((numpy.empty((0, 5)), *hairs), dtype='f')]
            for table in [numpy.hstack((rows[:, :1].view('I'), rows[:, 1:].astype('I')))] for segment in segments),
            *texels, numpy.array(runs, 'I'),
            numpy.array([shape for _, shape in images], 'I'), *(entry for entry, _ in images),
            struct.pack('<I', len(attributes) * len(INSTANCER)), *attributes, struct.pack('<2I', *grid)))
        self.visible, self.kept, self.lights, self.named = visible, recorded() if keeping else {}, lights, named
        # Return export's temporary buffers to the OS before the renderer compiles shaders beside Blender
        del columns, materials, texels, images, majorants
        AHEAD.clear(), freed(SHOWN if keeping else ())
        if bpy.app.background:
            for image in bpy.data.images: image.is_dirty or image.buffers_free()  # Edits kept
        gc.collect()
        if os.name == 'posix' and hasattr(proc := ctypes.CDLL(None), 'scalable_allocation_command'):
            proc.scalable_allocation_command(0, None)

    # Samples launched, then radiance sums and sample count per pixel, rows bottom to top, after up to launches more
    # samples, at most the first of sampling's samples or, reusing the last view's reservoirs, the second, of the view
    # from the camera's matrix through its perspective projection under the settings; none launched if the view already
    # had its samples. A view other than the last starts over.
    # Why the scene as last piped can't be traced bidirectionally through a camera orthographic or of a panorama's kind
    # into DLSS's frames or not, none where it can (FALLBACKS)
    def unidirectional(self, ortho, panoramic, dlss):
        reasons = [reason for reason, has in (
            ('hair', any(-2 ** 31 < i < 0 for i in self.slots)),
            ('subsurface scattering', any(code & CODE == CODES['SUBSURFACE'] for code in self.shape[0])),
            ('Light Path nodes but for Is Shadow Ray or Light Falloff nodes', self.rays),
            ('objects hidden from kinds of rays', any(veiled or not shadowed or not seen and getattr(
                bpy.data.objects.get(name), 'type', None) != 'LIGHT' for name, (seen, shadowed, *_, veiled) in
                self.visible[1].items())),  # A lamp hidden from the camera alike in both, as camera rays see no lamp
            ('lamps without shadows', self.shadowless), ('orthographic cameras', ortho),
            ('panoramic and custom cameras', panoramic), ('DLSS', dlss)) if has]
        if reasons != self.fallen:  # Said once per change
            self.fallen = reasons
            if reasons: self.report({'WARNING'}, 'Flex: path traced, not bidirectionally, as the scene has ' +
                ', '.join(reasons))
        return reasons

    def name_skipped(self):  # Said once each
        if SLOW: self.report({'INFO'}, 'Flex: ' + ', '.join(SLOW.values()) + ', from its last key frame on')
        SLOW.clear()
        if new := [text for text in SKIPPED if text not in self.skipped]:
            self.skipped.update(new)
            self.report({'WARNING'}, 'Flex: rendered without nodes and settings it does not know, a node\'s input or a '
                'constant read in its place: ' + ', '.join(new))

    def ask(self, width, height, sampling, launches, settings, matrix, projection, camera=None, clip_end=None,
            aspect=(1, 1)):
        right = matrix.col[0].xyz
        up = matrix.col[1].xyz
        back = matrix.col[2].xyz
        x = right / projection[0][0]
        y = up / projection[1][1]
        ortho = projection[3][3] == 1  # Orthographic: rays along the view from points across it and its shift; else
        # from the origin, the shift in their direction
        # Bidirectional without ReSTIR, where the scene allows it, else path tracing as set
        self.name_skipped()
        if settings[13] and self.unidirectional(ortho, panorama(camera, width, height)[0] != 0, settings[5] == 3):
            settings = (*settings[:13], 0, *settings[14:])
        elif settings[13]: settings = (0, 0, *settings[2:13], settings[13] | 2 * bool(self.volumes or self.box !=
            2 ** 32 - 1), *settings[14:])  # And whether the scene has volumes, which light paths start in
        center = (-x * projection[0][3] - y * projection[1][3] if ortho
            else x * projection[0][2] + y * projection[1][2] - back)
        # Rays start on the near plane, at its depth along the view: the clip start, which a viewport's orthographic one
        # has behind the view; and end on the far one, at the clip end: a perspective one's as set, which its matrix
        # holds too coarsely at wide clip ranges
        near, far = (((1 + projection[2][3]) / projection[2][2], (projection[2][3] - 1) / projection[2][2]) if ortho
            else (projection[2][3] / (projection[2][2] - 1), optics(camera).clip_end if clip_end is None else clip_end))
        # The volume the rays start in: of an instance filling one that a ray up from the near plane's center leaves an
        # odd number of times, its first triangle of a material filling it, or none
        held = [(i, first) for i, (tree, first) in self.volumes.items() if self.slots[i][2][0]
            and inside(tree, matrix.translation - back * near)]
        held = [(i, first) for i, first in held if not any(self.parents.get(j) == i for j, _ in held)]  # Innermost
        medium = next((self.slots[i][0] + first for i, first in held if i not in self.alone), 2 ** 32 - 1)
        alone = next((self.slots[i][0] + first for i, first in held if i in self.alone), 2 ** 32 - 1)  # Its own slot
        if self.process.poll() is not None: return  # Gone, as answer() finds
        # The renderer looks along the cross product of the rays' directions per NDC y and x, which points backwards in
        # a camera mirrored by a negative scale. It is asked for that camera upside down, one not mirrored: up, the
        # blades' rotation and a panorama's heights turned over, whose picture answer() then reads from its other end
        self.mirrored = mirrored = matrix.determinant() < 0
        radius, focus, blades, rotation, ratio = lens(camera)
        if mirrored: y, rotation = -y, -rotation
        # Request on stdin: sampling, launches, size, settings, the volume the camera is in, the world's box, whether
        # it traces bidirectionally, whether its film is transparent, whether it gives passes, the camera's origin and
        # its ray direction per NDC x, per NDC y and at the center (orthographic: the rays' offsets), then the thin lens
        # and whether orthographic, the near and far planes' depths, and its panorama.
        self.requests.write(struct.pack(f'<3I2f{7 + len(settings)}I20fI10f', REQUEST, *sampling, launches,
            width, height, *settings[:12], medium, alone, settings[12], self.box, *settings[13:], *matrix.translation,
            *x, *y, *center, radius, focus, blades, rotation, ratio, ortho, near, far, *panorama(camera,
            width * aspect[0], height * aspect[1], self.lensing, mirrored)))
        self.requests.flush()

    def answer(self, width, height, settings):
        # Launches, memory, the denoising run, the view's samples run regenerating, those in waves, the wave modules
        # begun, the samples that reused reservoirs, all it has, the bytes of what the compiler said of a program of the
        # scene's own that failed, and its sums; none if the renderer stopped, which fails the render
        answer = self.answers.read(40)
        if len(answer) < 40: return self.stopped(answer)
        launched, *self.memory, denoised, self.regenerated, self.waved, self.wave_modules, self.temporals, \
            self.count, length = struct.unpack('<I2f7I', answer)
        if length: self.report({'WARNING'}, "Flex: a program of the scene's own doesn't compile, so a built-in one draws "
            + 'in its place, slower: ' + self.answers.read(length).decode(errors='replace'))
        shown = settings[-2:]  # The output's size, DLSS's upscaled; the traced where the renderer could not start DLSS,
        if denoised != settings[5]:  # which it then ran none of
            global dlss
            dlss, shown = 1, (width, height)
        size = 16 * shown[0] * shown[1] * (2 if settings[15] else 1)  # Its passes after its sums
        if self.mapped is None or len(self.mapped) != size:
            self.mapped = mmap.mmap(self.shared.fileno(), size, access=mmap.ACCESS_READ)
        sums, *self.told_passes = numpy.frombuffer(self.mapped, 'f').reshape(-1, shown[1], shown[0], 4)[
            :, ::1 if self.mirrored else -1]
        return launched, sums

    # Says why the renderer stopped, by its last words, if any: its error and the MiB of the GPU's memory the scene
    # took, that were free and that it asked for. Where those were too few, a viewport awaits what it needed, while a
    # render ends the renderers kept idle for other scenes' next render, else the viewports', launched None then, as it
    # has to start anew; but one whose denoiser had too few keeps its picture of all samples but the last
    def stopped(self, words):
        if self in yielding: return 0, None
        text, self.lacking = 'Flex: the renderer stopped' + (not words) * ', crashed, killed or unable to start', 0
        if words:
            error, taken, free, asked = struct.unpack('<i3f', words)
            had, needed = taken + free, taken + (asked or free + 256)
            launch = error in LAUNCH_FAILED
            if error in OUT_OF_MEMORY or launch and free < (asked or STACKS): self.lacking, text = int(needed) + 1, (
                f'Flex: the graphics card has {had / 1024:.2f} GiB free, this scene needs at least '
                f'{needed / 1024:.2f} GiB')
            elif (error, self.device) == HUNG: text = 'Flex: the graphics card stopped answering as it drew this ' \
                'scene on Vulkan, for a reason not found yet. On an NVIDIA card choose OptiX in the add-on\'s ' \
                'preferences for it'
            else: text += f' on error {error}' + launch * f', {free / 1024:.2f} GiB of the graphics card free'
        if self.device in refusals and not self.lacking: text = refusal(self.device)
        if self.lacking and self.ending:
            self.requests.close(), self.process.wait()  # So that a later view starts another
            self.lacking = None
            undenoised.add(self.ending)
            self.report({'WARNING'}, f'{text} for its last sample and its denoiser: the picture is kept without them, '
                f'of {self.count} samples' + self.is_animation * ', and the frames after it are not denoised')
            return 0, None
        if self.lacking and self not in viewports and (idle := [process for engine, process in renderers if process is
                not self.process and engine() not in viewports and process.poll() is None]):
            for process in idle: process.kill(), process.wait()
            return None, None
        if self.lacking and self not in viewports and (running := [viewport for viewport in [*viewports]
                if viewport.process and viewport.process.poll() is None]):
            yielding.update([*viewports])
            for viewport in running: viewport.process.kill(), viewport.process.wait()
            takers.append((self.requests, self.process))
            return None, None
        self.report({'ERROR'}, text)
        # Shown over a viewport, whose reports go to the terminal alone
        self.update_stats('', text + bool(self.lacking) * '; starts again once that is free or its shading is switched')
        return 0, None

    def render(self, depsgraph):
        with Reported(self): self.render_layer(depsgraph)

    # Each view of a render of several, as stereo's eyes, by its own camera and alone, else the one of no name
    def render_layer(self, depsgraph):
        render, self.eye = depsgraph.scene.render, None
        views = [view.name for view in (render.stereo_views if render.views_format == 'STEREO_3D' else render.views)
            if view.use] if render.use_multiview else ['']
        for k, view in enumerate(views):
            if k and (self.lacking is not None or self.test_break()): return
            self.render_view(depsgraph, view, k, len(views))

    # The camera of the view rendered, its matrix and its projection, as Blender offsets, turns and shifts it for an eye
    def viewer(self, depsgraph):
        render, camera = depsgraph.scene.render, self.camera_override
        x, y = render.resolution_x, render.resolution_y
        projection = camera.calc_matrix_camera(depsgraph, x=x, y=y, scale_x=render.pixel_aspect_x,
            scale_y=render.pixel_aspect_y)
        if camera.type != 'CAMERA': return camera.matrix_world.normalized(), projection, camera  # No eyes apart
        fit, aspect = camera.data.sensor_fit, y * render.pixel_aspect_y / (x * render.pixel_aspect_x)
        side = 1 if fit == 'HORIZONTAL' or fit == 'AUTO' and aspect <= 1 else aspect  # What shifts are shares of
        shift = 2 * side * (self.camera_shift_x(camera) - camera.data.shift_x)
        if projection[3][3] == 1: projection[0][3] -= shift
        else: projection[0][2] += shift
        return Matrix(self.camera_model_matrix(camera)), projection, camera

    # Shows the result after ever larger batches of samples, until it has them all or the render is cancelled
    def render_view(self, depsgraph, view, k, views):
        # The scene as set: with persistent data the evaluated one keeps its first render's values of its properties
        # changed alone, such as Flex's settings, while its camera follows
        scene = depsgraph.scene
        width = self.resolution_x
        height = self.resolution_y
        self.update_progress(k / views)
        self.update_stats('', f'{scene.name} | Syncing scene')
        self.restart()
        if takers: takers.append((self.requests, self.process))
        layer = depsgraph.view_layer
        configured = settings(scene, False, self.device, width, height, layer)
        if scene.name in undenoised: configured = (*configured[:5], 0, *configured[6:])
        given = [PASSES[name] for name in PASSES if getattr(layer, name)]
        self.denoising, self.manifold = configured[5], configured[12]
        if not k and (configured[0] or configured[13]) and scene.cycles.max_bounces > MAX_BOUNCES:
            self.report({'WARNING'}, f'Flex: traced at most {MAX_BOUNCES} bounces of the {scene.cycles.max_bounces} asked, '
                'the most with ReSTIR or Bidirectional')
        kept = scene.render.use_persistent_data or self.is_animation or k + 1 < views  # For a later render or view
        shutter, self.still = moments(scene), set()  # None still from a render whose export raised at a moment
        if view:
            self.active_view_set(view)
            matrix, _, camera = self.viewer(depsgraph)
            self.eye = camera, matrix
        # Past the first view what changed is piped: anew where the camera's kind or place needs it alone
        lookahead = (self.is_animation and scene.flex_lookahead and not shutter
            and not scene.render.use_multiview and len(scene.view_layers) == 1)
        if self.pending:
            sent, changes, *failed = self.pending
            if isinstance(sent, threading.Thread): sent.join()
            if lookahead and scene.frame_current == self.following and not (failed and failed[0]):
                if not isinstance(sent, threading.Thread): self.requests.write(sent)
                vars(self).update(changes)
            else:
                self.visible = None
                if failed and failed[0]:
                    self.restart(True)
                    if takers: takers.append((self.requests, self.process))
                self.start(telling(depsgraph, []) if k else depsgraph, kept or bool(shutter))
        else:
            self.start(telling(depsgraph, []) if k else depsgraph, kept or bool(shutter))
        self.pending = None
        def viewed():
            if view: return *(own or self.viewer(depsgraph)[:2]), self.camera_override
            evaluated, render = scene.camera.evaluated_get(depsgraph), scene.render
            return *(own or (evaluated.matrix_world.normalized(), evaluated.calc_matrix_camera(depsgraph,
                x=render.resolution_x, y=render.resolution_y, scale_x=render.pixel_aspect_x,
                scale_y=render.pixel_aspect_y))), evaluated
        own = None
        if shutter:  # Objects and their data, and the camera, whose own motion blur is off
            self.still = {part for ob in scene.objects if not ob.cycles.use_motion_blur for part in (ob, ob.data)}
            own = viewed()[:2] if (camera.original if view else scene.camera) in self.still else None
        # Of this view layer alone, else the first of them all is written; Blender clips it to the render border
        for name, channels, _ in given: self.add_pass(name, len(channels), channels, layer=layer.name)
        result = self.begin_result(0, 0, width, height, layer=layer.name, view=view)
        border = depsgraph.scene.render
        x, y = (int(border.use_border * numpy.float32(least) * numpy.float32(side)) for least, side in (
            (border.border_min_x, width), (border.border_min_y, height)))  # As Blender's floats: 0.7 of 1920 is 1344
        crop = Matrix()  # A border's part is traced alone, the view narrowed to it, but of a panorama or where a program
        if border.use_border and not self.framed and optics(camera.original if view else scene.camera).type in ('PERSP',
                'ORTHO'):  # reads the picture's own frame, traced whole
            w, h = result.resolution_x, result.resolution_y
            crop[0][0], crop[0][3], crop[1][1], crop[1][3] = (width / w, (width - 2 * x - w) / w, height / h,
                (height - 2 * y - h) / h)
            width, height, x, y, configured = w, h, 0, 0, (*configured[:-2], w, h)
        animating = self.is_animation and views == 1  # Another view's samples between are none to reuse
        follows = animating and scene.frame_current == self.following and not shutter
        self.following = scene.frame_current + scene.frame_step
        frame = scene.frame_current, scene.frame_subframe
        def move():  # To the shutter's next moment, the scene's update piped: whether anything follows the time
            self.frame_set(shutter[0][1], subframe=shutter[0][2])
            if view and not own: self.eye = self.camera_override, self.viewer(depsgraph)[0]  # Where it is then
            follow = any(not isinstance(update.id, bpy.types.Scene) for update in self.told(depsgraph))
            if follow: self.start(depsgraph, True, frame[0])
            return follow
        moving = bool(shutter) and move()
        camera = viewed()
        started = time.perf_counter()
        count = 0  # Shown none yet: a view that already has its samples is shown once
        pixels = numpy.empty((result.resolution_y, result.resolution_x, 4), 'f')  # Each batch's scaled into
        passes = {name: numpy.empty((*pixels.shape[:2], len(channels)), 'f') for name, channels, _ in given}  # And its
        def ask(most):  # A batch of at most so many samples; over a shutter of its moment's, whose sums run on
            nonlocal camera
            chosen = sampling(scene, False, follows, animating)
            if moving:
                if count == shutter[0][0] and len(shutter) > 1:
                    shutter.pop(0), move()
                    camera = viewed()
                chosen, most = (*chosen[:-1], 2 * (count > 0)), min(most, shutter[0][0] - count)
            # Its last sample, of those a view reusing reservoirs ends at, asked alone: its denoiser may lack memory
            if configured[5]:
                rest = ((chosen[1] if self.temporals else chosen[0]) if count
                    else min(chosen[:1 + follows])) - count
                if rest > 0: most = min(most, max(1, rest - 1))
                self.ending = scene.name if count and rest == 1 else ''
            else: self.ending = ''
            matrix, projection, eye = camera
            self.ask(width, height, chosen, most, configured, matrix, crop @ projection, eye,
                aspect=(scene.render.pixel_aspect_x, scene.render.pixel_aspect_y))
        asked, launched, sums = not self.test_break(), 0, None
        preparing = lookahead and self.following <= scene.frame_end
        # A renderer's first frame ramps, so that its native program, loaded meanwhile, takes over between batches
        if asked: ask(min(RENDER_SAMPLES, max(sampling(scene, False, follows, animating)[:1 + follows]))
            if preparing and follows else 1)
        if asked and preparing:
            ahead = Ahead(**vars(self))
            ahead.requests, ahead.volumes = io.BytesIO(), self.volumes.copy()
            ahead.lights, ahead.limits, ahead.texspaces = self.lights.copy(), self.limits.copy(), self.texspaces.copy()
            ahead.meshed = (*self.meshed[:4], *(part.copy() for part in self.meshed[4:]))
            ahead.shape, ahead.gridded = (*self.shape[:2], self.shape[2].copy()), self.gridded.copy()
            ahead.lattices = self.lattices.copy()
            with contextlib.ExitStack() as restore_frame:
                restore_frame.callback(self.frame_set, *frame)
                self.frame_set(self.following, 0.)
                ahead.start(depsgraph, True)
            camera = viewed()
            self.pending = ahead.requests.getvalue(), {key: value for key, value in vars(ahead).items()
                if key != 'requests' and vars(self).get(key) is not value}
        while asked:
            launched, sums = self.answer(width, height, configured)
            if sums is None or count and not launched: break
            count = self.count
            shown, *told = (part[y:y + result.resolution_y, x:x + result.resolution_x]
                for part in (sums, *self.told_passes))
            # In threads, numpy freeing the GIL: the samples' mean of light; the first one's depth, 1e10 where it met
            # nothing
            def scaled(rows):
                numpy.multiply(shown[rows], 1 / count, out=pixels[rows])
                for name, values in passes.items():
                    light, depth = numpy.split(told[0][rows], [3], -1)
                    if name == 'Depth': values[rows] = numpy.where(depth, depth, numpy.float32(1e10))
                    else: numpy.divide(light, numpy.float32(count), out=values[rows])
            [*pool.map(scaled, chunks(len(pixels)))]
            # The next batch asked for before this one is shown, the renderer tracing it meanwhile into the sums and
            # the passes, read already
            asked = not self.test_break()
            if asked: ask(min(count, RENDER_SAMPLES))
            for name, values in passes.items(): result.layers[0].passes[name].rect.foreach_set(values.ravel())
            result.layers[0].passes['Combined'].rect.foreach_set(pixels.ravel())
            self.update_result(result)
            self.update_progress((k + count / scene.flex_samples) / views)
            elapsed = time.perf_counter() - started
            remaining = elapsed * (scene.flex_samples / count - 1)
            self.update_memory_stats(memory_used=self.memory[0], memory_peak=self.memory[1])
            self.update_stats(f'Mem:{self.memory[0]:.2f}M, Peak:{self.memory[1]:.2f}M',
                f'Remaining:{remaining:.1f}s | {scene.name}, {depsgraph.view_layer.name} | '
                f'Sample {count}/{scene.flex_samples} | {count / elapsed:.2f} samples/s')
        self.still = set()
        if shutter:  # Back at the frame, its scene piped for a later render's updates
            self.frame_set(frame[0], subframe=frame[1])
            if moving and kept and self.lacking is None and self.process.poll() is None:
                self.start(depsgraph, True, frame[0])
        if (self.pending and self.pending[0] and sums is not None and not self.test_break()
                and launched is not None and self.lacking is None and self.process.poll() is None):
            packet, changes = self.pending
            failed = []
            thread = threading.Thread(target=pipe_packet, args=(self.requests, packet, failed), daemon=True)
            thread.start()
            self.pending = thread, changes, failed
        self.end_result(result, cancel=launched is None)
        if launched is None and not self.test_break(): self.render_view(depsgraph, view, k, views)  # The viewports' memory
            # free: this view again, those before it done

    def update_render_passes(self, scene, layer):  # Those the compositor offers of the layer
        self.register_pass(scene, layer, 'Combined', 4, 'RGBA', 'COLOR')
        for name, channels, kind in (PASSES[p] for p in PASSES if getattr(layer, p)):
            self.register_pass(scene, layer, name, len(channels), channels, kind)

    # What may change the memory a view takes beside its objects' geometry, whose data an update tells, unlike selecting
    def extent(self, context, depsgraph):
        scene = depsgraph.scene
        return ({ob.name for ob in depsgraph.objects}, scene.render.use_simplify, scene.render.simplify_subdivision,
            settings(scene, True, self.device, context.region.width, context.region.height))

    def view_update(self, context, depsgraph):
        if reading(): return  # Of the IDs a grid's read makes, within the export reading it
        viewports.add(self)
        if takers: yielding.add(self)
        if self in yielding: return
        if self.lacking and self.device == device():  # Until revive() finds the memory or tries the scene as edited
            self.edited |= self.extent(context, depsgraph) != self.lacked or any(update.is_updated_geometry and not
                isinstance(update.id, (bpy.types.Object, bpy.types.Collection, bpy.types.Scene)) for update in
                depsgraph.updates)
            return
        self.restart()
        configured = settings(depsgraph.scene, True, self.device, context.region.width, context.region.height)
        self.denoising, self.manifold = configured[5], configured[12]
        self.facing = context.region_data.view_matrix.determinant() < 0
        with Reported(self): self.start(depsgraph, True)  # A viewport's engine is kept

    def view_draw(self, context, depsgraph):  # Draws the viewport's view, after a few more samples while it lacks any
        if self in yielding: return self.show(context, depsgraph.scene)
        if self.visible is None: return  # No scene piped to trace
        if (context.region_data.view_matrix.determinant() < 0) != self.upended:  # In or out of a mirrored camera's view
            self.view_update(context, depsgraph)  # without an update from Blender: the scene's programs turned over
            if self.visible is None: return
        if self.visible[-1] and depsgraph.scene.frame_current != self.at:  # Nor does Blender tell of a sequence's frame
            self.view_update(context, depsgraph)
            if self.visible is None: return
        region, scene = context.region, depsgraph.scene
        camera = context.space_data.camera if context.region_data.view_perspective == 'CAMERA' else None
        cam_eval = camera.evaluated_get(depsgraph) if camera else None
        # Traced below its size by DLSS's factor
        shown = settings(scene, True, self.device, region.width, region.height)
        factor = [*UPSCALES.values()][shown[-3]]
        w, h = max(1, int(region.width / factor)), max(1, int(region.height / factor))
        start = time.monotonic()
        launches = 1 if not self.texture or not self.count or self.pace >= SLOW_SAMPLE else VIEWPORT_SAMPLES
        self.ask(w, h, sampling(scene, True, True), launches, shown, context.region_data.view_matrix.inverted(),
            context.region_data.window_matrix, cam_eval,
            (cam_eval.data if cam_eval and cam_eval.type == 'CAMERA' else context.space_data).clip_end)
        launched, sums = self.answer(w, h, shown)
        if sums is None:  # Stopped: nothing to trace until a renderer is started
            self.visible, self.probe, self.edited = None, None, False
            if self in yielding: return self.show(context, scene)
            self.lacked = self.extent(context, depsgraph)
            if self.lacking: bpy.app.timers.register(functools.partial(revive, weakref.ref(self)))
            return
        self.update_stats('', '')  # What was said until this picture
        if launched:
            self.pace = (time.monotonic() - start) / launched
            pixels = (sums * (1 / self.count)).ravel()
            self.texture = gpu.types.GPUTexture(sums.shape[1::-1], format='RGBA32F',
                data=gpu.types.Buffer('FLOAT', len(pixels), pixels))
            self.tag_redraw()
        self.show(context, scene)

    def show(self, context, scene):  # The last picture traced, if any
        if self in yielding: self.update_stats('', 'Flex: waits for the render, which needs its memory')
        if not self.texture: return
        gpu.state.blend_set('ALPHA_PREMULT')
        self.bind_display_space_shader(scene)
        draw_texture_2d(self.texture, (0, 0), context.region.width, context.region.height)
        self.unbind_display_space_shader()
        gpu.state.blend_set('NONE')

class Ahead(types.SimpleNamespace):
    start = Flex.start

def pipe_packet(requests, packet, failed):  # Sends a prepared next-frame packet while Blender writes the picture
    with contextlib.suppress(OSError, ValueError):
        requests.write(packet)
        requests.flush()
        return
    failed.append(True)

class FlexPreferences(bpy.types.AddonPreferences):  # The API the renderer traces with
    bl_idname = __package__
    device: bpy.props.EnumProperty(name='Device', items=(('OPTIX', 'OptiX', 'NVIDIA RTX GPUs'),
        ('VULKAN', 'Vulkan', 'GPUs with Vulkan ray queries, without denoising')))

    def draw(self, context):  # Those this machine runs selectable alone
        if not runnable: self.layout.label(text='No backend runs on this machine', icon='ERROR')
        elif device() in refusals: self.layout.label(text=refusal(device()), icon='ERROR')
        elif device() != self.device: self.layout.label(text='Renders on %s: the default one does not start here'
            % self.bl_rna.properties['device'].enum_items[device()].name, icon='INFO')
        row = self.layout.row()
        for key, _ in BACKENDS:
            button = row.row()
            button.enabled = key in runnable
            button.prop_enum(self, 'device', key)

class Below:  # What Flex's own panels share: drawn under Flex, where the context has what they show
    bl_space_type = 'PROPERTIES'
    bl_region_type = 'WINDOW'
    shown = 'engine'  # Which it always has

    @classmethod
    def poll(cls, context): return context.engine == Flex.bl_idname and getattr(context, cls.shown)

class RENDER_PT_flex(Below, bpy.types.Panel):  # Render properties of the Flex engine, the viewport's and renders' below
    bl_label = 'Flex'
    bl_context = 'render'

    def draw(self, context):
        self.layout.prop(context.scene.render, 'film_transparent', text='Transparent Background')

class Sampling(Below):  # Quality settings of the viewport or of renders, as Cycles' Sampling panel has them
    bl_parent_id = 'RENDER_PT_flex'
    bl_context = 'render'

    def draw(self, context):
        self.layout.use_property_split = True
        for name in ('samples', 'paths', 'noise_size', 'manifold', 'light_paths'):
            self.layout.prop(context.scene, PREFIXES[self.viewport] + name)
            if name == 'manifold' and quality(context.scene, self.viewport).manifold:
                self.layout.prop(context.scene, PREFIXES[self.viewport] + 'manifold_guesses')
        if quality(context.scene, self.viewport).light_paths:
            self.layout.prop(context.scene, PREFIXES[self.viewport] + 'light_path_count')
            render = context.scene.render  # At most one a pixel: a render's, the largest rendered viewport's
            pixels = max((region.width * region.height for area in context.screen.areas if area.type == 'VIEW_3D'
                and area.spaces.active.shading.type == 'RENDERED' for region in area.regions if region.type == 'WINDOW'),
                default=1 << 29) if self.viewport else math.prod(side * render.resolution_percentage // 100
                for side in (render.resolution_x, render.resolution_y))
            count = min(quality(context.scene, self.viewport).light_path_count, pixels)
            self.layout.label(text=f'Applied: {light_rays(count):,}')
            self.layout.prop(context.scene, PREFIXES[self.viewport] + 'light_bounces')
            column = self.layout.column(align=True)  # Its limits, as the tooltip has them
            column.label(text='Without ReSTIR', icon='INFO')
            column.label(text='Path traced instead for ' + FALLBACKS[0])
            for line in FALLBACKS[1:]: column.label(text=line)
        denoise = self.layout.row()
        denoise.active = device() == 'OPTIX'
        denoise.prop(context.scene, PREFIXES[self.viewport] + 'denoise',  # OptiX alone denoises renders
            text='Denoise' if self.viewport else 'Denoise (OptiX)')
        if not self.viewport:
            self.layout.prop(context.scene, 'flex_lookahead')
            if context.scene.flex_lookahead:
                self.layout.label(text='Each frame must fit in VRAM', icon='ERROR')
                self.layout.label(text='Revisits frames and repeats frame handlers', icon='ERROR')
            return
        column = self.layout.column()  # The viewport's denoiser; DLSS's Upscale Mode, or where it lacks it, its needs
        column.active = device() == 'OPTIX' and context.scene.flex_preview_denoise
        chosen = column.row()
        chosen.active = context.scene.flex_preview_denoiser != 'DLSS' or not dlss
        chosen.prop(context.scene, 'flex_preview_denoiser', text='Denoiser')
        if context.scene.flex_preview_denoiser == 'DLSS' and not dlss:
            column.prop(context.scene, 'flex_preview_denoising_upscale_quality', text='Upscale Mode')
        elif context.scene.flex_preview_denoiser == 'DLSS':
            column.label(text='Requires NVIDIA GPU with compute capability 7.5 and NVIDIA driver version 620 or newer',
                icon='INFO')

def capped(self, context):  # Drawn below Cycles' Max Bounces: the most the walk takes
    if context.engine == Flex.bl_idname:
        self.layout.label(text=f'Flex traces at most {MAX_BOUNCES} bounces with ReSTIR or Bidirectional', icon='INFO')

class RENDER_PT_flex_viewport(Sampling, bpy.types.Panel):
    bl_label = 'Viewport'
    viewport = True

class RENDER_PT_flex_render(Sampling, bpy.types.Panel):
    bl_label = 'Render'
    viewport = False

class DATA_PT_flex_light(Below, bpy.types.Panel):  # A light's settings the engine reads, of its type
    bl_label = 'Light'
    bl_context = 'data'
    shown = 'light'

    def draw(self, context):
        light = context.light
        self.layout.row().prop(light, 'type', expand=True)
        self.layout.use_property_split = True
        for name in ('color', 'use_temperature', 'temperature', 'energy', 'exposure', 'normalize', *{'POINT':
                ('shadow_soft_size',), 'SPOT': ('shadow_soft_size', 'spot_size', 'spot_blend'), 'SUN': ('angle',),
                'AREA': ('shape', 'size', 'size_y', 'spread')}[light.type]):
            if (name != 'size_y' or light.shape in {'RECTANGLE', 'ELLIPSE'}) \
                and (name != 'temperature' or light.use_temperature): self.layout.prop(light, name)
        self.layout.prop(light, 'use_shadow', text='Cast Shadow')

class DATA_PT_flex_lens(Below, bpy.types.Panel):  # A panorama's or custom camera's settings, Blender's, which its
    bl_label = 'Projection'  # lens panel draws for Blender's own engine alone
    bl_context = 'data'
    bl_parent_id = 'DATA_PT_lens'

    @classmethod
    def poll(cls, context):
        return context.engine == Flex.bl_idname and context.camera and context.camera.type in ('PANO', 'CUSTOM')

    def draw(self, context):
        camera = context.camera
        self.layout.use_property_split = True
        if camera.type == 'CUSTOM':  # Its script, internal or a file, its refresh and its parameters
            self.layout.row().prop(camera, 'custom_mode', text=' ', expand=True)
            row = self.layout.row(align=True)
            row.prop(camera, 'custom_filepath' if camera.custom_mode == 'EXTERNAL' else 'custom_shader', text=' ')
            row.operator('object.camera_custom_update', icon='FILE_REFRESH', text='')
            for key in camera.cycles_custom.keys():
                self.layout.prop(camera.cycles_custom, f'["{key}"]', text=bpy.path.display_name(key))
            return
        self.layout.prop(camera, 'panorama_type')
        for name in {'FISHEYE_EQUIDISTANT': ('fisheye_fov',), 'FISHEYE_EQUISOLID': ('fisheye_lens', 'fisheye_fov'),
                'EQUIRECTANGULAR': ('latitude_min', 'latitude_max', 'longitude_min', 'longitude_max'),
                'FISHEYE_LENS_POLYNOMIAL': ('fisheye_fov', *(f'fisheye_polynomial_k{i}' for i in range(5))),
                'CENTRAL_CYLINDRICAL': ('central_cylindrical_range_v_min', 'central_cylindrical_range_v_max',
                'central_cylindrical_range_u_min', 'central_cylindrical_range_u_max', 'central_cylindrical_radius')
                }.get(camera.panorama_type, ()):
            self.layout.prop(camera, name)

class OBJECT_PT_flex_visibility(Below, bpy.types.Panel):  # An object's visibility the engine reads
    bl_label = 'Visibility'
    bl_context = shown = 'object'

    def draw(self, context):
        self.layout.use_property_split = True
        shown = self.layout.column(heading='Show In')
        shown.prop(context.object, 'hide_viewport', text='Viewports', toggle=False, invert_checkbox=True)
        shown.prop(context.object, 'hide_render', text='Renders', toggle=False, invert_checkbox=True)
        rays = self.layout.column(heading='Ray Visibility')
        rays.prop(context.object, 'visible_camera', text='Camera')
        rays.prop(context.object, 'visible_shadow', text='Shadow')

class WORLD_PT_flex(Below, bpy.types.Panel):  # The world's settings of the Flex engine
    bl_label = 'Flex'
    bl_context = shown = 'world'

    def draw(self, context):
        self.layout.use_property_split = True
        self.layout.prop(context.world, 'flex_sample_light')

class VIEWLAYER_PT_flex(Below, bpy.types.Panel):  # The passes a render gives beside its picture
    bl_label = 'Passes'
    bl_context = 'view_layer'

    def draw(self, context):
        self.layout.use_property_split = True
        column = self.layout.column(heading='Include')
        for name, (text, *_) in PASSES.items(): column.prop(context.view_layer, name, text=text)
        self.layout.prop(context.view_layer, 'pass_alpha_threshold')

class ReSTIR(Sampling):  # ReSTIR settings of the viewport or of renders
    bl_label = 'ReSTIR'

    def draw(self, context):
        scene, q, prefix = context.scene, quality(context.scene, self.viewport), PREFIXES[self.viewport]
        self.layout.use_property_split = True
        self.layout.prop(scene, prefix + 'restir')
        column = self.layout.column()
        column.active = q.restir
        column.prop(scene, prefix + 'decorrelation')
        if q.decorrelation:
            column.label(text='Biased: trades correlation artifacts for energy loss', icon='ERROR')
        column.prop(scene, prefix + 'neighbors')
        row = column.row(heading='Reuse Samples')
        row.prop(scene, prefix + 'reuse', text='')
        samples = row.row()
        samples.active = q.reuse
        samples.prop(scene, prefix + 'reuse_samples', text='')
        header, body = column.panel('RENDER_PT_flex_jump', default_closed=True)
        header.label(text='Camera Jump')
        if body:
            body.active = q.reuse
            body.prop(scene, prefix + 'jump_distance')
            body.prop(scene, prefix + 'jump_angle')

class RENDER_PT_flex_viewport_restir(ReSTIR, bpy.types.Panel):
    bl_parent_id = 'RENDER_PT_flex_viewport'
    viewport = True

class RENDER_PT_flex_render_restir(ReSTIR, bpy.types.Panel):
    bl_parent_id = 'RENDER_PT_flex_render'
    viewport = False

QUALITY = {
    'flex_light_paths': bpy.props.BoolProperty(name='Bidirectional Path Tracing', description='Also trace paths '
        'from the lights: caustics and indirect light converge sooner, at a higher cost per sample. Turns ReSTIR off',
        default=False),
    'flex_light_path_count': bpy.props.IntProperty(name='Light Rays per Sample',
        description='Rays traced from all lights together per sample', default=1 << 18, min=1, soft_max=1 << 22),
    'flex_light_bounces': bpy.props.IntProperty(name='Light Ray Bounces',
        description='Bounces of each ray from the lights, at most the Total bounces', default=4, min=0,
        max=MAX_BOUNCES),
    'flex_samples': bpy.props.IntProperty(name='Max Samples', description='Paths traced per pixel',
        default=1024, min=1),
    'flex_paths': bpy.props.IntProperty(name='Paths per Sample',
        description='Paths traced per pixel and sample, the initial candidates of ReSTIR', default=1, min=1, max=32),
    'flex_noise_size': bpy.props.IntProperty(name='Noise Size', description='Side of the blue-noise tensor every '
        'random number is drawn from, a power of two: built once per size and stored', default=512, min=256, max=2048),
    'flex_manifold': bpy.props.BoolProperty(name='High Fidelity Caustics', description='Caustics through smooth glass '
        'converge sooner, at more time per sample where such glass is, how much depending on the scene. Through glass '
        "of a bumped normal paths are aimed at the sky's sun instead, at more time as well. Beside Bidirectional Path "
        'Tracing, whose light rays bring the others, for caustics seen through or mirrored by smooth glass alone'),
    'flex_manifold_guesses': bpy.props.IntProperty(name='Starting Guesses', description='Random starting guesses per '
        'caustic sample: more lower its noise, each past the first at more time per sample where such glass is',
        default=1, min=1, soft_max=16, max=1024),
    'flex_denoise': bpy.props.BoolProperty(name='Denoise',
        description='Denoise the result with the OptiX denoiser'),
    'flex_restir': bpy.props.BoolProperty(name='ReSTIR',
        description='Reuse paths across pixels and samples with ReSTIR PT Enhanced', default=True),
    'flex_decorrelation': bpy.props.BoolProperty(name='Decorrelation', description='Reuse samples '
        'repeated across the neighborhood less over time. Biased: trades correlation artifacts for energy loss'),
    'flex_neighbors': bpy.props.IntProperty(name='Spatial Neighbors',
        description='Pixels each pixel reuses paths from per sample, fewer trade quality for speed', default=3, min=1,
        max=3),
    'flex_reuse': bpy.props.BoolProperty(name='Reuse Samples', description='Trace fewer samples of a '
        'view reusing the last one\'s paths, as an animation\'s frames do after its first and after camera jumps'),
    'flex_reuse_samples': bpy.props.IntProperty(name='Reuse Samples',
        description='Paths traced per pixel of a view reusing the last one\'s', default=128, min=1),
    'flex_jump_distance': bpy.props.FloatProperty(name='Distance', description='Farthest the camera '
        'moves between views to reuse samples, a farther move jumps and traces all of them', default=1, min=0,
        subtype='DISTANCE'),
    'flex_jump_angle': bpy.props.FloatProperty(name='Angle', description='Furthest the camera turns '
        'between views to reuse samples, a further turn jumps and traces all of them', default=math.radians(10), min=0,
        max=math.pi, subtype='ANGLE')}
PREFIXES = ('flex_', 'flex_preview_')  # Of renders' quality settings and of the viewport's copies
PROPERTIES = {prefix + name[5:]: prop.function(**prop.keywords) for prefix in PREFIXES
    for name, prop in QUALITY.items()}
# The viewport's denoiser, of those the renderer has, and DLSS's Upscale Mode, by Cycles' factor: as Cycles has them
DENOISERS = (('OPTIX', 'OptiX', 'Use the OptiX AI denoiser with GPU acceleration, only available on NVIDIA GPUs'),
    ('DLSS', 'DLSS', 'Use NVIDIA DLSS Ray Reconstruction'))
UPSCALES = {'NONE': 1, 'QUALITY': 1 / 0.66666667, 'BALANCED': 1 / 0.58, 'PERFORMANCE': 2, 'ULTRA_PERFORMANCE': 3}
PROPERTIES |= {'flex_preview_denoiser': bpy.props.EnumProperty(name='Viewport Denoiser', description='Denoise the '
    'image after each preview update with the selected denoiser', items=lambda _, __: DENOISERS[:1 + (dlss < 2)]),
    'flex_preview_denoising_upscale_quality': bpy.props.EnumProperty(name='Viewport Denoising Upscale Quality',
    description='Overall upscale factor and denoising quality when using DLSS', default='BALANCED', items=(
    ('NONE', 'None', 'Highest quality without upscaling'),
    ('QUALITY', 'Quality', 'Offers higher image quality than balanced mode'),
    ('BALANCED', 'Balanced', 'Offers both optimized performance and image quality'),
    ('PERFORMANCE', 'Performance', 'Offers a higher performance boost than balanced mode'),
    ('ULTRA_PERFORMANCE', 'Ultra Performance', 'Offers the highest performance boost')))}
PROPERTIES['flex_lookahead'] = bpy.props.BoolProperty(name='Animation Pipelining',
    description='Prepare the next frame in system RAM while rendering. Each frame must fit in VRAM. '
    'Revisits frames and repeats frame handlers. Use only with keyframes or baked simulations', options=set())
# Flex keeps its scene from one frame of an animation to the next: Blender keeps an engine and its depsgraph for a job's
# frames only with persistent data, which a Flex render sets as the job starts, for Blender's copy of the settings, and
# gives the user's value back before the first frame, so no file ever saves it; the job done, setting the user's off
# again frees the engine and its renderer, as Blender does when it is switched off
users = {}  # The user's persistent data of each scene whose Flex render set it, until its first frame
@bpy.app.handlers.persistent
def persist(scene, *_):
    if scene.render.engine == Flex.bl_idname:
        users[scene.name], scene.render.use_persistent_data = scene.render.use_persistent_data, True
@bpy.app.handlers.persistent
def restore(scene, *_):
    if scene.name in users: scene.render.use_persistent_data = users.pop(scene.name)
@bpy.app.handlers.persistent
def release(scene, *_):  # Only once the job is done: setting it off frees the depsgraph a job's frames keep
    for engine, _ in renderers:
        if (owner := engine()) and owner.pending:
            if isinstance(owner.pending[0], threading.Thread):
                owner.pending[0].join()
                owner.visible = None
            owner.pending = None
    for requests, process in takers:  # Their memory the viewports' again
        if process.poll() is None:
            with contextlib.suppress(OSError, ValueError): requests.close()
            process.wait()
    takers.clear(), undenoised.clear(), SHOWN.clear(), freed()
    resumed = [*yielding]
    yielding.clear()
    for viewport in resumed: viewport.tag_update()
    restore(scene)
    if scene.render.engine == Flex.bl_idname and not scene.render.use_persistent_data:
        scene.render.use_persistent_data = False
        for engine, process in renderers:
            if not engine() and process.poll() is None: process.wait()
@bpy.app.handlers.persistent
def copied(*_):  # A scene saved before the viewport's copies: each of them as the setting it copies, as it was traced
    for scene in bpy.data.scenes:
        for name in QUALITY:
            if scene.is_property_set(name) and not scene.is_property_set(PREFIXES[1] + name[5:]):
                setattr(scene, PREFIXES[1] + name[5:], getattr(scene, name))
@bpy.app.handlers.persistent
def kept(*_):  # The viewport's copies saved set, defaults too, so that copied() leaves a scene saved since alone; a
    # scene neither rendered by Flex nor with its settings left unmarked
    for scene in bpy.data.scenes:
        if scene.render.engine == Flex.bl_idname or any(scene.is_property_set(name) for name in QUALITY):
            for name in QUALITY: setattr(scene, PREFIXES[1] + name[5:], getattr(scene, PREFIXES[1] + name[5:]))
HANDLERS = ((bpy.app.handlers.render_init, persist), (bpy.app.handlers.render_pre, restore),
    (bpy.app.handlers.render_complete, release), (bpy.app.handlers.render_cancel, release),
    (bpy.app.handlers.load_post, copied), (bpy.app.handlers.save_pre, kept))
# A world's: whether its light is sampled toward its bright parts, as lights are, where it varies by direction
WORLD_PROPERTIES = {'flex_sample_light': bpy.props.BoolProperty(name='Sample World Light', description='Sample the '
    'world toward its bright parts, as lights are; off, bounces alone reach it, faster where little of it is seen',
    default=True, update=lambda world, _: world.update_tag())}  # Its change an update of the world, exported anew
CLASSES = (FlexPreferences, Flex, RENDER_PT_flex, RENDER_PT_flex_viewport, RENDER_PT_flex_render,
    RENDER_PT_flex_viewport_restir, RENDER_PT_flex_render_restir, DATA_PT_flex_light, DATA_PT_flex_lens,
    OBJECT_PT_flex_visibility, WORLD_PT_flex, VIEWLAYER_PT_flex)

# Timer: starts the renderer of a viewport that stopped anew once a probe finds the GPU memory it lacks, or for a scene
# edited to take other memory, but not while it plays, as each try may take seconds
def revive(engine):
    if not (self := engine()) or not self.lacking: return
    if self in yielding: return 5
    playing = any(window.screen.is_animation_playing for window in bpy.context.window_manager.windows)
    if self.edited and not playing or self.probe and self.probe.poll() == 0:
        self.lacking = 0
        return self.tag_update()
    if not self.probe or self.probe.poll(): self.probe = subprocess.Popen((BINARY + '-vulkan' * (self.device ==
        'VULKAN'), 'free', str(self.lacking)), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL)
    return 5

# Timer: once make install has replaced this build, has Blender unregister, reload and register the extension
def reload():
    if os.path.exists(__file__) and os.path.getmtime(__file__) != MODIFIED:
        bpy.app.timers.register(lambda: addon_utils.enable(__package__) and None)
    return 1

def register():
    for binary in (BINARY, BINARY + '-vulkan'): os.chmod(binary, 0o755)  # Extension installs drop the executable bit
    global pool, readers  # Images' per-texel work, in numpy calls freeing the GIL, until unregistered; and their files,
    pool = concurrent.futures.ThreadPoolExecutor(os.cpu_count())  # so many at once, as each takes 8 bytes a pixel
    readers = concurrent.futures.ThreadPoolExecutor(8)
    # Started without a file, a renderer exits once its device is up, failing without one
    tried = {key: subprocess.run((BINARY + suffix,), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE, text=True) for key, suffix in BACKENDS}
    global runnable
    runnable = tuple(key for key, run in tried.items() if not run.returncode)
    refusals.clear(), refusals.update((key, run.stderr.strip().rpartition('\n')[2]) for key, run in tried.items()
        if run.returncode)
    global dlss
    dlss = subprocess.run((BINARY, 'dlss'), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL).returncode if 'OPTIX' in runnable else 2
    if 'OPTIX' in runnable and not bpy.app.background: subprocess.Popen((BINARY, 'sets'), stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)  # The last scenes' stand-ins, after an update
    bpy.app.timers.register(reload, persistent=True)
    for name, prop in PROPERTIES.items(): setattr(bpy.types.Scene, name, prop)
    for name, prop in WORLD_PROPERTIES.items(): setattr(bpy.types.World, name, prop)
    for cls in CLASSES: bpy.utils.register_class(cls)
    for name in PANELS: getattr(bpy.types, name).COMPAT_ENGINES.add(Flex.bl_idname)
    for name in LIGHT_PATH_PANELS: setattr(getattr(bpy.types, name), 'COMPAT_ENGINES',
        getattr(bpy.types, name).COMPAT_ENGINES | {Flex.bl_idname})
    bpy.types.CYCLES_RENDER_PT_light_paths_max_bounces.append(capped)
    for handlers, handler in HANDLERS: handlers.append(handler)

def unregister():
    SHOWN.clear(), freed()
    pool.shutdown(), readers.shutdown()
    bpy.app.timers.unregister(reload)
    for handlers, handler in HANDLERS: handlers.remove(handler)
    for name in PANELS: getattr(bpy.types, name).COMPAT_ENGINES.remove(Flex.bl_idname)
    if hasattr(bpy.types, LIGHT_PATH_PANELS[0]):  # Gone with their sets where Cycles unregistered first, as on quitting
        bpy.types.CYCLES_RENDER_PT_light_paths_max_bounces.remove(capped)
        for name in LIGHT_PATH_PANELS: delattr(getattr(bpy.types, name), 'COMPAT_ENGINES')
    for cls in reversed(CLASSES): bpy.utils.unregister_class(cls)
    for name in PROPERTIES: delattr(bpy.types.Scene, name)
    for name in WORLD_PROPERTIES: delattr(bpy.types.World, name)
