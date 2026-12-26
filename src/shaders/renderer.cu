#include "renderer.h"
#include <optix.h>
#ifndef __CUDACC_RTC__ // NVRTC has its own
#include <cuda_runtime.h>
#endif
#include "adapter.h"

// The values a program has on the stack at most and those it keeps for reuse. Every copy of the interpreter that OptiX
// writes into a callable takes them anew, 11 in a scene of all marks: so fewer in the scene's own module, where the
// exporter finds them enough (its SHALLOW); a scene marked DEEP is drawn by the stand-in's
#if defined(NATIVE) && defined(NATIVE_OPS0)
constexpr bool SHALLOW = !HAS_OP(DEEP);
#elif defined(STANDIN) || defined(MAPPED_CASTERS) || defined(REGEN_MODULE) || defined(WAVE_MODULE) || \
    defined(BDPT_MODULE)
constexpr bool SHALLOW = false;
#else
constexpr bool SHALLOW = true;
#endif
constexpr int STACK = SHALLOW ? 40 : 64, SLOTS = SHALLOW ? 16 : 32;
extern "C" __constant__ Params params;
#ifdef MAPPED_CASTERS // Launched a tile at a time (main.cpp's TILE), whose threads know their place in the view
__device__ __forceinline__ uint3 launchIndex() {
    const uint3 p = optixGetLaunchIndex();
    return {p.x + params.left, p.y + params.top, p.z};
}
__device__ __forceinline__ uint3 launchDimensions() {
    const uint3 size = optixGetLaunchDimensions();
    return params.width ? uint3{params.width, params.height, size.z} : size;
}
#define optixGetLaunchIndex launchIndex
#define optixGetLaunchDimensions launchDimensions
// The share of a sample a launch gives, that of the starting guesses it runs of all, each launch along the same paths
#define SHARE (params.guesses ? float(params.guesses) / hookScene().settings.manifold : 1)
#define LATER (params.guess > 0) // Than the sample's first launch, which alone counts it and writes its guides
#else
#define SHARE 1
#define LATER false
#endif
constexpr float PI = 3.14159265f;
constexpr float INV_PI = 0.3183098861837907f;
#if defined(STANDIN) || !defined(NATIVE)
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

