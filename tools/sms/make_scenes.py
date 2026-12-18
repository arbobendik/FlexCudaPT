# Builds the SMS (specular manifold sampling) caustic test scenes for the Flex render engine and saves each as a
# .blend next to this script, then traces the light's specular chains on the CPU to find where each caustic lands in
# the image, written to regions.json as pixel rectangles (origin top-left, x right, y down, [x0, y0, x1, y1) as numpy
# slices img[y0:y1, x0:x1] of an image whose row 0 is the top).
#
# Run: BLENDER_USER_RESOURCES=<private dir> blender -b --factory-startup --python-exit-code 1 -P make_scenes.py
import json
import math
import os
import random
import sys

import bmesh
import bpy
import numpy
from mathutils import Vector, geometry
from mathutils.bvhtree import BVHTree

OUT_DIR = os.environ.get('SMS_SCENES', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '.agent', 'sms', 'scenes'))
ENGINE = 'FLEX'  # Flex.bl_idname, src/__init__.py:2793 on arbobendik/feat/sms-mnee-fcpt
RESOLUTION = 256
SEED = 1234

FLOOR_GREY = 0.5
FLOOR_HALF = 4.0
FLOOR_THICKNESS = 0.1

GLASS_IOR = 1.5
WATER_IOR = 1.33
DIAMOND_IOR = 2.42
ROUGH_GLASS = 0.1  # <= 0.15, so the exporter still flags it a caster (src/__init__.py:3193-3194)

LIGHT_SIZE = 0.1  # Disk diameter in m: small yet finite, so plain path tracing can hit it through the chain
LIGHT_POWER = 100.0  # W, Blender's normalized area light: radiance = P / (pi * area)

SPHERE_RADIUS = 0.5
SPHERE_CENTER = Vector((0.0, 0.0, 0.85))
SPHERE_LIGHT_DISTANCE = 3.7
SPHERE_LIGHT_TILT = math.radians(25.0)  # From vertical, toward -x
SPHERE_SUBDIVISIONS = 6  # bmesh icosphere: 20 * 4^(6 - 1) = 20480 triangles, smooth shaded
SPHERE_CAMERA = Vector((1.0, -4.4, 2.6))
SPHERE_CAMERA_TARGET = Vector((0.25, 0.0, 0.3))
SPHERE_LENS = 60.0

MEDIUM_DENSITY = 0.1  # Principled Volume: sigma_s = 0.08 / m, sigma_a = 0.02 / m with Color 0.8, Absorption black
MEDIUM_COLOR = 0.8
MEDIUM_WHOLE_LOW = Vector((-6.0, -6.0, -0.5))
MEDIUM_WHOLE_HIGH = Vector((6.0, 6.0, 6.0))
MEDIUM_CAMERA_LOW = Vector((-3.0, -3.8, 0.05))  # Between camera (y = -4.4) and the caustic (y ~ 0), clear of
MEDIUM_CAMERA_HIGH = Vector((3.5, -1.0, 3.2))  # the light, the sphere and the caustic (|y| < 0.6)

POOL_HALF = 1.5  # Inner half width of the basin
POOL_WALL = 0.1
POOL_HEIGHT = 1.0
WATER_GAP = 0.01
WATER_LEVEL = 0.6
WATER_GRID = 128
# Sine waves (amplitude m, wavelength m, direction angle rad, phase rad); A k^2 ~ 2.5 per wave, so foci fall near
# the 0.6 m deep floor and the caustic network is sharp there
WAVES = ((0.0128, 0.45, 0.3, 0.3), (0.0228, 0.60, 1.9, 1.1), (0.0092, 0.38, 3.9, 2.0))
POOL_LIGHT = Vector((0.6, 0.4, 5.0))
POOL_LIGHT_POWER = 200.0
POOL_CAMERA = Vector((0.0, -3.3, 3.6))
POOL_CAMERA_TARGET = Vector((0.0, -0.15, 0.0))
POOL_LENS = 42.0

PRISM_SIDE = 0.8
PRISM_LENGTH = 2.0
PRISM_CENTER = Vector((0.0, 0.0, 1.2))
PRISM_ABBE = 20.0
PRISM_BEAM_ANGLE = math.radians(-20.0)  # Incoming beam elevation, from +x toward +z: falling 20 degrees
PRISM_LIGHT_DISTANCE = 3.0
PRISM_LIGHT_SIZE = 0.05
PRISM_LIGHT_POWER = 200.0
SLIT_DISTANCE = 1.4  # From the light along the beam, where the vertical wall stands
SLIT_HALF_HEIGHT = 0.012
SLIT_HALF_WIDTH = 0.25
WALL_THICKNESS = 0.05
WALL_HALF_Y = 4.0
WALL_TOP = 3.5
PRISM_CAMERA = Vector((1.6, -3.2, 2.4))
PRISM_CAMERA_TARGET = Vector((0.93, 0.0, 0.0))
PRISM_LENS = 85.0
WAVELENGTHS = (400.0, 450.0, 500.0, 550.0, 600.0, 650.0, 700.0)

TWO_RADIUS = 0.4
TWO_CENTERS = (Vector((-0.42, 0.0, 1.6)), Vector((0.42, 0.0, 1.6)))
TWO_LIGHT = Vector((0.0, 0.0, 5.0))
TWO_CAMERA = Vector((0.0, -4.2, 3.0))
TWO_CAMERA_TARGET = Vector((0.0, 0.0, 0.3))
TWO_LENS = 30.0

FURNACE_RADIUS = 0.45
FURNACE_GLASS = Vector((-0.6, 0.0, 0.0))
FURNACE_DIFFUSE = Vector((0.6, 0.0, 0.0))
FURNACE_CAMERA = Vector((0.0, -3.5, 0.4))
FURNACE_LENS = 40.0
ROOM_HALF = 2.0
ROOM_WALL = 0.1
ROOM_ALBEDO = 0.8
ROOM_EMISSION = 0.2  # L = E / (1 - albedo) = 1
ROOM_CAMERA = Vector((0.0, -1.7, 0.3))
ROOM_LENS = 24.0

GAP_RESOLUTION = 128  # Partition gap scenes: tiny, each one path class where SMS and plain PT could disagree
GAP_COAT_IOR = 1.5
GAP_DISK_SIZE = 0.5  # G3: a soft disk, radius 0.25
GAP_SPHERE_LAMP_RADIUS = 0.25  # G3: a sphere lamp
GAP_BEYOND_RADIUS = 0.3  # G4: a caster beyond the light, past its back
GAP_BEYOND_DISTANCE = 0.8
GAP_MIX = 0.5  # G5: Mix Shader factor of Glossy over Glass
GAP_BUMP_STRENGTH = 0.2  # G6
GAP_BUMP_DISTANCE = 0.1
GAP_NOISE_SCALE = 6.0
GAP_NOISE_DETAIL = 2.0
GAP_ANISOTROPY = 0.5  # G6b, at ROUGH_GLASS
GAP_LOW_BOUNCES = (3, 8, 8, 1, 8, 8)  # G7: max 3, transmission 1
# G2: a disk lamp beside a low sphere, facing up and 5 degrees toward the sphere, so the floor lies behind its plane
GAP_AWAY_CENTER = Vector((0.0, 0.0, 0.55))
GAP_AWAY_LIGHT = Vector((-1.5, 0.0, 0.55))
GAP_AWAY_NORMAL = Vector((math.cos(math.radians(85.0)), 0.0, math.sin(math.radians(85.0))))
GAP_AWAY_POWER = 400.0
GAP_AWAY_FLOOR_HALF = 6.0
GAP_AWAY_SPOT_AXIS = Vector((math.cos(math.radians(10.0)), 0.0, math.sin(math.radians(10.0))))
GAP_AWAY_SPOT_SIZE = math.radians(24.0)  # Full cone angle: the floor stays outside it
GAP_AWAY_SPOT_RADIUS = 0.05
GAP_AWAY_SPOT_POWER = 1000.0
GAP_AWAY_CAMERA = Vector((2.6, -4.6, 3.2))
GAP_AWAY_CAMERA_TARGET = Vector((2.4, 0.0, 0.0))
GAP_AWAY_LENS = 35.0

# Axis pane: an axis-aligned glass cube and thin pane, faces' normals exactly +-X, +-Y, +-Z, a disk lamp straight above
PANE_CUBE_LOW, PANE_CUBE_HIGH = Vector((-0.9, -0.3, 0.3)), Vector((-0.3, 0.3, 0.9))
PANE_LOW, PANE_HIGH = Vector((0.4, -0.4, 0.2)), Vector((0.44, 0.4, 1.0))  # 4 cm thick along x
PANE_LIGHT = Vector((0.0, 0.0, 3.5))
PANE_CAMERA = Vector((0.0, -4.5, 3.0))
PANE_CAMERA_TARGET = Vector((0.0, 0.0, 0.3))
PANE_LENS = 45.0

