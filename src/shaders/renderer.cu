#include "renderer.h"
#include <optix.h>
#include <cuda_runtime.h>
#include "adapter.h"

// The values a program has on the stack at most and those it keeps for reuse. Every copy of the interpreter that OptiX
// writes into a callable takes them anew, 11 in a scene of all marks: so fewer in the scene's own module, where the
// exporter finds them enough (its SHALLOW); a scene marked DEEP is drawn by the stand-in's
#if defined(NATIVE) && defined(NATIVE_OPS0)
constexpr bool SHALLOW = !HAS_OP(DEEP);
#elif defined(STANDIN) || defined(REGEN_MODULE) || defined(WAVE_MODULE) || defined(BDPT_MODULE)
constexpr bool SHALLOW = false;
#else
constexpr bool SHALLOW = true;
#endif
constexpr int STACK = SHALLOW ? 40 : 64, SLOTS = SHALLOW ? 16 : 32;
extern "C" __constant__ Params params;
constexpr float PI = 3.14159265f;
constexpr float INV_PI = 0.3183098861837907f;
#ifdef STANDIN
#define SHADE_INLINE __noinline__
#else
#define SHADE_INLINE __forceinline__
#endif
__device__ float3 operator+(float3 a, float3 b) { return make_float3(a.x + b.x, a.y + b.y, a.z + b.z); }
__device__ float3 operator-(float3 a, float3 b) { return make_float3(a.x - b.x, a.y - b.y, a.z - b.z); }
__device__ float3 operator-(float3 a) { return make_float3(-a.x, -a.y, -a.z); }
__device__ float2 operator-(float2 a, float2 b) { return make_float2(a.x - b.x, a.y - b.y); }
__device__ float3 operator*(float3 a, float3 b) { return make_float3(a.x * b.x, a.y * b.y, a.z * b.z); }
__device__ float3 operator*(float3 a, float s) { return make_float3(a.x * s, a.y * s, a.z * s); }
__device__ float3 operator*(float s, float3 a) { return a * s; }
__device__ float3 operator/(float3 a, float s) { return make_float3(a.x / s, a.y / s, a.z / s); }
__device__ float4 operator*(float4 a, float s) { return make_float4(a.x * s, a.y * s, a.z * s, a.w * s); }
__device__ float3 mix(float3 a, float3 b, float t) { return a * (1 - t) + b * t; }
__device__ float4 mix(float4 a, float4 b, float t) { return a * (1 - t) + b * t; }
// -1, 0 or 1
__device__ float sign(float x) { return (x > 0) - (x < 0); }
__device__ float dot(float3 a, float3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
__device__ float3 cross(float3 a, float3 b) {
    return make_float3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
}
__device__ float3 normalize(float3 a) { return a * rnorm3df(a.x, a.y, a.z); }
__device__ float length(float3 a) { return sqrtf(dot(a, a)); }
__device__ bool operator==(float3 a, float3 b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
// Repeats into [0, 1)
__device__ float wrap(float coordinate) { return fminf(coordinate - floorf(coordinate), 0x1.fffffep-1f); }
__device__ float random(unsigned& state) { return ((state = hash(state)) >> 8) * 0x1p-24f; }

constexpr unsigned LOBE_DIFFUSE = 0u;
constexpr unsigned LOBE_REFRACT = 1u;
constexpr unsigned LOBE_REFLECT = 2u;
constexpr unsigned LOBE_NONE = 3u;
constexpr unsigned LOBE_SHEEN_VELVET = 4u;  // The sheen or velvet lobe, which Light Path reads as a diffuse reflection
constexpr float BIAS = 0.0000152587890625f;
// A hit at o + t d on a triangle of corners v errs off its face by LIFT (sum of |v|'s largest, |o|'s and t) at most, in
// float's rounding u = 2^-24 of each step: o + t d's sum, v - o, and two of t's quotient => LIFT = 4 u. On a solid
// surface the walk takes it RETREAT (|o| + t) before the hit, on the segment just crossed free of hits, four times what
// it may err by; one passing light keeps its point, which the layers and media behind it are measured from
constexpr float LIFT = 4 * 5.9604645e-8f, RETREAT = 4 * LIFT;
// Share of a ray cone's width a mip level covers, 2^-1.5
constexpr float CONE_SHARE = 0.35355339f;
// Ray a surface or the world is shaded for: from the camera or a shadow ray, its lobe, bounce and length,
// and its cone: its width where it hits and the mip level of the hit's UVs that width covers
struct Ray { bool camera, shadow; unsigned lobe; float depth, length, width, level; };
__device__ float lightPath(const Ray& ray, int output) {
    switch (output) {
        case 0: return ray.camera;
        case 1: return ray.shadow;
        case 2: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_SHEEN_VELVET;
        case 3: return ray.lobe == LOBE_REFRACT || ray.lobe == LOBE_REFLECT;
        case 5: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_SHEEN_VELVET;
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
// Of f per component
template <class F> __device__ float3 each(float3 a, F f) { return make_float3(f(a.x), f(a.y), f(a.z)); }
template <class F> __device__ float3 each(float3 a, float3 b, F f) {
    return make_float3(f(a.x, b.x), f(a.y, b.y), f(a.z, b.z));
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
__device__ float3 fromHsl(float3 c) {
    const float3 n = make_float3(fabsf(c.x * 6 - 3) - 1, 2 - fabsf(c.x * 6 - 2), 2 - fabsf(c.x * 6 - 4));
    const float chroma = (1 - fabsf(2 * c.z - 1)) * c.y;
    return each(n, [&](float a) { return (fminf(fmaxf(a, 0), 1) - 0.5f) * chroma + c.z; });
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
__device__ uint4 pcg4(uint4 v, int dims) {
    v.x = v.x * 1664525u + 1013904223u; v.y = v.y * 1664525u + 1013904223u;
    if (dims > 2) v.z = v.z * 1664525u + 1013904223u;
    if (dims > 3) v.w = v.w * 1664525u + 1013904223u;
    for (int round = 0; round < 2; ++round) {
        if (round) {
            v.x ^= int(v.x) >> 16; v.y ^= int(v.y) >> 16;
            if (dims > 2) v.z ^= int(v.z) >> 16;
            if (dims > 3) v.w ^= int(v.w) >> 16;
        }
        if (dims == 2) v.x += v.y * 1664525u, v.y += v.x * 1664525u;
        else if (dims == 3) v.x += v.y * v.z, v.y += v.z * v.x, v.z += v.x * v.y;
        else v.x += v.y * v.w, v.y += v.z * v.x, v.z += v.x * v.y, v.w += v.y * v.z;
    }
    v.x &= 0x7FFFFFFF; v.y &= 0x7FFFFFFF;
    if (dims > 2) v.z &= 0x7FFFFFFF;
    if (dims > 3) v.w &= 0x7FFFFFFF;
    return v;
}
// Voronoi cell's point offset into o, and its color: lookup3 in 1D, signed PCG in 2D to 4D
__device__ float3 site(int4 c, int dims, float4& o) {
    if (dims == 1) { o = make_float4(hashed(1, c.x), 0, 0, 0); return make_float3(o.x, hashed(2, c.x, 1), hashed(2, c.x, 2)); }
    const uint4 v = pcg4(make_uint4(unsigned(c.x), unsigned(c.y), unsigned(c.z), unsigned(c.w)), dims);
    o = make_float4(float(v.x) / float(0x7FFFFFFF), float(v.y) / float(0x7FFFFFFF),
        dims > 2 ? float(v.z) / float(0x7FFFFFFF) : 0.0f, dims > 3 ? float(v.w) / float(0x7FFFFFFF) : 0.0f);
    if (dims == 2) {
        const uint4 u = pcg4(make_uint4(unsigned(c.x), unsigned(c.y), 0u, 0u), 3);
        return make_float3(float(u.x), float(u.y), float(u.z)) / float(0x7FFFFFFF);
    }
    return make_float3(o.x, o.y, o.z);
}
struct Cell { float distance; float3 color; float4 position; };
// Voronoi texture: F1, F2 or smooth F1 and the metric by kind, randomness and smoothness in extra
__device__ Cell voronoi(float4 q, int dims, float3 kind, float3 extra) {
    const int feature = int(kind.x), metric = int(kind.y);
    const float randomness = fminf(fmaxf(extra.x, 0), 1), smoothness = fminf(fmaxf(extra.y / 2, 0), 0.5f);
    const int reach = feature == 2 && smoothness != 0 ? 2 : 1, span = 2 * reach + 1;
    const int4 cell = make_int4(int(floorf(q.x)), dims > 1 ? int(floorf(q.y)) : 0,
        dims > 2 ? int(floorf(q.z)) : 0, dims > 3 ? int(floorf(q.w)) : 0);
    const int count = span * (dims > 1 ? span : 1) * (dims > 2 ? span : 1) * (dims > 3 ? span : 1);
    float best0 = 3.402823e38f, best1 = 3.402823e38f, smooth = 0, h = -1;
    float4 pos0 = make_float4(0, 0, 0, 0), pos1 = make_float4(0, 0, 0, 0);
    float3 col0 = make_float3(0, 0, 0), col1 = make_float3(0, 0, 0);
    for (int n = 0; n < count; ++n) { // Through the cells around, the first axis fastest
        int m = n;
        const int c0 = cell.x + m % span - reach; m /= span;
        const int c1 = dims > 1 ? cell.y + m % span - reach : 0; m /= span;
        const int c2 = dims > 2 ? cell.z + m % span - reach : 0; m /= span;
        const int c3 = dims > 3 ? cell.w + m % span - reach : 0;
        float4 o;
        const float3 color = site(make_int4(c0, c1, c2, c3), dims, o);
        const float p0 = c0 - cell.x + o.x * randomness, p1 = dims > 1 ? c1 - cell.y + o.y * randomness : 0;
        const float p2 = dims > 2 ? c2 - cell.z + o.z * randomness : 0, p3 = dims > 3 ? c3 - cell.w + o.w * randomness : 0;
        const float d0 = fabsf(p0 - (q.x - cell.x)), d1 = dims > 1 ? fabsf(p1 - (q.y - cell.y)) : 0;
        const float d2 = dims > 2 ? fabsf(p2 - (q.z - cell.z)) : 0, d3 = dims > 3 ? fabsf(p3 - (q.w - cell.w)) : 0;
        const float sum = metric == 0 ? d0 * d0 + d1 * d1 + d2 * d2 + d3 * d3
            : metric == 3 ? powf(d0, kind.z) + (dims > 1 ? powf(d1, kind.z) : 0)
                + (dims > 2 ? powf(d2, kind.z) : 0) + (dims > 3 ? powf(d3, kind.z) : 0)
            : d0 + d1 + d2 + d3;
        const float high = fmaxf(fmaxf(d0, d1), fmaxf(d2, d3));
        const float d = metric == 0 ? sqrtf(sum) : metric == 2 ? high : metric == 3 ? powf(sum, 1 / kind.z) : sum;
        const float4 pos = make_float4(p0, p1, p2, p3);
        if (reach == 2) { // Smooth F1, blending every cell's in
            if (h == -1) h = 1;
            else {
                const float x = fminf(fmaxf(0.5f + 0.5f * (smooth - d) / smoothness, 0), 1);
                h = x * x * (3 - 2 * x);
            }
            const float correction = smoothness * h * (1 - h), corr = correction / (1 + 3 * smoothness);
            smooth = smooth * (1 - h) + d * h - correction;
            col0 = mix(col0, color, h) - make_float3(1, 1, 1) * corr;
            pos0 = make_float4(pos0.x * (1 - h) + pos.x * h - corr,
                dims > 1 ? pos0.y * (1 - h) + pos.y * h - corr : 0,
                dims > 2 ? pos0.z * (1 - h) + pos.z * h - corr : 0,
                dims > 3 ? pos0.w * (1 - h) + pos.w * h - corr : 0);
        } else if (d < best0) {
            best1 = best0, best0 = d, col1 = col0, col0 = color, pos1 = pos0, pos0 = pos;
        } else if (d < best1) {
            best1 = d, col1 = color, pos1 = pos;
        }
    }
    const bool f = feature == 1;
    const float4 pf = f ? pos1 : pos0;
    const float4 outp = dims == 1 ? make_float4(0, 0, 0, pf.x + cell.x)
        : make_float4(pf.x + cell.x, pf.y + cell.y, dims > 2 ? pf.z + cell.z : 0, dims > 3 ? pf.w + cell.w : 0);
    return {reach == 2 ? smooth : (f ? best1 : best0), f ? col1 : col0, outp};
}
// Distance of a point to its Voronoi cell's edge, or the cell's n-sphere radius
__device__ float edge(float4 q, int dims, float randomness, bool sphere) {
    const int4 cell = make_int4(int(floorf(q.x)), dims > 1 ? int(floorf(q.y)) : 0,
        dims > 2 ? int(floorf(q.z)) : 0, dims > 3 ? int(floorf(q.w)) : 0);
    const float4 local = make_float4(q.x - cell.x, dims > 1 ? q.y - cell.y : 0,
        dims > 2 ? q.z - cell.z : 0, dims > 3 ? q.w - cell.w : 0);
    const int count = 3 * (dims > 1 ? 3 : 1) * (dims > 2 ? 3 : 1) * (dims > 3 ? 3 : 1);
    const auto vectorTo = [&](int4 offset) -> float4 { // From the point to the cell's point
        const int4 c = make_int4(cell.x + offset.x, dims > 1 ? cell.y + offset.y : 0,
            dims > 2 ? cell.z + offset.z : 0, dims > 3 ? cell.w + offset.w : 0);
        float4 o;
        site(c, dims, o);
        return make_float4(offset.x + o.x * randomness - local.x,
            dims > 1 ? offset.y + o.y * randomness - local.y : 0,
            dims > 2 ? offset.z + o.z * randomness - local.z : 0,
            dims > 3 ? offset.w + o.w * randomness - local.w : 0);
    };
    if (dims == 1 && !sphere) {
        const float v0 = vectorTo(make_int4(-1, 0, 0, 0)).x;
        const float v1 = vectorTo(make_int4(0, 0, 0, 0)).x;
        const float v2 = vectorTo(make_int4(1, 0, 0, 0)).x;
        return fminf(fabsf((v1 + v0) / 2), fabsf((v1 + v2) / 2));
    }
    float best = 3.402823e38f;
    float4 closest = make_float4(0, 0, 0, 0);
    int4 offset = make_int4(0, 0, 0, 0);
    for (int n = 0; n < count; ++n) {
        int m = n;
        const int c0 = m % 3 - 1; m /= 3;
        const int c1 = dims > 1 ? m % 3 - 1 : 0; m /= 3;
        const int c2 = dims > 2 ? m % 3 - 1 : 0; m /= 3;
        const int c3 = dims > 3 ? m % 3 - 1 : 0;
        const int4 c = make_int4(c0, c1, c2, c3);
        const float4 v = vectorTo(c);
        float d = v.x * v.x;
        if (dims > 1) d += v.y * v.y;
        if (dims > 2) d += v.z * v.z;
        if (dims > 3) d += v.w * v.w;
        if (d < best) best = d, closest = v, offset = c;
    }
    best = 3.402823e38f;
    for (int n = 0; n < count; ++n) {
        int m = n;
        const int c0 = m % 3 - 1 + (sphere ? offset.x : 0); m /= 3;
        const int c1 = dims > 1 ? m % 3 - 1 + (sphere ? offset.y : 0) : 0; m /= 3;
        const int c2 = dims > 2 ? m % 3 - 1 + (sphere ? offset.z : 0) : 0; m /= 3;
        const int c3 = dims > 3 ? m % 3 - 1 + (sphere ? offset.w : 0) : 0;
        if (sphere && n == (count - 1) / 2) continue; // The nearest other point to the closest
        const float4 v = vectorTo(make_int4(c0, c1, c2, c3));
        const float e0 = v.x - closest.x, e1 = v.y - closest.y, e2 = v.z - closest.z, e3 = v.w - closest.w;
        float perpendicular = e0 * e0, along = (closest.x + v.x) / 2 * e0;
        if (dims > 1) perpendicular += e1 * e1, along += (closest.y + v.y) / 2 * e1;
        if (dims > 2) perpendicular += e2 * e2, along += (closest.z + v.z) / 2 * e2;
        if (dims > 3) perpendicular += e3 * e3, along += (closest.w + v.w) / 2 * e3;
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
    const float4 q = make_float4(p.x, p.y, p.z, shape.y);
    if (kind.x == 4) return make_float3(1, 1, 1) * edge(q, dims, randomness, true);
    float amplitude = 1, total = 0, scale = 1;
    const auto scaled = [&](float s) { return make_float4(q.x * s, q.y * s, q.z * s, q.w * s); };
    if (kind.x == 3) {
        float distance = 8;
        total = farthest;
        for (int i = 0; i <= ceilf(detail); ++i) {
            const float octave = edge(scaled(scale), dims, randomness, false);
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
    Cell sum = {0, make_float3(0, 0, 0), make_float4(0, 0, 0, 0)};
    for (int i = 0; i <= ceilf(detail); ++i) {
        const Cell octave = voronoi(scaled(scale), dims, kind, extra);
        if (detail == 0 || roughness == 0) {
            total = 1;
            sum = octave;
            break;
        }
        const float weight = i <= detail ? 1 : rmd;
        total += amplitude * weight;
        sum.distance += octave.distance * amplitude * weight;
        sum.color = sum.color + octave.color * (amplitude * weight);
        sum.position = make_float4(
            sum.position.x * (1 - amplitude * weight) + octave.position.x / scale * amplitude * weight,
            sum.position.y * (1 - amplitude * weight) + octave.position.y / scale * amplitude * weight,
            sum.position.z * (1 - amplitude * weight) + octave.position.z / scale * amplitude * weight,
            sum.position.w * (1 - amplitude * weight) + octave.position.w / scale * amplitude * weight);
        scale *= fractal.z;
        amplitude *= roughness;
    }
    if (farthest > 0) sum.distance /= total * farthest, sum.color = sum.color / total;
    return extra.z == 0 ? make_float3(1, 1, 1) * sum.distance : extra.z == 1 ? sum.color : extra.z == 2
        ? make_float3(sum.position.x, sum.position.y, sum.position.z) : make_float3(1, 1, 1) * sum.position.w;
}
// Magic texture by the scale, depth and distortion in params
__device__ float3 magic(float3 p, float3 params) {
    const float d = params.z;
    const auto sine = [](float a) { return sinpif(a * INV_PI); };
    const auto cosine = [](float a) { return cospif(a * INV_PI); };
    p = make_float3(fmodf(p.x * params.x, 2 * PI), fmodf(p.y * params.x, 2 * PI), fmodf(p.z * params.x, 2 * PI));
    float x = sine((p.x + p.y + p.z) * 5), y = cosine((-p.x + p.y - p.z) * 5), z = -cosine((-p.x - p.y + p.z) * 5);
    if (params.y > 0) x *= d, y *= d, z *= d;
    for (int i = 0; i < fminf(params.y, 10); ++i) switch (i) {
        case 0: y = -cosine(x - y + z) * d; break;
        case 1: x = cosine(x - y - z) * d; break;
        case 2: z = sine(-x - y - z) * d; break;
        case 3: x = -cosine(-x + y - z) * d; break;
        case 4: y = -sine(-x + y + z) * d; break;
        case 5: y = -cosine(-x + y + z) * d; break;
        case 6: x = cosine(x + y + z) * d; break;
        case 7: z = sine(x + y - z) * d; break;
        case 8: x = -cosine(-x - y + z) * d; break;
        default: y = -sine(x - y + z) * d; break;
    }
    return make_float3(0.5f, 0.5f, 0.5f) - make_float3(x, y, z) / (d != 0 ? 2 * d : 1);
}
// Brick texture's tint and mortar; a: mortar size, smoothness, bias; b: width, height, offset; c: frequencies
__device__ float3 brick(float3 p, float3 a, float3 b, float3 c) {
    const int row = int(floorf(p.y / b.y)), offset_frequency = int(c.x), squash_frequency = int(c.z);
    float width = b.x, offset = 0;
    if (offset_frequency && squash_frequency) {
        width *= row % squash_frequency ? 1 : c.y;
        offset = row % offset_frequency ? 0 : width * b.z;
    }
    const int column = int(floorf((p.x + offset) / width));
    const float x = p.x + offset - width * column, y = p.y - b.y * row;
    unsigned n = ((row << 16) + (column & 0xFFFF) + 1013) & 0x7fffffff; // Integer noise of the brick
    n = (n >> 13) ^ n;
    const float noise = 0.5f * float((n * (n * n * 60493 + 19990303) + 1376312589) & 0x7fffffff) / 1073741824.0f;
    float distance = fminf(fminf(x, y), fminf(width - x, b.y - y)), mortar = distance < a.x;
    if (mortar && a.y != 0) {
        distance = fminf(fmaxf((1 - distance / a.x) / a.y, 0), 1);
        mortar = distance * distance * (3 - 2 * distance);
    }
    return make_float3(fminf(fmaxf(noise + a.z, 0), 1), mortar, 0);
}
// Weights of the box projection's axes by the normal
__device__ float3 box(float3 n, float blend) {
    n = make_float3(fabsf(n.x), fabsf(n.y), fabsf(n.z)) / (fabsf(n.x) + fabsf(n.y) + fabsf(n.z));
    const float limit = 0.5f * (1 + blend);
    const auto ramp = [&](float a, float b) { return fminf(fmaxf((a / (a + b) - 0.5f * (1 - blend)) / blend, 0), 1); };
    if (n.x > limit * (n.x + n.y) && n.x > limit * (n.x + n.z)) return make_float3(1, 0, 0);
    if (n.y > limit * (n.x + n.y) && n.y > limit * (n.y + n.z)) return make_float3(0, 1, 0);
    if (n.z > limit * (n.x + n.z) && n.z > limit * (n.y + n.z)) return make_float3(0, 0, 1);
    if (blend <= 0) return make_float3(1, 0, 0);
    if (n.z < (1 - limit) * (n.y + n.x)) return make_float3(ramp(n.x, n.y), 1 - ramp(n.x, n.y), 0);
    if (n.x < (1 - limit) * (n.y + n.z)) return make_float3(0, ramp(n.y, n.z), 1 - ramp(n.y, n.z));
    if (n.y < (1 - limit) * (n.x + n.z)) return make_float3(ramp(n.x, n.z), 0, 1 - ramp(n.x, n.z));
    return (n * (2 - limit) + make_float3(1, 1, 1) * (limit - 1)) / (2 * limit - 1);
}
// Gradient of a lattice point picked by its hash, at the offset (f0..f3) from it
__device__ float gradient(unsigned h, float f0, float f1, float f2, float f3, int dims) {
    if (dims == 1) return (h & 8 ? -1 : 1) * float(1 + (h & 7)) * f0;
    if (dims == 2) return (h & 1 ? -1 : 1) * ((h & 7) >= 4 ? f1 : f0) + (h & 2 ? -2 : 2) * ((h & 7) < 4 ? f1 : f0);
    if (dims == 3) h &= 15;
    const float u = (h & 31) >= (dims == 3 ? 8 : 24) ? f1 : f0;
    const float v = dims == 3 ? (h < 4 ? f1 : h == 12 || h == 14 ? f0 : f2) : ((h & 31) < 16 ? f1 : f2);
    const float s = dims == 3 ? 0 : ((h & 31) < 8 ? f2 : f3);
    return (h & 1 ? -u : u) + (h & 2 ? -v : v) + (h & 4 ? -s : s);
}
__device__ float fade(float t) { return t * t * t * (t * (t * 6 - 15) + 10); }
// Repeats every 100000, half a cell off past a million, for float precision
__device__ float wrapped(float x) { return fmodf(x, 100000) + 0.5f * (fabsf(x) >= 1000000); }
// Signed Perlin noise of p's first components and w: lattice gradients blended by faded distances
__device__ float noise(float3 p, float w, int dims) {
    p = make_float3(wrapped(p.x), wrapped(p.y), wrapped(p.z)), w = wrapped(w);
    if (dims == 3) {
        const float3 low = make_float3(floorf(p.x), floorf(p.y), floorf(p.z));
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
    const float lx = floorf(p.x), ly = floorf(p.y), lz = floorf(p.z), lw = floorf(w);
    float sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        const int b0 = corner & 1, b1 = corner >> 1 & 1, b2 = corner >> 2 & 1, b3 = corner >> 3 & 1;
        const int x0 = int(lx) + b0, x1 = dims > 1 ? int(ly) + b1 : 0, x2 = dims > 2 ? int(lz) + b2 : 0,
            x3 = dims > 3 ? int(lw) + b3 : 0;
        const float f0 = p.x - lx - b0, f1 = p.y - ly - b1, f2 = p.z - lz - b2, f3 = w - lw - b3;
        float weight = b0 ? fade(f0 + 1) : 1 - fade(f0);
        if (dims > 1) weight *= b1 ? fade(f1 + 1) : 1 - fade(f1);
        if (dims > 2) weight *= b2 ? fade(f2 + 1) : 1 - fade(f2);
        if (dims > 3) weight *= b3 ? fade(f3 + 1) : 1 - fade(f3);
        sum += weight * gradient(jenkins(dims, x0, x1, x2, x3), f0, f1, f2, f3, dims);
    }
    return (dims == 1 ? 0.25f : dims == 2 ? 0.6616f : 0.8344f) * sum;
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
// Cubic B-spline weights of the four texels around t
__device__ float spline(float t, int k) {
    return k == 0 ? (1 - t) * (1 - t) * (1 - t) / 6 : k == 1 ? (t * t * (3 * t - 6) + 4) / 6
        : k == 2 ? (t * (t * (3 - 3 * t) + 3) + 1) / 6 : t * t * t / 6;
}
// Texel of the op's image by its extension; RGBA8 as k / 255, sRGB decoded to linear
__device__ float4 texel(const Scene& scene, const Op& op, unsigned long long image, int x, int y) {
    const int width = op.width & 0xFFFFF, height = op.height & 0xFFFFFF, extension = op.height >> 24 & 3;
    if (extension == 2 && (x < 0 || x >= width || y < 0 || y >= height)) return make_float4(0, 0, 0, 0);
    if (extension == 1) x = min(max(x, 0), width - 1), y = min(max(y, 0), height - 1);
    // Repeated images wrap once, mirrored ones over an image and its reflection; extended and clipped are in range
    if (extension == 0) x = (x % width + width) % width, y = (y % height + height) % height;
    if (extension == 3)
        x = (x % (2 * width) + 2 * width) % (2 * width), y = (y % (2 * height) + 2 * height) % (2 * height),
        x = x < width ? x : 2 * width - 1 - x, y = y < height ? y : 2 * height - 1 - y;
    const float4* texels = (op.height >> 30 & 1 ? scene.bakeTexels : scene.texels) + op.texel; // Bit 30: only bakes'
    if ((op.height >> 26 & 3) != 1) // Floats, halves or 16-bit UNORM; bit 31: the read's texture, at the texel's center
        return op.height >> 31 ? tex2D<float4>(image, x + 0.5f, y + 0.5f) : texels[y * width + x];
    const uchar4 b = op.height >> 31 ? tex2D<uchar4>(image, x + 0.5f, y + 0.5f)
        : ((const uchar4*)texels)[y * width + x];
    const float level = 1.0f / 255;
    const float4 c = make_float4(b.x * level, b.y * level, b.z * level, b.w * level);
    return op.height >> 29 & 1 ? make_float4(decode(c.x), decode(c.y), decode(c.z), c.w) : c;
}
// v from object to world or back, or from world to camera or back, by mode: point, direction or normal
__device__ __forceinline__ float3 transform(const Scene& scene, float3 v, int mode, const Info& info) {
    const float* a = info.axes;
    const float3 x = make_float3(a[0], a[1], a[2]), y = make_float3(a[3], a[4], a[5]);
    const float3 z = make_float3(a[6], a[7], a[8]);
    const float3 t = make_float3(info.location[0], info.location[1], info.location[2]);
    const Camera& c = scene.camera;
    const float3 r = normalize(c.x), u = normalize(c.y), f = normalize(cross(c.y, c.x));
    const float3 i = cross(y, z) / dot(x, cross(y, z)), j = cross(z, x) / dot(x, cross(y, z));
    const float3 k = cross(x, y) / dot(x, cross(y, z)); // The rows of the axes' inverse
    if (mode == 3) v = v - t;
    if (mode == 6) v = v - c.origin;
    switch (mode) {
        case 0: return x * v.x + y * v.y + z * v.z + t;
        case 1: return x * v.x + y * v.y + z * v.z;
        case 2: return normalize(i * v.x + j * v.y + k * v.z);
        case 3: case 4: return make_float3(dot(i, v), dot(j, v), dot(k, v));
        case 5: return normalize(make_float3(dot(x, v), dot(y, v), dot(z, v)));
        case 6: case 7: return make_float3(dot(r, v), dot(u, v), dot(f, v));
        case 8: return c.origin + r * v.x + u * v.y + f * v.z;
        default: return r * v.x + u * v.y + f * v.z;
    }
}
// Point shaded: UV, generated and object points, color, position, barycentrics, triangle and instance
struct Point {
    float u, v; float3 generated, object; float4 color; float3 position; float s, t; unsigned triangle, instance;
};
__device__ Point shifted(const Scene& scene, const Point& point, const Ray& ray, int axis);
// Whether the scene's programs take the step
__device__ bool used(unsigned code) {
    return params.ops[code >> 6] >> (code & 63) & 1;
}
#ifdef EXTENDED // Whether an instance holds strands
#define STRAND(scene, i) (scene.instances[i].world == STRANDS)
#else // Nor varying media and strands
#define used(code) (code != MEDIUM && code != CURVES && code != HAIR_INFO && code != HAIR && used(code))
#define STRAND(scene, i) false
#endif
#define CASE(code) case code: if (!used(code)) break;
// Surface the program resolves to at the point
__device__ SHADE_INLINE Surface shade(const Scene& scene, unsigned program, float3 normal,
    SlangMatrix<float, 3, 3> tbn, const Point& point, float3 incoming, bool backfacing, const Ray& ray,
    const Info& info, float material = 0) {
    float u, v;
    float3 generated, object, position;
    float4 color;
    const auto at = [&](const Point& p) {
        u = p.u, v = p.v, generated = p.generated, object = p.object, color = p.color, position = p.position;
    };
    at(point);
    float3 stack[STACK], *top = stack, saved[SLOTS];
    for (const Op* op = scene.ops + program; op->code; ++op) switch (op->code) {
        CASE(PUSH) *top++ = op->value; break;
        CASE(STORE) saved[op->texel] = top[-1]; break;
        CASE(LOAD) *top++ = saved[op->texel]; break;
        CASE(SPECULAR) break;
        CASE(TRANSLUCENT) break;
        CASE(SHEEN) break;
        CASE(ANISOTROPIC) break;
        CASE(HAIR) top[-1] = normalize(transform(scene, tbn.rows[0], 1, info)) * top[-1].x; break; // Its fiber
        CASE(UV) *top++ = make_float3(u, v, 0); break;
        CASE(GENERATED) *top++ = generated; break;
        CASE(OBJECT) *top++ = object; break;
        CASE(TRANSFORM) --top; top[-1] = transform(scene, top[-1], int(top->x), info); break;
        case CAMERA_POINT: case WINDOW: { // In the camera's space, right, up and forward, or of its window, of the
            if (!used(CAMERA_POINT) && !used(WINDOW)) break;
            const Camera& c = scene.camera; // world along its direction from the camera
            const float3 d = program == scene.materials[scene.count].program ? position : position - c.origin;
            const float3 forward = normalize(cross(c.y, c.x));
            const float3 q = c.lens.ortho ? d - c.z : d * (dot(c.z, forward) / dot(d, forward)) - c.z; // On its
            // image plane
            *top++ = op->code == CAMERA_POINT ? make_float3(dot(d, normalize(c.x)), dot(d, normalize(c.y)),
                dot(d, forward)) : make_float3(dot(q, c.x) / dot(c.x, c.x) + 1, dot(q, c.y) / dot(c.y, c.y) + 1, 0) / 2;
        } break;
        CASE(VERTEX_COLOR) *top++ = make_float3(color.x, color.y, color.z); break;
        CASE(VERTEX_ALPHA) *top++ = make_float3(1, 1, 1) * color.w; break;
        CASE(OBJECT_INFO) { // Its location, color, alpha, pass index, material's pass index or random number
            const int output = int(top[-1].x);
            top[-1] = output == 0 ? make_float3(info.location[0], info.location[1], info.location[2]) : output == 1
                ? make_float3(info.color[0], info.color[1], info.color[2]) : make_float3(1, 1, 1)
                * (output == 2 ? info.color[3] : output == 3 ? info.index : output == 4 ? material : info.random);
        } break;
#ifdef EXTENDED
        CASE(HAIR_INFO) { // Of the strand at the point, else none: whether one, its intercept, by its points from the
            const bool strand = STRAND(scene, point.instance); // root, or random
            const float4 root = strand ? scene.strands[3 * scene.segments[2 * point.triangle + 1]] : make_float4(0, 0, 0, 0);
            const float output = top[-1].x;
            top[-1] = make_float3(1, 1, 1) * (output == 5 ? root.z : !strand ? 0 : output == 0 ? 1 : output == 1
                ? (point.s + scene.segments[2 * point.triangle] - __float_as_uint(root.x)) / (__float_as_uint(root.y) - 1)
                : 0);
        } break;
#endif
        CASE(INSTANCER) { // An instancer attribute of its instance, its color or, odd, its alpha
            const int k = int(top[-1].x);
            const float4 v = scene.attributes[info.attributes + k / 2];
            top[-1] = k % 2 ? make_float3(1, 1, 1) * v.w : make_float3(v.x, v.y, v.z);
        } break;
        CASE(NORMAL) *top++ = normal; break;
        CASE(POSITION) *top++ = position; break;
        CASE(SHIFT) // Pushes its own point's index before the height there
            at(shifted(scene, point, ray, int(top[-1].x))); break;
        CASE(SHIFTED) --top; top[-1] = *top; at(point); break;
        CASE(BUMP) { // The normal bent by the height's gradient
            top -= 4;
            const float3 n = top[-1], dx = shifted(scene, point, ray, 1).position - position,
                dy = shifted(scene, point, ray, 2).position - position;
            const float3 rx = cross(dy, n), ry = cross(n, dx);
            const float det = dot(dx, rx);
            const float3 bent = n * fabsf(det) - ((top[1].x - top[0].x) * rx + (top[2].x - top[0].x) * ry)
                * (top[3].y * sign(det));
            top[-1] = dot(bent, bent) > 0 ? normalize(normalize(bent) * fmaxf(top[3].x, 0) + n * (1 - fmaxf(top[3].x,
                0))) : n;
        } break;
        CASE(INCOMING) *top++ = incoming; break;
        CASE(BACKFACING) *top++ = make_float3(1, 1, 1) * backfacing; break;
        CASE(LIGHT_PATH) top[-1] = make_float3(1, 1, 1) * lightPath(ray, int(top[-1].x)); break;
        CASE(BAKED) { // A bake's texels, halves, read linearly at the UV, extended at its edges or repeating
            const int width = op->width, height = op->height & 0xFFFFFF;
            const float x = top[-1].x * width - 0.5f, y = top[-1].y * height - 0.5f;
            const int i = int(floorf(x)), j = int(floorf(y));
            const auto edged = [&](int k, int n) { return op->height >> 29 & 1 ? (k % n + n) % n
                : min(max(k, 0), n - 1); };
            float3 c[4];
            for (int k = 0; k < 4; ++k) {
                const ushort4 h = ((const ushort4*)(scene.texels + op->texel))[edged(j + k / 2, height) * width
                    + edged(i + k % 2, width)];
                c[k] = make_float3(__half2float(__ushort_as_half(h.x)), __half2float(__ushort_as_half(h.y)),
                    __half2float(__ushort_as_half(h.z)));
            }
            top[-1] = mix(mix(c[0], c[1], x - i), mix(c[2], c[3], x - i), y - j);
        } break;
        case IMAGE: case ALPHA: case IMAGE_LINEAR: case ALPHA_LINEAR: case IMAGE_CUBIC: case ALPHA_CUBIC: { // Repeating
            if (!used(IMAGE) && !used(ALPHA) && !used(IMAGE_LINEAR) && !used(ALPHA_LINEAR) && !used(IMAGE_CUBIC)
                && !used(ALPHA_CUBIC)) break;
            const bool repeat = (op->height >> 24 & 3) == 0;
            const unsigned long long image = op->height >> 31 ? scene.images[2 * op->texel] : 0; // Its texture, once
            float x = (repeat ? wrap(top[-1].x) : top[-1].x) * (op->width & 0xFFFFF);
            float y = (repeat ? wrap(top[-1].y) : top[-1].y) * (op->height & 0xFFFFFF);
            float4 color;
            if (op->code == IMAGE || op->code == ALPHA)
                color = texel(scene, *op, image, int(floorf(x)), int(floorf(y)));
            if ((op->code == IMAGE_LINEAR || op->code == ALPHA_LINEAR) && op->height >> 31) // In hardware, by its
                color = tex2DLod<float4>(scene.images[2 * op->texel + 1], top[-1].x, top[-1].y, ray.width > 0 // at the
                    ? ray.level + log2f(float(op->width & 0xFFFFF) * (op->height & 0xFFFFFF)) / 2 // level of its cone,
                    + (int(op->width) >> 20) / 64.0f : 0); // its texels and the change of its point by the UVs
            else if (op->code == IMAGE_LINEAR || op->code == ALPHA_LINEAR) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floorf(x)), j = int(floorf(y));
                color = mix(mix(texel(scene, *op, image, i, j), texel(scene, *op, image, i + 1, j), x - i),
                    mix(texel(scene, *op, image, i, j + 1), texel(scene, *op, image, i + 1, j + 1), x - i), y - j);
            }
            if (op->code == IMAGE_CUBIC || op->code == ALPHA_CUBIC) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floorf(x)), j = int(floorf(y));
                color = make_float4(0, 0, 0, 0);
                for (int k = 0; k < 16; ++k) {
                    const float4 t = texel(scene, *op, image, i + k % 4 - 1, j + k / 4 - 1);
                    const float w = spline(x - i, k % 4) * spline(y - j, k / 4);
                    color = make_float4(color.x + t.x * w, color.y + t.y * w, color.z + t.z * w, color.w + t.w * w);
                }
            }
            top[-1] = op->code == IMAGE || op->code == IMAGE_LINEAR || op->code == IMAGE_CUBIC
                ? make_float3(color.x, color.y, color.z)
                : make_float3(1, 1, 1) * color.w;
        } break;
        CASE(NORMAL_MAP) {
            const float3 n = transform(scene, tangentToWorldNormalMap(top[-1] * 2 - make_float3(1, 1, 1), tbn), 2, info);
            top[-1] = isfinite(dot(n, n)) ? n : normal;
        } break;
        CASE(ADD) --top; top[-1] = top[-1] + *top; break;
        CASE(SUBTRACT) --top; top[-1] = top[-1] - *top; break;
        CASE(MULTIPLY) --top; top[-1] = top[-1] * *top; break;
        CASE(DOT_PRODUCT) --top; top[-1] = make_float3(1, 1, 1) * dot(top[-1], *top); break;
        CASE(MAXIMUM) --top; top[-1] = each(top[-1], *top, [](float a, float b) { return fmaxf(a, b); }); break;
        CASE(LOGARITHM) --top; top[-1] = each(top[-1], *top, logarithm); break;
        CASE(MULTIPLY_ADD) top -= 2; top[-1] = top[-1] * top[0] + top[1]; break;
        CASE(DIVIDE) --top; top[-1] = safeDivide(top[-1], *top); break;
        CASE(SNAP) { --top;
            const float3 q = safeDivide(top[-1], *top);
            top[-1] = make_float3(floorf(q.x) * top->x, floorf(q.y) * top->y, floorf(q.z) * top->z);
        } break;
        CASE(BOX) --top; top[-1] = box(top[-1], top->x); break;
        CASE(BRICK) top -= 3; top[-1] = brick(top[-1], top[0], top[1], top[2]); break;
        CASE(MAGIC) --top; top[-1] = magic(top[-1], *top); break;
        CASE(VORONOI) top -= 4; top[-1] = fractalVoronoi(top[-1], top[0], top[1], top[2], top[3]); break;
        CASE(WHITE_NOISE) --top; top[-1] = white(top[-1], int(top->x), top->y != 0, top->z); break;
        CASE(NOISE) top -= 3; top[-1] = make_float3(1, 1, 1) * fractal(top[-1], top[0], top[1], top[2].x, top[2].y);
            break;
        CASE(POWER) --top; top[-1] = each(top[-1], *top, power); break;
        CASE(EXPONENT) top[-1] = each(top[-1], [](float a) { return expf(a); }); break;
        CASE(MINIMUM) --top; top[-1] = each(top[-1], *top, [](float a, float b) { return fminf(a, b); }); break;
        CASE(LESS_THAN) --top; top[-1] = each(top[-1], *top, [](float a, float b) { return float(a < b); }); break;
        CASE(FLOOR) top[-1] = each(top[-1], [](float a) { return floorf(a); }); break;
        CASE(MODULO) --top; top[-1] = each(top[-1], *top, [](float a, float b) { return b != 0 ? fmodf(a, b) : 0; });
            break;
        // Reduced exactly
        CASE(SINE) top[-1] = each(top[-1], [](float a) { return sinpif(a * INV_PI); }); break;
        CASE(COSINE) top[-1] = each(top[-1], [](float a) { return cospif(a * INV_PI); }); break;
        CASE(TANGENT) top[-1] = each(top[-1], [](float a) { return sinpif(a * INV_PI) / cospif(a * INV_PI); }); break;
        CASE(ARCSINE) top[-1] = each(top[-1], [](float a) { return asinf(fminf(fmaxf(a, -1), 1)); }); break;
        CASE(ARCCOSINE) top[-1] = each(top[-1], [](float a) { return acosf(fminf(fmaxf(a, -1), 1)); }); break;
        CASE(ARCTANGENT) top[-1] = each(top[-1], [](float a) { return atanf(a); }); break;
        CASE(ARCTAN2) --top; top[-1] = each(top[-1], *top, [](float a, float b) { return atan2f(a, b); }); break;
        CASE(SINH) top[-1] = each(top[-1], [](float a) { return sinhf(a); }); break;
        CASE(COSH) top[-1] = each(top[-1], [](float a) { return coshf(a); }); break;
        CASE(TANH) top[-1] = each(top[-1], [](float a) { return tanhf(a); }); break;
        CASE(CROSS_PRODUCT) --top; top[-1] = cross(top[-1], *top); break;
        CASE(RGB_TO_HSV) top[-1] = toHsv(top[-1]); break;
        CASE(HSV_TO_RGB) top[-1] = fromHsv(top[-1]); break;
        CASE(RGB_TO_HSL) top[-1] = toHsl(top[-1]); break;
        CASE(HSL_TO_RGB) top[-1] = fromHsl(top[-1]); break;
        CASE(ROTATE) { // Around the unit axis by the angle, as Rodrigues'
            top -= 2;
            const float3 v = top[-1], k = top[0];
            const float c = cospif(top[1].x * INV_PI), s = sinpif(top[1].x * INV_PI);
            top[-1] = v * c + cross(k, v) * s + k * (dot(k, v) * (1 - c));
        } break;
        // Image coordinates (u, v) of a direction; with rows (its texel), v a sky table's row, as equirectangular()
        CASE(EQUIRECTANGULAR) {
            const float3 d = top[-1];
            const float v = 0.5f + atan2f(d.z, sqrtf(d.x * d.x + d.y * d.y)) / PI;
            top[-1] = make_float3(0.5f - atan2f(d.y, d.x) / (2 * PI),
                op->texel ? (0.5f + 128 * cbrtf(fmaxf(2 * v - 1, 0))) / 129 : v, 0);
        } break;
        CASE(MIRROR_BALL) { // Image coordinates of a direction on a mirror ball
            float3 d = top[-1] / (length(top[-1]) > 0 ? length(top[-1]) : 1) - make_float3(0, 1, 0);
            d = d / (d.y < 0 ? 2 * sqrtf(-0.5f * d.y) : 1);
            top[-1] = make_float3(0.5f * (d.x + 1), 0.5f * (d.z + 1), 0);
        } break;
        CASE(DIELECTRIC) --top; top[-1] = make_float3(1, 1, 1) * fresnel(fabsf(top[-1].x), 1, top->x); break;
    }
    return {normalize(stack[0]), stack[1], stack[2].x, stack[3].x, stack[4], stack[5].x, stack[6].x, stack[7],
        stack[8].x, stack[9].x, stack[10], stack[11].x, stack[12],
        used(TRANSLUCENT) && top - stack > 13 ? stack[13] : make_float3(0, 0, 0),
        used(SHEEN) && top - stack > 15 ? stack[14] : make_float3(0, 0, 0),
        used(SHEEN) && top - stack > 15 ? stack[15].x : 0.5f, used(ANISOTROPIC) && top - stack > 18 ? stack[16].x : 0,
        used(ANISOTROPIC) && top - stack > 18 ? stack[17].x : 0,
        used(ANISOTROPIC) && top - stack > 18 ? stack[18] : make_float3(0, 0, 0),
        used(MEDIUM) && top - stack > 19 ? stack[19] : make_float3(0, 0, 0),
        used(HAIR) && top - stack > 20 ? stack[20] : make_float3(0, 0, 0)};
}
// Object-space MikkTSpace frame interpolated at the triangle's barycentrics
__device__ SlangMatrix<float, 3, 3> tangentSpace(const float4* p, float3 n, float s, float t) {
    const float3 a = make_float3(p[0].x, p[0].y, p[0].z), b = make_float3(p[1].x, p[1].y, p[1].z);
    const float3 tangent = a + (b - a) * s + (make_float3(p[2].x, p[2].y, p[2].z) - a) * t;
    return makeMatrix<float, 3, 3>(tangent, cross(n, tangent) * p[0].w, n);
}
__device__ float3 place(const Instance& instance, float3 p) { // Through the instance's transform
    const float* m = instance.matrix;
    return make_float3(m[0] * p.x + m[1] * p.y + m[2] * p.z + m[3], m[4] * p.x + m[5] * p.y + m[6] * p.z + m[7],
        m[8] * p.x + m[9] * p.y + m[10] * p.z + m[11]);
}
__device__ float3 turn(const Instance& instance, float3 n) { // Through the instance's adjugate, normalized
    const float* a = instance.adjugate;
    return normalize(make_float3(n.x * a[0] + n.y * a[3] + n.z * a[6], n.x * a[1] + n.y * a[4] + n.z * a[7],
        n.x * a[2] + n.y * a[5] + n.z * a[8]));
}
// Corner normal in its object's space, mirrored where the transform mirrors faces
__device__ float3 objectNormal(const Scene& scene, const Instance& instance, float3 n) {
    const float* m = instance.matrix, * a = instance.adjugate;
    return instance.world ? transform(scene, n, 5, instance.info) : n * sign(m[0] * a[0] + m[1] * a[3] + m[2] * a[6]);
}
// A triangle's corners and normals in the world, placed and turned by the instance
struct Corners {
    const float3* p; const Instance& instance; bool normal;
    __device__ float3 operator[](int k) const { return normal ? turn(instance, p[k]) : place(instance, p[k]); }
    __device__ float3 at(float s, float t) const {
        return place(instance, p[0] + (p[1] - p[0]) * s + (p[2] - p[0]) * t);
    }
    __device__ float3 face() const { return turn(instance, cross(p[1] - p[0], p[2] - p[0])); }
};
__device__ Corners corners(const float3* vertices, const Instance& instance, unsigned triangle) {
    return {vertices + 3 * triangle, instance, false};
}
__device__ Corners cornerNormals(const float3* normals, const Instance& instance, unsigned triangle) {
    return {normals + 3 * triangle, instance, true};
}
// Instance of a triangle by its number in the scene's order: the last one numbered no higher, by bisection
__device__ unsigned owner(const Scene& scene, unsigned number) {
    unsigned low = 0, high = scene.instanceCount;
    while (high - low > 1) {
        const unsigned middle = (low + high) / 2;
        (scene.instances[middle].key <= number ? low : high) = middle;
    }
    return low;
}
// Number of an instance's triangle in the scene's order, and the triangle a number names
__device__ unsigned key(const Scene& scene, unsigned instance, unsigned triangle) {
    return scene.instances[instance].key + triangle - scene.instances[instance].first;
}
__device__ unsigned key(const Scene& scene, Hit hit) { return key(scene, hit.instance, hit.triangle); }
__device__ Hit owned(const Scene& scene, unsigned key) {
    const unsigned instance = owner(scene, key);
    return {scene.instances[instance].first + key - scene.instances[instance].key, instance};
}
// Of a triangle of an instance at its barycentrics
__device__ Point at(const Scene& scene, unsigned instance, unsigned triangle, float s, float t) {
    const float2* uv = scene.uvs + 3 * triangle;
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    const float3* generated = scene.generated + 3 * triangle;
    const float3* object = scene.objects + 3 * triangle;
    const float4* color = scene.colors + 3 * triangle;
    return {uv[0].x + (uv[1].x - uv[0].x) * s + (uv[2].x - uv[0].x) * t,
        uv[0].y + (uv[1].y - uv[0].y) * s + (uv[2].y - uv[0].y) * t,
        generated[0] + (generated[1] - generated[0]) * s + (generated[2] - generated[0]) * t,
        object[0] + (object[1] - object[0]) * s + (object[2] - object[0]) * t,
        color[0] + (color[1] - color[0]) * s + (color[2] - color[0]) * t,
        vertex.at(s, t), s, t, triangle, instance};
}
#ifdef EXTENDED
// A strand segment's point, normal and axis direction in its object, at its uv as hit
__device__ float3 strandPoint(const Scene& scene, unsigned segment, float2 uv, float3& n, float3& along) {
    const unsigned code = __float_as_uint(uv.y), p = scene.segments[2 * segment];
    const float theta = (code >> 16) * (PI / 65535), phi = ((code & 65535) / 65535.0f - 0.5f) * (2 * PI);
    const float4 a = scene.points[p], b = scene.points[p + 1];
    n = make_float3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
    along = normalize(make_float3(b.x - a.x, b.y - a.y, b.z - a.z));
    return make_float3(a.x + (b.x - a.x) * uv.x, a.y + (b.y - a.y) * uv.x, a.z + (b.z - a.z) * uv.x)
        + n * (a.w + (b.w - a.w) * uv.x);
}
#endif
// Along an edge only when a bump program asks for its height or position; the world's point stays fixed
__device__ Point shifted(const Scene& scene, const Point& point, const Ray& ray, int axis) {
    if (point.triangle == NONE) return point;
    if (STRAND(scene, point.instance)) return point; // No bump along a strand
    const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
    const float step = 1e-4f * fmaxf(ray.length, 1e-3f);
    return at(scene, point.instance, point.triangle,
        axis == 1 ? point.s + step / length(vertex[1] - vertex[0]) : point.s,
        axis == 2 ? point.t + step / length(vertex[2] - vertex[0]) : point.t);
}
// Surface of an instance's triangle at its barycentrics, in a layer of its material
__device__ __forceinline__ Surface shade(const Scene& scene, unsigned instance, unsigned triangle, float s, float t,
    float3 normal, float3 direction, const Ray& ray, unsigned layer = 0, bool emission = false) {
    const Material& material = scene.materials[key(scene, instance, triangle)];
    unsigned program = emission ? material.emission : material.program;
    // Each layer's program follows the end of the one above it
    while (layer) layer -= scene.ops[program++].code == END;
#ifdef EXTENDED
    if (STRAND(scene, instance)) { // A strand's segment, its frame along its axis and normal
        const Instance& placed = scene.instances[instance];
        float3 n, along;
        const float3 o = strandPoint(scene, triangle, make_float2(s, t), n, along);
        const float4* root = scene.strands + 3 * scene.segments[2 * triangle + 1]; // Its UV and color, and generated
        const float* space = placed.texspace; // point by its emitter's texture space
        return shade(scene, program, normal, makeMatrix<float, 3, 3>(along, cross(n, along), n), Point{root[1].x,
            root[1].y, make_float3((o.x - space[0]) / (2 * space[3]) + 0.5f, (o.y - space[1]) / (2 * space[4]) + 0.5f,
            (o.z - space[2]) / (2 * space[5]) + 0.5f), o, root[2], place(placed, o), s, t, triangle, instance},
            -direction, false, ray, placed.info);
    }
#endif
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    const float3* normals = scene.normals + 3 * triangle;
    const Info& object = scene.instances[instance].info;
    const float3 a = objectNormal(scene, vertex.instance, normals[0]);
    const float3 b = objectNormal(scene, vertex.instance, normals[1]);
    const float3 c = objectNormal(scene, vertex.instance, normals[2]);
    // Footprint of the ray cone over the UVs
    // FOOTPRINT = width^2 / |cos| * UV_AREA / AREA, |cos| = |dot(face, direction)| / |face|
    // uv_cross = (uv[1] - uv[0]) x (uv[2] - uv[0]), UV_AREA / AREA = |uv_cross| / |face|
    // => level = log2(width * CONE_SHARE * sqrt(|uv_cross| / |dot(face, direction)|))
    const float2* uv = scene.uvs + 3 * triangle;
    const float3 face = cross(vertex[1] - vertex[0], vertex[2] - vertex[0]);
    Ray cone = ray;
    cone.level = log2f(ray.width * CONE_SHARE * sqrtf(fabsf(((uv[1].x - uv[0].x) * (uv[2].y - uv[0].y)
        - (uv[2].x - uv[0].x) * (uv[1].y - uv[0].y)) / dot(face, direction))));
    return shade(scene, program, normal,
        tangentSpace(scene.tangents + 3 * triangle, normalize(a + (b - a) * s + (c - a) * t), s, t),
        at(scene, instance, triangle, s, t), -direction,
        dot(vertex.face(), direction) > 0, cone, object, scene.passes[triangle]);
}

// ReSTIR PT Enhanced (Lin, Kettunen and Wyman 2026), paths in primary sample space

// How a path ends: next event estimation, emissive surface or environment
constexpr unsigned END_NEE = 0u;
constexpr unsigned END_EMIT = 1u;
constexpr unsigned END_ENV = 2u;

// Reconnection vertex: none (pure random replay), triangle hit, NEE light vertex or environment direction
constexpr unsigned RC_NONE = 0u;
constexpr unsigned RC_SURFACE = 1u;
constexpr unsigned RC_LIGHT = 2u;
constexpr unsigned RC_ENV = 3u;

// Bit offsets of the packed path description
constexpr unsigned PATH_END = 0u;
constexpr unsigned PATH_K = 5u;
constexpr unsigned PATH_RC = 10u;
constexpr unsigned PATH_TYPE = 12u;
constexpr unsigned PATH_LOBE_PREV = 15u;
constexpr unsigned PATH_LOBE = 17u;
constexpr unsigned PATH_NEE = 19u;

// Random streams besides the per vertex ones
constexpr unsigned STREAM_NEE = 64u;
constexpr unsigned STREAM_RR = 128u;
constexpr unsigned STREAM_JITTER = 192u;
constexpr unsigned STREAM_SELECT = 193u;
constexpr unsigned STREAM_COVERAGE = 256u;
constexpr unsigned STREAM_MEDIUM = 320u;
constexpr unsigned STREAM_CAMERA = 384u;  // Of what the medium the camera is in absorbs to the first hit

// Camera and primary hit of a pixel
struct Domain {
    float3 x0;
    float3 x1;
    Hit hit;
    float width, spread;
};

__device__ unsigned extractBits(unsigned path, unsigned offset, unsigned count) {
    return path >> offset & ((1u << count) - 1u);
}

// Nearest hit of a ray within far and its distance, NONE on a miss
// Rays start past near; leaving the skipped triangle, back by near, to keep triangles there
constexpr float MARGIN = 1e-4f;  // Rays passing a surface straight, a lamp or leaving a strand start past
__device__ float extent(float3 v) { return fabsf(v.x) + fabsf(v.y) + fabsf(v.z); }
// How far before the hit the walk takes it, half the way at most, so that the ray keeps its direction: by its instance's
// size where that is told, as |o| <= size + sqrt(3) t, else by the ray's own start
__device__ float retreat(const Scene& scene, Hit hit, float3 origin, float distance) {
    if (hit.triangle == NONE) return 0;
    const float size = scene.instances[hit.instance].size;
    if (!(size < 0 || scene.materials[key(scene, hit)].opaque & SOLID)) return 0;
    return fminf(RETREAT * (size != 0 ? fabsf(size) + 2.75f * distance : extent(origin) + distance), distance / 2);
}
__device__ Hit traverse(const Scene& scene, float3 origin, float3 direction, float far, float& distance,
    unsigned skip = NONE, float near = MARGIN, unsigned mask = 255) {
    const float back = skip == NONE ? 0 : near;
    unsigned layer = __float_as_uint(-INFINITY);
    // Traverse only; hit data is read from the hit object below.
    optixTraverse(scene.handle, origin - direction * back, direction, skip == NONE ? near : 0, far + back, 0.0f, mask,
        skip == NONE ? OPTIX_RAY_FLAG_DISABLE_ANYHIT : OPTIX_RAY_FLAG_NONE, 0, 1, 0, skip, layer);
    if (!optixHitObjectIsHit()) return {NONE};
    distance = optixHitObjectGetRayTmax() - back;
    // Barycentrics from the first two attributes
    const unsigned instance = optixHitObjectGetInstanceIndex(), triangle = optixHitObjectGetPrimitiveIndex();
    return {scene.instances[instance].first + triangle, instance,
        make_float2(__uint_as_float(optixHitObjectGetAttribute_0()), __uint_as_float(optixHitObjectGetAttribute_1()))};
}

// Next layer past the triangle after at distance at, by distance then index; at becomes its distance
__device__ Hit nextLayer(const Scene& scene, float3 origin, float3 direction, float far, float& at, unsigned after,
    unsigned mask = 255) {
    unsigned layer = __float_as_uint(at), gather = __float_as_uint(INFINITY), index = NONE, u, v, instance;
    optixTraverse(scene.handle, origin, direction, at * (1 - 4.76837158203125e-7f), far, 0.0f, mask,
        OPTIX_RAY_FLAG_NONE, 0, 1, 0, after, layer, gather, index, u, v, instance);
    if (!optixHitObjectIsHit()) return {NONE};
    at = optixHitObjectGetRayTmax(), gather = __float_as_uint(at);
#ifdef EXTENDED
    if (used(CURVES)) // The hit itself, as the short ray may meet a strand's a rounding off t, or not at all
        index = optixHitObjectGetInstanceId() + optixHitObjectGetPrimitiveIndex(),
        instance = optixHitObjectGetInstanceIndex(),
        u = optixHitObjectGetAttribute_0(), v = optixHitObjectGetAttribute_1();
#endif
    optixTraverse(scene.handle, origin, direction, at * (1 - 4.76837158203125e-7f), at * (1 + 4.76837158203125e-7f), 0.0f,
        mask, OPTIX_RAY_FLAG_NONE, 0, 1, 0, after, layer, gather, index, u, v, instance);
    if (index == NONE) return {NONE};
    return {scene.instances[instance].first + index - scene.instances[instance].key, instance,
        make_float2(__uint_as_float(u), __uint_as_float(v))};
}

#ifdef EXTENDED
// Strands' hit group record: the scene's instances, segments and points
struct HitData { const Instance* instances; const unsigned* segments; const float4* points; };
// Nearest hit before t past lo of a ray and a strand's segment from a to b: the union of their spheres and
// tangent cone; uv its axis parameter and its normal's polar angles, 16 bits each
__device__ bool strand(float3 o, float3 d, float4 a, float4 b, float lo, float& t, float2& uv) {
    const float3 e = make_float3(a.x, a.y, a.z), axis = make_float3(b.x, b.y, b.z) - e, w = normalize(axis);
    const float s = dot(e + axis * 0.5f - o, d) / dot(d, d); // From beside the segment, for float precision
    o = o + d * s, lo -= s, t -= s; // t and lo shifted alike
    const float length2 = dot(axis, axis), k = (a.w - b.w) / sqrtf(length2), c = sine(k), t0 = t;
    float3 n;
    for (int end = 0; end < 2; ++end) { // Each sphere
        const float3 center = end ? make_float3(b.x, b.y, b.z) : e, oc = o - center;
        const float r = end ? b.w : a.w, q = dot(oc, d), h = q * q - dot(d, d) * (dot(oc, oc) - r * r);
        for (float sign : {-1.0f, 1.0f}) if (const float root = (-q + sign * sqrtf(h)) / dot(d, d); h >= 0 && root > lo
            && root < t) t = root, n = (o + d * root - center) / r;
    }
    const float3 oa = o - e, dp = d - w * dot(d, w), op = oa - w * dot(oa, w); // The cone, where the radius at height y
    const float m = k / fmaxf(c, 1e-6f), r0 = a.w / fmaxf(c, 1e-6f) - dot(oa, w) * m; // along the axis is r0 - y m
    const float qa = dot(dp, dp) - dot(d, w) * dot(d, w) * m * m, qb = dot(op, dp) + r0 * dot(d, w) * m;
    const float h = qb * qb - qa * (dot(op, op) - r0 * r0);
    for (float sign : {-1.0f, 1.0f}) if (const float root = (-qb + sign * sqrtf(h)) / qa, y = dot(oa + d * root, w);
        h >= 0 && c > 0 && root > lo && root < t && y >= a.w * k && y <= sqrtf(length2) + b.w * k && r0 - root
        * dot(d, w) * m >= 0) t = root, n = normalize(oa + d * root - w * y) * c + w * k; // Between its tangent circles
    if (!(t < t0)) { t += s; return false; }
    uv = make_float2(fminf(fmaxf(dot(o + d * t - e, axis) / length2, 0.0f), 1.0f), __uint_as_float(unsigned(acosf(
        fminf(fmaxf(n.z, -1.0f), 1.0f)) / PI * 65535.0f + 0.5f) << 16 | unsigned((atan2f(n.y, n.x) / (2 * PI) + 0.5f)
        * 65535.0f + 0.5f)));
    t += s;
    return true;
}
extern "C" __global__ void __intersection__strand() {
    const HitData& data = *(const HitData*)optixGetSbtDataPointer();
    const unsigned segment = data.instances[optixGetInstanceIndex()].first + optixGetPrimitiveIndex();
    const unsigned point = data.segments[2 * segment];
    float t = optixGetRayTmax();
    float2 uv;
    if (strand(optixGetObjectRayOrigin(), optixGetObjectRayDirection(), data.points[point], data.points[point + 1],
        optixGetRayTmin(), t, uv)) optixReportIntersection(t, 0, __float_as_uint(uv.x), __float_as_uint(uv.y));
}
#endif
// Skip the triangle of payload 0; past a layer at payload 1, skip those before it by distance then number
// Gathering at payload 2, skip every candidate, keeping the lowest number, its barycentrics and instance
// in payloads 3 to 6; a strand's segment also skips its neighbors in its strand
extern "C" __global__ void __anyhit__skip() {
    const unsigned triangle = optixGetInstanceId() + optixGetPrimitiveIndex(), skip = optixGetPayload_0();
#ifdef EXTENDED
    if (optixGetPrimitiveType() == OPTIX_PRIMITIVE_TYPE_CUSTOM) {
        const HitData& data = *(const HitData*)optixGetSbtDataPointer();
        const Instance& instance = data.instances[optixGetInstanceIndex()];
        const unsigned* at = data.segments + 2 * (instance.first + optixGetPrimitiveIndex());
        const unsigned other = skip - instance.key;
        if (other < instance.count && data.segments[2 * (instance.first + other) + 1] == at[1]
            && data.segments[2 * (instance.first + other)] - at[0] + 1 <= 2) optixIgnoreIntersection();
    }
#endif
    const float at = __uint_as_float(optixGetPayload_1());
    if (at == -INFINITY) {
        if (triangle == skip) optixIgnoreIntersection();
        return;
    }
    const float t = optixGetRayTmax(), gather = __uint_as_float(optixGetPayload_2());
    if (!(t > at || (t == at && triangle > skip)))
        optixIgnoreIntersection();
    else if (gather != INFINITY) {
        if (t == gather && triangle < optixGetPayload_3())
            optixSetPayload_3(triangle), optixSetPayload_4(optixGetAttribute_0()),
                optixSetPayload_5(optixGetAttribute_1()), optixSetPayload_6(optixGetInstanceIndex());
        optixIgnoreIntersection();
    }
}

__device__ float3 hitPosition(const Scene& scene, const float3* vertices, Hit hit) { // Of those vertices
#ifdef EXTENDED
    float3 n, along;
    if (STRAND(scene, hit.instance))
        return place(scene.instances[hit.instance], strandPoint(scene, hit.triangle, hit.uv, n, along));
#endif
    return corners(vertices, scene.instances[hit.instance], hit.triangle).at(hit.uv.x, hit.uv.y);
}

__device__ float3 faceNormal(const Scene& scene, unsigned instance, unsigned triangle) {
    return corners(scene.vertices, scene.instances[instance], triangle).face();
}

// Of a hit, a strand's as smooth
__device__ float3 faceNormal(const Scene& scene, Hit hit) {
#ifdef EXTENDED
    float3 n, along;
    if (STRAND(scene, hit.instance))
        return strandPoint(scene, hit.triangle, hit.uv, n, along), turn(scene.instances[hit.instance], n);
#endif
    return faceNormal(scene, hit.instance, hit.triangle);
}

__device__ float3 smoothNormal(const Scene& scene, Hit hit) {
    if (STRAND(scene, hit.instance)) return faceNormal(scene, hit);
    const Corners normals = cornerNormals(scene.normals, scene.instances[hit.instance], hit.triangle);
    return normalize(normals[0] * (1 - hit.uv.x - hit.uv.y) + normals[1] * hit.uv.x + normals[2] * hit.uv.y);
}

// Whether a direction leaves a face to the other side than reflecting or refracting the incoming direction does
__device__ bool wrongSide(float3 in_dir, bool refracted, float3 out_dir, float3 face) {
    return (dot(in_dir, face) < 0 != refracted) != (dot(out_dir, face) > 0);
}

// Uniform point of the aperture, squeezed horizontally by ratio
// Disk: CDF(radius) = radius^2 / aperture^2 = u => radius = aperture * sqrt(u)
// Polygon: a blade's triangle of height aperture * cos(half), its width 2 * x * tan(half) growing with x
// CDF(x) = x^2 / (aperture * cos(half))^2 = u => x = radius * cos(half), y uniform across the width
// => y = radius * (2 * (sector - floor(sector)) - 1) * sin(half)
__device__ float2 aperture(const Lens& lens, unsigned state) {
    float angle = 2 * PI * random(state), radius = lens.aperture * sqrtf(random(state)), x = radius, y = 0;
    if (lens.blades >= 3) {
        const float sector = angle * lens.blades / (2 * PI), half = PI / lens.blades;
        x = radius * cosf(half), y = radius * (2 * (sector - floorf(sector)) - 1) * sinf(half);
        angle = 2 * half * floorf(sector) + lens.rotation;
    }
    return make_float2((x * cosf(angle) - y * sinf(angle)) / lens.ratio, x * sinf(angle) + y * cosf(angle));
}

// Camera and primary hit of a pixel by its seed's jitter and lens point; on a miss x1 is one along the ray
__device__ Domain pixelDomain(const Scene& scene, const Camera& camera, int pixel, uint3 size, unsigned seed) {
    unsigned state = stream(seed, STREAM_JITTER);
    const float x = pixel % size.x + random(state);
    const float y = pixel / size.x + random(state);
    const float3 plane = camera.x * (2 * x / size.x - 1) + camera.y * (1 - 2 * y / size.y) + camera.z;
    float3 direction = camera.lens.ortho ? normalize(cross(camera.y, camera.x)) : normalize(plane);
    float3 origin = camera.lens.ortho ? camera.origin + plane : camera.origin;
    if (camera.lens.aperture > 0) {
        const float2 point = aperture(camera.lens, state);
        const float3 offset = normalize(camera.x) * point.x + normalize(camera.y) * point.y;
        const float3 forward = normalize(cross(camera.y, camera.x));
        direction = normalize(direction * (camera.lens.focus / dot(direction, forward)) - offset);
        origin = origin + offset;
    }
    const float along = dot(direction, normalize(cross(camera.y, camera.x))); // Clipped: from the near plane to the far
    origin = origin + direction * (camera.lens.near / along);
    float reach = (camera.lens.far - camera.lens.near) / along;
    const float3 start = origin;
    float at = 0;
    Hit hit = traverse(scene, origin, direction, reach, at);
    // Past hidden surfaces layer by layer, from an ulp short of a hidden first hit
    for (bool first = true; hit.triangle != NONE && scene.materials[key(scene, hit)].hidden != 0; first = false) {
        if (first) at = __uint_as_float(__float_as_uint(at) - 1);
        hit = nextLayer(scene, origin, direction, reach, at, first ? NONE : key(scene, hit));
    }
    float3 end = start + direction;
    if (hit.triangle != NONE) {
        end = hitPosition(scene, scene.vertices, hit);
        const float distance = length(end - start);
        end = end - (end - start) * (retreat(scene, hit, start, distance) / distance);
    }
    // A pixel's cone: from the lens a point spreading by the angle the pixel spans, orthographic a pixel wide
    const float across = 2 * length(camera.x) / size.x;
    return {start, end, hit,
        camera.lens.ortho ? across : 0, camera.lens.ortho ? 0 : across / length(plane)};
}

// World: equirectangular texture along the direction
__device__ float3 environment(const Scene& scene, float3 direction, const Ray& ray) {
    const Point point = {0.5f - atan2f(direction.y, direction.x) / (2 * PI),
        0.5f + atan2f(direction.z, sqrtf(direction.x * direction.x + direction.y * direction.y)) / PI, direction,
        direction, make_float4(0, 0, 0, 0), direction, 0, 0, NONE};
    return shade(scene, scene.materials[scene.count].program, direction, SlangMatrix<float, 3, 3>{}, point, -direction,
        false, ray, Info{{}, {}, 0, 0, {1, 0, 0, 0, 1, 0, 0, 0, 1}}).emissive;
}

__device__ float3 exponential(float3 a) { return make_float3(expf(a.x), expf(a.y), expf(a.z)); }
// Scattering and extinction coefficients of a medium, none by default
struct Medium { float3 scatter, extinction; };
// Of the volume filling the inside of a surface, behind its faces
__device__ Medium volume(const Surface& surface) {
    return {surface.scatter * surface.density,
        (surface.scatter + make_float3(1, 1, 1) - surface.absorption) * surface.density};
}
// Of the volume behind a face of an instance's triangle: of one varying, its material's key, else NONE
__device__ unsigned fills(const Scene& scene, unsigned instance, unsigned triangle) {
    return used(MEDIUM) && scene.instances[instance].majorant != 0 ? key(scene, instance, triangle) : NONE;
}
// Whether a face bounds a volume: shaded dense, or always of a varying one
__device__ bool encloses(const Scene& scene, const Surface& surface, unsigned instance) {
    return surface.density > 0 || used(MEDIUM) && scene.instances[instance].majorant != 0;
}
// Coefficients of a varying medium at a point inside, by its material's volume there
__device__ Medium inside(const Scene& scene, unsigned material, float3 p, float3 direction, const Ray& ray,
    float3& glow) {
    const unsigned filled = owner(scene, material);
    const Instance& instance = scene.instances[filled];
    const float* space = instance.texspace;
    const float3 o = transform(scene, p, 3, instance.info);
    const Point point{0, 0, make_float3((o.x - space[0]) / (2 * space[3]) + 0.5f, (o.y - space[1]) / (2 * space[4])
        + 0.5f, (o.z - space[2]) / (2 * space[5]) + 0.5f), o, make_float4(0, 0, 0, 0), p, 0, 0, NONE, filled};
    const Surface surface = shade(scene, scene.materials[material].program, -direction,
        makeMatrix<float, 3, 3>(make_float3(1, 0, 0), make_float3(0, 1, 0), -direction), point, -direction, false, ray,
        instance.info);
    glow = surface.glow;
    return volume(surface);
}
// Spectral tracking under the majorant, next real scattering, past distance for none
// PDF(along) = majorant * exp(-majorant * along) => along -= log(1 - u) / majorant
// P_scatter = mean / majorant, P_null = (majorant - mean) / majorant
// scattered: weight *= at.scatter / majorant / P_scatter => weight * at.scatter / mean
// null: weight *= (majorant - at.extinction) / majorant / P_null
//    => weight * (majorant - at.extinction) / (majorant - mean)
// passing: mean = 0, ratio tracking; absorbing alone: at.extinction - at.scatter
// glowed += weight * glow / majorant at each tentative collision
__device__ float track(const Scene& scene, Medium& medium, unsigned material, float3 origin, float3 direction,
    float distance, unsigned& state, float3& weight, float3& glowed, const Ray& ray, bool passing = false,
    bool absorbing = false) {
    const float stored = scene.instances[owner(scene, material)].majorant, majorant = fabsf(stored);
    // majorant = extinction, every collision real: weight *= at.scatter / majorant, glowed += weight * glow / majorant
    // passing => weight *= exp(-majorant * distance)
    if (stored < 0 && !absorbing) {
        if (passing) return weight = weight * expf(-majorant * distance), distance;
        const float along = -logf(1 - random(state)) / majorant;
        if (!(along < distance)) return along;
        float3 glow;
        const Medium at = inside(scene, material, origin + direction * along, direction, ray, glow);
        return glowed = glowed + weight * glow / majorant, weight = weight * at.scatter / majorant, medium = at, along;
    }
    for (float along = 0;;) {
        along -= logf(1 - random(state)) / majorant;
        if (!(along < distance)) return along;
        float3 glow;
        const Medium at = inside(scene, material, origin + direction * along, direction, ray, glow);
        glowed = glowed + weight * glow / majorant;
        const float mean = passing ? 0 : (at.scatter.x + at.scatter.y + at.scatter.z) / 3;
        if (random(state) * majorant < mean)
            return weight = weight * at.scatter / mean, medium = at, along;
        weight = weight * (make_float3(1, 1, 1) * majorant - at.extinction + (absorbing ? at.scatter
            : make_float3(0, 0, 0))) / (majorant - mean);
    }
}
// T = exp(-extinction * (to - from)), absorbing alone exp(-(extinction - scatter) * (to - from))
// Varying: ratio tracking
__device__ float3 passing(const Scene& scene, Medium medium, unsigned material, float3 origin, float3 direction,
    float from, float to, unsigned& state, const Ray& ray, bool absorbing = false, float3* glowed = nullptr) {
    if (!used(MEDIUM) || material == NONE)
        return exponential(absorbing ? (medium.scatter - medium.extinction) * (to - from)
            : medium.extinction * (from - to));
    float3 passed = make_float3(1, 1, 1);
    float3 dropped = make_float3(0, 0, 0);
    track(scene, medium, material, origin + direction * from, direction, to - from, state, passed,
        glowed ? *glowed : dropped, ray, true, absorbing);
    return passed;
}

// Whether a shadow ray is blocked; transmitted: the light passing its occluders' layers and media
__device__ __forceinline__ bool occluded(const Scene& scene, float3 from, float3 toward, float left, Medium medium,
    unsigned filling, unsigned& state, const Ray& ray, float3& transmitted, unsigned skip = NONE,
    unsigned rays = SHADOWS) {
    const bool castless = rays == 0;
    const unsigned mask = castless ? SHADOWS : rays;
    float before = 0, at = 0, occluder;
    transmitted = make_float3(1, 1, 1);
    // First hit from the start, lifted off its surface, a hair vertex's segment skipped;
    // where it lets light through, the layers start an ulp short of it
    Hit first = traverse(scene, from, toward, left, at, skip, 0, mask);
    if (first.triangle != NONE && (castless || !scene.materials[key(scene, first)].opaque))
        at = __uint_as_float(__float_as_uint(at) - 1), first = nextLayer(scene, from, toward, left, at, NONE, mask);
    for (Hit hit = first; hit.triangle != NONE;
        before = at, hit = nextLayer(scene, from, toward, left, at, key(scene, hit), mask)) {
        occluder = at - before;
        if (!castless && scene.materials[key(scene, hit)].opaque) return true;  // Shading it would pass nothing
        transmitted = transmitted * passing(scene, medium, filling, from, toward, before, at, state, ray);
        for (unsigned layer = 0; layer < scene.materials[key(scene, hit)].layers; ++layer) {
            if (castless && scene.instances[hit.instance].world != 1) continue;
        const Surface surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y,
                smoothNormal(scene, hit), toward,
                Ray{ray.camera, true, ray.lobe, ray.depth + 1, occluder}, layer);
            if (!castless) transmitted = transmitted * occluderTransmittance(toward, surface.normal, BSDFMaterial{
                .albedo = surface.albedo, .roughness = surface.roughness, .metallic = surface.metallic,
                .transmission = surface.transparency, .ior = surface.ior,
                .anisotropy = used(ANISOTROPIC) ? surface.anisotropy : 0,
                .anisotropic_rotation = used(ANISOTROPIC) ? surface.anisotropic_rotation : 0,
                .tangent = used(ANISOTROPIC) ? surface.tangent : make_float3(0, 0, 0)}, surface.coverage);
            if (layer == 0 && encloses(scene, surface, hit.instance)) {
                const bool leaves = dot(faceNormal(scene, hit), toward) > 0;
                medium = leaves ? Medium{} : volume(surface), filling = leaves ? NONE : fills(scene, hit.instance,
                    hit.triangle);
            }
        }
        if (rgb_to_greyscale(transmitted) <= 0)
            return true;
    }
    transmitted = transmitted * passing(scene, medium, filling, from, toward, before, left, state, ray);
    return false;
}

// Medium the camera is in; filling: its material's key if varying, else NONE
__device__ __forceinline__ Medium cameraMedium(const Scene& scene, float3 direction, float distance, unsigned& filling) {
    const Hit held = scene.settings.medium == NONE ? Hit{NONE} : owned(scene, scene.settings.medium);
    const Medium medium = held.triangle == NONE ? Medium{} : volume(shade(scene, held.instance, held.triangle, 0, 0,
        cornerNormals(scene.normals, scene.instances[held.instance], held.triangle)[0], direction,
        Ray{true, false, LOBE_NONE, 0.0f, distance}));
    filling = held.triangle == NONE ? NONE : fills(scene, held.instance, held.triangle);
    return medium;
}

// Light sampling: a triangle picked by the light BVH, a uniform point on it
// => transmitted * emission / PDF, PDF in solid angle, transmitted through the media between
// Off a surface the shadow ray starts at origin
__device__ __noinline__ float3 sampleLight(const Scene& scene, float3 origin, float3 normal, float3 face,
    const Medium* sides, uint2 fillings, unsigned state, float3& direction, float& density, Ray ray,
    bool onSurface = true, unsigned self = NONE) {
    direction = make_float3(0, 0, 0), density = 0;
    // Down the light tree by the children's importance, pick rescaled (pbrt-v4 BVHLightSampler::Sample)
    float pick = random(state), probability = 1;
    unsigned node = 0;
    while (!scene.lights[node].leaf) {
        const unsigned child = pickChild(scene.lights[node + 1], scene.lights[scene.lights[node].child], origin, normal,
            &pick, &probability);
        if (child > 1)
            return make_float3(0, 0, 0);
        node = child ? scene.lights[node].child : node + 1;
    }
    if (node == 0 && !(importance(scene.lights[0], origin, normal) > 0))
        return make_float3(0, 0, 0);
    const unsigned light = scene.lights[node].child, instance = scene.lights[node].instance;
    const Corners corner = corners(scene.vertices, scene.instances[instance], light);
    const float3 la = corner[0], lb = corner[1], lc = corner[2];
    const float3 lightNormal = cross(lb - la, lc - la);
    const float side = sqrtf(random(state));
    const float along = random(state);
    const float3 toLight = la * (1 - side) + lb * (side * (1 - along)) + lc * (side * along) - origin;
    if (dot(normal, normal) > 0 && !(dot(normal, toLight) > 0 && dot(face, toLight) > 0))
        return make_float3(0, 0, 0);
    // Visibility along the segment from origin to the sampled point, past self, a hair vertex's own segment
    const float3 toward = normalize(toLight);
    const float left = shadowLength(toLight);
    direction = toward;
    float3 transmitted;
    if (occluded(scene, origin, toward, left, sides[dot(face, toLight) > 0], dot(face, toLight) > 0 ? fillings.y
        : fillings.x, state, ray, transmitted, self,
        scene.materials[key(scene, instance, light)].opaque & 4 ? 0 : SHADOWS)) // A light casting none: past all
        return make_float3(0, 0, 0);
    return transmitted * shade(scene, instance, light, side * (1 - along), side * along, lightNormal, direction,
        Ray{false, false, LOBE_NONE, ray.depth + 1, length(toLight)}, 0, true).emissive
        / (density = solidAngle(probability, lightNormal, toLight));
}

// PDF = solidAngle(probability), probability the product of child shares down the trail
// (pbrt-v4 BVHLightSampler::PMF)
__device__ float lightPdf(const Scene& scene, float3 origin, float3 normal, unsigned instance, unsigned triangle,
    float3 point) {
    if (STRAND(scene, instance)) return 0; // Strands, which no light sampling picks
    float probability = 1;
    unsigned node = 0;
    unsigned long long trail = scene.trails[key(scene, instance, triangle)];
    for (; !scene.lights[node].leaf; trail >>= 1) {
        probability *= childShare(scene.lights[node + 1], scene.lights[scene.lights[node].child], origin, normal,
            trail & 1);
        node = trail & 1 ? scene.lights[node].child : node + 1;
    }
    const Corners vertices = corners(scene.vertices, scene.instances[instance], triangle);
    return scene.lights[node].child == triangle && scene.lights[node].instance == instance
        && importance(scene.lights[node], origin, normal) > 0
        && (dot(normal, normal) == 0 || dot(normal, point - origin) > 0) ? solidAngle(probability,
        cross(vertices[1] - vertices[0], vertices[2] - vertices[0]), point - origin) : 0;
}

// A generated path's contribution: resampled into sel under ReSTIR, otherwise summed
__device__ void resample(const Scene& scene, Selection& sel, const Reservoir& candidate, float3 weight) {
    if (scene.settings.restir) return offer(&sel, candidate, weight);
    const float grey = rgb_to_greyscale(weight);
    if (grey > 0.0f && grey < 3.00000000549775576e+38f) sel.color = sel.color + weight;
}

// Baked hair: its level's sums and their search, a slice's f cos and PDF, connected and sampled
__device__ float4 operator+(float4 a, float4 b) { return make_float4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
__device__ float4 operator-(float4 a, float4 b) { return make_float4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
__device__ float4 operator*(float4 a, float4 b) { return make_float4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
__device__ float at(float4 v, unsigned p) { return (&v.x)[p]; }
__device__ float4 hairSums(const Scene& scene, const float4* record, unsigned image, float x, float y) {
    return tex2DLod<float4>(scene.images[2 * unsigned(record[0].w) + 2 * image + 1],
        x / (image ? record[1].z + 2 : record[1].y + 1), y / (image ? 16 * record[1].x : record[1].x), 0);
}
__device__ unsigned hairSearch(const Scene& scene, const float4* record, unsigned image, float y, unsigned p, float q,
    unsigned count) {
    unsigned low = 0, high = count - 1;
    while (low < high) {
        const unsigned middle = (low + high + 1) / 2;
        if (at(hairSums(scene, record, image, middle + 0.5f, y), p) <= q) low = middle; else high = middle - 1;
    }
    return low;
}
__constant__ float HAIR_WIDTHS[4] = {1, 0.5f, 2, 2};
__constant__ float HAIR_TILTS[4] = {-2, 1, 4, 0};
// Rows of lobe p's poles for the viewer at in_angle
__device__ float2 hairPoles(const float4* record, unsigned p, float w, float a, float in_angle) {
    const float nt = record[1].y, tilt = in_angle + HAIR_TILTS[p] * record[0].z;
    return make_float2(fminf(fmaxf((asinhf((-PI / 2 - tilt) / w) / a + 1) * nt / 2, 0), nt),
        fminf(fmaxf((asinhf((PI / 2 - tilt) / w) / a + 1) * nt / 2, 0), nt));
}
__device__ float3 hairSlice(const Scene& scene, const float4* record, float o, const float* y, float x, float3 u,
    float3 tint, bool binned, float& density, float in_angle) { // Lobe R's tinted, an artistic extension: a
    // tint <= 1 adds nothing
    const float nt = record[1].y, np = record[1].z, c = binned ? floorf(x) : x - 0.5f - np * floorf((x - 0.5f) / np);
    float4 n[3], total = make_float4(0, 0, 0, 0), all = total;
    for (unsigned k = 0; k < 3; ++k) {
        const float level = o * 16 + __saturatef((&u.x)[k]) * 15 + 0.5f;
        n[k] = hairSums(scene, record, 1, c + 1.5f, level) - hairSums(scene, record, 1, c + 0.5f, level);
        if (binned) total = total + hairSums(scene, record, 1, np + 0.5f, level);
    }
    if (binned) all = record[2] * hairSums(scene, record, 0, nt + 0.5f, o + 0.5f);
    float3 f = make_float3(0, 0, 0);
    density = 0;
    for (unsigned p = 0; p < 4; ++p) {
        const float w = record[0].x * (p == 0 ? record[0].y : 1) * HAIR_WIDTHS[p], a = asinhf(PI / w);
        const float r = binned ? floorf(y[p]) : fminf(fmaxf(y[p] - 0.5f, 0), nt - 1), m = y[p] >= 0 && y[p] < nt
            ? at(record[2] * (hairSums(scene, record, 0, r + 1.5f, o + 0.5f) - hairSums(scene, record, 0, r + 0.5f,
            o + 0.5f)), p) / (w * coshf((2 * y[p] / nt - 1) * a) * a * 2 / nt) * np / (2 * PI) : 0;
        const float2 pole = hairPoles(record, p, w, a, in_angle); // The lobe whole between the poles
        const float scale = at(hairSums(scene, record, 0, nt + 0.5f, o + 0.5f), p) / fmaxf(at(hairSums(scene, record,
            0, pole.y + 0.5f, o + 0.5f) - hairSums(scene, record, 0, pole.x + 0.5f, o + 0.5f), p), 1e-30f);
        f = f + m * scale * make_float3(at(n[0], p), at(n[1], p), at(n[2], p)) * (p == 0 ? tint : make_float3(1, 1, 1));
        density += m * scale * (at(n[0], p) + at(n[1], p) + at(n[2], p)) / fmaxf(all.x * total.x + all.y * total.y
            + all.z * total.z + all.w * total.w, 1e-30f);
    }
    return f;
}
__device__ SampleBSDF connectHair(const Scene& scene, const Surface& surface, float3 in_dir, float3 out_dir) {
    const float3 t = normalize(surface.hair);
    const float4* record = scene.hairs + 3 * (unsigned(length(surface.hair) + 0.5f) - 1);
    const float no = record[1].x, s = fminf(fmaxf((asinf(fminf(fmaxf(-dot(in_dir, t), -1.0f), 1.0f)) / PI + 0.5f)
        * (no - 1), 0), no - 1); // Its slices even in the viewer's angle from pole to pole
    const float o = fminf(floorf(s), no - 2);
    float y[4];
    for (unsigned p = 0; p < 4; ++p)
        y[p] = hairRow(in_dir, t, out_dir, p, record[0].x * (p == 0 ? record[0].y : 1), record[0].z, record[1].y);
    const float x = hairColumn(in_dir, t, out_dir, record[1].z);
    const float cosine = fmaxf(length(cross(out_dir, t)), BIAS); // cos theta, off 0 along the fiber by BIAS
    const float3 tint = used(SPECULAR) ? surface.tint : make_float3(1, 1, 1); // The Specular Tint, R's
    float near, far, unused, in_angle = asinf(fminf(fmaxf(dot(in_dir, t), -1.0f), 1.0f));
    const float3 f = hairSlice(scene, record, o, y, x, surface.albedo, tint, false, unused, in_angle) * (1 - (s - o))
        + hairSlice(scene, record, o + 1, y, x, surface.albedo, tint, false, unused, in_angle) * (s - o);
    hairSlice(scene, record, o, y, x, surface.albedo, tint, true, near, in_angle), hairSlice(scene, record, o + 1, y, x,
        surface.albedo, tint, true, far, in_angle);
    const float density = near * (1 - (s - o)) + far * (s - o);
    return SampleBSDF{out_dir, density > 0 ? f / density : make_float3(0, 0, 0), 0, false, dot(out_dir, -in_dir)
        > dot(out_dir, t) * dot(-in_dir, t) ? LOBE_REFLECT : LOBE_REFRACT, density / cosine};
}
__device__ SampleBSDF sampleHair(const Scene& scene, const Surface& surface, float3 in_dir, unsigned state) {
    const float3 t = normalize(surface.hair);
    const float4* record = scene.hairs + 3 * (unsigned(length(surface.hair) + 0.5f) - 1);
    const float no = record[1].x, nt = record[1].y, np = record[1].z;
    const float s = fminf(fmaxf((asinf(fminf(fmaxf(-dot(in_dir, t), -1.0f), 1.0f)) / PI + 0.5f) * (no - 1), 0), no - 1);
    Random r = pcg(state);
    const float o = fminf(floorf(s), no - 2) + float(r.value < s - fminf(floorf(s), no - 2));
    const float4 all = record[2] * hairSums(scene, record, 0, nt + 0.5f, o + 0.5f);
    float4 n[3], mass = make_float4(0, 0, 0, 0);
    for (unsigned k = 0; k < 3; ++k)
        mass = mass + (n[k] = all * hairSums(scene, record, 1, np + 0.5f, o * 16 + __saturatef((&surface.albedo.x)[k])
            * 15 + 0.5f));
    float q = (r = pcg(r.state)).value * (mass.x + mass.y + mass.z + mass.w);
    unsigned p = 0, k = 0;
    for (; p < 3 && q >= at(mass, p); ++p) q -= at(mass, p);
    for (q = (r = pcg(r.state)).value * at(mass, p); k < 2 && q >= at(n[k], p); ++k) q -= at(n[k], p);
    // Its row between the poles, by the sums' linear inverse there: no draw crosses a pole
    const float w = record[0].x * (p == 0 ? record[0].y : 1) * HAIR_WIDTHS[p];
    const float2 pole = hairPoles(record, p, w, asinhf(PI / w), asinf(fminf(fmaxf(dot(in_dir, t), -1.0f), 1.0f)));
    const float low = at(hairSums(scene, record, 0, pole.x + 0.5f, o + 0.5f), p), row_q = low + (r = pcg(r.state)).value
        * (at(hairSums(scene, record, 0, pole.y + 0.5f, o + 0.5f), p) - low);
    const unsigned row = hairSearch(scene, record, 0, o + 0.5f, p, row_q, nt);
    const float s0 = at(hairSums(scene, record, 0, row + 0.5f, o + 0.5f), p);
    float y = row + (row_q - s0) / fmaxf(at(hairSums(scene, record, 0, row + 1.5f, o + 0.5f), p) - s0, 1e-30f);
    r = pcg(r.state);
    r = pcg(r.state);
    float x = hairSearch(scene, record, 1, o * 16 + __saturatef((&surface.albedo.x)[k]) * 15 + 0.5f, p, r.value
        * at(n[k], p) / at(all, p), np);
    x += (r = pcg(r.state)).value;
    SampleBSDF sampled = connectHair(scene, surface, in_dir, hairDirection(in_dir, t, p, y, x, record[0].x
        * (p == 0 ? record[0].y : 1), record[0].z, nt, np));
    sampled.random_state = r.state;
    return sampled;
}

// A lobe toward a direction given to it, as sampleBSDF returns it where it draws that direction: by the pair's own half
// vector, a diffuse one's as sampled
__device__ SampleBSDF lobeBSDF(float3 in_dir, float3 out_dir, float3 n, const BSDFMaterial& material, float eta_i,
    float eta_o, unsigned lobe, unsigned random_state) {
    const float3 v = -in_dir, n_i = dot(n, v) < 0 ? -n : n;
    const float alpha = material.roughness * material.roughness, along = dot(n_i, out_dir), facing = fabsf(dot(n, v));
    const AnisotropicFrame frame = anisotropicFrame(material, n_i);
    const SheenProfile sheen = sheenProfile(v, n_i, material);
    const float3 h = lobe == LOBE_REFRACT ? refractedHalf(in_dir, out_dir, n, eta_i, eta_o)
        : lobe == LOBE_DIFFUSE ? sampledHalf(in_dir, n, material, random_state, frame) : reflectedHalf(in_dir, out_dir);
    BSDFLobes lobes = bsdfLobes(in_dir, v, n_i, h, material, eta_i, eta_o, frame, sheen);
    lobes.translucent_share = translucentShare(material);
    SampleBSDF sampled = {};
    sampled.unit_direction = out_dir, sampled.random_state = random_state;
    sampled.refracted = lobe == LOBE_REFRACT, sampled.lobe = lobe;
    if (lobe == LOBE_DIFFUSE) {
        sampled.pdf = diffusePDF(along, 0.0f, facing, alpha, lobes, eta_i, eta_o);
        sampled.throughput = diffuseBSDF(out_dir, n_i, alpha, material, lobes);
    } else if (lobe == LOBE_REFRACT) {
        sampled.pdf = refractPDF(along, dot(out_dir, h), facing, alpha, lobes, eta_i, eta_o);
        sampled.throughput = refractBSDF(out_dir, n_i, alpha, material, lobes);
    } else if (lobe == 4u) { // LOBE_SHEEN_VELVET
        sampled.pdf = sheenVelvetPDF(along, 0.0f, facing, alpha, lobes, eta_i, eta_o);
        sampled.throughput = sheenVelvetBSDF(out_dir, n_i, alpha, material, lobes);
    } else {
        sampled.pdf = reflectPDF(along, 0.0f, facing, alpha, lobes, eta_i, eta_o);
        sampled.throughput = reflectBSDF(out_dir, n_i, alpha, material, lobes);
    }
    // A direction the lobe can't draw carries nothing
    if (!(sampled.pdf > 0)) sampled.pdf = 0, sampled.throughput = make_float3(0, 0, 0);
    return sampled;
}

// Walk a path from dom: generating, every path of the tree resampled into sel with its reconnection
// vertex (Sec. 6.1); replaying, the hybrid shift of r into dom (Sec. 2.3), f(y) * |J| (Eq. 2), 0 outside its image
__device__ Shift walk(const Scene& scene, const Domain& dom, const Reservoir& r, bool replay, float scale,
    Selection& sel, float3& seen) {
    const Shift fail = Shift{make_float3(0.0f, 0.0f, 0.0f), 0.0f};
    const unsigned end = extractBits(r.path, PATH_END, 5u);
    const unsigned k = extractBits(r.path, PATH_K, 5u);
    const unsigned rc = extractBits(r.path, PATH_RC, 2u);
    const unsigned end_type = extractBits(r.path, PATH_TYPE, 3u);
    // Replaying stops sampling at x_k-1 for reconnections and at the path end otherwise
    const unsigned stop = rc == RC_NONE ? end + (end_type == END_ENV ? 1u : 0u) : k - 1u;
    float3 origin = dom.x1;
    float3 direction = normalize(dom.x1 - dom.x0);
    Hit hit = dom.hit;
    float distance = length(dom.x1 - dom.x0);
    // Ray cone (Akenine-Moller et al. 2019): width = dom.width + spread * distance
    // Omega = 1 / PDF ~= PI * theta^2 => spread += 2 * sqrt(1 / (PI * PDF)), at most PI; delta lobes keep it
    float spread = dom.spread, width = dom.width + spread * distance;
    float3 throughput = make_float3(1.0f, 1.0f, 1.0f);
    // Replaying the densities of the reconnection, generating the product of Russian roulette survival probabilities
    float density = 1.0f;
    bool direct_light_emission = true;
    // Where light was last sampled, against which normal, and the BSDF's density of the direction the ray left along
    float3 nee_origin = origin, nee_normal = direction;
    float nee_pdf = 0.0f;
    float threshold = 0.0f;
    float3 reconnection = origin;
    Vertex prev = Vertex{false, 0u, 0.0f, 0.0f};
    // Layer of the hit's material the ray meets, and whether it came there from another layer of the hit, between them
    unsigned layer = 0u;
    bool passed = false;
    // Template for generated paths reconnecting at the first vertex meeting both footprint criteria
    Reservoir chain = {};
    chain.seed = r.seed;
    float3 chain_throughput = make_float3(0.0f, 0.0f, 0.0f);
    // Medium the ray travels in, from the camera that of the volume it is in
    unsigned filling;
    Medium medium = cameraMedium(scene, direction, distance, filling);
    unsigned camera = stream(r.seed, STREAM_CAMERA);
    float3 approach = make_float3(-0.f, -0.f, -0.f); // Its emission on the way, added to the first hit's: -0 adds none
    throughput = passing(scene, medium, filling, dom.x0, direction, 0, distance, camera,
        Ray{true, false, LOBE_NONE, 0.0f, distance}, true, &approach);
    // Generating, whether the path survives Russian roulette and the bounce limit after vertex b
    const auto survives = [&](unsigned b) {
        const float survival_probability = survivalProbability(throughput, density);
        if (survival_probability < pcg(stream(r.seed, b + STREAM_RR)).value || b >= scene.settings.bounces) {
            return false;
        }
        density *= survival_probability;
        return true;
    };
    bool viewed = true;  // Seen straight from the camera, past refractions at an IOR of 1 alone, which bend no ray
    for (unsigned b = 0u; ; b++) {
        const float3 face = faceNormal(scene, hit);
        const Ray ray = {b == 0u, false, b ? prev.lobe : LOBE_NONE, float(b), distance, width};
        Surface surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, smoothNormal(scene, hit),
            direction, ray, layer);
        // Only the top layer emits, where the ray first meets it
        if (passed) surface.emissive = make_float3(0, 0, 0);
        // Rays pass straight through the uncovered share of surfaces, which keep their emission and medium
        if (pcg(stream(r.seed, b + STREAM_COVERAGE)).value >= surface.coverage)
            surface = Surface{surface.normal, make_float3(1, 1, 1), 0, 0, surface.emissive, 1, 1,
                make_float3(1, 1, 1), 1, 1, surface.absorption, surface.density, surface.scatter};
        // Surfaces transmitting nothing face the ray; a strand's or hair's fiber passes light, so no side of it
        // is wrong
        const bool hair = used(HAIR) && dot(surface.hair, surface.hair) > 0; // Its fiber along it, by its level
        const unsigned own = hair ? key(scene, hit) : NONE; // Its segment, which light samples and bounces leaving skip
        const bool strand = STRAND(scene, hit.instance) || hair;
        const float facing = facingSign(surface.transparency, face, direction);
        const float3 geometry_n = face * facing;
        surface.normal = surface.normal * facing;
        // The BSDF's material, absorbing the volume's transmittance over unit distance, its specular level applied
        const BSDFMaterial material = {surface.albedo, surface.emissive, surface.roughness, surface.metallic,
            surface.transparency, surface.ior, make_float3(expf(surface.density * (surface.absorption.x - 1)),
            expf(surface.density * (surface.absorption.y - 1)), expf(surface.density * (surface.absorption.z - 1))),
            used(SPECULAR) ? surface.tint : make_float3(1, 1, 1), used(SPECULAR) ? surface.level : 1,
            used(TRANSLUCENT) ? surface.translucent : make_float3(0, 0, 0),
            used(SHEEN) ? surface.sheen : make_float3(0, 0, 0), used(SHEEN) ? surface.sheen_roughness : 0.5f,
            used(ANISOTROPIC) ? surface.anisotropy : 0, used(ANISOTROPIC) ? surface.anisotropic_rotation : 0,
            used(ANISOTROPIC) ? surface.tangent : make_float3(0, 0, 0)};
        // Media behind and in front of geometry_n: a volume fills the back of its faces, the ray leaving it leaves any
        Medium sides[2] = {medium, medium};
        uint2 fillings = make_uint2(filling, filling);
        if (encloses(scene, surface, hit.instance)) {
            const bool back = dot(geometry_n, face) < 0, front = dot(geometry_n, face) > 0;
            sides[back] = volume(surface), (back ? fillings.y : fillings.x) = fills(scene, hit.instance, hit.triangle);
            if (dot(direction, face) > 0) sides[front] = Medium{}, (front ? fillings.y : fillings.x) = NONE;
        }
        // PDF_area = PDF_solid_angle * |cos_theta| / distance^2
        // => PDF_area / PDF_solid_angle = |dot(geometry_n, direction)| / distance^2
        const float geometry_density = fabsf(dot(geometry_n, direction)) / (distance * distance);
        if (b == 0u) {
            // Primary ray footprint (Eq. 5) of the camera's hit
            // Primary ray footprint (Eq. 5)
            threshold = 0.0025132741228718345f / geometry_density;
            seen = throughput * surface.emissive + approach;
        }
        // Ray footprint criterion for reconnecting from the previous vertex to this one (Eq. 5)
        // Ray footprint criterion for reconnecting from the previous vertex to this one (Eq. 5), never between layers
        const bool footprint = !passed && prev.rough && prev.pdf * geometry_density * threshold <= 1.0f;
        const float n_dot_v = dot(surface.normal, - direction);
        const bool is_entering = n_dot_v < 0.0f;
        // Incident side is air, outgoing side is material (entering)
        const float eta_i = is_entering ? surface.ior : 1.0f;
        // Incident side is material, outgoing side is air (exiting)
        const float eta_o = is_entering ? 1.0f : surface.ior;
        // Light is sampled at the top layer alone
        const bool nee = !passed && layer == 0u && neeDecision(material, n_dot_v, eta_i, eta_o);
        // Translucent, light sampled anywhere around
        const bool sided = used(TRANSLUCENT) && rgb_to_greyscale(surface.translucent) > 0;
        const float3 light_normal = surface.transparency > 0 && scene.materials[key(scene, hit)].layers == 1 || sided
            || strand
            ? make_float3(0, 0, 0) : surface.normal;
        // Emission met against light sampling at the vertex the ray left, light sampled here against sampling the BSDF,
        // which the last bounce skips (power heuristic)
        const float3 emitted = surface.emissive * (direct_light_emission || !(rgb_to_greyscale(surface.emissive) > 0.0f)
            ? 1.0f : powerHeuristic(nee_pdf, lightPdf(scene, nee_origin, nee_normal, hit.instance, hit.triangle,
                origin)));
        if (replay && rc == RC_SURFACE && b > k && b == end && end_type == END_EMIT) {
            return Shift{throughput * emitted / r.jac, density / r.jac};
        }
        // Each lobe competes with light sampling separately, except on the last bounce
        const auto lit = [&](float3 light_dir, float light) __attribute__((always_inline)) {
            if (hair) { // Hair's, weighed likewise
                const SampleBSDF l = connectHair(scene, surface, direction, light_dir);
                return l.throughput * l.pdf / (b < scene.settings.bounces ? 1 + l.pdf * l.pdf / (light * light) : 1);
            }
            // BSDF's lobes toward the light, each weighed against BSDF sampling but on the last bounce
            FixedArray<float3, 4> throughputs;
            FixedArray<float, 4> pdfs;
            const float3 f = BSDF(direction, light_dir, surface.normal, material, eta_i, eta_o,
                !(dot(geometry_n, -direction) * dot(geometry_n, light_dir) > 0), stream(r.seed, b), &throughputs, &pdfs);
            if (!(b < scene.settings.bounces)) return f;
            float3 weighted = make_float3(0, 0, 0);
            for (int i = 0; i < 4; i++) {
                if (!(pdfs[i] > 0)) continue;
                const float ratio = pdfs[i] / light;
                weighted = weighted + throughputs[i] * pdfs[i] / (light * (1 + ratio * ratio));
            }
            return weighted * light;
        };
        const bool chain_found = extractBits(chain.path, PATH_RC, 2u) == RC_SURFACE;
        // Reconnection at this vertex for paths ending here
        Reservoir here = chain;
        here.path = b << PATH_K | RC_SURFACE << PATH_RC | prev.lobe << PATH_LOBE_PREV;
        here.jac = prev.pdf * geometry_density;
        here.rc = hit;
        const bool arrived = replay && rc == RC_SURFACE && b == k;
        if (arrived) {
            // The stored path takes over at the reconnection vertex
            if (hit.triangle != r.rc.triangle || hit.instance != r.rc.instance || !footprint) {
                return fail;
            }
            throughput = throughput * geometry_density;
            density *= geometry_density;
            if (k == end && end_type == END_EMIT) {
                return Shift{throughput * emitted / r.jac, density / r.jac};
            }
            // Light sampling at the reconnection vertex replays its random numbers, as the light may have moved
            if (k == end && end_type == END_NEE) {
                float3 light_dir;
                float light;
                const float3 radiance = nee ? sampleLight(scene, origin, light_normal, geometry_n, sides, fillings,
                    stream(r.seed, b + STREAM_NEE), light_dir, light, ray, true, own)
                    : make_float3(0.0f, 0.0f, 0.0f);
                if (!(rgb_to_greyscale(radiance) > 0.0f)) {
                    return fail;
                }
                return Shift{throughput * lit(light_dir, light) * radiance / r.jac, density / r.jac};
            }
            if (nee != (extractBits(r.path, PATH_NEE, 1u) == 1u)) {
                return fail;
            }
        } else if (replay && b == stop && rc != RC_SURFACE && rc != RC_ENV) {
            if (rc == RC_LIGHT && nee && !footprint) {
                // Forced reconnection to the light vertex of next event estimation (Sec. 6.2.3), the point its replayed
                // random numbers pick again (unit Jacobian)
                float3 light_dir;
                float light;
                const float3 radiance = sampleLight(scene, origin, light_normal, geometry_n, sides, fillings,
                    stream(r.seed, b + STREAM_NEE), light_dir, light, ray, true, own);
                return rgb_to_greyscale(radiance) > 0.0f
                    ? Shift{throughput * lit(light_dir, light) * radiance, 1.0f} : fail;
            }
            // Emission seen right after a vertex, against its next event estimation
            if (rc == RC_NONE && end_type == END_EMIT && !footprint) {
                return Shift{throughput * emitted, 1.0f};
            }
            return fail;
        } else if (!replay) {
            // Emission seen directly carries no randomness to resample, shading adds it
            if (b > 0u) {
                const Reservoir candidate = !chain_found && footprint ? here : chain;
                resample(scene, sel, withEnd(candidate, END_EMIT, b, throughput * emitted),
                    throughput * emitted * scale / density);
            }
            if (nee) {
                float3 light_dir;
                float light;
                const float3 radiance = sampleLight(scene, origin, light_normal, geometry_n, sides, fillings,
                    stream(r.seed, b + STREAM_NEE), light_dir, light, ray, true, own);
                const float3 f = rgb_to_greyscale(radiance) > 0.0f
                    ? throughput * lit(light_dir, light) * radiance : fail.f;
                Reservoir candidate = chain;
                if (chain_found) {
                    candidate.radiance = safeDivide(f, chain_throughput);
                } else if (footprint) {
                    candidate = here;
                    candidate.path |= 1u << PATH_NEE;
                    candidate.dir = light_dir;
                    candidate.radiance = radiance;
                } else {
                    // Forced reconnection to the light vertex (Sec. 6.2.3)
                    candidate.path = (b + 1u) << PATH_K | RC_LIGHT << PATH_RC;
                }
                resample(scene, sel, withEnd(candidate, END_NEE, b, f), f * scale / density);
            }
        }
        // Replaying, x_k-1 connects to the reconnection vertex and x_k leaves along the stored direction with the stored lobes
        const bool connect = replay && b == stop;
        unsigned lobe_index = extractBits(r.path, arrived ? PATH_LOBE : PATH_LOBE_PREV, 2u);
        float3 dir = r.dir;
        // Sample leaving this vertex
        SampleBSDF lobe = SampleBSDF{};
        if (connect) {
            if (rc == RC_SURFACE) {
                reconnection = hitPosition(scene, scene.vertices, r.rc);
                dir = normalize(reconnection - origin);
            }
            // Directions on the wrong side of the face, which the path tracer samples again or mirrors, have no density
            // A translucent diffuse lobe past the shading normal refracts
            const bool across = dot(surface.normal, dir) * dot(surface.normal, -direction) < 0;
            if (!strand && wrongSide(direction, lobe_index == LOBE_REFRACT || (sided & (lobe_index == LOBE_DIFFUSE)
                & across), dir, geometry_n)) {
                return fail;
            }
        } else if (!arrived) {
            SampleBSDF bsdf_sampled = hair ? sampleHair(scene, surface, direction, stream(r.seed, b))
                : sampleBSDF(direction, surface.normal, material, eta_i, eta_o, stream(r.seed, b), make_float2(0, 0));
            // Wrong-sided directions: sampled again against the face normal when transmitting, else mirrored across it
            const bool wrong = !strand && wrongSide(direction, bsdf_sampled.refracted, bsdf_sampled.unit_direction,
                geometry_n);
            const bool fallback = wrong && surface.transparency > 0;
            if (fallback) {
                const SampleBSDF geometry_bsdf_sampled = sampleBSDF(bsdf_sampled.unit_direction, geometry_n, material,
                    eta_i, eta_o, bsdf_sampled.random_state, make_float2(0, 0));
                bsdf_sampled.unit_direction = geometry_bsdf_sampled.unit_direction;
                bsdf_sampled.throughput = geometry_bsdf_sampled.throughput;
            }
            lobe_index = bsdf_sampled.lobe;
            dir = bsdf_sampled.unit_direction;
            if (wrong && !fallback) dir = dir - 2 * dot(dir, geometry_n) * geometry_n;
            lobe = bsdf_sampled;
            if (hair && !(lobe.pdf > 0)) return fail; // Hair's row past the pole: no direction
            if (wrong) lobe.pdf = 0;
        }
        // Connections evaluate the given direction
        if (connect || arrived) {
            lobe = hair ? connectHair(scene, surface, direction, dir)
                : lobeBSDF(direction, dir, surface.normal, material, eta_i, eta_o, lobe_index, stream(r.seed, b));
        }
        // Delta lobes and wrong-sided directions, of unknown density, have no competing light sample; straight
        // transmission keeps the preceding vertex's weights, but not hair's, whose directions its density weighs.
        const bool delta = !hair && lobe_index != LOBE_DIFFUSE
            && (surface.roughness == 0.0f || (lobe_index == LOBE_REFRACT && eta_i == eta_o));
        const bool weighs = nee && !delta && lobe.pdf > 0;
        direct_light_emission = !weighs
            && (hair || direct_light_emission || lobe_index != LOBE_REFRACT || surface.ior != 1);
        if (weighs) {
            nee_origin = origin, nee_normal = light_normal;
            nee_pdf = lobe.pdf;
        }
        // Eq. 5 from this vertex along the sampled lobe
        // Inverse ray footprint criterion for the density of the direction leaving this vertex (Eq. 5)
        const bool inverse_footprint = lobe.pdf > 0.0f && ((lobe_index == LOBE_DIFFUSE) || lobe.pdf * prev.cos / (distance * distance) * threshold <= 1.0f);
        // Whether a sampled lobe is rough enough to reconnect through (Sec. 4.2)
        const bool rough = lobe.pdf > 0.0f && ((lobe_index == LOBE_DIFFUSE) || surface.roughness >= 0.2f);
        if (arrived) {
            if (!inverse_footprint) {
                return fail;
            }
            if (end_type != END_EMIT) {
                return Shift{throughput * (lobe.throughput * lobe.pdf) * r.radiance / r.jac, density * lobe.pdf / r.jac};
            }
            // Emission's MIS weight depends on the reconnected BSDF; replay its suffix instead of caching that weight.
            throughput = throughput * lobe.pdf;
            density *= lobe.pdf;
        }
        // Refracting into the hit from outside or reflecting between its layers, the ray meets the other layer there
        const bool passes = scene.materials[key(scene, hit)].layers > 1u && (lobe_index == LOBE_REFRACT) != passed;
        // A replayed path meeting the criteria before x_k is not in the image of the shift, nor one connecting there
        if ((replay && b <= stop && footprint && inverse_footprint) || (connect && (!rough || passes))) {
            return fail;
        }
        if (connect) {
            throughput = throughput * (lobe.throughput * lobe.pdf);
            density = lobe.pdf;
        } else {
            throughput = throughput * make_float3(fmaxf(lobe.throughput.x, 0.0f), fmaxf(lobe.throughput.y, 0.0f),
                fmaxf(lobe.throughput.z, 0.0f));
        }
        if (!replay && scene.settings.restir && !chain_found && footprint && inverse_footprint) {
            chain = here;
            chain.path |= lobe_index << PATH_LOBE | (nee ? 1u : 0u) << PATH_NEE;
            chain.jac *= lobe.pdf;
            chain.dir = dir;
            chain_throughput = throughput;
        }
        prev = Vertex{rough, lobe_index, lobe.pdf, fabsf(dot(geometry_n, dir))};
        spread += delta ? 0 : fminf(2 * sqrtf(1 / (PI * lobe.pdf)), PI);
        viewed = viewed && !hair && lobe_index == LOBE_REFRACT && eta_i == eta_o;
        // Off the side it leaves through, or right from where it passes straight through
        const unsigned through = hair ? own : lobe_index == LOBE_REFRACT && surface.ior == 1 && distance >= 1e-4f
            ? key(scene, hit) : NONE;
        direction = dir;
        if (!passes)
            medium = sides[dot(direction, geometry_n) > 0], filling = dot(direction, geometry_n) > 0 ? fillings.y
                : fillings.x;
        if (!replay && !survives(b)) {
            break;
        }
        // Passing, the next vertex is the same hit in the other layer, reached without distance
        passed = passes;
        layer = passes ? layer ^ 1u : 0u;
        if (passes) {
            distance = 0.0f;
            continue;
        }
        // Only occluders in front of the reconnection vertex matter
        const bool reconnecting = replay && b == stop && rc == RC_SURFACE;
        const float far = reconnecting ? length(reconnection - origin) * 1.001f : 1e16f;
        hit = traverse(scene, origin, direction, far, distance, through, hair ? 0 : 1e-4f); // Hair's from its vertex
        // Reaching the reconnection vertex, it is shaded exactly where the stored path has it
        if (reconnecting && hit.triangle == r.rc.triangle && hit.instance == r.rc.instance) {
            hit.uv = r.rc.uv;
            distance = length(reconnection - origin);
        }
        // Past hidden surfaces layer by layer wherever the camera sees straight
        for (bool first = true; viewed && hit.triangle != NONE && scene.materials[key(scene, hit)].hidden != 0;
            first = false) {
            if (first) distance = __uint_as_float(__float_as_uint(distance) - 1);
            hit = nextLayer(scene, origin, direction, 1e16f, distance, first ? NONE : key(scene, hit));
        }
        // The connection to the environment direction has to escape the scene
        if (replay && b == stop && rc == RC_ENV && hit.triangle != NONE) {
            return fail;
        }
        // Free flight by the mean scattering coefficient, scattering isotropically, p = 1 / (4 * PI)
        // along = -ln(1 - u) / sigma, PDF(along) = sigma * exp(-sigma * along), T(along) = exp(-extinction * along)
        // => throughput *= scatter * T(along) / PDF(along) = scatter * exp((sigma - extinction) * along) / sigma
        const bool varying = used(MEDIUM) && filling != NONE;  // Tracked under its majorant, point by point
        const float sigma = varying ? fabsf(scene.instances[owner(scene, filling)].majorant)
            : (medium.scatter.x + medium.scatter.y + medium.scatter.z) / 3;
        if (reconnecting && sigma > 0) {
            return fail;
        }
        prev.rough = prev.rough && !(sigma > 0);
        unsigned tracking = stream(r.seed, b + STREAM_MEDIUM);
        // Of a varying medium's tentative collisions passed, and what it emits along the ray to the next
        float3 weight = make_float3(1, 1, 1), glowed = make_float3(0, 0, 0);
        const auto glow = [&]() {
            if (varying && !replay) seen = seen + throughput * glowed / density;
            glowed = make_float3(0, 0, 0);
        };
        for (float along; hit.triangle != NONE && (along = varying ? track(scene, medium, filling, origin, direction,
            distance, tracking, weight, glowed, Ray{false, false, prev.lobe, float(b), distance})
            : -logf(1 - pcg(stream(r.seed, b + STREAM_MEDIUM)).value) / sigma) < distance;) {
            glow();
            b++;
            viewed = false;  // Scattered: no longer seen straight from the camera
            origin = origin + direction * along;
            width += spread * along, spread += PI;
            throughput = varying ? throughput * weight : throughput * medium.scatter
                * exponential((make_float3(1, 1, 1) * sigma - medium.extinction) * along) / sigma;
            tracking = stream(r.seed, b + STREAM_MEDIUM), weight = make_float3(1, 1, 1);
            const Medium around[2] = {medium, medium};
            float3 light_dir;
            float light;
            // Light sampled in a varying medium shifts to no other pixel
            const bool sampled = !replay || b == stop && !varying;
            const float3 f = sampled ? throughput * sampleLight(scene, origin, make_float3(0, 0, 0),
                direction, around, make_uint2(filling, filling), stream(r.seed, b + STREAM_NEE), light_dir, light,
                {false, false, prev.lobe, float(b), along}, false)
                * (INV_PI / 4 * powerHeuristic(light, b < scene.settings.bounces ? INV_PI / 4 : 0)) : fail.f;
            if (replay && b == stop) {
                return rc == RC_LIGHT && rgb_to_greyscale(f) > 0.0f ? Shift{f, 1.0f} : fail;
            }
            if (!replay) {
                Reservoir candidate = chain;
                if (extractBits(chain.path, PATH_RC, 2u) == RC_SURFACE) {
                    candidate.radiance = safeDivide(f, chain_throughput);
                } else {
                    candidate.path = (b + 1u) << PATH_K | RC_LIGHT << PATH_RC;
                }
                resample(scene, sel, withEnd(candidate, END_NEE, b, f), f * scale / density);
                if (!survives(b)) {
                    return fail;
                }
            }
            direct_light_emission = false;
            nee_origin = origin, nee_normal = make_float3(0, 0, 0), nee_pdf = INV_PI / 4;
            unsigned state = stream(r.seed, b);
            const float z = 1 - 2 * random(state), angle = 2 * PI * random(state);
            direction = make_float3(sine(z) * cosf(angle), sine(z) * sinf(angle), z);
            prev = Vertex{false, LOBE_DIFFUSE, INV_PI / 4, 1.0f};
            hit = traverse(scene, origin, direction, 1e16f, distance, NONE, 0);
        }
        if (hit.triangle == NONE) {
            const float3 f = throughput * environment(scene, direction, Ray{false, false, prev.lobe, float(b + 2u), 0});
            if (replay) {
                if (b == stop && rc == RC_ENV) {
                    return Shift{f / r.jac, density / r.jac};
                }
                if (rc == RC_NONE && end_type == END_ENV && b == end && !prev.rough) {
                    return Shift{f, 1.0f};
                }
                return fail;
            }
            Reservoir candidate = chain;
            if (extractBits(chain.path, PATH_RC, 2u) == RC_SURFACE) {
                candidate.radiance = safeDivide(f, chain_throughput);
            } else if (prev.rough) {
                // Reconnection to the environment direction, guarded by the roughness threshold only (Sec. 4.2)
                candidate.path = (b + 1u) << PATH_K | RC_ENV << PATH_RC | prev.lobe << PATH_LOBE_PREV;
                candidate.jac = prev.pdf;
                candidate.dir = direction;
            }
            resample(scene, sel, withEnd(candidate, END_ENV, b, f), f * scale / density);
            break;
        }
        // Unscattered: T(distance) / P(along > distance) = exp((sigma - extinction) * distance)
        glow();
        throughput = varying ? throughput * weight
            : throughput * exponential((make_float3(1, 1, 1) * sigma - medium.extinction) * distance);
        origin = origin + direction * distance;
        width += spread * distance;
    }
    return fail;
}
// The walk as direct callables the passes call, one per replay; their records hold the scene the hooks
// read: the first pass's, the pass's; then the shift's, the pass's and the anchor's
#define WALK_CALLABLE(name, replay) extern "C" __device__ Shift name(const Domain* dom, const Reservoir* r, \
    float scale, Selection* sel) { \
    return walk_hook(FKDomain{dom->x0, dom->x1, {dom->hit.uv, dom->hit.instance, dom->hit.triangle, 0, \
        length(dom->x1 - dom->x0)}, dom->width, dom->spread}, *r, replay, scale, sel); \
}
WALK_CALLABLE(__direct_callable__first, false)
WALK_CALLABLE(__direct_callable__walk, true)
#define WALK(scene, dom, r, replay, scale, sel) optixDirectCall<Shift>( \
    !(replay) ? 0 : &(scene) == (const Scene*)optixGetSbtDataPointer() ? 1 : 2, &(dom), &(r), scale, &(sel))

// The sample of r shifted into the pixel the camera sees, zero if its primary ray misses there
__device__ Shift shift(const Scene& scene, const Camera& camera, int pixel, uint3 size, const Reservoir& r) {
    Selection sel;
    if (r.w <= 0.0f) {
        return Shift{make_float3(0.0f, 0.0f, 0.0f), 0.0f};
    }
    const Domain dom = pixelDomain(scene, camera, pixel, size, r.seed);
    if (dom.hit.triangle == NONE) {
        return Shift{make_float3(0.0f, 0.0f, 0.0f), 0.0f};
    }
    return WALK(scene, dom, r, true, 0.0f, sel);
}

// Pixel coordinates a camera sees a position at
__device__ float2 project(const Camera& camera, float3 position, uint3 size) {
    const float3 d = position - camera.origin;
    if (camera.lens.ortho)
        return make_float2((1 + dot(d - camera.z, camera.x) / dot(camera.x, camera.x)) * 0.5f * size.x,
            (1 - dot(d - camera.z, camera.y) / dot(camera.y, camera.y)) * 0.5f * size.y);
    // d = (x * u + y * v + z) * s, det = dot(cross(x, y), z)
    // depth = dot(cross(x, y), d) = s * det, dot(cross(d, y), z) = u * s * det, dot(cross(x, d), z) = v * s * det
    // => u = dot(cross(d, y), z) / depth, v = dot(cross(x, d), z) / depth
    const float depth = dot(cross(camera.x, camera.y), d);
    return make_float2((1 + dot(cross(d, camera.y), camera.z) / depth) * 0.5f * size.x,
        (1 - dot(cross(camera.x, d), camera.z) / depth) * 0.5f * size.y);
}

// Index of the pixel at q if the previous frame left it a sample, -1 otherwise
__device__ int previousValid(const Scene& scene, float2 q, uint3 size) {
    const int x = int(floorf(q.x));
    const int y = int(floorf(q.y));
    const bool valid = x >= 0 && y >= 0 && x < int(size.x) && y < int(size.y)
        && scene.previous[y * size.x + x].c > 0.0f;
    return valid ? y * int(size.x) + x : -1;
}

// Backprojection of the camera motion, or the dual motion vector of the surface previously seen there (Sec. 6.4)
__device__ int temporalNeighbor(const Scene& scene, uint3 p, uint3 size, const Domain& dom) {
    const float2 q = project(scene.previousCamera, dom.x1, size);
    const int index = previousValid(scene, q, size);
    if (index < 0) {
        return -1;
    }
    const Domain previous = pixelDomain(scene, scene.previousCamera, index, size, scene.previous[index].seed);
    if (previous.hit.instance == dom.hit.instance
        && length(previous.x1 - dom.x1) <= length(dom.x1 - dom.x0) * 8.0f / size.x) {
        return index;
    }
    const float2 moved = project(scene.camera, previous.x1, size);
    return previousValid(scene, make_float2(p.x + floorf(q.x) + 1.0f - moved.x, p.y + floorf(q.y) + 1.0f - moved.y),
        size);
}

// Index of the partner of p in reuse texture t, randomly flipped, transposed and offset every frame (Sec. 3.2),
// -1 off the image
__device__ int partner(const Scene& scene, uint3 p, uint3 size, unsigned t) {
    const int sizes[] = {PAIRING_SIZES[0], PAIRING_SIZES[1], PAIRING_SIZES[2]};
    const int texture = sizes[t];
    const unsigned random = hash(scene.frame * 3u + t);
    const int flip_x = (random & 1u) != 0u ? -1 : 1;
    const int flip_y = (random & 2u) != 0u ? -1 : 1;
    const bool transpose = (random & 4u) != 0u;
    const int x = ((int(transpose ? p.y : p.x) * flip_x + int((random >> 8u) & 255u)) % texture + texture) % texture;
    const int y = ((int(transpose ? p.x : p.y) * flip_y + int((random >> 16u) & 255u)) % texture + texture) % texture;
    const char2 delta = scene.pairing[t][y * texture + x];
    const int qx = int(p.x) + (transpose ? delta.y * flip_y : delta.x * flip_x);
    const int qy = int(p.y) + (transpose ? delta.x * flip_x : delta.y * flip_y);
    const bool valid = qx >= 0 && qy >= 0 && qx < int(size.x) && qy < int(size.y);
    return valid ? qy * int(size.x) + qx : -1;
}

// A texel of the bake the frame numbers, its top bit the pass: the albedo the program's surface takes there
// Tiles of 16 x 16 texels over a triangle's UVs: owned by one triangle in the first pass, padding baked
// texels in the second
extern "C" __global__ void __raygen__bake() {
    const uint3 p = optixGetLaunchIndex();
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const unsigned program = scene.frame & ~(1u << 31);
    const Op &tiles = scene.ops[program - 2], &bake = scene.ops[program - 1];
    ushort4* const texels = (ushort4*)(scene.texels + bake.texel);
    if (!tiles.width) { // Over UV space, without tiles: each texel at the UV it stands for
        if (p.x >= bake.width || p.y >= (bake.height & 0xFFFFFF)) return;
        Point point = {};
        point.u = (p.x + 0.5f) / bake.width, point.v = (p.y + 0.5f) / (bake.height & 0xFFFFFF);
        const float3 z = make_float3(0, 0, 1), c = shade(scene, program, z, SlangMatrix<float, 3, 3>{}, point, z,
            false, {false, false, LOBE_NONE, 0, 0}, Info{}).albedo;
        texels[p.y * bake.width + p.x] = make_ushort4(__half_as_ushort(__float2half_rn(c.x)),
            __half_as_ushort(__float2half_rn(c.y)), __half_as_ushort(__float2half_rn(c.z)), 0x3C00);
        return;
    }
    const uint4 tile = ((const uint4*)scene.bakeTexels)[tiles.texel + p.x / 16];
    const unsigned x = tile.y * 16 + p.x % 16, y = tile.z * 16 + p.y;
    if (x >= bake.width || y >= bake.height) return;
    if (scene.frame >> 31) { // Off the edges: the first of left, right, below and above the first pass baked
        const int u[] = {int(x) - 1, int(x) + 1, int(x), int(x)}, v[] = {int(y), int(y), int(y) - 1, int(y) + 1};
        for (int k = 0; k < 4 && !texels[y * bake.width + x].w; ++k) {
            if (u[k] < 0 || v[k] < 0 || u[k] >= int(bake.width) || v[k] >= int(bake.height)) continue;
            const ushort4 texel = texels[v[k] * bake.width + u[k]];
            if (texel.w == 0x3C00) texels[y * bake.width + x] = make_ushort4(texel.x, texel.y, texel.z, 0x3800);
        } // Its alpha 1, the padding's a half, so padding takes only what the first pass baked
        return;
    }
    // Inside, or on an edge it takes by the top-left rule, on a grid of 512ths of a texel: one triangle
    // bakes each texel
    const Hit unit = owned(scene, tile.x); // Its mesh's triangle, whose UVs it bakes over
    const float2* uv = scene.uvs + 3 * unit.triangle;
    long long px[3], py[3];
    for (int k = 0; k < 3; ++k)
        px[k] = floorf(uv[k].x * bake.width * 512), py[k] = floorf(uv[k].y * bake.height * 512);
    const long long area = (px[1] - px[0]) * (py[2] - py[0]) - (py[1] - py[0]) * (px[2] - px[0]);
    for (int k = 0; k < 3; ++k) { // Along its edges counterclockwise
        const int a = area > 0 ? k : (3 - k) % 3, b = area > 0 ? (k + 1) % 3 : (5 - k) % 3;
        const long long dx = px[b] - px[a], dy = py[b] - py[a];
        const long long w = dx * ((2 * y + 1) * 256ll - py[a]) - dy * ((2 * x + 1) * 256ll - px[a]);
        if (!area || w < 0 || !w && !(dy > 0 || !dy && dx > 0)) return;
    }
    const float2 e = uv[1] - uv[0], f = uv[2] - uv[0];
    const float2 c = make_float2((x + 0.5f) / bake.width - uv[0].x, (y + 0.5f) / bake.height - uv[0].y);
    const float det = e.x * f.y - e.y * f.x;
    const Point point = at(scene, unit.instance, unit.triangle, (c.x * f.y - c.y * f.x) / det,
        (e.x * c.y - e.y * c.x) / det);
    const float3 z = make_float3(0, 0, 1), albedo = shade(scene, program, z, SlangMatrix<float, 3, 3>{}, point, z,
        false, {false, false, LOBE_NONE, 0, 0}, Info{}).albedo;
    texels[y * bake.width + x] = make_ushort4(
        __half_as_ushort(__float2half_rn(albedo.x)), __half_as_ushort(__float2half_rn(albedo.y)),
        __half_as_ushort(__float2half_rn(albedo.z)), __half_as_ushort(__float2half_rn(1)));
}

// Mean emission over the triangle's UVs and generated coordinates
extern "C" __global__ void __raygen__lights() {
    const unsigned triangle = optixGetLaunchIndex().x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    Material& material = scene.materials[triangle];
    const Hit light = owned(scene, triangle);
    if (!(material.emitted > 0) || scene.instances[light.instance].world == STRANDS) return; // Sampled by no light
    constexpr unsigned LIGHT_SAMPLES = 256;
    unsigned state = hash(triangle);
    float mean = 0;
    for (unsigned i = 0; i < LIGHT_SAMPLES; ++i) {
        const float side = sqrtf((i + random(state)) / LIGHT_SAMPLES), along = random(state);
        const float3 n = faceNormal(scene, light.instance, light.triangle);
        float3 emission = shade(scene, light.instance, light.triangle, side * (1 - along), side * along, n, -n,
            {false, false, LOBE_NONE, 0, 0}, 0, true).emissive;
        if (!(emission.x + emission.y + emission.z > 0)) // Its back's where its front emits nothing, as a portal's
            emission = shade(scene, light.instance, light.triangle, side * (1 - along), side * along, n, n,
                {false, false, LOBE_NONE, 0, 0}, 0, true).emissive;
        mean += fmaxf(emission.x + emission.y + emission.z, 0.0f) / LIGHT_SAMPLES;
    }
    material.emitted = fmaxf(mean, material.emitted * 0.001f);
}

// Initial candidates: path trees of the pixel's primary hits, and the radiance seen right there
extern "C" __global__ void __raygen__initial() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const unsigned pixel_seed = stream(hash(scene.frame), index);
    Selection initial = {};
    initial.random_state = stream(pixel_seed, STREAM_SELECT);
    initial.sums = !scene.settings.restir;
    // The pixel's own seed even without a sample, its domain for later passes
    initial.r.seed = stream(pixel_seed, 0u);
    float3 seen = make_float3(0.0f, 0.0f, 0.0f);
    for (unsigned i = 0u; i < scene.settings.paths; i++) {
        Reservoir r = {};
        r.seed = stream(pixel_seed, i);
        const Domain dom = pixelDomain(scene, scene.camera, index, size, r.seed);
        if (dom.hit.triangle != NONE) {
            WALK(scene, dom, r, false, 1.0f / scene.settings.paths, initial);
        } else {
            seen = seen + environment(scene, normalize(dom.x1 - dom.x0), {true, false, LOBE_NONE, 1, 0})
                / scene.settings.paths;
        }
    }
    // What the walks saw at their first hits through the camera's medium, which they add up unresampled
    seen = seen + initial.glow / scene.settings.paths;
    if (scene.settings.restir) scene.initial[index] = finalize(initial, 1.0f);
    const float3 radiance = scene.settings.restir ? seen : seen + initial.color;
    float4& sum = scene.accumulation[index];
    sum = make_float4(sum.x + radiance.x, sum.y + radiance.y, sum.z + radiance.z, sum.w + 1);
}

// Denoiser input and guides of the pixel, and the motion of what it sees since the last denoised frame
extern "C" __global__ void __raygen__denoise() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const float4 sum = scene.accumulation[index];
    scene.mean[index] = make_float4(sum.x / sum.w, sum.y / sum.w, sum.z / sum.w, 1.0f);
    const Domain dom = pixelDomain(scene, scene.camera, index, size, index);
    const Camera& last = scene.denoisedCamera;
    const unsigned seen = dom.hit.triangle == NONE ? NONE : key(scene, dom.hit);
    const float3 before = dom.hit.triangle == NONE ? last.origin + dom.x1 - dom.x0
        : hitPosition(scene, scene.previousVertices, dom.hit);
    const float2 then = project(last, before, size);
    scene.flow[index] = project(scene.camera, dom.hit.triangle == NONE ? dom.x1
        : hitPosition(scene, scene.vertices, dom.hit), size) - then;
    const int x = int(floorf(then.x)), y = int(floorf(then.y));
    const float3 back = cross(last.x, last.y);
    scene.trust[index] = dot(back, before - last.origin) * dot(back, last.z) > 0.0f && x >= 0 && y >= 0
        && x < int(size.x) && y < int(size.y) && scene.previousSeen[y * size.x + x] == seen;
    scene.seen[index] = seen;
}

// Temporal reuse: the initial sample against the previous frame's at the temporal neighbor
extern "C" __global__ void __raygen__temporal() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    Reservoir r = scene.initial[index];
    const bool still = scene.frame > 0u && scene.camera.origin == scene.previousCamera.origin
        && scene.camera.x == scene.previousCamera.x && scene.camera.y == scene.previousCamera.y
        && scene.camera.z == scene.previousCamera.z;
    // The view's first frame reuses reservoirs of the anchor's scene
    const Scene& before = scene.frame == 0u ? *(const Scene*)((const char*)&scene - 2 * RECORD_STRIDE) : scene;
    int q = scene.previous[index].c > 0.0f ? int(index) : -1;
    if (!still) {
        const Domain dom = pixelDomain(scene, scene.camera, index, size, r.seed);
        q = dom.hit.triangle == NONE ? -1 : temporalNeighbor(before, p, size, dom);
    }
    if (q >= 0) {
        const Reservoir temporal = scene.previous[q];
        // Optionally lower the confidence cap where the previous frame duplicated samples (Sec. 5), this biases the estimate
        const float duplicated = scene.settings.decorrelation ? scene.duplication[q] : 0.0f;
        // Temporal confidence cap (Sec. 5)
        const float c_t = fminf(temporal.c, 20.0f + (1.0f - 20.0f) * powf(duplicated, 0.1f));
        const Shift to_current = still ? Shift{temporal.f, 1.0f} : shift(scene, scene.camera, index, size, temporal);
        const Shift to_previous = still ? Shift{r.f, 1.0f} : shift(before, scene.previousCamera, q, size, r);
        const float p_c = rgb_to_greyscale(r.f);
        const float p_t = rgb_to_greyscale(temporal.f);
        Selection sel = {};
        sel.random_state = stream(r.seed, STREAM_SELECT + 1u);
        // Temporal MIS weights, p_t->c = g_previous the previous sample shifted here, p_c->t = g_current
        // m_c = c * p_c / (c * p_c + c_t * p_t->c)
        // m_t = c_t * p_t / (c_t * p_t + c * p_c->t)
        const float2 weights = make_float2(r.c * p_c / (r.c * p_c + c_t * rgb_to_greyscale(to_previous.f)), c_t * p_t / (c_t * p_t + r.c * rgb_to_greyscale(to_current.f)));
        offerShifted(&sel, r, Shift{r.f, 1.0f}, weights.x);
        offerShifted(&sel, temporal, to_current, weights.y);
        r = finalize(sel, r.c + c_t);
    }
    scene.temporal[index] = r;
}

// Paired shifts (Sec. 3): the pixel's sample into the domain of its partner in the reuse texture of the launch's layer
extern "C" __global__ void __raygen__shift() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const int q = partner(scene, p, size, p.z);
    scene.shifts[3 * index + p.z] = q < 0 ? Shift{make_float3(0.0f, 0.0f, 0.0f), 0.0f}
        : shift(scene, scene.camera, q, size, scene.temporal[index]);
}

// Paired spatial reuse with pairwise MIS (Sec. 3) and shading with vector-valued weights (Sec. 6.3)
extern "C" __global__ void __raygen__spatial() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const Reservoir r = scene.temporal[index];
    float count = 0.0f;
    float c_sum = r.c;
    for (unsigned t = 0u; t < scene.settings.neighbors; t++) {
        const int q = partner(scene, p, size, t);
        if (q >= 0) {
            count += 1.0f;
            c_sum += scene.temporal[q].c;
        }
    }
    // Confidence of the current pixel is split evenly across the pairs
    const float c_pair = r.c / fmaxf(count, 1.0f);
    const float p_c = rgb_to_greyscale(r.f);
    float canonical_mis = count == 0.0f ? 1.0f : 0.0f;
    Selection sel = {};
    sel.random_state = stream(scene.initial[index].seed, STREAM_SELECT + 2u);
    for (unsigned t = 0u; t < scene.settings.neighbors; t++) {
        const int q = partner(scene, p, size, t);
        if (q >= 0) {
            const Reservoir neighbor = scene.temporal[q];
            const Shift to_here = scene.shifts[3 * q + t];
            const Shift to_there = scene.shifts[3 * index + t];
            // Pair's share of all confidence (Sec. 3.2)
            const float share = (neighbor.c + c_pair) / c_sum;
            if (p_c > 0.0f) {
                // Pairwise MIS weight of the canonical sample, g_there its target shifted to the neighbor
                canonical_mis += share * c_pair * p_c / (c_pair * p_c + neighbor.c * rgb_to_greyscale(to_there.f));
            }
            // Pairwise MIS weight of the neighbor's sample, g_here its target shifted to the current pixel
            const float p_n = rgb_to_greyscale(neighbor.f);
            offerShifted(&sel, neighbor, to_here,
                share * neighbor.c * p_n / (neighbor.c * p_n + c_pair * rgb_to_greyscale(to_here.f)));
        }
    }
    offerShifted(&sel, r, Shift{r.f, 1.0f}, canonical_mis);
    scene.previous[index] = finalize(sel, c_sum);
    float4& sum = scene.accumulation[index];
    sum = make_float4(sum.x + sel.color.x, sum.y + sel.color.y, sum.z + sel.color.z, sum.w);
}

// Fraction of the 17 x 17 neighborhood sharing each pixel's sample (Sec. 5)
extern "C" __global__ void __raygen__duplicates() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    const Reservoir& own = scene.previous[index];
    unsigned count = 0u;
    for (int y = int(p.y) - 8; y <= int(p.y) + 8; y++) {
        for (int x = int(p.x) - 8; x <= int(p.x) + 8; x++) {
            if (x >= 0 && y >= 0 && x < int(size.x) && y < int(size.y)) {
                const Reservoir& other = scene.previous[y * size.x + x];
                count += other.w > 0.0f && other.seed == own.seed ? 1u : 0u;
            }
        }
    }
    scene.duplication[index] = own.w > 0.0f ? (count - 1u) / 288.0f : 0.0f;
}
#include "adapter.cuh"
