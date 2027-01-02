# The warnings of settings Flex passes over that change Cycles' picture (#498 to #501, #505), and none where they change
# nothing: run on the processor alone, without a renderer or an installed build, by
# blender -b --factory-startup --python-exit-code 1 -P src/test_deferred_warnings.py
import bpy, concurrent.futures, importlib.util, io, os, sys, types
SOURCE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '__init__.py')
MODES = 'VIEWPORT', 'RENDER'
spec = importlib.util.spec_from_file_location('flex_warnings', SOURCE, submodule_search_locations=[])
flex = sys.modules[spec.name] = importlib.util.module_from_spec(spec)
spec.loader.exec_module(flex)
flex.pool = flex.readers = concurrent.futures.ThreadPoolExecutor(2)  # As register() sets them, which asks for a card
for name, prop in flex.PROPERTIES.items(): setattr(bpy.types.Scene, name, prop)
for name, prop in flex.WORLD_PROPERTIES.items(): setattr(bpy.types.World, name, prop)

def named(mode):  # What an export of the scene names
    graph = bpy.context.evaluated_depsgraph_get()
    flex.Flex.start(types.SimpleNamespace(visible=(), requests=io.BytesIO(), denoising=0, manifold=0),
        types.SimpleNamespace(scene_eval=graph.scene_eval, scene=graph.scene, mode=mode, updates=[],
        object_instances=graph.object_instances, view_layer=graph.view_layer))
    return set(flex.SKIPPED)

def world(**seen):  # The default world, hidden from rays as given
    for kind, shown in seen.items(): setattr(bpy.context.scene.world.cycles_visibility, kind, shown)

def textured(tiled, packed=False, saved=False, linked=True):  # An image on the default cube
    image = bpy.data.images.new('texture', 4, 4, tiled=tiled)
    if saved:
        image.filepath_raw, image.file_format = bpy.app.tempdir + 'texture' + '.<UDIM>' * tiled + '.png', 'PNG'
        image.save()
        image.source = 'TILED' if tiled else 'FILE'
    if packed: image.pack()
    tree = bpy.data.materials['Material'].node_tree
    (node := tree.nodes.new('ShaderNodeTexImage')).image = image
    if linked: tree.links.new(node.outputs['Color'], tree.nodes['Principled BSDF'].inputs['Base Color'])
    made = image.source == 'TILED', bool(image.packed_files)
    assert made == (tiled, packed), ('texture', image.source, made)

def linked(kind, held=True, nested=False, hidden=False):  # The default lamp, to a collection of the default cube
    outer = inner = bpy.data.collections.new('linked')
    if nested: outer.children.link(inner := bpy.data.collections.new('nested'))
    if held: inner.objects.link(bpy.data.objects['Cube'])
    setattr(bpy.data.objects['Light'].light_linking, kind + '_collection', outer)
    bpy.data.objects['Light'].hide_viewport = hidden

def strands(shape=None, sizes=(3,), hidden=False):  # A curves object, drawn in the scene's shape or the one given
    data = bpy.data.hair_curves.new('strands')
    if sizes: data.add_curves(sizes)
    bpy.context.scene.collection.objects.link(ob := bpy.data.objects.new('strands', data))
    ob.hide_render = ob.hide_viewport = hidden
    if shape: bpy.context.scene.cycles_curves.shape = shape

def particles(kind='HAIR', shown=True, count=5):  # On the default cube
    (cube := bpy.data.objects['Cube']).modifiers.new('hair', 'PARTICLE_SYSTEM')
    cube.particle_systems[0].settings.type = kind
    cube.particle_systems[0].settings.count = count
    cube.modifiers['hair'].show_viewport = cube.modifiers['hair'].show_render = shown

def scene(**values):  # The default one's Cycles settings
    for name, value in values.items(): setattr(bpy.context.scene.cycles, name, value)

def dark(kept):  # Worlds as a Cornell box has them: black, or none
    if kept: bpy.context.scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0, 0, 0, 1)
    else: bpy.context.scene.world = None

CURVES = 'curve shape {} (subdivisions 2, rendered as THICK_LINEAR)'
CASES = [('default scene', lambda: None, None), ('black world', lambda: dark(True), None),
    ('no world', lambda: dark(False), None),
    *((f'#498 world hidden from {kind}', lambda kind=kind: world(**{kind: False}),
        "the ray visibility of world 'World'") for kind in ('camera', 'diffuse', 'glossy', 'transmission', 'scatter')),
    ('#499 UDIM', lambda: textured(True), "'Image Texture' (UDIM tiles) of 'Material'"),
    ('#499 UDIM files', lambda: textured(True, saved=True), "'Image Texture' (UDIM tiles) of 'Material'"),
    ('#499 packed UDIM', lambda: textured(True, True, True), "'Image Texture' (UDIM tiles) of 'Material'"),
    ('#499 UDIM read by nothing', lambda: textured(True, linked=False), None),
    ('#499 generated image', lambda: textured(False), None),
    ('#499 packed image', lambda: textured(False, True, True), None),
    ('#499 image file', lambda: textured(False, saved=True), None),
    *(case for kind, name in (('receiver', 'light'), ('blocker', 'shadow')) for case in (
        (f'#500 {name} linking', lambda kind=kind: linked(kind), f"the {name} linking of 'Light'"),
        (f'#500 {name} linking, nested', lambda kind=kind: linked(kind, nested=True), f"the {name} linking of 'Light'"),
        # Cycles draws an empty collection as none at all
        (f'#500 {name} linking, empty', lambda kind=kind: linked(kind, False), None),
        (f'#500 {name} linking, nested empty', lambda kind=kind: linked(kind, False, True), None),
        (f'#500 {name} linking, lamp hidden', lambda kind=kind: linked(kind, hidden=True), None))),
    ('#501 film exposure', lambda: scene(film_exposure=2.5), 'film exposure'),
    ('#501 film exposure of 1', lambda: scene(film_exposure=1), None),
    ('#505 curves, default shape', strands, CURVES.format('RIBBONS')),
    ('#505 curves, THICK', lambda: strands('THICK'), CURVES.format('THICK')),
    ('#505 curves, THICK_LINEAR', lambda: strands('THICK_LINEAR'), None),
    ('#505 curves, empty', lambda: strands(sizes=()), None),
    ('#505 curves, hidden', lambda: strands(hidden=True), None),
    ('#505 particle hair', particles, CURVES.format('RIBBONS')),
    ('#505 particle hair, hidden', lambda: particles(shown=False), None),
    ('#505 particle hair of no strands', lambda: particles(count=0), None),
    ('#505 particles of no hair', lambda: particles('EMITTER'), None)]

failed = []
for name, change, text in CASES:
    bpy.ops.wm.read_homefile(use_factory_startup=True)
    change()
    for mode in MODES:
        due, said = {text} - {None}, named(mode)
        print('ok  ' if said == due else 'FAIL', name, mode, sorted(said))
        if said != due: failed.append((name, mode, sorted(said), sorted(due)))
assert not failed, (len(failed), 'of', len(CASES) * len(MODES), failed)
print('deferred warnings passed:', len(CASES) * len(MODES))