# Tank: a reduced reef (test-scenes/reef/reef_ref.blend): one closed WaterVolume mesh, its waved top Mat_WaterSurface,
# its other faces Mat_WaterBoundary, both filled by the same seawater Principled Volume; a sand floor inside; the camera
# inside the water; the sun only in the world's equirect EXR, through reef's world node chain; no lamps
TANK_HALF = 6.0
TANK_BOTTOM = -0.5
TANK_LEVEL = 4.0  # Mean water surface height; the sand's top is at 0
TANK_GRID = 96
TANK_WAVES = ((0.061, 2.2, 0.4, 0.0), (0.032, 1.6, 2.1, 1.3), (0.100, 2.8, 4.0, 2.2))  # A k^2 ~ 0.5 each
TANK_SAND = (0.62, 0.52, 0.36)
TANK_SAND_ROUGHNESS = 0.8  # Reef's Mat_SeafloorSand: Roughness 0.8, Specular IOR Level 0.32, no texture here
TANK_SAND_SPECULAR = 0.32
WATER_SURFACE_BASE = (0.76, 0.97, 1.0)  # Reef's Mat_WaterSurface Principled, but Roughness 0.05 (reef 0.025)
WATER_SURFACE_ROUGHNESS = 0.05
WATER_SURFACE_IOR = 1.333
WATER_BUMP = (0.34, 0.05, 4.2, 9.0, 0.55)  # Reef's Bump strength, distance; its Noise scale, detail, roughness
SEA_COLOR = (0.024, 0.125, 0.165)  # Reef's Principled Volume, Density 0.155 there, raised so shafts show in 12 m
SEA_ABSORPTION = (0.002, 0.065, 0.16)
SEA_DENSITY = 0.6
SEA_ANISOTROPY = 0.85
TANK_BOUNCES = (18, 4, 8, 14, 4, 8)  # Reef's Cycles light paths
SKY_SIZE = (2048, 1024)  # Equirect, as reef's kloofendal 2k
SKY_ZENITH = (0.06, 0.11, 0.22)  # Dim sky radiance at the zenith and at the horizon, ground below
SKY_HORIZON = (0.16, 0.20, 0.26)
SKY_GROUND = (0.03, 0.03, 0.03)
SUN_ELEVATION = math.radians(60.0)
SUN_AZIMUTH_DIR = Vector((0.0, 1.0, 0.0))  # The sun stands toward +y, in front of the camera
SUN_DIAMETER = math.radians(0.75)
SUN_IRRADIANCE = 40.0  # Normal irradiance of the disk; the sky gives ~0.5 on the horizontal
SKY_FILE = 'sms_tank_sky.exr'
TANK_CAMERA = Vector((0.0, -4.0, 1.4))
TANK_CAMERA_TARGET = Vector((0.0, 3.0, 1.9))
TANK_LENS = 14.0  # Reef's camera: 12.5 mm

CAUSTIC_BOUNCES = (16, 8, 8, 16, 8, 8)  # max, diffuse, glossy, transmission, volume, transparent
FURNACE_BOUNCES = (30, 30, 30, 30, 30, 30)  # The exporter caps each at 30 (src/__init__.py:18, 2673-2676)

TRACE_RAYS = 400000
CELL = 0.01  # m, receiver cells the light's hits fall into
POOL_CELL = 0.02
SUBPIXELS = ((0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75), (0.5, 0.5))
MAIN_SHARE = 0.8
CLEAR_SHARES = (0.99, 0.95, 0.9)  # Caustic share a control window keeps clear of, loosened until one fits
PRISM_RAYS = 2000000  # Most rays toward the slit hit its wall
CONTROL_WINDOW = 16
CONTROL_CLEARANCE = 4
FOOTPRINT_PAD = 2
CORE_PAD = 1
CORE_SHARE = 0.5
EPS = 1e-4


class FlexStub(bpy.types.RenderEngine):  # Only so scene.render.engine accepts and saves 'FLEX'; never renders
    bl_idname = ENGINE
    bl_label = 'Flex'


# Scene setup

def fresh_scene(name, resolution=RESOLUTION):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if not FlexStub.is_registered:
        bpy.utils.register_class(FlexStub)
    scene = bpy.context.scene
    scene.name = name
    scene.render.engine = ENGINE
    assert scene.render.engine == ENGINE
    scene.render.resolution_x = resolution
    scene.render.resolution_y = resolution
    scene.render.resolution_percentage = 100
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0
    return scene


def set_bounces(scene, bounces):
    c = scene.cycles
    c.max_bounces, c.diffuse_bounces, c.glossy_bounces, c.transmission_bounces, c.volume_bounces, \
        c.transparent_max_bounces = bounces


def set_world(scene, strength, color=(1.0, 1.0, 1.0), volume=None):
    world = bpy.data.worlds.new('World')
    scene.world = world
    tree = world.node_tree
    background = next(n for n in tree.nodes if n.type == 'BACKGROUND')
    background.inputs['Color'].default_value = (*color, 1.0)
    background.inputs['Strength'].default_value = strength
    if volume is not None:
        output = next(n for n in tree.nodes if n.type == 'OUTPUT_WORLD')
        tree.links.new(volume_node(tree, *volume).outputs['Volume'], output.inputs['Volume'])
    return world


def volume_node(tree, density, color):
    node = tree.nodes.new('ShaderNodeVolumePrincipled')
    node.inputs['Density'].default_value = density
    node.inputs['Color'].default_value = (color, color, color, 1.0)
    node.inputs['Absorption Color'].default_value = (0.0, 0.0, 0.0, 1.0)
    node.inputs['Anisotropy'].default_value = 0.0
    return node


def new_material(name):
    material = bpy.data.materials.new(name)
    tree = material.node_tree
    for node in list(tree.nodes):
        if node.type != 'OUTPUT_MATERIAL':
            tree.nodes.remove(node)
    return material, tree, next(n for n in tree.nodes if n.type == 'OUTPUT_MATERIAL')


