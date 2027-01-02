# Unit tests for A1 (full-frame request before lookahead), A2 (world-only sky regrid), and A3 (send-before-save).
import contextlib, importlib.util, numpy, os, subprocess, sys, threading, types, unittest.mock

if 'bpy' not in sys.modules:
    bpy = types.ModuleType('bpy')
    bpy.types = types.SimpleNamespace(**{k: type(k, (), {}) for k in ('RenderEngine', 'AddonPreferences', 'Panel',
        'World', 'NodeTree', 'Scene', 'Camera', 'Object', 'Action', 'Image', 'Collection', 'GreasePencil',
        'ShaderNodeOutputWorld')})
    bpy.props = types.SimpleNamespace(**{k: (lambda *a, **kw: types.SimpleNamespace(
        function=lambda **_: None, keywords=kw)) for k in ('BoolProperty', 'IntProperty',
        'FloatProperty', 'EnumProperty', 'StringProperty')})
    bpy.app = types.SimpleNamespace(handlers=types.SimpleNamespace(persistent=lambda f: f, render_init=[],
        render_pre=[], render_complete=[], render_cancel=[], load_post=[], save_pre=[]), background=True)
    bpy.data = types.SimpleNamespace(scenes=[], materials=[], worlds=[], node_groups=[], lights=[], images=[])
    class Mat:
        def __init__(self): self.rows = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]
        def __getitem__(self, i): return self.rows[i]
        def __matmul__(self, o): return self
        def normalized(self): return self
        def determinant(self): return 1.0
    mathutils = types.ModuleType('mathutils')
    mathutils.Color = mathutils.Vector = lambda *a: a; mathutils.Matrix = Mat
    for name, attrs in (('bpy', None), ('mathutils', None),
            ('mathutils.bvhtree', {'BVHTree': object}), ('gpu_extras', {}),
            ('gpu_extras.presets', {'draw_texture_2d': lambda *a: None}), ('bl_ui', {}),
            ('bl_ui.properties_data_camera', {'classes': ()}), ('bpy_extras', {'anim_utils': types.SimpleNamespace()}),
            ('addon_utils', {}), ('bmesh', {}), ('gpu', {}), ('_cycles', {})):
        mod = bpy if name == 'bpy' else mathutils if name == 'mathutils' else types.ModuleType(name)
        for k, v in (attrs or {}).items(): setattr(mod, k, v)
        sys.modules[name] = mod

SPEC = importlib.util.spec_from_file_location('flex_addon', os.path.join(os.path.dirname(__file__), '__init__.py'))
FLEX = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(FLEX)
FLEX.pool = types.SimpleNamespace(map=lambda f, xs: map(f, xs))

class DummyPipe:
    def __init__(self, log, gate=None): self.buf, self.log, self.gate = bytearray(), log, gate
    def write(self, data):
        if self.gate: self.gate.wait(2)
        self.log.append(('pipe_write', bytes(data))); self.buf.extend(data)
    def flush(self): self.log.append(('pipe_flush',))
    def close(self): self.closed = True

def make_scene(frame=56, end=57, samples=16, reuse_samples=16, restir=False, reuse=False, denoise=False, lookahead=True):
    cam_data = types.SimpleNamespace(type='PERSP', sensor_fit='AUTO', sensor_width=36, sensor_height=24,
        clip_start=0.1, clip_end=100, dof=types.SimpleNamespace(use_dof=False))
    cam = types.SimpleNamespace(type='CAMERA', data=cam_data, original=None,
        matrix_world=FLEX.Matrix(), calc_matrix_camera=lambda *a, **kw: FLEX.Matrix())
    cam.original = cam; cam.evaluated_get = lambda dg: cam
    render = types.SimpleNamespace(engine='FLEX', resolution_x=2, resolution_y=2, pixel_aspect_x=1, pixel_aspect_y=1,
        use_border=False, border_min_x=0, border_min_y=0, use_persistent_data=False, use_multiview=False,
        film_transparent=False, use_motion_blur=False, motion_blur_shutter=0.5)
    cycles = types.SimpleNamespace(max_bounces=8, diffuse_bounces=4, glossy_bounces=4, transmission_bounces=4,
        volume_bounces=2, transparent_max_bounces=8)
    return types.SimpleNamespace(name='Scene', camera=cam, render=render, cycles=cycles, view_layers=[None],
        frame_current=frame, frame_subframe=0.0, frame_step=1, frame_end=end,
        flex_samples=samples, flex_reuse_samples=reuse_samples, flex_restir=restir, flex_reuse=reuse,
        flex_decorrelation=False, flex_neighbors=0, flex_paths=1, flex_denoise=denoise, flex_noise_size=64,
        flex_manifold=False, flex_manifold_guesses=0, flex_light_paths=False, flex_light_path_count=64,
        flex_light_bounces=4, flex_jump_distance=1.0, flex_jump_angle=0.5, flex_lookahead=lookahead,
        flex_preview_denoiser='OPTIX', flex_preview_denoising_upscale_quality='QUALITY')

