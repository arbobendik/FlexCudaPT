static const unsigned LOBE_SAMPLED = 7u; // The lobe of a light's sample, of no kind of ray, nor a camera's
// A hit at o + t d on a triangle of corners v errs off its face by LIFT (sum of |v|'s largest, |o|'s and t) at most, in
// float's rounding u = 2^-24 of each step: o + t d's sum, v - o, and two of t's quotient => LIFT = 4 u. On a solid
// surface the walk takes it RETREAT (|o| + t) before the hit, on the segment just crossed free of hits, four times what
// it may err by; one passing light keeps its point, which the layers and media behind it are measured from
static const float LIFT = 4 * 5.9604645e-8f, RETREAT = 4 * LIFT;
// Share of a ray cone's width a mip level covers, 2^-1.5
static const float CONE_SHARE = 0.35355339f;
// Ray a surface or the world is shaded for: from the camera or a shadow ray, its lobe, bounce and length,
// and its cone: its width where it hits and the mip level of the hit's UVs that width covers
struct Ray { bool camera, shadow; unsigned lobe; float depth, length, width, level;
    float2 raster = {-1, -1}; }; // Its sample's raster point at a camera ray's first hit, (-1, -1) else
__device__ float lightPath(IN(Ray) ray, int output) {
    switch (output) {
        case 0: return ray.camera;
        case 1: return ray.shadow;
        case 2: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_SHEEN_VELVET || ray.lobe == LOBE_TOON;
        case 3: return ray.lobe == LOBE_REFRACT || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_COAT;
        case 5: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_SHEEN_VELVET
            || ray.lobe == LOBE_TOON || ray.lobe == LOBE_COAT;
        case 6: return ray.lobe == LOBE_REFRACT;
        case 8: return ray.length;
        default: return ray.depth;
    }
}