def diffuse_material(name, grey):
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfDiffuse')
    node.inputs['Color'].default_value = (grey, grey, grey, 1.0)
    node.inputs['Roughness'].default_value = 0.0
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def glass_material(name, ior, roughness):
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfGlass')
    node.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    node.inputs['Roughness'].default_value = roughness
    node.inputs['IOR'].default_value = ior
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def dispersive_material(name, ior, abbe, scale):  # Glass BSDF has no dispersion input in Blender 5.3: Principled
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfPrincipled')
    node.inputs['Base Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    node.inputs['Metallic'].default_value = 0.0
    node.inputs['Roughness'].default_value = 0.0
    node.inputs['IOR'].default_value = ior
    node.inputs['Transmission Weight'].default_value = 1.0
    node.inputs['Transmission Dispersion Abbe Number'].default_value = abbe
    node.inputs['Transmission Dispersion Scale'].default_value = scale
    node.inputs['Thin Wall'].default_value = False
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def medium_material(name, density, color):  # Volume only, Surface unlinked: its faces pass rays straight
    material, tree, output = new_material(name)
    tree.links.new(volume_node(tree, density, color).outputs['Volume'], output.inputs['Volume'])
    return material


def glowing_diffuse_material(name, albedo, emission):
    material, tree, output = new_material(name)
    diffuse = tree.nodes.new('ShaderNodeBsdfDiffuse')
    diffuse.inputs['Color'].default_value = (albedo, albedo, albedo, 1.0)
    diffuse.inputs['Roughness'].default_value = 0.0
    glow = tree.nodes.new('ShaderNodeEmission')
    glow.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    glow.inputs['Strength'].default_value = emission
    add = tree.nodes.new('ShaderNodeAddShader')
    tree.links.new(diffuse.outputs['BSDF'], add.inputs[0])
    tree.links.new(glow.outputs['Emission'], add.inputs[1])
    tree.links.new(add.outputs['Shader'], output.inputs['Surface'])
    return material


# Geometry: every mesh closed, edges each shared by two faces, normals out of the solid

def mesh_object(scene, name, bm, material, role, ior=1.0, cavity=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if cavity is not None:  # Faces of the cavity, which recalc turned outward of it, face into it
        bmesh.ops.reverse_faces(bm, faces=[f for f in bm.faces
            if max(abs(c) for c in f.calc_center_median()) < cavity + 1e-6])
    assert all(len(e.link_faces) == 2 for e in bm.edges), name
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    ob = bpy.data.objects.new(name, mesh)
    ob.data.materials.append(material)
    ob['sms_role'] = role
    ob['sms_ior'] = ior
    scene.collection.objects.link(ob)
    return ob


def box_bmesh(low, high):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector(low[k] + (v.co[k] + 0.5) * (high[k] - low[k]) for k in range(3))
    return bm


def add_box(scene, name, low, high, material, role):
    return mesh_object(scene, name, box_bmesh(low, high), material, role)


def add_floor(scene, material, half=FLOOR_HALF):
    return add_box(scene, 'Floor', (-half, -half, -FLOOR_THICKNESS), (half, half, 0.0), material, 'receiver')


def add_sphere(scene, name, center, radius, material, role, ior):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=SPHERE_SUBDIVISIONS, radius=radius)
    for v in bm.verts:
        v.co += center
    for f in bm.faces:
        f.smooth = True
    return mesh_object(scene, name, bm, material, role, ior)


def add_shell(scene, name, outer, inner, material, role):  # A closed hollow box: inner faces face the cavity
    bm = box_bmesh((-outer,) * 3, (outer,) * 3)
    cavity = box_bmesh((-inner,) * 3, (inner,) * 3)
    mesh = bpy.data.meshes.new('cavity')
    cavity.to_mesh(mesh)
    cavity.free()
    bm.from_mesh(mesh)
    bpy.data.meshes.remove(mesh)
    return mesh_object(scene, name, bm, material, role, cavity=inner)


def add_prism(scene, name, material, rotation_y):  # Equilateral, apex up, axis along y, flat shaded
    r = PRISM_SIDE / math.sqrt(3.0)  # Circumradius
    corners = [(r * math.cos(math.radians(a)), r * math.sin(math.radians(a))) for a in (90.0, 210.0, 330.0)]
    c, s = math.cos(rotation_y), math.sin(rotation_y)
    bm = bmesh.new()
    ends = []
    for y in (-PRISM_LENGTH / 2, PRISM_LENGTH / 2):
        ends.append([bm.verts.new(PRISM_CENTER + Vector((x * c + z * s, y, -x * s + z * c))) for x, z in corners])
    bm.faces.new(ends[0])
    bm.faces.new(ends[1][::-1])
    for k in range(3):
        bm.faces.new((ends[0][k], ends[0][(k + 1) % 3], ends[1][(k + 1) % 3], ends[1][k]))
    return mesh_object(scene, name, bm, material, 'caster', GLASS_IOR)


def add_cup(scene, name, material):  # Pool basin: closed solid, open top cavity
    o, i, b, h = POOL_HALF + POOL_WALL, POOL_HALF, -POOL_WALL, POOL_HEIGHT
    square = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    bm = bmesh.new()
    rings = [[bm.verts.new((sx * half, sy * half, z)) for sx, sy in square]
        for half, z in ((o, b), (o, h), (i, h), (i, 0.0))]
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[3])
    for a, c in ((0, 1), (1, 2), (2, 3)):
        for k in range(4):
            bm.faces.new((rings[a][k], rings[a][(k + 1) % 4], rings[c][(k + 1) % 4], rings[c][k]))
    return mesh_object(scene, name, bm, material, 'receiver')


def wave_height(x, y):
    z = WATER_LEVEL
    for amplitude, wavelength, angle, phase in WAVES:
        z += amplitude * math.sin(2.0 * math.pi * (x * math.cos(angle) + y * math.sin(angle)) / wavelength + phase)
    return z


def add_water(scene, name, material):  # Closed slab: waved smooth top, flat sides and bottom, sharp edges between
    half, n = POOL_HALF - WATER_GAP, WATER_GRID
    coords = [-half + 2.0 * half * k / n for k in range(n + 1)]
    bm = bmesh.new()
    top = [[bm.verts.new((x, y, wave_height(x, y))) for x in coords] for y in coords]
    bottom = [[bm.verts.new((x, y, WATER_GAP)) for x in coords] for y in coords]
    for j in range(n):
        for k in range(n):
            bm.faces.new((top[j][k], top[j][k + 1], top[j + 1][k + 1], top[j + 1][k])).smooth = True
            bm.faces.new((bottom[j][k], bottom[j + 1][k], bottom[j + 1][k + 1], bottom[j][k + 1]))
    rim = lambda grid: [grid[0][k] for k in range(n)] + [grid[j][n] for j in range(n)] + \
        [grid[n][k] for k in range(n, 0, -1)] + [grid[j][0] for j in range(n, 0, -1)]
    upper, lower = rim(top), rim(bottom)
    for k in range(len(upper)):
        bm.faces.new((upper[k], lower[k], lower[(k + 1) % len(lower)], upper[(k + 1) % len(upper)]))
    for e in bm.edges:
        e.smooth = all(f.smooth for f in e.link_faces)
    return mesh_object(scene, name, bm, material, 'caster', WATER_IOR)


def look_at(ob, target):
    ob.rotation_mode = 'QUATERNION'
    ob.rotation_quaternion = (Vector(target) - ob.location).to_track_quat('-Z', 'Y')


def add_camera(scene, location, target, lens):
    data = bpy.data.cameras.new('Camera')
    data.lens = lens
    data.sensor_fit = 'HORIZONTAL'
    data.sensor_width = 36.0
    data.clip_start = 0.05
    data.clip_end = 100.0
    ob = bpy.data.objects.new('Camera', data)
    ob.location = location
    look_at(ob, target)
    scene.collection.objects.link(ob)
    scene.camera = ob
    return ob


def add_light(scene, location, target, size, power):
    data = bpy.data.lights.new('DiskLight', 'AREA')
    data.shape = 'DISK'
    data.size = size
    data.energy = power
    data.color = (1.0, 1.0, 1.0)
    data.normalize = True
    ob = bpy.data.objects.new('DiskLight', data)
    ob.location = location
    look_at(ob, target)
    scene.collection.objects.link(ob)
    return ob


def add_round_light(scene, kind, location, target, radius, power, spot_size=None):  # A point or spot: a sphere lamp
    data = bpy.data.lights.new(f'{kind.title()}Light', kind)
    data.shadow_soft_size = radius
    data.energy = power
    data.color = (1.0, 1.0, 1.0)
    data.use_soft_falloff = False  # A plain sphere lamp, not Cycles' soft falloff disk
    if spot_size is not None:
        data.spot_size = spot_size
        data.spot_blend = 0.0
    ob = bpy.data.objects.new(data.name, data)
    ob.location = location
    look_at(ob, target)
    scene.collection.objects.link(ob)
    return ob


def save(scene, name):
    bpy.context.view_layer.update()
    path = f'{OUT_DIR}/{name}.blend'
    bpy.context.preferences.filepaths.save_version = 0  # No .blend1 backups
    bpy.ops.wm.save_as_mainfile(filepath=path, compress=True)
    return path


# Scenes

def sphere_scene(name, roughness, medium=None, world_volume=False):
    scene = fresh_scene(name)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0),
        (MEDIUM_DENSITY, MEDIUM_COLOR) if world_volume else None)
    add_floor(scene, diffuse_material('FloorGrey', FLOOR_GREY))
    add_sphere(scene, 'GlassSphere', SPHERE_CENTER, SPHERE_RADIUS,
        glass_material('Glass', GLASS_IOR, roughness), 'caster', GLASS_IOR)
    light = SPHERE_CENTER + SPHERE_LIGHT_DISTANCE * Vector((-math.sin(SPHERE_LIGHT_TILT), 0.0,
        math.cos(SPHERE_LIGHT_TILT)))
    add_light(scene, light, SPHERE_CENTER, LIGHT_SIZE, LIGHT_POWER)
    add_camera(scene, SPHERE_CAMERA, SPHERE_CAMERA_TARGET, SPHERE_LENS)
    if medium is not None:
        add_box(scene, 'Medium', medium[0], medium[1], medium_material('Fog', MEDIUM_DENSITY, MEDIUM_COLOR), 'medium')
    return scene


def two_spheres_scene(name):
    scene = fresh_scene(name)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_floor(scene, diffuse_material('FloorGrey', FLOOR_GREY))
    glass = glass_material('Glass', GLASS_IOR, 0.0)
    for k, center in enumerate(TWO_CENTERS):
        add_sphere(scene, f'GlassSphere{"AB"[k]}', center, TWO_RADIUS, glass, 'caster', GLASS_IOR)
    add_light(scene, TWO_LIGHT, Vector((0.0, 0.0, 0.0)), LIGHT_SIZE, LIGHT_POWER)
    add_camera(scene, TWO_CAMERA, TWO_CAMERA_TARGET, TWO_LENS)
    return scene


def pool_scene(name):
    scene = fresh_scene(name)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_cup(scene, 'PoolBasin', diffuse_material('PoolGrey', FLOOR_GREY))
    add_water(scene, 'Water', glass_material('Water', WATER_IOR, 0.0))
    add_light(scene, POOL_LIGHT, Vector((0.0, 0.0, 0.0)), LIGHT_SIZE, POOL_LIGHT_POWER)
    add_camera(scene, POOL_CAMERA, POOL_CAMERA_TARGET, POOL_LENS)
    return scene