class MockEngine:
    def __init__(self, scene, log, is_animation, follows, reused, cancel_at, gate, pending):
        self._scene, self._log, self._follows, self._reused, self._cancel_at = scene, log, follows, reused, cancel_at
        self._done, self._breaks, self._asks = 0, 0, []
        self.resolution_x = self.resolution_y = 2; self.is_animation, self.device = is_animation, 'OPTIX'
        self.lacking, self.pending, self.following = None, pending, scene.frame_current if follows else None
        self.framed, self.visible, self.volumes, self.lights, self.limits = False, ('v',), {}, [], {}
        self.meshed, self.shape, self.lattices, self.texspaces, self.gridded = (False, 0, False, False, {}, {}), ((), (), {}), {}, {}, {}
        self.count = self.temporals = 0; self.memory, self.told_passes, self.ending = (1.0, 2.0), [], ''
        self.process, self.requests = types.SimpleNamespace(poll=lambda: None), DummyPipe(log, gate)
        self.shared = types.SimpleNamespace(fileno=lambda: 0)
    def restart(self, force=False): pass
    def update_progress(self, *a, **kw): pass
    def update_stats(self, *a, **kw): pass
    def update_memory_stats(self, *a, **kw): pass
    def update_result(self, *a, **kw): pass
    def begin_result(self, *a, **kw):
        return types.SimpleNamespace(resolution_x=2, resolution_y=2, layers=[types.SimpleNamespace(
            passes={'Combined': types.SimpleNamespace(rect=types.SimpleNamespace(foreach_set=lambda _: None))})])
    def end_result(self, *a, **kw): self._log.append(('end_result',))
    def frame_set(self, f, subframe=0.0): self._scene.frame_current = f; self._log.append(('frame_set', f))
    def start(self, *a, **kw): self._log.append(('start',))
    def test_break(self): self._breaks += 1; return self._cancel_at is not None and self._breaks >= self._cancel_at
    def ask(self, w, h, chosen, most, configured, *a, **kw):
        self._log.append(('ask', most, self.ending)); self._asks.append((chosen, most, self.ending))
    def answer(self, w, h, configured):
        chosen, most, _ = self._asks[-1]
        target = chosen[1] if (self._reused and self._follows) else chosen[0]
        step = min(most, max(0, target - self._done))
        self._done += step; self.count = self._done; self.temporals = int(self._reused and self._follows and step > 0)
        return step, numpy.ones((2, 2, 4), 'f')

def run_view(scene, *, is_animation=True, follows=True, reused=False, cancel_at=None, gate=None, pending=None, eng=None):
    log = []
    eng = eng or MockEngine(scene, log, is_animation, follows, reused, cancel_at, gate, pending)
    eng._log, eng._done = log, 0
    orig = FLEX.Ahead.start
    FLEX.Ahead.start = lambda a, dg, keep=False: (log.append(('ahead_start',)), a.requests.write(b'NEXT_PKT'),
        setattr(a, 'visible', ('next',)))
    dg = types.SimpleNamespace(scene=scene, view_layer=types.SimpleNamespace(name='VL',
        **{k: False for k in FLEX.PASSES}))
    FLEX.Flex.render_view(eng, dg, '', 0, 1)
    FLEX.Ahead.start = orig
    return eng, log