constexpr unsigned LOBE_DIFFUSE = 0u;
constexpr unsigned LOBE_REFRACT = 1u;
constexpr unsigned LOBE_REFLECT = 2u;
constexpr unsigned LOBE_NONE = 3u;
constexpr unsigned LOBE_SHEEN_VELVET = 4u;  // The sheen or velvet lobe, which Light Path reads as a diffuse reflection
constexpr unsigned LOBE_COAT = 5u;  // The coat's, a glossy reflection
constexpr unsigned LOBE_TOON = 6u;  // The toon lobe, which Light Path reads as a diffuse reflection
constexpr unsigned LOBE_SAMPLED = 7u;  // A light's sample, of no kind of ray, nor a camera's
constexpr unsigned LOBE_ESCAPE = 8u;  // Flagging an escape's lobe, for the denoising guides (FlexKernels' walk)
#ifdef BDPT_MODULE // Flagging a light path's vertex's lobe, which no camera path reaches (FlexKernels' bdpt)
constexpr unsigned LOBE_LIGHT = 16u;
constexpr unsigned LOBE_PASSING = 32u; // And a shadow query's where surfaces pass it as a path's ray
#endif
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
struct Ray { bool camera, shadow; unsigned lobe; float depth, length, width, level; float2 raster = {-1, -1}; }; // Its
// sample's raster point at a camera ray's first hit, (-1, -1) else
__device__ float lightPath(const Ray& ray, int output) {
    switch (output) {
        case 0: return ray.camera;
        case 1: return ray.shadow;
        case 2: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_SHEEN_VELVET || ray.lobe == LOBE_TOON;
        case 3: return ray.lobe == LOBE_REFRACT || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_COAT;
        case 5: return ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_SHEEN_VELVET
            || ray.lobe == LOBE_TOON || ray.lobe == LOBE_COAT;
        case 6: return ray.lobe == LOBE_REFRACT;
        case 8: return ray.length;
        case 12: return unsigned(ray.depth) >> 16; // Its transparent passes, above its bounces
        default: return unsigned(ray.depth) & 65535;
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
// The noise below is of numbers and points of floats; in the programs of scenes with a caster of a mapped normal, whose
// derivatives they take (MAPPED_CASTERS), of either kind, so that no other scene's change
#ifdef MAPPED_CASTERS
#define EITHER(...) template <__VA_ARGS__>
// A value and its derivatives along a point's barycentrics s, t and the length of the segment arriving: the noise
// below run on it gives its derivatives by its own steps (slope()'s NOISE)
struct Sloped {
    float v; float3 d;
    Sloped() = default;
    __device__ Sloped(float v, float3 d = make_float3(0, 0, 0)) : v(v), d(d) {}
};
struct Sloped3 { Sloped x, y, z; };
__device__ Sloped operator+(Sloped a, Sloped b) { return {a.v + b.v, a.d + b.d}; }
__device__ Sloped operator-(Sloped a, Sloped b) { return {a.v - b.v, a.d - b.d}; }
__device__ Sloped operator-(Sloped a) { return {-a.v, a.d * -1.0f}; }
__device__ Sloped operator*(Sloped a, Sloped b) { return {a.v * b.v, a.d * b.v + b.d * a.v}; }
__device__ Sloped operator/(Sloped a, Sloped b) { return {a.v / b.v, (a.d - b.d * (a.v / b.v)) / b.v}; }
__device__ Sloped& operator+=(Sloped& a, Sloped b) { return a = a + b; }
__device__ Sloped& operator*=(Sloped& a, Sloped b) { return a = a * b; }
__device__ bool operator>(Sloped a, float b) { return a.v > b; }
__device__ bool operator>=(Sloped a, float b) { return a.v >= b; }
__device__ float floorf(Sloped a) { return floorf(a.v); }
__device__ Sloped fabsf(Sloped a) { return a.v < 0 ? -a : a; }
__device__ Sloped fmodf(Sloped a, float b) { return {fmodf(a.v, b), a.d}; }
__device__ Sloped fminf(Sloped a, float b) { return a.v < b ? a : Sloped(b); }
__device__ Sloped fmaxf(Sloped a, float b) { return a.v > b ? a : Sloped(b); }
__device__ Sloped3 operator*(Sloped3 p, float k) { return {p.x * k, p.y * k, p.z * k}; }
__device__ Sloped3 operator-(Sloped3 p, float3 q) { return {p.x - q.x, p.y - q.y, p.z - q.z}; }
__device__ Sloped3 make_float3(Sloped x, Sloped y, Sloped z) { return {x, y, z}; }
#else
#define EITHER(...)
using Number = float;
using Triple = float3;
#endif
// Gradient of a lattice point picked by its hash, at the offset (f0..f3) from it
EITHER(class Number) __device__ Number gradient(unsigned h, Number f0, Number f1, Number f2, Number f3, int dims) {
    if (dims == 1) return (h & 8 ? -1 : 1) * float(1 + (h & 7)) * f0;
    if (dims == 2) return (h & 1 ? -1 : 1) * ((h & 7) >= 4 ? f1 : f0) + (h & 2 ? -2 : 2) * ((h & 7) < 4 ? f1 : f0);
    if (dims == 3) h &= 15;
    const Number u = (h & 31) >= (dims == 3 ? 8 : 24) ? f1 : f0;
    const Number v = dims == 3 ? (h < 4 ? f1 : h == 12 || h == 14 ? f0 : f2) : ((h & 31) < 16 ? f1 : f2);
    const Number s = dims == 3 ? Number(0) : ((h & 31) < 8 ? f2 : f3);
    return (h & 1 ? -u : u) + (h & 2 ? -v : v) + (h & 4 ? -s : s);
}
EITHER(class Number) __device__ Number fade(Number t) { return t * t * t * (t * (t * 6 - 15) + 10); }
// Repeats every 100000, half a cell off past a million, for float precision
EITHER(class Number) __device__ Number wrapped(Number x) { return fmodf(x, 100000) + 0.5f * (fabsf(x) >= 1000000); }
// Signed Perlin noise of p's first components and w: lattice gradients blended by faded distances
EITHER(class Triple, class Number) __device__ Number noise(Triple p, Number w, int dims) {
    p = make_float3(wrapped(p.x), wrapped(p.y), wrapped(p.z)), w = wrapped(w);
    if (dims == 3) {
        const float3 low = make_float3(floorf(p.x), floorf(p.y), floorf(p.z));
        Number sum = 0;
        for (unsigned corner = 0; corner < 8; ++corner) {
            const float3 d = make_float3(corner & 1, corner >> 1 & 1, corner >> 2);
            const Triple f = p - low - d;
            const unsigned h = jenkins(3, int(low.x) + int(d.x), int(low.y) + int(d.y), int(low.z) + int(d.z)) & 15;
            const Number u = h < 8 ? f.x : f.y, v = h < 4 ? f.y : h == 12 || h == 14 ? f.x : f.z;
            const Number weight = (d.x ? fade(f.x + 1) : 1 - fade(f.x))
                * (d.y ? fade(f.y + 1) : 1 - fade(f.y)) * (d.z ? fade(f.z + 1) : 1 - fade(f.z));
            sum += weight * ((h & 1 ? -u : u) + (h & 2 ? -v : v));
        }
        return 0.9820f * sum;
    }
    const float lx = floorf(p.x), ly = floorf(p.y), lz = floorf(p.z), lw = floorf(w);
    Number sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        const int b0 = corner & 1, b1 = corner >> 1 & 1, b2 = corner >> 2 & 1, b3 = corner >> 3 & 1;
        const int x0 = int(lx) + b0, x1 = dims > 1 ? int(ly) + b1 : 0, x2 = dims > 2 ? int(lz) + b2 : 0,
            x3 = dims > 3 ? int(lw) + b3 : 0;
        const Number f0 = p.x - lx - b0, f1 = p.y - ly - b1, f2 = p.z - lz - b2, f3 = w - lw - b3;
        Number weight = b0 ? fade(f0 + 1) : 1 - fade(f0);
        if (dims > 1) weight *= b1 ? fade(f1 + 1) : 1 - fade(f1);
        if (dims > 2) weight *= b2 ? fade(f2 + 1) : 1 - fade(f2);
        if (dims > 3) weight *= b3 ? fade(f3 + 1) : 1 - fade(f3);
        sum += weight * gradient(jenkins(dims, x0, x1, x2, x3), f0, f1, f2, f3, dims);
    }
    return (dims == 1 ? 0.25f : dims == 2 ? 0.6616f : 0.8344f) * sum;
}
// Fractal noise: octaves up to the detail as fBm, multifractal, hetero terrain, hybrid or ridged multifractal
EITHER(class Triple, class Number) __device__ __noinline__ Number fractal(Triple p, float3 params, float3 extra,
    Number w, int dims) {
    const float detail = fminf(fmaxf(params.x, 0), 15), roughness = fmaxf(params.y, 0), lacunarity = params.z;
    const float offset = extra.x, gain = extra.y, rmd = detail - floorf(detail);
    const int octaves = int(detail), type = int(extra.z);
    if (type < 2) {
        float scale = 1, amp = 1, maxamp = 0;
        Number sum = 0;
        for (int i = 0; i <= octaves; ++i, amp *= roughness, scale *= lacunarity) {
            sum += noise(p * scale, w * scale, dims) * amp;
            maxamp += amp;
        }
        const Number whole = type ? sum : 0.5f * sum / maxamp + 0.5f;
        if (rmd == 0) return whole;
        sum += noise(p * scale, w * scale, dims) * amp;
        return whole * (1 - rmd) + (type ? sum : 0.5f * sum / (maxamp + amp) + 0.5f) * rmd;
    }
    Number value = 0;
    float pwr = 1;
    Number weight = 1, signal;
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
__device__ int tiled(int x, float period) { const int n = int(floorf(period)); return n >= 1 ? (x % n + n) % n : x; }
// Signed gradient noise as noise()'s general loop, equal to it where no period applies, of corners tiled by the periods
__device__ float periodic(float3 p, float w, int dims, float3 period, float wPeriod) {
    const float q0 = wrapped(p.x), q1 = wrapped(p.y), q2 = wrapped(p.z), q3 = wrapped(w);
    const float l0 = floorf(q0), l1 = floorf(q1), l2 = floorf(q2), l3 = floorf(q3);
    float sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        const int b0 = corner & 1, b1 = corner >> 1 & 1, b2 = corner >> 2 & 1, b3 = corner >> 3 & 1;
        const int x0 = tiled(int(l0) + b0, period.x), x1 = dims > 1 ? tiled(int(l1) + b1, period.y) : 0;
        const int x2 = dims > 2 ? tiled(int(l2) + b2, period.z) : 0, x3 = dims > 3 ? tiled(int(l3) + b3, wPeriod) : 0;
        const float f0 = q0 - l0 - b0, f1 = q1 - l1 - b1, f2 = q2 - l2 - b2, f3 = q3 - l3 - b3;
        float weight = b0 ? fade(f0 + 1) : 1 - fade(f0);
        if (dims > 1) weight *= b1 ? fade(f1 + 1) : 1 - fade(f1);
        if (dims > 2) weight *= b2 ? fade(f2 + 1) : 1 - fade(f2);
        if (dims > 3) weight *= b3 ? fade(f3 + 1) : 1 - fade(f3);
        sum += weight * gradient(jenkins(dims, x0, x1, x2, x3), f0, f1, f2, f3, dims);
    }
    return (dims == 1 ? 0.25f : dims == 2 ? 0.6616f : dims == 3 ? 0.9820f : 0.8344f) * sum;
}
// Signed simplex noise: of n = dims, the lattice skewed by (sqrt(n + 1) - 1) / n so that its unit cubes split into
// simplices, p's cell i = floor(q + skew sum q) and its offset f0 = q - (i - unskew sum i), unskew = (1 - 1 /
// sqrt(n + 1)) / n; corner c steps by 1 along the c largest components of f0, its offset f = f0 - step + c unskew,
// weighted by (r2 - |f|^2)^4 where positive, r2 1, 0.5 or 0.6 => sum of the corners' weights times their gradients,
// scaled so that it spans [-1, 1]
__device__ float simplex(float3 p, float w, int dims) {
    const float n = float(dims), skew = dims > 1 ? (sqrtf(n + 1) - 1) / n : 0;
    const float unskew = dims > 1 ? (1 - 1 / sqrtf(n + 1)) / n : 0;
    float s = p.x * skew;
    if (dims > 1) s += p.y * skew;
    if (dims > 2) s += p.z * skew;
    if (dims > 3) s += w * skew;
    const int i0 = int(floorf(p.x + s)), i1 = dims > 1 ? int(floorf(p.y + s)) : 0;
    const int i2 = dims > 2 ? int(floorf(p.z + s)) : 0, i3 = dims > 3 ? int(floorf(w + s)) : 0;
    float t = i0 * unskew;
    if (dims > 1) t += i1 * unskew;
    if (dims > 2) t += i2 * unskew;
    if (dims > 3) t += i3 * unskew;
    const float f00 = p.x - (i0 - t), f01 = dims > 1 ? p.y - (i1 - t) : 0;
    const float f02 = dims > 2 ? p.z - (i2 - t) : 0, f03 = dims > 3 ? w - (i3 - t) : 0;
    const int r0 = (dims > 1 && f01 > f00) + (dims > 2 && f02 > f00) + (dims > 3 && f03 > f00);
    const int r1 = dims > 1 ? (f00 >= f01) + (dims > 2 && f02 > f01) + (dims > 3 && f03 > f01) : 0;
    const int r2 = dims > 2 ? (f00 >= f02) + (f01 >= f02) + (dims > 3 && f03 > f02) : 0;
    const int r3 = dims > 3 ? (f00 >= f03) + (f01 >= f03) + (f02 >= f03) : 0;
    float sum = 0;
    for (int c = 0; c <= dims; ++c) {
        const int st0 = r0 < c, st1 = dims > 1 && r1 < c, st2 = dims > 2 && r2 < c, st3 = dims > 3 && r3 < c;
        const int x0 = i0 + st0, x1 = i1 + st1, x2 = i2 + st2, x3 = i3 + st3;
        const float g0 = f00 - st0 + c * unskew, g1 = dims > 1 ? f01 - st1 + c * unskew : 0;
        const float g2 = dims > 2 ? f02 - st2 + c * unskew : 0, g3 = dims > 3 ? f03 - st3 + c * unskew : 0;
        float d = dims == 1 ? 1.0f : dims == 2 ? 0.5f : 0.6f;
        d -= g0 * g0;
        if (dims > 1) d -= g1 * g1;
        if (dims > 2) d -= g2 * g2;
        if (dims > 3) d -= g3 * g3;
        if (d > 0) sum += d * d * d * d * gradient(jenkins(dims, x0, x1, x2, x3), g0, g1, g2, g3, dims);
    }
    return (dims == 1 ? 0.4204f : dims == 2 ? 45.23f : dims == 3 ? 32.76f : 27.60f) * sum;
}
// The next uniform in [0, 1) of a cell's state, a linear congruential step: state = 1664525 state + 1013904223, its
// top 24 bits over 2^24
__device__ float drawn(unsigned& state) { state = state * 1664525u + 1013904223u; return (state >> 8) / 16777216.0f; }
// Sparse convolution noise of a Gaussian times a cosine, 1 to 3D: a bandwidth of b octaves gives the Gaussian's width a
// = sqrt(pi) (2^b - 1) / (2^b + 1) at frequency 1, cut where it falls to 5%, exp(-pi a^2 r^2) = 0.05 => r = sqrt(-ln
// 0.05 / pi) / a, the lattice's cell; per cell around p's, impulses at hashed places and signs, each that Gaussian
// times cos(2 pi x . omega), omega a hashed direction (isotropic) or the given one; of n impulses per cell
// r^dims, the sum's variance n / r^dims * 1/2 * (2 a^2)^(-dims / 2) => the sum over 3 standard deviations
__device__ float convolved(float3 p, int dims, float3 direction, float bandwidth, int impulses, bool anisotropic) {
    const float two = exp2f(bandwidth), a = sqrtf(PI) * (two - 1) / (two + 1), radius = sqrtf(-logf(0.05f) / PI) / a;
    const float3 q = p / radius, low = make_float3(floorf(q.x), floorf(q.y), floorf(q.z));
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
#ifdef MAPPED_CASTERS
__device__ float splineSlope(float t, int k) { // Their derivatives
    return k == 0 ? (t - 1) * (1 - t) / 2 : k == 1 ? t * (3 * t - 4) / 2 : k == 2
        ? (t * (2 - 3 * t) + 1) / 2 : t * t / 2;
}
#endif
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
#ifdef EXTENDED
__device__ __noinline__ float3 triangled(const Scene& scene, const Point& point, bool backfacing, int output);
#endif
// Whether the scene's programs take the step: a native tier's known as it compiles, so that it compiles none of the
// others' code
__device__ bool used(unsigned code) {
#ifdef HAS_OP
    return HAS_OP(code);
#else
    return params.ops[code >> 6] >> (code & 63) & 1;
#endif
}
// A caster of a mapped normal: its derivatives' code in the programs of scenes with one alone, the Makefile's mapped
// and the scene's native
#ifdef MAPPED_CASTERS
#define NORMALS_SLOPED used(MAPPED_CASTER)
#else
#define NORMALS_SLOPED false
#endif
#ifdef EXTENDED // Whether an instance holds strands; a camera with its panorama
#define STRAND(scene, i) (scene.instances[i].world == STRANDS)
#define VIEW(camera) camera, camera##Projection
#define VIEWING(camera) const Camera& camera, const Projection& camera##Projection
#define PANORAMIC(camera) (used(PANORAMA) && camera##Projection.type != 0)
#else // Nor varying media, strands, panoramas, a hit's triangle and the rarer noises
#define used(code) (code != MEDIUM && code != CURVES && code != HAIR_INFO && code != HAIR && code != GRID \
    && code != PANORAMA && code != TRIANGLE && code != NOISE_EXTRA && code != LOOP && code != CARRIED && code != NEXT \
    && code != FOOTPRINT && code != IES && code != MANIFOLD && code != OCCLUSION \
    && code != THIN && used(code)) // Nor loops, footprints, IES profiles, manifold caustics, occlusion or sheets
#define STRAND(scene, i) false
#define VIEW(camera) camera
#define VIEWING(camera) const Camera& camera
#define PANORAMIC(camera) false
#endif
#ifdef EXTENDED
// A fisheye's frame, in its circle's radii (equidistant) or millimetres, and the angle off forward at a radius on it:
// equidistant in proportion, equisolid 2 asin(radius / 2f), lens polynomial -(k0 + k1 r + ... + k4 r^4) (its field of
// view last)
__device__ float2 fisheyeFrame(const Projection& p) {
    return p.type == 6 ? make_float2(p.range[5], p.range[6]) : make_float2(p.range[2], p.range[3]);
}
__device__ float fisheyeAngle(const Projection& p, float radius) {
    const float* r = p.range;
    if (p.type == 6) return -(r[0] + radius * (r[1] + radius * (r[2] + radius * (r[3] + radius * r[4]))));
    return p.type == 4 ? radius * r[0] / 2 : 2 * asinf(fminf(radius / (2 * r[1]), 1.0f));
}
// A panorama's direction at u, v of its window and back: x forward, y left, z up
__device__ float3 panorama(const Projection& p, float u, float v) {
    const float* r = p.range;
    if (p.type == 7) { // Central cylindrical: its angle about z over u, its height over v
        const float theta = r[0] + (r[1] - r[0]) * u;
        return make_float3(cosf(theta), sinf(theta), r[2] + (r[3] - r[2]) * v);
    }
    if (p.type == 2) { // Equiangular cubemap face: the forward face, a right angle over u and over v, evenly in angle
        return make_float3(1, -tanf((u - 0.5f) * PI / 2), tanf((v - 0.5f) * PI / 2));
    }
    if (p.type == 3) { // Mirror ball: backward reflected off the ball whose normal at x, y of its disc is (c, -x, y),
        // the centre seeing forward and the rim straight back
        const float x = (u - 0.5f) * r[2], y = (v - 0.5f) * r[3], c = sqrtf(fmaxf(1 - x * x - y * y, 0.0f));
        return make_float3(2 * c * c - 1, -2 * c * x, 2 * c * y);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off forward by the angle its radius on the frame maps to, toward it
        const float2 f = fisheyeFrame(p);
        const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrtf(x * x + y * y);
        const float theta = fisheyeAngle(p, radius), s = radius > 0 ? sinf(theta) / radius : 0;
        return make_float3(cosf(theta), -x * s, y * s);
    }
    const float phi = r[0] * u + r[1], theta = r[2] * v + r[3]; // Equirectangular: longitude and polar angle
    return make_float3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
}
// Whether a panorama sees anything at u, v: a fisheye only inside its circle and its field of view, a mirror ball
// inside its disc
__device__ bool panoramaSees(const Projection& p, float u, float v) {
    const float* r = p.range;
    if (p.type == 3) return (u - 0.5f) * (u - 0.5f) * r[2] * r[2] + (v - 0.5f) * (v - 0.5f) * r[3] * r[3] <= 1;
    if (p.type < 4 || p.type > 6) return true;
    const float2 f = fisheyeFrame(p);
    const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrtf(x * x + y * y);
    if (p.type == 6) return fisheyeAngle(p, radius) <= r[7] / 2;
    return p.type == 4 ? radius <= 1 : radius <= 2 * r[1] && 2 * asinf(radius / (2 * r[1])) <= r[0] / 2;
}
__device__ float2 unpanorama(const Projection& p, float3 d) {
    const float* r = p.range;
    if (p.type == 2) { // Equiangular cubemap face: behind it none
        if (d.x <= 0) return make_float2(-1, -1);
        return make_float2(0.5f - atanf(d.y / d.x) * 2 / PI, 0.5f + atanf(d.z / d.x) * 2 / PI);
    }
    if (p.type == 3) { // Mirror ball: the disc's point whose normal halves backward and the direction; none straight
        // back
        const float3 n = normalize(d) + make_float3(1, 0, 0);
        const float l = length(n);
        if (l == 0) return make_float2(-1, -1);
        return make_float2(0.5f - n.y / l / r[2], 0.5f + n.z / l / r[3]);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off the image past its field of view
        const float theta = acosf(fminf(fmaxf(d.x / length(d), -1.0f), 1.0f)), side = sqrtf(d.y * d.y + d.z * d.z);
        if (theta > (p.type == 6 ? r[7] : r[0]) / 2) return make_float2(-1, -1);
        float radius = p.type == 4 ? 2 * theta / r[0] : p.type == 5 ? 2 * r[1] * sinf(theta / 2)
            : r[1] != 0 ? -theta / r[1] : 0;
        if (p.type == 6) { // The polynomial's radius at the angle: Newton's from its slope at the centre
            for (int i = 0; i < 8; ++i) {
                const float slope = -(r[1] + radius * (2 * r[2] + radius * (3 * r[3] + radius * 4 * r[4])));
                if (slope == 0) break;
                radius -= (fisheyeAngle(p, radius) - theta) / slope;
            }
        }
        const float2 f = fisheyeFrame(p);
        const float s = side > 0 ? radius / side : 0;
        return make_float2(0.5f - d.y * s / f.x, 0.5f + d.z * s / f.y);
    }
    const float phi = atan2f(d.y, d.x);
    if (p.type == 7) return make_float2((phi - r[0]) / (r[1] - r[0]),
        (d.z / sqrtf(d.x * d.x + d.y * d.y) - r[2]) / (r[3] - r[2]));
    return make_float2((phi - r[1]) / r[0], (acosf(d.z / length(d)) - r[3]) / r[2]);
}
// From the camera's panorama frame to the world and back
__device__ float3 world(const Camera& c, float3 d) {
    return normalize(cross(c.y, c.x)) * d.x - normalize(c.x) * d.y + normalize(c.y) * d.z;
}
__device__ float3 local(const Camera& c, float3 d) {
    return make_float3(dot(d, normalize(cross(c.y, c.x))), -dot(d, normalize(c.x)), dot(d, normalize(c.y)));
}
// The angle a pixel at u, v spans: the chord to the farther of its next pixels' directions, du and dv on
__device__ float spread(const Projection& p, float u, float v, float du, float dv) {
    const float3 d = normalize(panorama(p, u, v));
    return fmaxf(length(normalize(panorama(p, u + du, v)) - d), length(normalize(panorama(p, u, v + dv)) - d));
}
#endif
// What a program reads at its point: the scene, its normal, frame, point, incoming direction, side, ray, instance and
// material's pass index; the point's UV, generated and object coordinates, color and position, which at() moves to
// another point
struct Shading {
    const Scene& scene; unsigned program; float3 normal; SlangMatrix<float, 3, 3> tbn; const Point& point;
    float3 incoming; bool backfacing; const Ray& ray; const Info& info; float material;
    float u, v; float3 generated, object; float4 color; float3 position;
    __device__ void at(const Point& p) {
        u = p.u, v = p.v, generated = p.generated, object = p.object, color = p.color, position = p.position;
    }
};
// A program's steps, each a function of its operands, the point it reads and its own fields, which the interpreter
// below and a material's native code both call
#define OP __device__ __forceinline__ float3
OP op_HAIR(const Shading& x, float3 a) { return normalize(transform(x.scene, x.tbn.rows[0], 1, x.info)) * a.x; } // Its
// fiber
OP op_UV(const Shading& x) { return make_float3(x.u, x.v, 0); }
OP op_GENERATED(const Shading& x) { return x.generated; }
OP op_OBJECT(const Shading& x) { return x.object; }
OP op_TRANSFORM(const Shading& x, float3 a, float3 mode) { return transform(x.scene, a, int(mode.x), x.info); }
// In the camera's space, right, up and forward, or of its window, of the world along its direction from the camera
OP op_CAMERA_POINT(const Shading& x, unsigned code) {
    const Camera& c = x.scene.camera;
    const float3 d = x.program == x.scene.materials[x.scene.count].program ? x.position : x.position - c.origin;
    const float3 forward = normalize(cross(c.y, c.x));
    const float3 q = c.lens.ortho ? d - c.z : d * (dot(c.z, forward) / dot(d, forward)) - c.z; // On its image plane
#ifdef EXTENDED
    if (code == WINDOW && PANORAMIC(x.scene.camera) && x.scene.cameraProjection.type != CUSTOM_CAMERA) {
        const float2 uv = unpanorama(x.scene.cameraProjection, local(c, d));
        return make_float3(uv.x, uv.y, 0);
    }
    // A custom camera's at a camera ray's first hit its sample's raster point; past it, as a perspective's
    if (code == WINDOW && PANORAMIC(x.scene.camera) && x.ray.raster.x >= 0)
        return make_float3(x.ray.raster.x, x.ray.raster.y, 0);
#endif
    return code == CAMERA_POINT ? make_float3(dot(d, normalize(c.x)), dot(d, normalize(c.y)), dot(d, forward))
        : make_float3(dot(q, c.x) / dot(c.x, c.x) + 1, dot(q, c.y) / dot(c.y, c.y) + 1, 0) / 2;
}
OP op_VERTEX_COLOR(const Shading& x) { return make_float3(x.color.x, x.color.y, x.color.z); }
OP op_VERTEX_ALPHA(const Shading& x) { return make_float3(1, 1, 1) * x.color.w; }
OP op_OBJECT_INFO(const Shading& x, float3 a) { // Its location, color, alpha, pass index, material's pass index or
    const int output = int(a.x); // random number
    return output == 0 ? make_float3(x.info.location[0], x.info.location[1], x.info.location[2]) : output == 1
        ? make_float3(x.info.color[0], x.info.color[1], x.info.color[2]) : make_float3(1, 1, 1)
        * (output == 2 ? x.info.color[3] : output == 3 ? x.info.index : output == 4 ? x.material : x.info.random);
}
// The rays few scenes trace, ambient occlusion's and those past hidden objects (veil), by a direct callable past the
// pipeline's others (main.cpp); linked, and its stack taken, by scenes with either step alone
__device__ __forceinline__ float3 apart(const void* rays, bool veil) {
#if defined(BDPT_MODULE)
    constexpr unsigned place = 3;
#elif defined(REGEN_MODULE) || defined(WAVE_MODULE)
    constexpr unsigned place = 2;
#else
    const unsigned place = ((const Scene*)optixGetSbtDataPointer())->apart;
#endif
    return optixDirectCall<float3, const void*, unsigned>(place, rays, veil);
}
#ifdef EXTENDED
OP op_TRIANGLE(const Shading& x, float3 a) { return triangled(x.scene, x.point, x.backfacing, int(a.x)); }
// Its rays by the callable apart, as OptiX inlines at each of its calls whatever traces
struct OcclusionRays { const Scene* scene; const Point* point; float3 from, normal, asked, view; };
OP op_OCCLUSION(const Shading& x, float3 n, float3 b) { // Its distance, whether its own object alone blocks it, samples
    const OcclusionRays rays{&x.scene, &x.point, x.position, n, b, x.ray.camera && !x.ray.shadow ? x.incoming
        : make_float3(0, 0, 0)};
    return apart(&rays, false);
}
// Width of OSL's derivatives at a hit, as Cycles' compact ray differentials: a camera ray's change over one pixel,
// across and down, averaged, orthographic its pixel's, perspective its direction's times its length
// dD = (|normalize(plane + dx) - D| + |normalize(plane + dy) - D|) / 2, plane = D |z|^2 / (D . z) => width = t dD;
// a panorama's, a custom camera's, a shadow ray's or a bounce's its cone's, as the mips read it
OP op_FOOTPRINT(const Shading& x) {
    const Camera& c = x.scene.camera;
    const float3 dx = 2 * c.x / float(x.scene.width), dy = 2 * c.y / float(x.scene.height); // Up, as Cycles'
    if (!x.ray.camera || x.ray.shadow || x.program == x.scene.materials[x.scene.count].program // The world's: its
        || x.scene.cameraProjection.type != 0) return make_float3(1, 1, 1) * x.ray.width; // position a direction
    if (c.lens.ortho) return make_float3(1, 1, 1) * (length(dx) + length(dy)) / 2;
    const float3 d = normalize(x.position - c.origin), plane = d * (dot(c.z, c.z) / dot(d, c.z));
    return make_float3(1, 1, 1) * length(x.position - c.origin)
        * (length(normalize(plane + dx) - d) + length(normalize(plane + dy) - d)) / 2;
}
OP op_NOISE_EXTRA(float3 a, float3 b, float3 c, float3 d) { return make_float3(1, 1, 1) * noiseExtra(a, b, c, d); }
OP op_HAIR_INFO(const Shading& x, float3 a) { // Of the strand at the point, else none: whether one, its intercept, by
    const Scene& scene = x.scene; // its points from the root, or random
    const bool strand = STRAND(scene, x.point.instance);
    const float4 root = strand ? scene.strands[3 * scene.segments[2 * x.point.triangle + 1]] : make_float4(0, 0, 0, 0);
    const float output = a.x;
    return make_float3(1, 1, 1) * (output == 5 ? root.z : !strand ? 0 : output == 0 ? 1 : output == 1
        ? (x.point.s + scene.segments[2 * x.point.triangle] - __float_as_uint(root.x)) / (__float_as_uint(root.y) - 1)
        : 0);
}
#endif
OP op_INSTANCER(const Shading& x, float3 a) { // An instancer attribute of its instance, its color or, odd, its alpha
    const int k = int(a.x);
    const float4 v = x.scene.attributes[x.info.attributes + k / 2];
    return k % 2 ? make_float3(1, 1, 1) * v.w : make_float3(v.x, v.y, v.z);
}
OP op_NORMAL(const Shading& x) { return x.normal; }
OP op_POSITION(const Shading& x) { return x.position; }
__device__ __forceinline__ void op_SHIFT(Shading& x, float3 a) { // To its own point, by its index
    x.at(shifted(x.scene, x.point, x.ray, int(a.x)));
}
__device__ __forceinline__ void op_SHIFTED(Shading& x) { x.at(x.point); } // Back to the point
OP op_BUMP(const Shading& x, float3 n, float3 h, float3 hx, float3 hy, float3 strength) { // The normal bent by the
    const float3 dx = shifted(x.scene, x.point, x.ray, 1).position - x.position, // height's gradient
        dy = shifted(x.scene, x.point, x.ray, 2).position - x.position;
    const float3 rx = cross(dy, n), ry = cross(n, dx);
    const float det = dot(dx, rx);
    const float3 bent = n * fabsf(det) - ((hx.x - h.x) * rx + (hy.x - h.x) * ry) * (strength.y * sign(det));
    return dot(bent, bent) > 0 ? normalize(normalize(bent) * fmaxf(strength.x, 0) + n * (1 - fmaxf(strength.x, 0))) : n;
}
OP op_INCOMING(const Shading& x) { return x.incoming; }
OP op_BACKFACING(const Shading& x) { return make_float3(1, 1, 1) * x.backfacing; }
OP op_LIGHT_PATH(const Shading& x, float3 a) { return make_float3(1, 1, 1) * lightPath(x.ray, int(a.x)); }
OP op_BAKED(const Shading& x, const Op& op, float3 a) { // A bake's texels, halves, read linearly at the UV, extended at
    if (op.height >> 27 & 1) { // Read through its texture, its index in place of its width
        const float4 c = tex2DLod<float4>(x.scene.bakeTextures[op.width], a.x, a.y, 0);
        return make_float3(c.x, c.y, c.z);
    }
    const int width = op.width, height = op.height & 0xFFFFFF; // its edges or repeating
    const float px = a.x * width - 0.5f, py = a.y * height - 0.5f;
    const int i = int(floorf(px)), j = int(floorf(py));
    const auto edged = [&](int k, int n) { return op.height >> 29 & 1 ? (k % n + n) % n : min(max(k, 0), n - 1); };
    float3 c[4];
    for (int k = 0; k < 4; ++k) {
        const ushort4 h = ((const ushort4*)(x.scene.texels + op.texel))[edged(j + k / 2, height) * width
            + edged(i + k % 2, width)];
        c[k] = make_float3(__half2float(__ushort_as_half(h.x)), __half2float(__ushort_as_half(h.y)),
            __half2float(__ushort_as_half(h.z)));
    }
    return mix(mix(c[0], c[1], px - i), mix(c[2], c[3], px - i), py - j);
}
OP op_GRID(const Shading& x, const Op& op, float3 g) { // A grid's voxels, halves, read linearly at its point in [0, 1]
    const int n[3] = {int(op.width), int(op.height & 0xFFFF), int(op.height >> 16)}; // over its box, 0 past it
    const float px = g.x * n[0] - 0.5f, py = g.y * n[1] - 0.5f, pz = g.z * n[2] - 0.5f;
    const int i = int(floorf(px)), j = int(floorf(py)), k = int(floorf(pz));
    const unsigned short* h = (const unsigned short*)(x.scene.texels + op.texel);
    // Per axis: the two neighbours' indices, clamped for a safe read (a displaced point may lie far past the
    // grid), and their weights, 0 for one past it
    const int ix[2] = {min(max(i, 0), n[0] - 1), min(max(i + 1, 0), n[0] - 1)};
    const float wx[2] = {float(unsigned(i) < unsigned(n[0])) * (1 - (px - i)),
        float(unsigned(i + 1) < unsigned(n[0])) * (px - i)};
    const int iy[2] = {min(max(j, 0), n[1] - 1), min(max(j + 1, 0), n[1] - 1)};
    const float wy[2] = {float(unsigned(j) < unsigned(n[1])) * (1 - (py - j)),
        float(unsigned(j + 1) < unsigned(n[1])) * (py - j)};
    const int iz[2] = {min(max(k, 0), n[2] - 1), min(max(k + 1, 0), n[2] - 1)};
    const float wz[2] = {float(unsigned(k) < unsigned(n[2])) * (1 - (pz - k)),
        float(unsigned(k + 1) < unsigned(n[2])) * (pz - k)};
    float c = 0;
    for (int m = 0; m < 8; ++m)
        c += wx[m & 1] * wy[m >> 1 & 1] * wz[m >> 2]
            * __half2float(__ushort_as_half(h[(iz[m >> 2] * n[1] + iy[m >> 1 & 1]) * n[0] + ix[m & 1]]));
    return make_float3(c, c, c);
}
OP op_IMAGE(const Shading& x, unsigned code, const Op& op, float3 a) { // An image's color or alpha, nearest, linear or
    const Scene& scene = x.scene; // cubic; repeating
    const bool repeat = (op.height >> 24 & 3) == 0;
    const unsigned long long image = op.height >> 31 ? scene.images[2 * op.texel] : 0; // Its texture, once
    float px = (repeat ? wrap(a.x) : a.x) * (op.width & 0xFFFFF);
    float py = (repeat ? wrap(a.y) : a.y) * (op.height & 0xFFFFFF);
    float4 color;
    if (code == IMAGE || code == ALPHA)
        color = texel(scene, op, image, int(floorf(px)), int(floorf(py)));
    if ((code == IMAGE_LINEAR || code == ALPHA_LINEAR) && op.height >> 31) // In hardware, by its texture at the level
        color = tex2DLod<float4>(scene.images[2 * op.texel + 1], a.x, a.y, x.ray.width > 0 // of its cone, its texels
            ? x.ray.level + log2f(float(op.width & 0xFFFFF) * (op.height & 0xFFFFFF)) / 2 // and the change of its
            + (int(op.width) >> 20) / 64.0f : 0); // point by the UVs
    else if (code == IMAGE_LINEAR || code == ALPHA_LINEAR) {
        px -= 0.5f; py -= 0.5f;
        const int i = int(floorf(px)), j = int(floorf(py));
        color = mix(mix(texel(scene, op, image, i, j), texel(scene, op, image, i + 1, j), px - i),
            mix(texel(scene, op, image, i, j + 1), texel(scene, op, image, i + 1, j + 1), px - i), py - j);
    }
    if (code == IMAGE_CUBIC || code == ALPHA_CUBIC) {
        px -= 0.5f; py -= 0.5f;
        const int i = int(floorf(px)), j = int(floorf(py));
        color = make_float4(0, 0, 0, 0);
        for (int k = 0; k < 16; ++k) {
            const float4 t = texel(scene, op, image, i + k % 4 - 1, j + k / 4 - 1);
            const float w = spline(px - i, k % 4) * spline(py - j, k / 4);
            color = make_float4(color.x + t.x * w, color.y + t.y * w, color.z + t.z * w, color.w + t.w * w);
        }
    }
    return code == IMAGE || code == IMAGE_LINEAR || code == IMAGE_CUBIC ? make_float3(color.x, color.y, color.z)
        : make_float3(1, 1, 1) * color.w;
}
#ifdef EXTENDED
__device__ float iesCubic(float a, float b, float c, float d, float x) { // Catmull-Rom between b and c
    return 0.5f * (((d + 3.0f * (b - c) - a) * x + (2.0f * a - 5.0f * b + 4.0f * c - d)) * x + (c - a)) * x + b;
}
OP op_IES(const Shading& x, const Op& op, float3 a) { // I(h, v), v = acos(-a.z), h = atan2(a.x, a.y) + pi: 0 outside
    // the table, else cubic over v per column, then over h; past an end its wrapped neighbour where flagged, else it
    const float* p = (const float*)(x.scene.texels + op.texel); // Its counts and wraps, angles and intensities
    const int hn = int(p[0]), vn = int(p[1]), wraps = int(p[2]);
    const float *h = p + 3, *v = h + hn, *in = v + vn;
    if (!(dot(a, a) > 0)) return make_float3(0, 0, 0);
    const float3 d = normalize(a);
    const float va = acosf(fminf(fmaxf(-d.z, -1.0f), 1.0f)), ha = atan2f(d.x, d.y) + PI;
    if (va < v[0] || va >= v[vn - 1] || ha < h[0] || ha >= h[hn - 1]) return make_float3(0, 0, 0);
    int i = 0, j = 0;
    while (h[i + 1] < ha) ++i;
    while (v[j + 1] < va) ++j;
    const float hf = (ha - h[i]) / (h[i + 1] - h[i]), vf = (va - v[j]) / (v[j + 1] - v[j]);
    const auto column = [&](int k) {
        const float* r = in + k * vn;
        return iesCubic(j > 0 ? r[j - 1] : wraps & 2 ? r[1] : r[j], r[j], r[j + 1],
            j + 2 < vn ? r[j + 2] : wraps & 4 ? r[vn - 2] : r[j + 1], vf);
    };
    const float b = column(i), c = column(i + 1);
    const float f = iesCubic(i > 0 ? column(i - 1) : wraps & 1 ? column(hn - 2) : b, b, c,
        i + 2 < hn ? column(i + 2) : wraps & 1 ? column(1) : c, hf);
    return make_float3(1, 1, 1) * fmaxf(f, 0);
}
#endif
OP op_NORMAL_MAP(const Shading& x, float3 a) {
    const float3 n = transform(x.scene, tangentToWorldNormalMap(a * 2 - make_float3(1, 1, 1), x.tbn), 2, x.info);
    return isfinite(dot(n, n)) ? n : x.normal;
}
OP op_ADD(float3 a, float3 b) { return a + b; }
OP op_SUBTRACT(float3 a, float3 b) { return a - b; }
OP op_MULTIPLY(float3 a, float3 b) { return a * b; }
OP op_DOT_PRODUCT(float3 a, float3 b) { return make_float3(1, 1, 1) * dot(a, b); }
OP op_MAXIMUM(float3 a, float3 b) { return each(a, b, [](float a, float b) { return fmaxf(a, b); }); }
OP op_LOGARITHM(float3 a, float3 b) { return each(a, b, logarithm); }
OP op_MULTIPLY_ADD(float3 a, float3 b, float3 c) { return a * b + c; }
OP op_SELECT(float3 c, float3 a, float3 b) {
    return make_float3(c.x != 0 ? a.x : b.x, c.y != 0 ? a.y : b.y, c.z != 0 ? a.z : b.z);
}
OP op_DIVIDE(float3 a, float3 b) { return safeDivide(a, b); }
OP op_SNAP(float3 a, float3 b) {
    const float3 q = safeDivide(a, b);
    return make_float3(floorf(q.x) * b.x, floorf(q.y) * b.y, floorf(q.z) * b.z);
}
OP op_BOX(float3 a, float3 b) { return box(a, b.x); }
OP op_BRICK(float3 a, float3 b, float3 c, float3 d) { return brick(a, b, c, d); }
OP op_MAGIC(float3 a, float3 b) { return magic(a, b); }
OP op_VORONOI(float3 a, float3 b, float3 c, float3 d, float3 e) { return fractalVoronoi(a, b, c, d, e); }
OP op_WHITE_NOISE(float3 a, float3 b) { return white(a, int(b.x), b.y != 0, b.z); }
OP op_NOISE(float3 a, float3 b, float3 c, float3 d) { return make_float3(1, 1, 1) * fractal(a, b, c, d.x, d.y); }
OP op_POWER(float3 a, float3 b) { return each(a, b, power); }
OP op_EXPONENT(float3 a) { return each(a, [](float a) { return expf(a); }); }
OP op_MINIMUM(float3 a, float3 b) { return each(a, b, [](float a, float b) { return fminf(a, b); }); }
OP op_LESS_THAN(float3 a, float3 b) { return each(a, b, [](float a, float b) { return float(a < b); }); }
OP op_FLOOR(float3 a) { return each(a, [](float a) { return floorf(a); }); }
OP op_MODULO(float3 a, float3 b) { return each(a, b, [](float a, float b) { return b != 0 ? fmodf(a, b) : 0; }); }
// Reduced exactly
OP op_SINE(float3 a) { return each(a, [](float a) { return sinpif(a * INV_PI); }); }
OP op_COSINE(float3 a) { return each(a, [](float a) { return cospif(a * INV_PI); }); }
OP op_TANGENT(float3 a) { return each(a, [](float a) { return sinpif(a * INV_PI) / cospif(a * INV_PI); }); }
OP op_ARCSINE(float3 a) { return each(a, [](float a) { return asinf(fminf(fmaxf(a, -1), 1)); }); }
OP op_ARCCOSINE(float3 a) { return each(a, [](float a) { return acosf(fminf(fmaxf(a, -1), 1)); }); }
OP op_ARCTANGENT(float3 a) { return each(a, [](float a) { return atanf(a); }); }
OP op_ARCTAN2(float3 a, float3 b) { return each(a, b, [](float a, float b) { return atan2f(a, b); }); }
OP op_SINH(float3 a) { return each(a, [](float a) { return sinhf(a); }); }
OP op_COSH(float3 a) { return each(a, [](float a) { return coshf(a); }); }
OP op_TANH(float3 a) { return each(a, [](float a) { return tanhf(a); }); }
OP op_CROSS_PRODUCT(float3 a, float3 b) { return cross(a, b); }
OP op_RGB_TO_HSV(float3 a) { return toHsv(a); }
OP op_HSV_TO_RGB(float3 a) { return fromHsv(a); }
OP op_RGB_TO_HSL(float3 a) { return toHsl(a); }
OP op_HSL_TO_RGB(float3 a) { return fromHsl(a); }
OP op_ROTATE(float3 v, float3 k, float3 angle) { // Around the unit axis by the angle, as Rodrigues'
    const float c = cospif(angle.x * INV_PI), s = sinpif(angle.x * INV_PI);
    return v * c + cross(k, v) * s + k * (dot(k, v) * (1 - c));
}
// Image coordinates (u, v) of a direction; with rows (its texel), v a sky table's row, as equirectangular()
OP op_EQUIRECTANGULAR(const Op& op, float3 d) {
    const float v = 0.5f + atan2f(d.z, sqrtf(d.x * d.x + d.y * d.y)) / PI;
    return make_float3(0.5f - atan2f(d.y, d.x) / (2 * PI), op.texel ? (0.5f + 128 * (1 + cbrtf(2 * v - 1))) / 257
        : v, 0);
}
OP op_MIRROR_BALL(float3 a) { // Image coordinates of a direction on a mirror ball
    float3 d = a / (length(a) > 0 ? length(a) : 1) - make_float3(0, 1, 0);
    d = d / (d.y < 0 ? 2 * sqrtf(-0.5f * d.y) : 1);
    return make_float3(0.5f * (d.x + 1), 0.5f * (d.z + 1), 0);
}
OP op_DIELECTRIC(float3 a, float3 b) { return make_float3(1, 1, 1) * fresnel(fabsf(a.x), 1, b.x); }
#undef OP
#define CASE(code) case code: if (!used(code)) break;
// An operation on a and b, each on the stack, the step's own value or read from a slot; the n on the stack replaced
#define BINARY(name) CASE(name) { const unsigned c = op->code; \
    const bool own = c & IMMEDIATE, from = c & FROM, left = c & LEFT, first = c & FIRST; \
    float3* const p = top - 2 + own + from; \
    const float3 a = own && left ? op->value : from && first ? saved[c >> 8 & 31] : *p; \
    const float3 b = own && !left ? op->value : from && !first ? saved[c >> 8 & 31] : top[-1]; \
    top = p + 1, top[-1] = op_##name(a, b); } break;
#ifdef NATIVE // The scene's native programs, compiled with it (native.h)
#include "native.cuh"
#endif
// Values and slots followed by slope() (Python's), few, as on each thread's stack
constexpr int SLOPES = 10, SLOPE_SLOTS = 4;
#ifdef MAPPED_CASTERS
// Derivatives of a program's values along its point's s, t and the length of the segment arriving (shade() SLOPED):
// of the stack's and slots' values, of the operands before a step and the stack's height then, the raw normal, and
// the edge a Bump's shift moves the point along (0 none) and the derivative of its offset by the length over the
// edge's; of up to two Bumps the height's slopes halfway along the step, the next one's place and whether this pass
// keeps them
struct Slopes { float3 d[SLOPES][3], kept[SLOPE_SLOTS][3], in[5], raw; int at, axis, bump;
    float along, middle[2][2]; bool halfway; };
__device__ void slope(Slopes& s, const Shading& x, const Op& op, float3* stack, int top, const float3* saved);
#define SLOPED_KIND , bool SLOPED = false
#define SLOPED_GIVEN , Slopes* slopes = nullptr
#define SHADED shade<HOT, SLOPED>
#define SLOPES_ON , slopes
#else
#define SLOPED_KIND
#define SLOPED_GIVEN
#define SHADED shade<HOT>
#define SLOPES_ON
constexpr bool SLOPED = false;
#endif
// Surface the program resolves to at the point; at a hot call site, counted, and a native program's own code if any;
// SLOPED, its values' derivatives too
#if defined(NATIVE) && defined(REGEN_MODULE) // The interpreter once for all of a regenerating program's call sites: of
#define INTERPRETER_APART // the materials without native code, a hundredth of the hot calls
#endif
#ifdef INTERPRETER_APART
template <bool SLOPED> __device__ __noinline__ Surface interpreted(const Scene& scene, unsigned program, float3 normal,
    SlangMatrix<float, 3, 3> tbn, Point point, float3 incoming, bool backfacing, Ray ray, Info info, // Its own copies
    float material SLOPED_GIVEN) {
    Shading x{scene, program, normal, tbn, point, incoming, backfacing, ray, info, material};
    x.at(point);
#else
template <bool HOT = false SLOPED_KIND> __device__ SHADE_INLINE Surface shade(const Scene& scene, unsigned program,
    float3 normal, SlangMatrix<float, 3, 3> tbn, const Point& point, float3 incoming, bool backfacing, const Ray& ray,
    const Info& info, float material = 0 SLOPED_GIVEN) {
    Shading x{scene, program, normal, tbn, point, incoming, backfacing, ray, info, material};
    x.at(point);
#ifdef NATIVE // Counted no more once native
    if (HOT) switch (program) { NATIVE_CASES }
#else
    if (HOT) atomicAdd(scene.calls + program, 1u);
#endif
#endif
    float3 stack[SLOPED ? SLOPES : STACK], *top = stack, saved[SLOPED ? SLOPE_SLOTS : SLOTS]; // SLOPED, the normal
    float diffuse_roughness = 0;
    int left = 0; const Op* back = nullptr; // Runs its loop has left, from back: its values in the last slots, 0 done
    for (const Op* op = scene.ops + program; op->code; ++op) { const unsigned code = op->code & CODE;
#ifdef MAPPED_CASTERS
        if constexpr (SLOPED) {
            slopes->at = int(top - stack);
            for (int k = 0; k < 5; ++k) slopes->in[k] = top - stack >= 5 - k ? top[k - 5] : make_float3(0, 0, 0);
        }
#endif
        // Asked before the switch, whose compile a case more turns over in scenes without the step too
#if defined(EXTENDED) && (defined(NATIVE) || defined(OCCLUSION_STEP)) // It calls out: in programs apart (Makefile)
        if (used(OCCLUSION) && code == OCCLUSION) {
            --top; top[-1] = op_OCCLUSION(x, top[-1], *top);
        } else
#endif
        if (used(ROUGH_DIFFUSE) && code == ROUGH_DIFFUSE) {
            diffuse_roughness = top[-1].y;
        } else
        switch (code) {
        CASE(PUSH) *top++ = op->value; break;
        CASE(STORE) saved[op->texel] = top[-1]; break;
        CASE(LOAD) *top++ = saved[op->texel]; break;
        CASE(LOOP) top -= op->width, left = op->texel, back = op; // A loop's first carried values, then each run's
            for (unsigned i = 0; i < op->width; ++i) saved[SLOTS - 1 - i] = top[i];
            break;
        CASE(NEXT) top -= op->width; for (unsigned i = 0; i < op->width; ++i) saved[SLOTS - 1 - i] = top[i];
            if (--left > 0 && saved[SLOTS - 1].x == 0) op = back;
            break;
        CASE(CARRIED) *top++ = saved[SLOTS - 1 - op->texel]; break;
        CASE(SPECULAR) break;
        CASE(TRANSLUCENT) break;
        CASE(SHEEN) break;
        CASE(ANISOTROPIC) break;
        CASE(PHASE) break;
        CASE(VELVET) break;
        CASE(TOON) break;
        CASE(DISPERSION) break;
        CASE(COAT) break;
        CASE(SUBSURFACE) break;
        CASE(DENSE) break;
        CASE(ROUGH_GLASS) break;
        CASE(METAL) break;
        CASE(RAY_LENGTH) break;
        CASE(CLOSURES) break;
        CASE(HAIR) top[-1] = op_HAIR(x, top[-1]); break;
        CASE(UV) *top++ = op_UV(x); break;
        CASE(GENERATED) *top++ = op_GENERATED(x); break;
        CASE(OBJECT) *top++ = op_OBJECT(x); break;
        CASE(TRANSFORM) --top; top[-1] = op_TRANSFORM(x, top[-1], *top); break;
        case CAMERA_POINT: case WINDOW:
            if (!used(CAMERA_POINT) && !used(WINDOW)) break;
            *top++ = op_CAMERA_POINT(x, code); break;
        CASE(VERTEX_COLOR) *top++ = op_VERTEX_COLOR(x); break;
        CASE(VERTEX_ALPHA) *top++ = op_VERTEX_ALPHA(x); break;
        CASE(OBJECT_INFO) top[-1] = op_OBJECT_INFO(x, top[-1]); break;
#ifdef EXTENDED
        CASE(TRIANGLE) top[-1] = op_TRIANGLE(x, top[-1]); break;
        CASE(IES) top[-1] = op_IES(x, *op, top[-1]); break;
        CASE(FOOTPRINT) *top++ = op_FOOTPRINT(x); break;
        CASE(NOISE_EXTRA) top -= 3; top[-1] = op_NOISE_EXTRA(top[-1], top[0], top[1], top[2]); break;
        CASE(HAIR_INFO) top[-1] = op_HAIR_INFO(x, top[-1]); break;
#endif
        CASE(INSTANCER) top[-1] = op_INSTANCER(x, top[-1]); break;
        CASE(NORMAL) *top++ = op_NORMAL(x); break;
        CASE(POSITION) *top++ = op_POSITION(x); break;
        CASE(SHIFT) op_SHIFT(x, top[-1]); break; // Pushes its own point's index before the height there
        CASE(SHIFTED) --top; top[-1] = *top; op_SHIFTED(x); break;
        CASE(BUMP) top -= 4; top[-1] = op_BUMP(x, top[-1], top[0], top[1], top[2], top[3]); break;
        CASE(INCOMING) *top++ = op_INCOMING(x); break;
        CASE(BACKFACING) *top++ = op_BACKFACING(x); break;
        CASE(LIGHT_PATH) top[-1] = op_LIGHT_PATH(x, top[-1]); break;
        CASE(BAKED) top[-1] = op_BAKED(x, *op, top[-1]); break;
        CASE(GRID) top[-1] = op_GRID(x, *op, top[-1]); break;
        case IMAGE: case ALPHA: case IMAGE_LINEAR: case ALPHA_LINEAR: case IMAGE_CUBIC: case ALPHA_CUBIC:
            if (!used(IMAGE) && !used(ALPHA) && !used(IMAGE_LINEAR) && !used(ALPHA_LINEAR) && !used(IMAGE_CUBIC)
                && !used(ALPHA_CUBIC)) break;
            top[-1] = op_IMAGE(x, code, *op, top[-1]); break;
        CASE(NORMAL_MAP) top[-1] = op_NORMAL_MAP(x, top[-1]); break;
        BINARY(ADD)
        BINARY(SUBTRACT)
        BINARY(MULTIPLY)
        BINARY(DOT_PRODUCT)
        BINARY(MAXIMUM)
        BINARY(LOGARITHM)
        CASE(MULTIPLY_ADD) top -= 2; top[-1] = op_MULTIPLY_ADD(top[-1], top[0], top[1]); break;
        CASE(SELECT) top -= 2; top[-1] = op_SELECT(top[-1], top[0], top[1]); break;
        BINARY(DIVIDE)
        CASE(SNAP) --top; top[-1] = op_SNAP(top[-1], *top); break;
        CASE(BOX) --top; top[-1] = op_BOX(top[-1], *top); break;
        CASE(BRICK) top -= 3; top[-1] = op_BRICK(top[-1], top[0], top[1], top[2]); break;
        CASE(MAGIC) --top; top[-1] = op_MAGIC(top[-1], *top); break;
        CASE(VORONOI) top -= 4; top[-1] = op_VORONOI(top[-1], top[0], top[1], top[2], top[3]); break;
        CASE(WHITE_NOISE) --top; top[-1] = op_WHITE_NOISE(top[-1], *top); break;
        CASE(NOISE) top -= 3; top[-1] = op_NOISE(top[-1], top[0], top[1], top[2]); break;
        BINARY(POWER)
        CASE(EXPONENT) top[-1] = op_EXPONENT(top[-1]); break;
        BINARY(MINIMUM)
        BINARY(LESS_THAN)
        CASE(FLOOR) top[-1] = op_FLOOR(top[-1]); break;
        BINARY(MODULO)
        CASE(SINE) top[-1] = op_SINE(top[-1]); break;
        CASE(COSINE) top[-1] = op_COSINE(top[-1]); break;
        CASE(TANGENT) top[-1] = op_TANGENT(top[-1]); break;
        CASE(ARCSINE) top[-1] = op_ARCSINE(top[-1]); break;
        CASE(ARCCOSINE) top[-1] = op_ARCCOSINE(top[-1]); break;
        CASE(ARCTANGENT) top[-1] = op_ARCTANGENT(top[-1]); break;
        BINARY(ARCTAN2)
        CASE(SINH) top[-1] = op_SINH(top[-1]); break;
        CASE(COSH) top[-1] = op_COSH(top[-1]); break;
        CASE(TANH) top[-1] = op_TANH(top[-1]); break;
        BINARY(CROSS_PRODUCT)
        CASE(RGB_TO_HSV) top[-1] = op_RGB_TO_HSV(top[-1]); break;
        CASE(HSV_TO_RGB) top[-1] = op_HSV_TO_RGB(top[-1]); break;
        CASE(RGB_TO_HSL) top[-1] = op_RGB_TO_HSL(top[-1]); break;
        CASE(HSL_TO_RGB) top[-1] = op_HSL_TO_RGB(top[-1]); break;
        CASE(ROTATE) top -= 2; top[-1] = op_ROTATE(top[-1], top[0], top[1]); break;
        CASE(EQUIRECTANGULAR) top[-1] = op_EQUIRECTANGULAR(*op, top[-1]); break;
        CASE(MIRROR_BALL) top[-1] = op_MIRROR_BALL(top[-1]); break;
        CASE(DIELECTRIC) --top; top[-1] = op_DIELECTRIC(top[-1], *top); break;
    }
#ifdef MAPPED_CASTERS
    if constexpr (SLOPED) if (slope(*slopes, x, *op, stack, int(top - stack), saved); op->code & LAST) break;
#endif
    if (op->code & KEEP) saved[op->code >> 13 & 31] = top[-1]; } // A result kept in its slot
#ifdef MAPPED_CASTERS
    if constexpr (SLOPED) return slopes->raw = stack[0], Surface{normalize(stack[0])};
    else
#endif
    return {normalize(stack[0]), stack[1], stack[2].x, stack[3].x, stack[4], stack[5].x, stack[6].x, stack[7],
        stack[8].x, stack[9].x, stack[10], stack[11].x, stack[12],
        used(TRANSLUCENT) && top - stack > 13 ? stack[13] : make_float3(0, 0, 0),
        used(SHEEN) && top - stack > 15 ? stack[14] : make_float3(0, 0, 0),
        used(SHEEN) && top - stack > 15 ? stack[15].x : 0.5f, used(ANISOTROPIC) && top - stack > 18 ? stack[16].x : 0,
        used(ANISOTROPIC) && top - stack > 18 ? stack[17].x : 0,
        used(ANISOTROPIC) && top - stack > 18 ? stack[18] : make_float3(0, 0, 0),
        used(MEDIUM) && top - stack > 19 ? stack[19] : make_float3(0, 0, 0),
        used(HAIR) && top - stack > 20 ? stack[20] : make_float3(0, 0, 0),
        used(PHASE) && top - stack > 21 ? stack[21].x : 0, used(VELVET) && top - stack > 22 ? stack[22].x : 0,
        used(TOON) && top - stack > 23 ? stack[23] : make_float3(0, 0, 0),
        (used(DISPERSION) || used(THIN)) && top - stack > 24 ? stack[24].x : 0,
        used(COAT) && top - stack > 27 ? stack[25] : make_float3(0, 0.03f, 1.5f),
        used(COAT) && top - stack > 27 ? stack[26] : make_float3(1, 1, 1),
        used(COAT) && top - stack > 27 ? stack[27] : make_float3(0, 0, 0),
        diffuse_roughness};
}
#ifdef INTERPRETER_APART // Counted no more once native
template <bool HOT = false SLOPED_KIND> __device__ SHADE_INLINE Surface shade(const Scene& scene, unsigned program,
    float3 normal, SlangMatrix<float, 3, 3> tbn, const Point& point, float3 incoming, bool backfacing, const Ray& ray,
    const Info& info, float material = 0 SLOPED_GIVEN) {
    Shading x{scene, program, normal, tbn, point, incoming, backfacing, ray, info, material};
    x.at(point);
    if (HOT) switch (program) { NATIVE_CASES }
    return interpreted<SLOPED>(scene, program, normal, tbn, point, incoming, backfacing, ray, info, material SLOPES_ON);
}
#endif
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
#ifdef EXTENDED
// Of the hit's triangle in the world, none off one: its face normal toward the ray, the hit's parameters u and v along
// its edges from vertex 0, P = v0 + u (v1 - v0) + v (v2 - v0) => dP/du = v1 - v0, dP/dv = v2 - v0
__device__ __noinline__ float3 triangled(const Scene& scene, const Point& point, bool backfacing, int output) {
    if (point.triangle == NONE || STRAND(scene, point.instance)) return make_float3(0, 0, 0);
    const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
    return output == 0 ? vertex.face() * (backfacing ? -1.0f : 1.0f) : output == 1 ? make_float3(point.s, point.t, 0)
        : vertex[output - 1] - vertex[0];
}
#endif
// Instance of a triangle by its number in the scene's order
__device__ unsigned owner(const Scene& scene, unsigned number) { return scene.materials[number].hidden >> 1; }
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
// Surface of an instance's triangle at its barycentrics; at a hot call site, as there; SLOPED, with its derivatives
template <bool HOT = false SLOPED_KIND> __device__ __forceinline__ Surface shade(const Scene& scene, unsigned instance,
    unsigned triangle, float s, float t, float3 normal, float3 direction, const Ray& ray, bool emission = false,
    unsigned other = NONE SLOPED_GIVEN) { // Or another program at the hit: a closure's
    const Material& material = scene.materials[key(scene, instance, triangle)];
    unsigned program = other != NONE ? other : emission ? material.emission : material.program;
#ifdef EXTENDED
    if (!SLOPED && STRAND(scene, instance)) { // A strand's segment, its frame along its axis and normal
        const Instance& placed = scene.instances[instance];
        float3 n, along;
        const float3 o = strandPoint(scene, triangle, make_float2(s, t), n, along);
        const float4* root = scene.strands + 3 * scene.segments[2 * triangle + 1]; // Its UV and color, and generated
        const float* space = placed.texspace; // point by its emitter's texture space
        return shade<HOT>(scene, program, normal, makeMatrix<float, 3, 3>(along, cross(n, along), n), Point{root[1].x,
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
    return SHADED(scene, program, normal,
        tangentSpace(scene.tangents + 3 * triangle, normalize(a + (b - a) * s + (c - a) * t), s, t),
        at(scene, instance, triangle, s, t), -direction,
        dot(vertex.face(), direction) > 0, cone, object, scene.passes[triangle] SLOPES_ON);
}
#ifdef MAPPED_CASTERS
// transform()'s modes 2 and 5 before they normalize: v by the inverse of the axes' transpose, or by their transpose
__device__ float3 unnormalized(const Info& info, float3 v, int mode) {
    const float* a = info.axes;
    const float3 x = make_float3(a[0], a[1], a[2]), y = make_float3(a[3], a[4], a[5]);
    const float3 z = make_float3(a[6], a[7], a[8]);
    return mode == 5 ? make_float3(dot(x, v), dot(y, v), dot(z, v))
        : (cross(y, z) * v.x + cross(z, x) * v.y + cross(x, y) * v.z) / dot(x, cross(y, z));
}
// The derivatives of a step's result from its operands' as they were before it, along s, t and the length: exact where
// it is a function of the point's barycentrics, the length and its operands alone; a step none follows for, NaN
__device__ void slope(Slopes& s, const Shading& x, const Op& op, float3* stack, int top, const float3* saved) {
    const unsigned code = op.code & CODE, slot = op.code >> 8 & 31;
    const bool own = op.code & IMMEDIATE, from = op.code & FROM, left = op.code & LEFT, first = op.code & FIRST;
    const int o = s.at; // The stack's height before the step
    const float3 zero = make_float3(0, 0, 0), nan = make_float3(NAN, NAN, NAN);
    const auto in = [&](int k) { return s.in[k - o + 5]; }; // The value at k before the step
    float3 (*d)[3] = s.d, r[3] = {nan, nan, nan}; // Its result's
    const Point& p = x.point;
    const Scene& scene = x.scene;
    const Instance& instance = scene.instances[p.instance];
    const unsigned triangle = p.triangle;
    // Of a value linear in the barycentrics, its corners'; at a shifted point along the length too
    const auto affine = [&](float3 a0, float3 a1, float3 a2) {
        r[0] = a1 - a0, r[1] = a2 - a0, r[2] = s.axis == 1 ? r[0] * s.along : s.axis == 2 ? r[1] * s.along : zero;
    };
    const auto unit = [](float3 n, float3 change, float inverse) { return (change - n * dot(n, change)) * inverse; };
    const auto normal = [&] { // The point's smooth normal's, as smoothNormal() interpolates it, unmoved by a shift
        const Corners n = cornerNormals(scene.normals, instance, triangle);
        const float inverse = 1 / length(n[0] + (n[1] - n[0]) * p.s + (n[2] - n[0]) * p.t);
        r[0] = unit(x.normal, n[1] - n[0], inverse), r[1] = unit(x.normal, n[2] - n[0], inverse), r[2] = zero;
    };
    switch (code) {
    case SPECULAR: case TRANSLUCENT: case SHEEN: case ANISOTROPIC: case PHASE: case VELVET: case TOON:
    case DISPERSION: case COAT: case CLOSURES: case LOOP: case NEXT: return; // Marks, and loops' moves
    case STORE: for (int k = 0; k < 3; ++k) s.kept[op.texel][k] = d[top - 1][k]; return;
    case LOAD: for (int k = 0; k < 3; ++k) r[k] = s.kept[op.texel][k]; break;
    case PUSH: case LESS_THAN: case FLOOR: r[0] = r[1] = r[2] = zero; break;
    case UV: {
        const float2* uv = scene.uvs + 3 * triangle;
        affine(make_float3(uv[0].x, uv[0].y, 0), make_float3(uv[1].x, uv[1].y, 0), make_float3(uv[2].x, uv[2].y, 0));
    } break;
    case POSITION: { const Corners c = corners(scene.vertices, instance, triangle); affine(c[0], c[1], c[2]); } break;
    case GENERATED: { const float3* g = scene.generated + 3 * triangle; affine(g[0], g[1], g[2]); } break;
    case OBJECT: { const float3* g = scene.objects + 3 * triangle; affine(g[0], g[1], g[2]); } break;
    case VERTEX_COLOR: case VERTEX_ALPHA: {
        const float4* c = scene.colors + 3 * triangle;
        const auto pick = [&](float4 v) { return code == VERTEX_ALPHA ? make_float3(1, 1, 1) * v.w
            : make_float3(v.x, v.y, v.z); };
        affine(pick(c[0]), pick(c[1]), pick(c[2]));
    } break;
    case NORMAL: normal(); break;
    case SHIFT: { // To a point along an edge, its offset 1e-4 max(length, 1e-3) over the edge's length (shifted())
        const Corners c = corners(scene.vertices, instance, triangle);
        s.axis = int(in(o - 1).x), s.along = (x.ray.length > 1e-3f ? 1e-4f : 0) / length(c[s.axis] - c[0]);
    } return; // Its index left on the stack
    case SHIFTED: for (int k = 0; k < 3; ++k) r[k] = d[o - 1][k]; s.axis = 0; break;
    case IMAGE_LINEAR: case IMAGE_CUBIC: { // Of its texels' weights, at full resolution; its value by them too, as the
        // hardware's filter, whose weights have 8 bits, would scatter one solution's walks
        const float3 a = in(o - 1);
        const bool repeat = (op.height >> 24 & 3) == 0, cubic = code == IMAGE_CUBIC;
        const float width = op.width & 0xFFFFF, height = op.height & 0xFFFFFF;
        const float px = (repeat ? wrap(a.x) : a.x) * width - 0.5f, py = (repeat ? wrap(a.y) : a.y) * height - 0.5f;
        const float fx = px - floorf(px), fy = py - floorf(py);
        const int n = cubic ? 4 : 2, i = int(floorf(px)) - cubic, j = int(floorf(py)) - cubic;
        float3 value = zero, du = zero, dv = zero;
        for (int k = 0; k < n * n; ++k) {
            const float4 t = texel(scene, op, op.height >> 31 ? scene.images[2 * op.texel] : 0, i + k % n, j + k / n);
            const float3 c = make_float3(t.x, t.y, t.z);
            const float wx = cubic ? spline(fx, k % n) : k % n ? fx : 1 - fx;
            const float wy = cubic ? spline(fy, k / n) : k / n ? fy : 1 - fy;
            value = value + c * (wx * wy);
            du = du + c * ((cubic ? splineSlope(fx, k % n) : k % n ? 1 : -1) * wy * width);
            dv = dv + c * ((cubic ? splineSlope(fy, k / n) : k / n ? 1 : -1) * wx * height);
        }
        stack[top - 1] = value;
        for (int k = 0; k < 3; ++k) r[k] = du * d[o - 1][k].x + dv * d[o - 1][k].y;
    } break;
    case NOISE: { // By the noise's own steps on its point and w, of their derivatives; its scales and kind constant
        const auto at = [&](int i, int c) {
            const auto of = [c](float3 v) { return c == 0 ? v.x : c == 1 ? v.y : v.z; };
            return Sloped(of(in(i)), make_float3(of(d[i][0]), of(d[i][1]), of(d[i][2])));
        };
        const Sloped n = fractal(Sloped3{at(o - 4, 0), at(o - 4, 1), at(o - 4, 2)}, in(o - 3), in(o - 2), at(o - 1, 0),
            int(in(o - 1).y));
        r[0] = make_float3(1, 1, 1) * n.d.x, r[1] = make_float3(1, 1, 1) * n.d.y, r[2] = make_float3(1, 1, 1) * n.d.z;
    } break;
    case BUMP: { // op_BUMP's normal, but its height's gain along either edge integrated from its exact slopes, by
        // Simpson's rule over the step: as a difference of nearly equal heights its rounding would hide each solution
        // among many beside it. The slopes halfway are those a first pass kept, at half the length arriving
        const Corners c = corners(scene.vertices, instance, triangle);
        const float3 n = in(o - 5), strength = in(o - 1), eu = c[1] - c[0], ev = c[2] - c[0];
        const float iu = 1 / length(eu), iv = 1 / length(ev), step = 1e-4f * fmaxf(x.ray.length, 1e-3f);
        // Per unit of length: at the shifted points by how the gains grow with the length, 1e-4 of which is their
        // offset
        const float u0 = d[o - 4][0].x * iu, v0 = d[o - 4][1].x * iv;
        const float u1 = d[o - 3][2].x / 1e-4f, v1 = d[o - 2][2].x / 1e-4f;
        float* middle = s.middle[s.bump++ & 1];
        if (s.halfway) middle[0] = u1, middle[1] = v1;
        float hu = (u0 + 4 * middle[0] + u1) / 6, hv = (v0 + 4 * middle[1] + v1) / 6;
        const float grow = x.ray.length > 1e-3f ? 1 / x.ray.length : 0, keep = fmaxf(strength.x, 0);
        const float3 u = eu * iu, v = ev * iv, rx = cross(v, n), ry = cross(n, u);
        const float det = dot(u, rx), sign = det > 0 ? 1 : det < 0 ? -1 : 0;
        // Where the slopes at both ends alone sum to a gain over 15 MANIFOLD_EPS off, Simpson's may err by one: they
        // jump in between, as at a texel's edge, or wave within the step. There the difference itself, and where half the
        // length is under 1 mm, whose shifts no longer grow with it
        if (x.ray.length <= 2e-3f || (fabsf(hu - (u0 + u1) / 2) * length(rx) + fabsf(hv - (v0 + v1) / 2) * length(ry))
            * fabsf(strength.y) > 1.5e-4f * fabsf(det))
            hu = (in(o - 3).x - in(o - 4).x) / step, hv = (in(o - 2).x - in(o - 4).x) / step;
        const float3 bent = n * fabsf(det) - (hu * rx + hv * ry) * (strength.y * sign);
        const float3 b = dot(bent, bent) > 0 ? normalize(bent) : n;
        const float3 m = b * keep + n * (1 - keep), unbent = stack[top - 1] = normalize(m);
        for (int k = 0; k < 3; ++k) { // The gains' exact derivatives, along the length by the step's growth
            const float3 dn = d[o - 5][k], drx = cross(v, dn), dry = cross(dn, u);
            const float du = k == 2 ? (u1 - hu) * grow : (d[o - 3][k].x - d[o - 4][k].x) / step;
            const float dv = k == 2 ? (v1 - hv) * grow : (d[o - 2][k].x - d[o - 4][k].x) / step;
            const float3 dbent = dn * fabsf(det) + n * (sign * dot(u, drx))
                - (du * rx + hu * drx + dv * ry + hv * dry) * (strength.y * sign);
            r[k] = dot(bent, bent) > 0 ? unit(unbent, unit(b, dbent, 1 / length(bent)) * keep + dn * (1 - keep),
                1 / length(m)) : dn;
        }
    } break;
    case ADD: case SUBTRACT: case MULTIPLY: case DIVIDE: case DOT_PRODUCT: case CROSS_PRODUCT: case MAXIMUM:
    case MINIMUM: { // As BINARY reads its operands
        const int at = o - 2 + own + from;
        const float3 a = own && left ? op.value : from && first ? saved[slot] : in(at);
        const float3 b = own && !left ? op.value : from && !first ? saved[slot] : in(o - 1), q = stack[top - 1];
        for (int k = 0; k < 3; ++k) {
            const float3 da = own && left ? zero : from && first ? s.kept[slot][k] : d[at][k];
            const float3 db = own && !left ? zero : from && !first ? s.kept[slot][k] : d[o - 1][k];
            r[k] = code == ADD ? da + db : code == SUBTRACT ? da - db : code == MULTIPLY ? da * b + a * db
                : code == DIVIDE ? safeDivide(da - q * db, b) : code == CROSS_PRODUCT ? cross(da, b) + cross(a, db)
                : code == DOT_PRODUCT ? make_float3(1, 1, 1) * (dot(da, b) + dot(a, db))
                : code == MAXIMUM ? op_SELECT(op_LESS_THAN(a, b), db, da) : op_SELECT(op_LESS_THAN(b, a), db, da);
        }
    } break;
    case MULTIPLY_ADD:
        for (int k = 0; k < 3; ++k) r[k] = d[o - 3][k] * in(o - 2) + in(o - 3) * d[o - 2][k] + d[o - 1][k];
        break;
    case SELECT: for (int k = 0; k < 3; ++k) r[k] = op_SELECT(in(o - 3), d[o - 2][k], d[o - 1][k]); break;
    case TRANSFORM: { // Affine but where it normalizes (modes 2 and 5)
        const int mode = int(in(o - 1).x);
        for (int k = 0; k < 3; ++k)
            r[k] = mode == 2 || mode == 5 ? unit(stack[top - 1], unnormalized(x.info, d[o - 2][k], mode),
                1 / length(unnormalized(x.info, in(o - 2), mode)))
                : transform(scene, d[o - 2][k], mode < 2 ? 1 : mode < 5 ? 4 : mode < 8 ? 7 : 9, x.info);
    } break;
    case NORMAL_MAP: { // tbn's rows: the tangent, linear in the barycentrics, its bitangent and the object's normal
        const float3 v = in(o - 1) * 2 - make_float3(1, 1, 1), n = stack[top - 1];
        const float3 tangent = x.tbn.rows[0], bitangent = x.tbn.rows[1], on = x.tbn.rows[2];
        const float3 m = tangent * v.x + bitangent * v.y + on * v.z, mapped = transform(scene, m, 2, x.info);
        if (!isfinite(dot(mapped, mapped))) { normal(); break; } // Its fallback, the smooth normal
        const float4* t = scene.tangents + 3 * triangle;
        const float3* corner = scene.normals + 3 * triangle;
        const float3 a = objectNormal(scene, instance, corner[0]), b = objectNormal(scene, instance, corner[1]);
        const float3 c = objectNormal(scene, instance, corner[2]);
        const float inverse = 1 / length(a + (b - a) * p.s + (c - a) * p.t), w = t[0].w;
        for (int k = 0; k < 3; ++k) {
            const float3 dt = k == 2 ? zero
                : make_float3(t[k + 1].x - t[0].x, t[k + 1].y - t[0].y, t[k + 1].z - t[0].z);
            const float3 dn = k == 2 ? zero : unit(on, (k ? c : b) - a, inverse), dv = d[o - 1][k] * 2;
            const float3 dm = tangent * dv.x + dt * v.x + bitangent * dv.y
                + (cross(dn, tangent) + cross(on, dt)) * (w * v.y) + on * dv.z + dn * v.z;
            r[k] = unit(n, unnormalized(x.info, dm, 2), 1 / length(unnormalized(x.info, m, 2)));
        }
    } break;
    }
    for (int k = 0; k < 3; ++k) d[top - 1][k] = r[k];
    if (op.code & KEEP) for (int k = 0; k < 3; ++k) s.kept[op.code >> 13 & 31][k] = r[k];
}
#endif

// ReSTIR PT Enhanced (Lin, Kettunen and Wyman 2026), paths in primary sample space

// Random streams besides the per vertex ones
constexpr unsigned STREAM_JITTER = 192u; // A custom camera's uniforms, white
// A path's own variables, drawn at its origin as noise.slang's NOISE_ ones
constexpr unsigned NOISE_CAMERA_X = 14u, NOISE_LENS_X = 15u;

// Camera and primary hit of a pixel
struct Domain {
    float3 x0;
    float3 x1;
    Hit hit;
    float width, spread;
    float2 raster; // A custom camera's raster point of the sample, else (-1, -1)
#ifdef EXTENDED
    float3 throughput; // A custom camera's sample's, else one
#endif
};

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
// Gone: how far the ray came straight from the surface it left last, which a soft lamp's disk faces, told the lamps'
// intersection as a layer before the start; past a layer hidden from the ray as well
__device__ Hit traverse(const Scene& scene, float3 origin, float3 direction, float far, float& distance,
    unsigned skip = NONE, float near = MARGIN, unsigned mask = 255 & ~LAMPED, float gone = 0) {
    const float back = skip == NONE || skip > scene.count ? 0 : near;
    unsigned layer = __float_as_uint(used(LAMP) && gone > back ? back - gone : -INFINITY);
    // Traverse only; hit data is read from the hit object below.
    optixTraverse(scene.handle, origin - direction * back, direction, back == 0 ? near : 0, far + back, 0.0f, mask,
        skip == NONE ? OPTIX_RAY_FLAG_DISABLE_ANYHIT : OPTIX_RAY_FLAG_NONE, 0, 1, 0, skip, layer);
    if (!optixHitObjectIsHit()) return {NONE};
    distance = optixHitObjectGetRayTmax() - back;
    // Barycentrics from the first two attributes
    const unsigned instance = optixHitObjectGetInstanceIndex(), triangle = optixHitObjectGetPrimitiveIndex();
    return {scene.instances[instance].first + triangle, instance,
        make_float2(__uint_as_float(optixHitObjectGetAttribute_0()), __uint_as_float(optixHitObjectGetAttribute_1()))};
}

// Next layer past the triangle after at distance at, by distance then index; at becomes its distance; known: the
// first one, at itself the distance of the ray's nearest hit
__device__ Hit nextLayer(const Scene& scene, float3 origin, float3 direction, float far, float& at, unsigned after,
    unsigned mask = 255 & ~LAMPED, bool known = false) {
    unsigned layer = __float_as_uint(at) - known, gather = __float_as_uint(INFINITY), index = NONE, u, v, instance;
    if (!known) {
        optixTraverse(scene.handle, origin, direction, at * (1 - 4.76837158203125e-7f), far, 0.0f, mask,
            OPTIX_RAY_FLAG_NONE, 0, 1, 0, after, layer, gather, index, u, v, instance);
        if (!optixHitObjectIsHit()) return {NONE};
        at = optixHitObjectGetRayTmax();
#ifdef EXTENDED
        if (used(CURVES)) // The hit itself, as the short ray may meet a strand's a rounding off t, or not at all
            index = optixHitObjectGetInstanceId() + optixHitObjectGetPrimitiveIndex(),
            instance = optixHitObjectGetInstanceIndex(),
            u = optixHitObjectGetAttribute_0(), v = optixHitObjectGetAttribute_1();
#endif
    }
    gather = __float_as_uint(at);
    optixTraverse(scene.handle, origin, direction, at * (1 - 4.76837158203125e-7f), at * (1 + 4.76837158203125e-7f), 0.0f,
        mask, OPTIX_RAY_FLAG_NONE, 0, 1, 0, after, layer, gather, index, u, v, instance);
    if (index == NONE) return {NONE};
    return {scene.instances[instance].first + index - scene.instances[instance].key, instance,
        make_float2(__uint_as_float(u), __uint_as_float(v))};
}

// Strands' and lamps' hit group record: the scene's instances, segments, points and lamps
struct HitData { const Instance* instances; const unsigned* segments; const float4* points, * lamps; };
// A lamp of the lamps' instance, met as the walk's rays meet it
extern "C" __global__ void __intersection__lamp() {
    const float4* lamp = ((const HitData*)optixGetSbtDataPointer())->lamps + 4 * optixGetPrimitiveIndex();
    const float layer = __uint_as_float(optixGetPayload_1()); // traverse()'s gone, below 0, or a layer of nextLayer()'s
    const float3 dir = optixGetWorldRayDirection(), a = make_float3(lamp[1].x, lamp[1].y, lamp[1].z);
    const float3 n = cross(a, make_float3(lamp[2].x, lamp[2].y, lamp[2].z));
    // A flat one before the face it lies on, by that much off it
    const float before = lamp->w < 0 ? -lamp->w * length(n) / fmaxf(dot(dir, n), 1e-3f * length(n)) : 0;
    const float t = rayLight({make_float3(lamp->x, lamp->y, lamp->z), 0, {}, 0, fmaxf(lamp->w, 0)}, lamp[1], lamp[2],
        {optixGetWorldRayOrigin(), dir}, optixGetRayTmax() + before, layer < 0 && layer > -INFINITY ? -layer : 0);
    if (t < 4294967296.0f && t - before > optixGetRayTmin() && t - before < optixGetRayTmax())
        optixReportIntersection(t - before, 0);
}
#ifdef EXTENDED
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
        if (instance.world == STRANDS && other < instance.count
            && data.segments[2 * (instance.first + other) + 1] == at[1]
            && data.segments[2 * (instance.first + other)] - at[0] + 1 <= 2) optixIgnoreIntersection();
    }
#endif
    const float at = __uint_as_float(optixGetPayload_1());
    if (at < 0) { // traverse()'s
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

// Uniform point of the aperture, squeezed horizontally by ratio
// Disk: CDF(radius) = radius^2 / aperture^2 = u => radius = aperture * sqrt(u)
// Polygon: a blade's triangle of height aperture * cos(half), its width 2 * x * tan(half) growing with x
// CDF(x) = x^2 / (aperture * cos(half))^2 = u => x = radius * cos(half), y uniform across the width
// => y = radius * (2 * (sector - floor(sector)) - 1) * sin(half)
static __device__ __forceinline__ float2 aperture(const Lens& lens, float2 lens_uv) {
    float angle = 2 * PI * lens_uv.x;
    float radius = lens.aperture * sqrtf(lens_uv.y), x = radius, y = 0;
    if (lens.blades >= 3) {
        const float sector = angle * lens.blades / (2 * PI), half = PI / lens.blades;
        x = radius * cosf(half), y = radius * (2 * (sector - floorf(sector)) - 1) * sinf(half);
        angle = 2 * half * floorf(sector) + lens.rotation;
    }
    return make_float2((x * cosf(angle) - y * sinf(angle)) / lens.ratio, x * sinf(angle) + y * cosf(angle));
}
__device__ float2 aperture(const Lens& lens, unsigned seed) { return aperture(lens, drawPair(seed, NOISE_LENS_X)); }

// Nearest forward hit of a ray with the world volume's box past the camera's far plane, up to POW32, NONE if missed
__device__ Hit hitBox(const Scene& scene, float3 origin, float3 direction) {
    const Instance& box = scene.instances[scene.box];
    Hit best = {NONE};
    float far = 4294967296.0f;
    for (unsigned k = 0; k < box.count; ++k) {
        const unsigned tri = box.first + k;
        const Corners c = corners(scene.vertices, box, tri);
        const float3 e1 = c[1] - c[0], e2 = c[2] - c[0], p = cross(direction, e2);
        const float det = dot(e1, p);
        if (det == 0) continue;
        const float inv = 1 / det;
        const float3 s = origin - c[0];
        const float u = dot(s, p) * inv;
        const float3 q = cross(s, e1);
        const float v = dot(direction, q) * inv;
        const float t = dot(e2, q) * inv;
        if (u >= -1e-5f && v >= -1e-5f && u + v <= 1 + 1e-5f && t > 0 && t < far) {
            const float cu = fminf(fmaxf(u, 0.0f), 1.0f);
            far = t, best = {tri, scene.box, make_float2(cu, fminf(fmaxf(v, 0.0f), 1.0f - cu))};
        }
    }
    return best;
}

// Camera and primary hit of a pixel by its seed's jitter and lens point, or by both centers; on a miss x1 is one along
// the ray. A DLSS frame's samples all at its offset from their centers
__device__ Domain pixelDomain(const Scene& scene, VIEWING(camera), int pixel, uint3 size, unsigned seed,
    float2 offset, bool center = false) {
    unsigned state = stream(seed, STREAM_JITTER);
    const bool dlss = used(DLSS_GUIDED) && scene.settings.denoise == 3;
    const float2 jitter = dlss ? make_float2(0.5f - offset.x, 0.5f - offset.y)
        : center ? make_float2(0.5f, 0.5f) : drawPair(seed, NOISE_CAMERA_X);
    const float x = pixel % size.x + jitter.x;
    const float y = pixel / size.x + jitter.y;
    const float3 plane = camera.x * (2 * x / size.x - 1) + camera.y * (1 - 2 * y / size.y) + camera.z;
    float3 direction = camera.lens.ortho ? normalize(cross(camera.y, camera.x)) : normalize(plane);
    float3 origin = camera.lens.ortho ? camera.origin + plane : camera.origin;
#ifdef EXTENDED
    const float u = x / size.x + cameraProjection.shift[0], v = 1 - y / size.y + cameraProjection.shift[1];
    const bool custom = PANORAMIC(camera) && cameraProjection.type == CUSTOM_CAMERA;
    if (PANORAMIC(camera) && !custom) direction = normalize(world(camera, panorama(cameraProjection, u, v)));
    bool blind = PANORAMIC(camera) && !custom && !panoramaSees(cameraProjection, u, v); // Off a fisheye's circle or a
    // mirror ball's disc: black
    float3 through = make_float3(1, 1, 1);
    if (custom) { // Its program's ray at the raster point u, v up from the bottom left and three uniforms, from its
        // space (x right, y up, z forward) into the world's by the panorama frame's (x forward, y left, z up)
        const Point raster = {u, v, {}, {}, {}, make_float3(u, v, 0), 0, 0, NONE, 0};
        const float3 sample = make_float3(random(&state), random(&state), random(&state));
        const Surface lens = shade(scene, unsigned(cameraProjection.range[0]), sample, SlangMatrix<float, 3, 3>{},
            raster, sample, false, Ray{true, false, LOBE_NONE, 0, 0}, Info{{}, {}, 0, 0, {1, 0, 0, 0, 1, 0, 0, 0, 1}});
        origin = camera.origin + world(camera, make_float3(lens.albedo.z, -lens.albedo.x, lens.albedo.y));
        direction = normalize(world(camera, make_float3(lens.normal.z, -lens.normal.x, lens.normal.y)));
        blind = lens.emissive.x == 0 && lens.emissive.y == 0 && lens.emissive.z == 0 || !isfinite(dot(direction,
            direction));
        through = lens.emissive;
    }
#endif
    if (camera.lens.aperture > 0 && !center) {
        const float2 point = aperture(camera.lens, seed);
        const float3 offset = normalize(camera.x) * point.x + normalize(camera.y) * point.y;
        const float3 forward = normalize(cross(camera.y, camera.x));
        direction = normalize(direction * (camera.lens.focus / dot(direction, forward)) - offset);
        origin = origin + offset;
    }
    const float along = PANORAMIC(camera) ? 1 : dot(direction, normalize(cross(camera.y, camera.x))); // Clipped: from
    // the near plane to the far, along a panorama's rays
    origin = origin + direction * (camera.lens.near / along);
    float reach = (camera.lens.far - camera.lens.near) / along;
#ifdef EXTENDED
    if (blind) reach = 0;
#endif
    const float3 start = origin;
    float at = 0;
    Hit hit = traverse(scene, origin, direction, reach, at);
    // Past hidden surfaces layer by layer, from an ulp short of a hidden first hit
    for (bool first = true; hit.triangle != NONE && scene.materials[key(scene, hit)].hidden & 1; first = false) {
        if (first) at = __uint_as_float(__float_as_uint(at) - 1);
        hit = nextLayer(scene, origin, direction, reach, at, first ? NONE : key(scene, hit));
    }
    // Past clip_end, intersect only the enclosing world volume box so sky rays still integrate world media
    if (used(WORLD) && hit.triangle == NONE && reach > 0 && scene.box != NONE && scene.settings.medium != NONE)
        hit = hitBox(scene, origin, direction);
    float3 end = start + direction;
    if (hit.triangle != NONE) {
        end = hitPosition(scene, scene.vertices, hit);
        const float distance = length(end - start);
        end = end - (end - start) * (retreat(scene, hit, start, distance) / distance);
    }
    // A pixel's cone: from the lens a point spreading by the angle the pixel spans, orthographic a pixel wide
    const float across = 2 * length(camera.x) / size.x;
#ifdef EXTENDED // A panorama's by its pixel's span, a custom camera's a radian's share of a pixel
    return {start, end, hit, camera.lens.ortho ? across : 0, camera.lens.ortho ? 0 : blind ? -1 // Blind: -1
        : custom ? 1.0f / size.x : PANORAMIC(camera) ? spread(cameraProjection, u, v, 1.0f / size.x, 1.0f / size.y)
        : across / length(plane), custom ? make_float2(u, v) : make_float2(-1, -1), through};
#else
    return {start, end, hit, camera.lens.ortho ? across : 0, camera.lens.ortho ? 0 : across / length(plane),
        make_float2(-1, -1)};
#endif
}

// World: equirectangular texture along the direction; world 1 on the lamps'
__device__ float3 environment(const Scene& scene, float3 direction, const Ray& ray, unsigned world = 0) {
    const Point point = {0.5f - atan2f(direction.y, direction.x) / (2 * PI),
        0.5f + atan2f(direction.z, sqrtf(direction.x * direction.x + direction.y * direction.y)) / PI, direction,
        direction, make_float4(0, 0, 0, 0), direction, 0, 0, NONE};
    return shade<true>(scene, scene.materials[scene.count + world].program, direction, SlangMatrix<float, 3, 3>{},
        point, -direction, false, ray, Info{{}, {}, 0, 0, {1, 0, 0, 0, 1, 0, 0, 0, 1}}).emissive;
}

// Scattering and extinction coefficients and Henyey-Greenstein g of a medium, none by default
using Medium = FKMedium;
// Of the volume filling the inside of a surface, behind its faces
__device__ Medium volume(const Surface& surface) {
    return {surface.scatter * surface.density,
        (surface.scatter + make_float3(1, 1, 1) - surface.absorption) * surface.density, surface.phase};
}
// Of the volume behind a face of an instance's triangle: of one varying or alone (bit 16), its material's key, else NONE
__device__ unsigned fills(const Scene& scene, unsigned instance, unsigned triangle) {
    return used(MEDIUM) && (scene.instances[instance].majorant != 0
        || scene.materials[key(scene, instance, triangle)].opaque & 16) ? key(scene, instance, triangle) : NONE;
}
// Whether a face bounds a volume: shaded dense, or always of a varying one
__device__ bool encloses(const Scene& scene, const Surface& surface, unsigned instance) {
    return used(DENSE) && (surface.density > 0 || used(MEDIUM) && scene.instances[instance].majorant != 0);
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
    const Surface surface = shade<true>(scene, scene.materials[material].program, -direction,
        makeMatrix<float, 3, 3>(make_float3(1, 0, 0), make_float3(0, 1, 0), -direction), point, -direction, false, ray,
        instance.info);
    glow = surface.glow;
    return volume(surface);
}
// Medium entered leaving a volume through the face of hit at p: none through its inner shell (bit 32), a cavity it
// encloses; else its parent's at p; else the world's inside its box, else none. Of one that varies
// its value at p, whose key outsideFills() gives
__device__ Medium outside(const Scene& scene, Hit hit, float3 p) {
    const unsigned instance = hit.instance, parent = scene.instances[instance].parent;
    float3 glow;
    if (used(MEDIUM) && scene.materials[key(scene, hit)].opaque & 32) return Medium{};
    if (used(MEDIUM) && parent != NONE)
        return inside(scene, parent, p, make_float3(0, 0, 1), Ray{false, false, LOBE_NONE, 0.0f, 0.0f}, glow);
    if (!used(WORLD) || scene.box == NONE || instance == scene.box) return Medium{};
    const unsigned first = scene.instances[scene.box].first;
    return volume(shade(scene, scene.box, first, 0, 0, cornerNormals(scene.normals, scene.instances[scene.box],
        first)[0], make_float3(0, 0, 1), Ray{false, false, LOBE_NONE, 0.0f, 0.0f}));
}
// The key of the medium outside() enters where it varies, the parent's, a varying world's box too, which a path goes on
// tracked by past the face; else NONE
__device__ unsigned outsideFills(const Scene& scene, Hit hit) {
    const unsigned parent = scene.instances[hit.instance].parent;
    return used(MEDIUM) && !(scene.materials[key(scene, hit)].opaque & 32) && parent != NONE
        && scene.instances[owner(scene, parent)].majorant != 0 ? parent : NONE;
}

// Light a shaded occluder passes toward the light: FlexKernels' occluderTransmittance of its material
__device__ __forceinline__ float3 occluding(float3 toward, const Surface& surface) {
    return occluderTransmittance(toward, surface.normal, BSDFMaterial{
        .albedo = surface.albedo, .roughness = surface.roughness, .metallic = surface.metallic,
        .transmission = surface.transparency, .ior = surface.ior,
        .sheen = used(SHEEN) ? float3(surface.sheen) : make_float3(0, 0, 0),
        .sheen_roughness = used(SHEEN) ? float(surface.sheen_roughness) : 0.5f,
        .anisotropy = used(ANISOTROPIC) ? float(surface.anisotropy) : 0.0f,
        .anisotropic_rotation = used(ANISOTROPIC) ? float(surface.anisotropic_rotation) : 0.0f,
        .tangent = used(ANISOTROPIC) ? float3(surface.tangent) : make_float3(0, 0, 0),
        .velvet = used(VELVET) ? float(surface.velvet) : 0.0f,
        .toon = used(TOON) ? float3(surface.toon) : make_float3(0, 0, 0),
        .coat = used(COAT) ? surface.coat.x : 0, .coat_roughness = used(COAT) ? surface.coat.y : 0.03f,
        .coat_ior = used(COAT) ? surface.coat.z : 1.5f,
        .coat_tint = used(COAT) ? float3(surface.coat_tint) : make_float3(1, 1, 1),
        .coat_normal = used(COAT) ? float3(surface.coat_normal) : make_float3(0, 0, 0)}, surface.coverage);
}
// Light the layer at a hit passes of a ray along toward, its surface as the ray sees it given
__device__ __forceinline__ float3 throughLayer(const Scene& scene, Hit hit, float3 n, float3 toward, const Ray& ray,
    const Surface& surface) {
    float3 through = occluding(toward, surface);
    const Op* table = scene.ops + scene.materials[key(scene, hit)].program;
    if (used(CLOSURES) && (table->code & CODE) == CLOSURES) { // A mix's closures, each passing by its own IOR,
        through = make_float3(0, 0, 0); // times its weight, as the walk's closures each refract by their own
        for (unsigned k = 0; k < table->height; ++k) {
            const float weight = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, ray,
                false, table[k].width).emissive.x;
            if (weight > 0)
                through = through + occluding(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y,
                    n, toward, ray, false, table[k].texel)) * weight;
        }
    }
    return through;
}
// A layer's surface as a ray sees it and the light it passes, one copy for the rays few scenes trace: a copy in each of
// their functions, the shading three times in every one, made OptiX's compile take twice the memory
static __device__ __noinline__ float3 throughApart(const Scene& scene, Hit hit, float3 n, float3 toward, const Ray& ray,
    Surface& surface) {
    surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, ray);
    return throughLayer(scene, hit, n, toward, ray, surface);
}
// Light a hit passes for the Depth pass: transparent/portal closures by occluding(), any other by 1 - coverage
__device__ __forceinline__ float3 depthPass(float3 toward, const Surface& surface, bool clear) {
    return clear ? occluding(toward, surface)
        : make_float3(1 - surface.coverage, 1 - surface.coverage, 1 - surface.coverage);
}
static __device__ __noinline__ float3 depthThrough(const Scene& scene, Hit hit, float3 n, float3 toward, const Ray& ray,
    bool clear) {
    const Op* table = scene.ops + scene.materials[key(scene, hit)].program;
    if (used(CLOSURES) && (table->code & CODE) == CLOSURES) {
        float3 through = make_float3(0, 0, 0);
        for (unsigned k = 0; k < table->height; ++k) {
            const float weight = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, ray,
                false, table[k].width).emissive.x;
            if (weight > 0)
                through = through + depthPass(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y,
                    n, toward, ray, false, table[k].texel), (table[k].code & CLEAR_CLOSURE) != 0) * weight;
        }
        return through;
    }
    return depthPass(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, ray), clear);
}
// A camera ray's Depth, as Blender tells it: of the first surface it meets whose alpha, 1 less the mean it passes of a
// ray, is the view layer's threshold or more, any where that is 0, past volumes' own faces; along the view, a
// panorama's from the camera; 0 where it meets none
static __device__ float depthOf(const Scene& scene, const Domain& dom) {
    const float3 dir = normalize(dom.x1 - dom.x0), forward = normalize(cross(scene.camera.y, scene.camera.x));
    const bool panoramic = PANORAMIC(scene.camera);
    const float far = (scene.camera.lens.far - scene.camera.lens.near) / (panoramic ? 1 : dot(dir, forward));
    float at = length(dom.x1 - dom.x0);
    for (Hit hit = dom.hit; hit.triangle != NONE; hit = nextLayer(scene, dom.x0, dir, far, at, key(scene, hit))) {
        const Material& material = scene.materials[key(scene, hit)];
        if (material.hidden & 1 || hit.instance == scene.box || material.opaque & VOLUME_ONLY) continue;
        if (scene.threshold > 0 && !(material.opaque & 1)) {
            const float3 n = smoothNormal(scene, hit);
            const Ray ray{true, false, LOBE_NONE, 0, at};
            const float3 through = depthThrough(scene, hit, n, dir, ray, (material.opaque & DEPTH_CLEAR) != 0);
            if (1 - (through.x + through.y + through.z) / 3 < scene.threshold) continue;
        }
        const float3 p = dom.x0 + dir * at - scene.camera.origin;
        return panoramic ? length(p) : dot(p, forward);
    }
    return 0;
}
// One call body for passing_hook across occluded() so each instantiation keeps a single copy; zero-medium skips inline
static __device__ __noinline__ float3 passMediumCall(const Medium& medium, uint2 filling, float3 from, float3 toward,
    float a, float b, unsigned& state, const Ray& ray) {
    float3 dropped = make_float3(0, 0, 0);
    return passing_hook({medium.scatter, medium.extinction, medium.g}, filling, from, toward, a, b, &state,
        MediumRay{ray.camera, ray.lobe, unsigned(ray.depth), ray.length, ray.width}, false, &dropped);
}
static __device__ __forceinline__ float3 passMedium(const Medium& medium, uint2 filling, float3 from, float3 toward,
    float a, float b, unsigned& state, const Ray& ray) {
    if ((!used(MEDIUM) || (filling.x == NONE && filling.y == NONE))
        && medium.extinction.x == 0 && medium.extinction.y == 0 && medium.extinction.z == 0)
        return make_float3(1, 1, 1);
    return passMediumCall(medium, filling, from, toward, a, b, state, ray);
}
// Whether a shadow ray is blocked; transmitted: the light passing its occluders and media. SMS's segments take medium
// and filling by reference (Medium&, uint2&), as the ray leaves them; APART its layers' shading (throughApart)
template <bool APART = false, class M = Medium, class F = uint2>
__device__ __forceinline__ bool occluded(const Scene& scene, float3 from, float3 toward, float left, M medium,
    F filling, unsigned& state, const Ray& ray, float3& transmitted, unsigned skip = NONE, unsigned rays = SHADOWS,
    unsigned veils = 0) {
    const unsigned veil = used(VEILED) ? veils : 0; // Bits of opaque: past what has none of them
    const bool castless = !APART && used(SHADOWLESS) && rays == 0;
    const unsigned mask = veil ? VEILS : castless ? SHADOWS : rays;
    bool entered = false;
    float before = 0, at = 0, occluder, layers = 0; // Those passed, each a transparent pass to the next
    const bool shadow = !(rays & ~SHADOWS); // Else a segment of SMS's, whose layers and volumes a path's ray meets
    transmitted = make_float3(1, 1, 1);
    if (castless && !used(DENSE)) return false;
    // First hit from the start, lifted off its surface, a hair vertex's segment skipped;
    // where it lets light through, an instance blocking all light past it blocks the ray before any medium is
    // tracked or layer shaded, else the layers start at it, whose distance is known: no ray more than finding it anew
    Hit first = traverse(scene, from, toward, left, at, skip, 0, mask);
    if (first.triangle != NONE && (veil || castless || !(scene.materials[key(scene, first)].opaque & 1))) {
        if (!castless && (!used(VEILED) || mask == SHADOWS)) { // Not where the ray passes what may block shadow rays
            optixTraverse(scene.handle, from, toward, at * (1 - 4.76837158203125e-7f), left, 0.0f, BLOCKERS,
                OPTIX_RAY_FLAG_DISABLE_ANYHIT | OPTIX_RAY_FLAG_TERMINATE_ON_FIRST_HIT, 0, 1, 0);
            if (optixHitObjectIsHit()) return true;
        }
        // The hit itself where the short ray loses a strand's, as nextLayer() keeps it
        const Hit again = nextLayer(scene, from, toward, left, at, NONE, mask, true);
        if (!used(CURVES) || again.triangle != NONE && key(scene, again) <= key(scene, first)) first = again;
    }
    for (Hit hit = first; ; before = at, hit = nextLayer(scene, from, toward, left, at, key(scene, hit), mask)) {
        const bool end = hit.triangle == NONE;
        const unsigned opaque = end ? 0 : scene.materials[key(scene, hit)].opaque;
        const bool veiled_skip = !end && veil && (!(opaque & veil) || opaque & 2);
        if (!end && !veiled_skip && !castless && (opaque & 1)) return true;  // Shading it would pass nothing
        occluder = used(RAY_LENGTH) ? at : at - before; // As Light Path tells it, from the ray's start
        const bool leaves = !end && !veiled_skip && dot(faceNormal(scene, hit), toward) > 0;
        // The first face of a body that hides from a path's rays and is left, never entered: the ray starts within it
        const bool within = !end && !veiled_skip && veil && leaves && !entered;
        if (!end && !veiled_skip) entered = true;
        if (within) before = 0, filling.y = opaque & 16 ? fills(scene, hit.instance, hit.triangle) : NONE;
        const bool hidden_vol = !end && !veiled_skip && !(opaque & 16) && (opaque & 8 && shadow);
        if (end || !hidden_vol || !leaves)
            transmitted = transmitted * passMedium(medium, filling, from, toward, before, end ? left : at, state, ray);
        if (end) return false;
        if (veiled_skip) continue;
        if (opaque & 16) {  // A volume alone's face: past it its second slot alone changes, entered or left; one
            // hidden from shadows leaves it as it is. One slot: one entered inside another replaces it
            if (!(opaque & 8 && shadow))
                filling.y = !leaves ? fills(scene, hit.instance, hit.triangle)
                    : veil ? NONE : scene.instances[hit.instance].parent;
            continue;
        }
        if (hidden_vol) {  // A volume hidden from shadows: its faces and medium pass them whole
            medium = leaves && !veil ? outside(scene, hit, from + toward * at) : Medium{};
            filling.x = leaves && !veil ? outsideFills(scene, hit) : NONE;
            continue;
        }
        if (castless && !used(SUBSURFACE) && scene.instances[hit.instance].world != 1) continue;
        const float3 n = smoothNormal(scene, hit);
        const Ray shadowed{ray.camera && shadow, shadow, ray.lobe, ray.depth + 1 + (used(RAY_LENGTH)
            ? layers++ * 65536 : 0), occluder};
        Surface surface; float3 through;
        if constexpr (APART) through = throughApart(scene, hit, n, toward, shadowed, surface);
        else surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, shadowed);
        if (within && encloses(scene, surface, hit.instance)) {
            const Medium held = volume(surface);
            transmitted = transmitted * passMedium(held, make_uint2(fills(scene, hit.instance, hit.triangle), NONE),
                from, toward, 0, at, state, ray);
        }
        if (!castless) {
            if constexpr (!APART) through = throughLayer(scene, hit, n, toward, shadowed, surface);
            transmitted = transmitted * through;
        }
        if (encloses(scene, surface, hit.instance)) {
            medium = !leaves ? volume(surface) : veil ? Medium{} : outside(scene, hit, from + toward * at);
            filling.x = !leaves ? fills(scene, hit.instance, hit.triangle) : veil ? NONE : outsideFills(scene, hit);
        }
        if (rgb_to_greyscale(transmitted) <= 0)
            return true;
    }
}