def prism_geometry():  # Rotation of the prism and its left face's midpoint, for minimum deviation at GLASS_IOR
    incidence = math.asin(GLASS_IOR * math.sin(math.radians(30.0)))
    entering = incidence - math.radians(30.0)  # Beam elevation at minimum deviation, apex up
    rotation = entering - PRISM_BEAM_ANGLE  # R_y(theta) lowers a direction's elevation by theta
    r_in = PRISM_SIDE / (2.0 * math.sqrt(3.0))
    normal = Vector((-math.cos(math.radians(30.0)), 0.0, math.sin(math.radians(30.0))))  # Left face, unrotated
    c, s = math.cos(rotation), math.sin(rotation)
    face = PRISM_CENTER + r_in * Vector((normal.x * c + normal.z * s, 0.0, -normal.x * s + normal.z * c))
    beam = Vector((math.cos(PRISM_BEAM_ANGLE), 0.0, math.sin(PRISM_BEAM_ANGLE)))
    return rotation, face, beam


def slit_aim():  # The slit's center and the radius of a sphere holding it
    rotation, face, beam = prism_geometry()
    return face - (PRISM_LIGHT_DISTANCE - SLIT_DISTANCE) * beam, math.hypot(SLIT_HALF_WIDTH, SLIT_HALF_HEIGHT) * 1.05


def prism_scene(name, scale):
    scene = fresh_scene(name)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_floor(scene, diffuse_material('FloorGrey', FLOOR_GREY))
    rotation, face, beam = prism_geometry()
    add_prism(scene, 'Prism', dispersive_material('DispersiveGlass', GLASS_IOR, PRISM_ABBE, scale), rotation)
    light = face - PRISM_LIGHT_DISTANCE * beam
    add_light(scene, light, face, PRISM_LIGHT_SIZE, PRISM_LIGHT_POWER)
    slit = light + SLIT_DISTANCE * beam
    x0, x1 = slit.x - WALL_THICKNESS / 2, slit.x + WALL_THICKNESS / 2
    z0, z1 = slit.z - SLIT_HALF_HEIGHT, slit.z + SLIT_HALF_HEIGHT
    black = diffuse_material('WallBlack', 0.0)
    for part, (low, high) in {'Below': ((x0, -WALL_HALF_Y, 0.0), (x1, WALL_HALF_Y, z0)),
            'Above': ((x0, -WALL_HALF_Y, z1), (x1, WALL_HALF_Y, WALL_TOP)),
            'Left': ((x0, -WALL_HALF_Y, z0), (x1, -SLIT_HALF_WIDTH, z1)),
            'Right': ((x0, SLIT_HALF_WIDTH, z0), (x1, WALL_HALF_Y, z1))}.items():
        add_box(scene, f'SlitWall{part}', low, high, black, 'blocker')
    add_camera(scene, PRISM_CAMERA, PRISM_CAMERA_TARGET, PRISM_LENS)
    return scene


def coated_material(name, grey):  # G1: diffuse base under a smooth clear coat, the base's own specular off
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfPrincipled')
    node.inputs['Base Color'].default_value = (grey, grey, grey, 1.0)
    node.inputs['Metallic'].default_value = 0.0
    node.inputs['Roughness'].default_value = 1.0
    node.inputs['Specular IOR Level'].default_value = 0.0
    node.inputs['Coat Weight'].default_value = 1.0
    node.inputs['Coat Roughness'].default_value = 0.0
    node.inputs['Coat IOR'].default_value = GAP_COAT_IOR
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def mixed_glass_material(name):  # G5: two closures, Glass and a smooth Glossy
    material, tree, output = new_material(name)
    glass = tree.nodes.new('ShaderNodeBsdfGlass')
    glass.inputs['Roughness'].default_value = 0.0
    glass.inputs['IOR'].default_value = GLASS_IOR
    glossy = tree.nodes.new('ShaderNodeBsdfAnisotropic')  # Blender's Glossy BSDF
    glossy.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    glossy.inputs['Roughness'].default_value = 0.0
    mix = tree.nodes.new('ShaderNodeMixShader')
    mix.inputs['Fac'].default_value = GAP_MIX
    tree.links.new(glass.outputs['BSDF'], mix.inputs[1])
    tree.links.new(glossy.outputs['BSDF'], mix.inputs[2])
    tree.links.new(mix.outputs['Shader'], output.inputs['Surface'])
    return material


def bumped_glass_material(name):  # G6: smooth glass, its shading normal bumped by noise
    material = glass_material(name, GLASS_IOR, 0.0)
    tree = material.node_tree
    glass = next(n for n in tree.nodes if n.type == 'BSDF_GLASS')
    noise = tree.nodes.new('ShaderNodeTexNoise')
    noise.inputs['Scale'].default_value = GAP_NOISE_SCALE
    noise.inputs['Detail'].default_value = GAP_NOISE_DETAIL
    bump = tree.nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = GAP_BUMP_STRENGTH
    bump.inputs['Distance'].default_value = GAP_BUMP_DISTANCE
    tree.links.new(noise.outputs['Fac'], bump.inputs['Height'])
    tree.links.new(bump.outputs['Normal'], glass.inputs['Normal'])
    return material


