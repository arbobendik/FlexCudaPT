# CPU soundness and tightness tests for per-cell Perlin, trilinear GRID, Hue/Saturation, majorant, and factor order.
import importlib.util, math, os, pickle, sys, time, types, numpy

def load_flex():
    stubs = {n: sys.modules.setdefault(n, types.ModuleType(n)) for n in ('addon_utils', 'bpy', 'bmesh', 'gpu',
        'gpu_extras', 'gpu_extras.presets', 'mathutils', 'mathutils.bvhtree', 'bl_ui',
        'bl_ui.properties_data_camera', 'bpy_extras', '_cycles')}
    class Base: pass
    class Stub:
        def __getattr__(self, k): return lambda *a, **kw: types.SimpleNamespace(function=lambda **k2: None, keywords=kw)
        def __call__(self, *a, **kw): return Stub()
    stubs['bpy'].types = types.SimpleNamespace(AddonPreferences=Base, RenderEngine=Base, PropertyGroup=Base,
        Panel=Base, Operator=Base, Node=Base, Scene=Base, Material=Base, Image=Base, Object=Base, World=Base,
        ShaderNodeGroup=Base, ShaderNodeTexImage=Base, ShaderNodeTexEnvironment=Base, ShaderNodeTexIES=Base)
    stubs['bpy'].props = stubs['bpy'].utils = Stub()
    class Handlers:
        persistent = staticmethod(lambda f: f)
        def __getattr__(self, k): return []
    stubs['bpy'].app = types.SimpleNamespace(version=(4, 5, 0), handlers=Handlers())
    stubs['gpu_extras.presets'].draw_texture_2d = stubs['bpy_extras'].anim_utils = Stub()
    stubs['mathutils'].Color = stubs['mathutils'].Matrix = stubs['mathutils'].Vector = Stub
    stubs['mathutils.bvhtree'].BVHTree = Stub; stubs['bl_ui.properties_data_camera'].classes = ()
    spec = importlib.util.spec_from_file_location('flex_mod', os.path.join(os.path.dirname(__file__), '__init__.py'))
    mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
    return mod

def gpu_perlin3(p, flex):  # Exact float32 match to renderer.cu / renderer.slang noise(float3)
    p = numpy.asarray(p, dtype=numpy.float32)
    ix = numpy.floor(p[..., 0]).astype(numpy.int64); fx = p[..., 0] - ix.astype(numpy.float32)
    iy = numpy.floor(p[..., 1]).astype(numpy.int64); fy = p[..., 1] - iy.astype(numpy.float32)
    iz = numpy.floor(p[..., 2]).astype(numpy.int64); fz = p[..., 2] - iz.astype(numpy.float32)
    f = lambda t: t * t * t * (t * (t * numpy.float32(6.0) - numpy.float32(15.0)) + numpy.float32(10.0))
    u, v, w = f(fx), f(fy), f(fz)
    g = flex.PERLIN3_GRAD.astype(numpy.float32)
    c = []
    for dz in (0, 1):
        for dy in (0, 1):
            for dx in (0, 1):
                h = flex.jenkins3(ix + dx, iy + dy, iz + dz) & numpy.uint32(15)
                c.append(g[h, 0] * (fx - numpy.float32(dx)) + g[h, 1] * (fy - numpy.float32(dy)) +
                         g[h, 2] * (fz - numpy.float32(dz)))
    lerp = lambda a, b, t: a + t * (b - a)
    r = lerp(lerp(lerp(c[0], c[1], u), lerp(c[2], c[3], u), v), lerp(lerp(c[4], c[5], u), lerp(c[6], c[7], u), v), w)
    return numpy.float32(0.9820) * r

def gpu_fbm3(p, detail, roughness, lacunarity, normalize, flex):
    p = numpy.asarray(p, dtype=numpy.float32)
    detail = float(numpy.clip(detail, 0.0, 15.0)); roughness = max(float(roughness), 0.0)
    lac = numpy.float32(lacunarity); n = int(math.floor(detail)); rmd = detail - n
    acc = numpy.zeros(p.shape[:-1], dtype=numpy.float32)
    amp = numpy.float32(1.0); maxamp = numpy.float32(0.0); q = p.copy()
    for _ in range(n + 1):
        acc = acc + amp * gpu_perlin3(q, flex)
        maxamp = maxamp + amp; amp = amp * numpy.float32(roughness); q = q * lac
    if rmd != 0.0:
        acc = acc + numpy.float32(rmd) * amp * gpu_perlin3(q, flex)
        maxamp = maxamp + numpy.float32(rmd) * amp
    return numpy.float32(0.5) + acc / (numpy.float32(2.0) * maxamp) if normalize else acc