// Medium the camera is in; filling: its material's key if varying, else NONE, and the volume alone's it is in
__device__ __forceinline__ Medium cameraMedium(const Scene& scene, float3 direction, float distance, uint2& filling) {
    const Hit held = scene.settings.medium == NONE ? Hit{NONE} : owned(scene, scene.settings.medium);
    const Medium medium = held.triangle == NONE ? Medium{} : volume(shade(scene, held.instance, held.triangle, 0, 0,
        cornerNormals(scene.normals, scene.instances[held.instance], held.triangle)[0], direction,
        Ray{true, false, LOBE_NONE, 0.0f, distance}));
    const Hit alone = scene.settings.alone == NONE ? Hit{NONE} : owned(scene, scene.settings.alone);
    filling = make_uint2(held.triangle == NONE ? NONE : fills(scene, held.instance, held.triangle),
        alone.triangle == NONE ? NONE : fills(scene, alone.instance, alone.triangle));
    return medium;
}

// The walk as direct callables the passes call, one per replay; their records hold the scene the hooks
// read: the first pass's, the pass's; then the shift's, the pass's and the anchor's
static __device__ FKDomain fkDomain(const Domain& dom);
#if !defined(REGEN_MODULE) && !defined(WAVE_MODULE) && !defined(BDPT_MODULE)
extern "C" __device__ Shift __direct_callable__first(const Domain* dom, const Reservoir* r, float scale,
    Selection* sel) {
    return walk_hook(fkDomain(*dom), *r, false, scale, sel);
}
extern "C" __device__ Shift __direct_callable__walk(const Domain* dom, const Reservoir* r, float scale, Selection*) {
    Selection none; // Selects nothing: a replay reads of it alone that it doesn't sum
    none.sums = false;
    return walk_hook(fkDomain(*dom), *r, true, scale, &none);
}
#endif

