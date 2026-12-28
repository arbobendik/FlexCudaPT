# End-to-end test, run by make test: renders a lit plane, half colored and half textured, and a textured emitter under a
# sky with Flex through a render border and checks the pixels, then draws the same view through the engine's viewport
# methods and compares.
import bpy, bmesh, bpy_extras.object_utils, gc, gpu, io, math, numpy, os, struct, subprocess, sys, threading, time, types
import code, colorsys, concurrent.futures, contextlib, ctypes, fcntl, functools, select, shutil, sqlite3, tempfile
import warnings, weakref, zlib
os.environ['FLEX_NATIVE_ANEW'] = '1'  # A render's first eight launches the built-in programs', whatever ran before it
from mathutils import Color, Matrix, Vector

SIZE = 64
COLOR = (0.8, 0.2, 0.1)
TEXELS = ((1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 1))  # 2x2 texture, bottom row first
SKY = (0.1, 0.2, 0.4)

def lightpaths(scene):  # Cycles' light paths as Flex traced before reading them: 16 bounces of any kind
    c = scene.cycles
    c.max_bounces = 16
    for name in ('diffuse', 'glossy', 'transmission', 'volume', 'transparent_max'): setattr(c, name + '_bounces', 30)

def new(name, size=SIZE, samples=256, sky=SKY):  # Scene Flex renders into an EXR, size x size pixels, under the sky
    scene = bpy.data.scenes.new(name)
    scene.render.engine = 'FLEX'
    lightpaths(scene)
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.flex_samples = samples
    scene.render.image_settings.file_format = 'OPEN_EXR'
    scene.render.filepath = bpy.app.tempdir + name + '.exr'
    scene.world = bpy.data.worlds.new('sky')
    scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (*sky, 1)
    return scene

scene = new('test')
scene.render.use_border = True
scene.render.border_max_y = 0.875  # Leaves the top eighth unrendered

def opened(name, sky=SKY):  # A new scene, the window's
    bpy.context.window.scene = made = new(name, sky=sky)
    return made

def add(data, location, rotation=(0, 0, 0), into=None):  # Linked into the scene given, else scene
    ob = bpy.data.objects.new(data.name, data)
    ob.location, ob.rotation_euler = location, rotation
    (into or scene).collection.objects.link(ob)
    return ob

def shape(name, create, location, rotation=(0, 0, 0)):  # Of a bmesh operator's shape, with a Principled BSDF, returned
    data = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bm.loops.layers.uv.new()
    create(bm)
    bm.to_mesh(data)
    data.materials.append(bpy.data.materials.new(name))
    add(data, location, rotation)
    return data.materials[0].node_tree.nodes['Principled BSDF']

def plane(name, x, y=0, size=1):  # Square at height 0 with a Principled BSDF, returned
    bsdf = shape(name, lambda bm: bmesh.ops.create_grid(bm, size=size / 2, calc_uvs=True), (x, y, 0))
    data = bpy.data.meshes[name]
    data.shade_smooth()  # The colored plane's normals slightly off the face
    data.normals_split_custom_set([(0, 0.01 if name == 'colored' else 0, 1)] * len(data.loops))
    bsdf.inputs['IOR'].default_value = 1  # Pure colors: no specular
    return bsdf

# The camera looks down on [-1, 1]^2: sky above and below the planes, colored plane left, textured plane right, light
# behind the camera, black plane emitting the texture at the bottom center.
scene.camera = add(bpy.data.cameras.new('camera'), (0, 0, 1))
scene.camera.data.angle = math.pi / 2
add(bpy.data.lights.new('light', 'POINT'), (0, 0, 2)).data.energy = 1e4  # Outshines the sky's tint
colored = plane('colored', -0.5)
textured = plane('textured', 0.5)
texture = textured.id_data.nodes.new('ShaderNodeTexImage')
texture.image = bpy.data.images.new('texture', 2, 2)
texture.image.pixels.foreach_set([c for texel in TEXELS for c in (*texel, 1)])
textured.id_data.links.new(texture.outputs['Color'], textured.inputs['Base Color'])
ramp = colored.id_data.nodes.new('ShaderNodeValToRGB')  # Colors the plane, as a ramp of one color over the texture
for element in ramp.color_ramp.elements: element.color = (*COLOR, 1)
source = colored.id_data.nodes.new('ShaderNodeTexImage')
source.image = texture.image
colored.id_data.links.new(source.outputs['Color'], ramp.inputs['Fac'])
colored.id_data.links.new(ramp.outputs['Color'], colored.inputs['Base Color'])
opaque = textured.id_data.nodes.new('ShaderNodeValue')  # Rendered: alpha linked from a constant
opaque.outputs[0].default_value = 1
textured.id_data.links.new(opaque.outputs[0], textured.inputs['Alpha'])
cutout = plane('cutout', 0, 0, 4)  # Passes rays straight through: textured alpha of 0
alpha = cutout.id_data.nodes.new('ShaderNodeTexImage')
alpha.image = bpy.data.images.new('clear', 1, 1, alpha=True)
alpha.image.pixels.foreach_set((0, 0, 0, 0))
cutout.id_data.links.new(alpha.outputs['Alpha'], cutout.inputs['Alpha'])
fog = plane('fog', 0, 0, 4).id_data  # Passes rays straight through: volume only, of no density
output = fog.nodes['Material Output']
fog.links.remove(output.inputs['Surface'].links[0])
volume = fog.nodes.new('ShaderNodeVolumePrincipled')
volume.inputs['Density'].default_value = 0
fog.links.new(volume.outputs['Volume'], output.inputs['Volume'])
for name in ('cutout', 'fog'): bpy.data.objects[name].location.z = 0.5  # Between the camera and the other planes
emitter = plane('emitter', 0, -0.75, 0.5)
emitter.inputs['Base Color'].default_value = (0, 0, 0, 1)
emitter.inputs['Emission Strength'].default_value = 1
emitter.id_data.links.new(emitter.id_data.nodes.new('ShaderNodeTexImage').outputs['Color'],
    emitter.inputs['Emission Color'])
emitter.id_data.nodes['Image Texture'].image = texture.image
# Rendered through the outputs for Cycles, as versioning leaves materials saved without nodes: the one for EEVEE is not
emitter.id_data.nodes['Material Output'].target = 'CYCLES'
eevee = emitter.id_data.nodes.new('ShaderNodeOutputMaterial')
eevee.target = 'EEVEE'
emitter.id_data.links.new(emitter.id_data.nodes.new('ShaderNodeBsdfPrincipled').outputs[0], eevee.inputs['Surface'])
scene.world.node_tree.nodes['World Output'].target = 'CYCLES'
leaf = plane('leaf', 0.5, -0.75, 0.25)  # Rendered: textured alpha in the deactivated tree, emitting through Cycles'
leaf.id_data.links.new(leaf.id_data.nodes.new('ShaderNodeTexImage').outputs['Alpha'], leaf.inputs['Alpha'])
leaf.id_data.nodes['Image Texture'].image = texture.image
leaf.id_data.nodes['Material Output'].is_active_output = False
cycles = leaf.id_data.nodes.new('ShaderNodeOutputMaterial')
cycles.target = 'CYCLES'
leaf.id_data.links.new(leaf.id_data.nodes.new('ShaderNodeEmission').outputs[0], cycles.inputs['Surface'])
void = plane('void', 0.8, -0.875, 0.2).id_data  # Black: an output without a shader
void.links.remove(void.nodes['Material Output'].inputs['Surface'].links[0])
bare = plane('bare', 0.8, -0.625, 0.2).id_data  # Black: no output
bare.nodes.remove(bare.nodes['Material Output'])
for node in (node for material in bpy.data.materials for node in material.node_tree.nodes if node.type == 'TEX_IMAGE'):
    node.interpolation = 'Closest'  # Whole texels

def render(rendered=None, size=SIZE):  # The scene rendered, or the one given at its size, its pixels' colors
    rendered = rendered or scene
    bpy.ops.render.render(scene=rendered.name, write_still=True)
    return numpy.array(bpy.data.images.load(rendered.render.filepath).pixels).reshape(size, size, 4)[..., :3]

STATS = []
def stats(*args): STATS.append(args[0])
bpy.app.handlers.render_stats.append(stats)
pixels = render()
bpy.app.handlers.render_stats.remove(stats)
progress = [message for message in STATS if ' | Sample ' in message]
counts = [int(message.split('Sample ')[1].split('/')[0]) for message in progress]
assert counts[0] == 1 and counts[-1] == scene.flex_samples and all(
    0 < batch <= 64 for batch in numpy.diff([0, *counts])), 'sample progress'
assert len(counts) <= 10, 'batched progress'
assert all('Remaining:' in message and 'samples/s' in message for message in progress), 'performance stats'
# With persistent data the engine keeps its scene between renders, which still take Flex's settings as since changed
# alone: raising the samples renders what a render without persistent data does
shot = lambda: bpy.ops.render.render(scene=scene.name, write_still=True) and bpy.data.images.load(scene.render.filepath)
scene.render.use_persistent_data, samples, scene.flex_samples = True, scene.flex_samples, 1
render()
scene.flex_samples = 2
persisted = numpy.array(shot().pixels)
scene.render.use_persistent_data = False
assert numpy.array_equal(persisted, numpy.array(shot().pixels)), 'persistent settings'
scene.flex_samples = samples

def chroma(x, y, size, color):  # Whether the block of pixels has the color's hue
    mean = pixels[y + 2:y + size - 2, x + 2:x + size - 2].mean((0, 1))
    return numpy.allclose(mean / mean.sum(), numpy.array(color) / sum(color), atol=0.02)

assert numpy.allclose(pixels[:14, :20], SKY, atol=0.01) and numpy.allclose(pixels[50:56], SKY, atol=0.01), 'sky'
assert not pixels[56:].any(), 'border'
assert chroma(0, 16, 32, COLOR), 'color'
for texel, (x, y) in zip(TEXELS, ((32, 16), (48, 16), (32, 32), (48, 32))):
    assert chroma(x, y, 16, texel), f'texture {texel}'
assert not numpy.allclose(pixels[18:46, 34:62], SKY, atol=0.01), 'opaque'  # The textured plane hides the sky
for texel, (x, y) in zip(TEXELS, ((24, 0), (32, 0), (24, 8), (32, 8))):
    assert chroma(x, y, 8, texel), f'emission {texel}'
assert chroma(44, 4, 8, (1, 1, 1)), 'leaf'
# Reflecting nothing, as in Cycles: to the float noise of its evaluation, under 1e-31 where the sky lights it alone
for y in (2, 10): assert pixels[y:y + 4, 56:60].max() < 1e-20, 'black'
lit = pixels[18:46, 2:30].sum(2)  # Light sampling leaves no pixel of the colored plane dark or far off its neighbors
assert lit.min() > 0.5 * lit.mean() and lit.max() < 2 * lit.mean(), 'lighting'
# Hidden from the camera wherever it sees straight: an emitter of radiance 1 under clear glass of IOR 1, which bends no
# ray, or a cutout reads 1 seen and 0 hidden from the camera
veil = new('veil', 16, 16, (0, 0, 0))
for name, z in (('veiled', 0), ('veil', 0.5)):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=2)
    bm.to_mesh(mesh)
    mesh.materials.append(bpy.data.materials.new(name))
    veil.collection.objects.link(bpy.data.objects.new(name, mesh))
    bpy.data.objects[name].location.z = z
glass = bpy.data.materials['veil'].node_tree.nodes['Principled BSDF']
glass.inputs['Base Color'].default_value, glass.inputs['Transmission Weight'].default_value = (1, 1, 1, 1), 1
glass.inputs['IOR'].default_value, glass.inputs['Roughness'].default_value = 1, 0
glowing = bpy.data.materials['veiled'].node_tree.nodes['Principled BSDF']
glowing.inputs['Base Color'].default_value, glowing.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
glowing.inputs['Emission Strength'].default_value = 1
veil.camera = add(bpy.data.cameras.new('veil camera'), (0, 0, 0), into=veil)
veil.camera.location, veil.camera.data.angle = (0, 0, 1), math.pi / 2
for kind in ('glass', 'cutout'):  # The cutout of alpha 0, which rays pass straight through as well
    if kind == 'cutout': glass.inputs['Transmission Weight'].default_value, glass.inputs['Alpha'].default_value = 0, 0
    for hidden in (False, True):
        bpy.data.objects['veiled'].visible_camera = not hidden
        seen = render(veil, 16)[4:12, 4:12].mean()
        assert abs(seen - (0 if hidden else 1)) < 0.02, ('veil', kind, hidden, seen)
# And past the faces of a volume, scattering nothing: of density 0, or absorbing 1 per unit length over its depth of 0.6,
# where the emitter reads exp(-0.6) seen, along the rays near the middle the window takes, and 0 hidden; at 256
# samples, where Russian roulette spreads the absorber's read by about 0.008
bpy.data.objects['veil'].hide_render = True
mesh = bpy.data.meshes.new('veil box')
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1)
bm.to_mesh(mesh)
mesh.materials.append(fill := bpy.data.materials.new('veil box'))
fill.node_tree.nodes.remove(fill.node_tree.nodes['Principled BSDF'])
absorber = fill.node_tree.nodes.new('ShaderNodeVolumeAbsorption')
absorber.inputs['Color'].default_value = (0, 0, 0, 1)
fill.node_tree.links.new(absorber.outputs[0], fill.node_tree.nodes['Material Output'].inputs['Volume'])
veil.collection.objects.link(box := bpy.data.objects.new('veil box', mesh))
box.location, box.scale = (0, 0, 0.5), (4, 4, 0.6)
veil.flex_samples = 256
for density, passed in ((0, 1), (1, math.exp(-0.6))):
    absorber.inputs['Density'].default_value = density
    for hidden in (False, True):
        bpy.data.objects['veiled'].visible_camera = not hidden
        seen = render(veil, 16)[6:10, 6:10].mean()
        assert abs(seen - (0 if hidden else passed)) < 0.03, ('veil', density, hidden, seen)
# A Volume Coefficients node absorbs by its coefficients per unit length as given: absorbing (1, 2, 3) and scattering
# nothing over the depth of 0.6, the emitter reads exp(-0.6 (1, 2, 3)) per channel
bpy.data.objects['veiled'].visible_camera = True
coefficients = fill.node_tree.nodes.new('ShaderNodeVolumeCoefficients')
coefficients.inputs['Absorption Coefficients'].default_value = (1, 2, 3)
coefficients.inputs['Scatter Coefficients'].default_value = (0, 0, 0)
fill.node_tree.links.new(coefficients.outputs[0], fill.node_tree.nodes['Material Output'].inputs['Volume'])
seen = render(veil, 16)[6:10, 6:10].mean((0, 1))
assert numpy.allclose(seen, numpy.exp(-0.6 * numpy.array((1, 2, 3))), atol=0.03), ('volume coefficients', seen)

class Viewport:  # Stands in for the engine instance Blender creates for a viewport, which background mode has none of
    engine = bpy.types.RenderEngine.bl_rna_get_subclass_py('FLEX')
    start = engine.start
    restart = engine.restart
    ask = engine.ask  # A trace's two halves, which an F12 calls apart
    answer = engine.answer
    unidirectional = engine.unidirectional
    name_skipped = engine.name_skipped
    view_update = engine.view_update
    def view_draw(self, *given): assert self.engine.view_draw(self, *given) is None, 'Blender takes no value of it'
    show = getattr(engine, 'show', None)
    stopped = engine.stopped
    extent = engine.extent
    visible = [],  # Another than any scene's, of no image sequence
    upended = False  # No view drawn from a mirrored camera, as the engine's own __init__ sets it
    shared = open(os.memfd_create('flex'), 'rb', 0)
    mapped = None  # The sums' map answer() reads, as the engine's own __init__ sets it before spawning
    skipped = set()  # Of SKIPPED, those reported
    fallen = []  # Why its views are path traced where bidirectional tracing was asked
    pace = 0  # As spawn sets it
    texture = None  # As the engine's own __init__ sets it
    spawn = __init__ = engine.spawn
    def tag_redraw(self): self.redraw = True
    def tag_update(self): self.awaited = True
    def update_stats(self, _, info): self.info = info  # What the viewport shows over its view
    # A report printed, as Blender prints a viewport engine's, which has no reports list to take it
    def report(self, types, message): print(*types, message, sep=': ')
    def bind_display_space_shader(self, scene): pass
    def unbind_display_space_shader(self): pass

class Answered:  # The view's reader where trace answers in place of its renderer, given what view_draw asks
    closed = False
    def __init__(self, view, trace):
        self.process, self.trace, view._reader = view.process, trace, self
        view.ask, view.answer = lambda *asked: vars(self).update(asked=asked), lambda *_: self.traced
    def submit(self, width, height, settings, start, key):
        self.traced = self.trace(*self.asked)
        self.result = b'', b'', width, height, settings, time.monotonic() - start, key
    def wait(self): return self.result
    def close(self): self.closed = True

def exported(depsgraph=None, manifold=0):  # An exporter stand-in, the scene piped into its requests from the depsgraph
    exporter = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0, manifold=manifold)  # Its views not
    # denoised, their caustics sampled where asked
    Viewport.engine.start(exporter, depsgraph or bpy.context.evaluated_depsgraph_get())
    return exporter

def repiped(exporter, depsgraph):  # The exporter's scene piped anew from the depsgraph, its slots kept
    exporter.visible, exporter.requests = (), io.BytesIO()
    Viewport.engine.start(exporter, depsgraph)

def updated(depsgraph, id, **flags):  # A depsgraph stand-in updating the id alone, moved, unless the flags given say
    return types.SimpleNamespace(scene_eval=depsgraph.scene_eval, object_instances=depsgraph.object_instances,
        objects=depsgraph.objects, scene=depsgraph.scene, mode=depsgraph.mode, updates=[types.SimpleNamespace(id=id,
        **{'is_updated_geometry': False, 'is_updated_transform': True, 'is_updated_shading': False, **flags})])
def compiled(nodes, name, source):  # A Script node of a new text of the OSL source, compiled as Blender compiles it
    script = nodes.new('ShaderNodeScript')
    script.script = bpy.data.texts.new(name)
    script.script.write(source)
    Viewport.engine.update_script_node(types.SimpleNamespace(report=print), script)
    return script
def translated(script):  # The Script node's outputs translated, the node removed
    module['PROGRAMS'].clear()  # Translated anew, not as a node removed at the same address was
    outputs = module['translated'](script, [])
    script.id_data.nodes.remove(script)
    return outputs
def updating(handler, change=lambda: None):  # The change made and the view layer updated under the depsgraph handler
    bpy.app.handlers.depsgraph_update_post.append(handler)
    change()
    bpy.context.view_layer.update()
    bpy.app.handlers.depsgraph_update_post.remove(handler)
def rejected():  # What Blender reports on stderr meanwhile of an export raising in a depsgraph handler
    def capturing():  # The handler and the capture around the with block
        reported, stderr, export = io.StringIO(), sys.stderr, lambda _, graph: exported(graph)
        bpy.app.handlers.depsgraph_update_post.append(export)
        sys.stderr = reported
        yield reported
        sys.stderr = stderr
        bpy.app.handlers.depsgraph_update_post.remove(export)
    return contextlib.contextmanager(capturing)()

# An area light of spread under 180 degrees, whose export reads length(), alone and after a mesh: the scene exports
bpy.context.window.scene = spreading = new('spread alone')
(beam := bpy.data.lights.new('spread beam', 'AREA')).spread = math.pi / 6
spreading.collection.objects.link(beamed := bpy.data.objects.new('spread beam', beam))
beamed.location.z = 2
exported(bpy.context.evaluated_depsgraph_get())
bpy.context.window.scene = spreading = new('spread after mesh')
bmesh.ops.create_grid(grid := bmesh.new(), size=1)
grid.to_mesh(floor := bpy.data.meshes.new('spread floor'))
spreading.collection.objects.link(bpy.data.objects.new('spread floor', floor))
spreading.collection.objects.link(beamed := bpy.data.objects.new('spread beam', beam))
beamed.location.z = 2
exported(bpy.context.evaluated_depsgraph_get())
bpy.context.window.scene = scene
# EEVEE's specular shader resolves to a surface of its base color with a dielectric's specular reflection, not black
specular = bpy.data.materials.new('specular').node_tree
specular.links.new(specular.nodes.new('ShaderNodeEeveeSpecular').outputs[0],
    specular.nodes['Material Output'].inputs['Surface'])
module = Viewport.engine.start.__globals__
quality = module['quality']  # The viewport traces the render's settings, which tests set, but where it tests its own
module['quality'] = lambda scene, viewport: quality(scene, False)
surface = module['fold'](module['resolve'](specular.nodes['Material Output'].inputs['Surface']))
assert numpy.any(surface[1]) and numpy.all(surface[6] == 1.5), 'eevee specular'
# A light emitting by the -z of its incoming direction, Geometry's Incoming through a Separate XYZ, none behind: its
# power a unit away the lobe's mean over the sphere, 1 / 4, within 1%, not the none a stand-in direction (1, 1, 1) gives
lobed = bpy.data.lights.new('lobed', 'POINT')
lobed.use_nodes = True
nodes = lobed.node_tree.nodes
(down := nodes.new('ShaderNodeMath')).operation, down.inputs[1].default_value = 'MULTIPLY', -1
(lobe := nodes.new('ShaderNodeMath')).operation, lobe.inputs[1].default_value = 'MAXIMUM', 0
for a, b in ((nodes.new('ShaderNodeNewGeometry').outputs['Incoming'], (axes := nodes.new('ShaderNodeSeparateXYZ'))
        .inputs[0]), (axes.outputs['Z'], down.inputs[0]), (down.outputs[0], lobe.inputs[0]), (lobe.outputs[0],
        nodes['Emission'].inputs['Strength'])):
    lobed.node_tree.links.new(a, b)
emitted = lambda: module['lamp_power'](module['resolve'](lobed.node_tree.get_output_node('CYCLES').inputs[
    'Surface'])[4], 1e-3)
assert numpy.isclose(emitted(), 0.75, rtol=0.01), ('lamp power', emitted())  # Over its three channels
# Narrowed to directions within 0.8 degrees of -z, between the sphere's: at its floor, kept in the light tree; of
# strength 0, none
lobe.operation, lobe.inputs[1].default_value = 'SUBTRACT', 0.9999
lobed.node_tree.links.new((narrow := nodes.new('ShaderNodeMath')).outputs[0], nodes['Emission'].inputs['Strength'])
lobed.node_tree.links.new(lobe.outputs[0], narrow.inputs[0])
narrow.operation, narrow.inputs[1].default_value = 'MAXIMUM', 0
assert emitted() == 1e-3, ('narrow lamp power', emitted())
nodes['Emission'].inputs['Color'].default_value = (0, 0, 0, 1)
assert emitted() == 0, ('dark lamp power', emitted())
# One render starts one renderer, of three view layers too, though Blender calls an engine's constructor twice and makes
# engines to ask them each layer's passes
def spawns():
    counts, spawn = {}, Viewport.engine.spawn
    def counted(engine): counts[id(engine)] = counts.get(id(engine), 0) + 1; spawn(engine)
    Viewport.engine.spawn = counted
    made = new('spawns', 4, 1)
    made.collection.objects.link(camera := bpy.data.objects.new('spawns', bpy.data.cameras.new('spawns')))
    made.camera = camera
    for name in ('second', 'third'): made.view_layers.new(name)
    render(made, 4)
    Viewport.engine.spawn = spawn
    assert list(counts.values()) == [1], ('renderers per engine', counts)
spawns()
# A varying volume's majorant bounds its extinction everywhere in its box: densities of sines, cosines, a divisor of one
# sign, floors, fractions, comparisons and absolute values of 7 (x + 0.07) at the generated x, against the extinction
# the CPU shades at 10,000 points of the box; of 0.5 (x + 0.07), where sines and cosines have no extremum, by their
# ends alone, as tight as the points reach; a divisor reaching 0 has none, which makes its export raise
bounded = bpy.data.materials.new('bounded').node_tree
x, shifted, scaled, step = (bounded.nodes.new(kind) for kind in ('ShaderNodeSeparateXYZ', *3 * ('ShaderNodeMath',)))
absorber = bounded.nodes.new('ShaderNodeVolumeAbsorption')
for a, b in ((bounded.nodes.new('ShaderNodeTexCoord').outputs['Generated'], x.inputs[0]), (x.outputs[0],
        shifted.inputs[0]), (shifted.outputs[0], scaled.inputs[0]), (scaled.outputs[0], step.inputs[0]),
        (step.outputs[0], absorber.inputs['Density']), (absorber.outputs[0],
        bounded.nodes['Material Output'].inputs['Volume'])):
    bounded.links.new(a, b)
shifted.inputs[1].default_value, scaled.operation = 0.07, 'MULTIPLY'
swapped = lambda e: (('UV',) if e[0] == 'GENERATED' else (e[0], *map(swapped, e[1:]))) if isinstance(e, tuple) else e
uv, boxes = numpy.random.default_rng(0).random((10000, 2)), {'GENERATED': (numpy.zeros(3), numpy.ones(3))}
for operation, by, factor in (('SINE', 1, 7), ('COSINE', 1, 7), ('SINE', 1, 0.5), ('COSINE', 1, 0.5),
        ('DIVIDE', scaled, 7), ('FLOOR', 1, 7), ('FRACT', 1, 7), ('LESS_THAN', 3, 7), ('ABSOLUTE', 1, 7),
        ('DIVIDE', x, 7)):
    step.operation, scaled.inputs[1].default_value = operation, factor
    for link in step.inputs[1].links: bounded.links.remove(link)
    bounded.links.new(by.outputs[0], step.inputs[1]) if by in (scaled, x) else setattr(step.inputs[1], 'default_value',
        by)
    module['SIDE']['volume'] = True
    absorption, density, scatter = module['resolve'](bounded.nodes['Material Output'].inputs['Volume'])[10:13]
    module['SIDE']['volume'] = False
    extinction = 'MULTIPLY', ('SUBTRACT', ('ADD', scatter, 1), absorption), density
    box = module['bounds'](extinction, boxes, {})
    if by is x: assert box[1][0] == math.inf, 'unbounded divisor'
    else:
        shaded = module['shaded'](swapped(extinction), uv, {None: None}, {})
        assert (box[0] <= shaded).all() and (shaded <= box[1]).all(), ('bounded', operation)
        assert factor > 1 or numpy.allclose(box, (shaded.min(0), shaded.max(0)), atol=1e-3), ('ends', operation, box)
# What has no largest value is refused by the name of the node it comes from, here the last, dividing by x
assert f"'{step.name}'" in module['limitless'](bpy.data.materials['bounded'], boxes), 'limitless node named'
# A keyed density is a constant one at each frame, so that nothing tracks the volume, and one a varying density is
# multiplied by bounds it as a constant does: both had no largest value, which made their export raise
keyed = bpy.data.materials.new('keyed fog')
node, factor = (keyed.node_tree.nodes.new(kind) for kind in ('ShaderNodeVolumeScatter', 'ShaderNodeValue'))
keyed.node_tree.links.new(node.outputs[0], keyed.node_tree.nodes['Material Output'].inputs['Volume'])
node.inputs['Density'].keyframe_insert('default_value', frame=1)
node.inputs['Color'].default_value, factor.outputs[0].default_value = (1, 1, 1, 1), 3
factor.outputs[0].keyframe_insert('default_value', frame=1)
def largest():
    module['SIDE']['volume'] = True
    volume = module['resolve'](keyed.node_tree.nodes['Material Output'].inputs['Volume'])[10:13]
    module['SIDE']['volume'] = False
    module['MEDIA'][module['media_key'](keyed)] = *volume, 0
    return module['medium'](keyed, {**boxes, 'POSITION': boxes['GENERATED']})
assert largest() == 0, ('keyed density, a constant', largest())
product, spread = (keyed.node_tree.nodes.new(kind) for kind in ('ShaderNodeMath', 'ShaderNodeSeparateXYZ'))
product.operation = 'MULTIPLY'
for a, b in ((keyed.node_tree.nodes.new('ShaderNodeTexCoord').outputs['Generated'], spread.inputs[0]),
        (spread.outputs[0], product.inputs[0]), (factor.outputs[0], product.inputs[1]),
        (product.outputs[0], node.inputs['Density'])): keyed.node_tree.links.new(a, b)
assert abs(largest() - 3) < 1e-4, ('keyed factor of a varying density', largest())
# Each step a density goes through is bounded, whole and in cells: of a = 5 P - 2, b = 0.7 + 2 P.zxy and constants, P
# the generated point, each holds at 5,000 random points and on a lattice of 11^3 reaching the corners, its largest
# value above the largest there by the share at most; after a step unbounded a clamp bounds it again
P, grid, eye = ('GENERATED',), numpy.linspace(0, 1, 11), numpy.eye(3)
points = numpy.concatenate((numpy.random.default_rng(1).random((5000, 3)), numpy.stack(numpy.meshgrid(grid, grid, grid),
    -1).reshape(-1, 3)))
def shade_at(e):
    if not isinstance(e, tuple): return numpy.broadcast_to(module['triple'](e), points.shape).astype('d')
    if e == P: return points
    parts = [shade_at(part) for part in e[1:]]
    return numpy.broadcast_to([module['OPS'][e[0]](*row) for row in zip(*parts)] if 'HSL' in e[0]
        else module['OPS'][e[0]](*parts), points.shape)
a, b = ('SUBTRACT', ('MULTIPLY', P, 5), 2), ('ADD', ('MULTIPLY', module['vector'](*(('DOT_PRODUCT', P, eye[k])
    for k in (2, 0, 1))), 2), 0.7)
axis, turn, made = numpy.array((0.6, 0, 0.8)), ('DOT_PRODUCT', P, eye[0]), module['COMPOSITES']
for tag, e, share in (('multiply add', ('MULTIPLY_ADD', a, b, 0.5), 0), ('snap', ('SNAP', a, 0.7), 0), ('snap to a '
        'varying step', ('SNAP', a, b), 0.05), ('modulo', ('MODULO', a, 2), 0.01), ('modulo in a period', ('MODULO', P,
        3), 0), ('floored modulo', made['FLOORED_MODULO'](a, 0.7), 0.01), ('wrap', made['WRAP'](a, 2, -0.5), 0.01),
        ('logarithm', ('LOGARITHM', a, 2), 0), ('logarithm by base', ('LOGARITHM', b, ('ADD', P, 1.5)), 1e-5),
        ('power varying', ('POWER', b, a), 0), ('power even', ('POWER', a, 2), 0), ('power odd', ('POWER', a, 3), 0),
        ('power of either sign', ('POWER', a, ('MULTIPLY', P, 2)), 0), *((name.lower(), (name, a), 0) for name in (
        'EXPONENT', 'ARCSINE', 'ARCCOSINE', 'ARCTANGENT', 'SINH', 'COSH', 'TANH')), ('tangent', ('TANGENT', P), 0),
        ('arctan2', ('ARCTAN2', b, a), 0), ('arctan2 across', ('ARCTAN2', a, ('SUBTRACT', b, 1)), 0.01),
        ('cross product', ('CROSS_PRODUCT', b, numpy.array((1, -2, 3))), 0), ('rotation', ('ROTATE', a, axis, 0.7), 0),
        ('rotation varying', ('ROTATE', ('MULTIPLY', a, 1 - eye[0]), axis, ('MULTIPLY', turn, 600)), 0.05),
        ('hsv', ('RGB_TO_HSV', b), 0), ('from hsv', ('HSV_TO_RGB', a), 0), ('hsl', ('RGB_TO_HSL', P), 0),
        ('from hsl', ('HSL_TO_RGB', a), 0.05), ('length', made['LENGTH'](a), 0), ('normalized', made['NORMALIZE'](a),
        0.01), ('projected', made['PROJECT'](a, ('SUBTRACT', P, 0.5)), 0.3), ('clamped', module['clamp'](('DIVIDE', 0.1,
        ('SUBTRACT', P, 0.5))), 0), ('smooth maximum', made['SMOOTH_MAX'](a, numpy.zeros(3), 0.4), 0.03),
        ('smooth minimum', made['SMOOTH_MIN'](numpy.ones(3), a, 0.4), 0.03)):
    e, low, high = module['fold'](e), points.min(0), points.max(0)
    shaded, box = shade_at(e), module['bounds'](e, {'GENERATED': (low, high)}, {})
    assert (box[0] <= shaded + 1e-9).all() and (shaded <= box[1] + 1e-9).all(), ('step bounded', tag, box)
    assert box[1].max() <= shaded.max() + share * abs(shaded.max()) + 1e-6, ('step tight', tag, box, shaded.max())
    cells = module['bounds'](e, {'GENERATED': (numpy.array((low, high / 2)), numpy.array((high, high)))}, {})
    assert numpy.allclose([numpy.broadcast_to(v, (2, 3))[0] for v in cells], box), ('step in cells', tag, cells)
# Where a float's rounding jumps, both sides hold: whole numbers' floors, powers by a whole exponent as computed, a
# remainder of a large value, a period's end, a logarithm's base 1
one, large = ('MULTIPLY', ('ADD', ('MULTIPLY', P, 0), 1), 1), ('MULTIPLY', P, 1e6)
for tag, e, held in (('floor', ('FLOOR', ('MULTIPLY', P, 3)), (0, 3)), ('floor of one', ('FLOOR', one), (0, 1)),
        ('power', ('POWER', ('SUBTRACT', P, 2), one), (-2, 0)), ('remainder', ('SUBTRACT', large, ('SNAP', large, 0.3)),
        (-0.06, 0.36)), ('fraction', ('SUBTRACT', large, ('FLOOR', large)), (-0.06, 1.06)), ('period', ('MODULO',
        ('ADD', ('MULTIPLY', P, 0.1), 0.5), 0.1), (0, 0.1)), ('whole by 0', ('MODULO', ('FLOOR', P), 0), (0, 0)),
        ('base', ('LOGARITHM', P, one), (-math.inf, math.inf))):
    box = module['bounds'](e, {'GENERATED': (numpy.zeros(3), numpy.ones(3))}, {})
    assert (box[0] <= held[0]).all() and (box[1] >= held[1]).all(), ('step rounded', tag, box)
for low, high in ((math.pi / 2, 2), (1, math.pi / 2), (-math.pi / 2, 0), (1, 2)):  # A tangent at a pole or past it
    box = module['bounds'](('TANGENT', P), {'GENERATED': (numpy.full(3, low), numpy.full(3, high))}, {})
    assert box[0][0] == -math.inf and box[1][0] == math.inf, ('tangent at a pole', low, high, box)
# A texture as a density is bounded, against Blender's own, geometry nodes' of the same settings at 40,000 random
# points: each output holds, and its largest value reaches at least the share of its bound, for Voronoi's distances the
# least as cells seldom all lie far
cloud = bpy.data.meshes.new('texture points')
cloud.vertices.add(40000)
cloud.vertices.foreach_set('co', numpy.random.default_rng(2).random(120000).astype('f'))
geometry = bpy.data.node_groups.new('textures', 'GeometryNodeTree')
for way in ('INPUT', 'OUTPUT'): geometry.interface.new_socket('Geometry', in_out=way, socket_type='NodeSocketGeometry')
bpy.context.collection.objects.link(texturing := bpy.data.objects.new('texture points', cloud))
texturing.modifiers.new('textures', 'NODES').node_group = geometry
tree, socket = bpy.data.materials.new('textures').node_tree, lambda sockets, name: next(s for s in sockets
    if s.name == name and s.enabled)
fractal = {'Detail': 2.5, 'Roughness': 0.6, 'Lacunarity': 1.7, 'Randomness': 0.4}
for kind, options, values, share in (*(('Voronoi', dict(voronoi_dimensions=n, feature=feature, distance=metric,
        normalize=not detail), detail, 0.25) for n in ('2D', '3D') for feature in ('F1', 'F2', 'SMOOTH_F1',
        'DISTANCE_TO_EDGE', 'N_SPHERE_RADIUS') for metric in ('EUCLIDEAN', 'MANHATTAN', 'CHEBYCHEV', 'MINKOWSKI')
        for detail in ({}, fractal)), *(('Magic', dict(turbulence_depth=depth), {'Distortion': distortion}, 0.95)
        for depth, distortion in ((0, 0.4), (2, 1), (5, -2.5))), ('Brick', {}, {'Bias': -0.4}, 0.95),
        ('WhiteNoise', {}, {}, 0.95), ('Checker', {}, {}, 0.95), *(('Wave', dict(wave_profile=profile), {}, 0.95)
        for profile in ('SIN', 'SAW', 'TRI'))):
    made, nodes = [], geometry.nodes
    for owner, start, place in (tree, 'ShaderNodeTexCoord', 'Generated'), (geometry, 'GeometryNodeInputPosition',
            'Position'):
        owner.nodes.clear()
        made.append(node := owner.nodes.new(f'ShaderNodeTex{kind}'))
        for name, value in options.items(): setattr(node, name, value)
        for name, value in {'Scale': 25, **values}.items():
            for s in node.inputs: s.default_value = value if s.name == name and s.enabled else s.default_value
        owner.links.new(owner.nodes.new(start).outputs[place], node.inputs['Vector'])
    last = nodes.new('NodeGroupInput').outputs[0]
    for output in (outputs := [o for o in made[0].outputs if o.enabled and o.name != 'Position']):
        stored = nodes.new('GeometryNodeStoreNamedAttribute')
        stored.data_type, stored.inputs['Name'].default_value = 'FLOAT_VECTOR', output.name
        geometry.links.new(socket(made[1].outputs, output.name), socket(stored.inputs, 'Value'))
        geometry.links.new(last, stored.inputs[0])
        last = stored.outputs[0]
    geometry.links.new(last, nodes.new('NodeGroupOutput').inputs[0])
    attributes = texturing.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.attributes
    for output in outputs:
        attributes[output.name].data.foreach_get('vector', seen := numpy.empty(120000, 'f'))
        tree.links.new(output, (sink := tree.nodes.new('ShaderNodeVectorMath')).inputs[0])
        low, high = module['bounds'](module['fold'](module['resolve'](sink.inputs[0])), boxes, {})
        seen, tag = seen.reshape(-1, 3), (kind, options, output.name)
        assert (low <= seen.min(0) + 1e-4).all() and (seen.max(0) <= high + 1e-4).all(), ('texture bounded', tag, low,
            high, seen.min(0), seen.max(0))
        assert seen.max() >= share * high.max(), ('texture tight', tag, high, seen.max(0))
bpy.data.objects.remove(texturing)
# Nodes and outputs Flex does not know are named by the render's report, once each, in a group by the group: not muted
# ones, known ones, or a volume's attribute of a grid it lacks
sources = bpy.data.materials.new('skipping'), bpy.data.node_groups.new('skipping group', 'ShaderNodeTree')
sources[1].interface.new_socket('Value', in_out='OUTPUT', socket_type='NodeSocketFloat')
puts = {}
for tree, kind, name, output, target in ((sources[0].node_tree, 'TexGabor', 'cells', 'Value', 'Roughness'),
        (sources[0].node_tree, 'Bevel', 'muted', 'Normal', 'Normal'), (sources[0].node_tree, 'NewGeometry', 'geometry',
        'Pointiness', 'Metallic'), (sources[0].node_tree, 'Value', 'value', 'Value', 'IOR'), (sources[1], 'Wireframe',
        'wires', 'Factor', None), (sources[0].node_tree, 'Attribute', 'flow', 'Fac', 'Alpha')):
    puts[name] = tree.nodes.new(f'ShaderNode{kind}')
    puts[name].name, puts[name].mute = name, name == 'muted'
    if target: tree.links.new(puts[name].outputs[output], tree.nodes['Principled BSDF'].inputs[target])
puts['flow'].attribute_name = 'flow'
sources[1].links.new(puts['wires'].outputs[0], sources[1].nodes.new('NodeGroupOutput').inputs[0])
tree = sources[0].node_tree
(grouped := tree.nodes.new('ShaderNodeGroup')).node_tree = sources[1]
tree.links.new(grouped.outputs[0], tree.nodes['Principled BSDF'].inputs['Coat Weight'])
tree.links.new(tree.nodes.new('ShaderNodeVolumeScatter').outputs[0], tree.nodes['Material Output'].inputs['Volume'])
(lacking := tree.nodes.new('ShaderNodeAttribute')).attribute_name = 'density'
tree.links.new(lacking.outputs['Fac'], tree.nodes['Volume Scatter'].inputs['Density'])
module['SKIPPED'].clear()
for name in ('Surface', 'Volume'):
    module['SIDE']['volume'] = name == 'Volume'
    module['resolve'](tree.nodes['Material Output'].inputs[name])
module['SIDE']['volume'] = False
said, engine = [], types.SimpleNamespace(skipped=set())
engine.report = lambda kind, text: said.append((kind, text))
for _ in range(2): module['Flex'].name_skipped(engine)
assert len(said) == 1 and said[0][0] == {'WARNING'} and set(said[0][1].split('place: ')[1].split(', ')) == {
    "'cells' of 'skipping'", "'geometry' (Pointiness) of 'skipping'", "'wires' of 'skipping group'",
    "'flow' (Factor) of 'skipping'"}, ('skipped nodes', said)
# So are the settings that change a picture and Flex passes over, a shape's motion blur switched off and passes in a
# final render alone: a displacement drawn as a bump; not an object nor a lamp hidden from kinds of rays, nor a lamp of
# fewer bounces than the scene, which is traced so; and none of a scene without them
bpy.context.window.scene = passing = new('passing over')
data = bpy.data.meshes.new('passing over')
data.from_pydata([(0, 0, 0), (1, 0, 0), (0, 1, 0)], [], [(0, 1, 2)])
data.materials.append(matte := bpy.data.materials.new('passing over'))
passing.collection.objects.link(shy := bpy.data.objects.new('passing over', data))
passing.collection.objects.link(dim := bpy.data.objects.new('passing lamp', bpy.data.lights.new('passing lamp', 'SUN')))
def named(mode):  # What an export of the kind of render names
    graph = bpy.context.evaluated_depsgraph_get()
    exported(types.SimpleNamespace(scene_eval=graph.scene_eval, scene=graph.scene, mode=mode, updates=[],
        object_instances=graph.object_instances, view_layer=passing.view_layers[0]))
    return set(module['SKIPPED'])
assert named('RENDER') == set(), ('nothing passed over', module['SKIPPED'])
passing.cycles.film_transparent_glass = True  # Of an opaque film, which it changes nothing of
assert named('RENDER') == set(), ('glass of an opaque film', module['SKIPPED'])
passing.render.film_transparent = passing.render.use_motion_blur = passing.view_layers[0].use_pass_normal = True
shy.visible_diffuse = dim.visible_diffuse = dim.visible_volume_scatter = shy.cycles.use_deform_motion = False
dim.data.cycles.max_bounces, matte.displacement_method = 2, 'BOTH'
dim.data.update_tag()
matte.node_tree.links.new(matte.node_tree.nodes.new('ShaderNodeDisplacement').outputs[0], matte.node_tree.nodes[
    'Material Output'].inputs['Displacement'])
due = {'transparent glass of the film',
    "the displacement of 'passing over' (drawn as a bump)"}
assert named('VIEWPORT') == due, ('passed over', module['SKIPPED'])
assert named('RENDER') == due | {"the motion blur of the shape of 'passing over' switched off", 'the pass Normal'}, (
    'passed over', module['SKIPPED'])
# On a transparent film a pane of IOR 1, which Flex takes for a Transparent's, is named, one that bends light is not
pane = matte.node_tree.nodes['Principled BSDF'].inputs
pane['Transmission Weight'].default_value = 1
unbent = "'Principled BSDF' (an IOR of 1, clear on a transparent film) of 'passing over'"
for pane['IOR'].default_value, passing.render.film_transparent, says in ((1.45, True, False), (1, True, True), (1,
        False, False)):
    assert (unbent in named('VIEWPORT')) == says, ('pane of IOR 1', module['SKIPPED'])
# A Sky Texture's sun and a world's volume, whose box and lamp are the export's own, no objects of Blender's, export
for kind, input, node_input in (('ShaderNodeTexSky', 'Background', 'Color'), ('ShaderNodeVolumeScatter', 'World Output',
        'Volume')):
    bpy.context.window.scene = made = new('export stand-ins ' + kind)
    made.collection.objects.link(bpy.data.objects.new('export stand-ins', data))
    tree = made.world.node_tree
    tree.links.new(tree.nodes.new(kind).outputs[0], tree.nodes[input].inputs[node_input])
    assert struct.unpack('<I', exported().requests.getvalue()[:4]) == (module['SCENE'],), ('export stand-ins', kind)
bpy.context.window.scene = scene
# UV maps read by name: a material emitting map A plus 4 times map B of a plane's three, from a group, seen straight on,
# reads both at every pixel to the corners' values, its 1,024 samples' mean over it that at its center; beside the map
# marked for rendering, in its place, all three at once, a second material of the mesh its own; a map the mesh lacks
# reads 0; those past the three carried are named
def mapped(size=32):
    made = new('uv maps', size, 1024, (0, 0, 0))
    made.cycles.max_bounces, made.flex_denoise = 0, False
    made.collection.objects.link(camera := bpy.data.objects.new('uv maps', bpy.data.cameras.new('uv maps')))
    made.camera, camera.location.z, camera.data.type, camera.data.ortho_scale = camera, 2, 'ORTHO', 2
    sheet = bpy.data.meshes.new('uv maps')
    sheet.from_pydata([(-1, -1, 0), (0, -1, 0), (0, 1, 0), (-1, 1, 0), (1, -1, 0), (1, 1, 0)], [], [(0, 1, 2, 3),
        (1, 4, 5, 2)])
    corners = {}
    for name, (dx, dy, base) in {'one': (0.1, 0.2, 0.3), 'two': (0.2, -0.1, 0.4), 'three': (-0.1, 0.1, 0.5)}.items():
        corners[name] = lambda x, y, dx=dx, dy=dy, base=base: (base + dx * x + dy * y, base - dy * x + dx * y)
        sheet.uv_layers.new(name=name).uv.foreach_set('vector', numpy.array([corners[name](*sheet.vertices[v].co[:2])
            for v in (0, 1, 2, 3, 1, 4, 5, 2)], 'f').ravel())
    made.collection.objects.link(bpy.data.objects.new('uv maps', sheet))
    return made, sheet, corners
maps, sheet, corners = mapped()
preferences = bpy.context.preferences.addons[module['__name__']].preferences
device = preferences.device
corners |= {'': corners['one'], 'none': lambda x, y: (0 * x, 0 * y)}
def reading(names):  # A material emitting its maps' values summed, the kth times 4^k
    (material := bpy.data.materials.new('uv maps')).node_tree.nodes.remove(material.node_tree.nodes['Principled BSDF'])
    group = bpy.data.node_groups.new('uv maps', 'ShaderNodeTree')
    group.interface.new_socket('Color', in_out='OUTPUT', socket_type='NodeSocketColor')
    total = None
    for k, name in enumerate(names):
        (map := group.nodes.new('ShaderNodeUVMap')).uv_map = name
        (scaled := group.nodes.new('ShaderNodeVectorMath')).operation = 'MULTIPLY_ADD'
        scaled.inputs[1].default_value = (4 ** k,) * 3
        group.links.new(map.outputs['UV'], scaled.inputs[0])
        if total: group.links.new(total, scaled.inputs[2])
        total = scaled.outputs[0]
    group.links.new(total, group.nodes.new('NodeGroupOutput').inputs[0])
    tree = material.node_tree
    (grouped := tree.nodes.new('ShaderNodeGroup')).node_tree = group
    emission = tree.nodes.new('ShaderNodeEmission')
    tree.links.new(grouped.outputs[0], emission.inputs['Color'])
    tree.links.new(emission.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    return material
at = (numpy.arange(32) + 0.5) / 16 - 1
for left, right in ((('two',), ('three',)), (('', 'two'), ('two', 'three')), (('one', 'two', 'three'), ('none', 'two')),
        (('',), ('three', ''))):
    sheet.materials.clear()
    for names in (left, right): sheet.materials.append(reading(names))
    sheet.polygons.foreach_set('material_index', (0, 1))
    due = numpy.zeros((32, 32, 3))
    for half, names in ((at < 0, left), (at > 0, right)):
        for k, name in enumerate(names):
            due[:, half, :2] += 4 ** k * numpy.stack(corners[name](*numpy.meshgrid(at, at)), -1)[:, half]
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(maps, 32)
        assert numpy.allclose(seen, due, atol=1.5e-3 * 4 ** (max(map(len, (left, right))) - 1)), ('uv maps by name',
            preferences.device, left, right, abs(seen - due).max(0).max(0))
preferences.device = device
module['SKIPPED'].clear()
crowded = reading(('', 'one', 'two', 'three', 'four'))
module['SIDE']['reads'] = module['carried'](crowded, [('one', None, {name: 2 for name in ('one', 'two', 'three',
    'four')})])[0]
module['resolve'](crowded.node_tree.nodes['Material Output'].inputs['Surface'])
assert len(module['SKIPPED']) == 1, ('uv maps past those carried', module['SKIPPED'])
module['SIDE']['reads'] = {}
# Any attribute read by name, as Cycles' nodes read it: each kind, on points, faces or corners, up to three a material,
# or the color marked for rendering, by the Color Attribute and the Attribute node; a mesh without it reads 0,
# and alpha 0 by the first, 1 by the second; one on edges, which isn't carried, is named
random = numpy.random.default_rng(2)
kinds = {'number': ('FLOAT', 'POINT'), 'count': ('INT', 'FACE'), 'flag': ('BOOLEAN', 'FACE'), 'arrow': ('FLOAT_VECTOR',
    'CORNER'), 'pair': ('FLOAT2', 'POINT'), 'tint': ('FLOAT_COLOR', 'POINT'), 'shade': ('BYTE_COLOR', 'CORNER')}
given = {}
for name, (kind, domain) in kinds.items():
    layer = (sheet.color_attributes if 'COLOR' in kind else sheet.attributes).new(name, kind, domain)
    size = {'FLOAT2': 2, 'FLOAT_VECTOR': 3}.get(kind, 4 if 'COLOR' in kind else 1)
    layer.data.foreach_set('value' if size == 1 else 'color' if size == 4 else 'vector', random.integers(0, 2, size
        * len(layer.data)) if size == 1 and kind != 'FLOAT' else random.random(size * len(layer.data)))
    values = numpy.array([(item.value,) * 3 if size == 1 else (*(item.color if size == 4 else item.vector), 0, 0)[:4]
        for item in layer.data], 'd')
    given[name] = numpy.column_stack((values[:, :3], values[:, 3] if size == 4 else numpy.ones(len(values)))), domain
sheet.color_attributes.render_color_index = sheet.color_attributes.find('shade')
sheet.attributes.new('ridge', 'FLOAT', 'EDGE')
sheet.color_attributes.new('white', 'FLOAT_COLOR', 'CORNER').data.foreach_set('color', numpy.ones(4 * len(sheet.loops)))
given['white'] = numpy.ones((len(sheet.loops), 4)), 'CORNER'
for name in ('gray', 'pale'):  # Of three equal components
    values = numpy.column_stack((numpy.repeat(random.random((len(sheet.vertices), 1)), 3, 1),
        numpy.ones(len(sheet.vertices))))
    sheet.color_attributes.new(name, 'FLOAT_COLOR', 'POINT').data.foreach_set('color', values.ravel())
    given[name], kinds[name] = (values, 'POINT'), ('FLOAT_COLOR', 'POINT')
given['one'] = numpy.array([(*item.vector, 0, 1) for item in sheet.uv_layers['one'].uv]), 'CORNER'
def attributed(*wanted):  # A material emitting the values (type, name, output) summed, the kth times 4^k
    tree = (material := bpy.data.materials.new('attributes')).node_tree
    total = None
    for k, (kind, name, output) in enumerate(wanted):
        node = tree.nodes.new('ShaderNode' + kind)
        setattr(node, {'Attribute': 'attribute_name', 'VertexColor': 'layer_name', 'UVMap': 'uv_map'}[kind], name)
        (scaled := tree.nodes.new('ShaderNodeVectorMath')).operation = 'MULTIPLY_ADD'
        scaled.inputs[1].default_value = (4 ** k,) * 3
        tree.links.new(node.outputs[output], scaled.inputs[0])
        if total: tree.links.new(total, scaled.inputs[2])
        total = scaled.outputs[0]
    tree.links.new(total, (emission := tree.nodes.new('ShaderNodeEmission')).inputs['Color'])
    tree.links.new(emission.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    return material
clear = numpy.zeros((32, 32), bool)
def read_at(name, output, kind):  # Due at the pixels: along the triangles its faces split into, by their corners'
    if name not in given: return numpy.full((32, 32, 3), float(output == 'Alpha' and kind == 'Attribute'))
    (values, domain), seen = given[name], numpy.zeros((32, 32, 4))
    sheet.calc_loop_triangles()
    x, y = numpy.meshgrid(at, at)
    for triangle in sheet.loop_triangles:
        a, b, c = (numpy.array(sheet.vertices[v].co[:2]) for v in triangle.vertices)
        s, t = (numpy.linalg.inv(numpy.column_stack((b - a, c - a))) @ numpy.stack((x - a[0], y - a[1])).reshape(2, -1)
            ).reshape(2, 32, 32)
        weights = numpy.stack((1 - s - t, s, t), -1)
        rows = values[[triangle.polygon_index] * 3 if domain == 'FACE' else [*(triangle.vertices if domain == 'POINT'
            else triangle.loops)]]
        seen = numpy.where((weights > 0).all(-1, keepdims=True), weights @ rows, seen)
        clear[(weights > 0.08).all(-1)] = True  # Pixels no edge crosses
    return numpy.repeat(seen[..., 3:], 3, -1) if output == 'Alpha' else numpy.repeat(seen[..., :1] if kinds[name][0]
        == 'FLOAT2' else seen[..., :3].mean(-1, keepdims=True), 3, -1) if output == 'Fac' else seen[..., :3]
for wanted in ((('Attribute', 'tint', 'Color'), ('Attribute', 'tint', 'Alpha'), ('Attribute', 'pair', 'Vector')),
        (('VertexColor', 'shade', 'Color'), ('VertexColor', 'shade', 'Alpha'), ('Attribute', 'number', 'Fac')),
        (('VertexColor', 'tint', 'Color'), ('VertexColor', 'tint', 'Alpha'), ('Attribute', 'pair', 'Fac')),
        (('Attribute', 'arrow', 'Vector'), ('Attribute', 'arrow', 'Fac'), ('Attribute', 'flag', 'Color')),
        (('Attribute', 'count', 'Fac'), ('Attribute', 'number', 'Color'), ('Attribute', 'flag', 'Alpha')),
        (('Attribute', 'none', 'Color'), ('Attribute', 'none', 'Alpha'), ('VertexColor', 'none', 'Alpha')),
        (('VertexColor', 'gray', 'Color'), ('Attribute', 'tint', 'Color'), ('Attribute', 'pale', 'Fac')),
        (('VertexColor', 'shade', 'Color'), ('UVMap', 'one', 'UV'), ('Attribute', 'white', 'Color'))):
    # Three colors' nine numbers have room as two are gray, of one number each. The last beside the UV map and the
    # color marked for rendering, no number left for it: of one value, a constant
    sheet.materials.clear()
    sheet.materials.append(attributed(*wanted))
    sheet.polygons.foreach_set('material_index', (0, 0))
    due = sum(4 ** k * read_at(name, output, kind) for k, (kind, name, output) in enumerate(wanted))
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(maps, 32)
        assert clear.sum() > 500 and numpy.allclose(seen[clear], due[clear], atol=0.08), ('attributes by name',
            preferences.device, wanted, abs(seen - due)[clear].max())
preferences.device = device
module['SKIPPED'].clear()
module['SIDE']['reads'] = module['carried'](edged := attributed(('Attribute', 'ridge', 'Fac')), [('one', 'shade',
    {'ridge': 0})])[0]
module['resolve'](edged.node_tree.nodes['Material Output'].inputs['Surface'])
assert len(module['SKIPPED']) == 1, ('attribute on edges', module['SKIPPED'])
# The alpha of the marked color by an Attribute node, beside a mesh without any: its own number, 1 there
assert module['carried'](attributed(('Attribute', 'shade', 'Alpha')), [('one', 'shade', {'shade': 4}), ('one', None,
    {})])[1] == [('shade', 1, [5])], 'alpha beside a mesh without colors'
module['SIDE']['reads'] = {}
# A color taking the UVs' numbers, beside the color marked for rendering, is no place to bake over: a costly noise of it
# is shaded live, its row shared by the objects of the material, where one of a UV map there bakes
shown, scene = bpy.context.window.scene, opened('painted')
scene.camera = add(bpy.data.cameras.new('painted'), (0, 0, 3))
def painted(kind, name):  # Bakes and steps of two sheets whose material reads a noise of it and the marked color
    tree = (material := bpy.data.materials.new('painted')).node_tree
    marked, named, noise = (tree.nodes.new('ShaderNode' + n) for n in ('VertexColor', kind, 'TexNoise'))
    setattr(named, 'layer_name' if kind == 'VertexColor' else 'uv_map', name)
    marked.layer_name, bsdf = 'marked', tree.nodes['Principled BSDF']
    for output, socket in ((marked.outputs['Color'], bsdf.inputs['Base Color']), (named.outputs[0], noise.inputs[
            'Vector']), (noise.outputs[0], bsdf.inputs['Roughness'])): tree.links.new(output, socket)
    for ob in sheets: ob.data.materials.clear(), ob.data.materials.append(material)
    return struct.unpack('<11I', exported().requests.getvalue()[:44])[5:1:-3]
sheets = []
for k in range(2):
    data = bpy.data.meshes.new('painted')
    data.from_pydata([(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [], [(0, 1, 2, 3)])
    data.uv_layers.new(name='laid').uv.foreach_set('vector', (0, 0, 1, 0, 1, 1, 0, 1))
    for name in ('marked', 'other'): data.color_attributes.new(name, 'FLOAT_COLOR', 'CORNER').data.foreach_set('color',
        random.random(16) * 0.9 + 0.1 * k)
    data.color_attributes.render_color_index = 0
    sheets.append(add(data, (2 * k, 0, 0)))
(bakes, steps), (laid, _) = painted('VertexColor', 'other'), painted('UVMap', 'laid')
sheets[1].hide_render = True
assert bakes == 0 < laid and steps == painted('VertexColor', 'other')[1], ('noise of a color', bakes, laid, steps)
bpy.context.window.scene = scene = shown
# Each mesh of an object by its own marked map, as geometry nodes instance two under its name: a material naming the map
# marked on one of them alone reads it on both. And strands by the map named, per curve or at its root. The lamp before
# the meshes stays in the scene's list
bpy.context.window.scene = nested = new('uv maps nested')
nested.collection.objects.link(bpy.data.objects.new('uv maps lamp', bpy.data.lights.new('uv maps lamp', 'POINT')))
random, (held, plain) = numpy.random.default_rng(1), (reading((name,)) for name in ('one', 'two'))
tree, due = bpy.data.node_groups.new('uv maps', 'GeometryNodeTree'), []
for way in ('INPUT', 'OUTPUT'): tree.interface.new_socket('Geometry', in_out=way, socket_type='NodeSocketGeometry')
tree.links.new((joined := tree.nodes.new('GeometryNodeJoinGeometry')).outputs[0], tree.nodes.new('NodeGroupOutput')
    .inputs[0])
for marked in ('one', 'two'):
    (mesh := bpy.data.meshes.new('uv maps nested')).from_pydata([(0, 0, 0), (1, 0, 0), (0, 1, 0)], [], [(0, 1, 2)])
    mesh.materials.append(held)
    for name in ('one', 'two'):
        values = random.random(6).astype('f')
        mesh.uv_layers.new(name=name).uv.foreach_set('vector', values)
        if name == 'one': due.append(values)
    mesh.uv_layers[marked].active_render = True
    if marked == 'two':
        (source := tree.nodes.new('GeometryNodeObjectInfo')).inputs[0].default_value = bpy.data.objects.new('two', mesh)
        instanced = tree.nodes.new('GeometryNodeGeometryToInstance')
        tree.links.new(source.outputs['Geometry'], instanced.inputs[0]), tree.links.new(instanced.outputs[0],
            joined.inputs[0])
    else: nested.collection.objects.link(nest := bpy.data.objects.new('uv maps nested', mesh))
tree.links.new(tree.nodes.new('NodeGroupInput').outputs[0], joined.inputs[0])
nest.modifiers.new('nested', 'NODES').node_group = tree
(strands := bpy.data.hair_curves.new('uv maps')).add_curves([2] * 3)
strands.points.foreach_set('position', random.random(18))
for name, domain, count in (('surface_uv_coordinate', 'CURVE', 3), ('one', 'CURVE', 3), ('two', 'POINT', 6)):
    values = random.random(2 * count).astype('f')
    strands.attributes.new(name, 'FLOAT2', domain).data.foreach_set('vector', values)
    if name != 'surface_uv_coordinate': due.extend(values.reshape(3, -1)[[0, 2] if name == 'one' else [1], :2])
strands.attributes.new('material_index', 'INT', 'CURVE').data.foreach_set('value', (0, 1, 0))
for material in (held, plain): strands.materials.append(material)
nested.collection.objects.link(bpy.data.objects.new('uv maps strands', strands))
piped = (exporter := exported()).requests.getvalue()
assert [values.tobytes() in piped for values in due] == [True] * 5, ('uv maps nested', due)
assert [name for name, *_ in exporter.named] == ['uv maps lamp'], ('uv maps lamp', exporter.named)
# An area light that is a portal is no lamp: it guides the world's sampling and is invisible, by Blender's own text of it
nested.collection.objects.link(bpy.data.objects.new('gate', gate := bpy.data.lights.new('gate', 'AREA')))
for gate.cycles.is_portal, due in ((True, ['uv maps lamp']), (False, ['gate', 'uv maps lamp'])):
    gate.update_tag()
    assert sorted(name for name, *_ in exported().named) == due, ('portal', gate.cycles.is_portal)
bpy.context.window.scene = scene
# A grid read in a majorant cell past its active box reads its nearest face's voxels, as the renderer extends its faces:
# a ramp of 4 voxels 1 to 4 along x at the generated point, over the cell [1.5, 2] past it, at most the last voxel's 4
ramped = module['Grid'](numpy.arange(1, 5, dtype='f'), [4, 1, 1], ('GENERATED',))
box = module['bounds'](('GRID', ('GENERATED',), ramped), {'GENERATED': (numpy.full(3, 1.5), numpy.full(3, 2.0)),
    'CELL': True}, {})
assert box[1][0] == 4, ('grid cell past its box', box)
# Volumes under an Add or Mix Shader absorb and scatter what each does per unit length, summed or by its share, their
# asymmetries weighed by what each scatters: absorption beside scattering, two scatterers, gray and coloured, of like
# and other densities
summed = bpy.data.materials.new('summed volumes').node_tree
for kind, shares in (('Add', (1, 1)), ('Mix', (0.25, 0.75))):
    combined = summed.nodes.new(f'ShaderNode{kind}Shader')
    if kind == 'Mix': combined.inputs[0].default_value = shares[1]
    summed.links.new(combined.outputs[0], summed.nodes['Material Output'].inputs['Volume'])
    for volumes in ((('Absorption', (0.5, 0.5, 0.5), 1, 0), ('Scatter', (1, 1, 1), 1, 0.8)), (('Absorption', (0.5, 0.5,
            0.5), 1, 0), ('Scatter', (1, 1, 1), 0.1, 0.8)), (('Scatter', (1, 1, 1), 1, 0), ('Scatter', (1, 1, 1), 0.1,
            0.8)), (('Scatter', (1, 0.5, 0), 2, -0.3), ('Scatter', (0.2, 0.4, 0.9), 1, 0.6))):
        absorbs, scatters, turned = numpy.zeros(3), numpy.zeros(3), 0
        for (name, color, density, g), socket, share in zip(volumes, [*combined.inputs][-2:], shares):
            node = summed.nodes.new('ShaderNodeVolume' + name)
            node.inputs['Color'].default_value, node.inputs['Density'].default_value = (*color, 1), density
            if name == 'Scatter': node.inputs['Anisotropy'].default_value = g
            summed.links.new(node.outputs[0], socket)
            if name == 'Scatter': scatters += share * density * numpy.array(color)
            else: absorbs += share * density * (1 - numpy.array(color))
            turned += share * density * numpy.mean(color) * g
        module['SIDE']['volume'] = True
        volume = [module['fold'](x) for x in module['resolve'](summed.nodes['Material Output'].inputs['Volume'])]
        module['SIDE']['volume'] = False
        assert numpy.allclose((1 - volume[10]) * volume[11], absorbs) and numpy.allclose(volume[12] * volume[11],
            scatters) and numpy.allclose(volume[16], turned / scatters.mean()), ('summed volumes', kind, volumes,
            volume[10:13], volume[16])
# By a linked factor as well: scatterers of density 0.2 and 0.8 mixed by the generated x, beside one of 0.4, scatter
# 0.75 where x is 1 / 4
(outer := summed.nodes.new('ShaderNodeAddShader')), summed.links.new(outer.outputs[0], summed.nodes[
    'Material Output'].inputs['Volume']), summed.links.new(combined.outputs[0], outer.inputs[1])
point, x = summed.nodes.new('ShaderNodeTexCoord'), summed.nodes.new('ShaderNodeSeparateXYZ')
summed.links.new(point.outputs['Generated'], x.inputs[0]), summed.links.new(x.outputs[0], combined.inputs[0])
for density, socket in zip((0.4, 0.2, 0.8), (outer.inputs[0], *[*combined.inputs][-2:])):
    node = summed.nodes.new('ShaderNodeVolumeScatter')
    node.inputs['Color'].default_value, node.inputs['Density'].default_value = (1, 1, 1, 1), density
    summed.links.new(node.outputs[0], socket)
module['SIDE']['volume'] = True
absorption, density, scatter = module['resolve'](summed.nodes['Material Output'].inputs['Volume'])[10:13]
module['SIDE']['volume'] = False
shaded = module['shaded'](swapped(module['fold'](('MULTIPLY', scatter, density))), numpy.array([[0.25, 0.5]]), {None:
    None}, {})
assert numpy.allclose(shaded, 0.75), ('volumes summed by a linked factor', shaded)
# A Mix Shader's linked factor counts within 0 and 1 alone, as shares do: of 1.5, or -0.5, it leaves an emission of 1
# faded with a transparent surface 0, or 1, never below or above
beyond = bpy.data.materials.new('factor beyond').node_tree
faded, value = beyond.nodes.new('ShaderNodeMixShader'), beyond.nodes.new('ShaderNodeValue')
for node, socket in ((value, faded.inputs[0]), (beyond.nodes.new('ShaderNodeEmission'), faded.inputs[1]),
        (beyond.nodes.new('ShaderNodeBsdfTransparent'), faded.inputs[2]),
        (faded, beyond.nodes['Material Output'].inputs['Surface'])): beyond.links.new(node.outputs[0], socket)
for value.outputs[0].default_value, due in ((1.5, 0), (-0.5, 1), (0.25, 0.75)):
    glow = module['fold'](module['resolve'](beyond.nodes['Material Output'].inputs['Surface'])[4])
    assert numpy.allclose(glow, due), ('factor beyond', value.outputs[0].default_value, glow)
# So does a muted Fresnel's, which passes its IOR of 1.5 on, as linked
(muted := beyond.nodes.new('ShaderNodeFresnel')).mute = True
value.outputs[0].default_value = 1.5
beyond.links.new(value.outputs[0], muted.inputs['IOR'])
beyond.links.new(muted.outputs[0], faded.inputs[0])
glow = module['fold'](module['resolve'](beyond.nodes['Material Output'].inputs['Surface'])[4])
assert numpy.allclose(glow, 0), ('muted factor beyond', glow)
# An input keeps its own value where its link begins at nothing, through reroutes and muted nodes, whose own inputs'
# values do not count, as Blender drops such links, and a texture its default point; and no such node is named
def dangling():
    nodes, links = (tree := bpy.data.materials.new('dangling').node_tree).nodes, tree.links
    unread, raised, rough = (nodes.new(f'ShaderNode{kind}') for kind in ('UVMap', 'Math', 'BsdfPrincipled'))
    unread.mute, unread.uv_map, raised.mute, raised.inputs[0].default_value = True, 'none', True, 0.3
    rough.inputs['Roughness'].default_value = 0.7
    links.new(unread.outputs[0], (first := nodes.new('NodeReroute')).inputs[0])
    (read := nodes.new('ShaderNodeTexImage')).image = bpy.data.images.new('dangling', 1, 1)
    links.new(read.outputs[0], (taker := nodes.new('ShaderNodeMath')).inputs[0])
    key = lambda: module['expression_key'](module['resolve'](taker.inputs[0]))
    own, value = key(), lambda: module['fold'](module['resolve'](rough.inputs['Roughness']))
    module['SKIPPED'].clear()
    for source in (raised, unread, first, nodes.new('NodeReroute')):
        links.new(source.outputs[0], rough.inputs['Roughness']), links.new(source.outputs[0], read.inputs[0])
        assert numpy.allclose(value(), 0.7) and key() == own, ('fed by nothing', source.name, value())
    links.new(first.outputs[0], raised.inputs[0]), links.new(raised.outputs[0], rough.inputs['Roughness'])
    assert numpy.allclose(value(), 0.7) and not module['SKIPPED'], ('fed by nothing twice', value(), module['SKIPPED'])
    links.new(nodes.new('ShaderNodeValue').outputs[0], first.inputs[0])
    nodes['Value'].outputs[0].default_value = 0.2
    assert numpy.allclose(value(), 0.2), ('fed through a reroute and a muted node', value())
dangling()
# So does one its link leads to a Shader to RGB, which Cycles, without such a node, leaves out: directly, into a group,
# whose inner input then keeps its own value, not the group's, and out of one; it is named
def unshaded():
    nodes, links = (tree := bpy.data.materials.new('unshaded').node_tree).nodes, tree.links
    group = bpy.data.node_groups.new('unshaded', 'ShaderNodeTree')
    for way in ('INPUT', 'OUTPUT'): group.interface.new_socket('Value', in_out=way, socket_type='NodeSocketFloat')
    entry, leave, raised = (group.nodes.new(kind) for kind in ('NodeGroupInput', 'NodeGroupOutput', 'ShaderNodeMath'))
    raised.inputs[0].default_value, raised.inputs[1].default_value = 0.125, 0.25
    group.links.new(entry.outputs[0], raised.inputs[0]), group.links.new(raised.outputs[0], leave.inputs[0])
    (grouped := nodes.new('ShaderNodeGroup')).node_tree, made = group, nodes.new('ShaderNodeShaderToRGB')
    grouped.inputs[0].default_value, (rough := nodes['Principled BSDF'].inputs['Roughness']).default_value = 1, 0.75
    value = lambda: float(numpy.ravel(module['fold'](module['resolve'](rough)))[0])
    module['SKIPPED'].clear()
    links.new(grouped.outputs[0], rough)
    assert numpy.isclose(value(), 1.25) and not module['SKIPPED'], ('a group unlinked', value())
    links.new(made.outputs[0], grouped.inputs[0])
    assert numpy.isclose(value(), 0.375) and len(module['SKIPPED']) == 1, ('shader to rgb into a group', value())
    links.new(made.outputs[0], rough)
    assert numpy.isclose(value(), 0.75), ('shader to rgb', value())
    group.links.new(group.nodes.new('ShaderNodeShaderToRGB').outputs[0], leave.inputs[0])
    links.new(grouped.outputs[0], rough)
    assert numpy.isclose(value(), 0.75), ('shader to rgb out of a group', value())
    group.interface.new_socket('Vector', in_out='INPUT', socket_type='NodeSocketVector')
    grain, key = group.nodes.new('ShaderNodeTexNoise'), lambda: module['expression_key'](module['resolve'](rough))
    group.links.new(grain.outputs[0], leave.inputs[0])
    own = key()
    group.links.new(entry.outputs['Vector'], grain.inputs['Vector'])
    links.new(made.outputs[0], grouped.inputs['Vector'])
    assert key() == own, "a texture's point from a shader to rgb outside its group"
unshaded()
# And a linked Alpha, as Cycles': of 1.5, or -0.5, a Principled glowing by 2 covers and glows whole, or not at all, and
# mixed by half with a Transparent has half the weight, or none, the other shares passing
(solid := beyond.nodes.new('ShaderNodeBsdfPrincipled')).inputs['Emission Strength'].default_value = 2
beyond.links.new(value.outputs[0], solid.inputs['Alpha'])
beyond.links.new(solid.outputs[0], faded.inputs[1])
beyond.links.remove(faded.inputs[0].links[0])
faded.inputs[0].default_value = 0.5
constant = lambda value: numpy.ravel(module['fold'](value))[0]
for value.outputs[0].default_value, due in ((1.5, 1), (-0.5, 0), (0.25, 0.25)):
    surface = module['resolve'](faded.inputs[1])
    mixed = module['weighed'](module['closures'](beyond.nodes['Material Output'].inputs['Surface']))
    weights = [constant(weight) for weight, *_ in mixed]
    assert numpy.allclose((constant(surface[9]), constant(surface[4])), (due, 2 * due)) and min(weights) >= 0 and \
        numpy.isclose(sum(weights), 1), ('alpha beyond', value.outputs[0].default_value, surface[9], weights)
# So of a Principled's other shares, metallic, transmission, roughness and more; its sheen's weight has no most
for name in (shares := module['SHARES'] - {'Alpha'}): solid.inputs[name].default_value = 0.5
for name in sorted(shares):
    link, seen = beyond.links.new(value.outputs[0], solid.inputs[name]), []
    folded = lambda part: [*map(folded, part)] if isinstance(part, list) else module['fold'](part)
    for value.outputs[0].default_value in (1, 1.5, 0, -0.5):
        seen.append(repr(folded(module['resolve'](faded.inputs[1]))))
    assert (seen[0] == seen[1]) == (name != 'Sheen Weight') and seen[2] == seen[3] != seen[0], ('share beyond', name)
    beyond.links.remove(link)
# A color in a shader's place, linked itself or out of a group, emits and is no closure: a Diffuse beside it is alone
swatch = bpy.data.node_groups.new('colored', 'ShaderNodeTree')
swatch.interface.new_socket('Color', in_out='OUTPUT', socket_type='NodeSocketColor')
swatch.links.new(swatch.nodes.new('ShaderNodeRGB').outputs[0], swatch.nodes.new('NodeGroupOutput').inputs[0])
(grouped := beyond.nodes.new('ShaderNodeGroup')).node_tree = swatch
# A Diffuse: the Principled above is left transmitting, whose rest of the weight a black Diffuse takes
beyond.links.new(beyond.nodes.new('ShaderNodeBsdfDiffuse').outputs[0], faded.inputs[1])
for node in (beyond.nodes.new('ShaderNodeRGB'), grouped):
    beyond.links.new(node.outputs[0], faded.inputs[2])
    mixed = module['weighed'](module['closures'](beyond.nodes['Material Output'].inputs['Surface']))
    assert len(mixed) == 1 and numpy.allclose(constant(mixed[0][0]), 0.5), ('a color for a shader', node.type, mixed)
# Subsurface scattering of a closed mesh by a weight linked past 1 is of weight 1, all of it passing its face white, and
# of a scale of 0 the diffuse it is the limit of
module['SEALING']['closed'] = True
waxen = bpy.data.materials.new('waxen').node_tree
wax, exits = waxen.nodes['Principled BSDF'], waxen.nodes['Material Output'].inputs['Surface']
wax.inputs['Base Color'].default_value = 0.8, 0.5, 0.2, 1
over = waxen.nodes.new('ShaderNodeValue')
over.outputs[0].default_value = 2
waxen.links.new(over.outputs[0], wax.inputs['Subsurface Weight'])
for size, passed, color in ((0, 0, (0.8, 0.5, 0.2)), (0.1, 1, 1)):
    wax.inputs['Subsurface Scale'].default_value = size
    surface = module['fold'](module['resolve'](exits))
    assert numpy.allclose(surface[5], passed) and numpy.allclose(surface[1], color), ('subsurface weight', size, surface)
# Of a scale that varies, as an image's, the diffuse where it is 0 and the medium elsewhere, from within the medium alike
seen, other = waxen.nodes.new('ShaderNodeNewGeometry'), waxen.nodes.new('ShaderNodeInvert')
waxen.links.new(seen.outputs['Backfacing'], other.inputs['Color'])
for socket, front in ((seen.outputs['Backfacing'], (0, (0.8, 0.5, 0.2))), (other.outputs[0], (1, 1))):
    waxen.links.new(socket, wax.inputs['Subsurface Scale'])
    for side, (passed, color) in enumerate((front, (1, 1))):
        surface = [module['fold'](module['moved_to'](value, side, {}, 'BACKFACING')) for value in
            module['resolve'](exits)[:6]]
        assert numpy.allclose(surface[5], passed) and numpy.allclose(surface[1], color), ('its scale', side, surface)

# The Normal node: its Normal output its stored direction, its Dot output the cosine of its input to it, both of length
# 1 whatever theirs, an unlinked input its own value, not the surface's normal; of the surface's, seen from its front
# and back, linked; a keyframed direction read each frame; none named as unknown
def directed():  # The Normal node
    tree, fold = bpy.data.materials.new('directed').node_tree, module['fold']
    node, taker, given, geometry = (tree.nodes.new('ShaderNode' + kind) for kind in ('Normal', 'VectorMath',
        'CombineXYZ', 'NewGeometry'))
    def read(output):  # What an input linked to the output reads
        tree.links.new(output, taker.inputs[0])
        return fold(module['resolve'](taker.inputs[0]))
    module['SKIPPED'].clear()
    node.outputs['Normal'].default_value, node.inputs[0].default_value = (0, 1.5, 2), (0, 0, 0.5)
    assert numpy.allclose(read(node.outputs['Normal']), (0, 0.6, 0.8)), ('normal node', read(node.outputs['Normal']))
    assert numpy.allclose(read(node.outputs['Dot']), 0.8), ('normal node unlinked', read(node.outputs['Dot']))
    for k, value in enumerate((-3, 4, 0)): given.inputs[k].default_value = value
    tree.links.new(given.outputs[0], node.inputs[0])
    assert numpy.allclose(read(node.outputs['Dot']), 0.48), ('normal node linked', read(node.outputs['Dot']))
    tree.links.new(geometry.outputs['Normal'], node.inputs[0])
    for back, due in ((0, -0.64), (1, 0.64)):
        cosine = fold(module['mapped'](read(node.outputs['Dot']), lambda e: {('NORMAL',): numpy.array((0.6, 0, -0.8)),
            ('BACKFACING',): back}.get(e) if len(e) == 1 else None, {}))
        assert numpy.allclose(cosine, due), ('normal node of the normal', back, cosine)
    node.outputs['Normal'].keyframe_insert('default_value', frame=1)
    assert 'ANIMATED' in repr(read(node.outputs['Dot'])), ('normal node keyframed', read(node.outputs['Dot']))
    assert not module['SKIPPED'], ('normal node unknown', module['SKIPPED'])
directed()

gpu.init()
bpy.context.window.scene = scene
depsgraph = bpy.context.evaluated_depsgraph_get()
viewport = Viewport()
offscreen = gpu.types.GPUOffScreen(SIZE, SIZE, format='RGBA32F')
region = types.SimpleNamespace(width=SIZE, height=SIZE)
region_data = types.SimpleNamespace(view_matrix=scene.camera.matrix_world.inverted(),
    window_matrix=scene.camera.calc_matrix_camera(depsgraph, x=SIZE, y=SIZE), view_perspective='CAMERA')
context = types.SimpleNamespace(region=region, region_data=region_data,
    space_data=types.SimpleNamespace(camera=scene.camera, clip_end=1000))
with offscreen.bind():
    gpu.matrix.load_matrix(Matrix.Identity(4))
    # Pixel space, as in a viewport
    gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / SIZE, 2 / SIZE, 1, 1)))
    viewport.view_update(context, depsgraph)
    viewport.view_draw(context, depsgraph)
    assert 0 < viewport.memory[0] <= viewport.memory[1], 'memory stats'
    while viewport.__dict__.pop('redraw', False): viewport.view_draw(context, depsgraph)  # Until the sample limit
    drawn = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0, 'FLOAT').to_list())
    assert (viewport.texture.width, viewport.texture.height) == (SIZE, SIZE), 'viewport traced at its size, no DLSS'
    # Slow samples are each shown as traced, quick ones four at a time; frame 1 traces 1 sample and measures pace
    asked, seconds = [], 0.26
    def traced(width, height, sampling, launches, *view):
        asked.append(launches), time.sleep(launches * seconds)
        return launches, numpy.ones((height, width, 4), 'f')
    reader, viewport.pace = viewport._reader, 0
    Answered(viewport, traced)
    for seconds, scene.flex_restir in (0.26, True), (0.26, True), (0.26, False), (0, True), (0, True):
        viewport.view_draw(context, depsgraph)
    assert asked == [4, 1, 1, 1, 4], ('samples a redraw', asked)
    viewport.texture, viewport.pace, asked, seconds = None, 0, [], 0.26
    viewport.view_draw(context, depsgraph)
    assert asked == [1] and viewport.pace >= module['SLOW_SAMPLE'], ('frame 1 pace', asked, viewport.pace)
    del viewport.ask, viewport.answer, viewport.redraw
    viewport._reader = reader
    # In a window an answer is read beside the interface, and a timer redraws the view once it is there: of Blender's
    # timers, which no lock guards, the main thread alone registers any
    registered, timers = [], []
    class Windowed:  # bpy.app as in a window, its timers run below
        background = False
        def __getattr__(self, name): return getattr(bpy.app, name)
        def register(self, f, **_): registered.append(threading.current_thread()), timers.append(f)
        timers = property(lambda self: self)
    module['bpy'] = types.SimpleNamespace(**{**vars(bpy), 'app': Windowed()})
    viewport.view_draw(context, depsgraph)
    end = time.monotonic() + 60
    while 'redraw' not in vars(viewport) and time.monotonic() < end:
        timers[:] = [f for f in timers[:] if f() is not None]
        time.sleep(0.005)
    module['bpy'] = bpy
    print('VIEWPORT TIMERS', registered, vars(viewport).get('redraw'), flush=True)
    assert viewport.__dict__.pop('redraw', False) and {*registered} == {threading.main_thread()} and not timers, (
        'viewport timers', registered, timers)
scene.render.use_border = False  # The whole, whose pixels draw the viewport's random numbers
assert numpy.allclose(drawn[..., :3], render(), rtol=0.05, atol=0.01), 'viewport'
scene.render.use_border = True
# Light sampling passes through the cutout and emission it reaches is not added again: the cutout changes no light
bpy.data.objects['cutout'].hide_render = True
uncut = render()
assert numpy.allclose(uncut[18:46, 2:30].mean((0, 1)), pixels[18:46, 2:30].mean((0, 1)), rtol=0.1), 'straight through'
# A black dielectric reflects its reflectance at normal incidence tinted by its Specular Tint and scaled by its Specular
# IOR Level, as Blender's Principled defines them, the exporter folding level 1 into a factor of 2 and marking the tint
# off their defaults, unmarked at them for the shader to compile both out
colored.id_data.links.remove(colored.inputs['Base Color'].links[0])
colored.inputs['Base Color'].default_value = (0, 0, 0, 1)
colored.inputs['IOR'].default_value = 1.5
colored.inputs['Specular IOR Level'].default_value = 1
colored.inputs['Specular Tint'].default_value = (0, 1, 0, 1)
flex = sys.modules[Viewport.engine.__module__]
surface = flex.fold(flex.resolve(colored.outputs[0].links[0].to_socket))
assert surface[7][0] == 'SPECULAR' and numpy.allclose(numpy.array((surface[6], surface[7][1], surface[8])),
    ((1.5,) * 3, (0, 1, 0), (2,) * 3)), 'specular level'
# A mapping at its defaults turns no point: an image read through it folds to its read at the UV, as a noise times zero
# folds to zero, and transmitting nothing under a textured metallic, opaque; a degenerate map range of the noise times
# zero returns its To Min, as Blender 5.3 does whether its input varies or not
identities = bpy.data.materials.new('identities').node_tree
bsdf, (mapping, image, product, ranged) = identities.nodes['Principled BSDF'], (identities.nodes.new(kind) for kind in
    ('ShaderNodeMapping', 'ShaderNodeTexImage', 'ShaderNodeMath', 'ShaderNodeMapRange'))
image.image, product.operation, product.inputs[1].default_value = texture.image, 'MULTIPLY', 0
ranged.inputs['From Min'].default_value = ranged.inputs['From Max'].default_value = 0.5
ranged.inputs['To Min'].default_value, ranged.clamp = 0.3, False
identities.links.new(identities.nodes.new('ShaderNodeTexCoord').outputs['UV'], mapping.inputs['Vector'])
identities.links.new(mapping.outputs['Vector'], image.inputs['Vector'])
for output, target in ((image.outputs['Color'], bsdf.inputs['Base Color']), (image.outputs['Color'],
        bsdf.inputs['Metallic']), (identities.nodes.new('ShaderNodeTexNoise').outputs['Fac'], product.inputs[0]),
        (product.outputs[0], bsdf.inputs['Roughness']), (product.outputs[0], ranged.inputs['Value']),
        (ranged.outputs['Result'], bsdf.inputs['Emission Strength'])):
    identities.links.new(output, target)
surface = flex.fold(flex.resolve(identities.nodes['Material Output'].inputs['Surface']))
assert 'ROTATE' not in str(surface[1]) and not any(isinstance(surface[k], tuple) for k in (3, 5)), 'identities fold'
assert not isinstance(surface[4], tuple) and numpy.allclose(surface[4], 0.3), 'degenerate range to its To Min'
# Options Flex lacks render as the closest it has: Subsurface Scattering's Burley and Skin as Random Walk, which main
# read with an IOR of 0, as no subsurface; a DirectX normal map as the OpenGL one of its green inverted; a displacement
# alone as its bump. A physical conductor's color is its reflectance at normal incidence, and Principled hair's by
# melanin or absorption its transmittance per hit e^(-2 sigma), sigma by Cycles' source's formulas, at three
# values each
closest = bpy.data.materials.new('closest')
nodes, links, out = closest.node_tree.nodes, closest.node_tree.links, closest.node_tree.nodes['Material Output']
surface_of = lambda node: (links.new(node.outputs[0], out.inputs['Surface']),
    flex.fold(flex.resolve(out.inputs['Surface'])))[1]
scattering = nodes.new('ShaderNodeSubsurfaceScattering')
walk = repr(surface_of(scattering))
for falloff in ('BURLEY', 'RANDOM_WALK_SKIN'):
    scattering.falloff = falloff
    assert repr(surface_of(scattering)) == walk, ('subsurface as random walk', falloff)
diffuse, normal = nodes.new('ShaderNodeBsdfDiffuse'), nodes.new('ShaderNodeNormalMap')
links.new(normal.outputs[0], diffuse.inputs['Normal'])
normal.inputs['Color'].default_value = (0.5, 0.25, 1, 1)
opengl = repr(surface_of(diffuse))
normal.convention, normal.inputs['Color'].default_value = 'DIRECTX', (0.5, 0.75, 1, 1)
assert repr(surface_of(diffuse)) == opengl, 'directx normal map'
links.new(nodes.new('ShaderNodeTexNoise').outputs['Fac'], nodes.new('ShaderNodeDisplacement').inputs['Height'])
links.new(nodes['Displacement'].outputs[0], out.inputs['Displacement'])
links.new(nodes.new('ShaderNodeBsdfDiffuse').outputs[0], out.inputs['Surface'])  # Its normal unmapped, as bumped
programs = [(setattr(closest, 'displacement_method', method), repr(flex.shade(closest, lambda *rows, **marks: (rows,
    marks))))[1] for method in ('BUMP', 'DISPLACEMENT')]
assert 'BUMP' in programs[0] and programs[0] == programs[1], 'displacement as bump'
links.remove(out.inputs['Displacement'].links[0])
# A Bump of a noise at a constant point, as reef's water reads an attribute Flex doesn't read, is its plain normal, as
# op_BUMP bends it by no difference; of a noise at the UV, still a bump
flat, height, value = (nodes.new(kind) for kind in ('ShaderNodeBsdfDiffuse', 'ShaderNodeTexNoise', 'ShaderNodeValue'))
links.new(value.outputs[0], height.inputs['Vector'])
links.new(height.outputs['Fac'], (bump := nodes.new('ShaderNodeBump')).inputs['Height'])
links.new(bump.outputs[0], flat.inputs['Normal'])
assert surface_of(flat)[0] == ('NORMAL',), 'bump of a height no point moves'
links.new(nodes.new('ShaderNodeTexCoord').outputs['UV'], height.inputs['Vector'])
assert surface_of(flat)[0][0] == 'BUMP', 'bump of a height at the UV'
metal = nodes.new('ShaderNodeBsdfMetallic')
metal.fresnel_type, metal.inputs['IOR'].default_value, metal.inputs['Extinction'].default_value = \
    'PHYSICAL_CONDUCTOR', (0.2, 1.5, 3), (3.9, 0, 1)
n, k = (numpy.array(metal.inputs[name].default_value) for name in ('IOR', 'Extinction'))
assert numpy.allclose(surface_of(metal)[1], ((n - 1) ** 2 + k ** 2) / ((n + 1) ** 2 + k ** 2)), 'physical conductor'
hair = nodes.new('ShaderNodeBsdfHairPrincipled')
fit = lambda x: ((((0.245 * x + 5.574) * x - 10.73) * x + 2.532) * x - 0.215) * x + 5.969  # As Cycles' source has it
hair.parametrization, hair.inputs['Tint'].default_value = 'MELANIN', (1, 0.5, 0.25, 1)
tint = numpy.array(hair.inputs['Tint'].default_value[:3])
strand, spread = (nodes.new('ShaderNodeValue').outputs[0] for _ in range(2))  # In place of its random number
links.new(strand, hair.inputs['Random']), links.new(spread, hair.inputs['Random Color'])
for melanin, redness, roughness, spread.default_value, strand.default_value in ((0.2, 0, 0.3, 0, 0), (0.5, 0.5, 0.5, 0,
        1), (0.8, 1, 0.9, 0, 0.5), (0.8, 1, 0.9, 0.5, 0), (0.5, 0.5, 0.5, 1, 0.75), (0.8, 1, 0.9, 0.5, 1), (0.5, 0.5,
        0.5, 2, 0.75), (0.5, 0.5, 0.5, -1, 0.75)):
    for name, value in (('Melanin', melanin), ('Melanin Redness', redness), ('Radial Roughness', roughness)):
        hair.inputs[name].default_value = value
    m, r, x = (hair.inputs[name].default_value for name in ('Melanin', 'Melanin Redness', 'Radial Roughness'))
    m *= 1 + (2 * strand.default_value - 1) * min(max(spread.default_value, 0), 1)  # Varied before its logarithm
    sigma = -numpy.log(max(1 - m, 1e-4)) * ((1 - r) * numpy.array((0.506, 0.841, 1.653)) + r * numpy.array((0.343,
        0.733, 1.924))) + (numpy.log(tint) / fit(x)) ** 2
    assert numpy.allclose(surface_of(hair)[1], numpy.exp(-2 * sigma)), ('hair by melanin', melanin,
        spread.default_value, strand.default_value, surface_of(hair)[1], numpy.exp(-2 * sigma))
# Its color and its tint alone absorb by the roughness as varied per strand, Huang's by its one: down to none here
hair.inputs['Melanin'].default_value = 0
for hair.model, name in (('HUANG', 'Roughness'), ('CHIANG', 'Radial Roughness')):
    hair.inputs[name].default_value = 0.6
    for form, color, share, strand.default_value in ((*way, share, at) for way in (('COLOR', 'Color'),
            ('MELANIN', 'Tint')) for share in (0, 0.5, 1) for at in (0, 0.5, 1)):
        hair.parametrization, hair.inputs['Random Roughness'].default_value = form, share
        hair.inputs[color].default_value = 0.9, 0.5, 0.1, 1
        x = hair.inputs[name].default_value * (1 + (2 * strand.default_value - 1) * share)
        due = numpy.exp(-2 * (numpy.log(numpy.array(hair.inputs[color].default_value[:3])) / fit(x)) ** 2)
        assert numpy.allclose(surface_of(hair)[1], due), ('hair by a varied roughness', hair.model, color, share,
            strand.default_value, surface_of(hair)[1], due)
for name in ('Random', 'Random Color'): links.remove(hair.inputs[name].links[0])
hair.parametrization = 'ABSORPTION'
sigma = numpy.array(hair.inputs['Absorption Coefficient'].default_value)
assert numpy.allclose(surface_of(hair)[1], numpy.exp(-2 * sigma)), 'hair by absorption'
# A volume shader's Draine phase reads its α, an input named Alpha, as the phase's alone: the shader covers all of the
# surface, as under Henyey-Greenstein, where main covered a quarter of it
scatter = nodes.new('ShaderNodeVolumeScatter')
henyey = repr(surface_of(scatter))
scatter.phase, scatter.inputs['Alpha'].default_value = 'DRAINE', 0.25
assert repr(surface_of(scatter)) == henyey, 'draine alpha covers nothing'
# A coat mixed or added with a shader without one keeps its coat, of its weight halved, which main dropped
coated = nodes.new('ShaderNodeBsdfPrincipled')
coated.inputs['Coat Weight'].default_value = 0.5
for shader in (nodes.new('ShaderNodeMixShader'), nodes.new('ShaderNodeAddShader')):
    links.new(diffuse.outputs[0], shader.inputs[-2]), links.new(coated.outputs[0], shader.inputs[-1])
    assert numpy.allclose(surface_of(shader)[19][9], 0.25), ('coat mixed', shader.type)
# An Emission added to a smooth mirror leaves it the mirror, its metal and roughness, as in Cycles: main averaged them
glossy, glow, summed = (nodes.new(name) for name in ('ShaderNodeBsdfGlossy', 'ShaderNodeEmission',
    'ShaderNodeAddShader'))
glossy.inputs['Roughness'].default_value = 0
links.new(glossy.outputs[0], summed.inputs[0]), links.new(glow.outputs[0], summed.inputs[1])
assert [numpy.mean(x) for x in surface_of(summed)[2:4]] == [1, 0], 'added emission keeps the mirror'
pixels = render()
red, green, blue = pixels[18:46, 2:30].mean((0, 1))
assert green > 50 * max(red, blue), 'specular tint'
colored.inputs['Specular Tint'].default_value = (1, 1, 1, 1)
reflected = []  # At level 1, 0.5 and 0: doubled, plain and none
for level in (1, 0.5, 0):
    colored.inputs['Specular IOR Level'].default_value = level
    reflected.append(render()[18:46, 2:30].mean())
assert 1.95 < reflected[0] / reflected[1] < 2.05 and reflected[2] < 1e-3 * reflected[1], 'specular level reflectance'
colored.inputs['Specular IOR Level'].default_value = 0.5
assert not isinstance(flex.fold(flex.resolve(colored.outputs[0].links[0].to_socket))[7], tuple), 'specular defaults'
# A black cutout covering half lets half the light through to the textured plane and half its light back
alpha.image.pixels.foreach_set((0, 0, 0, 0.5))
cutout.inputs['Base Color'].default_value = (0, 0, 0, 1)
bpy.data.objects['cutout'].hide_render = False
pixels = render()
assert 0.2 < pixels[18:46, 34:62].mean() / uncut[18:46, 34:62].mean() < 0.32, 'coverage'
for ob in scene.objects: ob.hide_render = ob != scene.camera  # Nothing left to render but the sky
empty = render()[:56]
assert numpy.allclose(empty, SKY, atol=0.01), 'empty'
# A white dielectric under a white sky diffuses what its reflection leaves beside its specular, all it receives:
# each pixel 1 at any view; without ReSTIR, whose reuse it would measure besides the BSDF
bpy.data.objects['colored'].hide_render = False
colored.inputs['Base Color'].default_value = colored.inputs['Specular Tint'].default_value = (1, 1, 1, 1)
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (1, 1, 1, 1)
scene.flex_restir = False
pixels = render()
assert abs(pixels[18:46, 2:30].mean() - 1.0) < 0.002, 'furnace'
# Tinted, at its level and doubled, it returns in each channel what its tinted reflection leaves and the reflection,
# all it receives: 1 in each channel, as the white one
colored.inputs['Specular Tint'].default_value = (1, 0.08, 0.375, 1)
for level, derived in ((0.5, (1, 1, 1)), (1, (1, 1, 1))):
    colored.inputs['Specular IOR Level'].default_value = level
    assert numpy.allclose(render()[18:46, 2:30].mean((0, 1)), derived, atol=0.002), f'tinted furnace at level {level}'
colored.inputs['Specular IOR Level'].default_value, scene.flex_restir = 0.5, True
# ReSTIR keeps the furnace's light: white and tinted, the plane's block with ReSTIR minus without, over independent
# realizations (the same part of the plane at widths whose pixels draw other seeds), is zero within five standard
# errors per channel. A guard against lost or broken reuse weights (dropping the canonical sample's MIS weight takes
# 90%), not a precision test of unbiasedness: it detects shifts above about 0.24% white and 0.48% tinted red, and a
# change that only reshuffles the noise fails it with odds of about 1.6%
REALIZATIONS = tuple(SIZE * k for k in range(1, 7))
def block(width):  # Mean color of the furnace block at width pixels, the same part of the plane at each
    scene.render.resolution_x = scene.render.resolution_y = width
    k = width // SIZE
    return render(scene, width)[18 * k:46 * k, 2 * k:30 * k].mean((0, 1))
for tint in ((1, 1, 1, 1), (1, 0.08, 0.375, 1)):
    colored.inputs['Specular Tint'].default_value = tint
    shifts = []
    for width in REALIZATIONS:
        scene.flex_restir = False
        without = block(width)
        scene.flex_restir = True
        shifts.append(block(width) - without)
    shifts = numpy.array(shifts)
    assert (abs(shifts.mean(0)) < 5 * shifts.std(0, ddof=1) / len(shifts) ** 0.5).all(), f'restir furnace {tint}'
scene.render.resolution_x = scene.render.resolution_y = SIZE
# Huge, black and turned 60 degrees under the white sky, the colored plane reflects FlexLight's specular albedo at that
# angle: 0.0774 over the picture, the white sky by GGX at IOR 1.5 with Smith's G1 toward the light
colored.inputs['Base Color'].default_value = (0, 0, 0, 1)
colored.inputs['Specular Tint'].default_value, colored.inputs['Roughness'].default_value = (1, 1, 1, 1), 0.434
bpy.data.objects['colored'].location, bpy.data.objects['colored'].rotation_euler = (0, 0, 0), (math.radians(60), 0, 0)
bpy.data.objects['colored'].scale, scene.camera.data.angle = (100, 100, 1), math.radians(10)
pixels = render()[:56]
assert abs(pixels.mean() - 0.0774) < 0.001, ('grazing specular', pixels.mean())  # A roughness 0.01 off is past it
# Metallic blends a metal and a dielectric linearly: under a black ceiling, the white sky a white plane of IOR 1 passes
# halfway between them is the mean of what each passes
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.camera.data.angle, scene.flex_samples = 0.1, 16
probe = plane('probe', 0, 0, 4)
plane('ceiling', 0, 0, 100).inputs['Base Color'].default_value = (0, 0, 0, 1)
bpy.data.objects['ceiling'].location.z = 2
probe.inputs['Base Color'].default_value, probe.inputs['Roughness'].default_value = (1, 1, 1, 1), 0
def passed(metallic, transmission):  # Mean light the plane passes, its metallic and transmission weight given
    probe.inputs['Metallic'].default_value, probe.inputs['Transmission Weight'].default_value = metallic, transmission
    return render()[24:40, 24:40].mean()
metal, dielectric = passed(1, 0), passed(0, 0.5)
assert abs(passed(0.5, 0.5) - (metal + dielectric) / 2) < 0.02, 'metallic share blends linearly'
# Light sampling finds a dim emitter by the points it lights, a bright light behind them outshining it: at a sample
# every pixel is lit, where picking emitters by their power alone lights next to none
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
scene.camera.data.angle, scene.flex_samples = math.pi / 2, 1
floor = plane('floor', 0, 0, 4)
dim = plane('dim', 0, 0, 1)
dim.inputs['Base Color'].default_value, dim.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
dim.inputs['Emission Strength'].default_value = 1
bpy.data.objects['dim'].location.z, bpy.data.objects['dim'].visible_camera = 0.5, False
add(bpy.data.lights.new('bright', 'POINT'), (0, 0, -1)).data.energy = 1e6
pixels = render()[:56]
assert pixels.sum(2).min() > 0, 'many lights'
# Only the center tile emits: its nonlinear shader has zero emission at the texture's mean, like the dark tile.
mesh = bpy.data.objects['dim'].data
bm = bmesh.new()
bm.from_mesh(mesh)
uv = bm.loops.layers.uv.active
for face in bm.faces:
    for loop in face.loops: loop[uv].uv = (0.75, 0.75)  # The white texel
bmesh.ops.create_grid(bm, size=0.5, matrix=Matrix.Translation((1, 0, 0)))
bm.to_mesh(mesh)
bm.free()
mask = dim.id_data.nodes.new('ShaderNodeMath')
mask.operation, mask.use_clamp = 'SUBTRACT', True
mask.inputs[1].default_value = 0.75
dim.id_data.links.new(dim.id_data.nodes.new('ShaderNodeTexImage').outputs['Color'], mask.inputs[0])
dim.id_data.nodes['Image Texture'].image = texture.image
dim.id_data.links.new(mask.outputs[0], dim.inputs['Emission Color'])
scene.flex_restir = False
pixels = render()[:56]
assert pixels.sum(2).min() > 0, 'textured light sampling'
def mis_render(bounces, reuse):
    scene.cycles.max_bounces, scene.flex_restir = bounces, reuse
    return render()[:56]

# MIS preserves the rough BSDF's energy and the smooth dielectric's delta reflection, with and without reuse: a path's
# last ray too meets the light that shines, as Cycles' does, of which the floor mirrors its Fresnel share, looked at
# straight ((1.5 - 1) / (1.5 + 1))^2 = 0.04 of the emitter's 1, which hidden from glossy rays it lacks; the emitter
# black else, a bounce more brings nothing
bpy.data.objects['bright'].hide_render = True
dim.id_data.links.remove(dim.inputs['Emission Color'].links[0])
floor.inputs['IOR'].default_value = 1.5
scene.flex_samples = 4096
bounces = scene.cycles.max_bounces
for roughness in (0, 1):
    floor.inputs['Roughness'].default_value = roughness
    direct = mis_render(0, False)
    bpy.data.objects['dim'].visible_glossy = False
    unseen, bpy.data.objects['dim'].visible_glossy = mis_render(0, False), True
    for reuse in (False, True):
        pixels = mis_render(1, reuse)
        if roughness:
            assert numpy.isclose(pixels.mean(), direct.mean(), rtol=0.01), 'MIS energy'
        else:
            bright, more = (direct - unseen)[28:36, 28:36].mean(), (pixels - direct)[28:36, 28:36].mean()
            print('DELTA REFLECTION', bright, more, flush=True)
            assert abs(bright - 0.04) < 2e-3 and abs(more) < 2e-3, ('MIS delta reflection', bright, more)
# Even with strongly tilted shading normals MIS keeps the BSDF's energy: in a box emitting white the white floor reads
# white, with the light that directions sent to a face's wrong side carry on to, and by light samples alone: such
# normals stand for grooves, whose sides of albedo 1 lose nothing of what they send one another until it leaves, so
# that of a radiance of 1 from every way 1 leaves, not the (1 + cos) / 2 that one side alone sends above the mesh
scene.camera.data.angle = 0.3
floor.inputs['IOR'].default_value = 1
mesh = bpy.data.objects['floor'].data
mesh.shade_smooth()
mesh.normals_split_custom_set([(0.95, 0, 0.3122499)] * len(mesh.loops))
color = floor.inputs['Base Color'].default_value[:]
floor.inputs['Base Color'].default_value, bpy.data.objects['dim'].hide_render = (1, 1, 1, 1), True
box = shape('box', lambda bm: [bmesh.ops.create_cube(bm, size=4), bmesh.ops.reverse_faces(bm, faces=bm.faces[:])],
    (0, 0, 0))  # Facing in
box.inputs['Base Color'].default_value, box.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
box.inputs['Emission Strength'].default_value, box.inputs['IOR'].default_value = 1, 1  # No specular: it reads 1 alone
for reuse in (False, True):
    assert numpy.isclose(mis_render(1, reuse).mean(), 1, rtol=0.01), 'MIS shading normals'
assert numpy.isclose(mis_render(0, False).mean(), 1, rtol=0.01), 'light sampling shading normals'
floor.inputs['Base Color'].default_value, bpy.data.objects['dim'].hide_render = color, False
bpy.data.objects['box'].hide_render = True
mesh.normals_split_custom_set([(0, 0, 1)] * len(mesh.loops))
# Blender's Translucent BSDF transmits diffusely: a white sheet lit only by an emitter of radiance 1 below it reads, by
# light sampling alone and beside BSDF hits, that emitter's view factor through its back, where reflecting it read none,
# and mixed half with a white diffuse half of it; inside a box emitting white it reads white from either side, its
# shading normals strongly tilted
shown = [ob for ob in scene.objects if not ob.hide_render]
for ob in shown: ob.hide_render = ob != scene.camera
sheet = shape('sheet', lambda bm: bmesh.ops.create_grid(bm, size=2, calc_uvs=True), (0, 0, 0))
nodes, links = sheet.id_data.nodes, sheet.id_data.links
translucent, diffuse, both = (nodes.new(kind) for kind in ('ShaderNodeBsdfTranslucent', 'ShaderNodeBsdfDiffuse',
    'ShaderNodeMixShader'))
translucent.inputs['Color'].default_value = diffuse.inputs['Color'].default_value = (1, 1, 1, 1)
links.new(diffuse.outputs[0], both.inputs[1]), links.new(translucent.outputs[0], both.inputs[2])
lamp = shape('lamp', lambda bm: bmesh.ops.create_grid(bm, size=2, calc_uvs=True), (0, 0, -0.25))
lamp.inputs['Base Color'].default_value, lamp.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
lamp.inputs['Emission Strength'].default_value, lamp.inputs['IOR'].default_value = 1, 1
s = 2 / math.hypot(2, 0.25)
view = 4 / math.pi * s * math.atan(s)  # Of the lamp's square from the sheet's center
# Only a translucent color marks its program, through a mix too, so the shader compiles it out of other scenes
assert not isinstance(flex.fold(flex.resolve(nodes['Material Output'].inputs['Surface']))[13], tuple), 'opaque unmarked'
for shader, share in ((translucent, 1), (both, 0.5)):
    links.new(shader.outputs[0], nodes['Material Output'].inputs['Surface'])
    assert flex.marks(flex.fold(flex.resolve(nodes['Material Output'].inputs['Surface']))[13], 'TRANSLUCENT'), 'marked'
    for depth in (0, 1):
        assert numpy.isclose(mis_render(depth, False).mean(), share * view, rtol=0.02), 'translucent from behind'
    # Reused too: ReSTIR's connections through the sheet are the diffuse lobe's, refracting
    assert numpy.isclose(mis_render(1, True).mean(), share * view, rtol=0.02), 'translucent from behind, reused'
bpy.data.objects['lamp'].hide_render = True
shell = shape('shell', lambda bm: [bmesh.ops.create_cube(bm, size=6), bmesh.ops.reverse_faces(bm, faces=bm.faces[:])],
    (0, 0, 0))  # Facing in
shell.inputs['Base Color'].default_value, shell.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
shell.inputs['Emission Strength'].default_value, shell.inputs['IOR'].default_value = 1, 1
bpy.data.meshes['sheet'].shade_smooth()
bpy.data.meshes['sheet'].normals_split_custom_set([(0.95, 0, 0.3122499)] * 4)
for shader in (translucent, both):
    links.new(shader.outputs[0], nodes['Material Output'].inputs['Surface'])
    for side in (1, -1):
        scene.camera.location.z, scene.camera.rotation_euler.x = side, math.pi * (side < 0)
        assert numpy.isclose(mis_render(1, False).mean(), 1, rtol=0.01), 'translucent furnace'
        assert numpy.isclose(mis_render(1, True).mean(), 1, rtol=0.01), 'translucent furnace, reused'
scene.camera.location.z, scene.camera.rotation_euler.x = 1, 0
bpy.data.meshes['sheet'].normals_split_custom_set([(0.6, 0, 0.8)] * 4)
# White subsurface scattering of mean free path 0.1 fills a closed slab 0.05 thick, lit from behind by the lamp, which
# glows through it, while the open sheet of the same material keeps its diffuse; a closed sphere of it in the emitting
# box returns at most what it receives, short by the walks the bounces cut
sss = shape('sss', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 0))
bpy.data.objects['sss'].scale = (4, 4, 0.05)
sss.inputs['Subsurface Weight'].default_value, sss.inputs['Subsurface Scale'].default_value = 1, 0.1
sss.inputs['Base Color'].default_value, sss.inputs['Subsurface Radius'].default_value = (1, 1, 1, 1), (1, 1, 1)
links.new(sss.outputs[0], nodes['Material Output'].inputs['Surface'])  # The sheet's too
bpy.data.meshes['sheet'].materials[0] = bpy.data.objects['sss'].active_material
for name, hidden in (('shell', True), ('lamp', False), ('sheet', True)): bpy.data.objects[name].hide_render = hidden
through = mis_render(bounces, False).mean()
print('SUBSURFACE through', through, flush=True)
assert through > 0.05, 'subsurface through a closed slab'
bpy.data.objects['sss'].hide_render, bpy.data.objects['sheet'].hide_render = True, False
print('SUBSURFACE open sheet', mis_render(bounces, False).mean(), flush=True)
assert mis_render(bounces, False).mean() < 0.01, 'open subsurface diffuse'
bpy.data.objects['sheet'].modifiers.new('solid', 'SOLIDIFY').thickness = 0.05  # Closed by a modifier, it fills
solid = mis_render(bounces, False).mean()
print('SUBSURFACE solidified sheet', solid, flush=True)
assert solid > 0.05, 'subsurface through a sheet a modifier closes'
bpy.data.objects['sheet'].modifiers.clear()
bpy.data.objects['sheet'].hide_render, bpy.data.objects['lamp'].hide_render = True, True
bpy.data.objects['shell'].hide_render, bpy.data.objects['sss'].hide_render = False, False
bpy.data.objects['sss'].scale, bpy.data.objects['sss'].location.z = (1, 1, 1), -0.6  # A cube, its top 0.1 below
furnace = mis_render(bounces, False).mean()
print('SUBSURFACE furnace', furnace, flush=True)
assert furnace <= 1.005, 'subsurface furnace'
for ob in scene.objects: ob.hide_render = ob not in shown
scene.camera.data.angle, floor.inputs['IOR'].default_value = math.pi / 2, 1.5
# Light sampling where the estimated diffuse share exceeds 0.04 or roughness exceeds 0.2: metal of roughness 0.3 and
# rough transmission below the face sample lights
scene.camera.data.angle = 0.3
for metallic, transparency, roughness, height in ((1, 0, 0.3, 0.5), (0, 1, 0.6, -0.5)):
    floor.inputs['Metallic'].default_value, floor.inputs['Transmission Weight'].default_value = metallic, transparency
    floor.inputs['Roughness'].default_value, bpy.data.objects['dim'].location.z = roughness, height
    direct = mis_render(0, False)
    assert direct.mean() > 0, 'continuous light sampling'
    for reuse in (False, True):
        pixels = mis_render(1, reuse)
        assert numpy.isclose(pixels.mean(), direct.mean(), rtol=0.02), \
            f'MIS continuous lobes {metallic, transparency, reuse}: {pixels.mean()} vs {direct.mean()}'
# Metal of roughness 0.1 takes no light sample but at its last bounce, whose BSDF ray is not traced: it gathers its
# light by its BSDF alone, as much over all bounces as light sampling gave it, 0.79955 (16 disjoint images under the
# former rule; 0.0001 an image)
floor.inputs['Metallic'].default_value, floor.inputs['Transmission Weight'].default_value = 1, 0
floor.inputs['Roughness'].default_value, bpy.data.objects['dim'].location.z = 0.1, 0.5
assert mis_render(0, False).any(), 'smooth metal samples light at its last bounce'
gathered = mis_render(bounces, False).mean()
assert abs(gathered - 0.79955) < 0.0005, ('smooth metal by its BSDF', gathered)
floor.inputs['Metallic'].default_value = floor.inputs['Transmission Weight'].default_value = 0
floor.inputs['Roughness'].default_value, bpy.data.objects['dim'].location.z = 1, 0.5
scene.camera.data.angle = math.pi / 2
# Rough IOR-1 transmission has the same masking in shadow visibility and BSDF paths, including partial coverage.
bpy.data.objects['cutout'].hide_render, bpy.data.objects['cutout'].location.z = False, 0.25
cutout.inputs['Base Color'].default_value = (1, 1, 1, 1)
cutout.inputs['Transmission Weight'].default_value, cutout.inputs['Roughness'].default_value = 1, 1
mesh = bpy.data.objects['cutout'].data
mesh.shade_smooth()
mesh.normals_split_custom_set([(0.6, 0, 0.8)] * len(mesh.loops))
direct = mis_render(1, False)
for reuse in (False, True):
    pixels = mis_render(3, reuse)
    assert numpy.isclose(pixels.mean(), direct.mean(), rtol=0.01), 'MIS straight transmission'
# Light sampling passes a half metallic white cutout as a dielectric one of a quarter its color: straight through,
# transmission (1 - metallic) sqrt(albedo) per crossing, 0.5 both; the cutout, half covering, rough and of IOR 1, set
# here, and the light it passes not black
alpha.image.pixels.foreach_set((0, 0, 0, 0.5))
bpy.data.objects['cutout'].hide_render, bpy.data.objects['cutout'].visible_camera = False, False
cutout.inputs['Transmission Weight'].default_value, cutout.inputs['Roughness'].default_value = 1, 1
cutout.inputs['IOR'].default_value, cutout.inputs['Base Color'].default_value = 1, (1, 1, 1, 1)
cutout.inputs['Metallic'].default_value = 0.5
metal = mis_render(0, False)
cutout.inputs['Base Color'].default_value, cutout.inputs['Metallic'].default_value = (0.25, 0.25, 0.25, 1), 0
assert metal.mean() > 0.05 and numpy.isclose(mis_render(0, False).mean(), metal.mean(), rtol=0.01), (
    'metallic straight transmission', metal.mean())
scene.cycles.max_bounces = bounces
scene.flex_restir = True
# Through a slab of white glass of IOR 1 and depth 0.5 under the white sky, a Volume Absorption of the color and density 1
# passes its transmittance over unit distance, exp(color - 1), to the power of depth, as FlexLight's Beer's law
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (1, 1, 1, 1)
scene.camera.data.angle, scene.flex_samples = 0.1, 16
glass = shape('slab', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 0))
bpy.data.objects['slab'].scale = (4, 4, 0.5)
glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0
glass.inputs['Base Color'].default_value, glass.inputs['IOR'].default_value = (1, 1, 1, 1), 1
absorption = glass.id_data.nodes.new('ShaderNodeVolumeAbsorption')
absorption.inputs['Color'].default_value = (*COLOR, 1)
glass.id_data.links.new(absorption.outputs[0], glass.id_data.nodes['Material Output'].inputs['Volume'])
pixels = render()[24:40, 24:40]
assert numpy.allclose(pixels.mean((0, 1)), numpy.exp(numpy.array(COLOR) - 1) ** 0.5, rtol=0.02), 'absorption'
# From inside the slab, 0.25 above its bottom face, the camera sees the sky through that depth of it, and an emitter in
# the slab 0.15 below it through that depth: its rays start at its clip start, made short of those
scene.camera.location.z, scene.camera.data.clip_start = 0, 1e-3
pixels = render()[24:40, 24:40]
assert numpy.allclose(pixels.mean((0, 1)), numpy.exp(numpy.array(COLOR) - 1) ** 0.25, rtol=0.02), 'camera in a volume'
mesh = bpy.data.objects['slab'].data  # Its first face of a material filling no volume, the slab's others still filling it
plain = mesh.materials[0].copy()
plain.node_tree.links.remove(plain.node_tree.nodes['Material Output'].inputs['Volume'].links[0])
mesh.materials.append(plain)
mesh.polygons[0].material_index = 1
pixels = render()[24:40, 24:40]
assert numpy.allclose(pixels.mean((0, 1)), numpy.exp(numpy.array(COLOR) - 1) ** 0.25, rtol=0.02), \
    'camera in a volume of a later slot'
mesh.polygons[0].material_index = 0
inner = plane('inner', 0, 0, 1)
inner.inputs['Base Color'].default_value, inner.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
inner.inputs['Emission Strength'].default_value = 1
bpy.data.objects['inner'].location.z = -0.15
pixels = render()[24:40, 24:40]
assert numpy.allclose(pixels.mean((0, 1)), numpy.exp(numpy.array(COLOR) - 1) ** 0.15, rtol=0.02), \
    'camera in a volume around an emitter'
bpy.data.objects['inner'].hide_render = True
# Scattering instead, the slab passes the white sky's light on whole, a furnace
scatter = glass.id_data.nodes.new('ShaderNodeVolumeScatter')
glass.id_data.links.new(scatter.outputs[0], glass.id_data.nodes['Material Output'].inputs['Volume'])
pixels = render()[24:40, 24:40]
assert abs(pixels.mean() - 1) < 0.02, 'camera in a scattering volume'
scene.camera.location.z, scene.camera.data.clip_start = 1, 0.1
# Colored instead, the slab tints the light by the square root of its base color at each of its two sides, by the color
# once
glass.id_data.links.remove(glass.id_data.nodes['Material Output'].inputs['Volume'].links[0])
glass.inputs['Base Color'].default_value = (*COLOR, 1)
pixels = render()[24:40, 24:40]
assert numpy.allclose(pixels.mean((0, 1)), numpy.array(COLOR), rtol=0.02), 'glass'
# A long glass prism needs repeated total internal reflections to reach the white sky instead of turning black.
bpy.data.objects['slab'].location, bpy.data.objects['slab'].scale = (0, 0, -10), (1, 1, 20)
glass.inputs['Base Color'].default_value, glass.inputs['IOR'].default_value = (1, 1, 1, 1), 1.45
matrix = scene.camera.matrix_world.copy()
scene.camera.location, scene.camera.rotation_euler = (1, 0, 1), (0, math.pi / 4, 0)
pixels = render()[24:40, 24:40]
assert pixels.mean() > 0.9, 'glass internal reflections at default bounces'
# Faceted by noise under smooth normals and short enough for the bounces, it stays clear: directions sampled to the wrong
# side of a face carry on, losing and gaining no light
prism, flat = bpy.data.objects['slab'], bpy.data.objects['slab'].data
prism.data, prism.location, prism.scale = flat.copy(), (0, 0, -2), (1, 1, 4)
bm = bmesh.new()
bm.from_mesh(prism.data)
bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=6, use_grid_fill=True)
noise = numpy.random.default_rng(1)
for vertex in bm.verts: vertex.co = (*(numpy.array(vertex.co) + noise.normal(0, 0.02, 3)),)
bm.to_mesh(prism.data)
prism.data.shade_smooth()
pixels = render()[24:40, 24:40]
assert (pixels.mean(2) > 0.05).all() and 0.85 < pixels.mean() < 1.01, 'faceted glass internal reflections'
# So does a white metal normal-mapped by noise under the white sky, whose normals, all but level, stand for grooves many
# times as deep as wide: all light leaves them, however many bounces it takes, each pixel within its noise of 1; of a
# metal of 0.8 less than one bounce's share, and black nowhere
prism.data, prism.hide_render = flat, True
metal = plane('metal', 0, 0, 2)
metal.inputs['Metallic'].default_value, metal.inputs['Roughness'].default_value = 1, 0.2
relief, mapped = metal.id_data.nodes.new('ShaderNodeTexNoise'), metal.id_data.nodes.new('ShaderNodeNormalMap')
relief.inputs['Scale'].default_value = 8
metal.id_data.links.new(relief.outputs['Color'], mapped.inputs['Color'])
metal.id_data.links.new(mapped.outputs[0], metal.inputs['Normal'])
scene.flex_samples = 1024
for color, least, low, high in ((0.8, 0.02, 0.4, 0.84), (1, 0.9, 0.99, 1.01)):
    metal.inputs['Base Color'].default_value = (color,) * 3 + (1,)
    pixels = render()[24:40, 24:40]
    print('NORMAL MAPPED METAL', color, pixels.mean(), 'least', pixels.mean(2).min(), flush=True)
    assert (pixels.mean(2) > least).all() and low < pixels.mean() < high, ('normal-mapped metal', color, pixels.mean())
scene.flex_samples = 16
# Nor does a flat one all but a mirror glow or lose any, whose facets' slopes go under what a float tells apart
metal.id_data.links.remove(metal.inputs['Normal'].links[0])
for preferences.device in ('OPTIX', 'VULKAN'):
    for metal.inputs['Roughness'].default_value in (1e-4, 1e-3, 2e-3, 0.01):
        pixels = render()[24:40, 24:40]
        print('WHITE METAL', preferences.device, metal.inputs['Roughness'].default_value, pixels.mean(), pixels.max(), flush=True)
        assert numpy.allclose(pixels, 1, atol=0.01), ('white metal near a mirror', preferences.device,
            metal.inputs['Roughness'].default_value, pixels.mean(), pixels.max())
preferences.device = device
bpy.data.objects['metal'].hide_render, prism.hide_render = True, False
scene.camera.matrix_world = matrix
# Both MIS strategies absorb the same light through straight glass, even when hidden from the primary ray.
for ob in scene.objects: ob.hide_render = ob not in (scene.camera, bpy.data.objects['floor'], bpy.data.objects['dim'])
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
scene.camera.data.angle, scene.flex_samples = 0.3, 4096
floor.inputs['IOR'].default_value = 1
clear = mis_render(0, False)
slab = bpy.data.objects['slab']
slab.location.z, slab.scale, slab.hide_render, slab.visible_camera = 0.25, (4, 4, 0.1), False, False
glass.inputs['Base Color'].default_value, glass.inputs['IOR'].default_value = (1, 1, 1, 1), 1
absorption.inputs['Density'].default_value = 8
glass.id_data.links.new(absorption.outputs[0], glass.id_data.nodes['Material Output'].inputs['Volume'])
direct = mis_render(0, False)
ratio = direct.mean((0, 1)) / clear.mean((0, 1))
assert 0 < ratio[2] < ratio[1] < ratio[0] < 0.9, f'shadow absorption: {ratio}'
for reuse in (False, True):
    pixels = mis_render(3, reuse)
    assert numpy.allclose(pixels.mean((0, 1)), direct.mean((0, 1)), rtol=0.01), 'MIS shadow absorption'
scene.cycles.max_bounces = bounces

# Camera controls remain visible with Flex selected; a small emitter on black measures its lens's bokeh.
context = types.SimpleNamespace(engine='FLEX', camera=scene.camera.data)
for name in ('DATA_PT_lens', 'DATA_PT_camera', 'DATA_PT_camera_dof', 'DATA_PT_camera_dof_aperture'):
    assert getattr(bpy.types, name).poll(context), name
panel = bpy.types.RENDER_PT_flex  # Shown on the render tab, the viewport's and renders' beneath, ReSTIR's under each
assert getattr(panel, 'bl_context', None) == 'render' and panel.poll(context), 'Flex panel'
for kind in ('viewport', 'render'):
    sampled, restir = (getattr(bpy.types, f'RENDER_PT_flex_{kind}{part}') for part in ('', '_restir'))
    assert sampled.bl_parent_id == 'RENDER_PT_flex' and restir.bl_parent_id == f'RENDER_PT_flex_{kind}' and all(
        getattr(shown, 'bl_context', None) == 'render' for shown in (sampled, restir)), ('panels', kind)
# Each quality setting has a viewport copy of its default, which the viewport traces and its panel draws; renders theirs
module['quality'], split = quality, new('split')
assert all(getattr(split, 'flex_preview_' + name[5:]) == getattr(split, name) for name in flex.QUALITY
    if name != 'flex_samples'), 'viewport defaults'
split.flex_preview_paths, split.flex_preview_samples = 2, 8
assert flex.settings(split, True, 'OPTIX', 64, 64)[4] == 2 and \
    flex.settings(split, False, 'OPTIX', 64, 64)[4] == 1 and flex.sampling(split, True, True)[0] == 8 and \
    flex.sampling(split, False, False)[0] == 256, 'viewport settings'
# Caustics by SMS off by default, Settings.manifold 0, and its starting guesses where checked, 1 by default, which the
# panel draws only there
assert flex.settings(split, False, 'OPTIX', 64, 64)[12] == 0 and not split.flex_preview_manifold, 'caustics default'
split.flex_manifold = True
assert flex.settings(split, False, 'OPTIX', 64, 64)[12] == 1 and flex.settings(split, True, 'OPTIX', 64, 64)[12] == 0, \
    'caustics checked'
assert not flex.settings(split, False, 'OPTIX', 64, 64)[14], 'opaque film by default'
split.render.film_transparent = True  # The same of both, its place before the output's size and scale
assert flex.settings(split, False, 'OPTIX', 64, 64)[14] and flex.settings(split, True, 'VULKAN', 64, 64)[14] and \
    flex.settings(split, False, 'OPTIX', 64, 32)[15:] == (0, 4, 0, 64, 32), 'transparent film'
split.view_layers[0].use_pass_z, split.view_layers[0].pass_alpha_threshold = True, 0.25
assert flex.settings(split, False, 'OPTIX', 64, 64, split.view_layers[0])[15] == 0x3e800001 and not flex.settings(split,
    True, 'OPTIX', 64, 64)[15], 'passes of a render alone'
split.flex_manifold_guesses = 3
assert flex.settings(split, False, 'OPTIX', 64, 64)[12] == 3, 'caustics by three starting guesses'
for viewport, prefix in ((True, 'flex_preview_'), (False, 'flex_')):
    flex.Sampling.draw(types.SimpleNamespace(layout=(layout := types.SimpleNamespace(drawn=[], row=lambda: layout,
        column=lambda: layout, prop=lambda _, name, **__: layout.drawn.append(name))), viewport=viewport),
        types.SimpleNamespace(scene=split))
    assert layout.drawn == [prefix + name for name in ('samples', 'paths', 'noise_size', 'manifold',
        *['manifold_guesses'] * (not viewport), 'light_paths', 'denoise')] + ['flex_preview_denoiser'] * viewport, \
        prefix
split.flex_manifold_guesses, split.flex_manifold = 1, False
# Light rays per sample 2^18 by default, sent rounded down to whole bundles of 64, at least one; their bounces 4 by default,
# sent at most the scene's Total bounces. The panel shows under the setting how many are traced, at most one a pixel: of a
# render of 64 x 64 or 64 x 32 pixels, of the largest rendered viewport, of those asked without one
assert split.flex_light_path_count == 1 << 18 and split.flex_light_bounces == 4, 'light ray defaults'
assert [flex.light_rays(n) for n in (1, 63, 64, 100, 262143, 1 << 30)] == [64, 64, 64, 64, 262080, 1 << 29], \
    'light rays rounded'
split.flex_light_paths, split.flex_light_path_count, split.cycles.max_bounces = True, 100, 2
assert flex.settings(split, False, 'OPTIX', 64, 64)[13:17:3] == (1 | 64 << 2, 2), 'light rays sent'
split.cycles.max_bounces = 16  # As new() sets it
assert flex.settings(split, False, 'OPTIX', 64, 64)[16] == 4, 'light ray bounces sent'
def view(kind, width, height):  # A stand-in of a 3D viewport of the shading
    return types.SimpleNamespace(type='VIEW_3D', regions=[types.SimpleNamespace(type='WINDOW', width=width, height=height)],
        spaces=types.SimpleNamespace(active=types.SimpleNamespace(shading=types.SimpleNamespace(type=kind))))
split.flex_preview_light_paths, split.flex_preview_light_path_count = True, 1 << 18
for viewport, count, percentage, areas, applied in ((False, 100, 100, (), '64'), (False, 1 << 18, 100, (), '4,096'),
        (False, 1 << 18, 50, (), '1,024'), (True, 0, 100, (), '262,144'), (True, 0, 100, (view('SOLID', 640, 400),
        view('RENDERED', 100, 50), view('RENDERED', 640, 401)), '256,640')):
    split.flex_light_path_count, split.render.resolution_percentage = max(count, 1), percentage
    flex.Sampling.draw(types.SimpleNamespace(layout=(layout := types.SimpleNamespace(drawn=[], row=lambda: layout,
        column=lambda **_: layout, prop=lambda _, name, **__: layout.drawn.append(name),
        label=lambda text, **_: layout.drawn.append(text))), viewport=viewport), types.SimpleNamespace(scene=split,
        screen=types.SimpleNamespace(areas=areas)))
    prefix = 'flex_preview_' if viewport else 'flex_'
    assert layout.drawn[5:8] == [prefix + 'light_path_count', 'Applied: ' + applied, prefix + 'light_bounces'], (
        'light rays drawn', viewport, layout.drawn)
split.flex_light_paths, split.flex_light_path_count, split.render.resolution_percentage = False, 1 << 18, 100
split.flex_preview_light_paths = False
# DLSS where the renderer has it: denoise level 3 at its Upscale Mode where it runs, from 32 x 32 on OptiX, else none
if flex.dlss < 2:
    split.flex_preview_denoise, split.flex_preview_denoiser = True, 'DLSS'
    split.flex_preview_denoising_upscale_quality = 'PERFORMANCE'
    shown = flex.settings(split, True, 'OPTIX', 64, 32)
    assert (shown[5], shown[-3]) == ((3, 3) if flex.dlss == 0 else (0, 0)) and shown[-2:] == (64, 32) and not any(
        flex.settings(split, True, device, *size)[5] for device, size in (('OPTIX', (31, 64)), ('VULKAN', (64, 64)))), \
        ('DLSS settings', flex.dlss)
    split.flex_preview_denoise = False  # Nor is a view it doesn't denoise traced below its size
    assert flex.settings(split, True, 'OPTIX', 64, 32)[-3] == flex.settings(split, True, 'OPTIX', 64, 32)[5] == 0 \
        and flex.settings(split, True, 'VULKAN', 64, 64)[-3] == 0, 'DLSS undenoised'
    split.flex_preview_denoise, split.flex_preview_denoiser = True, 'OPTIX'
module['quality'] = lambda scene, viewport: quality(scene, False)
# Cycles' light paths, the viewport's and renders' alike, as Blender holds them, each kind's count at most the walk's and
# a path's at most 30 with ReSTIR alone; their panels drawn for Flex
untouched, lit = bpy.data.scenes.new('untouched'), new('lit')
lit.cycles.diffuse_bounces = 40
assert flex.light_paths(untouched) == (12, 4, 4, 12, 0, 8) and flex.light_paths(lit) == (16, 31, 30, 30, 30, 30) \
    and flex.settings(lit, True, 'VULKAN', 8, 8)[3:12] == (16, 1, 0, 512, 31, 30, 30, 30, 30) \
    and all(getattr(bpy.types, name).poll(context) for name in flex.LIGHT_PATH_PANELS), 'light paths'
lit.cycles.max_bounces = 1024
assert [flex.light_paths(lit, restir)[0] for restir in (False, True)] == [1024, 30], 'bounces without and with ReSTIR'
bpy.data.scenes.remove(untouched)
# A scene saved before the viewport's copies opens with them as the settings it was traced with
saved, path = new('saved'), bpy.app.tempdir + 'saved.blend'
saved.flex_paths = 7
for name in flex.QUALITY: saved.property_unset('flex_preview_' + name[5:])
bpy.data.libraries.write(path, {saved})
assert not subprocess.run([bpy.app.binary_path, '-b', path, '--python-exit-code', '1', '--python-expr',
    'import bpy, sys; sys.exit(bpy.data.scenes["saved"].flex_preview_paths != 7)']).returncode, 'older copies'
# One saved since keeps its viewport's own, its defaults too
fresh, path = new('fresh'), bpy.app.tempdir + 'fresh.blend'
fresh.flex_paths = 7
assert flex.kept in bpy.app.handlers.save_pre, 'copies kept on saving'
flex.kept()
bpy.data.libraries.write(path, {fresh})
assert not subprocess.run([bpy.app.binary_path, '-b', path, '--python-exit-code', '1', '--python-expr',
    'import bpy, sys; sys.exit(bpy.data.scenes["fresh"].flex_preview_paths == 7)']).returncode, 'newer copies'
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.render.use_border = False
scene.camera.data.angle, scene.flex_samples = math.pi / 2, 512
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
bokeh = plane('bokeh', 0, size=0.125)
bokeh.inputs['Base Color'].default_value, bokeh.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
bokeh.inputs['Emission Strength'].default_value = 1
dof = scene.camera.data.dof
dof.aperture_fstop = fstop = scene.camera.data.lens * 1e-3  # Radius 0.5, measurable at 64 pixels

def camera_render(**values):  # Image, bokeh variance and skew on each image axis
    for name, value in values.items(): setattr(dof, name, value)
    pixels = render()
    weights = pixels.mean(2) / pixels.mean(2).sum()
    coordinates = numpy.indices(weights.shape)[::-1]
    centered = coordinates - (coordinates * weights).sum((1, 2))[:, None, None]
    variance = (centered ** 2 * weights).sum((1, 2))
    return pixels, variance, (centered ** 3 * weights).sum((1, 2)) / variance ** 1.5

devices = bpy.context.preferences.addons[flex.__name__].preferences  # On OptiX and Vulkan, each from the same lens
for devices.device in ('OPTIX', 'VULKAN'):
    dof.aperture_fstop = fstop
    sharp, variance, _ = camera_render(use_dof=False)
    assert numpy.allclose(camera_render(use_dof=True, focus_distance=1)[0], sharp, atol=0.01), ('focus plane',
        devices.device)
    _, spread, _ = camera_render(focus_distance=2)
    assert numpy.all(spread > 4 * variance), ('depth of field', devices.device)
    _, stopped, _ = camera_render(aperture_fstop=2 * fstop)
    assert numpy.all((stopped / spread > 0.2) & (stopped / spread < 0.45)), ('f-stop', devices.device)
    _, squeezed, _ = camera_render(aperture_fstop=fstop, aperture_ratio=2)
    assert squeezed[0] < spread[0] / 2 and abs(squeezed[1] / spread[1] - 1) < 0.1, ('aperture ratio', devices.device)
    _, _, triangle = camera_render(aperture_ratio=1, aperture_blades=3)
    _, _, rotated = camera_render(aperture_rotation=math.pi / 2)
    assert abs(triangle[0]) > 0.3 and abs(triangle[1]) < 0.15, ('aperture blades', devices.device)
    assert abs(rotated[1]) > 0.3 and abs(rotated[0]) < 0.15, ('aperture rotation', devices.device)
    assert numpy.allclose(camera_render(focus_object=bpy.data.objects['textured'])[0], sharp, atol=0.01), (
        'focus object', devices.device)
    # Orthographic, of radius 1 / (2 f-stop): at depth z a circle of radius r |z - F| / F, a disk's variance R^2 / 4
    # on each axis; f-stop 1 and focus 2 blur the emitter 1 away by 0.25, 8 pixels at an ortho scale of 2 over 64
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 2
    _, flat, _ = camera_render(use_dof=False, focus_object=None, aperture_blades=0, aperture_rotation=0)
    _, blurred, _ = camera_render(use_dof=True, aperture_fstop=1, focus_distance=2)
    assert numpy.all(numpy.abs(2 * numpy.sqrt(blurred - flat) / 8 - 1) < 0.1), ('orthographic depth of field',
        devices.device, flat, blurred)
    scene.camera.data.type = 'PERSP'
devices.device = 'OPTIX'
def starting(*rows):  # The devices that start here, those that don't named as not judged by the rows
    here = [device for device in ('OPTIX', 'VULKAN') if device in flex.runnable]
    assert here, ('no device starts here', *rows)
    for device in {'OPTIX', 'VULKAN'}.difference(here):
        print('NOT JUDGED', device, 'does not start here:', *rows, sep=' | ', flush=True)
    return here

# The renderer's backend: the picked one, whether it runs or not; while none is, OptiX where it runs, else the one that
# runs. One picked that doesn't run fails the F12 and tells why, no picture of the other's saved
started = flex.runnable
for flex.runnable, picked, used in ((('OPTIX', 'VULKAN'), 'VULKAN', 'VULKAN'), (('OPTIX', 'VULKAN'), None, 'OPTIX'),
        (('OPTIX',), 'VULKAN', 'VULKAN'), (('VULKAN',), 'OPTIX', 'OPTIX'), (('VULKAN',), None, 'VULKAN')):
    if picked: devices.device = picked
    else: devices.property_unset('device')
    assert flex.device() == used, ('backend', flex.runnable, picked, flex.device())
for picked, other, hidden in (('VULKAN', 'OPTIX', {'VK_DRIVER_FILES': '/none'}), ('OPTIX', 'VULKAN',
        {'CUDA_VISIBLE_DEVICES': ''})):
    for name in (picked, None):  # Picked, then not: the other's then
        if (name or other) not in started:  # Hidden or not it doesn't start, or can't draw in its place
            print('NOT JUDGED', name or other, 'does not start here:', 'a backend that does not run', 'its picture',
                sep=' | ', flush=True)
            continue
        told = subprocess.run([bpy.app.binary_path, '-b', '--factory-startup', '--python-exit-code', '1', '--python-expr',
            f"""
import bpy, sys, addon_utils
addon_utils.enable('{flex.__name__}', default_set=True)
if {name!r}: bpy.context.preferences.addons['{flex.__name__}'].preferences.device = {name!r}
flex, scene = sys.modules['{flex.__name__}'], bpy.context.scene
popen = flex.subprocess.Popen
flex.subprocess.Popen = lambda command, **options: print('DRAWN BY', command[3], flush=True) or popen(command, **options)
scene.render.engine, scene.render.filepath, scene.flex_samples = 'FLEX', '{bpy.app.tempdir}picked', 1
scene.render.resolution_x = scene.render.resolution_y = 8
bpy.ops.render.render(write_still=True)
"""], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**os.environ, **hidden})
        drew = 'renderer' + '-vulkan' * ((name or other) == 'VULKAN')
        assert f'/{drew}\n' in told.stdout and told.returncode == bool(name) and ('is chosen in the '
            "add-on's preferences, but no graphics card here starts it: cuInit(0) failed" in told.stdout) == bool(name), (
            'a backend that does not run', picked, name, told.returncode, told.stdout[-600:])
        assert os.path.exists(bpy.app.tempdir + 'picked.png') != bool(name), ('its picture', picked, name)
        if not name: os.remove(bpy.app.tempdir + 'picked.png')
flex.runnable, devices.device = started, 'OPTIX'
# Node regressions compared to Cycles through emission, independently of the engines' different BSDFs
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.camera.data.angle, scene.flex_samples, dof.use_dof = 0.1, 16, False
tree = plane('nodes', 0, 0, 100).id_data
emission = tree.nodes.new('ShaderNodeEmission')
tree.links.new(emission.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
scene.cycles.samples, scene.cycles.use_denoising = 16, False
scene.cycles.pixel_filter_type, scene.cycles.filter_width = 'BOX', 1

def node_matches(socket, atol=1e-4):
    tree.links.new(socket, emission.inputs['Color'])
    colors = []
    for engine in ('FLEX', 'CYCLES'):
        scene.render.engine = engine
        colors.append(render()[24:40, 24:40].mean((0, 1)))
    assert numpy.allclose(*colors, atol=atol), (socket.node.name, colors)

noise = tree.nodes.new('ShaderNodeTexNoise')
point = tree.nodes.new('ShaderNodeCombineXYZ')
tree.links.new(point.outputs[0], noise.inputs['Vector'])
noise.inputs['Scale'].default_value, noise.inputs['Detail'].default_value = 1, 3.25
for socket, value in zip(point.inputs, (0.31, -0.27, 0.63)): socket.default_value = value
for dimensions in ('1D', '2D', '4D'):
    noise.noise_dimensions = dimensions
    if dimensions in ('1D', '4D'): noise.inputs['W'].default_value = 0.37
    node_matches(noise.outputs['Fac'])
noise.noise_dimensions = '3D'
for position in ((0.31, -0.27, 0.63), (1e-6, -1.000001, 2.999999)):
    for socket, value in zip(point.inputs, position): socket.default_value = value
    for kind in ('FBM', 'MULTIFRACTAL', 'HETERO_TERRAIN', 'HYBRID_MULTIFRACTAL', 'RIDGED_MULTIFRACTAL'):
        noise.noise_type = kind
        node_matches(noise.outputs['Fac'])
noise.noise_type, noise.normalize, noise.inputs['Detail'].default_value = 'FBM', False, 14
node_matches(noise.outputs['Fac'])
node_matches(noise.outputs['Color'])
wavelength = tree.nodes.new('ShaderNodeWavelength')
for value in (375, 377.5, 380, 447.3, 555, 779.9, 780):
    wavelength.inputs[0].default_value = value
    node_matches(wavelength.outputs[0])
voronoi = tree.nodes.new('ShaderNodeTexVoronoi')
voronoi.inputs['Vector'].default_value = (0.31, -0.27, 0.63)
voronoi.distance, voronoi.normalize = 'MINKOWSKI', True
for dimensions in ('1D', '2D', '3D', '4D'):
    voronoi.voronoi_dimensions = dimensions
    if dimensions in ('1D', '4D'): voronoi.inputs['W'].default_value = 0.37
    for feature in ('F1', 'F2', 'SMOOTH_F1', 'DISTANCE_TO_EDGE', 'N_SPHERE_RADIUS'):
        voronoi.feature = feature
        for socket in voronoi.outputs:
            if socket.enabled: node_matches(socket)
height = tree.nodes.new('ShaderNodeSeparateXYZ')
tree.links.new(tree.nodes.new('ShaderNodeNewGeometry').outputs['Position'], height.inputs[0])
bump = tree.nodes.new('ShaderNodeBump')
bump.inputs['Distance'].default_value = 0.2
positive = tree.nodes.new('ShaderNodeVectorMath')
positive.operation, positive.inputs[1].default_value = 'ADD', (1, 1, 1)
tree.links.new(bump.outputs['Normal'], positive.inputs[0])
for axis in ('X', 'Y'):
    tree.links.new(height.outputs[axis], bump.inputs['Height'])
    for inverted in (False, True):
        bump.invert = inverted
        node_matches(positive.outputs[0])
bump.inputs['Strength'].default_value = 0
node_matches(positive.outputs[0])
zero = tree.nodes.new('ShaderNodeVectorMath')
zero.operation, zero.inputs['Scale'].default_value = 'SCALE', 0
tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['Generated'], zero.inputs[0])
mapped = tree.nodes.new('ShaderNodeMapRange')
mapped.clamp = False
for socket, value in zip(mapped.inputs, (0.2, 0, 0, 2, 4)): socket.default_value = value
node_matches(mapped.outputs[0])
tree.links.new(zero.outputs[0], mapped.inputs['Value'])
node_matches(mapped.outputs[0])
curve = tree.nodes.new('ShaderNodeFloatCurve')
curve.inputs['Factor'].default_value, curve.inputs['Value'].default_value = 0.7, -1.3
curve.mapping.initialize()
curve.mapping.curves[0].points.new(0.3, 0.8)
curve.mapping.update()
node_matches(curve.outputs[0])
rotated = tree.nodes.new('ShaderNodeVectorRotate')
rotated.inputs['Vector'].default_value, rotated.inputs['Angle'].default_value = (0.2, 0.7, 0.4), 0.7
tree.links.new(zero.outputs[0], rotated.inputs['Axis'])
node_matches(rotated.outputs[0])
image = tree.nodes.new('ShaderNodeTexImage')
image.image = bpy.data.images.new('alpha regression', 1, 1, alpha=True, float_buffer=True)
image.image.pixels.foreach_set((0.8, 0.2, 0.1, 0.25))
image.image.alpha_mode, image.extension = 'NONE', 'CLIP'
point = tree.nodes.new('ShaderNodeCombineXYZ')
point.inputs[0].default_value, point.inputs[1].default_value = -0.1, 0.7
tree.links.new(point.outputs[0], image.inputs[0])
node_matches(image.outputs['Alpha'], 2 ** -8)  # Filtered in hardware, of weights of 8 bits
image.image.alpha_mode = 'STRAIGHT'
tree.links.new(image.outputs['Alpha'], tree.nodes.new('ShaderNodeMath').inputs[0])  # An unused alpha link
node_matches(image.outputs['Color'], 2 ** -8)
tree.links.remove(image.outputs['Alpha'].links[0])
point.inputs[0].default_value = 0.5
other = tree.nodes.new('ShaderNodeTexImage')
other.image, other.extension = image.image, image.extension
tree.links.new(point.outputs[0], other.inputs[0])
tree.links.new(other.outputs['Alpha'], emission.inputs['Strength'])
node_matches(image.outputs['Color'], 2 ** -8)
other.interpolation = 'Closest'
node_matches(image.outputs['Color'], 2 ** -8)
tree.links.remove(emission.inputs['Strength'].links[0])
normal = tree.nodes.new('ShaderNodeNormalMap')
normal.inputs['Color'].default_value = (0.8, 0.7, 1, 1)
ob = bpy.data.objects['nodes']
ob.rotation_euler, ob.scale = (0.2, 0.3, -0.4), (1.7, 0.6, 1.2)
node_matches(normal.outputs[0])
ob.data.normals_split_custom_set(((0.2, 0.1, 1), (0.8, 0.1, 0.5), (0.1, 0.9, 0.5), (0.1, 0.3, 1)))
node_matches(normal.outputs[0])
normal.inputs['Strength'].default_value = 0
node_matches(normal.outputs[0])
normal.inputs['Strength'].default_value = 1
ob.data.uv_layers.remove(ob.data.uv_layers[0])
node_matches(normal.outputs[0])
ob.data.clear_geometry()
ob.data.from_pydata([(-2, -2, 0), (2, -2, 0), (2, 0, 0), (2, 2, 0), (-2, 2, 0)], [], [(0, 1, 2, 3, 4)])
node_matches(normal.outputs[0])
reference = bpy.data.objects.new('coordinate reference', None)
scene.collection.objects.link(reference)
coordinates = tree.nodes.new('ShaderNodeTexCoord')
coordinates.object = reference
tree.links.new(coordinates.outputs['Object'], emission.inputs['Color'])
bpy.context.view_layer.update()
depsgraph = bpy.context.evaluated_depsgraph_get()
exporter = exported(depsgraph)
reference.location.x = 1
bpy.context.view_layer.update()
exporter.requests = io.BytesIO()
Viewport.engine.start(exporter, updated(depsgraph, reference))
assert numpy.frombuffer(exporter.requests.getvalue(), 'I', count=1)[0] == flex.SCENE, 'reference coordinates update'
collection = bpy.data.collections.new('instance source')
member = bpy.data.objects.new('instance member', ob.data)
collection.objects.link(member)
instance = bpy.data.objects.new('instancer', None)
scene.collection.objects.link(instance)
instance.instance_type, instance.instance_collection = 'COLLECTION', collection
bpy.context.view_layer.update()
repiped(exporter, depsgraph)
slot = next(i for i, item in enumerate(depsgraph.object_instances)
    if item.is_instance and item.object.original == member)
exporter.requests = io.BytesIO()  # Its transform where it is, as an update pipes it
Viewport.engine.start(exporter, updated(depsgraph, instance))
# Its transform's 12 rows, before its 9 adjugate floats and the update's last word, the moved lamps' count (none)
ROWS = slice(-21 - 1, -9 - 1)
before = numpy.frombuffer(exporter.requests.getvalue(), 'f')[ROWS].copy()
instance.location.x = 1
bpy.context.view_layer.update()
exporter.requests = io.BytesIO()
Viewport.engine.start(exporter, updated(depsgraph, instance))
assert tuple(numpy.frombuffer(exporter.requests.getvalue(), 'I', count=4)) == (flex.UPDATE, 1,
    exporter.slots[slot][0], 0), 'instancer update'  # Moved as it is: no triangle of its mesh again
after = numpy.frombuffer(exporter.requests.getvalue(), 'f')[ROWS]
assert numpy.allclose(after - before, (0, 0, 0, 1) + (0,) * 8), 'instance motion'
# Twisted, a mesh keeps the generated coordinates of its vertices undeformed, those of a final render, though this
# depsgraph, evaluated for no render as the viewport's first, holds no orco layer
twisted = bpy.data.objects.new('twisted', bpy.data.meshes.new('twisted'))
scene.collection.objects.link(twisted)
bm = bmesh.new()
bmesh.ops.create_grid(bm, x_segments=4, y_segments=4, size=1)
bm.to_mesh(twisted.data)
twist = twisted.modifiers.new('twist', 'SIMPLE_DEFORM')
twist.deform_axis, twist.angle = 'X', 0.6
bpy.context.view_layer.update()
repiped(exporter, depsgraph)
tables = lambda piped, at: 4 + 44 * int(numpy.frombuffer(piped, 'I', count=1, offset=at)[0])  # Hair's, at at
def generated_of(piped, i):  # Generated coordinates of the mesh entry of instance i, by the scene's instance table
    header, k = numpy.frombuffer(piped, 'I', count=11), [*exporter.slots].index(i)
    instances = 44 + 16 * header[2]  # After the header and the steps, four words each, and the hair tables
    instances += tables(piped, instances)
    first, count = numpy.frombuffer(piped, 'I', count=2, offset=instances + 208 * k)
    return numpy.frombuffer(piped, 'f', count=9 * count, offset=instances + 208 * header[9] + 36 * (2 * header[8]
        + first)).reshape(-1, 3)
def rows_of(piped):  # The material rows of the triangles' slots, five words each
    header = numpy.frombuffer(piped, 'I', count=11)
    at = 44 + 16 * header[2]
    at += tables(piped, at) + 208 * header[9] + 4 * 67 * header[8]  # Past the instances and the triangles' columns
    at += 4 + 64 * int(numpy.frombuffer(piped, 'I', count=1, offset=at)[0])  # the lights
    at += 4 + 4 * int(numpy.frombuffer(piped, 'I', count=1, offset=at)[0])  # and the majorant cells
    return numpy.frombuffer(piped, 'I', count=5 * header[8], offset=at).reshape(-1, 5)
generated = generated_of(exporter.requests.getvalue(), next(i for i, item in enumerate(depsgraph.object_instances)
    if item.object.original == twisted))
mesh = twisted.data
rest = (numpy.array([v.co for v in mesh.vertices]) - mesh.texspace_location) / (2 * numpy.array(mesh.texspace_size)) + 0.5
assert all(numpy.isclose(rest, point, atol=1e-5).all(1).any() for point in generated), 'undeformed generated coordinates'
twisted.hide_render = True
# Curves, text, surfaces and metaballs evaluate to meshes their originals hold no vertices of: their generated
# coordinates are those meshes' orco layers
made = []
for primitive in (bpy.ops.curve.primitive_bezier_curve_add, bpy.ops.object.text_add,
        bpy.ops.surface.primitive_nurbs_surface_surface_add, bpy.ops.object.metaball_add):
    primitive(location=(5, 0, 0))
    made.append(bpy.context.object)
made[0].data.extrude = 0.1
bpy.context.view_layer.update()
repiped(exporter, depsgraph)
piped, kinds = exporter.requests.getvalue(), set()
for i, item in enumerate(depsgraph.object_instances):
    if item.object.original in made and item.object.type == 'MESH':
        generated = generated_of(piped, i)
        mesh, kinds = item.object.to_mesh(), kinds | {item.object.original.type}
        orco = (numpy.array([v.undeformed_co for v in mesh.vertices]) - mesh.texspace_location) / (2 * numpy.array(
            mesh.texspace_size)) + 0.5
        assert all(numpy.isclose(orco, point, atol=1e-5).all(1).any() for point in generated), 'curve generated'
        item.object.to_mesh_clear()
assert kinds == {'CURVE', 'FONT', 'SURFACE', 'META'}, 'curves made meshes'
# They pipe the triangles Blender renders of them once: those of the meshes they evaluate to, beside which the depsgraph
# lists themselves too
counted = opened('counted')
for ob in made: counted.collection.objects.link(ob)
counting, rendered = bpy.context.evaluated_depsgraph_get(), 0
for item in counting.object_instances:
    if item.object.type == 'MESH':
        rendered += len(item.object.to_mesh().loop_triangles)
        item.object.to_mesh_clear()
repiped(exporter, counting)
assert numpy.frombuffer(exporter.requests.getvalue(), 'I', count=9)[8] == rendered > 0, 'curves piped once'
bpy.context.window.scene = scene
for ob in made: ob.hide_render = True

# A mesh's volume alone holding another volume bounds that one's medium, no longer alone: its own rows lose bit 16, not
# the rows of the slot as many after it as linked duplicates before it pipe none of their own
lone = opened('lone index')
absorbing = bpy.data.materials.new('lone absorbing')
output = absorbing.node_tree.nodes['Material Output']
absorbing.node_tree.links.remove(output.inputs['Surface'].links[0])
absorbing.node_tree.links.new(absorbing.node_tree.nodes.new('ShaderNodeVolumeAbsorption').outputs[0],
    output.inputs['Volume'])
for name, size in (('lone a', 1), ('lone b', 1), ('lone c', 4), ('lone d', 1)):  # Two linking one mesh, then the
    if name != 'lone b':  # holder and the one it holds
        data = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=size)
        bm.to_mesh(data)
        data.materials.append(bpy.data.materials.new(name) if name == 'lone a' else absorbing)
    lone.collection.objects.link(ob := bpy.data.objects.new(name, data))
    ob.location.x = 10 if name in ('lone a', 'lone b') else 0
depsgraph = bpy.context.evaluated_depsgraph_get()
exporter = exported(depsgraph)
piped, names = exporter.requests.getvalue(), {i: item.object.name for i, item in enumerate(depsgraph.object_instances)}
assert [names[i] for i in exporter.slots] == ['lone a', 'lone b', 'lone c', 'lone d'], 'lone index order'
header = numpy.frombuffer(piped, 'I', count=11)
at = 44 + 16 * header[2]
at += tables(piped, at)
entries = numpy.frombuffer(piped, 'I', count=52 * header[9], offset=at).reshape(-1, 52)[:, :2]
rows = rows_of(piped)
alone = {names[i]: bool(numpy.all(rows[first:first + count, 3] % 32 >= 16)) for i, (first, count) in
    zip(exporter.slots, entries) if names[i] in ('lone c', 'lone d')}
assert alone == {'lone c': False, 'lone d': True} and {names[i] for i in exporter.alone} == {'lone d'}, ('lone index',
    alone)
# A cube of two volumes, one varying (density 10 x its generated X), the other constant on one face, is tracked under
# bounds of both, whole and in every cell: the constant 5 under the varying one's 10 or 15 over it, bounded by surfaces
# or alone; bounds without it pass light the constant one takes
mixed = bpy.context.window.scene = new('mixed fog')
data = bpy.data.meshes.new('mixed fog')
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=2)
bm.to_mesh(data)
mixed.collection.objects.link(bpy.data.objects.new('mixed fog', data))
data.polygons[0].material_index = 1
fogs = []
for name in ('mixed varying', 'mixed constant'):
    data.materials.append(bpy.data.materials.new(name))
    fogs.append(data.materials[-1].node_tree)
    (scatter := fogs[-1].nodes.new('ShaderNodeVolumeScatter')).inputs['Color'].default_value = (1, 1, 1, 1)
    fogs[-1].links.new(scatter.outputs[0], fogs[-1].nodes['Material Output'].inputs['Volume'])
nodes = fogs[0].nodes
ramp, times = nodes.new('ShaderNodeSeparateXYZ'), nodes.new('ShaderNodeMath')
times.operation, times.inputs[1].default_value = 'MULTIPLY', 10
for a, b in ((nodes.new('ShaderNodeTexCoord').outputs['Generated'], ramp.inputs[0]), (ramp.outputs['X'],
        times.inputs[0]), (times.outputs[0], nodes['Volume Scatter'].inputs['Density'])): fogs[0].links.new(a, b)
for surfaced in (True, False):
    if not surfaced:
        for tree in fogs: tree.nodes.remove(tree.nodes['Principled BSDF'])
    for density in (5, 15):
        fogs[1].nodes['Volume Scatter'].inputs['Density'].default_value = density
        piped = exported().requests.getvalue()
        header = numpy.frombuffer(piped, 'I', count=11)
        at = 44 + 16 * header[2]
        at += tables(piped, at)
        majorant = numpy.frombuffer(piped, 'f', count=52 * header[9], offset=at)[49]  # The one instance's
        at += 208 * header[9] + 4 * 67 * header[8]  # Past the instances and the triangles' columns
        at += 4 + 64 * int(numpy.frombuffer(piped, 'I', count=1, offset=at)[0])  # the lights
        cells = numpy.frombuffer(piped, 'f', count=16 ** 3, offset=at + 4 + 4 * 7)  # and a 0 and their box's corners
        due = numpy.maximum(10 * (numpy.arange(16) + 1) / 16, density)  # The least each cell along x may hold
        assert majorant >= max(10, density) and numpy.allclose(cells.reshape(-1, 16), due), ('mixed fog', surfaced,
            density, majorant, cells.min())
bpy.context.window.scene = scene
# A mesh of edges alone, no faces, has no corners to read: it exports, as no triangles
(edges := bpy.data.meshes.new('edges alone')).from_pydata([(0, 0, 0), (1, 0, 0)], [(0, 1)], [])
scene.collection.objects.link(edged := bpy.data.objects.new('edges alone', edges))
exported()
bpy.data.objects.remove(edged)

# 8 bit sRGB images are filtered in linear light: a black and a white texel magnified read 0.5 halfway between them
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.render.engine = 'FLEX'
scene.camera.location, scene.camera.rotation_euler, scene.camera.data.angle = (0, 0, 1), (0, 0, 0), 0.1
edge = plane('edge', 0, 0, 2)
edge.inputs['Base Color'].default_value, edge.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
steps = edge.id_data.nodes.new('ShaderNodeTexImage')
steps.image, steps.interpolation = bpy.data.images.new('steps', 2, 1), 'Linear'
steps.image.pixels.foreach_set((0, 0, 0, 1, 1, 1, 1, 1))
edge.id_data.links.new(steps.outputs['Color'], edge.inputs['Emission Color'])
assert abs(render()[24:40, 24:40].mean() - 0.5) < 0.05, 'linear filtering'
# A unit's bake scale holds still under the noise Blender's threads leave in the last bits of UVs: eight triangles of a
# tenth of the UV square, their generated points stretched 1 to 8 times along them, and two slivers a millionth wide
# stretched 9 and 10 times, whose derivatives are only as exact as their UVs; two ulps of noise move it under 1e-4
uv = numpy.array([[(0.1 * k, 0.5), (0.1 * k + 0.1, 0.5), (0.1 * k, 0.6)] for k in range(8)]
    + [[(x, 0.8), (x + 0.1, 0.8), (x + 0.05, 0.8 + 1e-6)] for x in (0.2, 0.5)], 'f')
points = numpy.concatenate((uv, numpy.zeros((10, 3, 1), 'f')), 2) * numpy.arange(1, 11, dtype='f')[:, None, None]
noise = numpy.random.default_rng(0)
scales = [flex.stretch(points, (uv + noise.integers(-2, 3, uv.shape) * numpy.spacing(uv)).astype('f'))
    for _ in range(20)]
assert max(scales) - min(scales) < 1e-4 * flex.stretch(points, uv), 'scale of slivers'
# A noise of the generated point with detail at its bake's texel scale (scale 50, 2272 texels across) bakes over the
# plane's UVs and renders as it does live, its UVs moved off [0, 1], where nothing bakes: at 256 samples and two
# pixels a texel all but 1% of pixels within 0.0018, three times the live render's seed floor there, the bake at half
# that, a bake a texel off or at half its resolution past twice it; moving the plane bakes nothing again
noise = edge.id_data.nodes.new('ShaderNodeTexNoise')
noise.inputs['Scale'].default_value = 50
edge.id_data.links.new(noise.outputs['Color'], edge.inputs['Emission Color'])
exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
bakes = numpy.frombuffer(exporter.requests.getvalue(), 'I', count=6)[5]
assert bakes == len(getattr(exporter, 'placed', ())) > 0, 'bakes'
bpy.data.objects['edge'].location.x, exporter.requests = 0.1, io.BytesIO()
bpy.context.view_layer.update()
Viewport.engine.start(exporter, updated(depsgraph, bpy.data.objects['edge']))
assert numpy.frombuffer(exporter.requests.getvalue(), 'I', count=1)[0] == flex.UPDATE, 'motion bakes nothing'
# A value edited, its linked duplicate beside it, steps go anew: the duplicate's rows are the plane's, as exported,
# where main gave it a row of its own and exported anew
twin, material = bpy.data.objects['edge'].copy(), bpy.data.objects['edge'].active_material
scene.collection.objects.link(twin), bpy.context.view_layer.update()
exporter = exported()
exporter.start, exporter.requests = lambda depsgraph: Viewport.engine.start(exporter, depsgraph), io.BytesIO()
edge.inputs['Roughness'].default_value += 0.1
Viewport.engine.start(exporter, types.SimpleNamespace(scene_eval=depsgraph.scene_eval,
    object_instances=bpy.context.evaluated_depsgraph_get().object_instances, scene=depsgraph.scene, mode=depsgraph.mode,
    updates=[types.SimpleNamespace(id=material, is_updated_geometry=False, is_updated_transform=False)]))
assert numpy.frombuffer(exporter.requests.getvalue(), 'I', count=1)[0] == flex.STEPS, 'linked duplicate updates steps'
edge.inputs['Roughness'].default_value -= 0.1
bpy.data.objects.remove(twin)
bpy.data.objects['edge'].location.x, scene.flex_samples, scene.camera.data.angle = 0, 256, 0.03
baked, uvs = render(), bpy.data.meshes['edge'].uv_layers.active.data
uv = numpy.zeros(2 * len(uvs), 'f')
uvs.foreach_get('uv', uv), uvs.foreach_set('uv', uv + 1)
assert numpy.percentile(numpy.abs(render() - baked).max(-1), 99) < 0.0018, 'baked noise'
# An image read at the generated point stays live beside the noise, affine in it, its alpha unread: baked over UVs and
# read back, its texels would be interpolated twice
links, product = edge.id_data.links, edge.id_data.nodes.new('ShaderNodeMix')
product.data_type, product.blend_type, product.inputs['Factor'].default_value = 'RGBA', 'MULTIPLY', 1
links.new(edge.id_data.nodes.new('ShaderNodeTexCoord').outputs['Generated'], steps.inputs['Vector'])
links.new(noise.outputs['Color'], product.inputs[6]), links.new(steps.outputs['Color'], product.inputs[7])
links.new(product.outputs[2], edge.inputs['Emission Color'])
steps.image.alpha_mode = 'CHANNEL_PACKED'
uvs.foreach_set('uv', uv)
exporter = exported()  # Exporting anew, not updating values
assert exporter.placed and not any('steps' in str(key) for _, key, *_ in exporter.placed), 'image reads stay live'
# A procedural specular tint bakes inside its mark, which stays live for the shader to keep the tint
links.new(noise.outputs['Color'], edge.inputs['Specular Tint'])
exporter = exported()
assert exporter.placed and not any('SPECULAR' in str(key) for _, key, *_ in exporter.placed), 'specular mark live'
# So does a procedural translucent color, which stays live for the shader to transmit it
through = edge.id_data.nodes.new('ShaderNodeBsdfTranslucent')
output = edge.id_data.nodes['Material Output'].inputs['Surface']
links.new(noise.outputs['Color'], through.inputs['Color']), links.new(through.outputs[0], output)
exporter = exported()
assert exporter.placed and not any('TRANSLUCENT' in str(key) for _, key, *_ in exporter.placed), 'translucent mark live'
links.new(edge.outputs[0], output)
links.remove(edge.inputs['Specular Tint'].links[0])
# Coated, the plane bakes its noise and renders under the coat as live, within the seed floor there, 0.0082 of its
# mean: its bake comes before its row
edge.inputs['Emission Strength'].default_value, edge.inputs['Coat Weight'].default_value = 0, 0.5
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (*SKY, 1)  # Its light alone
links.new(noise.outputs['Color'], edge.inputs['Base Color'])
baked = render()
uvs.foreach_set('uv', uv + 1)
live = render()
assert numpy.abs(live - baked).mean() < 0.0082 * live.mean(), 'coated base bakes'
# An image read at the UV straight into a base color bakes nothing: a bake would add a fetch and remove none
plain = bpy.data.materials.new('plain')
plain.node_tree.nodes.new('ShaderNodeTexImage').image = steps.image
plain.node_tree.links.new(plain.node_tree.nodes['Image Texture'].outputs['Color'],
    plain.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
bpy.data.meshes['edge'].materials[0], exporter = plain, types.SimpleNamespace(visible=(), requests=io.BytesIO(),
    denoising=0)
uvs.foreach_set('uv', uv)
Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
assert not exporter.placed, 'plain images bake nothing'
# Each image the materials read goes apart from the texels, in its own array, read by its index: flagged in bit 31
entries = [entry for key, entry in exporter.shape[2].items() if isinstance(key, tuple) and not entry[2] >> 30 & 1]
assert entries and all(entry[2] >> 31 for entry in entries) and sorted(entry[0] for entry in entries) == [
    *range(len(entries))] == [*range(struct.unpack('<11I', exporter.requests.getvalue()[:44])[10])], 'images apart'
# A power of an image read through a mapping that scales the UV twice bakes over UV space only where it can within the
# bake tolerance: white noise, whose kinks a bake rounds off, stays live; a smooth image bakes once, repeating with
# the UV, its samples on the image's texels, and renders as live, at a tolerance below 0: at 256 samples and two
# pixels an image texel all but 1% of pixels within 0.0018, the live render's seed floor there, the bake at three
# quarters of it, a bake a texel off, on a grid half a texel off or of zeros past five times it; at half its
# resolution it would stray too far, so it isn't baked
detail, material = bpy.data.images.new('detail', 1024, 1024), bpy.data.materials.new('power')
power, texels = material.node_tree, numpy.random.default_rng(1).random((1024, 1024, 4), 'f')
texels[..., 3] = 1
mapping, image, exponent = (power.nodes.new(kind) for kind in ('ShaderNodeMapping', 'ShaderNodeTexImage',
    'ShaderNodeMath'))
mapping.inputs['Scale'].default_value[:2], image.image, image.interpolation = (2, 2), detail, 'Linear'
exponent.operation, exponent.inputs[1].default_value = 'POWER', 2.2
for output, target in ((power.nodes.new('ShaderNodeTexCoord').outputs['UV'], mapping.inputs['Vector']),
        (mapping.outputs['Vector'], image.inputs['Vector']), (image.outputs['Color'], exponent.inputs[0]),
        (exponent.outputs[0], power.nodes['Principled BSDF'].inputs['Emission Color'])):
    power.links.new(output, target)
power.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
power.nodes['Principled BSDF'].inputs['Emission Strength'].default_value = 1
bpy.data.meshes['edge'].materials[0] = material
for smooth in (False, True):
    if smooth:  # Detail over 16 texels, spread over the whole range
        for axis in (0, 1): texels[..., :3] = sum(numpy.roll(texels[..., :3], k, axis) for k in range(16)) / 16
        texels[..., :3] = (texels[..., :3] - texels[..., :3].min()) / numpy.ptp(texels[..., :3])
    detail.pixels.foreach_set(texels.ravel())
    exporter = exported()
    assert [key[0] for _, key, *_ in exporter.placed] == ([None] if smooth else []), 'uv bakes within tolerance'
baked, tolerance, module['BAKE_TOLERANCE'] = render(), module['BAKE_TOLERANCE'], -1  # Every bake strays
assert numpy.percentile(numpy.abs(render() - baked).max(-1), 99) < 0.0018, 'baked uv'
# Once baked, what only bakes read is freed: the image the power reads through its bake alone isn't among the texels the
# renderer keeps, but read live as well, as a base color, its 4 MiB of RGBA8 are
def resident():  # The texels the export pipes for the renderer to keep once baked, in MiB, of the scene: those with
    bpy.context.window.scene, exporter = scene, types.SimpleNamespace(visible=(), requests=io.BytesIO(),
        denoising=0)  # the steps
    scene.update_tag()  # Its settings as last set; and each image's apart, four RGBA8 texels a float4
    Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
    images = sum(-(-width * (height & 0xFFFFFF) // (4 if height >> 26 & 1 else 1)) for key, (_, width, height, _) in
        exporter.shape[2].items() if isinstance(key, tuple) and height >> 31)
    return (struct.unpack('<11I', exporter.requests.getvalue()[:44])[3] + images) * 16 / 2 ** 20
module['BAKE_TOLERANCE'] = tolerance  # As the planner has it again
# A mirrored image's bake, past its edge where the doubled UV reads its reflection, renders as its read live, all but 1%
# of pixels within 0.0018 as above: main planned its bake from an extended read, so it didn't bake once repeating
image.extension, exporter = 'MIRROR', types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
assert [key[0] for _, key, *_ in exporter.placed] == [None], 'mirrored image bakes'
baked, module['BAKE_TOLERANCE'] = render(), -1  # Every bake strays
assert numpy.percentile(numpy.abs(render() - baked).max(-1), 99) < 0.0018, 'baked mirror'
image.extension, module['BAKE_TOLERANCE'] = 'REPEAT', tolerance
# A repeating bake read below the corner it was planned at, on both backends as live renders it: a plane before the
# edge, its UVs 1.37 lower, reads the power's bake of an image 1023 texels wide where the camera looks, at points that
# wrap from below zero. NVIDIA's Vulkan driver took a negative dividend's remainder as if unsigned, shifting the read
# 2^32 mod 1023 = 4 texels: Vulkan's 99th percentile was 0.012, OptiX's 0.00023
odd, texels = bpy.data.images.new('odd', 1023, 1023), numpy.random.default_rng(2).random((1023, 1023, 4), 'f')
for axis in (0, 1): texels[..., :3] = sum(numpy.roll(texels[..., :3], k, axis) for k in range(16)) / 16
texels[..., 3] = 1
odd.pixels.foreach_set(texels.ravel())
image.image, mapping.inputs['Scale'].default_value[:2] = odd, (1, 1)
plane('front', 0, 0, 2)
bpy.data.objects['front'].location.z, bpy.data.meshes['front'].materials[0] = 0.01, material
front = bpy.data.meshes['front'].uv_layers.active.data
front_uv = numpy.zeros(2 * len(front), 'f')
front.foreach_get('uv', front_uv), front.foreach_set('uv', front_uv - 1.37)
devices = bpy.context.preferences.addons[flex.__name__].preferences
for device in ('OPTIX', 'VULKAN'):
    devices.device, module['BAKE_TOLERANCE'] = device, tolerance
    baked, module['BAKE_TOLERANCE'] = render(), -1  # Then every bake strays
    assert numpy.percentile(numpy.abs(render() - baked).max(-1), 99) < 0.0018, ('wrapped from below', device)
devices.device, device, module['BAKE_TOLERANCE'] = 'OPTIX', 'OPTIX', tolerance
bpy.data.objects.remove(bpy.data.objects['front'])
image.image, mapping.inputs['Scale'].default_value[:2] = detail, (2, 2)
# A ramp over the power, a lookup of its table at the power's value, bakes over UV space as any other step on the UV
# does and renders as live, all but 1% of pixels within 0.0018: a lookup reads a table, not an image, so it may root a
# unit, which main took for an image's read and kept live
ramp = power.nodes.new('ShaderNodeValToRGB')
ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (0.1, 0.2, 0.9, 1), (1, 0.6, 0.1, 1)
power.links.new(exponent.outputs[0], ramp.inputs['Fac'])
power.links.new(ramp.outputs['Color'], power.nodes['Principled BSDF'].inputs['Emission Color'])
exporter = exported()
assert [key[0] for _, key, *_ in exporter.placed] == [None], 'ramps bake'
baked, module['BAKE_TOLERANCE'] = render(), -1  # Every bake strays
assert numpy.percentile(numpy.abs(render() - baked).max(-1), 99) < 0.0018, 'baked ramp'
module['BAKE_TOLERANCE'] = tolerance
power.links.new(exponent.outputs[0], power.nodes['Principled BSDF'].inputs['Emission Color'])
alone = resident()
power.links.new(image.outputs['Color'], power.nodes['Principled BSDF'].inputs['Base Color'])
assert (live := resident()) - alone > 3.9, ('bake inputs freed', alone, live)
power.links.remove(power.nodes['Principled BSDF'].inputs['Base Color'].links[0])
# A value of the baked power edited after its bake bakes it again: the update of steps runs the bake again and pipes the
# image only it reads anew, 4 MiB flagged in bit 31 for the renderer's bake pass alone
exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
exponent.inputs[1].default_value, exporter.requests = 2, io.BytesIO()
material.update_tag()  # Its value edited, as Blender's editors tag it, and the scene evaluated with it
depsgraph = bpy.context.evaluated_depsgraph_get()
Viewport.engine.start(exporter, updated(depsgraph, material, is_updated_geometry=False, is_updated_transform=False))
steps = exporter.requests.getvalue()
count = struct.unpack('<2I', steps[:8])[1]
first, width = struct.unpack('<2I', steps[8 + 16 * count:16 + 16 * count])
assert struct.unpack('<I', steps[:4])[0] == flex.STEPS and first >> 31 and width * 16 >= 4 << 20, 'rebake after freeing'
# Once its textures hold the bakes, the renderer lets their room go, and a kept viewport's engine, piped steps alone
# by an edit of the material's value, draws as a viewport anew, bit for bit at two samples: steps that bake nothing
# again keep the textures; steps that bake one again beside another bring the room back, the other's texels copied
# from its texture, on both backends
previews = scene.flex_samples, scene.flex_denoise, scene.flex_restir
scene.flex_samples, scene.flex_denoise, scene.flex_restir = 2, False, False
def view_of(viewport, update, view=None, camera=None):  # The viewport's draw of the camera's view, or the view given,
    # to its sample limit once updated as given
    depsgraph = bpy.context.evaluated_depsgraph_get()
    camera = camera or scene.camera  # The scene's unless given
    view = view or types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_matrix=camera
        .matrix_world.inverted(), window_matrix=camera.calc_matrix_camera(depsgraph, x=SIZE, y=SIZE),
        view_perspective='CAMERA'), space_data=types.SimpleNamespace(camera=camera, clip_end=1000))
    with offscreen.bind():
        gpu.matrix.load_matrix(Matrix.Identity(4))
        gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / SIZE, 2 / SIZE, 1, 1)))
        gpu.state.active_framebuffer_get().clear(color=(0, 0, 0, 0))  # Of the last viewport's picture
        viewport.view_update(view, update)
        viewport.view_draw(view, depsgraph)
        while viewport.__dict__.pop('redraw', False): viewport.view_draw(view, depsgraph)
        drawn = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0, 'FLOAT').to_list())
    return drawn if drawn.any() else drawn + numpy.nan  # Nothing drawn equals nothing, itself neither
def edited(target):  # The material's value edited, as Blender's editors tag it: an update of it alone
    target.update_tag()
    return updated(bpy.context.evaluated_depsgraph_get(), target, is_updated_transform=False)
view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())
# Steps, no bake again: its base color (its emission strength would change the lights, which pipe the scene anew)
power.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.05, 0.05, 0.05, 1)
kept = view_of(held, edited(material))
assert numpy.array_equal(kept, view_of(Viewport(), bpy.context.evaluated_depsgraph_get())), 'bakes kept over steps'
other = material.copy()
other.node_tree.nodes['Math'].inputs[1].default_value = 3  # A bake of its own
plane('beside', 0.025, 0, 0.05)
bpy.data.objects['beside'].location.z, bpy.data.meshes['beside'].materials[0] = 0.01, other
for device, power_of in (('OPTIX', 2.4), ('VULKAN', 2)):
    devices.device = device
    view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())
    exponent.inputs[1].default_value = power_of  # Steps baking the power again, the other's kept in its texture
    kept = view_of(held, edited(material))
    assert numpy.array_equal(kept, view_of(Viewport(), bpy.context.evaluated_depsgraph_get())), \
        ('bakes restored over a rebake', device)
preferences.device = device = 'OPTIX'
bpy.data.objects.remove(bpy.data.objects['beside'])
# Procedural-only bake (no image textures): its room freed once baked, kept over steps, and restored on rebake
procedural = bpy.data.materials.new('procedural')
pn, pl = procedural.node_tree.nodes, procedural.node_tree.links
pnoise = pn.new('ShaderNodeTexNoise')
pnoise.noise_dimensions, pnoise.inputs['Scale'].default_value = '4D', 10
pn['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
pn['Principled BSDF'].inputs['Emission Strength'].default_value = 1
pl.new(pnoise.outputs['Color'], pn['Principled BSDF'].inputs['Emission Color'])
bpy.data.meshes['edge'].materials[0] = procedural
for preferences.device in ('OPTIX', 'VULKAN'):
    pnoise.inputs['W'].default_value = 0
    pn['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
    view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())
    pn['Principled BSDF'].inputs['Base Color'].default_value = (0.05, 0.05, 0.05, 1)
    kept = view_of(held, edited(procedural))
    assert numpy.array_equal(kept, view_of(Viewport(), bpy.context.evaluated_depsgraph_get())), (
        'procedural bake kept', preferences.device)
    pnoise.inputs['W'].default_value = 1
    kept = view_of(held, edited(procedural))
    assert numpy.array_equal(kept, view_of(Viewport(), bpy.context.evaluated_depsgraph_get())), (
        'procedural bake restored', preferences.device)
bpy.data.meshes['edge'].materials[0] = material
bpy.data.materials.remove(procedural)
devices.device = 'OPTIX'
scene.flex_samples, scene.flex_denoise, scene.flex_restir = previews
power.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
# The image alone, scaled by an emission strength, only restates it: no unit bakes it again
power.links.new(image.outputs['Color'], power.nodes['Principled BSDF'].inputs['Emission Color'])
power.nodes['Principled BSDF'].inputs['Emission Strength'].default_value = 1.8
module['BAKE_TOLERANCE'], exporter = tolerance, types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
assert not exporter.placed, 'an image scaled bakes nothing'
# A trivial tree, its image read at the UV into Transmission, which the export makes math of the image, bakes nothing
power.links.new(power.nodes['Texture Coordinate'].outputs['UV'], image.inputs['Vector'])
power.links.new(image.outputs['Color'], power.nodes['Principled BSDF'].inputs['Transmission Weight'])
exporter = exported()
assert not exporter.placed, 'trivial trees bake nothing'
# Light Falloff's linear output, smoothed, emits as its strength by the ray's length, by the length squared over itself
# plus the smoothing, built of Light Path's ray length and math; a material's displacement by bump alone bends its
# normal as a Bump node of the height at the displacement's scale does, its midlevel no slope
falloff = bpy.data.materials.new('falloff')
nodes, links = falloff.node_tree.nodes, falloff.node_tree.links
bsdf, light = nodes['Principled BSDF'], nodes.new('ShaderNodeLightFalloff')
bsdf.inputs['Base Color'].default_value, bsdf.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
light.inputs['Strength'].default_value, light.inputs['Smooth'].default_value = 3, 0.5
links.new(light.outputs['Linear'], bsdf.inputs['Emission Strength'])
bpy.data.meshes['edge'].materials[0] = falloff
by_node = render()
def operated(operation, *operands, vector=False, tree=None):  # A math node's output of operands, sockets or values
    tree = nodes.id_data if tree is None else tree  # The tree given, else nodes'
    step = tree.nodes.new('ShaderNodeVectorMath' if vector else 'ShaderNodeMath')
    step.operation = operation
    for socket, operand in zip(step.inputs, operands):
        if isinstance(operand, bpy.types.NodeSocket): tree.links.new(operand, socket)
        elif operand is not None: socket.default_value = operand  # None left at its default
    return step.outputs[0]
length = nodes.new('ShaderNodeLightPath').outputs['Ray Length']
squared = operated('MULTIPLY', length, length)
ratio = operated('DIVIDE', squared, operated('ADD', squared, 0.5))
links.new(operated('MULTIPLY', operated('MULTIPLY', length, 3), ratio), bsdf.inputs['Emission Strength'])
assert numpy.allclose(render(), by_node, atol=1e-4), 'light falloff'
# A sun and the world, whose rays have no end, read Ray Length as the most a float holds, and Light Falloff there gives
# its strength alone by any output, as in Cycles: the export is that of the value itself
def endless():
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened('endless', sky=(1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('endless'), (0, 0, 2))
    lamp = add(bpy.data.lights.new('endless', 'SUN'), (0, 0, 0)).data
    lamp.use_nodes, read = True, lambda: exported().requests.getvalue()
    for tree, shader in ((lamp.node_tree, 'Emission'), (scene.world.node_tree, 'Background')):
        strength, falloff = tree.nodes[shader].inputs['Strength'], tree.nodes.new('ShaderNodeLightFalloff')
        falloff.inputs['Strength'].default_value, falloff.inputs['Smooth'].default_value = 3, 0.5
        far = operated('GREATER_THAN', tree.nodes.new('ShaderNodeLightPath').outputs['Ray Length'], 3e38, tree=tree)
        for value, output in (*((3, output) for output in falloff.outputs), (1, far)):
            strength.default_value = value
            due, link = read(), tree.links.new(output, strength)
            assert read() == due, ('a ray without an end', shader, output.name)
            tree.links.remove(link)
    scene, bpy.context.window.scene = kept, shown
endless()
# An export that ends by a script Flex refuses, in the world, a sun or a floor, leaves nothing to the next, the script
# gone: that is the one before it, of the floor glowing by Light Falloff and a lamp reading an attribute the floor reads
def refused():
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened('refused', sky=(1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('refused'), (0, 0, 2))
    lamp = add(bpy.data.lights.new('named', 'POINT'), (0, 0, 1)).data
    floor = shape('refused', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    bpy.data.meshes['refused'].attributes.new('named', 'FLOAT', 'POINT').data.foreach_set('value', (0.25, 0.5, 0.75, 1))
    lamp.use_nodes, nodes = True, floor.id_data.nodes
    for tree, socket in ((lamp.node_tree, lamp.node_tree.nodes['Emission'].inputs['Strength']), (floor.id_data,
            floor.inputs['Emission Color'])):
        (named := tree.nodes.new('ShaderNodeAttribute')).attribute_name = 'named'
        tree.links.new(named.outputs['Fac'], socket)
    floor.id_data.links.new(nodes.new('ShaderNodeLightFalloff').outputs['Linear'], floor.inputs['Emission Strength'])
    sun = add(bpy.data.lights.new('refused', 'SUN'), (0, 0, 0)).data
    sun.use_nodes, before = True, exported().requests.getvalue()
    for tree, name, input in ((scene.world.node_tree, 'Background', 'Strength'), (sun.node_tree, 'Emission',
            'Strength'), (floor.id_data, floor.name, 'Roughness')):
        script = compiled(tree.nodes, 'refused', 'shader far(output float Value = 1) { Value = trace(P, N); }')
        tree.links.new(script.outputs[0], tree.nodes[name].inputs[input])
        with rejected() as said: bpy.context.view_layer.update()
        assert 'which Flex does not translate' in said.getvalue(), ('refused', name, said.getvalue())
        tree.nodes.remove(script)
        assert exported().requests.getvalue() == before, ('an export after a refused one', name)
    scene, bpy.context.window.scene = kept, shown
refused()
# An image sequence is read at the file its user names at the scene's frame, by its length, start, offset and cycle, as
# Blender's own image user gives it (0, a file there is none of, pink and named), in a data block apart from the user's
def sequences():
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened('sequences', sky=(0, 0, 0))
    scene.camera, folder = add(bpy.data.cameras.new('sequences'), (0, 0, 2)), tempfile.TemporaryDirectory()
    colors = (1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 0), (0, 1, 1)
    for k, color in enumerate(colors, 1):
        picture = bpy.data.images.new('sequences', 8, 8)
        picture.pixels.foreach_set((*color, 1) * 64)
        picture.filepath_raw, picture.file_format = os.path.join(folder.name, f'file{k:04d}.png'), 'PNG'
        picture.save(), bpy.data.images.remove(picture)
    floor = shape('sequences', lambda bm: bmesh.ops.create_grid(bm, size=1, calc_uvs=True), (0, 0, 0))
    floor.inputs['Base Color'].default_value, floor.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
    floor.inputs['Specular IOR Level'].default_value = 0
    (node := floor.id_data.nodes.new('ShaderNodeTexImage')).image = bpy.data.images.load(os.path.join(folder.name,
        'file0001.png'))
    floor.id_data.links.new(node.outputs['Color'], floor.inputs['Emission Color'])
    node.image.source, user = 'SEQUENCE', node.image_user
    user.use_auto_refresh, held = True, len(bpy.data.images)
    for user.frame_duration, user.frame_start, user.frame_offset, user.use_cyclic, due in (
            (5, 1, 0, False, (0, 0, 1, 2, 3, 5, 5, 5, 5)), (5, 3, 0, False, (0, 0, 0, 0, 1, 3, 4, 5, 5)),
            (3, 1, 2, False, (2, 2, 3, 4, 5, 5, 5, 5, 5)), (3, 1, 0, True, (2, 3, 1, 2, 3, 2, 3, 1, 2)),
            (2, 1, 0, False, (0, 0, 1, 2, 2, 2, 2, 2, 2))):
        for frame, number in zip((-1, 0, 1, 2, 3, 5, 6, 7, 11), due):
            scene.frame_set(frame)
            read = [tuple(mean[:3].tolist()) for *_, mean in exported().shape[2].values()]
            assert read == [colors[number - 1]] * (number > 0) and (number > 0) != any('missing files' in text for text
                in module['SKIPPED']), ('sequence', user.frame_duration, user.frame_start, user.frame_offset, frame,
                read)
    assert len(bpy.data.images) == held and not node.image.has_data, 'a sequence read apart'
    # A viewport reads a file once: not again as a slider or an object moves, nor as an object comes, nor at a frame of
    # the same file; of two nodes only the one's whose file is another; and again once the file is written anew
    beside, reads, load = floor.id_data.nodes.new('ShaderNodeTexImage'), [], module['Frame'].load
    beside.image, beside.image_user.frame_duration, beside.image_user.use_auto_refresh = node.image, 5, True
    floor.id_data.links.new(beside.outputs['Color'], floor.inputs['Base Color'])
    module['Frame'].load = lambda self: (reads.append(self.key[1]), load(self))[1]
    kept_view = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0, manifold=0)
    kept_view.start = lambda *given: Viewport.engine.start(kept_view, *given)
    def told(change):  # The numbers read as it changes
        reads.clear(), updating(pipe := lambda _, graph: kept_view.start(graph, True), change)
        kept_view.start(bpy.context.evaluated_depsgraph_get(), True)  # As a view asks at a new frame, told of nothing
        return sorted(reads)
    scene.frame_set(1)
    for change, due in ((lambda: None, [1]), (lambda: setattr(floor.inputs['Roughness'], 'default_value', 0.3), []),
            (lambda: setattr(bpy.data.objects['sequences'].location, 'x', 0.1), []), (lambda: plane('beside', 3), []),
            (lambda: scene.frame_set(2), [2]), (lambda: scene.frame_set(3), [3]), (lambda: (shutil.copyfile(
            os.path.join(folder.name, 'file0005.png'), os.path.join(folder.name, 'file0003.png')), setattr(
            floor.inputs['Roughness'], 'default_value', 0.4)), [3])):
        assert (read := told(change)) == due, ('files read', due, read)
    picture, = (picture for picture, _ in kept_view.shape[2] if picture.key[1] == 3)  # Now of the fifth's color, its
    # pixels at hand once a render freed them
    module['freed'](), picture.pixels.foreach_get(pixels := numpy.empty(len(picture.pixels), 'f'))
    assert numpy.array_equal(pixels, (*colors[4], 1) * 64), ('a picture freed', pixels[:4])
    module['Frame'].load = load
    floor.id_data.nodes.remove(beside)
    # Drawn: an animation, a still and a viewport, which takes a new frame without an update from Blender, as it reports
    # none, but not where the image isn't refreshed by itself, as Blender's
    scene.flex_samples, scene.frame_end = 4, 3
    near = lambda image, number: numpy.allclose(image[..., :3], colors[number - 1], atol=0.01)
    for preferences.device in ('OPTIX', 'VULKAN'):
        bpy.ops.render.render(animation=True, scene=scene.name)
        film = [numpy.array(bpy.data.images.load(scene.render.frame_path(frame=k), check_existing=False).pixels
            ).reshape(-1, 4) for k in (1, 2, 3)]
        scene.frame_set(2)
        view, still = Viewport(), render()
        view.view_update = lambda context, update: update and Viewport.engine.view_update(view, context, update)
        user.frame_duration, drawn = 5, []
        for frame, user.use_auto_refresh, told in ((1, True, True), (3, True, False), (4, True, False),
                (4, False, True), (5, False, False)):  # That setting's change it does report
            scene.frame_set(frame)
            drawn.append(view_of(view, bpy.context.evaluated_depsgraph_get() if told else None))
        user.frame_duration, user.use_auto_refresh = 2, True
        assert all(map(near, (*film, still, *drawn), (1, 2, 2, 2, 1, 5, 4, 4, 4))), ('sequence drawn',
            preferences.device, [image[..., :3].mean((*range(image.ndim - 1),)) for image in (*film, still, *drawn)])
    scene, bpy.context.window.scene, preferences.device = kept, shown, device
    folder.cleanup()
sequences()
# So is a movie, by its image user alike but for its first frame before it, of five colours Blender's sequencer writes,
# half-tones and a dark one among them, by which a wrong color space shows
def movies():
    global scene
    kept, shown, folder = scene, bpy.context.window.scene, tempfile.TemporaryDirectory()
    colors, film = ((1, 0, 0), (0.5, 0.5, 0.5), (0, 0.03, 1), (1, 0.5, 0), (0, 1, 0.5)), bpy.data.scenes.new('film')
    bpy.context.window.scene, made, film.frame_end = film, film.render, 5
    strips = film.sequence_editor_create().strips
    for k, color in enumerate(colors, 1):
        strips.new_effect(name=f'film {k}', type='COLOR', channel=1, frame_start=k, length=1).color = Color(
            color).from_scene_linear_to_srgb()  # Whose linear light Raw writes, so that the film holds the color
    made.resolution_x = made.resolution_y = 32
    film.view_settings.view_transform, made.image_settings.media_type = 'Raw', 'VIDEO'
    made.ffmpeg.format, made.ffmpeg.codec, made.ffmpeg.constant_rate_factor = 'MKV', 'FFV1', 'LOSSLESS'
    made.filepath, made.use_file_extension = os.path.join(folder.name, 'film.mkv'), False
    bpy.ops.render.render(animation=True, scene=film.name)
    scene = opened('movies', sky=(0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('movies'), (0, 0, 2))
    (floor := plane('movies', 0)).inputs['Emission Strength'].default_value = 1
    (node := floor.id_data.nodes.new('ShaderNodeTexImage')).image = bpy.data.images.load(made.filepath)
    floor.id_data.links.new(node.outputs['Color'], floor.inputs['Emission Color'])
    user, held = node.image_user, len(bpy.data.images)
    for user.frame_duration, user.frame_start, user.frame_offset, user.use_cyclic, due in (
            (5, 1, 0, False, (1, 1, 2, 3, 5, 5)), (5, 3, 0, False, (1, 1, 1, 1, 3, 4)),
            (3, 1, 2, False, (2, 3, 4, 5, 5, 5)), (3, 1, 0, True, (3, 1, 2, 3, 2, 3))):
        for frame, number in zip((0, 1, 2, 3, 5, 6), due):
            scene.frame_set(frame)
            read = [mean[:3] for *_, mean in exported().shape[2].values()]
            assert len(read) == 1 and numpy.allclose(read[0], Color(colors[number - 1]).from_srgb_to_scene_linear(),
                atol=0.01), ('movie', user.frame_duration, user.frame_start, user.frame_offset, frame, read)
        assert len(module['MOVIES']) == 1, 'a movie kept open'
    module['release'](scene)
    assert not module['MOVIES'] and not module['FRAMES'], 'a movie closed once a render is done'
    assert len(bpy.data.images) == held and numpy.allclose(node.image.pixels[:3], colors[0], atol=0.01), 'read apart'
    scene, bpy.context.window.scene = kept, shown
    folder.cleanup()
movies()
displaced = bpy.data.materials.new('displaced')
nodes, links = displaced.node_tree.nodes, displaced.node_tree.links
height, displacement = nodes.new('ShaderNodeTexNoise'), nodes.new('ShaderNodeDisplacement')
height.inputs['Scale'].default_value = 4  # Of the position, which no bake reads: both shade it live, the same steps
links.new(nodes.new('ShaderNodeNewGeometry').outputs['Position'], height.inputs['Vector'])
displacement.inputs['Midlevel'].default_value, displacement.inputs['Scale'].default_value = 0.5, 2  # Exact in float
links.new(height.outputs['Fac'], displacement.inputs['Height'])
links.new(displacement.outputs[0], nodes['Material Output'].inputs['Displacement'])
displaced.displacement_method = 'BUMP'
bpy.data.meshes['edge'].materials[0] = displaced
by_displacement, bump = render(), nodes.new('ShaderNodeBump')
bump.inputs['Distance'].default_value = 2
links.new(height.outputs['Fac'], bump.inputs['Height'])
links.new(bump.outputs['Normal'], nodes['Principled BSDF'].inputs['Normal'])
links.remove(nodes['Material Output'].inputs['Displacement'].links[0])
assert numpy.allclose(render(), by_displacement, atol=1e-4), 'displacement by bump'

# A bump bakes its height's gradient along its point, central differences a quarter texel apart, the Bump's heights
# its dot products with its shifted points' offsets: of a sine of the generated x, exactly its derivative's
bumps, summarize = [], module['summarize']
def summarized(expression, table, scales, depth=[0]):  # The top expressions summarized under a bump: height, gradient
    if 'BUMP' in (scales or ()) and not depth[0]: bumps.append(expression)
    depth[0] += 1
    value = summarize(expression, table, scales)
    depth[0] -= 1
    return value
bumped = bpy.data.scenes.new('bumped')
bumped.render.engine, bumped.flex_samples = 'FLEX', 256
lightpaths(bumped)
bumped.render.resolution_x = bumped.render.resolution_y = 128
bumped.render.image_settings.file_format, bumped.render.filepath = 'OPEN_EXR', bpy.app.tempdir + 'bumped.exr'
bumped.world = bpy.data.worlds.new('dark')
bumped.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
data, bm = bpy.data.meshes.new('bumped'), bmesh.new()
bm.loops.layers.uv.new(), bmesh.ops.create_grid(bm, size=1, calc_uvs=True), bm.to_mesh(data)
bumped.collection.objects.link(bpy.data.objects.new('bumped', data))
nodes, links = (tree := bpy.data.materials.new('bumped')).node_tree.nodes, tree.node_tree.links
data.materials.append(tree)
axis, sine, bump = (nodes.new(kind) for kind in ('ShaderNodeSeparateXYZ', 'ShaderNodeMath', 'ShaderNodeBump'))
links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], axis.inputs[0])
links.new(axis.outputs['X'], sine.inputs[0]), links.new(sine.outputs[0], bump.inputs['Height'])
links.new(bump.outputs['Normal'], nodes['Principled BSDF'].inputs['Normal'])
sine.operation, module['summarize'] = 'SINE', summarized
sine_scaled = nodes.new('ShaderNodeMath')
sine_scaled.operation, sine_scaled.inputs[1].default_value = 'MULTIPLY', 10
links.new(axis.outputs['X'], sine_scaled.inputs[0]), links.new(sine_scaled.outputs[0], sine.inputs[0])
exporter = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
bpy.context.window.scene = bumped
Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
assert len(bumps) == 2, 'bump gradient'  # Its height's and its gradient's
at = numpy.array((0.3, 0.6, 0.5))
gradient = flex.fold(flex.moved_to(bumps[1], at, {}, 'GENERATED'))
assert numpy.allclose(gradient, (10 * math.cos(10 * at[0]), 0, 0), rtol=1e-3, atol=1e-3), ('gradient', gradient)
# A noise bump at grazing light (scale 0.15, detail 5, roughness 0.25, lacunarity 4, distance 50), its gradient baked
# at 16 samples a period of its finest octave, 3488 texels, as both its octaves' gradients and the period ask, renders
# as live does within 0.016 (p99 of 128 x 128 pixels over 64 texels at 256 samples): baked 0.0124, against a seed
# floor of 0.0053. Live's own one-sided step errs: on a stand-in fBm of this structure, against a float64 derivative,
# live's gradient is 1% off (p99) and the bake's 0.5%, so most of what is left is likely live's. At 8 samples a period
# it was 0.0246, at the height's octave cutoff 0.0815, and a baked height read at the Bump's shifted points, as before,
# 1.36
noise = nodes.new('ShaderNodeTexNoise')
for name, value in (('Scale', 0.15), ('Detail', 5), ('Roughness', 0.25), ('Lacunarity', 4)):
    noise.inputs[name].default_value = value
links.new(noise.outputs['Fac'], bump.inputs['Height'])
bump.inputs['Distance'].default_value = 50
bumped.camera = add(bpy.data.cameras.new('bumped camera'), (0, 0, 0), into=bumped)
bumped.camera.location, bumped.camera.data.type, bumped.camera.data.ortho_scale = (0.1, 0.1, 1), 'ORTHO', 2 * 64 / 3488
sun = bpy.data.objects.new('bumped sun', bpy.data.lights.new('bumped sun', 'SUN'))
bumped.collection.objects.link(sun)
sun.data.energy, sun.rotation_euler = 5, (math.radians(75), 0, math.radians(30))
exporter.requests = io.BytesIO()
Viewport.engine.start(exporter, bpy.context.evaluated_depsgraph_get())
assert [exporter.shape[2][unit][1] for _, key, unit, *_ in exporter.placed] == [3488], 'bump bakes its gradient'
def shaded():  # The bumped scene rendered, its pixels
    return render(bumped, 128)
baked, points, module['POINTS'] = shaded(), module['POINTS'], ()  # Live: no unit reads a point
live, module['POINTS'], module['summarize'] = shaded(), points, summarize
assert numpy.percentile(numpy.abs(baked - live).max(-1), 99) < 0.016, 'baked bump'
# Each image the materials read is stored in the smallest format exact for it: a heightmap read from a 16-bit PNG,
# 0.5 + 0.02 sin(16 pi u) over 2048 texels, as 16-bit UNORM, read as the correctly rounded k / 65535 where Blender has
# k * (1 / 65535) (512 of the 65536 codes an ulp apart); floats that are halves as halves; others as floats. Filtered
# in hardware, 16-bit UNORM errs by up to half its ulp and halves round to halves, which a Bump's differences magnify:
# under a Bump of distance 1, sun at 15 degrees, 4 pixels a texel, the heightmap rendered as 16-bit UNORM every pixel
# off its floats, by 0.04 at the median. Images a Bump differentiates keep floats, and render as their floats do
size = 2048
heights = numpy.rint((0.5 + 0.02 * numpy.sin(16 * math.pi * (numpy.arange(size) + 0.5) / size)) * 65535)
rows = numpy.tile(numpy.stack((heights, heights, heights, numpy.full(size, 65535)), -1).astype('>u2'), (size, 1, 1))
chunk = lambda kind, data: struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
open(bpy.app.tempdir + 'heights.png', 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', size,
    size, 16, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + row.tobytes() for row in rows))) + chunk(
    b'IEND', b''))  # RGBA of 16 bits, its rows unfiltered
sixteen = bpy.data.images.load(bpy.app.tempdir + 'heights.png')
sixteen.colorspace_settings.is_data = True
floats, halves = (bpy.data.images.new(name, size, size, float_buffer=True) for name in ('heights', 'halves'))
floats.colorspace_settings.is_data = halves.colorspace_settings.is_data = True
pixels = numpy.empty(4 * size * size, 'f')
sixteen.pixels.foreach_get(pixels)
pixels.reshape(-1, 4)[:, 3] = 1e5
floats.pixels.foreach_set(pixels)
halves.pixels.foreach_set((numpy.rint(pixels * 1024) / 1024).clip(0, 1).astype('f'))  # Multiples of 2^-10: halves
read = nodes.new('ShaderNodeTexImage')
links.new(read.outputs['Color'], nodes['Principled BSDF'].inputs['Base Color'])
def stored(image):  # The format the export stores the image in, as the materials read it
    read.image, export = image, types.SimpleNamespace(visible=(), requests=io.BytesIO(),
        denoising=0)  # Anew, not an update
    Viewport.engine.start(export, bpy.context.evaluated_depsgraph_get())
    return next(entry for key, entry in export.shape[2].items() if key == (image, read.extension))[2] >> 26 & 3
assert [stored(image) for image in (sixteen, halves, floats)] == [3, 2, 0], '16-bit heights stored'
other = nodes.new('ShaderNodeTexImage')  # The halves under the Bump, then an edit swapping the two images' links: the
other.image, read.image = halves, sixteen  # update starts anew, as an export anew keeps the heightmap floats
links.new(other.outputs['Color'], bump.inputs['Height'])
export = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
# As the engine starts anew
export.start = lambda *given: Viewport.engine.start(export, *given)
Viewport.engine.start(export, bpy.context.evaluated_depsgraph_get())
links.new(read.outputs['Color'], bump.inputs['Height'])
links.new(other.outputs['Color'], nodes['Principled BSDF'].inputs['Base Color'])
depsgraph, export.requests = bpy.context.evaluated_depsgraph_get(), io.BytesIO()
Viewport.engine.start(export, updated(depsgraph, tree, is_updated_geometry=False, is_updated_transform=False))
assert export.shape[2][sixteen, read.extension][2] >> 26 & 3 == 0, '16-bit heights swapped'
assert [stored(image) for image in (sixteen, halves)] == [0, 0], '16-bit heights differentiated'
bump.inputs['Distance'].default_value, bumped.camera.data.ortho_scale, sun.rotation_euler.z = 1, 2 * 32 / size, \
    math.radians(90)
preferences = bpy.context.preferences.addons[module['__name__']].preferences
device = preferences.device
for preferences.device in ('OPTIX', 'VULKAN'):
    read.image = sixteen
    rendered = shaded()
    read.image = floats
    assert numpy.array_equal(rendered, shaded()), ('16-bit heights', preferences.device)
preferences.device = device
bpy.context.window.scene = scene
# Files of 8 bits a channel read ahead of Blender, in threads, are its images to the bit: the scene pipes the same bytes
# as with each decoded by Blender before, by straight alpha of any value and of 0 and 1 alone, gray, gray with alpha, a
# palette with transparent entries, and JPEG. Left to Blender: 16 bits, a file cut off, one missing, and alpha
# premultiplied or ignored, by which it changes the colors
random, files = numpy.random.default_rng(0), opened('files')
def png(name, kind, rows, depth=8, extra=b'', cut=None):  # Of PNG's kind of colors, its rows' bytes in the last axis
    data = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', 13, len(rows), depth, kind, 0, 0, 0)) + extra \
        + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + row.tobytes() for row in rows))) + chunk(b'IEND', b'')
    open(bpy.app.tempdir + name, 'wb').write(data[:cut])
    return bpy.data.images.load(bpy.app.tempdir + name, check_existing=False)
levels = random.integers(0, 256, (11, 13, 4), 'u1')
masked = numpy.dstack((levels[..., :3], levels[..., 3] // 128 * 255))
photo = bpy.data.images.new('photo', 40, 24)
photo.pixels.foreach_set(random.random(4 * 40 * 24, 'f'))
photo.file_format = 'JPEG'
photo.save(filepath=bpy.app.tempdir + 'photo.jpg')
own = [png('straight.png', 6, levels), png('masked.png', 6, masked), png('gray.png', 0, levels[..., :1]), png(
    'mist.png', 4, levels[..., :2]), png('palette.png', 3, levels[..., :1] % 5, extra=chunk(b'PLTE', levels[0, :5,
    :3].tobytes()) + chunk(b'tRNS', b'\xff\0\x40')), bpy.data.images.load(bpy.app.tempdir + 'photo.jpg')]
others = [png('deep.png', 2, levels[..., :3].repeat(2, 2), 16), png('cut.png', 6, levels, cut=300), *(png(
    mode + '.png', 6, levels) for mode in ('PREMUL', 'NONE')), png('missing.png', 6, levels)]
others[2].alpha_mode, others[3].alpha_mode = 'PREMUL', 'NONE'
os.remove(bpy.app.tempdir + 'missing.png')
data = bpy.data.meshes.new('files')
data.from_pydata([(0, 0, 0), (1, 0, 0), (0, 1, 0)], [], [(0, 1, 2)])
data.uv_layers.new()
add(data, (0, 0, 0), into=files)
for image in own + others:
    data.materials.append(bpy.data.materials.new(image.name))
    tree = data.materials[-1].node_tree
    (read := tree.nodes.new('ShaderNodeTexImage')).image = image
    for output, input in (('Color', 'Base Color'), ('Alpha', 'Alpha')):
        tree.links.new(read.outputs[output], tree.nodes['Principled BSDF'].inputs[input])
reader, taken = module['File'].read, []
def noted(file):  # Its images taken ahead, none where Blender is to read them
    taken.append(reader(file) and os.path.basename(file.path))
    return taken[-1] and file
module['File'].read = noted
ahead = exported().requests.getvalue()
assert {*taken} == {None, *(os.path.basename(image.filepath) for image in own)}, ('files read ahead', taken)
taken.clear(), [image.pixels[:1] for image in own]  # Now each decoded by Blender
assert exported().requests.getvalue() == ahead and not {*taken} - {None}, 'files read ahead as Blender decodes them'
module['File'].read = reader
bpy.context.window.scene = scene
# An engine persistent data keeps renders on the device the preference changed to since, as a new engine does
if len(starting('device switch')) == 2:  # From one to the other: neither judged alone
    scene.render.use_persistent_data, preferences.device = True, 'OPTIX'
    optix = numpy.array(shot().pixels)
    preferences.device = 'VULKAN'
    switched = numpy.array(shot().pixels)
    scene.render.use_persistent_data = False
    assert numpy.array_equal(switched, numpy.array(shot().pixels)) and not numpy.array_equal(switched, optix), \
        'device switch'
    preferences.device = device

# Glass bumped by a step of no derivatives here, a Voronoi's, leaves its caustics to paths: the report names it while High
# Fidelity Caustics is on, not while it is off, nor glass of the mesh's own normal
bent = new('bent glass')
data, bm = bpy.data.meshes.new('bent sheet'), bmesh.new()
bmesh.ops.create_grid(bm, size=1), bm.to_mesh(data)
bent.collection.objects.link(bpy.data.objects.new('bent sheet', data))
data.materials.append(pane := bpy.data.materials.new('bent glass'))
principled, bump = pane.node_tree.nodes['Principled BSDF'], pane.node_tree.nodes.new('ShaderNodeBump')
principled.inputs['Transmission Weight'].default_value, principled.inputs['Roughness'].default_value = 1, 0
pane.node_tree.links.new(pane.node_tree.nodes.new('ShaderNodeTexVoronoi').outputs[0], bump.inputs['Height'])
def named(manifold):  # Whether the export's report names the glass
    bpy.context.window.scene = bent
    exported(manifold=manifold)
    return any('High Fidelity Caustics' in text and "'bent glass'" in text for text in flex.SKIPPED)
assert not named(1), 'glass of its mesh\'s normal, whose caustics are searched, not named'
pane.node_tree.links.new(bump.outputs['Normal'], principled.inputs['Normal'])
assert named(1) and not named(0), 'glass bumped by a Voronoi named as path traced while caustics are searched'
bpy.context.window.scene = scene

# A glass sheet whose normal an image maps: a caster of SMS, marked, its normal's steps ended by the map's, while
# caustics are on; none while they are off, nor a diffuse one, nor one bumped, by a noise of its object's coordinates
bumped = new('bumped caster')
data, bm = bpy.data.meshes.new('bumped sheet'), bmesh.new()
bmesh.ops.create_grid(bm, size=1), bm.to_mesh(data)
bumped.collection.objects.link(bpy.data.objects.new('bumped sheet', data))
data.materials.append(glass := bpy.data.materials.new('bumped glass'))
nodes, links, principled = glass.node_tree.nodes, glass.node_tree.links, glass.node_tree.nodes['Principled BSDF']
principled.inputs['Transmission Weight'].default_value, principled.inputs['Roughness'].default_value = 1, 0.025
links.new((bump := nodes.new('ShaderNodeBump')).outputs['Normal'], principled.inputs['Normal'])
links.new((noise := nodes.new('ShaderNodeTexNoise')).outputs['Fac'], bump.inputs['Height'])
links.new(nodes.new('ShaderNodeTexCoord').outputs['Object'], noise.inputs['Vector'])
def casting(manifold=1):  # The sheet's marks as a caster and as one of a bent normal, and the steps LAST ends one at
    bpy.context.window.scene = bumped
    engine = exported(manifold=manifold)
    steps = engine.requests.getvalue()
    codes = numpy.frombuffer(steps, '<u4', 4 * struct.unpack('<11I', steps[:44])[2], 44)[::4]
    return max(int(row[1]) & (flex.CASTER | flex.MAPPED) for row in engine.shape[1]), [[*flex.OPS][c & 255]
        for c in codes if c & flex.LAST]
assert casting() == (0, []), 'bumped glass, whose caustics paths carry at less noise, no caster'
assert casting(0) == (0, []), 'bumped glass as any surface with caustics off'
links.new((mapping := nodes.new('ShaderNodeNormalMap')).outputs['Normal'], principled.inputs['Normal'])
links.new((waves := nodes.new('ShaderNodeTexImage')).outputs['Color'], mapping.inputs['Color'])
waves.image = bpy.data.images.new('waves', 8, 8, float_buffer=True, is_data=True)
assert casting() == (flex.CASTER | flex.MAPPED, ['NORMAL_MAP']), 'glass of a normal map read linearly a caster'
links.new(mapping.outputs['Normal'], bump.inputs['Normal'])
links.new(bump.outputs['Normal'], principled.inputs['Normal'])
assert casting() == (0, []), 'glass bumped over a normal map no caster'
links.new(mapping.outputs['Normal'], principled.inputs['Normal'])
waves.interpolation = 'Closest'
assert casting() == (0, []), 'glass of a normal map in steps no caster'
waves.interpolation = 'Linear'
principled.inputs['Transmission Weight'].default_value = 0
assert casting() == (0, []), 'normal mapped diffuse sheet no caster'
principled.inputs['Transmission Weight'].default_value = 1
# And mixed by Is Shadow Ray with a Transparent, as water is made clear to light samples: paths meet the glass alone, so
# no closures are kept and it casts; by Is Camera Ray, which paths tell apart, it is a mix and casts none
links.new(principled.outputs[0], (clear := nodes.new('ShaderNodeMixShader')).inputs[1])
links.new(nodes.new('ShaderNodeBsdfTransparent').outputs[0], clear.inputs[2])
links.new(clear.outputs[0], nodes['Material Output'].inputs['Surface'])
links.new((rays := nodes.new('ShaderNodeLightPath')).outputs['Is Shadow Ray'], clear.inputs[0])
assert casting() == (flex.CASTER | flex.MAPPED, ['NORMAL_MAP']), 'glass clear to shadow rays alone a caster'
links.new(rays.outputs['Is Camera Ray'], clear.inputs[0])
assert casting() == (0, []), 'glass clear to camera rays no caster'
# Two bumped glasses, whose caustics paths carry, aimed at the sun of a sky's picture by the first one's IOR: as a value
# of another material or of a glass changes, a viewport's steps tell the IOR, and its report the glasses, that a whole
# export of the scene as it is tells
aiming = opened('bumped glasses under a sky')
aiming.world.node_tree.links.new((heaven := aiming.world.node_tree.nodes.new('ShaderNodeTexEnvironment')).outputs[0],
    aiming.world.node_tree.nodes['Background'].inputs['Color'])
heaven.image = bpy.data.images.new('heaven', 8, 4, float_buffer=True)
sheets = {}
for name, ior in (('first', 1.3), ('second', 1.6), ('matte', None)):
    data, bm = bpy.data.meshes.new(name + ' sheet'), bmesh.new()
    bmesh.ops.create_grid(bm, size=1), bm.to_mesh(data)
    aiming.collection.objects.link(bpy.data.objects.new(name + ' sheet', data))
    data.materials.append(bpy.data.materials.new(name + ' sheet'))
    nodes, links = data.materials[0].node_tree.nodes, data.materials[0].node_tree.links
    sheets[name] = nodes['Principled BSDF']
    if not ior: continue
    for input, value in (('Transmission Weight', 1), ('Roughness', 0), ('IOR', ior)):
        sheets[name].inputs[input].default_value = value
    links.new((bump := nodes.new('ShaderNodeBump')).outputs['Normal'], sheets[name].inputs['Normal'])
    links.new((noise := nodes.new('ShaderNodeTexNoise')).outputs['Fac'], bump.inputs['Height'])
    links.new(nodes.new('ShaderNodeTexCoord').outputs['Object'], noise.inputs['Vector'])
def aims(piped):  # The steps aiming at the sun, of a scene's steps or of an update's
    head, count = (44, struct.unpack('<11I', piped[:44])[2]) if piped[:4] == struct.pack('<I', flex.SCENE) else \
        (8, struct.unpack('<2I', piped[:8])[1])
    steps = numpy.frombuffer(piped, '<u4', 4 * count, head).reshape(-1, 4)
    return steps[steps[:, 0] == flex.CODES['SUNWARD']].tolist()
carried = lambda: sorted(text for text in flex.SKIPPED if 'High Fidelity Caustics' in text)  # The glasses named
exporter = exported(manifold=1)
exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
for name, input, value in (('matte', 'Roughness', 0.3), ('matte', 'Roughness', 0.4), ('second', 'IOR', 1.7),
        ('matte', 'Roughness', 0.6), ('first', 'IOR', 1.4), ('matte', 'Roughness', 0.7)):
    sheets[name].inputs[input].default_value, exporter.requests = value, io.BytesIO()
    (altered := bpy.data.materials[name + ' sheet']).update_tag()
    exporter.start(updated(bpy.context.evaluated_depsgraph_get(), altered, is_updated_geometry=False,
        is_updated_transform=False), True)
    heard, piped, whole = carried(), exporter.requests.getvalue(), exported(manifold=1).requests.getvalue()
    first = numpy.float32(sheets['first'].inputs['IOR'].default_value).view('I')
    assert piped[:4] == struct.pack('<I', flex.STEPS) and aims(piped) == aims(whole) == [[flex.CODES['SUNWARD'], first,
        1, 1]], ('aim past bumped glass after a change', name, value, aims(piped), aims(whole))
    assert heard == carried() and len(heard) == 2, ('bumped glasses named after a change', name, value, heard)
# High Fidelity Caustics switched in a viewport, which Blender reports as the scene's alone if at all, pipe nothing:
# glass bumped and glass mapped by an image are marked, and their normals' steps ended, whether caustics are on or off,
# and the aim piped, so that the renderer goes by its request alone
nodes, links = bpy.data.materials['second sheet'].node_tree.nodes, bpy.data.materials['second sheet'].node_tree.links
links.new((bending := nodes.new('ShaderNodeNormalMap')).outputs['Normal'], sheets['second'].inputs['Normal'])
links.new((ripples := nodes.new('ShaderNodeTexImage')).outputs['Color'], bending.inputs['Color'])
ripples.image = bpy.data.images.new('ripples', 8, 8, float_buffer=True, is_data=True)
def scened(manifold):  # Its rows' marks, its materials' steps and its scene's marks as piped, by name
    whole = exported(manifold=manifold)
    piped = whole.requests.getvalue()
    steps = numpy.frombuffer(piped, '<u4', 4 * struct.unpack('<11I', piped[:44])[2], 44).reshape(-1, 4).tolist()
    end = max(k for k, step in enumerate(steps) if step[0] & flex.CODE == flex.CODES['END']) + 1
    return whole.shape[1], steps[:end], {flex.NAMES[code & flex.CODE]: rest for code, *rest in steps[end:]}
def switched():  # The scene's marks with caustics on and off, all else piped the same
    (rows, steps, on), (others, same, off) = scened(1), scened(0)
    assert rows == others and steps == same, 'caustics switched, other rows or steps'
    return on, off, {int(row[1]) & (flex.CASTER | flex.MAPPED | flex.BENT) for row in rows}, sum(step[0] & flex.LAST > 0
        for step in steps)
aim = int(numpy.float32(sheets['first'].inputs['IOR'].default_value).view('I'))
on, off, marks, ends = switched()
assert marks == {0, flex.BENT, flex.CASTER | flex.MAPPED} and ends == 1, ('caustics switched, marks', marks, ends)
assert on['SUNWARD'] == [aim, 1, 1] and off['SUNWARD'] == [aim, 1, 0] and {*on} - {*off} == {'MANIFOLD',
    'MAPPED_CASTER'}, ('caustics switched, aim', on, off)
exporter = exported()
for exporter.manifold in (1, 0, 1):
    exporter.requests = io.BytesIO()
    Viewport.engine.start(exporter, updated(bpy.context.evaluated_depsgraph_get(), aiming, is_updated_transform=False),
        True)
    assert not exporter.requests.getvalue(), ('caustics switched, piped', exporter.manifold)
aiming.world.node_tree.links.remove(aiming.world.node_tree.nodes['Background'].inputs['Color'].links[0])
bpy.data.objects['matte sheet'].visible_shadow = False
on, off, *_ = switched()
assert on['VEILED'] == [0, 1, 1] and off['VEILED'] == [0, 1, 0] and 'SUNWARD' not in on, (
    'caustics switched, hidden', on, off)
bpy.context.window.scene = scene
# Three materials that share the units a node group bakes, the third reading the first one's and the second one's: as a
# value in the group or of one of them changes, a viewport's steps are those a whole export of the scene as it is pipes
sharing = opened('units shared')
into, out = (chain := bpy.data.node_groups.new('units shared', 'ShaderNodeTree')).nodes.new('NodeGroupInput'), \
    chain.nodes.new('NodeGroupOutput')
chain.interface.new_socket('Own', in_out='INPUT', socket_type='NodeSocketFloat')
chain.interface.new_socket('Value', in_out='OUTPUT', socket_type='NodeSocketFloat')
noise = chain.nodes.new('ShaderNodeTexNoise')
noise.inputs['Detail'].default_value = 0
chain.links.new(chain.nodes.new('ShaderNodeTexCoord').outputs['UV'], noise.inputs['Vector'])
value = noise.outputs['Fac']
for k in range(9):  # Enough steps to bake, the last by the material's own value
    (step := chain.nodes.new('ShaderNodeMath')).operation = 'ADD' if k % 2 else 'POWER'
    chain.links.new(value, step.inputs[0])
    step.inputs[1].default_value, value = 1.1 + k / 100, step.outputs[0]
chain.links.new(into.outputs['Own'], step.inputs[1]), chain.links.new(value, out.inputs['Value'])
owned = {'the group': chain.nodes['Math'].inputs[1]}
for name, uses in (('first', {'Metallic': 1.5}), ('second', {'Metallic': 2.5}), ('third', {'Metallic': 1.5,
        'Roughness': 2.5})):
    data, bm = bpy.data.meshes.new(name + ' share'), bmesh.new()
    bm.loops.layers.uv.new(), bmesh.ops.create_grid(bm, size=1, calc_uvs=True), bm.to_mesh(data)
    sharing.collection.objects.link(bpy.data.objects.new(name + ' share', data))
    data.materials.append(bpy.data.materials.new(name + ' share'))
    nodes, links = data.materials[0].node_tree.nodes, data.materials[0].node_tree.links
    for input, own in uses.items():
        (use := nodes.new('ShaderNodeGroup')).node_tree, use.inputs[0].default_value = chain, own
        links.new(use.outputs[0], nodes['Principled BSDF'].inputs[input])
        owned[name, input] = use.inputs[0]
def stepped(piped):  # The steps of a scene or of an update of them
    head, count = (44, struct.unpack('<11I', piped[:44])[2]) if piped[:4] == struct.pack('<I', flex.SCENE) else \
        (8, struct.unpack('<2I', piped[:8])[1])
    steps = numpy.frombuffer(piped, '<u4', 4 * count, head).reshape(-1, 4).copy()
    steps[(steps[:, 0] == 0) & (steps[:, 2] == 0), 3] = 0  # A list of no tiles, which a scene alone flags the bakes'
    return steps
def rerun(piped):  # Of an update of steps, the tables it brings by their first texels, and the bakes it runs again
    at, tables = 8 + 16 * struct.unpack('<2I', piped[:8])[1], {}
    while (place := struct.unpack('<2I', piped[at:at + 8])) != (0, 0):
        tables[place[0] & 2 ** 31 - 1] = piped[at + 8:at + 8 + 16 * place[1]]
        at += 8 + 16 * place[1]
    at += 8
    while struct.unpack('<I', piped[at:at + 4])[0] < 2 ** 32 - 1: at += 8  # The light power hints
    return tables, struct.unpack_from(f'<{struct.unpack_from("<I", piped, at + 8)[0]}I', piped, at + 12)
def baked(exporter, held):  # What the texture of each bake holds by the exporter's last request, by its first texel:
    # the steps it was last baked by, and what the tables they read held then
    piped = exporter.requests.getvalue()
    steps, tables = stepped(piped), {}
    if piped[:4] == struct.pack('<I', flex.SCENE):
        held.clear()
        tables = {entry[0]: numpy.array(flex.table(flex.SOURCES[key]), '<f4').tobytes() for key, entry in
            exporter.shape[2].items() if isinstance(key, bpy.types.Node)}
        run = [k + 2 for k in range(len(steps) - 1) if not steps[k:k + 2, 0].any() and steps[k + 1, 1] >= exporter.piped
            and steps[k + 1, 2:].all()]
    else: tables, run = rerun(piped)
    for k in run:
        program = steps[k:k + 1 + (steps[k:, 0] & flex.CODE == flex.CODES['END']).argmax()]
        held[int(steps[k - 1, 1])] = program.tobytes(), [tables[texel] for code, texel, *_ in program.tolist()
            if flex.NAMES[code & flex.CODE] in flex.READS and texel in tables]
    return held
def numbered(exporter):  # What each row kept for the next update holds, by its place: its steps, what goes by a step's
    # or a texel's number, and what it tells of itself
    listed = lambda steps: [[*map(int, step)] for step in steps]
    counted = lambda ledger: {int(k): bytes(v) if isinstance(v, numpy.ndarray) else v for k, v in ledger.items()}
    return {at: (*map(listed, steps), bakes, [(tile, hint, listed(steps)) for tile, _, _, (hint, steps), *_ in placed],
        [*map(counted, numbers)], {image.name for image in images}, {material.name for material in unclosed},
        {*skipped}, row, end) for at, _, _, row, end, (*steps, bakes, placed), (images, unclosed, skipped, *numbers, _,
        _) in exporter.kept.values()}
class Piped(io.BytesIO):  # What an update pipes, that of its moves let go as its steps follow, or broken off there
    broken = False
    def writelines(self, parts):
        if self.getvalue()[:4] == struct.pack('<I', flex.UPDATE):
            if self.broken: raise OSError('broken off')
            self.seek(0), self.truncate()
        super().writelines(parts)
def reported(frame=None):  # What Blender reports as changed since, or at a frame, as an update holds it
    found = []
    told = lambda _, graph: found.extend(types.SimpleNamespace(id=update.id, is_updated_geometry=
        update.is_updated_geometry, is_updated_transform=update.is_updated_transform) for update in graph.updates)
    if frame is None: updating(told)
    else:
        bpy.app.handlers.frame_change_post.append(told)
        bpy.context.scene.frame_set(frame)
        bpy.app.handlers.frame_change_post.remove(told)
    return types.SimpleNamespace(**{name: getattr(graph := bpy.context.evaluated_depsgraph_get(), name) for name in (
        'scene_eval', 'object_instances', 'objects', 'scene', 'mode', 'view_layer')}, updates=found)
def follow(exporter, held, *change, graph=None):  # An update by what Blender reports as changed: its steps and bakes a
    # whole export's, its tables read from the nodes as evaluated now; the bakes run again those whose steps or tables
    # changed alone, the rows kept those a whole export keeps
    exporter.requests, before, graph = Piped(), dict(held), graph or reported()
    exporter.start(graph, True)
    if exporter.requests.getvalue()[:4] in (b'', struct.pack('<I', flex.UPDATE)): return  # Moves alone
    for key in exporter.shape[2]:
        assert not isinstance(key, bpy.types.Node) or flex.SOURCES[key].as_pointer() == key.id_data.evaluated_get(
            bpy.context.evaluated_depsgraph_get()).nodes[key.name].as_pointer(), (
            'table read from a node of an export before', *change, key.name)
    baked(exporter, held)
    piped, whole = stepped(exporter.requests.getvalue()), stepped((fresh := exported()).requests.getvalue())
    assert numpy.array_equal(piped, whole), ('units after a change', *change, len(piped), len(whole))
    assert held == baked(fresh, {}), ('units baked by another state after a change', *change)
    if exporter.requests.getvalue()[:4] != struct.pack('<I', flex.STEPS): return
    ran, other = [int(piped[k - 1, 1]) for k in rerun(exporter.requests.getvalue())[1]], {tile for tile in held if held[
        tile] != before[tile]}
    assert sorted(ran) == sorted(other), ('bakes run again after a change', *change, ran, other)
    fresh.start = lambda *given: Viewport.engine.start(fresh, *given)
    fresh.visible, fresh.requests = (), io.BytesIO()
    fresh.start(bpy.context.evaluated_depsgraph_get(), True)
    assert numbered(exporter) == numbered(fresh), ('rows kept after a change', *change)
def kept():  # A viewport's exporter, the scene piped, and what its bakes hold
    exporter = exported()
    exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
    return exporter, baked(exporter, {})
viewed = kept()
for changed, value in (('the group', 1.3), (('first', 'Metallic'), 3.5), (('first', 'Metallic'), 4.5),
        ('the group', 1.2), (('second', 'Metallic'), 3.5), (('third', 'Metallic'), 4.5), (('first', 'Metallic'), 3.5)):
    owned[changed].default_value = value
    follow(*viewed, changed, value)
# A color ramp, curves and a group within the group's, of a ramp too, and in both groups a node no result needs, of
# whose change Blender tells by the group alone: each value changed, set back as an undo does, changed, changed
# once more and set back, another scene exported in between
chain.links.new(step.inputs[0].links[0].from_socket, (ramp := chain.nodes.new('ShaderNodeValToRGB')).inputs[0])
chain.links.new(ramp.outputs[0], step.inputs[0])
inner = noise.outputs['Fac'].links[0].to_socket
nested, within = bpy.data.node_groups.new('nested', 'ShaderNodeTree'), chain.nodes.new('ShaderNodeGroup')
within.node_tree = nested
nested.interface.new_socket('In', in_out='INPUT', socket_type='NodeSocketFloat')
nested.interface.new_socket('Out', in_out='OUTPUT', socket_type='NodeSocketFloat')
(twist := nested.nodes.new('ShaderNodeMath')).operation = 'POWER'
nested.links.new(nested.nodes.new('NodeGroupInput').outputs[0], twist.inputs[0])
nested.links.new(twist.outputs[0], (inner_ramp := nested.nodes.new('ShaderNodeValToRGB')).inputs[0])
nested.links.new(inner_ramp.outputs[0], nested.nodes.new('NodeGroupOutput').inputs[0])
idle, idler = chain.nodes.new('ShaderNodeMath'), nested.nodes.new('ShaderNodeMath')  # Which no result needs
chain.links.new(noise.outputs['Fac'], within.inputs[0]), chain.links.new(within.outputs[0], inner)
links = (tree := bpy.data.materials['second share'].node_tree).links
curves, metal = tree.nodes.new('ShaderNodeRGBCurve'), tree.nodes['Principled BSDF'].inputs['Metallic']
links.new(metal.links[0].from_socket, curves.inputs['Color']), links.new(curves.outputs[0], metal)
def bend(y):
    curves.mapping.curves[3].points[1].location.y = y
    curves.mapping.update(), tree.update_tag()
def put(socket): return lambda value: setattr(socket, 'default_value', value)
for name, change in (('IOR beside a ramp', put(bpy.data.materials['first share'].node_tree.nodes['Principled BSDF']
        .inputs['IOR'])), ('IOR beside curves', put(tree.nodes['Principled BSDF'].inputs['IOR'])), ('own value', put(
        owned['first', 'Metallic'])), ("group's value", put(owned['the group'])), ("nested group's value", put(
        twist.inputs[1])), ('ramp', lambda red: setattr(ramp.color_ramp.elements[1], 'color', (red, 0.4, 0.6, 1))),
        ('curves', bend), ("group's idle value", put(idle.inputs[0])), ("nested group's idle value", put(
        idler.inputs[0])), ("group's node muted", lambda value: setattr(idle, 'mute', value > 0.5)), (
        "nested group's node muted", lambda value: setattr(idler, 'mute', value > 0.5))):
    change(0.5)
    viewed = kept()
    for value in (0.7, 0.5, 0.7, 0.9, 0.5):
        if value == 0.9: bpy.context.window.scene = scene
        if value == 0.9: exported()
        bpy.context.window.scene = sharing
        change(value)
        follow(*viewed, name, value)
# Three materials, each of a unit of its own: a value baked in one changes, then others of the others, in a viewport and
# from frame to frame, as a script sets them at each
apart = opened('units apart')
owned = {}
for name, own in (('one', 2.1), ('two', 2.2), ('three', 2.3)):
    data, bm = bpy.data.meshes.new(name + ' apart'), bmesh.new()
    bm.loops.layers.uv.new(), bmesh.ops.create_grid(bm, size=1, calc_uvs=True), bm.to_mesh(data)
    apart.collection.objects.link(bpy.data.objects.new(name + ' apart', data))
    data.materials.append(bpy.data.materials.new(name + ' apart'))
    nodes, links = data.materials[0].node_tree.nodes, data.materials[0].node_tree.links
    (use := nodes.new('ShaderNodeGroup')).node_tree, use.inputs[0].default_value = chain, own
    links.new(use.outputs[0], nodes['Principled BSDF'].inputs['Metallic'])
    owned[name, 'Own'], owned[name, 'Roughness'] = use.inputs[0], nodes['Principled BSDF'].inputs['Roughness']
turns = (('one', 'Own', 2.7), ('two', 'Roughness', 0.31), ('three', 'Roughness', 0.32), ('two', 'Own', 2.9), ('three',
    'Roughness', 0.33), ('one', 'Roughness', 0.34), ('three', 'Own', 2.8))
viewed = kept()
for *turn, value in turns:
    owned[*turn].default_value = value
    follow(*viewed, *turn, value)
def at_frame(scene, *_):
    if scene.name == apart.name and scene.frame_current > 1:
        name, input, value = turns[scene.frame_current - 2]
        owned[name, input].default_value = value + 0.05
bpy.app.handlers.frame_change_pre.append(at_frame)
for frame in range(2, 2 + len(turns)): follow(*viewed, 'frame', frame, graph=reported(frame))
bpy.app.handlers.frame_change_pre.remove(at_frame)
# A sky's table beside the ramps, in two viewports: objects moved between changes, and in one update with them, which
# clears what no row reads anew; an update broken off between its moves and its steps, after which all is piped anew
nodes, links = (tree := bpy.data.materials['one apart'].node_tree).nodes, tree.links
links.new(nodes.new('ShaderNodeTexSky').outputs[0], (gamma := nodes.new('ShaderNodeGamma')).inputs[0])
links.new(gamma.outputs[0], nodes['Principled BSDF'].inputs['Base Color'])
gamma.inputs[1].default_value = 1.5
def move(x): bpy.data.objects['three apart'].location.x = x
def turn(name, input): return lambda value: setattr(owned[name, input], 'default_value', value)
def tint(red): ramp.color_ramp.elements[1].color = (red, 0.4, 0.6, 1)
viewed = kept(), kept()
for number, changes in enumerate(((turn('one', 'Roughness'), ), (move, ), (turn('two', 'Roughness'), ), (move, tint), (
        turn('three', 'Own'), ), (move, turn('one', 'Own')), (move, ), (move, put(idle.inputs[0])), (turn('one',
        'Roughness'), ), (move, bend), (turn('two', 'Own'), ), (put(gamma.inputs[1]), ), (turn('three',
        'Roughness'), ))):
    for change in changes: change(0.3 + number / 20)
    graph = reported()
    for viewport in viewed: follow(*viewport, 'moves between', number, graph=graph)
(exporter, held), broken = viewed[0], Piped()
move(0.9), tint(0.9)
exporter.requests, broken.broken = broken, True
with contextlib.suppress(OSError): exporter.start(reported(), True)
assert exporter.visible is None, 'an update broken off'
follow(exporter, held, 'after an update broken off')
# An object of which Blender tells another geometry as a value of its material changes, as it does where its mesh is its
# data itself: steps alone are piped, with a modifier that is off as with none, and the whole scene where in the same
# update a modifier, what it reads or its parent's pose bent the mesh
modified = opened('modified')
data, bm = bpy.data.meshes.new('modified'), bmesh.new()
bm.loops.layers.uv.new(), bmesh.ops.create_grid(bm, size=1, x_segments=2, y_segments=2, calc_uvs=True), bm.to_mesh(data)
modified.collection.objects.link(ob := bpy.data.objects.new('modified', data))
data.materials.append(bpy.data.materials.new('modified'))
rough = data.materials[0].node_tree.nodes['Principled BSDF'].inputs['Roughness']
smooth, wavy = [ob.modifiers.new(kind, kind) for kind in ('SUBSURF', 'DISPLACE')]
smooth.show_viewport = wavy.show_viewport = False
wavy.texture = bpy.data.textures.new('modified', 'CLOUDS')
modified.collection.objects.link(rig := bpy.data.objects.new('modified rig', bpy.data.armatures.new('modified')))
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
rig.data.edit_bones.new('bone').tail = 0, 0, 1
bpy.ops.object.mode_set(mode='OBJECT')
ob.vertex_groups.new(name='bone').add(range(9), 1, 'REPLACE')
def pose(x):
    def posed(): ob.parent, ob.parent_type, rig.pose.bones['bone'].location = rig, 'ARMATURE', (x, 0, 0)
    return posed
viewed = kept()
for number, (title, kind, change) in enumerate((('off', flex.STEPS, None), ('on', flex.SCENE, lambda: setattr(smooth,
        'show_viewport', True)), ('a value', flex.STEPS, None), ('levels', flex.SCENE, lambda: setattr(smooth, 'levels',
        2)), ('off again', flex.SCENE, lambda: setattr(smooth, 'show_viewport', False)), ('another value', flex.STEPS,
        None), ('displaced', flex.SCENE, lambda: setattr(wavy, 'show_viewport', True)), ('texture', flex.SCENE, lambda:
        setattr(wavy.texture, 'noise_scale', 0.7)), ('a value of three', flex.STEPS, None), ('none', flex.SCENE,
        ob.modifiers.clear), ('a value without', flex.STEPS, None), ('posed', flex.SCENE, pose(0.3)), ('a value posed',
        flex.STEPS, None), ('posed again', flex.SCENE, pose(0.6)))):
    rough.default_value = 0.2 + number / 20
    if change: change()
    follow(*viewed, 'modified', title)
    piped = viewed[0].requests.getvalue()[:4]
    assert piped == struct.pack('<I', kind), ('modified', title, piped)
# Beside a volume whose density varies, in an object and in the world, a value of another material pipes steps alone;
# one of the volume's own, or of a group in it, the whole scene, whose bounds it may move
thick = opened('varying')
data, bm = bpy.data.meshes.new('varying'), bmesh.new()
bmesh.ops.create_cube(bm, size=1), bm.to_mesh(data)
data.materials.append(bpy.data.materials.new('varying'))
thick.collection.objects.link(bpy.data.objects.new('varying', data))
thick.collection.objects.link(beside := bpy.data.objects.new('beside', data.copy()))
beside.location.x, beside.data.materials[0] = 3, bpy.data.materials.new('beside')
rough = beside.data.materials[0].node_tree.nodes['Principled BSDF'].inputs['Roughness']
cells = bpy.data.node_groups.new('cells', 'ShaderNodeTree')
cells.interface.new_socket('Value', in_out='OUTPUT', socket_type='NodeSocketFloat')
cells.links.new((spots := cells.nodes.new('ShaderNodeTexNoise')).outputs['Fac'], (denser := cells.nodes.new(
    'ShaderNodeMath')).inputs[0])
denser.operation, denser.inputs[1].default_value = 'MULTIPLY', 2
cells.links.new(denser.outputs[0], cells.nodes.new('NodeGroupOutput').inputs[0])
inside = []
for tree, output in ((data.materials[0].node_tree, 'Material Output'), (thick.world.node_tree, 'World Output')):
    scatter, group = tree.nodes.new('ShaderNodeVolumeScatter'), tree.nodes.new('ShaderNodeGroup')
    group.node_tree = cells
    tree.links.new(group.outputs[0], scatter.inputs['Density'])
    inside.append((tree, scatter, tree.nodes[output].inputs['Volume']))
def fill(k): return lambda _: inside[k][0].links.new(inside[k][1].outputs[0], inside[k][2])
def value(k): return lambda given: put(inside[k][1].inputs['Anisotropy'])(given)
def wear(_): data.materials[0] = data.materials[0].copy()
def other(given): put(data.materials[0].node_tree.nodes['Volume Scatter'].inputs['Anisotropy'])(given)
def turn(_):
    thick.world = thick.world.copy()
    inside.append((None, thick.world.node_tree.nodes['Volume Scatter'], None))
viewed = kept()
for number, (title, kind, change) in enumerate((('object', flex.SCENE, fill(0)), ('beside it', flex.STEPS, put(rough)),
        ('its own', flex.SCENE, value(0)), ('beside it again', flex.STEPS, put(rough)), ('a group in it', flex.SCENE,
        put(denser.inputs[1])), ('world', flex.SCENE, fill(1)), ('beside both', flex.STEPS, put(rough)), (
        "the world's own", flex.SCENE, value(1)), ('beside both again', flex.STEPS, put(rough)), ('the group in both',
        flex.SCENE, put(denser.inputs[1])), ('worn anew', flex.SCENE, wear), ('beside another', flex.STEPS, put(rough)),
        ('its value', flex.SCENE, other), ('another world', flex.SCENE, turn), ('beside that', flex.STEPS, put(rough)),
        ('its own value', flex.SCENE, value(2)), ('beside at last', flex.STEPS, put(rough)))):
    change(0.2 + number / 20)
    follow(*viewed, 'varying', title)
    piped = viewed[0].requests.getvalue()[:4]
    assert piped == struct.pack('<I', kind), ('varying', title, piped)
bpy.context.window.scene = scene
# Mips: a diffuse plane of a checker of single texels, 1024 a side over 100 units, under a sky of one, seen 10 degrees
# below the horizon from a unit above at 4 samples. Its far rows, where a pixel spans tens of texels, read its base
# color at the level the ray's cone covers (emission reads level 0): they spread across pixels as the same plane of the
# checker's mean of 0.5 does, by the sky's sampling, within a variance of 0.01 (0.002 measured), which read at level 0
# they exceed by 0.048
mips = new('mips', sky=(1, 1, 1))
mips.flex_samples = 4
mesh = bpy.data.meshes.new('ground')
bm = bmesh.new()
bm.loops.layers.uv.new()
bmesh.ops.create_grid(bm, size=50, calc_uvs=True)
bm.to_mesh(mesh)
mips.collection.objects.link(bpy.data.objects.new('ground', mesh))
mesh.materials.append(bpy.data.materials.new('checker'))
nodes, links = mesh.materials[0].node_tree.nodes, mesh.materials[0].node_tree.links
diffuse, checker = nodes.new('ShaderNodeBsdfDiffuse'), nodes.new('ShaderNodeTexImage')
checker.image = bpy.data.images.new('checker', 1024, 1024)
checker.image.pixels.foreach_set(numpy.repeat(numpy.indices((1024, 1024)).sum(0) % 2, 4).clip(
    numpy.tile((0, 0, 0, 1), 1024 * 1024)).astype('f'))  # Opaque
links.new(checker.outputs['Color'], diffuse.inputs['Color'])
links.new(diffuse.outputs[0], nodes['Material Output'].inputs['Surface'])
mips.camera = add(bpy.data.cameras.new('mips camera'), (0, 0, 0), into=mips)
mips.camera.location, mips.camera.rotation_euler, mips.camera.data.angle = (0, -50, 1), (math.radians(80), 0, 0), \
    math.pi / 2
def far():  # Its far rows rendered
    return render(mips)[30:36, :, 0]
for preferences.device in ('OPTIX', 'VULKAN'):
    checked = far()
    links.remove(diffuse.inputs['Color'].links[0])
    diffuse.inputs['Color'].default_value = (0.5, 0.5, 0.5, 1)
    flat = far()
    links.new(checker.outputs['Color'], diffuse.inputs['Color'])
    assert abs(checked.mean() - flat.mean()) < 0.05 and checked.var() - flat.var() < 0.01, ('mips', preferences.device,
        checked.mean(), flat.mean(), checked.var() - flat.var())
    # Through node-computed UVs, baked over the UVs: (s, 1 - t) and twice the UV by Separate and Combine XYZ filter as
    # the UV does, by the scale of the math baked (emit()'s Jacobians of the export, none infinite, a level 0 read);
    # the UV offset by another texture's read stays at level 0, and each renders the checker's mean
    coords, other = nodes.new('ShaderNodeTexCoord'), nodes.new('ShaderNodeTexImage')
    other.image = bpy.data.images.new('offset', 64, 64)
    other.image.pixels.foreach_set(numpy.random.default_rng(1).random(64 * 64 * 4).astype('f'))
    def scales():  # Of the export, the Jacobians along the UV at its middle, as emit() takes them
        found, jacobian, shown = [], flex.jacobian, bpy.context.window.scene
        def recorded(expression, by, around=0.5):
            value = jacobian(expression, by, around)
            if by == 'UV' and around == 0.5: found.append(round(float(value), 3))
            return value
        flex.jacobian, flex.JACOBIANS, bpy.context.window.scene = recorded, {}, mips
        exported()
        flex.jacobian, bpy.context.window.scene = jacobian, shown
        return found
    for kind in ('flipped', 'twice', 'offset'):
        split, join, summed = nodes.new('ShaderNodeSeparateXYZ'), nodes.new('ShaderNodeCombineXYZ'), nodes.new(
            'ShaderNodeVectorMath')
        links.new(coords.outputs['UV'], split.inputs[0])
        for axis in 'XY':
            step = nodes.new('ShaderNodeMath')
            step.operation, step.inputs[0].default_value, step.inputs[1].default_value = ('SUBTRACT', 1, 0) \
                if kind == 'flipped' and axis == 'Y' else ('MULTIPLY', 0, 2 if kind == 'twice' else 1)
            links.new(split.outputs[axis], step.inputs[int(step.operation == 'SUBTRACT')])
            links.new(step.outputs[0], join.inputs[axis])
        summed.operation, summed.inputs[1].default_value = 'MULTIPLY_ADD', (0.1, 0.1, 0.1)
        links.new(other.outputs['Color'], summed.inputs[0])
        links.new(join.outputs[0] if kind != 'offset' else coords.outputs['UV'], summed.inputs[2])
        links.new(join.outputs[0] if kind != 'offset' else summed.outputs[0], checker.inputs['Vector'])
        found, computed = scales(), far()
        print('MIPS', kind, preferences.device, found, computed.mean(), flat.mean(), computed.var() - flat.var())
        assert (math.inf in found) == (kind == 'offset') and {'flipped': 1, 'twice': 2}.get(kind, 1) in found and abs(
            computed.mean() - flat.mean()) < 0.05, ('mips', kind, preferences.device, found, computed.mean(),
            flat.mean())
        for node in (split, join, summed, *{link.from_node for link in join.inputs[0].links + join.inputs[1].links}):
            nodes.remove(node)
    nodes.remove(coords), nodes.remove(other)
preferences.device = device

# A volume varying from point to point: a pure absorber of density 2 at the top of its generated points and 0 at their
# bottom, seen straight down through its depth of 2 against a white sky, passes exp(-2) by its density's integral, where
# the density where it is entered held along the ray would pass exp(-4)
fog = new('fog', sky=(1, 1, 1))
mesh = bpy.data.meshes.new('fog')
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=2)
bm.to_mesh(mesh)
fog.collection.objects.link(bpy.data.objects.new('fog', mesh))
mesh.materials.append(bpy.data.materials.new('absorber'))
nodes, links = mesh.materials[0].node_tree.nodes, mesh.materials[0].node_tree.links
nodes.remove(nodes['Principled BSDF'])
absorber, depth, double = (nodes.new(kind) for kind in ('ShaderNodeVolumePrincipled', 'ShaderNodeSeparateXYZ',
    'ShaderNodeMath'))
absorber.inputs['Color'].default_value, double.operation, double.inputs[1].default_value = (0, 0, 0, 1), 'MULTIPLY', 2
links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], depth.inputs[0])
links.new(depth.outputs['Z'], double.inputs[0])
links.new(double.outputs[0], absorber.inputs['Density'])
links.new(absorber.outputs[0], nodes['Material Output'].inputs['Volume'])
fog.camera = add(bpy.data.cameras.new('fog camera'), (0, 0, 0), into=fog)
fog.camera.data.type, fog.camera.data.ortho_scale, fog.camera.location = 'ORTHO', 1, (0, 0, 3)
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(fog).mean()
    assert abs(seen / math.exp(-2) - 1) < 0.01, ('varying absorber', preferences.device, seen)
preferences.device = device
# The absorber at a cost a bake takes, of density 2 z + Fac - Fac of a noise, on the cube unwrapped over [0, 1]: read
# live at its points inside, which have no UV, it passes exp(-2) as before; baked over its UVs, every point inside would
# read the one texel at UV (0, 0), which no face of the cube covers. The Fac - Fac pad is there only to put its cost
# past the bake threshold: a change to the costs must keep this density one a bake would take
unwrapped = new('unwrapped', sky=(1, 1, 1))
unwrapped.camera = fog.camera
unwrapped.collection.objects.link(fog.camera)
cover = bpy.data.meshes.new('unwrapped')
bm = bmesh.new()
bm.loops.layers.uv.new()
bmesh.ops.create_cube(bm, size=2, calc_uvs=True)
bm.to_mesh(cover)
unwrapped.collection.objects.link(bpy.data.objects.new('unwrapped', cover))
cover.materials.append(costly := mesh.materials[0].copy())
nodes, links = costly.node_tree.nodes, costly.node_tree.links
noise, cancel, padded = nodes.new('ShaderNodeTexNoise'), nodes.new('ShaderNodeMath'), nodes.new('ShaderNodeMath')
cancel.operation, padded.operation = 'SUBTRACT', 'ADD'
links.new(noise.outputs['Fac'], cancel.inputs[0]), links.new(noise.outputs['Fac'], cancel.inputs[1])
links.new(nodes['Math'].outputs[0], padded.inputs[0]), links.new(cancel.outputs[0], padded.inputs[1])
links.new(padded.outputs[0], nodes['Principled Volume'].inputs['Density'])
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(unwrapped).mean()
    assert abs(seen / math.exp(-2) - 1) < 0.01, ('varying absorber over UVs', preferences.device, seen)
preferences.device = device
# The absorber under a modifier making vertices of its own, its generated points those of its evaluated mesh, exports:
# its texture space read while that mesh lives, which the export frees before bounding the volume
shown = bpy.context.window.scene
opened('subdivided fog').collection.objects.link(smooth := bpy.data.objects.new('subdivided fog', mesh))
smooth.modifiers.new('subdivision', 'SUBSURF')
assert len(exported().varying) == 1, 'subdivided varying volume'
# A fog of a varying color absorbing nothing, Principled Volume of density 0.5 colored by a noise mixing two colors,
# tracks under its extinction, 0.5 as the color lies in [0, 1], not under the 1 its scattering and absorption bounded
# apart give, and exactly so: constant and gray, its free flights drawn from it, which its sign tells the renderer
opened('colored fog').collection.objects.link(bpy.data.objects.new('colored fog', tinted := mesh.copy()))
tinted.materials[0] = colored_fog = mesh.materials[0].copy()
nodes, links = colored_fog.node_tree.nodes, colored_fog.node_tree.links
links.remove(nodes['Principled Volume'].inputs['Density'].links[0])
nodes['Principled Volume'].inputs['Density'].default_value = 0.5
mix = nodes.new('ShaderNodeMix')
mix.data_type, mix.inputs['A'].default_value, mix.inputs['B'].default_value = 'RGBA', (1, 0.2, 0, 1), (0, 0.6, 1, 1)
links.new(nodes.new('ShaderNodeTexNoise').outputs['Fac'], mix.inputs['Factor'])
links.new(mix.outputs['Result'], nodes['Principled Volume'].inputs['Color'])
assert len(exported().varying) == 1, 'colored fog'
majorant = flex.medium(colored_fog.evaluated_get(bpy.context.evaluated_depsgraph_get()), {'POSITION': (  # As shaded
    numpy.full(3, -1), numpy.ones(3)), 'GENERATED': (numpy.zeros(3), numpy.ones(3))})
assert majorant == -0.5, ('majorant of a colored fog, exact as negative', majorant)
bpy.context.window.scene = shown
# Light reaching a varying volume through it: the cube scattering all it meets, white, of density 1 + x along x, lit
# by a sun along -x and seen straight down, once. A column at x scatters (1 - exp(-2 (1 + x))) of what reaches it
# through 2 - (1 + x)^2 / 2 of optical depth on its way in from x = 1: the columns over [0.25, 0.75] and [-0.75, -0.25]
# average to 4.2 to one, where light taken through the density at the point it scatters at, as the medium entered has
# it, would give 1.5
haze = new('haze', sky=(0, 0, 0))
haze.flex_samples = 1024  # The bands within 2% at over 8 times their spread across rows
haze.cycles.max_bounces, haze.camera = 0, bpy.data.objects.new('haze camera', bpy.data.cameras.new('haze camera'))
haze.collection.objects.link(haze.camera)
haze.camera.data.type, haze.camera.data.ortho_scale, haze.camera.location = 'ORTHO', 2, (0, 0, 3)
haze.collection.objects.link(cube := bpy.data.objects.new('haze', mesh.copy()))
cube.data.materials[0] = scatterer = mesh.materials[0].copy()
scatterer.node_tree.nodes['Principled Volume'].inputs['Color'].default_value = (1, 1, 1, 1)
scatterer.node_tree.links.new(scatterer.node_tree.nodes['Separate XYZ'].outputs['X'],
    scatterer.node_tree.nodes['Math'].inputs[0])
haze.collection.objects.link(sun := bpy.data.objects.new('haze sun', bpy.data.lights.new('haze sun', 'SUN')))
sun.data.angle, sun.rotation_euler = 0, (0, math.pi / 2, 0)
band = lambda low: numpy.mean([(1 - math.exp(-2 * (1 + v))) * math.exp((1 + v) ** 2 / 2 - 2)
    for v in numpy.linspace(low, low + 0.5, 2000)])  # Of the columns over [low, low + 0.5]
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(haze)[8:-8]
    seen = seen.mean((0, 2))
    ratio = seen[5 * SIZE // 8:7 * SIZE // 8].mean() / seen[SIZE // 8:3 * SIZE // 8].mean()
    expected = band(0.25) / band(-0.75)
    assert abs(ratio / expected - 1) < 0.02, ('light through a varying volume', preferences.device, ratio, expected)
preferences.device = device
# A volume of noise bounded by its noise's range: the scatterer of density 2 Fac of a noise over its generated points,
# lit and seen as before, matches itself under a majorant 4 above, of density 2 (Fac + 2 x - 2 x), within 2% at 64
# samples, where 0.3 of its majorant leaves it 6% bright
noisy = new('noisy', sky=(0, 0, 0))
noisy.flex_samples, noisy.cycles.max_bounces, noisy.camera = 64, 0, haze.camera
noisy.collection.objects.link(haze.camera)
noisy.collection.objects.link(sun)
noisy.collection.objects.link(cube := bpy.data.objects.new('noisy', mesh.copy()))
cube.data.materials[0] = noise_fog = scatterer.copy()
nodes, links = noise_fog.node_tree.nodes, noise_fog.node_tree.links
noise, double, zero, padded = (nodes.new(kind) for kind in ('ShaderNodeTexNoise', *('ShaderNodeMath',) * 3))
links.new(nodes['Texture Coordinate'].outputs['Generated'], noise.inputs['Vector'])
links.new(noise.outputs['Fac'], nodes['Math'].inputs[0])
double.operation, double.inputs[1].default_value, zero.operation, padded.operation = 'MULTIPLY', 2, 'SUBTRACT', 'ADD'
links.new(nodes['Separate XYZ'].outputs['X'], double.inputs[0])
links.new(double.outputs[0], zero.inputs[0]), links.new(double.outputs[0], zero.inputs[1])
links.new(noise.outputs['Fac'], padded.inputs[0]), links.new(zero.outputs[0], padded.inputs[1])
seen = {}
for pad in (False, True):
    if pad: links.new(padded.outputs[0], nodes['Math'].inputs[0])
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen[pad, preferences.device] = render(noisy).mean()
for preferences.device in ('OPTIX', 'VULKAN'):
    ratio = seen[False, preferences.device] / seen[True, preferences.device]
    assert abs(ratio - 1) < 0.02, ('volume of noise', preferences.device, ratio)
preferences.device = device
# An area light emits nothing behind it, however far: a disk area light 1 across, of radiance 1 on its front, facing up
# 20 and 50 above a white diffuse floor, which only light sampling reaching past its black back lit, reads 0 there by
# light sampling alone and with a bounce; facing down from 2 above it, the floor beneath its axis reads its irradiance
# over pi, of a power of pi pi (h h + r r) 1
behind = new('behind', sky=(0, 0, 0))
behind.flex_samples, behind.flex_restir, behind.flex_denoise = 64, False, False
data = bpy.data.meshes.new('behind floor')
bm = bmesh.new()
bmesh.ops.create_grid(bm, size=500)
bm.to_mesh(data)
data.materials.append(white := bpy.data.materials.new('behind floor'))
white.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (1, 1, 1, 1)
white.node_tree.nodes['Principled BSDF'].inputs['IOR'].default_value = 1
behind.collection.objects.link(bpy.data.objects.new('behind floor', data))
disk_light = bpy.data.lights.new('behind disk', 'AREA')
disk_light.shape, disk_light.size = 'DISK', 1
behind.collection.objects.link(disk_object := bpy.data.objects.new('behind disk', disk_light))
behind.camera = add(bpy.data.cameras.new('behind camera'), (0, 0, 0), into=behind)
behind.camera.data.type = 'ORTHO'
for preferences.device in ('OPTIX', 'VULKAN'):
    disk_object.rotation_euler, disk_light.energy = (math.pi, 0, 0), math.pi * math.pi / 4  # Facing up, radiance 1
    for height in (20, 50):
        disk_object.location.z, behind.camera.location.z = height, height / 2
        behind.camera.data.ortho_scale, behind.camera.data.clip_end = height, height
        for behind.cycles.max_bounces in (0, 1):
            bpy.ops.render.render(scene=behind.name, write_still=True)
            seen = numpy.array(bpy.data.images.load(behind.render.filepath).pixels)
            assert seen.reshape(-1, 4)[:, :3].max() == 0, ('behind an area light', preferences.device, height,
                behind.cycles.max_bounces, seen.reshape(-1, 4)[:, :3].mean())
    disk_object.rotation_euler, disk_object.location.z = (0, 0, 0), 2  # Facing down
    disk_light.energy = math.pi * math.pi * (4 + 0.25)
    behind.camera.location.z, behind.camera.data.ortho_scale, behind.camera.data.clip_end = 1, 0.05, 2
    behind.cycles.max_bounces = 0
    seen = render(behind).mean()
    assert abs(seen - 1) < 0.01, ('in front of an area light', preferences.device, seen)
    # Through a dim area light between them, facing up, the same, lights occluding none
    dim = bpy.data.objects.new('behind dim', bpy.data.lights.new('behind dim', 'AREA'))
    dim.data.energy, dim.location.z, dim.rotation_euler = 1e-6, 1.5, (math.pi, 0, 0)
    behind.collection.objects.link(dim)
    seen = render(behind).mean()
    assert abs(seen - 1) < 0.01, ('through an area light', preferences.device, seen)
    behind.collection.objects.unlink(dim)
preferences.device = device
# A soft lamp behind a clear face is seen as without it, its disk facing where the ray left the last surface, not the face:
# 2 above a mirror, whose rays alone meet it, and a matte floor, whose light samples do too, a pane 0.6 before it, clear by
# a Transparent BSDF or by glass of IOR 1; of radius 0.5, whose disk would else turn away by up to 40 degrees; so also
# with a lamp or a sheet hidden from every ray between pane and lamp, which rays pass
def soft_behind_clear():
    global scene
    shown, kept, missed = scene, bpy.context.window.scene, []
    scene = opened('soft behind clear', (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 1024, False, False
    scene.camera = add(bpy.data.cameras.new('soft behind clear'), (0, 0, 1))
    scene.camera.data.angle = 0.6
    lamp = add(bpy.data.lights.new('soft behind clear', 'POINT'), (0, 0, 2)).data
    lamp.energy, lamp.shadow_soft_size, lamp.use_soft_falloff = 100, 0.5, True
    below = shape('soft behind clear', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0)).inputs
    below['Base Color'].default_value, below['IOR'].default_value = (0.8, 0.8, 0.8, 1), 1
    tree = shape('soft behind pane', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 1.4)).id_data
    pane = bpy.data.objects['soft behind pane']
    light = add(bpy.data.lights.new('hidden lamp', 'AREA'), (0, 0, 1.6))  # From every ray, facing the floor
    light.data.size, light.data.energy = 4, 100
    shape('hidden sheet', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 1.6))
    sheet = bpy.data.objects['hidden sheet']
    sheet.visible_shadow = False  # By which alone it would keep the lamp's light away
    for kind in ('camera', 'diffuse', 'glossy', 'transmission'):
        for ob in (light, sheet): setattr(ob, 'visible_' + kind, False)
    clear, glass = (tree.nodes.new(f'ShaderNodeBsdf{kind}') for kind in ('Transparent', 'Glass'))
    glass.inputs['IOR'].default_value, glass.inputs['Roughness'].default_value = 1, 0
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name, below['Metallic'].default_value, below['Roughness'].default_value in (('mirror', 1, 0), ('matte', 0, 1)):
            pane.hide_render = light.hide_render = sheet.hide_render = True
            due, pane.hide_render = render().mean(), False
            for node, between in [(node, ob) for node in (clear, glass) for ob in (None, light, sheet)]:
                tree.links.new(node.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
                light.hide_render, sheet.hide_render = between != light, between != sheet
                look = module['device'](), name, node.name, between and between.name
                seen = render().mean()
                print('SOFT BEHIND CLEAR', *look, seen, 'due', due, flush=True)
                if not (due > 0.01 and abs(seen / due - 1) < 0.01): missed.append((*look, seen, due))
    preferences.device, scene, bpy.context.window.scene = device, shown, kept
    assert not missed, ('soft lamp behind a clear face', missed)
soft_behind_clear()

# A lamp that touches a wall lights its own room alone, path traced and bidirectionally: a sphere of radius 0.5 and
# 4 pi^2 W, 1 above a white floor, gives the floor below it 1, and 0 behind the black wall it touches
def touching():
    global scene
    shown, kept, was, drew = scene, bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew, and why
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]  # path traced
    scene = opened('touching', (0, 0, 0))
    scene.flex_restir, scene.flex_denoise = False, False
    scene.camera = add(bpy.data.cameras.new('touching'), (0, 0, 0))
    scene.camera.data.angle, scene.camera.data.clip_start = 0.1, 0.01  # In perspective, or light paths fall back
    lamp = add(bpy.data.lights.new('touching lamp', 'POINT'), (-0.5, 0, 1)).data
    lamp.energy, lamp.shadow_soft_size, lamp.use_soft_falloff = 4 * math.pi ** 2, 0.5, False  # A ball, not a disk
    for name, create, at, color in (('floor', lambda bm: bmesh.ops.create_grid(bm, size=5), (0, 0, 0), 1), ('wall',
            lambda bm: bmesh.ops.scale(bm, vec=(0.125, 10, 10), verts=bmesh.ops.create_cube(bm, size=1)['verts']),
            (0.0625, 0, 0), 0)):
        bsdf = shape('touching ' + name, create, at)
        bsdf.inputs['Base Color'].default_value, bsdf.inputs['IOR'].default_value = (color, color, color, 1), 1
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.flex_light_paths in (False, True):
            for x, due in ((-0.5, 1), (0.6, 0)):
                scene.camera.location = x, 0, 0.3
                drew.clear()
                seen = render().mean()
                print('TOUCHING', *drew, 'light paths', scene.flex_light_paths, 'at', x, seen, 'due', due, flush=True)
                assert drew == {(preferences.device,)} and abs(seen - due) < 0.01 * due + 1e-6, ('touching lamp', *drew,
                    scene.flex_light_paths, x, seen, due)
    flex.Flex.answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
touching()

# A matte plate right before a large glowing face, which the end of its light sample must not meet for the rounding of
# the face's far corners: 0.1 before the middle of a tilted square of edge 40 and radiance 1, which fills all but 2e-5
# of what it sees, it reads 1; nor the end of a lamp's a large face it is flush with: a disk of radiance 1 and radius 0.5
# in the plane of a black ceiling of edge 100 gives the floor 1 below it 0.2, as without; path traced and
# bidirectionally; also turned and some 100 off the origin, and nothing from 1 mm above the ceiling
def before_a_face():
    global scene
    shown, kept, was, drew = scene, bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew, and why
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]  # path traced
    scene = opened('before a face', (0, 0, 0))
    scene.flex_restir, scene.flex_denoise = False, False
    tilted = Matrix.Rotation(0.5, 4, 'X') @ Matrix.Rotation(0.3, 4, 'Y')
    for name, half, away, color in ('face', 20, 0, 0), ('plate', 0.05, 0.1, 1):
        bsdf = shape('before a face ' + name, lambda bm: bmesh.ops.create_grid(bm, size=half), (0, 0, 0))
        bpy.data.objects['before a face ' + name].matrix_world = tilted @ Matrix.Translation((0, 0, away))
        bsdf.inputs['Base Color'].default_value, bsdf.inputs['IOR'].default_value = (color, color, color, 1), 1
        bsdf.inputs['Emission Color'].default_value = 1, 1, 1, 1
        bsdf.inputs['Emission Strength'].default_value = 1 - color
    scene.camera = add(bpy.data.cameras.new('before a face'), (0, 0, 0))  # Between them, looking at the plate
    scene.camera.matrix_world = tilted @ Matrix.Translation((0, 0, 0.05)) @ Matrix.Rotation(math.pi, 4, 'X')
    scene.camera.data.angle, scene.camera.data.clip_start = 0.3, 0.001
    flush = opened('flush lamp', (0, 0, 0))
    flush.flex_restir, flush.flex_denoise, plate, scene = False, False, scene, flush
    lamp = add(bpy.data.lights.new('flush lamp', 'AREA'), (0, 0, 0)).data
    lamp.shape, lamp.size, lamp.energy = 'DISK', 1, math.pi ** 2 / 4
    for name, half, z, color in ('ceiling', 50, 0, 0), ('floor', 5, -1, 1):
        bsdf = shape('flush lamp ' + name, lambda bm: bmesh.ops.create_grid(bm, size=half), (0, 0, z))
        bsdf.inputs['Base Color'].default_value, bsdf.inputs['IOR'].default_value = (color, color, color, 1), 1
    flush.camera = add(bpy.data.cameras.new('flush lamp'), (0, 0, -0.5))
    flush.camera.data.angle = 0.1
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene, due in (plate, 1), (flush, 0.2):
            for scene.flex_light_paths in (False, True):
                drew.clear()
                seen = render().mean()
                print('BEFORE A FACE', *drew, scene.name, 'light paths', scene.flex_light_paths, seen, 'due', due,
                    flush=True)
                assert drew == {(preferences.device,)} and abs(seen / due - 1) < 0.005, (scene.name, *drew,
                    scene.flex_light_paths, seen, due)
        rest, off = {ob: ob.matrix_basis.copy() for ob in flush.objects}, Matrix.Translation((80, 50, -30))
        for what, place, above, due in ('far off', off @ Matrix.Rotation(0.7, 4, (1, 2, 3)), 0, 0.2), ('behind',
                Matrix(), 0.001, 0):
            for ob, own in rest.items():
                ob.matrix_basis = place @ Matrix.Translation((0, 0, above * (ob.type == 'LIGHT'))) @ own
            seen = render().mean()
            print('BEFORE A FACE', preferences.device, what, seen, 'due', due, flush=True)
            assert abs(seen - due) < 0.001, ('flush lamp', preferences.device, what, seen, due)
        for ob, own in rest.items(): ob.matrix_basis = own
    flex.Flex.answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
before_a_face()

# A ball lamp shows its radiance W / (4 PI^2 r^2) once, though a ray goes on past it from where it met it: 1 of a lamp of
# radius 0.5 that fills the view, and half of it in a mirror that takes half; path traced and bidirectionally
def ball_lamp():
    global scene
    shown, kept, was, drew = scene, bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew, and why
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]  # path traced
    scene = opened('ball lamp', (0, 0, 0))
    scene.flex_restir, scene.flex_denoise = False, False
    ball = add(bpy.data.lights.new('ball lamp', 'POINT'), (0, 0, 2))
    lamp, ball.visible_camera = ball.data, True  # Which Blender hides new lamps from
    lamp.energy, lamp.shadow_soft_size, lamp.use_soft_falloff = math.pi ** 2, 0.5, False  # A ball, not a disk
    tree = shape('ball lamp mirror', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0)).id_data
    mirror = tree.nodes.new('ShaderNodeBsdfAnisotropic')
    mirror.inputs['Color'].default_value, mirror.inputs['Roughness'].default_value = (0.5, 0.5, 0.5, 1), 0
    tree.links.new(mirror.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    scene.camera = add(bpy.data.cameras.new('ball lamp'), (0, 0, 1))
    scene.camera.data.angle = 0.1  # In perspective, or light paths fall back
    for preferences.device in ('OPTIX', 'VULKAN'):
        for turned, due in (math.pi, 1), (0, 0.5):  # Up at the lamp, down at the mirror
            scene.camera.rotation_euler = turned, 0, 0
            for scene.flex_light_paths in (False, True):
                drew.clear()
                seen = render()
                print('BALL LAMP', *drew, 'light paths', scene.flex_light_paths, 'due', due, seen.min(), seen.max(),
                    flush=True)
                # In the mirror its mean, as roulette ends half the paths there
                assert drew == {(preferences.device,)} and abs((seen if due == 1 else seen.mean()) / due - 1).max(
                    ) < 0.005, ('ball lamp', *drew, scene.flex_light_paths, due, seen.min(), seen.max())
    flex.Flex.answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
ball_lamp()
# A lamp whose object is hidden from a kind of rays lights nothing by it, and all it does by its known light where it
# isn't, ReSTIR off and on: a disk of radiance 1 and radius 2, 2 above a white floor, gives its center half its light; a
# metal of roughness 0.1 there mirrors it, all but 1e-4 of the lobe inside the disk; 2 below a slab of glass of
# roughness 0.1 and IOR 1.1 it comes through but for what both faces reflect, (1 - R) / (1 + R); and a parallel sun of
# 4 pi straight down fog of extinction 1 and depth 1, scattering all, is seen from above scattered once: (1 - e^-2) / 2
def lamp_rays():
    global scene
    shown, kept, was, drew = scene, bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew
    flex.Flex.answer = lambda self, *args: (drew.add(self.device), was(self, *args))[1]
    reflected = (0.1 / 2.1) ** 2
    for kind, due in (('diffuse', 0.5), ('glossy', 1), ('transmission', (1 - reflected) / (1 + reflected)), (
            'volume_scatter', (1 - math.exp(-2)) / 2)):
        scene = opened(f'lamp rays {kind}', (0, 0, 0))
        scene.camera = add(bpy.data.cameras.new(scene.name), (0, 0, 1))
        scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 0.05
        fog, below = kind == 'volume_scatter', kind == 'transmission'
        data = bpy.data.lights.new(scene.name + ' lamp', 'SUN' if fog else 'AREA')
        if fog: data.energy, data.angle = 4 * math.pi, 0
        else: data.shape, data.size, data.energy = 'DISK', 4, 4 * math.pi ** 2
        lamp = add(data, (0, 0, -2 if below else 2), (math.pi if below else 0, 0, 0))
        solid = fog or below
        bsdf = shape(scene.name + ' body', lambda bm: bmesh.ops.create_cube(bm, size=1) if solid else bmesh.ops.create_grid(bm,
            size=5), (0, 0, 0))
        for name, value in (('Base Color', (1, 1, 1, 1)), ('Roughness', 0.1), ('IOR', 1.1 if below else 1), ('Metallic',
                kind == 'glossy'), ('Transmission Weight', below)): bsdf.inputs[name].default_value = value
        if below: bpy.data.objects[scene.name + ' body'].scale = 10, 10, 0.1
        if fog:
            tree = bsdf.id_data
            tree.nodes.remove(bsdf)
            tree.links.new((scatter := tree.nodes.new('ShaderNodeVolumeScatter')).outputs[0],
                tree.nodes['Material Output'].inputs['Volume'])
            scatter.inputs['Color'].default_value, scatter.inputs['Density'].default_value = (1, 1, 1, 1), 1
        scene.cycles.max_bounces = 16 if below else 0  # Else by light straight from the lamp alone
        for preferences.device in ('OPTIX', 'VULKAN'):
            for scene.flex_restir in (False, True):
                for visible in (True, False):
                    setattr(lamp, 'visible_' + kind, visible)
                    drew.clear()
                    seen = render(size=SIZE).mean()
                    light = due * visible
                    print('LAMP RAYS', kind, *drew, 'ReSTIR', scene.flex_restir, 'visible', visible, seen, 'due', light,
                        flush=True)
                    assert drew == {preferences.device} and abs(seen - light) < 0.02 * light + 1e-4, ('lamp rays', kind,
                        *drew, scene.flex_restir, visible, seen, light)
    flex.Flex.answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
lamp_rays()


# Shadow rays past a layer passing light meet what blocks them whole first: a white floor under the absorber, a pane
# passing half and an opaque plate over the half x < 0, lit by a sun of pi straight down and seen from between floor and
# absorber, reads 0 under the plate and exp(-2) / 2 beside it; and, bit for bit, the same with the plate's mesh holding
# a clear triangle too, far aside, whose instance no longer blocks whole, so that its rays pass layer by layer
blocked = new('blocked', sky=(0, 0, 0))
blocked.cycles.max_bounces = 0
def sheet(name, size, location, kind, color):  # A grid of a BSDF alone
    data = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=size / 2)
    bm.to_mesh(data)
    data.materials.append(bpy.data.materials.new(name))
    tree = data.materials[0].node_tree
    tree.nodes.remove(tree.nodes['Principled BSDF'])
    (bsdf := tree.nodes.new(kind)).inputs['Color'].default_value = (*3 * (color,), 1)
    tree.links.new(bsdf.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    return add(data, location, into=blocked)
sheet('blocked floor', 8, (0, 0, -1.5), 'ShaderNodeBsdfDiffuse', 1)
blocked.collection.objects.link(bpy.data.objects.new('blocked fog', mesh))
pane = sheet('blocked pane', 8, (0, 0, 1.2), 'ShaderNodeBsdfTransparent', 0.5)
plate = sheet('blocked plate', 8, (-4, 0, 1.5), 'ShaderNodeBsdfDiffuse', 1)
add(bpy.data.lights.new('blocked sun', 'SUN'), (0, 0, 0), into=blocked).data.energy = math.pi
bpy.data.lights['blocked sun'].angle = 0
blocked.camera = add(bpy.data.cameras.new('blocked camera'), (0, 0, -1.1), into=blocked)
blocked.camera.data.type, blocked.camera.data.ortho_scale = 'ORTHO', 1.5
blocked.camera.data.clip_start = 0.01
shut = {}
for clear in (False, True):
    if clear:
        plate.data.materials.append(pane.data.materials[0])
        bm = bmesh.new()
        bm.from_mesh(plate.data)
        bm.faces.new([bm.verts.new(corner) for corner in ((50, 0, 0), (51, 0, 0), (50, 1, 0))]).material_index = 1
        bm.to_mesh(plate.data)
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(blocked)
        under, beside = seen[:, :SIZE // 2 - 2], seen[:, SIZE // 2 + 2:]
        assert under.max() == 0 and abs(beside.mean() / (math.exp(-2) / 2) - 1) < 0.03, ('blocked past layers',
            preferences.device, clear, under.max(), beside.mean())
        assert numpy.array_equal(shut.setdefault(preferences.device, seen), seen), ('blocked alike layer by layer',
            preferences.device)
preferences.device = device

# Light leaving a medium within a surface's margin of its face: the cube scattering all it meets, white, of density
# 1e4, under an angle-0 sun of pi straight down and seen straight down, once, reads (1 - exp(-4e4)) / 8 = 1 / 8 by its
# single scattering, the most from vertices within 1e-4 of the top face, whose shadow rays must leave it there
dense = new('dense', sky=(0, 0, 0))
dense.cycles.max_bounces, dense.camera = 0, haze.camera
dense.collection.objects.link(haze.camera)
dense.collection.objects.link(cube := bpy.data.objects.new('dense', mesh.copy()))
cube.data.materials[0] = thick = scatterer.copy()
for link in thick.node_tree.nodes['Principled Volume'].inputs['Density'].links: thick.node_tree.links.remove(link)
thick.node_tree.nodes['Principled Volume'].inputs['Density'].default_value = 1e4
dense.collection.objects.link(overhead := bpy.data.objects.new('dense sun', bpy.data.lights.new('dense sun', 'SUN')))
overhead.data.angle, overhead.data.energy = 0, math.pi
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(dense).mean()
    assert abs(seen * 8 - 1) < 0.02, ('light leaving a dense medium', preferences.device, seen * 8)
preferences.device = device
# A fog of constant gray extinction, its free flights drawn exactly, renders as tracked: Principled Volume of density 1,
# its color and its emission (0.5) of a noise mixing two colors, lit and seen as before over 1 bounce, matches its
# twin of density 1 + Fac - Fac, whose bound spreads so that it tracks under a majorant 2, within 2% on both backends
exact = new('exact fog', sky=(0, 0, 0))
exact.flex_samples, exact.cycles.max_bounces, exact.camera = 256, 1, haze.camera
exact.collection.objects.link(haze.camera)
exact.collection.objects.link(sun)
exact.collection.objects.link(cube := bpy.data.objects.new('exact fog', mesh.copy()))
cube.data.materials[0] = bright_fog = colored_fog.copy()
nodes, links = bright_fog.node_tree.nodes, bright_fog.node_tree.links
principled = nodes['Principled Volume']
principled.inputs['Density'].default_value, principled.inputs['Emission Strength'].default_value = 1, 0.5
links.new(nodes['Mix'].outputs['Result'], principled.inputs['Emission Color'])
cancel, padded = nodes.new('ShaderNodeMath'), nodes.new('ShaderNodeMath')
cancel.operation, padded.operation, padded.inputs[0].default_value = 'SUBTRACT', 'ADD', 1
links.new(nodes['Noise Texture'].outputs['Fac'], cancel.inputs[0]), links.new(nodes['Noise Texture'].outputs['Fac'],
    cancel.inputs[1]), links.new(cancel.outputs[0], padded.inputs[1])
seen = {}
for pad in (False, True):
    if pad: links.new(padded.outputs[0], principled.inputs['Density'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen[pad, preferences.device] = render(exact).mean(0).mean(0)
for preferences.device in ('OPTIX', 'VULKAN'):
    ratio = seen[False, preferences.device] / seen[True, preferences.device]
    assert numpy.all(abs(ratio - 1) < 0.02), ('exact free flights', preferences.device, ratio)
preferences.device = device
# Shadow rays pass such a fog by its exponential alone: a box of Principled Volume of density 1, colored as the fog,
# 1 deep over a white diffuse floor lit by a sun of pi straight down, seen straight down from under it at 1 sample
# without bounces, reads exp(-1) in every pixel, where tracking reads 0 or 1; the export marks its majorant exact by
# its sign, -1, and a density of the noise tracked, positive
gray = new('gray fog', sky=(0, 0, 0))
gray.flex_samples, gray.cycles.max_bounces, gray.flex_restir, gray.flex_denoise = 1, 0, False, False
for name, size, z in (('gray floor', 8, 0), ('gray fog', 4, 2.5)):
    data = bpy.data.meshes.new(name)
    bm = bmesh.new()
    (bmesh.ops.create_grid(bm, size=size / 2) if z == 0 else bmesh.ops.create_cube(bm, size=1))
    bm.to_mesh(data)
    data.materials.append(bpy.data.materials.new(name))
    gray.collection.objects.link(ob := bpy.data.objects.new(name, data))
    ob.location.z, ob.scale = z, (1, 1, 1) if z == 0 else (size, size, 1)
floor_bsdf = bpy.data.materials['gray floor'].node_tree.nodes['Principled BSDF']
floor_bsdf.inputs['Base Color'].default_value, floor_bsdf.inputs['IOR'].default_value = (1, 1, 1, 1), 1
grayed = bpy.data.materials['gray fog'].node_tree
grayed.nodes.remove(grayed.nodes['Principled BSDF'])
volume, grain = grayed.nodes.new('ShaderNodeVolumePrincipled'), grayed.nodes.new('ShaderNodeTexNoise')
volume.inputs['Density'].default_value = 1
shades = grayed.nodes.new('ShaderNodeMix')  # Two colors by the noise, as the colored fog's
shades.data_type, shades.inputs['A'].default_value, shades.inputs['B'].default_value = 'RGBA', (1, 0.2, 0, 1), \
    (0, 0.6, 1, 1)
grayed.links.new(grain.outputs['Fac'], shades.inputs['Factor'])
grayed.links.new(shades.outputs['Result'], volume.inputs['Color'])
grayed.links.new(volume.outputs[0], grayed.nodes['Material Output'].inputs['Volume'])
gray.collection.objects.link(beam := bpy.data.objects.new('gray sun', bpy.data.lights.new('gray sun', 'SUN')))
beam.data.angle, beam.data.energy = 0, math.pi
gray.camera = add(bpy.data.cameras.new('gray camera'), (0, 0, 0), into=gray)
gray.camera.location, gray.camera.data.angle = (0, 0, 1), 0.5
majorants, medium_exported = [], flex.medium
flex.medium = lambda material, boxes: (value := medium_exported(material, boxes), majorants.append(value))[0]
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(gray)
    assert abs(seen.mean() - math.exp(-1)) < 1e-3 and seen.std() / seen.mean() < 1e-3, \
        ('fog passed by its exponential', preferences.device, seen.mean(), seen.std() / seen.mean())
preferences.device = device
grayed.links.new(grain.outputs['Fac'], volume.inputs['Density'])
bpy.ops.render.render(scene=gray.name, write_still=True)
flex.medium = medium_exported
assert majorants[0] == -1 and majorants[-1] > 0, ('exact majorant by its sign', majorants)
# A volume clear at a face bounds it all the same: the absorber of density 2 z over its generated points, clear at its
# bottom face, over a white diffuse floor lit by a sun straight down and seen through it, passes exp(-2) each way, the
# floor reading exp(-4) / pi; a ray taking the absorber past its clear face would gain by its density's negative there
fog.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
floor = bpy.data.meshes.new('fog floor')
bm = bmesh.new()
bmesh.ops.create_grid(bm, size=3)
bm.to_mesh(floor)
fog.collection.objects.link(ob := bpy.data.objects.new('fog floor', floor))
ob.location.z = -1.5
floor.materials.append(white := bpy.data.materials.new('fog floor'))
white.node_tree.nodes.remove(white.node_tree.nodes['Principled BSDF'])
diffuse = white.node_tree.nodes.new('ShaderNodeBsdfDiffuse')
diffuse.inputs['Color'].default_value = (1, 1, 1, 1)
white.node_tree.links.new(diffuse.outputs[0], white.node_tree.nodes['Material Output'].inputs['Surface'])
fog.collection.objects.link(sun := bpy.data.objects.new('fog sun', bpy.data.lights.new('fog sun', 'SUN')))
sun.data.angle, sun.data.energy = 0, 1
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(fog).mean()
    assert abs(seen * math.pi / math.exp(-4) - 1) < 0.02, ('floor through a varying volume', preferences.device, seen)
preferences.device = device
# A camera inside a varying volume: in the absorber at its center, seeing straight down a white sky from its near
# plane at depth c, passes exp(-(1 - c)^2 / 2) of what its density, 1 - s at depth s, takes on the way out
inside = new('inside', sky=(1, 1, 1))
inside.collection.objects.link(bpy.data.objects.new('inside', mesh))
inside.camera = add(bpy.data.cameras.new('inside camera'), (0, 0, 0), into=inside)
inside.camera.data.type, inside.camera.data.ortho_scale, inside.camera.data.clip_start = 'ORTHO', 1, 0.01
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(inside).mean()
    assert abs(seen / math.exp(-0.99 ** 2 / 2) - 1) < 0.01, ('camera inside a varying volume', preferences.device, seen)
preferences.device = device
def fogged(name, scale, size=16):  # A black world's scene, no bounces, its camera looking down inside a white scatterer
    made = new(name, size, 1024, (0, 0, 0))
    made.cycles.max_bounces, made.camera = 0, bpy.data.objects.new(name, bpy.data.cameras.new(name))
    made.collection.objects.link(made.camera)
    made.camera.data.type, made.camera.data.ortho_scale, made.camera.data.clip_start = 'ORTHO', 0.1, 0.01
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2)
    bm.to_mesh(mesh)
    mesh.materials.append(fog := bpy.data.materials.new(name))
    fog.node_tree.nodes.remove(fog.node_tree.nodes['Principled BSDF'])
    scatter = fog.node_tree.nodes.new('ShaderNodeVolumeScatter')
    scatter.inputs['Color'].default_value, scatter.inputs['Density'].default_value = (1, 1, 1, 1), 1
    fog.node_tree.links.new(scatter.outputs[0], fog.node_tree.nodes['Material Output'].inputs['Volume'])
    made.collection.objects.link(cube := bpy.data.objects.new(name, mesh))
    cube.scale = scale
    return made
# The camera's own segment scatters: a sun of 4 pi straight down reaches depth t through 1 + t
murk = fogged('fogged camera', (1, 1, 1))
murk.collection.objects.link(shine := bpy.data.objects.new('fogged sun', bpy.data.lights.new('fogged sun', 'SUN')))
shine.data.angle, shine.data.energy = 0, 4 * math.pi
due = math.exp(-0.99) * (math.exp(-0.02) - math.exp(-2)) / 2  # Of exp(0.01 - t) / (4 pi) 4 pi exp(-1 - t) on [0.01, 1]
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = [render(murk, 16) for murk.flex_restir in (False, True)]
    means, errors = [image.mean() for image in seen], [image.mean(2).std() / 16 for image in seen]
    assert all(abs(mean / due - 1) < 0.01 for mean in means), ('camera in a scattering fog', preferences.device, means)
    assert abs(means[1] - means[0]) < 3 * math.hypot(*errors), ('fog ReSTIR', preferences.device, means, errors)
preferences.device = device
# A camera-hidden light in the fog: seen, its surface adds exp(-0.99) to the light scattered from it, hidden nothing
murk = fogged('hidden in fog', (3, 3, 1), 64)
murk.camera.location.z = 0.5
murk.collection.objects.link(lamp := bpy.data.objects.new('hidden in fog', bpy.data.lights.new('hidden', 'AREA')))
lamp.data.size, lamp.data.energy, lamp.location, lamp.rotation_euler = 2, 4 * math.pi, (0, 0, -0.5), (math.pi, 0, 0)
# Depth t, height h = 1 - t above the square of radiance 1, scatters exp(0.01 - t) / (4 pi) of exp(-r) h / r^3 on it
t = 0.01 + 0.99 * (numpy.arange(100)[:, None, None] + 0.5) / 100
phi = (numpy.arange(400) + 0.5) * math.pi / 200
low = (1 - t) / numpy.hypot(1 / numpy.maximum(abs(numpy.cos(phi)), abs(numpy.sin(phi)))[:, None], 1 - t)
s = low + (1 - low) * (numpy.arange(100) + 0.5) / 100
scattered = (numpy.exp(0.01 - t - (1 - t) / s).mean(2) * (1 - low[..., 0])).mean() * 0.99 / 2
murk.flex_restir = False  # Pixels apart, within 3 of their standard errors
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = {}
    for hidden in (False, True):
        lamp.visible_camera = not hidden
        seen[hidden] = render(murk, 64).mean(2)
        due, error = scattered + (0 if hidden else math.exp(-0.99)), seen[hidden].std() / 64
        assert abs(seen[hidden].mean() - due) < 3 * error, ('hidden light in fog', preferences.device, hidden,
            seen[hidden].mean(), due, error)
    surface = seen[False] - seen[True]  # Of the same random numbers: the surface's term alone
    assert abs(surface.mean() - math.exp(-0.99)) < 3 * surface.std() / 64, ('fog surface', preferences.device,
        surface.mean(), surface.std() / 64)
    murk.flex_restir = True  # Within 0.002: 3 standard errors of its difference from none, 0.00067 at 16 x 16
    reused = render(murk, 64).mean()
    murk.flex_restir = False
    assert abs(reused - seen[True].mean()) < 0.002, ('hidden light in fog ReSTIR', preferences.device, reused,
        seen[True].mean())
preferences.device = device

# Path regeneration: an F12 at ReSTIR off, one path, not denoised, on OptiX launches up to 4 samples at once once its
# tier's regenerating module compiled (main.cpp's regenerating), which a view's first F12 may end before: so the view is
# rendered anew (another view between) until the renderer answers that most samples regenerated. Then each item walks
# its pixel's sample from the seeds and code a launch of one sample does, the gather adding the items' colours in sample
# order with that launch's adds: its image is bit for bit that of the view rendered at one launch per request, which
# never regenerates, on the same tier, which references before and after it, equal, show (else the tier changed: again)
def placed(made, *names):  # Copies of the test scene's sheets and light into the scene, as that one began: in their places
    # and shown, which its rows since hide, seen by a camera of its own; returned
    for name in names:
        made.collection.objects.link(ob := bpy.data.objects[name].copy())
        ob.hide_render, ob.rotation_euler, ob.scale = False, (0, 0, 0), (1, 1, 1)
        ob.location = {'colored': (-0.5, 0, 0), 'textured': (0.5, 0, 0), 'light': (0, 0, 2)}[name]
    made.camera = bpy.data.objects.new(made.name, bpy.data.cameras.new(made.name))
    made.camera.location, made.camera.data.angle = (0, 0, 1), math.pi / 2
    made.collection.objects.link(made.camera)
    return made.camera
regen = new('regenerated', 32, 64)
regen.flex_restir, regen.flex_denoise, regen.flex_paths = False, False, 1
regen.render.use_persistent_data = True  # Its camera's shift restored after each view
placed(regen, 'colored', 'textured', 'light')
ask, answer, answered, shift, single = flex.Flex.ask, flex.Flex.answer, [], regen.camera.data.shift_x, [False]
def asked(self, width, height, sampling, launches, *rest, **named):  # Each request of one launch where single
    return ask(self, width, height, sampling, 1 if single[0] else launches, *rest, **named)
def traced(self, *args, **named):  # Each answer's samples regenerated and accumulated
    result = answer(self, *args, **named)
    answered.append((self.regenerated, int(result[1][0, 0, 3])))
    return result
def view(one, samples=64):  # The view anew, its image and last answer
    asked, regen.flex_samples = regen.flex_samples, samples
    regen.camera.data.shift_x = shift + 1e-6
    render(regen, 32)
    regen.camera.data.shift_x, single[0], STATS[:] = shift, one, []
    bpy.app.handlers.render_stats.append(stats)
    image = render(regen, 32)
    bpy.app.handlers.render_stats.remove(stats)
    single[0], regen.flex_samples = False, asked
    return image, answered[-1]
preferences.device, flex.Flex.ask, flex.Flex.answer, began = 'OPTIX', asked, traced, time.time()
os.environ['FLEX_WAVE'], os.environ['FLEX_NATIVE_EXACT'], held = 'off', '1', 0
built = view(True, 1)[0]
while time.time() - began < 120:
    held += any(mark.name.endswith('.ptx.modules') and mark.stat().st_mtime > began
        for mark in os.scandir(os.environ['OPTIX_CACHE_PATH']))
    if view(False)[1][0] > 32 and held > 2 and not numpy.array_equal(view(True, 1)[0], built): break
    time.sleep(1)
for _ in range(5):
    before, (again, regenerated), said = view(True), view(False), [m for m in STATS if ' | Sample ' in m]
    if numpy.array_equal(before[0], (after := view(True))[0]): break
for name in ('FLEX_WAVE', 'FLEX_NATIVE_EXACT'): os.environ.pop(name, None)
flex.Flex.ask, flex.Flex.answer, regen.render.use_persistent_data, preferences.device = ask, answer, False, device
steps = [int(message.split('Sample ')[1].split('/')[0]) for message in said]
assert before[1][0] == after[1][0] == 0 and regenerated[0] > 32, ('regenerated samples', before[1], regenerated,
    after[1])
assert steps[0] == 1 and steps[-1] == 64 and all(0 < step <= 64 for step in numpy.diff([0, *steps])) and len(
    steps) <= 10 and all('Remaining:' in m and 'samples/s' in m for m in said), (
    'regenerated progress', steps)
assert regenerated[1] == 64 and numpy.array_equal(before[0], after[0]), ('regenerated tier', regenerated)
assert numpy.ptp(again, (0, 1)).min() > 1, ('sheets seen by the regenerating launch', numpy.ptp(again, (0, 1)))
assert numpy.array_equal(again, before[0]), ('regenerated image', float(numpy.abs(again - before[0]).max()))

# The wave switch (main.cpp's trial) where regeneration runs: FLEX_WAVE unset, a view's first samples time a wave and
# regenerating launches, the faster kept; off never waves; 8 always; the renderer answers the samples it waved and the
# wave modules it began. Either way a pixel's sample walks as one launch of it does: forced waves render the view bit
# for bit as forced regeneration, each kept until settled (every sample of its kind, its tier as the render before),
# each settling F12 a view anew (a kept view's F12 would only answer the samples it has): the compared view rendered
# after one from an aside camera, at most 60 pairs in 180 s, any F12 that launched nothing failing.
# None waves outside the wave guards (two paths, denoising, Vulkan), nor where the waves' state can't fit
# (FLEX_WAVE_FREE caps the free MiB, a 6 GB card at 4K), nor in a render too short for the trial, which begins no wave
# module; a kept view's decision holds from one F12 to the next. One renderer per setting: each kept (Persistent
# Data), so its native programs compile once. Compared to the bit are the walks, by native programs whose compiler fuses
# no multiply and add (FLEX_NATIVE_EXACT): where it may, it chooses anew in each program, waves' and regeneration's, and
# the same path ends a last bit apart. That these programs draw is shown: waves by the second wave module begun, the
# native one, launches by their mark in the cache, touched as a renderer takes them, three F12s ago or more, and by a
# sample that is no more the one of the renderer's first launches, which the built-in programs draw; but not denoised,
# which hides a last bit: those pictures, compared within 1e-4 alone, go without that sample
waves = new('waves', 32, 64)
waves.flex_restir, waves.flex_denoise, waves.flex_paths = False, False, 1
waves.camera = compared = placed(waves, 'colored', 'textured', 'light')
aside = bpy.data.objects.new('aside', compared.data)  # The camera an F12 between two of the compared view takes
aside.location = 0.25, 0, 1
waves.collection.objects.link(aside)
answers, untapped = [], flex.Flex.answer
def counted(self, *args, **named):  # Each answer's samples regenerated and waved, the wave modules begun, launches
    result = untapped(self, *args, **named)
    answers.append((self.regenerated, self.waved, self.wave_modules, result[0]))
    return result
def spawned(value, made=waves, **environment):  # The kept renderer let go; the next F12's started under FLEX_WAVE
    # (None: unset)
    made.render.use_persistent_data = False
    for name in ('FLEX_WAVE', 'FLEX_WAVE_FREE', 'FLEX_NATIVE_EXACT'): os.environ.pop(name, None)
    if value is not None: os.environ['FLEX_WAVE'] = value
    os.environ.update(environment)
    made.render.use_persistent_data = True
def fresh(made=waves, samples=64):  # An F12 of the compared view anew, after one from the aside camera: its image and
    # first answer's index
    asked, made.flex_samples = made.flex_samples, samples
    size, view, made.camera = made.render.resolution_x, made.camera, aside
    render(made, size)
    made.camera, first = view, len(answers)
    image = render(made, size)
    made.flex_samples = asked
    return image, first
def settled(value, kind, made=waves):  # Kept F12s until every sample is of the kind (1 waved, 0 regenerated, None
    # megakernel, but for those run alone, a request of one launch, which never regenerate) and the exact programs' tier
    # holds
    spawned(value, made, FLEX_NATIVE_EXACT='1')
    samples, last, began, held = made.flex_samples, None, time.time(), 0
    built = fresh(made, 1)[0]
    for pair in range(60):
        held += any(mark.name.endswith('.ptx.modules') and mark.stat().st_mtime > began
            for mark in os.scandir(os.environ['OPTIX_CACHE_PATH']))
        image, first = fresh(made, samples)
        launched = sum(answer[3] for answer in answers[first:])
        alone = sum(answer[3] == 1 for answer in answers[first:])  # The ramp's first requests, its others regenerating
        # but a denoised one's last
        assert all(answer[3] == 1 for answer in answers[first:first + alone - made.flex_denoise]) and alone < samples, (
            'single launches', value, [answer[3] for answer in answers[first:]])
        print(f'waves settling FLEX_WAVE={value} F12 {pair}: launches {launched}, (regenerated, waved, wave modules) '
              f'{answers[-1][:3]}, {held} since the mark', flush=True)
        assert launched > 0, ('a settling F12 launched nothing', value, answers[-1])
        told = answers[-1]
        matched = told[1] == 0 if kind is None else told[kind] == samples - (kind == 0) * alone
        if (matched and held > 2 and (kind != 1 or told[2] > 1) and numpy.array_equal(image, last)
            and (made.flex_denoise or not numpy.array_equal(fresh(made, 1)[0], built))):
            return image, told
        if time.time() - began > 180: break
        last = image
        time.sleep(2)
    raise AssertionError(('waves not settled', value, kind, answers[-1]))
preferences.device, flex.Flex.answer = 'OPTIX', counted
inwaves, regenerating = settled('8', 1), settled('off', 0)
assert inwaves[1][1] == 64 and regenerating[1][1] == 0 and inwaves[1][2] >= 1, ('forced waves', inwaves[1],
    regenerating[1])
assert numpy.ptp(regenerating[0], (0, 1)).min() > 1, ('sheets seen in waves', numpy.ptp(regenerating[0], (0, 1)))
assert numpy.array_equal(inwaves[0], regenerating[0]), ('waves image', float(numpy.abs(inwaves[0] -
    regenerating[0]).max()))
# ReSTIR initial pass in material-sorted waves: forced waves match the megakernel (FLEX_WAVE=off) bit for bit
waves.flex_restir = True
restir_waved, restir_mega = settled('8', 1), settled('off', None)
waves.flex_restir = False
assert restir_waved[1][1] == 64 and restir_waved[1][0] == 0 and restir_waved[1][2] >= 1 and restir_mega[1][1] == 0, (
    'restir waves', restir_waved[1], restir_mega[1])
assert numpy.array_equal(restir_waved[0], restir_mega[0]), ('restir waves image', float(numpy.abs(restir_waved[0] -
    restir_mega[0]).max()))
# Denoised paths regenerate and wave on OptiX too: forced waves match forced regeneration
waves.flex_denoise = True
denoised_waved, denoised_regen = settled('8', 1), settled('off', 0)
waves.flex_denoise = False
assert denoised_waved[1][1] == 64 and denoised_regen[1][0] > 32 and denoised_regen[1][1] == 0, (
    'denoised waves', denoised_waved[1], denoised_regen[1])
assert float(numpy.abs(denoised_waved[0] - denoised_regen[0]).max()) < 1e-4, ('denoised waves image',
    float(numpy.abs(denoised_waved[0] - denoised_regen[0]).max()))
spawned('8')
guarded = []
waves.flex_paths = 2
render(waves, 32)
waves.flex_paths = 1
guarded.append(answers[-1][1])
if 'VULKAN' in starting('waves guarded'):
    preferences.device = 'VULKAN'
    render(waves, 32)
    guarded.append(answers[-1][1])
preferences.device = 'OPTIX'
spawned('8', FLEX_WAVE_FREE='1')
render(waves, 32)
assert guarded == [0] * len(guarded) and answers[-1][1] == 0, ('waves guarded', guarded, answers[-1])
spawned(None)
waves.flex_samples = 4
render(waves, 32)
short = answers[-1]
waves.flex_samples, waves.flex_paths = 64, 2
render(waves, 32)
waves.flex_paths = 1
assert short[1] == answers[-1][1] == 0 and short[2] == answers[-1][2] == 0, ('no trial, no wave module', short,
    answers[-1])
kept = [(sum(answer[3] for answer in answers[fresh()[1]:]), answers[-1][1]) for _ in range(4)]  # Views anew
spawned('off')
waves.render.use_persistent_data, flex.Flex.answer, preferences.device = False, untapped, device
os.environ.pop('FLEX_WAVE', None)
assert all(launched for launched, _ in kept) and kept[-1][1] == kept[-2][1] and kept[-1][1] in (0, 64), (
    'a kept decision', kept)
# Lamps a path's next vertex hits in waves, more lamps than instances: their sort key the lamp's material slot, not a
# triangle's read at the lamp's index (past the scene's instances); forced waves render the view as forced regeneration,
# each of its samples waved
lamped = new('lamped', 16, 16)
lamped.flex_restir, lamped.flex_denoise = False, False
lamped.camera = placed(lamped, 'colored')
for k in range(64):
    lamp = bpy.data.objects.new(f'lamp{k}', bpy.data.lights.new(f'lamp{k}', 'POINT'))
    lamp.data.shadow_soft_size, lamp.location = 0.05, (-0.9 + k % 8 * 0.25, -0.9 + k // 8 * 0.25, 0.5)
    lamped.collection.objects.link(lamp)
lamped.collection.objects.link(aside)
preferences.device, flex.Flex.answer = 'OPTIX', counted
lit = settled('8', 1, lamped), settled('off', 0, lamped)
spawned(None, lamped)
lamped.render.use_persistent_data = False
flex.Flex.answer, preferences.device = untapped, device
assert lit[0][1][1] == 16 and numpy.array_equal(lit[0][0], lit[1][0]), ('lamps in waves', lit[0][1],
    float(numpy.abs(lit[0][0] - lit[1][0]).max()))

# A smoke simulation's domain, turned and stretched, of a pure absorber of density 20 times its density grid, seen
# straight down against a white sky: each quarter of the view passes exp(-20 x the grid's integral down it), the grid
# read linearly over the box its evaluated mesh spans, as the CPU reads it here; its smoke over its inflow, the grid x
# fastest; and so again of the adaptive domain, its grid over its active box alone
shown = bpy.context.window.scene
smoke = opened('smoke', (1, 1, 1))
smoke.render.resolution_x = smoke.render.resolution_y = 16
smoke.camera = add(bpy.data.cameras.new('smoke'), (0, 0, 0), into=smoke)
smoke.camera.location.z, smoke.camera.data.type, smoke.camera.data.ortho_scale = 2, 'ORTHO', 4
for name, size in (('smoke domain', 2), ('smoke inflow', 0.4)):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=size)
    bm.to_mesh(cuboid := bpy.data.meshes.new(name))
    smoke.collection.objects.link(bpy.data.objects.new(name, cuboid))
domain, inflow = bpy.data.objects['smoke domain'], bpy.data.objects['smoke inflow']
domain.rotation_euler.z, domain.scale.y, inflow.parent, inflow.location = 0.5, 1.5, domain, (0.5, -0.5, -0.6)
inflow.hide_render = True
settings = domain.modifiers.new('fluid', 'FLUID')
settings.fluid_type = 'DOMAIN'
settings = settings.domain_settings
settings.domain_type, settings.resolution_max, settings.cache_type = 'GAS', 32, 'REPLAY'
flow = inflow.modifiers.new('fluid', 'FLUID')
flow.fluid_type = 'FLOW'
flow.flow_settings.flow_type, flow.flow_settings.flow_behavior = 'SMOKE', 'INFLOW'
domain.data.materials.append(soot := bpy.data.materials.new('smoke'))
nodes = soot.node_tree.nodes
nodes.remove(nodes['Principled BSDF'])
volume = nodes.new('ShaderNodeVolumePrincipled')
volume.inputs['Color'].default_value, volume.inputs['Density'].default_value = (0, 0, 0, 1), 20
volume.inputs['Density Attribute'].default_value = 'density'
soot.node_tree.links.new(volume.outputs[0], nodes['Material Output'].inputs['Volume'])
quarters = lambda image: image.reshape(2, len(image) // 2, 2, len(image) // 2).mean((1, 3))
u = (numpy.arange(32) + 0.5) / 32 * 4 - 2  # Down 32 x 32 points across the view at 200 depths
world = numpy.stack(numpy.broadcast_arrays(u[None, :, None], u[:, None, None], (numpy.arange(200) + 0.5) / 100 - 1), -1)
for settings.use_adaptive_domain in (False, True):
    settings.cache_directory = bpy.app.tempdir + f'smoke {settings.use_adaptive_domain}'
    for frame in range(1, 9): smoke.frame_set(frame)
    evaluated = domain.evaluated_get(bpy.context.evaluated_depsgraph_get())
    inverse = numpy.array(evaluated.matrix_world.inverted())  # Turned and stretched once evaluated
    local = world @ inverse[:3, :3].T + inverse[:3, 3]
    grids = evaluated.modifiers['fluid'].domain_settings
    n = numpy.array(grids.domain_resolution)
    grid = numpy.array(grids.density_grid).reshape(n[::-1])
    low, high = numpy.array(evaluated.bound_box).min(0), numpy.array(evaluated.bound_box).max(0)
    weights = numpy.array([(grid.sum(tuple({0, 1, 2} - {k})) * (numpy.arange(n[2 - k]) + 0.5)).sum() / grid.sum()
        / n[2 - k] for k in (2, 1, 0)])
    centroid = low + weights * (high - low)
    assert abs(centroid[:2] - (0.5, -0.5)).max() < 0.1 and centroid[2] < 0, ('smoke inflow', centroid)
    g = (local - low) / (high - low)  # Read linearly, extended at its faces
    spanned = ((g >= 0) & (g <= 1)).all(-1)
    x = g * n - 0.5
    i = numpy.floor(x).astype(int)
    read = sum(numpy.prod([numpy.where(c >> k & 1, x[..., k] - i[..., k], 1 - x[..., k] + i[..., k]) for k in range(3)],
        0) * grid[tuple(numpy.clip(i[..., k] + (c >> k & 1), 0, n[k] - 1) for k in (2, 1, 0))] for c in range(8))
    due = numpy.exp(-20 * (read * spanned).sum(-1) / 100)
    assert numpy.ptp(quarters(due)) > 0.05, ('smoke quarters', quarters(due))
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = quarters(render(smoke, 16).mean(2))
        assert numpy.abs(seen - quarters(due)).max() < 0.02, ('smoke', settings.use_adaptive_domain,
            preferences.device, seen, quarters(due))
    preferences.device = device
bpy.context.window.scene = shown
# A fire's domain, its inflow of smoke colored (1, 0.5, 0.25) and of fire, seen straight down over the domain, per
# quarter of the view as the CPU reads its grids linearly: through Volume Info's color and density into a Volume
# Absorption of 4 times the density, against a white sky, exp(-4 (1 - color) x density integrated down it) per channel,
# its color unpremultiplied by its density once both are read; against a black sky, Volume Info's flame as a Principled
# Volume's emission strength, the flame integrated down it, and a Principled Volume's blackbody at 1000 K times its
# temperature grid, in luminance sigma T^4 / pi times Blender's 1e-6 integrated down it
def burning():  # Fire through Volume Info
    fire = opened('fire', (1, 1, 1))
    fire.render.resolution_x = fire.render.resolution_y = 16
    fire.flex_samples = 1024
    fire.camera = bpy.data.objects.new('fire', bpy.data.cameras.new('fire'))
    fire.collection.objects.link(fire.camera)  # Over the domain, its inflow in the lower right quarter
    fire.camera.location, fire.camera.data.type, fire.camera.data.ortho_scale = (0, 0, 2), 'ORTHO', 2
    for name, size in (('fire domain', 2), ('fire inflow', 0.4)):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=size)
        bm.to_mesh(mesh := bpy.data.meshes.new(name))
        fire.collection.objects.link(bpy.data.objects.new(name, mesh))
    domain, inflow = bpy.data.objects['fire domain'], bpy.data.objects['fire inflow']
    inflow.parent, inflow.location, inflow.hide_render = domain, (0.4, -0.4, -0.6), True
    settings = domain.modifiers.new('fluid', 'FLUID')
    settings.fluid_type = 'DOMAIN'
    settings = settings.domain_settings
    settings.domain_type, settings.resolution_max, settings.cache_type = 'GAS', 32, 'REPLAY'
    settings.cache_directory = bpy.app.tempdir + 'fire'
    flow = inflow.modifiers.new('fluid', 'FLUID')
    flow.fluid_type = 'FLOW'
    flow.flow_settings.flow_type, flow.flow_settings.flow_behavior = 'BOTH', 'INFLOW'
    flow.flow_settings.smoke_color = (1, 0.5, 0.25)
    for frame in range(1, 9): fire.frame_set(frame)
    evaluated = domain.evaluated_get(bpy.context.evaluated_depsgraph_get())
    grids = evaluated.modifiers['fluid'].domain_settings
    n = numpy.array(grids.domain_resolution)
    low, high = numpy.array(evaluated.bound_box).min(0), numpy.array(evaluated.bound_box).max(0)
    inverse = numpy.array(evaluated.matrix_world.inverted())
    u = (numpy.arange(96) + 0.5) / 96 * 2 - 1  # Down 96 x 96 points across the view at 200 depths, as T^4 needs
    view = numpy.stack(numpy.broadcast_arrays(u[None, :, None], u[:, None, None], (numpy.arange(200) + 0.5) / 100 - 1),
        -1)
    g = (view @ inverse[:3, :3].T + inverse[:3, 3] - low) / (high - low)
    inside = ((g >= 0) & (g <= 1)).all(-1)
    x = g * n - 0.5
    i = numpy.floor(x).astype(int)
    linear = lambda values: sum(numpy.prod([numpy.where(c >> k & 1, x[..., k] - i[..., k], 1 - x[..., k] + i[..., k])
        for k in range(3)], 0) * values.reshape(n[::-1])[tuple(numpy.clip(i[..., k] + (c >> k & 1), 0, n[k] - 1)
        for k in (2, 1, 0))] for c in range(8)) * inside
    rgba = numpy.array(grids.color_grid).reshape(-1, 4)
    alpha = linear(rgba[:, 3])
    color = numpy.stack([numpy.divide(linear(rgba[:, k]), alpha, out=numpy.zeros_like(alpha), where=alpha > 0)
        for k in range(3)], -1)
    density = linear(numpy.array(grids.density_grid))
    temperature = 1000 * numpy.maximum(linear(numpy.array(grids.temperature_grid)), 0)
    dues = {'absorbed': numpy.exp(-4 * ((1 - color) * density[..., None]).sum(2) / 100),
        'flame': linear(numpy.array(grids.flame_grid)).sum(-1)[..., None] / 100,
        'blackbody': (5.670374419e-8 * 1e-6 / math.pi * temperature ** 4).sum(-1)[..., None] / 100}
    for name, due in dues.items():
        domain.data.materials.clear()
        domain.data.materials.append(material := bpy.data.materials.new(name))
        nodes, links = material.node_tree.nodes, material.node_tree.links
        nodes.remove(nodes['Principled BSDF'])
        info, output = nodes.new('ShaderNodeVolumeInfo'), nodes['Material Output'].inputs['Volume']
        if name == 'absorbed':
            absorber, scaled = nodes.new('ShaderNodeVolumeAbsorption'), nodes.new('ShaderNodeMath')
            scaled.operation, scaled.inputs[1].default_value = 'MULTIPLY', 4
            links.new(info.outputs['Color'], absorber.inputs['Color'])
            links.new(info.outputs['Density'], scaled.inputs[0])
            links.new(scaled.outputs[0], absorber.inputs['Density'])
            links.new(absorber.outputs[0], output)
        else:
            volume = nodes.new('ShaderNodeVolumePrincipled')
            volume.inputs['Density'].default_value = 0
            if name == 'flame': links.new(info.outputs['Flame'], volume.inputs['Emission Strength'])
            else:
                volume.inputs['Blackbody Intensity'].default_value = 1
                volume.inputs['Temperature'].default_value = 1000
            links.new(volume.outputs[0], output)
        fire.world.node_tree.nodes['Background'].inputs['Color'].default_value = (*[float(name == 'absorbed')] * 3, 1)
        due = numpy.stack([quarters(due[..., k]) for k in range(due.shape[-1])], -1)
        assert due.max() > 0.01, (name, due)
        for preferences.device in ('OPTIX', 'VULKAN'):
            seen = render(fire, 16)
            seen = numpy.stack([quarters(seen[..., k]) for k in range(3)], -1)
            if name != 'absorbed': seen = (seen @ numpy.array((0.2126, 0.7152, 0.0722)))[..., None]
            tolerance = 0.02 if name == 'absorbed' else 0.04 * due.max()  # Of its transmittance, or of its glow
            assert numpy.abs(seen - due).max() < tolerance, ('fire', name, preferences.device, seen, due)
        preferences.device = device
    bpy.context.window.scene = shown
burning()
# A volume object of a grid its geometry nodes make, a Volume Cube of density 1.5 + x + y / 2 over [-1, 1]^3 at 32^3 in
# renders and 8^3 in the viewport (by Is Viewport: a render reads its own), turned and stretched, a pure absorber of its
# Principled Volume's density 2 times that grid per unit of its own Space, Object, 1.19 of the world's by its scales'
# mean square, seen straight down against a white sky: each quarter of the view passes exp(-2 / 1.19 x the density's
# integral down it), which the grid, linear in its voxels, holds exactly; its density extended past the outermost
# voxels' centers out to its bounds
def volumed():  # Volume objects
    made = opened('grid', (1, 1, 1))
    made.render.resolution_x = made.render.resolution_y = 16
    made.camera = bpy.data.objects.new('grid', bpy.data.cameras.new('grid'))
    made.collection.objects.link(made.camera)
    made.camera.location.z, made.camera.data.type, made.camera.data.ortho_scale = 2, 'ORTHO', 4
    made.collection.objects.link(volume := bpy.data.objects.new('grid', bpy.data.volumes.new('grid')))
    volume.rotation_euler.z, volume.scale.y, per_unit = 0.5, 1.5, math.sqrt((1 + 1.5 ** 2 + 1) / 3)
    tree = bpy.data.node_groups.new('grid', 'GeometryNodeTree')
    tree.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    cube, position, field = (tree.nodes.new(kind) for kind in ('GeometryNodeVolumeCube', 'GeometryNodeInputPosition',
        'ShaderNodeVectorMath'))
    field.operation, field.inputs[1].default_value = 'DOT_PRODUCT', (1, 0.5, 0)
    add = tree.nodes.new('ShaderNodeMath')
    add.inputs[1].default_value = 1.5
    tree.links.new(position.outputs[0], field.inputs[0]), tree.links.new(field.outputs['Value'], add.inputs[0])
    tree.links.new(add.outputs[0], cube.inputs['Density'])
    resolution, viewport = tree.nodes.new('GeometryNodeSwitch'), tree.nodes.new('GeometryNodeIsViewport')
    resolution.input_type, resolution.inputs['False'].default_value, resolution.inputs['True'].default_value = 'INT', 32, 8
    tree.links.new(viewport.outputs[0], resolution.inputs['Switch'])
    for k in 'XYZ': tree.links.new(resolution.outputs[0], cube.inputs['Resolution ' + k])
    cube.inputs['Min'].default_value, cube.inputs['Max'].default_value = (-1, -1, -1), (1, 1, 1)
    tree.links.new(cube.outputs[0], (material := tree.nodes.new('GeometryNodeSetMaterial')).inputs['Geometry'])
    tree.links.new(material.outputs[0], tree.nodes.new('NodeGroupOutput').inputs[0])
    volume.modifiers.new('grid', 'NODES').node_group = tree
    material.inputs['Material'].default_value = absorber = bpy.data.materials.new('grid')
    nodes = absorber.node_tree.nodes
    nodes.remove(nodes['Principled BSDF'])
    principled = nodes.new('ShaderNodeVolumePrincipled')
    principled.inputs['Color'].default_value, principled.inputs['Density'].default_value = (0, 0, 0, 1), 2
    principled.inputs['Density Attribute'].default_value = 'density'
    absorber.node_tree.links.new(principled.outputs[0], nodes['Material Output'].inputs['Volume'])
    def caught(change):  # A depsgraph stand-in of the updates the change makes, as Blender tells them
        updates = []
        handler = lambda scene, graph: updates.extend(types.SimpleNamespace(id=u.id, **{k: getattr(u, k) for k in
            ('is_updated_geometry', 'is_updated_transform', 'is_updated_shading')}) for u in graph.updates)
        updating(handler, change)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        return types.SimpleNamespace(scene_eval=depsgraph.scene_eval, object_instances=depsgraph.object_instances,
            scene=depsgraph.scene, mode=depsgraph.mode, updates=updates)
    # The viewport's export reads a grid once: not again for the updates its read makes, nor once its volume moved,
    # but once its geometry changed
    reads, read = [], module['lattice']
    module['lattice'] = lambda *args: (reads.append(args[1]), read(*args))[1]
    exporter = exported()
    repiped(exporter, own := caught(lambda: None))
    repiped(exporter, moved := caught(lambda: setattr(volume, 'location', (0, 0, 0.1))))
    assert reads == ['density'] and own.updates and [(u.is_updated_transform, u.is_updated_geometry) for u in
        moved.updates if u.id.original == volume] == [(True, False)], 'grid kept'
    repiped(exporter, caught(lambda: setattr(add.inputs[1], 'default_value', 1.5)))
    module['lattice'], volume.location = read, (0, 0, 0)
    assert reads == ['density'] * 2, ('grid read anew', reads)
    # A grid without an active voxel, a Volume Cube of density 0, reads as one voxel of 0, no medium, leaving nothing
    blank = bpy.data.node_groups.new('grid blank', 'GeometryNodeTree')
    blank.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    (zero := blank.nodes.new('GeometryNodeVolumeCube')).inputs['Density'].default_value = 0
    blank.links.new(zero.outputs[0], blank.nodes.new('NodeGroupOutput').inputs[0])
    made.collection.objects.link(empty := bpy.data.objects.new('grid blank', bpy.data.volumes.new('grid blank')))
    empty.modifiers.new('grid blank', 'NODES').node_group = blank
    left = lambda: [len(ids) for ids in (bpy.data.scenes, bpy.data.objects, bpy.data.volumes, bpy.data.meshes,
        bpy.data.node_groups, os.listdir(bpy.app.tempdir))]  # IDs and temporary files
    kept = left()
    values, low, size, _ = module['dense'](read(empty.evaluated_get(bpy.context.evaluated_depsgraph_get()), 'density'),
        empty.name, 'density')
    assert values.tolist() == [0] and size.tolist() == [1, 1, 1] and left() == kept, ('empty grid', values, kept, left())
    bpy.data.objects.remove(empty)
    # A grid of two spheres of radius 0.05 6 apart at voxels of 0.01, 609^3 over its active box, stops the render naming
    # its extent before its lattice is made: its few voxels read, their box measured
    wide = bpy.data.node_groups.new('grid wide', 'GeometryNodeTree')
    wide.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    line, spheres = wide.nodes.new('GeometryNodeMeshLine'), wide.nodes.new('GeometryNodePointsToVolume')
    line.inputs['Count'].default_value, line.inputs['Offset'].default_value = 2, (6, 6, 6)
    spheres.inputs['Resolution Mode'].default_value, spheres.inputs['Voxel Size'].default_value = 'Size', 0.01
    spheres.inputs['Radius'].default_value = 0.05
    wide.links.new(line.outputs[0], spheres.inputs['Points'])
    wide.links.new(spheres.outputs[0], wide.nodes.new('NodeGroupOutput').inputs[0])
    made.collection.objects.link(spread := bpy.data.objects.new('grid wide', bpy.data.volumes.new('grid wide')))
    spread.modifiers.new('grid wide', 'NODES').node_group = wide
    points = read(spread.evaluated_get(bpy.context.evaluated_depsgraph_get()), 'density')
    index = numpy.column_stack((points['x'], points['y'], points['z']))
    message = module['oversized'](spread.name, 'density', (index + points['extent'][:, None]).max(0) - index.min(0))
    assert message and "'grid wide' spans 609 x 609 x 609 voxels" in message, ('wide grid', message)
    # It renders at 2^3 voxels a cell, its density's mass kept: its cells' sum by 8 that of its voxels and tiles
    values, low, size, step = module['dense'](points, spread.name, 'density')
    assert step == 2 and size.max() <= 306 and numpy.isclose(values.sum(dtype='f8') * 8, (points['value']
        * points['extent'] ** 3.0).sum(dtype='f8'), rtol=1e-4), ('wide grid averaged', step, size)
    bpy.data.objects.remove(spread)
    # A volume object no Volume output fills, of no material or of a surface's, exports as Principled Volume's defaults
    # fill it, byte for byte, its box's surface passing all light
    alone, filled = opened('grid default', (1, 1, 1)), bpy.data.node_groups.new('grid default', 'GeometryNodeTree')
    filled.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    unit, assigned = filled.nodes.new('GeometryNodeVolumeCube'), filled.nodes.new('GeometryNodeSetMaterial')
    filled.links.new(unit.outputs[0], assigned.inputs['Geometry'])
    filled.links.new(assigned.outputs[0], filled.nodes.new('NodeGroupOutput').inputs[0])
    alone.collection.objects.link(plain := bpy.data.objects.new('grid default', bpy.data.volumes.new('grid default')))
    plain.modifiers.new('grid default', 'NODES').node_group = filled
    default = bpy.data.materials.new('grid default')
    default.node_tree.nodes.remove(default.node_tree.nodes['Principled BSDF'])
    default.node_tree.links.new(default.node_tree.nodes.new('ShaderNodeVolumePrincipled').outputs[0],
        default.node_tree.nodes['Material Output'].inputs['Volume'])
    piped = []
    for material in (None, bpy.data.materials.new('grid surface'), default):
        assigned.inputs['Material'].default_value = material
        piped.append(exported().requests.getvalue())
    assert piped[0] == piped[1] == piped[2], ('default volume', [len(bytes) for bytes in piped])
    bpy.context.window.scene = made
    evaluated = volume.evaluated_get(bpy.context.evaluated_depsgraph_get())
    # The render's 32^3 grid's bounds, half a voxel of 2 / 31 past its outermost centres at ±1, not the viewport's 8^3
    low, high = numpy.full(3, -1 - 1 / 31), numpy.full(3, 1 + 1 / 31)
    inverse = numpy.array(evaluated.matrix_world.inverted())
    u = (numpy.arange(32) + 0.5) / 32 * 4 - 2  # Down 32 x 32 points across the view at 200 depths
    depth = (numpy.arange(200) + 0.5) / 200 * 3 - 1.5
    view = numpy.stack(numpy.broadcast_arrays(u[None, :, None], u[:, None, None], depth), -1)
    local = view @ inverse[:3, :3].T + inverse[:3, 3]
    inside = ((local >= low) & (local <= high)).all(-1)
    clamped = numpy.clip(local, -1, 1)
    # Past them, the voxels outside read 0 as Blender's: each axis's weight falls from 1 at ±1 to 1/2 at the bounds
    fade = numpy.clip(1 - (numpy.abs(local) - 1) * 31 / 2, 0, 1).prod(-1)
    due = numpy.exp(-2 / per_unit * ((1.5 + clamped[..., 0] + clamped[..., 1] / 2) * fade * inside).sum(-1) * 3 / 200)
    assert numpy.ptp(quarters(due)) > 0.1, ('grid quarters', quarters(due))
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = quarters(render(made, 16).mean(2))
        assert numpy.abs(seen - quarters(due)).max() < 0.02, ('volume grid', preferences.device, seen, quarters(due))
    preferences.device = device
    # The same grid made by a mesh object's geometry nodes, their output a volume alone, renders as the volume object's
    volume.hide_render = True
    made.collection.objects.link(holder := bpy.data.objects.new('grid mesh', bpy.data.meshes.new('grid mesh')))
    holder.rotation_euler.z, holder.scale.y = 0.5, 1.5
    holder.modifiers.new('grid', 'NODES').node_group = tree
    seen = quarters(render(made, 16).mean(2))
    assert numpy.abs(seen - quarters(due)).max() < 0.02, ('volume of a mesh object', seen, quarters(due))
    bpy.data.objects.remove(holder)
    volume.hide_render = False
    # A .vdb sequence, frames 1 and 2 a cube of density 0.25 and 0.5 at 32^3 over [-1, 1]^3, of a black Principled
    # Volume: at each scene frame its own file, passing exp(-density x its depth of 2 + 2 / 31) straight down
    volume.hide_render = True
    step = bpy.data.node_groups.new('grid step', 'GeometryNodeTree')
    step.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    block = step.nodes.new('GeometryNodeVolumeCube')
    for k in 'XYZ': block.inputs['Resolution ' + k].default_value = 32
    step.links.new(block.outputs[0], step.nodes.new('NodeGroupOutput').inputs[0])
    made.collection.objects.link(maker := bpy.data.objects.new('grid step', bpy.data.volumes.new('grid step')))
    maker.modifiers.new('grid step', 'NODES').node_group = step
    for k, c in ((1, 0.25), (2, 0.5)):
        block.inputs['Density'].default_value = c
        maker.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.grids.save(
            os.path.join(bpy.app.tempdir, f'grid step_{k:04}.vdb'))
    bpy.data.objects.remove(maker)
    made.collection.objects.link(played := bpy.data.objects.new('grid played', bpy.data.volumes.new('grid played')))
    played.data.filepath = os.path.join(bpy.app.tempdir, 'grid step_0001.vdb')
    played.data.is_sequence, played.data.frame_start, played.data.frame_duration = True, 1, 2
    played.data.materials.append(dark := bpy.data.materials.new('grid played'))
    dark.node_tree.nodes.remove(dark.node_tree.nodes['Principled BSDF'])
    (black := dark.node_tree.nodes.new('ShaderNodeVolumePrincipled')).inputs['Color'].default_value = (0, 0, 0, 1)
    dark.node_tree.links.new(black.outputs[0], dark.node_tree.nodes['Material Output'].inputs['Volume'])
    for frame, c in ((1, 0.25), (2, 0.5)):
        made.frame_set(frame)
        seen = render(made, 16).mean(2)[4:12, 4:12].mean()
        assert abs(seen - math.exp(-c * (2 + 2 / 31))) < 0.02, ('grid sequence', frame, seen)
    made.frame_set(1)
    bpy.data.objects.remove(played)
    volume.hide_render = False
    # A Volume Displace modifier after the grid's geometry nodes moves its density, which the render reads: apart from
    # the undisplaced, yet still absorbing, darker than its brightest quarter, as a dropped volume's 1 is not
    displace = volume.modifiers.new('grid displace', 'VOLUME_DISPLACE')
    displace.texture, displace.strength = bpy.data.textures.new('grid displace', 'BLEND'), 0.5
    moved = quarters(render(made, 16).mean(2))
    volume.modifiers.remove(displace)
    assert numpy.abs(moved - quarters(due)).max() > 0.05 and moved.max() < quarters(due).max(), ('volume displaced',
        moved, quarters(due))
    # A .vdb's flame grid read as its density is: of a cube 0.25 dense, its flame 0.5, at 32^3 over [-1, 1]^3, a black
    # Principled Volume emitting by Volume Info's flame passes exp(-0.25 x (2 + 2 / 31)), adding 0.5 / 0.25 of the rest
    lit = bpy.data.node_groups.new('grid flame', 'GeometryNodeTree')
    lit.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    block, flame = lit.nodes.new('GeometryNodeVolumeCube'), lit.nodes.new('GeometryNodeVolumeCube')
    for cube, c in ((block, 0.25), (flame, 0.5)):
        for k in 'XYZ': cube.inputs['Resolution ' + k].default_value = 32
        cube.inputs['Density'].default_value = c
    got, store = lit.nodes.new('GeometryNodeGetNamedGrid'), lit.nodes.new('GeometryNodeStoreNamedGrid')
    got.inputs['Name'].default_value, store.inputs['Name'].default_value = 'density', 'flame'
    lit.links.new(flame.outputs[0], got.inputs['Volume'])
    lit.links.new(block.outputs[0], store.inputs['Volume'])
    lit.links.new(got.outputs['Grid'], store.inputs['Grid'])
    lit.links.new(store.outputs[0], lit.nodes.new('NodeGroupOutput').inputs[0])
    made.collection.objects.link(maker := bpy.data.objects.new('grid flame', bpy.data.volumes.new('grid flame')))
    maker.modifiers.new('grid flame', 'NODES').node_group = lit
    maker.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.grids.save(
        os.path.join(bpy.app.tempdir, 'grid flame.vdb'))
    bpy.data.objects.remove(maker)
    made.collection.objects.link(burnt := bpy.data.objects.new('grid burnt', bpy.data.volumes.new('grid burnt')))
    burnt.data.filepath = os.path.join(bpy.app.tempdir, 'grid flame.vdb')
    burnt.data.materials.append(glow := bpy.data.materials.new('grid burnt'))
    glow.node_tree.nodes.remove(glow.node_tree.nodes['Principled BSDF'])
    (black := glow.node_tree.nodes.new('ShaderNodeVolumePrincipled')).inputs['Color'].default_value = (0, 0, 0, 1)
    glow.node_tree.links.new(glow.node_tree.nodes.new('ShaderNodeVolumeInfo').outputs['Flame'],
        black.inputs['Emission Strength'])
    glow.node_tree.links.new(black.outputs[0], glow.node_tree.nodes['Material Output'].inputs['Volume'])
    volume.hide_render, passed = True, math.exp(-0.25 * (2 + 2 / 31))
    seen = render(made, 16).mean(2)[4:12, 4:12].mean()
    assert abs(seen - passed - 0.5 / 0.25 * (1 - passed)) < 0.03, ('grid flame', seen, passed + 2 * (1 - passed))
    bpy.data.objects.remove(burnt)
    volume.hide_render = False
    # An integer grid read as float: of a cube at 32^3 over [-1, 1]^3, its density 1 at x < 0 and 2 at x > 0 stored as
    # an integer grid, a black Principled Volume 0.25 dense by it passes exp(-0.25 x (2 + 2 / 31)) and its square
    typed = bpy.data.node_groups.new('grid types', 'GeometryNodeTree')
    typed.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    block, axis, step = (typed.nodes.new(kind) for kind in ('GeometryNodeVolumeCube', 'ShaderNodeSeparateXYZ',
        'ShaderNodeMath'))
    for k in 'XYZ': block.inputs['Resolution ' + k].default_value = 32
    typed.links.new(typed.nodes.new('GeometryNodeInputPosition').outputs[0], axis.inputs[0])
    step.operation, step.inputs[1].default_value = 'GREATER_THAN', 0
    typed.links.new(axis.outputs['X'], step.inputs[0])
    (one := typed.nodes.new('ShaderNodeMath')).inputs[1].default_value = 1
    typed.links.new(step.outputs[0], one.inputs[0]), typed.links.new(one.outputs[0], block.inputs['Density'])
    got, store = typed.nodes.new('GeometryNodeGetNamedGrid'), typed.nodes.new('GeometryNodeStoreNamedGrid')
    got.inputs['Name'].default_value, store.inputs['Name'].default_value, store.data_type = 'density', 'count', 'INT'
    typed.links.new(block.outputs[0], got.inputs['Volume']), typed.links.new(block.outputs[0], store.inputs['Volume'])
    typed.links.new(got.outputs['Grid'], store.inputs['Grid'])
    typed.links.new(store.outputs[0], (assigned := typed.nodes.new('GeometryNodeSetMaterial')).inputs['Geometry'])
    typed.links.new(assigned.outputs[0], typed.nodes.new('NodeGroupOutput').inputs[0])
    assigned.inputs['Material'].default_value = counted = bpy.data.materials.new('grid types')
    made.collection.objects.link(maker := bpy.data.objects.new('grid types', bpy.data.volumes.new('grid types')))
    maker.modifiers.new('grid types', 'NODES').node_group = typed
    counted.node_tree.nodes.remove(counted.node_tree.nodes['Principled BSDF'])
    (black := counted.node_tree.nodes.new('ShaderNodeVolumePrincipled')).inputs['Color'].default_value = (0, 0, 0, 1)
    black.inputs['Density Attribute'].default_value, black.inputs['Density'].default_value = 'count', 0.25
    counted.node_tree.links.new(black.outputs[0], counted.node_tree.nodes['Material Output'].inputs['Volume'])
    volume.hide_render, passed = True, math.exp(-0.25 * (2 + 2 / 31))
    seen = render(made, 16).mean(2)
    assert abs(seen[5:11, 5:7].mean() - passed) < 0.02 and abs(seen[5:11, 9:11].mean() - passed ** 2) < 0.02, (
        'grid types', seen[5:11, 5:7].mean(), seen[5:11, 9:11].mean(), passed, passed ** 2)
    bpy.data.objects.remove(maker)
    volume.hide_render = False
    # Clipped at 1, Blender's most, the voxels below it empty: the density at the 32 voxel centres a side, zeroed under
    # 1, bilinear between them (constant in z), which reads apart from the field unclipped
    centre = numpy.linspace(-1, 1, 32)
    kept = 1.5 + centre[None, :] + centre[:, None] / 2
    kept[kept < 1] = 0
    at = (clamped[..., :2] + 1) * 31 / 2
    i, f = numpy.minimum(at.astype(int), 30), at - numpy.minimum(at.astype(int), 30)
    lerp = lambda a, b, t: a + (b - a) * t
    field = lerp(lerp(kept[i[..., 1], i[..., 0]], kept[i[..., 1], i[..., 0] + 1], f[..., 0]),
        lerp(kept[i[..., 1] + 1, i[..., 0]], kept[i[..., 1] + 1, i[..., 0] + 1], f[..., 0]), f[..., 1])
    clipped = numpy.exp(-2 / per_unit * (field * inside).sum(-1) * 3 / 200)
    assert numpy.abs(quarters(clipped) - quarters(due)).max() > 0.1, ('clipping apart', quarters(clipped))
    volume.data.render.clipping = 1
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = quarters(render(made, 16).mean(2))
        assert numpy.abs(seen - quarters(clipped)).max() < 0.02, ('clipping', preferences.device, seen,
            quarters(clipped))
    preferences.device, volume.data.render.clipping = device, 0.001
    # A vector grid c = (0.5 + 0.4 x, 0.5 - 0.4 y, 0.3) over a 32^3 cube as the one above (of a varying density, as a
    # constant one makes tiles of one value), saved to a .vdb file and rendered from it by its path as the color of a
    # Volume Absorption of density 2: each quarter passes per channel exp(-2 (1 - c) x its depth through the box), c
    # extended past the outermost voxels' centers out to its bounds
    colored = opened('grid color', (1, 1, 1))
    colored.render.resolution_x = colored.render.resolution_y = 16
    colored.camera = made.camera
    colored.collection.objects.link(made.camera)
    painted = bpy.data.node_groups.new('grid color', 'GeometryNodeTree')
    painted.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    box, density, field, position, scaled, store = (painted.nodes.new(kind) for kind in ('GeometryNodeVolumeCube',
        'GeometryNodeGetNamedGrid', 'GeometryNodeFieldToGrid', 'GeometryNodeInputPosition', 'ShaderNodeVectorMath',
        'GeometryNodeStoreNamedGrid'))
    for k in 'XYZ': box.inputs['Resolution ' + k].default_value = 32
    box.inputs['Min'].default_value, box.inputs['Max'].default_value = (-1, -1, -1), (1, 1, 1)
    density.inputs['Name'].default_value, store.inputs['Name'].default_value = 'density', 'color'
    field.grid_items.new('VECTOR', 'color'), setattr(store, 'data_type', 'VECTOR_FLOAT')
    scaled.operation, scaled.inputs[1].default_value, scaled.inputs[2].default_value = 'MULTIPLY_ADD', (0.4, -0.4, 0), \
        (0.5, 0.5, 0.3)
    for out, to in ((box.outputs[0], density.inputs['Volume']), (density.outputs['Grid'], field.inputs['Topology']),
        (position.outputs[0], scaled.inputs[0]), (scaled.outputs[0], field.inputs[1]),
        (scaled.outputs[0], box.inputs['Density']), (density.outputs['Volume'], store.inputs['Volume']),
        (field.outputs[0], store.inputs['Grid']),
        (store.outputs[0], painted.nodes.new('NodeGroupOutput').inputs[0])): painted.links.new(out, to)
    colored.collection.objects.link(source := bpy.data.objects.new('grid color', bpy.data.volumes.new('grid color')))
    source.modifiers.new('grid color', 'NODES').node_group = painted
    path = os.path.join(bpy.app.tempdir, 'grid color.vdb')
    source.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.grids.save(path)
    bpy.data.objects.remove(source)
    colored.collection.objects.link(loaded := bpy.data.objects.new('grid file', bpy.data.volumes.new('grid file')))
    loaded.data.filepath = path
    loaded.data.materials.append(tinted := bpy.data.materials.new('grid color'))
    nodes = tinted.node_tree.nodes
    nodes.remove(nodes['Principled BSDF'])
    absorbing, attribute = nodes.new('ShaderNodeVolumeAbsorption'), nodes.new('ShaderNodeAttribute')
    attribute.attribute_name, absorbing.inputs['Density'].default_value = 'color', 2
    tinted.node_tree.links.new(attribute.outputs['Color'], absorbing.inputs['Color'])
    tinted.node_tree.links.new(absorbing.outputs[0], nodes['Material Output'].inputs['Volume'])
    v = (numpy.arange(256) + 0.5) / 256 * 4 - 2  # Fine enough that the box's edge falls within a pixel as rendered
    x, y = numpy.clip(v[None, :], -1, 1), numpy.clip(v[:, None], -1, 1)
    inside = (numpy.abs(v[None, :]) <= high[0]) & (numpy.abs(v[:, None]) <= high[1])
    c = numpy.stack(numpy.broadcast_arrays(0.5 + 0.4 * x, 0.5 - 0.4 * y, 0.3), -1)
    due = numpy.stack([quarters(numpy.exp(-2 * (1 - c[..., k]) * 2 * high[2] * inside)) for k in range(3)], -1)
    assert numpy.ptp(due[..., 0] - due[..., 1]) > 0.1, ('grid color', due)  # Its channels apart
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(colored, 16)
        seen = numpy.stack([quarters(seen[..., k]) for k in range(3)], -1)
        assert numpy.abs(seen - due).max() < 0.02, ('vector grid', preferences.device, seen, due)
    preferences.device = device
    bpy.context.window.scene = shown
volumed()
# A volume object's density and emission count per unit of its Space. Object, the default: of the object's own, divided
# by |M (1, 1, 1)| / sqrt(3) of its matrix M, the root of the mean of its scales' squares, along any ray; World: as set.
# A cube of 0.2 over [-1, 1]^3 and half a voxel past it at 32^3, reading no grid, whose density falls off in that half,
# emitting 0.1 red per unit, seen straight down against a white sky: it passes T = exp(-0.2 x its depth in the world /
# that), its red with 0.5 (1 - T) of its own light
def volume_spaces():
    shown, filled = bpy.context.window.scene, bpy.data.node_groups.new('volume space', 'GeometryNodeTree')
    made = opened('volume space', (1, 1, 1))
    made.render.resolution_x = made.render.resolution_y = 16
    made.camera = add(bpy.data.cameras.new('volume space'), (0, 0, 50), into=made)
    made.camera.data.type, made.camera.data.ortho_scale = 'ORTHO', 1
    filled.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    cube = filled.nodes.new('GeometryNodeVolumeCube')
    for k in 'XYZ': cube.inputs['Resolution ' + k].default_value = 32
    filled.links.new(cube.outputs[0], filled.nodes.new('NodeGroupOutput').inputs[0])
    maker = add(bpy.data.volumes.new('volume space maker'), (0, 0, 0), into=made)
    maker.modifiers.new('volume space', 'NODES').node_group = filled
    path = os.path.join(bpy.app.tempdir, 'volume space.vdb')
    maker.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.grids.save(path)
    bpy.data.objects.remove(maker)
    volume = add(bpy.data.volumes.new('volume space'), (0, 0, 0), into=made)
    volume.data.filepath = path
    volume.data.materials.append(material := bpy.data.materials.new('volume space'))
    nodes = material.node_tree.nodes
    nodes.remove(nodes['Principled BSDF'])
    glowing = nodes.new('ShaderNodeVolumePrincipled')
    glowing.inputs['Color'].default_value, glowing.inputs['Density'].default_value = (0, 0, 0, 1), 0.2
    glowing.inputs['Emission Color'].default_value = 1, 0, 0, 1
    glowing.inputs['Emission Strength'].default_value, glowing.inputs['Density Attribute'].default_value = 0.1, ''
    material.node_tree.links.new(glowing.outputs[0], nodes['Material Output'].inputs['Volume'])
    assert volume.data.render.space == 'OBJECT', 'volume space by default'
    was, wrong = preferences.device, []
    for preferences.device in starting('volume space'):
        for volume.data.render.space, volume.scale, unit in (('OBJECT', (1, 1, 1), 1), ('OBJECT', (10, 10, 10), 10),
                ('OBJECT', (1, 2, 4), math.sqrt(7)), ('WORLD', (1, 1, 1), 1), ('WORLD', (10, 10, 10), 1),
                ('WORLD', (1, 2, 4), 1)):
            passed = math.exp(-0.2 * (2 + 2 / 31) * volume.scale.z / unit)
            seen, due = render(made, 16).mean((0, 1)), numpy.array((0.5 + 0.5 * passed, passed, passed))
            case = preferences.device, volume.data.render.space, tuple(volume.scale), seen, due
            print('VOLUME SPACE', *case, flush=True)
            if numpy.abs(seen - due).max() > 0.01: wrong.append(case)  # Of 65,536 paths T pass: 0.002 of noise at most
    preferences.device = was
    assert not wrong, ('volume space', *wrong)
    # A density is divided within the constants it is made of, by no step more: a clamped ramp of x by a power of x; of
    # two factors in the one whose constant is nearest, the other kept; by a step where it has none, or shares it
    x = ('BACKFACING',)
    ramp = 'MULTIPLY', ('MINIMUM', ('MAXIMUM', ('ADD', 9, ('MULTIPLY', x, -8)), 2), 7), ('POWER', x, 0.5)
    near = 'MULTIPLY', ('ADD', 1, ('MULTIPLY', x, 3)), ('MULTIPLY', ('POWER', x, 0.5), 46)
    twice = ('MULTIPLY', x, 3)
    shared = 'ADD', twice, ('MULTIPLY', ('POWER', twice, 0.5), 5)
    at = lambda e, v: flex.fold(flex.moved_to(e, v, {}, 'BACKFACING'))
    for value, more in (ramp, 0), (near, 0), (('POWER', x, 0.5), 1), (shared, 1):
        thin = flex.divided(value, 4)
        assert len(flex.walked([thin])) == len(flex.walked([flex.fold(value)])) + more and all(numpy.allclose(
            at(thin, v) * 4, at(value, v)) for v in (0.1, 0.5, 0.95)), ('density divided', value, thin)
    assert flex.divided(near, 4)[1] == near[1], ('density divided within the nearest constant', flex.divided(near, 4))
    # Without a glow, a constant medium, scaled in a viewport: piped as afresh
    volume.data.render.space, volume.scale = 'OBJECT', (1, 1, 1)
    glowing.inputs['Emission Strength'].default_value = 0
    exporter = exported()
    exporter.start = lambda *args: Viewport.engine.start(exporter, *args)
    def told(change):  # The updates it makes, as Blender tells them
        updates = []
        updating(lambda scene, graph: updates.extend(types.SimpleNamespace(id=u.id, **{k: getattr(u, k) for k in (
            'is_updated_geometry', 'is_updated_transform', 'is_updated_shading')}) for u in graph.updates), change)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        exporter.requests = io.BytesIO()
        Viewport.engine.start(exporter, types.SimpleNamespace(scene_eval=depsgraph.scene_eval, scene=depsgraph.scene,
            object_instances=depsgraph.object_instances, mode=depsgraph.mode, updates=updates))
        return exporter.requests.getvalue()
    assert told(lambda: setattr(volume, 'scale', (10, 10, 10))) == exported().requests.getvalue(), 'volume scaled'
    bpy.context.window.scene = shown
volume_spaces()

# A renderer that fails while the scene is still written to it, here for want of a GPU, tells why and fails the F12
# alone: cut off, the write left the render without a result, on which OpenEXR crashes Blender, so in one of its own. So
# does one killed from outside, one the system can't start, and an export that raises
gone = 'Flex: the renderer stopped, crashed, killed or unable to start'
for backend, told, cause in ((backend, *case) for backend in ('OPTIX', 'VULKAN') for case in (
        ('cuInit(0) failed', "os.environ.update(CUDA_VISIBLE_DEVICES='', VK_DRIVER_FILES='/none')"),
        (gone, "flex.subprocess.Popen = lambda *args, **options: (process := popen(*args, **options), time.sleep(0.2), "
            "process.kill())[0]"),
        (gone, "flex.BINARY = '/none'"),
        ('Error: Flex: the export', "flex.Flex.start = lambda *_: (_ for _ in ()).throw(ValueError('Flex: the export'))"))):
    if backend not in flex.runnable:  # Each device judged where it is
        print('NOT JUDGED', backend, "does not start here: 'renderer stopped as written to' and 'render after an export "
            "that raised' by", cause[:60], flush=True)
        continue
    stopped = subprocess.run([bpy.app.binary_path, '-b', '--factory-startup', '--python-exit-code', '1', '--python-expr',
        f"""
import bpy, os, sys, time, addon_utils
addon_utils.enable('{module['__name__']}', default_set=True)
bpy.context.preferences.addons['{module['__name__']}'].preferences.device = '{backend}'
flex = sys.modules['{module['__name__']}']
popen = flex.subprocess.Popen
{cause}
bpy.ops.mesh.primitive_grid_add(x_subdivisions=500, y_subdivisions=500)  # Megabytes, which no pipe holds
scene = bpy.context.scene
scene.render.engine, scene.render.filepath = 'FLEX', '{bpy.app.tempdir}stopped'
scene.render.image_settings.file_format = 'OPEN_EXR'
bpy.ops.render.render(write_still=True)
"""], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    assert stopped.returncode == 1 and told in stopped.stdout and 'Error: Flex: ' in stopped.stdout \
        and not os.path.exists(bpy.app.tempdir + 'stopped.exr'), ('renderer stopped as written to', backend, cause,
        stopped.returncode, stopped.stdout[-300:])
    if cause != 'flex.BINARY = \'/none\'': continue
    # An export that raises between two writes leaves its renderer awaiting the rest of the scene: the next F12 of the
    # engine persistent data keeps starts another, and is right
    again = subprocess.run([bpy.app.binary_path, '-b', '--factory-startup', '--python-exit-code', '1', '--python-expr',
        f"""
import bpy, code, struct, sys, addon_utils
addon_utils.enable('{module['__name__']}', default_set=True)
bpy.context.preferences.addons['{module['__name__']}'].preferences.device = '{backend}'
flex, scene = sys.modules['{module['__name__']}'], bpy.context.scene
start = flex.Flex.start
def late(self, *given):
    self.requests.write(struct.pack('<11I', flex.SCENE, *[9] * 10)), self.requests.flush()
    raise ValueError('Flex: the export')
scene.render.engine, scene.render.use_persistent_data, scene.flex_samples = 'FLEX', True, 1
scene.render.resolution_x = scene.render.resolution_y = 16
flex.Flex.start = late
code.InteractiveInterpreter(globals()).runsource('bpy.ops.render.render()')  # Its error printed, the script going on
flex.Flex.start = start
print('AGAIN', bpy.ops.render.render())
"""], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=120)
    assert again.returncode == 0 and "Flex: the export" in again.stdout and "AGAIN {'FINISHED'}" in again.stdout, (
        'render after an export that raised', backend, again.returncode, again.stdout[-300:])

# A viewport whose view the GPU has no memory for, here of more pixels than any holds, tells what it has and needs and
# stays without a renderer through updates until a probe finds the memory, then draws as a viewport anew
device, kept_samples, bpy.context.window.scene = preferences.device, scene.flex_samples, scene
# No launch past the eighth (NATIVE_AFTER), from which on a scene's own programs may take over, equal to rounding alone
scene.flex_samples = 8
depsgraph = bpy.context.evaluated_depsgraph_get()
for preferences.device in ('OPTIX', 'VULKAN'):
    context = types.SimpleNamespace(region=types.SimpleNamespace(width=60000, height=60000), region_data=
        types.SimpleNamespace(view_matrix=scene.camera.matrix_world.inverted(), window_matrix=scene.camera
        .calc_matrix_camera(depsgraph, x=SIZE, y=SIZE), view_perspective='CAMERA'),
        space_data=types.SimpleNamespace(camera=scene.camera, clip_end=1000))
    full = Viewport()
    with offscreen.bind(): full.view_update(context, depsgraph), full.view_draw(context, depsgraph)
    has, needs = float(full.info.split()[5]), float(full.info.split()[13])
    assert 0 < has < needs and needs >= round(60000 ** 2 * 16 / 2 ** 30, 2), ('full card', preferences.device,
        full.info)
    context.region, requests, revive = region, full.requests, lambda: flex.revive(lambda: full)
    assert revive() and full.probe.wait() and revive() and not hasattr(full, 'awaited'), 'awaits memory'
    view_of(full, depsgraph, context)
    assert full.requests is requests and full.visible is None, 'no renderer without memory'
    full.probe.wait()
    full.lacking = 1
    while revive(): full.probe.wait()
    assert full.awaited and numpy.array_equal(view_of(full, depsgraph, context), view_of(Viewport(), depsgraph,
        context)) and not full.info, ('started again', preferences.device)
preferences.device = device
# A render that lacks memory beside such viewports, as its renderer's last words say here, takes theirs: it ends as it does
# alone, their renderers gone, while they show their last picture; its job done, they start again, whatever it kept
def yielded():
    answer = flex.Flex.answer
    for preferences.device in ('OPTIX', 'VULKAN'):
        for kept, animation in ((False, False), (True, False), (False, True)):
            scene.render.use_persistent_data, scene.frame_start, scene.frame_end = kept, 1, 2
            def rendered():
                bpy.ops.render.render(scene=scene.name, animation=animation, write_still=True)
                return [numpy.array(bpy.data.images.load(path).pixels) for path in ([scene.render.frame_path(frame=k)
                    for k in (1, 2)] if animation else [scene.render.filepath])]
            alone, views = rendered(), [Viewport(), Viewport()]
            before, meanwhile = [view_of(view, bpy.context.evaluated_depsgraph_get()) for view in views], []
            def lacks(self, *given):
                flex.Flex.answer = seen
                return self.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6))
            def seen(self, *given):
                meanwhile.append([view.process.poll() is not None and numpy.array_equal(view_of(view,
                    bpy.context.evaluated_depsgraph_get()), last) for view, last in zip(views, before)])
                return answer(self, *given)
            flex.Flex.answer = lacks
            shown = rendered()
            flex.Flex.answer = answer
            assert numpy.array_equal(shown, alone), ('render beside viewports', preferences.device, kept, animation)
            assert meanwhile and numpy.all(meanwhile), ('viewports meanwhile', preferences.device, kept, animation)
            for view, last in zip(views, before):
                assert view.__dict__.pop('awaited', False) and numpy.array_equal(view_of(view,
                    bpy.context.evaluated_depsgraph_get()), last) and not view.info, ('viewport after the render',
                    preferences.device, kept, animation)
        # One whose renderer is killed as its scene is written says so over the view and draws again at the next change
        struck, writes = Viewport(), []
        pipe = struck.requests
        def written(parts):
            for part in parts: pipe.write(part)
            if not writes: struck.process.kill(), struck.process.wait()
            writes.append(True)
        struck.requests = types.SimpleNamespace(write=pipe.write, flush=pipe.flush, writelines=written)
        code.InteractiveInterpreter(dict(view_of=view_of, struck=struck, graph=bpy.context.evaluated_depsgraph_get()
            )).runsource('view_of(struck, graph)')  # Its error printed
        assert writes and 'killed' in struck.info, ('viewport killed', preferences.device, struck.info)
        assert numpy.array_equal(view_of(struck, bpy.context.evaluated_depsgraph_get()), before[0]) and not struck.info, (
            'viewport after its renderer was killed', preferences.device)
    scene.render.use_persistent_data = False
yielded()
scene.flex_samples = kept_samples
# A render of another scene that lacks memory, as its renderer's last words say here, takes that of the renderer a render
# before it kept idle, and draws as it does alone, as that scene's next one does; and one of an engine Blender freed has
# ended before the next renderer starts
def two_scenes():
    global scene
    kept, answer, spawn, ended, shown = scene, flex.Flex.answer, flex.Flex.spawn, [], bpy.context.window.scene
    both = [opened('two scenes ' + name, (sky,) * 3) for name, sky in (('first', 0.5), ('second', 0.25))]
    for one in both:
        one.camera = bpy.data.objects.new(one.name, bpy.data.cameras.new(one.name))
        one.flex_samples, one.flex_denoise = 8, False
        one.collection.objects.link(one.camera)
    def spawned(self):
        before = [process for engine, process in flex.renderers if not engine()]
        spawn(self)
        ended.append(all(process.poll() is not None for process in before))
    for preferences.device in ('OPTIX', 'VULKAN'):
        flex.Flex.spawn, alone = spawned, [render(one) for one in both]
        both[0].render.use_persistent_data = True
        render(both[0])
        idle = [process for engine, process in flex.renderers if engine() not in flex.viewports and
            process.poll() is None]  # Those the add-on ends first, not a viewport's that a row before left
        held = [engine() for engine, _ in flex.renderers]  # As Blender 5.3 ends a kept one once another scene renders
        def lacks(self, *given):
            flex.Flex.answer = answer
            return self.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6))
        flex.Flex.answer = lacks
        second, gone = render(both[1]), [process.poll() is not None for process in idle]
        assert idle and all(gone) and numpy.array_equal(second, alone[1]), ('idle renderer', preferences.device, gone)
        assert numpy.array_equal(render(both[0]), alone[0]), ('scene whose renderer ended', preferences.device)
        both[0].render.use_persistent_data = False
    assert all(ended), ('freed renderers ended first', ended)
    flex.Flex.spawn, scene, bpy.context.window.scene = spawn, kept, shown
two_scenes()
class Printed:  # What Blender prints meanwhile, as an engine's reports, whose method no class of an engine can replace
    def __enter__(self):
        sys.stdout.flush()
        self.file, self.kept = tempfile.TemporaryFile(), [os.dup(output) for output in (1, 2)]
        for output in (1, 2): os.dup2(self.file.fileno(), output)
        return self
    def __exit__(self, *_):
        sys.stdout.flush(), ctypes.CDLL(None).fflush(None)
        for output, kept in zip((1, 2), self.kept): os.dup2(kept, output), os.close(kept)
        self.file.seek(0)
        self.text = self.file.read().decode()

# A still whose denoiser lacks memory, as its renderer's last words say here, is saved as its samples but the last left
# it and says so, never traced again, a viewport beside it left its renderer; the next one of its engine is denoised
def undenoised():
    global scene
    kept, answer, preferences.device, shown = scene, flex.Flex.answer, 'OPTIX', bpy.context.window.scene
    scene, counts, sums = opened('undenoised', (0.2, 0.3, 0.4)), [], []
    scene.camera = add(bpy.data.cameras.new('undenoised'), (0, 0, 3))
    shape('undenoised', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.render.use_persistent_data = 8, True, True
    view = Viewport()
    view_of(view, bpy.context.evaluated_depsgraph_get())
    def lacks(self, *given):
        told = answer(self, *given)
        counts.append(self.count)
        if self.count == 8:
            self.count = 7  # As last answered
            return self.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6))
        sums.append(told[1][..., :3] / self.count)
        return told
    flex.Flex.answer = lacks
    with Printed() as said: code.InteractiveInterpreter(dict(render=render, made=(made := []))).runsource(
        'made.append(render())')
    flex.Flex.answer = answer
    assert counts == [1, 2, 4, 7, 8] and view.process.poll() is None, ('traced once', counts, said.text)
    assert made and numpy.allclose(made[0], sums[-1], rtol=2e-3) and 'without them, of 7 samples' in said.text, (
        'picture kept undenoised', said.text)
    assert not numpy.allclose(render(), made[0], rtol=2e-3), 'the next one denoised'
    scene.render.use_persistent_data, scene, preferences.device, bpy.context.window.scene = False, kept, device, shown
undenoised()
# So is a frame of an animation, each on its own, blurred by motion or, past the first, of the Reuse Samples alone: the
# second, whose denoiser lacks memory, keeps its samples but the last, the third is not denoised either, so that the
# film doesn't flicker between both, and the next job is; and so is a still blurred by motion
def undenoised_frames():
    global scene
    kept, answer, preferences.device, shown = scene, flex.Flex.answer, 'OPTIX', bpy.context.window.scene
    scene, asked = opened('undenoised frames', (0.2, 0.3, 0.4)), []
    scene.camera = add(bpy.data.cameras.new('undenoised camera'), (0, 0, 3))
    shape('undenoised plate', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    mover = bpy.data.objects['undenoised plate']
    for frame in (0, 4):
        mover.location.x = frame / 10
        mover.keyframe_insert('location', frame=frame)
    scene.frame_start, scene.frame_end, scene.flex_denoise = 1, 3, True
    scene.flex_samples, scene.flex_reuse_samples = 8, 6
    def lacks(self, width, height, configured, *given):
        before, (launched, sums) = self.count, answer(self, width, height, configured, *given)
        if not launched: return launched, sums
        if self.count == 1: asked.append((configured[5], [], []))
        _, counts, seen = asked[-1]
        counts.append(self.count)
        if len(asked) == failing and self.count == ends:
            self.count = before  # As last answered
            return self.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6))
        seen[:] = [sums[..., :3] / self.count]
        return launched, sums
    split, whole, blurred, reused = [1, 2, 4, 7, 8], [1, 2, 4, 8], [*range(1, 9)], [1, 2, 4, 5, 6]
    for way, failing, ends, due in (('frames', 2, 8, (split, split, whole)), ('reused', 2, 6, (split, reused, whole)),
            ('blurred', 2, 8, (blurred,) * 3), ('blurred still', 1, 8, (blurred,))):
        scene.flex_restir = scene.flex_reuse = way == 'reused'
        scene.render.use_motion_blur, film, asked[:] = 'blurred' in way, way != 'blurred still', []
        flex.Flex.answer = lacks
        with Printed() as said: code.InteractiveInterpreter(globals()).runsource(
            f'bpy.ops.render.render(scene=scene.name, animation={film}, write_still=True)')
        flex.Flex.answer = answer
        told = [frame[:2] for frame in asked]  # Whether denoised, and the samples answered
        print('UNDENOISED', way, told, flush=True)
        assert [counts for _, counts in told] == [*due], ('each frame traced once', way, told, said.text)
        assert [denoised for denoised, _ in told] == [1, 1, 0][:len(due)], ('denoised', way, told)
        assert said.text.count('without them, of ') == 1 and 'Error' not in said.text, ('told once', way, said.text)
        for k, (_, _, seen) in enumerate(asked):
            path = scene.render.frame_path(frame=k + 1) if film else scene.render.filepath
            image = bpy.data.images.load(path, check_existing=False)
            assert numpy.allclose(numpy.array(image.pixels).reshape(SIZE, SIZE, 4)[..., :3], seen[0], rtol=2e-3), (
                'frame kept', way, k + 1)
        assert not flex.undenoised, ('the next job denoised', way)
    scene, preferences.device, bpy.context.window.scene = kept, device, shown
undenoised_frames()
# Where other programs hold the card but for less than the stacks of a first launch, a render says what it needs, before
# a launch the driver would end, and the next one, the card free again, draws as before; beside a viewport, which yields
# its own, it draws at once. What they hold is told to the renderer alone (FLEX_HELD), none of it taken
def filled():
    kept_samples, scene.flex_samples = scene.flex_samples, 8  # No launch past NATIVE_AFTER (equal to rounding alone)
    preferences.device = 'OPTIX'
    def rendered():
        bpy.ops.render.render(scene=scene.name, write_still=True)
        return numpy.array(bpy.data.images.load(scene.render.filepath).pixels)
    def spared(spare):  # All of the card but so many MiB counted as held
        free = subprocess.run(('python3', '-c', """if True:
            import ctypes
            cuda, context, free, total = ctypes.CDLL('libcuda.so.1'), *(ctypes.c_size_t() for _ in range(3))
            assert not any((cuda.cuInit(0), cuda.cuCtxCreate_v2(ctypes.byref(context), 0, 0), cuda.cuMemGetInfo_v2(
                ctypes.byref(free), ctypes.byref(total))))
            print(free.value >> 20)"""), stdout=subprocess.PIPE, check=True).stdout
        os.environ['FLEX_HELD'] = str(max(int(free) - spare, 0))
    alone = rendered()
    for spare in range(2000, 0, -150):  # Until the stacks no longer fit
        spared(spare)
        with Printed() as said: code.InteractiveInterpreter(dict(rendered=rendered)).runsource('rendered()')
        if 'Error' in said.text: break
    print('CARD FILLED', spare, said.text[-300:], flush=True)
    assert 'this scene needs at least' in said.text and 'failed (' not in said.text, ('render on a full card', spare,
        said.text)
    del os.environ['FLEX_HELD']
    assert numpy.array_equal(rendered(), alone), 'render on the card freed'
    view = Viewport()
    before = view_of(view, bpy.context.evaluated_depsgraph_get())
    spared(spare)
    with Printed() as said: beside = rendered()
    print('CARD FILLED beside a viewport', said.text[-300:], flush=True)
    assert numpy.array_equal(beside, alone) and 'failed (' not in said.text, ('render beside a viewport on a full card',
        said.text)
    del os.environ['FLEX_HELD']
    assert numpy.array_equal(view_of(view, bpy.context.evaluated_depsgraph_get()), before), 'viewport after it'
    scene.flex_samples = kept_samples
filled()
# A scene of several kinds of launches, its lights, ReSTIR's passes and their queued shifts, starts on a
# card with little more free than it needs, whose stacks are taken once for all kinds: counted for each once more, a reef
# of 20 GB was refused on a card of 24
def held_kinds():
    global scene
    shown = bpy.context.window.scene
    kept, device, scene, preferences.device = scene, preferences.device, opened('held kinds', (0.2, 0.3, 0.4)), 'OPTIX'
    scene.flex_samples, scene.flex_restir, scene.flex_denoise = 1, True, False
    scene.camera = add(bpy.data.cameras.new('held kinds'), (0, 0, 3))
    shape('held floor', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0))
    glass = shape('held glass', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=0.4),
        (0, 0, 0.6))
    for name, value in (('Weight', 1), ('Dispersion Scale', 1), ('Dispersion Abbe Number', 20)):
        glass.inputs['Transmission ' + name].default_value = value
    glow = shape('held lamp', lambda bm: bmesh.ops.create_grid(bm, size=0.2), (1, 0, 2)).inputs
    glow['Emission Color'].default_value, glow['Emission Strength'].default_value = (1, 1, 1, 1), 5
    ask = lambda what: subprocess.run(('nvidia-smi', '--query-' + what, '--format=csv,noheader,nounits'),
        stdout=subprocess.PIPE, check=True).stdout.decode().split('\n')
    held, answer = [], flex.Flex.answer
    def told(self, *args):  # What the renderer holds of the card, its stacks among it
        answered = answer(self, *args)
        held.append(max((int(row.split(',')[1]) for row in ask('compute-apps=pid,used_memory') if row and
            int(row.split(',')[0]) == self.process.pid), default=0))
        return answered
    def others():  # What all but this Blender's renderers take of it
        own = subprocess.run(('pgrep', '-P', str(os.getpid())), stdout=subprocess.PIPE).stdout.decode().split()
        return int(ask('gpu=memory.used')[0]) - sum(int(row.split(',')[1]) for row in ask(
            'compute-apps=pid,used_memory') if row and row.split(',')[0] in own)
    flex.Flex.answer = told
    alone, need = render(), max(held)
    print('CARD several kinds need', need, flush=True)
    assert need > 500, ('the renderer not found on the card', held)
    for _ in range(20):  # Until the card's other programs took as much after it as before, which counts as well
        beside = others()
        os.environ['FLEX_HELD'] = str(max(int(ask('gpu=memory.free')[0]) - need - 128, 0))
        with Printed() as said: code.InteractiveInterpreter(dict(render=render, made=(made := []))).runsource(
            'made.append(render())')
        if abs(others() - beside) < 32: break
    assert made and numpy.array_equal(made[0], alone), ('several kinds of launches on a card just large enough', need,
        said.text)
    del os.environ['FLEX_HELD']
    flex.Flex.answer, scene, preferences.device, bpy.context.window.scene = answer, kept, device, shown
held_kinds()
preferences.device = device
# So does one whose launch failed with little free, as OptiX's first takes its stacks, or less than those it told; not
# one of another error or with much free, which starts at the next update, its memory named for a launch alone
context.region = region
for preferences.device, (error, free, asked, lacks, named) in ((d, row) for d in starting('a launch that failed')
        for row in ((719, 1024, 0, True, True), (719, 20480, 0, False, True), (719, 9216, 9688, True, True),
        (719, 9216, 4096, False, True), (7200, 1024, 0, False, False))):
    told = Viewport()
    flex.viewports.add(told)  # As its first update does, which Blender gives each before its first view
    Answered(told, lambda *_: told.stopped(struct.pack('<i3f', error, 22528, free, asked)))  # Its last words
    told.view_draw(context, depsgraph)
    assert told.visible is None and bool(told.lacking) == lacks and ('GiB' in told.info) == named, (
        preferences.device, error, told.info)
preferences.device = device
# One whose card stopped answering on Vulkan says so and names OptiX, which the same error on OptiX itself doesn't
for hung in starting('stopped answering'):
    told = Viewport()
    told.device = hung
    Answered(told, lambda *_: told.stopped(struct.pack('<i3f', 7050, 22528, 20480, 0)))
    told.view_draw(context, depsgraph)
    assert ('stopped answering' in told.info and 'choose OptiX' in told.info) == (hung == 'VULKAN'), (hung, told.info)
# One that lacks memory tries the scene again once edited to take other memory, by an object's geometry or one gone or
# hidden, not once an object moved, was selected, which tells the scene alone, or colored, which tells its geometry
def lacking():
    extra = bpy.data.objects.new('lacked', bpy.data.meshes.new('lacked'))
    scene.collection.objects.link(extra)
    for target, flags, tries in ((scene, {}, False), (extra, {}, False), (extra, {'is_updated_geometry': True}, False),
            (extra.data, {'is_updated_geometry': True}, True), ('hidden', {}, True), ('gone', {}, True)):
        told, started = Viewport(), []
        flex.viewports.add(told)  # As its first update does
        Answered(told, lambda *_: told.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6)))
        told.spawn = lambda: started.append(True)
        told.view_draw(context, bpy.context.evaluated_depsgraph_get())
        if target == 'hidden': extra.hide_viewport = True
        if target == 'gone': bpy.data.objects.remove(extra)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        told.view_update(context, updated(depsgraph, scene if isinstance(target, str) else target, **{
            'is_updated_transform': False, **flags}))
        flex.revive(lambda: told)
        assert hasattr(told, 'awaited') == tries and not started, ('tries again', target, flags)
        if tries: told.view_update(context, depsgraph)
        assert bool(started) == tries and bool(told.info) != tries, ('a renderer for the edited scene', target)
        if target == 'hidden': extra.hide_viewport = False
lacking()

# An animation reads a volume's grid at every frame past its first: lattice() leaves every view layer's objects read, as
# Blender crashes copying a scene whose are not, so in a Blender of its own, by an engine that reads the grid alone
animated = subprocess.run([bpy.app.binary_path, '-b', '--factory-startup', '--python-exit-code', '1', '--python-expr',
    f"""
import bpy, sys, addon_utils
addon_utils.enable('{module['__name__']}')
class Reading(bpy.types.RenderEngine):
    bl_idname = bl_label = 'READING'
    def render(self, depsgraph):
        lattice = sys.modules['{module['__name__']}'].lattice
        for ob in depsgraph.objects:
            if ob.type == 'VOLUME': print('READ', lattice(ob, 'density')['x'].size > 1)
        self.end_result(self.begin_result(0, 0, 8, 8))
bpy.utils.register_class(Reading)
tree = bpy.data.node_groups.new('cube', 'GeometryNodeTree')
tree.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
tree.links.new(tree.nodes.new('GeometryNodeVolumeCube').outputs[0], tree.nodes.new('NodeGroupOutput').inputs[0])
cube, scene = bpy.data.objects.new('cube', bpy.data.volumes.new('cube')), bpy.context.scene
scene.collection.objects.link(cube)
cube.modifiers.new('cube', 'NODES').node_group = tree
scene.render.engine, scene.render.filepath, scene.frame_end = 'READING', bpy.app.tempdir, 3
scene.render.resolution_x = scene.render.resolution_y = 8
bpy.ops.render.render(animation=True)
"""], capture_output=True, text=True)
assert not animated.returncode and animated.stdout.count('READ True') == 3, ('grid read in an animation',
    animated.returncode, animated.stdout[-2000:], animated.stderr[-2000:])
# A black body's color, of luminance 1 in scene linear, lies on the Planckian locus within 3e-4 in xy, as Kim et al.
# 2002 fit it, from 4000 K to past 12000 K: a Blackbody node seen on an emitter of strength 1, its table filtered as
# each backend filters it
shown = bpy.context.window.scene
body = opened('black body')
body.world.node_tree.nodes['Background'].inputs['Color'].default_value, body.flex_samples = (0, 0, 0, 1), 4
body.camera = add(bpy.data.cameras.new('black body'), (0, 0, 0), into=body)
body.camera.location.z, body.camera.data.type, body.camera.data.ortho_scale = 2, 'ORTHO', 1  # Filled by the emitter
glowing = bpy.data.meshes.new('black body')
bm = bmesh.new()
bmesh.ops.create_grid(bm, size=2)
bm.to_mesh(glowing)
glowing.materials.append(hot := bpy.data.materials.new('black body'))
emitting, heated = (hot.node_tree.nodes.new(kind) for kind in ('ShaderNodeEmission', 'ShaderNodeBlackbody'))
hot.node_tree.links.new(heated.outputs[0], emitting.inputs['Color'])
hot.node_tree.links.new(emitting.outputs[0], hot.node_tree.nodes['Material Output'].inputs['Surface'])
body.collection.objects.link(portal := bpy.data.objects.new('black body', glowing))
def planckian(temperature):  # The Planckian locus's xy, as Kim et al. 2002 fit it from 4000 K
    kim = -3.0258469e9 / temperature ** 3 + 2.1070379e6 / temperature ** 2 + 0.2226347e3 / temperature + 0.240390
    return kim, 3.0817580 * kim ** 3 - 5.87338670 * kim ** 2 + 3.75112997 * kim - 0.37001483
for temperature in (4000, 6500, 20000):
    heated.inputs['Temperature'].default_value = temperature
    locus = *planckian(temperature), 1
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(body)
        xyz = numpy.array(Color(seen.mean((0, 1))).from_scene_linear_to_xyz_d65())
        assert numpy.allclose((*xyz[:2] / xyz.sum(), xyz[1]), locus, atol=3e-4), ('black body', temperature,
            preferences.device, xyz)
preferences.device = device
# An Environment Texture without a vector reads along its position from the world's origin, as in the world along the
# ray: an emitter at (-2, -2, 2.83) seen straight down reads the texel at u 0.875, v 0.75 of a 4 x 2 image, where its
# generated point, a direction of the +x+y+z octant, read u 0.25 to 0.5
body.camera.location = -2, -2, 4.83
portal.location = -2, -2, 2.83
texels = numpy.array([(k / 8, 1 - k / 8, (k % 3) / 2, 1) for k in range(8)], 'f')
(sky := bpy.data.images.new('sky texels', 4, 2, float_buffer=True)).pixels.foreach_set(texels.ravel())
looked = hot.node_tree.nodes.new('ShaderNodeTexEnvironment')
looked.image, looked.interpolation = sky, 'Closest'
hot.node_tree.links.new(looked.outputs[0], emitting.inputs['Color'])
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(body).mean((0, 1))
    assert numpy.allclose(seen, texels[4 + 3, :3], atol=1e-3), ('environment by position', preferences.device, seen)
preferences.device = device
# A light emitting from its back alone, as a window mixing a transparent front by Backfacing, is sampled by its back's
# power: a Lambert floor of albedo 0.8 a unit below a square of half 0.1 emitting 10 blue downward, seen straight down
# through it, reads 0.8 * 10 F within a tenth, F the square's form factor at the floor (Hottel), at 16 samples its
# pixels spread under 0.45 of their mean beside a red square of its power, which shares the light samples with it (main
# 02f9398, counting the back at a thousandth of its power, 0.63)
def backlit():  # The scene: its squares, each a material of its nodes and links without a shader
    lit = opened('back light')
    lit.world.node_tree.nodes['Background'].inputs['Color'].default_value, lit.flex_samples = (0, 0, 0, 1), 16
    lit.camera = bpy.data.objects.new('back light', bpy.data.cameras.new('back light'))
    lit.collection.objects.link(lit.camera)
    lit.camera.location.z, lit.camera.data.type, lit.camera.data.ortho_scale = 2, 'ORTHO', 0.04
    def square(name, half, z):
        bm, mesh = bmesh.new(), bpy.data.meshes.new(name)
        bmesh.ops.create_grid(bm, size=half)
        bm.to_mesh(mesh)
        lit.collection.objects.link(placed := bpy.data.objects.new(name, mesh))
        placed.location.z, made = z, bpy.data.materials.new(name)
        mesh.materials.append(made)
        made.node_tree.nodes.remove(made.node_tree.nodes['Principled BSDF'])
        return made.node_tree.nodes, made.node_tree.links, made.node_tree.nodes['Material Output'].inputs['Surface']
    nodes, links, out = square('back floor', 5, 0)
    links.new((floor := nodes.new('ShaderNodeBsdfDiffuse')).outputs[0], out)
    floor.inputs['Color'].default_value = (0.8, 0.8, 0.8, 1)
    nodes, links, out = square('back light', 0.1, 1)  # Its back emits, its front passes light
    links.new((sides := nodes.new('ShaderNodeMixShader')).outputs[0], out)
    links.new(nodes.new('ShaderNodeNewGeometry').outputs['Backfacing'], sides.inputs[0])
    links.new(nodes.new('ShaderNodeBsdfTransparent').outputs[0], sides.inputs[1])
    links.new((glow := nodes.new('ShaderNodeEmission')).outputs[0], sides.inputs[2])
    glow.inputs['Color'].default_value, glow.inputs['Strength'].default_value = (0, 0, 1, 1), 10
    nodes, links, out = square('back decoy', 0.1, 1)  # Beside it, a red emitter of its power facing down
    links.new((decoy := nodes.new('ShaderNodeEmission')).outputs[0], out)
    decoy.inputs['Color'].default_value, decoy.inputs['Strength'].default_value = (1, 0, 0, 1), 10
    bpy.data.objects['back decoy'].location.x, bpy.data.objects['back decoy'].rotation_euler.x = 0.6, math.pi
    return lit
backlight, form = backlit(), 4 / (2 * math.pi) * 2 * 0.1 / math.sqrt(1.01) * math.atan(0.1 / math.sqrt(1.01))
for preferences.device in ('OPTIX', 'VULKAN'):
    blue = render(backlight)[..., 2]
    assert abs(blue.mean() / (8 * form) - 1) < 0.1 and blue.std() < 0.45 * blue.mean(), ('back light',
        preferences.device, blue.mean() / (8 * form), blue.std() / blue.mean())
preferences.device = device
bpy.context.window.scene = shown
# A Principled Volume's blackbody emits per unit length that color times a black body's radiance at its temperature,
# its exitance 5.670374419e-8 T^4 over PI, by its intensity at Blender's unit scale of 1e-6: at intensity 2 and 1500 K
# 0.18275 times that color; at 0 K nothing, never negative
radiant = bpy.data.materials.new('blackbody').node_tree
radiator = radiant.nodes.new('ShaderNodeVolumePrincipled')
radiant.links.new(radiator.outputs[0], radiant.nodes['Material Output'].inputs['Volume'])
radiator.inputs['Blackbody Intensity'].default_value = 2
for temperature in (1500, 0):
    radiator.inputs['Temperature'].default_value = temperature
    flex.SIDE['volume'] = True
    glow = flex.fold(flex.resolve(radiant.nodes['Material Output'].inputs['Volume']))[4]
    flex.SIDE['volume'] = False
    radiance = 2 * 5.670374419e-8 * temperature ** 4 * 1e-6 / math.pi
    assert not numpy.any(glow) if not radiance else glow[0] == 'MULTIPLY' and repr(glow[1]) == repr(flex.fold(
        flex.blackbody(temperature, radiator))) and numpy.allclose(glow[2], radiance, rtol=1e-6, atol=0), (
        'blackbody radiance', temperature, glow, radiance)
# A volume emitting 0.5 per unit length, unscaled by its density, absorbing by the density 2 z over its
# generated points or by 1, seen straight down against a black world, glows by the integral of its emission times its
# transmittance along its depth of 2: 0.3200 and 0.4323, where its emission dropped would leave it black
glow = new('emitting volume', sky=(0, 0, 0))
glow.collection.objects.link(cube := bpy.data.objects.new('emitting volume', mesh.copy()))
cube.data.materials[0] = glowing = mesh.materials[0].copy()
emitter = glowing.node_tree.nodes['Principled Volume']
emitter.inputs['Emission Strength'].default_value, emitter.inputs['Emission Color'].default_value = 0.5, (1, 1, 1, 1)
glow.camera = fog.camera
glow.collection.objects.link(fog.camera)
depth = numpy.linspace(0, 2, 200001)
for optical, density in ((2 * depth - depth * depth / 2, None), (depth, 1)):
    if density: glowing.node_tree.links.remove(emitter.inputs['Density'].links[0])
    if density: emitter.inputs['Density'].default_value = density
    expected = numpy.trapezoid(0.5 * numpy.exp(-optical), depth)
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(glow).mean()
        assert abs(seen / expected - 1) < 0.01, ('emitting volume', density, preferences.device, seen, expected)
preferences.device = device
# A camera inside the emitting volume, now of density 1, at its center seeing straight down from its near plane at depth
# 0.01: glows by 0.5 (1 - exp(-0.99)) on its way out, where its own medium's emission dropped would leave it black
lit = new('emitting inside', sky=(0, 0, 0))
lit.collection.objects.link(bpy.data.objects.new('emitting inside', cube.data))
lit.camera = inside.camera
lit.collection.objects.link(inside.camera)
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(lit).mean()
    assert abs(seen / (0.5 * (1 - math.exp(-0.99))) - 1) < 0.01, ('camera inside an emitting volume',
        preferences.device, seen)
preferences.device = device
# The same at 4 paths a sample, ReSTIR on and off: each path's glow at its share, no reservoir stored without ReSTIR
lit.flex_paths = 4
for lit.flex_restir in (True, False):
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(lit).mean()
        assert abs(seen / (0.5 * (1 - math.exp(-0.99))) - 1) < 0.01, ('camera inside an emitting volume at 4 paths',
            lit.flex_restir, preferences.device, seen)
preferences.device = device
# The absorber of density read from an image of straight alpha, its alpha unread: its colors associated, 0.5 and 0.75
# of white and of three quarters at alphas 0.5 and 1 across x, under its straight colors' bound of 1, seen through its
# depth of 2 at 1024 samples against a white sky again, the floor and sun gone, its halves passing exp(-1) and
# exp(-1.5), within 0.7% over 4 seeds
fog.world.node_tree.nodes['Background'].inputs['Color'].default_value = (1, 1, 1, 1)
for gone in (ob, sun): fog.collection.objects.unlink(gone)
nodes, links = mesh.materials[0].node_tree.nodes, mesh.materials[0].node_tree.links  # The absorber's again
straight = bpy.data.images.new('straight', 2, 1, alpha=True, float_buffer=True)
straight.pixels.foreach_set((1, 1, 1, 0.5, 0.75, 0.75, 0.75, 1))
fog.flex_samples = 1024
reader = nodes.new('ShaderNodeTexImage')
reader.image, reader.interpolation, straight.alpha_mode = straight, 'Closest', 'STRAIGHT'
links.new(nodes['Texture Coordinate'].outputs['Generated'], reader.inputs['Vector'])
links.new(reader.outputs['Color'], absorber.inputs['Density'])
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(fog).mean((0, 2))
    halves = seen[:SIZE // 2].mean(), seen[SIZE // 2:].mean()
    assert numpy.allclose(halves, numpy.exp((-1, -1.5)), rtol=0.02), ('straight image in a volume', preferences.device,
        halves)
preferences.device = device

# White furnace: a white metal sphere of roughness 0.5 under a sky of one takes no light, however often that bounces off
# its facets, so the pixels it covers hold 1
for ob in scene.objects: ob.hide_render = ob != scene.camera
scene.render.engine, scene.flex_restir, scene.flex_samples = 'FLEX', False, 64
scene.render.use_border = False  # Whole, also where its rows run alone
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (1, 1, 1, 1)
scene.camera.location, scene.camera.rotation_euler, scene.camera.data.angle = (0, 0, 3), (0, 0, 0), 0.8
furnace = shape('furnace', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1), (0, 0, 0))
bpy.data.meshes['furnace'].shade_smooth()
furnace.inputs['Base Color'].default_value, furnace.inputs['Metallic'].default_value = (1, 1, 1, 1), 1
furnace.inputs['Roughness'].default_value = 0.5
disk = render().mean(2)
corner = numpy.linspace(-1, 1, SIZE + 1) * math.tan(0.4)  # Pixel corners' rays, as the camera's angle spreads them
x, y = numpy.meshgrid(corner, corner)
inside = 9 * (x * x + y * y) < 0.9801 * (1 + x * x + y * y)  # Within 0.99 of the center, inside the mesh's silhouette
covered = inside[:-1, :-1] & inside[1:, :-1] & inside[:-1, 1:] & inside[1:, 1:]
assert abs(disk[covered].mean() - 1) < 0.003, ('rough metal furnace', disk[covered].mean())

# End-to-end parity test, run by make test: renders a scene of textures, among them one mirrored and interpolated at
# negative coordinates, node programs, an emitter, a point light, glossy metal, glass and a volume under a sky with Flex
# on OptiX and on Vulkan, with ReSTIR and without, and compares the images, which trace the same random numbers.
scene = new('parity')

scene.camera = add(bpy.data.cameras.new('camera'), (0, -3, 2), (math.radians(60), 0, 0))
add(bpy.data.lights.new('light', 'POINT'), (1, -1, 3)).data.energy = 500
floor = shape('floor', lambda bm: bmesh.ops.create_grid(bm, size=2, calc_uvs=True), (0, 0, 0))
image = floor.id_data.nodes.new('ShaderNodeTexImage')
image.image = bpy.data.images.new('checker', 4, 4)
image.image.pixels.foreach_set([c for i in range(16) for c in ((0.9, 0.9, 0.9, 1) if (i + i // 4) % 2 else
    (0.2, 0.3, 0.1, 1))])
image.interpolation = 'Closest'
floor.id_data.links.new(image.outputs['Color'], floor.inputs['Base Color'])
mirrored = floor.id_data.nodes.new('ShaderNodeTexImage')  # At negative UVs, between texels, of a width no power of two
mirrored.image = bpy.data.images.new('mirrored', 3, 3)
mirrored.image.pixels.foreach_set([c for i in range(9) for c in (*(0.1 + 0.1 * i,) * 3, 1)])
mirrored.interpolation, mirrored.extension = 'Linear', 'MIRROR'
negative = floor.id_data.nodes.new('ShaderNodeVectorMath')
negative.operation, negative.inputs['Scale'].default_value = 'SCALE', -3
floor.id_data.links.new(floor.id_data.nodes.new('ShaderNodeTexCoord').outputs['UV'], negative.inputs[0])
floor.id_data.links.new(negative.outputs[0], mirrored.inputs['Vector'])
floor.id_data.links.new(mirrored.outputs['Color'], floor.inputs['Roughness'])
metal = shape('metal', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=0.5,
    calc_uvs=True), (-0.8, 0, 0.5))
metal.inputs['Metallic'].default_value, metal.inputs['Roughness'].default_value = 1, 0.1
noise = metal.id_data.nodes.new('ShaderNodeTexNoise')
metal.id_data.links.new(noise.outputs['Color'], metal.inputs['Base Color'])
glass = shape('glass', lambda bm: bmesh.ops.create_cube(bm, size=0.8, calc_uvs=True), (0.8, 0, 0.4),
    (0, 0, math.radians(30)))
glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0
glass.inputs['IOR'].default_value = 1.45
absorption = glass.id_data.nodes.new('ShaderNodeVolumeAbsorption')
absorption.inputs['Color'].default_value, absorption.inputs['Density'].default_value = (0.8, 0.4, 0.2, 1), 2
glass.id_data.links.new(absorption.outputs[0], glass.id_data.nodes['Material Output'].inputs['Volume'])
emitter = shape('emitter', lambda bm: bmesh.ops.create_grid(bm, size=0.3, calc_uvs=True), (0, 1, 1),
    (math.radians(90), 0, 0))
emitter.inputs['Emission Strength'].default_value = 5
voronoi = emitter.id_data.nodes.new('ShaderNodeTexVoronoi')
emitter.id_data.links.new(voronoi.outputs['Color'], emitter.inputs['Emission Color'])

engine = bpy.types.RenderEngine.bl_rna_get_subclass_py('FLEX')
preferences = bpy.context.preferences.addons[engine.__module__].preferences
blocks = lambda pixels: pixels.reshape(8, 8, 8, 8, 3).mean((1, 3))  # Of 8 x 8 pixels

def render_on(device):
    preferences.device = device
    return render()

for restir in (False, True):
    scene.flex_restir = restir
    optix, vulkan = render_on('OPTIX'), render_on('VULKAN')
    assert numpy.isfinite(optix).all() and numpy.isfinite(vulkan).all(), f'finite {restir}'
    assert numpy.isclose(vulkan.mean(), optix.mean(), rtol=0.01), f'mean {restir}: {vulkan.mean()} vs {optix.mean()}'
    # Reuse spreads the backends' last bits of difference over the neighborhoods it resamples, so their blocks differ as
    # its noise does, which their means average out
    rtol, atol = (0.1, 0.02) if restir else (0.05, 0.01)
    assert numpy.allclose(blocks(vulkan), blocks(optix), rtol=rtol, atol=atol), \
        f'blocks {restir}: {numpy.abs(blocks(vulkan) - blocks(optix)).max()}'

# Motion blur: a square of emission 1 and side 0.4 that crosses 0.8 of a black view within the shutter, as its object,
# its vertices or the camera moves, shows in each column the share of the shutter it covers that for, whichever part
# of the frame the shutter opens over, on both backends, with and without ReSTIR; past a marker switching to another
# camera, of the shutter's part on its side. A render ends back at its frame, a cancelled one too; and where nothing
# follows the time it is the same to the bit as without
shown, scene = bpy.context.window.scene, opened('blur', sky=(0, 0, 0))  # The window's, whose frame a render takes
scene.frame_set(10)
scene.flex_samples, scene.flex_denoise, scene.render.use_motion_blur = 256, False, True
scene.render.motion_blur_shutter = 0.5
scene.camera = add(bpy.data.cameras.new('blurring'), (0, 0, 2))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 2
square = shape('blur', lambda bm: bmesh.ops.create_grid(bm, size=0.2), (0, 0, 0))
for name, value in (('Base Color', (0, 0, 0, 1)), ('Specular IOR Level', 0), ('Emission Color', (1, 1, 1, 1)),
        ('Emission Strength', 1)): square.inputs[name].default_value = value
ob = bpy.data.objects['blur']
ob.shape_key_add(name='Basis')
key = ob.shape_key_add(name='aside')
key.value = 0  # Blender's new one is 1
for point in key.data: point.co.x += 0.8
def driven(owner, path, at, *index):  # The value of owner over the frames, none without
    if owner.animation_data and owner.animation_data.drivers: owner.driver_remove(path, *index)
    if at: owner.driver_add(path, *index).driver.expression = at
columns = (numpy.arange(SIZE) + 0.5) / SIZE * 2 - 1
def cut(at):  # The frame a marker switches at from a camera seeing nothing, none without
    scene.timeline_markers.clear()
    for frame, camera in ((1, away), (at, scene.camera)) if at else ():
        scene.timeline_markers.new(str(frame), frame=frame).camera = camera
away = add(bpy.data.cameras.new('away'), (0, 0, -9))
for backend, restir, position, mover, at in (*((backend, restir, 'CENTER', 'object', None) for backend in ('OPTIX',
        'VULKAN') for restir in (False, True)), *((backend, True, *rest) for backend in ('OPTIX', 'VULKAN') for rest in ((
        'START', 'vertices', None), ('END', 'camera', None), ('CENTER', 'object', 10)))):
    preferences.device, scene.flex_restir, scene.render.motion_blur_position = backend, restir, position
    driven(ob, 'location', '(frame - 10) * 1.6' if mover == 'object' else '', 0)
    driven(key.id_data, 'key_blocks["aside"].value', '(frame - 10) * 2' if mover == 'vertices' else '')
    driven(scene.camera, 'location', '(10 - frame) * 1.6' if mover == 'camera' else '', 0)
    cut(at)
    low, high = (0, 0.4) if at else {'CENTER': (-0.4, 0.4), 'START': (0, 0.8), 'END': (-0.8, 0)}[position]
    due = numpy.clip(numpy.minimum(columns + 0.2, high) - numpy.maximum(columns - 0.2, low), 0, None) / (high - low)
    seen = render()[SIZE // 2 - 2:SIZE // 2 + 2].mean((0, 2))
    print('MOTION BLUR', backend, restir, position, mover, at, numpy.abs(seen - due).max(), seen.sum() / due.sum(),
        flush=True)
    assert numpy.abs(seen - due).max() < 0.05 and numpy.isclose(seen.sum(), due.sum(), rtol=0.01), ('motion blur',
        backend, restir, position, mover, at, seen, due)
    assert (scene.frame_current, scene.frame_subframe) == (10, 0), 'motion blur leaves the frame'
calls = iter((False, False, False))
module['Flex'].test_break = lambda self: next(calls, True)
render()
del module['Flex'].test_break
assert not next(calls, None) and (scene.frame_current, scene.frame_subframe) == (10, 0), 'cancelled motion blur'
driven(ob, 'location', '', 0)
add(bpy.data.lights.new('blurring', 'SUN'), (0, 0, 1)).data.energy, scene.camera.location.x = 2, 0
square.inputs['Base Color'].default_value = (0.5, 0.5, 0.5, 1)
scene.flex_restir = False  # Each sample alone, so that moments change none
here = starting('motion blur of a still scene', 'no motion blur of')
still = [render() for preferences.device in here]
scene.render.use_motion_blur = False
assert min(seen.max() for seen in still) > 0 and numpy.array_equal(still, [render() for preferences.device in
    here]), 'motion blur of a still scene'
scene.render.use_motion_blur = True
shape('offside', lambda bm: bmesh.ops.create_grid(bm, size=0.2), (0, 9, 0))
driven(bpy.data.objects['offside'], 'location', 'frame', 0)  # Out of view, beside an object and a camera without blur
for own in ob, scene.camera:
    driven(own, 'location', '(frame - 10) * 1.6', 0)
    own.cycles.use_motion_blur = False
    assert numpy.allclose(still, [render() for preferences.device in here], atol=2e-3), (
        'no motion blur of', own.name)
# Each moment pipes what moved alone, all of them less than a fifth of what the scene itself takes, beside a floor
# of 20,000 triangles that stands: a cube that moves, one that bends by a shape key, one within the world's fog, and a
# spot light, whose program holds its axis; the floor itself, moved as it is, by its transform alone; and the picture is to the bit the one with the whole scene piped each time
def piped_moments():
    global scene
    scene = opened('piped moments', (0.2, 0.2, 0.2))
    scene.frame_set(10)
    scene.camera = add(bpy.data.cameras.new('piped moments'), (0, -5, 3), (1.1, 0, 0))
    # No launch past the eighth (NATIVE_AFTER), from which on a scene's own programs may take over, equal to rounding alone
    scene.flex_samples, scene.flex_denoise = 8, False
    scene.render.use_motion_blur, scene.render.motion_blur_shutter = True, 1
    shape('piped floor', lambda bm: bmesh.ops.create_grid(bm, x_segments=100, y_segments=100, size=4), (0, 0, 0))
    shape('piped cube', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 0.8))
    cube, spot = bpy.data.objects['piped cube'], add(bpy.data.lights.new('piped spot', 'SPOT'), (1, 0, 4))
    spot.data.energy = 300
    cube.shape_key_add(name='Basis')
    key = cube.shape_key_add(name='aside')
    key.data[0].co.x += 0.8
    links, fog = scene.world.node_tree.links, scene.world.node_tree.nodes.new('ShaderNodeVolumeScatter')
    fog.inputs['Density'].default_value = 0.05
    spawn, start, sent = flex.Flex.spawn, flex.Flex.start, []
    def counting(self):
        spawn(self)
        pipe = self.requests
        size = lambda data: memoryview(data).nbytes
        self.requests = types.SimpleNamespace(flush=pipe.flush, close=pipe.close, write=lambda data: (sent.append(size(
            data)), pipe.write(data)), writelines=lambda parts: [(sent.append(size(part)), pipe.write(part)) for part in
            parts])
    def anew(self, *given, **options):  # Each moment's scene whole, as if none had been piped
        self.visible = None
        return start(self, *given, **options)
    flex.Flex.spawn = counting
    for preferences.device in ('OPTIX', 'VULKAN'):
        for case, owner, path, moves in (('object', cube, 'location', (0.4, 0)), ('vertices', cube.data.shape_keys,
                'key_blocks["aside"].value', (0.5,)), ('fog', cube, 'location', (0.4, 0)), ('spot', spot, 'location',
                (0.4, 0)), ('spot turning', spot, 'rotation_euler', (0.2, 0)), ('floor', bpy.data.objects['piped floor'],
                'location', (0.1, 2))):
            driven(owner, path, f'(frame - 10) * {moves[0]} + 0.5', *moves[1:])
            if case == 'fog': links.new(fog.outputs[0], scene.world.node_tree.nodes['World Output'].inputs['Volume'])
            sent.clear()
            once = render()
            moments = sum(sent)
            flex.Flex.start = anew
            sent.clear()
            whole = render()
            flex.Flex.start = start
            print('PIPED MOMENTS', preferences.device, case, moments, sum(sent), numpy.abs(once - whole).max(), flush=True)
            assert moments < 1.2 * sum(sent) / 9, ('bytes piped', preferences.device, case, moments, sum(sent))
            assert numpy.array_equal(once, whole), ('moments piped', preferences.device, case, once - whole)
            driven(owner, path, '', *moves[1:])
            for link in fog.outputs[0].links: links.remove(link)
    flex.Flex.spawn = spawn
piped_moments()
# A shutter of 0, which Blender allows, blurs nothing: no moments, and the export as without motion blur, wherever the
# shutter opens, as an object and the camera move; one above it samples them
def shut():
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened('shut shutter')
    scene.camera = add(bpy.data.cameras.new('shut shutter'), (0, 0, 5))
    shape('shut shutter', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 0))
    for own in bpy.data.objects['shut shutter'], scene.camera: driven(own, 'location', 'frame * 0.4', 0)
    scene.frame_set(10)
    still, scene.render.use_motion_blur = exported().requests.getvalue(), True
    for scene.render.motion_blur_position in ('START', 'CENTER', 'END'):
        scene.render.motion_blur_shutter = 0
        assert flex.moments(scene) == [] and exported().requests.getvalue() == still, ('shutter of 0',
            scene.render.motion_blur_position)
        scene.render.motion_blur_shutter = 0.5
        assert len({moment[1:] for moment in flex.moments(scene)}) > 1, 'open shutter'
    scene, bpy.context.window.scene = kept, shown
shut()
preferences.device, bpy.context.window.scene = device, shown

# Stacked planes of half coverage, coincident or closer than shadow rays used to step over, each let half of the light
# of an emitter so small that light sampling alone carries it through to the floor below them, on both backends
scene = new('layers', sky=(0, 0, 0))
scene.flex_samples, scene.flex_restir = 1024, False
scene.camera = add(bpy.data.cameras.new('layers'), (0, 0, 0.5))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1
grid = lambda size: lambda bm: bmesh.ops.create_grid(bm, size=size / 2)
shape('floor', grid(4), (0, 0, 0)).inputs['Roughness'].default_value = 1
light = shape('light', grid(0.01), (0, 0, 2))
for name, value in (('Base Color', (0, 0, 0, 1)), ('Specular IOR Level', 0), ('Emission Color', (1, 1, 1, 1)),
        ('Emission Strength', 20 * 150 ** 2)): light.inputs[name].default_value = value
for i in range(4):
    layer = shape(f'layer {i}', grid(6), (0, 0, 1))
    for name, value in (('Base Color', (0, 0, 0, 1)), ('Specular IOR Level', 0), ('Alpha', 0.5)):
        layer.inputs[name].default_value = value
layers = [bpy.data.objects[f'layer {i}'] for i in range(4)]
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    for ob in layers: ob.hide_render = True
    open_ = render().mean()
    for n, spacing in ((2, 0), (4, 0), (2, 5e-5), (4, 5e-5)):
        for i, ob in enumerate(layers): ob.hide_render, ob.location.z = i >= n, 1 + i * spacing
        assert numpy.isclose(render().mean() / open_, 0.5 ** n, rtol=0.02), f'layers {device} {n} {spacing}'
preferences.device = device = 'OPTIX'

# No face meets its own rays: a white ball of flat faces, turned, 1000 units off the origin, reads a sky of 1 in every
# pixel, seen without bounces
scene = new('ball', sky=(1, 1, 1))
scene.flex_restir, scene.flex_denoise, scene.cycles.max_bounces = False, False, 0
white = shape('ball', lambda bm: bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1), (360, 480, 800),
    (0.3, 0.5, 0.7))
white.inputs['Base Color'].default_value, white.inputs['Roughness'].default_value = (1, 1, 1, 1), 1
white.inputs['IOR'].default_value = 1
scene.camera = add(bpy.data.cameras.new('ball'), (360, 480, 803))
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    seen = render()
    assert abs(seen - 1).max() < 1e-4, ('ball', device, seen.min(), seen.max(), seen.mean())
preferences.device = device = 'OPTIX'
# Nor do long thin faces, whose corners tell a hit's distance worst: a rod and a cable 0.1 thick, of faces 1 : 100 and
# 1 : 1000, long in the mesh or by the object's scale and turned by the object, or long and turned in the mesh, or
# sheared by its parent, or scaled to reach just under and just over the 64 up to which rays start by the instance's
# size, each seen aslant from three sides, white without bounces and clear in the two its faces take, through a
# transparent pane, as the camera's own hits are taken from the corners
def thin_faces():
    global scene
    scene = new('thin', sky=(1, 1, 1))
    scene.flex_restir, scene.flex_denoise = False, False
    turned = Matrix.Rotation(0.7, 4, 'Z') @ Matrix.Rotation(0.5, 4, 'Y') @ Matrix.Rotation(0.3, 4, 'X')
    surface = shape('thin', lambda bm: bmesh.ops.create_cube(bm, size=0.1), (0, 0, 0)).inputs
    surface['Base Color'].default_value = 1, 1, 1, 1
    rod, scene.camera = bpy.data.objects['thin'], add(bpy.data.cameras.new('thin'), (0, 0, 0))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 0.04
    tree = shape('thin pane', lambda bm: bmesh.ops.create_grid(bm, size=0.5), (0, 0, 0)).id_data
    pane = bpy.data.objects['thin pane']
    tree.links.new(tree.nodes.new('ShaderNodeBsdfTransparent').outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    cube, missed, rod.parent = rod.data, [], bpy.data.objects.new('thin', None)
    # Its thickness adds 0.2
    under, over = (size / 0.05 / sum(map(abs, turned.to_3x3().col[0])) for size in (63.5, 64))
    sheared = turned @ Matrix(((1, 0.7, 0.4, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)))
    for preferences.device in ('OPTIX', 'VULKAN'):
        for clear in (False, True):
            surface['Transmission Weight'].default_value, scene.cycles.max_bounces = clear, 2 * clear
            surface['Roughness'].default_value, surface['IOR'].default_value = not clear, 1.0001 if clear else 1
            for length, way in ((100, 'mesh'), (1000, 'mesh'), (1000, 'scaled'), (100, 'applied'), (1000, 'applied'),
                    (100, 'sheared'), (1000, 'sheared'), (under, 'scaled'), (over, 'scaled')):
                rod.data, long = cube.copy(), Matrix.Diagonal((length, 1, 1, 1))
                own, rod.matrix_parent_inverse = {'mesh': (long, turned), 'scaled': (Matrix(), turned @ long),
                    'applied': (turned @ long, Matrix()), 'sheared': (Matrix(), sheared @ long)}[way]
                rod.data.transform(own)
                for toward in ((0.3, 0.4, 1), (-0.9, 0.2, 1), (0.1, -0.8, 1)):
                    aim = (turned.to_3x3() @ Vector(toward)).normalized()
                    facing = aim.to_track_quat('Z', 'Y').to_matrix().to_4x4()
                    at = turned @ Vector((0.13, 0, 0.05))
                    for ob, away in ((pane, 2), (scene.camera, 3)):
                        ob.matrix_world = Matrix.Translation(at + away * aim) @ facing
                    scene.view_layers[0].update()  # The rod is there, as a ray that misses it reads the sky's 1 too
                    met = scene.ray_cast(scene.view_layers[0].depsgraph, at + aim, -aim)
                    assert met[4] and met[4].name == 'thin' and (met[1] - at).length < 1e-3, ('thin', length, way, *met)
                    seen = render()
                    print('THIN FACES', module['device'](), 'clear' if clear else 'white', length, way,
                        toward, seen.min(), seen.mean(), flush=True)
                    if abs(seen - 1).max() >= 1e-3:
                        missed.append((module['device'](), clear, length, way, toward, seen.mean()))
    assert not missed, ('thin faces', missed)
thin_faces()

# Rays start on their side of a face its shaded normals point through: a clear block, also mirrored, passes a sky of 1 in
# the two bounces its faces take, of which a start on the other side costs one
scene = new('block', sky=(1, 1, 1))
scene.flex_restir, scene.flex_denoise, scene.cycles.max_bounces = False, False, 2
clear = shape('block', lambda bm: bmesh.ops.create_cube(bm, size=2), (0, 0, 0)).inputs
clear['Base Color'].default_value, clear['Roughness'].default_value = (1, 1, 1, 1), 0
clear['Transmission Weight'].default_value, clear['IOR'].default_value = 1, 1.0001
block = bpy.data.objects['block']
block.data.shade_smooth()
block.data.normals_split_custom_set([-face.normal for face in block.data.polygons for _ in face.loop_indices])
scene.camera = add(bpy.data.cameras.new('block'), (0.3, 0.2, 4))
for device, block.scale.x in (('OPTIX', 1), ('OPTIX', -1), ('VULKAN', 1), ('VULKAN', -1)):
    preferences.device = device
    seen = render()
    assert abs(seen - 1).max() < 1e-3, ('block', device, block.scale.x, seen.min(), seen.max(), seen.mean())
preferences.device = device = 'OPTIX'

# No light passes a closed room's joints: turned and 1000 units off the origin, it holds less than 1e-5 of a sky of 1e6,
# where rays leaving walls past 1e-4 let in 6e-2; the rounding of the room's own transform lets in 2e-6
scene = new('room', sky=(1e6, 1e6, 1e6))
scene.flex_restir, scene.flex_denoise, scene.cycles.max_bounces = False, False, 4
shape('room', lambda bm: bmesh.ops.create_cube(bm, size=4), (360, 480, 800), (0.3, 0.5, 0.7))
scene.camera = add(bpy.data.cameras.new('room'), (360, 480, 800))
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    seen = render()
    print('ROOM', module['device'](), seen.mean(), flush=True)
    assert seen.mean() < 10, ('room', device, (seen > 0).sum(), seen.mean())
preferences.device = device = 'OPTIX'

# Camera rays through three overlapping camera-hidden point lights of radius 1, as the Junkshop scene's, under reuse:
# their spheres cross where two surfaces lie 1e-4 apart, which once held a ray between them forever, on both backends
scene = new('hidden lights')
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
scene.flex_samples, scene.flex_restir, scene.flex_neighbors, scene.cycles.max_bounces = 64, True, 3, 16
scene.camera = add(bpy.data.cameras.new('hidden lights'), (0, 0, 0))
scene.camera.matrix_world = Matrix(((0.776316, 0.127446, 0.617326, 4.49636),
    (0.630344, -0.157011, -0.760272, -8.036633), (3.4e-05, 0.979339, -0.202225, 0.634935), (0, 0, 0, 1)))
scene.camera.data.lens, scene.camera.data.sensor_width = 24.972034, 32
shape('hidden floor', grid(40), (0, 0, -0.5))
for k, x, y in ((0, 1.372625, -1.460703), (1, 1.823639, -1.343166), (2, 1.594032, -1.392367)):
    light = bpy.data.lights.new(f'hidden light {k}', 'POINT')
    light.shadow_soft_size, light.energy = 1, 12
    add(light, (x, y, 0.903875)).visible_camera = False
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    bpy.ops.render.render(scene=scene.name, write_still=True)
    assert numpy.isfinite(bpy.data.images.load(scene.render.filepath).pixels[:]).all(), f'hidden lights {device}'
preferences.device = device = 'OPTIX'

# A Hosek-Wilkie sky seen straight up through a narrow lens holds the model's zenith radiance: (0.0112, 0.0230, 0.0441)
# by the published formula at turbidity 2.9, ground albedo 0.3 and the sun 18.5 degrees up, as Blender's node scales it
# (by 2 pi / 683), evaluated apart from Flex
scene = new('sky texture', samples=16)
dome = scene.world.node_tree.nodes.new('ShaderNodeTexSky')
dome.sky_type, dome.turbidity, dome.ground_albedo, dome.sun_direction = 'HOSEK_WILKIE', 2.9, 0.3, (-0.946, 0.062, 0.318)
scene.world.node_tree.links.new(dome.outputs['Color'], scene.world.node_tree.nodes['Background'].inputs['Color'])
scene.camera = add(bpy.data.cameras.new('sky texture'), (0, 0, 0), (math.pi, 0, 0))
scene.camera.data.angle = 0.01
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert numpy.allclose(render().mean((0, 1)), (0.0112, 0.0230, 0.0441), rtol=0.02), ('zenith sky', device)
preferences.device = device = 'OPTIX'
# Through RGB curves, the sky's colour chain read as one table of it, the same: the curves at the zenith's colour, as
# Blender's own curve evaluator takes them, the combined curve first
curves = scene.world.node_tree.nodes.new('ShaderNodeRGBCurve')
curves.mapping.curves[3].points.new(0.02, 0.3)
links = scene.world.node_tree.links
links.new(dome.outputs['Color'], curves.inputs['Color'])
links.new(curves.outputs['Color'], scene.world.node_tree.nodes['Background'].inputs['Color'])
curves.mapping.update()
due = [curves.mapping.evaluate(curves.mapping.curves[c], curves.mapping.evaluate(curves.mapping.curves[3], value))
    for c, value in enumerate((0.0112, 0.0230, 0.0441))]
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert numpy.allclose(render().mean((0, 1)), due, rtol=0.02), ('folded sky', device, due)
preferences.device = device = 'OPTIX'
# Grazing the horizon, the same table: a view 0.1 degrees wide, 0.15 degrees up and 94 degrees from a sun 2 degrees up,
# at turbidity 9 and ground albedo 0, holds the formula's mean over the view, (0.0027952, 0.0015028, 0.00047345),
# evaluated apart from Flex
links.new(dome.outputs['Color'], scene.world.node_tree.nodes['Background'].inputs['Color'])
dome.turbidity, dome.ground_albedo, dome.sun_direction = 9, 0, (math.cos(math.radians(2)), 0, math.sin(math.radians(2)))
scene.camera.rotation_euler = (math.pi / 2 + math.radians(0.15), 0, math.radians(4))
scene.camera.data.sensor_width, scene.camera.data.lens = 1, 0.5 / math.tan(math.radians(0.05))
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert numpy.allclose(render().mean((0, 1)), (0.0027952, 0.0015028, 0.00047345), rtol=0.02), ('grazing sky', device)
preferences.device = device = 'OPTIX'
# Below the horizon, its zenith angle held at the horizon's and its angle to the sun the view's: 10 degrees down toward
# the sun of the zenith's sky, (0.3154, 0.2863, 0.1828), not the horizon's below the sun
dome.turbidity, dome.ground_albedo, dome.sun_direction = 2.9, 0.3, (-0.946, 0.062, 0.318)
scene.camera.rotation_euler = (math.pi / 2 - math.radians(10), 0, math.atan2(0.062, -0.946) - math.pi / 2)
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert numpy.allclose(render().mean((0, 1)), (0.3154, 0.2863, 0.1828), rtol=0.05), ('sky below the horizon', device)
preferences.device = device = 'OPTIX'
# A value edited in a material whose emission is a folded sky chain pipes steps alone, the chain's table kept, as in a
# material without one, where a table made anew would count as a new texture and export the scene anew; also after
# Blender copied the material anew in between, as new data makes it do, its nodes at new addresses: tables are keyed by
# the original nodes, read from the evaluated
bpy.context.window.scene = scene
glowing, material = plane('glowing', 0), bpy.data.materials['glowing']
glow, gamma = material.node_tree.nodes.new('ShaderNodeTexSky'), material.node_tree.nodes.new('ShaderNodeGamma')
glow.sky_type, gamma.inputs['Gamma'].default_value = 'HOSEK_WILKIE', 2.2
material.node_tree.links.new(glow.outputs['Color'], gamma.inputs['Color'])
material.node_tree.links.new(gamma.outputs['Color'], glowing.inputs['Emission Color'])
def churned(material):  # Of a value edited in the material after Blender copied it anew, the kind piped
    exporter = exported()
    exporter.start, exporter.requests = lambda depsgraph: Viewport.engine.start(exporter, depsgraph), io.BytesIO()
    for group in [bpy.data.node_groups.new(f'churn {k}', 'ShaderNodeTree') for k in range(50)]:
        for _ in range(5): group.nodes.new('ShaderNodeMath')
    material.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value += 0.1
    depsgraph = bpy.context.evaluated_depsgraph_get()
    Viewport.engine.start(exporter, updated(depsgraph, material, is_updated_transform=False))
    for group in [group for group in bpy.data.node_groups if group.name.startswith('churn')]:
        bpy.data.node_groups.remove(group)
    return numpy.frombuffer(exporter.requests.getvalue(), 'I', count=1)[0]
assert churned(material) == flex.STEPS, 'value beside a folded sky'
# The chain's table as last made then, but evaluated anew once its sky changed
for change, held in ((lambda: setattr(glowing.inputs['Roughness'], 'default_value', 0.3), True),
        (lambda: setattr(glow, 'turbidity', 5), False)):
    exporter = exported()
    exporter.start, exporter.requests = lambda depsgraph, *_: Viewport.engine.start(exporter, depsgraph), io.BytesIO()
    values = next(iter(flex.FOLDED.values())).values
    change()
    Viewport.engine.start(exporter, updated(bpy.context.evaluated_depsgraph_get(), material, is_updated_transform=False))
    assert (next(iter(flex.FOLDED.values())).values is values) == held, ('folded sky held', held)
# So beside a live color ramp, which the update reads again from the material's evaluated copy
ramped, material = plane('ramped', 0), bpy.data.materials['ramped']
facing, ramp = material.node_tree.nodes.new('ShaderNodeLayerWeight'), material.node_tree.nodes.new('ShaderNodeValToRGB')
ramp.color_ramp.elements[1].color, ramped.inputs['Emission Strength'].default_value = (0.2, 0.5, 0.9, 1), 1
material.node_tree.links.new(facing.outputs['Facing'], ramp.inputs['Fac'])
material.node_tree.links.new(ramp.outputs['Color'], ramped.inputs['Emission Color'])
assert churned(material) == flex.STEPS, 'value beside a color ramp'
assert all(node.id_data.is_evaluated for node in module['SOURCES'].values() if isinstance(node, bpy.types.Node)), \
    'tables read from evaluated nodes'
# A kept engine under two skies, an emitter of one's colour tinted by the other's edited between two F12s with no
# export between, pipes steps alone, which the renderer reads as piped: its second F12 is a new engine's; so a kept
# viewport's draw after the same edit, both without ReSTIR, whose history the new one lacks. The edit shows: the plane
# lies over the others and reflects. Steps it can't read leave it waiting: its renderers killed after 60 s, the row fails
scene.camera.location, scene.camera.rotation_euler = (0, 0, 3), (0, 0, 0)
scene.camera.data.sensor_width, scene.camera.data.lens = 36, 50
material = bpy.data.materials['glowing']
roughness = material.node_tree.nodes['Principled BSDF'].inputs['Roughness']
tint = material.node_tree.nodes.new('ShaderNodeTexSky')
tint.sky_type, tint.turbidity = 'HOSEK_WILKIE', 5
material.node_tree.links.new(tint.outputs['Color'], material.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
material.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = 1
bpy.data.objects['glowing'].location.z, reuse, scene.flex_restir = 1, scene.flex_restir, False
depsgraph = bpy.context.evaluated_depsgraph_get()
context = types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_matrix=scene.camera.matrix_world
    .inverted(), window_matrix=scene.camera.calc_matrix_camera(depsgraph, x=SIZE, y=SIZE), view_perspective='CAMERA'),
    space_data=types.SimpleNamespace(camera=scene.camera, clip_end=1000))
def sky_drawn(viewport, updated):  # The viewport's draw to its sample limit once updated by the depsgraph given
    with offscreen.bind():
        gpu.matrix.load_matrix(Matrix.Identity(4))
        gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / SIZE, 2 / SIZE, 1, 1)))
        gpu.state.active_framebuffer_get().clear(color=(0, 0, 0, 0))  # Of the last viewport's picture
        viewport.view_update(context, updated)
        viewport.view_draw(context, bpy.context.evaluated_depsgraph_get())
        while viewport.__dict__.pop('redraw', False): viewport.view_draw(context, bpy.context.evaluated_depsgraph_get())
        drawn = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0, 'FLOAT').to_list())
    return drawn if drawn.any() else drawn + numpy.nan
def watched(f, *args):  # f(*args), its renderers killed if it takes past 60 s
    watchdog = threading.Timer(60, subprocess.run, (('pkill', '-P', str(os.getpid()), 'renderer'),))
    watchdog.start()
    value = f(*args)
    watchdog.cancel()
    return value
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    scene.render.use_persistent_data, roughness.default_value = True, 0.1
    before = render()
    roughness.default_value = 0.6
    shown = watched(render)
    scene.render.use_persistent_data = False
    assert numpy.allclose(shown, render(), atol=2e-3), ('kept sky', device)
    assert (abs(shown - before) > 4e-3).any(-1).mean() > 0.1, ('kept sky unchanged', device, abs(shown - before).max())
    roughness.default_value = 0.1
    sky_drawn(kept := Viewport(), bpy.context.evaluated_depsgraph_get())
    roughness.default_value = 0.6
    depsgraph = bpy.context.evaluated_depsgraph_get()
    edit = updated(depsgraph, material, is_updated_transform=False)
    assert numpy.allclose(watched(sky_drawn, kept, edit), sky_drawn(Viewport(), depsgraph), atol=2e-3), \
        ('kept sky viewport', device)
preferences.device = device = 'OPTIX'
bpy.data.objects['glowing'].location.z, scene.flex_restir = 0, reuse

# A thin slab of a medium scattering 0.01 of what crosses it and absorbing nothing, lit from below by a parallel sun 30
# degrees off the straight-up view of an orthographic camera above, scatters it once: its radiance follows its phase
# function, Henyey-Greenstein's at g 0.6 over the isotropic one's 4 pi p(cos 30 degrees) = 3.52 times, on both backends
scene = new('phase', 16, 1024, (0, 0, 0))
slab = bpy.data.meshes.new('phase slab')
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1)
bm.to_mesh(slab)
slab.materials.append(medium := bpy.data.materials.new('phase slab'))
medium.node_tree.nodes.remove(medium.node_tree.nodes['Principled BSDF'])
scatterer = medium.node_tree.nodes.new('ShaderNodeVolumeScatter')
scatterer.inputs['Density'].default_value = 0.1
medium.node_tree.links.new(scatterer.outputs[0], medium.node_tree.nodes['Material Output'].inputs['Volume'])
add(slab, (0, 0, 0)).scale = (10, 10, 0.1)
scene.camera = add(bpy.data.cameras.new('phase'), (0, 0, 1))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1
beam = add(bpy.data.lights.new('phase sun', 'SUN'), (0, 0, -1), (math.pi * 5 / 6, 0, 0))  # Shining up 30 degrees off
beam.data.energy, beam.data.angle = 100, 0
due = (1 - 0.6 ** 2) / (1 + 0.6 ** 2 - 2 * 0.6 * math.cos(math.pi / 6)) ** 1.5
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    lit = []
    for g in (0, 0.6):
        scatterer.inputs['Anisotropy'].default_value = g
        lit.append(render(scene, 16).mean())
    assert numpy.isclose(lit[1] / lit[0], due, rtol=0.05), ('henyey-greenstein', device, lit, due)
preferences.device = device = 'OPTIX'
# Inside a closed emitter of radiance 1 filled by a medium absorbing nothing and scattering forward at g 0.9, every
# pixel reads 1, the furnace's, as the phase function's sampling and its evaluation weigh alike; so at the slider's
# ends, g 1 and -1, which the exporter keeps short of the delta they are
scene = new('phase furnace', 16, 256, (0, 0, 0))
box = bpy.data.meshes.new('phase furnace')
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=2)
bm.to_mesh(box)
box.materials.append(walls := bpy.data.materials.new('phase furnace'))
walls.node_tree.nodes.remove(walls.node_tree.nodes['Principled BSDF'])
thick = walls.node_tree.nodes.new('ShaderNodeVolumeScatter')
thick.inputs['Density'].default_value = 1
walls.node_tree.links.new(walls.node_tree.nodes.new('ShaderNodeEmission').outputs[0],
    walls.node_tree.nodes['Material Output'].inputs['Surface'])
walls.node_tree.links.new(thick.outputs[0], walls.node_tree.nodes['Material Output'].inputs['Volume'])
add(box, (0, 0, 0))
scene.camera, scene.cycles.max_bounces = add(bpy.data.cameras.new('phase furnace'), (0, 0, 0)), 64
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    for thick.inputs['Anisotropy'].default_value in (0.9, 1, -1):
        seen = render(scene, 16)
        assert numpy.isfinite(seen).all() and numpy.isclose(seen.mean(), 1, rtol=0.02), \
            ('phase furnace', device, thick.inputs['Anisotropy'].default_value)
preferences.device = device = 'OPTIX'

# The world's volume goes on without an end. Absorbing s = (0.1, 0.2, 0.3) per unit length from the near plane at clip
# start c on:
#   emitter of radiance 1 two units off: exp(-(2 - c) s)
#   sky of 1 behind it: 0, 1 in a channel it leaves clear
#   past a unit of fog of 0.5 per unit length, added to the world's medium inside it: exp(-(2 - c) s - 0.5)
#   a view moved 5 off, far from all the scene holds: exp(-(7 - c) s)
#   and glowing by e = (0.05, 0.1, 0.6) per unit length too, before the same sky: e / s
# and a world of density 0 renders as one of no volume, exactly
scene = new('world box', 16, 64, (1, 1, 1))
scene.camera = add(bpy.data.cameras.new('world box'), (0, 0, 0))
scene.camera.data.angle = 0.1
target = plane('world target', 0, size=4)
target.inputs['Base Color'].default_value, target.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
target.inputs['Emission Strength'].default_value = 1
bpy.data.objects['world target'].location.z = -2
plane('world far', 0, size=4).inputs['Base Color'].default_value = (0, 0, 0, 1)
bpy.data.objects['world far'].location.z, bpy.data.objects['world far'].visible_camera = -10, False
fog = shape('world fog', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, -1)).id_data
fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
absorber = fog.nodes.new('ShaderNodeVolumeAbsorption')
absorber.inputs['Color'].default_value = (0.5, 0.5, 0.5, 1)
fog.links.new(absorber.outputs[0], fog.nodes['Material Output'].inputs['Volume'])
haze = scene.world.node_tree.nodes.new('ShaderNodeVolumeAbsorption')
s, c, e = numpy.array((0.1, 0.2, 0.3)), scene.camera.data.clip_start, numpy.array((0.05, 0.1, 0.6))
glowing, both = (scene.world.node_tree.nodes.new('ShaderNode' + kind) for kind in ('Emission', 'AddShader'))
glowing.inputs['Color'].default_value, glowing.inputs['Strength'].default_value = (*e, 1), 1
scene.world.node_tree.links.new(glowing.outputs[0], both.inputs[0])
scene.world.node_tree.links.new(haze.outputs[0], both.inputs[1])
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    bpy.data.objects['world target'].hide_render = bpy.data.objects['world fog'].hide_render = True
    clear = render(scene, 16)
    scene.world.node_tree.links.new(haze.outputs[0], scene.world.node_tree.nodes['World Output'].inputs['Volume'])
    for color, density, shown, due in (((0.9, 0.8, 0.7), 1, ('world target',), numpy.exp(-(2 - c) * s)),
            ((0.9, 0.8, 0.7), 1, (), (0, 0, 0)), ((0, 1, 1), 1, (), (0, 1, 1)),
            ((0.9, 0.8, 0.7), 1, ('world target', 'world fog'), numpy.exp(-(2 - c) * s - 0.5)),
            ((0.9, 0.8, 0.7), 0, (), None)):
        haze.inputs['Color'].default_value, haze.inputs['Density'].default_value = (*color, 1), density
        for name in ('world target', 'world fog'): bpy.data.objects[name].hide_render = name not in shown
        seen = render(scene, 16)
        assert numpy.array_equal(seen, clear) if due is None else numpy.allclose(seen.mean((0, 1)), due, atol=0.01), \
            ('world box', device, color, density, shown, seen.mean((0, 1)))
    haze.inputs['Density'].default_value, scene.flex_samples = 1, 1024
    scene.world.node_tree.links.new(both.outputs[0], scene.world.node_tree.nodes['World Output'].inputs['Volume'])
    seen = render(scene, 16).mean((0, 1))
    print('WORLD GLOW', device, seen, 'due', e / s, flush=True)
    assert numpy.allclose(seen, e / s, rtol=0.02), ('world glow', device, seen, e / s)
    scene.world.node_tree.links.new(haze.outputs[0], scene.world.node_tree.nodes['World Output'].inputs['Volume'])
    bpy.data.objects['world target'].hide_render, scene.flex_samples = False, 64
    bpy.context.window.scene = scene
    depsgraph, outside = bpy.context.evaluated_depsgraph_get(), Viewport()
    context = types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_matrix=Matrix.Translation(
        (0, 0, -5)), window_matrix=scene.camera.calc_matrix_camera(depsgraph, x=SIZE, y=SIZE),
        view_perspective='CAMERA'), space_data=types.SimpleNamespace(camera=scene.camera, clip_end=1000))
    drawn = view_of(outside, depsgraph, context)
    assert numpy.allclose(drawn[..., :3].mean((0, 1)), numpy.exp(-(7 - c) * s), atol=0.01), \
        ('world box outside', device, drawn[..., :3].mean((0, 1)))
    scene.world.node_tree.links.remove(scene.world.node_tree.nodes['World Output'].inputs['Volume'].links[0])
preferences.device = device = 'OPTIX'

# A world's volume that varies is tracked as an object's, its generated points the world's own, as Blender's, whatever box
# they fill: black of density -z / 2 over the target at z = -2 passes exp(-(4 - c c) / 4), with a unit of fog of 0.5 in
# it exp(-(4 - c c) / 4 - 0.5); emitting its extinction e in a color too, it adds that color by what it does not pass
nodes, links = scene.world.node_tree.nodes, scene.world.node_tree.links
smog, depth, falling = (nodes.new('ShaderNode' + kind) for kind in ('VolumePrincipled', 'SeparateXYZ', 'Math'))
smog.inputs['Color'].default_value, falling.operation, falling.inputs[1].default_value = (0, 0, 0, 1), 'MULTIPLY', -0.5
links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], depth.inputs[0])
links.new(depth.outputs['Z'], falling.inputs[0]), links.new(falling.outputs[0], smog.inputs['Density'])
links.new(smog.outputs[0], nodes['World Output'].inputs['Volume'])
smog.inputs['Emission Color'].default_value, scene.flex_samples = (0.5, 1, 0, 1), 1024
bpy.data.objects['world target'].hide_render = False
for preferences.device in ('OPTIX', 'VULKAN'):
    for emitted, foggy in ((0, False), (0, True), (1, False)):
        bpy.data.objects['world fog'].hide_render = not foggy
        for link in smog.inputs['Emission Strength'].links: links.remove(link)
        if emitted: links.new(falling.outputs[0], smog.inputs['Emission Strength'])
        passed = math.exp(-(4 - c * c) / 4 - 0.5 * foggy)
        due = passed + emitted * (1 - passed) * numpy.array((0.5, 1, 0))
        seen = render(scene, 16)
        assert flex.device() == preferences.device and numpy.allclose(seen.mean((0, 1)), due, atol=0.01), \
            ('varying world volume', flex.device(), emitted, foggy, seen.mean((0, 1)), due)
# Past a thin clear slab with a volume of its own, hardly any, near the camera, that fog goes on growing with depth
for link in smog.inputs['Emission Strength'].links: links.remove(link)
bpy.data.objects['world fog'].hide_render = True
slab = shape('world slab', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, -0.2)).id_data
bpy.data.objects['world slab'].scale.z = 0.01
slab.links.new(slab.nodes.new('ShaderNodeBsdfTransparent').outputs[0], slab.nodes['Material Output'].inputs['Surface'])
(thin := slab.nodes.new('ShaderNodeVolumeAbsorption')).inputs['Density'].default_value = 1e-4
slab.links.new(thin.outputs[0], slab.nodes['Material Output'].inputs['Volume'])
for preferences.device in ('OPTIX', 'VULKAN'):
    seen, due = render(scene, 16).mean(), math.exp(-(4 - c * c) / 4)
    print('FOG PAST A SLAB', flex.device(), seen, due, flush=True)
    assert flex.device() == preferences.device and abs(seen - due) < 0.01, ('fog past a slab', flex.device(), seen, due)
# The light of a ball of radius 0.8 through that slab to a white plate below it, hidden from diffuse rays or not, which the
# fog past the slab dims once: by the plate's own rays too, which its size gives a share. Of radiance 1 / 0.8^2, over the
# angles t its near side fills, at height z in each, by cos(t) and by the fog on the slanted way there, then to the camera
slab, sky = bpy.data.objects['world slab'], scene.world.node_tree.nodes['Background'].inputs['Strength']
plate, bpy.data.objects['world target'].hide_render = plane('world plate', 0, size=4), True
plate.inputs['Base Color'].default_value = (1, 1, 1, 1)
bpy.data.objects['world plate'].location.z, slab.location.z, sky.default_value = -2, -1.8, 0
glim = add(bpy.data.lights.new('world glim', 'POINT'), (0, 0, -0.1))
glim.data.energy, glim.data.shadow_soft_size, glim.data.use_soft_falloff = 4 * math.pi ** 2, 0.8, False
t = (numpy.arange(1000) + 0.5) / 1000 * math.asin(0.8 / 1.9)
z = (1.9 * numpy.cos(t) - numpy.sqrt(0.64 - (1.9 * numpy.sin(t)) ** 2)) * numpy.cos(t) - 2
due = 2 / 0.64 * math.asin(0.8 / 1.9) * math.exp(-(4 - c * c) / 4) * numpy.mean(numpy.cos(t) * numpy.sin(t)
    * numpy.exp(-(4 - z * z) / (4 * numpy.cos(t))))
for preferences.device in ('OPTIX', 'VULKAN'):
    for slab.visible_diffuse in (True, False):
        seen = render(scene, 16).mean()
        print('LAMP PAST A SLAB', flex.device(), slab.visible_diffuse, seen, due, flush=True)
        assert flex.device() == preferences.device and abs(seen / due - 1) < 0.03, ('lamp past a slab', flex.device(),
            slab.visible_diffuse, seen, due)
sky.default_value, bpy.data.objects['world target'].hide_render = 1, False
for ob in (slab, glim, bpy.data.objects['world plate']): ob.hide_render = True
bpy.data.objects['world fog'].hide_render, scene.flex_samples = True, 64
links.remove(smog.outputs[0].links[0])

# A viewport whose export raises, of a world's volume without a largest density, its error caught where Blender catches
# it, pipes no request and draws nothing; the world without it, an update of the scene alone exports anew and draws it
preferences.device = 'OPTIX'
falling.operation = 'TANGENT'
links.new(smog.outputs[0], nodes['World Output'].inputs['Volume'])
failing, raised = Viewport(), []
pipes, failing.requests, failing.answers = (failing.requests, failing.answers), io.BytesIO(), io.BytesIO()
def handled(_, graph): raised.append(True), failing.view_update(context, graph)
updating(handled)
with offscreen.bind():
    gpu.state.active_framebuffer_get().clear(color=(0, 0, 0, 0))
    failing.view_draw(context, bpy.context.evaluated_depsgraph_get())
    blank = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0, 'FLOAT').to_list())
assert raised and failing.visible is None and not failing.requests.getvalue() and not blank.any(), 'failed export'
failing.requests, failing.answers = pipes
links.remove(smog.outputs[0].links[0])
depsgraph = bpy.context.evaluated_depsgraph_get()
alone = updated(depsgraph, scene, is_updated_transform=False)
drawn = view_of(failing, alone, context)
assert numpy.allclose(drawn[..., :3].mean((0, 1)), 1, atol=0.01), ('exported anew', drawn[..., :3].mean((0, 1)))

# A camera that moved changes no step, as each request carries it: with a value changed, the update Blender reports
# pipes the steps; with an object parented to it, moved too, the moves, then the steps; alone, nothing. Nor does a
# Grease Pencil, but where a texture is read in its coordinates, a mesh is its child or its geometry nodes instance one
def cameraed():  # A moved camera's updates
    shown, moving = bpy.context.window.scene, opened('moved camera')
    moving.camera = bpy.data.objects.new('moved camera', bpy.data.cameras.new('moved camera'))
    moving.camera.location.z = 5
    meshes = []
    for name, parent in (('moved cube', None), ('moved child', moving.camera)):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        bm.to_mesh(data := bpy.data.meshes.new(name)), bm.free()
        data.materials.append(bpy.data.materials.new(name))
        meshes.append(bpy.data.objects.new(name, data))
        meshes[-1].parent, meshes[-1].location.z = parent, -2 if parent else 0
    for ob in (moving.camera, *meshes): moving.collection.objects.link(ob)
    color = meshes[0].data.materials[0].node_tree.nodes['Principled BSDF'].inputs['Base Color']
    exporter, kinds = exported(), []
    exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
    def piped():  # The kind start() pipes first on the updates Blender reports, each message's kind in kinds
        run = lambda _, graph: Viewport.engine.start(exporter, graph)
        kinds[:], exporter.requests = [], types.SimpleNamespace(write=len, writelines=lambda parts: kinds.append(
            struct.unpack('<I', (parts := [*parts])[0][:4])[0]))
        updating(run)
        return kinds[0] if kinds else None
    moving.camera.location.x, color.default_value = 0.5, (0.2, 0.4, 0.6, 1)
    assert piped() == flex.UPDATE and kinds == [flex.UPDATE, flex.STEPS], ('camera and child moved', kinds)
    meshes[1].parent = None
    piped()
    moving.camera.location.x, color.default_value = 1, (0.6, 0.4, 0.2, 1)
    assert piped() == flex.STEPS, 'camera moved, a value changed'
    moving.camera.location.x = 1.5
    assert piped() is None, 'camera moved alone'
    pencil = bpy.data.objects.new('moved pencil', bpy.data.grease_pencils.new('moved pencil'))
    moving.collection.objects.link(pencil)
    piped()
    pencil.location.x = 1
    pencil.data.update_tag()
    assert piped() is None, 'a Grease Pencil, which draws nothing'
    meshes[1].parent = pencil
    piped()
    pencil.location.x = 2
    assert piped() == flex.UPDATE, "a Grease Pencil's child moved"
    nodes = meshes[0].data.materials[0].node_tree.nodes
    (coordinates := nodes.new('ShaderNodeTexCoord')).object = pencil
    piped()
    pencil.location.x = 3
    assert piped() == flex.SCENE, 'a texture in the coordinates of a Grease Pencil'
    nodes.remove(coordinates)
    tree = bpy.data.node_groups.new('moved pencil', 'GeometryNodeTree')
    tree.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    line, instances, info, out = (tree.nodes.new(name) for name in ('GeometryNodeMeshLine',
        'GeometryNodeInstanceOnPoints', 'GeometryNodeObjectInfo', 'NodeGroupOutput'))
    info.inputs['Object'].default_value = meshes[0]
    for a, b in ((line.outputs[0], instances.inputs['Points']), (info.outputs['Geometry'],
            instances.inputs['Instance']), (instances.outputs[0], out.inputs[0])): tree.links.new(a, b)
    pencil.modifiers.new('moved pencil', 'NODES').node_group = tree
    piped()
    line.inputs['Offset'].default_value = (0, 1, 1)
    assert piped() == flex.SCENE, "a Grease Pencil's instances"
    bpy.context.window.scene = shown
cameraed()

# A kept engine's rows taken again: of two exporters of the same scene, one taking its last rows again and one shading
# anew, the updates Blender reports pipe the same, byte for byte, whatever changed; an update that changes no material
# shades none, one of one material's value that one alone
def replayed():  # A kept engine's rows taken again
    shown, kept = bpy.context.window.scene, opened('replayed')
    shades, shade = [], flex.shade
    flex.shade = lambda *args: shades.append(args[0]) or shade(*args)
    image = bpy.data.images.new('replayed', 4, 4)
    for name, x in (('replayed noise', -1), ('replayed image', 1)):
        bm = bmesh.new()
        bm.loops.layers.uv.new()
        bmesh.ops.create_grid(bm, size=0.5, calc_uvs=True)
        bm.to_mesh(data := bpy.data.meshes.new(name)), bm.free()
        data.materials.append(material := bpy.data.materials.new(name))
        kept.collection.objects.link(ob := bpy.data.objects.new(name, data))
        ob.location.x, nodes = x, material.node_tree.nodes
        source = nodes.new('ShaderNodeTexNoise' if x < 0 else 'ShaderNodeTexImage')
        if x > 0: source.image = image
        material.node_tree.links.new(source.outputs['Color'], nodes['Principled BSDF'].inputs['Base Color'])
        if x < 0:  # Bumped too, which its row alone tells the shaders
            material.node_tree.links.new(source.outputs[0], (bump := nodes.new('ShaderNodeBump')).inputs['Height'])
            material.node_tree.links.new(bump.outputs[0], nodes['Principled BSDF'].inputs['Normal'])
    principled = bpy.data.materials['replayed image'].node_tree.nodes['Principled BSDF']
    class Exporter:  # A kept engine without a renderer: its scene piped into its requests, exported anew by itself
        start, visible, requests, denoising = Viewport.engine.start, (), None, 0  # Its views not denoised
    exporters = [Exporter(), Exporter()]
    def piped(change):  # After the change, what each exporter pipes, the second's last rows dropped; the first's shades
        exporters[1].kept, shades[:], first = {}, [], []
        for exporter in exporters: exporter.requests = io.BytesIO()
        def run(_, graph):
            exporters[0].start(graph, True)
            first[:] = shades
            exporters[1].start(graph, True)
        reported = bpy.app.handlers.depsgraph_update_post, bpy.app.handlers.frame_change_post
        for handlers in reported: handlers.append(run)
        change()
        bpy.context.view_layer.update()
        for handlers in reported: handlers.remove(run)
        taken, anew = (exporter.requests.getvalue() for exporter in exporters)
        assert taken and taken == anew, ('rows taken again', change.__name__, len(taken), len(anew))
        return first
    def untouched(): principled.inputs['Roughness'].default_value = principled.inputs['Roughness'].default_value
    piped(untouched)  # The scene's first update, all of it reported
    def value(): principled.inputs['Roughness'].default_value = 0.25
    def linked(): principled.id_data.links.new(principled.id_data.nodes['Image Texture'].outputs['Alpha'],
        principled.inputs['Metallic'])
    def painted(): image.pixels.foreach_set(numpy.full(64, 0.5, 'f')), image.update_tag()
    def unwrapped(): bpy.data.meshes['replayed noise'].uv_layers[0].data[0].uv = (0.1, 0.1)
    def modified(): bpy.data.objects['replayed noise'].modifiers.new('subdivided', 'SUBSURF')
    def sampled(): kept.world.flex_sample_light = False
    assert [[m.name for m in piped(change)] for change in (untouched, value)] == [['replayed image']] * 2, 'rows shaded'
    for change in (linked, painted, unwrapped, modified, sampled): piped(change)
    for frame, roughness in ((1, 0.3), (2, 0.6)):
        principled.inputs['Roughness'].default_value = roughness
        principled.inputs['Roughness'].keyframe_insert('default_value', frame=frame)
    piped(lambda: kept.frame_set(1))
    assert [m.name for m in piped(lambda: kept.frame_set(2))] == ['replayed image'], 'frame stepped'
    flex.shade, bpy.context.window.scene = shade, shown
replayed()

# A float image of halves, only its first part exact in 16 bits too: piped as halves whole though a thread still rounds
# its last part to 16 bits once they are made, held there until then
def lagging():  # A late thread of an image's format given up
    shown, pool, rint, late = bpy.context.window.scene, flex.pool, numpy.rint, []
    begun, made = threading.Event(), threading.Event()
    texels = numpy.random.default_rng(0).random(4 * 256 ** 2, 'f').astype(numpy.float16).astype('f')
    texels[:len(texels) // 8], texels[-1] = 0, 0.25
    image = bpy.data.images.new('lagging', 256, 256, alpha=True, float_buffer=True)
    image.colorspace_settings.is_data = True
    image.pixels.foreach_set(texels)
    principled, lagged = plane('lagging', 0), opened('lagging')
    lagged.collection.objects.link(bpy.data.objects['lagging'])
    bpy.context.view_layer.update()
    read = (tree := bpy.data.materials['lagging'].node_tree).nodes.new('ShaderNodeTexImage')
    read.image = image
    tree.links.new(read.outputs['Color'], principled.inputs['Base Color'])
    def rounding(x):  # The last part's result held until the halves are made
        rounded = rint(x)
        if x[-1] == 0.25 * 65535: begun.set(), made.wait(10)
        return rounded
    def mapped(f, parts):  # As the pool's, but the halves' given once the threads held have ended too
        if f.__name__ != 'exact': return pool.map(f, parts)
        runs = [pool.submit(f, part) for part in parts]
        if not late:
            late.extend(runs), begun.wait(10)
            return (run.result() for run in runs)
        results = [run.result() for run in runs]
        made.set(), [run.result() for run in late]
        return results
    flex.pool, numpy.rint = types.SimpleNamespace(map=mapped), rounding
    piped = exported().requests.getvalue()
    flex.pool, numpy.rint, bpy.context.window.scene = pool, rint, shown
    bpy.data.objects.remove(bpy.data.objects['lagging'])
    assert late and made.is_set() and texels.astype(numpy.float16).tobytes() in piped, 'halves past a late thread'
lagging()

# A sun of angle 0 is Blender's parallel light: straight down at pi W/m^2 on white Lambertian diffuse, each pixel holds
# its irradiance over pi, one, on both backends
scene = new('sun', sky=(0, 0, 0))
scene.flex_samples = 64
scene.camera = add(bpy.data.cameras.new('sun'), (0, 0, 1))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1
floor = plane('sun floor', 0, size=4)
floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (1, 1, 1, 1), 1
sun = add(bpy.data.lights.new('sun', 'SUN'), (0, 0, 2)).data
sun.energy, sun.angle = math.pi, 0
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert numpy.isclose(render().mean(), 1, rtol=0.01), f'parallel sun {device}'
preferences.device = device = 'OPTIX'
# Under a black roof hidden from shadows, or lit by a sun casting none, as Cycles', the floor holds the same; the roof
# and sun as usual, none (main, of neither setting, reads none all three times)
plane('sun roof', 0, size=4).inputs['Base Color'].default_value = (0, 0, 0, 1)
(roof := bpy.data.objects['sun roof']).location.z = 1.5
for roof.visible_shadow, sun.use_shadow, due in ((False, True, 1), (True, False, 1), (True, True, 0)):
    for device in ('OPTIX', 'VULKAN'):
        preferences.device = device
        assert numpy.isclose(render().mean(), due, rtol=0.01, atol=0.01), ('shadowless', roof.visible_shadow,
            sun.use_shadow, device)
preferences.device = device = 'OPTIX'
# A mesh and materials linked by the roof and a copy of it, one over the floor and the other far off casting shadows,
# either way round: the floor dark under the one casting them and lit under the one hidden from them, each instance
# masked by its own setting
twin = roof.copy()
scene.collection.objects.link(twin)
for near, far in ((roof, twin), (twin, roof)):
    near.location.x, far.location.x, far.visible_shadow = 0, 100, True
    for near.visible_shadow, due in ((True, 0), (False, 1)):  # Over the floor, casting: dark, so it is there
        for device in ('OPTIX', 'VULKAN'):
            preferences.device = device
            assert numpy.isclose(render().mean(), due, rtol=0.01, atol=0.01), ('shared mesh', near.name,
                near.visible_shadow, device)
preferences.device = device = 'OPTIX'
bpy.data.objects.remove(twin)
roof.location.x, roof.visible_shadow = 0, True
# An emitter hidden from shadows still meets the roof on its way down, sunless: none (a form testing the emitter itself
# against nothing read 1.58)
(glow := plane('sun glow', 0, size=4)).inputs['Emission Color'].default_value = (1, 1, 1, 1)
glow.inputs['Emission Strength'].default_value = 1
glow = bpy.data.objects['sun glow']
glow.location.z, glow.rotation_euler.x, glow.visible_shadow = 2.5, math.pi, False
(beam := next(ob for ob in bpy.data.objects if ob.data == sun)).hide_render = True  # The camera is the one named sun
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert render().mean() < 0.01, ('shadowless glow', device)
preferences.device = device = 'OPTIX'
# Hidden from shadows, the roof is still seen: lowered between the camera and the floor, black (camera rays skipping
# it read 1)
glow.hide_render, beam.hide_render, roof.location.z, roof.visible_shadow = True, False, 0.5, False
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    assert render().mean() < 0.01, ('shadowless seen', device)
preferences.device = device = 'OPTIX'
bpy.data.objects.remove(roof), bpy.data.objects.remove(glow)  # The sun alone again, as the shells below take it
# A sphere light occludes nothing, as Cycles' lights: the sun reaches the floor through a camera-hidden point light of
# radius 1 centered 2.5 over it, whose own 0.01 W adds 0.01 / (4 pi^2 2.5^2) there, and through one of no power
# centered 0.5 over it, which the floor and the camera lie within; the floor holds one, as before, on both backends
for height, power in ((2.5, 0.01), (0.5, 0)):
    shell = add(bpy.data.lights.new(f'shell {height}', 'POINT'), (0, 0, height))
    shell.data.shadow_soft_size, shell.data.energy, shell.visible_camera = 1, power, False
    for device in ('OPTIX', 'VULKAN'):
        preferences.device = device
        seen = render().mean()
        assert numpy.isclose(seen, 1 + power / (4 * math.pi ** 2 * height ** 2), rtol=0.01), ('light shell', height,
            device, seen)
    bpy.data.objects.remove(shell)
preferences.device = device = 'OPTIX'
# A sphere light glows at its radiance L = P / (pi A), A its sphere's area, every way it is met from: the floor crossing
# a hidden one of 100 W and radius 1 centered 0.5 over it, the sun off, holds L within it, and without it L by the
# projected solid angle of the ways up meeting it, by quadrature over the hemisphere: within 2% both, nowhere dark,
# seen across the rim at 0.866 from the axis
shell = add(bpy.data.lights.new('crossed shell', 'POINT'), (0, 0, 0.5))
shell.data.shadow_soft_size, shell.data.energy, shell.visible_camera = 1, 100, False
shell.data.use_soft_falloff = False  # A sphere lit from every way, not soft falloff's disk
sun.energy, scene.flex_samples = 0, 1024
scene.camera.location, scene.camera.data.ortho_scale = (1, 0, 1.6), 2
radiance = 100 / (4 * math.pi ** 2)
theta, phi = ((numpy.arange(n) + 0.5) / n * k for n, k in ((64, math.pi / 2), (128, 2 * math.pi)))
theta, phi = numpy.meshgrid(theta, phi, indexing='ij')
up = numpy.stack((numpy.sin(theta) * numpy.cos(phi), numpy.sin(theta) * numpy.sin(phi), numpy.cos(theta)), -1)
def crossed(rho):  # Of a point of the floor at rho from the axis, the radiance's multiple its irradiance over pi is
    c = numpy.array((-rho, 0, 0.5))  # The center from it, which a way up meets ahead within the radius
    b = (up * c).sum(-1)
    meets = (b * b - c @ c + 1 >= 0) & (b + numpy.sqrt(numpy.maximum(b * b - c @ c + 1, 0)) > 0)
    return (meets * numpy.cos(theta) * numpy.sin(theta)).sum() * (2 * math.pi / 128) * (math.pi / 2 / 64) / math.pi
y, x = (numpy.mgrid[:SIZE, :SIZE] + 0.5) / SIZE * 2  # The pixels' points, the axis at y 1, x 0
y = y - 1
rho = numpy.hypot(x, y)
rings = numpy.linspace(0, 2.3, 93)
due = radiance * numpy.interp(rho, rings, [crossed(r) for r in rings])
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    seen = render().mean(2)
    for name, band in (('inside', rho < 0.8), ('outside', (rho > 0.95) & (rho < 1.4))):
        assert numpy.isclose(seen[band].mean(), due[band].mean(), rtol=0.02), ('crossed shell', name, device,
            seen[band].mean(), due[band].mean())
    assert (seen > 0.5 * due).all(), ('crossed shell dark', device)
preferences.device = device = 'OPTIX'
bpy.data.objects.remove(shell)

# An IES profile's intensity at arrays of horizontal and vertical angles, of its packed counts, wrap flags, angles and
# intensities: Catmull-Rom over the vertical angles at each horizontal one, then over those, as Blender's kernel
def candelas(packed, h, v):
    packed, f = packed.ravel(), numpy.float32
    h_count, v_count, wraps = (int(x) for x in packed[:3])
    angles, at = packed[3:3 + h_count], packed[3 + h_count:3 + h_count + v_count]
    rows = packed[3 + h_count + v_count:][:h_count * v_count].reshape(h_count, v_count)
    h, v = numpy.asarray(h, 'f'), numpy.asarray(v, 'f')
    inside = (v >= at[0]) & (v < at[-1]) & (h >= angles[0]) & (h < angles[-1])
    first = lambda angles, a: numpy.minimum(numpy.argmax(numpy.append(angles[1:], numpy.inf)[:, None] >= a.ravel(), 0)
        .reshape(a.shape), len(angles) - 2)  # Below the first angle on not below it
    i, j = first(angles, h), first(at, v)
    cubic = lambda a, b, c, d, x: f(0.5) * (((d + f(3) * (b - c) - a) * x + (f(2) * a - f(5) * b + f(4) * c - d)) * x
        + (c - a)) * x + b
    hf = (h - angles[i]) / (angles[i + 1] - angles[i])
    vf = (v - at[j]) / (at[numpy.minimum(j + 1, v_count - 1)] - at[j])
    def column(k):  # Over the vertical angles at horizontal angle k
        b, c = rows[k, j], rows[k, numpy.minimum(j + 1, v_count - 1)]
        a = numpy.where(j > 0, rows[k, numpy.maximum(j - 1, 0)], rows[k, min(1, v_count - 1)] if wraps & 2 else b)
        d = numpy.where(j + 2 < v_count, rows[k, numpy.minimum(j + 2, v_count - 1)],
            rows[k, max(v_count - 2, 0)] if wraps & 4 else c)
        return cubic(a, b, c, d, vf)
    b, c = column(i), column(i + 1)
    a = numpy.where(i > 0, column(numpy.maximum(i - 1, 0)), column(numpy.full_like(i, h_count - 2)) if wraps & 1 else b)
    d = numpy.where(i + 2 < h_count, column(numpy.minimum(i + 2, h_count - 1)),
        column(numpy.ones_like(i)) if wraps & 1 else b)
    return numpy.where(inside, numpy.maximum(cubic(a, b, c, d, hf), 0), f(0))

# Blender's lights 2 m over Lambertian 0.8, seen from above: each ring of pixels about the light holds 0.8 / pi of the
# irradiance Cycles' conventions give there, within 3% where above a tenth of the peak and under 1% of the peak where
# none is due. A point of 500 W, unnormalized at exposure 1 and 3000 K too; a spot of 60 degrees blended 0.3; a disk of
# size 1, spread 30 degrees too, and emitting by its nodes a Light Falloff's quadratic, linear and constant output of
# strength 4 and smooth 0.5, and one of a quadratic falloff of strength 20 and smooth 1 colored by a Blackbody of
# 5000 K, its color the Planckian locus's of luminance 1; a sun of 3 W/m^2 turned 30 degrees; an IES Texture of strength
# 0.03 without a profile, 100 everywhere, as Cycles reads none; a point light turned 30 degrees about z by an IES
# Texture of strength 0.01, its type C half profile front and back unlike, and one turned 30 degrees about x and scaled
# 2 along z by the -z of the incoming direction in its space, each ring's quadrant for those two; on both backends
scene = opened('lights', sky=(0, 0, 0))
scene.flex_samples = 1024  # The spread's narrow beam within 2% of its truth at the ring around its peak
scene.camera = add(bpy.data.cameras.new('lights'), (0, 0, 10))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 6
floor = plane('lights floor', 0, size=8)
floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (0.8, 0.8, 0.8, 1), 1
x, y = numpy.meshgrid(*[((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * 6] * 2)
rho, d = numpy.hypot(x, y), numpy.sqrt(x * x + y * y + 4)
r, p = numpy.meshgrid((numpy.arange(24) + 0.5) / 48, (numpy.arange(48) + 0.5) * math.pi / 24)  # Over the disk
def disk(half, falloff=lambda length: 1):  # Its irradiance, by the half angle of its spread, Cycles' soft box, and by
    # what its nodes emit by the length to it
    dx, dy = x[..., None, None] - r * numpy.cos(p), y[..., None, None] - r * numpy.sin(p)
    cosine = 2 / numpy.sqrt(dx * dx + dy * dy + 4)
    spread = numpy.maximum(math.tan(half) - numpy.sqrt(1 - cosine ** 2) / cosine, 0) / (math.tan(half) - half) \
        if half < math.pi / 2 else 1
    return (2000 / math.pi ** 2 * cosine ** 4 / 4 * spread * falloff(2 / cosine) * r / 48 * math.pi / 24).sum((2, 3))
point = 500 / (4 * math.pi) * 2 / d ** 3
quadrants = lambda image, x=x, y=y: numpy.array([image[(rho >= k * 0.375) & (rho < k * 0.375 + 0.375) & ((x > 0)
    == q // 2) & ((y > 0) == q % 2)].mean(0) for k in range(11) for q in range(4)])
t = numpy.clip((2 / d - math.cos(math.pi / 6)) / ((1 - math.cos(math.pi / 6)) * 0.3), 0, 1)
lights = {}
for name, kind, values, irradiance in (('point', 'POINT', dict(shadow_soft_size=0), point),
        ('unnormalized', 'POINT', dict(shadow_soft_size=0.05, exposure=1, use_temperature=True, temperature=3000,
        normalize=False), point * 2 * 4 * math.pi * 0.05 ** 2), ('spot', 'SPOT', dict(shadow_soft_size=0,
        spot_size=math.pi / 3, spot_blend=0.3), point * t * t * (3 - 2 * t)),
        ('disk', 'AREA', dict(shape='DISK', size=1), disk(math.pi / 2)),
        ('spread', 'AREA', dict(shape='DISK', size=1, spread=math.pi / 6), disk(math.pi / 12)),
        *((f'falloff {k}', 'AREA', dict(shape='DISK', size=1, use_nodes=True), disk(math.pi / 2,
        lambda length, k=k: 4 * length ** k * length ** 2 / (0.5 + length ** 2))) for k in range(3)),
        ('ies', 'AREA', dict(shape='DISK', size=1, use_nodes=True), disk(math.pi / 2) * 3),
        ('profiled', 'POINT', dict(shadow_soft_size=0, use_nodes=True), point),
        ('turned lobe', 'POINT', dict(shadow_soft_size=0, use_nodes=True), point),
        ('blackbody', 'AREA', dict(shape='DISK', size=1, use_nodes=True), disk(math.pi / 2,
        lambda length: 20 * length ** 2 * length ** 2 / (1 + length ** 2))),
        ('turned sun', 'SUN', dict(energy=3, angle=math.pi / 2), numpy.full_like(x, 3 * math.cos(math.pi / 6))),
        # Half a sky of radiance 3 / pi, turned: the floor sees (1 + cos(30 degrees)) / 2 of it, cosine weighted
        ('half a sky', 'SUN', dict(energy=3, angle=math.pi), numpy.full_like(x, 1.5 + 1.5 * math.cos(math.pi / 6)))):
    light = bpy.data.lights.new(name, kind)
    light.energy = 500
    for key, value in values.items(): setattr(light, key, value)
    lights[name] = add(light, (0, 0, 2), (0, math.pi / 6 * (kind == 'SUN'), 0)), irradiance[..., None] \
        * numpy.resize(light.temperature_color if light.use_temperature else 1, 3)
    lights[name][0].visible_camera = False
    if name.startswith('falloff'):
        tree, falloff = light.node_tree, light.node_tree.nodes.new('ShaderNodeLightFalloff')
        falloff.inputs['Strength'].default_value, falloff.inputs['Smooth'].default_value = 4, 0.5
        tree.links.new(falloff.outputs[int(name[-1])], tree.nodes['Emission'].inputs['Strength'])
    if name == 'blackbody':  # Falloff into Strength, Blackbody into Color, as classroom's ceiling lamps
        tree, falloff = light.node_tree, light.node_tree.nodes.new('ShaderNodeLightFalloff')
        falloff.inputs['Strength'].default_value, falloff.inputs['Smooth'].default_value = 20, 1
        tree.links.new(falloff.outputs[2], tree.nodes['Emission'].inputs['Strength'])
        (heat := tree.nodes.new('ShaderNodeBlackbody')).inputs['Temperature'].default_value = 5000
        tree.links.new(heat.outputs[0], tree.nodes['Emission'].inputs['Color'])
        x, y = planckian(5000)
        hue = Color((x / y, 1, (1 - x - y) / y)).from_xyz_d65_to_scene_linear()
        lights[name] = lights[name][0], lights[name][1] * hue
    if name == 'turned lobe':  # Turned 30 degrees about x and scaled 2 along z, its strength the incoming direction's
        # -z in object space, Geometry's Incoming through a Vector Transform of a vector, by the inverse of its matrix,
        # none behind
        tree, nodes = light.node_tree, light.node_tree.nodes
        (into := nodes.new('ShaderNodeVectorTransform')).vector_type = 'VECTOR'
        into.convert_from, into.convert_to = 'WORLD', 'OBJECT'
        (down := nodes.new('ShaderNodeVectorMath')).operation, down.inputs[1].default_value = 'DOT_PRODUCT', (0, 0, -1)
        (lobe := nodes.new('ShaderNodeMath')).operation, lobe.inputs[1].default_value = 'MAXIMUM', 0
        for a, b in ((nodes.new('ShaderNodeNewGeometry').outputs['Incoming'], into.inputs['Vector']),
                (into.outputs[0], down.inputs[0]), (down.outputs['Value'], lobe.inputs[0]), (lobe.outputs[0],
                nodes['Emission'].inputs['Strength'])):
            tree.links.new(a, b)
        lights[name][0].rotation_euler.x, lights[name][0].scale.z = math.pi / 6, 2
        turned = numpy.array(Matrix.Rotation(math.pi / 6, 3, 'X').transposed()) @ numpy.stack((x, y, numpy.full_like(x,
            -2))).reshape(3, -1)
        lights[name] = lights[name][0], (point * numpy.maximum(-turned[2].reshape(x.shape) / (2 * d), 0))[..., None] \
            * numpy.ones(3)
    if name in ('ies', 'profiled'):
        (ies := light.node_tree.nodes.new('ShaderNodeTexIES')).inputs['Strength'].default_value = 0.03
        light.node_tree.links.new(ies.outputs[0], light.node_tree.nodes['Emission'].inputs['Strength'])
    if name == 'profiled':  # Its candelas at its angles by 4 pi / 177.83 W/sr each, cubic between, toward each pixel in
        # the light's space
        ies.mode, ies.inputs['Strength'].default_value = 'INTERNAL', 0.01
        ies.ies = bpy.data.texts.new('profile')
        ies.ies.from_string('IESNA:LM-63-2002\nTILT=NONE\n1 1000 2 7 3 1 1 0 0 0\n1 1 100\n0 30 60 90 120 150 180\n'
            '0 90 180\n1000 900 700 400 200 100 50\n1000 600 300 150 80 40 20\n1000 800 500 250 120 60 30\n')
        lights[name][0].rotation_euler.z = math.pi / 6
        # Its candelas by 2 and 4 pi / 177.83 at an angle, midway between two (-a + 9 b + 9 c - d) / 16 of the four
        # about, its type C half mirrored to the full circle, whose last angle, 360 degrees, is 2 pi in floats, not past
        # it, so unwrapped: before 0 degrees around 0's again. At 90 degrees around 300 60 degrees down and 434.375 45
        # degrees down, at 270 the same, at 45 around 60 down (-700 + 9 700 + 9 300 - 500) / 16 = 487.5
        packed, scale = flex.profile(ies), 2 * 0.0706650768394
        assert numpy.allclose(candelas(packed, numpy.radians([90, 90, 270, 270, 45]), numpy.radians([60, 45, 60, 45,
            60])), numpy.array([300, 434.375, 300, 434.375, 487.5]) * scale, rtol=1e-5), 'ies candelas'
        turned = numpy.array(Matrix.Rotation(math.pi / 6, 3, 'Z').transposed()) @ numpy.stack((x, y, numpy.full_like(x,
            -2))).reshape(3, -1)
        shone = candelas(packed, (numpy.arctan2(turned[0], turned[1]) + math.pi).reshape(x.shape), numpy.arccos(2 / d))
        lights[name] = lights[name][0], (500 / (4 * math.pi) * 0.01 * shone * 2 / d ** 3)[..., None] * numpy.ones(3)
rings = lambda image: numpy.array([image[(rho >= k * 0.375) & (rho < k * 0.375 + 0.375)].mean(0) for k in range(11)])
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    for name, (ob, irradiance) in lights.items():
        for other, _ in lights.values(): other.hide_render = other != ob
        cells = quadrants if name in ('profiled', 'turned lobe') else rings  # Rings, of lights shaped about z alone
        measured, expected = (cells(image) for image in (render(), 0.8 / math.pi * irradiance))
        peak = expected.max()
        assert all(abs(measured[expected > 0.1 * peak] / expected[expected > 0.1 * peak] - 1) < 0.03), (name, device)
        assert all(measured[expected == 0] < 0.01 * peak), (name, device, 'none due')
preferences.device = device = 'OPTIX'
# Beside the point light, each falloff's light shares the light samples by its power a unit away, where every output is
# its strength: at 16 samples its pixels stray from their due as the disk's do beside it, within half again (by no ray's
# length its power is none; far, the linear and constant ones take every sample)
scene.flex_samples, scene.flex_restir = 16, False
def stray(name):  # Relative spread of the pixels about their due, lit by that light and the point one
    for other, _ in lights.values(): other.hide_render = other not in (lights[name][0], lights['point'][0])
    due = 0.8 / math.pi * (lights[name][1] + lights['point'][1]).sum(2)
    return (render().sum(2) / due)[due > 0.1 * due.max()].std()
for preferences.device in ('OPTIX', 'VULKAN'):
    strays = [stray(name) for name in ('disk', 'falloff 0', 'falloff 1', 'falloff 2')]
    assert max(strays[1:]) < 1.5 * strays[0], ('falloff samples', preferences.device, strays)
scene.flex_samples, scene.flex_restir = 1024, True
# Turned or moved, a spot updates its rows and its steps, as its program holds its cone's axis and its rows its place,
# and so does a light whose nodes transform between object and world, its program holding its axes
for spot in (lights['spot'][0], lights['turned lobe'][0]):
    for other, _ in lights.values(): other.hide_render = other != spot
    bpy.context.view_layer.update()
    exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
    for vector in (spot.location, spot.rotation_euler):
        vector.x, exporter.requests, stepped = 0.5, io.BytesIO(), []
        exporter.start = lambda *given: (stepped.append(exporter.requests.tell()),
            Viewport.engine.start(exporter, *given))[1]
        bpy.context.view_layer.update()
        exporter.start(updated(depsgraph, spot))
        sent = exporter.requests.getvalue()
        assert sent[:4] == struct.pack('<I', flex.UPDATE) and [sent[at:at + 4] for at in stepped[1:]] == [
            struct.pack('<I', flex.STEPS)], ('spot update', spot.name, stepped)
# Moved, a point light updates its rows alone, kept as rendered anew
point = lights['point'][0]
for other, _ in lights.values(): other.hide_render = other != point
bpy.context.view_layer.update()
exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
exporter.requests = io.BytesIO()
point.location.x += 0.5
bpy.context.view_layer.update()
exporter.start(updated(depsgraph, point))
assert numpy.frombuffer(exporter.requests.getvalue(), 'I', count=1)[0] == flex.UPDATE, 'point update'
for preferences.device in ('OPTIX', 'VULKAN'):
    scene.render.use_persistent_data = True
    render()
    point.location.x -= 0.5
    kept = render()
    scene.render.use_persistent_data = False
    assert numpy.allclose(kept, render(), atol=2e-3), ('moved point light', preferences.device)
    point.location.x += 0.5
point.location.x -= 0.5
# A spread of 0, Blender's parallel beam, renders as 5 degrees: under the footprint, inside its edge by the reach of 5
# degrees and a pixel, the disk's exitance P / A within 5%; past the footprint 5.5% of the light, none past the reach
beam = lights['spread'][0]
beam.data.spread, scene.camera.data.ortho_scale = 0, 2
for other, _ in lights.values(): other.hide_render = other != beam
x, y = numpy.meshgrid(*[((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * 2] * 2)
rho, reach = numpy.hypot(x, y), 2 * math.tan(math.radians(2.5))
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    image = render().mean(-1)
    assert abs(image[rho < 0.5 - reach - 2 / SIZE].mean() / (1600 / math.pi ** 2) - 1) < 0.05, ('parallel beam', device)
    assert 0.03 < image[rho > 0.5].sum() / image.sum() < 0.08, ('parallel beam spill', device)
    assert not image[rho > 0.5 + reach + 2 / SIZE].any(), ('parallel beam reach', device)
preferences.device = device = 'OPTIX'

# Object Info's Random of an instance is Blender's 32-bit number of it over the largest one, from 0 to 1, though Python
# reads that number signed, below 0 past 0.5: eight instances of a plane glowing by it, some of them past it, each show
# theirs, constants without noise, within 0.2 %, four times what half floats may err by
def instances_random():
    global scene
    scene = opened('instanced random', sky=(0, 0, 0))
    scene.flex_samples = 4
    scene.camera = add(bpy.data.cameras.new('instanced random view'), (4, 4, 10))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 8  # 8 pixels a plane's side
    bsdf = plane('instanced random', 0)
    tree, held = bsdf.id_data, bpy.data.collections.new('instanced random')
    face = bpy.data.objects['instanced random']
    held.objects.link(face), scene.collection.objects.unlink(face)
    tree.links.new(tree.nodes.new('ShaderNodeObjectInfo').outputs['Random'], bsdf.inputs['Emission Color'])
    bsdf.inputs['Emission Strength'].default_value, bsdf.inputs['Base Color'].default_value = 1, (0, 0, 0, 1)
    bsdf.inputs['Specular IOR Level'].default_value = 0
    for k in range(8):
        empty = bpy.data.objects.new(f'instanced random {k}', None)
        empty.instance_type, empty.instance_collection, empty.location = 'COLLECTION', held, (1 + 2 * (k % 4), 2 + 4
            * (k // 4), 0)
        scene.collection.objects.link(empty)
    bpy.context.view_layer.update()
    due = {tuple(int(8 * v) for v in instance.matrix_world.translation[1::-1]): instance.random_id % 2 ** 32
        / 0xFFFFFFFF for instance in bpy.context.evaluated_depsgraph_get().object_instances if instance.is_instance}
    assert len(due) == 8 and min(due.values()) < 0.5 < max(due.values()) and max(map(max, due)) < SIZE, due
    for preferences.device in ('OPTIX', 'VULKAN'):
        image = render()
        for (y, x), value in due.items():
            seen = image[y - 2:y + 2, x - 2:x + 2]
            assert (abs(seen / value - 1) < 2e-3).all(), ('instance random', preferences.device, (x, y),
                seen.mean((0, 1)), value)
    preferences.device = 'OPTIX'
instances_random()

# Object Info's Color and Alpha of an instance are its instancer's, as in Blender, its Object Index the object's own:
# two instances of a plane glowing by each, their instancers of a color and an index of their own, constants without
# noise, within 0.2 % as above
def instances_colored():
    global scene
    scene = opened('instanced color', sky=(0, 0, 0))
    scene.flex_samples = 4
    scene.camera = add(bpy.data.cameras.new('instanced color view'), (4, 4, 10))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 8  # 8 pixels a plane's side
    bsdf = plane('instanced color', 0)
    tree, held = bsdf.id_data, bpy.data.collections.new('instanced color')
    face = bpy.data.objects['instanced color']
    face.color, face.pass_index = (0.2, 0.9, 0.5, 0.3), 3
    held.objects.link(face), scene.collection.objects.unlink(face)
    bsdf.inputs['Emission Strength'].default_value, bsdf.inputs['Base Color'].default_value = 1, (0, 0, 0, 1)
    bsdf.inputs['Specular IOR Level'].default_value = 0
    for k in (1, 2):
        empty = bpy.data.objects.new(f'instanced color {k}', None)
        empty.instance_type, empty.instance_collection, empty.location = 'COLLECTION', held, (2 * k, 4, 0)
        empty.color, empty.pass_index = (0.3 * k, 0.8, 0.4 * k, 0.45 * k), 9
        scene.collection.objects.link(empty)
    info = tree.nodes.new('ShaderNodeObjectInfo')
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name, due in (('Color', lambda k: (0.3 * k, 0.8, 0.4 * k)), ('Alpha', lambda k: 0.45 * k),
                ('Object Index', lambda k: 3)):
            tree.links.new(info.outputs[name], bsdf.inputs['Emission Color'])
            image = render()
            for k in (1, 2):
                seen = image[30:34, 16 * k - 2:16 * k + 2]
                assert (abs(seen / numpy.resize(due(k), 3) - 1) < 2e-3).all(), ('instance color', name,
                    preferences.device, k, seen.mean((0, 1)), due(k))
    preferences.device = 'OPTIX'
instances_colored()

# Object Info in a lamp's nodes tells of the lamp's own object, as Blender's does: four area lamps of a radiance of 1 by
# one tree, two objects of one light and two instances of a collection's lamp of that light, seen straight, show their
# place, color, alpha, pass index and random number: Jenkins' hash of the names of the two, the instances' own of the
# others, whose color and alpha are their instancer's. Constants without noise, within 0.2 % as above. A lamp recolored
# in a viewport takes its steps anew, its program holding them
def lamps_informed():
    global scene
    scene = opened('informed', sky=(0, 0, 0))
    scene.flex_samples = 4
    scene.camera = add(bpy.data.cameras.new('informed'), (4, 4, 10))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 8  # 8 pixels a lamp's side
    light = bpy.data.lights.new('informed', 'AREA')
    light.shape, light.size, light.energy, light.use_nodes = 'SQUARE', 1, math.pi, True
    held = bpy.data.collections.new('informed')
    inner, *lamps = [bpy.data.objects.new(name, light) for name in ('informed inner', 'informed a', 'informed b')]
    held.objects.link(inner)
    for k, ob in enumerate((inner, *lamps)):
        ob.rotation_euler.x, ob.color, ob.pass_index = math.pi, (0.2 + k / 4, 0.9 - k / 4, 0.5, 0.3 + k / 4), 3 + k
        ob.location = (0, 0, 0.5) if ob == inner else (2 * k, 2, k)
        ob.visible_camera = True  # Off on a new light
        if ob != inner: scene.collection.objects.link(ob)
    for k in (1, 2):
        empty = bpy.data.objects.new(f'informed {k}', None)
        empty.instance_type, empty.instance_collection, empty.location = 'COLLECTION', held, (2 * k, 6, k)
        empty.color, empty.pass_index = (0.3 * k, 0.8, 0.4 * k, 0.45 * k), 9
        scene.collection.objects.link(empty)
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    due = {}  # By the pixel at each lamp's center
    for instance in depsgraph.object_instances:
        ob = instance.object
        if ob.type == 'LIGHT': due[tuple(int(8 * v) for v in instance.matrix_world.translation[1::-1])] = {
            'Location': instance.matrix_world.translation[:], 'Color': (tinted := (instance.parent if
            instance.is_instance else ob).color)[:3], 'Alpha': tinted[3], 'Object Index': ob.pass_index, 'Random':
            instance.random_id % 2 ** 32 / 0xFFFFFFFF if instance.is_instance else {'informed a': 0.9805530,
            'informed b': 0.7327261}[ob.name]}
    assert len(due) == 4 and max(map(max, due)) < SIZE, due
    tree = light.node_tree
    info, emission = tree.nodes.new('ShaderNodeObjectInfo'), tree.nodes['Emission']
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name in ('Location', 'Color', 'Alpha', 'Object Index', 'Random'):
            tree.links.new(info.outputs[name], emission.inputs['Color'])
            image = render()
            for (y, x), values in due.items():
                seen = image[y - 2:y + 2, x - 2:x + 2]
                assert (abs(seen / numpy.resize(values[name], 3) - 1) < 2e-3).all(), ('informed lamp', name,
                    preferences.device, (x, y), seen.mean((0, 1)), values[name])
    preferences.device = 'OPTIX'
    exporter, stepped = exported(depsgraph := bpy.context.evaluated_depsgraph_get()), []
    exporter.requests = io.BytesIO()
    exporter.start = lambda *given: (stepped.append(exporter.requests.tell()),
        Viewport.engine.start(exporter, *given))[1]
    lamps[0].color[0] = 0.7
    bpy.context.view_layer.update()
    exporter.start(updated(depsgraph, lamps[0], is_updated_transform=False))
    sent = exporter.requests.getvalue()
    assert [sent[at:at + 4] for at in stepped] == [struct.pack('<I', kind) for kind in (flex.UPDATE, flex.STEPS)], (
        'informed lamp recolored', stepped)
lamps_informed()

# A picture on a lamp without a vector, or by UV, lies where Blender lays it, by formulas of the direction v the lamp
# shines along in its own space, turned and scaled: over a spot's cone, 0.5 - v.xy / (2 v.z tan(size / 2)); over a sun's
# disc, 0.5 - v.xy / (2 sin(angle / 4) |axis - v|); around a soft point, by its longitude and latitude. The picture is
# its own place, red along U and green along V, which its filter keeps, so each lamp of a radiance of 1 filling a
# perspective view shows its formula, a pixel's the mean over it, within 0.002: a pixel spans 0.008 of the picture at
# most, whose mean over 256 samples strays by 0.008 / sqrt(12 * 256) = 0.00015, and half floats err by 0.0003
def lamps_pictured():
    global scene
    scene = opened('pictured', sky=(0, 0, 0))
    scene.flex_samples = 256
    scene.camera = add(bpy.data.cameras.new('pictured'), (0, 0, 0))
    scene.camera.data.angle = math.pi / 6
    ramp = bpy.data.images.new('pictured', 64, 64, float_buffer=True)
    ramp.colorspace_settings.name = 'Non-Color'
    v, u = (numpy.mgrid[:64, :64] + 0.5) / 64
    ramp.pixels.foreach_set(numpy.stack((u, v, 0 * u + 0.5, 0 * u + 1), -1).astype('f').ravel())
    at = numpy.stack(numpy.meshgrid(*[((numpy.arange(8 * SIZE) + 0.5) / 4 / SIZE - 1) * math.tan(math.pi / 12)] * 2),
        -1)
    away = numpy.concatenate((-at, numpy.ones_like(at[..., :1])), -1)  # From the lamps, down -z of the camera, to it
    away /= numpy.linalg.norm(away, axis=-1, keepdims=True)
    turn = Matrix.Rotation(math.pi + 0.1, 4, 'X') @ Matrix.Rotation(0.1, 4, 'Y') @ Matrix.Rotation(0.7, 4, 'Z')
    side, ball = Matrix.Rotation(1.3, 4, 'X') @ Matrix.Rotation(0.4, 4, 'Z'), dict(shadow_soft_size=2)
    lamps = [('spot', 'SPOT', dict(**ball, spot_size=2, spot_blend=0, use_soft_falloff=False), turn),
        ('soft spot', 'SPOT', dict(**ball, spot_size=1.5, spot_blend=0, use_soft_falloff=True), turn),
        ('sun', 'SUN', dict(angle=1.4), turn), ('soft point', 'POINT', dict(**ball, use_soft_falloff=True), side)]
    for name, kind, values, matrix in lamps:
        light = bpy.data.lights.new('pictured ' + name, kind)
        for key, value in values.items(): setattr(light, key, value)
        light.energy = math.pi * math.sin(0.7) ** 2 if kind == 'SUN' else 16 * math.pi ** 2  # Of a radiance of 1
        light.use_nodes = True
        (picture := light.node_tree.nodes.new('ShaderNodeTexImage')).image = ramp
        light.node_tree.links.new(picture.outputs['Color'], light.node_tree.nodes['Emission'].inputs['Color'])
        lamp = add(light, (0, 0, 0))
        lamp.matrix_world = Matrix.Translation((0, 0, -5)) @ matrix @ Matrix.Diagonal((1.5, 2.5, 3, 1))
        lamp.hide_render, lamp.visible_camera = True, True
    bpy.context.view_layer.update()
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name, kind, values, matrix in lamps:
            lamp = bpy.data.objects['pictured ' + name]
            local = away @ numpy.array(lamp.matrix_world.to_3x3().inverted()).T
            x, y, z = numpy.moveaxis(local, -1, 0)
            axis = numpy.array(lamp.matrix_world.to_3x3().col[2].normalized())
            if kind == 'POINT': place = 0.5 - numpy.arctan2(x, y) / 2 / math.pi, \
                1 - numpy.arccos(z / numpy.linalg.norm(local, axis=-1)) / math.pi
            else:
                across = 2 * z * math.tan(values['spot_size'] / 2) if kind == 'SPOT' else 2 * math.sin(1.4 / 4) \
                    * numpy.linalg.norm(axis - away, axis=-1)
                place = 0.5 - x / across, 0.5 - y / across
            due = numpy.stack((*place, numpy.full_like(x, 0.5)), -1)
            assert 0.01 < due.min() and due.max() < 0.99 and numpy.ptp(due[..., :2], (0, 1)).min() > 0.1, (name, 'due')
            due = due.reshape(SIZE, 8, SIZE, 8, 3).mean((1, 3))
            lamp.hide_render = False
            off = abs(render() - due)
            lamp.hide_render = True
            assert off.max() < 0.002, ('pictured lamp', name, preferences.device, off.mean((0, 1)), off.max((0, 1)))
    preferences.device = 'OPTIX'
lamps_pictured()

# A sun of angle 0 shines the middle of its picture, as in Blender, not the mean over a disc: by U and V squared, each
# 0.25 in the middle and 0.3125 in the mean, a floor of 0.8 under pi of light is 0.2, all of it free of noise
def sun_parallel():
    global scene
    scene = opened('parallel', sky=(0, 0, 0))
    scene.flex_samples = 256
    scene.camera = add(bpy.data.cameras.new('parallel'), (0, 0, 10))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 4
    floor = plane('parallel floor', 0, size=20)
    floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (0.8, 0.8, 0.8, 1), 1
    floor.inputs['Specular IOR Level'].default_value = 0
    light = bpy.data.lights.new('parallel', 'SUN')
    light.angle, light.energy, light.use_nodes = 0, math.pi, True
    tree = light.node_tree
    (square := tree.nodes.new('ShaderNodeVectorMath')).operation = 'MULTIPLY'
    for socket in square.inputs[:2]: tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['UV'], socket)
    tree.links.new(square.outputs['Vector'], tree.nodes['Emission'].inputs['Color'])
    add(light, (0, 0, 5))
    for preferences.device in ('OPTIX', 'VULKAN'):
        image = render()
        assert abs(image - (0.2, 0.2, 0)).max() < 0.001, ('parallel sun', preferences.device, image.mean((0, 1)))
    preferences.device = 'OPTIX'
sun_parallel()

# A sun's nodes read the unit direction it shines along as their point, as Blender's (asked of 5.3): Position itself,
# Object and Generated it in the sun's space, moved and scaled, Normal its axis there, Camera it from the camera and
# View Distance that way's length. By 0.5 and a sixteenth of it a parallel sun of pi lights a floor of 0.8, square to
# none, by 0.8 times its height's cosine times that, all of it free of noise
def sun_told():
    global scene
    scene = opened('told', sky=(0, 0, 0))
    scene.flex_samples = 256
    scene.camera = add(bpy.data.cameras.new('told'), (0.5, 0.25, 6), (0.1, 0.05, 0.3))
    floor = plane('told floor', 0, size=40)
    floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (0.8, 0.8, 0.8, 1), 1
    floor.inputs['Specular IOR Level'].default_value = 0
    light = bpy.data.lights.new('told', 'SUN')
    light.angle, light.energy, light.use_nodes = 0, math.pi, True
    lamp = add(light, (0.7, -0.4, 3), (0.5, 0.2, 0.4))
    lamp.scale = 2, 1, 1
    bpy.context.view_layer.update()
    tree, frame = light.node_tree, lamp.matrix_world.inverted()
    shines = -lamp.matrix_world.to_3x3().col[2].normalized()
    seen = scene.camera.matrix_world.inverted() @ shines
    shown = tree.nodes.new('ShaderNodeVectorMath')
    shown.operation, shown.inputs[1].default_value, shown.inputs[2].default_value = 'MULTIPLY_ADD', [1 / 16] * 3, \
        [0.5] * 3
    tree.links.new(shown.outputs[0], tree.nodes['Emission'].inputs['Color'])
    texture, geometry, camera = (tree.nodes.new('ShaderNode' + name) for name in ('TexCoord', 'NewGeometry',
        'CameraData'))
    for output, told in ((geometry.outputs['Position'], shines), (texture.outputs['Object'], frame @ shines),
            (texture.outputs['Generated'], frame @ shines), (texture.outputs['Normal'], (0, 0, -1)),
            (texture.outputs['Camera'], (seen.x, seen.y, -seen.z)), (camera.outputs['View Distance'],
            [seen.length] * 3)):
        tree.links.new(output, shown.inputs[0])
        due = 0.8 * -shines.z * (0.5 + numpy.array(told) / 16)
        for preferences.device in ('OPTIX', 'VULKAN'):
            off = abs(render() - due).max((0, 1))
            assert off.max() < 0.001, ('sun told', output.name, preferences.device, off, due)
    preferences.device = 'OPTIX'
sun_told()

# A lamp's nodes read the point its light comes from, as Blender's: an area light's its place on its face from 0 to 1 by
# UV, turned, scaled and mirrored, a ball's the longitude and latitude of its normal, both their point in the world and
# in their own space, by Object and Generated, and their normal. Each lamp of a radiance of 1, seen in perspective,
# shows half and a share of the value where the view's ray meets it, a pixel's the mean over it, within 0.002 as above
def lamps_placed():
    global scene
    scene = opened('placed', sky=(0, 0, 0))
    scene.flex_samples = 256
    scene.camera = add(bpy.data.cameras.new('placed'), (0, 0, 0))
    scene.camera.data.angle = math.pi / 6
    at = numpy.stack(numpy.meshgrid(*[((numpy.arange(8 * SIZE) + 0.5) / 4 / SIZE - 1) * math.tan(math.pi / 12)] * 2),
        -1)
    ray = numpy.concatenate((at, -numpy.ones_like(at[..., :1])), -1)
    ray /= numpy.linalg.norm(ray, axis=-1, keepdims=True)
    turn = Matrix.Rotation(math.pi + 0.3, 4, 'X') @ Matrix.Rotation(0.2, 4, 'Y') @ Matrix.Rotation(0.7, 4, 'Z')
    side, center = Matrix.Rotation(1.3, 4, 'X') @ Matrix.Rotation(0.4, 4, 'Z'), numpy.array((0.2, 0.1, -5))
    for name, kind, matrix in (('face', 'AREA', turn @ Matrix.Diagonal((1.5, 1, 2, 1))),
            ('mirrored', 'AREA', turn @ Matrix.Diagonal((-1.5, 1, 2, 1))), ('ball', 'POINT', side)):
        light = bpy.data.lights.new('placed ' + name, kind)
        light.energy, light.use_nodes = 45 * math.pi if kind == 'AREA' else 16 * math.pi ** 2, True
        if kind == 'AREA': light.shape, light.size, light.size_y = 'RECTANGLE', 5, 6
        else: light.shadow_soft_size, light.use_soft_falloff = 2, False
        lamp = add(light, (0, 0, 0))
        lamp.matrix_world, lamp.visible_camera = Matrix.Translation(center) @ matrix, True
        bpy.context.view_layer.update()
        frame = numpy.array(lamp.matrix_world.to_3x3())
        if kind == 'AREA':
            normal = -frame[:, 2] / numpy.linalg.norm(frame[:, 2])
            point = ray * (center @ normal / (ray @ normal))[..., None]
            normal = numpy.broadcast_to(normal, point.shape)
        else:
            along = ray @ center
            point = ray * (along - numpy.sqrt(along ** 2 - center @ center + 4))[..., None]
            normal = (point - center) / 2
        own = (point - center) @ numpy.linalg.inv(frame).T
        x, y, z = numpy.moveaxis(own, -1, 0)
        flat = (x / 5 + 0.5, y / 6 + 0.5) if kind == 'AREA' else (0.5 - numpy.arctan2(x, y) / 2 / math.pi,
            1 - numpy.arccos(z / 2) / math.pi)
        tree = light.node_tree
        shown = tree.nodes.new('ShaderNodeVectorMath')
        shown.operation, shown.inputs[2].default_value = 'MULTIPLY_ADD', [0.5] * 3
        tree.links.new(shown.outputs[0], tree.nodes['Emission'].inputs['Color'])
        geometry, texture = tree.nodes.new('ShaderNodeNewGeometry'), tree.nodes.new('ShaderNodeTexCoord')
        for output, due, share in ((texture.outputs['UV'], numpy.stack((*flat, 0 * x), -1), 1),
                (texture.outputs['Object'], own, 1 / 16), (texture.outputs['Generated'], own, 1 / 16),
                (geometry.outputs['Position'], point, 1 / 16), (geometry.outputs['Normal'], normal, 1 / 2)):
            tree.links.new(output, shown.inputs[0])
            shown.inputs[1].default_value = [share] * 3
            due = (0.5 + share * due).reshape(SIZE, 8, SIZE, 8, 3).mean((1, 3))
            assert due.min() >= 0, (name, output.name, 'due')
            for preferences.device in ('OPTIX', 'VULKAN'):
                off = abs(render() - due)
                assert off.max() < 0.002, ('placed lamp', name, output.name, preferences.device, off.max((0, 1)))
        lamp.hide_render = True
    preferences.device = 'OPTIX'
lamps_placed()

# A picture on an area light and on a ball lights a floor alike by light samples alone, no bounce after them, and by
# paths that also meet the lamp, reused or not, as each reads it at the lamp's own point: each tile of 8 x 8 pixels
# holds 0.8 / pi of the irradiance summed over the lamp's face, whose picture is its UV, within 1 %, its chance at 1024
# samples a pixel well under half of that. Light paths too, on tiles of 16 x 16 at 16384 samples, as they scatter more,
# by 1.5 % a tile of 8 x 8 at 1024 below the area light; without the lamp's point they are 54 % off there in the mean
def lamps_pictured_lighting():
    global scene
    scene = opened('softbox', sky=(0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('softbox'), (0, 0, 10))
    scene.camera.data.angle = 2 * math.atan(0.2)  # 4 m of the floor; light paths need a perspective
    was, drew = flex.Flex.answer, set()  # The devices that drew, and why path traced
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    floor = plane('softbox floor', 0, size=20)
    floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (0.8, 0.8, 0.8, 1), 1
    floor.inputs['Specular IOR Level'].default_value = 0
    place = ((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * 4
    for name, kind, place_z in (('face', 'AREA', 1), ('ball', 'POINT', 2)):
        light = bpy.data.lights.new('softbox ' + name, kind)
        light.use_nodes, light.energy = True, 80 * math.pi if kind == 'AREA' else 40 * math.pi ** 2
        if kind == 'AREA': light.shape, light.size, light.size_y = 'RECTANGLE', 2, 1  # Of a radiance of 40, the ball 10
        else: light.shadow_soft_size, light.use_soft_falloff = 1, False
        tree = light.node_tree
        tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['UV'], tree.nodes['Emission'].inputs['Color'])
        lamp = add(light, (0, 0, place_z), (0, 0, 0.5))
        lamp.visible_camera = False
        p, q = ((numpy.mgrid[:192, :192] + 0.5) / 192).reshape(2, -1)
        if kind == 'AREA':
            own, normal, weight = numpy.stack((2 * p - 1, q - 0.5, 0 * p), -1), numpy.array(((0, 0, -1),)), 2 / 192 ** 2
            u, v = p, q
        else:
            z, turn = 2 * p - 1, 2 * math.pi * q
            own = normal = numpy.stack((numpy.sqrt(1 - z * z) * numpy.cos(turn), numpy.sqrt(1 - z * z)
                * numpy.sin(turn), z), -1)
            u, v = 0.5 - numpy.arctan2(own[:, 0], own[:, 1]) / 2 / math.pi, 1 - numpy.arccos(z) / math.pi
            weight = 4 * math.pi / 192 ** 2
        turned = numpy.array(Matrix.Rotation(0.5, 3, 'Z'))
        own, normal = own @ turned.T + (0, 0, place_z), normal @ turned.T
        due = numpy.empty((SIZE, SIZE, 3))
        for row, col in numpy.ndindex(SIZE, SIZE):
            to = own - (place[col], place[row], 0)
            square = (to * to).sum(-1)
            shed = numpy.maximum(-(to * normal).sum(-1), 0) * to[:, 2] / square ** 2 * weight
            due[row, col] = numpy.stack((u, v, 0 * u), -1).T @ shed
        due *= 0.8 / math.pi * (40 if kind == 'AREA' else 10)
        tiles = lambda image, n: image.reshape(SIZE // n, n, SIZE // n, n, 3).mean((1, 3))[..., :2]
        for preferences.device in ('OPTIX', 'VULKAN'):
            for way, bounces, scene.flex_restir, scene.flex_light_paths, scene.flex_samples, wide in (
                    ('samples alone', 0, False, False, 1024, 8), ('paths', 4, False, False, 1024, 8),
                    ('reused', 4, True, False, 1024, 8), ('light paths', 4, False, True, 16384, 16)):
                scene.cycles.max_bounces = bounces
                drew.clear()
                off = tiles(render(), wide) / tiles(due, wide) - 1
                assert abs(off).max() < 0.01, ('softbox', name, way, preferences.device, off.mean((0, 1)),
                    abs(off).max((0, 1)))
                assert drew == {(preferences.device,)}, ('softbox', name, way, 'drawn by', drew)
        lamp.hide_render = True
    preferences.device, flex.Flex.answer = 'OPTIX', was
lamps_pictured_lighting()

# A point and a spot lamp of size 0 are balls that shrink with a scene under 2.56 m: 8 cm above a floor of 10 cm, half
# of it under a sheet 4 cm up, seen by its shadow alone, the ball of a 256th of 10 cm throws the sheet's edge 0.4 mm
# wide to either side by similar triangles, and past that and a pixel of 0.6 mm the floor holds 0.8 / pi of the lamp's
# irradiance within 2 %, or none, 3 m off the world's origin. A viewport's moves keep the ball; exported anew it grows
# with another lamp's height too, and in a room of 3 m it is 1 cm to the bit
def lamps_small():
    global scene
    scene = opened('small', sky=(0, 0, 0))
    scene.flex_samples, scene.cycles.max_bounces = 256, 0
    scene.camera = add(bpy.data.cameras.new('small view'), (3, 0, 0.2))
    scene.camera.data.type, scene.camera.data.ortho_scale, scene.camera.data.clip_start = 'ORTHO', 0.04, 0.01
    floor = plane('small floor', 3, size=0.1)
    floor.inputs['Base Color'].default_value, floor.inputs['Roughness'].default_value = (0.8, 0.8, 0.8, 1), 1
    floor.inputs['Specular IOR Level'].default_value = 0
    plane('small sheet', 2.975, size=0.05)
    sheet = bpy.data.objects['small sheet']
    sheet.location.z, sheet.visible_camera = 0.04, False
    x, y = numpy.meshgrid(*[((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * 0.04] * 2)
    due = numpy.where(x > 0, 0.8 / math.pi / (4 * math.pi) * 0.08 / (x * x + y * y + 0.08 ** 2) ** 1.5, 0)
    clear = abs(x) > 0.1 / 256 + 0.04 / SIZE
    for kind in ('POINT', 'SPOT'):
        light = bpy.data.lights.new('small ' + kind, kind)
        light.energy, light.shadow_soft_size, light.use_soft_falloff = 1, 0, False
        if kind == 'SPOT': light.spot_size, light.spot_blend = 2, 0
        lamp = add(light, (3, 0, 0.08))
        for preferences.device in ('OPTIX', 'VULKAN'):
            off = abs(render().mean(-1) - due) / due.max()
            assert off[clear].max() < 0.02, ('small scene shadow', kind, preferences.device, off[clear].max(),
                [round(float(v), 3) for v in off.max(0)])
        lamp.hide_render = True
    preferences.device = 'OPTIX'
    lamp.hide_render = False
    ball = lambda exporter: exporter.lights[0][3]
    bpy.context.view_layer.update()
    exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
    assert abs(ball(exporter) * 256 / 0.1 - 1) < 1e-5, ('small scene ball', ball(exporter))
    high = bpy.data.objects['small POINT']  # Hidden, and not the last told
    high.location.z = 0.2
    bpy.context.view_layer.update()
    assert abs(ball(exported()) * 256 / 0.2 - 1) < 1e-5, 'high lamp ball'
    high.location.z = 0.08
    bpy.context.view_layer.update()
    exporter = exported(depsgraph)
    exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
    sheet.location.x = 6
    bpy.context.view_layer.update()
    exporter.start(updated(depsgraph, sheet))
    assert abs(ball(exporter) * 256 / 0.1 - 1) < 1e-5, ('small scene ball moved', ball(exporter))
    assert ball(exported()) == 0.01, 'room ball'
lamps_small()

# A mesh renders with the UV map marked for rendering, as in Cycles, not the one selected for editing: a plane's render
# map of a quarter everywhere is the one it exports
scene = opened('render uv')
scene.camera = add(bpy.data.cameras.new('render uv'), (0, 0, 2))
plane('render uv', 0, 0)
mesh = bpy.data.meshes['render uv']
quarter = mesh.uv_layers.new(name='render')
quarter.uv.foreach_set('vector', [0.25] * 2 * len(mesh.loops))
quarter.active_render, mesh.uv_layers.active = True, mesh.uv_layers[0]  # The grid's own UVs selected
exporter = exported()
piped = exporter.requests.getvalue()
header = numpy.frombuffer(piped, 'I', count=11)  # Mesh triangles, past the steps, instances and four columns before UVs
assert numpy.all(numpy.frombuffer(piped, 'f', count=6 * header[8], offset=44 + 16 * header[2]
    + tables(piped, 44 + 16 * header[2]) + 208 * header[9]
    + 36 * 4 * header[8])
    == 0.25), 'render uv map'

# The sun of a Multiple Scattering sky is one lamp, of its disc's size a sphere's far off, along its elevation and
# rotation, its power by its intensity; of no other sky, nor with its disc off. It stays where a mesh moves, and where a
# lamp of the sky node's name does, each one's rows piped by its own number; a new elevation arrives with a new scene
skies = bpy.context.window.scene = new('sky suns')
nodes = skies.world.node_tree.nodes
skies.world.node_tree.links.new((sky := nodes.new('ShaderNodeTexSky')).outputs[0], nodes['Background'].inputs['Color'])
def suns(exporter): return [exporter.lights[k:k + 4] for k in range(0, len(exporter.lights), 4)]
for kind in [item.identifier for item in sky.bl_rna.properties['sky_type'].enum_items]:
    for sky.sky_type, sky.sun_disc in ((kind, True), (kind, False)):
        assert len(suns(exported())) == (kind == 'MULTIPLE_SCATTERING' and sky.sun_disc), ('sky suns', kind)
sky.sky_type, sky.sun_disc, sky.sun_size, sky.sun_rotation = 'MULTIPLE_SCATTERING', True, math.radians(2), 0.7
powers = []
for sky.sun_elevation, sky.sun_intensity in ((1.2, 1), (1.2, 2), (0.3, 1)):
    ((*center, radius), _, (*_, power), _), = suns(exported())
    aim = [math.cos(sky.sun_elevation) * f(0.7) for f in (math.sin, math.cos)] + [math.sin(sky.sun_elevation)]
    assert numpy.allclose(numpy.array(center) / 1e9, aim, atol=1e-5), ('sky sun direction', center, aim)
    assert math.isclose(radius, 1e9 * math.sin(math.radians(1)), rel_tol=1e-5), ('sky sun size', radius)
    powers.append(power)
assert math.isclose(powers[1], 2 * powers[0], rel_tol=1e-5) and 0 < powers[2] < powers[0], ('sky sun power', powers)
bm = bmesh.new()
bmesh.ops.create_cube(bm)
bm.to_mesh(data := bpy.data.meshes.new('sky cube'))
cube, lamp = bpy.data.objects.new('sky cube', data), bpy.data.objects.new(sky.name, bpy.data.lights.new('l', 'POINT'))
for ob in (cube, lamp): skies.collection.objects.link(ob)
exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
for ob, count in ((cube, 0), (lamp, 2)):
    exporter.requests, ob.location.x = io.BytesIO(), 3
    bpy.context.view_layer.update()
    exporter.start(updated(depsgraph, ob))
    piped, fresh = exporter.requests.getvalue(), suns(exported(depsgraph))
    moves = [*struct.iter_unpack('<I16f', piped[len(piped) - 68 * count:])]
    assert struct.unpack_from('<I', piped)[0] == flex.UPDATE and struct.unpack_from('<I', piped, len(piped) - 68 * count
        - 4)[0] == count == len({k for k, *_ in moves}), ('beside a sky sun, moved', ob.name)
    assert all(numpy.allclose(rows, [x for row in fresh[k] for x in row], rtol=1e-5) for k, *rows in moves), (
        'lamps beside a sky sun', ob.name, moves)
exporter.requests, sky.sun_elevation = io.BytesIO(), 0.9
bpy.context.view_layer.update()
exporter.start(updated(depsgraph, skies.world, is_updated_transform=False, is_updated_shading=True))
assert struct.unpack_from('<I', exporter.requests.getvalue())[0] == flex.SCENE and any(math.isclose(rows[0][2] / 1e9,
    math.sin(0.9), rel_tol=1e-5) for rows in suns(exporter)), 'sky sun elevation'
# Mixed with another such sky, whose light its emission less that of its disc dark holds twice, each sun is half as
# strong, the same every way in the table it folds into; an update of a value evaluates no sky's table anew, one of a
# sky its own alone
mix, other = nodes.new('ShaderNodeMix'), nodes.new('ShaderNodeTexSky')
alone = suns(exported())[1][2][3]  # Past the lamp's
mix.data_type, mix.inputs[0].default_value, other.sun_elevation, other.sun_rotation = 'RGBA', 0.5, 0.4, 2
for source, target in ((sky.outputs[0], mix.inputs[6]), (other.outputs[0], mix.inputs[7]),
        (mix.outputs[2], nodes['Background'].inputs['Color'])): skies.world.node_tree.links.new(source, target)
mixed = [rows for rows in suns(exported()) if rows[0][3] > 1e6]
assert len(mixed) == 2 and any(math.isclose(rows[2][3], alone / 2, rel_tol=1e-3) for rows in mixed), ('mixed skies',
    alone, [rows[2][3] for rows in mixed])
flat = [f.values for f in flex.FOLDED.values() if isinstance(f.expression[1], numpy.ndarray)]  # The suns' programs'
assert len(flat) == 2 and all(values[0, 0, 0] > 0 and numpy.allclose(values, values[0, 0], rtol=1e-3) for values in
    flat), 'mixed suns the same every way'
sky.sun_disc = other.sun_disc = False
data.materials.append(bpy.data.materials.new('beside skies'))
exporter = exported()
exporter.start, exporter.requests = lambda depsgraph, *_: Viewport.engine.start(exporter, depsgraph), io.BytesIO()
for change, touched, held in ((lambda: setattr(data.materials[0].node_tree.nodes['Principled BSDF'].inputs['Roughness'],
        'default_value', 0.3), data.materials[0], 2), (lambda: setattr(other, 'air_density', 2), skies.world, 1)):
    before = [folded.values for folded in flex.FOLDED.values()]
    change()
    Viewport.engine.start(exporter, updated(bpy.context.evaluated_depsgraph_get(), touched, is_updated_transform=False))
    after = [folded.values for folded in flex.FOLDED.values()]
    assert len(before) == 2 and sum(any(a is b for b in before) for a in after) == held, ('mixed skies held', held)
bpy.context.window.scene = scene

def worked():  # The calls of Python functions an export of the scene makes, alike on any machine however busy, counted no
    calls = 0  # further than past 2^18: a second's work, a quarter of the 2^20 that a part taken anew each time comes to
    def counted(frame, event, _):
        nonlocal calls
        calls += event == 'call'
        if calls > 1 << 18: sys.setprofile(None)
    exporter, depsgraph = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0), \
        bpy.context.evaluated_depsgraph_get()
    sys.setprofile(counted)
    Viewport.engine.start(exporter, depsgraph)
    sys.setprofile(None)
    return calls
# A chain of mixes, each multiplying the last into itself at a factor of a half, which keeps it in both of the mix's
# terms, shares the first one's expression 2^20 times: folding, keying and summarizing each shared part once, and
# emitting its steps by keys hashed once, its export takes linear time, not exponential
scene = opened('chain')
scene.camera = add(bpy.data.cameras.new('chain'), (0, 0, 2))
chain = plane('chain', 0, 0)
last = chain.id_data.nodes.new('ShaderNodeTexNoise').outputs['Color']
for _ in range(20):
    mix = chain.id_data.nodes.new('ShaderNodeMix')  # Its color sockets: A 6, B 7, the result 2
    mix.data_type, mix.blend_type, mix.inputs[7].default_value = 'RGBA', 'MULTIPLY', (0.9, 0.8, 0.7, 1)
    mix.inputs['Factor'].default_value = 0.5  # 1 by default, whose fold leaves the last in one term alone
    chain.id_data.links.new(last, mix.inputs[6])
    last = mix.outputs[2]
chain.id_data.links.new(last, chain.inputs['Base Color'])
calls = worked()
print('CALLS', 'shared expressions once', calls, flush=True)
assert calls <= 1 << 18, ('shared expressions once', calls)
# An image read at a point of such a chain on the UV: measuring how fast the point moves along the UV, its parts
# taken at a UV each once and shared still, its export takes linear time too
read = plane('read', 2, 0)
last = read.id_data.nodes.new('ShaderNodeTexCoord').outputs['UV']
for _ in range(20):
    mix = read.id_data.nodes.new('ShaderNodeMix')
    mix.data_type, mix.blend_type, mix.inputs[7].default_value = 'RGBA', 'MULTIPLY', (0.9, 0.8, 0.7, 1)
    mix.inputs['Factor'].default_value = 0.5
    read.id_data.links.new(last, mix.inputs[6])
    last = mix.outputs[2]
image = read.id_data.nodes.new('ShaderNodeTexImage')
image.image = texture.image
read.id_data.links.new(last, image.inputs['Vector'])
read.id_data.links.new(image.outputs['Color'], read.inputs['Base Color'])
calls = worked()
print('CALLS', 'shared points once', calls, flush=True)
assert calls <= 1 << 18, ('shared points once', calls)

# Classroom's schoolDesk_wood rebuilt: one image three times under mappings and curves, mixed by the object's random
# number, overlaid with a color attribute and bumping its diffuse shader by the mix. It keeps 37 values for reuse but
# never more than 6 at once, so its slots are taken again as their last loads pass, and it exports and renders
scene = opened('slots')
scene.camera = add(bpy.data.cameras.new('slots'), (0, 0, 2))
desk = plane('desk', 0, 0)
tree, mesh = desk.id_data, bpy.data.objects['desk'].data
tree.nodes.remove(desk)
mesh.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER').data.foreach_set('color',
    numpy.random.default_rng(1).uniform(0, 1, 4 * len(mesh.loops)).astype('f'))
wood = bpy.data.images.new('wood', 8, 8)
wood.pixels.foreach_set(numpy.random.default_rng(2).uniform(0, 1, 4 * 64).astype('f'))
node = tree.nodes.new
link = lambda a, b: tree.links.new(a, b)
uv, info = node('ShaderNodeTexCoord').outputs['UV'], node('ShaderNodeObjectInfo').outputs['Random']
curves = []
for location, rotation, scale, points in (((0, 0, 0), (0, 0, 0), 0.9, ((0.518, 0.556), None, (0.527, 0.456), None)),
        ((0, 1.6, 0), (0, 0, 0), 0.8, ((0.518, 0.55), None, (0.523, 0.512), None)),
        ((0.7, 0, 0), (0.0349, 0, 0), 0.85, ((0.518, 0.556), None, (0.523, 0.512), (0.455, 0.425)))):
    mapping, image, curve = node('ShaderNodeMapping'), node('ShaderNodeTexImage'), node('ShaderNodeRGBCurve')
    mapping.vector_type, image.image, curve.inputs['Fac'].default_value = 'TEXTURE', wood, 0.9
    mapping.inputs['Location'].default_value, mapping.inputs['Rotation'].default_value = location, rotation
    mapping.inputs['Scale'].default_value = (scale, scale, 1)
    for k, point in enumerate(points):
        if point: curve.mapping.curves[k].points.new(*point)
    curve.mapping.update()
    link(uv, mapping.inputs['Vector']), link(mapping.outputs['Vector'], image.inputs['Vector'])
    link(image.outputs['Color'], curve.inputs['Color']), curves.append(curve.outputs['Color'])
mixes = []  # Of the mixes' color sockets: A 6, B 7, the result 2
for operation, threshold, a, b in (('LESS_THAN', 0.33, curves[0], curves[1]), ('GREATER_THAN', 0.66, None, curves[2])):
    math_, mix = node('ShaderNodeMath'), node('ShaderNodeMix')
    math_.operation, math_.inputs[1].default_value, mix.data_type = operation, threshold, 'RGBA'
    link(info, math_.inputs[0]), link(math_.outputs[0], mix.inputs['Factor'])
    link(a or mixes[-1], mix.inputs[6]), link(b, mix.inputs[7])
    mixes.append(mix.outputs[2])
overlay, attribute, bump, diffuse = (node(kind) for kind in ('ShaderNodeMix', 'ShaderNodeAttribute', 'ShaderNodeBump',
    'ShaderNodeBsdfDiffuse'))
overlay.data_type, overlay.blend_type, overlay.inputs['Factor'].default_value = 'RGBA', 'OVERLAY', 0.5
attribute.attribute_name, bump.inputs['Distance'].default_value = 'Col', 0.1
link(mixes[1], overlay.inputs[6]), link(attribute.outputs['Color'], overlay.inputs[7])
link(mixes[1], bump.inputs['Strength']), link(overlay.outputs[2], diffuse.inputs['Color'])
link(bump.outputs['Normal'], diffuse.inputs['Normal'])
link(diffuse.outputs['BSDF'], tree.get_output_node('CYCLES').inputs['Surface'])
Viewport.engine.start(types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0),
    bpy.context.evaluated_depsgraph_get())
seen = [render() for preferences.device in ('OPTIX', 'VULKAN')]
preferences.device, desks = device, numpy.array(seen)[:, 16:48, 16:48]  # The desk alone, off the sky about it
print('SLOTS', desks.mean((1, 2)), numpy.ptp(desks, (1, 2)), flush=True)
assert numpy.isfinite(seen).all() and desks.min() > 0 and numpy.ptp(desks, (1, 2)).min() > 0.01 and numpy.allclose(
    *desks.mean((1, 2)), atol=2e-3), 'values a program keeps for reuse'

# Values kept past the slots: 32 parts of a noise of the camera's point, which nothing bakes, summed into a height
# displacing by bump and summed again, the other way round, into the base color, live from the normal's bump, emitted
# first, to the base color: more at once than the slots hold. Those kept longest are computed again where read, so it
# exports, and renders as its sums folded, the noise
spill = plane('spill', 3, 0)
tree = spill.id_data
bpy.data.objects['spill'].active_material.displacement_method = 'BUMP'
noise, displacement = tree.nodes.new('ShaderNodeTexNoise'), tree.nodes.new('ShaderNodeDisplacement')
tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['Camera'], noise.inputs['Vector'])
noise = noise.outputs['Fac']
tree.links.new(displacement.outputs[0], tree.get_output_node('CYCLES').inputs['Displacement'])
def total(sockets):  # Their sum, in their order
    for socket in sockets[1:]:
        part = tree.nodes.new('ShaderNodeMath')
        tree.links.new(sockets[0], part.inputs[0]), tree.links.new(socket, part.inputs[1])
        sockets = [part.outputs[0]]
    return sockets[0]
parts = []
for k in range(1, 33):
    part = tree.nodes.new('ShaderNodeMath')
    part.operation, part.inputs[1].default_value = 'MULTIPLY', k / 528  # Summing to the noise
    tree.links.new(noise, part.inputs[0]), parts.append(part.outputs[0])
tree.links.new(total(parts), displacement.inputs['Height'])
tree.links.new(total(parts[::-1]), spill.inputs['Base Color'])
scene.camera.location.x = 3
kept, folded = [], []
for preferences.device in ('OPTIX', 'VULKAN'): kept.append(render())
tree.links.new(noise, displacement.inputs['Height']), tree.links.new(noise, spill.inputs['Base Color'])
for preferences.device in ('OPTIX', 'VULKAN'): folded.append(render())
preferences.device = device
assert numpy.allclose(kept, folded, atol=2e-3), ('values computed again past the slots',
    float(abs(numpy.subtract(kept, folded)).max()))

# Sheen under the white sky, on a sphere seen from 10 away: alone, a Sheen BSDF of roughness 0.5 returns at each
# view cosine its albedo there, by midpoint quadrature over the hemisphere, rising toward the rim where a diffuse stays
# flat; over the Principled BSDF's white diffuse by weight 1, what it receives, held as below
scene = new('sheen', sky=(1, 1, 1))
scene.camera = add(bpy.data.cameras.new('sheen'), (0, 0, 10))
scene.camera.data.angle = 2 * math.atan(0.12)
sheened = shape('sheened', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=128, v_segments=64, radius=1), (0, 0, 0))
bpy.data.meshes['sheened'].shade_smooth()
sheen = sheened.id_data.nodes.new('ShaderNodeBsdfSheen')
sheen.inputs['Color'].default_value, sheen.inputs['Roughness'].default_value = (1, 1, 1, 1), 0.5
sheened.id_data.links.new(sheen.outputs[0], sheened.id_data.get_output_node('CYCLES').inputs['Surface'])
theta, phi = numpy.meshgrid((numpy.arange(256) + 0.5) / 256 * math.pi / 2, (numpy.arange(512) + 0.5) / 512 * 2 * math.pi)
light = numpy.stack([numpy.sin(theta) * numpy.cos(phi), numpy.sin(theta) * numpy.sin(phi), numpy.cos(theta)], -1)
def albedo(mu):  # Of Charlie's distribution of roughness 0.5 by Ashikhmin's visibility, white
    half = light + (math.sqrt(1 - mu * mu), 0, mu)
    sine = 1 - (half[..., 2] / numpy.linalg.norm(half, axis=-1)) ** 2
    return (4 * sine / (2 * math.pi) / (4 * (light[..., 2] + mu - light[..., 2] * mu)) * light[..., 2]
        * numpy.sin(theta)).sum() * (math.pi / 2 / 256) * (2 * math.pi / 512)
albedos = [albedo(mu) for mu in numpy.linspace(0, 1, 33)]
# Through each pixel's point dx, dy off its centre: the view cosine on the sphere, else 0, and the albedo or sky's 1
def seen(dx, dy):
    u, v = (((numpy.arange(SIZE) + 0.5 + d) / SIZE * 2 - 1) * 0.12 for d in (dx, dy))
    ray = numpy.stack([*numpy.meshgrid(u, v), -numpy.ones((SIZE, SIZE))], -1)
    ray /= numpy.linalg.norm(ray, axis=-1, keepdims=True)
    toward = -10 * ray[..., 2]
    reach = toward ** 2 - 99
    hit = numpy.array((0, 0, 10)) + (toward - numpy.sqrt(numpy.clip(reach, 0, None)))[..., None] * ray
    cosine = numpy.where(reach > 0, -(hit * ray).sum(-1), 0)
    return cosine, numpy.where(reach > 0, numpy.interp(cosine, numpy.linspace(0, 1, 33), albedos), 1)
cosine, offsets = seen(0, 0)[0], (numpy.arange(16) + 0.5) / 16 - 0.5
# Each pixel's albedo over its area, as the renderer's box filter jitters its rays; its ring by its centre's cosine
expected = numpy.mean([seen(dx, dy)[1] for dx in offsets for dy in offsets], 0)
for preferences.device in ('OPTIX', 'VULKAN'):
    pixels = render().mean(-1)
    for low, high in ((0.9, 1), (0.4, 0.6), (0.15, 0.3)):
        ring = (cosine > low) & (cosine <= high)
        print('SHEEN', preferences.device, 'at cosines', low, high, pixels[ring].mean(), 'albedo',
            expected[ring].mean(), flush=True)
        assert numpy.isclose(pixels[ring].mean(), expected[ring].mean(), rtol=0.03), ('sheen albedo',
            preferences.device)
sheened.inputs['Base Color'].default_value, sheened.inputs['IOR'].default_value = (1, 1, 1, 1), 1
sheened.inputs['Sheen Weight'].default_value, sheened.inputs['Sheen Roughness'].default_value = 1, 0.5
sheened.id_data.links.new(sheened.outputs[0], sheened.id_data.get_output_node('CYCLES').inputs['Surface'])
# The furnace twice, sized by 16 independent renders (the sphere alone in a different cell of a 4 x 4 canvas each): with
# ReSTIR, as the scenes render, within 3 SD of one image, 0.014, of 1, which guards against reuse adding or losing
# light; without it, where one image spreads 0.0005, within 0.002 of the 1 it receives, 3 SD and the 0.0005 the fits
# of a sheen's albedo and of its mean leave, which guards the lobe's energy itself
for preferences.device in ('OPTIX', 'VULKAN'):
    furnaces = []
    for scene.flex_restir in (True, False): furnaces.append(render().mean(-1)[cosine > 0.15].mean())
    print('SHEEN furnace', preferences.device, 'ReSTIR on and off', furnaces, flush=True)
    assert abs(furnaces[0] - 1) <= 0.014 and abs(furnaces[1] - 1) <= 0.002, ('sheen furnace',
        preferences.device, furnaces)
scene.flex_restir, preferences.device = True, device
# The Sheen BSDF's Ashikhmin distribution, white on the same sphere: at each view cosine its
# albedo, D G / (4 cos) by midpoint quadrature over the hemisphere, of its roughness s, the node's Roughness;
# at s 0.6 almost none straight on and most of it toward the rim, on both backends; each pixel's over its area, as
# the sheen's, the sky's 1 past the rim; each ring within 3 SD of one image, as 16 independent renders (the sphere
# alone in a different cell of a 4 x 4 canvas each) spread
def velveted():  # The Sheen BSDF's Ashikhmin distribution
    def albedo(mu, s):  # D = exp(-cot² h / s²) / (pi s² sin⁴ h), G = min(1, 2 cos h min(cos v, cos l) / |v·h|)
        view = numpy.array((math.sqrt(1 - mu * mu), 0, mu))
        half = light + view
        half /= numpy.linalg.norm(half, axis=-1, keepdims=True)
        cos2 = half[..., 2] ** 2
        d = numpy.exp(-cos2 / (1 - cos2) / s ** 2) / (math.pi * s ** 2 * (1 - cos2) ** 2)
        g = numpy.minimum(1, 2 * half[..., 2] / numpy.abs(half @ view) * numpy.minimum(mu, light[..., 2]))
        return (d * g / (4 * mu) * numpy.sin(theta)).sum() * (math.pi / 2 / 256) * (2 * math.pi / 512)
    sheen.distribution = 'ASHIKHMIN'
    sheened.id_data.links.new(sheen.outputs[0], sheened.id_data.get_output_node('CYCLES').inputs['Surface'])
    cosines = numpy.maximum(numpy.linspace(0, 1, 33), 1e-3)
    for s in (0.6, 1):
        sheen.inputs['Roughness'].default_value = s
        table = [albedo(mu, s) for mu in cosines]
        due = numpy.mean([numpy.where(c > 0, numpy.interp(c, cosines, table), 1) for c in (seen(dx, dy)[0]
            for dx in offsets for dy in offsets)], 0)
        for preferences.device in ('OPTIX', 'VULKAN'):
            image = render().mean(-1)
            for (low, high), rtol in zip(((0.9, 1), (0.4, 0.6), (0.15, 0.3)), (0.04, 0.025, 0.045)):
                ring = (cosine > low) & (cosine <= high)
                print('VELVET', s, preferences.device, 'at cosines', low, high, image[ring].mean(), 'albedo',
                    due[ring].mean(), flush=True)
                assert numpy.isclose(image[ring].mean(), due[ring].mean(), rtol=rtol), ('velvet albedo', s, low)
    preferences.device = device
velveted()
# A rough diffuse, by the Diffuse BSDF's Roughness and Principled's Diffuse Roughness, its Roughness beside it unread by
# the diffuse, a linked one within 1, and mixed with a smooth one and with an Emission of none, whose half stays as
# rough: each strip under a sun 60 degrees off its normal, seen from 50 on the sun's side and from the other, returns
# Fujii's Oren-Nayar and the bounces between its facets (Portsmouth, Kutz and Hill 2024), up to 1.6 times the smooth
# one's light on the sun's side, less than half of it on the other
def roughened():
    rough = new('rough diffuse', 48, 16, (0, 0, 0))
    rough.cycles.max_bounces, rough.flex_denoise, color = 0, False, numpy.array((0.8, 0.4, 0.1))
    rough.collection.objects.link(camera := bpy.data.objects.new('rough camera', bpy.data.cameras.new('rough camera')))
    rough.collection.objects.link(sun := bpy.data.objects.new('rough sun', bpy.data.lights.new('rough sun', 'SUN')))
    rough.camera, camera.data.type, camera.data.ortho_scale = camera, 'ORTHO', 2
    view, light = math.radians(50), math.radians(60)
    camera.location, camera.rotation_euler.y = (5 * math.sin(view), 0, 5 * math.cos(view)), view
    sun.data.energy, sun.data.angle = math.pi, 0
    def due(r, side):  # Over its color's smooth return, the sun on the camera's side (1) or opposite (-1)
        a, mean = 1 / (1 + r * (0.5 - 2 / (3 * math.pi))), 2 / 3 - 28 / (15 * math.pi)
        lost = [1 - a * (1 + r / math.pi * (math.sin(t) * (t - math.sin(t) * math.cos(t)) + 2 / 3 * (math.tan(t) * (1
            - math.sin(t) ** 3) - math.sin(t)))) for t in (view, light)]
        t, mean = side * math.sin(view) * math.sin(light), a * (1 + r * mean)
        again = color * mean / (1 - color * (1 - mean)) * lost[0] * lost[1] / (1 - mean) if r else 0
        return a * (1 + r * t / (max(math.cos(view), math.cos(light)) if t > 0 else 1)) + again
    kinds = (('Diffuse', 1, 0), ('Principled', 0.5, 0.3), ('Principled', 0, 0.7), ('Principled', 3, 0.3), ('Mix', 1, 0),
        ('Emission', 1, 0))
    for k, (kind, r, gloss) in enumerate(kinds):
        sheet = bpy.data.meshes.new('rough diffuse')
        sheet.from_pydata([(x, (k + y) / 3 - 1, 0) for x, y in ((-3, 0), (3, 0), (3, 1), (-3, 1))], [],
            [(0, 1, 2, 3)])
        sheet.materials.append(material := bpy.data.materials.new('rough diffuse'))
        tree = material.node_tree
        shader = tree.nodes['Principled BSDF'] if kind == 'Principled' else tree.nodes.new('ShaderNodeBsdfDiffuse')
        shader.inputs[0].default_value = *color, 1
        if kind == 'Principled':
            shader.inputs['Roughness'].default_value, shader.inputs['Specular IOR Level'].default_value = gloss, 0
        slot = shader.inputs['Diffuse Roughness' if kind == 'Principled' else 'Roughness']
        if r > 1:
            (value := tree.nodes.new('ShaderNodeValue')).outputs[0].default_value = r
            tree.links.new(value.outputs[0], slot)
        else: slot.default_value = r
        out = shader.outputs[0]
        if kind in ('Mix', 'Emission'):
            other = tree.nodes.new('ShaderNodeBsdfDiffuse' if kind == 'Mix' else 'ShaderNodeEmission')
            other.inputs[0].default_value, both = (*color, 1), tree.nodes.new('ShaderNodeMixShader')
            other.inputs[1].default_value = 0  # A smooth diffuse, and an Emission of no strength
            for n, half in enumerate((out, other.outputs[0])): tree.links.new(half, both.inputs[n + 1])
            out = both.outputs[0]
        tree.links.new(out, tree.nodes['Material Output'].inputs['Surface'])
        rough.collection.objects.link(bpy.data.objects.new('rough diffuse', sheet))
    for preferences.device in ('OPTIX', 'VULKAN'):
        for rough.flex_restir, side in ((False, 1), (False, -1), (True, 1)):
            sun.rotation_euler.y = side * light
            halves = {'Mix': (due(1, side) + 1) / 2, 'Emission': due(1, side) / 2}
            wanted = [color * math.cos(light) * halves.get(kind, due(min(r, 1), side)) for kind, r, _ in kinds]
            image = render(rough, 48)
            seen = [image[8 * k + 2:8 * k + 6].mean((0, 1)) for k in range(len(kinds))]
            print('ROUGH DIFFUSE', preferences.device, 'ReSTIR', rough.flex_restir, 'side', side, numpy.round(seen, 4)
                .tolist(), 'of', numpy.round(wanted, 4).tolist(), flush=True)
            assert numpy.allclose(seen, wanted, rtol=0.005), ('rough diffuse', preferences.device, side)
    preferences.device = device
    bpy.data.scenes.remove(rough)
roughened()
# White under a clear gloss, a coat, a sheen and all three takes no light, so it gives back the 1 it receives of a sun 10
# degrees over the horizon, within 1.5 %, of which the coat still loses up to 1.1 %, where it gave up to 1.39: the plane
# lights a small white card facing it by all it sends up, pi of the sun's light on it, so that the card reads that share;
# path traced, without and with ReSTIR
def layers_low():
    global scene
    shown, kept, scene = scene, bpy.context.window.scene, opened('layers low', (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.cycles.max_bounces = 256, False, 2
    scene.camera = add(bpy.data.cameras.new('layers low'), (0, 0, 0.5), (math.pi, 0, 0))
    scene.camera.data.angle = 0.02
    sun = add(bpy.data.lights.new('layers low', 'SUN'), (0, 0, 9), (0, math.radians(80), 0)).data
    sun.energy, sun.angle, seen = math.pi / math.sin(math.radians(10)), 0, []
    plane, card = (shape(f'layers low {name}', lambda bm: bmesh.ops.create_grid(bm, size=size), (0, 0, height)) for name,
        size, height in (('plane', 2000, 0), ('card', 0.01, 1)))
    for name, value in (('Base Color', (1, 1, 1, 1)), ('Coat Roughness', 0.3), ('Sheen Roughness', 0.5)):
        plane.inputs[name].default_value = value
    card.inputs['Base Color'].default_value, card.inputs['Specular IOR Level'].default_value = (1, 1, 1, 1), 0
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name, gloss, level, coat, sheen in (('bare', 1, 0, 0, 0), ('gloss', 0.3, 0.5, 0, 0), ('rougher gloss', 0.5, 0.5,
                0, 0), ('coat', 1, 0, 1, 0), ('coat on gloss', 0.5, 0.5, 1, 0), ('sheen', 1, 0, 0, 1), ('sheen on gloss',
                0.5, 0.5, 0, 1), ('all', 0.5, 0.5, 1, 1)):
            for input, value in (('Roughness', gloss), ('Specular IOR Level', level), ('Coat Weight', coat),
                    ('Sheen Weight', sheen)): plane.inputs[input].default_value = value
            for scene.flex_restir in (False, True):
                seen.append((module['device'](), name, scene.flex_restir, float(render().mean())))
                print('LAYERS LOW', *seen[-1], 'due 1', flush=True)
    preferences.device, scene, bpy.context.window.scene = device, shown, kept
    assert all(abs(light - 1) < 0.015 for *_, light in seen), ('layers low', seen)
layers_low()
# A coat, a sheen, a brushed metal and a translucent leaf together, all white under an even sky of 1, send on what they
# receive, so that every pixel reads 1, within 2 % on the mean, of which the coat still loses up to 1.1 %. On Vulkan no
# such scene came back from NVIDIA's driver, though each lobe's own did
def lobes_together():
    global scene
    shown, kept, scene, seen = scene, bpy.context.window.scene, opened('lobes together', (1, 1, 1)), []
    scene.flex_samples, scene.flex_denoise, scene.cycles.max_bounces = 256, False, 64
    scene.camera = add(bpy.data.cameras.new('lobes together'), (0, -6, 3), (1.2, 0, 0))
    def white(name, create, location, **values):
        inputs = shape(f'lobes {name}', create, location).inputs
        for input, value in {'Base Color': (1, 1, 1, 1), **values}.items(): inputs[input].default_value = value
        return inputs[0].node.id_data
    ball = lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1)
    white('floor', lambda bm: bmesh.ops.create_grid(bm, size=6), (0, 0, -1), **{'Roughness': 0.6, 'Sheen Weight': 1,
        'Sheen Roughness': 0.4})
    white('coated', ball, (-1.2, 0, 0), **{'Coat Weight': 1, 'Coat Roughness': 0.1})
    white('brushed', ball, (1.2, 0, 0), **{'Metallic': 1, 'Roughness': 0.35, 'Anisotropic': 0.7})
    tree = white('leaf', lambda bm: bmesh.ops.create_cube(bm, size=0.6), (0, -2, -0.5))
    leaf = tree.nodes.new('ShaderNodeBsdfTranslucent')
    leaf.inputs['Color'].default_value = (1, 1, 1, 1)
    tree.links.new(leaf.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.flex_light_paths in (False, True):
            seen.append((module['device'](), scene.flex_light_paths, float(render().mean())))
            print('LOBES TOGETHER', *seen[-1], 'due 1', flush=True)
    preferences.device, scene, bpy.context.window.scene = device, shown, kept
    assert all(abs(light - 1) < 0.02 for *_, light in seen), ('lobes together', seen)
lobes_together()
# A sheen bounce reads Light Path's Is Diffuse Ray and Is Reflection Ray as 1 and Is Glossy Ray as 0, as when the sheen
# rode the diffuse lobe's samples. Its sphere fills the view and the white sky is not light-sampled, so only rays
# leaving the sheen reach the sky: scaled by the first two, max(output, 0), it renders as scaled by max(output, 1),
# bit for bit, the same steps on the same random numbers; scaled by the third, black
def sheen_path():  # Light Path on a sheen bounce
    lit = new('sheen path', sky=(1, 1, 1))
    lit.flex_samples, lit.flex_restir, lit.world.flex_sample_light = 16, False, False
    lit.camera = bpy.data.objects.new('sheen path', bpy.data.cameras.new('sheen path'))
    lit.camera.location, lit.camera.data.type, lit.camera.data.ortho_scale = (0, 0, 3), 'ORTHO', 1
    lit.collection.objects.link(lit.camera)
    lit.collection.objects.link(bpy.data.objects.new('sheen path', bpy.data.meshes['sheened']))
    nodes, links = lit.world.node_tree.nodes, lit.world.node_tree.links
    ray, floor = nodes.new('ShaderNodeLightPath'), nodes.new('ShaderNodeMath')
    floor.operation = 'MAXIMUM'
    links.new(floor.outputs[0], nodes['Background'].inputs['Strength'])
    sheen.distribution, sheen.inputs['Roughness'].default_value = 'MICROFIBER', 0.5
    sheened.id_data.links.new(sheen.outputs[0], sheened.id_data.get_output_node('CYCLES').inputs['Surface'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = {}
        for output, least in (('Is Glossy Ray', 1), ('Is Diffuse Ray', 0), ('Is Reflection Ray', 0),
                ('Is Glossy Ray', 0)):
            links.new(ray.outputs[output], floor.inputs[0])
            floor.inputs[1].default_value = least
            seen[output, least] = render(lit)
        whole = seen['Is Glossy Ray', 1]
        assert whole.any() and numpy.array_equal(seen['Is Diffuse Ray', 0], whole) and numpy.array_equal(seen[
            'Is Reflection Ray', 0], whole) and not seen['Is Glossy Ray', 0].any(), ('sheen path', preferences.device,
            {k: v.mean() for k, v in seen.items()})
    preferences.device = device
sheen_path()

# A world reading Light Path lights a glossy sphere alike through its sampled sky and its escaping rays: a white sky of
# strength 1 to diffuse rays and 0.5 to every other, over a white dielectric sphere of roughness 0.4 and IOR 1.5 seen
# whole by an orthographic camera, its disk's mean with Sample World Light within 1% of the mean without, on both
# backends; a sky sample asked the world as the camera sees it lit the diffuse lobe at the camera's 0.5, not 1. So too
# for a sky of strength 1 to rays of Ray Depth below 2.5 and 0.5 to deeper: a sky sample from the sphere asks the world
# at the depth its escapes reach it at, 2, not 3
def world_by_lobe():  # A sampled sky's world per lobe
    lit = new('world by lobe', sky=(1, 1, 1))
    lit.flex_samples, lit.flex_restir = 256, False
    lit.camera = bpy.data.objects.new('world by lobe', bpy.data.cameras.new('world by lobe'))
    lit.camera.location, lit.camera.data.type, lit.camera.data.ortho_scale = (0, 0, 3), 'ORTHO', 1
    lit.collection.objects.link(lit.camera)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=0.4)
    bm.to_mesh(mesh := bpy.data.meshes.new('world by lobe')), bm.free()
    mesh.shade_smooth()
    mesh.materials.append(glossy := bpy.data.materials.new('world by lobe'))
    bsdf = glossy.node_tree.nodes['Principled BSDF']
    bsdf.inputs['Base Color'].default_value, bsdf.inputs['Roughness'].default_value = (1, 1, 1, 1), 0.4
    bsdf.inputs['IOR'].default_value = 1.5
    lit.collection.objects.link(bpy.data.objects.new('world by lobe', mesh))
    nodes, links = lit.world.node_tree.nodes, lit.world.node_tree.links
    half = nodes.new('ShaderNodeMath')
    half.operation, half.inputs[1].default_value, half.inputs[2].default_value = 'MULTIPLY_ADD', 0.5, 0.5
    path, early = nodes.new('ShaderNodeLightPath'), nodes.new('ShaderNodeMath')
    early.operation, early.inputs[1].default_value = 'LESS_THAN', 2.5
    links.new(path.outputs['Ray Depth'], early.inputs[0])
    links.new(half.outputs[0], nodes['Background'].inputs['Strength'])
    x, y = numpy.meshgrid(numpy.arange(SIZE) + 0.5, numpy.arange(SIZE) + 0.5)
    disk = numpy.hypot(x - SIZE / 2, y - SIZE / 2) < 0.35 * SIZE  # Inside the sphere's silhouette of radius 0.4
    for read in (path.outputs['Is Diffuse Ray'], early.outputs[0]):
        links.new(read, half.inputs[0])
        for preferences.device in ('OPTIX', 'VULKAN'):
            means = []
            for lit.world.flex_sample_light in (True, False):
                means.append(render(lit).mean(2)[disk].mean())
            assert abs(means[0] / means[1] - 1) < 0.01, ('world by lobe', read.name, preferences.device, means)
    preferences.device = device
world_by_lobe()

def mixed(name, other):  # A pane's material: Glass of IOR 1.45 mixed 0.2 with the other closure's node mixed 0.8
    material = bpy.data.materials.new(name)
    nodes, links = material.node_tree.nodes, material.node_tree.links
    nodes.remove(nodes['Principled BSDF'])
    glass, mix = nodes.new('ShaderNodeBsdfGlass'), nodes.new('ShaderNodeMixShader')
    glass.inputs['IOR'].default_value, glass.inputs['Roughness'].default_value, mix.inputs[0].default_value = 1.45, 0, 0.8
    links.new(glass.outputs[0], mix.inputs[1]), links.new(nodes.new(other).outputs[0], mix.inputs[2])
    links.new(mix.outputs[0], material.node_tree.nodes['Material Output'].inputs['Surface'])
    return material

# A mix is opaque to shadow rays only where each of its closures is: Glass of IOR 1.45 mixed with Transparent passes
# the Transparent share, Glass mixed with Glass passes none; the row's blended IOR (1.09) marks neither
def mixed_opacity():  # A mix's opaque mark
    shown, kept = bpy.context.window.scene, opened('mixed opacity')
    marks, shade = {}, flex.shade
    def spied(material, program, *args):  # The mark of the row a material's mix programs, the one given its closures
        def read(*rows, **kwargs):
            made = program(*rows, **kwargs)
            if kwargs.get('prefix'): marks[material.name] = made[2] & 1
            return made
        return shade(material, read, *args)
    flex.shade = spied
    for x, other in ((-1, 'ShaderNodeBsdfTransparent'), (1, 'ShaderNodeBsdfGlass')):
        bm = bmesh.new()
        bmesh.ops.create_grid(bm, size=0.5)
        bm.to_mesh(data := bpy.data.meshes.new(f'mixed opacity {other}')), bm.free()
        data.materials.append(mixed(f'mixed opacity {other}', other))
        kept.collection.objects.link(ob := bpy.data.objects.new(data.name, data))
        ob.location.x = x
    exported()
    flex.shade, bpy.context.window.scene = shade, shown
    assert marks == {'mixed opacity ShaderNodeBsdfTransparent': 0, 'mixed opacity ShaderNodeBsdfGlass': 1}, \
        ('mixed opacity', marks)
mixed_opacity()

# Only what no light passes whatever the point is marked solid, bit 7: not a surface of an alpha or a transmission, a
# value's or a node's, nor hair's fibers, and a value edited marks it anew; also where the object casts no shadows
def solid_marks():
    global scene
    shown, kept = scene, bpy.context.window.scene
    scene = opened('solid')
    surface, material = plane('solid', 0), bpy.data.materials['solid']
    marks = [(exporter := exported()).shape[1][-1][1] >> 7]
    exporter.start = lambda *args: Viewport.engine.start(exporter, *args)
    for name, value in (('Alpha', 0.5), ('Alpha', 1), ('Transmission Weight', 0.5), ('Transmission Weight', 0)):
        surface.inputs[name].default_value, exporter.requests = value, io.BytesIO()
        Viewport.engine.start(exporter, updated(bpy.context.evaluated_depsgraph_get(), material,
            is_updated_transform=False))
        marks.append(exporter.shape[1][-1][1] >> 7)
    for bpy.data.objects['solid'].visible_shadow in (False, True):  # As piped
        marks.append(set(rows_of(exported().requests.getvalue())[:, 3] >> 7 & 1) == {1})
    noise = material.node_tree.nodes.new('ShaderNodeTexNoise')
    for name in ('Alpha', 'Transmission Weight'):
        link = material.node_tree.links.new(noise.outputs['Fac'], surface.inputs[name])
        marks.append(exported().shape[1][-1][1] >> 7), material.node_tree.links.remove(link)
    mix, other = (material.node_tree.nodes.new(f'ShaderNode{kind}') for kind in ('MixShader', 'BsdfPrincipled'))
    for k, node in enumerate((surface, other), 1): material.node_tree.links.new(node.outputs[0], mix.inputs[k])
    material.node_tree.links.new(mix.outputs[0], material.node_tree.nodes['Material Output'].inputs['Surface'])
    for alpha in (1, 0.5):  # Two closures mixed, each whole or each passing half the light
        for node in (surface, other): node.inputs['Alpha'].default_value = alpha
        marks.append(exported().shape[1][-1][1] >> 7)
    material.node_tree.links.new(material.node_tree.nodes.new('ShaderNodeBsdfHairPrincipled').outputs[0],
        material.node_tree.nodes['Material Output'].inputs['Surface'])
    marks.append(exported().shape[1][-1][1] >> 7)
    scene, bpy.context.window.scene = shown, kept
    assert marks == [1, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0], ('solid marks', marks)
solid_marks()

# Shadow rays pass a mix by each closure's own IOR, as its bounces do: a white floor under a pane of Glass of IOR 1.45
# mixed 0.2 with Transparent in a white sky, seen from under the pane by an orthographic camera, reads alike within 2%
# with Sample World Light and without, on both backends; shadow rays that took the mix's blended IOR of 1.09, or its
# opaque mark, passed none of the Transparent share, and the floor read dark where the sky lit it through its samples
def mixed_shadows():  # A mix's shadow rays
    lit = new('mixed shadows', sky=(1, 1, 1))
    lit.flex_samples, lit.flex_restir = 256, False
    lit.camera = bpy.data.objects.new('mixed shadows', bpy.data.cameras.new('mixed shadows'))
    lit.camera.location, lit.camera.data.type, lit.camera.data.ortho_scale = (0, 0, 0.5), 'ORTHO', 1
    lit.collection.objects.link(lit.camera)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=2)
    bm.to_mesh(floor := bpy.data.meshes.new('mixed shadows floor')), bm.free()
    floor.materials.append(white := bpy.data.materials.new('mixed shadows floor'))
    white.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.8, 0.8, 0.8, 1)
    lit.collection.objects.link(bpy.data.objects.new('mixed shadows floor', floor))
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Diagonal((3, 3, 0.02, 1)))
    bm.to_mesh(pane := bpy.data.meshes.new('mixed shadows pane')), bm.free()
    pane.materials.append(mixed('mixed shadows pane', 'ShaderNodeBsdfTransparent'))
    lit.collection.objects.link(placed := bpy.data.objects.new('mixed shadows pane', pane))
    placed.location.z = 1
    nodes, links = lit.world.node_tree.nodes, lit.world.node_tree.links  # Strength max(Is Camera Ray, 1): the same
    ray, floor = nodes.new('ShaderNodeLightPath'), nodes.new('ShaderNodeMath')  # white sky, an expression the world's
    floor.operation, floor.inputs[1].default_value = 'MAXIMUM', 1  # light sampling samples
    links.new(ray.outputs['Is Camera Ray'], floor.inputs[0]), links.new(floor.outputs[0], nodes['Background'].inputs[1])
    for preferences.device in ('OPTIX', 'VULKAN'):
        means = []
        for lit.world.flex_sample_light in (True, False):
            means.append(render(lit).mean())
        assert abs(means[0] / means[1] - 1) < 0.02, ('mixed shadows', preferences.device, means)
    preferences.device = device
mixed_shadows()

# Rough metal under the white sky gives back what its microfacets lose between them, at most what it receives: a unit
# sphere of white or coloured metal seen from 10 away reads, over its pixels of view cosine above 0.15, 1 where it is
# white, which takes no light, and else what a walk from facet to facet of GGX's surface under Smith's masking (Heitz et
# al. 2016) leaves of it, Schlick's Fresnel at each, to 1e-4; each by 3 SD of one image as 16 independent renders spread
# (the sphere alone in a different cell of a 4 x 4 canvas each), per channel
def metal_furnace():  # Rough metal's furnace
    lit = new('metal furnace', sky=(1, 1, 1))
    lit.camera = bpy.data.objects.new('metal furnace', bpy.data.cameras.new('metal furnace'))
    lit.camera.location, lit.camera.data.angle = (0, 0, 10), 2 * math.atan(0.12)
    lit.collection.objects.link(lit.camera)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=128, v_segments=64, radius=1)
    bm.to_mesh(mesh := bpy.data.meshes.new('metal furnace'))
    mesh.shade_smooth()
    lit.collection.objects.link(bpy.data.objects.new('metal furnace', mesh))
    mesh.materials.append(material := bpy.data.materials.new('metal furnace'))
    metal = material.node_tree.nodes['Principled BSDF']
    metal.inputs['Metallic'].default_value = 1
    facing = cosine > 0.15  # The sheen rows' view cosines, of the same sphere seen the same way
    due = {((1, 1, 1), 0.25): 1, ((1, 1, 1), 0.5): 1, ((1, 1, 1), 1): 1,
        ((0.9, 0.5, 0.2), 0.25): (0.9027, 0.5149, 0.2252), ((0.9, 0.5, 0.2), 0.5): (0.8928, 0.4848, 0.1991),
        ((0.9, 0.5, 0.2), 1): (0.8216, 0.3226, 0.1025)}
    # 3 SD of one image per channel, as the 16 renders measured
    margin = {((1, 1, 1), 0.25): 0.0133, ((1, 1, 1), 0.5): 0.0267, ((1, 1, 1), 1): 0.0094,
        ((0.9, 0.5, 0.2), 0.25): (0.0141, 0.0078, 0.0031), ((0.9, 0.5, 0.2), 0.5): (0.0204, 0.0109, 0.0042),
        ((0.9, 0.5, 0.2), 1): (0.0082, 0.0029, 0.0009)}
    for preferences.device in ('OPTIX', 'VULKAN'):
        for (color, roughness), given in due.items():
            metal.inputs['Base Color'].default_value, metal.inputs['Roughness'].default_value = (*color, 1), roughness
            seen = render(lit)[facing].mean(0)
            print('METAL furnace', preferences.device, color, roughness, seen, 'due', given, flush=True)
            assert (abs(seen - given) <= margin[color, roughness]).all(), ('metal furnace', preferences.device, color,
                roughness, seen, given)
    preferences.device = device
metal_furnace()

# Rough white glass takes no light: whatever its facets stop bounces on until it leaves, so a ball and a pane of it
# under a white sky of 1 read 1 in every pixel, of roughness 0.3 and 1, path traced by as many bounces as asked, and
# bidirectionally as path traced by 30, but for chance: each of a pixel's 1024 paths ended by the bounces takes 1/1024, so
# where both pictures lose n of them they lie within 5 sqrt(n) of one another, and one more for the file's rounding
def rough_glass():  # Rough glass's furnace
    shown, was, drew = bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew, and why path traced
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    cases = []
    for name, create in (('ball', lambda bm: bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1)), ('pane',
            lambda bm: bmesh.ops.scale(bm, vec=(3, 3, 0.2), verts=bmesh.ops.create_cube(bm, size=1)['verts']))):
        lit = opened('rough glass ' + name, (1, 1, 1))
        lit.render.resolution_x = lit.render.resolution_y = 32
        lit.flex_restir, lit.flex_denoise, lit.flex_samples = False, False, 1024
        for kind in ('max', 'glossy', 'transmission'): setattr(lit.cycles, kind + '_bounces', 1024)
        bm = bmesh.new()
        create(bm)
        bm.to_mesh(mesh := bpy.data.meshes.new(lit.name))
        mesh.materials.append(material := bpy.data.materials.new(lit.name))
        glass = material.node_tree.nodes.new('ShaderNodeBsdfGlass')
        glass.inputs['Color'].default_value, glass.inputs['IOR'].default_value = (1, 1, 1, 1), 1.5
        material.node_tree.links.new(glass.outputs[0], material.node_tree.nodes['Material Output'].inputs['Surface'])
        lit.collection.objects.link(bpy.data.objects.new(lit.name, mesh))
        lit.camera = add(bpy.data.cameras.new(lit.name), (0, -2, 3), (math.atan2(2, 3), 0, 0), into=lit)
        lit.camera.data.angle = 0.6  # In perspective, or light paths fall back
        cases.append((lit, glass.inputs['Roughness']))
    for preferences.device in ('OPTIX', 'VULKAN'):
        for lit, roughness in cases:
            for roughness.default_value in (0.3, 1):
                pictures = []
                for lit.flex_light_paths, lit.cycles.max_bounces in ((False, 1024), (False, 30), (True, 1024)):
                    drew.clear()
                    pictures.append(seen := render(lit, 32))
                    print('ROUGH GLASS', *drew, lit.name, round(roughness.default_value, 1), 'light paths',
                        lit.flex_light_paths, lit.cycles.max_bounces, 'mean', seen.mean(), 'from', seen.min(), 'to',
                        seen.max(), flush=True)
                    assert drew == {(preferences.device,)}, (lit.name, *drew)
                whole, ended, light = pictures  # Light paths take 30 bounces at most: past them as much light is lost
                chance = (5 * (numpy.maximum(2 - light - ended, 0) * 1024) ** 0.5 + 1) / 1024
                print('ROUGH GLASS', 'at most', (abs(light - ended) / chance).max(), 'of its chance', flush=True)
                assert abs(whole - 1).max() < 0.01 and (abs(light - ended) <= chance).all() and abs(light.mean() -
                    ended.mean()) < 0.001, (lit.name, preferences.device, roughness.default_value, [(seen.mean(), seen.min(),
                    seen.max()) for seen in pictures])
    flex.Flex.answer, preferences.device, bpy.context.window.scene = was, device, shown
rough_glass()
# Bidirectional tracing gives the light there is, due by hand and not by path tracing: the top of a white ball under a
# white sky of 1, which gives it 1, and a ball lamp of radius r = 0.5 at d = 2 above it, radiance W / (4 PI^2 r^2) = 16,
# (r / d)^2 of whose radiance it returns, 1 again: 2; and inside a closed grey ball lit from its center by 4 PI^2 W,
# which sends on half of what it receives, 0.5 / (1 - 0.5) = 1, of many bounces; falling back to path tracing nowhere
def by_hand():  # Bidirectional tracing's light
    shown, was, drew = bpy.context.window.scene, flex.Flex.answer, set()  # The devices that drew, and why path traced
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    cases = []
    for name, sky, color, lamp, radius, energy, eye, turned, due in (
            ('ball', 1, 1, 3, 0.5, 16 * math.pi ** 2, (0, 0, 2), 0, 2),
            ('room', 0, 0.5, 0, 0.05, 4 * math.pi ** 2, (0, 0, 0.5), math.pi, 1)):
        lit = opened('by hand ' + name, (sky, sky, sky))
        lit.render.resolution_x = lit.render.resolution_y = 32
        lit.flex_restir, lit.flex_denoise, lit.flex_light_paths, lit.flex_samples = False, False, True, 1024
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=5, radius=1)
        bm.to_mesh(mesh := bpy.data.meshes.new(lit.name))
        mesh.shade_smooth()
        mesh.materials.append(material := bpy.data.materials.new(lit.name))
        matte = material.node_tree.nodes['Principled BSDF'].inputs
        matte['Base Color'].default_value, matte['IOR'].default_value = (color, color, color, 1), 1  # No reflection
        lit.collection.objects.link(bpy.data.objects.new(lit.name, mesh))
        light = add(bpy.data.lights.new(lit.name, 'POINT'), (0, 0, lamp), into=lit).data
        light.shadow_soft_size, light.energy, light.use_soft_falloff = radius, energy, False  # A ball
        lit.camera = add(bpy.data.cameras.new(lit.name), eye, (turned, 0, 0), into=lit)
        lit.camera.data.angle, lit.camera.data.clip_start = 0.1, 0.01  # In perspective, or light paths fall back
        cases.append((lit, due))
    for preferences.device in ('OPTIX', 'VULKAN'):
        for lit, due in cases:
            drew.clear()
            seen = render(lit, 32).mean((0, 1))
            print('BY HAND', *drew, lit.name, seen, 'due', due, flush=True)
            assert drew == {(preferences.device,)} and abs(seen / due - 1).max() < 0.01, (lit.name, *drew, seen, due)
    flex.Flex.answer, preferences.device, bpy.context.window.scene = was, device, shown
by_hand()
# Four faces under light whose due value is known by hand, on both backends. White under a white sky, seen at a cosine of
# 0.5: metal that transmits too stays opaque metal, and half metal, half glass their mean, as Principled blends them, none
# more than it receives. Closed clear glass of colour C straight on, thin and thick: sqrt(C) at each crossing and nothing
# along the way, R + (1 - R) C for the R = 0.04 its faces reflect, all orders summed. A white matte face of a normal
# painted into it, under a sun of irradiance pi square to its rays: what an endless groove of that normal and its mirror
# image sends, sides of 60 degrees, by the radiosity of both in 1000 strips, their shares by crossed strings, 0 with the
# sun behind the face; the cosine alone where the normal faces the view from under the face; path traced and
# bidirectionally
def known_faces():
    was, drew = module['Flex'].answer, set()  # The devices that drew, and why path traced where light paths are asked
    module['Flex'].answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    def staged(name, sky, toward, samples, angle=0):  # Orthographic unless of an angle, which light paths need
        lit = new(name, 32, samples, (sky,) * 3)
        lit.cycles.max_bounces, lit.flex_restir, lit.flex_denoise = 12, False, False
        lit.camera = bpy.data.objects.new(name, bpy.data.cameras.new(name))
        lit.collection.objects.link(lit.camera)
        lit.camera.data.type, lit.camera.data.ortho_scale = 'PERSP' if angle else 'ORTHO', 0.1
        if angle: lit.camera.data.angle = angle
        lit.camera.location = Vector(toward) * 5
        lit.camera.rotation_euler = Vector(toward).to_track_quat('Z', 'Y').to_euler()
        return lit
    def faced(lit, name, create):
        bm = bmesh.new()
        create(bm)
        bm.to_mesh(mesh := bpy.data.meshes.new(name))
        mesh.materials.append(material := bpy.data.materials.new(name))
        lit.collection.objects.link(ob := bpy.data.objects.new(name, mesh))
        return ob, material.node_tree.nodes['Principled BSDF']
    def drawn(lit, *what):
        drew.clear()
        seen = render(lit, 32).mean((0, 1))
        print('KNOWN FACES', drew, *what, seen, flush=True)
        assert drew == {(preferences.device,)}, ('another device drew, or paths in place of light paths', drew)
        return seen
    square = lambda bm: bmesh.ops.create_grid(bm, size=1)
    blend, clear = staged('metal and glass', 1, (0.75 ** 0.5, 0, 0.5), 1024), staged('coloured glass', 1, (0, 0, 1), 1024)
    _, mixed = faced(blend, 'metal and glass', square)
    mixed.inputs['Base Color'].default_value = (1, 1, 1, 1)
    slab, glass = faced(clear, 'coloured glass', lambda bm: bmesh.ops.create_cube(bm, size=2))
    glass.inputs['Base Color'].default_value, glass.inputs['Roughness'].default_value = (0.25, 0.5, 1, 1), 0
    glass.inputs['Transmission Weight'].default_value = 1
    views = {name: staged(name, 0, toward, 256, 0.02) for name, toward in (('painted away', (-0.6, 0, 0.8)),
        ('painted toward', (0.8, 0, 0.6)))}
    suns = {}
    for name, lit in views.items():  # The normal turned by 120 degrees off the face, and by 100
        _, bsdf = faced(lit, name, square)
        tree, turn = bsdf.id_data, math.radians(120 if name == 'painted away' else 100)
        matte, normal = tree.nodes.new('ShaderNodeBsdfDiffuse'), tree.nodes.new('ShaderNodeCombineXYZ')
        matte.inputs['Color'].default_value = (1, 1, 1, 1)
        normal.inputs['X'].default_value, normal.inputs['Z'].default_value = math.sin(turn), math.cos(turn)
        tree.links.new(normal.outputs[0], matte.inputs['Normal'])
        tree.links.new(matte.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
        suns[name] = bpy.data.objects.new(name, bpy.data.lights.new(name, 'SUN'))
        suns[name].data.energy, suns[name].data.angle = math.pi, 0
        lit.collection.objects.link(suns[name])
    for preferences.device in ('OPTIX', 'VULKAN'):
        for roughness in (0.62, 1):
            mixed.inputs['Roughness'].default_value, seen = roughness, {}
            for metallic, transmission in ((1, 0), (0, 1), (1, 1), (0.5, 1)):
                mixed.inputs['Metallic'].default_value = metallic
                mixed.inputs['Transmission Weight'].default_value = transmission
                seen[metallic, transmission] = drawn(blend, 'roughness', roughness, 'metallic', metallic, 'transmission',
                    transmission)[0]
            assert max(seen.values()) < 1.01 and abs(seen[1, 1] - seen[1, 0]) < 0.005 and abs(seen[0.5, 1]
                - (seen[1, 0] + seen[0, 1]) / 2) < 0.01, ('metal and glass', preferences.device, roughness, seen)
        for slab.scale.z in (0.1, 1):
            seen, due = drawn(clear, 'coloured glass', slab.scale.z), 0.04 + 0.96 * numpy.array((0.25, 0.5, 1))
            assert numpy.allclose(seen, due, atol=0.01), ('coloured glass', preferences.device, slab.scale.z, seen, due)
        for name, toward, due in (('painted away', (-0.8, 0, 0.6), 0.8471),
                ('painted away', (-0.8, 0, -0.6), 0), ('painted toward', (0.8, 0, 0.6), 0.8 * math.cos(math.radians(10))
                - 0.6 * math.sin(math.radians(10)))):
            suns[name].rotation_euler = Vector(toward).to_track_quat('Z', 'Y').to_euler()
            for views[name].flex_light_paths in (False, True):
                seen = drawn(views[name], name, toward, 'bidirectional', views[name].flex_light_paths, 'due', due)
                assert abs(seen - due).max() < 0.01, (name, preferences.device, views[name].flex_light_paths, toward, seen,
                    due)
    preferences.device, module['Flex'].answer = device, was
known_faces()
# Toon BSDFs, white on the same sphere: the diffuse returns at each view cosine its profile P there, 1 within Size's
# cone, falling across Smooth's and none past it; the glossy its albedo, P about the mirror direction times cos over the
# solid angle P weighs, by midpoint quadrature over the hemisphere; on both backends
def tooned():  # Toon BSDFs
    toon = sheened.id_data.nodes.new('ShaderNodeBsdfToon')
    toon.inputs['Color'].default_value = (1, 1, 1, 1)
    sheened.id_data.links.new(toon.outputs[0], sheened.id_data.get_output_node('CYCLES').inputs['Surface'])
    def profile(t, size, smooth):  # P at the angle t from its axis
        a, w = size * math.pi / 2, smooth * math.pi / 2
        return numpy.where(t < a, 1.0, numpy.clip(1 - (t - a) / w, 0, 1) if w else 0.0)
    def glossy(mu, size, smooth):  # Its albedo at view cosine mu, white
        mirror = numpy.array((-math.sqrt(1 - mu * mu), 0, mu))
        alpha = (numpy.arange(4096) + 0.5) / 4096 * math.pi
        weighed = (profile(alpha, size, smooth) * numpy.sin(alpha)).sum() * math.pi / 4096 * 2 * math.pi
        return (profile(numpy.arccos(numpy.clip(light @ mirror, -1, 1)), size, smooth) * light[..., 2]
            * numpy.sin(theta)).sum() * (math.pi / 2 / 256) * (2 * math.pi / 512) / weighed
    cosines = numpy.linspace(0, 1, 33)
    for component, size, smooth in (('DIFFUSE', 0.5, 0), ('DIFFUSE', 0.5, 0.5), ('GLOSSY', 0.5, 0)):
        toon.component, toon.inputs['Size'].default_value, toon.inputs['Smooth'].default_value = component, size, smooth
        due = profile(numpy.arccos(cosine), size, smooth) if component == 'DIFFUSE' else numpy.interp(cosine, cosines,
            [glossy(mu, size, smooth) for mu in cosines])
        for preferences.device in ('OPTIX', 'VULKAN'):
            seen = render().mean(-1)
            for low, high in ((0.9, 1), (0.4, 0.6), (0.15, 0.3)):
                ring = (cosine > low) & (cosine <= high)
                print('TOON', component, size, smooth, preferences.device, 'at cosines', low, high, seen[ring].mean(),
                    'due', due[ring].mean(), flush=True)
                assert abs(seen[ring].mean() - due[ring].mean()) < 0.02 + 0.03 * due[ring].mean(), ('toon', component,
                    smooth, low)
    preferences.device = device
tooned()

# Anisotropy under the white sky, seen in parallel at cosine 0.3 along x, on two rectangles 1 / 0.3 long along x, so
# that each covers a square of the view: a white metal of roughness 0.5 and Principled Anisotropic 1 about Blender's
# radial tangent, where that runs along the view and across it, and a white Glossy BSDF of the same roughnesses along its
# UV map's tangent turned by a quarter take no light and return the sky's 1, as what one facet stops goes on from the
# next; each mixed by half with a black Diffuse returns 0.5, which a sky seen past a missing rectangle would not
scene = new('anisotropic', sky=(1, 1, 1))
scene.flex_restir = False  # Path traced: the BSDF alone, without reuse between pixels whose tangents differ
scene.camera = add(bpy.data.cameras.new('anisotropic'), (10 * math.sqrt(0.91), 0, 3), (math.acos(0.3), 0, math.pi / 2))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 2.4
stretched = lambda bm: bmesh.ops.scale(bm, vec=(1 / 0.3, 1, 1), verts=bmesh.ops.create_grid(bm, size=0.5,
    calc_uvs=True)['verts'])
radial = shape('radial', stretched, (0, -0.6, 0))
radial.inputs['Base Color'].default_value, radial.inputs['Metallic'].default_value = (1, 1, 1, 1), 1
radial.inputs['Roughness'].default_value, radial.inputs['Anisotropic'].default_value = 0.5, 1
glossy = shape('glossy', stretched, (0, 0.6, 0)).id_data
turned, tangent = glossy.nodes.new('ShaderNodeBsdfGlossy'), glossy.nodes.new('ShaderNodeTangent')
turned.inputs['Color'].default_value, turned.inputs['Roughness'].default_value = (1, 1, 1, 1), 0.5
turned.inputs['Anisotropy'].default_value, turned.inputs['Rotation'].default_value = math.sqrt(0.1) - 1, 0.25
tangent.direction_type = 'UV_MAP'
glossy.links.new(tangent.outputs[0], turned.inputs['Tangent'])
glossy.links.new(turned.outputs[0], glossy.get_output_node('CYCLES').inputs['Surface'])
# Under each pixel the point x = -up / 0.3, y = right of the view, at the radial rectangle's generated point gx, gy
right, up = numpy.meshgrid(*[((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * 2.4] * 2)
gx, gy = 0.5 - up, right + 1.1
inside = (numpy.abs(gx - 0.5) < 0.45) & (numpy.abs(gy - 0.5) < 0.45) & (numpy.hypot(gx - 0.5, gy - 0.5) > 0.15)
bearing = numpy.arctan2(gx - 0.5, 0.5 - gy)  # Of the radial tangent from x
scene.flex_samples = 4096  # A mix by half within 0.3 % over the smallest ring's 40 pixels
for share in (1, 0.5):
    if share < 1:
        for shader in (radial, turned):
            tree = shader.id_data
            mix, black = tree.nodes.new('ShaderNodeMixShader'), tree.nodes.new('ShaderNodeBsdfDiffuse')
            black.inputs['Color'].default_value = (0, 0, 0, 1)
            for n, half in enumerate((shader, black)): tree.links.new(half.outputs[0], mix.inputs[n + 1])
            tree.links.new(mix.outputs[0], tree.get_output_node('CYCLES').inputs['Surface'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        pixels = render().mean(-1)
        for name, ring in (('along', inside & (numpy.abs(numpy.cos(bearing)) > math.cos(0.15))),
                ('across', inside & (numpy.abs(numpy.sin(bearing)) > math.cos(0.15))),
                ('glossy', (numpy.abs(up) < 0.45) & (numpy.abs(right - 0.6) < 0.45))):
            print('ANISOTROPIC', name, pixels[ring].mean(), 'of', ring.sum(), 'pixels, due', share, flush=True)
            assert abs(pixels[ring].mean() / share - 1) < 0.01, ('anisotropic albedo', name, share, pixels[ring].mean())
preferences.device = device
# A wall flat along its object's x, as Scale X 0 leaves one: its generated x is 1/2, so Blender's radial tangent lies
# along its normal. White, it returns the 1 of the sky, finite throughout
scene = new('flatwall', sky=(1, 1, 1))
scene.flex_restir = False
scene.camera = add(bpy.data.cameras.new('flatwall'), (4, 0, 0), (math.pi / 2, 0, math.pi / 2))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1.6
wall = shape('flatwall', lambda bm: [setattr(v, 'co', (0, v.co.x, v.co.y))
    for v in bmesh.ops.create_grid(bm, size=1, calc_uvs=True)['verts']], (0, 0, 0))
wall.inputs['Base Color'].default_value, wall.inputs['Metallic'].default_value = (1, 1, 1, 1), 1
wall.inputs['Roughness'].default_value, wall.inputs['Anisotropic'].default_value = 0.5, 0.8
for preferences.device in ('OPTIX', 'VULKAN'):
    pixels = render().mean(-1)
    print('ANISOTROPIC flat wall', pixels.mean(), 'due 1', flush=True)
    assert numpy.isfinite(pixels).all() and abs(pixels.mean() - 1) < 0.01, 'anisotropic flat wall'
preferences.device = device

# Flex keeps its scene between an animation's frames, each reaching the renderer as an update of what changed and
# rendering exactly as a fresh export of it does: in three jobs of two frames, as Blender updates whatever is animated
# every frame, two objects' moves, a material's value, then a deformation, a light's change and objects removed and
# added. The user's persistent data reads as it was, during the job too, so saved files never hold Flex's; the engine
# is let go once a job is done or cancelled; and a user's own persistent data stays on
scene = opened('frames')
scene.camera = add(bpy.data.cameras.new('frames'), (0, 0, 2))
scene.flex_samples, scene.flex_restir, scene.flex_denoise = 16, False, False  # No reservoirs carried between frames
scene.frame_start, scene.frame_end = 1, 2
edit = bpy.context.preferences.edit
interpolation, edit.keyframe_new_interpolation_type = edit.keyframe_new_interpolation_type, 'CONSTANT'
tinted = [plane(name, x, y, 0.8) for name, x, y in (('moving', -0.5, 0.5), ('tinted', 0.5, 0.5),
    ('bending', -0.5, -0.5), ('leaving', 0.5, -0.5), ('arriving', 0.5, -0.5))][1]
lamp = add(bpy.data.lights.new('lamp', 'POINT'), (0, 0, 1))
sealed = plane('sealed', 0, 0, 0.4)  # Subsurface on a sheet a modifier closes, filled as a fresh export fills it
bpy.data.objects['sealed'].location.z = 0.2
bpy.data.objects['sealed'].modifiers.new('solid', 'SOLIDIFY').thickness = 0.1
sealed.inputs['Subsurface Weight'].default_value, sealed.inputs['Subsurface Scale'].default_value = 1, 0.1
bent = bpy.data.objects['bending']
bent.shape_key_add(name='basis'), bent.shape_key_add(name='bent')
for point in bent.data.shape_keys.key_blocks['bent'].data: point.co.z = 0.3 * point.co.x
bpy.data.objects['arriving'].hide_render = True
def keys(owner, name, *values):  # Its value at the job's two frames
    for frame, value in enumerate(values, 1):
        setattr(owner, name, value)
        owner.keyframe_insert(name, frame=frame)
kinds, engines, start = [], [], flex.Flex.start  # The kind of each message an export pipes, and the engines exporting
def tapped(self, depsgraph, *rest):
    before, sent = self.requests, []
    pipe = getattr(before, 'pipe', before)  # Its own, past this stand-in, where an export starts itself anew
    engines.append(weakref.ref(self))
    def writelines(parts):  # An export's first tells its kind, a scene's others go on with it
        parts = [*parts]
        if not sent: kinds.append(struct.unpack('<I', parts[0][:4])[0])
        sent.append(len(parts)), pipe.writelines(parts)
    self.requests = types.SimpleNamespace(pipe=pipe, write=pipe.write, writelines=writelines)
    start(self, depsgraph, *rest)
    self.requests = before
during = []  # The flag as each frame renders, and a file saved then
def saving(scene, *_): during.append(scene.render.use_persistent_data), bpy.data.libraries.write(
    bpy.app.tempdir + 'during.blend', {scene})
jobs = ((lambda: (keys(bpy.data.objects['moving'], 'location', (-0.5, 0.5, 0), (-0.3, 0.5, 0)),
        keys(bpy.data.objects['moving'], 'rotation_euler', (0, 0, 0), (0.3, 0.2, 0.5)),
        keys(bpy.data.objects['moving'], 'scale', (1, 1, 1), (1, 1.5, 1)),
        keys(bpy.data.objects['tinted'], 'location', (0.5, 0.5, 0), (0.6, 0.4, 0))), flex.UPDATE),
        (lambda: keys(tinted.inputs['Base Color'], 'default_value', (0.8, 0.2, 0.1, 1),
        (0.1, 0.6, 0.2, 1)), flex.STEPS), (lambda: keys(sealed.inputs['Base Color'], 'default_value',
        (0.8, 0.8, 0.8, 1), (0.3, 0.6, 0.9, 1)), flex.STEPS), (lambda: (keys(bent.data.shape_keys.key_blocks['bent'],
        'value', 0, 1),
        keys(lamp.data, 'energy', 20, 40), keys(lamp.data, 'color', (1, 1, 1), (1, 0.5, 0.2)),
        keys(bpy.data.objects['leaving'], 'hide_render', False, True),
        keys(bpy.data.objects['arriving'], 'hide_render', True, False)), flex.SCENE))
for preferences.device, (animate, expected) in ((on, job) for job in jobs for on in ('OPTIX', 'VULKAN')):
    for animated in (*bpy.data.objects, *bpy.data.lights, *bpy.data.shape_keys, *(
            tree for material in bpy.data.materials for tree in (material, material.node_tree) if tree)):
        animated.animation_data_clear()  # The last job's values held, unanimated
    animate()
    fresh = []  # Each frame exported anew, its own job, which nothing persists without the handler that sets it
    bpy.app.handlers.render_init.remove(flex.persist)
    for frame in (1, 2):
        scene.frame_set(frame)
        fresh.append(render())
    bpy.app.handlers.render_init.append(flex.persist)
    kinds[:], engines[:], during[:], flex.Flex.start = [], [], [], tapped
    bpy.app.handlers.render_post.append(saving)
    bpy.ops.render.render(animation=True, scene=scene.name)
    bpy.app.handlers.render_post.remove(saving)
    flex.Flex.start = start
    frames = [numpy.array(bpy.data.images.load(scene.render.frame_path(frame=frame)).pixels).reshape(SIZE, SIZE,
        4)[..., :3] for frame in (1, 2)]
    assert kinds == [flex.SCENE, expected] and len({engine() for engine in engines}) == 1, f'frames kept {expected}'
    # Each frame as exported anew to rounding: either render may run the native tier from a request boundary on, as its
    # compile ends, which differs from the special by fmad's rounding alone, a path at a sampling threshold rarely
    # diverging; under 0.5% of the pixels off by more than 1e-3
    assert all(numpy.mean(numpy.abs(frame - alone) > 1e-3) < 0.005 for frame, alone in zip(frames, fresh)), \
        f'frames as exported anew {expected}'
    with bpy.data.libraries.load(bpy.app.tempdir + 'during.blend') as (_, saved): saved.scenes = [scene.name]
    assert during == [False] * 2 and not any(s.render.use_persistent_data for s in (scene, saved.scenes[0])), \
        f'user persistent data {expected}'
    gc.collect()
    assert not engines[0](), f'engine released {expected}'
preferences.device, edit.keyframe_new_interpolation_type = device, interpolation
flex.persist(scene)
for handler in bpy.app.handlers.render_cancel: handler(scene)
assert not scene.render.use_persistent_data and flex.release in bpy.app.handlers.render_cancel, 'cancel restores'
scene.render.use_persistent_data, engines[:], flex.Flex.start = True, [], tapped
render()
flex.Flex.start = start
gc.collect()
assert scene.render.use_persistent_data and engines[0](), 'user persistent data kept'
scene.render.use_persistent_data = False
# A kept engine's F12 renders what an engine anew does after the edits Blender hands it at once: a material's value and
# another object's camera visibility together, fewer samples than it last traced, and the camera moved and its lens
# changed with a value; and a lamp hidden from the camera in fog, which it sees through the fog until hidden, unlike the
# lamp seen
scene = opened('kept')
scene.camera = add(bpy.data.cameras.new('kept'), (0, 0, 2))
scene.flex_samples, scene.flex_denoise, scene.render.use_persistent_data = 16, False, True
floor = plane('kept floor', 0, 0, 2)
plane('kept cover', -0.3, -0.3, 0.6)
bpy.data.objects['kept cover'].location.z = 0.3
add(bpy.data.lights.new('kept sun', 'SUN'), (0, 0, 0)).data.energy = 3
def anew():  # The F12 an engine anew renders, the kept one let go
    scene.render.use_persistent_data = False
    rendered = render()
    scene.render.use_persistent_data = True
    return rendered
for preferences.device in ('OPTIX', 'VULKAN'):
    bpy.data.objects['kept floor'].modifiers.clear()
    floor.inputs['Subsurface Weight'].default_value, scene.flex_samples = 0, 16
    bpy.data.objects['kept cover'].visible_camera = True
    for name, edit in (('values and visibility', lambda: (setattr(floor.inputs['Base Color'], 'default_value',
            (0.2, 0.6, 0.3, 1)), setattr(bpy.data.objects['kept cover'], 'visible_camera', False))),
            ('fewer samples', lambda: setattr(scene, 'flex_samples', 8)),
            ('camera and a value', lambda: (setattr(scene.camera, 'location', (0.05, 0, 2)),
            setattr(scene.camera.data, 'lens', scene.camera.data.lens + 2),
            setattr(floor.inputs['Base Color'], 'default_value', (0.3, 0.6, 0.2, 1)))),
            ('its first medium, by subsurface scattering', lambda: (setattr(bpy.data.objects['kept floor'].modifiers.new(
            'solid', 'SOLIDIFY'), 'thickness', 0.1), setattr(floor.inputs['Subsurface Weight'], 'default_value', 1)))):
        render()  # The engine kept for the edit
        edit()
        kept = render()
        # To rounding: the kept engine may run the native tier, which differs from the special by fmad's rounding alone
        assert numpy.mean(numpy.abs(kept - anew()) > 1e-3) < 0.005, ('kept export', name)
preferences.device = device
scene.render.use_persistent_data = False
# A camera moved, its lens changed with it, adds no step to a value edited in the same update: a kept export pipes the
# steps, not the scene
moving = exported()
moving.start = lambda *given: Viewport.engine.start(moving, *given)
moving.requests, run = io.BytesIO(), lambda _, graph: Viewport.engine.start(moving, graph, True)
scene.camera.location.x, scene.camera.data.lens = 0.1, scene.camera.data.lens + 1
floor.inputs['Base Color'].default_value = (0.6, 0.3, 0.2, 1)
updating(run)
assert moving.requests.getvalue()[:4] == struct.pack('<I', flex.STEPS), 'camera with a value'
# An object moved where an Action re-tags another's material at the frame, as each F12 evaluates it, with a value
# edited beside it: a kept engine's F12 pipes the moves, then the steps, no scene, and renders as an F12 anew
paint = bpy.data.objects['kept cover'].active_material.node_tree.nodes['Principled BSDF'].inputs['Base Color']
for frame, color in ((1, (0.8, 0.2, 0.1, 1)), (2, (0.1, 0.6, 0.2, 1))):
    paint.default_value = color
    paint.keyframe_insert('default_value', frame=frame)
scene.frame_set(1)
scene.render.use_persistent_data = True
for preferences.device, x in (('OPTIX', -0.2), ('VULKAN', -0.1)):
    flex.Flex.start = tapped
    render()  # The engine kept, the Action its own
    kinds[:] = []
    bpy.data.objects['kept cover'].location.x, floor.inputs['Roughness'].default_value = x, 0.5 + x
    moved = render()
    flex.Flex.start = start
    assert kinds[:2] == [flex.UPDATE, flex.STEPS] and flex.SCENE not in kinds and numpy.mean(numpy.abs(moved - anew())
        > 1e-3) < 0.005, ('kept move', kinds)
preferences.device = device
paint.id_data.animation_data_clear()
scene.render.use_persistent_data = False
# But a camera whose near plane the world's box holds, which moves with it, and a custom camera's focus object, whose
# depth its program holds, change what a kept export pipes: the scene anew
scene = opened('boxed near plane')
scene.camera = add(bpy.data.cameras.new('boxed near plane'), (0, 0, 2))
plane('boxed floor', 0)
haze = scene.world.node_tree.nodes.new('ShaderNodeVolumeAbsorption')
scene.world.node_tree.links.new(haze.outputs[0], scene.world.node_tree.nodes['World Output'].inputs['Volume'])
osl = open(os.path.join(bpy.utils.system_resource('SCRIPTS'), 'templates_osl', 'basic_camera.osl')).read()
focus = bpy.data.objects.new('focus', None)
scene.collection.objects.link(focus)
def piped(edit):  # What a kept export pipes for the edit
    kept = exported()
    kept.start = lambda *given: Viewport.engine.start(kept, *given)
    kept.requests, run = io.BytesIO(), lambda _, graph: Viewport.engine.start(kept, graph, True)
    updating(run, edit)
    return kept.requests.getvalue()[:4]
assert piped(lambda: setattr(scene.camera.data, 'clip_start', 0.5)) == struct.pack('<I', flex.SCENE), 'boxed near plane'
# A move leaving the box as it is, its near plane's center within what else the box holds, pipes nothing; one taking
# that center past it, the scene anew
plane('boxed ceiling', 0)
bpy.data.objects['boxed ceiling'].location.z = 4
assert piped(lambda: setattr(scene.camera, 'location', (0.1, 0, 2))) == b'', 'boxed camera within'
assert piped(lambda: setattr(scene.camera, 'location', (0, 0, 5))) == struct.pack('<I', flex.SCENE), 'boxed camera past'
scene.world.node_tree.links.remove(haze.outputs[0].links[0])
data = scene.camera.data
data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('focused camera.osl')
data.custom_shader.write(osl)
data.dof.use_dof, data.dof.focus_object = True, focus
assert piped(lambda: setattr(focus, 'location', (0, 0, -1))) == struct.pack('<I', flex.SCENE), 'custom camera focus'
scene = fogged('kept fog', (3, 3, 1), 64)
scene.camera.location.z, scene.render.use_persistent_data, scene.flex_restir = 0.5, True, False
scene.collection.objects.link(lamp := bpy.data.objects.new('kept fog', bpy.data.lights.new('kept fog', 'AREA')))
lamp.data.size, lamp.data.energy, lamp.location, lamp.rotation_euler = 2, 4 * math.pi, (0, 0, -0.5), (math.pi, 0, 0)
for preferences.device in ('OPTIX', 'VULKAN'):
    lamp.visible_camera = True  # Seen first: a new light's camera visibility is off
    seen, lamp.visible_camera = render(scene, 64), False
    hidden = render(scene, 64)  # By the engine kept
    assert numpy.mean(numpy.abs(hidden - seen) > 1e-3) > 0.5 and numpy.mean(numpy.abs(hidden - anew()) > 1e-3) < 0.005, \
        'kept lamp hidden in fog'
preferences.device = device
scene.render.use_persistent_data = False
# The names and looks a kept export compares are read as the instances iterate, past which an instance's object is
# not valid: three instancers of a collection of two meshes of their own materials list each mesh by its own name
scene, group = opened('looked'), bpy.data.collections.new('looked')
for x, name in enumerate(('looked left', 'looked right')):
    plane(name, x, 0.5, 0.4)
    [owner.objects.unlink(bpy.data.objects[name]) for owner in bpy.data.objects[name].users_collection]
    group.objects.link(bpy.data.objects[name])
for k in range(3):
    scene.collection.objects.link(instancer := bpy.data.objects.new(f'looker {k}', None))
    instancer.instance_type, instancer.instance_collection, instancer.location.y = 'COLLECTION', group, -k
bpy.context.view_layer.update()
depsgraph, looks = bpy.context.evaluated_depsgraph_get(), {}
names = [instance.object.name for instance in depsgraph.object_instances]
for instance in depsgraph.object_instances:
    looks.setdefault(instance.object.name, (instance.object.visible_camera, instance.object.visible_shadow,
        *(slot.material and slot.material.name for slot in instance.object.material_slots)))
found = exported(depsgraph).visible  # Past these, the attributes the materials read by name
assert found[0] == names and {name: look[:len(looks[name])] for name, look in found[1].items()} == looks, \
    'instances looked as iterated'

# An animation's frame reusing the last frame's reservoirs reuses them against the scene they were traced in, its mean
# within 1% of the same frame rendered alone at 256 samples: after a cube moved, reusing them at 192 samples, the
# instances' transforms as they were; after the visible cube switched, a scene of as many triangles numbered anew, not
# reusing them, where reusing them against the new triangles left the whole frame 4% bright
scene = opened('reused')
scene.camera = add(bpy.data.cameras.new('reused'), (0, -4, 3), (0.93, 0, 0))
scene.flex_samples, scene.flex_reuse_samples, scene.flex_reuse, scene.flex_denoise = 256, 192, True, False
scene.frame_start, scene.frame_end = 1, 2
shown = shape('shown', lambda bm: bmesh.ops.create_cube(bm, size=1), (0.8, 0, 0.5))  # Linked before the floor, the
floor = shape('reused floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))  # cube after it
hidden = shape('hidden', lambda bm: bmesh.ops.create_cube(bm, size=1), (-0.8, 0, 0.5))
for bsdf, color in ((shown, (0.8, 0.1, 0.1, 1)), (floor, (0.8, 0.8, 0.8, 1)), (hidden, (0.8, 0.1, 0.1, 1))):
    bsdf.inputs['Base Color'].default_value, bsdf.inputs['Roughness'].default_value = color, 1
sun = add(bpy.data.lights.new('reused sun', 'SUN'), (0, 0, 0), (0.8, 0, 0.6))
sun.data.angle, sun.data.energy = 0.05, 3
# The samples of each answer of the frames, and those that reused reservoirs: all of a reused frame's, none of a frame
# started over or of a still
counts, reusing, answer, device = [], [], flex.Flex.answer, preferences.device
flex.Flex.answer = lambda self, *args: (answered := answer(self, *args), counts.append(int(answered[1][0, 0, 3])),
    reusing.append(self.temporals))[0]
for kept, animate in ((True, lambda: (setattr(bpy.data.objects['shown'], 'hide_render', True), keys(
        bpy.data.objects['hidden'], 'location', (-0.8, 0, 0.5), (0.8, 0, 0.5)))), (False, lambda: (keys(
        bpy.data.objects['shown'], 'hide_render', True, False), keys(bpy.data.objects['hidden'], 'hide_render', False,
        True)))):
    for preferences.device in ('OPTIX', 'VULKAN'):  # Vulkan's temporal round too, its own pipelines
        for animated in bpy.data.objects: animated.animation_data_clear()
        animate()
        counts[:] = []
        bpy.ops.render.render(animation=True, scene=scene.name)
        frame = numpy.array(bpy.data.images.load(scene.render.frame_path(frame=2)).pixels).reshape(SIZE, SIZE, 4)[
            ..., :3]
        assert counts[-1] == (192 if kept else 256), ('reused frame', kept, preferences.device, counts)
        assert reusing[-1] == counts[-1] * kept, ('reservoirs persist', kept, preferences.device, reusing[-1],
            counts[-1])
        scene.frame_set(2)
        alone = render()
        assert reusing[-1] == 0, ('a still reuses none', kept, preferences.device, reusing[-1])
        assert abs(frame.mean() / alone.mean() - 1) < 0.01, ('reused frame as alone', kept, preferences.device,
            frame.mean(), alone.mean())
scene.flex_samples = 128  # Reuse Samples above Samples: the reused frame traces its 192, not started over past 128
for preferences.device in ('OPTIX', 'VULKAN'):
    for animated in bpy.data.objects: animated.animation_data_clear()
    bpy.data.objects['shown'].hide_render, bpy.data.objects['hidden'].hide_render = True, False
    keys(bpy.data.objects['hidden'], 'location', (-0.8, 0, 0.5), (0.8, 0, 0.5))
    counts[:] = []
    bpy.ops.render.render(animation=True, scene=scene.name)
    assert counts[-1] == 192, ('reused past the samples', preferences.device, counts)
# An animated material's value changes its steps alone, its triangles as they were: the frame traces its samples anew,
# as the last one's hold light of its materials as they were, its mean within 1% of the same frame alone
floor_color = floor.inputs['Base Color']
for preferences.device in ('OPTIX', 'VULKAN'):
    for animated in bpy.data.objects: animated.animation_data_clear()
    bpy.data.objects['shown'].hide_render, bpy.data.objects['hidden'].hide_render = True, False
    floor_color.default_value = 0.8, 0.8, 0.8, 1
    floor_color.keyframe_insert('default_value', frame=1)
    floor_color.default_value = 0.4, 0.8, 0.4, 1
    floor_color.keyframe_insert('default_value', frame=2)
    counts[:] = []
    bpy.ops.render.render(animation=True, scene=scene.name)
    frame = numpy.array(bpy.data.images.load(scene.render.frame_path(frame=2)).pixels).reshape(SIZE, SIZE, 4)[..., :3]
    assert counts[-1] == scene.flex_samples and reusing[-1] == 0, ('a material animated, traced anew',
        preferences.device, counts, reusing)
    scene.frame_set(2)
    alone = render()
    assert abs(frame.mean() / alone.mean() - 1) < 0.01, ('material animated as alone', preferences.device,
        frame.mean(), alone.mean())
floor_color.id_data.animation_data_clear()
floor_color.default_value = 0.8, 0.8, 0.8, 1
# A material starting to emit changes the lights the reservoirs' are numbered among: the frame traces its samples anew
glow = floor.inputs['Emission Strength']
for preferences.device in ('OPTIX', 'VULKAN'):
    for animated in bpy.data.objects: animated.animation_data_clear()
    floor.inputs['Emission Color'].default_value = 1, 1, 1, 1
    glow.default_value = 0
    glow.keyframe_insert('default_value', frame=1)
    glow.default_value = 0.5
    glow.keyframe_insert('default_value', frame=2)
    counts[:] = []
    bpy.ops.render.render(animation=True, scene=scene.name)
    assert counts[-1] == scene.flex_samples, ('emitters changed, traced anew', preferences.device, counts)
glow.id_data.animation_data_clear()
glow.default_value = 0
# A cube before black: the pixels its outline covers partly reuse as much light as they have alone, the camera still,
# where history dropped by the samples that missed the cube left them darker by a tenth and more
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
bpy.data.objects['reused floor'].hide_render = True
for animated in bpy.data.objects: animated.animation_data_clear()
scene.frame_end, scene.flex_reuse_samples = 8, 1
spare = hidden.id_data.nodes.new('ShaderNodeValue').outputs[0]  # No surface reads it: its steps sent again alike
for frame in range(1, 9):
    spare.default_value = frame
    spare.keyframe_insert('default_value', frame=frame)
for preferences.device in ('OPTIX', 'VULKAN'):
    scene.flex_samples = 1024
    alone, light = render().mean(-1), []
    lit = numpy.pad(alone > 1e-4, 1)
    edge = lit[1:-1, 1:-1] & ~(lit[:-2, 1:-1] & lit[2:, 1:-1] & lit[1:-1, :-2] & lit[1:-1, 2:])
    for scene.flex_samples in range(16, 28):  # Each another first frame, whose reservoirs the others start from
        bpy.ops.render.render(animation=True, scene=scene.name)
        assert reusing[-1] == 1, ('outline reuses', preferences.device, reusing[-1])
        light += [numpy.array(bpy.data.images.load(scene.render.frame_path(frame=frame)).pixels).reshape(SIZE, SIZE, 4)[
            edge, :3].sum() / 3 / alone[edge].sum() for frame in range(3, 9)]
    print('OUTLINE REUSED', preferences.device, edge.sum(), numpy.mean(light), numpy.reshape(light, (12, -1)).mean(1))
    assert abs(numpy.mean(light) - 1) < 0.06, ('outline reused', preferences.device, numpy.mean(light))
# Lit by a sky: a frame whose world is sampled where the last one's was not, or the other way, traces its samples anew,
# where the last one's sky samples were read past the end of a CDF of no size
hidden.id_data.animation_data_clear()
nodes, inside = scene.world.node_tree.nodes, lit[1:-1, 1:-1] & ~edge
sky = nodes.new('ShaderNodeTexSky')
sky.sun_disc, sun.hide_render, scene.frame_end = False, True, 3  # No sun, which a world not sampled finds by chance
scene.world.node_tree.links.new(sky.outputs[0], nodes['Background'].inputs['Color'])
for preferences.device in ('OPTIX', 'VULKAN'):
    scene.world.flex_sample_light, scene.flex_samples = True, 4096
    alone = render()[inside].mean()
    scene.flex_samples = 256
    for first in (True, False):  # Switched off in frame 2 and on again in 3, and the other way
        for frame in range(1, 4):
            scene.world.flex_sample_light = first == (frame != 2)
            scene.world.keyframe_insert('flex_sample_light', frame=frame)
        reusing[:] = []
        bpy.ops.render.render(animation=True, scene=scene.name)
        light = [numpy.array(bpy.data.images.load(scene.render.frame_path(frame=frame)).pixels).reshape(SIZE, SIZE, 4)[
            inside, :3].mean() / alone for frame in range(1, 4)]
        print('SKY SWITCHED', preferences.device, first, light, max(reusing))
        assert max(reusing) == 0 and abs(numpy.subtract(light, 1)).max() < 0.02, ('sky switched', preferences.device,
            first, light, max(reusing))
    scene.world.animation_data_clear()
flex.Flex.answer, preferences.device = answer, device

# A frame whose values changed from the last one's is as bright as alone, each channel within 2%, reusing one sample
# from frame to frame: a closed room's walls, its emitter and its lamp's color at the same power; a world's strength,
# color and pictures exchanged and its cells resized, and a ramp's color; a constant fog's density and color; a glass's
# dispersion. Weighed and read as if the last frame had had this one's values, light came out up to 6 times too bright.
# So it reuses none; one whose materials, a bake among them, are sent again alike does, its mean over 16 first frames
# within 2%, as all its frames start from the first one's samples, whose mean is off by 2.5% at a time
def changing():
    global scene
    shown, was, device, reused = scene, flex.Flex.answer, preferences.device, []  # The samples reused, steps' codes
    flex.Flex.answer = lambda self, *args: (was(self, *args), reused.append((self.temporals, self.shape[0])))[0]
    def set_up(name, camera, turned, sky):
        global scene
        scene = opened(name, sky)
        scene.camera = add(bpy.data.cameras.new(name), camera, turned)
        scene.frame_start, scene.frame_end, scene.flex_denoise, scene.flex_reuse_samples = 1, 5, False, 1
        scene.flex_samples = 128
    def check(name, *changes, reuses=False):  # Each a socket and its values from frame to frame, or a function of it
        steps = [change for change in changes if callable(change)]
        for step in steps: bpy.app.handlers.frame_change_pre.append(step)
        for change in changes:
            if not callable(change):
                for frame, value in enumerate(change[2], 1):
                    setattr(*change[:2], value)
                    change[0].keyframe_insert(change[1], frame=frame)
        for preferences.device in ('OPTIX', 'VULKAN'):
            read = lambda path: numpy.array(bpy.data.images.load(path).pixels).reshape(-1, 4)[:, :3].mean(0)
            def animated(samples):  # Each frame's mean but the first's
                scene.flex_samples = samples
                bpy.ops.render.render(animation=True, scene=scene.name)
                return [read(scene.render.frame_path(frame=frame)) for frame in range(2, 6)]
            scene.flex_reuse, alone, scene.flex_samples = True, [], 128
            for frame in range(2, 6):  # A view of its own each
                scene.frame_set(frame)
                bpy.ops.render.render(scene=scene.name, write_still=True)
                alone.append(read(scene.render.filepath))
            light = numpy.mean([animated(k) for k in (range(100, 116) if reuses else (128,))], 0) / alone
            print('CHANGING', preferences.device, name, 'reused', reused[-1][0], light.round(3).tolist(), flush=True)
            assert abs(light - 1).max() < 0.02, ('changing', preferences.device, name, light)
            assert (reused[-1][0] > 0) == reuses, ('changing, reused', preferences.device, name, reused[-1][0])
        for step in steps: bpy.app.handlers.frame_change_pre.remove(step)
        for change in changes:
            if not callable(change): change[0].id_data.animation_data_clear(), setattr(*change[:2], change[2][0])
    halving, turning = [0.5 ** k for k in range(5)], [(1, 0.2, 0.2), (0.2, 1, 0.2), (0.2, 0.2, 1)] * 2
    grey = lambda values: [(value, value, value, 1) for value in values]

    set_up('changing room', (0, -1.7, 0), (1.57, 0, 0), (0, 0, 0))
    walls = shape('changing walls', lambda bm: bmesh.ops.create_cube(bm, size=4), (0, 0, 0))
    panel = shape('changing panel', lambda bm: bmesh.ops.create_grid(bm, size=0.5), (0, 0.5, 1.9), (3.1416, 0, 0))
    lamp = add(bpy.data.lights.new('changing lamp', 'POINT'), (0.8, 0.5, 0.5)).data
    patch = shape('changing patch', lambda bm: bmesh.ops.create_grid(bm, size=0.5, calc_uvs=True), (0, 0.5, -1.9))
    noise, tree = patch.id_data.nodes.new('ShaderNodeTexNoise'), patch.id_data  # Over the UVs: baked
    tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['UV'], noise.inputs['Vector'])
    tree.links.new(noise.outputs['Color'], patch.inputs['Base Color'])
    for bsdf in (walls, panel): bsdf.inputs['IOR'].default_value = 1  # No specular
    walls.inputs['Base Color'].default_value, lamp.energy, lamp.shadow_soft_size = (0.8, 0.8, 0.8, 1), 0.2, 0.2
    panel.inputs['Emission Color'].default_value = 1, 1, 1, 1
    strength, spare = panel.inputs['Emission Strength'], walls.id_data.nodes.new('ShaderNodeValue').outputs[0]
    strength.default_value = 2
    check('walls darkening', (walls.inputs['Base Color'], 'default_value', grey([0.8 * k for k in halving])))
    check('emitter darkening', (strength, 'default_value', [8 * k for k in halving]))
    check('emitter brightening', (strength, 'default_value', [8 * k for k in halving[::-1]]))
    check('sent again alike', (spare, 'default_value', [*range(5)]), reuses=True)  # A node no surface reads
    assert any(code & flex.CODE == flex.CODES['BAKED'] for code in reused[-1][1]), 'sent again alike, a bake among them'
    strength.default_value, lamp.energy = 0.01, 50
    check('lamp turning', (lamp, 'color', turning[:5]))

    set_up('changing sky', (0, -4, 3), (0.93, 0, 0), (1, 1, 1))
    shape('changing floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
    cube = shape('changing cube', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 0.5))
    ramp, nodes = cube.id_data.nodes.new('ShaderNodeValToRGB'), scene.world.node_tree.nodes
    cube.id_data.links.new(cube.id_data.nodes.new('ShaderNodeTexCoord').outputs['Generated'], ramp.inputs[0])
    cube.id_data.links.new(ramp.outputs[0], cube.inputs['Base Color'])
    pictures = [bpy.data.images.new(f'changing {k}', 8, 4, float_buffer=True) for k in range(2)]
    for picture, light in zip(pictures, (1, 0.1)): picture.pixels.foreach_set([light, light, light, 1] * 32)
    reads = [nodes.new('ShaderNodeTexEnvironment') for _ in pictures]
    # The world: the first's color x the first picture + the second's x the second
    first, both = nodes.new('ShaderNodeVectorMath'), nodes.new('ShaderNodeVectorMath')
    first.operation, both.operation = 'MULTIPLY', 'MULTIPLY_ADD'
    for read, picture, node in zip(reads, pictures, (first, both)):
        read.image = picture
        scene.world.node_tree.links.new(read.outputs[0], node.inputs[0])
        node.inputs[1].default_value = (1, 1, 1) if node == first else (0.1, 0.1, 0.1)
    scene.world.node_tree.links.new(first.outputs[0], both.inputs[2])
    scene.world.node_tree.links.new(both.outputs[0], nodes['Background'].inputs['Color'])
    def exchange(scene, *_): reads[0].image, reads[1].image = pictures[::1 if scene.frame_current % 2 else -1]
    check('world darkening', (nodes['Background'].inputs['Strength'], 'default_value', halving))
    check('world turning', (first.inputs[1], 'default_value', turning[:5]))
    check('world pictures exchanged', exchange)
    spare = nodes.new('ShaderNodeTexEnvironment')  # Read by nothing, the largest sets the sky's cells alone
    sizes = [bpy.data.images.new(f'changing {width}', width, width // 2) for width in (64, 256)]
    def resize(scene, *_): spare.image = sizes[scene.frame_current % 2]
    check('world cells resized', resize)
    nodes.remove(spare)
    check('ramp darkening', (ramp.color_ramp.elements[1], 'color', grey(halving)))

    # A mesh's colors, which no step holds, given it by its object's geometry nodes from frame to frame: as the object
    # alone changes, its mesh comes in an update, its vertices as they were. Sent again alike, it keeps its reuse
    set_up('changing colors', (0, -4, 3), (0.93, 0, 0), (1, 1, 1))
    floor = shape('changing colors floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
    floor.id_data.links.new(floor.id_data.nodes.new('ShaderNodeVertexColor').outputs[0], floor.inputs['Base Color'])
    group = bpy.data.node_groups.new('changing colors', 'GeometryNodeTree')
    for way in ('INPUT', 'OUTPUT'): group.interface.new_socket('Geometry', in_out=way, socket_type='NodeSocketGeometry')
    given, made, now, past, fade, store = (group.nodes.new(kind) for kind in ('NodeGroupInput', 'NodeGroupOutput',
        'GeometryNodeInputSceneTime', 'ShaderNodeMath', 'ShaderNodeMath', 'GeometryNodeStoreNamedAttribute'))
    past.operation, past.inputs[1].default_value, fade.operation = 'SUBTRACT', 1, 'POWER'  # A base to the frame - 1
    store.data_type, store.domain, store.inputs['Name'].default_value = 'FLOAT_COLOR', 'CORNER', 'Color'
    for a, b in ((given.outputs[0], store.inputs['Geometry']), (now.outputs['Frame'], past.inputs[0]), (past.outputs[0],
            fade.inputs[1]), (fade.outputs[0], store.inputs['Value']), (store.outputs[0], made.inputs[0])):
        group.links.new(a, b)
    bpy.data.objects['changing colors floor'].modifiers.new('changing colors', 'NODES').node_group = group
    fade.inputs[0].default_value = 0.5
    check('mesh colors darkening')
    fade.inputs[0].default_value = 1
    check('mesh colors sent again alike', reuses=True)

    set_up('changing fog', (0, -4, 1), (1.45, 0, 0), (0.2, 0.2, 0.2))
    fog = shape('changing fog', lambda bm: bmesh.ops.create_cube(bm, size=2), (0, 0, 1)).id_data
    scatter = fog.nodes.new('ShaderNodeVolumeScatter')
    fog.links.new(scatter.outputs[0], fog.nodes['Material Output'].inputs['Volume'])
    fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
    scatter.inputs['Color'].default_value = 0.8, 0.8, 0.8, 1
    add(bpy.data.lights.new('changing sun', 'SUN'), (0, 0, 0), (0.8, 0, 0.6)).data.energy = 3
    check('fog thinning', (scatter.inputs['Density'], 'default_value', [4 * k for k in halving]))
    scatter.inputs['Density'].default_value = 2
    check('fog turning', (scatter.inputs['Color'], 'default_value', [(*color, 1) for color in turning[:5]]))

    set_up('changing glass', (0, -4, 1), (1.45, 0, 0), (0.2, 0.2, 0.2))
    shape('changing ground', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
    glass = shape('changing glass', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=0.9),
        (0, 0, 1))
    glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0.3
    add(bpy.data.lights.new('changing sun', 'SUN'), (0, 0, 0), (0.8, 0, 0.6)).data.energy = 3
    glass.inputs['Transmission Dispersion Abbe Number'].default_value = 5
    check('dispersion fading', (glass.inputs['Transmission Dispersion Scale'], 'default_value', halving))
    scene, flex.Flex.answer, preferences.device = shown, was, device
    bpy.context.window.scene = shown
changing()

# An orthographic view projects in parallel: two unit squares, one 3 units further, cover alike (64 / 3)^2 pixels in a
# final render through an ORTHO camera and in an orthographic viewport, which as in modeling sees behind its pivot too
scene = opened('ortho')
scene.camera = add(bpy.data.cameras.new('ortho'), (0, 0, 2))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 3
for name, location, size in (('near', (-0.6, 0, 0), 1), ('far', (0.6, 0, -3), 1), ('behind', (0, 0.9, 3), 0.4)):
    square = plane(name, 0, 0, size)
    square.inputs['Base Color'].default_value, square.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
    bpy.data.objects[name].location = location
def lit(image):  # Pixels of the near and the far square, rows from the bottom below the one behind, and of that one
    bright = image[..., :3].mean(-1) > 0.5
    return int(bright[:45, :SIZE // 2].sum()), int(bright[:45, SIZE // 2:].sum()), int(bright[45:].sum())
area = (SIZE / 3) ** 2
for preferences.device in ('OPTIX', 'VULKAN'):
    final = lit(render())
    assert all(abs(n - area) < 0.1 * area for n in final[:2]), f'ortho camera {preferences.device} {final}'
preferences.device = device
bpy.context.view_layer.update()
depsgraph = bpy.context.evaluated_depsgraph_get()
near, far = -50, 100  # A viewport's orthographic clip range, its start behind the view
window = Matrix(((2 / 3, 0, 0, 0), (0, 2 / 3, 0, 0), (0, 0, -2 / (far - near), -(far + near) / (far - near)),
    (0, 0, 0, 1)))
context = types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_matrix=Matrix.Translation(
    (0, 0, -2)), window_matrix=window, view_perspective='ORTHO'),
    space_data=types.SimpleNamespace(camera=None, clip_end=1000))
for preferences.device in ('OPTIX', 'VULKAN'):
    drawn = lit(view_of(Viewport(), depsgraph, context))
    assert all(abs(n - area) < 0.1 * area for n in drawn[:2]) and drawn[2] > 0.5 * (0.4 * SIZE / 3) ** 2, \
        f'ortho viewport {drawn}'
preferences.device = device

# A panoramic camera sees each direction at its u and v: a sphere of radius 0.5 glowing 10 units off, its light's
# centroid within half a pixel of its center's, the white world 1 elsewhere, on OptiX. Equirectangular, u and v
# its longitude to the right and latitude over their ranges; central cylindrical, its angle to the right and the height
# it crosses a cylinder of the radius at over theirs
scene = opened('panorama', (1, 1, 1))
scene.render.resolution_x, scene.render.resolution_y, scene.flex_samples = 128, 64, 16
scene.camera = add(bpy.data.cameras.new('panorama'), (0, 0, 0), (math.pi / 2, 0, 0))  # Forward y, left -x, up z
lens = scene.camera.data
lens.type, lens.longitude_min, lens.longitude_max = 'PANO', -math.pi / 2, math.pi
lens.latitude_min, lens.latitude_max = -math.pi / 4, math.pi / 2
lens.central_cylindrical_range_u_min, lens.central_cylindrical_range_u_max = -2, 2
lens.central_cylindrical_range_v_min, lens.central_cylindrical_range_v_max, lens.central_cylindrical_radius = -0.5, 1, 2
glow = shape('panorama glow', lambda bm: bmesh.ops.create_icosphere(bm, subdivisions=3, radius=0.5), (0, 0, 0))
glow.inputs['Base Color'].default_value, glow.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 10
right, up = math.radians(40), math.radians(20)
for kind, d, uv in (('EQUIRECTANGULAR', (math.cos(up) * math.cos(right), -math.cos(up) * math.sin(right),
        math.sin(up)), ((right + math.pi / 2) / (1.5 * math.pi), (up + math.pi / 4) / (0.75 * math.pi))),
        ('CENTRAL_CYLINDRICAL', (math.cos(1), -math.sin(1), 0.15), (3 / 4, 0.8 / 1.5))):
    lens.panorama_type = kind
    bpy.data.objects['panorama glow'].location = 10 * Vector((-d[1], d[0], d[2])).normalized()
    preferences.device = 'OPTIX'
    bpy.ops.render.render(scene=scene.name, write_still=True)
    seen = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(64, 128, 4)[..., :3].mean(2) - 1
    at = numpy.array(uv) * (128, 64)
    x, y = numpy.meshgrid(numpy.arange(128) + 0.5, numpy.arange(64) + 0.5)
    centroid = numpy.array(((seen * x).sum(), (seen * y).sum())) / seen.sum()
    assert numpy.hypot(*(centroid - at)) < 0.5 and abs(seen[numpy.hypot(x - at[0], y - at[1]) > 6]).max() < 1e-5, \
        ('panorama', kind, centroid, at)
# Any object may be looked through, as in Blender: a mesh, an empty and a spot lamp are, in an F12 and in a viewport, as
# a camera is of Blender's lens for it, 35 mm or as wide as the spot, bit for bit: clipped at 0.1 and 100 in the F12,
# which misses a wall 105 off, and in the viewport by its own clips, here at 1000, which shows it
def looked_through():
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened('looked through')
    scene.flex_samples = scene.flex_preview_samples = 1  # As sums of more differ in their last digit from draw to draw
    scene.flex_denoise = scene.flex_preview_denoise = False
    shape('looked floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
    wall = shape('looked wall', lambda bm: bmesh.ops.create_grid(bm, size=60), (0, 105 * math.sin(1.4) - 4, 1 - 105
        * math.cos(1.4)), (1.4, 0, 0))  # Square to the view
    wall.inputs['Emission Color'].default_value, wall.inputs['Emission Strength'].default_value = (0, 1, 0, 1), 1
    shape('looked mesh', lambda bm: (bmesh.ops.create_grid(bm, size=0.1), bmesh.ops.translate(bm, verts=bm.verts,
        vec=(0, 0, 1))), (0, 0, 0))  # Its face behind the view
    empty, lamp = bpy.data.objects.new('looked empty', None), bpy.data.lights.new('looked lamp', 'SPOT')
    scene.collection.objects.link(empty)
    lamp.energy, lamp.spot_size, real = 100, 1, add(bpy.data.cameras.new('looked camera'), (0, 0, 0))
    through = bpy.data.objects['looked mesh'], empty, add(lamp, (0, 0, 0))
    real.data.clip_start = 0.1
    projected = lambda ob: numpy.array(ob.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(), x=SIZE, y=SIZE))
    for ob, due in zip(through, (35, 35, 16 / math.tan(0.5))):
        for one in (ob, real):  # The mesh scaled
            one.location, one.rotation_euler, one.scale = (0, -4, 1), (1.4, 0, 0), [1 + (ob is through[0])] * 3
        real.data.lens, real.data.clip_end = due, 100
        assert numpy.array_equal(projected(real), projected(ob)), ('the lens of', ob.name)
        for preferences.device in ('OPTIX', 'VULKAN'):
            pictures = []
            for scene.camera in (real, ob):
                real.data.clip_end = 100
                pictures.append(render())
                real.data.clip_end = 1000
                view = types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_perspective='CAMERA',
                    view_matrix=ob.matrix_world.inverted(), window_matrix=Matrix(projected(ob))),
                    space_data=types.SimpleNamespace(camera=scene.camera, clip_end=1000))
                pictures.append(view_of(Viewport(), bpy.context.evaluated_depsgraph_get(), view))
            assert all(map(numpy.array_equal, pictures[:2], pictures[2:])), ('looked through', ob.name,
                preferences.device)
    scene, preferences.device, bpy.context.window.scene = kept, device, shown
looked_through()
# A panorama's every pixel: under a world colored by its direction, 0.5 + 0.5 * direction, each pixel holds that color
# averaged over the directions its area maps to, within 1e-3 on the mean, black where it sees nothing, on OptiX. The
# directions are taken from the camera settings as Blender documents them, apart from Flex, and where the manual leaves
# a convention open, as settled for each type: the camera looks along y, left -x, up z; (x, y) is a point's offset
# from the frame's centre, for equidistant and a mirror ball's disc in its radii across the whole frame on either axis
# (an ellipse on a non-square image), for equisolid and the lens polynomial in millimetres of the sensor, its width or
# height along the side its fit names (the larger by default), the other side by the image's aspect
def frame(lens, width, height):  # A fisheye's frame: its extent across and up, and its circle's radius there
    if lens.panorama_type in ('FISHEYE_EQUIDISTANT', 'MIRRORBALL'): return 2, 2, 1
    across = lens.sensor_fit == 'HORIZONTAL' or lens.sensor_fit == 'AUTO' and width >= height
    fit = lens.sensor_height if lens.sensor_fit == 'VERTICAL' else lens.sensor_width
    return (fit, fit * height / width) if across else (fit * width / height, fit)
def seen_directions(lens, u, v, width, height):  # Local directions, forward, left and up, at u, v of the window; NaN
    u, v = u + lens.shift_x, v + lens.shift_y  # where unseen
    if lens.panorama_type == 'EQUIRECTANGULAR':  # Longitude to the right, latitude up, over their ranges
        right = lens.longitude_min + u * (lens.longitude_max - lens.longitude_min)
        up = lens.latitude_min + v * (lens.latitude_max - lens.latitude_min)
        return numpy.stack((numpy.cos(up) * numpy.cos(right), -numpy.cos(up) * numpy.sin(right), numpy.sin(up)), -1)
    if lens.panorama_type == 'CENTRAL_CYLINDRICAL':  # Angle to the right, the height crossing the cylinder over radius
        right = lens.central_cylindrical_range_u_min + u * (lens.central_cylindrical_range_u_max
            - lens.central_cylindrical_range_u_min)
        height = lens.central_cylindrical_range_v_min + v * (lens.central_cylindrical_range_v_max
            - lens.central_cylindrical_range_v_min)
        d = numpy.stack((numpy.cos(right), -numpy.sin(right), height / lens.central_cylindrical_radius), -1)
        return d / numpy.linalg.norm(d, axis=-1, keepdims=True)
    if lens.panorama_type in ('EQUIANGULAR_CUBEMAP_FACE', 'TANGENT_FACE'):  # A cube's forward face, its angle over u
        right, up = (u - 0.5) * math.pi / 2, (v - 0.5) * math.pi / 2  # and over v even across a right angle each way,
        if lens.panorama_type == 'TANGENT_FACE': right, up = numpy.arctan(2 * u - 1), numpy.arctan(2 * v - 1)  # on
        d = numpy.stack((numpy.ones_like(u), -numpy.tan(right), numpy.tan(up)), -1)  # any image (or, a control, not)
        return d / numpy.linalg.norm(d, axis=-1, keepdims=True)
    across, up = frame(lens, width, height)[:2]
    x, y = (u - 0.5) * across, (v - 0.5) * up
    r = numpy.hypot(x, y)
    if lens.panorama_type == 'MIRRORBALL':  # A mirror ball's disc over the whole frame: backward reflected off the
        c = numpy.sqrt(numpy.where(r <= 1, 1 - r * r, numpy.nan))  # ball whose normal at (x, y) is (c, -x, y), so
        n = numpy.stack((c, -x, y), -1)  # the centre sees forward and the rim straight back
        backward = numpy.array((-1.0, 0, 0))
        return backward - 2 * (n @ backward)[..., None] * n
    if lens.panorama_type == 'FISHEYE_EQUIDISTANT':  # Off forward in proportion to the radius, fov / 2 at the circle
        theta = numpy.where(r <= 1, r * lens.fisheye_fov / 2, numpy.nan)
    elif lens.panorama_type == 'FISHEYE_LENS_POLYNOMIAL':  # The manual's k0 + k1 r + ... + k4 r^4, negated, so that
        theta = -polynomial(lens, r)  # Blender's defaults (k1 < 0) look forward upright; cut at fov / 2
        theta = numpy.where(theta <= lens.fisheye_fov / 2, theta, numpy.nan)
    else:  # Equisolid: a radius of 2 f sin(theta / 2), cut at fov / 2
        theta = 2 * numpy.arcsin(numpy.minimum(r / (2 * lens.fisheye_lens), 1))
        theta = numpy.where((r <= 2 * lens.fisheye_lens) & (theta <= lens.fisheye_fov / 2), theta, numpy.nan)
    s = numpy.where(r > 0, numpy.sin(theta) / numpy.maximum(r, 1e-30), 0)
    return numpy.stack((numpy.cos(theta), -x * s, y * s), -1)
def polynomial(lens, r): return sum(getattr(lens, f'fisheye_polynomial_k{i}') * r ** i for i in range(5))
def circle(lens, width, height):  # A fisheye's frame and the radius on it past which it sees nothing
    across, up = frame(lens, width, height)[:2]
    if lens.panorama_type in ('FISHEYE_EQUIDISTANT', 'MIRRORBALL'): return across, up, 1
    if lens.panorama_type == 'FISHEYE_LENS_POLYNOMIAL':  # Where its angle reaches fov / 2, by bisection
        low, high = 0, 4 * max(across, up)
        for _ in range(100):
            middle = (low + high) / 2
            low, high = (middle, high) if -polynomial(lens, middle) <= lens.fisheye_fov / 2 else (low, middle)
        return across, up, low
    return across, up, 2 * lens.fisheye_lens * math.sin(lens.fisheye_fov / 4)
# Per pixel, bottom row first: its mean color, whether all its area sees and whether none of it does, by the fisheye's
# circle against the pixel's rectangle on the frame: its farthest point inside, or its nearest outside
def expected_panorama(lens, width, height, fine=8):
    v, u = numpy.meshgrid((numpy.arange(height * fine) + 0.5) / (height * fine),
        (numpy.arange(width * fine) + 0.5) / (width * fine), indexing='ij')
    d = seen_directions(lens, u, v, width, height)  # World: forward y, left -x, up z
    color = (0.5 + 0.5 * numpy.stack((-d[..., 1], d[..., 0], d[..., 2]), -1)).reshape(height, fine, width, fine, 3)
    if not lens.panorama_type.startswith('FISHEYE') and lens.panorama_type != 'MIRRORBALL':
        return color.mean((1, 3)), numpy.ones((height, width), bool), numpy.zeros((height, width), bool)
    across, up, radius = circle(lens, width, height)
    x = (numpy.arange(width + 1) / width + lens.shift_x - 0.5) * across
    y = (numpy.arange(height + 1) / height + lens.shift_y - 0.5) * up
    near = lambda e: numpy.where(e[:-1] * e[1:] <= 0, 0, numpy.minimum(abs(e[:-1]), abs(e[1:])))
    far = lambda e: numpy.maximum(abs(e[:-1]), abs(e[1:]))
    nearest, farthest = numpy.hypot(*numpy.meshgrid(near(x), near(y))), numpy.hypot(*numpy.meshgrid(far(x), far(y)))
    return numpy.nan_to_num(color).mean((1, 3)), farthest < radius, nearest > radius
scene = opened('fisheye')
scene.flex_samples, scene.flex_denoise = 1024, False
nodes, links = scene.world.node_tree.nodes, scene.world.node_tree.links
coded = nodes.new('ShaderNodeVectorMath')
coded.operation, coded.inputs[1].default_value, coded.inputs[2].default_value = 'MULTIPLY_ADD', (0.5,) * 3, (0.5,) * 3
links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], coded.inputs[0])
links.new(coded.outputs[0], nodes['Background'].inputs['Color'])
scene.camera = add(bpy.data.cameras.new('fisheye'), (0, 0, 0), (math.pi / 2, 0, 0))
lens = scene.camera.data
lens.type = 'PANO'
preferences.device = 'OPTIX'
# Mean abs error on seeing pixels and the most any blind one holds, on a width x height image (64 x 64 by default);
# against another type's directions, or mirrored left to right (flip)
def fisheye_row(kind, against=None, flip=False, width=64, height=64, **settings):
    lens.panorama_type, lens.shift_x, lens.shift_y, lens.sensor_fit = kind, 0, 0, 'AUTO'
    for k in range(5): lens.property_unset(f'fisheye_polynomial_k{k}')  # Of the row before
    scene.render.resolution_x, scene.render.resolution_y = width, height
    for name, value in settings.items(): setattr(lens, name, value)
    bpy.ops.render.render(scene=scene.name, write_still=True)
    got = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(height, width, 4)[..., :3]
    held = types.SimpleNamespace(panorama_type=against, shift_x=lens.shift_x, shift_y=lens.shift_y) \
        if against == 'TANGENT_FACE' else lens  # A plain perspective over a right angle, which Blender has no type for
    if against and held is lens: lens.panorama_type = against
    color, sees, blind = expected_panorama(held, width, height)
    if flip: color, sees, blind = color[:, ::-1], sees[:, ::-1], blind[:, ::-1]
    return abs(got - color)[sees].mean(), abs(got[blind]).max(initial=0), sees.sum(), blind.sum()
# Positive controls, the panoramas #184 measured by a light's centroid, then the fisheyes at two settings each
PANORAMA_ROWS = (('EQUIRECTANGULAR', dict(longitude_min=-math.pi / 2, longitude_max=math.pi,
        latitude_min=-math.pi / 4, latitude_max=math.pi / 2)), ('CENTRAL_CYLINDRICAL', dict(
        central_cylindrical_range_u_min=-2, central_cylindrical_range_u_max=2, central_cylindrical_range_v_min=-0.5,
        central_cylindrical_range_v_max=1, central_cylindrical_radius=2)),
        ('FISHEYE_EQUIDISTANT', dict(fisheye_fov=math.pi)),
        ('FISHEYE_EQUIDISTANT', dict(fisheye_fov=3.6, shift_x=0.05, shift_y=-0.03)),
        ('FISHEYE_EQUISOLID', dict(fisheye_lens=10.5, fisheye_fov=math.pi, sensor_width=36)),
        ('FISHEYE_EQUISOLID', dict(fisheye_lens=8, fisheye_fov=2.8, sensor_width=30, shift_x=0.04)),
        ('FISHEYE_EQUIDISTANT', dict(fisheye_fov=math.pi, width=96, height=64)),  # An ellipse across the whole frame
        ('FISHEYE_EQUISOLID', dict(fisheye_lens=10.5, fisheye_fov=math.pi, sensor_width=36, width=96, height=64)),
        ('FISHEYE_LENS_POLYNOMIAL', dict(sensor_width=36, fisheye_fov=math.pi)),  # Blender's default coefficients
        ('FISHEYE_LENS_POLYNOMIAL', dict(fisheye_polynomial_k0=0, fisheye_polynomial_k1=-0.12,
            fisheye_polynomial_k2=0, fisheye_polynomial_k3=-2e-5, fisheye_polynomial_k4=0, shift_y=0.05)),
        ('FISHEYE_LENS_POLYNOMIAL', dict(fisheye_fov=2.0, width=96, height=64)),
        ('MIRRORBALL', dict()), ('MIRRORBALL', dict(shift_x=0.05, shift_y=-0.04)),
        ('MIRRORBALL', dict(width=96, height=64)),  # An ellipse across the whole frame
        ('EQUIANGULAR_CUBEMAP_FACE', dict()), ('EQUIANGULAR_CUBEMAP_FACE', dict(shift_x=-0.06, shift_y=0.03)),
        ('EQUIANGULAR_CUBEMAP_FACE', dict(width=96, height=64)))  # A right angle each way still
for preferences.device, (kind, settings) in ((d, row) for d in ('OPTIX', 'VULKAN') for row in PANORAMA_ROWS):
    error, stray, sees, blind = fisheye_row(kind, **settings)
    print('PANORAMA ROW', preferences.device, kind, settings,
        f'error {error:.2e} stray {stray:.2e} seeing {sees} blind {blind}')
    assert error < 1e-3 and stray < 1e-6 and sees > 1000, ('panorama row', preferences.device, kind, settings, error,
        stray, sees)
preferences.device = device
# Negative control: an equidistant fisheye held to the equisolid's directions at the same field of view fails
error, stray, *_ = fisheye_row('FISHEYE_EQUIDISTANT', 'FISHEYE_EQUISOLID', fisheye_fov=math.pi, fisheye_lens=10.5,
    sensor_width=36)
print('PANORAMA ROW negative', f'error {error:.2e} stray {stray:.2e}')
assert error > 1e-2 or stray > 0.1, ('panorama negative control', error, stray)
# And a mirror ball held to its own directions mirrored left to right fails: the rows fix its handedness
error, stray, *_ = fisheye_row('MIRRORBALL', flip=True)
print('PANORAMA ROW negative mirrored', f'error {error:.2e} stray {stray:.2e}')
assert error > 1e-2, ('panorama mirrored negative control', error, stray)
# And a cubemap face held to a plain perspective's directions over the same right angle fails: its pixels are even in
# angle, not in the tangent
error, stray, *_ = fisheye_row('EQUIANGULAR_CUBEMAP_FACE', 'TANGENT_FACE')
print('PANORAMA ROW negative tangent', f'error {error:.2e} stray {stray:.2e}')
assert error > 1e-3, ('panorama tangent negative control', error, stray)

# An animation's frame reusing the last one's reservoirs reprojects them through its panorama: an equirectangular
# camera, a fisheye equidistant, equisolid or lens polynomial one, a mirror ball (back-projected inside its circle) or
# a cubemap face, turned 5 degrees between frames, renders the second within 1% of that frame alone, on OptiX and Vulkan
scene = opened('turned panorama')
scene.flex_samples, scene.flex_reuse_samples, scene.flex_reuse, scene.flex_denoise = 256, 192, True, False
scene.frame_start, scene.frame_end = 1, 2
scene.camera = add(bpy.data.cameras.new('turned panorama'), (0, -4, 3))
scene.camera.data.type, scene.camera.data.fisheye_fov = 'PANO', math.radians(200)
keys(scene.camera, 'rotation_euler', (0.93, 0, 0), (0.93, 0, math.radians(5)))
turned = shape('turned cube', lambda bm: bmesh.ops.create_cube(bm, size=1), (0.8, 0, 0.5))
ground = shape('turned floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
for bsdf, color in ((turned, (0.8, 0.1, 0.1, 1)), (ground, (0.8, 0.8, 0.8, 1))):
    bsdf.inputs['Base Color'].default_value, bsdf.inputs['Roughness'].default_value = color, 1
add(bpy.data.lights.new('turned sun', 'SUN'), (0, 0, 0), (0.8, 0, 0.6)).data.energy = 3
counts, trace = [], flex.Flex.answer
flex.Flex.answer = lambda self, *args: (traced := trace(self, *args), counts.append(int(traced[1][0, 0, 3])))[0]
for preferences.device, (kind, height) in ((d, row) for d in ('OPTIX', 'VULKAN') for row in (('EQUIRECTANGULAR', 32),
        ('FISHEYE_EQUIDISTANT', 64), ('FISHEYE_EQUISOLID', 64), ('FISHEYE_LENS_POLYNOMIAL', 64), ('MIRRORBALL', 64),
        ('EQUIANGULAR_CUBEMAP_FACE', 64))):
    scene.camera.data.panorama_type, scene.render.resolution_x, scene.render.resolution_y = kind, 64, height
    scene.frame_set(1)
    bpy.ops.render.render(animation=True, scene=scene.name)
    frame = numpy.array(bpy.data.images.load(scene.render.frame_path(frame=2)).pixels).reshape(-1, 4)[:, :3]
    reused = counts[-1]
    scene.frame_set(2)
    bpy.ops.render.render(scene=scene.name, write_still=True)
    alone = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(-1, 4)[:, :3]
    print('PANORAMA TURNED', preferences.device, kind, reused, frame.mean() / alone.mean())
    assert reused == 192 and abs(frame.mean() / alone.mean() - 1) < 0.01, ('turned panorama', preferences.device, kind,
        reused, frame.mean(), alone.mean())
# Through a custom camera with ReSTIR on, as by default: Blender's basic template, its throughput blacking the left
# half and halving the right, turned alike, renders the second frame at 192 samples within 1% of that frame alone and
# of it without ReSTIR, the left black in each, on OptiX and Vulkan; its reservoirs restart, none reprojected
data = scene.camera.data
data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('reused camera.osl')
data.custom_shader.write(open(os.path.join(bpy.utils.system_resource('SCRIPTS'), 'templates_osl', 'basic_camera.osl'))
    .read().replace('direction = normalize', 'throughput = P[0] < 0.5 ? 0 : 0.5;\n  direction = normalize'))
data.cycles_custom['focal_length'], scene.render.resolution_x, scene.render.resolution_y = 20.0, 64, 64
still = lambda: (bpy.ops.render.render(scene=scene.name, write_still=True), numpy.array(bpy.data.images.load(
    scene.render.filepath).pixels).reshape(64, 64, 4)[..., :3])[1]
for preferences.device in ('OPTIX', 'VULKAN'):
    scene.frame_set(1)
    bpy.ops.render.render(animation=True, scene=scene.name)
    frame = numpy.array(bpy.data.images.load(scene.render.frame_path(frame=2)).pixels).reshape(64, 64, 4)[..., :3]
    reused = counts[-1]
    scene.frame_set(2)
    alone, scene.flex_restir = still(), False
    plain, scene.flex_restir = still(), True
    print('CUSTOM REUSED', preferences.device, reused, frame.mean() / alone.mean(), frame.mean() / plain.mean())
    assert reused == 192 and not (frame[:, :32].any() or alone[:, :32].any() or plain[:, :32].any()) and alone.mean(
        ) > 0.01 and abs(frame.mean() / alone.mean() - 1) < 0.01 and abs(frame.mean() / plain.mean() - 1) < 0.01, (
        'custom camera reused', preferences.device, reused, frame.mean(), alone.mean(), plain.mean())
preferences.device, flex.Flex.answer = device, trace
# Temporal reuse runs on a viewport's view's first frame and through an animation's frames, never across a still
# image's samples: they accumulate independently, its error at 16 samples half that at 4 as for independent samples
# (the chain of reuse it replaced kept 0.7 of it), on OptiX and Vulkan
scene = opened('accumulated')
scene.flex_denoise, scene.render.resolution_x, scene.render.resolution_y = False, 64, 64
scene.camera = add(bpy.data.cameras.new('accumulated'), (0, -4, 3), (0.93, 0, 0))
scene.camera.data.lens = 20
shape('accumulated cube', lambda bm: bmesh.ops.create_cube(bm, size=1), (0.8, 0, 0.5))
shape('accumulated floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
add(bpy.data.lights.new('accumulated sun', 'SUN'), (0, 0, 0), (0.8, 0, 0.6)).data.energy = 3
def accumulated(samples):
    scene.flex_samples = samples
    bpy.ops.render.render(scene=scene.name, write_still=True)
    return numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(64, 64, 4)[..., :3]
for preferences.device in ('OPTIX', 'VULKAN'):
    reference = accumulated(1024)
    four, sixteen = (numpy.abs(accumulated(n) - reference).mean() for n in (4, 16))
    print('ACCUMULATED', preferences.device, four, sixteen, sixteen / four)
    assert sixteen / four < 0.6, ('accumulated independently', preferences.device, four, sixteen, sixteen / four)
preferences.device = device
# A lamp limited to n bounces lights by paths of at most that many past the first surface: at the center of a closed
# sphere of albedo 0.5 each bounce brings half the light of the one before, the first 0.5, so of the scene's 6 it reads
# 1 - 0.5 ^ (n + 1), as without a limit from n = 6 on; and one hidden from a kind of rays too, beside one of neither,
# adds that where the sphere's diffuse rays may meet it, nothing where not, and is path traced as any hidden so
scene = opened('limited', (0, 0, 0))
scene.cycles.max_bounces, scene.flex_samples, scene.flex_denoise = 6, 256, False
scene.camera = add(bpy.data.cameras.new('limited'), (0, 0, -0.5))
def inward(bm):
    bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
bsdf = shape('limited', inward, (0, 0, 0))
bsdf.inputs['Base Color'].default_value, bsdf.inputs['Specular IOR Level'].default_value = (0.5, 0.5, 0.5, 1), 0
bpy.data.meshes['limited'].shade_smooth()
lamp = add(bpy.data.lights.new('limited', 'POINT'), (0, 0, 0)).data
lamp.energy, lamp.shadow_soft_size, lamp.use_soft_falloff = 4 * math.pi ** 2, 0.2, False  # A ball, not soft falloff's
# disk, whose light 1.04 would divide: an irradiance of pi at the sphere
def limited(name, light, dues, *why):  # By paths, ReSTIR and light paths, traced so but for the reasons, on the device
    was, drew = flex.Flex.answer, set()
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.flex_restir, scene.flex_light_paths in ((False, False), (True, False), (False, True)):
            for light.cycles.max_bounces, due in dues:
                drew.clear()
                seen = render().mean()
                print('LIMITED', name, *drew, scene.flex_restir, scene.flex_light_paths, light.cycles.max_bounces, seen,
                    due, flush=True)
                assert drew == {(preferences.device, *why * scene.flex_light_paths)} and abs(seen / due - 1) < 0.01, (
                    'limited', name, drew, scene.flex_restir, scene.flex_light_paths, light.cycles.max_bounces, seen, due)
    flex.Flex.answer = was
whole = 1 - 0.5 ** 7
limited('lamp', lamp, ((1024, whole), (0, 0.5), (1, 0.75), (2, 0.875), (3, 0.9375)))
veiled = add(bpy.data.lights.new('limited veiled', 'POINT'), (0, 0, 0))
veiled.data.energy, veiled.data.shadow_soft_size, lamp.cycles.max_bounces = 4 * math.pi ** 2, 0.1, 1024
veiled.data.use_soft_falloff = False
veiled.visible_glossy = False
limited('lamp beside, hidden from glossy rays', veiled.data, ((1024, 2 * whole), (0, whole + 0.5), (3, whole + 0.9375)),
    'objects hidden from kinds of rays')
veiled.visible_diffuse = False
limited('lamp beside, hidden from diffuse rays', veiled.data, ((1024, whole), (0, whole), (3, whole)),
    'objects hidden from kinds of rays')
# So does the world: a half sphere open to a sky of 1 sees it over half of its view and itself, alike all over, over the
# other half, so of albedo 0.8 its light is 0.4 at first and 0.4 of the one before at each bounce, the scene's 6
scene = opened('limited sky', (1, 1, 1))
scene.cycles.max_bounces, scene.flex_samples, scene.flex_denoise = 6, 256, False
scene.camera = add(bpy.data.cameras.new('limited sky'), (0, 0, 2))
scene.camera.data.angle = 0.6
def bowl(bm):
    inward(bm)
    bmesh.ops.delete(bm, geom=[vert for vert in bm.verts if vert.co.z > 1e-4], context='VERTS')
bsdf = shape('limited sky', bowl, (0, 0, 0))
bsdf.inputs['Base Color'].default_value, bsdf.inputs['Specular IOR Level'].default_value = (0.8, 0.8, 0.8, 1), 0
bpy.data.meshes['limited sky'].shade_smooth()
limited('sky', scene.world, [(n, 2 / 3 * (1 - 0.4 ** (min(n, 6) + 1))) for n in (1024, 0, 1, 2, 3)])
preferences.device = device

# Each view of a render of several is the picture its own camera gives alone: stereo's eyes 1 apart, parallel, and off
# their axes, turned in by a shift alone, so that what lies at the convergence distance is at the same place in both; and
# two cameras named by the views' suffixes, one far off, in a world of fog, which holds them both, also where they go
# while the shutter is open; blurred alike too
def eyed():
    global scene
    scene, sides = opened('eyes', (0.2, 0.3, 0.5)), ('_L', '_R')
    render_, scene.flex_samples, scene.flex_denoise = scene.render, 16, False
    square = shape('eyes', lambda bm: bmesh.ops.create_cube(bm, size=0.8), (0, 0, 0))
    square.inputs['Emission Strength'].default_value = 1
    # Colored by the point in the camera, which the scene exported for a mirrored one alone holds the right way up
    square.id_data.links.new(square.id_data.nodes.new('ShaderNodeTexCoord').outputs['Camera'], square.inputs[
        'Emission Color'])
    slide = bpy.data.objects['eyes'].driver_add('location', 1).driver
    fog = scene.world.node_tree.nodes.new('ShaderNodeVolumeScatter')
    fog.inputs['Density'].default_value = 0.05
    middle = add(bpy.data.cameras.new('eyes between'), (0, 0, 3))
    apart = [add(bpy.data.cameras.new('eyes' + side), (0, 0, 3)) for side in sides]
    travel = [camera.driver_add('location', 2).driver for camera in apart]
    stereo, sensor = middle.data.stereo, middle.data.lens / middle.data.sensor_width
    stereo.interocular_distance, stereo.pivot, stereo.convergence_distance = 1, 'CENTER', 3
    render_.image_settings.views_format = 'INDIVIDUAL'
    read = lambda path: numpy.array(bpy.data.images.load(path).pixels).reshape(SIZE, SIZE, 4)[..., :3]
    for preferences.device in ('OPTIX', 'VULKAN'):
        for case, foggy, blurred in (('PARALLEL', False, False), ('OFFAXIS', False, True), ('CAMERAS', True, False),
                ('TRAVEL', True, True), ('MIRRORED', False, False)):
            for link in fog.outputs[0].links: scene.world.node_tree.links.remove(link)
            if foggy: scene.world.node_tree.links.new(fog.outputs[0], scene.world.node_tree.nodes['World Output'].inputs[
                'Volume'])
            render_.use_motion_blur, slide.expression = blurred, 'frame * 0.2' if blurred else '0'
            own = case in ('CAMERAS', 'TRAVEL', 'MIRRORED')
            # Of the views drawn again below no launch past the eighth (NATIVE_AFTER), from which on a scene's own
            # programs may take over, equal to rounding alone: one renderer draws both views
            scene.flex_samples = 4 if case in ('TRAVEL', 'MIRRORED') else 16
            apart[1].scale.y = -1 if case == 'MIRRORED' else 1
            for camera, away, x, shift in zip(apart, travel, (-0.5, 0.5), (0.5 / 3 * sensor, -0.5 / 3 * sensor)):
                camera.location.x = 3 * x if own else x  # The cube within either's picture
                away.expression = f'{6 - x if own else 3} + (frame - 1) * {8 * (case == "TRAVEL")}'
                camera.data.shift_x = shift if case == 'OFFAXIS' else 0
            render_.use_multiview, alone = False, []
            for scene.camera in apart: alone.append(render())
            render_.use_multiview, render_.views_format = True, 'MULTIVIEW' if own else 'STEREO_3D'
            if not own: scene.camera, stereo.convergence_mode = middle, case
            # No wave trial between seen and its retry, which would differ by fmad's last bit
            wave_was = os.environ.get('FLEX_WAVE')
            if case in ('TRAVEL', 'MIRRORED'): os.environ['FLEX_WAVE'] = 'off'
            bpy.ops.render.render(scene=scene.name, write_still=True)
            seen = [read(render_.filepath.replace('.exr', side + '.exr')) for side in sides]
            print('EYES', preferences.device, case, [float(numpy.abs(a - b).max()) for a, b in zip(seen, alone)],
                [float(a.mean()) for a in seen], flush=True)
            assert numpy.allclose(seen, alone, atol=1e-4) and numpy.min(seen, (1, 2)).max() > 0 and numpy.abs(
                seen[0] - seen[1]).max() > 0.1, ('views', preferences.device, case)
            # A view that lacks memory beside a viewport, as its renderer's last words say here, takes that one's and is
            # drawn again, alone: not those before it, and to the same pictures
            for short in (0, 1) if case in ('TRAVEL', 'MIRRORED') else ():
                flex.viewports.add(beside := Viewport())
                names, lacked = [], []
                def counted(self, depsgraph, name, *given):
                    names.append(name)
                    return view_drawn(self, depsgraph, name, *given)
                def lacks(self, *given):
                    if lacked or len(names) <= short: return answered(self, *given)
                    lacked.append(beside.process.poll() is None)
                    return self.stopped(struct.pack('<i3f', 2, 500, 7500, 1e6))
                view_drawn, answered = flex.Flex.render_view, flex.Flex.answer
                flex.Flex.render_view, flex.Flex.answer = counted, lacks
                bpy.ops.render.render(scene=scene.name, write_still=True)
                flex.Flex.render_view, flex.Flex.answer = view_drawn, answered
                again = [read(render_.filepath.replace('.exr', side + '.exr')) for side in sides]
                print('EYES', preferences.device, case, 'short in view', short, names, [float(numpy.abs(a - b).max())
                    for a, b in zip(again, seen)], flush=True)
                assert names == ['left', 'right'][:short + 1] + ['left', 'right'][short:], ('views drawn', names)
                assert lacked == [True] and beside.process.poll() is not None and beside.__dict__.pop('awaited', False), (
                    'viewport beside stereo', preferences.device, case, short)
                assert numpy.array_equal(again, seen), ('views again', preferences.device, case, short)
            if wave_was is None: os.environ.pop('FLEX_WAVE', None)
            else: os.environ['FLEX_WAVE'] = wave_was
eyed()
# Of a panorama whose eyes turn with the direction seen, spherical stereo, which Flex does not trace, the report names it
scene.render.views_format, scene.camera = 'STEREO_3D', bpy.data.objects['eyes between']
for scene.camera.data.type, spherical in (('PANO', True), ('PANO', False), ('PERSP', True)):
    scene.camera.data.stereo.use_spherical_stereo = spherical
    assert ('spherical stereo' in module['unread'](types.SimpleNamespace(scene=scene, mode='RENDER'))) == (
        spherical and scene.camera.data.type == 'PANO'), ('spherical stereo named', scene.camera.data.type, spherical)
preferences.device = device
# A panorama's Window coordinates are its u and v: under a world colored by them each pixel holds its own, on OptiX and
# Vulkan
scene = opened('panorama window', (1, 1, 1))
scene.render.resolution_x, scene.render.resolution_y, scene.flex_samples = 64, 32, 64
scene.camera = add(bpy.data.cameras.new('panorama window'), (0, 0, 0), (math.pi / 2, 0, 0))
scene.camera.data.type, scene.camera.data.panorama_type = 'PANO', 'EQUIRECTANGULAR'
nodes = scene.world.node_tree.nodes
scene.world.node_tree.links.new(nodes.new('ShaderNodeTexCoord').outputs['Window'], nodes['Background'].inputs['Color'])
window = numpy.stack(numpy.meshgrid((numpy.arange(64) + 0.5) / 64, (numpy.arange(32) + 0.5) / 32), -1)
for preferences.device in ('OPTIX', 'VULKAN'):
    bpy.ops.render.render(scene=scene.name, write_still=True)
    error = numpy.abs(numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(32, 64, 4)[..., :2]
        - window).mean()
    assert error < 2e-3, ('panorama window', preferences.device, error)
preferences.device = device
# A custom camera's Window coordinates at its rays' first hits are its samples' raster points: Blender's basic template
# mirrored, over a plane emitting them, each pixel holds its own (u, v), which a perspective's would mirror
scene = opened('custom window', (0, 0, 0))
scene.render.resolution_x = scene.render.resolution_y = 32
scene.flex_samples, scene.flex_restir = 64, False
scene.camera = add(bpy.data.cameras.new('custom window'), (0, 0, 0))
mesh = bpy.data.meshes.new('custom window')
bm = bmesh.new()
bmesh.ops.create_grid(bm, size=10)
bm.to_mesh(mesh)
scene.collection.objects.link(screen := bpy.data.objects.new('custom window', mesh))
screen.location.z = -1
mesh.materials.append(material := bpy.data.materials.new('custom window'))
nodes, links = material.node_tree.nodes, material.node_tree.links
light = nodes.new('ShaderNodeEmission')
links.new(nodes.new('ShaderNodeTexCoord').outputs['Window'], light.inputs['Color'])
links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
data = scene.camera.data
data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('mirrored camera.osl')
data.custom_shader.write(open(os.path.join(bpy.utils.system_resource('SCRIPTS'), 'templates_osl', 'basic_camera.osl'))
    .read().replace('vector(Pcam.x, Pcam.y', 'vector(-Pcam.x, Pcam.y'))
data.cycles_custom['focal_length'] = 20.0
window = numpy.stack(numpy.meshgrid((numpy.arange(32) + 0.5) / 32, (numpy.arange(32) + 0.5) / 32), -1)
for preferences.device in ('OPTIX', 'VULKAN'):
    bpy.ops.render.render(scene=scene.name, write_still=True)
    seen = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(32, 32, 4)[..., :2]
    error, mirrored = numpy.abs(seen - window).mean(), numpy.abs(seen - window[:, ::-1]).mean()
    print('CUSTOM WINDOW', preferences.device, error, mirrored)
    assert error < 2e-3 < mirrored, ('custom window', preferences.device, error, mirrored)
preferences.device = device

# Flex offers Blender's shading nodes, shows the panels whose settings it reads, hides those it ignores, and draws its
# own of what it reads of a light, of an object's visibility and of a world, each property one the export reads
assert getattr(flex.Flex, 'bl_use_shading_nodes_custom', True) is False, 'shading nodes offered'
shown = lambda name: flex.Flex.bl_idname in getattr(bpy.types, name).COMPAT_ENGINES
assert all(map(shown, ('RENDER_PT_format', 'RENDER_PT_color_management', 'RENDER_PT_post_processing',
    'RENDER_PT_simplify', 'DATA_PT_uv_texture', 'DATA_PT_shape_keys', 'EEVEE_MATERIAL_PT_volume',
    'EEVEE_WORLD_PT_surface', 'DATA_PT_context_light'))), 'panels shown'
assert not any(map(shown, ('RENDER_PT_stereoscopy', 'DATA_PT_camera_stereoscopy', 'RENDER_PT_stamp',
    'RENDER_PT_time_stretching', 'MATERIAL_PT_preview', 'NODE_PT_texture_mapping', 'DATA_PT_EEVEE_light'))), 'hidden'
class Layout(types.SimpleNamespace):  # Records the properties a panel draws
    def __getattr__(self, name): return (lambda *args, **kwargs: self.drawn.append(args[1])) if name == 'prop' \
        else lambda *args, **kwargs: self
def drawn(panel, **context):
    panel.draw(types.SimpleNamespace(layout=(layout := Layout(drawn=[]))), types.SimpleNamespace(**context))
    return layout.drawn
for kind, read in (('POINT', ['shadow_soft_size']), ('SPOT', ['shadow_soft_size', 'spot_size', 'spot_blend']),
        ('SUN', ['angle']), ('AREA', ['shape', 'size', 'size_y', 'spread'])):
    light = bpy.data.lights.new(kind, kind)
    if kind == 'AREA': light.shape = 'RECTANGLE'
    assert drawn(flex.DATA_PT_flex_light, light=light) == ['type', 'color', 'use_temperature', 'energy', 'exposure',
        'normalize', *read, 'use_shadow'], ('light read', kind)
    light.use_temperature = True
    assert 'temperature' in drawn(flex.DATA_PT_flex_light, light=light), ('temperature read', kind)
assert drawn(flex.OBJECT_PT_flex_visibility, object=bpy.data.objects[0]) == ['hide_viewport', 'hide_render',
    'visible_camera', 'visible_shadow'], 'visibility read'
assert drawn(flex.WORLD_PT_flex, world=bpy.data.worlds[0]) == ['flex_sample_light'], 'world read'
# A world of an image is sampled while its switch is on, its grid and SKY step piped; off, its export pipes neither, as
# a constant world's
unsampled = opened('unsampled world')
lookup = unsampled.world.node_tree.nodes.new('ShaderNodeTexEnvironment')
lookup.image = bpy.data.images.new('unsampled world', 4, 2, float_buffer=True)
unsampled.world.node_tree.links.new(lookup.outputs['Color'], unsampled.world.node_tree.nodes['Background'].inputs[0])
for unsampled.world.flex_sample_light, sampled in ((True, (4, 2)), (False, (0, 0))):
    piped = exported().requests.getvalue()
    codes = numpy.frombuffer(piped, '<u4', struct.unpack_from('<11I', piped)[2] * 4, 44)[::4]
    assert struct.unpack('<2I', piped[-8:]) == sampled and ([*flex.OPS].index('SKY') in codes) == (sampled[0] > 0), \
        ('world sampled', unsampled.world.flex_sample_light)

# A material's Mix and Add Shaders keep their closures, each its surface and weight programs, which CLOSURES steps
# starting its own program name with their count: Diffuse and Glossy mixed by 0.3 two of weights 0.7 and 0.3, by 0 one
# (none named), added two of weight 1, mixed again with a third three, by a texture two of weights read per hit, and an
# Emission mixed in none of its own, a smooth Diffuse then drawn as one surface, but others, whose roughness, metallic,
# IOR and size the Emission would fade, beside a black Diffuse of its weight; without mixes no step
def closured(link):  # The plane's closures as piped: per CLOSURES step its weight program's pushed values, or None
    shown, mixes, bm = bpy.context.window.scene, opened('closures'), bmesh.new()
    bmesh.ops.create_grid(bm, size=0.5, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('closured'))
    mixes.collection.objects.link(bpy.data.objects.new('closured', mesh))
    mesh.materials.append(material := bpy.data.materials.new('closured'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    nodes.remove(nodes['Principled BSDF'])
    link(nodes, links, nodes['Material Output'].inputs['Surface'])
    piped = exported().requests.getvalue()
    bpy.context.window.scene = shown
    ops = numpy.frombuffer(piped, '<u4', struct.unpack_from('<11I', piped)[2] * 4, 44).reshape(-1, 4)
    marks = ops[ops[:, 0] & 255 == [*flex.OPS].index('CLOSURES')]
    def weight(first):  # Its weight's constants, its program's pushes of one value in all three channels; None read
        # per hit
        pushes = [row[1:].view('<f4') for row in ops[first:] [:numpy.argmax(ops[first:, 0] == 0)]
            if row[0] & 255 == [*flex.OPS].index('PUSH')]
        steps = {row[0] & 255 for row in ops[first:][:numpy.argmax(ops[first:, 0] == 0)]}
        return None if steps - {[*flex.OPS].index('PUSH'), [*flex.OPS].index('NORMAL')} else sorted({round(float(p[0]), 4) for p in pushes
            if p[0] == p[1] == p[2]})
    return [(int(mark[3]), weight(mark[2])) for mark in marks]
def shaders(*kinds):  # New shader nodes of the kinds
    return lambda nodes: [nodes.new(kind) for kind in kinds]
def mixed(factor, *kinds):  # A Mix Shader of two shaders by the factor, a value or a linking function
    def link(nodes, links, to):
        mix, (a, b) = nodes.new('ShaderNodeMixShader'), shaders(*kinds)(nodes)
        if callable(factor): factor(nodes, links, mix.inputs[0])
        else: mix.inputs[0].default_value = factor
        links.new(a.outputs[0], mix.inputs[1]), links.new(b.outputs[0], mix.inputs[2]), links.new(mix.outputs[0], to)
        return mix
    return link
pair = 'ShaderNodeBsdfDiffuse', 'ShaderNodeBsdfGlossy'
two = closured(mixed(0.3, *pair))
assert [count for count, _ in two] == [2, 2] and 0.7 in two[0][1] and 0.3 in two[1][1], ('closures mixed', two)
assert closured(mixed(0, *pair)) == [], ('closures one', closured(mixed(0, *pair)))
def summed(nodes, links, to):
    add, (a, b) = nodes.new('ShaderNodeAddShader'), shaders(*pair)(nodes)
    links.new(a.outputs[0], add.inputs[0]), links.new(b.outputs[0], add.inputs[1]), links.new(add.outputs[0], to)
added = closured(summed)
assert [count for count, _ in added] == [2, 2] and all(1.0 in w for _, w in added), ('closures added', added)
def nested(nodes, links, to):
    outer, third = nodes.new('ShaderNodeMixShader'), nodes.new('ShaderNodeBsdfTranslucent')
    outer.inputs[0].default_value = 0.5
    mixed(0.3, *pair)(nodes, links, outer.inputs[1]), links.new(third.outputs[0], outer.inputs[2])
    links.new(outer.outputs[0], to)
three = closured(nested)
assert [count for count, _ in three] == [3] * 3 and 0.35 in three[0][1] and 0.15 in three[1][1] \
    and 0.5 in three[2][1], ('closures nested', three)
textured = closured(mixed(lambda nodes, links, to: links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'],
    to), *pair))
assert [count for count, _ in textured] == [2, 2] and all(w is None for _, w in textured), ('closures per hit',
    textured)
assert closured(mixed(0.5, 'ShaderNodeBsdfDiffuse', 'ShaderNodeEmission')) == [], 'closures emission'
for kind in ('Principled', 'Glossy', 'Toon'):
    beside = closured(mixed(0.3, f'ShaderNodeBsdf{kind}', 'ShaderNodeEmission'))
    assert [count for count, _ in beside] == [2, 2] and 0.7 in beside[0][1] and 0.3 in beside[1][1], (
        'closures beside an emission', kind, beside)
assert closured(lambda nodes, links, to: links.new(nodes.new('ShaderNodeBsdfDiffuse').outputs[0], to)) == [], \
    'closures none'

# A Mix Shader's closures shade as Cycles sums them, not as one surface of their mixed attributes: a red Diffuse and a
# smooth white Glossy mixed by 0.5, lit by a slanting sun and seen straight down, render half of each alone's light per
# channel, green near none as the Glossy reflects the sun away; mixed attributes, half metallic with the diffuse
# albedo (1, 0.5, 0.5), show green. And the Glossy mixed by 0.5 with an Emission of strength 0 half of its light, where
# faded to half metallic of roughness 0.525 it shows the sun. On both backends, 16 pixels a side
def mixshaded():
    shown, lit, was = bpy.context.window.scene, opened('mix shaded', sky=(0, 0, 0)), preferences.device
    lit.flex_restir, lit.flex_samples = False, 64
    lit.render.resolution_x = lit.render.resolution_y = 16
    lit.camera = bpy.data.objects.new('mix shaded camera', bpy.data.cameras.new('mix shaded camera'))
    lit.collection.objects.link(lit.camera)
    lit.camera.data.type, lit.camera.data.ortho_scale, lit.camera.location = 'ORTHO', 1, (0, 0, 5)
    lit.collection.objects.link(sun := bpy.data.objects.new('mix shaded sun', bpy.data.lights.new('sun', 'SUN')))
    sun.rotation_euler, sun.data.energy = (0.6, 0, 0), 3
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('mix shaded'))
    lit.collection.objects.link(bpy.data.objects.new('mix shaded', mesh))
    mesh.materials.append(material := bpy.data.materials.new('mix shaded'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    nodes.remove(nodes['Principled BSDF'])
    diffuse, glossy, mix = (nodes.new(kind) for kind in ('ShaderNodeBsdfDiffuse', 'ShaderNodeBsdfGlossy',
        'ShaderNodeMixShader'))
    diffuse.inputs['Color'].default_value, glossy.inputs['Roughness'].default_value = (1, 0, 0, 1), 0.05
    glossy.inputs['Color'].default_value = (1, 1, 1, 1)
    links.new(diffuse.outputs[0], mix.inputs[1]), links.new(glossy.outputs[0], mix.inputs[2])
    (dark := nodes.new('ShaderNodeEmission')).inputs['Strength'].default_value = 0
    dimmed = nodes.new('ShaderNodeMixShader')
    links.new(glossy.outputs[0], dimmed.inputs[1]), links.new(dark.outputs[0], dimmed.inputs[2])
    mix.inputs[0].default_value = dimmed.inputs[0].default_value = 0.5
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = {}
        for name, shader in (('diffuse', diffuse), ('glossy', glossy), ('mix', mix), ('dimmed', dimmed)):
            links.new(shader.outputs[0], nodes['Material Output'].inputs['Surface'])
            seen[name] = render(lit, 16).mean((0, 1))
        due = (seen['diffuse'] + seen['glossy']) / 2
        assert numpy.isfinite(seen['mix']).all() and seen['diffuse'][0] > 0.1 and numpy.all(numpy.abs(seen['mix']
            - due) < 0.01 + 0.03 * due), ('mix shaded', preferences.device, seen)
        assert numpy.all(numpy.abs(seen['dimmed'] - seen['glossy'] / 2) < 0.01), ('dimmed glossy', preferences.device,
            seen)
    preferences.device = was
    bpy.context.window.scene = shown
mixshaded()

# Light passes a surface of several closures by their weights times what each passes, by a light sample's shadow ray as
# along a path: strips of Transparent added to a black Diffuse pass its colour, white and tinted, mixed with it its
# weight, whatever the closures' weights sum to beside an Emission, left alone by one, two Transparents added the sum of
# theirs, and a black clear Principled of Alpha 0.5, mixed by half with an Emission, a quarter. As shares of their
# weights' sum the shadow rays passed half of the first two, 0.5 for 0.3 of the fourth and a third of the sixth; the
# one left alone, blended with the Emission, passed 0.35 for 0.5 and reflected. Against the floor past the strips: lit
# by a sun straight above, the strips hidden from the camera, then glowing, seen through them; and over a black floor
# their Emissions glow by their weights
def passed():
    clear, black, glow = ('BsdfTransparent', 1, 1, 1), ('BsdfDiffuse', 0, 0, 0), ('Emission', 1, 1, 1)
    veil = 'BsdfPrincipled', 0, 0, 0
    strips = (((clear, black), None, 1), ((('BsdfTransparent', 0.8, 0.4, 0.2), black), None, (0.8, 0.4, 0.2)),
        ((clear, black), 0.7, 0.3), ((glow, ((clear, black), 0.5)), 0.6, 0.3), ((glow, clear), 0.5, 0.5),
        ((((('BsdfTransparent', 0.5, 0.5, 0.5), ('BsdfTransparent', 0.3, 0.3, 0.3)), None), black), None, 0.8),
        ((glow, veil), 0.5, 0.25))
    shown, lit, was = bpy.context.window.scene, opened('passed', sky=(0, 0, 0)), preferences.device
    lit.flex_restir, lit.flex_samples, lit.render.resolution_x, lit.render.resolution_y = False, 256, 64, 64
    lit.camera = add(bpy.data.cameras.new('passed'), (3.5, 0, 5), into=lit)
    lit.camera.data.type, lit.camera.data.ortho_scale = 'ORTHO', 8
    sun = add(bpy.data.lights.new('passed', 'SUN'), (0, 0, 3), into=lit).data
    def strip(name, x, z, width):  # A sheet along y of a width along x, its material's nodes and links
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata([(x + a * width / 2, b * 4, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [],
            [(0, 1, 2, 3)])
        mesh.materials.append(material := bpy.data.materials.new(name))
        return add(mesh, (0, 0, 0), into=lit), material.node_tree
    def shaded(tree, shader, factor):  # The output of a shader, or of two added, or mixed by the factor
        if isinstance(shader[0], str):
            node = tree.nodes.new('ShaderNode' + shader[0])
            node.inputs[0].default_value = (*shader[1:], 1)
            if shader is glow: glows.append(node.inputs['Strength'])
            if shader is veil:
                for name, value in (('Transmission Weight', 1), ('IOR', 1), ('Alpha', 0.5)):
                    node.inputs[name].default_value = value
            return node.outputs[0]
        both = tree.nodes.new('ShaderNodeAddShader' if factor is None else 'ShaderNodeMixShader')
        if factor is not None: both.inputs[0].default_value = factor
        for socket, part in zip((*both.inputs,)[-2:], shader):
            tree.links.new(shaded(tree, *(part if isinstance(part[0], tuple) else (part, None))), socket)
        return both.outputs[0]
    floor = strip('passed floor', 3.5, 0, 10)[1].nodes['Principled BSDF']
    plates, glows = [], []
    for x, (shader, factor, _) in enumerate(strips):
        plate, tree = strip(f'passed {x}', x, 1, 1)
        tree.links.new(shaded(tree, shader, factor), tree.nodes['Material Output'].inputs['Surface'])
        plates.append(plate)
    due = numpy.array([numpy.broadcast_to(share, 3) for *_, share in strips])
    own = numpy.array((0, 0, 0, 0.4, 0.5, 0, 0.5))[:, None].repeat(3, 1)  # Their Emissions' weights
    for preferences.device in ('OPTIX', 'VULKAN'):
        for kind, share, tolerance in (('light samples', due, 0.003), ('paths', due, 0.02), ('glow', own, 0.02)):
            sun.energy, floor.inputs['Emission Strength'].default_value = 3 * (kind == 'light samples'), kind == 'paths'
            floor.inputs['Base Color'].default_value = (*(kind != 'glow',) * 3, 1)
            for strength in glows: strength.default_value = kind == 'glow'
            for plate in plates: plate.visible_camera = kind != 'light samples'
            seen = render(lit, 64)
            seen = numpy.array([seen[:, 8 * x + 1:8 * x + 7].mean((0, 1)) for x in range(8)])
            seen = seen[:7] if kind == 'glow' else seen[:7] / seen[7]
            print('PASSED', preferences.device, kind, seen.round(4).tolist(), flush=True)
            assert numpy.allclose(seen, share, atol=tolerance), ('passed', preferences.device, kind, seen)
    preferences.device = was
    bpy.context.window.scene = shown
passed()

# A mix covers and passes by its shaders' weights times their Alphas, whether seen, lit or shadowing: strips of two
# Principleds, no specular, mixed at Alpha 0, which leaves nothing of them, mixed 0.75 to 0.25 at Alphas 0.5 and 1,
# added at 0.5 and 0.75, one of 0.5 mixed with a Transparent of grey 0.5, two of an image's alpha of 0.5. Black, they
# pass the light of a sun straight above and that of the glowing floor seen through them, their shares of the bare
# floor's past them; over a black floor, red and glowing blue, they reflect a sun of 3 W / m^2 and glow by what they
# cover. Seen, they stood solid, their Alphas ignored
def alphas():
    strips = ((0.5, 0, 0, 1, 0), (0.25, 0.5, 1, 0.375, 0.625), (None, 0.5, 0.75, 0.75, 1.25), (0.5, 0.5, None, 0.5,
        0.25), (0.5, 'image', 'image', 0.5, 0.5))  # The factor, None added; the Alphas; what it passes and covers
    shown, lit, was = bpy.context.window.scene, opened('alphas', sky=(0, 0, 0)), preferences.device
    lit.flex_restir, lit.flex_samples, lit.render.resolution_x, lit.render.resolution_y = False, 256, 48, 48
    lit.camera = add(bpy.data.cameras.new('alphas'), (2.5, 0, 5), into=lit)
    lit.camera.data.type, lit.camera.data.ortho_scale = 'ORTHO', 6
    sun = add(bpy.data.lights.new('alphas', 'SUN'), (0, 0, 3), into=lit).data
    picture = bpy.data.images.new('alphas', 1, 1, alpha=True)
    picture.pixels.foreach_set((1, 1, 1, 0.5))
    def strip(x, z, width):  # A sheet along y of a width along x, and its material's tree
        mesh = bpy.data.meshes.new('alphas')
        mesh.from_pydata([(x + a * width / 2, b * 4, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [],
            [(0, 1, 2, 3)])
        mesh.materials.append(material := bpy.data.materials.new('alphas'))
        return add(mesh, (0, 0, 0), into=lit), material.node_tree
    floor = strip(2.5, 0, 8)[1].nodes['Principled BSDF']
    floor.inputs['Specular IOR Level'].default_value = 0
    plates, parts = [], []
    for x, (factor, *both, _, _) in enumerate(strips):
        plate, tree = strip(x, 1, 1)
        plates.append(plate)
        joined = tree.nodes.new('ShaderNodeAddShader' if factor is None else 'ShaderNodeMixShader')
        if factor is not None: joined.inputs[0].default_value = factor
        for socket, alpha in zip((*joined.inputs,)[-2:], both):
            part = tree.nodes.new('ShaderNodeBsdfTransparent' if alpha is None else 'ShaderNodeBsdfPrincipled')
            tree.links.new(part.outputs[0], socket)
            if alpha is None: part.inputs['Color'].default_value = (0.5, 0.5, 0.5, 1)
            else:
                parts.append(part)
                part.inputs['Specular IOR Level'].default_value = 0
                part.inputs['Emission Color'].default_value = (0, 0, 1, 1)
                if alpha == 'image':
                    read = tree.nodes.new('ShaderNodeTexImage')
                    read.image = picture
                    tree.links.new(read.outputs['Alpha'], part.inputs['Alpha'])
                else: part.inputs['Alpha'].default_value = alpha
        tree.links.new(joined.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    passes, covers = numpy.array([shares for *_, shares, _ in strips]), numpy.array([share for *_, share in strips])
    due = {'lit': passes[:, None].repeat(3, 1), 'through': passes[:, None].repeat(3, 1),
        'seen': covers[:, None] * (3 / math.pi, 0, 1)}
    for preferences.device in ('OPTIX', 'VULKAN'):
        for kind, share in due.items():
            sun.energy, floor.inputs['Emission Strength'].default_value = 3 * (kind != 'through'), kind == 'through'
            floor.inputs['Base Color'].default_value = (*(kind != 'seen',) * 3, 1)
            for part in parts:
                part.inputs['Base Color'].default_value = (kind == 'seen', 0, 0, 1)
                part.inputs['Emission Strength'].default_value = kind == 'seen'
            for plate in plates: plate.visible_camera = kind != 'lit'
            seen = render(lit, 48)
            seen = numpy.array([seen[:, 8 * x + 1:8 * x + 7].mean((0, 1)) for x in range(6)])
            seen = seen[:5] if kind == 'seen' else seen[:5] / seen[5]
            print('ALPHAS', preferences.device, kind, seen.round(4).tolist(), flush=True)
            assert numpy.allclose(seen, share, atol=0.02), ('alphas', preferences.device, kind, seen)
    preferences.device = was
    bpy.context.window.scene = shown
alphas()

# Camera rays start at the clip start: an emitter shows through a perspective camera past a black plane nearer than it.
# And they start in the volume there, not the camera's: in an absorbing cube with the near plane below it, through
# either camera, a floor shines unattenuated. And they end at the clip end: the emitter past it vanishes from either,
# and past a perspective one's at a clip range as wide as 1e6. On both backends
scene = new('clip', sky=(0, 0, 0))
scene.flex_samples = 64
scene.camera = add(bpy.data.cameras.new('clip'), (0, 0, 2))
plane('wall', 0, 0, 4).inputs['Base Color'].default_value = (0, 0, 0, 1)
glow = plane('glow', 0, 0, 8)
glow.inputs['Base Color'].default_value, glow.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
glow.inputs['Emission Strength'].default_value = 1
murk = shape('murk', lambda bm: bmesh.ops.create_cube(bm, size=2), (0, 0, 0)).id_data
murk.nodes.remove(murk.nodes['Principled BSDF'])
absorb = murk.nodes.new('ShaderNodeVolumeAbsorption')
absorb.inputs['Color'].default_value, absorb.inputs['Density'].default_value = (0.2, 0.2, 0.2, 1), 2
murk.links.new(absorb.outputs[0], murk.nodes['Material Output'].inputs['Volume'])
wall, glow, cube, camera = (bpy.data.objects[name] for name in ('wall', 'glow', 'murk', 'clip'))
for device in ('OPTIX', 'VULKAN'):
    preferences.device = device
    wall.location.z, wall.hide_render, glow.location.z, cube.hide_render = 1.5, False, -1, True
    camera.location.z, camera.data.type, camera.data.clip_start, camera.data.clip_end = 2, 'PERSP', 1, 100
    assert abs(render().mean() - 1) < 0.05, f'clip start {device}'
    wall.hide_render, glow.location.z, cube.hide_render = True, -2, False
    camera.location.z, camera.data.clip_start = 0.9, 2
    for kind in ('ORTHO', 'PERSP'):
        camera.data.type = kind
        assert abs(render().mean() - 1) < 0.05, f'medium at the near plane {kind} {device}'
    glow.location.z, cube.hide_render = -1, True
    camera.location.z, camera.data.clip_start, camera.data.clip_end = 2, 0.1, 2
    for kind in ('ORTHO', 'PERSP'):
        camera.data.type = kind
        assert render().mean() < 0.05, f'clip end {kind} {device}'
    camera.data.clip_start, camera.data.clip_end, glow.location.z, glow.scale = 1e-3, 1000, -1018, (100, 100, 1)
    assert render().mean() < 0.05, f'clip end of a wide range {device}'
    glow.scale = (1, 1, 1)
preferences.device = device = 'OPTIX'  # The default again, for the tests below

# Instances of one mesh pipe its arrays once: a collection instanced three times, one of them turned and stretched,
# exports one mesh and three instances, and renders exactly as three copies of their own of it do, which the renderer
# traces alike
scene = opened('instances')
scene.camera = add(bpy.data.cameras.new('instances'), (0, 0, 2))
plane('shared', 0, 0, 0.4)
shared, ob = bpy.data.collections.new('shared'), bpy.data.objects['shared']
scene.collection.objects.unlink(ob), shared.objects.link(ob)
empties = [bpy.data.objects.new(f'instance {x}', None) for x in (-0.5, 0, 0.5)]
for empty, x in zip(empties, (-0.5, 0, 0.5)):
    empty.instance_type, empty.instance_collection, empty.location = 'COLLECTION', shared, (x, 0, 0)
    scene.collection.objects.link(empty)
empties[2].rotation_euler, empties[2].scale = (0.3, 0.2, 0.5), (1, 1.5, 1)
exporter = exported()
header = numpy.frombuffer(exporter.requests.getvalue(), 'I', count=10)
assert header[0] == flex.SCENE and (header[1], header[8], header[9]) == (6, 2, 3), 'mesh piped once'
# No launch past the eighth (NATIVE_AFTER), from which on a scene's own programs may take over, equal to rounding alone
scene.flex_samples = 8
instanced = render()
scene.flex_samples = 256
# A bake reads its own mesh's UVs past the instances sharing one: a noise baked over a plane after them renders as
# when they're hidden, its plane's mesh then the first; the bottom rows see it alone
baking = plane('baking', 0, -0.5, 0.3)
baking.inputs['Base Color'].default_value, baking.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
noise = baking.id_data.nodes.new('ShaderNodeTexNoise')
noise.inputs['Scale'].default_value = 50
baking.id_data.links.new(noise.outputs['Color'], baking.inputs['Emission Color'])
exporter = exported()
baked = render()[:20]
for empty in empties: empty.hide_render = True
alone = render()[:20]
for empty in empties: empty.hide_render = False
assert exporter.placed and numpy.abs(alone - baked).mean() < 0.005, 'bake past shared meshes'
bpy.data.objects['baking'].hide_render = True
for empty in empties:
    copy = bpy.data.objects.new('copy', ob.data.copy())  # Placed as the empty, as the mesh sits at the origin
    copy.location, copy.rotation_euler, copy.scale = empty.location, empty.rotation_euler, empty.scale
    scene.collection.objects.link(copy)
    empty.hide_render = True
scene.flex_samples = 8  # As the instances' picture
assert numpy.array_equal(instanced, render()), 'instances as copies'

# Blender's other instancing pipes a mesh once and renders exactly as copies of their own of its instances do: linked
# duplicates; geometry nodes' Instance on Points of an object, of a collection and of geometry it makes, and of an
# object on a host a collection instances; hair particles of an object; vertex and face instancing. The particles' and
# Object Info's source is hidden, whose instances Blender's renders keep, and a vertex instancer's hidden child stays
# hidden, as there; each case its triangles and instances, geometry nodes' host among them, its own mesh left empty
def instancing(name, build, triangles, count, objects=False):  # Copies of the instances, or of the objects
    global scene
    scene = opened(name)
    scene.camera = add(bpy.data.cameras.new(name), (0, 0, 3))
    plane(f'{name} seed', 0, 0, 0.3)
    build(bpy.data.objects[f'{name} seed'])
    exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
    assert tuple(numpy.frombuffer(exporter.requests.getvalue(), 'I', count=10)[8:]) == (triangles, count), name
    image = render()
    copies = [(x.object.data.copy(), x.matrix_world.copy()) for x in depsgraph.object_instances
        if x.object.type == 'MESH' and x.is_instance != objects]
    for ob in scene.objects: ob.hide_render = True
    placed = [(add(data, (0, 0, 0)), matrix) for data, matrix in copies]
    for ob, matrix in placed: ob.matrix_world = matrix
    bpy.context.view_layer.update()
    copied = render()  # Exactly where an object holds the instance's matrix exactly, else within 1%, as turned below
    exact = all(ob.matrix_world == matrix for ob, matrix in placed)
    assert numpy.array_equal(image, copied) if exact else numpy.isclose(image.mean(), copied.mean(), rtol=0.01) \
        and numpy.allclose(blocks(image), blocks(copied), atol=0.02), f'{name} as copies'
def host(name):  # A plane of 2 of four vertices and one face
    plane(name, 0, 0, 2)
    return bpy.data.objects[name]
def nodes(name, instance):  # Instance on Points at a host's vertices of what instance makes in the tree
    tree, ob = bpy.data.node_groups.new(name, 'GeometryNodeTree'), host(name)
    ob.modifiers.new('instances', 'NODES').node_group = tree
    for direction in ('INPUT', 'OUTPUT'):
        tree.interface.new_socket('Geometry', in_out=direction, socket_type='NodeSocketGeometry')
    on = tree.nodes.new('GeometryNodeInstanceOnPoints')
    tree.links.new(tree.nodes.new('NodeGroupInput').outputs[0], on.inputs['Points'])
    tree.links.new(instance(tree), on.inputs['Instance'])
    tree.links.new(on.outputs[0], tree.nodes.new('NodeGroupOutput').inputs[0])
def info(tree, kind, field, value):  # An object's or a collection's geometry, as instances
    node = tree.nodes.new(kind)
    node.inputs[field].default_value = value
    if 'As Instance' in node.inputs: node.inputs['As Instance'].default_value = True
    return node.outputs['Geometry' if 'Geometry' in node.outputs else 'Instances']
def ico(tree):
    node = tree.nodes.new('GeometryNodeMeshIcoSphere')
    node.inputs['Radius'].default_value, node.inputs['Subdivisions'].default_value = 0.15, 1
    return node.outputs[0]
def collected(seed):
    group = bpy.data.collections.new('seeds')
    scene.collection.objects.unlink(seed), group.objects.link(seed)
    nodes('collected host', lambda tree: info(tree, 'GeometryNodeCollectionInfo', 'Collection', group))
def nested(seed):  # On points of a host a collection instances
    seed.hide_render, group = True, bpy.data.collections.new('hosts')
    nodes('nested host', lambda tree: info(tree, 'GeometryNodeObjectInfo', 'Object', seed))
    ob = bpy.data.objects['nested host']
    scene.collection.objects.unlink(ob), group.objects.link(ob)
    empty = bpy.data.objects.new('hosts', None)
    empty.instance_type, empty.instance_collection = 'COLLECTION', group
    scene.collection.objects.link(empty)
def hair(seed, grouped=False):  # Of the seed, or of a collection of it, which no strands of the emitter's come from
    seed.hide_render, emitter = not grouped, host('hair collection emitter' if grouped else 'hair emitter')
    settings = emitter.modifiers.new('hair', 'PARTICLE_SYSTEM').particle_system.settings
    settings.type, settings.count, settings.emit_from, settings.use_emit_random = 'HAIR', 4, 'VERT', False
    settings.render_type, settings.instance_object, settings.particle_size = 'OBJECT', seed, 1
    if grouped:
        settings.render_type, settings.instance_collection = 'COLLECTION', bpy.data.collections.new('hair seeds')
        scene.collection.objects.unlink(seed), settings.instance_collection.objects.link(seed)
    emitter.show_instancer_for_render = False
def children(kind, seed):  # The seed instanced at the host's vertices or faces, beside a hidden child
    ob = host(f'{kind} host')
    seed.parent, ob.instance_type, ob.show_instancer_for_render = ob, kind, False
    hidden = add(bpy.data.meshes.new(f'{kind} hidden'), (0, 0, 0))
    hidden.parent, hidden.hide_render = ob, True
instancing('linked', lambda seed: [add(seed.data, (x, 0, 0)) for x in (-0.6, 0.6)], 2, 3, True)
# Objects linking one curve, one of them through an array, pipe each the mesh it evaluates to, as copies of it do
scene = opened('linked curves')
curve = bpy.data.curves.new('linked curve', 'CURVE')
curve.bevel_depth, spline = 0.1, curve.splines.new('POLY')
spline.points.add(1)
spline.points[1].co = (1, 0, 0, 1)
linking = [add(curve, (0, y, 0)) for y in (-0.5, 0.5)]
linking[1].modifiers.new('array', 'ARRAY').count = 3
def triangles():  # Of the scene piped
    exporter = exported()
    return numpy.frombuffer(exporter.requests.getvalue(), 'I', count=9)[8]
linked, linking[1].data = triangles(), curve.copy()
assert linked == triangles(), 'linked curves'
instancing('on points', lambda seed: (setattr(seed, 'hide_render', True), nodes('points host',
    lambda tree: info(tree, 'GeometryNodeObjectInfo', 'Object', seed))), 2, 5)
instancing('collected', collected, 2, 5)
instancing('made', lambda seed: (setattr(seed, 'hide_render', True), nodes('made host', ico)), 20, 5)
instancing('nested', nested, 2, 5)
instancing('hair', hair, 2, 4)
instancing('hair collection', lambda seed: hair(seed, True), 2, 4)
instancing('vertex instanced', lambda seed: children('VERTS', seed), 2, 4)
instancing('face instanced', lambda seed: children('FACES', seed), 2, 1)

# Geometry nodes' instance attributes reach the Attribute node of type Instancer per instance, as Cycles reads them: a
# color by each instance's index drives the emission of four planes, and of eight on two levels, where the inner level's
# overrides the outer's; each plane's pixel holds its instance's color, on both backends
def tinted(name, nested):
    global scene
    scene = opened(name, (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new(name), (0, 0, 5))  # Sees [-1.8, 1.8]^2: the nested reach 1.4
    bsdf, seed = plane(f'{name} seed', 0, 0, 0.3), bpy.data.objects[f'{name} seed']
    seed.hide_render, bsdf.inputs['Base Color'].default_value = True, (0, 0, 0, 1)
    bsdf.inputs['Emission Strength'].default_value, read = 1, bsdf.id_data.nodes.new('ShaderNodeAttribute')
    read.attribute_type, read.attribute_name = 'INSTANCER', 'tint'
    bsdf.id_data.links.new(read.outputs['Color'], bsdf.inputs['Emission Color'])
    tree = bpy.data.node_groups.new(name, 'GeometryNodeTree')
    host(f'{name} host').modifiers.new('instances', 'NODES').node_group = tree
    for direction in ('INPUT', 'OUTPUT'):
        tree.interface.new_socket('Geometry', in_out=direction, socket_type='NodeSocketGeometry')
    def level(points, instance, scale):  # Instances on the points, tinted by their index times the scale
        on, tint, color = (tree.nodes.new(kind) for kind in ('GeometryNodeInstanceOnPoints',
            'GeometryNodeStoreNamedAttribute', 'FunctionNodeCombineColor'))
        tree.links.new(points, on.inputs['Points']), tree.links.new(instance, on.inputs['Instance'])
        tint.domain, tint.data_type, tint.inputs['Name'].default_value = 'INSTANCE', 'FLOAT_COLOR', 'tint'
        for k, factor in enumerate(scale):
            times = tree.nodes.new('ShaderNodeMath')
            times.operation, times.inputs[1].default_value = 'MULTIPLY', factor
            tree.links.new(tree.nodes.new('GeometryNodeInputIndex').outputs[0], times.inputs[0])
            tree.links.new(times.outputs[0], color.inputs[k])
        tree.links.new(on.outputs[0], tint.inputs['Geometry']), tree.links.new(color.outputs[0], tint.inputs['Value'])
        return tint.outputs[0]
    instance = info(tree, 'GeometryNodeObjectInfo', 'Object', seed)
    if nested:  # On two points 0.4 apart, inside each outer instance
        grid = tree.nodes.new('GeometryNodeMeshLine')
        grid.inputs['Count'].default_value, grid.inputs['Offset'].default_value = 2, (0.4, 0, 0)
        instance = level(grid.outputs[0], instance, (0.6, 0.1, 0.3))
    tree.links.new(level(tree.nodes.new('NodeGroupInput').outputs[0], instance, (0.2, 0.3, 0.1)),
        tree.nodes.new('NodeGroupOutput').inputs[0])
    devices = bpy.context.preferences.addons[flex.__name__].preferences
    depsgraph = bpy.context.evaluated_depsgraph_get()
    placed = [(x.matrix_world.translation.copy(), x.persistent_id[1]) for x in depsgraph.object_instances
        if x.is_instance]  # Each at its innermost level's index
    assert len(placed) == (8 if nested else 4), name
    for device in ('OPTIX', 'VULKAN'):
        devices.device = device
        pixels = render()
        for location, index in placed:
            x, y = (int(c * SIZE) for c in bpy_extras.object_utils.world_to_camera_view(scene, scene.camera,
                location)[:2])
            want = numpy.array((0.6, 0.1, 0.3) if nested else (0.2, 0.3, 0.1)) * index
            assert numpy.allclose(pixels[y, x], want, atol=0.02), (name, device, index, pixels[y, x], want)
    devices.device = 'OPTIX'
tinted('tinted', False)
tinted('nested tint', True)
# Instances of the points Distribute Points on Faces makes, whose ids aren't their indices, each read their own: a tint
# of each one's position reads as where it is
scene = opened('distributed')
plane('distributed seed', 0, 0, 0.05)
tree = bpy.data.node_groups.new('distributed', 'GeometryNodeTree')
host('distributed host').modifiers.new('instances', 'NODES').node_group = tree
for direction in ('INPUT', 'OUTPUT'):
    tree.interface.new_socket('Geometry', in_out=direction, socket_type='NodeSocketGeometry')
spread, on, tint = (tree.nodes.new(kind) for kind in ('GeometryNodeDistributePointsOnFaces',
    'GeometryNodeInstanceOnPoints', 'GeometryNodeStoreNamedAttribute'))
tint.domain, tint.data_type, tint.inputs['Name'].default_value = 'INSTANCE', 'FLOAT_COLOR', 'tint'
for a, b in ((tree.nodes.new('NodeGroupInput').outputs[0], spread.inputs['Mesh']), (spread.outputs['Points'],
        on.inputs['Points']), (info(tree, 'GeometryNodeObjectInfo', 'Object', bpy.data.objects['distributed seed']),
        on.inputs['Instance']), (on.outputs[0], tint.inputs['Geometry']), (tree.nodes.new('GeometryNodeInputPosition'
        ).outputs[0], tint.inputs['Value']), (tint.outputs[0], tree.nodes.new('NodeGroupOutput').inputs[0])):
    tree.links.new(a, b)
stand = bpy.data.objects.new('distributed stand', None)  # And once more by an Empty, whose instances these are then
stand.instance_type, stand.instance_collection = 'COLLECTION', bpy.data.collections.new('distributed')
stand.instance_collection.objects.link(bpy.data.objects['distributed host']), scene.collection.objects.link(stand)
module['IDS'].clear(), module['INSTANCER'].clear(), module['INSTANCER'].update(tint=0)
read = [(flex.instancer(x)[0][:3], x.matrix_world.translation.copy()) for x in bpy.context.evaluated_depsgraph_get(
    ).object_instances if x.is_instance and x.object.name == 'distributed seed']
assert len(read) > 10 and all(numpy.allclose(tint, where, atol=1e-5) for tint, where in read), 'distributed tint'
# Of an Empty's instance, which no nodes make, it is the property of the name of the Empty, else of the object, else of
# its mesh, a custom one or one at a path, as Cycles' pictures have it, and zeros without; its export ended a render
scene = opened('tinted stand')
shade, seed = plane('tinted stand', 0), bpy.data.objects['tinted stand']
read = shade.id_data.nodes.new('ShaderNodeAttribute')
shade.id_data.links.new(read.outputs['Color'], shade.inputs['Base Color'])
stand = bpy.data.objects.new('tinted stand', None)
stand.instance_type, stand.instance_collection = 'COLLECTION', bpy.data.collections.new('tinted stand')
stand.instance_collection.objects.link(seed), scene.collection.objects.unlink(seed)
scene.collection.objects.link(stand)
stand.color, read.attribute_type = (0.1, 0.2, 0.3, 0.4), 'INSTANCER'
for block, value, name, due in ((stand, 'words', 'tint', (0,) * 4), (seed.data, 0.5, 'tint', (0.5, 0.5, 0.5, 1)), (seed,
        (1, 2), 'tint', (1, 2, 0, 1)), (stand, 3, 'tint', (3, 3, 3, 1)), (stand, 3, 'color', stand.color)):
    block['tint'], read.attribute_name = value, name
    block.update_tag(), bpy.context.view_layer.update()
    exported()
    seen = next(flex.instancer(x)[0] for x in bpy.context.evaluated_depsgraph_get().object_instances
        if x.is_instance)
    assert numpy.allclose(seen, due), ('tinted stand', block.name, name, seen, due)
# An object that is no instance has its own, else its mesh's; and a kept engine pipes either anew as its keys change it,
# beside a world's volume too, whose box has none
kept, tree = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0), scene.world.node_tree
kept.start = lambda *given: Viewport.engine.start(kept, *given)
tree.links.new(tree.nodes.new('ShaderNodeVolumePrincipled').outputs[0], tree.nodes['World Output'].inputs['Volume'])
read.attribute_name = 'tint'
for holder, kind in ((stand, 'COLLECTION'), (seed, 'NONE')):
    stand.instance_type = kind
    if holder is seed: scene.collection.objects.link(seed)
    for value in 0.25, 0.5:
        holder['tint'] = value
        holder.update_tag(refresh={'TIME'}), bpy.context.view_layer.update()
        kept.requests = io.BytesIO()
        kept.start(updated(bpy.context.evaluated_depsgraph_get(), holder, is_updated_transform=False), True)
        assert struct.pack('<4f', *(value,) * 3, 1) in kept.requests.getvalue(), ('tinted kept', holder.name, value)

# A leaf card, open and lit only from behind, passes at most a thousandth of what the same panel gives it from the front,
# though its shading normals lean 15 degrees: a bounce arriving behind a shading normal keeps the face's sides
scene = opened('leaf', (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('leaf'), (0, 0, 0.5))
scene.render.resolution_x = scene.render.resolution_y = 128
def lum():  # The scene rendered at its own size, its pixels' mean of the channels
    return render(scene, 128).mean(2)
devices = bpy.context.preferences.addons[flex.__name__].preferences
card = shape('card', lambda bm: bmesh.ops.create_grid(bm, x_segments=8, y_segments=8, size=0.1), (0, 0, 0))
card.inputs['Base Color'].default_value, card.inputs['IOR'].default_value = (0.8, 0.8, 0.8, 1), 1
bpy.data.meshes['card'].shade_smooth()
bpy.data.meshes['card'].normals_split_custom_set([(math.sin(math.pi / 12), 0, math.cos(math.pi / 12))]
    * len(bpy.data.meshes['card'].loops))
panel = shape('panel', lambda bm: bmesh.ops.create_grid(bm, size=0.15), (0, 0, -0.05))
panel.inputs['Base Color'].default_value, panel.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1, 1, 1, 1)
panel.inputs['Emission Strength'].default_value, bpy.data.objects['panel'].visible_camera = 1, False
lamp = bpy.data.objects['panel']
for device in ('OPTIX', 'VULKAN'):
    devices.device = device
    lamp.location.z, lamp.rotation_euler.x = 0.05, math.pi  # In front, facing the card
    front = lum().mean()
    lamp.location.z, lamp.rotation_euler.x = -0.05, 0
    behind = lum().mean()
    print('LEAF', device, float(front), float(behind))
    assert front > 0.01 and behind < 1e-3 * front, ('leaf card lit through', device, float(front), float(behind))
devices.device = device = 'OPTIX'
# Rays reach a mesh in its own space through its instance's transform, its normals turned by the adjugate: a smooth
# sphere turned and stretched unevenly under the sun shades as a copy of it with the transform applied to its mesh does,
# on both backends
scene = opened('turned', (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('turned view'), (0, 0, 4))
add(bpy.data.lights.new('turned sun', 'SUN'), (0, 0, 5), (0.5, 0.3, 0)).data.energy = math.pi
shape('turned', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=48, v_segments=24, radius=1,
    calc_uvs=True), (0, 0, 0), (0.4, 0.3, 0.2))
ball = bpy.data.objects['turned']
ball.data.shade_smooth()
ball.scale = (1, 0.5, 0.7)
here = starting('turned instance', 'turned instance blocks', 'mirrored instance')
turned = [render_on(device) for device in here]
ball.data.transform(ball.matrix_world)
ball.matrix_world = Matrix.Identity(4)
for device, before in zip(here, turned):
    after = render_on(device)
    assert numpy.isclose(before.mean(), after.mean(), rtol=0.01), f'turned instance {device}'
    assert numpy.allclose(blocks(before), blocks(after), atol=0.02), f'turned instance blocks {device}'
preferences.device = device = 'OPTIX'
# Mirrored by a negative scale and turned, it shades as its mirrored copy, whose faces flip as applying the scale
# flips them: matte, of clear or colored glass, its upper half matte or not, as smoke and under normal maps leaning
# along either axis, over a glowing floor, and without a map bidirectionally as well. A map's normals, turned from the
# object as Cycles' are, are the copy's where the transform stretches it evenly alone, mirrored or not
floor = shape('turned floor', lambda bm: bmesh.ops.create_grid(bm, size=1), (0.6, 0, -1.5)).inputs
floor['Base Color'].default_value, floor['Specular IOR Level'].default_value = (0, 0, 0, 1), 0
floor['Emission Color'].default_value, floor['Emission Strength'].default_value = (1, 1, 1, 1), 1
whole = ball.data
def looks(name, glass=False, filled=False, mapped=None, surface=True):
    material = bpy.data.materials.new(name)
    nodes, links = material.node_tree.nodes, material.node_tree.links
    bsdf, output = nodes['Principled BSDF'], nodes['Material Output']
    bsdf.inputs['Roughness'].default_value, bsdf.inputs['Transmission Weight'].default_value = 0 if glass else 1, glass
    if filled:
        absorber = nodes.new('ShaderNodeVolumeAbsorption')
        absorber.inputs['Color'].default_value = (0.2, 0.5, 0.9, 1)
        links.new(absorber.outputs[0], output.inputs['Volume'])
    if mapped:
        nodes.new('ShaderNodeNormalMap').inputs['Color'].default_value = (*mapped, 1)
        links.new(nodes['Normal Map'].outputs[0], bsdf.inputs['Normal'])
    if not surface: nodes.remove(bsdf)
    return material
for look in (whole.materials[0], looks('clear', True), looks('colored', True, True), looks('halves', True, True),
        looks('smoke', False, True, surface=False), looks('mapped along u', mapped=(0.75, 0.5, 0.933)),
        looks('mapped along v', mapped=(0.5, 0.75, 0.933)), looks('mapped glass', True, mapped=(0.75, 0.6, 0.9)),
        looks('mapped colored', True, True, (0.75, 0.6, 0.9))):
    for scene.flex_light_paths in (False, True)[:1 + ('mapped' not in look.name)]:
        ball.data = whole.copy()
        ball.data.materials[0] = look
        if look.name == 'halves':
            ball.data.materials.append(whole.materials[0])
            ball.data.polygons.foreach_set('material_index', [int(face.center.z > 0) for face in whole.polygons])
        ball.scale = (-1, 1, 1) if 'mapped' in look.name else (-1, 0.5, 0.7)
        ball.rotation_euler = (0.4, 0.3, 0.2)
        mirrored = [render_on(device) for device in here]
        ball.data.transform(ball.matrix_world)
        ball.data.flip_normals()
        ball.matrix_world = Matrix.Identity(4)
        for device, before in zip(here, mirrored):
            after, at = render_on(device), (look.name, device, scene.flex_light_paths)
            off = numpy.abs(blocks(before) - blocks(after)).max()
            print('MIRRORED INSTANCE', *at, before.mean(), after.mean(), off, flush=True)
            assert numpy.isclose(before.mean(), after.mean(), rtol=0.01) and off < 0.02, ('mirrored instance', *at)
preferences.device = device = 'OPTIX'

# An object of no triangles adds none: a mesh of points alone, linked before a plane and placed apart from it, leaves
# the render the plane's alone
scene = opened('none')
scene.camera = add(bpy.data.cameras.new('none'), (0, 0, 2))
points = bpy.data.meshes.new('points')
points.from_pydata([(0, 0, 0), (0.1, 0, 0), (0, 0.1, 0)], [], [])
add(points, (0.5, 0, 0))
plane('lone', -0.5, 0, 0.5)
pointed = render()
bpy.data.objects['points'].hide_render = True
assert numpy.array_equal(pointed, render()), 'no triangles, no geometry'

# Strands: a plane growing red particle hair as paths, 40 strands of 20 simple children each, and beside it a curves
# object of 30 green strands, seen from above under the sky at 16 samples. On both backends each covers pixels of its
# color, as many on either within a tenth; the emitter hidden, its hair alone still; hidden, none
scene = opened('hair')
scene.flex_samples, scene.camera = 16, add(bpy.data.cameras.new('hair'), (0, -1.2, 0.9), (math.radians(55), 0, 0))
def colored(name, color):  # A material of the color
    material = bpy.data.materials.new(name)
    material.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*color, 1)
    return material
ground, bm = bpy.data.meshes.new('hair ground'), bmesh.new()
bmesh.ops.create_grid(bm, size=0.5)
bm.to_mesh(ground)
grown = add(ground, (0, 0, 0))
ground.materials.append(colored('hair ground', (0.2, 0.2, 0.2)))
ground.materials.append(colored('red hair', (0.9, 0.05, 0.05)))
red = ground.materials['red hair'].node_tree.nodes['Principled BSDF'].inputs  # Glowing, too dim to tint the green
red['Emission Color'].default_value, red['Emission Strength'].default_value = (0.9, 0.05, 0.05, 1), 0.02
settings = grown.modifiers.new('hair', 'PARTICLE_SYSTEM').particle_system.settings
settings.type, settings.count, settings.hair_length, settings.child_type = 'HAIR', 40, 0.4, 'SIMPLE'
settings.child_percent = settings.rendered_child_count = 20
settings.root_radius, settings.radius_scale, settings.material = 1, 0.02, 2
curves = bpy.data.hair_curves.new('green hair')
curves.add_curves([4] * 30)
curves.points.foreach_set('position', [c for k in range(30) for z in range(4)
    for c in ((k % 6) * 0.03, (k // 6) * 0.03, z * 0.1)])
(curves.attributes.get('radius') or curves.attributes.new('radius', 'FLOAT', 'POINT')).data.foreach_set('value',
    [0.008] * 120)
curves.attributes.new('surface_uv_coordinate', 'FLOAT2', 'CURVE')  # Read per curve, as the 5.2 splash's fur has it
curves.materials.append(colored('green hair', (0.05, 0.9, 0.05)))
green = add(curves, (0.3, 0, 0))
add(bpy.data.hair_curves.new('no hair'), (0, 0, 0))  # Curves of no curve, piping nothing
hue = lambda pixels, k: int(((pixels[..., k] > 2 * pixels[..., (k + 1) % 3])
    & (pixels[..., k] > 2 * pixels[..., (k + 2) % 3])).sum())  # Pixels of the hue of channel k
haired = [render_on(device) for device in ('OPTIX', 'VULKAN')]
for k in (0, 1):
    assert min(hue(image, k) for image in haired) > 20 and abs(hue(haired[0], k) - hue(haired[1], k)) \
        <= 0.1 * hue(haired[0], k), ('hair', k, [hue(image, k) for image in haired])
grown.show_instancer_for_render = False  # Its hair alone: a scene of no triangle but the lights'
assert all(hue(render_on(device), 0) > 0.5 * hue(haired[0], 0) for device in ('OPTIX', 'VULKAN')), 'hair alone'
grown.modifiers['hair'].show_render, green.hide_render = False, True
assert all(hue(render_on(device), 0) == hue(render_on(device), 1) == 0 for device in starting('hidden')), 'hidden'
preferences.device = 'OPTIX'

# A particle system's strands are piped with every point Blender hands over, a spiral's curl too, and as thick as the
# way along them to each point says, from the root's radius to none at the tip
def strands(kink):
    global scene
    kept, shown, scene = scene, bpy.context.window.scene, opened(f'strands {kink}')
    shape(f'strands {kink}', lambda bm: bmesh.ops.create_grid(bm, size=0.5), (3, 2, 1))
    ob = bpy.data.objects[f'strands {kink}']
    settings = ob.modifiers.new('hair', 'PARTICLE_SYSTEM').particle_system.settings
    settings.type, settings.count, settings.hair_length, settings.brownian_factor = 'HAIR', 20, 1, 0.05
    settings.child_type, settings.child_percent, settings.kink = 'INTERPOLATED', 5, kink
    settings.display_step, settings.kink_extra_steps, settings.kink_amplitude = 3, 4, 0.2
    settings.root_radius, settings.radius_scale = 1, 0.02
    pipe, real = exported().requests.getvalue(), ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    system, due = real.particle_systems[0], []
    first = len(system.particles)
    for k in range(first, first + len(system.child_particles)):  # Past its last point Blender gives the origin
        points = numpy.array([p for step in range(64) if any(p := system.co_hair(real, particle_no=k, step=step))])
        way = numpy.append(0, numpy.linalg.norm(numpy.diff(points, axis=0), axis=1).cumsum())
        due.append(numpy.column_stack((points - (3, 2, 1), 0.01 * (1 - way / way[-1]))))
    place = pipe.index(module['transformed'](numpy.array(system.co_hair(real, particle_no=first, step=0)),
        ob.matrix_world.inverted()).astype('f').tobytes())
    count, segments, _ = struct.unpack('<3I', pipe[place - 12:place])
    piped, due_count = numpy.frombuffer(pipe, 'f', 4 * count, place).reshape(-1, 4), sum(map(len, due))
    print('STRANDS', kink, len(due), 'strands, points', count, 'due', due_count, flush=True)
    assert (count, segments) == (due_count, due_count - len(due)), ('strands cut short', kink, count, due_count)
    off = numpy.abs(piped - numpy.concatenate(due)).max(0)
    assert off.max() < 2e-6, ('strands off by', kink, off)  # Of a radius of 0.01 at the root
    scene, bpy.context.window.scene = kept, shown
for kink in ('SPIRAL', 'NO'): strands(kink)

# Strands, a volume no surface bounds, the camera within it, and a lamp are drawn on once a value of another object's
# material changes: a kept viewport, piped steps alone, which read no mesh, draws as a viewport anew, bit for bit, on both
# backends. So where denoising is on as the value changes, whose marks are more than the scene's, then off again, which
# pipes nothing
scene = opened('kept strands', sky=(0, 0, 0))
scene.flex_samples, scene.flex_denoise, scene.flex_restir = 2, False, False
scene.camera = add(bpy.data.cameras.new('kept strands'), (0, 0, 3))
add(bpy.data.lights.new('kept strands', 'POINT'), (1, 1, 2)).data.energy = 100
floor = shape('strands floor', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, -1)).inputs['Base Color']
thick = bpy.data.hair_curves.new('kept strands')
thick.add_curves([2])
thick.points.foreach_set('position', (-0.5, 0, 0, 0.5, 0, 0))
(thick.attributes.get('radius') or thick.attributes.new('radius', 'FLOAT', 'POINT')).data.foreach_set('value', [0.2] * 2)
add(thick, (0, 0, 0))
shape('strands fog', lambda bm: bmesh.ops.create_cube(bm, size=8), (0, 0, 0))
fog = bpy.data.materials['strands fog'].node_tree
fog.links.new(fog.nodes.new('ShaderNodeVolumeAbsorption').outputs[0], fog.nodes['Material Output'].inputs['Volume'])
fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
fog.nodes['Volume Absorption'].inputs['Density'].default_value = 0.2
for preferences.device in ('VULKAN', 'OPTIX'):
    floor.default_value, scene.flex_denoise = (0.8, 0.8, 0.8, 1), False
    view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())
    floor.default_value, scene.flex_denoise = (0.2, 0.2, 0.8, 1), True
    view_of(held, edited(bpy.data.materials['strands floor']))
    scene.flex_denoise, still = False, updated(bpy.context.evaluated_depsgraph_get(), scene)
    assert numpy.array_equal(view_of(held, still), view_of(Viewport(), bpy.context.evaluated_depsgraph_get())), \
        ('kept over steps', preferences.device)

# No light gets past faces whose smooth normals tilt off them: a wall whose normals tilt 60 degrees toward a light
# behind it, in the wedge between its face and its shading plane, reads exactly 0 at 256 samples under a black sky, on
# both backends; the light moved in front lights it
scene = opened('leak', sky=(0, 0, 0))
scene.cycles.max_bounces, scene.flex_denoise = 8, False
leak_white = bpy.data.materials.new('leak white')
leak_white.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (1, 1, 1, 1)
leak_white.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 1
def leak_mesh(name, make, smooth, tilt=None):  # Of the white material, smooth or flat, its normals tilt if given
    data, bm = bpy.data.meshes.new(name), bmesh.new()
    make(bm), bm.to_mesh(data), bm.free()
    for polygon in data.polygons: polygon.use_smooth = smooth
    if tilt: data.normals_split_custom_set([tilt] * len(data.loops))
    data.materials.append(leak_white)
    return add(data, (0, 0, 0))
lamp = add(bpy.data.lights.new('leak light', 'POINT'), (-1, 5, 0))
lamp.data.energy, lamp.data.shadow_soft_size, lamp.visible_camera = 100, 0.05, False
scene.camera = add(bpy.data.cameras.new('leak camera'), (3, 0, 0), (math.radians(90), 0, math.radians(90)))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 2
def grid(bm):  # 2 x 2 in the x = 0 plane, facing +x
    bmesh.ops.create_grid(bm, x_segments=8, y_segments=8, size=1)
    bmesh.ops.rotate(bm, verts=bm.verts, matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
wall = leak_mesh('leak wall', grid, True, (math.cos(math.radians(60)), math.sin(math.radians(60)), 0))
assert wall.data.polygons[0].normal.x > 0.99, 'leak wall faces +x'
for device in ('OPTIX', 'VULKAN'):
    assert render_on(device).max() == 0, ('wedge wall', device)
preferences.device = device = 'OPTIX'
lamp.location = (1, 5, 0)
for device in ('OPTIX', 'VULKAN'):
    assert render_on(device).mean() > 0.01, ('wedge wall lit', device)
preferences.device = device = 'OPTIX'
# A strand close behind a clear sheet keeps all light off the floor in its shadow, as a sliver of a mesh does: a single
# segment 0.2 long, 3 to 7 mm above the floor, the sheet 1 mm above it, a parallel sun 60 degrees off the vertical along
# it, black sky, no bounce; and all 64 times as large. Seen 0.075 along it, the camera blind to both, either shadow is
# exactly 0, and between them the floor reads 0.8 cos(60) / PI
def faced(name, kind):  # A material of a shader of the kind alone
    made = bpy.data.materials.new(name)
    made.node_tree.links.new(made.node_tree.nodes.new(kind).outputs[0], made.node_tree.nodes['Material Output'].inputs[
        'Surface'])
    return made
def flat(name, material, k, *corners):  # A mesh of one face, scaled by k
    data = bpy.data.meshes.new(name)
    data.from_pydata([[c * k for c in corner] for corner in corners], [], [range(len(corners))])
    data.materials.append(material)
    return add(data, (0, 0, 0))
diffuse, clear = faced('strand floor', 'ShaderNodeBsdfDiffuse'), faced('strand sheet', 'ShaderNodeBsdfTransparent')
for k in (1, 64):
    scene = opened(f'strand shadow {k}', sky=(0, 0, 0))
    scene.cycles.max_bounces, scene.flex_denoise = 0, False
    for z, material in ((0, diffuse), (0.001, clear)):
        flat('strand floor', material, k, (-1, -1, z), (1, -1, z), (1, 1, z), (-1, 1, z))
    shading = bpy.data.hair_curves.new('shading strand')
    shading.add_curves([2])
    shading.set_types(type='POLY')
    shading.points.foreach_set('position', (-0.1 * k, 0, 0.005 * k, 0.1 * k, 0, 0.005 * k))
    (shading.attributes.get('radius') or shading.attributes.new('radius', 'FLOAT', 'POINT')).data.foreach_set('value',
        [0.002 * k] * 2)
    shading.materials.append(diffuse)
    add(shading, (0, 0, 0)).visible_camera = False
    flat('sliver', diffuse, k, *((x, y, 0.005) for x, y in ((-0.1, 0.098), (0.1, 0.098), (0.1, 0.102), (-0.1, 0.102)))
        ).visible_camera = False
    sun = add(bpy.data.lights.new('strand sun', 'SUN'), (0, 0, k), (0, math.radians(60), 0)).data
    sun.angle, sun.energy = 0, 1
    scene.camera = add(bpy.data.cameras.new('strand shadow'), (0, 0, 0.5 * k))
    view = scene.camera.data
    view.type, view.ortho_scale, view.clip_start, view.clip_end = 'ORTHO', 0.003 * k, 0.01 * k, k
    for device in ('OPTIX', 'VULKAN'):
        seen = []
        for y in (0, 0.1, 0.05):
            scene.camera.location = 0.075 * k, y * k, 0.5 * k
            seen.append(render_on(device))
        assert seen[0].max() == seen[1].max() == 0 and numpy.allclose(seen[2], 0.4 / math.pi, rtol=1e-3), (
            'strand shadow', k, device, [(pixels > 0).mean() for pixels in seen], [pixels.max() for pixels in seen])
preferences.device = device = 'OPTIX'
# Hair in a closed enclosure of radiance 1: one straight white strand (Principled Hair of color white), seen across,
# scatters all it receives, as white Chiang conserves energy, so its pixels read its albedo, 1, whichever way a path
# counts the light: both ways weighed (an emitting shell, bounces on), light sampling alone (the shell, no bounce) and
# bounces alone (a world of 1, which no light sample takes). Weights summing above 1 read more, its own fiber's shadow
# less. Seen 5 and 1 degrees from its axis, with the scales' tilt, each lobe kept whole between the viewer's poles: its
# albedo 1 there too, by every way within 1%
scene = opened('enclosed hair')
scene.flex_denoise, scene.flex_restir = False, False
scene.camera = add(bpy.data.cameras.new('enclosed hair'), (0, -50, 0), (math.pi / 2, 0, 0))
scene.camera.data.type, scene.camera.data.ortho_scale, scene.camera.data.clip_end = 'ORTHO', 1, 200
strand = bpy.data.hair_curves.new('white strand')
strand.add_curves([4])
strand.points.foreach_set('position', [c for z in range(4) for c in (0, 0, 20 * z - 30)])  # 1 of 60 seen at 89
(strand.attributes.get('radius') or strand.attributes.new('radius', 'FLOAT', 'POINT')).data.foreach_set('value',
    [0.1] * 4)
white = bpy.data.materials.new('white strand')
nodes = white.node_tree.nodes
fiber = nodes.new('ShaderNodeBsdfHairPrincipled')
fiber.model, fiber.parametrization, fiber.inputs['Color'].default_value = 'CHIANG', 'COLOR', (1, 1, 1, 1)
fiber.inputs['Coat'].default_value = 0
white.node_tree.links.new(fiber.outputs[0], nodes['Material Output'].inputs['Surface'])
strand.materials.append(white)
held = add(strand, (0, 0, 0))
enclosure = shape('enclosure', lambda bm: [bmesh.ops.create_cube(bm, size=150),
    bmesh.ops.reverse_faces(bm, faces=bm.faces[:])], (0, 0, 0))  # Facing in, black, emitting 1
enclosure.inputs['Base Color'].default_value, enclosure.inputs['Emission Color'].default_value = (0, 0, 0, 1), (1,) * 4
enclosure.inputs['Emission Strength'].default_value, enclosure.inputs['IOR'].default_value = 1, 1
background = scene.world.node_tree.nodes['Background'].inputs['Color']
for seen, offset, roughness, scene.flex_samples in ((0, 0, 0.3, 256), (85, 2, 0.1, 16384), (85, 2, 0.3, 16384),
        (89, 2, 0.1, 16384)):
    # Light sampling noisier at grazing views, its lobes narrow there
    held.rotation_euler.x, fiber.inputs['Offset'].default_value = math.radians(seen), math.radians(offset)
    fiber.inputs['Roughness'].default_value = fiber.inputs['Radial Roughness'].default_value = roughness
    for device in ('OPTIX', 'VULKAN'):
        ways = []
        for bounces, world in ((16, 0), (0, 0), (16, 1)):  # Weighed, light sampling alone, bounces alone
            scene.cycles.max_bounces, background.default_value = bounces, (world,) * 3 + (1,)
            bpy.data.objects['enclosure'].hide_render = bool(world)
            ways.append(render_on(device)[8:56, 28:36].mean())  # Within the strand's 0.2 of the view's 1
        assert max(abs(lit - 1) for lit in ways) < 0.01 and max(ways) - min(ways) < 0.01, \
            ('enclosed hair', seen, roughness, device, ways)
preferences.device = device = 'OPTIX'

# A thin closed emissive shell lights a wall as its outward faces do: a 4 x 4 sheet shaded smooth, emitting 1 and
# hidden from the camera, solidified 0.05 or 0.2 thick, gives a white diffuse wall 1.5 before it what its front and
# rims send (by quadrature of cos cos / pi r^2 over them), within 2% on both backends. The end of a shadow ray at a
# sampled light is not lifted along the light's smooth normal, which on such a shell carried its back face's light
# through the front, a third over
scene = opened('emissive slab', (0, 0, 0))
scene.flex_denoise = False
def surfaced(name, node):  # A material of the shader node alone
    material = bpy.data.materials.new(name)
    nodes = material.node_tree.nodes
    nodes.remove(nodes['Principled BSDF'])
    shader = nodes.new(node)
    material.node_tree.links.new(shader.outputs[0], nodes['Material Output'].inputs['Surface'])
    return material, shader
def gridded(name, size, material, location, rotation):  # A square of side 2 size, of the material
    data, bm = bpy.data.meshes.new(name), bmesh.new()
    bmesh.ops.create_grid(bm, size=size)
    bm.to_mesh(data), bm.free()
    data.materials.append(material)
    return add(data, location, rotation)
slab = gridded('emissive slab', 2, surfaced('glow', 'ShaderNodeEmission')[0], (0, 0, 0), (-math.pi / 2, 0, 0))
slab.data.shade_smooth()
slab.visible_camera = False  # Its face toward the wall at y = 0, solidified behind it
matte, diffuse = surfaced('matte', 'ShaderNodeBsdfDiffuse')
diffuse.inputs['Color'].default_value = (0.8, 0.8, 0.8, 1)
gridded('slab wall', 6, matte, (0, 1.5, 0), (math.pi / 2, 0, 0))
scene.camera = add(bpy.data.cameras.new('emissive slab'), (0, -3, 0), (math.pi / 2, 0, 0))
scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 8
c = (numpy.arange(SIZE) + 0.5) / SIZE * 8 - 4
x, z = (a.ravel() for a in numpy.meshgrid(c, c))
wall = numpy.column_stack((x, numpy.full(x.size, 1.5), z))
def sent(t):  # The wall's mean radiance from the slab's faces of radiance 1 facing it, its back face turned away
    faces = [((-2, 0, -2), (4, 0, 0), (0, 0, 4), (0, 1, 0))]
    faces += [(o, u, (0, t, 0), n) for o, u, n in (((2, -t, -2), (0, 0, 4), (1, 0, 0)),
        ((-2, -t, -2), (0, 0, 4), (-1, 0, 0)), ((-2, -t, 2), (4, 0, 0), (0, 0, 1)),
        ((-2, -t, -2), (4, 0, 0), (0, 0, -1)))]
    irradiance = numpy.zeros(len(wall))
    for o, u, v, n in faces:
        s, w = numpy.meshgrid((numpy.arange(32) + 0.5) / 32, (numpy.arange(32) + 0.5) / 32)
        points = numpy.array(o) + s.reshape(-1, 1) * u + w.reshape(-1, 1) * numpy.array(v)
        d = points[None] - wall[:, None]
        r2 = (d * d).sum(2)
        cosines = numpy.maximum(-d[..., 1], 0) * numpy.maximum(-(d @ numpy.array(n)), 0) / r2
        irradiance += (cosines / r2).sum(1) * numpy.linalg.norm(numpy.cross(u, v)) / 32 ** 2
    return 0.8 / math.pi * irradiance.mean()
for thickness in (0.05, 0.2):
    slab.modifiers.clear()
    slab.modifiers.new('solid', 'SOLIDIFY').thickness = thickness
    for device in ('OPTIX', 'VULKAN'):
        wall_mean = render_on(device).mean()
        assert abs(wall_mean / sent(thickness) - 1) < 0.02, ('emissive slab', thickness, device, float(wall_mean),
            sent(thickness))
preferences.device = device = 'OPTIX'

# A world of an image is sampled by its luminance, ReSTIR off and on: under a constant image of 1 a white diffuse sphere
# filling the view reads 1; under one texel of 1000 of a 64 x 32 image, 8 rows below the zenith's, a diffuse floor of
# albedo 0.5 seen straight down reads its radiance, its blocks spreading as little as sampling the texel leaves them
# theta_0 = 8 * PI / 32, theta_1 = 9 * PI / 32, the texel's polar angles; its azimuths 2 * PI / 64 wide
# E = 1000 * 2 * PI / 64 * (cos(theta_0)^2 - cos(theta_1)^2) / 2
# => radiance = 0.5 * E / PI
def imaged(name, pixels):  # A new scene, the window's, under a world of the float image, read Closest
    made = opened(name)
    h, w = pixels.shape[:2]
    image = bpy.data.images.new(name, w, h, float_buffer=True)
    image.pixels.foreach_set(numpy.concatenate((pixels, numpy.ones((h, w, 1))), 2).astype('f').ravel())
    nodes = made.world.node_tree.nodes
    texture = nodes.new('ShaderNodeTexEnvironment')
    texture.image, texture.interpolation = image, 'Closest'
    made.world.node_tree.links.new(texture.outputs['Color'], nodes['Background'].inputs['Color'])
    return made
def viewed(made, name, make, color, location, rotation):  # With a diffuse mesh, an orthographic camera at location
    data, bm = bpy.data.meshes.new(name), bmesh.new()
    make(bm), bm.to_mesh(data), bm.free()
    material, shader = surfaced(name, 'ShaderNodeBsdfDiffuse')
    shader.inputs['Color'].default_value = (*color, 1)
    data.materials.append(material)
    made.collection.objects.link(bpy.data.objects.new(name, data))
    made.camera = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    made.collection.objects.link(made.camera)
    made.camera.location, made.camera.rotation_euler, made.camera.data.type = location, rotation, 'ORTHO'
    return made
furnace = viewed(imaged('image furnace', numpy.ones((32, 64, 3))), 'image furnace',
    lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1), (1, 1, 1), (0, -3, 0),
    (math.pi / 2, 0, 0))
furnace.camera.data.ortho_scale, furnace.cycles.max_bounces = 1.2, 64
hot = numpy.zeros((32, 64, 3))
hot[32 - 1 - 8, 10] = 1000  # Rows from the bottom
texel = viewed(imaged('hot texel', hot), 'hot texel', lambda bm: bmesh.ops.create_grid(bm, size=1), (0.5, 0.5, 0.5),
    (0, 0, 1), (0, 0, 0))
texel.camera.data.ortho_scale = 1
E = 1000 * 2 * math.pi / 64 * (math.cos(8 * math.pi / 32) ** 2 - math.cos(9 * math.pi / 32) ** 2) / 2
for preferences.device in ('OPTIX', 'VULKAN'):
    for furnace.flex_restir in (False, True):
        texel.flex_restir = furnace.flex_restir
        seen = render(furnace).mean()
        assert abs(seen - 1) < 0.01, ('image furnace', preferences.device, furnace.flex_restir, seen)
        seen = blocks(render(texel)).mean(2)
        assert abs(seen.mean() / (0.5 * E / math.pi) - 1) < 0.02 and seen.std() / seen.mean() < 0.05, ('hot texel',
            preferences.device, texel.flex_restir, seen.mean(), seen.std() / seen.mean())
preferences.device = 'OPTIX'

# The image of 1, its world sampled by the image's luminance, keeps a white diffuse sphere's light: low-poly and
# smooth-shaded, so its normals leave its faces, the sphere reads 1 inside 0.9 of its radius, ReSTIR off, to 0.002,
# five times the spread of that mean at 256 samples (0.0004)
lowpoly = viewed(imaged('smooth furnace', numpy.ones((32, 64, 3))), 'smooth furnace',
    lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=8, radius=1), (1, 1, 1), (0, -3, 0),
    (math.pi / 2, 0, 0))
bpy.data.meshes['smooth furnace'].shade_smooth()
lowpoly.camera.data.ortho_scale, lowpoly.flex_restir = 2.2, False
centres = (numpy.arange(SIZE) + 0.5) / SIZE * 2.2 - 1.1
within = numpy.hypot(*numpy.meshgrid(centres, centres)) < 0.9
for preferences.device in ('OPTIX', 'VULKAN'):
    seen = render(lowpoly).mean(2)[within].mean()
    assert abs(seen - 1) < 0.002, ('smooth furnace', preferences.device, seen)
preferences.device = 'OPTIX'

# A Script node's value outputs export as the same graph of Math and Vector Math nodes does, byte for byte: its OSL
# compiled by Blender's own compiler, its sockets made from its parameters, its main code run on expressions
def scripted():  # OSL scripts
    shown, osl = bpy.context.window.scene, opened('osl')
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('scripted'))
    osl.collection.objects.link(bpy.data.objects.new('scripted', mesh))
    mesh.materials.append(material := bpy.data.materials.new('scripted'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    x = nodes.new('ShaderNodeSeparateXYZ')
    links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], x.inputs[0])
    script = compiled(nodes, 'ramp.osl', 'shader ramp(float Fac = 0.5, color A = color(1, 0, 0),\n'
        '    color B = color(0, 0, 1), output color Color = 0) {\n    float t = clamp(Fac * 2 - 0.5, 0, 1);\n'
        '    Color = mix(A, B, t) * pow(t, 2.2) + sin(Fac);\n}\n')
    assert [s.identifier for s in script.inputs] == ['Fac', 'A', 'B'] and [s.identifier for s in script.outputs] \
        == ['Color'] and script.bytecode, 'script compiled'
    links.new(x.outputs['X'], script.inputs['Fac'])
    links.new(script.outputs['Color'], nodes['Principled BSDF'].inputs['Base Color'])
    piped = exported().requests.getvalue()
    nodes.remove(script)
    math = lambda operation, a, b, vector=False: operated(operation, a, b, vector=vector, tree=material.node_tree)
    t = math('MAXIMUM', math('MINIMUM', math('SUBTRACT', math('MULTIPLY', x.outputs['X'], 2), 0.5), 1), 0)
    mixed = math('ADD', math('MULTIPLY', (1, 0, 0), math('SUBTRACT', 1, t), True), math('MULTIPLY', (0, 0, 1), t,
        True), True)
    color = math('ADD', math('MULTIPLY', mixed, math('POWER', t, 2.2), True), math('SINE', x.outputs['X'], 0), True)
    links.new(color, nodes['Principled BSDF'].inputs['Base Color'])
    assert exported().requests.getvalue() == piped, 'script as nodes'
    # calculatenormal(P) exports as Dx(P) x Dy(P) written out, byte for byte
    def normal(text):  # The base color the script's Normal
        nodes.remove(nodes['Script']) if 'Script' in nodes else None
        script = compiled(nodes, 'normal.osl', 'shader calculated(output normal Normal = 0) {\n    Normal = ' + text
            + ';\n}\n')
        assert script.bytecode, ('normal compiled', text)
        links.new(script.outputs['Normal'], nodes['Principled BSDF'].inputs['Base Color'])
        return exported().requests.getvalue()
    assert normal('calculatenormal(P)') == normal('cross(Dx(P), Dy(P))'), 'calculatenormal'
    bpy.context.window.scene = shown
scripted()
# OSL's derivatives over a footprint of width 0.25 on a triangle whose u tangent lies along x: filterwidth(P[0]) the
# width, area(P) its square
footprint = {('FOOTPRINT',): numpy.full(3, 0.25), ('TRIANGLE', 0): numpy.array([0, 0, 1.0]),
    ('TRIANGLE', 2): numpy.array([2.0, 0, 0]), ('TRIANGLE', 3): numpy.array([0.5, 3.0, 0])}
derived = lambda name, e: module['fold'](module['mapped'](module['DERIVED'][name](e, lambda e, t: module['derivative'](
    e, t, print)), lambda e: next((v for k, v in footprint.items() if e == k), None), {}))  # Not by hash: numpy
# constants in the expression's steps
width, area = derived('filterwidth', ('DOT_PRODUCT', ('POSITION',), numpy.eye(3)[0])), derived('area', ('POSITION',))
assert numpy.allclose(width, 0.25) and numpy.allclose(area, 0.0625), ('footprint derivatives', width, area)
# calculatenormal(P) along the face's normal toward the ray, of length the area: w^2 z
assert numpy.allclose(normal := derived('calculatenormal', ('POSITION',)), (0, 0, 0.0625)), ('calculatenormal', normal)
# Of a part shared down 20 levels, x doubled each, derived once per level: 2^20 paths as a tree (12 s), Dx
# 2^20 w / sqrt(2)
shared_chain = functools.reduce(lambda e, _: ('ADD', e, e), range(20), ('DOT_PRODUCT', ('POSITION',), numpy.eye(3)[0]))
timed = time.perf_counter(), derived('Dx', shared_chain)
assert time.perf_counter() - timed[0] < 1 and numpy.allclose(timed[1], 2.0 ** 20 * 0.25 / math.sqrt(2)), (
    'shared derivative',
    time.perf_counter() - timed[0], timed[1])
# Dx(P) and Dy(P) as Cycles' OSL renders them (Blender 5.3, measured on a face tilted 60 degrees about x, its normal
# toward the camera (0, -0.866, 0.5)): the same seen as is, mirrored or from behind, whose triangles' edges differ
tilted, up = numpy.array([0, -math.sin(math.pi / 3), 0.5]), numpy.array([0, 0.5, math.sin(math.pi / 3)])
across = numpy.eye(3)[0]
for name, edges in (('tilted', (2 * across, 0.3 * across + 1.5 * up)), ('mirrored', (-2 * across, -0.3 * across
        + 1.5 * up)), ('back-facing', (0.3 * across + 1.5 * up, 2 * across))):
    footprint.update({('TRIANGLE', 0): tilted, ('TRIANGLE', 2): edges[0], ('TRIANGLE', 3): edges[1]})
    dx, dy = derived('Dx', ('POSITION',)) / 0.25, derived('Dy', ('POSITION',)) / 0.25
    assert numpy.allclose(dx, (0.8069, -0.2953, -0.5116), atol=2e-4) and numpy.allclose(dy, (0.5907, 0.4034, 0.6988),
        atol=2e-4), ('Cycles derivatives', name, dx, dy)
    normal = derived('calculatenormal', ('POSITION',)) / 0.0625  # w^2 Ng toward the camera, as Cycles', whatever the
    assert numpy.allclose(normal, tilted, atol=2e-4), ('Cycles calculatenormal', name, normal)  # winding

# A Script node's ifs and loops. An if on a per-hit value chooses per channel between both branches' values by the
# SELECT step, so a branch not taken that overflows leaves no NaN. Seen on an emitting square along its Generated X by
# an orthographic camera, its columns give 2x and 1 - x either side of 0.5 where both branches set the same variable,
# 3/8 and 4/8 where one does, and 1/4 below 0.5, where the other branch, exp(1000 (0.5 - x)) / 2, overflows below 0.41
def branched():  # A Script node's ifs and loops
    shown, chosen, was = bpy.context.window.scene, opened('branched', sky=(0, 0, 0)), preferences.device
    chosen.flex_samples, chosen.flex_restir = 64, False  # Each pixel's own samples
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=0.5, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('branched'))
    chosen.collection.objects.link(bpy.data.objects.new('branched', mesh))
    mesh.materials.append(material := bpy.data.materials.new('branched'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    x, light = nodes.new('ShaderNodeSeparateXYZ'), nodes.new('ShaderNodeEmission')
    links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], x.inputs[0])
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    def lit(text):  # The square's light the script's Color of its Generated X, compiled anew
        script = compiled(nodes, 'branched.osl', 'shader branched(float Fac = 0.5, output color Color = 0) {\n' + text
            + '}\n')
        links.new(x.outputs['X'], script.inputs['Fac'])
        links.new(script.outputs['Color'], light.inputs['Color'])
    lit('    float y = 0, z = 3, w;\n    if (Fac < 0.5) y = 2 * Fac; else { y = 1 - Fac; z = 4; }\n'
        '    if (Fac < 0.5) w = 0.25; else w = exp(1000 * (0.5 - Fac)) / 2;\n    Color = color(y, z / 8, w);\n')
    chosen.camera = add(bpy.data.cameras.new('branched camera'), (0, 0, 0), into=chosen)
    chosen.camera.data.type, chosen.camera.data.ortho_scale, chosen.camera.location = 'ORTHO', 1, (0, 0, 1)
    f = (numpy.arange(SIZE) + 0.5) / SIZE
    due = numpy.stack((numpy.where(f < 0.5, 2 * f, 1 - f), numpy.where(f < 0.5, 3 / 8, 4 / 8)), 1)
    left, right = numpy.r_[3:SIZE // 2 - 3], numpy.r_[SIZE // 2 + 3:SIZE - 3]  # Off the edges and the switch
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(chosen)[8:-8]
        columns = seen.mean(0)
        assert numpy.isfinite(seen).all() and numpy.allclose(seen[:, left, 2], 0.25, atol=1e-6) and numpy.allclose(
            columns[numpy.r_[left, right], :2], due[numpy.r_[left, right]], atol=0.002), ('branched',
            preferences.device, columns)
    preferences.device = was
    # Loops whose counts are known at export, unrolled, export as the same script written out, byte for byte: a for
    # skipping a step by continue and leaving by break, a while and a do-while
    nodes.remove(nodes['Script'])
    lit('    float s = 0;\n    for (int i = 3; i < 10; i++) { if (i == 4) continue; if (i == 6) break; '
        's += Fac * i; }\n    int j = 0;\n    while (j < 2) { s += Fac; j++; }\n    do { s *= Fac; } while (--j > 0);\n'
        '    Color = s;\n')
    piped = exported().requests.getvalue()
    nodes.remove(nodes['Script'])
    lit('    float s = 0;\n    s += Fac * 3; s += Fac * 5; s += Fac; s += Fac; s *= Fac; s *= Fac;\n'
        '    Color = s;\n')
    assert exported().requests.getvalue() == piped, 'loops as written out'
    # An int parameter left at its value takes int steps and counts a loop as the same int written in does
    nodes.remove(nodes['Script'])
    lit('    float s = 0;\n    for (int i = 0; i < 6; i++) s += Fac;\n    Color = s;\n')
    piped = exported().requests.getvalue()
    nodes['Script'].script.clear()
    nodes['Script'].script.write('shader counted(float Fac = 0.5, int Count = 3, output color Color = 0) {\n'
        '    float s = 0;\n    int n = Count * 2;\n    for (int i = 0; i < n; i++) s += Fac;\n    Color = s;\n}\n')
    Viewport.engine.update_script_node(types.SimpleNamespace(report=print), nodes['Script'])
    assert exported().requests.getvalue() == piped, 'int parameter'
    # A loop that builds a computation deeper than the exporter takes is refused by name: its export raises in a
    # depsgraph handler, which Blender reports on stderr and goes on from
    nodes.remove(nodes['Script'])
    lit('    float s = 0; for (int i = 0; i < 300; i++) s += Fac * i;\n'
        '    for (int i = 0; i < 300; i++) Color += Fac * i;\n')
    with rejected() as reported:
        bpy.context.view_layer.update()
    assert 'a computation deeper than 200 steps' in reported.getvalue(), ('deep script', reported.getvalue())
    # Too deep unrolled, a loop exports as LOOP steps: two nodes of one Newton script, on Generated X and Y, each its
    # own loop reading its own carried values; a value kept in a slot before it read in it, not kept over in it
    nodes.remove(nodes['Script'])
    lit('    float x = 1 + Fac, r = x;\n    for (int i = 0; i < 50; i++) { float s = (r + x / r) / 2;\n'
        '        if (abs(s - r) < 1e-7) { r = s; break; } r = s; }\n    Color = r;\n')
    (second := nodes.new('ShaderNodeScript')).script, added = nodes['Script'].script, nodes.new('ShaderNodeVectorMath')
    Viewport.engine.update_script_node(types.SimpleNamespace(report=print), second)
    for a, b in ((x.outputs['Y'], second.inputs[0]), (nodes['Script'].outputs[0], added.inputs[0]),
            (second.outputs[0], added.inputs[1]), (added.outputs[0], light.inputs['Color'])): links.new(a, b)
    w = numpy.frombuffer(exported().requests.getvalue(), 'u4')
    ops = w[11:11 + 4 * w[2]].reshape(-1, 4); codes = [[*module['OPS']][c & 255] for c in ops[:, 0]]
    kept, held = lambda a, b: {c >> 13 & 31 for c in ops[a:b, 0] if c >> 27 & 1}, lambda a, b: {t if o == 'LOAD' else
        c >> 8 & 31 for (c, t, *_), o in zip(ops[a:b], codes[a:b]) if o == 'LOAD' or c >> 29 & 1}
    assert len(spans := [(k, codes.index('NEXT', k)) for k, c in enumerate(codes) if c == 'LOOP']) >= 2 and all(
        'CARRIED' in codes[a:b] and held(a, b) & kept(0, a) - kept(a, b) for a, b in spans), ('loop exported', codes)
    # A loop step runs its bodies on its carried values at least once and at most n times, until the first's x is not 0:
    # Newton's square root of 2 from 1, done once a step moves it under 1e-6, folds at export to sqrt 2; from a per-hit
    # start it emits once, its first values, LOOP, its bodies once, NEXT and CARRIED, fewer steps than 5 unrolled take
    x = ('CARRIED', 1, 'root')
    step = ('MULTIPLY', ('ADD', x, ('DIVIDE', 2, x)), 0.5)
    done = ('LESS_THAN', ('MAXIMUM', ('SUBTRACT', x, step), ('SUBTRACT', step, x)), 1e-6)
    assert numpy.allclose(flex.fold(('LOOP', 1, 50, 2, 0, 1.0, done, step)), math.sqrt(2)), 'loop folded'
    emitted = lambda e, ops, uses: (flex.emit(e, [], {}, [], set(), uses), flex.emit(e, ops, {}, [], set(), uses, {}),
        [[*flex.OPS][op[0] & flex.CODE] for op in ops])[2]  # Counted, then emitted
    codes, unrolled = emitted(('LOOP', 1, 50, 2, 0, ('POSITION',), done, step), [], {}), ('POSITION',)
    for _ in range(5): unrolled = ('MULTIPLY', ('ADD', unrolled, ('DIVIDE', 2, unrolled)), 0.5)
    assert codes[:4] == ['PUSH', 'POSITION', 'LOOP', 'CARRIED'] and codes[-2:] == ['NEXT', 'CARRIED'] and len(codes) \
        < len(emitted(unrolled, [], {})), ('loop emitted', codes)
    # As the interpreters run it: a done flag in y and z alone runs all n bodies; refused at export, not run otherwise,
    # a loop of no run, one in another's body, two of one tag, one of more values than slots or of a value it lacks
    count = ('CARRIED', 1, 'counting')
    counted = lambda n, done, by=1: ('LOOP', 1, n, 2, 0, 0, done, ('ADD', count, by))
    assert numpy.allclose(flex.fold(counted(5, numpy.array((0, 1, 1)))), 5), 'done by x alone'
    refusal = lambda e: concurrent.futures.ThreadPoolExecutor(1).submit(flex.emit, e, [], {}, [], set(), {}).exception()
    wide = ('LOOP', 1, 5, flex.SLOTS + 1, *[0] * (flex.SLOTS + 1), *[('ADD', count, 1)] * (flex.SLOTS + 1))
    assert all(isinstance(refusal(e), ValueError) for e in (counted(0, 0), counted(5, 0, counted(2, 0)), ('ADD',
        counted(3, 0), counted(4, 0, 2)), wide, ('LOOP', 2, 5, 2, 0, 0, 0, ('ADD', count, 1)))), 'loops refused'
    # advanced_camera's distortion, a Newton solve of 50 steps returning once converged, 200 steps deep unrolled,
    # translates as LOOP steps: at fixed raster positions its direction and throughput fold as unrolled
    lens = bpy.data.cameras.new('distorted')
    lens.type, lens.custom_mode, lens.custom_filepath = 'CUSTOM', 'EXTERNAL', os.path.join(
        bpy.utils.system_resource('SCRIPTS'), 'templates_osl', 'advanced_camera.osl')
    lens.cycles_custom['do_distortion'], distorted = 1, bpy.data.objects.new('distorted', lens)
    translated, flex.DEPTH = flex.lensed(distorted, 64, 48), 10 ** 9
    unrolled, flex.DEPTH = flex.lensed(distorted, 64, 48), 200
    at = lambda e, p, memo: e if not isinstance(e, tuple) else memo[id(e)] if id(e) in memo else memo.setdefault(
        id(e), p if e == ('POSITION',) else (e[0], *(at(x, p, memo) for x in e[1:])))
    for p in (numpy.array((0.1, 0.2, 0)), numpy.array((0.9, 0.7, 0))):
        seen, due = ([flex.fold(at(s[k], p, {})) for k in (0, 4)] for s in (translated, unrolled))
        assert flex.marks(translated[0], 'LOOP') and numpy.allclose(seen, due, atol=1e-5), ('distortion loop', p, seen,
            due)
    # A loop reading its counter carries it: a float output summed by its quotient and product over 300 steps
    # translates as LOOP steps, at fixed points as unrolled
    summed = compiled(nodes, 'summed.osl', 'shader summed(float Fac = 0.5, output float r = 0) {\n'
        '    for (int i = 0; i < 300; i++) r += Fac * (i / 7 + i * 3);\n}\n')
    fac = [('DOT_PRODUCT', ('POSITION',), numpy.eye(3)[0])]
    translated, flex.DEPTH = flex.translated(summed, fac)['r'], 10 ** 9
    unrolled, flex.DEPTH = flex.translated(summed, fac)['r'], 200
    seen, due = ([numpy.mean(flex.fold(at(r, numpy.array((x, 0.5, 0)), {}))) for x in (0.3, 0.9)] for r in (translated,
        unrolled))
    assert flex.marks(translated, 'LOOP') and numpy.allclose(seen, due), ('counter carried', seen, due)
    bpy.context.window.scene = shown
branched()

# A Script node's globals, attributes and spaces export as the nodes giving the same do, byte for byte: P, N and I as
# the Geometry node's Position, Normal and Incoming turned in, time 0.5, getattribute as the Texture Coordinate and
# Object Info nodes, transform as the Vector Transform node, backfacing() as the Geometry node's Backfacing, raytype()
# as the Light Path node, luminance(), sincos(), round() and hypot() as the RGB to BW and Math nodes, a printf() as
# nothing, NDC, the ray depth and a color attribute by name as the Texture Coordinate, Light Path and Attribute nodes,
# colors in HSV and HSL as the Combine and Separate Color nodes, ints per hit truncated as the Math node's Truncate,
# their remainders as its Modulo, select() as an if, arrays element by element, read at an index per hit as by ifs, a
# loop's breaks and continues per hit as Python's, rotate() and matrices as OSL's, spline() as its bases'; a global,
# attribute or space Flex lacks is refused by name
def globaled():  # OSL globals
    shown, osl = bpy.context.window.scene, opened('osl globals')
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('globaled'))
    osl.collection.objects.link(bpy.data.objects.new('globaled', mesh))
    mesh.materials.append(material := bpy.data.materials.new('globaled'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    def scripted(body):  # The light's color a script's Color, its export's bytes
        script = compiled(nodes, 'globaled.osl', 'shader globaled(output color Color = 0) {\n' + body + '}\n')
        links.new(script.outputs['Color'], light.inputs['Color'])
        piped = exported().requests.getvalue()
        nodes.remove(script)
        return piped
    def noded(socket):  # The light's color a node's output, its export's bytes
        links.new(socket, light.inputs['Color'])
        return exported().requests.getvalue()
    geometry, coordinates, info = (nodes.new(kind) for kind in ('ShaderNodeNewGeometry', 'ShaderNodeTexCoord',
        'ShaderNodeObjectInfo'))
    turned, moved = nodes.new('ShaderNodeVectorMath'), nodes.new('ShaderNodeVectorTransform')
    turned.operation, turned.inputs['Scale'].default_value = 'SCALE', -1
    links.new(geometry.outputs['Incoming'], turned.inputs[0])
    moved.vector_type, moved.convert_from, moved.convert_to = 'POINT', 'WORLD', 'OBJECT'
    links.new(geometry.outputs['Position'], next(socket for socket in moved.inputs if socket.enabled))
    math = functools.partial(operated, tree=material.node_tree)  # A Math node of the sockets or values given
    path, gray, split, read = (nodes.new(kind) for kind in ('ShaderNodeLightPath', 'ShaderNodeRGBToBW',
        'ShaderNodeSeparateXYZ', 'ShaderNodeAttribute'))
    mesh.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    read.attribute_name = 'Col'
    links.new(geometry.outputs['Position'], gray.inputs[0])
    links.new(geometry.outputs['Position'], split.inputs[0])
    x, y = split.outputs['X'], split.outputs['Y']
    hsv, hsl, separated = nodes.new('ShaderNodeCombineColor'), nodes.new('ShaderNodeCombineColor'), nodes.new(
        'ShaderNodeSeparateColor')
    hsv.mode, hsl.mode, separated.mode, hsv.inputs[1].default_value, hsv.inputs[2].default_value = 'HSV', 'HSL', \
        'HSV', 1, 1
    for socket, taker in ((x, hsv.inputs[0]), (x, hsl.inputs[0]), (y, hsl.inputs[1]), (split.outputs['Z'],
            hsl.inputs[2]), (geometry.outputs['Position'], separated.inputs[0])):
        links.new(socket, taker)
    spaced = {}  # A vector and a normal between two named spaces each
    for kind, source, target in (('VECTOR', 'OBJECT', 'CAMERA'), ('NORMAL', 'OBJECT', 'WORLD')):
        spaced[kind] = nodes.new('ShaderNodeVectorTransform')
        spaced[kind].vector_type, spaced[kind].convert_from, spaced[kind].convert_to = kind, source, target
        links.new(geometry.outputs['Normal'], next(socket for socket in spaced[kind].inputs if socket.enabled))
    for body, socket in (('Color = P;', geometry.outputs['Position']), ('Color = N;', geometry.outputs['Normal']),
            ('Color = I;', turned.outputs['Vector']), ('getattribute("geom:generated", Color);',
            coordinates.outputs['Generated']), ('getattribute("object:random", Color);', info.outputs['Random']),
            ('Color = transform("object", P);', moved.outputs['Vector']),
            ('Color = transform("object", "camera", vector(N));', spaced['VECTOR'].outputs['Vector']),
            ('Color = transform("object", "world", N);', spaced['NORMAL'].outputs['Vector']),
            ('Color = backfacing();', geometry.outputs['Backfacing']),
            ('Color = raytype("camera");', path.outputs['Is Camera Ray']),
            ('Color = raytype("refraction");', path.outputs['Is Transmission Ray']),
            ('Color = luminance(color(P));', gray.outputs[0]),
            ('float s, c; sincos(P[0], s, c); Color = s - c;', math('SUBTRACT', math('SINE', x), math('COSINE', x))),
            ('Color = round(P[0]);', math('MULTIPLY', math('SIGN', x), math('ADD', math('FLOOR', math('ABSOLUTE', x)),
            math('SUBTRACT', 1, math('LESS_THAN', math('SUBTRACT', math('ABSOLUTE', x), math('FLOOR', math('ABSOLUTE',
            x))), 0.5))))), ('Color = hypot(P[0], P[1]);', math('SQRT', math('ADD', math('MULTIPLY', x, x),
            math('MULTIPLY', y, y)))), ('printf("%g", P[0]); Color = P;', geometry.outputs['Position']),
            ('getattribute("NDC", Color);', coordinates.outputs['Window']),
            ('float d = 0; getattribute("path:ray_depth", d); Color = d;', path.outputs['Ray Depth']),
            ('getattribute("Col", Color);', read.outputs['Color']),
            ('float f = 0; getattribute("Col", f); Color = f;', read.outputs['Fac']),
            ('color c = transformc("hsv", color(P)); Color = c[1];', separated.outputs[1]),
            ('int i = int(P[0] * 10); Color = i % 3;', math('MODULO', math('TRUNC', math('MULTIPLY', x, 10)), 3)),
            ('Color = int(P[0] * 10) / 3;', math('TRUNC', math('DIVIDE', math('TRUNC', math('MULTIPLY', x, 10)), 3))),
            ('float a[3] = {0.25, 0.5, 0.75}; Color = a[1] * P[0];', math('MULTIPLY', 0.5, x)),
            ('float a[2] = {0, 0}; a[1] = P[0]; Color = a[1];', x),
            ('float a[4]; Color = arraylength(a) * P[0];', math('MULTIPLY', 4, x))):
        assert scripted('    ' + body + '\n') == noded(socket), ('osl global', body)
    # color() and transformc() of HSV and HSL as OSL's, its hue wrapped into [0, 1): a hue of 1.5 reads as 0.5
    for body, due in (('color("hsv", P[0], 1, 1)', lambda p: colorsys.hsv_to_rgb(p[0] % 1, 1, 1)),
            ('transformc("hsl", "rgb", color(P[0], P[1], P[2]))', lambda p: colorsys.hls_to_rgb(p[0] % 1, p[2], p[1]))):
        script = compiled(nodes, 'hue.osl', f'shader hue(output color Color = 0) {{\n    Color = {body};\n}}\n')
        color = translated(script)['Color']
        for p in ((1.5, 0.8, 0.4), (0.25, 0.6, 0.5)):
            at = module['fold'](module['mapped'](color, lambda e: numpy.array(p) if e == ('POSITION',) else None, {}))
            assert numpy.allclose(at, due(p), atol=1e-6), ('osl hue', body, p, at, due(p))
    # round() as C's roundf in the shader's floats: 0.49999997 to 0, though 0.49999997 + 0.5 is 1 as a float; 2.5 to 3
    rounded = module['OSL']['round'](('POSITION',))
    single = lambda e, p: numpy.float32(p) if e == ('POSITION',) else e if not isinstance(e, tuple) else module['OPS'][
        e[0]](*(single(x, p) if isinstance(x, tuple) else numpy.float32(x) for x in e[1:]))
    assert [single(rounded, p) for p in (0.49999997, 2.5, -2.5)] == [0, 3, -3], 'osl round'
    # Matrices compared, which Flex lacks, refused by name, not raising on the way
    script = compiled(nodes, 'compared.osl', 'shader compared(output color Color = 0) {\n'
        '    Color = matrix(P[0]) == matrix(1);\n}\n')
    module['PROGRAMS'].clear()  # Translated anew, not as a node removed at the same address was
    refused = concurrent.futures.ThreadPoolExecutor(1).submit(module['translated'], script, []).exception()
    nodes.remove(script)
    assert 'the step eq' in str(refused), ('osl matrix compared', refused)
    # An int condition chooses closures by whether it is not 0, as OSL's if: at i = 2 the diffuse of weight 1, unlit;
    # so too where one branch set it a comparison's 0 or 1 and the hit took the other
    for chosen in ('', '    if (P[1] > 0.5) i = P[0] > 0.1;\n'):
        script = compiled(nodes, 'picked.osl', 'shader picked(output closure color BSDF = 0) {\n'
            '    int i = int(P[0] * 3);\n' + chosen + '    if (i) BSDF = diffuse(N); else BSDF = emission();\n}\n')
        surface = translated(script)['BSDF']
        at = module['fold'](module['mapped'](surface, lambda e: numpy.array((0.7, 0.2, 0)) if e == ('POSITION',) else
            None, {}))
        assert numpy.allclose(at[1], 1) and numpy.allclose(at[4], 0), ('osl int condition', chosen, at[1], at[4])
    links.remove(light.inputs['Color'].links[0])
    light.inputs['Color'].default_value = (0.5, 0.5, 0.5, 1)
    assert scripted('    Color = time;\n') == exported().requests.getvalue(), 'osl time'
    assert scripted('    Color = select(0.25, 0.75, P[0] > 0);\n') == scripted('    if (P[0] > 0) Color = 0.75; else '
        'Color = 0.25;\n'), 'osl select'
    assert scripted('    float a[3] = {0.25, 0.5, 0.75}; Color = a[int(P[0] * 3)];\n') == scripted('    int i = '
        'int(P[0] * 3); Color = 0.25; if (i > 0.5) Color = 0.5; if (i > 1.5) Color = 0.75;\n'), 'osl array per hit'
    # A loop's breaks and continues per hit: its value at points of P as Python's loop takes it
    script = compiled(nodes, 'broken.osl', 'shader broken(output color Color = 0) {\n    float x = P[0];\n'
        '    for (int i = 0; i < 4; i++) {\n        if (x > 0.5) break;\n        if (x < 0.1) continue;\n'
        '        x = x * 2;\n    }\n    Color = x;\n}\n')
    color = translated(script)['Color']
    for p in (0.05, 0.2, 0.3, 0.6):
        value = p
        for i in range(4):
            if value > 0.5: break
            if value < 0.1: continue
            value = value * 2
        at = module['fold'](module['mapped'](color, lambda e: numpy.full(3, p) if e == ('POSITION',) else None, {}))
        assert numpy.all(at == value), ('osl break per hit', p, at, value)
    # A point turned by rotate(), by a matrix of OSL's, at points of P as Rodrigues' rotation turns it; a matrix's
    # elements and a point it scales and moves, its w divided out, matrices' products, quotients and negation
    for body, turned in (('Color = rotate(P, 0.5, point(0, 0, 1), point(1, 2, 3));', True),
            ('matrix m = matrix(2); m[3][1] = 0.5; Color = transform(m, P) + m[0][0];', False),
            ('matrix a = matrix(1, 2, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0.5, 0, 0, 1); matrix m = transpose(a) * a / 2; '
            'Color = transform(-m, P);', None)):
        script = compiled(nodes, 'turned.osl', 'shader turned(output color Color = 0) {\n    ' + body + '\n}\n')
        color = translated(script)['Color']
        for p in ((0.3, -0.2, 0.7), (1.5, 0.25, -2)):
            at = module['fold'](module['mapped'](color, lambda e: numpy.array(p) if e == ('POSITION',) else None, {}))
            k, v = numpy.array((1, 2, 2)) / 3, numpy.array(p) - (0, 0, 1)
            a = numpy.array(((1, 2, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0.5, 0, 0, 1)))
            q = numpy.r_[p, 1] @ -(a.T @ a / 2)  # Its matrices' products as numpy's
            value = (v * numpy.cos(0.5) + numpy.cross(k, v) * numpy.sin(0.5) + k * (k @ v) * (1 - numpy.cos(0.5))
                + (0, 0, 1)) if turned else (numpy.array(p) * 2 + (0, 0.5, 0)) / 2 + 2 if turned is False else \
                q[:3] / q[3]  # By w = 2 divided
            assert numpy.allclose(at, value, rtol=0, atol=1e-6), ('osl matrix', body, p, at, value)
    # A scene of an area light and a world volume exports, as their transforms are mathutils' Matrix's
    osl.collection.objects.link(area := bpy.data.objects.new('globaled area', bpy.data.lights.new('globaled area',
        'AREA')))
    world, osl.world = osl.world, bpy.data.worlds.new('globaled volume')
    osl.world.use_nodes = True
    volumes = osl.world.node_tree
    volumes.links.new(volumes.nodes.new('ShaderNodeVolumeScatter').outputs[0], volumes.nodes['World Output'].inputs[
        'Volume'])
    assert exported().requests.getvalue(), 'osl scene of an area light and a world volume'
    osl.world = world
    bpy.data.objects.remove(area)
    # spline() on knots at points of P: linear and constant ones as numpy's interpolation and steps between them,
    # Catmull-Rom's through its knots by its cubic of the four around
    knots = numpy.array((0, 0, 1, 0.5, 0.5, 2))
    catmull = lambda q, t: 0.5 * (2 * q[1] + (q[2] - q[0]) * t + (2 * q[0] - 5 * q[1] + 4 * q[2] - q[3]) * t * t
        + (3 * q[1] - q[0] - 3 * q[2] + q[3]) * t ** 3)
    for basis, at in (('linear', lambda x: numpy.interp(x, (0, 1 / 3, 2 / 3, 1), knots[1:5])),
            ('constant', lambda x: knots[1 + min(int(x * 3), 2)]),
            ('catmull-rom', lambda x: catmull(knots[min(int(x * 3), 2):][:4], x * 3 - min(int(x * 3), 2)))):
        script = compiled(nodes, 'splined.osl', 'shader splined(output color Color = 0) {\n'
            f'    float k[6] = {{0, 0, 1, 0.5, 0.5, 2}};\n    Color = spline("{basis}", P[0], k);\n}}\n')
        color = translated(script)['Color']
        for p in (0.1, 0.4, 0.5, 0.9, 1.2):  # Off its segments' ends, where float and double may differ
            value = module['fold'](module['mapped'](color, lambda e: numpy.full(3, p) if e == ('POSITION',) else None,
                {}))
            assert numpy.allclose(value, at(min(p, 1)), rtol=0, atol=1e-6), ('osl spline', basis, p, value)
    # A function returning per hit where the shader exits otherwise: after it, the shader goes on where it returned
    script = compiled(nodes, 'left.osl', 'void f(output color c, float x) {\n    if (x > 0.5) { c = 0.5; return; }\n'
        '    else { c = 0.75; exit(); }\n}\nshader left(output color Color = 0) {\n    color c = 0;\n    f(c, P[0]);\n'
        '    Color = c + 1;\n}\n')
    color = translated(script)['Color']
    for p, value in ((0.25, 0), (0.75, 1.5)):
        at = module['fold'](module['mapped'](color, lambda e: numpy.full(3, p) if e == ('POSITION',) else None, {}))
        assert numpy.all(at == value), ('osl return or exit', p, at, value)
    # What Flex lacks raises in the export, which Blender reports on stderr from a depsgraph handler and goes on from
    for body, named in (('Color = Ps;', 'the global Ps'), ('getattribute("geom:name", Color);',
            "getattribute of 'geom:name'"), ('Color = transform("raster", P);', "the space 'raster'")):
        with rejected() as reported:
            script = compiled(nodes, 'lacking.osl', 'shader lacking(output color Color = 0) {\n    ' + body + '\n}\n')
            links.new(script.outputs['Color'], light.inputs['Color'])
            bpy.context.view_layer.update()
        nodes.remove(script)
        assert named in reported.getvalue(), ('osl lacking', body, reported.getvalue())
    bpy.context.window.scene = shown
globaled()

# A Script node's closures export as the nodes drawing them do, byte for byte: weighted by a color as their Color, the
# microfacet by refract as the Glossy, Refraction or Glass BSDF of roughness alpha's root, a conductor and F82 tint as
# the Metallic BSDF, bssrdf and subsurface_bssrdf as the Subsurface Scattering node, a medium's absorption and
# scattering as the Volume Coefficients node, a sum as the Add Shader,
# closures chosen per hit as the Add Shader of them weighted by the condition and by 1 - it; a closure Flex lacks and an
# anisotropic microfacet are refused by name
def closured():  # OSL closures
    shown, osl = bpy.context.window.scene, opened('osl closures')
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('closured'))
    osl.collection.objects.link(bpy.data.objects.new('closured', mesh))
    mesh.materials.append(material := bpy.data.materials.new('closured'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    output = nodes['Material Output'].inputs['Surface']
    nodes.remove(nodes['Principled BSDF'])
    tint = (0.2, 0.4, 0.6, 1)
    def scripted(body):  # The surface a script's BSDF, its export's bytes
        script = compiled(nodes, 'closured.osl', 'shader closured(color Tint = color(0.2, 0.4, 0.6), output closure '
            'color BSDF = 0) {\n    ' + body + '\n}\n')
        links.new(script.outputs['BSDF'], output)
        piped = exported().requests.getvalue()
        nodes.remove(script)
        return piped
    def noded(kind, **inputs):  # A node of the inputs given, its output
        node = nodes.new(kind)
        for name, value in inputs.items(): node.inputs[name].default_value = value
        return node.outputs[0]
    def drawn(socket):  # The surface the node's output, its export's bytes
        links.new(socket, output)
        return exported().requests.getvalue()
    def optioned(socket, **options):  # The node's output, the node's options set
        for name, value in options.items(): setattr(socket.node, name, value)
        return socket
    physical = nodes.new('ShaderNodeBsdfMetallic')  # Its IOR and extinction shown by its model
    physical.fresnel_type = 'PHYSICAL_CONDUCTOR'
    physical.inputs['IOR'].default_value, physical.inputs['Extinction'].default_value = (0.2, 0.9, 1.1), (3, 2.5, 2)
    summed = nodes.new('ShaderNodeAddShader')
    links.new(noded('ShaderNodeBsdfDiffuse', Color=tint), summed.inputs[0])
    links.new(noded('ShaderNodeEmission'), summed.inputs[1])
    for body, socket in (('BSDF = Tint * diffuse(N);', noded('ShaderNodeBsdfDiffuse', Color=tint)),
            ('BSDF = Tint * microfacet("ggx", N, 0.25, 1.45, 0);', noded('ShaderNodeBsdfGlossy', Color=tint)),
            ('BSDF = Tint * microfacet("ggx", N, 0.25, 1.45, 1);', noded('ShaderNodeBsdfRefraction', Color=tint,
            Roughness=0.5)), ('BSDF = Tint * microfacet("ggx", N, 0.25, 1.45, 2);', noded('ShaderNodeBsdfGlass',
            Color=tint, Roughness=0.5, IOR=1.45)), ('BSDF = Tint * emission();', noded('ShaderNodeEmission',
            Color=tint)), ('BSDF = transparent();', noded('ShaderNodeBsdfTransparent')),
            ('BSDF = Tint * translucent(N);', noded('ShaderNodeBsdfTranslucent', Color=tint)),
            ('BSDF = Tint * diffuse(N) + emission();', summed.outputs[0]),
            ('BSDF = oren_nayar_diffuse_bsdf(N, Tint, 0.5);', noded('ShaderNodeBsdfDiffuse', Color=tint,
            Roughness=0.5)),
            ('BSDF = translucent_bsdf(N, Tint);', noded('ShaderNodeBsdfTranslucent', Color=tint)),
            ('BSDF = transparent_bsdf();', noded('ShaderNodeBsdfTransparent')),
            ('BSDF = uniform_edf(Tint);', noded('ShaderNodeEmission', Color=tint)),
            ('BSDF = Tint * ashikhmin_velvet(N, 0.3);', optioned(noded('ShaderNodeBsdfSheen', Color=tint,
            Roughness=0.3), distribution='ASHIKHMIN')),
            *((f'BSDF = Tint * {part}_toon(N, 0.3, 0.1);', optioned(noded('ShaderNodeBsdfToon', Color=tint, Size=0.3,
            Smooth=0.1), component=part.upper())) for part in ('diffuse', 'glossy')),
            ('BSDF = conductor_bsdf(N, vector(0), 0.25, 0.25, vector(0.2, 0.9, 1.1), vector(3, 2.5, 2), "ggx");',
            physical.outputs[0]), ('BSDF = Tint * microfacet_f82_tint("ggx", N, vector(0), 0.25, 0.25, '
            'color(1), color(1));', noded('ShaderNodeBsdfMetallic', **{'Base Color': tint})),
            ('BSDF = Tint * subsurface_bssrdf(N, color(1), vector(1, 0.2, 0.1), 0);', noded(
            'ShaderNodeSubsurfaceScattering', Color=tint, Scale=1)), ('BSDF = bssrdf("random_walk", N, '
            'vector(1, 0.2, 0.1), Tint, "ior", 1.3, "roughness", 0.5);', noded('ShaderNodeSubsurfaceScattering',
            Color=tint, Scale=1, IOR=1.3, Roughness=0.5))):
        assert scripted(body) == drawn(socket), ('osl closure', body)
    # A medium's absorption and Henyey-Greenstein scattering as one Volume Coefficients node of their weights
    volume = nodes['Material Output'].inputs['Volume']
    script = compiled(nodes, 'medium.osl', 'shader medium(output closure color Volume = 0) {\n'
        '    Volume = color(0.5, 0.25, 1) * absorption() + 2 * henyey_greenstein(0.3);\n}\n')
    links.new(script.outputs['Volume'], volume)
    piped = exported().requests.getvalue()
    nodes.remove(script)
    medium = nodes.new('ShaderNodeVolumeCoefficients')
    for name, value in (('Absorption Coefficients', (0.5, 0.25, 1)), ('Scatter Coefficients', (2, 2, 2)),
            ('Anisotropy', 0.3), ('Emission Coefficients', (0, 0, 0))):
        medium.inputs[name].default_value = value
    links.new(medium.outputs[0], volume)
    assert exported().requests.getvalue() == piped, 'osl medium'
    nodes.remove(medium)
    assert exported().requests.getvalue() != piped, 'osl medium exported'  # Not as without one
    position, x, holds, tinted, fails, chosen = (nodes.new(kind) for kind in ('ShaderNodeNewGeometry',
        'ShaderNodeSeparateXYZ', 'ShaderNodeMath', 'ShaderNodeVectorMath', 'ShaderNodeMath', 'ShaderNodeAddShader'))
    holds.operation, holds.inputs[1].default_value, tinted.operation, fails.operation = 'GREATER_THAN', 0, 'MULTIPLY', \
        'SUBTRACT'
    tinted.inputs[0].default_value, fails.inputs[0].default_value = tint[:3], 1
    for socket, taker in ((position.outputs['Position'], x.inputs[0]), (x.outputs[0], holds.inputs[0]),
            (holds.outputs[0], tinted.inputs[1]), (holds.outputs[0], fails.inputs[1]), (tinted.outputs[0],
            (diffuse := noded('ShaderNodeBsdfDiffuse')).node.inputs['Color']), (fails.outputs[0], (emitted := noded(
            'ShaderNodeEmission')).node.inputs['Color']), (diffuse, chosen.inputs[0]), (emitted, chosen.inputs[1])):
        links.new(socket, taker)
    assert scripted('if (P[0] > 0) BSDF = Tint * diffuse(N); else BSDF = emission();') == drawn(chosen.outputs[0]), \
        'osl closures chosen per hit'
    # What Flex lacks raises in the export, which Blender reports on stderr from a depsgraph handler and goes on from
    for body, named in (('BSDF = phong(N, 10);', 'the closure phong'), ('BSDF = microfacet("ggx", N, vector(1, 0, 0), '
            '0.1, 0.3, 1.5, 0);', 'an anisotropic microfacet')):
        with rejected() as reported:
            script = compiled(nodes, 'lacking.osl', 'shader lacking(output closure color BSDF = 0) {\n    ' + body
                + '\n}\n')
            links.new(script.outputs['BSDF'], output)
            bpy.context.view_layer.update()
        nodes.remove(script)
        assert named in reported.getvalue(), ('osl closure lacking', body, reported.getvalue())
    # microfacet_f82_tint's F82 tint the surface's specular tint, as the Principled BSDF's tints its metal's edge
    script = compiled(nodes, 'tinted.osl', 'shader tinted(output closure color BSDF = 0) {\n'
        '    BSDF = microfacet_f82_tint("ggx", N, vector(0), 0.25, 0.25, color(0.8), color(0.1, 0.2, 0.9));\n}\n')
    tint = module['fold'](translated(script)['BSDF'])[7]
    assert isinstance(tint, tuple) and tint[0] == 'SPECULAR' and numpy.allclose(tint[1], (0.1, 0.2, 0.9)), (
        'osl f82 tint', tint)
    # A velvet's sigma as given, past 1 too; a sheen's roughness at most 1
    for closure, due in (('Tint * ashikhmin_velvet(N, 1.5)', 1.5), ('sheen_bsdf(N, Tint, 1.5)', 1)):
        rough = module['fold'](translated(compiled(nodes, 'rough.osl', 'shader rough(color Tint = color(0.2, 0.4, '
            '0.6), output closure color BSDF = 0) {\n    BSDF = ' + closure + ';\n}\n'))['BSDF'][15])
        assert numpy.allclose(rough, due), ('osl sheen past 1', closure, rough)
    bpy.context.window.scene = shown
closured()

# A Script node's texture() of a file exports as the Image Texture node on the same file does, byte for byte: at the
# point (s, 1 - t), OSL's interp and wrap as the node's interpolation and extension, environment() as the Environment
# Texture node; other options refused by name
def textured():  # OSL texture()
    shown, osl = bpy.context.window.scene, opened('osl texture')
    bm = bmesh.new()
    bm.loops.layers.uv.new()  # Its grid's UVs made, as calc_uvs fills a layer alone, so reads vary with them
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('textured'))
    osl.collection.objects.link(bpy.data.objects.new('textured', mesh))
    mesh.materials.append(material := bpy.data.materials.new('textured'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    made = bpy.data.images.new('osl texture', 4, 4)
    made.pixels = numpy.random.default_rng(7).random(64).tolist()
    made.filepath_raw, made.file_format = os.path.join(bpy.app.tempdir, 'osl texture.png'), 'PNG'
    made.save()
    path = made.filepath_raw
    bpy.data.images.remove(made)
    def scripted(options, piping=True):  # The light's color a script's texture() of the file, its export's bytes
        script = compiled(nodes, 'textured.osl', 'shader textured(string File = "", output color Color = 0) {\n'
            '    point p;\n    getattribute("geom:uv", p);\n    Color = texture(File, p[0], p[1]' + options + ');\n}\n')
        script.inputs['File'].default_value = path
        links.new(script.outputs['Color'], light.inputs['Color'])
        if not piping: return script
        piped = exported().requests.getvalue()
        nodes.remove(script)
        return piped
    split, combined, flipped = (nodes.new(kind) for kind in ('ShaderNodeSeparateXYZ', 'ShaderNodeCombineXYZ',
        'ShaderNodeMath'))
    links.new(nodes.new('ShaderNodeTexCoord').outputs['UV'], split.inputs[0])
    flipped.operation, flipped.inputs[0].default_value = 'SUBTRACT', 1
    links.new(split.outputs['Y'], flipped.inputs[1])
    links.new(split.outputs['X'], combined.inputs['X']), links.new(flipped.outputs[0], combined.inputs['Y'])
    read = nodes.new('ShaderNodeTexImage')
    read.image = bpy.data.images.load(path, check_existing=True)
    links.new(combined.outputs[0], read.inputs['Vector'])
    for options, interpolation, extension in ((', "interp", "closest", "wrap", "periodic"', 'Closest', 'REPEAT'),
            (', "interp", "linear", "wrap", "black"', 'Linear', 'CLIP'), ('', 'Smart', 'REPEAT')):
        piped = scripted(options)
        read.interpolation, read.extension = interpolation, extension
        links.new(read.outputs['Color'], light.inputs['Color'])
        assert exported().requests.getvalue() == piped, ('osl texture', options)
    # environment() of the file as the Environment Texture node on it along the direction given turned to OSL's
    # latlong lookup, y up: the node read at (z, x, y)
    script = compiled(nodes, 'environed.osl', 'shader environed(string File = "", output color Color = 0) {\n'
        '    Color = environment(File, N, "interp", "linear");\n}\n')
    script.inputs['File'].default_value = path
    links.new(script.outputs['Color'], light.inputs['Color'])
    piped = exported().requests.getvalue()
    # Its image read at OSL's latlong (u, v) of its direction d, as OpenImageIO's environment(), y up: 0.5 -
    # atan2(d.x, d.z) / 2 pi and 0.5 + asin(d.y) / pi
    module['PROGRAMS'].clear()  # Translated anew, not as a node removed at the same address was
    found = lambda e: e if e[0] == 'EQUIRECTANGULAR' else next((f for x in e[1:] if isinstance(x, tuple) and (
        f := found(x))), None)
    at = found(module['translated'](script, [path])['Color'])
    for d in ((0.6, 0.8, 0), (0, 0.6, 0.8), (-0.8, 0, 0.6)):
        uv = module['fold'](module['mapped'](at, lambda e: numpy.array(d) if e == ('NORMAL',) else 0 if e == (
            'BACKFACING',) else None, {}))
        assert numpy.allclose(uv[:2], (0.5 - numpy.arctan2(d[0], d[2]) / (2 * numpy.pi), 0.5 + numpy.arcsin(d[1])
            / numpy.pi)), ('osl environment latlong', d, uv)
    nodes.remove(script)
    around = nodes.new('ShaderNodeTexEnvironment')
    around.image, around.interpolation = read.image, 'Linear'
    split, turned = nodes.new('ShaderNodeSeparateXYZ'), nodes.new('ShaderNodeCombineXYZ')
    links.new(nodes.new('ShaderNodeNewGeometry').outputs['Normal'], split.inputs[0])
    for k, axis in enumerate('ZXY'): links.new(split.outputs[axis], turned.inputs[k])
    links.new(turned.outputs[0], around.inputs['Vector'])
    links.new(around.outputs['Color'], light.inputs['Color'])
    assert exported().requests.getvalue() == piped, 'osl environment'
    # An option Flex lacks raises in the export, which Blender reports on stderr from a depsgraph handler
    with rejected() as reported:
        blurred = scripted(', "blur", 0.1', False)
        bpy.context.view_layer.update()
        nodes.remove(blurred)
    assert 'texture options' in reported.getvalue(), ('osl texture blur', reported.getvalue())
    bpy.context.window.scene = shown
textured()

# Baking past a step of an object's own scalar: MAXIMUM(MIX(noise a, noise b, LESS_THAN(Object Info's Random, 2)),
# noise c) of the UV into the emission, live only for the step, bakes once per step value: two bakes, selected by the
# step live. With Object Info's Color in its place, which stays live, its three noises bake apart (main bakes them apart
# either way). Both steps are 1, so the two render alike, within twice the bake tolerance, on both backends
def stepped():
    shown, made = bpy.context.window.scene, opened('stepped', (0, 0, 0))
    made.render.resolution_x = made.render.resolution_y = 16
    made.camera = bpy.data.objects.new('stepped camera', bpy.data.cameras.new('stepped camera'))
    made.collection.objects.link(made.camera)
    made.camera.location.z, made.camera.data.type, made.camera.data.ortho_scale = 1, 'ORTHO', 1
    surface = plane('stepped', 0, 0)  # Into the test scene, moved to this one
    scene.collection.objects.unlink(ob := bpy.data.objects['stepped']), made.collection.objects.link(ob)
    nodes, links = surface.id_data.nodes, surface.id_data.links
    surface.inputs['Base Color'].default_value, surface.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
    uv, info = nodes.new('ShaderNodeTexCoord').outputs['UV'], nodes.new('ShaderNodeObjectInfo')
    noises = [nodes.new('ShaderNodeTexNoise') for _ in range(3)]
    for k, noise in enumerate(noises):
        noise.inputs['Scale'].default_value, noise.inputs['Detail'].default_value = 3 + 2 * k, 1
        links.new(uv, noise.inputs['Vector'])
    step, mix, top = nodes.new('ShaderNodeMath'), nodes.new('ShaderNodeMix'), nodes.new('ShaderNodeMix')
    step.operation, step.inputs[1].default_value, mix.data_type = 'LESS_THAN', 2, 'RGBA'
    top.data_type, top.blend_type, top.inputs['Factor'].default_value = 'RGBA', 'LIGHTEN', 1
    links.new(info.outputs['Random'], step.inputs[0]), links.new(step.outputs[0], mix.inputs['Factor'])
    links.new(noises[0].outputs['Color'], mix.inputs[6]), links.new(noises[1].outputs['Color'], mix.inputs[7])
    links.new(mix.outputs[2], top.inputs[6]), links.new(noises[2].outputs['Color'], top.inputs[7])
    links.new(top.outputs[2], surface.inputs['Emission Color'])
    def bakes(output):
        links.new(info.outputs[output], step.inputs[0])
        return len(getattr(exported(bpy.context.evaluated_depsgraph_get()), 'placed', ()))
    counts = bakes('Color'), bakes('Random')
    assert counts == (3, 2), ('step baked', counts)
    for preferences.device in ('OPTIX', 'VULKAN'):
        links.new(info.outputs['Color'], step.inputs[0])
        live = render(made, 16)
        links.new(info.outputs['Random'], step.inputs[0])
        baked = render(made, 16)
        assert numpy.abs(baked - live).max() < 2 * module['BAKE_TOLERANCE'], ('step baked render', preferences.device,
            numpy.abs(baked - live).max())
    preferences.device, bpy.context.window.scene = device, shown

stepped()

# A Script node's Ng, u, v, dPdu and dPdv are of the hit's triangle: on one triangle, turned and tilted, smooth with its
# normals bent away from its face, seen straight down by an orthographic camera, its light the script's Color reads
# Ng the face's normal toward the camera (not the bent N), u and v the pixel's place along its edges from vertex 0,
# P = v0 + u (v1 - v0) + v (v2 - v0), and dPdu, dPdv those edges, all in the world; Dx, filterwidth and area over the
# footprint of the hit's ray cone (the FOOTPRINT step), along the face
def triangled():  # OSL triangle globals
    shown, lit, was = bpy.context.window.scene, opened('osl triangle', sky=(0, 0, 0)), preferences.device
    lit.flex_restir = False
    lit.camera = add(bpy.data.cameras.new('osl triangle camera'), (0, 0, 0), into=lit)
    lit.camera.data.type, lit.camera.data.ortho_scale, lit.camera.location = 'ORTHO', 2, (0, 0, 5)
    corners = numpy.array(((-0.9, -0.7, 0), (0.8, -0.6, 0), (-0.2, 0.9, 0)))
    mesh = bpy.data.meshes.new('osl triangle')
    mesh.from_pydata(corners.tolist(), [], [(0, 1, 2)])
    mesh.shade_smooth()
    mesh.normals_split_custom_set([(0.6, 0, 0.8), (0, 0.6, 0.8), (-0.6, 0, 0.8)])
    lit.collection.objects.link(ob := bpy.data.objects.new('osl triangle', mesh))
    ob.rotation_euler, ob.scale = (0.4, 0, 0.3), (1.1, 0.9, 1)
    mesh.materials.append(material := bpy.data.materials.new('osl triangle'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    bpy.context.view_layer.update()
    world = numpy.array([ob.matrix_world @ Vector(c) for c in corners])
    face = numpy.cross(world[1] - world[0], world[2] - world[0])
    face *= numpy.sign(face[2]) / numpy.linalg.norm(face)  # Toward the camera above
    f = (numpy.arange(SIZE) + 0.5) / SIZE * 2 - 1
    x, y = numpy.meshgrid(f, f)  # Rows from the bottom, as render() gives them
    # (x, y) = v0 + u (v1 - v0) + v (v2 - v0) in the view's plane, the orthographic view keeping barycentrics
    edges = numpy.stack((world[1, :2] - world[0, :2], world[2, :2] - world[0, :2]), 1)
    u, v = numpy.moveaxis(numpy.linalg.solve(edges, numpy.stack((x - world[0, 0], y - world[0, 1]), 0).reshape(2, -1))
        .reshape(2, SIZE, SIZE), 0, 0)
    inside = (u > 0.05) & (v > 0.05) & (u + v < 0.95)  # Off the edges by a pixel and more
    t1 = numpy.cross(numpy.ones(3), face)  # Dx's tangent: Cycles' make_orthonormals of the face's normal toward the
    t1 /= numpy.linalg.norm(t1)  # camera, a pixel w = 2 / SIZE wide: Dx(P) = w t1, filterwidth(P[0]) =
    # w sqrt(1 - face_x^2) of P[0]'s gradient along the face, area(P) = w^2
    assert inside.sum() > 400, inside.sum()
    for body, due in (('Color = Ng * 0.5 + 0.5;', numpy.broadcast_to(face * 0.5 + 0.5, (SIZE, SIZE, 3))),
            ('Color = color(u, v, 0);', numpy.stack((u, v, 0 * u), -1)),
            ('Color = dPdu * 0.25 + 0.5;', numpy.broadcast_to((world[1] - world[0]) * 0.25 + 0.5, (SIZE, SIZE, 3))),
            ('Color = dPdv * 0.25 + 0.5;', numpy.broadcast_to((world[2] - world[0]) * 0.25 + 0.5, (SIZE, SIZE, 3))),
            ('Color = Dx(P) * SIZE / 4 + 0.5;'.replace('SIZE', str(SIZE)), numpy.broadcast_to(t1 * 0.5 + 0.5,
                (SIZE, SIZE, 3))),
            ('Color = filterwidth(P[0]) * SIZE / 2;'.replace('SIZE', str(SIZE)), numpy.broadcast_to(numpy.sqrt(1
                - face[0] ** 2), (SIZE, SIZE, 3))),
            ('Color = area(P) * SIZE * SIZE / 4;'.replace('SIZE', str(SIZE)), numpy.ones((SIZE, SIZE, 3)))):
        script = compiled(nodes, 'triangled.osl', 'shader triangled(output color Color = 0) {\n    ' + body + '\n}\n')
        links.new(script.outputs['Color'], light.inputs['Color'])
        for preferences.device in ('OPTIX', 'VULKAN'):
            seen = render(lit)
            assert numpy.abs(seen[inside] - due[inside]).max() < 0.005, ('osl triangle', body, preferences.device,
                numpy.abs(seen[inside] - due[inside]).max())
        nodes.remove(script)
    preferences.device = was
    bpy.context.window.scene = shown
triangled()

# A Script node's Dx(P) and Dy(P) off a perspective camera's center are Cycles' (measured): of length the ray's change
# of direction over one pixel, across and down, averaged, times its length, not its cone's width; under a 90 degree
# lens over a plane 5 below the cone's is 10 / SIZE everywhere, Cycles' 0.82 of it at the corners
def footprinted():  # OSL derivatives off a perspective camera's center
    shown, lit, was = bpy.context.window.scene, opened('osl footprint', sky=(0, 0, 0)), preferences.device
    lit.flex_restir = False
    lit.camera = add(bpy.data.cameras.new('osl footprint camera'), (0, 0, 0), into=lit)
    lit.camera.data.lens, lit.camera.data.sensor_width, lit.camera.data.sensor_fit = 18, 36, 'HORIZONTAL'
    lit.camera.location = (0, 0, 5)
    mesh = bpy.data.meshes.new('osl footprint')
    mesh.from_pydata([(-30, -30, 0), (30, -30, 0), (30, 30, 0), (-30, 30, 0)], [], [(0, 1, 2, 3)])
    lit.collection.objects.link(bpy.data.objects.new('osl footprint', mesh))
    mesh.materials.append(material := bpy.data.materials.new('osl footprint'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    script = compiled(nodes, 'footprinted.osl', 'shader footprinted(output color Color = 0) {\n'
        '    Color = color(length(Dx(P)), length(Dy(P)), 0) * 4;\n}\n')
    links.new(script.outputs['Color'], light.inputs['Color'])
    f = (numpy.arange(SIZE) + 0.5) / SIZE * 2 - 1  # The image plane at 1 ahead, tan 45 degrees 1
    x, y = numpy.meshgrid(f, f)  # Rows from the bottom, as render() gives them
    plane = numpy.stack((x, y, numpy.ones_like(x)), -1)
    unit = lambda v: v / numpy.linalg.norm(v, axis=-1, keepdims=True)
    d = unit(plane)
    width = 5 * numpy.linalg.norm(plane, axis=-1) * (numpy.linalg.norm(unit(plane + (2 / SIZE, 0, 0)) - d, axis=-1)
        + numpy.linalg.norm(unit(plane + (0, 2 / SIZE, 0)) - d, axis=-1)) / 2  # Up: Cycles' raster from the bottom
    assert width[-1, -1] / (10 / SIZE) < 0.85, width[-1, -1] * SIZE / 10  # Off the cone's by 18% at a corner
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render(lit)
        assert numpy.abs(seen[..., :2] / (4 * width[..., None]) - 1).max() < 0.01, ('osl footprint', preferences.device,
            numpy.abs(seen[..., :2] / (4 * width[..., None]) - 1).max())
    preferences.device = was
    bpy.context.window.scene = shown
footprinted()

# A Script node's noise() renders as Flex's own Noise or White Noise texture of the same point does: "perlin" (snoise)
# as the Noise texture of no detail unnormalized, "uperlin" (noise) normalized, in 1 to 4 dimensions, "hash" as
# the White Noise texture, "cell" as it of the point's floor, a periodic one of the point wrapped by the period, a color
# as the texture's color; on a plane seen straight down, at the same samples, on both backends
def noised():  # OSL noise()
    shown, lit, was = bpy.context.window.scene, opened('osl noise', sky=(0, 0, 0)), preferences.device
    lit.flex_restir, lit.flex_samples = False, 16
    lit.render.resolution_x = lit.render.resolution_y = 32
    lit.camera = add(bpy.data.cameras.new('osl noise camera'), (0, 0, 0), into=lit)
    lit.camera.data.type, lit.camera.data.ortho_scale, lit.camera.location = 'ORTHO', 2, (0, 0, 1)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('osl noise'))
    lit.collection.objects.link(bpy.data.objects.new('osl noise', mesh))
    mesh.materials.append(material := bpy.data.materials.new('osl noise'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    position, x = nodes.new('ShaderNodeNewGeometry').outputs['Position'], nodes.new('ShaderNodeSeparateXYZ')
    links.new(position, x.inputs[0])
    def textured(kind, dimensions, normalize=False, w=0, output=0, at=None):  # A noise texture of the position by 4
        node = nodes.new(kind)
        if kind == 'ShaderNodeTexNoise':
            node.noise_dimensions, node.normalize, node.inputs['Detail'].default_value = dimensions, normalize, 0
            node.inputs['Scale'].default_value = 4
            if dimensions == '4D': node.inputs['W'].default_value = w
        else: node.noise_dimensions = dimensions
        links.new(at or (x.outputs['X'] if dimensions == '1D' else position), node.inputs['W' if dimensions == '1D'
            else 'Vector'])
        return node.outputs[output]
    calculated = lambda kind, operation, *operands: operated(operation, *operands, vector=kind ==
        'ShaderNodeVectorMath', tree=material.node_tree)  # A math node's result of sockets or constants
    scaled = calculated('ShaderNodeVectorMath', 'SCALE', position, None, None, 4)
    floored = calculated('ShaderNodeVectorMath', 'FLOOR', scaled)
    xy = [calculated('ShaderNodeMath', 'MULTIPLY', x.outputs[axis], 4) for axis in ('X', 'Y')]
    wrapped = nodes.new('ShaderNodeCombineXYZ')
    for axis, period, socket in zip(xy, (3, 2), wrapped.inputs): links.new(calculated('ShaderNodeMath', 'WRAP', axis,
        period, 0), socket)
    for body, socket in (('noise("perlin", P * 4)', textured('ShaderNodeTexNoise', '3D')),
            ('noise(P * 4)', textured('ShaderNodeTexNoise', '3D', True)),
            ('snoise(P[0] * 4)', textured('ShaderNodeTexNoise', '1D')),
            ('noise("perlin", P[0] * 4, P[1] * 4)', textured('ShaderNodeTexNoise', '2D')),
            ('noise("uperlin", P * 4, 0.3 * 4)', textured('ShaderNodeTexNoise', '4D', True, 0.3)),
            ('hashnoise(P)', textured('ShaderNodeTexWhiteNoise', '3D')),
            ('cellnoise(P * 4)', textured('ShaderNodeTexWhiteNoise', '3D', at=floored)),
            ('(color) noise("cell", P[0] * 4)', textured('ShaderNodeTexWhiteNoise', '1D', output=1, at=calculated(
                'ShaderNodeMath', 'FLOOR', xy[0]))),
            ('(color) noise(P * 4)', textured('ShaderNodeTexNoise', '3D', True, output=1)),
            ('(vector) snoise(P * 4, 0.3 * 4)', textured('ShaderNodeTexNoise', '4D', False, 0.3, output=1)),
            ('pnoise("cell", P * 4, point(3, 2, 5))', textured('ShaderNodeTexWhiteNoise', '3D', at=calculated(
                'ShaderNodeVectorMath', 'WRAP', floored, (3, 2, 5), (0, 0, 0)))),
            ('(color) pnoise("hash", P[0] * 4, P[1] * 4, 3, 2)', textured('ShaderNodeTexWhiteNoise', '2D', output=1,
                at=wrapped.outputs[0]))):
        kind, body = body[1:].split(') ', 1) if body[0] == '(' else ('float', body)
        script = compiled(nodes, 'noised.osl', f'shader noised(output color Color = 0) {{\n    {kind} f = {body};\n'
            '    Color = f;\n}\n')
        for preferences.device in ('OPTIX', 'VULKAN'):
            links.new(script.outputs['Color'], light.inputs['Color'])
            seen = render(lit, 32)
            links.new(socket, light.inputs['Color'])
            due = render(lit, 32)
            assert numpy.ptp(due) > 0.01 and numpy.abs(seen - due).max() < 1e-5, ('osl noise', body, preferences.device,
                numpy.abs(seen - due).max())
        nodes.remove(script)
    # A period not a constant whole number of at least 1, a kind Flex lacks, a periodic simplex and a filtered or
    # hybrid "gabor" noise raise in the export, which Blender reports on stderr from a depsgraph handler and goes on
    # from
    for body, named in (('pnoise("cell", P, 2.5)', 'a period not'), ('pnoise("hash", P, point(1, 0, 1))',
            'a period not'), ('pnoise("cell", P, P[0])', 'a period not'), ('pnoise("perlin", P, 2.5)', 'a period not'),
            ('noise("lattice", P)', 'the noise "lattice"'), ('pnoise("simplex", P, 4)', 'the noise "simplex" periodic'),
            ('noise("gabor", P)', 'unfiltered'), ('noise("gabor", P, "anisotropic", 2, "do_filter", 0)', 'unfiltered')):
        with rejected() as reported:
            script = compiled(nodes, 'lacking.osl', f'shader lacking(output color Color = 0) {{\n'
                f'    float f = {body};\n    Color = f;\n}}\n')
            links.new(script.outputs['Color'], light.inputs['Color'])
            bpy.context.view_layer.update()
        nodes.remove(script)
        assert named in reported.getvalue(), ('osl noise lacking', body, reported.getvalue())
    preferences.device = was
    bpy.context.window.scene = shown
noised()

# A ray that passes a cutout stays of its kind: a camera's meets the card and the world behind it as a camera's ray, not
# a transmitted one, as Blender's Light Path tells them
def behind():
    global scene
    kept, scene = scene, opened('behind', sky=(1, 1, 1))
    scene.flex_samples, scene.flex_denoise = 4, False
    scene.camera = add(bpy.data.cameras.new('behind view'), (0, 0, 2))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 0.1
    pane = shape('cutout', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 1)).id_data
    pane.links.new(pane.nodes.new('ShaderNodeBsdfTransparent').outputs[0], pane.nodes['Material Output'].inputs[
        'Surface'])
    card = shape('behind card', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0)).id_data
    glow = card.nodes.new('ShaderNodeEmission')
    card.links.new(glow.outputs[0], card.nodes['Material Output'].inputs['Surface'])
    world = scene.world.node_tree
    for bpy.data.objects['behind card'].hide_render, tree, strength in ((False, card, glow.inputs['Strength']), (True,
            world, world.nodes['Background'].inputs['Strength'])):
        path = tree.nodes.new('ShaderNodeLightPath')
        for output, due in (('Is Camera Ray', 1), ('Is Transmission Ray', 0)):
            tree.links.new(path.outputs[output], strength)
            for preferences.device in ('OPTIX', 'VULKAN'):
                seen = render(size=SIZE).mean()
                assert abs(seen - due) < 1e-3, ('behind a cutout', tree.name, output, preferences.device, seen)
    preferences.device = device
    scene = bpy.context.window.scene = kept
behind()

# Panes a ray passes straight neither end nor bend it, as Cycles counts: behind 0, 1 and 2 of them Light Path's Ray
# Length is the way from the last bounce, Ray Depth that of the bounces alone, one more to the world, and Transparent
# Depth that of the panes, for a card and the world, of a camera's ray and of one off a mirror, by path tracing with
# ReSTIR and without and asked for bidirectionally. A sun's shadow ray from a white floor reads them alike at the
# farther of two panes, tinted by half the output: 1.5 from the floor, one bounce deeper, one pane before it
def paned():
    global scene
    was, drew = flex.Flex.answer, set()  # The devices that drew, and why path traced
    flex.Flex.answer = lambda self, *args: (drew.add((self.device, *self.fallen)), was(self, *args))[1]
    kept, scene = scene, opened('passed', sky=(0, 0, 0))
    scene.flex_samples, scene.flex_denoise = 4, False
    def drawn():  # The picture, by the device asked alone, path traced for a reason where asked for bidirectionally
        drew.clear()
        picture = render()
        assert {name for name, *_ in drew} == {preferences.device} and all(bool(why) == scene.flex_light_paths
            for _, *why in drew), ('behind panes', 'drawn by', preferences.device, scene.flex_light_paths, drew)
        return picture
    scene.camera = add(bpy.data.cameras.new('passed view'), (0, 0, 0.5))
    scene.camera.data.type, scene.camera.data.ortho_scale, scene.camera.data.clip_start = 'ORTHO', 0.1, 0.001
    trees = []
    for name, height, kind in (('passed near', 1, 'Transparent'), ('passed far', 1.5, 'Transparent'), ('passed card', 2,
            'Emission'), ('passed floor', 0, 'Diffuse')):
        trees.append(shape(name, lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, height)).id_data)
        node = trees[-1].nodes.new('ShaderNodeEmission' if kind == 'Emission' else f'ShaderNodeBsdf{kind}')
        node.inputs['Color'].default_value = 1, 1, 1, 1
        trees[-1].links.new(node.outputs[0], trees[-1].nodes['Material Output'].inputs['Surface'])
    near, far, card = (bpy.data.objects[name] for name in ('passed near', 'passed far', 'passed card'))
    _, tint, glow, floor = (tree.nodes[-1] for tree in trees)
    world = scene.world.node_tree
    background = world.nodes['Background']
    background.inputs['Color'].default_value = 1, 1, 1, 1
    mirror = trees[3].nodes.new('ShaderNodeBsdfAnisotropic')
    mirror.inputs['Color'].default_value, mirror.inputs['Roughness'].default_value = (1, 1, 1, 1), 0
    surface = trees[3].nodes['Material Output'].inputs['Surface']
    lengths, depths, passes = 'Ray Length', 'Ray Depth', 'Transparent Depth'
    trees[3].links.new(mirror.outputs[0], surface)
    paths = [tree.nodes.new('ShaderNodeLightPath') for tree in (trees[2], world, trees[1])]
    for mirrored in (False, True):  # The camera looks up at the card, 1.5 away, or down, the card 2 off the mirror
        scene.camera.rotation_euler = (0 if mirrored else math.pi), 0, 0
        for panes in range(3):
            near.hide_render, far.hide_render = panes < 1, panes < 2
            for output, due in ((lengths, 2 if mirrored else 1.5), (depths, int(mirrored)), (passes, panes)):
                for card.hide_render in (False, True)[:1 if output == lengths else 2]:
                    shader = world if card.hide_render else trees[2]
                    strength = (background if card.hide_render else glow).inputs['Strength']
                    link = shader.links.new(paths[card.hide_render].outputs[output], strength)
                    due_here = due + (card.hide_render and output == depths)
                    # Asked for bidirectionally once, as every scene here falls back alike
                    for scene.flex_restir, scene.flex_light_paths in ((False, False), (True, False), (True, True))[:3
                            if mirrored and panes == 2 and output == lengths else 2]:
                        for preferences.device in ('OPTIX', 'VULKAN'):
                            seen = drawn()
                            assert numpy.abs(seen - due_here).max() < 4e-3, ('behind panes', mirrored, panes,
                                card.hide_render, output, scene.flex_restir, scene.flex_light_paths,
                                preferences.device, due_here, seen.mean())
                    shader.links.remove(link)
                    background.inputs['Strength'].default_value = 0
    trees[3].links.new(floor.outputs[0], surface)
    add(bpy.data.lights.new('passed sun', 'SUN'), (0, 0, 0)).data.angle = 0
    scene.flex_light_paths, half = False, trees[1].nodes.new('ShaderNodeMath')
    half.operation, half.inputs[1].default_value = 'MULTIPLY', 0.5
    for scene.flex_restir in (False, True):
        for preferences.device in ('OPTIX', 'VULKAN'):
            whole = drawn()
            trees[1].links.new(half.outputs[0], tint.inputs['Color'])
            for output, due in ((lengths, 1.5), (depths, 1), (passes, 1)):
                trees[1].links.new(paths[2].outputs[output], half.inputs[0])
                seen = 2 * (drawn() / whole)
                assert whole.min() > 0.1 and numpy.abs(seen - due).max() < 4e-3, ('a shadow ray behind a pane', output,
                    scene.flex_restir, preferences.device, due, seen.mean())
            trees[1].links.remove(tint.inputs['Color'].links[0])
    flex.Flex.answer, preferences.device = was, device
    scene = bpy.context.window.scene = kept
paned()

# An Ambient Occlusion node's share on a floor under a black disk of radius 1, half a unit above its middle, by the
# cosine of the directions the disk leaves: far off 1 - R^2 / (R^2 + h^2) = 0.2; within a distance d under its rim's,
# those past the angle of cosine h / d, (h / d)^2; all within less than h, of its own object, inward and under a disk
# hidden from shadows. A distance of 0 is the world's. Bidirectionally alike. As a diffuse color lit by a white sky,
# path traced with reused samples, its share squared, as the disk leaves the sky as much. Squared by a Math node, which
# one ray a shading would read as the share itself: 0.04 and at most the variance of the mean of n independent samples
# more, 0.2 (1 - 0.2) / n
def occluded():
    global scene
    kept, scene = scene, opened('occluded', sky=(0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.cycles.max_bounces = 64, False, 1
    scene.camera = add(bpy.data.cameras.new('occluded view'), (0, 0, 0.4))
    scene.camera.data.lens = 1440  # A hundredth of a unit wide there; none orthographic, which Flex path traces
    disk = lambda radius: lambda bm: bmesh.ops.create_circle(bm, cap_ends=True, segments=256, radius=radius)
    shape('occluder', disk(1), (0, 0, 0.5)).inputs['Base Color'].default_value = 0, 0, 0, 1
    bpy.data.materials['occluder'].node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value = 0
    tree = shape('occluded', disk(5), (0, 0, 0)).id_data
    node, glow, matte = (tree.nodes.new('ShaderNode' + n) for n in ('AmbientOcclusion', 'Emission', 'BsdfDiffuse'))
    node.inputs['Color'].default_value, target = (1, 0.5, 0.25, 1), tree.nodes['Material Output'].inputs['Surface']
    for lit in (glow, matte): tree.links.new(node.outputs['Color'], lit.inputs['Color'])
    (square := tree.nodes.new('ShaderNodeMath')).operation = 'MULTIPLY'
    for k in (0, 1): tree.links.new(node.outputs['AO'], square.inputs[k])
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, distance, due in (('far', 10, 0.2), ('near', 0.8, 0.390625), ('short', 0.4, 1), ('local', 10, 1),
                ('inside', 10, 1), ('unshadowed', 10, 1), ('default', 0, 0.2), ('light paths', 10, 0.2), ('lit', 10, 0.04)):
            node.inputs['Distance'].default_value = distance
            node.only_local, node.inside, scene.flex_light_paths = tag == 'local', tag == 'inside', tag == 'light paths'
            bpy.data.objects['occluder'].visible_shadow, scene.flex_restir = tag != 'unshadowed', tag == 'lit'
            tree.links.new((matte if tag == 'lit' else glow).outputs[0], target)
            scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (tag == 'lit',) * 3 + (1,)
            seen = render(size=SIZE).mean((0, 1))
            if tag == 'light paths':  # The viewport's say of whether they ran, as an F12's engine is gone
                scene.flex_preview_light_paths = True
                view_of(view := Viewport(), bpy.context.evaluated_depsgraph_get())
                assert not view.fallen, ('occlusion', 'path traced', view.fallen)
            assert numpy.allclose(seen, numpy.array((1, 0.5, 0.25)) * due, rtol=0.03), ('occlusion', tag,
                preferences.device, seen, due)
        tree.links.new(square.outputs[0], glow.inputs['Color']), tree.links.new(glow.outputs[0], target)
        for node.samples in (16, 64):
            seen = render(size=SIZE).mean()
            assert 0.04 * 0.97 < seen < (0.04 + 0.16 / node.samples) * 1.03, ('occlusion squared', node.samples,
                preferences.device, seen)
        node.samples = 16
        tree.links.new(node.outputs['Color'], glow.inputs['Color'])
    preferences.device = device
    scene = bpy.context.window.scene = kept
occluded()

# A subsurface radius of 0 in one channel leaves that channel diffuse, as one of 0 in all does. Due by hand: a diffuse
# point of a convex ball in a sky of 1 receives 1 from its whole hemisphere and gives back its color, 0.5 of 0.5, as no
# light reaches it from another part and an IOR of 1 has no gloss (one of 1.5 returns a share E of its own, 0.5 + E / 2);
# of color 1 each channel gives back 1, whichever have a radius, as nothing is absorbed
def stilled():
    global scene
    kept, scene = scene, opened('stilled', (1, 1, 1))
    scene.cycles.max_bounces, scene.flex_samples, scene.flex_denoise, scene.flex_restir = 12, 1024, False, False
    scene.camera = add(bpy.data.cameras.new('stilled'), (0, 0, 3))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1.25  # All of it, so at every angle alike
    disc = 48 * 0.25 * math.sin(math.tau / 96) / 1.25 ** 2  # Of the picture, the rest the sky's 1
    ball = shape('stilled', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=96, v_segments=48, radius=0.5), (0, 0, 0))
    bpy.data.meshes['stilled'].shade_smooth()
    ball.inputs['Subsurface Scale'].default_value, ball.inputs['IOR'].default_value = 0.1, 1
    def seen(color, weight, radius):
        ball.inputs['Base Color'].default_value, ball.inputs['Subsurface Weight'].default_value = (*3 * (color,), 1), weight
        ball.inputs['Subsurface Radius'].default_value = radius
        pixels = 1 - (1 - render(scene, 16).mean((0, 1))) / disc
        print('STILLED', flex.device(), color, weight, radius, pixels, flush=True)
        assert flex.device() == preferences.device, ('another device drew', flex.device())
        return pixels
    scene.render.resolution_x = scene.render.resolution_y = 16
    for preferences.device in ('OPTIX', 'VULKAN'):
        assert numpy.allclose(seen(0.5, 0, (1, 1, 1)), 0.5, rtol=0.015), ('no subsurface', flex.device())
        for radius in ((1, 0.2, 0), (0, 1, 0)):
            still = numpy.equal(radius, 0)
            white, gray = seen(1, 1, radius), seen(0.5, 1, radius)
            assert numpy.allclose(white, 1, atol=0.015) and numpy.allclose(gray[still], 0.5, rtol=0.015), (
                'no radius in a channel', flex.device(), radius, white, gray)
    preferences.device = device
    scene = bpy.context.window.scene = kept
stilled()
# Wax of a free path of 0.0002 in a ball of radius 0.5, some 20 of which light wanders at color 0.8, gives back its
# color, as the diffuse it nears does, whatever the index n of the face it lies behind; under a coat, here of no gloss,
# a channel of no radius beside others does so too. Due by hand: seen whole from far away, at every angle c alike, a
# ball in a sky of 1 returns E + (1 - E) color, E the integral of 2 c F(c) dc by Fresnel's equations; to 0.01, of which
# the fit of the medium's albedo takes 0.008
def waxed():
    global scene
    kept, scene = scene, opened('waxed', (1, 1, 1))
    scene.cycles.max_bounces, scene.cycles.volume_bounces = 12, 0
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 1024, False, False
    scene.render.resolution_x = scene.render.resolution_y = 16
    scene.camera = add(bpy.data.cameras.new('waxed'), (0, 0, 3))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1.25
    ball = shape('waxed', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=96, v_segments=48, radius=0.5), (0, 0, 0))
    bpy.data.meshes['waxed'].shade_smooth()
    disc = 48 * 0.25 * math.sin(math.tau / 96) / 1.25 ** 2  # Of the picture, the rest the sky's 1
    ball.inputs['Roughness'].default_value, ball.inputs['Subsurface Scale'].default_value = 0, 0.0002
    c = (numpy.arange(4096) + 0.5) / 4096
    for preferences.device in ('OPTIX', 'VULKAN'):
        for weight, color, n in ((0, (0.2, 0.5, 0.8), 1.5), *((1, (0.2, 0.5, 0.8), n) for n in (1.5, 1, 1.33, 1.4,
                1.8)), (1, (1, 1, 1), 1.5), ('coated', (0.5, 0.5, 0.5), 1)):
            coated = weight == 'coated'
            ball.inputs['Subsurface Weight'].default_value, ball.inputs['Subsurface Radius'].default_value = \
                weight and 1, (500, 100, 0) if coated else (1, 1, 1)
            ball.inputs['Coat Weight'].default_value, ball.inputs['Coat IOR'].default_value = coated, 1
            ball.inputs['Base Color'].default_value, ball.inputs['IOR'].default_value = (*color, 1), n
            back = 1 - (1 - render(scene, 16).mean((0, 1))) / disc
            g = numpy.sqrt(n * n - 1 + c * c)
            gloss = (c * (((c - g) / (c + g)) ** 2 + ((n * n * c - g) / (n * n * c + g)) ** 2)).mean()
            due = gloss + (1 - gloss) * numpy.array(color)
            print('WAXED', flex.device(), weight, n, color, back, due, flush=True)
            assert flex.device() == preferences.device, ('another device drew', flex.device())
            assert numpy.allclose(back[2 * coated:], due[2 * coated:], atol=0.01), ('color of wax', flex.device(),
                weight, n, color, back, due)
        # Its light is the same with Blender's own limit of 0 volume bounces, set above, as with 12: gray and usual skin
        ball.inputs['Coat Weight'].default_value, ball.inputs['IOR'].default_value = 0, 1.4
        for color, radius in (((0.5, 0.5, 0.5), (1, 1, 1)), ((0.8, 0.5, 0.4), (250, 50, 25))):
            ball.inputs['Base Color'].default_value = *color, 1
            ball.inputs['Subsurface Radius'].default_value = radius
            lit = []
            for scene.cycles.volume_bounces in (12, 0): lit.append(render(scene, 16).mean((0, 1)))
            print('WAXED', flex.device(), 'volume bounces 12 and 0', color, radius, *lit, flush=True)
            assert numpy.allclose(*lit, atol=1e-3), ('wax by volume bounces', flex.device(), color, *lit)
    preferences.device = device
    scene = bpy.context.window.scene = kept
waxed()
# A Mix Shader of a material and its copy is that material, by a constant and by a Fresnel node's factor: a gray and a red
# ball of wax, of glass filled by an absorption and of clear glass each keep their light and their medium, which Vulkan's
# driver wrote over by the last weight's shading. And the sun through a sheet mixed half and half of clear glass of IOR 1,
# which passes it whole, and of a black diffuse, which stops it, or of red glass is by hand half, or the mean of white
# and of the root of red, and through two such sheets the square of that
def mingled():
    global scene
    kept, scene = scene, opened('mingled', (1, 1, 1))
    scene.cycles.max_bounces, scene.cycles.volume_bounces = 12, 12
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 1024, False, False
    scene.render.resolution_x = scene.render.resolution_y = 16
    scene.camera = add(bpy.data.cameras.new('mingled'), (0, 0, 3))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1.25
    ball = shape('mingled', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=96, v_segments=48, radius=0.5), (0, 0, 0))
    bpy.data.meshes['mingled'].shade_smooth()
    nodes, links = ball.id_data.nodes, ball.id_data.links
    copy, mix, fill = (nodes.new('ShaderNode' + name) for name in ('BsdfPrincipled', 'MixShader', 'VolumeAbsorption'))
    out, fill.inputs['Density'].default_value = nodes['Material Output'].inputs, 2
    edge = nodes.new('ShaderNodeFresnel')
    links.new(ball.outputs[0], mix.inputs[1]), links.new(copy.outputs[0], mix.inputs[2])
    for preferences.device in ('OPTIX', 'VULKAN'):
        for kind in ('wax', 'filled', 'glass'):
            for color in ((0.5, 0.5, 0.5, 1), (0.8, 0.2, 0.2, 1)):
                for one in (ball, copy):
                    one.inputs['Subsurface Weight'].default_value = kind == 'wax'
                    one.inputs['Transmission Weight'].default_value = kind != 'wax'
                    one.inputs['Subsurface Radius'].default_value, one.inputs['IOR'].default_value = 3 * (1,), 1.4
                    one.inputs['Subsurface Scale'].default_value = 0.002
                    one.inputs['Base Color'].default_value = 4 * (1,) if kind == 'filled' else color
                fill.inputs['Color'].default_value = color
                for link in out['Volume'].links: links.remove(link)
                if kind == 'filled': links.new(fill.outputs[0], out['Volume'])
                links.new(ball.outputs[0], out['Surface'])
                alone = render(scene, 16).mean((0, 1))
                links.new(mix.outputs[0], out['Surface'])
                for factor in ('constant', 'Fresnel'):
                    for link in mix.inputs[0].links: links.remove(link)
                    if factor == 'Fresnel': links.new(edge.outputs[0], mix.inputs[0])
                    both = render(scene, 16).mean((0, 1))
                    print('MINGLED', flex.device(), kind, factor, color[:3], both, alone, flush=True)
                    assert flex.device() == preferences.device, ('another device drew', flex.device())
                    assert numpy.allclose(both, alone, atol=0.005) and alone.min() < 0.95, (
                        'a mix of a material and its copy', flex.device(), kind, factor, color, both, alone)
    scene = opened('mingled shadow', (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 256, False, False
    scene.render.resolution_x = scene.render.resolution_y = 16
    scene.camera = add(bpy.data.cameras.new('mingled shadow'), (0, 0, 1))
    add(bpy.data.lights.new('mingled shadow', 'SUN'), (0, 0, 5)).data.energy = 3
    plane('mingled floor', 0, 0, 4).inputs['Base Color'].default_value = 0.5, 0.5, 0.5, 1
    clear = shape('mingled sheet', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 2))
    sheet, nodes, links = scene.objects['mingled sheet'], clear.id_data.nodes, clear.id_data.links
    second = add(sheet.data, (0, 0, 2.5))
    red, black, mix = (nodes.new('ShaderNode' + name) for name in ('BsdfPrincipled', 'BsdfDiffuse', 'MixShader'))
    black.inputs['Color'].default_value = 0, 0, 0, 1
    for one, color in ((clear, (1, 1, 1, 1)), (red, (1, 0.2, 0.2, 1))):
        one.inputs['Transmission Weight'].default_value, one.inputs['IOR'].default_value = 1, 1
        one.inputs['Roughness'].default_value, one.inputs['Base Color'].default_value = 0, color
    links.new(clear.outputs[0], mix.inputs[1]), links.new(mix.outputs[0], nodes['Material Output'].inputs['Surface'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        sheet.hide_render = second.hide_render = True
        bare = render(scene, 16).mean((0, 1))
        sheet.hide_render = False
        # Glass tints by the root of its color a face, so that a body, entered and left, passes the color once: a sheet
        # mixed half with clear glass passes (1 + sqrt(0.2)) / 2 of green, two of them its square
        half = (1 + math.sqrt(0.2)) / 2
        for other, sheets, due in ((black, 1, (0.5, 0.5, 0.5)), (red, 1, (1, half, half)), (red, 2, (1, half ** 2,
                half ** 2))):
            links.new(other.outputs[0], mix.inputs[2])
            second.hide_render = sheets == 1
            passed = render(scene, 16).mean((0, 1)) / bare
            print('MINGLED', flex.device(), 'shadow', other.type, sheets, passed, due, flush=True)
            assert numpy.allclose(passed, due, atol=0.01), ('light through a mix', flex.device(), other.type, sheets,
                passed)
    preferences.device = device
    scene = bpy.context.window.scene = kept
mingled()

# A Script node's rarer noises render as the renderer defines them: periodic "perlin" and "uperlin" as noise() where
# the period exceeds the plane, repeating by the period, "simplex", "usimplex" and "gabor" at constant points as a
# CPU evaluation of the same definition gives them, the renders' pixels checked to read a constant color exactly
def noisier():  # OSL pnoise() and the noises "simplex" and "gabor"
    shown, lit, was = bpy.context.window.scene, opened('osl noisier', sky=(0, 0, 0)), preferences.device
    lit.flex_restir, lit.flex_samples = False, 16
    lit.render.resolution_x = lit.render.resolution_y = 32
    lit.camera = add(bpy.data.cameras.new('osl noisier camera'), (0, 0, 0), into=lit)
    lit.camera.data.type, lit.camera.data.ortho_scale, lit.camera.location = 'ORTHO', 2, (0, 0, 1)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('osl noisier'))
    lit.collection.objects.link(bpy.data.objects.new('osl noisier', mesh))
    mesh.materials.append(material := bpy.data.materials.new('osl noisier'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light = nodes.new('ShaderNodeEmission')
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    def drawn(body, kind='color'):  # The plane lit by a script's value of the kind
        script = compiled(nodes, 'noisier.osl', f'shader noisier(output color Color = 0) {{\n    {kind} f = {body};\n'
            '    Color = f;\n}\n')
        links.new(script.outputs['Color'], light.inputs['Color'])
        seen = render(lit, 32)
        nodes.remove(script)
        return seen
    at, filtered = 'point(0.3, 1.7, 2.2)', '"do_filter", 0'
    for preferences.device in ('OPTIX', 'VULKAN'):
        for body, due in (('pnoise("perlin", P * 4 + 8, 1000)', 'noise("perlin", P * 4 + 8)'),
                ('pnoise(P * 4 + 8, point(1000, 1000, 1000))', 'noise(P * 4 + 8)'),
                ('pnoise(P[0] * 4 + 8, 1000)', 'noise(P[0] * 4 + 8)'),
                ('psnoise(P * 4 + 8, 0.6, point(1000, 1000, 1000), 1000)', 'snoise(P * 4 + 8, 0.6)'),
                ('pnoise("perlin", P * 4, 2)', 'pnoise("perlin", P * 4 + 2, 2)'),
                # Left of the origin as right of it, of a period that does not divide 2^32 as 2 does
                ('pnoise("perlin", P * 4, 3)', 'pnoise("perlin", P * 4 + 6, 3)')):
            seen, wanted = drawn(f'0.5 + 0.5 * {body}', 'float'), drawn(f'0.5 + 0.5 * {due}', 'float')
            assert numpy.ptp(wanted) > 0.01 and numpy.abs(seen - wanted).max() < 1e-5, ('osl pnoise', body,
                preferences.device, numpy.abs(seen - wanted).max())
        for body, due in (('color(0.25, 0.5, 0.75)', (0.25, 0.5, 0.75)),
                (f'color(noise("usimplex", 1.37), noise("usimplex", 1.37, 2.11), noise("usimplex", {at}))',
                    (0.68331861, 0.59214019, 0.59611388)),
                (f'color(noise("usimplex", {at}, 0.8), 0.5 + 0.5 * noise("simplex", {at}), 0)', (0.42154728,
                    0.59611388, 0)),
                (f'0.5 + 0.5 * color(noise("gabor", 1.37, {filtered}), noise("gabor", 1.37, 2.11, {filtered}), '
                    f'noise("gabor", {at}, {filtered}))', 0.5 + 0.5 * numpy.array((0.09515784, 0.0555797,
                    -0.17930477))),
                (f'0.5 + 0.5 * noise("gabor", {at}, "anisotropic", 1, "direction", vector(0, 2, 0), "bandwidth", 2.0, '
                    f'"impulses", 8, {filtered})', 0.5 + 0.5 * -0.2799331),
                (f'0.5 + 0.5 * noise("gabor", {at}, "anisotropic", 1, "direction", vector(0), {filtered})',
                    0.5 + 0.5 * -0.0824334)):
            seen = drawn(body, 'color' if 'color(' in body else 'float')
            assert numpy.abs(seen - due).max() < 1e-4, ('osl simplex or gabor', body, preferences.device,
                numpy.abs(seen - due).max())
    preferences.device = was
    bpy.context.window.scene = shown
noisier()

# A custom camera's script renders as the renderer's own camera does where it describes one: Blender's basic camera
# template at the camera's focal length as the perspective camera, on an emitting plane filling the view whose color is
# its point, at the same jittered pixel points; its throughput weighs each sample, none leaving a pixel black; its
# aperture point and focus distance focus as the thin lens of that radius does, of 3 blades turned and an anamorphic
# ratio, the image's mean alike: a custom camera's radius is 1 / (2 f-stop), of no focal length, as Blender's
def lensed(both=False):  # OSL camera scripts; both: Vulkan's camera against OptiX's alone, which needs the two
    shown, lit, was = bpy.context.window.scene, opened('osl camera', sky=(0, 0, 0)), preferences.device
    here = ('OPTIX', 'VULKAN') if both else starting('osl camera', 'osl camera throughput', 'osl camera return',
        'osl camera viewport', 'osl camera focus', 'osl cubemap camera')  # What it is compared with drawn on the first
    lit.flex_restir, lit.flex_samples, preferences.device = False, 16, here[0]
    lit.render.resolution_x = lit.render.resolution_y = 32
    lit.camera = add(bpy.data.cameras.new('osl camera'), (0, 0, 0), into=lit)
    lit.camera.location = 0, 0, 1
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
    bm.to_mesh(mesh := bpy.data.meshes.new('osl camera plane'))
    plane = bpy.data.objects.new('osl camera plane', mesh)
    lit.collection.objects.link(plane)
    mesh.materials.append(material := bpy.data.materials.new('osl camera plane'))
    nodes, links = material.node_tree.nodes, material.node_tree.links
    light, shifted = nodes.new('ShaderNodeEmission'), nodes.new('ShaderNodeVectorMath')
    shifted.operation, shifted.inputs[1].default_value, shifted.inputs[2].default_value = 'MULTIPLY_ADD', (1, 1, 1), \
        (1, 1, 1)
    links.new(nodes.new('ShaderNodeNewGeometry').outputs['Position'], shifted.inputs[0])
    links.new(shifted.outputs[0], light.inputs['Color'])
    links.new(light.outputs[0], nodes['Material Output'].inputs['Surface'])
    data = lit.camera.data
    perspective = render(lit, 32)
    template = open(os.path.join(bpy.utils.system_resource('SCRIPTS'), 'templates_osl', 'basic_camera.osl')).read()
    # Its refresh compiles the script and makes its parameters, at their defaults, as Blender's own engine's does
    data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('refreshed.osl')
    data.custom_shader.write(template)
    data.cycles_custom['stale'], data.cycles_custom['focal_length'] = 1, 'of another type'
    with bpy.context.temp_override(object=lit.camera, active_object=lit.camera, camera=data):
        bpy.ops.object.camera_custom_update()
    assert dict(data.cycles_custom) == {'focal_length': 90} and data.custom_bytecode_hash, ('custom camera update',
        dict(data.cycles_custom))
    data.type, data.custom_bytecode, data.custom_bytecode_hash = 'PERSP', '', ''
    def through(body, **parameters):  # The image through a custom camera of the script and its parameters
        data.type, data.custom_mode = 'CUSTOM', 'INTERNAL'
        data.custom_shader = bpy.data.texts.new('osl camera.osl')
        data.custom_shader.write(body)
        for name, value in parameters.items(): data.cycles_custom[name] = value
        seen = render(lit, 32)
        data.type = 'PERSP'
        return seen
    if both:
        preferences.device = 'VULKAN'  # And on Vulkan as OptiX's camera
        seen = through(template, focal_length=data.lens)
        assert numpy.ptp(perspective) > 0.1 and numpy.abs(seen - perspective).max() < 1e-4, ('osl camera on Vulkan',
            numpy.abs(seen - perspective).max())
        preferences.device, bpy.context.window.scene = was, shown
        return
    seen = through(template, focal_length=data.lens)
    assert numpy.ptp(perspective) > 0.1 and numpy.abs(seen - perspective).max() < 1e-4, ('osl camera',
        numpy.abs(seen - perspective).max())
    for preferences.device in here:
        weighed = through(template.replace('direction = normalize', 'throughput = P[0] < 0.5 ? 0 : 0.5;\n  direction '
            '= normalize'), focal_length=data.lens)
        assert not weighed[:, :16].any() and numpy.abs(weighed[:, 16:] - perspective[:, 16:] / 2).max() < 1e-4, (
            'osl camera throughput', preferences.device, numpy.abs(weighed[:, 16:] - perspective[:, 16:] / 2).max())
        # Leaving early where the raster point is on the left, the script weighs those samples the same
        returned = through(template.replace('  direction = normalize', '  throughput = 0.5;\n  if (P[0] < 0.5) {\n'
            '    throughput = 0;\n    return;\n  }\n  direction = normalize'), focal_length=data.lens)
        assert numpy.abs(returned - weighed).max() < 1e-6, ('osl camera return', preferences.device,
            numpy.abs(returned - weighed).max())
    preferences.device = here[0]
    # In a viewport's camera view the custom camera draws as its render does, on OptiX and Vulkan: weighed by its
    # throughput, its left half black and its right half the perspective's at half, which a plain view's draw is not
    data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('viewed camera.osl')
    data.custom_shader.write(template.replace('direction = normalize', 'throughput = P[0] < 0.5 ? 0 : 0.5;\n  '
        'direction = normalize'))
    halved = numpy.concatenate((numpy.zeros_like(perspective[:, :16]), perspective[:, 16:] / 2), 1)
    data.cycles_custom['focal_length'], depsgraph = data.lens, bpy.context.evaluated_depsgraph_get()
    view = types.SimpleNamespace(region=types.SimpleNamespace(width=32, height=32), region_data=types.SimpleNamespace(
        view_matrix=lit.camera.matrix_world.inverted(), window_matrix=lit.camera.calc_matrix_camera(depsgraph, x=32,
        y=32), view_perspective='CAMERA'), space_data=types.SimpleNamespace(camera=lit.camera, clip_end=1000))
    for preferences.device in here:
        engine, offscreen = Viewport(), gpu.types.GPUOffScreen(32, 32, format='RGBA32F')
        with offscreen.bind():
            gpu.matrix.load_matrix(Matrix.Identity(4))
            gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / 32, 2 / 32, 1, 1)))
            engine.view_update(view, depsgraph)
            engine.view_draw(view, depsgraph)
            while engine.__dict__.pop('redraw', False): engine.view_draw(view, depsgraph)  # Until the sample limit
            drawn = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, 32, 32, 4, 0, 'FLOAT').to_list())
        engine.requests.close()
        print('VIEWPORT', preferences.device, numpy.abs(drawn[..., :3] - halved).mean(), numpy.abs(perspective
            - halved).mean())  # Its error, and a plain view's
        assert numpy.abs(drawn[..., :3] - halved).mean() < 0.01 and drawn[:, :16, :3].mean() < 0.01, (
            'osl camera viewport', preferences.device, numpy.abs(drawn[..., :3] - halved).mean())
    data.type = 'PERSP'
    preferences.device = here[0]
    # The plane's edges in view, which the lens blurs: across it alone, whose color runs evenly, a pinhole reads alike
    data.dof.use_dof, data.dof.focus_distance, data.dof.aperture_fstop, plane.location.z = False, 0.5, 0.25, 0.2
    data.dof.aperture_blades, data.dof.aperture_rotation, data.dof.aperture_ratio = 3, 0.4, 2
    lit.flex_samples, plane.scale = 256, (0.2, 0.2, 1)
    pinhole, data.dof.use_dof = render(lit, 32), True
    thin = render(lit, 32)
    assert numpy.abs(thin - pinhole).mean() > 0.05, ('blurred edges', numpy.abs(thin - pinhole).mean())
    focusing = template.replace('  direction = normalize(vector(Pcam.x, Pcam.y, 1.0));', '''  direction =
        normalize(vector(Pcam.x, Pcam.y, 1.0));
  float focus;
  getattribute("cam:focal_distance", focus);
  getattribute("cam:aperture_position", position);
  direction = normalize(direction * focus / direction[2] - position);''')
    assert focusing != template, 'camera template without the line replaced'
    data.dof.aperture_fstop *= 1e3 / data.lens  # The same radius, 0.1, whose f-stop holds no focal length: 5
    for preferences.device in here:
        focused = through(focusing, focal_length=data.lens)
        print('CAMERA FOCUS', preferences.device, numpy.abs(focused - thin).mean(), numpy.abs(thin - pinhole).mean())
        assert abs(focused.mean() / thin.mean() - 1) < 0.02 and numpy.abs(focused - thin).mean() < 0.02, (
            'osl camera focus', preferences.device, focused.mean() / thin.mean(), numpy.abs(focused - thin).mean())
    data.dof.use_dof = False  # Its focal distance then the least, 1e-5, as Blender's
    data.type, data.custom_shader = 'CUSTOM', bpy.data.texts.new('osl camera focal distance.osl')
    data.custom_shader.write('shader camera(output point position = 0, output vector direction = vector(0, 0, 1),\n'
        'output color throughput = 1) {\n  float focus;\n  getattribute("cam:focal_distance", focus);\n'
        '  throughput = focus;\n}')
    assert numpy.allclose(flex.fold(flex.lensed(lit.camera, 32, 32)[4]), 1e-5), 'osl camera focal distance'
    data.type = 'PERSP'
    # Blender's cubemap template draws a cross of six faces, 4 x 3 of 16 pixels each: its front face sees as a
    # perspective camera of 90 degrees does, the corners outside the cross black under a lit sky, on OptiX and Vulkan
    data.dof.use_dof, plane.location.z, lit.flex_samples, data.angle, plane.scale = False, 0, 16, math.pi / 2, (1, 1, 1)
    sky = lit.world.node_tree.nodes['Background'].inputs['Color']
    dark, sky.default_value = tuple(sky.default_value), (0.2, 0.2, 0.2, 1)
    lit.render.resolution_x = lit.render.resolution_y = 16
    square = render(lit, 16)
    lit.render.resolution_x, lit.render.resolution_y = 64, 48
    for name in list(data.cycles_custom.keys()): del data.cycles_custom[name]
    data.custom_shader = bpy.data.texts.load(os.path.join(bpy.utils.system_resource('SCRIPTS'), 'templates_osl',
        'cubemap_camera.osl'), internal=True)
    for preferences.device in here:
        data.type, data.custom_mode = 'CUSTOM', 'INTERNAL'
        bpy.ops.render.render(scene=lit.name, write_still=True)
        crossed = numpy.array(bpy.data.images.load(lit.render.filepath).pixels).reshape(48, 64, 4)[..., :3]
        data.type = 'PERSP'
        cells = crossed.reshape(3, 16, 4, 16, 3).swapaxes(1, 2)  # Its 16 x 16 cells, rows up from the bottom
        outside = [cells[t, s] for t in (0, 2) for s in (0, 2, 3)]  # Off the cross; the back face sees the sky
        print('CUBEMAP', preferences.device, numpy.abs(cells[1, 1] - square).mean(), max(c.max() for c in outside),
            cells[1, 3].mean())
        assert numpy.ptp(square) > 0.1 and numpy.abs(cells[1, 1] - square).mean() < 0.02 and not any(
            c.any() for c in outside) and abs(cells[1, 3].mean() - 0.2) < 0.02, ('osl cubemap camera',
            preferences.device, numpy.abs(cells[1, 1] - square).mean(), cells[1, 3].mean())
    sky.default_value, preferences.device = dark, was
    bpy.context.window.scene = shown
lensed()
# A light of radius 0.5 and radiance 1, 10 off a lens of radius R = 0.2 focused at F, is blurred as geometry has it:
# seen along d, whose point in focus is P = F d / (d . a), a the lens's axis, from the lens's point o whose ray through
# P meets the light's center L: o = (L - s P) / (1 - s), s = L . a / F; by a share of the lens of the light's area over
# that of the lens scaled by (1 - s)^2, across the ray. Its width along two axes across L is that image's and the
# light's own, within 4 %, and its sum within 6 %: 1024 samples a pixel hit it 7,000 times or more, noise of 0.6 % and
# 1.2 %, the rest its size's. In focus itself, it is as sharp as by a pinhole
FACING = numpy.array((math.cos(math.radians(10)) * math.cos(math.radians(20)), -math.cos(math.radians(10)) * math.sin(
    math.radians(20)), math.sin(math.radians(10))))  # The light's direction: forward, left and up
def blurred(name, data, sees, focus, axis=None, ratio=1, size=128):  # sees: the directions at u, v; axis: a, or along d
    v, u = numpy.meshgrid(*[(numpy.arange(4 * size) + 0.5) / (4 * size)] * 2, indexing='ij')
    d, light, ahead = sees(u, v), 10 * FACING, numpy.array((1.0, 0, 0))
    a = d if axis is None else numpy.broadcast_to(axis, d.shape)
    dot = lambda x, y: (x * y).sum(-1, keepdims=True)
    unit = lambda x: x / numpy.linalg.norm(x, axis=-1, keepdims=True)
    P, s = focus * d / dot(d, a), dot(light, a) / focus
    o = (light - s * P) / (1 - s)
    x = unit(ahead - dot(ahead, d) * d) if axis is None else numpy.array((0, -1.0, 0))  # The lens's x: a panorama's
    # across the ray toward forward, else right
    inside = (numpy.hypot(dot(o, x) * ratio, dot(o, numpy.cross(a, x))) <= 0.2) & (s > 0)  # Ahead
    share = (0.5 / 0.2) ** 2 * ratio / (1 - s) ** 2 * numpy.linalg.norm(P - o, axis=-1, keepdims=True) / focus
    due = numpy.nan_to_num(numpy.where(inside, share, 0))[..., 0].reshape(size, 4, size, 4).mean((1, 3))
    d = d.reshape(size, 4, size, 4, 3).mean((1, 3))
    right = unit(ahead - (ahead @ FACING) * FACING)
    front = numpy.where(d @ FACING > 0.5, d @ FACING, numpy.inf)  # Of the directions near the light's
    at = [numpy.nan_to_num(d @ e / front) for e in (right, numpy.cross(FACING, right))]
    wide = lambda image: numpy.array([(image * k * k).sum() / image.sum() for k in at])
    data.dof.use_dof = False
    pinhole = render(size=size).mean(2)
    data.dof.use_dof, data.dof.aperture_ratio, data.dof.focus_distance = True, ratio, focus
    image = render(size=size).mean(2)
    data.dof.focus_distance = 10 if axis is None else 10 * FACING @ axis
    sharp = render(size=size).mean(2)
    off = numpy.sqrt(wide(image) / (wide(due) + wide(pinhole))) - 1, image.sum() / due.sum() - 1, numpy.sqrt(
        wide(sharp) / wide(pinhole)) - 1
    print('LENS BLUR', preferences.device, name, 'widths due', numpy.sqrt(wide(due) + wide(pinhole)), 'seen',
        numpy.sqrt(wide(image)), 'pinhole', numpy.sqrt(wide(pinhole)), 'off', *off, flush=True)
    fits = max(abs(off[0]).max(), abs(off[2]).max()) < 0.04 and abs(off[1]) < 0.06
    return [] if fits else [(preferences.device, name, *off)]
def blurs():  # Of a custom camera and of every panorama, which its lens faces along each ray, and one of ratio 2
    global scene
    kept, shown, was = scene, bpy.context.window.scene, preferences.device
    scene = opened('lens blur', (0, 0, 0))
    scene.render.resolution_x = scene.render.resolution_y = 128
    scene.flex_samples, scene.flex_denoise = 1024, False
    scene.camera = add(bpy.data.cameras.new('lens blur'), (0, 0, 0), (math.pi / 2, 0, 0))  # Forward y, left -x, up z
    glow = shape('lens blur', lambda bm: bmesh.ops.create_icosphere(bm, subdivisions=4, radius=0.5), 10 * Vector((
        -FACING[1], FACING[0], FACING[2])))
    glow.inputs['Base Color'].default_value, glow.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
    data, wrong = scene.camera.data, []
    data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('lens blur.osl')
    data.custom_shader.write('''shader camera(output point position = 0, output vector direction = 0,
    output color throughput = 1) {
  float focus, size;
  getattribute("cam:focal_distance", focus);
  getattribute("cam:aperture_size", size);
  position = size * sqrt(N[0]) * vector(cos(M_2PI * N[1]), sin(M_2PI * N[1]), 0);
  direction = normalize(focus * vector(2 * P[0] - 1, 2 * P[1] - 1, 1) - position);
}''')
    data.longitude_min, data.longitude_max = data.central_cylindrical_range_u_min, \
        data.central_cylindrical_range_u_max = -math.pi / 2, math.pi / 2
    data.central_cylindrical_range_v_min, data.central_cylindrical_range_v_max = -1.5, 1.5
    for k, value in enumerate((0, -0.12, 0, -2e-5, 0)): setattr(data, f'fisheye_polynomial_k{k}', value)
    def flat(u, v):  # Its directions, of 90 degrees each way
        d = numpy.stack((numpy.ones_like(u), 1 - 2 * u, 2 * v - 1), -1)
        return d / numpy.linalg.norm(d, axis=-1, keepdims=True)
    for preferences.device in starting('lens blur'):
        data.dof.aperture_fstop = 2.5  # Its radius 1 / (2 f-stop)
        wrong += blurred('custom', data, flat, 1, numpy.array((1.0, 0, 0)))
        data.type, data.lens, data.dof.aperture_fstop = 'PANO', 50, 0.125  # Theirs 50 mm / (2 f-stop)
        for data.panorama_type, ratio in (*((kind, 1) for kind in flex.PANORAMAS), ('EQUIRECTANGULAR', 2)):
            wrong += blurred(data.panorama_type, data, lambda u, v: seen_directions(data, u, v, 128, 128), 0.5, None,
                ratio)
        data.type = 'CUSTOM'
    scene, bpy.context.window.scene, preferences.device = kept, shown, was
    assert not wrong, ('lens blur', *wrong)
blurs()
if len(flex.runnable) == 2 or not isinstance(render, types.FunctionType): lensed(both=True)
else: starting('osl camera on Vulkan')  # Judged where both start or a run in render()'s place has the other's picture
# Under Flex a panorama's and a custom camera's settings, which Blender's lens panel draws for its own engine alone,
# are drawn in its Projection sub-panel: the type's own fields, and the script, its refresh and its parameters
drawn = []
recorder = types.SimpleNamespace(use_property_split=False, prop=lambda data, name, **_: drawn.append(name),
    operator=lambda name, **_: drawn.append(name))
recorder.row = lambda **_: recorder
lens = bpy.data.cameras.new('projection panel')
lens.type, lens.panorama_type = 'PANO', 'FISHEYE_EQUISOLID'
shown = types.SimpleNamespace(engine=flex.Flex.bl_idname, camera=lens)
flex.DATA_PT_flex_lens.draw(types.SimpleNamespace(layout=recorder), shown)
assert flex.DATA_PT_flex_lens.poll(shown) and drawn == ['panorama_type', 'fisheye_lens', 'fisheye_fov'], drawn
drawn.clear()
lens.type, lens.custom_mode, lens.cycles_custom['focal_length'] = 'CUSTOM', 'INTERNAL', 50.0
flex.DATA_PT_flex_lens.draw(types.SimpleNamespace(layout=recorder), shown)
assert drawn == ['custom_mode', 'custom_shader', 'object.camera_custom_update', '["focal_length"]'], drawn

# A Principled coat of IOR 1.5, smooth, over a black base reflecting nothing of its own, on a sphere seen as the sheen
# row sees its own under the white sky: at each view cosine it reflects the dielectric Fresnel there, each pixel over
# its area, the sky 1 past the rim. Over a white diffuse base instead it gives back all it receives and no more: the
# light the coat lets in returns from the base and leaves through the coat's underside, its round trips between base
# and coat summed by FlexKernels' coat lobe. Over a colored base (0.8, 0.2, 0.05) under a coat tinted (0.9, 0.5, 0.3),
# a channel of albedo a returns F + (1 - F) t^2 a (1 - R) / (1 - t^2 a R), R the underside's diffuse reflectance. Each ring
# within 3 SD of one image plus its mean's offset, as 16 independent renders (the sphere alone in a different cell of
# an 8 x 2 canvas each) spread; the plain smooth dielectric reads the same offsets, 1.4% at the rim's ring, the facets'
# and the pixels', not the coat's. The furnace reads 1 within 4 errors of its mean, that of its pixels' spread, less than
# 1e-4 at 2048 samples: a coat that lets light out by its angle weighs each path by it, which spreads them
scene, preferences.device = new('coat', sky=(1, 1, 1)), 'OPTIX'
scene.camera = add(bpy.data.cameras.new('coat'), (0, 0, 10))
scene.camera.data.angle, scene.flex_restir, scene.cycles.max_bounces = 2 * math.atan(0.12), False, 16
coat = shape('coat', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=128, v_segments=64, radius=1), (0, 0, 0))
bpy.data.meshes['coat'].shade_smooth()
for name, value in (('Base Color', (0, 0, 0, 1)), ('Specular IOR Level', 0), ('Coat Weight', 1), ('Coat IOR', 1.5),
        ('Coat Roughness', 0)):
    coat.inputs[name].default_value = value
def cosines(dx, dy):  # Of the rays through each pixel's point dx, dy off its centre, the view cosine on the sphere or 0
    u, v = (((numpy.arange(SIZE) + 0.5 + d) / SIZE * 2 - 1) * 0.12 for d in (dx, dy))
    ray = numpy.stack([*numpy.meshgrid(u, v), -numpy.ones((SIZE, SIZE))], -1)
    ray /= numpy.linalg.norm(ray, axis=-1, keepdims=True)
    reach = (10 * ray[..., 2]) ** 2 - 99
    hit = numpy.array((0, 0, 10)) + (-10 * ray[..., 2] - numpy.sqrt(numpy.clip(reach, 0, None)))[..., None] * ray
    return numpy.where(reach > 0, -(hit * ray).sum(-1), 0)
def fresnel(c, eta=1.5):  # Unpolarized, into IOR eta relative, 1 at grazing as the sky past the rim and past TIR
    g2 = eta * eta - 1 + c * c
    g = numpy.sqrt(numpy.maximum(g2, 0))
    return numpy.where(g2 > 0, 0.5 * ((g - c) / (g + c)) ** 2 * (1 + ((c * (g + c) - 1) / (c * (g - c) + 1)) ** 2), 1)
offsets = (numpy.arange(16) + 0.5) / 16 - 0.5
facing, coated = cosines(0, 0), numpy.mean([fresnel(cosines(dx, dy)) for dx in offsets for dy in offsets], 0)
for preferences.device in ('OPTIX', 'VULKAN'):
    pixels = render().mean(-1)
    for low, high, rtol in ((0.9, 1, 0.045), (0.4, 0.6, 0.03), (0.15, 0.3, 0.045)):
        ring = (facing > low) & (facing <= high)
        print('COAT at cosines', low, high, pixels[ring].mean(), 'Fresnel', coated[ring].mean(), flush=True)
        assert numpy.isclose(pixels[ring].mean(), coated[ring].mean(), rtol=rtol), 'coat reflectance'
coat.inputs['Base Color'].default_value = (1, 1, 1, 1)
angles = (numpy.arange(4096) + 0.5) / 4096 * math.pi / 2  # The underside's diffuse reflectance, by quadrature
inner = (fresnel(numpy.cos(angles), 1 / 1.5) * numpy.sin(2 * angles)).sum() * math.pi / 2 / 4096
samples, scene.flex_samples = scene.flex_samples, 2048
for preferences.device in ('OPTIX', 'VULKAN'):
    furnace = render().mean(-1)[facing > 0.15]
    error = furnace.std(ddof=1) / furnace.size ** 0.5
    print('COAT furnace', preferences.device, furnace.mean(), 'error', error, flush=True)
    assert error < 1e-4 and abs(furnace.mean() - 1) < 4 * error, ('coat furnace', furnace.mean(), error)
scene.flex_samples = samples
coat.inputs['Base Color'].default_value = (0.8, 0.2, 0.05, 1)
coat.inputs['Coat Tint'].default_value = (0.9, 0.5, 0.3, 1)
t = numpy.array((0.9, 0.5, 0.3))
returned = numpy.mean([fresnel(cosines(dx, dy))[..., None] + (1 - fresnel(cosines(dx, dy)))[..., None] * t ** 2
    * (a := numpy.array((0.8, 0.2, 0.05))) * (1 - inner) / (1 - t ** 2 * a * inner) for dx in offsets
    for dy in offsets], 0)
for preferences.device in ('OPTIX', 'VULKAN'):
    pixels = render()[..., :3]
    for low, high, rtol in ((0.9, 1, (0.01, 0.03, 0.04)), (0.4, 0.6, (0.01, 0.03, 0.035))):
        ring = (facing > low) & (facing <= high)
        print('COAT colored at cosines', low, high, pixels[ring].mean(0), 'derived', returned[ring].mean(0), flush=True)
        assert numpy.all(numpy.isclose(pixels[ring].mean(0), returned[ring].mean(0), rtol=rtol)), 'coat over color'
# A Ray Portal BSDF with neither position nor direction linked lets rays on as they were, tinted by its color: in front
# of the white sky it reads that color. The Refraction BSDF renders as the Glass BSDF, with Fresnel reflection, which a
# surface needs to keep the light it does not transmit: a closed sphere of it under the white sky is the glass one
scene = new('portal', samples=64, sky=(1, 1, 1))
scene.camera = add(bpy.data.cameras.new('portal view'), (0, 0, 1))
scene.camera.data.angle, scene.flex_restir = 0.5, False
portal = shape('portal', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0)).id_data
gate = portal.nodes.new('ShaderNodeBsdfRayPortal')
gate.inputs['Color'].default_value = (0.8, 0.4, 0.2, 1)
portal.links.new(gate.outputs[0], portal.get_output_node('CYCLES').inputs['Surface'])
for preferences.device in ('OPTIX', 'VULKAN'):
    assert numpy.allclose(render().mean((0, 1)), (0.8, 0.4, 0.2), rtol=0.01), 'ray portal'
# A Transparent BSDF tints by its color once per hit, as Cycles: a sheet of it reads that color, a closed box of it,
# crossed twice, the color squared
for name, create, z in (('clear sheet', lambda bm: bmesh.ops.create_grid(bm, size=1), 0),
        ('clear box', lambda bm: bmesh.ops.create_cube(bm, size=1), -0.75)):
    tree = shape(name, create, (0, 0, z)).id_data
    (clear := tree.nodes.new('ShaderNodeBsdfTransparent')).inputs['Color'].default_value = (0.8, 0.4, 0.2, 1)
    tree.links.new(clear.outputs[0], tree.get_output_node('CYCLES').inputs['Surface'])
for shown, read in (('clear sheet', (0.8, 0.4, 0.2)), ('clear box', (0.64, 0.16, 0.04))):
    for name in ('portal', 'clear sheet', 'clear box'): bpy.data.objects[name].hide_render = name != shown
    for preferences.device in ('OPTIX', 'VULKAN'):
        assert numpy.allclose(render().mean((0, 1)), read, rtol=0.01), (shown, preferences.device)
bpy.data.objects['clear box'].hide_render = True
bpy.data.objects['portal'].hide_render, scene.camera.location.z, scene.cycles.max_bounces = True, 4, 16
spheres = shape('refraction', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1),
    (0, 0, 0)).id_data
bpy.data.meshes['refraction'].shade_smooth()
renders = []
for kind in ('ShaderNodeBsdfRefraction', 'ShaderNodeBsdfGlass'):
    shader = spheres.nodes.new(kind)
    shader.inputs['Roughness'].default_value, shader.inputs['IOR'].default_value = 0, 1.5
    spheres.links.new(shader.outputs[0], spheres.get_output_node('CYCLES').inputs['Surface'])
    renders.append([])
    for preferences.device in ('OPTIX', 'VULKAN'): renders[-1].append(render())
preferences.device, read = device, [seen[24:40, 24:40].mean() for seen in renders[0]]
print('REFRACTION furnace', read, flush=True)
assert numpy.array_equal(*renders) and 0.99 <= min(read) and max(read) <= 1.002, 'refraction as glass'

# Dispersion, k = Scale / Abbe of a Principled BSDF that transmits: none at Scale 0, at an Abbe number of 0 or below or
# without transmission, the scene piping byte for byte as at Blender's defaults, and marked by k otherwise. A clear
# dispersive glass sphere under the white sky, each path one wavelength drawn by FK's signed CIE weights, reads per
# channel what the same sphere without dispersion reads: without ReSTIR within 0.006, 4 SD of one image's channel at
# 1024 samples; with it, whose reuse spreads a wavelength's color over neighbours, in luminance within 0.015, 4 SD
scene = opened('dispersion', sky=(1, 1, 1))
scene.camera = add(bpy.data.cameras.new('dispersion'), (0, 0, 4))
scene.camera.data.angle, scene.flex_samples, scene.cycles.max_bounces = 2 * math.atan(0.3), 1024, 16
spread = shape('dispersive', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1),
    (0, 0, 0))
bpy.data.meshes['dispersive'].shade_smooth()
spread.inputs['Base Color'].default_value, spread.inputs['Roughness'].default_value = (1, 1, 1, 1), 0
def piped(scale, abbe, weight):  # The scene's requests at the inputs given
    for name, value in (('Scale', scale), ('Abbe Number', abbe), ('', weight)):
        spread.inputs[f'Transmission {"Dispersion " + name if name else "Weight"}'].default_value = value
    return exported().requests.getvalue()
assert all(piped(*inputs) == piped(0, 20, 1) for inputs in ((0, 5, 1), (1, 0, 1), (1, -5, 1))) and \
    piped(1, 5, 0) == piped(0, 20, 0), 'no dispersion'
dispersive, marked = piped(1, 5, 1), flex.resolve(spread.id_data.nodes['Material Output'].inputs['Surface'])
assert dispersive != piped(0, 20, 1) and len(marked) > 23 and flex.marks(marked[23], 'DISPERSION') and numpy.allclose(
    flex.fold(marked[23])[1], 0.2), 'dispersion marked'
spread.inputs['Transmission Dispersion Abbe Number'].default_value = 5
x = ((numpy.arange(SIZE) + 0.5) / SIZE * 2 - 1) * 0.3  # The pixels whose rays meet the sphere well inside its rim
covered = numpy.hypot(*numpy.meshgrid(x, x)) < 0.8 * math.tan(math.asin(0.25))
for preferences.device, scene.flex_restir in (('OPTIX', False), ('OPTIX', True), ('VULKAN', False), ('VULKAN', True)):
    furnaces = []
    for scale in (0, 1):
        spread.inputs['Transmission Dispersion Scale'].default_value = scale
        furnaces.append(render()[covered].mean(0))
    print('DISPERSION furnace', preferences.device, 'ReSTIR', scene.flex_restir, furnaces, flush=True)
    luminance = [furnace @ (0.2126, 0.7152, 0.0722) for furnace in furnaces]
    assert numpy.allclose(furnaces[1], furnaces[0], rtol=0.006) if not scene.flex_restir else \
        abs(luminance[1] / luminance[0] - 1) < 0.015, ('dispersion furnace', preferences.device, scene.flex_restir)
preferences.device = device

# A prism of 60 degrees, IOR 1.5 at the d line and Abbe number 5, turned about its axis so rays along x meet its first
# face at the d line's minimum deviation, casts them onto a strip 10 away across the d line's exit, emitting its own x
# over its width: per channel, over the strip emitting 1, the x they land at is FK's weights' mean by wavelength over
# every path Snell's law and the faces' Fresnel give, reflections inside too, within 0.05 degrees, 6 SD of one image
# without ReSTIR; without dispersion, the d line's alone
scene = opened('prism', sky=(0, 0, 0))
scene.render.resolution_x = scene.render.resolution_y = 32
scene.camera = add(bpy.data.cameras.new('prism'), (-3, 0, 0), (math.pi / 2, 0, -math.pi / 2))
scene.camera.data.type, scene.camera.data.ortho_scale, scene.flex_samples = 'ORTHO', 0.2, 1024
scene.flex_restir, scene.cycles.max_bounces = False, 16
turn, corners = math.asin(0.75) - math.pi / 6, [(0, 3 ** -0.5), (-0.5, -0.5 * 3 ** -0.5), (0.5, -0.5 * 3 ** -0.5)]
def prismed(bm):  # Its x, z corners around the centroid, along y
    v = [bm.verts.new((x, y, z)) for y in (-1, 1) for x, z in corners]
    for face in ((0, 1, 2), (3, 5, 4), *((k, (k + 1) % 3, (k + 1) % 3 + 3, k + 3) for k in range(3))):
        bm.faces.new([v[i] for i in face])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
prism = shape('prism', prismed, (0, 0, 0), (0, turn, 0))
prism.inputs['Base Color'].default_value, prism.inputs['Roughness'].default_value = (1, 1, 1, 1), 0
for name, value in (('Weight', 1), ('Dispersion Scale', 1), ('Dispersion Abbe Number', 5)):
    prism.inputs['Transmission ' + name].default_value = value
apex, left, right = (numpy.array((x * math.cos(turn) + z * math.sin(turn), z * math.cos(turn) - x * math.sin(turn)))
    for x, z in corners)
faces = (apex, left), (apex, right), (left, right)  # Entry, exit and base, as segments in x, z
def met(o, d, skip):  # The nearest face the ray from o along d meets, but the one it leaves: its distance and index
    near = None
    for k, (a, b) in enumerate(faces):
        e, den = b - a, (b - a)[0] * d[1] - (b - a)[1] * d[0]
        t = (e[0] * (a - o)[1] - e[1] * (a - o)[0]) / den if k != skip and den else -1
        if t > 1e-9 and 0 <= (o + t * d - a) @ e / (e @ e) <= 1 and (near is None or t < near[0]): near = t, k
    return near
def split(o, d, n, inside, skip):  # Where it meets a face, its cosine, the direction refracted or None, reflected, F
    t, k = met(o, d, skip)
    e = faces[k][1] - faces[k][0]
    facing = numpy.array((e[1], -e[0])) / math.hypot(*e)
    facing = facing if facing @ d < 0 else -facing
    c, eta = -facing @ d, 1 / n if inside else n
    g = math.sqrt(max(eta * eta - 1 + c * c, 0))
    f = 1 if not g else 0.5 * ((g - c) / (g + c)) ** 2 * (1 + ((c * (g + c) - 1) / (c * (g - c) + 1)) ** 2)
    return o + t * d, k, (d + (c - g) * facing) / eta if g else None, d + 2 * c * facing, f
o, normal = numpy.array((-3.0, 0.0)), numpy.array((1.0, 0.0))  # The d line's direct path, the strip across its exit
for inside in (False, True): o, skip, normal, _, _ = split(o, normal, 1.5, inside, -1 if not inside else skip)
centre, across = o + 10 * normal, numpy.array((-normal[1], normal[0])) * math.tan(math.radians(25)) * 10
ends = centre - across, centre + across
strip = bpy.data.meshes.new('strip')
strip.from_pydata([(x, y, z) for x, z in ends for y in (-2, 2)], [], [(0, 1, 3, 2)])
emitter = bpy.data.materials.new('strip')
strip.materials.append(emitter)
scene.collection.objects.link(bpy.data.objects.new('strip', strip))
nodes = emitter.node_tree.nodes
surface, coordinate = nodes['Principled BSDF'], nodes.new('ShaderNodeSeparateXYZ')
surface.inputs['Base Color'].default_value, surface.inputs['IOR'].default_value = (0, 0, 0, 1), 1
surface.inputs['Emission Color'].default_value = (1, 1, 1, 1)
emitter.node_tree.links.new(nodes.new('ShaderNodeTexCoord').outputs['Generated'], coordinate.inputs[0])
low, high = sorted(e[0] for e in ends)
def landed(o, d, n, inside=False, w=1.0, skip=-1, depth=6):  # Every branch to the strip: its x and weight each
    if met(o, d, skip) is None:
        x = (o + (centre - o) @ normal / (d @ normal) * d - low)[0] / (high - low) if d @ normal > 0 else -1
        return [(x, w)] if not inside and 0 <= x <= 1 else []
    p, k, refracted, reflected, f = split(o, d, n, inside, skip)
    return [] if not depth else (landed(p, refracted, n, not inside, w * (1 - f), k, depth - 1) if refracted is not None
        else []) + landed(p, reflected, n, inside, w * f, k, depth - 1)
text = open(os.path.join(os.path.dirname(__file__), 'shaders', 'flexkernels', 'pathtracer.cuh')).read()
table = text.split('WAVELENGTH_WEIGHTS_0 = { {')[1].split('}')[0]  # FK's signed CIE weights, 5 nm apart from 380 nm
lengths = numpy.linspace(0.38, 0.78, 401)
weights = numpy.stack([numpy.interp(lengths, numpy.linspace(0.38, 0.78, 81), numpy.array([float(w.strip(' \nf'))
    for w in table.split(',')]).reshape(81, 3)[:, c]) for c in range(3)], -1)
heights = ((numpy.arange(32) + 0.5) / 32 - 0.5) * 0.2
for scale in (1, 0):  # FK's IOR by wavelength, Cauchy's through the d line
    prism.inputs['Transmission Dispersion Scale'].default_value = scale
    n = 1.5 + 0.5 * scale / 5 / 1.90962409973144531 * (1 / lengths ** 2 - 2.89662933349609375)
    hits = [[landed(numpy.array((-3.0, z)), numpy.array((1.0, 0.0)), k) for k in n] for z in heights]
    expected = sum(weights[i] * x * w for row in hits for i, paths in enumerate(row) for x, w in paths) / sum(
        weights[i] * w for row in hits for i, paths in enumerate(row) for x, w in paths)
    seen = []
    for linked in (True, False):
        if linked: emitter.node_tree.links.new(coordinate.outputs['X'], surface.inputs['Emission Strength'])
        else: emitter.node_tree.links.remove(surface.inputs['Emission Strength'].links[0])
        surface.inputs['Emission Strength'].default_value = 1
        seen.append([])
        for preferences.device in ('OPTIX', 'VULKAN'): seen[-1].append(render(size=32).mean((0, 1)))
    print('PRISM scale', scale, numpy.divide(*seen), 'expected', expected, flush=True)
    assert numpy.allclose(numpy.divide(*seen), expected, atol=0.05 * 0.0187), ('prism', scale)  # 0.0187 of x a degree
# The same colors over a shutter's moments, each with its own samples of what the light parts by, though all that moves
# lies out of sight
prism.inputs['Transmission Dispersion Scale'].default_value = 1
emitter.node_tree.links.new(coordinate.outputs['X'], surface.inputs['Emission Strength'])
shape('prism mover', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 50, 0))
mover = bpy.data.objects['prism mover'].driver_add('location', 2).driver
mover.expression = 'frame'
for preferences.device in ('OPTIX', 'VULKAN'):
    scene.render.use_motion_blur = False
    still, scene.render.use_motion_blur = render(size=32).mean((0, 1)), True
    blurred = render(size=32).mean((0, 1))
    print('PRISM MOMENTS', preferences.device, blurred, 'still', still, flush=True)
    assert len(flex.moments(scene)) >= 4 and numpy.allclose(blurred, still, rtol=0.02), ('prism moments',
        preferences.device)
scene.render.use_motion_blur, preferences.device = False, device

# The dispersive sphere half matte under a coat, white: it reads less light the higher its index, so per channel it is
# due FK's weights' mean by wavelength of what it reads without dispersion at the index there, a cubic through four:
# within 0.006, 5 SD of one image's channel; a coat's share at the d line's index for all reads 0.02 too dark in blue,
# which alone turns the row, as red and green lie within the mark by it too
bpy.context.window.scene = scene = bpy.data.scenes['dispersion']
for name, value in (('Transmission Weight', 0.5), ('Coat Weight', 1), ('Transmission Dispersion Abbe Number', 2)):
    spread.inputs[name].default_value = value
scene.flex_restir, indices = False, (1.34, 1.5, 1.7, 2.03)
n = 1.5 + 0.5 / 2 / 1.90962409973144531 * (1 / lengths ** 2 - 2.89662933349609375)
for preferences.device in ('OPTIX', 'VULKAN'):
    spread.inputs['Transmission Dispersion Scale'].default_value, read = 0, []
    for spread.inputs['IOR'].default_value in indices: read.append(render()[covered].mean())
    due = numpy.polyval(numpy.polyfit(indices, read, 3), n) @ weights / weights.sum(0)
    spread.inputs['IOR'].default_value, spread.inputs['Transmission Dispersion Scale'].default_value = 1.5, 1
    seen = render()[covered].mean(0)
    print('COATED DISPERSION', preferences.device, seen, 'due', due, 'at', indices, read, flush=True)
    assert numpy.allclose(seen, due, rtol=0.006), ('coated dispersion', preferences.device)
preferences.device = device

# The interim stand-in on content, a baked texture, an image world and a fog volume: a UI viewport's first frame from
# an empty OptiX cache, where the stand-in of the scene's own op set renders while its own module compiles, matches the
# headless one's mean within 4 errors, its spread measured from 8 more frames' 4-sample increments
with tempfile.TemporaryDirectory() as cache:
    def contented():  # The interim on content
        offscreen = gpu.types.GPUOffScreen(SIZE, SIZE, format='RGBA32F')
        class Spawned(Viewport):  # On OptiX in an empty cache of its own: the interim stands in unless headless
            def __init__(self, headless, copy):
                self.device, self.lacking = 'OPTIX', None  # As spawn sets them
                process = subprocess.Popen((flex.BINARY, str(self.shared.fileno()), str(os.getpid()))
                    + ('headless',) * headless, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                    pass_fds=(self.shared.fileno(),), env={**os.environ, 'OPTIX_CACHE_PATH': copy})
                self.requests, self.answers, self.process = process.stdin, process.stdout, process
                process.stdin = process.stdout = None
        def floored(name):  # A floor of 1 with UVs, a lamp 1 above it and a camera 2 above
            made = opened(name)
            made.camera = bpy.data.objects.new(name, bpy.data.cameras.new(name))
            made.camera.location.z = 2
            lamp = bpy.data.objects.new(name + ' lamp', bpy.data.lights.new(name + ' lamp', 'POINT'))
            lamp.location.z, lamp.data.energy = 1, 100
            floor, bm = bpy.data.meshes.new(name + ' floor'), bmesh.new()
            bm.loops.layers.uv.new()
            bmesh.ops.create_grid(bm, size=1, calc_uvs=True)
            bm.to_mesh(floor), bm.free()
            floor.materials.append(bpy.data.materials.new(name + ' floor'))
            for ob in (made.camera, lamp, bpy.data.objects.new(name + ' floor', floor)):
                made.collection.objects.link(ob)
            return made
        def drawn(made, engine, count, update=None):  # Image means of the engine's first count draws of the camera's
            depsgraph = bpy.context.evaluated_depsgraph_get()  # view, 4 samples each, after its view_update
            view = types.SimpleNamespace(region=types.SimpleNamespace(width=SIZE, height=SIZE),
                region_data=types.SimpleNamespace(view_matrix=made.camera.matrix_world.inverted(),
                window_matrix=made.camera.calc_matrix_camera(depsgraph, x=SIZE, y=SIZE), view_perspective='CAMERA'),
                space_data=types.SimpleNamespace(camera=made.camera, clip_end=1000))
            means = []
            with offscreen.bind():
                gpu.matrix.load_matrix(Matrix.Identity(4))
                gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / SIZE,
                    2 / SIZE, 1, 1)))
                engine.view_update(view, update or depsgraph)
                for _ in range(count):
                    engine.view_draw(view, depsgraph)
                    frame = numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0,
                        'FLOAT').to_list())[..., :3]
                    assert numpy.isfinite(frame).all(), ('interim content', made.name)
                    means.append(frame.reshape(-1, 3).mean(0))
            return numpy.array(means)
        def errors(means):  # The spread of a 4-sample frame's mean: of the increments of a view's draws past its first
            k = numpy.arange(2, len(means) + 1)[:, None]
            return numpy.std(k * means[1:] - (k - 1) * means[:-1], 0, ddof=1)
        def ended(engine): engine.requests.close(), engine.process.wait(60)
        def copied(label):  # An empty cache, for the scene's tiered engine to find no module of its own
            copy = os.path.join(cache, label)
            os.makedirs(copy)
            return copy
        def standing(made, label):  # The interim's first frame of the scene against the headless frames of it
            first = drawn(made, tiered := Spawned(False, copied(label)), 1)[0]
            ended(tiered)
            means = drawn(made, headless := Spawned(True, copied(label + '-headless')), 9)
            ended(headless)
            assert (abs(first - means[0]) <= 4 * errors(means)).all() and first.max() > 0, (label, first,
                means[0], errors(means))
        def lit_world(name):  # The floor under a world of a float image read Closest, black but one texel of 1000,
            made = floored(name)  # seen orthographically
            hot = numpy.zeros((32, 64, 4), 'f')
            hot[..., 3], hot[23, 10, :3] = 1, 1000
            picture = bpy.data.images.new(name, 64, 32, float_buffer=True)
            picture.pixels.foreach_set(hot.ravel())
            nodes = made.world.node_tree.nodes
            texture = nodes.new('ShaderNodeTexEnvironment')
            texture.image, texture.interpolation = picture, 'Closest'
            made.world.node_tree.links.new(texture.outputs['Color'], nodes['Background'].inputs['Color'])
            made.camera.data.type, made.camera.data.ortho_scale = 'ORTHO', 1
            return made
        baked = floored('interim baked')
        tree = baked.collection.objects['interim baked floor'].data.materials[0].node_tree
        noise = tree.nodes.new('ShaderNodeTexNoise')
        tree.links.new(tree.nodes.new('ShaderNodeTexCoord').outputs['UV'], noise.inputs['Vector'])
        tree.links.new(noise.outputs['Color'], tree.nodes['Principled BSDF'].inputs['Base Color'])
        standing(baked, 'copy-baked')
        standing(lit_world('interim world'), 'copy-world')
        fog = floored('interim fog')
        cube, bm = bpy.data.meshes.new('interim fog cube'), bmesh.new()
        bmesh.ops.create_cube(bm, size=0.6)
        bm.to_mesh(cube), bm.free()
        cube.materials.append(murk := bpy.data.materials.new('interim fog cube'))
        murk.node_tree.nodes.remove(murk.node_tree.nodes['Principled BSDF'])
        murk.node_tree.links.new(murk.node_tree.nodes.new('ShaderNodeVolumePrincipled').outputs[0],
            murk.node_tree.nodes['Material Output'].inputs['Volume'])
        fog.collection.objects.link(held := bpy.data.objects.new('interim fog cube', cube))
        held.location.z = 0.4
        standing(fog, 'copy-fog')
        # The image world's Sample World Light turned off by a second view_update while the interim stands in, an
        # update that keeps the world's light table, against the headless frames of the world with it off
        switched = lit_world('interim switch')
        copy = copied('copy-switch')
        drawn(switched, tiered := Spawned(False, copy), 1)
        switched.world.flex_sample_light = False
        depsgraph = bpy.context.evaluated_depsgraph_get()
        update = updated(depsgraph, switched.world, is_updated_transform=False, is_updated_shading=True)
        first = drawn(switched, tiered, 1, update)[0]
        ended(tiered)
        means = drawn(switched, headless := Spawned(True, copied('copy-switch-headless')), 9)
        ended(headless)
        assert (abs(first - means[0]) <= 4 * errors(means)).all() and first.max() > 0, ('interim switch', first,
            means[0], errors(means))
        # A glass caster's first frame the scene's own op set's: a UI viewport's first frame of the floor under its
        # lamp, a glass sphere between, within 4 errors of the headless frames (the generic tier, every op bit set, its
        # manifold on, rendered it darker)
        empty = copied('copy-caster')
        caster = floored('glass caster')
        sphere, bm = bpy.data.meshes.new('glass caster sphere'), bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=0.25)
        bm.to_mesh(sphere), bm.free()
        sphere.materials.append(glass := bpy.data.materials.new('glass caster sphere'))
        glass.node_tree.nodes.remove(glass.node_tree.nodes['Principled BSDF'])
        glass.node_tree.links.new(glass.node_tree.nodes.new('ShaderNodeBsdfGlass').outputs[0],
            glass.node_tree.nodes['Material Output'].inputs['Surface'])
        caster.collection.objects.link(ball := bpy.data.objects.new('glass caster sphere', sphere))
        ball.location.z = 0.5
        first = drawn(caster, tiered := Spawned(False, empty), 1)[0]
        ended(tiered)
        means = drawn(caster, headless := Spawned(True, empty), 9)
        ended(headless)
        assert (abs(first - means[0]) <= 4 * errors(means)).all() and first.max() > 0, ('glass caster', first,
            means[0], errors(means))
    was, preferences.device = preferences.device, 'OPTIX'  # The OptiX stand-ins' own device, which no restart swaps
    contented()
    preferences.device = was

# A program that puts more on the stack than a scene's module has room for marks the scene DEEP and draws as calculated:
# the sum of sines each added to the ones after it, all of them waiting there, 45 deep, last an ambient occlusion of 1
# in the open, whose step a module of its own has; of 5 it marks none
def deep_sums():
    global scene
    kept, device = scene, preferences.device
    for many in (5, 45):
        scene = opened(f'deep {many}', (0, 0, 0))
        scene.flex_samples, scene.flex_denoise = 256, False
        scene.camera = add(bpy.data.cameras.new('deep'), (0, 0, 2))
        scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 2
        bsdf = shape('deep', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
        nodes, links = bsdf.id_data.nodes, bsdf.id_data.links
        glow, split = nodes.new('ShaderNodeEmission'), nodes.new('ShaderNodeSeparateXYZ')
        links.new(nodes.new('ShaderNodeNewGeometry').outputs['Position'], split.inputs[0])
        rest = None
        for k in range(many, 0, -1):
            wave, scaled, total = (nodes.new('ShaderNodeMath') for _ in range(3))
            scaled.operation, wave.operation, scaled.inputs[1].default_value = 'MULTIPLY', 'SINE', k / many
            links.new(split.outputs['X'], scaled.inputs[0])
            links.new(scaled.outputs[0], wave.inputs[0])
            links.new(wave.outputs[0], total.inputs[0])
            if rest: links.new(rest.outputs[0], total.inputs[1])
            else: links.new(nodes.new('ShaderNodeAmbientOcclusion').outputs['AO'], total.inputs[1])
            rest = total
        glow.inputs['Color'].default_value = (1, 0.5, 0.25, 1)
        raised = nodes.new('ShaderNodeMath')  # So that none lies below 0
        links.new(rest.outputs[0], raised.inputs[0])
        raised.inputs[1].default_value = many
        links.new(raised.outputs[0], glow.inputs['Strength'])
        links.new(glow.outputs[0], nodes['Material Output'].inputs[0])
        piped = numpy.frombuffer(exported().requests.getvalue(), 'u4')
        marked = [*flex.OPS].index('DEEP') in piped[11:11 + 4 * piped[2]:4] & flex.CODE
        x = (numpy.arange(SIZE * 16) + 0.5) / (SIZE * 8) - 1
        due = many + 1 + sum(numpy.sin(k / many * x) for k in range(1, many + 1)).reshape(SIZE, 16).mean(1)
        for preferences.device in ('OPTIX', 'VULKAN'):
            seen = render().mean(0) / (1, 0.5, 0.25)
            print('DEEP', many, preferences.device, marked, abs(seen - due[:, None]).max(), 'of', due.max(), flush=True)
            assert marked == (many == 45) and numpy.allclose(seen, due[:, None], atol=5e-3 * due.max()), ('deep', many,
                preferences.device)
    scene, bpy.context.window.scene, preferences.device = kept, kept, device
deep_sums()
# A scene's own program that doesn't compile is told with the compiler's words, by the render whose renderer sees its helper
# end or by the next one, while the built-in program draws on; of links to the add-on's files, so that no stop on the way
# leaves the add-on itself with the broken one
def told_own():
    global scene
    addon, shipped = os.path.dirname(flex.__file__), flex.BINARY
    links = tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.dirname(addon)))
    flex.BINARY = os.path.join(shutil.copytree(addon, os.path.join(links.name, 'links'), copy_function=os.link), 'renderer')
    kept, source = scene, os.path.join(os.path.dirname(flex.BINARY), 'native', 'renderer.cu')
    text, said, device = open(source).read(), '', preferences.device
    def written(what):  # As a file of its own, not into the one linked
        open(source + '.new', 'w').write(what)
        os.replace(source + '.new', source)
    scene, preferences.device = opened('own program fails'), 'OPTIX'
    scene.camera, scene.flex_samples = add(bpy.data.cameras.new('own program fails'), (0, 0, 3)), 256
    shape('own program fails', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    due = render()
    written('#error broken on purpose\n' + text)
    end = time.monotonic() + 60
    while 'broken on purpose' not in said and time.monotonic() < end:
        with Printed() as told: seen = render()
        said += told.text
    flex.BINARY, preferences.device, scene, bpy.context.window.scene = shipped, device, kept, kept
    links.cleanup()
    assert open(os.path.join(addon, 'native', 'renderer.cu')).read() == text, 'the add-on left as it was'
    print('OWN PROGRAM', said, flush=True)
    assert "a program of the scene's own doesn't compile" in said and 'broken on purpose' in said and numpy.allclose(
        seen, due, atol=1e-3), ('own program that fails', said)
told_own()
# A renderer keeps its native tier over new steps whose source of its programs stays the same, taking it again rather
# than adopting the cached PTX anew; it chooses anew where their source changed, never rendering with another's
# programs. With a native cache of its own on OptiX: an F12 anew renders the last's to rounding and stores no PTX; a
# kept engine's F12 after an edit of a material no ray meets renders the same to rounding, opening neither cached half
# (inotify's IN_OPEN on each); after an edit of the one seen, it chooses anew, rendering as an F12 anew does; and a
# scene of fewer rows to a kept engine renders as one anew, the programs it kept made no source of them
with tempfile.TemporaryDirectory() as natives:
    cache_was, os.environ['OPTIX_CACHE_PATH'], preferences.device = os.environ.get('OPTIX_CACHE_PATH'), natives, 'OPTIX'
    runtime, os.environ['XDG_RUNTIME_DIR'] = os.environ.get('XDG_RUNTIME_DIR'), natives  # No other scene's helper there
    scene = opened('natives', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('natives'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 64, False, False
    seen, unseen = plane('natives seen', 0, 0, 2), plane('natives unseen', 0, 0, 2)
    bpy.data.objects['natives unseen'].location.z = -1  # Under the floor, which hides it from every ray
    add(bpy.data.lights.new('natives', 'SUN'), (0, 0, 0)).data.energy = 3
    choices = lambda: sorted(name for name in os.listdir(natives) if name.endswith('.ptx'))
    close = lambda a, b: numpy.mean(numpy.abs(a - b) > 1e-3) < 0.005
    def stored(known):  # The helpers' PTX once one more than those known is stored, all their modules cached
        for _ in range(300):
            if len(names := choices()) > len(known) and all(os.path.exists(os.path.join(natives, name + '.modules'))
                for name in names): break
            time.sleep(1)
        return choices()
    first = render()
    chosen = stored([])
    written = os.stat(os.path.join(natives, chosen[0])).st_mtime_ns
    assert chosen and close(render(), first) and choices() == chosen and written == os.stat(
        os.path.join(natives, chosen[0])).st_mtime_ns, ('natives anew', chosen, choices())
    scene.render.use_persistent_data = True
    render()  # The engine kept
    libc, unseen.inputs['Base Color'].default_value = ctypes.CDLL(None, use_errno=True), (0.1, 0.2, 0.9, 1)
    watch = libc.inotify_init1(os.O_NONBLOCK)  # Its cached halves' opens, which only a tier adopted anew makes
    assert watch >= 0 and all(libc.inotify_add_watch(watch, os.path.join(natives, chosen[0] + suffix).encode(),
        0x20) >= 0 for suffix in ('', '.regen')), ('natives watched', ctypes.get_errno())  # IN_OPEN
    kept = render()
    opens = os.read(watch, 4096) if select.select([watch], [], [], 0)[0] else b''
    os.close(watch)
    assert close(kept, first) and choices() == chosen and not opens, ('natives kept', chosen, choices(), opens)
    seen.id_data.links.new(seen.id_data.nodes.new('ShaderNodeTexChecker').outputs['Color'], seen.inputs['Base Color'])
    altered = render()
    scene.render.use_persistent_data = False
    assert close(altered, render()) and len(stored(chosen)) > len(chosen), ('natives chosen anew', chosen, choices())
    scene.render.use_persistent_data = True
    render()  # Kept, its programs those of the scene's two materials
    bpy.data.objects.remove(bpy.data.objects['natives unseen'])
    fewer = render()
    scene.render.use_persistent_data = False
    assert close(fewer, render()), 'natives over fewer rows'
    preferences.device = device
    if runtime is None: del os.environ['XDG_RUNTIME_DIR']
    else: os.environ['XDG_RUNTIME_DIR'] = runtime
    if cache_was is None: del os.environ['OPTIX_CACHE_PATH']
    else: os.environ['OPTIX_CACHE_PATH'] = cache_was

# A renderer as a viewport's leaves its op set; as the add-on starts after an update, its stand-in is compiled into the
# cache, here an empty one, and the update noted, so that the next start has nothing to do
with tempfile.TemporaryDirectory() as cold, tempfile.TemporaryDirectory() as renewed:
    cache_was, os.environ['OPTIX_CACHE_PATH'], preferences.device = os.environ.get('OPTIX_CACHE_PATH'), cold, 'OPTIX'
    scene = opened('recent sets', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('recent sets'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise = 4, False
    plane('recent sets', 0, 0, 2)
    add(bpy.data.lights.new('recent sets', 'SUN'), (0, 0, 0)).data.energy = 3
    awaiting, flex.subprocess = flex.subprocess, types.SimpleNamespace(PIPE=subprocess.PIPE, DEVNULL=subprocess.DEVNULL,
        run=subprocess.run, Popen=lambda command, **options: subprocess.Popen(command[:-1], **options))  # Not headless
    render()
    kept = open(os.path.join(cold, 'flex-sets')).read().split('\n')
    def started():  # Seconds the add-on's start takes, and the cache's size after it
        start = time.monotonic()
        assert not subprocess.run((flex.BINARY, 'sets'), env={**os.environ, 'OPTIX_CACHE_PATH': renewed}).returncode
        return time.monotonic() - start, sum(entry.stat().st_size for entry in os.scandir(renewed))
    open(os.path.join(renewed, 'flex-sets'), 'w').write('\n'.join(('before', *kept[1:])))
    warmed, idle = started(), started()
    print('RECENT SETS', kept, warmed, idle, flush=True)
    assert len(kept) == 3 and open(os.path.join(renewed, 'flex-sets')).read().split('\n') == kept, 'recent sets'
    assert warmed[1] > 1 << 20 and idle[1] == warmed[1] and idle[0] < 1, ('recent sets compiled', warmed, idle)
    # Such a renderer takes that stand-in from the cache, where a hit sets an entry's time anew, compiling none
    def entries():  # OptiX's cache: each entry's key, of its PTX's length first, and time
        with contextlib.closing(sqlite3.connect(os.path.join(renewed, 'optix7cache.db'))) as cache:
            return dict(cache.execute('select key, timestamp from cache_info'))
    before, since = entries(), int(time.time())
    time.sleep(1.1)  # Times in whole seconds
    os.environ['OPTIX_CACHE_PATH'] = renewed
    render()
    after, flex.subprocess = entries(), awaiting
    for pid in subprocess.run(('pgrep', '-f', f'{cold}|{renewed}'), capture_output=True, text=True).stdout.split():
        os.kill(int(pid), 9)  # The helpers these renders left, of these directories' paths alone
    length = lambda key: key.split('-')[1]
    print('RECENT SET TAKEN', before, after, since, flush=True)
    assert len(before) == 1 and all(after.get(key, 0) > since for key in before) and [length(key) for key in after
        ].count(length(next(iter(before)))) == 1, ('recent set taken from the cache', before, after, since)
    preferences.device = device
    if cache_was is None: del os.environ['OPTIX_CACHE_PATH']
    else: os.environ['OPTIX_CACHE_PATH'] = cache_was

# A render as of Blender's window starts on the stand-in in an empty cache; ended before its scene's own module has
# compiled, it leaves that to a helper outliving it, one however many such renders follow, so that a later one, of the
# same mean, finds it in OptiX's cache
# Both compile beside each other for about as long: a module compiled as the render ends leaves nothing, but is in the
# cache, and another cache, its stand-in there already, as at the add-on's start, takes the row. The helper waits at
# the lock of its set meanwhile, so that it is there as the renders after it end, however slowly
def left_own():
    global scene
    device, was = preferences.device, {name: os.environ.get(name) for name in ('OPTIX_CACHE_PATH', 'XDG_RUNTIME_DIR')}
    preferences.device, scene = 'OPTIX', opened('own module', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('own module'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise = 4, False
    plane('own module', 0, 0, 2)
    add(bpy.data.lights.new('own module', 'SUN'), (0, 0, 0)).data.energy = 3
    awaiting, flex.subprocess = flex.subprocess, types.SimpleNamespace(PIPE=subprocess.PIPE, DEVNULL=subprocess.DEVNULL,
        run=subprocess.run, Popen=lambda command, **options: subprocess.Popen(command[:-1], **options))  # Not headless
    def ended():  # An F12, its renderer gone, which started its helper before
        image = render()
        gc.collect(), flex.renderers[-1][1].wait(60)
        return image
    helpers = lambda: subprocess.run(('pgrep', '-f', cold + '/flex-own'), capture_output=True, text=True).stdout.split()
    def warmed(sets):  # The stand-in of the last scene's op set compiled into the cache
        open(os.path.join(cold, 'flex-sets'), 'w').write('\n'.join(('before', *sets[1:])))
        subprocess.run((flex.BINARY, 'sets'), check=True)
    sets = []
    for turn in range(5):
        with tempfile.TemporaryDirectory() as cold, open(os.path.join(cold, 'flex-own.lock'), 'w') as lock:
            os.environ['OPTIX_CACHE_PATH'] = os.environ['XDG_RUNTIME_DIR'] = cold  # No other scene's helper there
            if sets: warmed(sets)
            fcntl.flock(lock, fcntl.LOCK_EX)
            first, left = ended(), helpers()
            if not left:
                sets = open(os.path.join(cold, 'flex-sets')).read().split('\n')
                warmed(sets)
                with contextlib.closing(sqlite3.connect(os.path.join(cold, 'optix7cache.db'))) as cache:
                    kept = [key for key, in cache.execute('select key from cache_info')]
                print('OWN MODULE compiled as its F12 ended', turn, kept, flush=True)
                assert len(kept) > 1, ('own module neither cached nor left', kept, os.listdir(cold))
                continue
            ended(), ended()
            for _ in range(600):  # The later ones' leave as they find it
                if len(later := helpers()) == 1: break
                time.sleep(0.1)
            assert len(left) == 1 and later == left, ('own module left', left, later, os.listdir(cold))
            fcntl.flock(lock, fcntl.LOCK_UN)
            for _ in range(300):
                if not helpers(): break
                time.sleep(1)
            flex.subprocess = awaiting
            assert os.path.exists(os.path.join(cold, 'flex-own.modules')), ('own module compiled', os.listdir(cold))
            assert numpy.allclose(first.mean((0, 1)), render().mean((0, 1)), rtol=0.01), 'own module'
            break
    else: assert False, ('own module compiled before each F12 ended', turn)
    flex.subprocess, preferences.device = awaiting, device
    for name, value in was.items():
        if value is None: del os.environ[name]
        else: os.environ[name] = value
left_own()

# A native helper holds none of its renderer's descriptors, which one outliving it would keep open, their readers
# waiting on it (Blender on its answers, a caller on Blender's output): each helper of a fresh cache, its renderer kept,
# reads /dev/null, writes /dev/null and logs to the cache's flex-helper.log, sharing no pipe, socket or memfd with it
# Looked at as it holds its set, by the lock beside its PTX, which it takes once it let go of what it was started with;
# and still there, its PTX stored, as it waits for the lock of the helpers' one GPU context, held here meanwhile
with tempfile.TemporaryDirectory() as natives, open(os.path.join(natives, 'flex-helper.lock'), 'w') as lock:
    runtime, os.environ['XDG_RUNTIME_DIR'] = os.environ.get('XDG_RUNTIME_DIR'), natives  # No other scene's helper there
    fcntl.flock(lock, fcntl.LOCK_EX)
    cache_was, os.environ['OPTIX_CACHE_PATH'], preferences.device = os.environ.get('OPTIX_CACHE_PATH'), natives, 'OPTIX'
    scene = opened('helper pipes', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('helper pipes'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 64, False, False
    scene.render.use_persistent_data = True  # Its helper compiling as its renderer lives
    plane('helper pipes', 0, 0, 2)
    add(bpy.data.lights.new('helper pipes', 'SUN'), (0, 0, 0)).data.energy = 3
    render()
    helpers = lambda: subprocess.run(('pgrep', '-f', natives), capture_output=True, text=True).stdout.split()
    def holding():  # Whether a helper holds its set
        sets = [open(os.path.join(natives, name)) for name in os.listdir(natives) if name.endswith('.ptx.lock')]
        held = [ctypes.CDLL(None).flock(taken.fileno(), fcntl.LOCK_SH | fcntl.LOCK_NB) for taken in sets]
        for taken in sets: taken.close()
        return any(held)
    for _ in range(6000):
        if holding() or not helpers(): break
        time.sleep(0.01)
    leads = [lead for pid in helpers()
        if len(lead := subprocess.run(['readlink'] + [f'/proc/{pid}/fd/{fd}' for fd in range(3)], capture_output=True,
        text=True).stdout.split()) == 3]  # Where each helper's stdin, stdout and stderr lead, its cache in its PTX's
    # path; none of one ended meanwhile
    links = lambda pid: set(subprocess.run(('sh', '-c', f'readlink /proc/{pid}/fd/*'), capture_output=True,
        text=True).stdout.split())
    parent = lambda pid: subprocess.run(('ps', '-o', 'ppid=', '-p', pid), capture_output=True, text=True).stdout.strip()
    shared = [links(pid) & {link for link in links(parent(pid)) if link.startswith(('pipe:', 'socket:', '/memfd:'))}
        for pid in helpers()]
    assert leads and all(lead == ['/dev/null', '/dev/null', os.path.join(natives, 'flex-helper.log')]
        for lead in leads) and not any(shared), ('helper pipes', leads, shared)
    fcntl.flock(lock, fcntl.LOCK_UN)
    for _ in range(300):  # Its PTX stored, the helper's work done before its cache goes
        if any(name.endswith('.ptx') for name in os.listdir(natives)) and not helpers(): break
        time.sleep(1)
    scene.render.use_persistent_data, preferences.device = False, device
    if runtime is None: del os.environ['XDG_RUNTIME_DIR']
    else: os.environ['XDG_RUNTIME_DIR'] = runtime
    if cache_was is None: del os.environ['OPTIX_CACHE_PATH']
    else: os.environ['OPTIX_CACHE_PATH'] = cache_was

# A native PTX stored without its modules in OptiX's cache, its helper killed between the two, or with another driver's,
# as after an update, whose entries OptiX keys by the driver, goes native by the second render however short the first:
# the first starts a helper, which outlives its renderer, compiles no source again and marks the modules cached for this
# driver; the second takes the PTX's module from OptiX's cache, where a hit sets an entry's time anew. A mark whose PTX
# is gone counts for nothing: its source is compiled again
with tempfile.TemporaryDirectory() as natives:
    cache_was, os.environ['OPTIX_CACHE_PATH'], preferences.device = os.environ.get('OPTIX_CACHE_PATH'), natives, 'OPTIX'
    runtime, os.environ['XDG_RUNTIME_DIR'] = os.environ.get('XDG_RUNTIME_DIR'), natives  # No other scene's helper there
    scene = opened('untranslated', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('untranslated'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 64, False, True
    plane('untranslated', 0, 0, 2)
    add(bpy.data.lights.new('untranslated', 'SUN'), (0, 0, 0)).data.energy = 3
    driver = open('/sys/module/nvidia/version').read()
    def helpless():  # The cache's helpers ended, of this directory's path alone, also one a render left for its waves
        for pid in subprocess.run(('pgrep', '-f', natives), capture_output=True, text=True).stdout.split():
            os.kill(int(pid), 9)
    def marked():  # Its mark once it names this driver, or after 280 s; the cache's helper then ended
        for _ in range(280):
            marks = [open(os.path.join(natives, name)).read() for name in os.listdir(natives)
                if name.endswith('.modules')]
            if marks == [driver] and any(name.endswith('.ptx') for name in os.listdir(natives)): break
            time.sleep(1)
        helpless()
        return marks
    def entries():  # OptiX's cache: each entry's key and time
        with contextlib.closing(sqlite3.connect(os.path.join(natives, 'optix7cache.db'))) as cache:
            return dict(cache.execute('select key, timestamp from cache_info'))
    render()
    assert marked() == [driver], 'native modules marked by their driver'
    ptx = next(os.path.join(natives, name) for name in os.listdir(natives) if name.endswith('.ptx'))
    for kept, mark in ((True, None), (True, '1.0'), (False, driver)):  # Its PTX kept or not, and its mark
        time.sleep(1)  # The render before ended, and with it the last that starts a helper
        helpless()
        written = os.stat(ptx).st_mtime_ns
        for name in os.listdir(natives):
            if name.startswith('optix7cache') or name.endswith('.modules') or not kept and name.endswith('.ptx'):
                os.remove(os.path.join(natives, name))
        if mark: open(ptx + '.modules', 'w').write(mark)
        render()
        marks = marked()
        assert marks == [driver] and (os.stat(ptx).st_mtime_ns == written) == kept, ('native modules left out', kept,
            mark, marks)
        before, since = entries(), int(time.time())
        time.sleep(1.1)  # Times in whole seconds
        render()
        after, own = entries(), f'ptx-{os.path.getsize(ptx)}-'
        assert any(key.startswith(own) and at > since for key, at in after.items() if key in before), (
            'native by the second render', kept, mark, before, after, since)
    # Another view of the scene takes that set from its second launch on: 7 samples load its module, in one of five
    # renders at least, as a busy machine may bring the scene's own too late; those of a render that takes no earlier
    # view's don't, and both see the same to rounding. The view rendered last does by its first answer
    time.sleep(1)
    helpless()
    scene.camera.location.x, scene.flex_samples, own = 0.1, 7, f'ptx-{os.path.getsize(ptx)}-'
    pictures, loaded, answers, answer = [], [], [], flex.Flex.answer
    flex.Flex.answer = lambda *given: (answer(*given), answers.append(entries()))[0]
    for anew, first in ((True, False), (False, False), (False, True)):
        if not anew: os.environ.pop('FLEX_NATIVE_ANEW', None)
        for _ in range(1 if anew else 5):
            since = int(time.time())
            time.sleep(1.1)
            answers.clear()
            picture = render()
            found = any(key.startswith(own) and at > since for key, at in answers[0 if first else -1].items())
            if found: break
        pictures.append(picture)
        loaded.append(found)
    os.environ['FLEX_NATIVE_ANEW'], flex.Flex.answer = '1', answer
    assert loaded == [False, True, True] and numpy.allclose(pictures[0], pictures[1:], atol=1e-4), ('native by views',
        loaded, float(numpy.abs(pictures[0] - numpy.array(pictures[1:])).max()))
    # Traced bidirectionally it has a set of its own, which compiles whole in a scene without a mix of shaders too
    scene.flex_light_paths, scene.flex_samples = True, 64
    render()
    for _ in range(280):
        if sum(name.endswith('.modules') for name in os.listdir(natives)) == 2: break
        time.sleep(1)
    helpless()
    halves = sorted(name[36:] for name in os.listdir(natives) if name.startswith('flex-native-bounded-'))
    assert halves.count('.ptx.modules') == 2 and '.ptx.failed' not in halves, (
        'bidirectional programs of its own', halves)
    # A scene with a coat or a sheen is drawn bidirectionally by the built-in programs alone, as its own stop with error
    # 700 (D173): three renders of one renderer under a lamp, any helper awaited, whole and alike but for noise. It
    # doesn't see a set left in the cache by an earlier version, nor its last view's note: making one means that stop.
    # Nor a scene stopped by its surface's bytes alone, as a mix of shaders with a specular tint, which none saw stop
    scene = opened('coated', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('coated'), (0, 0, 4))
    scene.flex_denoise, scene.flex_restir, scene.flex_light_paths = False, False, True
    add(bpy.data.lights.new('coated', 'POINT'), (0, 0, 2)).data.energy = 200
    for k, layers in enumerate(({'Coat Weight': 1, 'Coat Roughness': 0.1}, {'Sheen Weight': 1, 'Sheen Roughness': 0.4},
            {'Coat Weight': 0.7, 'Coat Tint': (0.5, 0.8, 1, 1), 'Sheen Weight': 0.5})):
        coated = shape(f'coated {k}', lambda bm: bmesh.ops.create_grid(bm, size=0.4), (k - 1, 0, 0))
        for name, value in layers.items(): coated.inputs[name].default_value = value
    owned = lambda: sorted(name for name in os.listdir(natives) if name.endswith('.modules'))
    before, drawn = owned(), []
    scene.render.use_persistent_data = True
    for scene.flex_samples in (16, 32, 48):  # More each time, as a view that has its samples launches none
        drawn.append(render())
        for _ in range(100):  # The helper's end, which it starts none for
            if subprocess.run(('pgrep', '-f', natives), capture_output=True).returncode: break
            time.sleep(1)
    scene.render.use_persistent_data = False
    means = [float(picture.mean()) for picture in drawn]
    assert owned() == before and numpy.isfinite(drawn).all() and min(means) > 0.01 and (
        numpy.ptp(means) < 0.05 * means[0]), ('coat and sheen by built-in programs, bidirectionally', owned(), means)
    # A scene of over 512 steps, whose set holds the programs its calls led to alone, keeps its set rendered again as it
    # was. Once more bounces, an object moved or a mask painted bring another program into sight, the third render notes
    # a set with it, and each shows what a render that takes no earlier view's choices does
    scene = opened('struck', (1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('struck'), (0, 0, 2))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir, scene.cycles.max_bounces = 64, False, False, 0
    def steep(name, x, z, size):  # A plane of a material of its own that takes some 200 steps
        bsdf = plane(name, x, 0, size)
        bpy.data.objects[name].location.z = z
        tree, last = bsdf.id_data, None
        place = tree.nodes.new('ShaderNodeTexCoord').outputs['Object']  # Not baked, as Generated is
        for k in range(24):
            noise, step = tree.nodes.new('ShaderNodeTexNoise'), tree.nodes.new('ShaderNodeMath')
            noise.inputs['Scale'].default_value, noise.inputs['Detail'].default_value = 1 + x + z + size + 0.3 * k, 0
            step.operation = 'MAXIMUM' if k % 2 else 'MULTIPLY'
            tree.links.new(place, noise.inputs['Vector']), tree.links.new(noise.outputs[0], step.inputs[0])
            if last: tree.links.new(last, step.inputs[1])
            last = step.outputs[0]
        tree.links.new(last, bsdf.inputs['Base Color'])
        return bsdf
    front, moved = steep('struck front', 0, 0, 2), 'struck far'
    steep('struck aside', 4.2, -0.1, 6), steep(moved, 30, -50, 0.5), steep('struck below', 0, -0.1, 1)
    plane('struck behind', 0, 0, 8)  # By whose light alone the plane aside is met, two bounces from the camera
    bpy.data.objects['struck behind'].location.z = 3
    mask = bpy.data.images.new('struck', 16, 16, alpha=True, float_buffer=True)
    mask.pixels.foreach_set([1.0] * 1024)
    texture = front.id_data.nodes.new('ShaderNodeTexImage')
    texture.image = mask
    front.id_data.links.new(texture.outputs['Alpha'], front.inputs['Alpha'])
    def noted():  # The set noted for the scene's last view once no helper compiles
        for _ in range(280):
            if not subprocess.run(('pgrep', '-f', natives), capture_output=True).stdout: break
            time.sleep(1)
        lines = [line.split() for line in open(os.path.join(natives, 'flex-native-views'))]
        return next((line[2] if len(line) > 2 else 'none' for line in lines if line[0].endswith('v')), None)
    def bounce(): scene.cycles.max_bounces = 12
    def move(): bpy.data.objects[moved].location = 0.3, 0, 0.5
    def paint():
        mask.pixels.foreach_set([1.0, 1.0, 1.0, 0.0] * 256)
        mask.update()
    told, wholes = [], []
    for change in (None, bounce, move, paint):
        if change: change()
        os.environ.pop('FLEX_NATIVE_ANEW', None)
        shown = [(render(), noted()) for _ in range(3)]
        os.environ['FLEX_NATIVE_ANEW'] = '1'
        wholes.append(whole := render())
        noted()  # Its helper ended
        told.append((change and change.__name__, [note for _, note in shown],
            [float(numpy.abs(picture - whole).max()) for picture, _ in shown]))
    last = [notes[-1] for _, notes, _ in told]
    seen = [float(numpy.abs(one - other).max()) for one, other in zip(wholes, wholes[1:])]  # What each change changed
    assert min(seen) > 0.01 and len({*told[0][1]}) == 1 and len({*last}) == 4 and 'none' not in last and max(
        max(apart) for *_, apart in told) < 1e-4, ('native programs struck', seen, told)
    # Paths launch a caster whose normal an image maps by tiles, its bidirectional program the whole view at once: after
    # 1,024 samples of two rows of tiles in the renderer kept, whose words a launch told of none would read, its own
    # program sees a pane under a flat map as flat glass, whose mirrored and passed shares of a white sky sum to 1
    # (Fresnel) in every pixel. No ray meets another light, so 1e-3 bounds the rounding of 256 sums, 256 / 2^24, alone
    scene = opened('mapped pane', (1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('mapped pane'), (0, 0, 2))
    scene.render.resolution_x = scene.render.resolution_y = 65  # The second row of tiles one pixel high
    scene.flex_denoise, scene.flex_restir, scene.flex_manifold = False, False, True
    glass = shape('mapped pane', lambda bm: bmesh.ops.create_grid(bm, size=1, calc_uvs=True), (0, 0, 0))
    glass.inputs['Base Color'].default_value = 1, 1, 1, 1
    glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0
    nodes, links = glass.id_data.nodes, glass.id_data.links
    links.new((flat := nodes.new('ShaderNodeNormalMap')).outputs['Normal'], glass.inputs['Normal'])
    links.new((texel := nodes.new('ShaderNodeTexImage')).outputs['Color'], flat.inputs['Color'])
    texel.image = bpy.data.images.new('mapped pane', 8, 8, float_buffer=True, is_data=True)
    texel.image.pixels.foreach_set((0.5, 0.5, 1, 1) * 64)
    assert max(int(row[1]) & (flex.CASTER | flex.MAPPED) for row in exported(manifold=1).shape[1]) == (
        flex.CASTER | flex.MAPPED), 'pane of a flat map a caster'
    sets = lambda: {name[:-8] for name in os.listdir(natives) if name.endswith('.ptx.modules')}
    known, seen = sets(), []
    for scene.flex_light_paths, scene.flex_samples in ((True, 16), (False, 1024), (True, 256)):
        since = int(time.time())
        time.sleep(1.1)  # Times in whole seconds
        seen.append(render(size=65))
        for _ in range(280 * (len(seen) == 1)):  # The first's helper awaited, which compiles the set
            if sets() - known: break
            time.sleep(1)
        helpless()
        if len(seen) == 1:
            (own,), _ = sets() - known, os.environ.pop('FLEX_NATIVE_ANEW')  # Taken from the second launch on
            scene.render.use_persistent_data = True
    scene.render.use_persistent_data, os.environ['FLEX_NATIVE_ANEW'] = False, '1'
    half = f"ptx-{os.path.getsize(os.path.join(natives, own + '.regen'))}-"
    loaded = any(key.startswith(half) and at > since for key, at in entries().items())
    for name, image in zip(('built-in bidirectional', 'paths', 'own bidirectional'), seen):
        print('MAPPED PANE', name, 'mean', image.mean(), 'least', image.min(), 'most', image.max(), 'share of pixels',
            'off', (abs(image - 1) > 1e-3).any(-1).mean(), *('loaded', loaded) * (name[:3] == 'own'), flush=True)
    assert loaded and all(numpy.allclose(image, 1, atol=1e-3) for image in seen), (
        'flat map on glass by its own bidirectional program', loaded, [float(image.mean()) for image in seen])
    preferences.device = device
    if runtime is None: del os.environ['XDG_RUNTIME_DIR']
    else: os.environ['XDG_RUNTIME_DIR'] = runtime
    if cache_was is None: del os.environ['OPTIX_CACHE_PATH']
    else: os.environ['OPTIX_CACHE_PATH'] = cache_was

# The OptiX denoiser on the fog scene: its F12 finite and its mean within 4 errors of the undenoised 16-sample frame's,
# the errors measured from a headless viewport's 4-sample increments, past the shift it was measured to make; then a
# viewport's draw, a camera nudge within the jump distance and a second draw, both finite
def denoised():  # The OptiX denoiser
    fog = bpy.data.scenes['interim fog']
    bpy.context.window.scene, preferences.device, fog.flex_samples, fog.flex_restir = fog, 'OPTIX', 64, False
    depsgraph = bpy.context.evaluated_depsgraph_get()
    offscreen = gpu.types.GPUOffScreen(SIZE, SIZE, format='RGBA32F')
    def drawn(engine, shifts):  # The engine's frames after a draw at each shift of the camera's view along x
        frames = []
        with offscreen.bind():
            gpu.matrix.load_matrix(Matrix.Identity(4))
            gpu.matrix.load_projection_matrix(Matrix.Translation((-1, -1, 0)) @ Matrix.Diagonal((2 / SIZE, 2 / SIZE,
                1, 1)))
            for shift in shifts:
                view = types.SimpleNamespace(region=types.SimpleNamespace(width=SIZE, height=SIZE),
                    region_data=types.SimpleNamespace(view_matrix=Matrix.Translation((-shift, 0, 0))
                    @ fog.camera.matrix_world.inverted(), window_matrix=fog.camera.calc_matrix_camera(depsgraph,
                    x=SIZE, y=SIZE), view_perspective='CAMERA'), space_data=types.SimpleNamespace(camera=fog.camera,
                    clip_end=1000))
                if not frames: engine.view_update(view, depsgraph)
                engine.view_draw(view, depsgraph)
                frames.append(numpy.array(gpu.state.active_framebuffer_get().read_color(0, 0, SIZE, SIZE, 4, 0,
                    'FLOAT').to_list())[..., :3])
        engine.requests.close()
        return frames
    fog.flex_denoise = False
    means = numpy.array([frame.reshape(-1, 3).mean(0) for frame in drawn(Viewport(), [0] * 9)])
    k = numpy.arange(2, len(means) + 1)[:, None]
    errors = numpy.std(k * means[1:] - (k - 1) * means[:-1], 0, ddof=1) / 2  # Of 16 samples, four times 4
    fog.flex_samples = 16
    plain = render(fog, SIZE)
    fog.flex_denoise = True
    smooth = render(fog, SIZE)
    shift = 0.00123  # The denoiser's shift of the mean, relative: the largest over four scenes its lamp moved by 1 mm
    gap = abs(smooth.reshape(-1, 3).mean(0) - plain.reshape(-1, 3).mean(0))
    assert numpy.isfinite(smooth).all() and (gap <= 4 * errors + shift * plain.reshape(-1, 3).mean(0)).all(), (
        'denoiser', gap, errors)
    fog.flex_samples = 64
    nudged = drawn(Viewport(), [0, 0.01 * fog.flex_jump_distance])
    assert all(numpy.isfinite(frame).all() and frame.max() > 0 for frame in nudged), 'denoised viewport'
    preferences.device = device
denoised()
# A viewport traces by the settings of its own panel, those of renders set otherwise, as an F12 by those of renders: the
# rows above and below have the viewport take renders' (module['quality'])
def previewed():
    kept, asked, ask = bpy.context.window.scene, [], flex.Flex.ask
    own = opened('previewed')
    own.camera = add(bpy.data.cameras.new('previewed'), (0, 0, 3), into=own)
    own.flex_samples, own.flex_paths, own.flex_restir, own.flex_light_paths = 2, 1, False, False
    own.flex_preview_samples, own.flex_preview_paths = 5, 3
    own.flex_preview_restir, own.flex_preview_light_paths = True, False
    def heard(self, width, height, chosen, most, configured, *view):
        asked.append((chosen[0], configured[4], configured[0]))
        return ask(self, width, height, chosen, most, configured, *view)
    taken, module['quality'], flex.Flex.ask = module['quality'], quality, heard
    for preferences.device in ('OPTIX', 'VULKAN'):
        view = Viewport()
        view.ask = types.MethodType(heard, view)
        view_of(view, bpy.context.evaluated_depsgraph_get(), camera=own.camera)
        seen, asked[:] = {*asked}, []
        render(own)
        drawn, asked[:] = {*asked}, []
        print('PREVIEWED', preferences.device, 'viewport', seen, view.count, 'render', drawn, flush=True)
        assert seen == {(5, 3, True)} and view.count == 5 and drawn == {(2, 1, False)}, ('viewport by its own settings',
            preferences.device, seen, view.count, drawn)
    module['quality'], flex.Flex.ask, preferences.device, bpy.context.window.scene = taken, ask, device, kept
previewed()

# The OptiX denoiser guided by the albedo and normal of each pixel's first hits: a checker's 4 samples denoised within
# 0.055 at its edges of 1024 undenoised, as its beauty and motion alone were not (0.059; guided 0.053)
bpy.context.window.scene = guided = new('guided', samples=1024, sky=(1, 1, 1))
bpy.ops.mesh.primitive_plane_add(size=2)
checker = bpy.data.materials.new('guided')
bpy.context.object.data.materials.append(checker)
pattern = checker.node_tree.nodes.new('ShaderNodeTexChecker')
pattern.inputs['Scale'].default_value = 6
checker.node_tree.links.new(pattern.outputs['Color'], checker.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
guided.collection.objects.link(guided_camera := bpy.data.objects.new('guided', bpy.data.cameras.new('guided')))
guided.camera, guided_camera.location.z, guided.flex_restir = guided_camera, 2.2, False
device, preferences.device = preferences.device, 'OPTIX'
reference = render(guided)
guided.flex_samples, guided.flex_denoise = 4, True
error = abs(render(guided) - reference)
edges = sum(abs(numpy.gradient(reference.mean(2), axis=axis)) for axis in (0, 1)) > 0.05
assert error[edges].mean() < 0.055, ('guided denoiser', error[edges].mean())
# DLSS Ray Reconstruction where it runs: the checker's viewport of 8 samples at each Upscale Mode finite, its mean
# within 10% of the undenoised one's (Ultra Performance traces 21 x 21: 5% off)
def upscaled(denoise, samples=8):  # The checker's viewport, denoised or not
    guided.flex_samples, guided.flex_denoise, engine = samples, denoise, Viewport()
    frame = view_of(engine, bpy.context.evaluated_depsgraph_get(), camera=guided_camera)
    engine.requests.close()
    return frame[..., :3]
if flex.dlss: print('NOT RUN: DLSS, which this build or driver lacks', flex.dlss, flush=True)
if flex.dlss == 0:
    offscreen = gpu.types.GPUOffScreen(SIZE, SIZE, format='RGBA32F')
    plain, guided.flex_preview_denoiser = upscaled(False), 'DLSS'
    for guided.flex_preview_denoising_upscale_quality in flex.UPSCALES:
        frame = upscaled(True)
        assert numpy.isfinite(frame).all() and abs(frame.mean() / plain.mean() - 1) < 0.1, \
            ('DLSS', guided.flex_preview_denoising_upscale_quality, frame.mean(), plain.mean())
    # With ReSTIR too, over 16 DLSS frames of a still view of 1-pixel stripes whose edges pass the pixels' centers,
    # each jitter step moving the samples across them: its reservoirs, shifted across each step, give DLSS's image
    # without ReSTIR, its mean within 10% and its stripes' contrast within 0.1
    guided.flex_preview_denoising_upscale_quality = 'NONE'
    guided_camera.data.type, guided_camera.data.ortho_scale = 'ORTHO', 2
    stripes = bpy.data.images.new('stripes', SIZE, 1, float_buffer=True)
    stripes.pixels.foreach_set(numpy.repeat(numpy.arange(SIZE) % 2, 4).astype('f'))
    reader = checker.node_tree.nodes.new('ShaderNodeTexImage')
    reader.image, reader.interpolation, reader.extension = stripes, 'Closest', 'REPEAT'
    shift = checker.node_tree.nodes.new('ShaderNodeMapping')  # By half a pixel: its edges at the centers
    shift.inputs['Location'].default_value[0] = 0.5 / SIZE
    checker.node_tree.links.new(checker.node_tree.nodes.new('ShaderNodeTexCoord').outputs['UV'], shift.inputs['Vector'])
    checker.node_tree.links.new(shift.outputs['Vector'], reader.inputs['Vector'])
    principled = checker.node_tree.nodes['Principled BSDF']
    checker.node_tree.links.new(reader.outputs['Color'], principled.inputs['Base Color'])
    seen = []
    for guided.flex_restir in (False, True):
        columns = upscaled(True, 64).mean(2)[SIZE // 4:3 * SIZE // 4].mean(0)
        seen.append((columns.mean(), abs(columns[1::2] - columns[::2]).mean() / columns.mean()))
    assert abs(seen[1][0] / seen[0][0] - 1) < 0.1 and abs(seen[1][1] - seen[0][1]) < 0.1, ('DLSS with ReSTIR', seen)
    guided.flex_preview_denoiser, guided.flex_restir = 'OPTIX', False
preferences.device = device

# The blue-noise tensor of a size, every random number's: built once and stored, so a render building it and one
# loading it are the same; each of its layers a permutation of the ranks; an image's mean, whole and over disjoint
# cells, that of many more samples within its noise, at 1, 4 and 16 samples
def blued():  # A sphere under the sky, through a lens out of focus: every draw, the camera's and lens's too
    shown, device, preferences.device = bpy.context.window.scene, preferences.device, 'OPTIX'
    scene = opened('blue noise')
    scene.camera = add(bpy.data.cameras.new('blue noise camera'), (0, 0, 0), into=scene)
    scene.camera.location, scene.camera.data.dof.use_dof = (0, -4, 0), True
    scene.camera.rotation_euler = (math.pi / 2, 0, 0)
    scene.camera.data.dof.focus_distance, scene.camera.data.dof.aperture_fstop = 2, 0.5
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=1)
    bm.to_mesh(data := bpy.data.meshes.new('blue noise'))
    scene.collection.objects.link(bpy.data.objects.new('blue noise', data))
    render = lambda: globals()['render'](scene)
    stored = os.path.join(flex.noises(), 'bluenoise-256x256x32.bin')
    if os.path.exists(stored): os.remove(stored)
    scene.flex_noise_size, scene.flex_samples = 256, 4
    built, made = render(), os.path.getmtime(stored)
    assert (render() == built).all() and os.path.getmtime(stored) == made, 'blue noise stored'
    ranks = numpy.fromfile(stored, numpy.uint16).reshape(32, -1, 2)  # Per layer and texel, its pair
    assert (numpy.sort(ranks, 1) == numpy.arange(1 << 16)[:, None]).all(), 'blue noise ranks'
    cpu = os.path.join(bpy.app.tempdir, 'bluenoise-256.bin')  # FlexKernels' CPU generation, bit for bit the GPU's
    subprocess.run((os.path.join(os.path.dirname(__file__), '..', 'build', 'bluenoise'), '256', cpu), check=True)
    assert open(cpu, 'rb').read() == open(stored, 'rb').read(), 'blue noise CPU'
    scene.flex_samples = 1024
    reference = render()
    for scene.flex_samples in (1, 4, 16):
        seen = render()
        for cells in (1, 4):  # The image's mean, and its 4 x 4 cells'
            shape = (cells, SIZE // cells, cells, SIZE // cells, 3)
            means, references = seen.reshape(shape).mean((1, 3)), reference.reshape(shape).mean((1, 3))
            spread = seen.reshape(shape).std((1, 3)) / (SIZE // cells)
            assert (abs(means - references) <= 6 * spread + 1e-4).all(), ('blue noise mean', scene.flex_samples,
                cells, abs(means - references).max())
    bpy.context.window.scene, preferences.device = shown, device
blued()

# Cycles' light paths, ReSTIR off, on OptiX and Vulkan. Inside a smooth sphere of albedo a emitting 1 inward, the camera
# at its center reads (1 - a^(n+2)) / (1 - a) for n bounces of the sphere's kind at most: the last one's light sample
# or the emission met past it the last term
def held(made, name, material, location, rotation=(0, 0, 0), make=lambda bm: bmesh.ops.create_grid(bm, size=1)):
    data, bm = bpy.data.meshes.new(name), bmesh.new()  # An object of the material in the scene, a square of side 2
    make(bm), bm.to_mesh(data), bm.free(), data.shade_smooth(), data.materials.append(material)
    made.collection.objects.link(ob := bpy.data.objects.new(name, data))
    ob.location, ob.rotation_euler = location, rotation
def inward(bm):  # A sphere of radius 1 facing in
    bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
def bounded(name, node):  # The black world's scene inside a sphere of the shader node, half reflecting, emitting 1
    made = new(name, 16, 1024, (0, 0, 0))
    material, shader = surfaced(name, node)
    shader.inputs['Color'].default_value, made.flex_restir = (0.5, 0.5, 0.5, 1), False
    if 'Roughness' in shader.inputs: shader.inputs['Roughness'].default_value = 0  # A mirror
    nodes, links = material.node_tree.nodes, material.node_tree.links
    glow, added = nodes.new('ShaderNodeEmission'), nodes.new('ShaderNodeAddShader')
    links.new(shader.outputs[0], added.inputs[0]), links.new(glow.outputs[0], added.inputs[1])
    links.new(added.outputs[0], nodes['Material Output'].inputs['Surface'])
    held(made, name, material, (0, 0, 0), make=inward)
    made.camera = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    made.collection.objects.link(made.camera)
    return made
furnaces = [(kind, bounded(f'{kind} bounces', node)) for kind, node in (('diffuse', 'ShaderNodeBsdfDiffuse'),
    ('glossy', 'ShaderNodeBsdfGlossy'))]
# Four Transparent BSDF sheets before an emitter: seen through them while 4 transparent bounces are allowed, not at 3.
def looking(name):  # The black world's scene, its orthographic camera looking down from height 1
    made = new(name, 16, 16, (0, 0, 0))
    made.camera = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    made.collection.objects.link(made.camera)
    made.camera.location.z, made.camera.data.type, made.camera.data.ortho_scale = 1, 'ORTHO', 0.5
    made.flex_restir = False
    return made
glow, emission = surfaced('ten', 'ShaderNodeEmission')
emission.inputs['Strength'].default_value = 10
sheets = looking('sheets')
for k in range(4): held(sheets, f'sheet {k}', surfaced(f'sheet {k}', 'ShaderNodeBsdfTransparent')[0], (0, 0, -k))
held(sheets, 'behind', glow, (0, 0, -4))
for preferences.device in ('OPTIX', 'VULKAN'):
    for kind, made in furnaces:
        for n, total in ((0, 16), (1, 16), (2, 16), (3, 1)):
            setattr(made.cycles, kind + '_bounces', n), setattr(made.cycles, 'max_bounces', total)
            m, read = min(n, total), render(made, 16).mean()
            assert abs(read / (2 - 0.5 ** (m + 1)) - 1) < 0.01, (f'{kind} bounces', preferences.device, n, total, read)
    for T, expected in ((4, 10), (3, 0)):
        sheets.cycles.transparent_max_bounces = T
        assert numpy.allclose(render(sheets, 16), expected, atol=0.01), ('transparent bounces', preferences.device, T)
preferences.device = 'OPTIX'
# The kinds the rows above leave: four Refraction BSDF sheets of index 1.0001 before the emitter, seen through while 3
# transmission bounces are allowed, not at 2 (Cycles: 9.96, 9.96, 0; Flex: 10, 10, 0 at 4, 3, 2; near 1 so Flex's
# dielectric export has negligible reflection while non-unity so both count transmission); an emitter seen through
# scattering fog, in-scattering gone at 0 volume bounces
panes, fogged = looking('panes'), looking('fogged')
clear, refracting = surfaced('clear', 'ShaderNodeBsdfRefraction')
refracting.inputs['Color'].default_value, refracting.inputs['Roughness'].default_value = (1, 1, 1, 1), 0
refracting.inputs['IOR'].default_value = 1.0001
for k in range(4): held(panes, f'pane {k}', clear, (0, 0, -k))
held(panes, 'behind', glow, (0, 0, -4))
fog = bpy.data.materials.new('fog')
fog.use_nodes = True
fog.node_tree.nodes.remove(fog.node_tree.nodes['Principled BSDF'])
scatter = fog.node_tree.nodes.new('ShaderNodeVolumeScatter')
fog.node_tree.links.new(scatter.outputs[0], fog.node_tree.nodes['Material Output'].inputs['Volume'])
held(fogged, 'fog', fog, (0, 0, -0.5), make=lambda bm: bmesh.ops.create_cube(bm, size=1))
held(fogged, 'behind', glow, (0, 0, -2), make=lambda bm: bmesh.ops.create_grid(bm, size=10))
for preferences.device in ('OPTIX', 'VULKAN'):
    for T, expected in ((4, 10), (3, 10), (2, 0)):
        panes.cycles.transmission_bounces = T
        assert numpy.allclose(render(panes, 16), expected, atol=0.01), ('transmission bounces', preferences.device, T)
    seen = {}
    for V in (0, 4):
        fogged.cycles.volume_bounces = V
        seen[V] = render(fogged, 16).mean()
    assert seen[4] > 1.02 * seen[0], ('volume bounces', preferences.device, seen)
preferences.device = 'OPTIX'
# Waves forced on a furnace of 1 diffuse bounce: each kept engine's F12 of the view after one from beside, settled once
# every sample runs in waves (regenerating, but for the ramp's single launches), its image bit for bit regeneration's
furnace = furnaces[0][1]
furnace.cycles.diffuse_bounces, furnace.cycles.max_bounces, furnace.flex_samples = 1, 16, 64
furnace.flex_denoise, furnace.flex_paths, view = False, 1, furnace.camera
beside = bpy.data.objects.new('beside', view.data)
beside.matrix_world = Matrix.Translation((0.25, 0, 0)) @ view.matrix_world
furnace.collection.objects.link(beside)
trace, waved_answers, settled_images = flex.Flex.answer, [], {}
def answered(self, *args, **named):  # Each answer's samples regenerated and waved, wave modules begun, and launches
    result = trace(self, *args, **named)
    waved_answers.append((self.regenerated, self.waved, self.wave_modules, result[0]))
    return result
flex.Flex.answer = answered
os.environ['FLEX_NATIVE_EXACT'] = '1'
for value, kind in (('8', 1), ('off', 0)):
    os.environ['FLEX_WAVE'] = value
    furnace.render.use_persistent_data = False
    furnace.render.use_persistent_data = True
    began, held, furnace.flex_samples = time.time(), 0, 1
    furnace.camera = beside
    render(furnace, 16)
    furnace.camera = view
    built, furnace.flex_samples = render(furnace, 16), 64
    for _ in range(60):
        held += any(mark.name.endswith('.ptx.modules') and mark.stat().st_mtime > began
            for mark in os.scandir(os.environ['OPTIX_CACHE_PATH']))
        furnace.camera = beside
        render(furnace, 16)
        furnace.camera, first = view, len(waved_answers)
        image = render(furnace, 16)
        alone = sum(answer[3] == 1 for answer in waved_answers[first:])
        told = waved_answers[-1]
        if told[kind] == 64 - (kind == 0) * alone and held > 2 and (kind != 1 or told[2] > 1) and numpy.array_equal(
                image, settled_images.get(value)):
            furnace.flex_samples, furnace.camera = 1, beside
            render(furnace, 16)
            furnace.camera = view
            one, furnace.flex_samples = render(furnace, 16), 64
            if not numpy.array_equal(one, built): break
        settled_images[value] = image
        if time.time() - began > 180:
            raise AssertionError(('waves under light paths settled', value, waved_answers[-1]))
        time.sleep(2)
    else:
        raise AssertionError(('waves under light paths settled', value, waved_answers[-1]))
for name in ('FLEX_WAVE', 'FLEX_NATIVE_EXACT'): os.environ.pop(name, None)
furnace.render.use_persistent_data, flex.Flex.answer = False, trace
waved, regenerated = settled_images['8'], settled_images['off']
assert numpy.array_equal(waved, regenerated) and abs(regenerated.mean() / (2 - 0.5 ** 2) - 1) < 0.01, (
    'waves under light paths', float(numpy.abs(waved - regenerated).max()), float(regenerated.mean()))

# A Curves object's strands piped each with its first point and point count, as bits, not flushed to 0 as denormals
# through floats, as Blender flushes them (since a40a890a8 stacked them with float64 columns): of 3 curves of 4 points,
# their roots' rows of first point, count, random number, 0, UV, 0, 0 and color
scene = opened('strand roots')
rooted = bpy.data.hair_curves.new('strand roots')
rooted.add_curves([4] * 3)
rooted.points.foreach_set('position', [c for k in range(3) for z in range(4) for c in (k * 0.1, 0, z * 0.1)])
add(rooted, (0, 0, 0))
expected = numpy.zeros((3, 12), 'f')
expected[:, 2] = numpy.random.default_rng(0).random(3, 'f')
expected.view('I')[:, :2] = ((0, 4), (4, 4), (8, 4))
assert expected.tobytes() in exported().requests.getvalue(), 'strand roots'

# An image edited in memory keeps its texels past an export in background mode, which frees the images' buffers: a
# second render reads it as the first did
scene = new('edited image', 16, 4)
scene.camera = add(bpy.data.cameras.new('edited image'), (0, 0, 1))
scene.camera.data.angle = math.pi / 2
altered = plane('edited', 0, size=4)
altered.inputs['Base Color'].default_value, altered.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
texel = altered.id_data.nodes.new('ShaderNodeTexImage')
texel.image = bpy.data.images.new('edited', 1, 1)
texel.image.pixels.foreach_set((0, 1, 0, 1))
altered.id_data.links.new(texel.outputs['Color'], altered.inputs['Emission Color'])
assert texel.image.is_dirty, 'edited image unsaved'
first, second = render(scene, 16), render(scene, 16)
assert numpy.allclose(first, second, rtol=1e-3) and first[..., 1].min() > 0.5 > first[..., 0].max(), (
    'F12 twice', first.mean((0, 1)), second.mean((0, 1)))

# Caustics switched on in a kept viewport, which pipes nothing, are drawn as by a viewport anew, bit for bit, on both
# backends: a lamp's through glass an image maps, past a card hidden from shadow rays, and in fog the sun's of a sky's
# picture, aimed at through glass a noise bumps; switched off again, as before
def switched_view(device):  # Off, on and off again in one kept viewport, on in another
    preferences.device, scene.flex_preview_manifold = device, False
    views = [view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())]
    for scene.flex_preview_manifold in (True, False):
        views.append(view_of(held, updated(bpy.context.evaluated_depsgraph_get(), scene, is_updated_transform=False)))
    scene.flex_preview_manifold = True
    return *views, view_of(Viewport(), bpy.context.evaluated_depsgraph_get())
device = preferences.device
for kind in ('mapped', 'bent'):
    scene = opened(f'switched {kind}', (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir = 4, False, False
    scene.camera = add(bpy.data.cameras.new(scene.name), (0, -1.3, 0.4), (1.25, 0, 0))
    shape(f'{scene.name} floor', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0))
    glass = shape(f'{scene.name} glass', lambda bm: bmesh.ops.create_grid(bm, size=1, calc_uvs=True), (0, 0, 0.6))
    glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0.05
    nodes, links = glass.id_data.nodes, glass.id_data.links
    links.new((bending := nodes.new('ShaderNodeNormalMap' if kind == 'mapped' else 'ShaderNodeBump')).outputs['Normal'],
        glass.inputs['Normal'])
    if kind == 'mapped':
        add(bpy.data.lights.new(scene.name, 'POINT'), (0.2, 0.1, 1.5)).data.energy = 50
        links.new((ripples := nodes.new('ShaderNodeTexImage')).outputs['Color'], bending.inputs['Color'])
        ripples.image = bpy.data.images.new(scene.name, 8, 8, float_buffer=True, is_data=True)
        ripples.image.pixels.foreach_set([c for k in range(64) for c in (0.5 + k % 3 / 50, 0.5 - k % 5 / 50, 1, 1)])
        shape(f'{scene.name} card', lambda bm: bmesh.ops.create_grid(bm, size=0.35), (0, 0.2, 0.2))
        bpy.data.objects[f'{scene.name} card'].visible_shadow = False
    else:
        links.new((noise := nodes.new('ShaderNodeTexNoise')).outputs['Fac'], bending.inputs['Height'])
        tree = scene.world.node_tree
        tree.links.new((sky := tree.nodes.new('ShaderNodeTexEnvironment')).outputs[0],
            tree.nodes['Background'].inputs[0])
        sky.image = bpy.data.images.new(scene.name, 64, 32, float_buffer=True)
        sky.image.pixels.foreach_set([c for k in range(2048) for c in (*(2000 if k == 1700 else 0.1,) * 3, 1)])
        shape(f'{scene.name} fog', lambda bm: bmesh.ops.create_cube(bm, size=8), (0, 0, 0))
        fog = bpy.data.materials[f'{scene.name} fog'].node_tree
        fog.links.new(fog.nodes.new('ShaderNodeVolumeScatter').outputs[0],
            fog.nodes['Material Output'].inputs['Volume'])
        fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
        fog.nodes['Volume Scatter'].inputs['Density'].default_value = 0.3
    for name in ('OPTIX', 'VULKAN'):
        off, on, again, anew = switched_view(name)
        told = [float(numpy.abs(a - b).max()) for a, b in ((on, anew), (again, off), (on, off))]
        print('SWITCHED', kind, name, *told, flush=True)
        assert told[:2] == [0, 0] and told[2] > 0.01, ('caustics switched in a view', kind, name, told)
preferences.device = device

# Caustics by specular manifold sampling of a lamp above a sheet of glass, on the floor under it, by 1 and by 4 starting
# guesses on both devices: of one mean, 4's noise between neighbouring pixels lower
scene = opened('guesses', (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('guesses'), (0, -1.3, 0.4), (1.25, 0, 0))
scene.camera.data.angle, scene.flex_manifold = 0.3, True
lamp = add(bpy.data.lights.new('guesses', 'POINT'), (0.2, 0.1, 1.5)).data
lamp.energy, lamp.shadow_soft_size = 50, 0.15
shape('guesses floor', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0))
sheet = shape('guesses sheet', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0.5))
sheet.inputs['Transmission Weight'].default_value, sheet.inputs['Roughness'].default_value = 1, 0.05
device = preferences.device
for preferences.device in ('OPTIX', 'VULKAN'):
    means, noises = [], []
    for scene.flex_manifold_guesses in (1, 4):
        pixels = render().mean(2)
        means.append(pixels.mean()), noises.append(numpy.diff(pixels).var())
    print('GUESSES', preferences.device, means, noises, flush=True)
    assert numpy.allclose(means[1], means[0], rtol=0.02) and 0 < noises[1] < noises[0] / 2, ('starting guesses',
        preferences.device, means, noises)
    means = []  # Mirrored by a negative scale, the sheet is the same sheet, its caustic the same
    for bpy.data.objects['guesses sheet'].scale.x in (-1, 1): means.append(render().mean())
    print('MIRRORED CAUSTIC', preferences.device, *means, flush=True)
    assert numpy.isclose(*means, rtol=0.02), ('mirrored caustic', preferences.device, means)
# Glass SMS can't follow, of a dispersion or a color by the ray's length or kind, casts none: on and off bit for bit
# alike; of a constant dispersion it casts
path = sheet.id_data.nodes.new('ShaderNodeLightPath')
sheet.inputs['Transmission Dispersion Scale'].default_value = 0.5
# No launch past the eighth (NATIVE_AFTER), from which on a scene's own programs may take over, equal to rounding alone
scene.flex_samples = 8
for preferences.device in ('OPTIX', 'VULKAN'):
    for output, name in ((None, ''), ('Ray Length', 'Transmission Dispersion Scale'), ('Is Diffuse Ray', 'Base Color')):
        link = output and sheet.id_data.links.new(path.outputs[output], sheet.inputs[name])
        scene.flex_manifold = False
        plain = render()
        scene.flex_manifold = True
        assert numpy.array_equal(render(), plain) == bool(link) and plain.max() > 0, ('glass casting',
            preferences.device, name)
        if link: sheet.id_data.links.remove(link)
# An object hidden from shadow rays blocks a caustic as it does a path, below the glass and above it: on and off of one
# mean, off's paths finding a larger lamp by chance, enough of them and none reused that 2 % is over 3.5 of its errors
scene.flex_restir, lamp.shadow_soft_size = False, 0.4
sheet.inputs['Transmission Dispersion Scale'].default_value = 0
shape('guesses card', lambda bm: bmesh.ops.create_grid(bm, size=0.35), (0, 0, 0)).inputs['Base Color'].default_value = (0, 0, 0, 1)
card = bpy.data.objects['guesses card']
card.visible_shadow = card.visible_camera = False
for preferences.device in ('OPTIX', 'VULKAN'):
    for card.location in ((0, 0.2, 0.2), (0.1, 0.1, 1)):
        means = []
        for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)): means.append(render().mean())
        assert numpy.isclose(*means, rtol=0.02), ('card past glass', preferences.device, card.location.z, means)
# So does a wall its material clears by Is Shadow Ray, and a pane of glass cleared so refracts the path under the sheet as
# it does without SMS, its light counted once
card.visible_shadow = True
tree = card.data.materials[0].node_tree
mixed, clear, path = [tree.nodes.new(f'ShaderNode{kind}') for kind in ('MixShader', 'BsdfTransparent', 'LightPath')]
tree.links.new(path.outputs['Is Shadow Ray'], mixed.inputs[0])
tree.links.new(clear.outputs[0], mixed.inputs[2])
tree.links.new(mixed.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
for kind in ('BsdfDiffuse', 'BsdfGlass'):
    shader = tree.nodes.new(f'ShaderNode{kind}')
    shader.inputs['Color'].default_value = (0, 0, 0, 1) if kind == 'BsdfDiffuse' else (1, 1, 1, 1)
    shader.inputs['Roughness'].default_value = 0
    tree.links.new(shader.outputs[0], mixed.inputs[1])
    card.location = 0, 0.2, 0.2
    for preferences.device in ('OPTIX', 'VULKAN'):
        means = []
        for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)): means.append(render().mean())
        assert numpy.isclose(*means, rtol=0.02), ('layer clear to shadow rays under glass', preferences.device, kind, means)
# Smoke hidden from shadow rays dims a caustic as it dims a path, below the glass
card.hide_render = True
smoke = shape('guesses smoke', lambda bm: bmesh.ops.create_cube(bm, size=0.3), (0, 0.2, 0.2)).id_data
smoke.nodes.remove(smoke.nodes['Principled BSDF'])
smoke.nodes.new('ShaderNodeVolumeAbsorption').inputs['Density'].default_value = 6
smoke.nodes['Volume Absorption'].inputs['Color'].default_value = (0, 0, 0, 1)
smoke.links.new(smoke.nodes['Volume Absorption'].outputs[0], smoke.nodes['Material Output'].inputs['Volume'])
box = bpy.data.objects['guesses smoke']
box.visible_shadow = box.visible_camera = False
for preferences.device in ('OPTIX', 'VULKAN'):
    means = []
    for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)): means.append(render().mean())
    print('SMOKE PAST GLASS', preferences.device, *means, flush=True)
    assert numpy.isclose(*means, rtol=0.02), ('smoke past glass', preferences.device, means)
# And above it, on the way from the glass to the lamp, a ball, which a path past the smoke's faces meets once, or a soft
# one's disk, which faces where the path left the glass, not the smoke
box.location = 0.1, 0.1, 1
for preferences.device in ('OPTIX', 'VULKAN'):
    for lamp.use_soft_falloff in (False, True):
        means = []
        for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)): means.append(render().mean())
        print('SMOKE ABOVE GLASS', preferences.device, lamp.use_soft_falloff, *means, flush=True)
        assert numpy.isclose(*means, rtol=0.02), ('smoke above glass', preferences.device, lamp.use_soft_falloff, means)
# So does glass whose normal an image maps, waves read cubically: on and off of one mean, at a sixteenth of the samples
# on's noise between neighbouring pixels lower; a view wider than a tile, whose tiles leave no pixel out, also beside a
# material that reads Ambient Occlusion, for which one built-in program holds both
box.hide_render = bpy.data.objects['guesses sheet'].hide_render = True
waved = shape('guesses waves', lambda bm: bmesh.ops.create_grid(bm, size=1, calc_uvs=True), (0, 0, 0.5))
waved.inputs['Transmission Weight'].default_value, waved.inputs['Roughness'].default_value = 1, 0.05
nodes, links = waved.id_data.nodes, waved.id_data.links
links.new((bent := nodes.new('ShaderNodeNormalMap')).outputs['Normal'], waved.inputs['Normal'])
links.new((read := nodes.new('ShaderNodeTexImage')).outputs['Color'], bent.inputs['Color'])
read.interpolation, read.image = 'Cubic', bpy.data.images.new('guesses waves', 64, 64, float_buffer=True, is_data=True)
y, x = numpy.mgrid[:64, :64] * math.pi / 32
slopes = numpy.stack((-0.1 * numpy.cos(2 * x + y), -0.1 * numpy.sin(2 * y - x), numpy.ones((64, 64))), 2)
slopes /= numpy.linalg.norm(slopes, axis=2, keepdims=True)
read.image.pixels.foreach_set(numpy.dstack((slopes / 2 + 0.5, numpy.ones((64, 64)))).astype('f').ravel())
read.image.update()
recess = shape('guesses recess', lambda bm: bmesh.ops.create_grid(bm, size=0.1), (0, 0, -5))  # Below the floor
recess.id_data.links.new(recess.id_data.nodes.new('ShaderNodeAmbientOcclusion').outputs['Color'],
    recess.inputs['Base Color'])
recess = bpy.data.objects['guesses recess']
recess.hide_render = True
scene.render.resolution_x = scene.render.resolution_y = 96
for preferences.device in ('OPTIX', 'VULKAN'):
    means, noises = [], []
    for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)):
        pixels = render(size=96).mean(2)
        means.append(pixels.mean()), noises.append(numpy.diff(pixels).var())
    print('MAPPED CAUSTIC', preferences.device, means, noises, flush=True)
    assert numpy.isclose(*means, rtol=0.02) and 0 < noises[1] < noises[0], ('caustic of a mapped normal',
        preferences.device, means, noises)
    recess.hide_render = False
    dimmed, recess.hide_render = render(size=96).mean(2), True
    apart = numpy.abs(dimmed - pixels).reshape(4, 24, 4, 24).mean((1, 3)).max() / means[1]
    print('MAPPED CAUSTIC beside occlusion', preferences.device, dimmed.mean(), apart, flush=True)
    assert numpy.isclose(dimmed.mean(), means[1], rtol=0.02) and apart < 0.1, ('a mapped normal beside occlusion',
        preferences.device, dimmed.mean(), means, apart)
scene.render.resolution_x = scene.render.resolution_y = SIZE
# Glass whose normal reads Is Shadow Ray exports and keeps its caustic, a path's; and 1.5 mm off the floor a bump's own
# slope is met, a tilt of 0.3 that turns the lamp's light, not the third of it that half a step gives there
less = nodes.new('ShaderNodeMath')
links.new(nodes.new('ShaderNodeLightPath').outputs['Is Shadow Ray'], less.inputs[1])
less.operation, less.inputs[0].default_value = 'SUBTRACT', 1
links.new(less.outputs[0], bent.inputs['Strength'])
tilted = shape('guesses tilt', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0.0015))
tilted.inputs['Transmission Weight'].default_value, tilted.inputs['Roughness'].default_value = 1, 0.05
place, apart, slope, bump = [tilted.id_data.nodes.new(f'ShaderNode{kind}')
    for kind in ('TexCoord', 'SeparateXYZ', 'Math', 'Bump')]
slope.operation, slope.inputs[1].default_value, bump.inputs['Distance'].default_value = 'MULTIPLY', 0.3, 1
bump.inputs['Strength'].default_value = 1
for output, input in ((place.outputs['Object'], apart.inputs[0]), (apart.outputs['X'], slope.inputs[0]),
        (slope.outputs[0], bump.inputs['Height']), (bump.outputs[0], tilted.inputs['Normal'])):
    tilted.id_data.links.new(output, input)
for shown, hid in (('waves', 'tilt'), ('tilt', 'waves')):
    bpy.data.objects['guesses ' + shown].hide_render, bpy.data.objects['guesses ' + hid].hide_render = False, True
    for preferences.device in ('OPTIX', 'VULKAN'):
        means = []
        for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 256)): means.append(render().mean())
        print('MAPPED CAUSTIC', shown, preferences.device, *means, flush=True)
        assert numpy.isclose(*means, rtol=0.02), ('caustic of a normal by ray kind, or near', shown,
            preferences.device, means)
links.remove(bent.inputs['Strength'].links[0])
bpy.data.objects['guesses tilt'].hide_render = True
# Under a fine relief a caustic's trials end before they find it again, and the paths that meet the lamp bring what is
# missing, or each of its caustics would count twice or half: of one mean with paths alone through waves of 16 turns and
# through 4608 facets, which wavefronts walk too, each path's way through the glass kept between their launches; so too
# past a sheet half clear between floor and glass, which a path passes straight, its way still counted from the floor
slopes = numpy.stack((-0.4 * numpy.cos(16 * x), -0.4 * numpy.sin(16 * y), numpy.ones((64, 64))), 2)
slopes /= numpy.linalg.norm(slopes, axis=2, keepdims=True)
read.image.pixels.foreach_set(numpy.dstack((slopes / 2 + 0.5, numpy.ones((64, 64)))).astype('f').ravel())
read.image.update()
def faceted(bm):
    bmesh.ops.create_grid(bm, x_segments=48, y_segments=48, size=1)
    for v in bm.verts: v.co.z = 0.01 * math.sin(41 * v.co.x + 17 * v.co.y) * math.cos(37 * v.co.y)
glass = shape('guesses facets', faceted, (0, 0, 0.5))
glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0.05
veil = shape('guesses veil', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0.25))
veil.inputs['Alpha'].default_value, veil.inputs['Specular IOR Level'].default_value = 0.5, 0
scene.render.use_persistent_data, flex.Flex.answer = True, counted
for shown, hid, veiled in (('waves', 'facets', False), ('facets', 'waves', False), ('facets', 'waves', True)):
    bpy.data.objects['guesses ' + shown].hide_render, bpy.data.objects['guesses ' + hid].hide_render = False, True
    bpy.data.objects['guesses veil'].hide_render = not veiled
    for preferences.device, wave in (('OPTIX', 'off'), ('OPTIX', '8'), ('VULKAN', 'off')):
        if wave == '8' and shown == 'waves': continue  # Launched by tiles, never waved
        means, os.environ['FLEX_WAVE'] = [], wave
        scene.render.use_persistent_data = False
        render()
        scene.render.use_persistent_data = True
        # Off, on, then off again in what was exported on
        for scene.flex_manifold, scene.flex_samples in ((False, 4096), (True, 1024), (False, 4096)):
            began = time.time()
            while True:  # Until the wave module it began walks the view, each time anew
                scene.camera.data.angle += 1e-5
                means.append(render().mean())
                if wave == 'off' or answers[-1][1] or time.time() - began > 180: break
                means.pop()
                time.sleep(2)
        print('CAPPED CAUSTIC', shown, veiled, preferences.device, wave, answers[-1][1], *means, flush=True)
        assert numpy.allclose(means, means[0], rtol=0.02) and (answers[-1][1] > 0) == (wave == '8'), (
            'caustic of a fine relief', shown, veiled, preferences.device, wave, answers[-1], means)
os.environ.pop('FLEX_WAVE')
scene.render.use_persistent_data, flex.Flex.answer = False, untapped
preferences.device = device

# An object hidden from a kind of ray is met by the others alone, on both devices, but in fog on Vulkan alone: a wall
# whose light a floor and fog lose,
# a card that a mirror and a pane look past. What stands behind it: a lamp's light by the Shadow switch, whatever the
# lamp's size; the sky by that switch on a matte floor, by the object's own Glossy on metal of any roughness, met and
# sampled alike, also at the last bounce. Suns of irradiance pi square to their rays light albedo a to a
hidden = 'visible_diffuse', 'visible_glossy', 'visible_transmission', 'visible_volume_scatter'
def staged(name, tilt=None, sky=0, samples=256):
    global scene
    scene = opened(name, (sky,) * 3)
    scene.flex_samples, scene.flex_denoise = samples, False
    scene.camera = add(bpy.data.cameras.new(name), (0, 0, 1))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 0.1
    if tilt is not None:
        sun = add(bpy.data.lights.new(name, 'SUN'), (0, 0, 9), (0, tilt, 0)).data
        sun.energy, sun.angle = math.pi, 0
def sheet_of(name, size, at, turned=(0, 0, 0), kind='BsdfDiffuse', socket='Surface', **values):
    tree = shape(name, lambda bm: bmesh.ops.create_grid(bm, size=size / 2) if socket == 'Surface'
        else bmesh.ops.create_cube(bm, size=size), at, turned).id_data
    tree.nodes.remove(tree.nodes['Principled BSDF'])
    node = tree.nodes.new('ShaderNode' + kind)
    for key, value in values.items(): node.inputs[key].default_value = value
    tree.links.new(node.outputs[0], tree.nodes['Material Output'].inputs[socket])
    return next(ob for ob in scene.objects if ob.type == 'MESH' and ob.active_material.node_tree == tree)  # Not a camera
    # of that name
gray = lambda albedo: (albedo,) * 3 + (1,)
def told(what, due, within=0.01, devices=('OPTIX', 'VULKAN')):  # Of both devices, each named by the one that drew
    for preferences.device in devices:
        seen = render().mean()
        assert module['device']() == preferences.device, ('another device drew', module['device']())
        print('HIDDEN KINDS', module['device'](), what, seen, due, flush=True)
        assert abs(seen - due) < within * max(due, 0.4), ('hidden kinds', module['device'](), what, seen, due)
def shown(ob, *kinds, shadow=True):  # Hidden from the kinds alone
    for kind in hidden: setattr(ob, kind, kind not in kinds)
    ob.visible_shadow = shadow
staged('kinds floor', 0.6)
sheet_of('kinds floor', 20, (0, 0, 0), Color=gray(0.8))
wall = sheet_of('kinds wall', 4, (-0.3, 0, 0), (0, math.pi / 2, 0), Color=gray(0.8))
shown(wall, 'visible_diffuse')
told('floor beside a wall', 0.8 * math.cos(0.6))
staged('kinds fog', 0.6, samples=1024)
sheet_of('kinds fog', 0.5, (0, 0, 0), kind='VolumeScatter', socket='Volume', Density=2, Color=gray(1))
wall = sheet_of('kinds fog wall', 4, (-0.3, 0, 0), (0, math.pi / 2, 0), Color=gray(0.8))
wall.hide_render, preferences.device = True, 'OPTIX'
alone, wall.hide_render = render().mean(), False
beside = render().mean()  # The wall seen by all
assert beside > alone + 0.02, ('hidden kinds', 'fog, the wall seen', beside, alone)
shown(wall, 'visible_volume_scatter')
told('fog beside a wall', alone, 0.02)
wall.hide_render = True  # Nor is fog under a clear sheet within it, whose back its rays would meet, nor between two
sheet = sheet_of('kinds fog sheet', 4, (0, 0, 0.5), kind='BsdfGlass', Roughness=0, IOR=1.5)
shown(sheet, *hidden, shadow=False)
sheet.visible_camera = False
told('fog under a clear sheet', alone, 0.02)
sheet = sheet_of('kinds fog other sheet', 4, (0, 0, -0.5), (math.pi, 0, 0), kind='BsdfGlass', Roughness=0, IOR=1.5)
shown(sheet, *hidden, shadow=False)
sheet.visible_camera = False
told('fog between two clear sheets facing away', alone, 0.02)
for name, side, kind, own, values in (('mirror', 1, 'BsdfAnisotropic', 'visible_glossy', {}), ('pane', -1, 'BsdfRefraction',
        'visible_transmission', {'IOR': 1.0001})):  # The cards lit from below, their shadows past what is looked at
    staged('kinds ' + name, 3 * math.pi / 4)
    scene.camera.location.z, scene.camera.rotation_euler.x = side, (1 - side) * math.pi / 2
    sheet_of(f'kinds {name}', 0.12, (0, 0, 0), kind=kind, Roughness=0, Color=gray(1), **values)
    near = sheet_of(f'kinds {name} near', 1, (0, 0, 3), Color=gray(0.8))
    sheet_of(f'kinds {name} far', 4, (0, 0, 5), Color=gray(0.4))
    told(name + ', all seen', 0.8 * math.cos(math.pi / 4))
    shown(near, own)
    told(name + ', the near card hidden', 0.4 * math.cos(math.pi / 4))
staged('kinds sky', sky=1, samples=1024)
floor = sheet_of('kinds sky floor', 0.12, (0, 0, 0), Color=gray(0.8))
roof = sheet_of('kinds roof', 400, (0, 0, 3), Color=gray(0))
for scene.cycles.max_bounces in (0, 12):  # Its light sample alone, then its rays too
    for shadow, due in ((True, 0), (False, 0.8)):
        shown(roof, 'visible_diffuse', shadow=shadow)
        told(f'matte floor, Shadow {shadow}, {scene.cycles.max_bounces} bounces', due)
floor.hide_render = True
for roughness in (0, 0.05, 0.5):
    metal = sheet_of(f'kinds metal {roughness}', 0.12, (0, 0, 0), kind='BsdfAnisotropic', Roughness=roughness, Color=gray(1))
    for scene.cycles.max_bounces in (0, 12):
        roof.hide_render, preferences.device = True, 'OPTIX'
        alone, roof.hide_render = render().mean(), False
        shown(roof, 'visible_glossy')
        told(f'metal {roughness}, {scene.cycles.max_bounces} bounces', alone)
        shown(roof, shadow=False)
        told(f'metal {roughness}, the roof seen but shadowless, {scene.cycles.max_bounces} bounces', 0)
    metal.hide_render = True
staged('kinds lamp', samples=1024)
sheet_of('kinds lamp floor', 0.12, (0, 0, 0), Color=gray(0.8))
card = sheet_of('kinds card', 1, (0, 0, 1.5), Color=gray(0))
lamp = add(bpy.data.lights.new('kinds lamp', 'POINT'), (0, 0, 3)).data
lamp.energy = 4 * math.pi ** 2 * 9
for lamp.shadow_soft_size in (0, 0.02, 0.2):
    for shadow, due in ((True, 0), (False, 0.8)):
        shown(card, 'visible_diffuse', shadow=shadow)
        told(f'lamp of radius {lamp.shadow_soft_size:.2f}, Shadow {shadow}', due)
# A glowing panel hidden from other kinds of rays lights a floor as one seen by all, its light sample alone and with its
# rays; hidden from diffuse ones not at all
staged('kinds panel', samples=1024)
sheet_of('kinds panel floor', 0.12, (0, 0, 0), Color=gray(0.8))
panel = sheet_of('kinds panel', 1, (0, 0, 1.5), kind='Emission', Color=gray(1), Strength=5)
for scene.cycles.max_bounces in (0, 12):
    shown(panel)
    preferences.device = 'OPTIX'
    alone = render().mean()
    assert abs(alone - 0.4933) < 0.01, ('hidden kinds', 'panel', alone)  # 5 * 0.8 by its form factor of 0.12332
    shown(panel, *hidden[1:])
    told(f'panel hidden from all but diffuse rays, {scene.cycles.max_bounces} bounces', alone)
    shown(panel, 'visible_diffuse')
    told(f'panel hidden from diffuse rays, {scene.cycles.max_bounces} bounces', 0)
# A rough metal ball in a black box that the camera and shadow rays pass: each ray it reflects ends at the box, so that
# the sky, sampled by its map, brings none, but all once the box is hidden from glossy rays too. A lamp outside lights it
# past the box, under a sky of one color not sampled, whose program leaves out what hidden objects need: as with it, for
# an object elsewhere hidden from a kind of ray
staged('kinds veil', samples=1024)
ball = sheet_of('kinds veil ball', 0.12, (0, 0, 0), kind='BsdfAnisotropic', Roughness=0.3, Color=gray(1))
ball.data = bpy.data.meshes.new('kinds veil ball')
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=0.2)
bm.to_mesh(ball.data)
ball.data.materials.append(bpy.data.materials['kinds veil ball'])
box = shape('kinds veil box', lambda bm: bmesh.ops.create_cube(bm, size=4), (0, 0, 0))
box.inputs['Base Color'].default_value, box.inputs['Specular IOR Level'].default_value = gray(0), 0
box = bpy.data.objects['kinds veil box']
box.visible_camera = False
picture = scene.world.node_tree.nodes.new('ShaderNodeTexEnvironment')
picture.image = bpy.data.images.new('kinds veil', 8, 4, float_buffer=True)
picture.image.pixels.foreach_set([c for k in range(32) for c in (*(0.5 + k % 5 / 4,) * 3, 1)])
sky = scene.world.node_tree.links.new(picture.outputs['Color'], scene.world.node_tree.nodes['Background'].inputs[0])
marked = lambda: [*flex.OPS].index('VEILED') in (lambda piped: piped[11:11 + 4 * piped[2]:4] & flex.CODE)(
    numpy.frombuffer(exported().requests.getvalue(), 'u4'))
far = sheet_of('kinds veil far', 1, (50, 0, 0), Color=gray(0))
shown(far, 'visible_glossy')
for scene.flex_restir in (False, True):
    shown(box, shadow=False)
    far.hide_render = far.hide_viewport = True
    assert marked(), 'a sampled sky past a box without a shadow'
    told(f'metal ball in a box, sky sampled, ReSTIR {scene.flex_restir}', 0, 1e-6)
    box.hide_render, preferences.device = True, 'OPTIX'
    alone, box.hide_render = render().mean(), False
    shown(box, 'visible_glossy', shadow=False)
    assert marked() and alone > 0.3, ('metal ball under the sky', alone)
    told(f'metal ball in a box hidden from glossy rays, ReSTIR {scene.flex_restir}', alone)
scene.world.node_tree.links.remove(sky)
lamp = add(bpy.data.lights.new('kinds veil', 'POINT'), (0, 0, 3)).data
lamp.energy = 4 * math.pi ** 2 * 9
shown(box, shadow=False)
for scene.flex_restir in (False, True):
    for preferences.device in ('OPTIX', 'VULKAN'):
        far.hide_render = far.hide_viewport = False
        assert marked(), 'an object hidden from glossy rays'
        due, far.hide_render, far.hide_viewport = render().mean(), True, True
        assert not marked() and due > 0.1, ('a sky of one color past a box without a shadow', due)
        told(f'metal ball in a box, a lamp outside, ReSTIR {scene.flex_restir}', due, devices=(preferences.device,))
scene.flex_restir = False
# Two panes at one place, each passing half, pass a quarter, with an object elsewhere hidden from a kind of ray
staged('kinds panes', 0)
sheet_of('kinds panes floor', 0.12, (0, 0, 0), Color=gray(0.8))
for k in (0, 1): sheet_of(f'kinds pane {k}', 1, (0, 0, 1.5), kind='BsdfTransparent', Color=gray(0.5))
shown(sheet_of('kinds elsewhere', 1, (50, 0, 0), Color=gray(0.8)), 'visible_glossy')
told('two panes at one place', 0.2)
# A black roof hidden from diffuse and shadow rays leaves a floor the sky though it bears the name of an object seen by
# all: that one local and first, the roof linked
staged('kinds names', sky=1, samples=1024)
sheet_of('kinds names floor', 0.12, (0, 0, 0), Color=gray(0.8))
roof, path = sheet_of('kinds namesake', 400, (0, 0, 3), Color=gray(0)), bpy.app.tempdir + 'namesake.blend'
shown(roof, 'visible_diffuse', shadow=False)
bpy.data.libraries.write(path, {roof})
bpy.data.batch_remove((roof, roof.data, bpy.data.materials['kinds namesake']))
local = sheet_of('kinds namesake', 1, (50, 0, 0), Color=gray(0.8))
with bpy.data.libraries.load(path, link=True) as (_, linked): linked.objects = ['kinds namesake']
scene.collection.objects.link(linked.objects[0])
assert linked.objects[0].name == local.name, 'one name'
told('under a roof that bears another name', 0.8)
preferences.device = device

# A white bumped plane under a sun 3 degrees over the horizon gives back the light it receives, no more: ripples of slopes
# up to 0.6 light a small white card facing the plane by all the plane sends up, pi of the sun's light on it, so that the
# card reads 1; path traced and bidirectionally, on both devices, also in a frame where another material's value alone
# changed, whose export takes the plane's row from the last frame's; of a white metal of roughness 0.3 too, by 64
# times the pixels for its noise: 1 by the light's conservation as a mean over where the card stands above the ripples,
# whose mirrored light it reads by up to 1.4 % more or less; matte itself, as a rough card reads light by its angle
def low_sun(metal):
    global scene
    shown, kept = scene, bpy.context.window.scene
    scene = opened('low sun', (0, 0, 0))
    scene.flex_samples, scene.flex_denoise, scene.cycles.max_bounces = 1024, False, 2
    if metal: scene.render.resolution_x = scene.render.resolution_y = 8 * SIZE
    scene.camera = add(bpy.data.cameras.new('low sun'), (0, 0, 0.5), (math.pi, 0, 0))
    scene.camera.data.angle = 0.02
    sun = add(bpy.data.lights.new('low sun', 'SUN'), (0, 0, 9), (0, math.radians(87), 0)).data
    sun.energy, sun.angle = math.pi / math.sin(math.radians(3)), 0
    for name, size, height in (('low sun plane', 400, 0), ('low sun card', 0.02, 1)):
        tree = shape(name, lambda bm: bmesh.ops.create_grid(bm, size=size / 2), (0, 0, height)).id_data
        white = tree.nodes.new('ShaderNodeBsdfAnisotropic' if metal and not height else 'ShaderNodeBsdfDiffuse')
        white.inputs['Color'].default_value = 1, 1, 1, 1
        white.inputs['Roughness'].default_value = 0.3 * (metal and not height)
        tree.links.new(white.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
        if height: continue
        place, apart, bump = (tree.nodes.new(f'ShaderNode{kind}') for kind in ('NewGeometry', 'SeparateXYZ', 'Bump'))
        scaled, wave = (tree.nodes.new('ShaderNodeMath') for _ in range(2))
        scaled.operation, scaled.inputs[1].default_value, wave.operation = 'MULTIPLY', 20, 'SINE'
        bump.inputs['Strength'].default_value, bump.inputs['Distance'].default_value = 1, 0.03
        for output, input in ((place.outputs['Position'], apart.inputs[0]), (apart.outputs['X'], scaled.inputs[0]),
                (scaled.outputs[0], wave.inputs[0]), (wave.outputs[0], bump.inputs['Height']),
                (bump.outputs[0], white.inputs['Normal'])): tree.links.new(output, input)
    other = shape('low sun other', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, -5)).inputs['Roughness']
    for scene.frame_end in (1, 2):  # Below the plane, unseen
        other.default_value = scene.frame_end / 4
        other.keyframe_insert('default_value', frame=scene.frame_end)
    read, was, fell = [], module['Flex'].answer, set()  # Why any was path traced where asked bidirectionally
    module['Flex'].answer = lambda self, *args: (fell.update(self.fallen), was(self, *args))[1]
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.flex_light_paths in (False, True):
            bpy.ops.render.render(animation=True, scene=scene.name)
            for frame in (1, 2):
                seen = numpy.array(bpy.data.images.load(scene.render.frame_path(frame=frame)).pixels).reshape(-1, 4)
                read.append((module['device'](), scene.flex_light_paths, frame, float(seen[:, :3].mean())))
                print('LOW SUN', 'metal' if metal else 'matte', *read[-1], 'due 1', flush=True)
    # The metal by the scene's own programs, which the frames above may end before, against the built-in ones, by paths
    # and bidirectionally: alike within 0.003, over four errors of their difference, but not bit for bit, as where the
    # built-in ones drew both, the scene's own not loaded in time; what both read wrong isn't seen
    if metal:
        preferences.device, anew, own, alike, marks = 'OPTIX', os.environ.pop('FLEX_NATIVE_ANEW'), [], [], lambda: max((
            mark.stat().st_mtime for mark in os.scandir(os.environ['OPTIX_CACHE_PATH'])
            if mark.name.endswith('.ptx.modules')), default=0)  # When a set's modules were last cached or taken up
        for scene.flex_light_paths in (False, True):
            for scene.flex_samples in (16, 1024):
                for _ in range(140 if scene.flex_samples == 16 else 1):  # The first until it takes its own program up
                    since = time.time()
                    image, taken = render(size=8 * SIZE).mean(-1, 'd'), marks() > since
                    if taken: break
                    time.sleep(1)
            own.append((taken, image))
        places = {name: os.environ.get(name) for name in ('OPTIX_CACHE_PATH', 'XDG_RUNTIME_DIR')}
        with tempfile.TemporaryDirectory() as bare, open(os.path.join(bare, 'flex-helper.lock'), 'w') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)  # Which every helper there waits for: the built-in programs alone, as
            # OptiX compiled them before
            had, has = (sqlite3.connect(os.path.join(place, 'optix7cache.db')) for place in (places['OPTIX_CACHE_PATH'],
                bare))
            had.backup(has), had.close(), has.close()
            os.environ.update(dict.fromkeys(places, bare))
            for scene.flex_light_paths, (taken, image) in zip((False, True), own):
                off = image - (built := render(size=8 * SIZE).mean(-1, 'd'))
                alike.append((bool(taken and not marks() and off.any()), float(off.mean()), float(off.std()
                    / off.size ** 0.5)))
                print('LOW SUN own', 'bidirectional' if scene.flex_light_paths else 'paths', image.mean(), 'built-in',
                    built.mean(), 'each by its own, off, +-', *alike[-1], flush=True)
            subprocess.run(('pkill', '-9', '-f', bare))
        os.environ['FLEX_NATIVE_ANEW'] = anew
        for name, place in places.items():
            if place is None: del os.environ[name]
            else: os.environ[name] = place
    module['Flex'].answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
    assert not fell and all(abs(seen - 1) < 0.02 for *_, seen in read), ('low sun',
        metal, fell, read)
    assert not metal or all(taken and error < 0.0007 and abs(off) < 0.003 for taken, off, error in alike), (
        'low sun by its own programs', alike)
for metal in (False, True): low_sun(metal)

# A lamp of 1 degree of spread, whose light a flat mirror throws on a floor, where light paths alone find it, caustics
# off: all its watts, so that the picture's mean is 1, each pixel as the lamp's straight light from where the mirror
# shows it, path traced, but for noise of 1.2, where light paths started over the half-sphere, of which one in 13,000
# carries light, leave 16
def narrow_lamp():
    global scene
    shown, kept, turn, side = scene, bpy.context.window.scene, math.radians(20), 0.1
    scene = opened('narrow lamp', (0, 0, 0))
    scene.flex_denoise, scene.flex_restir, scene.flex_manifold, scene.cycles.max_bounces = False, False, False, 2
    floor = shape('narrow floor', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    floor.inputs['Base Color'].default_value, floor.inputs['Specular IOR Level'].default_value = (1, 1, 1, 1), 0
    metal = shape('narrow mirror', lambda bm: bmesh.ops.create_grid(bm, size=0.1), (0, 0, 2), (0, -turn / 2, 0))
    metal.inputs['Base Color'].default_value = (1, 1, 1, 1)
    metal.inputs['Metallic'].default_value, metal.inputs['Roughness'].default_value = 1, 0
    scene.camera = add(bpy.data.cameras.new('narrow lamp'), (2 * math.tan(turn), 0, 1))
    scene.camera.data.angle = 2 * math.atan(side / 2)
    lamp = add(bpy.data.lights.new('narrow lamp', 'AREA'), (0, 0, 0))
    lamp.data.shape, lamp.data.size, lamp.data.size_y, lamp.data.spread = 'RECTANGLE', 0.02, 0.01, math.radians(1)
    lamp.data.energy = math.pi * side ** 2
    was, fell = module['Flex'].answer, set()  # Why any was path traced where asked bidirectionally
    module['Flex'].answer = lambda self, *args: (fell.update(self.fallen), was(self, *args))[1]
    read = []
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.flex_light_paths, scene.flex_samples, lamp.location, lamp.rotation_euler in ((False, 256, (
                -math.sin(turn), 0, 2 + math.cos(turn)), (0, -turn, 0)), (True, 64, (0, 0, 1), (math.pi, 0, 0))):
            bpy.data.objects['narrow mirror'].hide_render = not scene.flex_light_paths
            seen = render()
            if not scene.flex_light_paths: due = seen
        read.append((preferences.device, float(due.mean()), float(seen.mean()), float((seen - due).std())))
        print('NARROW LAMP', *read[-1], flush=True)
    module['Flex'].answer, preferences.device, scene, bpy.context.window.scene = was, device, shown, kept
    assert not fell and all(max(abs(due - 1), abs(seen - 1)) < 0.02 and off < 3 for _, due, seen, off in read), (
        'narrow lamp', fell, read)
narrow_lamp()

# What an animation changes of a lamp's shadow, of an object's hiding and color and of a material's pass index, which
# Blender reports as a change of shading alone, reaches an engine kept from the frame before: all anew, and an object's
# color beside a material's value as its info, before the steps
scene = opened('kept looks')
scene.camera = add(bpy.data.cameras.new('kept looks'), (0, 0, 3))
lamp = add(bpy.data.lights.new('kept looks', 'SUN'), (0, 0, 2)).data
tinted = shape('looks floor', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
told, info = tinted.id_data, tinted.id_data.nodes.new('ShaderNodeObjectInfo')
told.links.new(info.outputs['Color'], tinted.inputs['Base Color'])
told.links.new(info.outputs['Material Index'], tinted.inputs['Roughness'])
floor, material = bpy.data.objects['looks floor'], bpy.data.materials['looks floor']
kept = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
kept.start = lambda *given: Viewport.engine.start(kept, *given)
def piped(*ids, moved=False):  # What the kept engine pipes once Blender reports the ids, changed in shading alone, or
    # the first moved
    bpy.context.view_layer.update()
    graph = updated(bpy.context.evaluated_depsgraph_get(), ids[0], is_updated_transform=moved)
    graph.updates += [types.SimpleNamespace(id=id, is_updated_geometry=False, is_updated_transform=False) for id in
        ids[1:]]
    kept.requests = io.BytesIO()
    kept.start(graph, True)
    return kept.requests.getvalue()
kept.start(bpy.context.evaluated_depsgraph_get(), True)
for changed, name, value in ((lamp, 'use_shadow', False), (material, 'pass_index', 3), (floor, 'hide_render', True),
        (floor, 'hide_render', False)):
    setattr(changed, name, value)
    sent = piped(changed)
    assert sent[:4] == struct.pack('<I', flex.SCENE), ('kept looks', name, value, sent[:4])
floor.color, tinted.inputs['IOR'].default_value = (0.25, 0.5, 0.75, 1), 1.7
sent = piped(floor, material)
assert sent[:4] == struct.pack('<I', flex.UPDATE) and struct.pack('<5f', *floor.color, 0) in sent, 'kept color'
assert piped(material)[:4] == struct.pack('<I', flex.STEPS), 'kept color as last piped'
# A mesh without triangles, whose number is the next one's, isn't named as it moves: it took the next object with it
bare = add(bpy.data.meshes.new('looks bare'), (0, 0, 0))
piped(bare)
bare.location.z = 5
assert piped(bare, moved=True) == struct.pack('<3I', flex.UPDATE, 0, 0), 'kept bare'

# An area lamp scaled spreads its watts over its new area, a radiance its program holds: its rows, then the steps, while
# one that moved or turned alone pipes its rows; as the exporter itself pipes the steps, by a start of their own
scene = opened('kept area')
scene.camera = add(bpy.data.cameras.new('kept area'), (0, 0, 3))
panel = add(bpy.data.lights.new('kept area', 'AREA'), (0, 0, 2))
kept = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
kept.start = lambda *given: Viewport.engine.start(kept, *given)
kept.start(bpy.context.evaluated_depsgraph_get(), True)
for name, value, due in (('location', (1, 0, 2), False), ('rotation_euler', (0.3, 0.2, 0.1), False),
        ('scale', (2, 1, 1), True), ('scale', (1, 1, 1), True)):
    setattr(panel, name, value)
    bpy.context.view_layer.update()
    kept.requests, stepped = io.BytesIO(), []
    kept.start = lambda *given: (stepped.append(kept.requests.tell()), Viewport.engine.start(kept, *given))[1]
    kept.start(updated(bpy.context.evaluated_depsgraph_get(), panel), True)
    sent = kept.requests.getvalue()
    assert sent[:4] == struct.pack('<I', flex.UPDATE) and [sent[at:at + 4] for at in stepped[1:]] == due * [
        struct.pack('<I', flex.STEPS)], ('kept area', name, value, stepped)

# A final render of an engine kept, as an animation's next frame, lights by an area lamp scaled and a spot turned since
# as one anew does: the steps their programs need follow their rows in an export of its own
scene = opened('kept lamps')
shape('kept lamps', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('kept lamps'), (0, 0, 4))
scene.flex_samples, scene.flex_denoise, scene.flex_restir, scene.render.use_persistent_data = 64, False, False, True
panel, spot = (add(bpy.data.lights.new(f'kept {kind}', kind), (x, 0, 1)) for kind, x in (('AREA', -0.5), ('SPOT', 0.5)))
panel.data.energy, panel.data.size, spot.data.energy, spot.data.shadow_soft_size = 10, 0.3, 40, 0.1
for preferences.device in ('OPTIX', 'VULKAN'):
    panel.scale, spot.rotation_euler, scene.render.use_persistent_data = (1, 1, 1), (0, 0, 0), True
    before, panel.scale = render(), (4, 1, 1)
    scaled, spot.rotation_euler = render(), (0, 0.7, 0)
    turned = render()
    scene.render.use_persistent_data = False
    anew = render()
    print('KEPT LAMPS', preferences.device, *(x.mean() for x in (before, scaled, turned, anew)), flush=True)
    assert numpy.allclose(turned, anew, atol=1e-3) and min(abs(before - scaled).mean(), abs(scaled - turned).mean()
        ) > 0.01, ('kept lamps', preferences.device)
preferences.device = device

# A kept engine reads a ramp's table from its node as Blender evaluated it last, not from the copy its material's row
# was made of, which Blender has freed: each of 24 edits pipes the ramp's colors
scene = opened('kept ramp')
scene.camera = add(bpy.data.cameras.new('kept ramp'), (0, 0, 3))
tree = shape('kept ramp', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0)).id_data
ramp, waves = tree.nodes.new('ShaderNodeValToRGB'), tree.nodes.new('ShaderNodeTexNoise')
tree.links.new(waves.outputs[0], ramp.inputs[0])
tree.links.new(ramp.outputs[0], tree.nodes['Principled BSDF'].inputs['Base Color'])
kept = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
kept.start = lambda *given: Viewport.engine.start(kept, *given)
kept.start(bpy.context.evaluated_depsgraph_get(), True)
missed = []
for k in range(24):
    ramp.color_ramp.elements[1].color = end = (k / 24, 1 - k / 24, 0.5, 1)
    update = edited(bpy.data.materials['kept ramp'])
    kept.requests = io.BytesIO()
    kept.start(update, True)
    if struct.pack('<4f', *end) not in kept.requests.getvalue(): missed.append(k)
assert not missed, ('kept ramp', missed)

# A normal map set to another UV map, whose tangents its triangles carry, and the world taken off, of which Blender
# reports the scene alone, pipe a kept engine's scene anew
scene = opened('kept maps')
scene.camera = add(bpy.data.cameras.new('kept maps'), (0, 0, 3))
mapped = shape('kept maps', lambda bm: bmesh.ops.create_grid(bm, size=1, calc_uvs=True), (0, 0, 0))
turned = bpy.data.meshes['kept maps'].uv_layers.new(name='turned')
first = bpy.data.meshes['kept maps'].uv_layers[0]
turned.uv.foreach_set('vector', [c for corner in first.uv for c in (corner.vector.y, -corner.vector.x)])
bump = mapped.id_data.nodes.new('ShaderNodeNormalMap')
bump.inputs['Color'].default_value, bump.uv_map = (0.7, 0.5, 1, 1), first.name
mapped.id_data.links.new(bump.outputs[0], mapped.inputs['Normal'])
kept = types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0)
kept.start = lambda *given: Viewport.engine.start(kept, *given)
kept.start(bpy.context.evaluated_depsgraph_get(), True)
bump.uv_map = 'turned'
for name, changed in (('tangents', bpy.data.materials['kept maps']), ('world', scene)):
    if name == 'world': scene.world = None
    bpy.context.view_layer.update()
    kept.requests = io.BytesIO()
    kept.start(updated(bpy.context.evaluated_depsgraph_get(), changed, is_updated_transform=False), True)
    assert kept.requests.getvalue()[:4] == struct.pack('<I', flex.SCENE), ('kept maps', name)

# A kept viewport traces light paths from its world's image as one anew, but for the order its sums are added in, once a
# material's value changed, which leaves the world as it was, on both backends
scene = opened('kept sky light')
scene.camera = add(bpy.data.cameras.new('kept sky light'), (0, 0, 3))
picture = scene.world.node_tree.nodes.new('ShaderNodeTexEnvironment')
picture.image = bpy.data.images.new('kept sky light', 8, 4, float_buffer=True)
picture.image.pixels.foreach_set([c for k in range(32) for c in (k % 5, k % 3, k % 7, 1)])
scene.world.node_tree.links.new(picture.outputs['Color'], scene.world.node_tree.nodes['Background'].inputs[0])
ground = shape('kept sky light', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0)).inputs['Base Color']
shape('kept sky roof', lambda bm: bmesh.ops.create_cube(bm, size=1), (0.7, 0, 1))
scene.flex_samples, scene.flex_denoise, scene.flex_restir, scene.flex_light_paths = 4, False, False, True
device = preferences.device
for preferences.device in ('VULKAN', 'OPTIX'):
    ground.default_value = (0.8, 0.8, 0.8, 1)
    view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get())
    ground.default_value = (0.2, 0.5, 0.8, 1)
    shown = view_of(held, edited(bpy.data.materials['kept sky light']))
    anew = view_of(Viewport(), bpy.context.evaluated_depsgraph_get())
    diff = numpy.abs(shown - anew)
    at = numpy.unravel_index(int(diff.argmax()), diff.shape)
    ulps = numpy.spacing(numpy.maximum(numpy.abs(shown), numpy.abs(anew)).astype('f'))
    print('KEPT SKY LIGHT', preferences.device, float(diff[at]), float(diff.mean()), 'at', at, 'vals',
        float(shown[at]), float(anew[at]), 'ulp', float(ulps[at]), flush=True)
    # Threads add a pixel's 4 samples and some 28 splats, none below 0, in no fixed order: (32 - 1) ULPs apart at most
    same = numpy.all(diff <= 31 * ulps) and float(diff.mean()) < 1e-6
    assert not held.fallen and same, ('kept sky light', preferences.device, float(diff[at]), float(shown[at]),
        float(anew[at]))
preferences.device = device

# Each view layer of a render has its own picture: the first of two sees a floor glowing by 1, the second one a nearer one
# glowing by 3, where both pictures went into the first
scene = opened('apart', (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('apart'), (0, 0, 4))
other, out = scene.view_layers.new('apart second'), scene.render.image_settings
for name, z, glow in ('apart floor', 0, 1), ('apart nearer', 1, 3):
    bsdf = shape(name, lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, z))
    bsdf.inputs['Base Color'].default_value, bsdf.inputs['Emission Strength'].default_value = (0, 0, 0, 1), glow
    bsdf.inputs['Emission Color'].default_value, bsdf.inputs['Specular IOR Level'].default_value = (1, 1, 1, 1), 0
    held, ob = bpy.data.collections.new(name), bpy.data.objects[name]
    scene.collection.children.link(held), held.objects.link(ob), scene.collection.objects.unlink(ob)
    for layer in scene.view_layers: layer.layer_collection.children[name].exclude = (layer == other) != (z == 1)
out.media_type, scene.render.filepath = 'MULTI_LAYER_IMAGE', bpy.app.tempdir + 'apart.exr'
out.exr_codec, out.color_depth, out.use_exr_interleave = 'NONE', '32', True
bpy.ops.render.render(write_still=True)
data, at, header = open(scene.render.filepath, 'rb').read(), 8, {}  # Its channels' names, then its rows, uncompressed
text = lambda: data[at:data.index(b'\0', at)].decode()
while data[at]:
    name = text()
    at += len(name) + 1
    at += len(text()) + 1
    size, = struct.unpack_from('<i', data, at)
    header[name], at = data[at + 4:at + 4 + size], at + 4 + size
names = [part.decode() for part in header['channels'][:-1].split(b'\0') if part.isascii() and b'.' in part]
left, top, right, bottom = struct.unpack('<4i', header['dataWindow'])
width, height = right - left + 1, bottom - top + 1
rows = numpy.frombuffer(data, 'u1', offset=at + 1 + 8 * height).reshape(height, 8 + 4 * width * len(names))[:, 8:]
means = rows.copy().view('<f4').reshape(height, len(names), width).mean((0, 2))
seen = [means[names.index(layer.name + '.Combined.R')] for layer in scene.view_layers]
print('LAYERS APART', *seen, flush=True)
assert numpy.allclose(seen, (1, 3), 1e-3), ('layers apart', seen)

# Code compiled for a scene without rough glass or metal leaves out what they alone need: a material marks ROUGH_GLASS
# where it transmits, is rough and bends light by an IOR other than 1, or is brushed metal, METAL where it is metal, by
# values or links; smooth glass, a cutout, whose uncovered share passes smooth, a Transparent, whose IOR is 1, and matte
# ones, brushed too, mark neither. An edit bringing the first or taking the last away pipes the scene anew, whose
# program is then another, one between two such values its steps alone
scene = opened('lobe marks', (0, 0, 0))
scene.camera = add(bpy.data.cameras.new('lobe marks'), (0, 0, 2))
sheet = plane('lobe marks', 0, 0, 2)
sheet.inputs['IOR'].default_value = 1.45  # Which bends light, as the planes' 1 does not
def lobes(**values):  # The marks the scene pipes with the sheet's inputs of those values, a socket given linked
    was, links = {name: sheet.inputs[name].default_value for name in values}, []
    for name, value in values.items():
        if isinstance(value, bpy.types.NodeSocket): links.append(sheet.id_data.links.new(value, sheet.inputs[name]))
        else: sheet.inputs[name].default_value = value
    piped = numpy.frombuffer(exported().requests.getvalue(), 'u4')
    for link in links: sheet.id_data.links.remove(link)
    for name, value in was.items(): sheet.inputs[name].default_value = value
    codes = piped[11:11 + 4 * piped[2]:4] & flex.CODE
    return [name for name in ('ROUGH_GLASS', 'METAL') if [*flex.OPS].index(name) in codes]
picture = sheet.id_data.nodes.new('ShaderNodeTexImage')
picture.image = bpy.data.images.new('lobe marks', 2, 2, alpha=True)
picture.image.pixels.foreach_set((1, 1, 1, 0.5) * 4)
grey, alpha = picture.outputs
seen = {'matte': lobes() == [], 'smooth glass': lobes(**{'Transmission Weight': 1, 'Roughness': 0}) == [],
    'cutout': lobes(Alpha=0.5) == lobes(Alpha=alpha) == [], 'glass': lobes(**{'Transmission Weight': 1}) == lobes(
        **{'Transmission Weight': grey}) == lobes(**{'Transmission Weight': 1, 'Roughness': grey}) == ['ROUGH_GLASS'],
    'cut glass': lobes(**{'Transmission Weight': 0.5, 'Alpha': 0.5}) == ['ROUGH_GLASS'],
    'unbent glass': lobes(**{'Transmission Weight': 1, 'IOR': 1}) == [],
    'metal': lobes(Metallic=0.5) == lobes(Metallic=grey) == lobes(Metallic=1, Roughness=0, Anisotropic=0.5) == ['METAL'],
    'brushed metal': lobes(Metallic=1, Anisotropic=0.5) == lobes(Metallic=grey, Anisotropic=grey) == ['ROUGH_GLASS',
        'METAL'], 'brushed plastic': lobes(Anisotropic=0.5) == []}
nodes, links = sheet.id_data.nodes, sheet.id_data.links  # Rough glass as one closure of a mix
glass, mix = nodes.new('ShaderNodeBsdfGlass'), nodes.new('ShaderNodeMixShader')
links.new(sheet.outputs[0], mix.inputs[1]), links.new(glass.outputs[0], mix.inputs[2])
glass.inputs['Roughness'].default_value = 0.3
links.new(mix.outputs[0], nodes['Material Output'].inputs['Surface'])
seen['rough closure'] = lobes() == ['ROUGH_GLASS']
clear, glossy = nodes.new('ShaderNodeBsdfTransparent'), nodes.new('ShaderNodeBsdfAnisotropic')  # A Transparent as one,
glossy.inputs['Roughness'].default_value = 0.3  # of IOR 1, beside a rough one, by a factor given or linked
links.new(glossy.outputs[0], mix.inputs[1]), links.new(clear.outputs[0], mix.inputs[2])
seen['clear closure'] = lobes() == ['METAL']
faded = links.new(alpha, mix.inputs[0])
seen['clear closure by a texture'] = lobes() == ['METAL']
links.remove(faded), links.new(glass.outputs[0], mix.inputs[1])
seen['rough glass beside a clear closure'] = lobes() == ['ROUGH_GLASS']
links.new(sheet.outputs[0], nodes['Material Output'].inputs['Surface'])
exporter, material = exported(), bpy.data.materials['lobe marks']
exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
for name, value, anew in (('Transmission Weight', 0.5, True), ('Transmission Weight', 0.7, False),
        ('Roughness', 0, True), ('Roughness', 0.4, True), ('Transmission Weight', 0, True), ('Metallic', 0.5, True), ('Metallic', 0.7, False),
        ('Metallic', 0, True)):
    exporter.requests, sheet.inputs[name].default_value = io.BytesIO(), value
    Viewport.engine.start(exporter, updated(bpy.context.evaluated_depsgraph_get(), material, is_updated_transform=False,
        is_updated_shading=True))
    seen[name, value] = (struct.unpack('<I', exporter.requests.getvalue()[:4])[0] != flex.STEPS) == anew
print('LOBE MARKS', seen, flush=True)
assert all(seen.values()), ('lobe marks', seen)

# A white translucent sheet whose plane cuts a lamp of radius 0.5, 1 along it and centered 0.1 over it, passes up the
# light of the lamp's part under it: the lamp's radiance L = P / (4 pi^2 r^2) over pi times the integral of the cosine
# over that part's directions, by quadrature, a sphere's cone and that of soft falloff's disk facing the point; by light
# sampling alone and beside bounces, on both backends: the samples under the sheet, lifted to the center's side, read 0
scene = opened('cut lamp', (0, 0, 0))
scene.camera, scene.flex_restir = add(bpy.data.cameras.new('cut lamp'), (0, 0, 3)), False
scene.camera.data.angle = 0.02
tree = shape('cut lamp', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 0)).id_data
passing = tree.nodes.new('ShaderNodeBsdfTranslucent')
passing.inputs['Color'].default_value = (1, 1, 1, 1)
tree.links.new(passing.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
lamp = add(bpy.data.lights.new('cut lamp', 'POINT'), (1, 0, 0.1)).data
lamp.energy, lamp.shadow_soft_size = 100, 0.5
device = preferences.device
for lamp.use_soft_falloff, edge in ((False, math.sqrt(1 - 0.25 / 1.01)), (True, math.sqrt(1.01 / 1.26))):
    c, phi = numpy.meshgrid(*((numpy.arange(1000) + 0.5) / 1000 * k for k in (1 - edge, 2 * math.pi)))
    c = 1 - c
    z = (0.1 * c + numpy.sqrt(1 - c * c) * numpy.cos(phi)) / math.sqrt(1.01)  # Of the directions about the center's
    due = 100 / math.pi ** 2 / math.pi * numpy.maximum(-z, 0).mean() * 2 * math.pi * (1 - edge)
    for preferences.device in ('OPTIX', 'VULKAN'):
        for scene.cycles.max_bounces in (0, 1):
            seen = render().mean()
            print('CUT LAMP', preferences.device, lamp.use_soft_falloff, scene.cycles.max_bounces, seen, due,
                flush=True)
            assert numpy.isclose(seen, due, rtol=0.02), ('cut lamp', preferences.device, lamp.use_soft_falloff,
                scene.cycles.max_bounces, seen, due)
preferences.device = device

# A camera of negative scale, its own or its parent's, mirrors what it sees, as in Cycles. Its picture is to the bit
# that of the camera whose up points the other way, one not mirrored, read from the other end: four lights of their own
# strength over a lit floor, seen aslant through a shifted lens of three turned blades, in parallel and through
# panoramas of other heights up than down, as rendered, denoised, reusing a moving view's samples and in a viewport
def mirrored_cameras():
    global scene
    scene = opened('mirrored', (0.05, 0.05, 0.05))
    scene.flex_samples, scene.flex_denoise, scene.flex_restir, scene.flex_light_paths = 8, False, False, False
    device, plain = preferences.device, scene.render.filepath
    shape('mirrored floor', lambda bm: bmesh.ops.create_grid(bm, size=5), (0, 0, 0))
    for k, (x, y) in enumerate(((-0.6, 0.6), (0.6, 0.6), (-0.6, -0.6), (0.6, -0.6))):
        light = shape(f'mirrored {k}', lambda bm: bmesh.ops.create_grid(bm, size=0.3), (x, y, 0.2))
        light.inputs['Emission Color'].default_value, light.inputs['Emission Strength'].default_value = (1,) * 4, 2 ** k
    camera = scene.camera = add(bpy.data.cameras.new('mirrored'), (0.3, 0.2, 3), (0.1, 0.15, 0.4))
    parent, data = bpy.data.objects.new('mirrored parent', None), camera.data
    scene.collection.objects.link(parent)
    camera.parent = parent

    def picture(view=False, frames=0):
        if view: return view_of(Viewport(), bpy.context.evaluated_depsgraph_get(), camera=camera)[..., :3]
        if not frames: return render()
        bpy.ops.render.render(animation=True, scene=scene.name)
        return numpy.array(bpy.data.images.load(scene.render.frame_path(frame=frames)).pixels).reshape(SIZE, SIZE, 4)[
            ..., :3]
    def compare(case, scales=((-1, 1, 1),), above=1, **asked):  # The mirrored's and its counterpart's pictures
        for scale in scales:
            camera.scale, parent.scale = scale, (above, 1, 1)
            seen = picture(**asked)  # A statement of its own: a tuple's values stand before its first target is set
            camera.scale.y, data.shift_y, data.dof.aperture_rotation = -scale[1], -data.shift_y, \
                -data.dof.aperture_rotation
            heights = data.latitude_min, data.latitude_max
            data.latitude_min, data.latitude_max = -heights[1], -heights[0]
            due = picture(**asked)[::-1]
            # Samples add to the picture in the order they come: one camera drawn twice may differ in its last bits, by
            # up to 2e-6 here, and so may the mirrored one's
            twice = float(abs(picture(**asked)[::-1] - due).max()) if case == 'bidirectional' else 0
            data.shift_y, data.dof.aperture_rotation = -data.shift_y, -data.dof.aperture_rotation
            data.latitude_min, data.latitude_max = heights
            off = float(abs(seen - due).max())
            print('MIRRORED', preferences.device, case, scale, above, seen.mean(), due.mean(), off, twice, flush=True)
            assert due.max() > 0.5 and twice < 1e-5 and off <= 1e-5, ('mirrored', preferences.device,
                case, scale, above, off, twice)
        return seen

    data.angle, data.shift_x, data.shift_y = 1.2, 0.05, 0.1
    dof = data.dof
    dof.aperture_fstop, dof.aperture_blades, dof.aperture_rotation, dof.focus_distance = 0.1, 3, 0.4, 2
    for preferences.device in ('OPTIX', 'VULKAN'):
        # First of all the camera as it is, its picture flipped as the scale does, noise apart
        dof.use_dof, scene.flex_samples, parent.scale, camera.scale = False, 256, (1, 1, 1), (-1, 1, 1)
        seen = render()
        camera.scale, data.shift_x = (1, 1, 1), -data.shift_x
        flat, data.shift_x = render(), -data.shift_x
        means = lambda image: image.reshape(8, SIZE // 8, 8, SIZE // 8, 3).mean((1, 3, 4))
        off, wrong = ((float(abs(means(seen) - means(due)).max()), float((abs(seen - due).max(-1) > 0.3).mean()))
            for due in (flat[:, ::-1], flat))
        print('MIRRORED', preferences.device, 'flipped', *off, 'as it is', *wrong, flush=True)
        assert max(off) < 0.05 < 0.1 < min(wrong), ('mirrored flat', preferences.device, off, wrong)
        dof.use_dof, scene.flex_samples = True, 8
        # The lens open: blurred far from the flat picture above, each mirrored camera's as its counterpart's
        seen = compare('lens', ((-1, 1, 1), (1, -1, 1), (-2.5, 1, 1)))
        blurred = float(abs(means(seen) - means(flat[:, ::-1])).max())
        print('MIRRORED', preferences.device, 'blurred by the lens', blurred, flush=True)
        assert blurred > 0.1, ('mirrored lens shut', preferences.device, blurred)
        camera.rotation_euler.x += math.pi  # One mirrored along its view too looks behind itself: there the floor
        compare('lens', ((-1, -1, -1),))
        camera.rotation_euler.x -= math.pi
        compare('parent', ((1, 1, 1),), -1)
        compare('viewport', view=True)
        scene.flex_restir = True
        compare('ReSTIR')
        scene.flex_restir, scene.flex_light_paths = False, True
        compare('bidirectional')
        scene.flex_light_paths, scene.flex_restir = False, True
        # A frame reusing the last one's reservoirs, the camera moving on. No launch of the three past the eighth
        # (NATIVE_AFTER), from which on the scene's own program may take over in one film and not in the other
        scene.frame_start, scene.frame_end, scene.flex_reuse = 1, 3, True
        scene.flex_samples, scene.flex_reuse_samples = 4, 2
        for frame in (1, 3):
            camera.location.x = 0.1 * frame
            camera.keyframe_insert('location', frame=frame)
        scene.render.filepath = bpy.app.tempdir + 'mirrored ####'
        compare('reuse', frames=3)
        if preferences.device == 'OPTIX':
            scene.flex_denoise = True
            compare('denoised', frames=3)
        camera.animation_data_clear()
        camera.location.x = 0.3
        scene.flex_denoise, scene.flex_reuse, scene.flex_restir, scene.render.filepath = False, False, False, plain
        scene.flex_samples = 8
        dof.use_dof, data.type, data.ortho_scale = False, 'ORTHO', 2.5
        compare('orthographic')
        data.type, data.latitude_min, data.latitude_max = 'PANO', -0.6, 1.2
        for data.panorama_type in ('EQUIRECTANGULAR', 'FISHEYE_EQUISOLID'): compare(data.panorama_type)
        data.type = 'PERSP'
    # What reads the window or the camera's space: a floor before it emits its place in them, right as shown, up as the
    # mirrored camera's own
    parent.scale, camera.location, camera.rotation_euler = (1, 1, 1), (0, 0, 2), (0, 0, 0)
    data.shift_x = data.shift_y = 0
    tree = bpy.data.materials['mirrored floor'].node_tree
    places, out = tree.nodes.new('ShaderNodeTexCoord'), tree.nodes.new('ShaderNodeEmission')
    tree.links.new(out.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    for k in range(4): scene.collection.objects.unlink(bpy.data.objects[f'mirrored {k}'])
    moved = {}  # The place of the floor in the world taken into the camera's space, and that one's into the world
    for name, source, spaces in (('into the camera', tree.nodes.new('ShaderNodeNewGeometry').outputs['Position'], (
            'WORLD', 'CAMERA')), ('out of it', places.outputs['Camera'], ('CAMERA', 'WORLD'))):
        node = tree.nodes.new('ShaderNodeVectorTransform')
        node.vector_type, node.convert_from, node.convert_to, moved[name] = 'POINT', *spaces, node.outputs[0]
        tree.links.new(source, node.inputs['Vector'])  # Not the first, which is hidden
    script = tree.nodes.new('ShaderNodeScript')
    script.script = bpy.data.texts.new('mirrored window')
    script.script.write('shader window(output color Color = 0) { getattribute("NDC", Color); }')
    flex.Flex.update_script_node(types.SimpleNamespace(report=print), script)
    moved['script'] = script.outputs[0]
    v, u = (numpy.indices((SIZE, SIZE)) + 0.5) / SIZE
    reach = 2 * math.tan(data.angle / 2)
    for preferences.device in ('OPTIX', 'VULKAN'):
        for output in ('Window', 'script', 'Camera', 'into the camera', 'out of it'):
            tree.links.new(moved[output] if output in moved else places.outputs[output], out.inputs['Color'])
            for camera.scale in ((1, 1, 1), (-1, 1, 1), (1, -1, 1)):
                due = (u, v, 0 * u) if output in ('Window', 'script') else ((2 * u - 1) * reach, (2 * v - 1) * reach,
                    0 * u + 2) if output != 'out of it' else (camera.scale.x * (2 * u - 1) * reach, camera.scale.y * (
                    2 * v - 1) * reach, 0 * u)
                off = float(abs(render() - numpy.stack(due, -1)).max())  # Below 0 too, light as any
                print('MIRRORED', preferences.device, output, *camera.scale, off, flush=True)
                assert off < 0.02, ('mirrored coordinates', preferences.device, output, *camera.scale, off)
                border, inside = scene.render, numpy.zeros((SIZE, SIZE, 1))  # A border's part, off the middle, alike
                border.use_border, inside[32:60, 16:40] = True, 1
                border.border_min_x, border.border_max_x, border.border_min_y, border.border_max_y = .25, .625, .5, .9375
                off = float(abs(render() - inside * numpy.stack(due, -1)).max())
                border.use_border = False
                print('BORDER', preferences.device, output, *camera.scale, off, flush=True)
                assert off < 0.02, ('border', preferences.device, output, *camera.scale, off)
    # A border starts at the pixel Blender's single precision tells, 0.35 and 0.7 of 60 at 21 and 42, where double tells
    # one less: its part is the whole picture's to half a pixel, by its own view and, of the picture's frame, whole
    scene.render.resolution_x = scene.render.resolution_y = 60
    camera.scale, scene.flex_samples = (1, 1, 1), 64
    for preferences.device in ('OPTIX', 'VULKAN'):
        for output, pixel in (('Camera', 2 * reach / 60), ('Window', 1 / 60)):
            tree.links.new(places.outputs[output], out.inputs['Color'])
            whole, inside = render(size=60), numpy.zeros((60, 60, 1))
            border.use_border, inside[42:54, 21:39] = True, 1
            border.border_min_x, border.border_max_x, border.border_min_y, border.border_max_y = .35, .65, .7, .9
            off = float(abs(render(size=60) - inside * whole).max()) / pixel
            border.use_border = False
            print('BORDER at a rounded pixel', preferences.device, output, off, 'pixels off', flush=True)
            assert off < 0.5, ('border at a rounded pixel', preferences.device, output, off)
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.flex_samples = 8
    # A viewport that leaves the mirrored camera's view, of which Blender tells it no update, shows the window upright
    tree.links.new(places.outputs['Window'], out.inputs['Color'])
    camera.scale = (-1, 1, 1)
    free = types.SimpleNamespace(region=region, region_data=types.SimpleNamespace(view_matrix=Matrix.Translation(
        (0, 0, -2)), window_matrix=camera.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(), x=SIZE, y=SIZE),
        view_perspective='PERSP'), space_data=types.SimpleNamespace(camera=camera, clip_end=1000))
    for preferences.device in ('OPTIX', 'VULKAN'):
        view_of(held := Viewport(), bpy.context.evaluated_depsgraph_get(), camera=camera)
        held.view_update = lambda *_: held.__dict__.pop('view_update')  # The one view_of() makes left out
        off = float(abs(view_of(held, None, free)[..., :3] - numpy.stack((u, v, 0 * u), -1)).max())
        print('MIRRORED', preferences.device, 'left without an update', off, flush=True)
        assert off < 0.03, ('mirrored view left', preferences.device, off)
    # A custom camera's script, no more alike up and down: where its rays meet the floor
    tree.links.new(tree.nodes.new('ShaderNodeNewGeometry').outputs['Position'], out.inputs['Color'])
    data.type, data.custom_mode, data.custom_shader = 'CUSTOM', 'INTERNAL', bpy.data.texts.new('slanted camera.osl')
    data.custom_shader.write('shader slanted(output point position = 0, output vector direction = 0, output color '
        'throughput = 1) { position = point(0, 0.1, 0); direction = vector(P[0] - 0.5, 0.8 * P[1] - 0.2, 1); }')
    for preferences.device in ('OPTIX', 'VULKAN'):
        for camera.scale in ((1, 1, 1), (-1, 1, 1), (1, -1, 1)):
            due = camera.scale.x * (2 * u - 1), camera.scale.y * (1.6 * v - 0.3), 0 * u
            off = float(abs(render() - numpy.stack(due, -1)).max())  # Below 0 too, light as any
            print('MIRRORED', preferences.device, 'custom', *camera.scale, off, flush=True)
            assert off < 0.04, ('mirrored custom camera', preferences.device, *camera.scale, off)
    preferences.device = device
mirrored_cameras()

# A world's volume in a scene that holds nothing else, no camera either, exports as its box alone
scene = opened('empty fog')
tree = scene.world.node_tree
tree.links.new(tree.nodes.new('ShaderNodeVolumeScatter').outputs[0], tree.nodes['World Output'].inputs['Volume'])
bpy.context.view_layer.update()
assert len(exported().slots) == 1, 'a world volume alone'
# And is drawn: glowing by 0.5 and absorbing 1 per unit length it gives 0.5, without an end, of no sky of 1 behind it
def empty_fog():
    global scene
    kept, device, scene = scene, preferences.device, opened('drawn fog', (1, 1, 1))
    scene.flex_samples, scene.flex_restir, scene.flex_denoise = 1024, False, False
    scene.camera = add(bpy.data.cameras.new('drawn fog'), (0, 0, 0))
    tree = scene.world.node_tree
    dark, glow, both = (tree.nodes.new('ShaderNode' + kind) for kind in ('VolumeAbsorption', 'Emission', 'AddShader'))
    dark.inputs['Color'].default_value, glow.inputs['Strength'].default_value = (0, 0, 0, 1), 0.5
    for k, part in enumerate((dark, glow)): tree.links.new(part.outputs[0], both.inputs[k])
    tree.links.new(both.outputs[0], tree.nodes['World Output'].inputs['Volume'])
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = render().mean()
        print('DRAWN FOG', preferences.device, seen, flush=True)
        assert abs(seen - 0.5) < 0.005, ('drawn fog', preferences.device, seen)
    scene, preferences.device = kept, device
empty_fog()
# Its light and its varying, by paths and light paths too: a sun and a sky behind an even fog give a white floor in it
# nothing; black, of density exp(z / 2) / 2 ahead along -z, a sky of 1 passes exp(-exp(-c / 2)) from
# the near plane at c on; one that begins 100 ahead, of 0 about the scene, lets none of it through but shows a lamp of 1
def endless_fog():
    global scene
    kept, device, scene = scene, preferences.device, opened('endless fog', (1, 1, 1))
    scene.flex_samples, scene.flex_restir, scene.flex_denoise = 256, False, False
    scene.camera = add(bpy.data.cameras.new('endless fog'), (0, 0, 0))
    scene.camera.data.angle, c = 0.1, scene.camera.data.clip_start
    plane('endless floor', 0, size=4)
    glow = plane('endless lamp', 0, size=4)
    glow.inputs['Base Color'].default_value, glow.inputs['Emission Strength'].default_value = (0, 0, 0, 1), 1
    floor, lamp = (bpy.data.objects['endless ' + name] for name in ('floor', 'lamp'))
    floor.location.z = lamp.location.z = -2
    sun = add(bpy.data.lights.new('endless sun', 'SUN'), (0, 0, 9))
    sun.data.energy = 3
    nodes, links = scene.world.node_tree.nodes, scene.world.node_tree.links
    dark, white, place, depth, falling, grown, begun, past = (nodes.new('ShaderNode' + kind) for kind in (
        'VolumeAbsorption', 'VolumeScatter', 'NewGeometry', 'SeparateXYZ', 'Math', 'Math', 'Math', 'Math'))
    dark.inputs['Color'].default_value, white.inputs['Density'].default_value = (0, 0, 0, 1), 0.1
    for node, operation, factor in ((falling, 'MULTIPLY', 0.5), (grown, 'EXPONENT', 0), (begun, 'MULTIPLY_ADD', -1),
            (past, 'MAXIMUM', 0)): node.operation, node.inputs[1].default_value = operation, factor
    begun.inputs[2].default_value = -100
    half = nodes.new('ShaderNodeMath')
    half.operation, half.inputs[1].default_value = 'MULTIPLY', 0.5
    links.new(place.outputs['Position'], depth.inputs[0])
    for source, end in ((depth.outputs['Z'], falling), (falling.outputs[0], grown), (grown.outputs[0], half),
            (depth.outputs['Z'], begun), (begun.outputs[0], past)): links.new(source, end.inputs[0])
    volume = nodes['World Output'].inputs['Volume']
    for preferences.device in ('OPTIX', 'VULKAN'):
        for name, fog, density, shown, clip, far_lamp, due in (('even', white, None, floor, 1000, -2, 0), ('falling',
                dark, half, None, 1000, -2, math.exp(-math.exp(-c / 2))), ('begun', dark, past, None, 1000, -2, 0),
                ('begun lamp', dark, past, lamp, 1000, -2, 1), ('clipped', dark, past, lamp, 10, -20, 0)):
            links.new(fog.outputs[0], volume)
            if density: links.new(density.outputs[0], dark.inputs['Density'])
            scene.camera.data.clip_end, lamp.location.z = clip, far_lamp
            floor.hide_render, lamp.hide_render, sun.hide_render = shown != floor, shown != lamp, shown != floor
            for scene.flex_light_paths in (False, True):
                start, seen = time.time(), render().mean()
                print('WORLD ENDLESS', name, preferences.device, scene.flex_light_paths, seen, 'due', due, round(
                    time.time() - start, 1), 's', flush=True)
                assert abs(seen - due) < 0.01, ('endless fog', name, preferences.device, scene.flex_light_paths, seen)
    # A power-law fog whose extinction overflows float64 past -1000 still boxes cleanly without warnings
    with warnings.catch_warnings():
        warnings.simplefilter('error')
        low, high = flex.fog_box(('MULTIPLY', ('POWER', 2.0, ('MULTIPLY', ('DOT_PRODUCT', ('POSITION',),
            numpy.array((0.0, 0.0, 1.0))), -1.0)), 0.01), numpy.array([-2.0, -5.0, -1.0]), numpy.array([2.0, 2.0, 3.0]))
    assert numpy.isfinite(low).all() and numpy.isfinite(high).all() and 1000 < high[0] < 20000 and -20 < low[2] < -5, (
        'fog box power overflow', low, high)
    scene, preferences.device = kept, device
endless_fog()

# A viewport's world fog ends as far out as its value now asks, not as the first did: from the origin, fog of a density
# d reaches the 32 depths past which light is cut, 32 / d away, and less than half as far again, its next steps; thinner
# or denser it is exported whole, as by a viewport anew, bit for bit, as one that begins to glow and is tracked by its
# cells then, ends or begins; a color whose least channel stays, by which the light reaches furthest, sends steps alone
def fog_changed():
    global scene
    scene = opened('fog changed')
    scene.camera = add(bpy.data.cameras.new('fog changed'), (0, 0, 9))
    plane('fog changed', 0)
    tree = scene.world.node_tree
    haze, volume = tree.nodes.new('ShaderNodeVolumeScatter'), tree.nodes['World Output'].inputs['Volume']
    density, color = haze.inputs['Density'], haze.inputs['Color']
    glow, both = tree.nodes.new('ShaderNodeEmission').inputs['Strength'], tree.nodes.new('ShaderNodeAddShader')
    density.default_value, color.default_value, glow.default_value = 0.01, (1, 1, 1, 1), 0
    for socket, node in zip(both.inputs, (haze, glow.node)): tree.links.new(node.outputs[0], socket)
    tree.links.new(both.outputs[0], volume)
    bpy.context.view_layer.update()
    exporter = exported(depsgraph := bpy.context.evaluated_depsgraph_get())
    exporter.start = lambda *given: Viewport.engine.start(exporter, *given)
    def sent():  # What the view pipes as its world's values changed
        exporter.requests = io.BytesIO()
        bpy.context.view_layer.update()
        exporter.start(updated(depsgraph, scene.world, is_updated_transform=False, is_updated_shading=True))
        return exporter.requests.getvalue()
    def depths(): return density.default_value / 32 * exporter.volumes[-2 ** 31][0].ray_cast((0, 0, 0), (1, 0, 0))[3]
    assert 1 <= depths() < 1.5, ('fog as exported', depths())
    for density.default_value in (0.001, 0.2, 0.01):
        piped = sent()
        assert 1 <= depths() < 1.5 and piped == exported().requests.getvalue(), ('fog changed', depths())
    color.default_value = 0.5, 0.7, 1, 1
    assert sent() == exported().requests.getvalue(), 'fog of a darker color'
    color.default_value = 1, 0.5, 0.5, 1
    assert sent()[:4] == struct.pack('<I', flex.STEPS), 'fog of a color as far'
    for value in (glow, density):
        for value.default_value in ((0.2, 0) if value == glow else (0, 0.01)):
            assert sent() == exported().requests.getvalue(), ('fog begun or ended', value.name, value.default_value)
fog_changed()

# White balls one in the other, half translucent and half transparent, under a white sky send on all they get: 1. Every
# bounce of theirs crosses a wall, a transmission: path traced without diffuse bounces they lose none, nor traced
# bidirectionally, on both backends; from inside, a crossing taken for a diffuse bounce ended the path
scene = opened('walls', (1, 1, 1))
scene.camera, scene.flex_restir = add(bpy.data.cameras.new('walls'), (0, 0, 6)), False
scene.camera.data.angle = 0.2
for radius in (1, 2):
    tree = shape(f'wall {radius}', lambda bm: bmesh.ops.create_icosphere(bm, subdivisions=3, radius=radius),
        (0, 0, 0)).id_data
    crossed, clear, half = (tree.nodes.new('ShaderNode' + kind) for kind in ('BsdfTranslucent', 'BsdfTransparent',
        'MixShader'))
    crossed.inputs['Color'].default_value = (1, 1, 1, 1)
    tree.links.new(crossed.outputs[0], half.inputs[1]), tree.links.new(clear.outputs[0], half.inputs[2])
    tree.links.new(half.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
device = preferences.device
for preferences.device in ('OPTIX', 'VULKAN'):
    for scene.flex_light_paths, scene.cycles.diffuse_bounces in ((False, 0), (True, 30)):
        seen = render().mean()
        print('WALLS', preferences.device, scene.flex_light_paths, seen, flush=True)
        assert numpy.isclose(seen, 1, rtol=0.01), ('walls', preferences.device, scene.flex_light_paths, seen)
preferences.device = device

# Bidirectional tracing where a shadow ray passes what a path's ray does not, a Mix Shader by Is Shadow Ray: a floor of
# albedo 0.5 under a sun of irradiance pi, through a pane black to a path's ray and of transmittance 0.5 to a shadow ray:
# 0.5 * 0.5, by the light samples alone, which no light path may take from them
scene = opened('shaded pane', (0, 0, 0))
scene.flex_light_paths, scene.flex_restir = True, False
scene.camera = add(bpy.data.cameras.new('shaded pane'), (0, 0, 1))
shape('shaded floor', lambda bm: bmesh.ops.create_grid(bm, size=2), (0, 0, 0)).inputs['Base Color'].default_value = (
    0.5, 0.5, 0.5, 1)
for name, value in (('IOR', 1), ('Specular IOR Level', 0)):
    bpy.data.materials['shaded floor'].node_tree.nodes['Principled BSDF'].inputs[name].default_value = value
add(bpy.data.lights.new('shaded sun', 'SUN'), (0, 0, 0)).data.energy = math.pi
shape('shaded pane', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 2))
tree = bpy.data.materials['shaded pane'].node_tree
mixed, black, clear, rays = (tree.nodes.new('ShaderNode' + kind) for kind in ('MixShader', 'BsdfDiffuse',
    'BsdfTransparent', 'LightPath'))
black.inputs['Color'].default_value, clear.inputs['Color'].default_value = (0, 0, 0, 1), (0.5, 0.5, 0.5, 1)
for output, input in ((rays.outputs['Is Shadow Ray'], mixed.inputs[0]), (black.outputs[0], mixed.inputs[1]),
        (clear.outputs[0], mixed.inputs[2]), (mixed.outputs[0], tree.nodes['Material Output'].inputs['Surface'])):
    tree.links.new(output, input)
bpy.context.view_layer.update()
engine = exported()
engine.fallen, engine.report = [], print
assert not Viewport.engine.unidirectional(engine, False, False, False), ('path traced instead', engine.fallen)
for devices.device in ('OPTIX', 'VULKAN'):
    seen = render().mean()
    assert abs(seen / 0.25 - 1) < 0.01, ('shadow rays passed, bidirectionally', devices.device, seen)
devices.device = 'OPTIX'
# On a transparent film (Film > Transparent) the sky a camera ray meets leaves the picture, its share of the pixel off
# the alpha: with it added back as the sky's 1 the picture is the opaque film's, whose alpha is 1; the sky lights and is
# mirrored as before. Without and with ReSTIR, by two paths a sample, bidirectionally, over a shutter the square moves in
# and denoised, whose alpha is the samples', in an F12 and a viewport, of a square and a mirror
# An edge's pixel whose own samples all missed may hold the light of a neighbour's through ReSTIR, as the opaque film's
# does, and the denoiser changes each picture's edges by up to 0.15 of its own
def filmed():
    global scene
    kept, device, scene = scene, preferences.device, opened('filmed', sky=(1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('filming'), (0, 0, 3))
    shape('filmed', lambda bm: bmesh.ops.create_grid(bm, size=0.51), (0.3, 0.2, 0))
    bpy.data.objects['filmed'].driver_add('location', 0).driver.expression = 'frame * 0.4 - 0.1'
    glossy = shape('filmed mirror', lambda bm: bmesh.ops.create_grid(bm, size=0.3), (-0.5, -0.5, 0.1))
    glossy.inputs['Metallic'].default_value, glossy.inputs['Roughness'].default_value = 1, 0
    def seen(transparent):  # The F12's four channels and the viewport's
        scene.render.film_transparent = transparent
        render()
        image = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(SIZE, SIZE, 4)
        view_of(view := Viewport(), bpy.context.evaluated_depsgraph_get())
        assert not view.fallen, ('filmed', 'path traced', view.fallen)
        return image, numpy.array(view.texture.read().to_list()).reshape(SIZE, SIZE, 4)  # Not drawn over the last one
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, restir, paths, light_paths, denoise in (('plain', False, 1, False, False), ('restir', True, 1, False,
                False), ('paths', False, 2, False, False), ('bidirectional', False, 1, True, False), ('moving', False, 1,
                False, False), ('denoised', False, 1, False, True))[:6 if preferences.device == 'OPTIX' else 5]:
            scene.render.use_motion_blur = tag == 'moving'
            for name, value in (('samples', 32), ('restir', restir), ('paths', paths), ('light_paths', light_paths),
                    ('denoise', denoise)):
                setattr(scene, 'flex_' + name, value), setattr(scene, 'flex_preview_' + name, value)
            for where, opaque, clear in zip(('render', 'viewport'), seen(False), seen(True)):
                alpha, at = clear[..., 3:], ('filmed', preferences.device, tag, where)
                assert where == 'viewport' or numpy.all(opaque[..., 3] == 1), (*at, 'opaque', opaque[..., 3].min())
                assert alpha[0, 0] == alpha[-1, 0] == 0, (*at, 'first pixel')  # Of sky, no count of the samples
                assert alpha.min() == 0 and alpha.max() == 1 and 0.2 < alpha.mean() < 0.5 and numpy.all(clear[alpha[
                    ..., 0] == 0] == 0) | denoise | restir and numpy.any((alpha > 0) & (alpha < 1)), (*at,
                    'alpha', alpha.mean())
                off = numpy.abs(clear[..., :3] + 1 - alpha - opaque[..., :3])
                print('FILM', *at[1:], 'alpha', alpha.mean(), 'off by', off.max(), off.mean(), flush=True)
                assert off.max() < (0.3 if denoise else 1e-3) and off.mean() < (0.01 if denoise else 1e-4), (*at,
                    'color', off.max(), off.mean())
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
filmed()
# Past a cutout or a clear pane a camera ray passes straight a transparent film shows no sky either: a card of alpha 0.25
# before the open sky leaves its own light at alpha 0.25, two the alpha 1 - 0.75^2, a Transparent of a color the alpha
# 1 - its mean, and glass, which bends the ray, the sky it shows at alpha 1; a dispersive ball under a lamp beside the
# card leaves its alpha, as its share counts once a sample, not once per part of colors. As filmed()'s modes, F12 and viewport
def cleared():
    global scene
    kept, device, scene = scene, preferences.device, opened('cleared', sky=(1, 1, 1))
    scene.camera = add(bpy.data.cameras.new('cleared view'), (0, 0, 3))
    card = lambda name, z: shape(name, lambda bm: bmesh.ops.create_grid(bm, size=5), (0, 0, z)).id_data
    near, far = card('cleared near', 0.5), card('cleared far', 0)
    for tree in (near, far):
        clear, glow, mix, glass = (tree.nodes.new('ShaderNode' + n) for n in ('BsdfTransparent', 'Emission', 'MixShader',
            'BsdfGlass'))
        glow.inputs['Color'].default_value, mix.inputs[0].default_value = (0.8, 0.4, 0.2, 1), 0.25
        glass.inputs['Roughness'].default_value = 0
        tree.links.new(clear.outputs[0], mix.inputs[1]), tree.links.new(glow.outputs[0], mix.inputs[2])
    prism = shape('cleared prism', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=32, v_segments=16, radius=1), (8, 0, 1))
    for name, value in (('Weight', 1), ('Dispersion Scale', 1), ('Dispersion Abbe Number', 5)):
        prism.inputs['Transmission ' + name].default_value = value
    lamp = bpy.data.lights.new('cleared lamp', 'POINT')
    lamp.energy, lamp.shadow_soft_size = 100, 0.2
    beside = bpy.data.objects['cleared prism'], add(lamp, (8, 0, 4))
    def put(tree, kind, color=(1, 1, 1, 1)):
        tree.nodes['Transparent BSDF'].inputs['Color'].default_value = color
        tree.links.new(tree.nodes[kind].outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    scene.render.film_transparent, light = True, numpy.array((0.8, 0.4, 0.2))
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, restir, paths, light_paths in (('plain', False, 1, False), ('restir', True, 1, False), ('paths', False, 2,
                False), ('bidirectional', False, 1, True)):
            for name, value in (('samples', 64), ('restir', restir), ('paths', paths), ('light_paths', light_paths),
                    ('denoise', False)):
                setattr(scene, 'flex_' + name, value), setattr(scene, 'flex_preview_' + name, value)
            for case, kinds, color, alpha, shown in (
                    ('card', ('Transparent BSDF', 'Mix Shader'), (1, 1, 1, 1), 0.25, 0.25 * light),
                    ('cards', ('Mix Shader', 'Mix Shader'), (1, 1, 1, 1), 0.4375, 0.4375 * light),
                    ('colored', ('Transparent BSDF', 'Transparent BSDF'), (0.9, 0.6, 0.3, 1), 1 - (0.81 + 0.36 + 0.09) / 3, 0),
                    ('glass', ('Transparent BSDF', 'Glass BSDF'), (1, 1, 1, 1), 1, None),
                    ('prism', ('Transparent BSDF', 'Mix Shader'), (1, 1, 1, 1), 0.25, None)):
                for ob in beside: ob.hide_render = ob.hide_viewport = case != 'prism'
                put(near, kinds[0], color), put(far, kinds[1], color)
                render()
                image = numpy.array(bpy.data.images.load(scene.render.filepath).pixels).reshape(SIZE, SIZE, 4)
                view_of(view := Viewport(), bpy.context.evaluated_depsgraph_get())
                assert not view.fallen, ('cleared', 'path traced', view.fallen)
                for where, seen in (('render', image), ('viewport', numpy.array(view.texture.read().to_list()).reshape(
                        SIZE, SIZE, 4))):
                    mean, at = seen.mean((0, 1)), ('cleared', preferences.device, tag, case, where)
                    print('CLEARED', *at[1:], mean, 'due', alpha, shown, flush=True)
                    assert abs(mean[3] - alpha) < 0.005, (*at, 'alpha', mean[3], alpha)
                    assert shown is None or numpy.abs(mean[:3] - shown).max() < 0.005, (*at, 'color', mean[:3], shown)
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
cleared()
# Two slabs of dispersive glass, tinted apart, over a glowing floor seen straight down: flat faces part no color, so
# their picture per color is that of the same slabs without dispersion, path traced and bidirectionally within 1 %.
# Their tints times one another by wavelength, not by color, gave 18 % too much red
def parted():
    global scene
    kept, device, scene = scene, preferences.device, opened('parted', sky=(0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('parted'), (0, 0, 4))
    scene.camera.data.angle, scene.flex_samples, scene.flex_restir = 0.2, 1024, False
    floor = shape('parted floor', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 0))
    floor.inputs['Base Color'].default_value, floor.inputs['Specular IOR Level'].default_value = (0, 0, 0, 1), 0
    floor.inputs['Emission Color'].default_value, floor.inputs['Emission Strength'].default_value = (1, 1, 1, 1), 1
    slabs = []
    for name, tint, z in (('parted red', (0.9, 0.3, 0.1), 2), ('parted green', (0.3, 0.8, 0.5), 1)):
        slab = shape(name, lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, z))
        bpy.data.objects[name].scale = 6, 6, 0.1
        slab.inputs['Base Color'].default_value, slab.inputs['Roughness'].default_value = (*tint, 1), 0
        slab.inputs['Transmission Weight'].default_value = 1
        slab.inputs['Transmission Dispersion Abbe Number'].default_value = 50
        slabs.append(slab)
    for preferences.device in ('OPTIX', 'VULKAN'):
        seen = {}
        for scene.flex_light_paths, scale in ((False, 0), (False, 1), (True, 0), (True, 1)):
            for slab in slabs: slab.inputs['Transmission Dispersion Scale'].default_value = scale
            seen[scene.flex_light_paths, scale] = render().mean((0, 1))
        print('PARTED', preferences.device, seen, flush=True)
        assert all(numpy.allclose(x, seen[False, 0], 0.01) for x in seen.values()), ('parted', preferences.device, seen)
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
parted()

# A final render's Depth pass, as Blender defines it: over a floor 4 below the camera its depth along the view at every
# pixel, not its distance, but for a panoramic camera; 1e10 past the floor's edge; the depth of a pane 1 nearer from the
# view layer's alpha threshold on, by an alpha and by a mix of shaders, of any at 0; not averaged at the floor's edge
# by several samples and paths, with ReSTIR and bidirectionally, nor on a transparent film; the picture as without it.
# So of a kept scene whose pane moves, and over a shutter it moves in, of whose first sample it is
def layers(path):  # The channels of a render's uncompressed 32-bit EXR of several layers, by name, top row first
    data, at, header = open(path, 'rb').read(), 8, {}
    text = lambda: data[at:data.index(b'\0', at)].decode()
    while data[at]:
        name = text()
        at += len(name) + 1
        at += len(text()) + 1
        size, = struct.unpack_from('<i', data, at)
        header[name], at = data[at + 4:at + 4 + size], at + 4 + size
    names = [part.decode() for part in header['channels'][:-1].split(b'\0') if part.isascii() and b'.' in part]
    left, top, right, bottom = struct.unpack('<4i', header['dataWindow'])
    width, height = right - left + 1, bottom - top + 1
    rows = numpy.frombuffer(data, 'u1', offset=at + 1 + 8 * height).reshape(height, 8 + 4 * width * len(names))[:, 8:]
    return dict(zip(names, rows.copy().view('<f4').reshape(height, len(names), width).swapaxes(0, 1)))
def layered():
    global scene
    kept, device, scene = scene, preferences.device, opened('layered', sky=(0.3, 0.3, 0.3))
    scene.camera = add(bpy.data.cameras.new('layered'), (0, 0, 4))
    scene.camera.data.angle = math.pi / 2
    shape('layered floor', lambda bm: bmesh.ops.create_grid(bm, size=3), (0, 0, 0))
    glass = shape('layered pane', lambda bm: bmesh.ops.create_grid(bm, size=1.5), (0, 0, 1))
    tree, pane = glass.id_data, bpy.data.objects['layered pane']
    mix, clear = tree.nodes.new('ShaderNodeMixShader'), tree.nodes.new('ShaderNodeBsdfTransparent')
    tree.links.new(clear.outputs[0], mix.inputs[1]), tree.links.new(glass.outputs[0], mix.inputs[2])
    layer, out = scene.view_layers[0], scene.render.image_settings
    out.media_type, scene.render.filepath = 'MULTI_LAYER_IMAGE', bpy.app.tempdir + 'layered.exr'
    out.exr_codec, out.color_depth, out.use_exr_interleave = 'NONE', '32', True
    def told(depth=True):
        layer.use_pass_z = depth
        bpy.ops.render.render(write_still=True)
        return {name.split('.', 1)[1]: x for name, x in layers(scene.render.filepath).items()}
    middle = numpy.s_[20:-20, 20:-20]  # Within the pane, which spans half the picture, the floor three quarters
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, restir, paths, light_paths in (('plain', False, 1, False), ('paths', False, 2, False), ('restir', True,
                1, False), ('bidirectional', False, 1, True)):
            scene.flex_samples, scene.flex_restir, scene.flex_paths = 32, restir, paths
            scene.flex_light_paths, scene.render.film_transparent = light_paths, tag == 'paths'
            for alpha, threshold, mixed, due in ((None, 0.5, False, 4), (0.3, 0.5, False, 4), (0.7, 0.5, False, 3),
                    (0.3, 0, False, 3), (0.3, 0.5, True, 4), (0.7, 0.5, True, 3)):
                pane.hide_render, layer.pass_alpha_threshold = alpha is None, threshold
                glass.inputs['Alpha'].default_value = 1 if mixed else alpha or 1
                mix.inputs[0].default_value = alpha or 1
                tree.links.new((mix if mixed else glass).outputs[0], tree.nodes['Material Output'].inputs['Surface'])
                depth, at = told()['Depth.Z'], (preferences.device, tag, alpha, threshold, mixed)
                print('DEPTH', *at, depth[middle].min(), depth[middle].max(), depth[0, 0], flush=True)
                assert numpy.allclose(depth[middle], due, rtol=1e-4) and depth[0, 0] == numpy.float32(1e10), ('depth',
                    *at)
                assert alpha or numpy.all(numpy.isclose(depth, 4, rtol=1e-4) | (depth == depth[0, 0])), ('edges', *at)
            seen, bare = told(), told(False)
            assert 'Depth.Z' not in bare and all(numpy.allclose(bare[c], seen[c], 1e-4, 1e-5) for c in bare), (
                'picture', *at)
        scene.render.use_persistent_data, scene.flex_light_paths = True, False
        told()
        pane.location.z = 2
        assert numpy.allclose(told()['Depth.Z'][middle], 2, rtol=1e-4), ('moved', preferences.device)
        pane.driver_add('location', 2).driver.expression = 'frame'  # From 0.75 to 1.25 over the shutter
        scene.render.use_persistent_data, scene.render.use_motion_blur = False, True
        depth = told()['Depth.Z'][middle]
        assert numpy.ptp(depth) < 1e-3 and 2.75 < depth.mean() < 3.25, ('shutter', preferences.device, depth.mean())
        pane.driver_remove('location', 2)
        scene.render.use_motion_blur, scene.camera.data.type, pane.hide_render = False, 'PANO', True
        depth = told()['Depth.Z']
        assert abs(depth.min() - 4) < 0.02 and 5 < depth[depth < 1e9].max() < math.sqrt(16 + 18) + 0.01, ('panorama',
            preferences.device, depth.min())
        scene.camera.data.type, pane.location.z = 'PERSP', 1
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
layered()
# A final render's Emission pass, by Blender's manual emission from directly visible surfaces: a floor's 0.5 at the
# camera, none of the light it reflects; behind a pane a quarter an Emission of 2 and the rest a tinted Transparent
# 0.25 * 2 + 0.75 * 0.5 * tint; behind glass, plain or dispersive, which bends the ray, none, the pane before either
# glass its own 0.25 * 2 alone; a lamp seen, in black, all of the picture. With several samples and paths, with ReSTIR
# and bidirectionally, on a transparent film too, and the picture as without the pass; beside Depth, which shares its
# plane, both as alone. On OptiX its paths may walk in waves, those let through the pane resumed by other threads: their
# light still at their own pixels, before half a pane
def glowing():
    global scene
    kept, device, scene = scene, preferences.device, opened('glowing', sky=(0.3, 0.3, 0.3))
    scene.camera = add(bpy.data.cameras.new('glowing'), (0, 0, 4))
    scene.camera.data.angle = math.pi / 2
    floor = shape('glowing floor', lambda bm: bmesh.ops.create_grid(bm, size=8), (0, 0, 0))
    tree = shape('glowing pane', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 2)).id_data
    glass = shape('glowing glass', lambda bm: bmesh.ops.create_cube(bm, size=1), (0, 0, 1))
    pane, block = bpy.data.objects['glowing pane'], bpy.data.objects['glowing glass']
    block.scale = 8, 8, 0.5
    floor.inputs['Emission Color'].default_value, floor.inputs['Emission Strength'].default_value = (1, 1, 1, 1), 0.5
    glass.inputs['Transmission Weight'].default_value, glass.inputs['Roughness'].default_value = 1, 0
    mix, clear, glow = (tree.nodes.new('ShaderNode' + kind) for kind in ('MixShader', 'BsdfTransparent', 'Emission'))
    tint = numpy.array((1, 0.5, 0.25))
    mix.inputs[0].default_value, glow.inputs['Strength'].default_value = 0.25, 2
    clear.inputs['Color'].default_value = (*tint, 1)
    tree.links.new(clear.outputs[0], mix.inputs[1]), tree.links.new(glow.outputs[0], mix.inputs[2])
    tree.links.new(mix.outputs[0], tree.nodes['Material Output'].inputs['Surface'])
    lamp = add(bpy.data.lights.new('glowing lamp', 'AREA'), (0, 0, 1), (math.pi, 0, 0))  # Up
    lamp.data.size, lamp.data.energy = 1, 5
    lamp.visible_camera = True  # As ball_lamp's
    layer, out = scene.view_layers[0], scene.render.image_settings
    out.media_type, scene.render.filepath = 'MULTI_LAYER_IMAGE', bpy.app.tempdir + 'glowing.exr'
    out.exr_codec, out.color_depth, out.use_exr_interleave = 'NONE', '32', True
    def told(emission=True, depth=False):  # The middle's mean of the pass, if asked, of the picture and of Depth's
        layer.use_pass_emit, layer.use_pass_z = emission, depth
        bpy.ops.render.render(write_still=True)
        read = {name.split('.', 1)[1]: x[16:-16, 16:-16].mean() for name, x in layers(scene.render.filepath).items()}
        return [numpy.array([read[f'{name}.{c}'] for c in 'RGB']) if f'{name}.R' in read else None for name in (
            'Emission', 'Combined')] + [read.get('Depth.Z')]
    background = scene.world.node_tree.nodes['Background'].inputs['Strength']
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, restir, paths, light_paths in (('plain', False, 1, False), ('paths', False, 2, False), ('restir', True,
                1, False), ('bidirectional', False, 1, True)):
            scene.flex_samples, scene.flex_restir, scene.flex_paths = 64, restir, paths
            scene.flex_light_paths, scene.render.film_transparent = light_paths, tag == 'paths'
            background.default_value = 1
            lamp.hide_render = True
            for case, shown, dispersion, due in (('floor', (), 0, 0.5), ('pane', (pane,), 0, 0.5 + 0.375 * tint), (
                    'glass', (block,), 0, 0), ('pane, glass', (pane, block), 0, 0.5), ('pane, prism', (pane, block), 1, 0.5)):
                pane.hide_render, block.hide_render = pane not in shown, block not in shown
                glass.inputs['Transmission Dispersion Scale'].default_value = dispersion
                seen, picture, _ = told()
                print('EMISSION', preferences.device, tag, case, seen, 'of', due, 'picture', picture, flush=True)
                assert numpy.allclose(seen, due, 0.01, 1e-5) and (picture > seen + 0.01).all(), ('emission',
                    preferences.device, tag, case, seen, due)
            none, bare, _ = told(False)
            assert none is None and numpy.allclose(bare, picture, 1e-4), ('picture', preferences.device, tag, bare)
            both, picture, depth = told(depth=True)  # One plane holds both: the pane, which covers
                # 1 - 0.75 (1 + 0.5 + 0.25) / 3 = 0.5625, over the layer's threshold, lies 2 below
            assert numpy.allclose(both, seen, 1e-3) and abs(depth / 2 - 1) < 1e-4, ('Depth beside',
                preferences.device, tag, both, depth)
            pane.hide_render = block.hide_render = True
            lamp.hide_render, background.default_value, floor.inputs['Emission Strength'].default_value = False, 0, 0
            floor.inputs['Base Color'].default_value, floor.inputs['Specular IOR Level'].default_value = (0, 0, 0, 1), 0
            seen, picture, _ = told()
            print('EMISSION', preferences.device, tag, 'lamp', seen, 'picture', picture, flush=True)
            assert seen.min() > 0 and numpy.allclose(seen, picture, 1e-3), ('lamp', preferences.device, tag, seen,
                picture)
            floor.inputs['Emission Strength'].default_value = 0.5
            floor.inputs['Base Color'].default_value, floor.inputs['Specular IOR Level'].default_value = (0.8, 0.8, 0.8,
                1), 0.5
    preferences.device, os.environ['FLEX_WAVE'], waved, untapped = 'OPTIX', '1', [], flex.Flex.answer
    def counted(self, *args, **named):  # Each answer, and the samples its render waved
        result = untapped(self, *args, **named)
        waved.append(self.waved)
        return result
    flex.Flex.answer, lamp.hide_render, background.default_value = counted, True, 1
    pane.hide_render, pane.location.x, scene.flex_light_paths, scene.flex_samples = False, 4, False, 256
    aside = bpy.data.objects.new('glowing aside', scene.camera.data)  # Switched to between retries so persistent data
    aside.matrix_world = Matrix.Translation((0.25, 0, 0)) @ scene.camera.matrix_world  # resets the kept view
    scene.collection.objects.link(aside)
    main = scene.camera
    scene.render.use_persistent_data, layer.use_pass_emit, began = True, True, time.time()
    while (not waved or waved[-1] < 128) and time.time() - began < 180:  # Until the wave module's compiled
        if waved:
            scene.camera, scene.flex_samples = aside, 1
            bpy.ops.render.render(write_still=False)
            scene.camera, scene.flex_samples = main, 256
        bpy.ops.render.render(write_still=True)
        time.sleep(1)
    read = {name.split('.', 1)[1]: x for name, x in layers(scene.render.filepath).items()}
    halves = [numpy.array([read[f'Emission.{c}'][16:-16, at].mean() for c in 'RGB']) for at in (numpy.s_[6:28],
        numpy.s_[36:58])]
    print('EMISSION waved', waved[-1], halves, flush=True)
    assert waved[-1] >= 128 and numpy.allclose(halves, (numpy.full(3, 0.5), 0.5 + 0.375 * tint), 0.01), ('waves',
        waved[-1], halves)
    flex.Flex.answer, scene.render.use_persistent_data = untapped, False
    del os.environ['FLEX_WAVE']
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
glowing()
# Principled's Thin Wall, by Blender's manual a slab of no thickness, layers mirrored around the base, before what glows
# 1: tilted by 60 degrees it passes a small lamp behind unbent, T = a (1 - F)^2 / (1 - (a F)^2), the light between its
# faces counted, a color a absorbed once; under light 1 all round it gives back 1, of any roughness and mix; as a
# subsurface sheet it passes (1 + g) / 2 of the light behind it, as paper none; frosted, half of what it passes lies
# within the angle half of the rays traced through two rough faces keep to, within a tenth; unticked by an image of 0 it
# is solid. Half of it glass and a quarter of all metal, of color 0.25, 0.375 T passes and, of IOR 1 before a black
# plate, 0.0625 of metal and 0.09375 of diffuse come back
def walled():
    global scene
    kept, device, white = scene, preferences.device, (1, 1, 1, 1)
    scene = opened('walled', (0, 0, 0))
    scene.camera = add(bpy.data.cameras.new('walled view'), (0, 0, 1))  # Not named as the pane, found by its name
    scene.camera.data.type, scene.render.resolution_x, scene.render.resolution_y = 'ORTHO', 16, 16
    sheet = shape('walled', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    tree, pane = sheet.id_data, bpy.data.objects['walled']
    lamp = shape('walled lamp', lambda bm: bmesh.ops.create_circle(bm, cap_ends=True, segments=64, radius=1),
        (0, 0, -4))
    lamp.inputs['Base Color'].default_value, lamp.inputs['IOR'].default_value = (0, 0, 0, 1), 1
    lamp.inputs['Emission Color'].default_value, lamp.inputs['Emission Strength'].default_value = white, 1
    disc, sky = bpy.data.objects['walled lamp'], scene.world.node_tree.nodes['Background'].inputs['Color']
    plain = {i.name: tuple(i.default_value) if i.type in ('RGBA', 'VECTOR') else i.default_value
        for i in sheet.inputs if i.enabled}  # Not its Weight, which no name finds
    c, n = 0.5, 1.5  # The cosine at 60 degrees and the index
    t = math.sqrt(1 - (1 - c * c) / n / n)
    F = (((c - n * t) / (c + n * t)) ** 2 + ((n * c - t) / (n * c + t)) ** 2) / 2
    grey = {'Base Color': (0.25, 0.25, 0.25, 1), 'Transmission Weight': 1, 'Roughness': 0}
    glass, leaf = {**grey, 'Base Color': white}, {'Base Color': white, 'Subsurface Weight': 1, 'IOR': 1}
    mixed = {**glass, 'Transmission Weight': 0.5, 'Metallic': 0.25, 'Subsurface Weight': 0.5}
    # Name, its inputs, tilt, lamp's radius (none: a sky of 1; below 0 a black plate's, under it), due and how far off
    rows = [('unbent', glass, 60, 0.4, (1 - F) / (1 + F), 0.01), ('grey', grey, 0, 0.4, 0.25 * 0.96 ** 2 / (1 - 1e-4),
        0.01), ('clear', glass, 60, 0, 1, 0.01), ('frosted', {**glass, 'Roughness': 0.5}, 60, 0, 1, 0.01), ('rough',
        {**glass, 'Roughness': 1}, 0, 0, 1, 0.01), ('mixed', mixed, 30, 0, 1, 0.01), ('shares passing', {**grey,
        'Transmission Weight': 0.5, 'Metallic': 0.25}, 0, 1e3, 0.375 * 0.25 * 0.96 ** 2 / (1 - 1e-4), 0.002),
        ('shares coming back', {**grey, 'Transmission Weight': 0.5, 'Metallic': 0.25, 'IOR': 1}, 0, -1e3, 0.15625, 0.002),
        ('leaf glossy', {**leaf, 'IOR': 1.5}, 30, 0, 1, 0.01), ('leaf rough', {**leaf, 'Diffuse Roughness': 1}, 30, 0, 1, 0.01),
        *((f'leaf {g}', {**leaf, 'Subsurface Anisotropy': g}, 0, 1e3, (1 + g) / 2, 0.02) for g in (0, 0.5, -0.5)),
        ('paper', {'Base Color': white, 'IOR': 1}, 0, 1e3, 0, 0),
        # Of the pane's own T, what lies within the traced medians, 4.3 and 8.1 degrees at roughness 0.3
        ('spread', {**glass, 'Roughness': 0.3}, 0, 4 * math.tan(math.radians(4.3)), 0.5 * 0.96 / 1.04, 0.05),
        ('spread tilted', {**glass, 'Roughness': 0.3}, 60, 4 * math.tan(math.radians(8.1)), 0.5 * (1 - F) / (1 + F),
        0.05)]
    def drawn(inputs, tilt, radius):
        for name, value in {**plain, **inputs, 'Thin Wall': True}.items(): sheet.inputs[name].default_value = value
        pane.rotation_euler.x, disc.hide_render, disc.scale = math.radians(tilt), not radius, (abs(radius) or 1,) * 3
        disc.location.z = -4 if abs(radius) < 100 else -0.25
        lamp.inputs['Emission Strength'].default_value = radius > 0  # Below 0 a black plate
        scene.camera.data.ortho_scale = 0.02 if 0 < radius < 1 else 0.5
        sky.default_value = (0, 0, 0, 1) if radius > 0 else white
        return render(size=16).mean()
    for preferences.device in ('OPTIX', 'VULKAN'):
        for tag, restir, light_paths in (('plain', False, False), ('restir', True, False), ('bidirectional', False,
                True)):
            scene.flex_samples, scene.flex_restir, scene.flex_light_paths = 512, restir, light_paths
            for name, inputs, tilt, radius, due, off in rows:
                seen = drawn(inputs, tilt, radius)
                print('WALLED', preferences.device, tag, name, seen, 'of', due, flush=True)
                assert abs(seen - due) <= off + 1e-4, ('thin wall', preferences.device, tag, name, seen, due)
    image = tree.nodes.new('ShaderNodeTexImage')
    image.image = bpy.data.images.new('walled', 1, 1)  # Black, then white
    tree.links.new(image.outputs['Color'], sheet.inputs['Thin Wall'])
    scene.flex_light_paths = False
    solid, seen = [], []
    for preferences.device in ('OPTIX', 'VULKAN'): solid.append(drawn(leaf, 0, 1e3))
    image.image.pixels.foreach_set(white)
    image.image.update()
    for preferences.device in ('OPTIX', 'VULKAN'): seen.append(drawn(leaf, 0, 1e3))
    print('WALLED by an image', solid, seen, flush=True)
    assert max(solid) < 0.01 and numpy.allclose(seen, 0.5, atol=0.02), ('thin wall by an image', solid, seen)
    scene, preferences.device = kept, device
    bpy.context.window.scene = scene
walled()

# Fog samples a mapped sky at its scattering vertices, FOG_SKY, but where nothing in the scene may pass a shadow ray it
# stops for a path's ray and the fog is in a closed body that passes none or right under a clear sheet that passes none,
# as sea under its surface: not under a sheet too high or too small or under a room's ceiling, not beside a pane clear
# to shadow rays alone or an object that casts no shadow, nor in the open. Subsurface scattering samples
# none either, in a skin of cutouts too, and a world of one color has none to sample
def under_sky(name):  # The scene, opened under a mapped sky, bright above, black below, its fog a unit deep up to 0
    global scene
    scene = opened(name, (0, 0, 0))
    scene.flex_restir = False
    tree = scene.world.node_tree
    picture = tree.nodes.new('ShaderNodeTexEnvironment')
    picture.image = bpy.data.images.new(name, 32, 16, float_buffer=True)
    up = numpy.maximum(numpy.sin((numpy.arange(16) + 0.5) / 16 * numpy.pi - numpy.pi / 2), 0) ** 8 * 4
    picture.image.pixels.foreach_set(numpy.dstack([numpy.repeat(up[:, None], 32, 1)] * 3 + [numpy.ones((16, 32))]
        ).astype('f').ravel())
    tree.links.new(picture.outputs['Color'], tree.nodes['Background'].inputs['Color'])
    cube = lambda bm: bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Diagonal((2, 2, 1, 1)))
    fog = shape(name + ' fog', cube, (0, 0, -0.5)).id_data
    filling = fog.nodes.new('ShaderNodeVolumeScatter')
    filling.inputs['Color'].default_value, filling.inputs['Density'].default_value = (1, 1, 1, 1), 1.5
    fog.links.new(filling.outputs[0], fog.nodes['Material Output'].inputs['Volume'])
    fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
    return fog

def water(bsdf):  # Clear, of water's IOR
    for name, value in (('Transmission Weight', 1), ('Roughness', 0), ('IOR', 1.333)):
        bsdf.inputs[name].default_value = value
    return bsdf.id_data

def fog_sky_marks():
    global scene
    shown, kept = scene, bpy.context.window.scene
    fog = under_sky('fog marks')
    def sampled():  # Whether the scene pipes the mark
        bpy.context.view_layer.update()
        piped = numpy.frombuffer(exported().requests.getvalue(), 'u4')
        return [*flex.OPS].index('FOG_SKY') in piped[11:11 + 4 * piped[2]:4] & flex.CODE
    seen, sheet = {'open': sampled()}, lambda bm: bmesh.ops.create_grid(bm, size=1)
    surface = water(shape('fog cover', sheet, (0, 0, 0.02))).nodes['Principled BSDF']
    cover = bpy.data.objects['fog cover']
    seen['covered'] = sampled()
    shape('inner fog', lambda bm: bmesh.ops.create_cube(bm, size=0.2), (0, 0, -0.5))  # Fog in the fog
    inner = bpy.data.objects['inner fog']
    inner.data.materials[0] = bpy.data.materials['fog marks fog'].copy()
    seen['inner covered'] = sampled()
    for name, change, value in (('high', 'location', (0, 0, 0.2)), ('narrow', 'scale', (0.9, 1, 1)), ('shadowless',
            'visible_shadow', False)):
        was = getattr(cover, change)
        was = was if isinstance(was, bool) else was.copy()
        setattr(cover, change, value)
        seen[name] = sampled()
        setattr(cover, change, was)
    for name, value in (('Transmission Weight', 0), ('Alpha', 0.5), ('IOR', 1)):  # A ceiling; clear to shadow rays
        was, surface.inputs[name].default_value = surface.inputs[name].default_value, value
        seen[name] = sampled()
        surface.inputs[name].default_value = was
    lamp = add(bpy.data.lights.new('fog lamp', 'POINT'), (5, 0, 0))
    lamp.data.use_shadow = False
    seen['lamp'] = sampled()
    bpy.data.objects.remove(lamp)
    leaf = shape('fog leaf', sheet, (5, 0, 0))  # A cutout, which paths and shadow rays pass alike
    leaf.inputs['Alpha'].default_value = 0.5
    seen['leaf'] = sampled()
    bpy.data.objects.remove(bpy.data.objects['fog leaf'])
    pane = shape('fog pane', sheet, (5, 0, 0)).id_data  # Clear to shadow rays alone, anywhere in the scene
    mixed, black, clear, rays = (pane.nodes.new('ShaderNode' + kind) for kind in ('MixShader', 'BsdfDiffuse',
        'BsdfTransparent', 'LightPath'))
    for output, input in ((rays.outputs['Is Shadow Ray'], mixed.inputs[0]), (black.outputs[0], mixed.inputs[1]),
            (clear.outputs[0], mixed.inputs[2]), (mixed.outputs[0], pane.nodes['Material Output'].inputs['Surface'])):
        pane.links.new(output, input)
    seen['pane'] = sampled()
    bpy.data.objects.remove(bpy.data.objects['fog pane'])
    twin = add(cover.data, (0, 0, 0.02))  # The cover another object of its mesh, itself aside
    cover.location.x = 9
    seen['linked cover'] = sampled()
    bpy.data.objects.remove(cover), bpy.data.objects.remove(twin)
    seen['uncovered'] = sampled()
    glass = water(fog.nodes['Principled BSDF'])  # The outer fog in a body of glass, closed
    glass.links.new(glass.nodes['Principled BSDF'].outputs[0], glass.nodes['Material Output'].inputs['Surface'])
    seen['bodies'] = sampled()
    bpy.data.objects.remove(inner)
    glass.links.remove(glass.nodes['Material Output'].inputs['Volume'].links[0])
    glass.nodes['Principled BSDF'].inputs['Transmission Weight'].default_value = 0
    glass.nodes['Principled BSDF'].inputs['Subsurface Weight'].default_value = 1
    seen['skin'] = sampled()
    glass.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.5
    seen['thin skin'] = sampled()
    scene.world.node_tree.links.remove(scene.world.node_tree.nodes['Background'].inputs['Color'].links[0])
    seen['plain sky'] = sampled()
    scene, bpy.context.window.scene = shown, kept
    due = {'open', 'high', 'narrow', 'shadowless', 'Transmission Weight', 'Alpha', 'IOR', 'pane', 'uncovered'}
    assert {name for name, mark in seen.items() if mark} == due, ('fog sky marks', seen)
fog_sky_marks()

# A pool of fog under water sends a mapped sky's light back alike with the mark and without, within four errors of the
# mean of their pixels' differences, itself under 1%, on both backends, also through a hole in the water, whose fog the
# sky's samples reach, a soft lamp above it, which both kinds of rays pass: without them noisier, no darker
def covered_pool():
    global scene
    shown, kept, device, rule = scene, bpy.context.window.scene, preferences.device, flex.shaded_fog
    under_sky('pool')
    scene.flex_samples = 1024
    scene.camera = add(bpy.data.cameras.new('pool'), (0, 0, 3))
    scene.camera.data.type, scene.camera.data.ortho_scale = 'ORTHO', 1.6
    grid = lambda bm: bmesh.ops.create_grid(bm, x_segments=10, y_segments=10, size=1)
    def holed(bm):
        grid(bm)
        bmesh.ops.delete(bm, geom=[face for face in bm.faces if max(map(abs, face.calc_center_median()[:2])) < 0.4],
            context='FACES')
    for name, create in (('whole', grid), ('holed', holed)):
        water(shape('pool ' + name, create, (0, 0, 0.02)))
        if name == 'holed':
            lamp = add(bpy.data.lights.new('pool', 'POINT'), (0, 0, 1)).data
            lamp.energy, lamp.shadow_soft_size = 0.1, 0.2
        for preferences.device in ('OPTIX', 'VULKAN'):
            pictures = []
            for flex.shaded_fog in (lambda *given: False, rule):
                pictures.append(render().mean(-1))
            sampled, phased = pictures
            apart, light = phased - sampled, sampled.mean()
            error = apart.std() / apart.size ** 0.5
            noise = [float(numpy.diff(picture, axis=1).std() / 2 ** 0.5 / light) for picture in pictures]
            print('POOL', preferences.device, name, 'light', light, 'apart', apart.mean() / light, 'error', error
                / light, 'noise with the samples', noise[0], 'without', noise[1], flush=True)
            assert light > 0.01 and error < 0.01 * light and abs(apart.mean()) < 4 * error, ('pool', preferences.device,
                name, light, apart.mean(), error)
        bpy.data.objects.remove(bpy.data.objects['pool ' + name])
    scene, bpy.context.window.scene, preferences.device, flex.shaded_fog = shown, kept, device, rule
covered_pool()

# A pixel's light keeps its mean however many samples it takes: at 65536 of them, each of which sees a plain world alone,
# it reads the world's color. Added up in one 32-bit sum, whose steps grow with it, 0.1 came out 6.2e-4 too bright and 0.7
# 6.5e-4 too dark, and 1e-2 so at 1048576 samples, which take minutes here
def many_samples():
    shown, kept = bpy.context.window.scene, preferences.device
    grey = opened('many samples', (0.1, 0.7, 0.018))
    grey.render.resolution_x = grey.render.resolution_y = 8
    grey.render.image_settings.color_depth = '32'
    grey.flex_samples, grey.flex_paths, grey.flex_restir, grey.flex_denoise = 65536, 1, False, False
    grey.camera = add(bpy.data.cameras.new('many samples'), (0, 0, 0), into=grey)
    for preferences.device in ('OPTIX', 'VULKAN'):
        off = render(grey, 8).astype(float).mean((0, 1)) / numpy.float32((0.1, 0.7, 0.018)) - 1
        print('MANY SAMPLES', preferences.device, 'off by', off, flush=True)
        assert abs(off).max() < 5e-5, ('many samples', preferences.device, off)
    bpy.context.window.scene, preferences.device = shown, kept
many_samples()

# A sun of half a degree in a black sky, through water whose noise's bump leaves its caustics to paths: fog under it, seen
# level, and a matte floor, by High Fidelity Caustics of the light one scattering brings, within 3 %, and of less noise
# than its mean, where paths that meet the sun by chance have 28 times it, on both backends
# A ray leaves the water by sin(i) = n sin(t), T of its light let through, of its radiance as Flex's paths have it, which
# keep it across the face: E = L W T cos(i) / n^2 on a level face, W the sun's solid angle, L its radiance
# The floor, of albedo a: a / PI E. Fog of extinction s, scattering c, at depth D, up to 30 units on:
# c / s p(mu) E / cos(t) exp(-s D / cos(t)) (1 - exp(-30 s))
def rippled_sun():
    global scene
    shown, kept, device = scene, bpy.context.window.scene, preferences.device
    n, i, c, s, g, depth = 1.333, math.radians(35), 0.1, 0.3, 0.6, 2
    scene = opened('ripples', (0, 0, 0))
    scene.flex_restir, scene.flex_manifold, scene.cycles.volume_bounces, scene.cycles.diffuse_bounces = False, True, 1, 1
    y, x = numpy.mgrid[:1024, :2048]
    height, around = ((y + 0.5) / 1024 - 0.5) * math.pi, (0.5 - (x + 0.5) / 2048) * 2 * math.pi
    disc = numpy.cos(height) * numpy.sin(around) * math.sin(i) + numpy.sin(height) * math.cos(i) > math.cos(math.radians(
        0.5))
    tree = scene.world.node_tree
    picture = tree.nodes.new('ShaderNodeTexEnvironment')
    picture.image = bpy.data.images.new('ripples', 2048, 1024, float_buffer=True, is_data=True)
    picture.image.pixels.foreach_set(numpy.dstack([disc * 1e4] * 3 + [numpy.ones(disc.shape)]).astype('f').ravel())
    tree.links.new(picture.outputs['Color'], tree.nodes['Background'].inputs['Color'])
    nodes, links = (tree := water(shape('ripples water', lambda bm: bmesh.ops.create_grid(bm, size=30), (0, 0, 0.01)))
        ).nodes, tree.links
    nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.05
    nodes['Principled BSDF'].inputs['Base Color'].default_value = (1, 1, 1, 1)
    noise, bump = nodes.new('ShaderNodeTexNoise'), nodes.new('ShaderNodeBump')
    for name, value in (('Scale', 14), ('Detail', 6)): noise.inputs[name].default_value = value
    for name, value in (('Strength', 0.08), ('Distance', 0.004)): bump.inputs[name].default_value = value
    links.new(nodes.new('ShaderNodeTexCoord').outputs['Object'], noise.inputs['Vector'])
    links.new(noise.outputs[0], bump.inputs['Height'])
    links.new(bump.outputs['Normal'], nodes['Principled BSDF'].inputs['Normal'])
    t = math.asin(math.sin(i) / n)
    passed = 1 - (math.sin(i - t) ** 2 / math.sin(i + t) ** 2 + math.tan(i - t) ** 2 / math.tan(i + t) ** 2) / 2
    lit = 1e4 * (disc * numpy.cos(height)).sum() * (math.pi / 1024) ** 2 * passed * math.cos(i) / n ** 2
    phase = (1 - g * g) / (4 * math.pi * (1 + g * g) ** 1.5)  # Across the view, mu = 0
    dues = {'floor': 0.8 / math.pi * lit, 'fog': c / s * phase * lit / math.cos(t) * math.exp(-s * depth / math.cos(t))
        * (1 - math.exp(-30 * s))}
    floor = shape('ripples floor', lambda bm: bmesh.ops.create_grid(bm, size=30), (0, 0, -depth)).id_data
    diffuse = floor.nodes.new('ShaderNodeBsdfDiffuse')
    diffuse.inputs['Color'].default_value = (0.8, 0.8, 0.8, 1)
    floor.links.new(diffuse.outputs[0], floor.nodes['Material Output'].inputs['Surface'])
    scene.camera = add(bpy.data.cameras.new('ripples'), (0, 0, -1), (0.3, 0, 0))
    scene.camera.data.angle = 1.2  # Wide: the ripples focus and thin the sun over some centimetres
    for name, due in dues.items():
        if name == 'fog':
            bpy.data.objects.remove(bpy.data.objects['ripples floor'])
            fog = shape('ripples fog', lambda bm: bmesh.ops.create_cube(bm, size=60), (0, 0, -30)).id_data
            both, take, spread = [fog.nodes.new('ShaderNode' + kind) for kind in ('AddShader', 'VolumeAbsorption',
                'VolumeScatter')]
            take.inputs['Color'].default_value, take.inputs['Density'].default_value = (0, 0, 0, 1), s - c
            for key, value in (('Color', (1, 1, 1, 1)), ('Density', c), ('Anisotropy', g)):
                spread.inputs[key].default_value = value
            fog.links.new(take.outputs[0], both.inputs[0]), fog.links.new(spread.outputs[0], both.inputs[1])
            fog.links.new(both.outputs[0], fog.nodes['Material Output'].inputs['Volume'])
            fog.links.remove(fog.nodes['Material Output'].inputs['Surface'].links[0])
            scene.camera.location, scene.camera.rotation_euler = (0, 0, -depth), (math.pi / 2, 0, -math.pi / 2)
            scene.camera.data.angle = 0.05
        # Bidirectional aims its camera rays from both fog and surfaces, by one density both its subpaths ask of a point.
        # Holding the path tracer's own strategies at equal samples, Bidirectional on floor may not be noisier than path
        # tracing: over 64x64 pixels the sample std's relative SE is 1 / sqrt(2 * 4096) ~ 1.1% (still <5% with ripple
        # correlation), so 1.2x path-tracing noise gives clear margin while catching un-aimed BDPT (~3.2x).
        for preferences.device in ('OPTIX', 'VULKAN'):
            pt_noise = None
            for scene.flex_light_paths in (False, True):
                pixels = render().mean(-1)
                rel = pixels.std() / pixels.mean()
                print('RIPPLED SUN', preferences.device, name, scene.flex_light_paths, 'over due', pixels.mean() / due,
                    'noise', rel, flush=True)
                assert abs(pixels.mean() / due - 1) < 0.03 and pixels.std() < pixels.mean(), ('rippled sun', name,
                    preferences.device, scene.flex_light_paths, pixels.mean(), due, pixels.std())
                if not scene.flex_light_paths: pt_noise = rel
                elif name == 'floor':
                    assert rel <= 1.2 * pt_noise, ('rippled sun floor noise', preferences.device, rel, pt_noise)
    # Flat bumped water over a floor in absorbing fog (vol_b=0, diff_b=1): check BDPT agrees with PT on the mean
    scene.cycles.volume_bounces, scene.cycles.diffuse_bounces, scene.flex_light_bounces = 0, 1, 4
    nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.0
    noise.inputs['Detail'].default_value, bump.inputs['Strength'].default_value = 0, 1e-4
    bpy.data.objects['ripples fog'].location = (0, 0, -30.2)
    take.inputs['Density'].default_value, spread.inputs['Density'].default_value = 0.05, 0.25
    floor = shape('ripples floor', lambda bm: bmesh.ops.create_grid(bm, size=30), (0, 0, -depth)).id_data
    diffuse = floor.nodes.new('ShaderNodeBsdfDiffuse')
    diffuse.inputs['Color'].default_value = (0.8, 0.8, 0.8, 1)
    floor.links.new(diffuse.outputs[0], floor.nodes['Material Output'].inputs['Surface'])
    scene.camera.location, scene.camera.rotation_euler, scene.camera.data.angle = (0, -1.5, -0.8), (1.2, 0, 0), 1.0
    scene.render.resolution_x = scene.render.resolution_y = 96
    scene.flex_samples = 4096
    for preferences.device in ('OPTIX', 'VULKAN'):
        pair = []
        for scene.flex_light_paths in (False, True): pair.append(render(None, 96).mean(-1))
        ratio = pair[1].mean() / pair[0].mean()
        print('RIPPLED SUN FLAT', preferences.device, 'pt', pair[0].mean(), 'bd', pair[1].mean(), 'ratio', ratio, flush=True)
        assert abs(ratio - 1) < 0.002, ('rippled sun flat', preferences.device, pair[0].mean(), pair[1].mean(), ratio)
    scene, bpy.context.window.scene, preferences.device = shown, kept, device
rippled_sun()

# An area lamp of a spread turned under a parent scaled by 2 along x is sheared: its face stands 36.87 degrees off its
# axis. A plate 2 m along the axis reflects P / pi^2 tan(h) / (tan(h) - h) cos(36.87) / 2^2, h half the spread, as the
# lamp and the view are too small to leave the axis by more than 0.3 % of it; one behind the axis, which the face still
# shows itself to, gets nothing. Path traced and by light paths too, none of its samples of another light
def sheared_lamp():
    global scene
    shown, kept, device = scene, bpy.context.window.scene, preferences.device
    scene = opened('sheared lamp', (0, 0, 0))
    scene.flex_samples, scene.flex_restir, scene.flex_denoise = 64, False, False
    lamp = add(bpy.data.lights.new('sheared lamp', 'AREA'), (0, 0, 0), (0, math.pi / 4, 0))
    lamp.data.shape, lamp.data.size, lamp.data.energy, lamp.data.spread = 'DISK', 0.004, 100, math.pi / 3
    lamp.parent = bpy.data.objects.new('sheared lamp parent', None)
    scene.collection.objects.link(lamp.parent)
    lamp.parent.scale = 2, 1, 1
    plane('sheared plate', 0).inputs['Base Color'].default_value = (1, 1, 1, 1)
    plate, scene.camera = bpy.data.objects['sheared plate'], add(bpy.data.cameras.new('sheared lamp'), (0, 0, 0))
    scene.camera.data.angle = 0.004
    half = math.pi / 6
    due = 100 / math.pi ** 2 * math.tan(half) / (math.tan(half) - half) * 0.8 / 4
    for preferences.device in ('OPTIX', 'VULKAN'):
        for along, expected in (((-2, 0, -1), due), ((1, 0, -1), 0)):
            along = Vector(along).normalized()
            plate.location, scene.camera.location = 2 * along, along
            plate.rotation_euler = scene.camera.rotation_euler = along.to_track_quat('-Z', 'Y').to_euler()
            for scene.flex_light_paths in (False, True):
                seen = render().mean()
                print('SHEARED LAMP', preferences.device, scene.flex_light_paths, seen, expected, flush=True)
                assert abs(seen - expected) <= 0.01 * expected, ('sheared lamp', preferences.device,
                    scene.flex_light_paths, seen, expected)
    scene, bpy.context.window.scene, preferences.device = shown, kept, device
sheared_lamp()

# A clear ball without a bump over a bumped plate, a lamp of radius 0.1 above it: once a scene has a bump, Bidirectional
# told which side of a groove light had met on glass by its normals, which there are one but for rounding, and took the
# side never met at its chance, 3e-8: pixels past a million. Nothing seen outshines the lamp, P / (4 pi^2 r^2), and both
# tracers read one mean, though path tracing finds the lamp through the ball by chance alone
def groove_sides():
    global scene
    shown, kept, device = scene, bpy.context.window.scene, preferences.device
    scene = opened('groove sides', (0, 0, 0))
    scene.flex_restir, scene.flex_samples = False, 16384
    plate = shape('groove plate', lambda bm: bmesh.ops.create_grid(bm, size=1), (0, 0, 0))
    for name, value in (('Base Color', (0.8, 0.8, 0.8, 1)), ('Roughness', 1), ('Specular IOR Level', 0)):
        plate.inputs[name].default_value = value
    nodes, links = plate.id_data.nodes, plate.id_data.links
    noise, bump = nodes.new('ShaderNodeTexNoise'), nodes.new('ShaderNodeBump')
    noise.inputs['Scale'].default_value, bump.inputs['Distance'].default_value = 40, 0.02
    links.new(nodes.new('ShaderNodeTexCoord').outputs['Object'], noise.inputs['Vector'])
    links.new(noise.outputs[0], bump.inputs['Height']), links.new(bump.outputs['Normal'], plate.inputs['Normal'])
    ball = shape('groove ball', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=0.3),
        (0.1, 0.2, 0.5), (0.3, 0.2, 0.1))
    for name, value in (('Transmission Weight', 1), ('Roughness', 0), ('IOR', 1.5)):
        ball.inputs[name].default_value = value
    bpy.data.meshes['groove ball'].shade_smooth()
    data = bpy.data.lights.new('groove lamp', 'POINT')
    data.energy, data.shadow_soft_size = 4 * math.pi ** 2 * 0.1 ** 2 * 100, 0.1  # Its own radiance 100
    add(data, (0.3, 0.1, 1.6))
    scene.camera = add(bpy.data.cameras.new('groove sides'), (0, -1.2, 0.9), (0.95, 0, 0))
    scene.camera.data.angle = 0.8
    for preferences.device in ('OPTIX', 'VULKAN'):
        means = []
        for scene.flex_light_paths in (False, True):
            pixels = render()
            means.append(pixels.mean())
            print('GROOVE SIDES', preferences.device, scene.flex_light_paths, 'mean', pixels.mean(), 'brightest',
                pixels.max(), flush=True)
            assert pixels.max() < 110, ('groove sides', preferences.device, scene.flex_light_paths, pixels.max())
        assert numpy.isclose(*means, rtol=0.02), ('groove sides', preferences.device, means)
    scene, bpy.context.window.scene, preferences.device = shown, kept, device
groove_sides()
# A matte table seen and lit through a slab of glass, by a small ball lamp above it, where no light ray of
# Bidirectional's joins the camera: High Fidelity Caustics brings that light there too, of the mean it brings to paths,
# and at the same samples far below the noise of a chance hit; through glass that parts colours as well, each colour by
# itself. Beside it, where the table is seen itself, the switch changes at most one pixel in fifty
def seen_caustic():
    global scene
    shown, kept, device = scene, bpy.context.window.scene, preferences.device
    for abbe in (0, 59):
        scene = opened(f'seen caustic {abbe}', (0, 0, 0))
        scene.flex_restir, scene.flex_denoise, scene.flex_samples = False, False, 1024
        shape('seen table', lambda bm: bmesh.ops.create_grid(bm, size=4), (0, 0, 0)).inputs['IOR'].default_value = 1
        glass = shape('seen slab', lambda bm: bmesh.ops.create_cube(bm, size=1, matrix=Matrix.Diagonal((2, 2, 0.3,
            1))), (0, 0, 0.5))
        for name, value in (('Base Color', (1, 1, 1, 1)), ('Roughness', 0), ('IOR', 1.518), ('Transmission Weight', 1),
                ('Transmission Dispersion Scale', abbe > 0), ('Transmission Dispersion Abbe Number', abbe or 59)):
            glass.inputs[name].default_value = value
        lamp = bpy.data.lights.new('seen lamp', 'POINT')
        lamp.shadow_soft_size, lamp.energy = 0.12, 100
        add(lamp, (0.5, 0.3, 3))
        scene.camera = add(bpy.data.cameras.new('seen caustic'), (0, -0.9, 1.9), (math.atan2(0.9, 1.6), 0, 0))
        scene.camera.data.angle = 0.3
        for preferences.device in ('OPTIX', 'VULKAN'):
            seen = {}
            for scene.flex_light_paths, scene.flex_manifold in ((False, True), (True, False), (True, True)):
                seen[scene.flex_light_paths, scene.flex_manifold] = render()
            means = [image.mean((0, 1)) for image in seen.values()]
            noises = [numpy.diff(image.mean(2)).var() for image in seen.values()]
            print('SEEN CAUSTIC', preferences.device, 'Abbe', abbe, *means, 'noises', *noises, flush=True)
            assert numpy.allclose(means[2], means[0], rtol=0.03 if abbe else 0.015), ('caustic seen through glass',
                preferences.device, abbe, means)  # Of the path tracer's noise in each colour apart, some 1 % there
            assert noises[2] * 8 < noises[1], ('noise of a caustic seen through glass', preferences.device, abbe,
                noises)
        if abbe: continue
        scene.camera.location, scene.camera.rotation_euler = (3, 0, 2), (0, 0, 0)  # Past the slab's edge
        for preferences.device in ('OPTIX', 'VULKAN'):
            beside = []
            for scene.flex_manifold in (False, True): beside.append(render())
            unlike = (beside[0] != beside[1]).any(2).mean()
            print('BESIDE THE CAUSTIC', preferences.device, 'pixels unlike', unlike, beside[1].mean(), flush=True)
            assert unlike < 0.02 and beside[1].mean() > 0, ('light rays beside a caustic seen through glass',
                preferences.device, unlike)
    scene, bpy.context.window.scene, preferences.device = shown, kept, device
seen_caustic()

# Glass that parts light widely before bright bars, a pixel's wavelength taken at its first facet where its last paths
# parted too wide (gather.cu), which regenerating launches alone know: the picture's colours are those of launches of two
# paths a pixel, which never regenerate, in each eighth of it, and no noisier. Waves and single launches of one path are as
# those: such a picture hangs on how it was launched by its noise alone, not by its mean. Each tile's difference over its
# own pixels' noise has a mean square of 1 where noise is all there is, of 192 tiles and colours within 0.1: 1.5 is 5 SD
def foreseen_parting():
    global scene
    shown, kept, device, was, told = scene, bpy.context.window.scene, preferences.device, flex.Flex.answer, []
    def answered(self, *args, **named):  # Each answer's samples regenerated
        result = was(self, *args, **named)
        told.append(self.regenerated)
        return result
    scene, preferences.device = opened('foreseen parting', (0.1, 0.1, 0.1)), 'OPTIX'
    scene.flex_restir, scene.flex_denoise = False, False
    ball = shape('foreseen ball', lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=64, v_segments=32, radius=1),
        (0, 0, 0))
    for name, value in (('Transmission Weight', 1), ('Roughness', 0), ('IOR', 1.5), ('Transmission Dispersion Scale', 1),
            ('Transmission Dispersion Abbe Number', 5)):
        ball.inputs[name].default_value = value
    bpy.data.meshes['foreseen ball'].shade_smooth()
    for k in range(5):
        bar = shape(f'foreseen bar {k}', lambda bm: bmesh.ops.create_grid(bm, size=1), (k - 2, 0, -3))
        bpy.data.objects[f'foreseen bar {k}'].scale = 0.15, 6, 1
        bar.inputs['Emission Color'].default_value, bar.inputs['Emission Strength'].default_value = (1, 1, 1, 1), 4
    scene.camera = add(bpy.data.cameras.new('foreseen parting'), (0, 0, 4))
    scene.camera.data.angle, flex.Flex.answer, seen = 0.45, answered, {}
    os.environ['FLEX_WAVE'], scene.render.use_persistent_data, began = 'off', True, time.time()  # Regenerating, or alone
    while not told or told[-1] < scene.flex_samples / 2:  # Until the renderer kept has its module
        assert time.time() - began < 120, ('foreseen parting module', told[-1:])
        for scene.camera.data.angle in (0.44, 0.45): render()  # Another view between, as one with its samples traces none
    for scene.flex_paths, scene.flex_samples in ((1, 16384), (2, 8192), (1, 256), (2, 128)):
        told.clear()
        seen[scene.flex_paths, scene.flex_samples] = render()
        print('FORESEEN', scene.flex_paths, scene.flex_samples, 'regenerated', told[-1], 'mean', seen[scene.flex_paths,
            scene.flex_samples].mean((0, 1)), flush=True)
        assert (told[-1] > 0.5 * scene.flex_samples) == (scene.flex_paths == 1), ('foreseen parting launches', told[-1])
    del os.environ['FLEX_WAVE']
    scene.render.use_persistent_data = False
    flex.Flex.answer, scene, bpy.context.window.scene, preferences.device = was, shown, kept, device
    tiles = lambda image: image.reshape(8, len(image) // 8, 8, len(image) // 8, 3).mean((1, 3))
    foreseen, plain, edge = seen[1, 16384], seen[2, 8192], SIZE // 8
    off = foreseen - plain
    spread = tiles((off - numpy.kron(tiles(off), numpy.ones((edge, edge, 1)))) ** 2) / (edge ** 2 - 1)
    apart = (tiles(off) ** 2 / numpy.maximum(spread, 1e-14)).mean()
    noise = [numpy.sqrt(((seen[way] - (foreseen + plain) / 2) ** 2).mean((0, 1))) for way in ((1, 256), (2, 128))]
    print('FORESEEN tiles apart by', apart, 'of their noise squared, at most', numpy.abs(tiles(foreseen) / tiles(plain) - 1)
        .max(), 'noise', *noise, flush=True)
    assert numpy.allclose(foreseen.mean((0, 1)), plain.mean((0, 1)), rtol=0.003) and apart < 1.5, ('foreseen parting',
        foreseen.mean((0, 1)), plain.mean((0, 1)), apart)
    assert (noise[0] < 1.1 * noise[1]).all(), ('foreseen parting noise', noise)
foreseen_parting()

# The glow of a Principled BSDF passes its own coat and sheen on its way out, seen head on, at 60 and 80 degrees,
# within 1 %, and at 60 by the light it throws on a small white tile, by paths, with ReSTIR and by Bidirectional, over
# the same without a coat. Due: a smooth coat of IOR 1.5, its tint and one whose own normal leans, by Fresnel's
# equations, 1 - F times the tint; a sheen of 0.5 by a sum over the hemisphere of Estevez and Kulla's D and Neubelt's
# V, apart from the kernels, to which its white sky, read without the glow from a million samples, agrees within
# 0.0003; it over a coat by rays followed between both, at 80 degrees left to a test of its own; a layer's weight
# mixes that with 1, a Mix Shader halves it, and an Emission added beside a coat keeps all. Not held here: a sheen
# over a coat that leans away is still up to 0.11 too bright
def glow_under_layers():
    global scene
    shown, kept, device = scene, bpy.context.window.scene, preferences.device
    def passes(angle):  # What a smooth face of IOR 1.5 lets through
        a, b = math.cos(angle), math.sqrt(1 - math.sin(angle) ** 2 / 2.25)
        return 1 - (((a - 1.5 * b) / (a + 1.5 * b)) ** 2 + ((1.5 * a - b) / (1.5 * a + b)) ** 2) / 2
    def square(name, angle, place, coat, tint=(1, 1, 1), sheen=0, strength=1, beside=None, seen=None):
        glow = shape(name, lambda bm: bmesh.ops.create_grid(bm, size=0.02), place, (0, angle, 0))
        for input, value in (('Base Color', (0, 0, 0, 1)), ('Specular IOR Level', 0), ('IOR', 1), ('Coat IOR', 1.5), (
                'Coat Roughness', 0), ('Coat Weight', coat), ('Coat Tint', (*tint, 1)), ('Sheen Weight', sheen), (
                'Sheen Roughness', 0.5), ('Emission Color', (1, 1, 1, 1)), ('Emission Strength', strength)):
            glow.inputs[input].default_value = value
        bpy.data.objects[name].scale.x = 1 / math.cos(angle)  # Seen as wide
        nodes, links = glow.id_data.nodes, glow.id_data.links
        if seen is not None:  # The coat's own normal leans, so that the view meets it at this angle
            normal = nodes.new('ShaderNodeCombineXYZ')
            normal.inputs[0].default_value, normal.inputs[2].default_value = math.sin(seen), math.cos(seen)
            links.new(normal.outputs[0], glow.inputs['Coat Normal'])
        if beside:
            both, other = nodes.new(f'ShaderNode{beside[0]}'), nodes.new(f'ShaderNode{beside[1]}')
            other.inputs['Color'].default_value = (1, 1, 1, 1) if beside[1] == 'Emission' else (0, 0, 0, 1)
            links.new(glow.outputs[0], both.inputs[-2]), links.new(other.outputs[0], both.inputs[-1])
            links.new(both.outputs[0], nodes['Material Output'].inputs['Surface'])
    scene = opened('glow under layers', (0, 0, 0))
    scene.flex_restir, scene.flex_denoise, scene.cycles.max_bounces, scene.flex_samples = False, False, 1, 1024
    angles, tint = [math.radians(angle) for angle in (0, 60, 80)], numpy.array((0.5, 0.8, 1))
    kinds = (('bare', lambda let, soft: 1, dict(coat=0)), ('coat', lambda let, soft: let, dict(coat=1)),
        ('tinted coat', lambda let, soft: let * tint, dict(coat=1, tint=tint)),
        ('half a coat', lambda let, soft: (1 + let) / 2, dict(coat=0.5)),
        ('coat, mixed', lambda let, soft: let / 2, dict(coat=1, beside=('MixShader', 'BsdfDiffuse'))),
        ('sheen', lambda let, soft: soft, dict(coat=0, sheen=0.5)),
        ('sheen over a coat', lambda let, soft: {0.9583: 0.9212, 0.8664: 0.799}.get(soft), dict(coat=1, sheen=0.5)),
        ('coat beside an Emission', lambda let, soft: 1, dict(coat=1, strength=0, beside=('AddShader', 'Emission'))))
    leaning = 3, 2  # In place of half a coat at 80 degrees, a coat leaning 30 degrees to the view
    for k, angle in enumerate(angles):  # Each angle's far from the others, whose light none of its own meets
        for j, (kind, _, given) in enumerate(kinds):
            if (j, k) == leaning: given = dict(coat=1, seen=math.radians(50))
            square(f'glow {kind} {k}', angle, (100 * k, j / 20, 0), **given)
    for x, coat in ((300, 0), (400, 1)):  # Two tiles, each lit by a square of its own
        square(f'glow lamp {coat}', angles[1], (x, 0, 0), coat)
        tile = shape(f'glow tile {coat}', lambda bm: bmesh.ops.create_grid(bm, size=0.01), (x, 0, 1), (math.pi, 0, 0))
        tile.inputs['Base Color'].default_value, tile.inputs['IOR'].default_value = (1, 1, 1, 1), 1
    scene.camera = add(bpy.data.cameras.new('glow under layers'), (0, 0, 0))
    scene.camera.data.ortho_scale, scene.camera.data.angle, scene.camera.data.clip_start = 0.4, 0.004, 0.001
    failed = []
    for preferences.device in ('OPTIX', 'VULKAN'):
        def judged(name, k, seen, due):
            print('GLOW', preferences.device, name, round(math.degrees(angles[k])), seen, 'due', due, flush=True)
            if not numpy.allclose(seen, due, *((0, 0.01) if 'sheen' in name else (0.01, 0))):
                failed.append((preferences.device, name, k, seen, due))
        scene.flex_light_paths = scene.flex_restir = False
        scene.camera.data.type, scene.camera.rotation_euler.x = 'ORTHO', 0
        for k, soft in enumerate((0.9583, 0.8664, 0.7618)):
            scene.camera.location = 100 * k, 0.175, 1
            image = render()
            for j, (kind, due, _) in enumerate(kinds):
                if (j, k) == leaning: kind, value = 'leaning coat', passes(math.radians(50))
                else: value = due(passes(angles[k]), soft)
                if value is not None: judged(kind, k, image[8 * j + 3:8 * j + 5, 31:33].mean((0, 1)), value)
        scene.camera.data.type, scene.camera.rotation_euler.x = 'PERSP', math.pi  # Or light paths fall back
        for way, scene.flex_light_paths, scene.flex_restir in (('paths', False, False), ('ReSTIR', False, True), (
                'Bidirectional', True, False)):
            lit = []
            for scene.camera.location in ((300, 0, 0.5), (400, 0, 0.5)): lit.append(render().mean((0, 1)))
            judged('a tile by ' + way, 1, lit[1] / lit[0], passes(angles[1]))
    assert not failed, ('glow under layers', failed)
    scene, bpy.context.window.scene, preferences.device = shown, kept, device
glow_under_layers()
