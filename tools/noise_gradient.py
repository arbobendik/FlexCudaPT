# noise_gradient.py: NOISE_D's fractalGradient of renderer.cu and renderer.slang, compiled for the CPU as they are, run
# from the repository against a float64 port of noise() and fractal()'s fBm with analytic gradients (ws2's noise_d.py)
import itertools, numpy, re, subprocess, sys, tempfile
U32 = numpy.uint32
def rot(x, k): return (x << U32(k)) | (x >> U32(32 - k))
def jenkins3(x, y, z):
    with numpy.errstate(over='ignore'):
        a, b, c = (U32(0xdeadbeef + (3 << 2) + 13) + key for key in (x, y, z))
        c ^= b; c -= rot(b, 14); a ^= c; a -= rot(c, 11); b ^= a; b -= rot(a, 25); c ^= b; c -= rot(b, 16)
        a ^= c; a -= rot(c, 4); b ^= a; b -= rot(a, 14); c ^= b; c -= rot(b, 24)
    return c
def noise(p):  # noise(p, w, 3) and its gradient
    q = numpy.fmod(p, 100000) + 0.5 * (numpy.abs(p) >= 1000000)
    low, rows, s, g = numpy.floor(q), numpy.arange(len(p)), numpy.zeros(len(p)), numpy.zeros((len(p), 3))
    fade, dfade = lambda x: x * x * x * (x * (x * 6 - 15) + 10), lambda x: 30 * x * x * (x - 1) * (x - 1)
    for corner in range(8):
        d = numpy.array([corner & 1, corner >> 1 & 1, corner >> 2])
        f = q - low - d
        h = jenkins3(*((low[:, k].astype(numpy.int64) + d[k]).astype(numpy.int32).view(U32) for k in range(3))) & 15
        ui, vi = numpy.where(h < 8, 0, 1), numpy.where(h < 4, 1, numpy.where((h == 12) | (h == 14), 0, 2))
        su, sv = numpy.where(h & 1, -1.0, 1.0), numpy.where(h & 2, -1.0, 1.0)
        term = su * f[rows, ui] + sv * f[rows, vi]
        w = [numpy.where(d[k] != 0, fade(f[:, k] + 1), 1 - fade(f[:, k])) for k in range(3)]
        dw = [numpy.where(d[k] != 0, dfade(f[:, k] + 1), -dfade(f[:, k])) for k in range(3)]
        grad = su[:, None] * numpy.eye(3)[ui] + sv[:, None] * numpy.eye(3)[vi]
        weight = w[0] * w[1] * w[2]
        s += weight * term
        g += numpy.stack((dw[0] * w[1] * w[2], w[0] * dw[1] * w[2], w[0] * w[1] * dw[2]), 1) * term[:, None]
        g += weight[:, None] * grad
    return 0.9820 * s, 0.9820 * g
def fbm(p, detail, roughness, lacunarity, kind):  # fractal(p, params, (0, 0, kind), 0, 3) and its gradient
    scale, amp, maxamp, s, g = 1.0, 1.0, 0.0, 0, 0
    for i in range(int(detail) + 1):
        n, gn = noise(p * scale)
        s, g, maxamp, amp, scale = s + n * amp, g + gn * amp * scale, maxamp + amp, amp * roughness, scale * lacunarity
    normed = lambda s, g, m: (kind * s + (1 - kind) * (0.5 * s / m + 0.5), g * (kind + (1 - kind) * 0.5 / m))
    whole, rmd = normed(s, g, maxamp), detail - numpy.floor(detail)
    if rmd == 0: return whole
    n, gn = noise(p * scale)
    last = normed(s + n * amp, g + gn * amp * scale, maxamp + amp)
    return whole[0] * (1 - rmd) + last[0] * rmd, whole[1] * (1 - rmd) + last[1] * rmd
def extract(path, names):  # The named functions of a source, each from its line to its braces' close
    src, out = open(path).read(), []
    for name in names:
        start = re.search(r'^[^\n]*\b' + re.escape(name) + r'\(', src, re.M).start()
        end, depth = src.index('{', start), 0
        while end == src.index('{', start) or depth:
            depth += {'{': 1, '}': -1}.get(src[end], 0)
            end += 1
        out.append(src[start:end])
    return '\n'.join(out)
NAMES = ['uint rotate', 'uint jenkins', 'float fade', 'float wrapped', 'float dfade', 'noiseGradient', 'fbmGradient',
    'float3 fractalGradient']