// Pixel coordinates a camera sees a position at
__device__ float2 project(VIEWING(camera), float3 position, uint3 size) {
    const float3 d = position - camera.origin;
#ifdef EXTENDED
    if (PANORAMIC(camera) && cameraProjection.type == CUSTOM_CAMERA) return make_float2(-1, -1); // None to reproject
    if (PANORAMIC(camera)) {
        const float2 uv = unpanorama(cameraProjection, local(camera, d));
        return make_float2((uv.x - cameraProjection.shift[0]) * size.x,
            (1 - uv.y + cameraProjection.shift[1]) * size.y);
    }
#endif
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

#if !defined(REGEN_MODULE) && !defined(WAVE_MODULE) && !defined(BDPT_MODULE) // Every raygen but the regenerating,
// wave and bidirectional ones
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
// Its frame's bit 30 set, the world instead at each texel center of a band of rows of its grid, from the frame's row
// phi = 2 * PI * (x + 0.5) / environmentWidth, theta = PI * (y + 0.5) / environmentHeight
// direction = (-sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta))
// => u = 0.5 - atan2(direction.y, direction.x) / (2 * PI) = phi / (2 * PI), v = 1 - theta / PI, row 0 the zenith
extern "C" __global__ void __raygen__lights() {
    const unsigned triangle = optixGetLaunchIndex().x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    if (scene.frame >> 30 & 1) {
        const uint3 p = optixGetLaunchIndex();
        const float phi = 2 * PI * (p.x + 0.5f) / scene.environmentWidth;
        const float theta = PI * ((scene.frame & 0xFFFFFF) + p.y + 0.5f) / scene.environmentHeight;
        const float3 c = environment(scene, make_float3(-sinf(theta) * cosf(phi), sinf(theta) * sinf(phi),
            cosf(theta)), Ray{false, false, LOBE_NONE, 2, 0}); // At the depth and lobe its sky samples see it
        scene.bakeTexels[p.y * scene.environmentWidth + p.x] = make_float4(c.x, c.y, c.z, 0);
        return;
    }
    Material& material = scene.materials[triangle];
    const Hit light = owned(scene, triangle);
    if (!(material.emitted > 0) || scene.instances[light.instance].world == STRANDS) return; // Sampled by no light
    material.emitted = meanEmission_hook(triangle, material.emitted);
}

// Initial candidates: path trees of the pixel's primary hits, and the radiance seen right there
extern "C" __global__ void __raygen__initial() { restir_initial_hook(optixGetLaunchIndex()); }

// Denoiser input of the pixel and the motion of what it sees since the last denoised frame; its guides the means of its
// paths' (guide in adapter.cuh), the normal the world's for OptiX; for DLSS, as Cycles' filter_guiding_preprocess_to_
// surface has them, the albedo tonemapped x / (1 + x), the normal the camera's (x right, y up, z forward)
extern "C" __global__ void __raygen__denoise() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    float4 sum = scene.accumulation[index];
    if (used(DISPERSION)) { // Joined with what the light parts by, a mean of its own samples
        const float4 parting = scene.accumulation[(used(PASSED) ? 2 : 1) * size.x * size.y + index];
        const float share = parting.w > 0 ? fminf(sum.w, scene.sample) / parting.w : 0; // As main.cpp's join
        sum.x += parting.x * share, sum.y += parting.y * share, sum.z += parting.z * share;
    }
    scene.mean[index] = make_float4(sum.x / sum.w, sum.y / sum.w, sum.z / sum.w, 1.0f);
    const Domain dom = pixelDomain(scene, VIEW(scene.camera), index, size, index, scene.jitter);
    const Camera& last = scene.denoisedCamera;
#ifdef EXTENDED
    const Projection& lastProjection = scene.denoisedCameraProjection;
#endif
    const unsigned seen = dom.hit.triangle == NONE ? NONE : key(scene, dom.hit);
    const float3 before = dom.hit.triangle == NONE ? last.origin + dom.x1 - dom.x0
        : hitPosition(scene, scene.previousVertices, dom.hit);
    const float2 then = project(VIEW(last), before, size);
    scene.flow[index] = project(VIEW(scene.camera), dom.hit.triangle == NONE ? dom.x1
        : hitPosition(scene, scene.vertices, dom.hit), size) - then;
    const int x = int(floorf(then.x)), y = int(floorf(then.y));
    const float3 back = cross(last.x, last.y);
    scene.trust[index] = (PANORAMIC(scene.denoisedCamera) || dot(back, before - last.origin) * dot(back, last.z) > 0.0f)
        && x >= 0 && y >= 0 && x < int(size.x) && y < int(size.y) && scene.previousSeen[y * size.x + x] == seen;
    scene.seen[index] = seen;
    // DLSS's frame, of one sample: its albedo tonemapped, its normal the camera's
    if (used(DLSS_GUIDED) && scene.settings.denoise == 3) {
        const float4 n = scene.normal[index], w = scene.albedo[index];
        const float3 normal = make_float3(n.x, n.y, n.z), a = make_float3(fmaxf(w.x, 0), fmaxf(w.y, 0), fmaxf(w.z, 0));
        const Camera& now = scene.camera; // The albedo's negative channels, a dispersion's, none
        scene.albedo[index] = make_float4(a.x / (1 + a.x), a.y / (1 + a.y), a.z / (1 + a.z), w.w);
        scene.normal[index] = make_float4(dot(normal, normalize(now.x)), dot(normal, normalize(now.y)),
            dot(normal, normalize(cross(now.y, now.x))), n.w);
    }
}