# A1: non-final frame asks full samples before lookahead (denoiser off & on, reuse, 1-spp, final/still/off)
_, log = run_view(make_scene(frame=56, end=57, samples=16, denoise=False))
assert log[1:4] == [('ask', 16, ''), ('frame_set', 57), ('ahead_start',)], f'A1 denoiser-off: {log[:5]}'
_, log = run_view(make_scene(frame=56, end=57, samples=16, denoise=True))
asks = [e for e in log if e[0] == 'ask']
assert asks[:2] == [('ask', 15, ''), ('ask', 1, 'Scene')] and log.index(asks[0]) < log.index(('ahead_start',)), log
_, log = run_view(make_scene(frame=56, end=57, samples=16, reuse_samples=8, restir=True, reuse=True, denoise=True),
    reused=True)
assert [e for e in log if e[0] == 'ask'][:2] == [('ask', 7, ''), ('ask', 1, 'Scene')], log
for dn in (False, True):
    _, log = run_view(make_scene(frame=56, end=57, samples=1, denoise=dn))
    assert log[1:4] == [('ask', 1, ''), ('frame_set', 57), ('ahead_start',)], f'A1 1-spp dn={dn}: {log[:5]}'
for sc, anim in ((make_scene(frame=57, end=57, samples=16), True), (make_scene(frame=56, end=57, samples=16), False),
        (make_scene(frame=56, end=57, samples=16, lookahead=False), True)):
    _, log = run_view(sc, is_animation=anim)
    assert ('ask', 1, '') in log and ('ahead_start',) not in log, f'A1 no-lookahead: {log[:4]}'
# A2: world_trees includes world tree + nested active groups only, excluding unrelated/muted trees
mat_tree, grp_in, grp_out, w_tree = (FLEX.bpy.types.NodeTree() for _ in range(4))
grp_in.nodes, grp_out.nodes = [], [types.SimpleNamespace(mute=False, type='GROUP', node_tree=grp_in)]
w_tree.nodes = [types.SimpleNamespace(mute=False, type='GROUP', node_tree=grp_out),
    types.SimpleNamespace(mute=True, type='GROUP', node_tree=mat_tree)]
world = FLEX.bpy.types.World(); world.node_tree = w_tree
assert FLEX.world_trees(world) == {w_tree, grp_out, grp_in} and mat_tree not in FLEX.world_trees(world)
# A3: pre-send starts on thread before end_result, next frame joins without re-writing, cancel/release stay clean
eng, log = run_view(make_scene(frame=56, end=57, samples=16))
assert isinstance(eng.pending[0], threading.Thread); eng.pending[0].join(); assert eng.requests.buf == b'NEXT_PKT'
gate = threading.Event()
eng_blk, log_blk = run_view(make_scene(frame=56, end=57, samples=16), gate=gate)
assert ('end_result',) in log_blk and isinstance(eng_blk.pending[0], threading.Thread)
gate.set(); eng_blk.pending[0].join(); assert eng_blk.requests.buf == b'NEXT_PKT'
eng2, log2 = run_view(make_scene(frame=57, end=57, samples=16), pending=eng.pending)
assert ('pipe_write', b'NEXT_PKT') not in log2 and ('start',) not in log2 and eng2.visible == ('next',), log2
eng_c, _ = run_view(make_scene(frame=56, end=57, samples=16), cancel_at=2)
assert eng_c.requests.buf == b''
eng_r, _ = run_view(make_scene(frame=56, end=57, samples=16))
FLEX.renderers[:] = [(lambda e=eng_r: e, eng_r.process)]; FLEX.release(make_scene(frame=56, end=57))
assert eng_r.pending is None and eng_r.visible is None
eng_m, log_m = run_view(make_scene(frame=56, end=57, samples=16))
eng_m2, log_m2 = run_view(make_scene(frame=60, end=65, samples=16), follows=False, pending=eng_m.pending)
assert ('start',) in log_m2 and eng_m2.visible != ('next',), log_m2
# A1 cap: 1024-spp lookahead caps first request at RENDER_SAMPLES (64) while 16-spp still requests 16
def test_a1_cap():
    _, log1024 = run_view(make_scene(frame=56, end=57, samples=1024, denoise=False))
    asks = [e for e in log1024 if e[0] == 'ask']
    assert log1024[1:4] == [('ask', 64, ''), ('frame_set', 57), ('ahead_start',)], f'A1 1024 dn=False: {log1024[:5]}'
    assert all(m <= FLEX.RENDER_SAMPLES for _, m, _ in asks), asks
    _, log1024d = run_view(make_scene(frame=56, end=57, samples=1024, denoise=True))
    asksd = [e for e in log1024d if e[0] == 'ask']
    assert asksd[0] == ('ask', 64, '') and log1024d.index(asksd[0]) < log1024d.index(('ahead_start',)), log1024d[:5]
    assert asksd[-3:-1] == [('ask', 63, ''), ('ask', 1, 'Scene')], asksd[-3:]