CU = ('#include <cmath>\n#include <cstring>\n#define __device__\n#define __noinline__\n'
    'struct float3 { float x, y, z; };\n'
    'float __int_as_float(int i) { float f; memcpy(&f, &i, 4); return f; }\n'
    'struct float4 { float x, y, z, w; };\nfloat3 make_float3(float x, float y, float z) { return {x, y, z}; }\n'
    'float4 make_float4(float x, float y, float z, float w) { return {x, y, z, w}; }\n'
    '#define OP(o) float3 operator o(float3 a, float3 b) { return {a.x o b.x, a.y o b.y, a.z o b.z}; }\n'
    'OP(+) OP(-) OP(*)\n'
    'float3 operator*(float3 a, float s) { return {a.x * s, a.y * s, a.z * s}; }\n'
    'float4 operator*(float4 a, float s) { return {a.x * s, a.y * s, a.z * s, a.w * s}; }\n'
    'float dot(float3 a, float3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }\n'
    'float4 mix(float4 a, float4 b, float t) { return {a.x * (1 - t) + b.x * t, a.y * (1 - t) + b.y * t,'
    ' a.z * (1 - t) + b.z * t, a.w * (1 - t) + b.w * t}; }\n'
    + extract('src/shaders/renderer.cu', [n.replace('uint ', 'unsigned ') for n in NAMES]))
PROBE = 'float3 probe(float3 p, float3 a, float3 b, float3 c, float3 d) { return fractalGradient(p, a, b, c, d); }\n'
SLANG = extract('src/shaders/renderer.slang', ['float4 mix'] + NAMES) + '\n[CudaDeviceExport] public ' + PROBE
MAIN = ('\n#include <cstdio>\nint main() { float v[15];\n'
    '    for (;;) { for (float& x : v) if (scanf("%f", &x) != 1) return 0;\n'
    '        const auto r = probe({v[0], v[1], v[2]}, {v[3], v[4], v[5]}, {v[6], v[7], v[8]}, {v[9], v[10], v[11]},'
    ' {v[12], v[13], v[14]});\n        printf("%.9g %.9g %.9g\\n", r.x, r.y, r.z); } }\n')
# 1e5 points: details 0 to 3.7, two roughness and lacunarity pairs, normalized (kind 0) and not, each in float32
rng, rows, failed = numpy.random.default_rng(5), [], False
for detail, (roughness, lacunarity), kind in itertools.product((0, 1, 2, 2.5, 3, 3.7), ((0.5, 2), (0.75, 1.7)), (0, 1)):
    p = rng.uniform(-60, 60, (4167, 3)).astype(numpy.float32).astype(numpy.float64)
    dpx, dpy = (rng.normal(size=(2, len(p), 3)) * 1e-2).astype(numpy.float32).astype(numpy.float64)
    n, g = fbm(p, detail, roughness, lacunarity, kind)
    rows.append(numpy.column_stack((p, numpy.tile((detail, roughness, lacunarity, 0, 0, kind), (len(p), 1)), dpx,
        dpy, n, (g * dpx).sum(1), (g * dpy).sum(1), numpy.linalg.norm(g, axis=1))))
rows = numpy.concatenate(rows).astype(numpy.float32).astype(numpy.float64)
text = '\n'.join(' '.join(f'{x:.9g}' for x in row[:15]) for row in rows)
with tempfile.TemporaryDirectory() as tmp:
    open(tmp + '/cu.cpp', 'w').write(CU + '\n' + PROBE + MAIN)
    open(tmp + '/s.slang', 'w').write(SLANG)
    subprocess.run(['.deps/slang-2026.19/bin/slangc', tmp + '/s.slang', '-target', 'cpp', '-o', tmp + '/s.cpp'],
        check=True)
    s = re.sub(r'#include ".*/slang-cpp-prelude.h"', '#include "slang-cpp-prelude.h"', open(tmp + '/s.cpp').read())
    open(tmp + '/s.cpp', 'w').write(s + MAIN)
    for name, flags in (('cu', []), ('s', ['-I.deps/slang-2026.19/include'])):
        subprocess.run(['g++', '-std=c++20', '-O2', '-march=native', *flags, f'{tmp}/{name}.cpp', '-o',
            f'{tmp}/{name}'], check=True)
        out = subprocess.run([f'{tmp}/{name}'], input=text, capture_output=True, text=True).stdout.split()
        out = numpy.array(out, numpy.float64).reshape(-1, 3)
        value = numpy.abs(out[:, 0] - rows[:, 15]).max()
        steps = [numpy.linalg.norm(rows[:, 9 + 3 * k:12 + 3 * k], axis=1) for k in (0, 1)]
        dots = max((numpy.abs(out[:, 1 + k] - rows[:, 16 + k]) / (1e-3 * rows[:, 18] * steps[k] + 1e-7)).max()
            for k in (0, 1))
        print(f'{name}: {len(out)} points, value off by {value:.2e} (< 5e-5), steps by {dots:.3f} of 1e-3 |g| |dp|')
        failed = failed or value >= 5e-5 or dots >= 1 or len(out) != len(rows)
sys.exit(int(failed))