// The temporal round of FlexKernels' shift queue: each pixel's neighbour stored and its jobs counted per bin, then
// queued bin after bin, then run over the queue, a launch index its job; then temporal reuse at the neighbour. Its
// count and queue unqueued here, as restir_temporal makes the shifts itself: no program
extern "C" __global__ void __raygen__temporal_shift() {
    const unsigned i = optixGetLaunchIndex().x;
    restir_temporal_shift_hook(make_uint3(i / 64, 0, 0), i % 64);
}
extern "C" __global__ void __raygen__temporal() { restir_temporal_hook(optixGetLaunchIndex()); }

// The spatial round of FlexKernels' shift queue: each pixel's jobs counted per bin, then queued bin after bin, then
// run over the queue, a launch index its job; then paired spatial reuse (Sec. 3). Its count and queue FlexKernels'
// own kernels (passes.cu), sharing a workgroup's memory: no program
extern "C" __global__ void __raygen__shift() { // From the job its record's items names on
    const unsigned i = ((const Scene*)optixGetSbtDataPointer())->items + optixGetLaunchIndex().x;
    restir_shift_hook(make_uint3(i / 64, 0, 0), i % 64);
}
extern "C" __global__ void __raygen__spatial() { restir_spatial_hook(optixGetLaunchIndex()); }
#elif defined(WAVE_MODULE) // The wave module: its raygen and the walk's callable, wave_hook inside it
// A wave of wavefront path regeneration, 1-D: thread t walks path t from its pixel's start (the sample's first wave) or
// path wavePerm[t] from its stored state, up to the loop head of vertex waveStop, where it stores its state and key;
// the walk in a direct callable, as the regular walk is, its record holding the same scene as the raygen's
extern "C" __device__ void __direct_callable__wave(unsigned path, unsigned resume, unsigned stop) {
    wave_hook(path, resume != 0, stop);
}
extern "C" __global__ void __raygen__wave() {
    const Scene& scene = *(const Scene*)optixGetSbtDataPointer();
    const uint3 idx = optixGetLaunchIndex();
    const unsigned t = idx.y * optixGetLaunchDimensions().x + idx.x;
    optixDirectCall<void, unsigned, unsigned, unsigned>(0, scene.waveResume ? scene.wavePerm[t] : t,
        scene.waveResume != 0, scene.waveStop);
}
#elif defined(BDPT_MODULE) // The bidirectional module: FlexKernels' bdpt over the pixels, each its own camera and
// light paths and their connections, the latter splatted onto the pixels they reach (adapter.cuh's fcptSplat)
// The bidirectional sample in a direct callable, its light and camera phases in two sibling callables so their stacks
// don't sum in one frame; its raygen calls the outer sample callable
template <unsigned N, class T> struct Param;
template <unsigned N, class R, class A, class... B> struct Param<N, R(A, B...)> : Param<N - 1, R(B...)> {};
template <class R, class A, class... B> struct Param<0, R(A, B...)> { using type = A; };
static __device__ __noinline__ float3 manifoldSampled(const void* v, unsigned seed, float3 throughput, float3 weight) {
    const unsigned guesses = ((const Scene*)optixGetSbtDataPointer())->settings.manifold;
    float3 sum = make_float3(0, 0, 0);
#pragma unroll 1 // As __direct_callable__manifold's
    for (unsigned k = 0; k < guesses; ++k)
        sum = sum + manifold_hook(*(const Param<0, decltype(manifold_hook)>::type*)v, seed + k * 0x9e3779b9u, throughput,
            weight);
    return sum / float(guesses);
}
static __device__ __noinline__ bool manifoldMet(const void* trail, float3 light, const FKHit* lit, unsigned seed) {
    return manifold_refound_hook(*(const Param<0, decltype(manifold_refound_hook)>::type*)trail, light, *lit, seed);
}
extern "C" __device__ unsigned __direct_callable__bdpt_light(unsigned seed, uint2 bundle, unsigned last, float scale,
    float share, float hero, float3 spectral_weight, unsigned parted, unsigned* parts,
    Param<9, decltype(bdpt_light_hook)>::type lights, Param<10, decltype(bdpt_light_hook)>::type start) {
    return bdpt_light_hook(seed, bundle, last, scale, share, hero, spectral_weight, parted != 0, parts, lights, start);
}
extern "C" __device__ void __direct_callable__bdpt_sample(const Param<0, decltype(bdpt_sample_hook)>::type* dom,
    unsigned seed, unsigned last, float share, unsigned count, Param<5, decltype(bdpt_sample_hook)>::type lights,
    const Param<6, decltype(bdpt_sample_hook)>::type* start, float hero, unsigned* parts, float3* color) {
    bdpt_sample_hook(*dom, seed, last, share, count, lights, *start, hero, parts, color);
}
extern "C" __device__ void __direct_callable__bdpt(uint3 index) { bdpt_hook(index); }
extern "C" __global__ void __raygen__bdpt() { optixDirectCall<void, uint3>(0, optixGetLaunchIndex()); }
#else
// A regenerating launch's initial pass, which takes its further paths, and its first walks, the walk's instance that
// regenerates: the regenerating module's alone
extern "C" __global__ void __raygen__regen() { restir_initial_regen_hook(optixGetLaunchIndex()); }
extern "C" __device__ Shift __direct_callable__regen(const Domain* dom, const Reservoir* r, float scale,
    Selection* sel) {
    return walk_regen_hook(fkDomain(*dom), *r, scale, sel);
}
#endif

