# CPU unit test: verifies smoothstep endpoint-1 slack and analytic_medium() positive/negative AST recognition.
import importlib.util, numpy as np
from mathutils import Matrix
spec = importlib.util.spec_from_file_location('flex', 'src/__init__.py')
flex = importlib.util.module_from_spec(spec); spec.loader.exec_module(flex)

class Mat:
    def __init__(self, name): self.name = name

ss5 = lambda u: ('MULTIPLY', ('MULTIPLY', ('MULTIPLY', u, u), u),
    ('ADD', ('MULTIPLY', u, ('SUBTRACT', ('MULTIPLY', u, 6.0), 15.0)), 10.0))
ss3 = lambda u: ('MULTIPLY', ('MULTIPLY', u, u), ('SUBTRACT', 3.0, ('MULTIPLY', u, 2.0)))
z = ('DOT_PRODUCT', ('POSITION',), np.array([0., 0., 1.]))
u_top = flex.clamp(('DIVIDE', ('SUBTRACT', z, 5.0), 53.0))
u_bot = flex.clamp(('DIVIDE', ('SUBTRACT', z, -10.0), 8.0))
p_xy = ('MULTIPLY', ('SUBTRACT', ('POSITION',), np.array([-50., 120., 0.])), np.array([1., 1., 0.]))
u_rad = flex.clamp(('DIVIDE', ('SUBTRACT', ('POWER', ('DOT_PRODUCT', p_xy, p_xy), 0.5), 180.0), 160.0))
f_top = ('MINIMUM', ('MAXIMUM', ('ADD', 1.0, ('MULTIPLY', ss5(u_top), -1.0)), 0.0), 1.0)
f_bot = ('MINIMUM', ('MAXIMUM', ss5(u_bot), 0.0), 1.0)
f_rad = ('MINIMUM', ('MAXIMUM', ('ADD', 1.0, ('MULTIPLY', ss5(u_rad), -1.0)), 0.0), 1.0)

# 1. Endpoint-1 slack exact 0 past 1+2^-14, conservative at exact boundary
lo, hi = flex.bounds(flex.fold(f_top), {'POSITION': (np.array([0., 0., 60.]), np.array([10., 10., 135.]))}, {})
assert lo[0] == 0.0 and hi[0] == 0.0, (lo, hi)
_, hi_b = flex.bounds(flex.fold(f_top), {'POSITION': (np.array([0., 0., 58.]), np.array([10., 10., 59.]))}, {})
assert hi_b[0] > 0.0, hi_b

# 2. Positive controls: cylindrical smootherstep (anonymous name), 1D clamped power, linear & smoothstep ramps
m1 = Mat('AnonCyl')
dens1 = ('MULTIPLY', ('MULTIPLY', ('MULTIPLY', f_top, f_bot), f_rad), 0.0026)
flex.MEDIA[m1] = (np.array([0.9616, 0.8368, 0.604]), dens1, np.array([0.88, 0.66, 0.4]), 0.0)
flex.MEDIA_PHASE[m1] = 0.65
d1 = flex.analytic_medium([m1])
assert d1 is not None and int(d1[7]) == (2 | (0 << 2) | (3 << 4) | (2 << 7))
assert np.allclose(d1[0:3], np.array([0.9184, 0.8232, 0.7960]) * 0.0026)
assert np.allclose(d1[8:12], [-10., -2., 5., 58.]) and np.allclose(d1[14:18], [-50., 120., 180., 340.])
boxes = {'POSITION': (np.array([-450., -280., -15.]), np.array([350., 520., 135.])),
         'OBJECT': (np.array([-0.5] * 3), np.array([0.5] * 3)), 'GENERATED': (np.zeros(3), np.ones(3))}
kind, cells = flex.bounded([m1], boxes, Matrix.Translation((-50, 120, 60)) @ Matrix.Diagonal((800, 800, 150, 1)), True)
assert cells[6] == -16.0 and len(cells) == 7 + 16 ** 3 + 20 and int((cells[7:7 + 16 ** 3] > 0).sum()) == 1376
assert flex.holds_bound((kind, cells), (kind, cells.copy()))
mod = cells.copy(); mod[-3] += 1.0
assert not flex.holds_bound((kind, mod), (kind, cells))

m2 = Mat('Pow1D')
x_obj = ('DOT_PRODUCT', ('OBJECT',), np.array([1., 0., 0.]))
flex.MEDIA[m2] = (1.0, ('MULTIPLY', 0.5, ('POWER', ('MINIMUM', ('MAXIMUM', ('ADD', ('MULTIPLY', x_obj, -0.2), 1.2), 0.1), 0.9), 2.5)), np.array([0.8, 0.5, 0.2]), 0.0)
flex.MEDIA_PHASE[m2] = 0.3
d2 = flex.analytic_medium([m2])
assert d2 is not None and int(d2[7]) == (0 | (1 << 2) | (1 << 4)) and np.allclose(d2[8:13], [-0.2, 1.2, 0.1, 0.9, 2.5])

m3 = Mat('LinGen')
y_gen = ('DOT_PRODUCT', ('GENERATED',), np.array([0., 1., 0.]))
flex.MEDIA[m3] = (1.0, ('MULTIPLY', 0.2, flex.clamp(('DIVIDE', ('SUBTRACT', y_gen, 0.2), 0.6))), 0.5, 0.0)
flex.MEDIA_PHASE[m3] = 0.0
d3 = flex.analytic_medium([m3])
assert d3 is not None and int(d3[7]) == (1 | (2 << 2) | (1 << 4)) and np.allclose(d3[8:13], [1/0.6, -0.2/0.6, 0., 1., 1.])

# 3. Negative controls: noise, glow, varying albedo/phase, 2D xy, overlapping ramps, animated, SSS
for label, abs_v, dens_v, sca_v, glow_v, pha_v in [
    ('noise', 1., ('MULTIPLY', ('NOISE', ('POSITION',), 1., 1., 0., 0.), 0.1), 0.5, 0., 0.),
    ('glow', 1., f_top, 0.5, 0.1, 0.),
    ('var_scatter', 1., f_top, f_bot, 0., 0.),
    ('var_phase', 1., f_top, 0.5, 0., f_bot),
    ('2d_xy', 1., ('MULTIPLY', f_top, flex.clamp(('DOT_PRODUCT', ('POSITION',), np.array([1., 0., 0.])))), 0.5, 0., 0.),
    ('overlap', 1., ('MULTIPLY', ss3(flex.clamp(('DIVIDE', z, 10.))), ('SUBTRACT', 1., ss3(flex.clamp(('DIVIDE', ('SUBTRACT', z, 5.), 10.))))), 0.5, 0., 0.),
    ('animated', 1., ('MULTIPLY', ('ANIMATED', 0.1), f_top), 0.5, 0., 0.),
    ('sss', 1., f_top, 0.5, 0., None),
]:
    mn = Mat(label)
    flex.MEDIA[mn], flex.MEDIA_PHASE[mn] = (abs_v, dens_v, sca_v, glow_v), pha_v
    assert flex.analytic_medium([mn]) is None, label
print('test_analytic.py: PASSED')
