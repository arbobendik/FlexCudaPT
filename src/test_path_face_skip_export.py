# Headless Blender exporter test: opaque slots on mixed-slot volume meshes (shadow ON/OFF) never get VOLUME_ONLY.
import bmesh, bpy, importlib.util, numpy, os, sys, tempfile, types

VOLUME_ONLY = 262144
CASES = (('empty_shadow_on', None, True), ('unlinked_shadow_on', 'blank', True), ('empty_shadow_off', None, False), ('unlinked_shadow_off', 'blank', False))
class Pipe:
    mats = None
    def write(self, _): pass
    def writelines(self, chunks):
        for c in chunks:
            if isinstance(c, numpy.ndarray) and c.ndim == 2 and c.shape[1] == 5 and c.dtype == numpy.uint32: self.mats = c

with tempfile.TemporaryDirectory() as td:
    stub = os.path.join(td, 'renderer')
    for p in (stub, stub + '-vulkan'): open(p, 'w').write('#!/bin/sh\nexit 0\n'); os.chmod(p, 0o755)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = importlib.util.spec_from_file_location('flex_exp', os.path.join(os.path.dirname(__file__), '__init__.py'))
    flex = importlib.util.module_from_spec(spec); spec.loader.exec_module(flex); flex.BINARY = stub; flex.register()
    scene = bpy.context.scene; scene.render.engine = 'FLEX'
    blank = bpy.data.materials.new('unlinked'); blank.node_tree.nodes.clear(); blank.node_tree.nodes.new('ShaderNodeOutputMaterial')
    for idx, (name, second, shadow) in enumerate(CASES):
        vol = bpy.data.materials.new(name + '_vol'); t = vol.node_tree; t.nodes.clear()
        o, s, n = (t.nodes.new(k) for k in ('ShaderNodeOutputMaterial', 'ShaderNodeVolumeScatter', 'ShaderNodeTexNoise'))
        t.links.new(n.outputs[0], s.inputs['Density']); t.links.new(s.outputs[0], o.inputs['Volume'])
        mesh = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2); bm.faces.ensure_lookup_table()
        bm.faces[0].material_index = 1; bm.to_mesh(mesh); bm.free()
        mesh.materials.append(vol); mesh.materials.append(blank if second == 'blank' else None)
        ob = bpy.data.objects.new(name, mesh); ob.location = (4 * idx, 0, 0); ob.visible_shadow = shadow; scene.collection.objects.link(ob)
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); cam.location = (0, 0, 9); scene.collection.objects.link(cam); scene.camera = cam
    bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); pipe = Pipe()
    exp = types.SimpleNamespace(visible=(), requests=pipe, denoising=0, manifold=0); flex.Flex.start(exp, dg)
    assert pipe.mats is not None and len(exp.slots) == len(CASES), (pipe.mats is not None, len(exp.slots))
    by_i = {i: inst.object for i, inst in enumerate(dg.object_instances)}; ok = True
    for i, (first, count, _) in exp.slots.items():
        ob = by_i[i]; ob.data.calc_loop_triangles(); slot_ids = [t.material_index for t in ob.data.loop_triangles]
        rows = pipe.mats[first:first + count]; assert len(slot_ids) == count and exp.limits[i][3][0] != 0
        opq = {int(rows[k, 3]) for k, s in enumerate(slot_ids) if s == 1}; vol = {int(rows[k, 3]) for k, s in enumerate(slot_ids) if s == 0}
        bad = any(f & VOLUME_ONLY for f in opq) or any((f & 1) or not (f & VOLUME_ONLY) for f in vol)
        print(f'{ob.name}: shadow={ob.visible_shadow} opaque={sorted(opq)} vol={sorted(vol)} {"FAIL" if bad else "OK"}')
        if bad: ok = False
    sys.exit(0 if ok else 1)