// Logarithm of a to the base b, zero where undefined
__device__ float logarithm(float a, float b) { return a > 0 && b > 0 && b != 1 ? logf(a) / logf(b) : 0; }
// sRGB to linear
__device__ float decode(float c) { return c < 0.04045f ? fmaxf(c, 0) / 12.92f : powf((c + 0.055f) / 1.055f, 2.4f); }
// a to the power of b, zero where undefined
__device__ float power(float a, float b) {
    return b == 0 ? 1 : a == 0 || a < 0 && b != truncf(b) ? 0 : a > 0 ? powf(a, b)
        : (fmodf(b, 2) == 0 ? 1 : -1) * powf(-a, b);
}
// RGB to HSV and HSL and back
__device__ float3 toHsv(float3 c) {
    const float high = fmaxf(c.x, fmaxf(c.y, c.z)), delta = high - fminf(c.x, fminf(c.y, c.z));
    if (high == 0 || delta == 0) return make_float3(0, 0, high);
    const float3 d = (make_float3(high, high, high) - c) / delta;
    const float h = (c.x == high ? d.z - d.y : c.y == high ? 2 + d.x - d.z : 4 + d.y - d.x) / 6;
    return make_float3(h < 0 ? h + 1 : h, delta / high, high);
}
__device__ float3 fromHsv(float3 c) {
    const float s = c.y, v = c.z, h = (c.x == 1 ? 0 : c.x) * 6, i = floorf(h), f = h - i;
    const float p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
    return s == 0 ? make_float3(v, v, v) : i == 0 ? make_float3(v, t, p) : i == 1 ? make_float3(q, v, p)
        : i == 2 ? make_float3(p, v, t) : i == 3 ? make_float3(p, q, v) : i == 4 ? make_float3(t, p, v)
        : make_float3(v, p, q);
}
__device__ float3 toHsl(float3 c) {
    const float high = fmaxf(c.x, fmaxf(c.y, c.z)), low = fminf(c.x, fminf(c.y, c.z));
    const float l = fminf(1, (high + low) / 2), delta = high - low;
    if (delta == 0) return make_float3(0, 0, l);
    const float h = c.x == high ? (c.y - c.z) / delta + (c.y < c.z ? 6 : 0) : c.y == high ? (c.z - c.x) / delta + 2
        : (c.x - c.y) / delta + 4;
    return make_float3(h / 6, l > 0.5f ? delta / (2 - high - low) : delta / (high + low), l);
}
__device__ unsigned rotate(unsigned x, int k) { return x << k | x >> (32 - k); }
// Bob Jenkins' lookup3 hash of n keys
__device__ unsigned jenkins(int n, unsigned x, unsigned y = 0, unsigned z = 0, unsigned w = 0) {
    unsigned a = 0xdeadbeef + (n << 2) + 13 + x, b = 0xdeadbeef + (n << 2) + 13 + y, c = 0xdeadbeef + (n << 2) + 13 + z;
    if (n == 4) {
        a -= c; a ^= rotate(c, 4); c += b; b -= a; b ^= rotate(a, 6); a += c; c -= b; c ^= rotate(b, 8); b += a;
        a -= c; a ^= rotate(c, 16); c += b; b -= a; b ^= rotate(a, 19); a += c; c -= b; c ^= rotate(b, 4); b += a;
        a += w;
    }
    c ^= b; c -= rotate(b, 14); a ^= c; a -= rotate(c, 11); b ^= a; b -= rotate(a, 25); c ^= b; c -= rotate(b, 16);
    a ^= c; a -= rotate(c, 4); b ^= a; b -= rotate(a, 14); c ^= b; c -= rotate(b, 24);
    return c;
}
// Hash of the bits of n floats, in [0, 1]
__device__ float hashed(int n, float x, float y = 0, float z = 0, float w = 0) {
    return float(jenkins(n, __float_as_uint(x), __float_as_uint(y), __float_as_uint(z), __float_as_uint(w)))
        / float(0xFFFFFFFFu);
}
// White noise of the first dims components of p, w the fourth, its value or color
__device__ __noinline__ float3 white(float3 p, int dims, bool color, float w) {
    const float v = dims == 1 ? hashed(1, p.x) : dims == 2 ? hashed(2, p.x, p.y) : dims == 3 ? hashed(3, p.x, p.y, p.z)
        : hashed(4, p.x, p.y, p.z, w);
    if (!color) return make_float3(v, v, v);
    return dims == 1 ? make_float3(v, hashed(2, p.x, 1), hashed(2, p.x, 2)) : dims == 2
        ? make_float3(v, hashed(3, p.x, p.y, 1), hashed(3, p.x, p.y, 2)) : dims == 3
        ? make_float3(v, hashed(4, p.x, p.y, p.z, 1), hashed(4, p.x, p.y, p.z, 2))
        : make_float3(v, hashed(4, p.z, p.x, w, p.y), hashed(4, w, p.z, p.y, p.x));
}
// PCG hash of 2 to 4 integers, shifting signed
__device__ void pcg(INOUT unsigned v[4], int dims) {
    for (int k = 0; k < dims; ++k) v[k] = v[k] * 1664525u + 1013904223u;
    for (int round = 0; round < 2; ++round) {
        if (round) for (int k = 0; k < dims; ++k) v[k] ^= int(v[k]) >> 16;
        if (dims == 2) v[0] += v[1] * 1664525u, v[1] += v[0] * 1664525u;
        else if (dims == 3) v[0] += v[1] * v[2], v[1] += v[2] * v[0], v[2] += v[0] * v[1];
        else v[0] += v[1] * v[3], v[1] += v[2] * v[0], v[2] += v[0] * v[1], v[3] += v[1] * v[2];
    }
    for (int k = 0; k < dims; ++k) v[k] &= 0x7FFFFFFF;
}
// Voronoi cell's point offset into o, and its color: lookup3 in 1D, signed PCG in 2D to 4D
__device__ float3 site(const int c[4], int dims, OUT float o[4]) {
    ZEROED(o);
    if (dims == 1) return make_float3(o[0] = hashed(1, c[0]), hashed(2, c[0], 1), hashed(2, c[0], 2));
    unsigned v[4] = {unsigned(c[0]), unsigned(c[1]), unsigned(c[2]), unsigned(c[3])}, u[4] = {v[0], v[1], 0, 0};
    pcg(v, dims);
    for (int k = 0; k < dims; ++k) o[k] = float(v[k]) / float(0x7FFFFFFF);
    if (dims == 2) pcg(u, 3);
    return dims == 2 ? make_float3(u[0], u[1], u[2]) / float(0x7FFFFFFF) : make_float3(o[0], o[1], o[2]);
}
struct Cell { float distance; float3 color; float position[4]; };
// Voronoi texture: F1, F2 or smooth F1 and the metric by kind, randomness and smoothness in extra
__device__ Cell voronoi(const float q[4], int dims, float3 kind, float3 extra) {
    const int feature = int(kind.x), metric = int(kind.y);
    const float randomness = fminf(fmaxf(extra.x, 0), 1), smoothness = fminf(fmaxf(extra.y / 2, 0), 0.5f);
    const int reach = feature == 2 && smoothness != 0 ? 2 : 1;
    int cell[4] = {}, count = 1;
    for (int k = 0; k < dims; ++k) cell[k] = int(floorf(q[k])), count *= 2 * reach + 1;
    float best[2] = {3.402823e38f, 3.402823e38f}, smooth = 0, h = -1, positions[2][4] = {};
    float3 colors[2] = {};
    for (int n = 0; n < count; ++n) { // Through the cells around, the first axis fastest
        int c[4] = {};
        float o[4], position[4] = {}, sum = 0, high = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 2 * reach + 1) c[k] = cell[k] + m % (2 * reach + 1) - reach;
        const float3 color = site(c, dims, o);
        for (int k = 0; k < dims; ++k) {
            position[k] = c[k] - cell[k] + o[k] * randomness;
            const float d = fabsf(position[k] - (q[k] - cell[k]));
            sum += metric == 0 ? d * d : metric == 3 ? powf(d, kind.z) : d, high = fmaxf(high, d);
        }
        const float d = metric == 0 ? sqrtf(sum) : metric == 2 ? high : metric == 3 ? powf(sum, 1 / kind.z) : sum;
        if (reach == 2) { // Smooth F1, blending every cell's in
            if (h == -1) h = 1;
            else {
                const float x = fminf(fmaxf(0.5f + 0.5f * (smooth - d) / smoothness, 0), 1);
                h = x * x * (3 - 2 * x);
            }
            const float correction = smoothness * h * (1 - h);
            smooth = smooth * (1 - h) + d * h - correction;
            colors[0] = mix(colors[0], color, h) - make_float3(1, 1, 1) * (correction / (1 + 3 * smoothness));
            for (int k = 0; k < dims; ++k)
                positions[0][k] = positions[0][k] * (1 - h) + position[k] * h - correction / (1 + 3 * smoothness);
        } else if (d < best[0]) {
            best[1] = best[0], best[0] = d, colors[1] = colors[0], colors[0] = color;
            for (int k = 0; k < 4; ++k) positions[1][k] = positions[0][k], positions[0][k] = position[k];
        } else if (d < best[1]) {
            best[1] = d, colors[1] = color;
            for (int k = 0; k < 4; ++k) positions[1][k] = position[k];
        }
    }
    const int f = int(feature == 1);
    Cell out = {reach == 2 ? smooth : best[f], colors[f]};
    for (int k = 0; k < dims; ++k) out.position[dims == 1 ? 3 : k] = positions[f][k] + cell[k];
    return out;
}
// From the point to the point of the cell at offset from its own
__device__ void vectorTo(const int cell[4], const float local[4], int dims, float randomness, const int offset[4],
    OUT float v[4]) {
    int c[4] = {};
    float o[4];
    for (int k = 0; k < dims; ++k) c[k] = cell[k] + offset[k];
    site(c, dims, o);
    ZEROED(v);
    for (int k = 0; k < dims; ++k) v[k] = offset[k] + o[k] * randomness - local[k];
}
// Distance of a point to its Voronoi cell's edge, or the cell's n-sphere radius
__device__ float edge(const float q[4], int dims, float randomness, bool sphere) {
    int cell[4] = {}, count = 1;
    float local[4] = {};
    for (int k = 0; k < dims; ++k) cell[k] = int(floorf(q[k])), local[k] = q[k] - cell[k], count *= 3;
    if (dims == 1 && !sphere) {
        float v[3];
        for (int i = -1; i <= 1; ++i) {
            const int offset[4] = {i, 0, 0, 0};
            float w[4];
            vectorTo(cell, local, dims, randomness, offset, w);
            v[i + 1] = w[0];
        }
        return fminf(fabsf((v[1] + v[0]) / 2), fabsf((v[1] + v[2]) / 2));
    }
    float best = 3.402823e38f, closest[4] = {};
    int offset[4] = {};
    for (int n = 0; n < count; ++n) {
        int c[4] = {};
        float v[4], d = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 3) c[k] = m % 3 - 1;
        vectorTo(cell, local, dims, randomness, c, v);
        for (int k = 0; k < dims; ++k) d += v[k] * v[k];
        if (d < best) {
            best = d;
            for (int k = 0; k < dims; ++k) closest[k] = v[k], offset[k] = c[k];
        }
    }
    best = 3.402823e38f;
    for (int n = 0; n < count; ++n) {
        int c[4] = {};
        float v[4], perpendicular = 0, along = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 3) c[k] = m % 3 - 1 + (sphere ? offset[k] : 0);
        if (sphere && n == (count - 1) / 2) continue; // The nearest other point to the closest
        vectorTo(cell, local, dims, randomness, c, v);
        for (int k = 0; k < dims; ++k) {
            const float e = v[k] - closest[k];
            perpendicular += e * e, along += (closest[k] + v[k]) / 2 * e;
        }
        if (sphere) best = fminf(best, perpendicular);
        else if (perpendicular > 0.0001f) best = fminf(best, along / sqrtf(perpendicular));
    }
    return sphere ? sqrtf(best) / 2 : best;
}
// Fractal Voronoi: octaves up to the detail of distance, color or position, edge distance, or n-sphere radius
__device__ __noinline__ float3 fractalVoronoi(float3 p, float3 kind, float3 extra, float3 fractal, float3 shape) {
    const float detail = fminf(fmaxf(fractal.x, 0), 15), roughness = fminf(fmaxf(fractal.y, 0), 1);
    const float rmd = detail - floorf(detail), randomness = fminf(fmaxf(extra.x, 0), 1);
    const float farthest = shape.x;
    const int dims = int(shape.z);
    float q[4] = {p.x, p.y, p.z, shape.y};
    if (kind.x == 4) return make_float3(1, 1, 1) * edge(q, dims, randomness, true);
    float amplitude = 1, total = 0, scale = 1;
    if (kind.x == 3) {
        float distance = 8;
        total = farthest;
        for (int i = 0; i <= ceilf(detail); ++i) {
            float r[4];
            for (int k = 0; k < 4; ++k) r[k] = q[k] * scale;
            const float octave = edge(r, dims, randomness, false);
            if (detail == 0 || roughness == 0) {
                distance = octave;
                break;
            }
            const float weight = amplitude * (i <= detail ? 1 : rmd);
            total = total * (1 - weight) + farthest / scale * weight;
            distance = distance * (1 - weight) + fminf(distance, octave / scale) * weight;
            scale *= fractal.z;
            amplitude *= roughness;
        }
        return make_float3(1, 1, 1) * (farthest > 0 ? distance / total : distance);
    }
    Cell sum = {};
    for (int i = 0; i <= ceilf(detail); ++i) {
        float r[4];
        for (int k = 0; k < 4; ++k) r[k] = q[k] * scale;
        const Cell octave = voronoi(r, dims, kind, extra);
        if (detail == 0 || roughness == 0) {
            total = 1;
            sum = octave;
            break;
        }
        const float weight = i <= detail ? 1 : rmd;
        total += amplitude * weight;
        sum.distance += octave.distance * amplitude * weight;
        sum.color = sum.color + octave.color * (amplitude * weight);
        for (int k = 0; k < 4; ++k)
            sum.position[k] = sum.position[k] * (1 - amplitude * weight) + octave.position[k] / scale * amplitude * weight;
        scale *= fractal.z;
        amplitude *= roughness;
    }
    if (farthest > 0) sum.distance /= total * farthest, sum.color = sum.color / total;
    return extra.z == 0 ? make_float3(1, 1, 1) * sum.distance : extra.z == 1 ? sum.color : extra.z == 2
        ? make_float3(sum.position[0], sum.position[1], sum.position[2]) : make_float3(1, 1, 1) * sum.position[3];
}
// Magic texture by the scale, depth and distortion in params
__device__ float3 magic(float3 p, float3 params) {
    const float d = params.z;
    p = make_float3(fmodf(p.x * params.x, 2 * PI), fmodf(p.y * params.x, 2 * PI), fmodf(p.z * params.x, 2 * PI));
    float x = sinpif((p.x + p.y + p.z) * 5 * INV_PI), y = cospif((-p.x + p.y - p.z) * 5 * INV_PI);
    float z = -cospif((-p.x - p.y + p.z) * 5 * INV_PI);
    if (params.y > 0) x *= d, y *= d, z *= d;
    for (int i = 0; i < fminf(params.y, 10); ++i) switch (i) {
        case 0: y = -cospif((x - y + z) * INV_PI) * d; break;
        case 1: x = cospif((x - y - z) * INV_PI) * d; break;
        case 2: z = sinpif((-x - y - z) * INV_PI) * d; break;
        case 3: x = -cospif((-x + y - z) * INV_PI) * d; break;
        case 4: y = -sinpif((-x + y + z) * INV_PI) * d; break;
        case 5: y = -cospif((-x + y + z) * INV_PI) * d; break;
        case 6: x = cospif((x + y + z) * INV_PI) * d; break;
        case 7: z = sinpif((x + y - z) * INV_PI) * d; break;
        case 8: x = -cospif((-x - y + z) * INV_PI) * d; break;
        default: y = -sinpif((x - y + z) * INV_PI) * d; break;
    }
    return make_float3(0.5f, 0.5f, 0.5f) - make_float3(x, y, z) / (d != 0 ? 2 * d : 1);
}
// Brick texture's tint and mortar; a: mortar size, smoothness, bias; b: width, height, offset; c: frequencies
__device__ float3 brick(float3 p, float3 a, float3 b, float3 c) {
    const int row = int(floorf(p.y / b.y)), offset_frequency = int(c.x), squash_frequency = int(c.z);
    float width = b.x, offset = 0;
    if (offset_frequency && squash_frequency) {
        width *= rem(row, squash_frequency) ? 1 : c.y;
        offset = rem(row, offset_frequency) ? 0 : width * b.z;
    }
    const int column = int(floorf((p.x + offset) / width));
    const float x = p.x + offset - width * column, y = p.y - b.y * row;
    unsigned n = ((row << 16) + (column & 0xFFFF) + 1013) & 0x7fffffff; // Integer noise of the brick
    n = (n >> 13) ^ n;
    const float noise = 0.5f * float((n * (n * n * 60493 + 19990303) + 1376312589) & 0x7fffffff) / 1073741824.0f;
    float distance = fminf(fminf(x, y), fminf(width - x, b.y - y)), mortar = (distance) < a.x;
    if (mortar && a.y != 0) {
        distance = fminf(fmaxf((1 - distance / a.x) / a.y, 0), 1);
        mortar = distance * distance * (3 - 2 * distance);
    }
    return make_float3(fminf(fmaxf(noise + a.z, 0), 1), mortar, 0);
}
__device__ float ramp(float a, float b, float blend) {
    return fminf(fmaxf((a / (a + b) - 0.5f * (1 - blend)) / blend, 0), 1);
}
// Weights of the box projection's axes by the normal
__device__ float3 box(float3 n, float blend) {
    n = fabsf(n) / (fabsf(n.x) + fabsf(n.y) + fabsf(n.z));
    const float limit = 0.5f * (1 + blend);
    if (n.x > limit * (n.x + n.y) && n.x > limit * (n.x + n.z)) return make_float3(1, 0, 0);
    if (n.y > limit * (n.x + n.y) && n.y > limit * (n.y + n.z)) return make_float3(0, 1, 0);
    if (n.z > limit * (n.x + n.z) && n.z > limit * (n.y + n.z)) return make_float3(0, 0, 1);
    if (blend <= 0) return make_float3(1, 0, 0);
    if (n.z < (1 - limit) * (n.y + n.x)) return make_float3(ramp(n.x, n.y, blend), 1 - ramp(n.x, n.y, blend), 0);
    if (n.x < (1 - limit) * (n.y + n.z)) return make_float3(0, ramp(n.y, n.z, blend), 1 - ramp(n.y, n.z, blend));
    if (n.y < (1 - limit) * (n.x + n.z)) return make_float3(ramp(n.x, n.z, blend), 0, 1 - ramp(n.x, n.z, blend));
    return (n * (2 - limit) + make_float3(1, 1, 1) * (limit - 1)) / (2 * limit - 1);
}
// Gradient of a lattice point picked by its hash, at the offset f from it
__device__ float gradient(unsigned h, const float f[4], int dims) {
    if (dims == 1) return (h & 8 ? -1 : 1) * float(1 + (h & 7)) * f[0];
    if (dims == 2) return (h & 1 ? -1 : 1) * f[int((h & 7) >= 4)] + (h & 2 ? -2 : 2) * f[int((h & 7) < 4)];
    if (dims == 3) h &= 15;
    const float u = f[int((h & 31) >= (dims == 3 ? 8 : 24))], v = dims == 3 ? f[h < 4 ? 1 : h == 12 || h == 14 ? 0 : 2]
        : f[(h & 31) < 16 ? 1 : 2], s = dims == 3 ? 0 : f[(h & 31) < 8 ? 2 : 3];
    return (h & 1 ? -u : u) + (h & 2 ? -v : v) + (h & 4 ? -s : s);
}
__device__ float fade(float t) { return t * t * t * (t * (t * 6 - 15) + 10); }
// Repeats every 100000, half a cell off past a million, for float precision
__device__ float wrapped(float x) { return fmodf(x, 100000) + 0.5f * (fabsf(x) >= 1000000); }
// Signed Perlin noise of p's first components and w: lattice gradients blended by faded distances
__device__ float noise(float3 p, float w, int dims) {
    p = make_float3(wrapped(p.x), wrapped(p.y), wrapped(p.z)), w = wrapped(w);
    if (dims == 3) {
        const float3 low = floorf(p);
        float sum = 0;
        for (unsigned corner = 0; corner < 8; ++corner) {
            const float3 d = make_float3(corner & 1, corner >> 1 & 1, corner >> 2), f = p - low - d;
            const unsigned h = jenkins(3, int(low.x) + int(d.x), int(low.y) + int(d.y), int(low.z) + int(d.z)) & 15;
            const float u = h < 8 ? f.x : f.y, v = h < 4 ? f.y : h == 12 || h == 14 ? f.x : f.z;
            const float weight = (d.x ? fade(f.x + 1) : 1 - fade(f.x))
                * (d.y ? fade(f.y + 1) : 1 - fade(f.y)) * (d.z ? fade(f.z + 1) : 1 - fade(f.z));
            sum += weight * ((h & 1 ? -u : u) + (h & 2 ? -v : v));
        }
        return 0.9820f * sum;
    }
    const float q[4] = {p.x, p.y, p.z, w}, scales[4] = {0.25f, 0.6616f, 0.9820f, 0.8344f};
    float sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        float weight = 1, f[4];
        ZEROED(f);
        int x[4] = {};
        for (int k = 0; k < dims; ++k) {
            const int b = corner >> k & 1;
            x[k] = int(floorf(q[k])) + b, f[k] = q[k] - floorf(q[k]) - b;
            weight *= b ? fade(f[k] + 1) : 1 - fade(f[k]);
        }
        sum += weight * gradient(jenkins(dims, x[0], x[1], x[2], x[3]), f, dims);
    }
    return scales[dims - 1] * sum;
}
// Fractal noise: octaves up to the detail as fBm, multifractal, hetero terrain, hybrid or ridged multifractal
__device__ __noinline__ float fractal(float3 p, float3 params, float3 extra, float w, int dims) {
    const float detail = fminf(fmaxf(params.x, 0), 15), roughness = fmaxf(params.y, 0), lacunarity = params.z;
    const float offset = extra.x, gain = extra.y, rmd = detail - floorf(detail);
    const int octaves = int(detail), type = int(extra.z);
    if (type < 2) {
        float scale = 1, amp = 1, maxamp = 0, sum = 0;
        for (int i = 0; i <= octaves; ++i, amp *= roughness, scale *= lacunarity) {
            sum += noise(p * scale, w * scale, dims) * amp;
            maxamp += amp;
        }
        const float whole = type ? sum : 0.5f * sum / maxamp + 0.5f;
        if (rmd == 0) return whole;
        sum += noise(p * scale, w * scale, dims) * amp;
        return whole * (1 - rmd) + (type ? sum : 0.5f * sum / (maxamp + amp) + 0.5f) * rmd;
    }
    float value = 0, pwr = 1, weight = 1, signal;
    switch (type) {
        case 2:
            value = 1;
            for (int i = 0; i <= octaves; ++i, pwr *= roughness, p = p * lacunarity, w *= lacunarity)
                value *= pwr * noise(p, w, dims) + 1;
            return rmd != 0 ? value * (rmd * pwr * noise(p, w, dims) + 1) : value;
        case 3:
            value = offset + noise(p, w, dims);
            pwr = roughness;
            p = p * lacunarity, w *= lacunarity;
            for (int i = 1; i <= octaves; ++i, pwr *= roughness, p = p * lacunarity, w *= lacunarity)
                value += (noise(p, w, dims) + offset) * pwr * value;
            return rmd != 0 ? value + rmd * (noise(p, w, dims) + offset) * pwr * value : value;
        case 4:
            for (int i = 0; weight > 0.001f && i <= octaves; ++i, p = p * lacunarity, w *= lacunarity) {
                weight = fminf(weight, 1);
                signal = (noise(p, w, dims) + offset) * pwr;
                pwr *= roughness;
                value += weight * signal;
                weight *= gain * signal;
            }
            return rmd != 0 && weight > 0.001f ? value + rmd * fminf(weight, 1) * (noise(p, w, dims) + offset) * pwr
                : value;
        default:
            signal = offset - fabsf(noise(p, w, dims));
            value = signal *= signal;
            pwr = roughness;
            for (int i = 1; i <= octaves; ++i, pwr *= roughness) {
                p = p * lacunarity, w *= lacunarity;
                weight = fminf(fmaxf(signal * gain, 0), 1);
                signal = offset - fabsf(noise(p, w, dims));
                signal *= signal * weight;
                value += signal * pwr;
            }
            return value;
    }
}
#ifdef EXTENDED
// The lattice coordinate x wrapped into [0, n), n = floor(period) where n >= 1: x - n floor(x / n) = (x % n + n) % n
__device__ int tiled(int x, float period) { const int n = int(floorf(period)); return n >= 1 ? (rem(x, n) + n) % n : x; }
// Signed gradient noise as noise()'s general loop, equal to it where no period applies, of corners tiled by the periods
__device__ float periodic(float3 p, float w, int dims, float3 period, float wPeriod) {
    const float q[4] = {wrapped(p.x), wrapped(p.y), wrapped(p.z), wrapped(w)}, t[4] = {period.x, period.y, period.z,
        wPeriod}, scales[4] = {0.25f, 0.6616f, 0.9820f, 0.8344f};
    float sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        float weight = 1, f[4];
        ZEROED(f);
        int x[4] = {};
        for (int k = 0; k < dims; ++k) {
            const int b = corner >> k & 1;
            x[k] = tiled(int(floorf(q[k])) + b, t[k]), f[k] = q[k] - floorf(q[k]) - b;
            weight *= b ? fade(f[k] + 1) : 1 - fade(f[k]);
        }
        sum += weight * gradient(jenkins(dims, x[0], x[1], x[2], x[3]), f, dims);
    }
    return scales[dims - 1] * sum;
}
// Signed simplex noise: of n = dims, the lattice skewed by (sqrt(n + 1) - 1) / n so that its unit cubes split into
// simplices, p's cell i = floor(q + skew sum q) and its offset f0 = q - (i - unskew sum i), unskew = (1 - 1 /
// sqrt(n + 1)) / n; corner c steps by 1 along the c largest components of f0, its offset f = f0 - step + c unskew,
// weighted by (r2 - |f|^2)^4 where positive, r2 1, 0.5 or 0.6 => sum of the corners' weights times their gradients,
// scaled so that it spans [-1, 1]
__device__ float simplex(float3 p, float w, int dims) {
    const float q[4] = {p.x, p.y, p.z, w}, n = float(dims), skew = dims > 1 ? (sqrtf(n + 1) - 1) / n : 0;
    const float unskew = dims > 1 ? (1 - 1 / sqrtf(n + 1)) / n : 0, scales[4] = {0.4204f, 45.23f, 32.76f, 27.60f};
    float s = 0, t = 0, f0[4] = {}, sum = 0;
    int i[4] = {}, rank[4] = {};
    for (int k = 0; k < dims; ++k) s += q[k] * skew;
    for (int k = 0; k < dims; ++k) i[k] = int(floorf(q[k] + s)), t += i[k] * unskew;
    for (int k = 0; k < dims; ++k) f0[k] = q[k] - (i[k] - t);
    for (int k = 0; k < dims; ++k)
        for (int j = 0; j < dims; ++j) rank[k] += f0[j] > f0[k] || f0[j] == f0[k] && j < k;
    for (int c = 0; c <= dims; ++c) {
        float f[4] = {}, d = dims == 1 ? 1.0f : dims == 2 ? 0.5f : 0.6f;
        int x[4] = {};
        for (int k = 0; k < dims; ++k) {
            const int step = rank[k] < c;
            x[k] = i[k] + step, f[k] = f0[k] - step + c * unskew, d -= f[k] * f[k];
        }
        if (d > 0) sum += d * d * d * d * gradient(jenkins(dims, x[0], x[1], x[2], x[3]), f, dims);
    }
    return scales[dims - 1] * sum;
}
// The next uniform in [0, 1) of a cell's state, a linear congruential step: state = 1664525 state + 1013904223, its
// top 24 bits over 2^24
__device__ float drawn(REF(unsigned) state) { state = state * 1664525u + 1013904223u; return (state >> 8) / 16777216.0f; }
// Sparse convolution noise of a Gaussian times a cosine, 1 to 3D: a bandwidth of b octaves gives the Gaussian's width a
// = sqrt(pi) (2^b - 1) / (2^b + 1) at frequency 1, cut where it falls to 5%, exp(-pi a^2 r^2) = 0.05 => r = sqrt(-ln
// 0.05 / pi) / a, the lattice's cell; per cell around p's, impulses at hashed places and signs, each that Gaussian
// times cos(2 pi x . omega), omega a hashed direction (isotropic) or the given one; of n impulses per cell
// r^dims, the sum's variance n / r^dims * 1/2 * (2 a^2)^(-dims / 2) => the sum over 3 standard deviations
__device__ float convolved(float3 p, int dims, float3 direction, float bandwidth, int impulses, bool anisotropic) {
    const float two = exp2f(bandwidth), a = sqrtf(PI) * (two - 1) / (two + 1), radius = sqrtf(-logf(0.05f) / PI) / a;
    const float3 q = p / radius, low = floorf(q);
    // The given direction over its length, zero kept zero
    const float3 along = direction * rsqrtf(dot(direction, direction) + 1e-30f);
    float sum = 0;
    for (int cell = 0; cell < (dims == 1 ? 3 : dims == 2 ? 9 : 27); ++cell) {
        const int c[3] = {int(low.x) + cell % 3 - 1, dims > 1 ? int(low.y) + cell / 3 % 3 - 1 : 0,
            dims > 2 ? int(low.z) + cell / 9 - 1 : 0};
        unsigned state = jenkins(dims, c[0], c[1], c[2]);
        for (int i = 0; i < impulses; ++i) {
            const float ax = c[0] + drawn(state), ay = dims > 1 ? c[1] + drawn(state) : 0;
            const float3 at = make_float3(ax, ay, dims > 2 ? c[2] + drawn(state) : 0), x = (q - at) * radius;
            const float sign = drawn(state) < 0.5f ? -1 : 1, phi = 2 * PI * drawn(state), z = 2 * drawn(state) - 1;
            const float3 omega = anisotropic ? along : dims == 1 ? make_float3(1, 0, 0) : dims == 2
                ? make_float3(cosf(phi), sinf(phi), 0) : make_float3(sine(z) * cosf(phi),
                sine(z) * sinf(phi), z);
            if (dot(x, x) < radius * radius) sum += sign * expf(-PI * a * a * dot(x, x)) * cosf(2 * PI * dot(x, omega));
        }
    }
    const float variance = impulses / powf(radius, float(dims)) * 0.5f * powf(2 * a * a, -0.5f * dims);
    return sum / (3 * sqrtf(variance));
}
// Of kind 0 and 1 periodic gradient noise, signed and in [0, 1], 2 and 3 simplex alike, 4 sparse convolution: a's w,
// dims and kind, b the periods or direction, c w's period or the bandwidth, impulses and whether anisotropic
__device__ __noinline__ float noiseExtra(float3 p, float3 a, float3 b, float3 c) {
    const int dims = int(a.y), kind = int(a.z);
    const float v = kind < 2 ? periodic(p, a.x, dims, b, c.x) : kind < 4 ? simplex(p, a.x, dims)
        : convolved(p, dims, b, c.x, int(c.y), c.z != 0);
    return kind == 1 || kind == 3 ? 0.5f * v + 0.5f : v;
}
#endif
// Cubic B-spline weights of the four texels around t
__device__ float spline(float t, int k) {
    return k == 0 ? (1 - t) * (1 - t) * (1 - t) / 6 : k == 1 ? (t * t * (3 * t - 6) + 4) / 6
        : k == 2 ? (t * (t * (3 - 3 * t) + 3) + 1) / 6 : t * t * t / 6;
}
