# Headless FCPT (Flex) renders of one scene to linear float EXRs, undenoised.
# Usage: blender -b SCENE.blend --python-exit-code 1 -P render.py -- \
#     --backend {cuda,vulkan} --mode {pt,sms}... (--spp N | --seconds S) --seed K... --out OUT.exr \
#     [--restir 0|1] [--percent P] [--batch B] [--skip-existing]
# Several modes and seeds render one after another in this one Blender (each render a renderer process of its own,
# which reads its FLEX_SEED), seed by seed, every mode per seed; OUT may then hold {mode}, {seed} and {backend}.
# Run it through render.sh, which queues it on the GPU and keeps Blender's user resources private.
# Prints one line "FCPT_RENDER key=value ..." per render with wall time, sampling time and the spp reached.
import argparse, json, os, sys, time
import addon_utils, bpy, numpy

PACKAGE = 'bl_ext.user_default.flex_cuda_pt'
BACKENDS = {'cuda': 'OPTIX', 'vulkan': 'VULKAN'}
MODES = {'pt': 'OFF', 'sms': 'SMS'}  # Scene.flex_manifold's items
SEED_LIMIT = 1 << 16  # FLEX_SEED shifts the frame by seed << 16 in a 32-bit counter
CASTER = 64  # Material.opaque's bit of a smooth refractive caster (renderer.h MANIFOLD_CASTER)

parser = argparse.ArgumentParser(prog='render.py')
parser.add_argument('--backend', choices=BACKENDS, required=True)
parser.add_argument('--mode', choices=MODES, nargs='+', required=True)
budget = parser.add_mutually_exclusive_group(required=True)
budget.add_argument('--spp', type=int, help='samples per pixel')
budget.add_argument('--seconds', type=float, help='sampling time, counted from the first sample (compile excluded)')
parser.add_argument('--seed', type=int, nargs='+', required=True)
parser.add_argument('--out', required=True, help='EXR path; with several runs a pattern holding {mode} and {seed}')
parser.add_argument('--skip-existing', action='store_true', help='leave runs whose OUT.exr.json exists')
parser.add_argument('--restir', type=int, choices=(0, 1), default=0, help='ReSTIR PT (default off: plain estimator)')
parser.add_argument('--percent', type=int, default=0, help='resolution percentage, 0 keeps the scene\'s')
parser.add_argument('--batch', type=int, default=0, help='most samples per request (engine default 64); '
    'smaller stops a --seconds render closer to its time')
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
if any(not 0 <= seed < SEED_LIMIT for seed in args.seed): sys.exit(f'render.py: seeds outside 0..{SEED_LIMIT - 1}')
RUNS = [(mode, seed) for seed in args.seed for mode in args.mode]
paths = [os.path.abspath(args.out.format(mode=mode, seed=seed, backend=args.backend)) for mode, seed in RUNS]
if len(set(paths)) != len(paths): sys.exit('render.py: several runs share an output: put {mode} and {seed} in --out')
if args.spp is not None and args.spp < 1: sys.exit('render.py: --spp must be at least 1')
if args.seconds is not None and args.seconds <= 0: sys.exit('render.py: --seconds must be positive')

if not addon_utils.check(PACKAGE)[1]: addon_utils.enable(PACKAGE, default_set=False)
module = sys.modules.get(PACKAGE)
if module is None: sys.exit(f'render.py: {PACKAGE} not installed in BLENDER_USER_RESOURCES='
    f'{os.environ.get("BLENDER_USER_RESOURCES", "(unset: refusing to use ~/.config/blender)")}')
if not os.environ.get('BLENDER_USER_RESOURCES'): sys.exit('render.py: BLENDER_USER_RESOURCES unset')
missing = [mode for mode in args.mode if MODES[mode] not in module.MANIFOLDS]
if missing: sys.exit(f'render.py: modes {missing} not in this build\'s Caustics modes {module.MANIFOLDS}')
device = BACKENDS[args.backend]
if device not in module.runnable: sys.exit(f'render.py: backend {device} not runnable here (runnable: {module.runnable})')
bpy.context.preferences.addons[PACKAGE].preferences.device = device

scene = bpy.context.scene
scene.render.engine = 'FLEX'
if args.percent: scene.render.resolution_percentage = args.percent
scene.render.use_border = False
scene.render.use_persistent_data = False
for prefix in module.PREFIXES:  # Render settings and the viewport's copies alike
    setattr(scene, prefix + 'denoise', False)
    setattr(scene, prefix + 'restir', bool(args.restir))
    setattr(scene, prefix + 'reuse', False)
