# SMS test harness: plain path tracing vs specular manifold sampling

Headless renders of the Flex (FCPT) Blender engine on OptiX (CUDA) or Vulkan, with the Caustics mode Off (`pt`) or
SMS (`sms`), to linear float EXRs, plus per-region statistics across independent seeds. It is used to check that
converged SMS equals converged plain path tracing (unbiasedness) and to measure noise at equal time.

Paths are relative to the workspace root. Outputs, the private Blender resources and the OptiX cache live in
`$SMS_WORK` (default `.agent/sms`). The GPU queue script is `$GPU_QUEUE` (default
`~/projects/flex-cuda-pt/.agent/guard/gpu-queue.sh`).

## Files

- `make_scenes.py`, `SCENES.md`: builds the test scenes procedurally (sphere ring, pool, dispersive prism, caustic
  through a medium, water tank with an HDRI sun, furnace, and partition-gap scenes); `SCENES.md` lists each scene's
  purpose, values and image regions.
- `render.py`, `render.sh`: one headless render per seed and mode, through the GPU queue.
- `render-box.sh`, `install-box.sh`: the same on the shared box (its own `/usr/local/bin/gpu-queue`).
- `run_set.sh`: renders a set of seeds a few per GPU ticket, retrying killed tickets, until every EXR exists.
- `stats.py`: per-region means, standard errors across seeds, z-scores, and equal-time noise.

## Setup

Never use `make install` or `make test` for this: both install into `~/.config/blender`. The harness installs into
private resources instead.

```sh
python3 -m venv --system-site-packages .agent/sms/venv && .agent/sms/venv/bin/pip install OpenEXR
make build/flex.zip
$GPU_QUEUE tools/sms/install.sh          # enabling the extension probes both renderers, so it runs as a GPU ticket
blender -b --factory-startup --python-exit-code 1 -P tools/sms/make_scenes.py   # scenes into .agent/sms/scenes
```

## Render

```sh
tools/sms/render.sh .agent/sms/scenes/sms_sphere_ring.blend --backend cuda --mode pt sms --seed 1 2 3 \
    --spp 1024 --restir 0 --skip-existing --out '.agent/sms/runs/ring/{backend}-{mode}-s{seed}.exr'
tools/sms/run_set.sh ring .agent/sms/scenes/sms_sphere_ring.blend cuda sms 1024 3 1 2 3 4 5 6
```

Arguments of `render.py` (after `--`):

- `--backend cuda|vulkan`: the extension preference `device` (`OPTIX` / `VULKAN`).
- `--mode pt|sms ...`: `Scene.flex_manifold` = `OFF` / `SMS`.
- `--spp N`, or `--seconds S` (stops at the first answer after S seconds of sampling, scene sync and compile
  excluded); `--batch B` caps samples per request.
- `--seed K ...` (0..65535): sets `FLEX_SEED` for each run's renderer process.
- `--restir 0|1`: ReSTIR, default 0 (plain estimator, independent samples).
- `--percent P`: resolution percentage.
- `--out OUT.exr`, a pattern with `{mode}`, `{seed}`, `{backend}` for several runs: RGBA float32 EXR, linear,
  undenoised. render.py reloads it and fails unless it equals the renderer's raw sums over spp bit for bit, and
  writes `OUT.exr.json` (spp, wall and sampling seconds, caster count) beside it.

`caster_rows` in the sidecar counts materials flagged as SMS casters: 0 means SMS has nothing to do and `sms` renders
the same estimator as `pt`.

## Statistics

```sh
.agent/sms/venv/bin/python tools/sms/stats.py --name-a pt --name-b sms \
    --a .agent/sms/runs/ring/cuda-pt-s{1..6}.exr --b .agent/sms/runs/ring/cuda-sms-s{1..6}.exr \
    --regions .agent/sms/scenes/regions.json:sms_sphere_ring [--grid 8] [--json out.json]
```

Per region (an 8x8 grid plus the scene's named rectangles): the mean over seeds of each render's region mean, its
standard error, z = |mA - mB| / sqrt(seA^2 + seB^2), Welch degrees of freedom and p-value, and per mode the relative
variance across seeds; from the sidecars, variance times sampling seconds gives the equal-time efficiency.

## Notes

- Flex's random numbers repeat per view, so two renders would be bit-identical. `flex-seed.patch` is a local
  measurement patch, never shipped: `git apply tools/sms/flex-seed.patch` before building the measurement binary. It
  offsets the frame the walk's random numbers come from by `FLEX_SEED << 16` (0 or unset leaves the renderer unchanged).
  Both arms of every comparison run the same patched binary.
- With K seeds each standard error has K - 1 degrees of freedom: use the p-values and K >= 6 for a verdict.
- A point light behind glass cannot be reached by plain path tracing; use area, mesh or world lights for equality
  checks.
- The first render of a scene compiles its OptiX module (cached in `$SMS_WORK/optix-cache`); compare sampling time,
  not wall time.
