# blender -b -t 1 SCENE -P tools/bakes.py -- OUT : the open scene exported once by Flex's engine, every bake decision
# written to OUT, a line per call in call order: each Jacobian's norm, each image lattice, each tolerance test's sizes
# and results and each domain chosen, values exact as hexadecimal floats; then the export's length and sha256, its bytes
# to OUT.bin. Two exports decide the same where their files are equal, and export the same where the .bin files are.
import addon_utils, bpy, hashlib, inspect, io, sys, types
import numpy
out = sys.argv[sys.argv.index('--') + 1]
addon_utils.enable('bl_ext.user_default.flex_cuda_pt', default_set=True)
module = sys.modules['bl_ext.user_default.flex_cuda_pt']
lines = []

def text(value):  # Exact, of numbers, arrays and their containers; another object by its type alone
    if value is None or isinstance(value, (bool, numpy.bool_, str)): return str(value)
    if isinstance(value, (int, float, numpy.number)): return float(value).hex()
    if isinstance(value, numpy.ndarray): return f'[{" ".join(map(text, value.ravel()))}]{value.shape}'
    if isinstance(value, (tuple, list)): return f'({" ".join(map(text, value))})'
    if isinstance(value, dict): return '{' + ' '.join(f'{text(k)}:{text(v)}' for k, v in value.items()) + '}'
    return type(value).__name__

def recorded(name, arguments):  # The function, each call's arguments of those names, defaults too, and its result
    f = getattr(module, name)  # recorded
    def g(*a, **k):
        (bound := inspect.signature(f).bind(*a, **k)).apply_defaults()
        result = f(*a, **k)
        lines.append(f'{name} {" ".join(text(bound.arguments[n]) for n in arguments)} -> {text(result)}')
        return result
    setattr(module, name, g)

recorded('jacobian', ('input', 'around'))
recorded('image_lattice', ())
recorded('strays', ('low', 'span', 'sizes'))
recorded('uv_domain', ('need',))
exporter = types.SimpleNamespace(visible=(), requests=io.BytesIO())
module.Flex.start(exporter, bpy.context.evaluated_depsgraph_get())
data = exporter.requests.getvalue()
open(out + '.bin', 'wb').write(data)
lines.append(f'export {len(data)} {hashlib.sha256(data).hexdigest()}')
open(out, 'w').write('\n'.join(lines) + '\n')
print('BAKES', len(lines) - 1, 'decisions;', lines[-1], flush=True)