def gpu_grid(p, values, size):  # Exact float32 match to op_GRID in renderer.cu / renderer.slang
    p = numpy.asarray(p, dtype=numpy.float32); s = numpy.asarray(size, dtype=numpy.float32)
    q = p * s - numpy.float32(0.5); i = numpy.floor(q).astype(numpy.int64)
    f = q - i.astype(numpy.float32); out = numpy.zeros(p.shape[:-1], dtype=numpy.float32)
    for dz in (0, 1):
        wz = f[..., 2] if dz else numpy.float32(1.0) - f[..., 2]
        iz = i[..., 2] + dz
        for dy in (0, 1):
            wy = f[..., 1] if dy else numpy.float32(1.0) - f[..., 1]
            iy = i[..., 1] + dy
            for dx in (0, 1):
                wx = f[..., 0] if dx else numpy.float32(1.0) - f[..., 0]
                ix = i[..., 0] + dx
                ok = (ix >= 0) & (ix < size[0]) & (iy >= 0) & (iy < size[1]) & (iz >= 0) & (iz < size[2])
                val = numpy.where(ok, values[numpy.clip(iz, 0, size[2] - 1), numpy.clip(iy, 0, size[1] - 1),
                    numpy.clip(ix, 0, size[0] - 1)], numpy.float32(0.0))
                out = out + wx * wy * wz * val
    return out

def test_perlin(flex):
    rng = numpy.random.default_rng(522)
    cases = [
        ('1-oct Sandstorm', 0.0, 0.5, 2.0, 0, (-20.0, 20.0), 0.14, 0.25),
        ('6-oct SandGust',  5.0, 0.5, 2.0, 0, (-10.0, 10.0), 0.12, 0.60),
        ('frac detail',     2.35, 0.6, 2.1, 1, (-5.0, 5.0),  0.15, 2.80),
        ('neg lacunarity',  2.0, 0.5, -2.0, 0, (-8.0, 8.0),  0.12, 0.65),
        ('large 50000',     1.0, 0.5, 2.0, 0, (49990.0, 50010.0), 0.10, 0.95),
        ('wrap 100000',     1.0, 0.5, 2.0, 0, (99998.0, 100002.0), 0.15, 1.05),
        ('wide 1.5',        0.0, 0.5, 2.0, 0, (-5.0, 5.0),   1.50, 1.05),
    ]
    corners = numpy.array([[a, b, c] for a in (0.0, 0.5, 1.0) for b in (0.0, 0.5, 1.0) for c in (0.0, 0.5, 1.0)])
    total_pts = 0
    for name, det, rough, lac, kind, dom, span, max_w in cases:
        lo = rng.uniform(dom[0], dom[1], (200, 3)); hi = lo + span
        blo, bhi = flex.fbm3_bounds(lo, hi, numpy.array([det, rough, lac]), kind)
        pts = numpy.concatenate([lo[:, None, :] + corners[None, :, :] * span,
            lo[:, None, :] + rng.uniform(0.0, 1.0, (200, 73, 3)) * span], axis=1)
        vals = gpu_fbm3(pts, det, rough, lac, kind == 0, flex)
        assert (vals >= blo[:, None]).all() and (vals <= bhi[:, None]).all(), f'Perlin violation in {name}'
        w = float((bhi - blo).mean())
        assert w <= max_w, f'Perlin too loose in {name}: {w:.4f} > {max_w}'
        total_pts += vals.size
    print(f'PASS test_perlin ({total_pts} float32 points, 0 violations)')

class FakeGrid:
    def __init__(self, size, values): self.size, self.values = size, values