# A1 cold: a renderer's first frame ramps, so that its native program loads between batches; those after ask in full
def test_a1_cold():
    scene, ramp, full = make_scene(end=60), [1, 1, 2, 4, 8, 16], [16, 16]
    def engine():
        eng = MockEngine(scene, [], True, False, False, None, None, None)
        eng.process, eng.restart, eng.spawn = None, types.MethodType(FLEX.Flex.restart, eng), lambda: setattr(
            eng, 'process', types.SimpleNamespace(poll=lambda: None))
        return eng
    def asks(eng, frame):
        scene.frame_current = frame; log = run_view(scene, eng=eng)[1]
        most = [e[1] for e in log if e[0] == 'ask']
        assert log.index(('ask', most[0], '')) < log.index(('ahead_start',)) < log.index(('ask', most[1], ''), 2), log
        return most
    with unittest.mock.patch.object(FLEX, 'device', lambda: 'OPTIX'):
        kept = engine()
        assert (got := [asks(kept, f) for f in (55, 56, 57)]) == [ramp, full, full], f'A1 persistent: {got}'
        kept.process.poll = lambda: 1  # Ended: the next frame starts another, cold again
        assert (got := [asks(kept, f) for f in (58, 59)]) == [ramp, full], f'A1 respawn: {got}'
        assert (got := [asks(engine(), f) for f in (55, 56)]) == [ramp, ramp], f'A1 non-persistent: {got}'
# A3 dead pipe: 1,000-byte pre-send to dead renderer recovers via respawn (both poll!=None and poll==None)
def test_a3_dead_pipe():
    for exited in (True, False):
        log, failed, spawned = [], [], []
        if exited:
            proc = subprocess.Popen(['true'], stdin=subprocess.PIPE); proc.wait(); pipe = proc.stdin
        else:
            r_fd, w_fd = os.pipe(); os.close(r_fd); pipe = os.fdopen(w_fd, 'wb')
            proc = types.SimpleNamespace(poll=lambda: None)
        t = threading.Thread(target=FLEX.pipe_packet, args=(pipe, b'x' * 1000, failed), daemon=True)
        t.start(); t.join(); assert failed == [True], failed
        sc = make_scene(frame=57, end=57, samples=16)
        eng = MockEngine(sc, log, True, True, False, None, None, (t, {'visible': ('next',)}, failed))
        eng.process, eng.requests = proc, pipe
        eng.spawn = types.MethodType(FLEX.Flex.spawn, eng); eng.restart = types.MethodType(FLEX.Flex.restart, eng)
        dg = types.SimpleNamespace(scene=sc, view_layer=types.SimpleNamespace(name='VL', **{k: False for k in FLEX.PASSES}))
        with contextlib.ExitStack() as st:
            for obj, attr, val in ((FLEX, 'device', lambda: 'OPTIX'), (FLEX, 'noises', lambda: ''),
                    (FLEX.subprocess, 'Popen', lambda *a, **kw: (spawned.append(1), types.SimpleNamespace(
                        stdin=DummyPipe(log), stdout=None, poll=lambda: None))[1])):
                st.callback(setattr, obj, attr, getattr(obj, attr)); setattr(obj, attr, val)
            FLEX.renderers.clear(); FLEX.Flex.render_view(eng, dg, '', 0, 1); FLEX.renderers.clear()
        assert spawned == [1] and eng.process is not proc and pipe.closed, (exited, spawned, pipe.closed)
        assert ('start',) in log and eng.visible is None, (exited, log)
if __name__ == '__main__':
    test_a1_cap()
    test_a1_cold()
    test_a3_dead_pipe()
    print('test_anim_overlap: ALL PASSED')