#ifdef EXTENDED
// Share of the rays from the hit about the normal, by its cosine, that meet nothing shadow rays meet within a distance,
// as Blender's Ambient Occlusion of that many samples: p(direction) = cos / PI => their mean. Sample k of n lies at
// sin^2 = (k + u) / n, a golden step of azimuth on. Its random numbers are the hit's own, so a replayed or reused path,
// or a bump's shifted point, reads the same at a hit again; at a camera ray's its direction's too (view), as a pixel of
// a triangle ten million pixels wide holds few barycentrics. Volumes, the world's box among them, block none
__device__ __forceinline__ float occlusion(const OcclusionRays& rays) {
    const Scene& scene = *rays.scene;
    const Point& point = *rays.point;
    const float3 from = rays.from, normal = rays.normal, asked = rays.asked, view = rays.view;
    const float far = asked.x;
    const bool local = asked.y != 0;
    const int samples = int(asked.z);
    if (point.triangle == NONE || !(far > 0)) return 1; // The world and a volume's inside have none
    float3 u = white(make_float3(point.s, point.t, float(point.triangle)), 4, true, float(point.instance));
    if (dot(view, view) > 0) u = white(u + view, 3, true, 0); // Hashed anew, as their sums may cancel
    const float3 n = normalize(normal), x = normalize(cross(fabsf(n.x) > 0.5f ? make_float3(0, 1, 0)
        : make_float3(1, 0, 0), n)), y = cross(n, x);
    int open = 0;
    for (int k = 0; k < samples; ++k) {
        const float s = (k + u.x) / samples, r = sqrtf(s), turn = u.y + k * 0.618034f;
        const float phi = 2 * PI * (turn - floorf(turn));
        const float3 toward = normalize(x * (r * cosf(phi)) + y * (r * sinf(phi)) + n * sqrtf(fmaxf(1 - s, 0.0f)));
        float at = 0;
        Hit hit = traverse(scene, from, toward, far, at, key(scene, point.instance, point.triangle), 0, SHADOWS);
        while (hit.triangle != NONE && (local && hit.instance != point.instance || hit.instance == scene.box
            || scene.materials[key(scene, hit)].opaque & VOLUME_ONLY))
            hit = nextLayer(scene, from, toward, far, at, key(scene, hit), SHADOWS);
        open += hit.triangle == NONE;
    }
    return float(open) / samples;
}
// SMS's direct callable: FlexKernels' manifoldSample compiled once beside the walk that calls it (adapter.cuh), its
// record holding that walk's scene; none without MANIFOLD. The mean over the starting guesses asked, the first by the
// walk's own seed. Its vertex the type manifold_hook takes
template <class T> struct FirstParameter;
template <class R, class A, class... B> struct FirstParameter<R(A, B...)> { using type = A; };
extern "C" __device__ float3 __direct_callable__manifold(const FirstParameter<decltype(manifold_hook)>::type* v,
    unsigned seed, float3 throughput, float3 spectral_weight) {
    float3 sum = make_float3(0, 0, 0);
    if (!fcptManifoldUsed()) return sum;
#ifdef MAPPED_CASTERS
    const unsigned asked = ((const Scene*)optixGetSbtDataPointer())->settings.manifold;
    const unsigned guesses = params.guesses ? params.guesses : asked;
    seed += params.guess * 0x9e3779b9u;
#else
    const unsigned guesses = ((const Scene*)optixGetSbtDataPointer())->settings.manifold;
#endif
#pragma unroll 1 // One copy of the sampler, whose stack several would multiply past the GPU's
    for (unsigned k = 0; k < guesses; ++k)
        sum = sum + manifold_hook(*v, seed + k * 0x9e3779b9u, throughput, spectral_weight);
    return sum / float(guesses);
}
#if !defined(NATIVE) || defined(CASTERS)
// Whether SMS finds the light a path met past casters again, FlexKernels' manifoldAgain compiled once as well; no part
// of the programs compiled for a scene without casters
extern "C" __device__ unsigned __direct_callable__refound(const FirstParameter<decltype(manifold_refound_hook)>::type*
    trail, float3 light, const FKHit* lit, unsigned seed) {
    return fcptManifoldUsed() && manifold_refound_hook(*trail, light, *lit, seed);
}
#endif
#endif

// Fraction of the 17 x 17 neighborhood sharing each pixel's sample (Sec. 5): a kernel of passes.cu's, no program
#include "adapter.cuh"
extern "C" __device__ float3 __direct_callable__apart(const void* rays, unsigned veil) {
#ifdef EXTENDED
    if (used(OCCLUSION) && !veil) return make_float3(1, 1, 1) * occlusion(*(const OcclusionRays*)rays);
#endif
    return used(VEILED) ? fcptVeiled(*(const VeiledRays*)rays) : make_float3(1, 1, 1);
}