def test_grid(flex):
    rng = numpy.random.default_rng(523); size = numpy.array([23, 19, 13])
    vals = rng.uniform(0.0, 2.0, tuple(size[::-1])).astype(numpy.float32)
    vals[vals < 0.8] = 0.0
    grid = FakeGrid(size, vals.ravel())
    expr = ('GRID', ('OBJECT',), grid)
    m = 8; a = numpy.arange(m)
    c = numpy.stack(numpy.meshgrid(a, a, a, indexing='ij')[::-1], -1)
    lo, hi = ((c + k) / m * 1.4 - 0.2 for k in (0, 1))
    blo, bhi = flex.bounds(expr, {'OBJECT': (lo, hi), 'CELL': True}, {})
    for idx in rng.integers(0, m ** 3, 24):
        iz, iy, ix = idx // (m * m), (idx // m) % m, idx % m
        slo, shi = flex.bounds(expr, {'OBJECT': (lo[iz, iy, ix], hi[iz, iy, ix]), 'CELL': True}, {})
        assert abs(blo[iz, iy, ix, 0] - slo[0]) == 0.0 and abs(bhi[iz, iy, ix, 0] - shi[0]) == 0.0
    pts = lo.reshape(-1, 1, 3) + rng.uniform(0.0, 1.0, (m ** 3, 32, 3)) * (hi - lo).reshape(-1, 1, 3)
    g = gpu_grid(pts, vals, size)
    assert (g >= blo[..., 0].reshape(-1, 1)).all() and (g <= bhi[..., 0].reshape(-1, 1)).all(), 'GRID violation'
    print(f'PASS test_grid ({g.size} float32 points, 0 violations, separable exact)')

def test_hue_saturation(flex):
    grid = FakeGrid(numpy.array([4, 4, 4]), numpy.linspace(0.0, 1.0, 64, dtype=numpy.float32))
    boxes = {'GENERATED': (numpy.zeros(3), numpy.ones(3)), 'OBJECT': (numpy.zeros(3), numpy.ones(3)),
             'POSITION': (numpy.zeros(3), numpy.ones(3))}
    for idx, src in enumerate((('GENERATED',), ('GRID', ('GENERATED',), grid))):
        for sat, val in ((1.0, 1.0), (0.5, 2.0)):
            hsv = flex.hue_saturation(0.5, sat, val, 1.0, src)
            flex.MEDIA[f'hsv_s{idx}'] = (numpy.ones(3), 1.0, hsv, 0)
            flex.MEDIA[f'hsv_d{idx}'] = (numpy.ones(3), ('DOT_PRODUCT', hsv, numpy.array([1.0, 0.0, 0.0])), numpy.ones(3), 0)
            ms, md = flex.medium(f'hsv_s{idx}', boxes), flex.medium(f'hsv_d{idx}', boxes)
            assert numpy.isfinite(ms) and ms > 0 and numpy.isfinite(md) and md > 0, (ms, md)
    cells = flex.majorant_cells(['hsv_d0', 'hsv_s1'], boxes, numpy.eye(4))
    assert int(cells[6]) in (16, 32) and numpy.isfinite(cells[7:]).all()
    print('PASS test_hue_saturation (8 varying-volume Hue/Sat cases + majorant_cells)')

