#!/usr/bin/env python3
# stats.py: compares K independent renders (different seeds) of mode A with K' of mode B, per region.
# Usage: venv/bin/python stats.py --a A_1.exr ... --b B_1.exr ... [--name-a pt] [--name-b sms] [--grid 8]
#            [--rect NAME:X0,Y0,X1,Y1 ...] [--channel lum|r|g|b] [--eps 0.01] [--json OUT.json] [--all]
# Per region (an N x N grid of tiles, plus rectangles in pixels from the top-left corner, ends exclusive): each
# render's mean over the region, then across seeds the mean, its standard error (sample std / sqrt(K)), and
# z = |meanA - meanB| / sqrt(seA^2 + seB^2), flagged past 3 and 4, with Welch's degrees of freedom and the t
# distribution's two-sided p (a z of K = 2 has one degree of freedom a side: heavy tails, few seeds flag often).
# Noise, per mode: per-pixel variance across seeds over (pooled mean^2 + eps), averaged (relVar, a single render's
# expected relMSE when unbiased), and the renders' relMSE against the pooled mean of both modes; with render.py's
# OUT.exr.json sidecars, relVar x sampling time: the equal-time cost (lower wins).
import argparse, json, math, os, sys
import numpy, OpenEXR

LUMINANCE = numpy.array((0.2126, 0.7152, 0.0722), numpy.float32)  # Rec. 709
CHANNELS = {'r': 0, 'g': 1, 'b': 2}
FLAGS = (3.0, 4.0)
BETA_ITERATIONS = 300
BETA_TOLERANCE = 3e-14
TINY = 1e-300

def load(path):  # Linear RGB, rows from the top, as float64
    channels = OpenEXR.File(path, separate_channels=True).channels()
    names = {name.rsplit('.', 1)[-1]: name for name in channels}  # 'R' or 'Combined.R' alike
    missing = [c for c in 'RGB' if c not in names]
    if missing: sys.exit(f'stats.py: {path} lacks channels {missing} (has {sorted(channels)})')
    return numpy.stack([channels[names[c]].pixels for c in 'RGB'], axis=-1).astype(numpy.float64)

def scalar(image, channel):
    return image @ LUMINANCE.astype(numpy.float64) if channel == 'lum' else image[..., CHANNELS[channel]]

def betacf(a, b, x):  # Continued fraction of the regularized incomplete beta function (modified Lentz)
    qab, qap, qam = a + b, a + 1, a - 1
    c, d = 1.0, 1 - qab * x / qap
    d = 1 / (d if abs(d) > TINY else TINY)
    h = d
    for m in range(1, BETA_ITERATIONS + 1):
        m2 = 2 * m
        for aa in (m * (b - m) * x / ((qam + m2) * (a + m2)), -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))):
            d = 1 + aa * d
            d = 1 / (d if abs(d) > TINY else TINY)
            c = 1 + aa / c
            c = c if abs(c) > TINY else TINY
            h *= d * c
        if abs(d * c - 1) < BETA_TOLERANCE: break
    return h

def betainc(a, b, x):  # I_x(a, b)
    if x <= 0: return 0.0
    if x >= 1: return 1.0
    front = math.exp(math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log(1 - x))
    if x < (a + 1) / (a + b + 2): return front * betacf(a, b, x) / a
    return 1 - front * betacf(b, a, 1 - x) / b

def t_two_sided(t, df):  # P(|T| > t), T Student's t of df degrees of freedom
    if not math.isfinite(t): return 0.0
    if df <= 0 or not math.isfinite(df): return math.erfc(abs(t) / math.sqrt(2))
    return betainc(df / 2, 0.5, df / (df + t * t))

def regions(width, height, grid, rects):
    out = []
    for j in range(grid):
        for i in range(grid):
            x0, x1 = i * width // grid, (i + 1) * width // grid
            y0, y1 = j * height // grid, (j + 1) * height // grid
            if x1 > x0 and y1 > y0: out.append((f'tile{j},{i}', x0, y0, x1, y1))
    for rect in rects:
        name, _, box = rect.partition(':')
        x0, y0, x1, y1 = (int(v) for v in box.split(','))
        if not (0 <= x0 < x1 <= width and 0 <= y0 < y1 <= height):
            sys.exit(f'stats.py: rectangle {rect} outside the {width}x{height} image or empty')
        out.append((name, x0, y0, x1, y1))
    return out

def sidecar(path):
    side = path + '.json'
    return json.load(open(side)) if os.path.exists(side) else None