def anisotropic_glass_material(name):  # G6b: Principled glass, rough 0.1, anisotropy 0.5
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfPrincipled')
    node.inputs['Base Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    node.inputs['Metallic'].default_value = 0.0
    node.inputs['Roughness'].default_value = ROUGH_GLASS
    node.inputs['IOR'].default_value = GLASS_IOR
    node.inputs['Transmission Weight'].default_value = 1.0
    node.inputs['Anisotropic'].default_value = GAP_ANISOTROPY
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def gap_sphere_scene(name, glass=None, floor=None, lamp='DISK', bounces=CAUSTIC_BOUNCES, beyond=False):
    # Scene 1's layout at GAP_RESOLUTION, one part changed; glass and floor: material makers, called after the reset
    scene = fresh_scene(name, GAP_RESOLUTION)
    set_bounces(scene, bounces)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_floor(scene, floor() if floor else diffuse_material('FloorGrey', FLOOR_GREY))
    add_sphere(scene, 'GlassSphere', SPHERE_CENTER, SPHERE_RADIUS,
        glass() if glass else glass_material('Glass', GLASS_IOR, 0.0), 'caster', GLASS_IOR)
    light = SPHERE_CENTER + SPHERE_LIGHT_DISTANCE * Vector((-math.sin(SPHERE_LIGHT_TILT), 0.0,
        math.cos(SPHERE_LIGHT_TILT)))
    if lamp == 'SPHERE':
        add_round_light(scene, 'POINT', light, SPHERE_CENTER, GAP_SPHERE_LAMP_RADIUS, LIGHT_POWER)
    else:
        add_light(scene, light, SPHERE_CENTER, GAP_DISK_SIZE if lamp == 'SOFT_DISK' else LIGHT_SIZE, LIGHT_POWER)
    if beyond:  # Past the light's back, on the line from the sphere through the light
        far = light + GAP_BEYOND_DISTANCE * (light - SPHERE_CENTER).normalized()
        add_sphere(scene, 'GlassBeyondLight', far, GAP_BEYOND_RADIUS, glass_material('GlassBeyond', GLASS_IOR, 0.0),
            'caster', GLASS_IOR)
        scene['sms_aim'] = ['GlassSphere']
    add_camera(scene, SPHERE_CAMERA, SPHERE_CAMERA_TARGET, SPHERE_LENS)
    return scene


def gap_away_scene(name, spot):  # G2: the lamp faces the sphere, the floor lies behind its plane or outside its cone
    scene = fresh_scene(name, GAP_RESOLUTION)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_floor(scene, diffuse_material('FloorGrey', FLOOR_GREY), GAP_AWAY_FLOOR_HALF)
    add_sphere(scene, 'GlassSphere', GAP_AWAY_CENTER, SPHERE_RADIUS, glass_material('Glass', GLASS_IOR, 0.0),
        'caster', GLASS_IOR)
    if spot:
        add_round_light(scene, 'SPOT', GAP_AWAY_LIGHT, GAP_AWAY_LIGHT + GAP_AWAY_SPOT_AXIS, GAP_AWAY_SPOT_RADIUS,
            GAP_AWAY_SPOT_POWER, GAP_AWAY_SPOT_SIZE)
    else:
        add_light(scene, GAP_AWAY_LIGHT, GAP_AWAY_LIGHT + GAP_AWAY_NORMAL, LIGHT_SIZE, GAP_AWAY_POWER)
    add_camera(scene, GAP_AWAY_CAMERA, GAP_AWAY_CAMERA_TARGET, GAP_AWAY_LENS)
    return scene


def axis_pane_scene(name):
    scene = fresh_scene(name, GAP_RESOLUTION)
    set_bounces(scene, CAUSTIC_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_floor(scene, diffuse_material('FloorGrey', FLOOR_GREY))
    glass = glass_material('Glass', GLASS_IOR, 0.0)
    for part, (low, high) in {'GlassCube': (PANE_CUBE_LOW, PANE_CUBE_HIGH), 'GlassPane': (PANE_LOW, PANE_HIGH)}.items():
        ob = add_box(scene, part, low, high, glass, 'caster')
        ob['sms_ior'] = GLASS_IOR
    light = add_light(scene, PANE_LIGHT, PANE_LIGHT - Vector((0.0, 0.0, 1.0)), LIGHT_SIZE, LIGHT_POWER)
    light.rotation_mode = 'XYZ'
    light.rotation_euler = (0.0, 0.0, 0.0)  # Exactly down, no rotation
    add_camera(scene, PANE_CAMERA, PANE_CAMERA_TARGET, PANE_LENS)
    return scene


def sea_volume(tree):
    node = tree.nodes.new('ShaderNodeVolumePrincipled')
    node.inputs['Color'].default_value = (*SEA_COLOR, 1.0)
    node.inputs['Density'].default_value = SEA_DENSITY
    node.inputs['Anisotropy'].default_value = SEA_ANISOTROPY
    node.inputs['Absorption Color'].default_value = (*SEA_ABSORPTION, 1.0)
    return node


def water_surface_material(name, shadow_trick):
    # Reef's Mat_WaterSurface: Principled glass with a noise Bump; with shadow_trick, as reef, a Mix Shader by Light
    # Path's Is Shadow Ray hands shadow rays a Transparent BSDF tinted by two Voronoi edge patterns (fake caustics)
    material, tree, output = new_material(name)
    glass = tree.nodes.new('ShaderNodeBsdfPrincipled')
    glass.inputs['Base Color'].default_value = (*WATER_SURFACE_BASE, 1.0)
    glass.inputs['Metallic'].default_value = 0.0
    glass.inputs['Roughness'].default_value = WATER_SURFACE_ROUGHNESS
    glass.inputs['IOR'].default_value = WATER_SURFACE_IOR
    glass.inputs['Transmission Weight'].default_value = 1.0
    glass.inputs['Specular IOR Level'].default_value = 0.5
    coords = tree.nodes.new('ShaderNodeTexCoord')
    noise = tree.nodes.new('ShaderNodeTexNoise')
    strength, distance, scale, detail, roughness = WATER_BUMP
    noise.inputs['Scale'].default_value = scale
    noise.inputs['Detail'].default_value = detail
    noise.inputs['Roughness'].default_value = roughness
    tree.links.new(coords.outputs['Object'], noise.inputs['Vector'])
    bump = tree.nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = strength
    bump.inputs['Distance'].default_value = distance
    tree.links.new(noise.outputs['Fac'], bump.inputs['Height'])
    tree.links.new(bump.outputs['Normal'], glass.inputs['Normal'])
    surface = glass.outputs['BSDF']
    if shadow_trick:
        ramps = []
        for scale, stops in ((1.15, ((0.0, (1.0, 1.0, 1.0)), (0.16, (0.015, 0.035, 0.045)))),
                (2.1, ((0.0, (0.8, 0.95, 1.0)), (0.14, (0.01, 0.025, 0.035))))):
            voronoi = tree.nodes.new('ShaderNodeTexVoronoi')
            voronoi.feature = 'DISTANCE_TO_EDGE'
            voronoi.inputs['Scale'].default_value = scale
            tree.links.new(coords.outputs['Object'], voronoi.inputs['Vector'])
            ramp = tree.nodes.new('ShaderNodeValToRGB')
            for element, (position, color) in zip(ramp.color_ramp.elements, stops):
                element.position = position
                element.color = (*color, 1.0)
            tree.links.new(voronoi.outputs['Distance'], ramp.inputs['Fac'])
            ramps.append(ramp)
        add = tree.nodes.new('ShaderNodeMix')
        add.data_type, add.blend_type, add.clamp_result = 'RGBA', 'ADD', True
        add.inputs['Factor'].default_value = 0.55
        tree.links.new(ramps[0].outputs['Color'], add.inputs['A'])
        tree.links.new(ramps[1].outputs['Color'], add.inputs['B'])
        tint = tree.nodes.new('ShaderNodeMix')
        tint.data_type, tint.blend_type = 'RGBA', 'MULTIPLY'
        tint.inputs['Factor'].default_value = 1.0
        tree.links.new(add.outputs['Result'], tint.inputs['A'])
        tint.inputs['B'].default_value = (0.48, 0.9, 1.0, 1.0)
        transparent = tree.nodes.new('ShaderNodeBsdfTransparent')
        tree.links.new(tint.outputs['Result'], transparent.inputs['Color'])
        path = tree.nodes.new('ShaderNodeLightPath')
        mix = tree.nodes.new('ShaderNodeMixShader')
        tree.links.new(path.outputs['Is Shadow Ray'], mix.inputs['Fac'])
        tree.links.new(glass.outputs['BSDF'], mix.inputs[1])
        tree.links.new(transparent.outputs['BSDF'], mix.inputs[2])
        surface = mix.outputs['Shader']
    tree.links.new(surface, output.inputs['Surface'])
    tree.links.new(sea_volume(tree).outputs['Volume'], output.inputs['Volume'])
    return material


def water_boundary_material(name):  # Reef's Mat_WaterBoundary: black, rough, no specular; the same seawater inside
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfPrincipled')
    node.inputs['Base Color'].default_value = (0.0, 0.0, 0.0, 1.0)
    node.inputs['Roughness'].default_value = 1.0
    node.inputs['Specular IOR Level'].default_value = 0.0
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    tree.links.new(sea_volume(tree).outputs['Volume'], output.inputs['Volume'])
    return material


def sand_material(name):
    material, tree, output = new_material(name)
    node = tree.nodes.new('ShaderNodeBsdfPrincipled')
    node.inputs['Base Color'].default_value = (*TANK_SAND, 1.0)
    node.inputs['Roughness'].default_value = TANK_SAND_ROUGHNESS
    node.inputs['Specular IOR Level'].default_value = TANK_SAND_SPECULAR
    tree.links.new(node.outputs['BSDF'], output.inputs['Surface'])
    return material


def tank_height(x, y):
    z = TANK_LEVEL
    for amplitude, wavelength, angle, phase in TANK_WAVES:
        z += amplitude * math.sin(2.0 * math.pi * (x * math.cos(angle) + y * math.sin(angle)) / wavelength + phase)
    return z


def add_water_volume(scene, surface, boundary):  # One closed mesh: waved smooth top in slot 0, flat rest in slot 1
    n, half = TANK_GRID, TANK_HALF
    coords = [-half + 2.0 * half * k / n for k in range(n + 1)]
    bm = bmesh.new()
    top = [[bm.verts.new((x, y, tank_height(x, y))) for x in coords] for y in coords]
    bottom = [[bm.verts.new((x, y, TANK_BOTTOM)) for x in coords] for y in coords]
    for j in range(n):
        for k in range(n):
            face = bm.faces.new((top[j][k], top[j][k + 1], top[j + 1][k + 1], top[j + 1][k]))
            face.smooth, face.material_index = True, 0
            bm.faces.new((bottom[j][k], bottom[j + 1][k], bottom[j + 1][k + 1], bottom[j][k + 1])).material_index = 1
    rim = lambda grid: [grid[0][k] for k in range(n)] + [grid[j][n] for j in range(n)] + \
        [grid[n][k] for k in range(n, 0, -1)] + [grid[j][0] for j in range(n, 0, -1)]
    upper, lower = rim(top), rim(bottom)
    for k in range(len(upper)):
        bm.faces.new((upper[k], lower[k], lower[(k + 1) % len(lower)],
            upper[(k + 1) % len(upper)])).material_index = 1
    for e in bm.edges:
        e.smooth = all(f.smooth for f in e.link_faces)
    ob = mesh_object(scene, 'WaterVolume', bm, surface, 'water', WATER_SURFACE_IOR)
    ob.data.materials.append(boundary)
    return ob


def make_sky(path):
    # Equirect, Blender's convention (u = atan2(d.y, -d.x) / 2 pi + 0.5, v = elevation / pi + 0.5, row 0 at the
    # bottom): a dim sky graded by elevation, dark ground, and one sun disk whose pixels' radiance times their solid
    # angles sums to SUN_IRRADIANCE
    w, h = SKY_SIZE
    u = (numpy.arange(w) + 0.5) / w
    v = (numpy.arange(h) + 0.5) / h
    phi, elevation = numpy.meshgrid((u - 0.5) * 2.0 * math.pi, (v - 0.5) * math.pi)
    d = numpy.stack((-numpy.cos(elevation) * numpy.cos(phi), numpy.cos(elevation) * numpy.sin(phi),
        numpy.sin(elevation)), -1)
    t = numpy.clip(numpy.sin(elevation), 0.0, 1.0)[..., None]
    sky = numpy.where(elevation[..., None] >= 0.0, (1.0 - t) * numpy.array(SKY_HORIZON) + t * numpy.array(SKY_ZENITH),
        numpy.array(SKY_GROUND))
    sun = math.cos(SUN_ELEVATION) * SUN_AZIMUTH_DIR.normalized() + Vector((0.0, 0.0, math.sin(SUN_ELEVATION)))
    disk = d @ numpy.array(sun) >= math.cos(SUN_DIAMETER / 2.0)
    solid = (2.0 * math.pi / w) * (math.pi / h) * numpy.cos(elevation)
    radiance = SUN_IRRADIANCE / float((solid * disk).sum())
    sky[disk] = radiance
    image = bpy.data.images.new('TankSky', w, h, alpha=True, float_buffer=True)
    image.pixels.foreach_set(numpy.concatenate((sky, numpy.ones((h, w, 1))), -1).astype('f').ravel())
    settings = bpy.context.scene.render.image_settings  # Float RGB, ZIP: rows of one value compress to little
    settings.file_format, settings.color_mode, settings.color_depth, settings.exr_codec = 'OPEN_EXR', 'RGB', '32', 'ZIP'
    image.save_render(path, scene=bpy.context.scene)
    bpy.data.images.remove(image)
    return sun, radiance, int(disk.sum())


def tank_scene(name, shadow_trick):
    scene = fresh_scene(name)
    set_bounces(scene, TANK_BOUNCES)
    sky_path = f'{OUT_DIR}/{SKY_FILE}'
    sun, radiance, pixels = make_sky(sky_path)
    world = bpy.data.worlds.new('TankSkyHDRI')  # Reef's chain: Generated -> Mapping -> Environment -> Gamma 1
    scene.world = world
    tree = world.node_tree
    background = next(n for n in tree.nodes if n.type == 'BACKGROUND')
    coords = tree.nodes.new('ShaderNodeTexCoord')
    mapping = tree.nodes.new('ShaderNodeMapping')
    environment = tree.nodes.new('ShaderNodeTexEnvironment')
    environment.image = bpy.data.images.load(sky_path)
    environment.image.filepath = f'//{SKY_FILE}'
    environment.image.colorspace_settings.name = 'Linear Rec.709'
    environment.interpolation = 'Linear'
    gamma = tree.nodes.new('ShaderNodeGamma')
    gamma.inputs['Gamma'].default_value = 1.0
    tree.links.new(coords.outputs['Generated'], mapping.inputs['Vector'])
    tree.links.new(mapping.outputs['Vector'], environment.inputs['Vector'])
    tree.links.new(environment.outputs['Color'], gamma.inputs['Color'])
    tree.links.new(gamma.outputs['Color'], background.inputs['Color'])
    background.inputs['Strength'].default_value = 1.0
    add_water_volume(scene, water_surface_material('Mat_WaterSurface', shadow_trick),
        water_boundary_material('Mat_WaterBoundary'))
    add_box(scene, 'Seafloor', (-TANK_HALF + 0.05, -TANK_HALF + 0.05, -0.3), (TANK_HALF - 0.05, TANK_HALF - 0.05, 0.0),
        sand_material('Mat_SeafloorSand'), 'receiver')
    add_camera(scene, TANK_CAMERA, TANK_CAMERA_TARGET, TANK_LENS)
    scene['sms_sun'] = list(sun)
    return scene, {'sun_direction': [round(c, 4) for c in sun], 'sun_radiance': round(radiance, 1),
        'sun_pixels': pixels}


def tank_regions(scene, sun_info):
    # Per pixel: what the camera sees first (sand, the surface from below, the black boundary), and where its ray
    # refracted out through the surface's facet (bump ignored) heads within 2 degrees of the sun: the sun's glint
    tracer = Tracer(scene)
    camera = scene.camera
    res = scene.render.resolution_x
    frame = [camera.matrix_world @ v for v in camera.data.view_frame(scene=scene)]
    origin = camera.matrix_world.translation
    sun = Vector(scene['sms_sun'])
    water = bpy.data.objects['WaterVolume']
    masks = {k: numpy.zeros((res, res), bool) for k in ('sand', 'surface', 'boundary', 'glint')}
    for y in range(res):
        for x in range(res):
            fx, fy = (x + 0.5) / res, (y + 0.5) / res
            direction = (frame[3].lerp(frame[0], fx).lerp(frame[2].lerp(frame[1], fx), fy) - origin).normalized()
            loc, normal, index, _ = tracer.bvh.ray_cast(origin, direction)
            if loc is None:
                continue
            ob = tracer.objects[tracer.owner[index]]
            if ob is not water:
                masks['sand'][y, x] = True
                continue
            if tracer.slot[index] != 0:
                masks['boundary'][y, x] = True
                continue
            masks['surface'][y, x] = True
            n = -normal if direction.dot(normal) > 0.0 else normal  # Toward the camera, into the water
            cos_i = -direction.dot(n)
            k = 1.0 - WATER_SURFACE_IOR ** 2 * (1.0 - cos_i * cos_i)
            if k >= 0.0:
                out = (WATER_SURFACE_IOR * direction + (WATER_SURFACE_IOR * cos_i - math.sqrt(k)) * n).normalized()
                masks['glint'][y, x] = out.dot(sun) > math.cos(math.radians(2.0))
    regions = {f'{k}': bbox(m, 0) for k, m in masks.items()}
    stats = {f'{k}_pixels': int(m.sum()) for k, m in masks.items()}
    stats.update(sun_info)
    stats['sky_file_bytes'] = os.path.getsize(f'{OUT_DIR}/{SKY_FILE}')
    return regions, stats


def furnace_scene(name):
    scene = fresh_scene(name)
    set_bounces(scene, FURNACE_BOUNCES)
    set_world(scene, 1.0, (1.0, 1.0, 1.0))
    add_sphere(scene, 'GlassSphere', FURNACE_GLASS, FURNACE_RADIUS, glass_material('Glass', GLASS_IOR, 0.0),
        'caster', GLASS_IOR)
    add_sphere(scene, 'WhiteSphere', FURNACE_DIFFUSE, FURNACE_RADIUS, diffuse_material('White', 1.0), 'receiver',
        1.0)
    add_camera(scene, FURNACE_CAMERA, Vector((0.0, 0.0, 0.0)), FURNACE_LENS)
    return scene


def furnace_closed_scene(name):
    scene = fresh_scene(name)
    set_bounces(scene, FURNACE_BOUNCES)
    set_world(scene, 0.0, (0.0, 0.0, 0.0))
    add_shell(scene, 'Room', ROOM_HALF + ROOM_WALL, ROOM_HALF,
        glowing_diffuse_material('GlowingWhite', ROOM_ALBEDO, ROOM_EMISSION), 'receiver')
    add_sphere(scene, 'GlassSphere', FURNACE_GLASS, FURNACE_RADIUS, glass_material('Glass', GLASS_IOR, 0.0),
        'caster', GLASS_IOR)
    add_camera(scene, ROOM_CAMERA, Vector((0.0, 0.0, 0.0)), ROOM_LENS)
    return scene


# CPU tracing of the light's specular chains, for the caustics' image regions

class Tracer:
    def __init__(self, scene):
        self.scene = scene
        verts, polys, self.owner, self.normals, self.slot = [], [], [], [], []
        self.objects = [ob for ob in scene.objects if ob.type == 'MESH' and ob['sms_role'] != 'medium']
        for k, ob in enumerate(self.objects):
            mesh = ob.data
            mesh.calc_loop_triangles()
            m, n3 = ob.matrix_world, ob.matrix_world.to_3x3().inverted().transposed()
            corner = mesh.corner_normals
            for tri in mesh.loop_triangles:
                base = len(verts)
                verts += [m @ mesh.vertices[v].co for v in tri.vertices]
                polys.append((base, base + 1, base + 2))
                self.owner.append(k)
                self.slot.append(tri.material_index)
                self.normals.append([(n3 @ corner[loop].vector).normalized() for loop in tri.loops])
        self.verts = verts
        self.bvh = BVHTree.FromPolygons(verts, polys, all_triangles=True)

    def cast(self, origin, direction, distance=1e9):
        loc, normal, index, dist = self.bvh.ray_cast(origin + EPS * direction, direction, distance)
        if loc is None:
            return None
        a, b, c = (self.verts[3 * index + k] for k in range(3))
        w = geometry.barycentric_transform(loc, a, b, c, Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))
        na, nb, nc = self.normals[index]
        shading = (w.x * na + w.y * nb + w.z * nc).normalized()
        if shading.dot(normal) < 0.0:
            shading = -shading
        return loc, normal, shading, self.objects[self.owner[index]], dist

    def walk(self, origin, direction, ior_scale):
        # Refracts through every caster (no reflection), returning the first non-caster hit, the casters crossed and
        # the path's vertices; None where it escapes or totally internally reflects, which this sketch does not follow
        crossed, vertices = [], [origin]
        for _ in range(12):
            hit = self.cast(origin, direction)
            if hit is None:
                return None
            loc, geometric, shading, ob, _ = hit
            if ob['sms_role'] != 'caster':
                return loc, ob, crossed, vertices + [loc]
            n_rel = 1.0 + (ob['sms_ior'] - 1.0) * ior_scale
            entering = direction.dot(geometric) < 0.0
            eta = 1.0 / n_rel if entering else n_rel
            n = shading if entering else -shading
            cos_i = -direction.dot(n)
            k = 1.0 - eta * eta * (1.0 - cos_i * cos_i)
            if k < 0.0:
                return None
            direction = (eta * direction + (eta * cos_i - math.sqrt(k)) * n).normalized()
            origin = loc
            crossed.append(ob.name)
            vertices.append(loc)
        return None


def cauchy_scale(wavelength):  # Of (n(lambda) - 1) / (n_d - 1) by Cauchy through n_d and Abbe number, as Cycles
    b = (GLASS_IOR - 1.0) / (PRISM_ABBE * (1.0 / 486.1 ** 2 - 1.0 / 656.3 ** 2))
    n = GLASS_IOR + b * (1.0 / wavelength ** 2 - 1.0 / 587.6 ** 2)
    return (n - 1.0) / (GLASS_IOR - 1.0)


def emission(light_ob, direction):  # Of a light toward a unit direction: a disk's cosine, a spot's cone, a sphere's 1
    data = light_ob.data
    front = -(light_ob.matrix_world.to_3x3() @ Vector((0, 0, 1))).normalized()
    if data.type == 'AREA':
        return max(0.0, direction.dot(front))
    if data.type == 'SPOT':
        return float(direction.dot(front) > math.cos(data.spot_size / 2))
    return 1.0


def light_samples(light_ob, target, radius, count, rng):
    # Points on the disk (or the sphere of a point or spot light) and directions uniform in the cone around the
    # target's bounding sphere, weighted by the emission toward them over the cone's pdf
    data = light_ob.data
    m = light_ob.matrix_world
    for _ in range(count):
        u, v = rng.random(), rng.random()
        if data.type == 'AREA':
            p = m @ Vector((data.size / 2 * math.sqrt(u) * math.cos(2 * math.pi * v),
                data.size / 2 * math.sqrt(u) * math.sin(2 * math.pi * v), 0.0))
        else:
            z = 1.0 - 2.0 * u
            p = m.translation + data.shadow_soft_size * Vector((math.sqrt(1.0 - z * z) * math.cos(2 * math.pi * v),
                math.sqrt(1.0 - z * z) * math.sin(2 * math.pi * v), z))
        axis = target - p
        d = axis.length
        cos_max = math.sqrt(max(0.0, 1.0 - (radius / d) ** 2))
        cos_t = 1.0 - rng.random() * (1.0 - cos_max)
        sin_t = math.sqrt(max(0.0, 1.0 - cos_t * cos_t))
        phi = 2 * math.pi * rng.random()
        axis.normalize()
        t1 = axis.orthogonal().normalized()
        t2 = axis.cross(t1)
        direction = (cos_t * axis + sin_t * (math.cos(phi) * t1 + math.sin(phi) * t2)).normalized()
        weight = emission(light_ob, direction)
        if weight > 0.0:
            yield p, direction, weight


def cell_of(point, cell):
    return tuple(math.floor(c / cell) for c in point)


def bbox(mask, pad):
    res = mask.shape[0]
    ys, xs = numpy.nonzero(mask)
    if not len(xs):
        return None
    return [int(max(0, xs.min() - pad)), int(max(0, ys.min() - pad)), int(min(res, xs.max() + 1 + pad)),
        int(min(res, ys.max() + 1 + pad))]


def share_mask(image, share):  # The brightest pixels holding that share of the image's sum
    flat = numpy.sort(image.ravel())[::-1]
    total = flat.sum()
    if total <= 0.0:
        return numpy.zeros_like(image, bool)
    cut = flat[min(len(flat) - 1, numpy.searchsorted(numpy.cumsum(flat), share * total))]
    return (image >= cut) & (image > 0.0)


def dilate(mask, steps):
    for _ in range(steps):
        grown = mask.copy()
        grown[1:, :] |= mask[:-1, :]
        grown[:-1, :] |= mask[1:, :]
        grown[:, 1:] |= mask[:, :-1]
        grown[:, :-1] |= mask[:, 1:]
        mask = grown
    return mask


def camera_map(tracer, camera, light_ob):
    # Per subpixel of each pixel, the receiver point the camera sees there, through refraction by casters, and per
    # pixel whether it sees a receiver directly at its center lit by the light's center unoccluded
    scene = tracer.scene
    frame = [camera.matrix_world @ v for v in camera.data.view_frame(scene=scene)]  # tr, br, bl, tl
    origin = camera.matrix_world.translation
    res = scene.render.resolution_x
    seen, lit = [], numpy.zeros((res, res), bool)
    for y in range(res):
        for x in range(res):
            for sx, sy in SUBPIXELS:
                fx, fy = (x + sx) / res, (y + sy) / res
                direction = (frame[3].lerp(frame[0], fx).lerp(frame[2].lerp(frame[1], fx), fy) - origin).normalized()
                end = tracer.walk(origin, direction, 1.0)
                if end is None:
                    continue
                seen.append((y, x, end[0], bool(end[2])))
                if (sx, sy) == (0.5, 0.5) and not end[2]:
                    to = light_ob.matrix_world.translation - end[0]
                    lit[y, x] = emission(light_ob, -to.normalized()) > 0.0 and \
                        tracer.cast(end[0], to.normalized(), to.length - 1e-3) is None
    return seen, lit


def image_of(seen, cells, cell, res):  # Caustic irradiance proxy per pixel: the hits' weight per cell area it sees
    image = numpy.zeros((res, res))
    for y, x, point, _ in seen:
        image[y, x] += cells.get(cell_of(point, cell), 0.0) / (cell * cell * len(SUBPIXELS))
    return image


def control_rect(lit, near_mask, near):
    # A CONTROL_WINDOW square of directly seen, directly lit receiver clear of the caustic's main mask by
    # CONTROL_CLEARANCE pixels, nearest the caustic's core
    res = lit.shape[0]
    good = (lit & ~dilate(near_mask, CONTROL_CLEARANCE)).astype(int)
    s = numpy.zeros((res + 1, res + 1), int)
    s[1:, 1:] = good.cumsum(0).cumsum(1)
    w = CONTROL_WINDOW * res // RESOLUTION
    best = None
    for y in range(res - w + 1):
        for x in range(res - w + 1):
            if s[y + w, x + w] - s[y, x + w] - s[y + w, x] + s[y, x] == w * w:
                d = (x + w / 2 - near[0]) ** 2 + (y + w / 2 - near[1]) ** 2
                if best is None or d < best[0]:
                    best = (d, [x, y, x + w, y + w])
    return best and best[1]


def segment_hits_box(a, b, low, high):
    t0, t1 = 0.0, 1.0
    for k in range(3):
        d = b[k] - a[k]
        if abs(d) < 1e-12:
            if not (low[k] <= a[k] <= high[k]):
                return False
            continue
        u0, u1 = (low[k] - a[k]) / d, (high[k] - a[k]) / d
        t0, t1 = max(t0, min(u0, u1)), min(t1, max(u0, u1))
        if t0 > t1:
            return False
    return True


def caustic_regions(scene, ior_scales=((None, 1.0),), medium=None, cell=CELL, aim=None, rays=TRACE_RAYS):
    rng = random.Random(SEED)
    tracer = Tracer(scene)
    camera = scene.camera
    light_ob = next(ob for ob in scene.objects if ob.type == 'LIGHT')
    res = scene.render.resolution_x
    casters = [ob for ob in tracer.objects if ob['sms_role'] == 'caster']
    if 'sms_aim' in scene:  # Only the casters the light reaches, as the one the light faces in front of another
        casters = [ob for ob in casters if ob.name in scene['sms_aim']]
    points = [v for ob in casters for v in (ob.matrix_world @ Vector(c) for c in ob.bound_box)]
    center = sum(points, Vector()) / len(points)
    radius = max((p - center).length for p in points)
    if aim is not None:  # A cone through an aperture, as the prism's slit, instead of the casters' bounding sphere
        center, radius = aim
    cells = {}  # Per name (None the total, a wavelength label, or the casters crossed): weight per receiver cell
    stats = {'light_paths': 0, 'landed': 0, 'by_receiver': {}}
    unlit_line = landed_weight = 0.0  # Caustic weight where the light emits nothing along the straight line to x
    if medium is not None:
        stats.update(light_to_caster_in_medium=0, caster_to_receiver_in_medium=0)
    per_label = max(1, rays // len(ior_scales))
    landed = []
    for label, scale in ior_scales:
        for p, direction, weight in light_samples(light_ob, center, radius, per_label, rng):
            stats['light_paths'] += 1
            end = tracer.walk(p, direction, scale)
            if end is None or not end[2]:
                continue
            loc, receiver, crossed, vertices = end
            stats['landed'] += 1
            stats['by_receiver'][receiver.name] = stats['by_receiver'].get(receiver.name, 0) + 1
            if medium is not None:
                stats['light_to_caster_in_medium'] += segment_hits_box(vertices[0], vertices[1], *medium)
                stats['caster_to_receiver_in_medium'] += segment_hits_box(vertices[-2], vertices[-1], *medium)
            landed.append(tuple(loc))
            landed_weight += weight
            unlit_line += weight * (emission(light_ob, (loc - p).normalized()) == 0.0)
            key = cell_of(loc, cell)
            for name in (None, label, '+'.join(sorted(set(crossed)))):
                bucket = cells.setdefault(name, {})
                bucket[key] = bucket.get(key, 0.0) + weight
    seen, lit = camera_map(tracer, camera, light_ob)
    images = {name: image_of(seen, bucket, cell, res) for name, bucket in cells.items()}
    total = images.pop(None)
    through = numpy.zeros((res, res))
    for y, x, _, refracted in seen:
        through[y, x] += refracted / len(SUBPIXELS)
    main = share_mask(total, MAIN_SHARE)
    regions = {'core': bbox(share_mask(total, CORE_SHARE), CORE_PAD), 'main': bbox(main, FOOTPRINT_PAD),
        'extent': bbox(total > 0.0, 0)}
    for name, img in images.items():
        if name is not None:
            regions[f'main[{name}]'] = bbox(share_mask(img, MAIN_SHARE), FOOTPRINT_PAD)
    alone = [ob.name for ob in casters if ob.name in images]
    if len(alone) == 2:  # Pixels each caster lights alone: at least two manifold solutions there
        both = share_mask(images[alone[0]], MAIN_SHARE) & share_mask(images[alone[1]], MAIN_SHARE)
        regions['overlap[2 solutions]'] = bbox(both, FOOTPRINT_PAD)
        stats['overlap_pixels'] = int(both.sum())
    core = regions['core']
    near = ((core[0] + core[2]) / 2, (core[1] + core[3]) / 2) if core else (res / 2, res / 2)
    direct = numpy.zeros((res, res), bool)
    for y, x, _, refracted in seen:
        direct[y, x] |= not refracted
    control = None
    for share in CLEAR_SHARES:
        for kind, allowed in (('lit', lit), ('unlit', direct)):  # Unlit: a receiver seen directly, in shadow
            control = control or control_rect(allowed, share_mask(total, share), near)
            if control and 'control_kind' not in regions:
                regions['control_kind'], regions['control_clear_of_share'] = kind, share
    regions['control'] = control
    if control:
        x0, y0, x1, y1 = control
        stats['caustic_share_in_control'] = float(total[y0:y1, x0:x1].sum() / total.sum())
    labels = [label for label, _ in ior_scales if label is not None]
    if labels:
        ys, xs = numpy.mgrid[0:res, 0:res] + 0.5
        regions['centroid_by_wavelength_nm'] = {label: [round(float((images[label] * xs).sum() / images[label].sum()),
            1), round(float((images[label] * ys).sum() / images[label].sum()), 1)] for label in labels}
    stats['caustic_share_light_emits_nothing_toward_x'] = round(unlit_line / max(landed_weight, 1e-30), 4)
    world = numpy.array(landed)
    stats['hits_world_p1_p99'] = [numpy.round(numpy.percentile(world, q, axis=0), 3).tolist() for q in (1, 99)]
    stats['pixels_seen_through_caster'] = int((through > 0.5).sum())
    stats['caustic_pixels'] = int((total > 0.0).sum())
    stats['peak_over_main_mean'] = round(float(total.max() / total[main].mean()), 2) if main.any() else 0.0
    return regions, stats


# Main

def build():
    rotation, face, beam = prism_geometry()
    specs = [
        ('sms_sphere_ring', lambda n: sphere_scene(n, 0.0), {}),
        ('sms_rough_sphere', lambda n: sphere_scene(n, ROUGH_GLASS), {}),
        ('sms_medium_caustic', lambda n: sphere_scene(n, 0.0, (MEDIUM_WHOLE_LOW, MEDIUM_WHOLE_HIGH)),
            {'medium': (MEDIUM_WHOLE_LOW, MEDIUM_WHOLE_HIGH)}),
        ('sms_medium_camera', lambda n: sphere_scene(n, 0.0, (MEDIUM_CAMERA_LOW, MEDIUM_CAMERA_HIGH)),
            {'medium': (MEDIUM_CAMERA_LOW, MEDIUM_CAMERA_HIGH)}),
        ('sms_medium_world', lambda n: sphere_scene(n, 0.0, world_volume=True), {}),
        ('sms_two_spheres', two_spheres_scene, {}),
        ('sms_pool', pool_scene, {'cell': POOL_CELL}),
        ('sms_prism', lambda n: prism_scene(n, 1.0),
            {'ior_scales': tuple((f'{int(w)}', cauchy_scale(w)) for w in WAVELENGTHS), 'aim': slit_aim(),
            'rays': PRISM_RAYS}),
        ('sms_prism_nodisp', lambda n: prism_scene(n, 0.0), {'aim': slit_aim(), 'rays': PRISM_RAYS}),
        ('sms_gap_delta_x', lambda n: gap_sphere_scene(n, floor=lambda: coated_material('FloorCoated', FLOOR_GREY)), {}),
        ('sms_gap_light_away', lambda n: gap_away_scene(n, False), {}),
        ('sms_gap_light_away_spot', lambda n: gap_away_scene(n, True), {}),
        ('sms_gap_soft_disk', lambda n: gap_sphere_scene(n, lamp='SOFT_DISK'), {}),
        ('sms_gap_soft_sphere', lambda n: gap_sphere_scene(n, lamp='SPHERE'), {}),
        ('sms_gap_caster_beyond_light', lambda n: gap_sphere_scene(n, beyond=True), {}),
        ('sms_gap_mixed', lambda n: gap_sphere_scene(n, glass=lambda: mixed_glass_material('GlassMixGlossy')), {}),
        ('sms_gap_normalmap', lambda n: gap_sphere_scene(n, glass=lambda: bumped_glass_material('GlassBumped')), {}),
        ('sms_gap_anisotropic', lambda n: gap_sphere_scene(n, glass=lambda: anisotropic_glass_material('GlassAniso')), {}),
        ('sms_gap_low_bounces', lambda n: gap_sphere_scene(n, bounces=GAP_LOW_BOUNCES), {}),
        ('sms_gap_axis_pane', axis_pane_scene, {}),
        ('sms_tank_sun', lambda n: tank_scene(n, True), 'tank'),
        ('sms_tank_sun_caster', lambda n: tank_scene(n, False), 'tank'),
        ('sms_furnace', furnace_scene, None),
        ('sms_furnace_closed', furnace_closed_scene, None),
    ]
    only = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []  # Scene names to build, else all
    regions_path = f'{OUT_DIR}/regions.json'
    report = json.load(open(regions_path)) if only and os.path.exists(regions_path) else {}
    for name, make, trace in specs:
        if only and name not in only:
            continue
        made = make(name)
        scene, extra = made if isinstance(made, tuple) else (made, None)
        path = save(scene, name)
        entry = {'file': path}
        if trace == 'tank':
            regions, stats = tank_regions(scene, extra)
            entry.update(regions=regions, stats=stats)
        elif trace is not None:
            regions, stats = caustic_regions(scene, **trace)
            entry.update(regions=regions, stats=stats)
        report[name] = entry
        print('SCENE', name, json.dumps(entry))
    print('PRISM rotation_deg', round(math.degrees(rotation), 3), 'face', tuple(round(c, 4) for c in face),
        'n(400/550/700)', [round(1 + (GLASS_IOR - 1) * cauchy_scale(w), 4) for w in (400.0, 550.0, 700.0)])
    with open(regions_path, 'w') as f:
        json.dump(report, f, indent=1)


build()