def test_majorant_and_order(flex):
    size = numpy.array([64, 64, 64]); g0 = numpy.linspace(-1.0, 1.0, 64, dtype=numpy.float32)
    zz, yy, xx = numpy.meshgrid(g0, g0, g0, indexing='ij')
    vals = numpy.where(numpy.abs(numpy.sqrt(xx * xx + yy * yy + zz * zz) - 0.55) < 0.04, 4.0, 0.0).astype(numpy.float32)
    grid = FakeGrid(size, vals.ravel())
    flex.MEDIA['t_vdb'] = (numpy.ones(3), ('GRID', ('GENERATED',), grid), numpy.ones(3), 0)
    boxes = {'OBJECT': (numpy.zeros(3), numpy.full(3, 10.0)), 'GENERATED': (numpy.zeros(3), numpy.ones(3)),
             'POSITION': (numpy.zeros(3), numpy.full(3, 10.0))}
    I = numpy.eye(4)
    vdb_cells = flex.majorant_cells(['t_vdb'], boxes, I)
    assert int(vdb_cells[6]) == 32, f'expected 32 for sparse VDB, got {int(vdb_cells[6])}'
    vdb_upd = flex.majorant_cells(['t_vdb'], boxes, I, count=32)
    assert numpy.array_equal(vdb_cells, vdb_upd) and flex.holds_bound((float(vdb_upd[7:].max()), vdb_upd),
        (float(vdb_cells[7:].max()), vdb_cells))
    flex.MEDIA['t_ramp'] = (numpy.ones(3), ('MULTIPLY', ('DOT_PRODUCT', ('GENERATED',), numpy.array([1., 0., 0.])), 10.0), numpy.ones(3), 0)
    flex.MEDIA['t_const'] = (numpy.ones(3), 5.0, numpy.ones(3), 0)
    b100 = {'OBJECT': (numpy.full(3, -1.0), numpy.ones(3)), 'GENERATED': (numpy.zeros(3), numpy.ones(3)),
            'POSITION': (numpy.full(3, -50.0), numpy.full(3, 50.0))}
    ramp_cells = flex.majorant_cells(['t_ramp', 't_const'], b100, numpy.diag([50.0, 50.0, 50.0, 1.0]))
    assert int(ramp_cells[6]) == 32, f'expected 32 for linear ramp, got {int(ramp_cells[6])}'
    flex.MEDIA['t_low'] = (numpy.ones(3), ('MULTIPLY', ('DOT_PRODUCT', ('GENERATED',), numpy.array([1., 0., 0.])), 0.01), numpy.ones(3), 0)
    low_cells = flex.majorant_cells(['t_low'], boxes, I)
    assert int(low_cells[6]) == 16 and numpy.array_equal(low_cells, flex.majorant_cells(['t_low'], boxes, I, count=16))
    f_cheap, f_grid, f_noise = ('ADD', ('OBJECT',), 1.0), ('GRID', ('OBJECT',), grid), ('NOISE', ('OBJECT',), 0, 0, 0)
    assert flex.order_factors(('MULTIPLY', ('MULTIPLY', f_noise, f_grid), f_cheap)) == ('MULTIPLY', ('MULTIPLY', f_cheap, f_grid), f_noise)
    se = ('MULTIPLY', ('SHIFT', 1, f_noise), f_cheap)
    assert flex.order_factors(se) is se
    print('PASS test_majorant_and_order (n=32/16, holds_bound, order_factors)')

def test_rover_pickle(flex, path):
    with open(path, 'rb') as f: vols = pickle.load(f)
    grids, seen = {}, {}
    def revive(e):
        if id(e) in seen: return seen[id(e)]
        if isinstance(e, tuple) and e and e[0] == '__GRID__':
            r = grids.setdefault((tuple(e[2]), e[1].tobytes()[:64]), FakeGrid(numpy.array(e[2]), e[1]))
        else: r = tuple(revive(p) for p in e) if isinstance(e, tuple) else e
        seen[id(e)] = r; return r
    for name, v in vols.items():
        key = 'rover_' + name; flex.MEDIA[key] = revive(v['media'])
        t0 = time.perf_counter(); auto = flex.majorant_cells([key], v['boxes'], v['matrix']); dt = (time.perf_counter() - t0) * 1e3
        n = int(auto[6]); t0 = time.perf_counter(); upd = flex.majorant_cells([key], v['boxes'], v['matrix'], count=n)
        dt_u = (time.perf_counter() - t0) * 1e3
        assert numpy.array_equal(auto, upd), f'UPDATE mismatch on {name}'
        c = auto[7:]; lo, hi = v['boxes']['OBJECT']
        way = 2 / (1 / numpy.maximum(numpy.linalg.norm(v['matrix'][:3, :3], axis=0) * (hi - lo), 1e-9)).sum()
        act = int((c > 0).sum()); mean = float(c.mean())
        print(f'ROVER {name:16s}: n={n:2d} auto={dt:6.1f}ms upd={dt_u:6.1f}ms act={act:6d}/{c.size:6d} ({100*act/c.size:5.1f}%) mean={mean:.6f} mean*way={mean*way:.4f}')
        if name == 'SandstormVDB': assert n == 32 and act / c.size < 0.70 and mean < 0.036
        elif name == 'SandGust_1A': assert n == 16 and mean < 0.0038
        elif name == 'DesertAirVolume': assert n == 16 and mean < 0.00033
    print('PASS test_rover_pickle')

if __name__ == '__main__':
    flex = load_flex()
    test_perlin(flex); test_grid(flex); test_hue_saturation(flex); test_majorant_and_order(flex)
    pkl = os.path.join(os.path.dirname(__file__), '..', '.agent', 'rover-vols.pkl')
    if os.path.exists(pkl): test_rover_pickle(flex, pkl)