def summary(stack, k):  # Mean over seeds, standard error of it, per-pixel or per-region
    mean = stack.mean(axis=0)
    se = stack.std(axis=0, ddof=1) / math.sqrt(k)
    return mean, se

def main():
    parser = argparse.ArgumentParser(prog='stats.py')
    parser.add_argument('--a', nargs='+', required=True, help='mode A renders, one per seed')
    parser.add_argument('--b', nargs='+', required=True, help='mode B renders, one per seed')
    parser.add_argument('--name-a', default='A')
    parser.add_argument('--name-b', default='B')
    parser.add_argument('--grid', type=int, default=8)
    parser.add_argument('--rect', action='append', default=[], help='NAME:X0,Y0,X1,Y1 in pixels, top-left origin')
    parser.add_argument('--regions', help='JSON:SCENE: every [x0, y0, x1, y1] under SCENE\'s "regions" in that '
        'file (make_scenes.py\'s regions.json) as a rectangle')
    parser.add_argument('--channel', choices=('lum', 'r', 'g', 'b'), default='lum')
    parser.add_argument('--eps', type=float, default=0.01, help='relMSE denominator offset: (ref^2 + eps)')
    parser.add_argument('--json', help='write every number here')
    parser.add_argument('--all', action='store_true', help='print every region, not only rectangles and flagged')
    args = parser.parse_args()
    if args.regions:
        path, _, name = args.regions.rpartition(':')
        found = json.load(open(path)).get(name)
        if found is None: sys.exit(f'stats.py: no scene {name} in {path}')
        args.rect += [f'{key}:{",".join(str(v) for v in box)}' for key, box in found['regions'].items()
            if isinstance(box, list) and len(box) == 4 and all(isinstance(v, int) for v in box)]
    if len(args.a) < 2 or len(args.b) < 2: sys.exit('stats.py: at least 2 renders per mode (standard errors)')
    images = {side: numpy.stack([load(p) for p in paths]) for side, paths in (('a', args.a), ('b', args.b))}
    shapes = {images[s].shape[1:] for s in images}
    if len(shapes) != 1: sys.exit(f'stats.py: image sizes differ: {shapes}')
    for side, paths in (('a', args.a), ('b', args.b)):
        stack = images[side]
        if not numpy.isfinite(stack).all(): sys.exit(f'stats.py: non-finite pixels in mode {side} renders')
        for i in range(len(paths)):
            for j in range(i + 1, len(paths)):
                if numpy.array_equal(stack[i], stack[j]):
                    sys.exit(f'stats.py: {paths[i]} and {paths[j]} are identical: not independent (seed not applied?)')
    height, width = images['a'].shape[1:3]
    ka, kb = len(args.a), len(args.b)
    values = {s: scalar(images[s], args.channel) for s in images}  # K x H x W
    rows = []
    for name, x0, y0, x1, y1 in regions(width, height, args.grid, args.rect):
        per = {s: values[s][:, y0:y1, x0:x1].mean(axis=(1, 2)) for s in values}
        ma, sa = summary(per['a'], ka)
        mb, sb = summary(per['b'], kb)
        se = math.sqrt(sa * sa + sb * sb)
        diff = float(mb - ma)
        z = abs(diff) / se if se > 0 else (0.0 if diff == 0 else math.inf)
        va, vb = sa * sa, sb * sb  # Welch-Satterthwaite
        df = (va + vb) ** 2 / (va * va / (ka - 1) + vb * vb / (kb - 1)) if va + vb > 0 else math.inf
        rel = lambda s: float((values[s][:, y0:y1, x0:x1].var(axis=0, ddof=1) / (
            ((values['a'][:, y0:y1, x0:x1].sum(axis=0) + values['b'][:, y0:y1, x0:x1].sum(axis=0)) / (ka + kb)) ** 2
            + args.eps)).mean())
        rows.append({'region': name, 'box': [x0, y0, x1, y1], 'mean_a': float(ma), 'se_a': float(sa),
            'mean_b': float(mb), 'se_b': float(sb), 'diff_b_minus_a': diff,
            'rel_diff': diff / float(ma) if ma != 0 else math.inf, 'z': z, 'welch_df': df, 'p': t_two_sided(z, df),
            'relvar_a': rel('a'), 'relvar_b': rel('b'), 'flag': '>4' if z > FLAGS[1] else '>3' if z > FLAGS[0] else ''})
    # Noise over the whole image, per pixel, against the pooled mean of both modes
    pooled = (values['a'].sum(axis=0) + values['b'].sum(axis=0)) / (ka + kb)
    denominator = pooled ** 2 + args.eps
    noise = {}
    for side, k, paths in (('a', ka, args.a), ('b', kb, args.b)):
        relvar = float((values[side].var(axis=0, ddof=1) / denominator).mean())
        relmse = float((((values[side] - pooled) ** 2) / denominator).mean())
        cars = [sidecar(p) for p in paths]
        times = [c['sampling_s'] for c in cars if c]
        spps = [c['spp'] for c in cars if c]
        seconds = sum(times) / len(times) if len(times) == k else None
        noise[side] = {'k': k, 'relvar': relvar, 'relmse_vs_pooled': relmse, 'mean_sampling_s': seconds,
            'spp': spps, 'cost_relvar_x_s': relvar * seconds if seconds else None,
            'samples_per_s': sum(spps) / sum(times) if len(times) == k and sum(times) > 0 else None}
    flagged3 = sum(r['z'] > FLAGS[0] for r in rows)
    flagged4 = sum(r['z'] > FLAGS[1] for r in rows)
    # What chance alone gives: per region P(|t_df| > 3) at its own Welch df, summed
    expected3 = sum(t_two_sided(FLAGS[0], r['welch_df']) for r in rows)
    expected4 = sum(t_two_sided(FLAGS[1], r['welch_df']) for r in rows)
    bonferroni = 0.05 / len(rows)
    significant = [r['region'] for r in rows if r['p'] < bonferroni]

    print(f'{args.name_a}: {ka} renders, {args.name_b}: {kb} renders, {width}x{height}, channel {args.channel}, '
          f'{len(rows)} regions ({args.grid}x{args.grid} tiles + {len(args.rect)} rectangles)')
    head = f'{"region":>12} {"mean_" + args.name_a:>12} {"se":>9} {"mean_" + args.name_b:>12} {"se":>9} {"B-A rel":>8} ' \
        f'{"z":>7} {"df":>5} {"p":>8} {"relvar_" + args.name_a:>10} {"relvar_" + args.name_b:>10} flag'
    print(head)
    for r in rows:
        if args.all or r['flag'] or not r['region'].startswith('tile'):
            print(f'{r["region"]:>12} {r["mean_a"]:12.6g} {r["se_a"]:9.3g} {r["mean_b"]:12.6g} {r["se_b"]:9.3g} '
                  f'{r["rel_diff"]:+8.3f} {r["z"]:7.2f} {r["welch_df"]:5.1f} {r["p"]:8.2g} {r["relvar_a"]:10.4g} '
                  f'{r["relvar_b"]:10.4g} {r["flag"]}')
    worst = max(rows, key=lambda r: r['z'])
    print(f'flagged z>3: {flagged3} (chance alone expects {expected3:.2f}), z>4: {flagged4} (expects {expected4:.2f}); '
          f'max z {worst["z"]:.2f} at {worst["region"]}; Bonferroni p<{bonferroni:.2g}: {significant or "none"}')
    if min(ka, kb) < 5:
        print(f'note: K={ka}/{kb} seeds: standard errors from so few seeds are themselves noisy; judge z by p '
              '(t, Welch df) and use K>=8 for a verdict')
    for side, name in (('a', args.name_a), ('b', args.name_b)):
        n = noise[side]
        timing = (f', sampling {n["mean_sampling_s"]:.3f} s, spp {n["spp"]}, {n["samples_per_s"]:.1f} spp/s, '
                  f'cost relVar*s {n["cost_relvar_x_s"]:.4g}') if n['mean_sampling_s'] else ' (no sidecars: no timing)'
        print(f'noise {name}: relVar {n["relvar"]:.4g}, relMSE vs pooled mean {n["relmse_vs_pooled"]:.4g}{timing}')
    if noise['a']['cost_relvar_x_s'] and noise['b']['cost_relvar_x_s']:
        ratio = noise['a']['cost_relvar_x_s'] / noise['b']['cost_relvar_x_s']
        print(f'equal-time efficiency {args.name_b} over {args.name_a}: {ratio:.3f}x (>1: {args.name_b} less noise '
              'per second)')
    if args.json:
        json.dump({'a': args.a, 'b': args.b, 'name_a': args.name_a, 'name_b': args.name_b, 'channel': args.channel,
            'regions': rows, 'noise': noise, 'flagged3': flagged3, 'flagged4': flagged4, 'expected3': expected3,
            'expected4': expected4, 'bonferroni_significant': significant}, open(args.json, 'w'), indent=1)

main()