scene.flex_samples = args.spp if args.spp is not None else 1 << 30
if args.batch: module.RENDER_SAMPLES = args.batch
settings = scene.render.image_settings
settings.file_format, settings.color_depth, settings.exr_codec, settings.color_mode = 'OPEN_EXR', '32', 'ZIP', 'RGBA'
scene.render.use_file_extension = False

# Each answer's time and accumulated sums, the last kept: the raw result the EXR must equal
Flex = module.Flex
answers = []
last = {}
seconds = args.seconds
trace = Flex.trace
def traced(self, *a, **k):
    launched, sums = trace(self, *a, **k)
    answers.append((time.perf_counter(), launched, int(sums[0, 0, 3]) if sums is not None else 0))
    if sums is not None:  # Its casters as the export flagged them; no reference kept to the engine or its renderer
        last['sums'] = numpy.array(sums)
        last['casters'] = sum(1 for row in self.shape[1] if int(row[1]) & CASTER) if self.shape else -1
    return launched, sums
Flex.trace = traced
# A --seconds render stops at the first answer past its deadline, counted from its first answer (the first sample,
# after the scene's sync and module compile)
def broken(self):
    return seconds is not None and len(answers) > 0 and answers[-1][0] - answers[0][0] >= seconds
Flex.test_break = broken

for (mode, seed), path in zip(RUNS, paths):
    if args.skip_existing and os.path.exists(path + '.json'):
        print(f'FCPT_RENDER skipped existing {path}', flush=True)
        continue
    # The renderer reads FLEX_SEED as it starts: a process per engine, spawned at each render (no persistent data)
    os.environ['FLEX_SEED'] = str(seed)
    for prefix in module.PREFIXES: setattr(scene, prefix + 'manifold', MODES[mode])
    scene.render.filepath = path
    os.makedirs(os.path.dirname(path), exist_ok=True)
    answers.clear()
    last.clear()
    started = time.perf_counter()
    bpy.ops.render.render(write_still=True)
    wall = time.perf_counter() - started
    if 'sums' not in last: sys.exit('render.py: the renderer answered no samples (see its stderr above)')
    sums = last['sums']
    spp = int(sums[0, 0, 3])
    if args.spp is not None and spp != args.spp: sys.exit(f'render.py: {spp} samples reached of {args.spp}')
    # The renderer's whole image (no border), as the engine divides it, against what Blender wrote
    pixels = sums * (1 / spp)
    written = bpy.data.images.load(scene.render.filepath)
    read = numpy.empty(written.size[0] * written.size[1] * 4, numpy.float32)
    written.pixels.foreach_get(read)
    read = read.reshape(pixels.shape)
    mismatch = float(numpy.abs(read - pixels).max())
    if mismatch > 0: sys.exit(f'render.py: the EXR differs from the raw sums by up to {mismatch}')
    bpy.data.images.remove(written)
    casters = last['casters']
    sampling = answers[-1][0] - answers[0][0]
    # Sidecar for stats.py's equal-time metric: OUT.exr.json
    record = {'out': scene.render.filepath, 'scene': bpy.data.filepath, 'backend': args.backend, 'mode': mode,
        'seed': seed, 'flex_manifold': scene.flex_manifold, 'flex_restir': scene.flex_restir,
        'flex_denoise': scene.flex_denoise, 'restir': args.restir, 'width': pixels.shape[1], 'height': pixels.shape[0], 'spp': spp,
        'wall_s': wall, 'sampling_s': sampling, 'first_answer_s': answers[0][0] - started, 'requests': len(answers),
        'caster_rows': casters}
    json.dump(record, open(scene.render.filepath + '.json', 'w'), indent=1)
    print(f'FCPT_RENDER out={scene.render.filepath} backend={args.backend} mode={mode} seed={seed} '
          f'flex_manifold={scene.flex_manifold} flex_restir={scene.flex_restir} flex_denoise={scene.flex_denoise} '
          f'size={pixels.shape[1]}x{pixels.shape[0]} spp={spp} wall_s={wall:.3f} '
          f'sampling_s={sampling:.3f} first_answer_s={answers[0][0] - started:.3f} requests={len(answers)} '
          f'caster_rows={casters} mean_rgb={",".join(f"{v:.6g}" for v in pixels[..., :3].mean(axis=(0, 1)))}',
          flush=True)
