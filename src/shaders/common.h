#pragma once
// Shader helpers shared by CUDA (renderer.cu) and Slang/Vulkan (renderer.slang)
#ifdef __CUDACC__
#define SH_FN __device__
#define SH_INLINE static __device__ __forceinline__
#define SH_FORCE static __device__ __forceinline__
#define SH_LOCAL static __device__
#define SH_APART static __device__ __noinline__
#define SH_U32 unsigned
#define SH_BYTE(x) x
#define SH_F2(x, y) make_float2(x, y)
#define SH_F3(x, y, z) make_float3(x, y, z)
#define SH_F3_0 make_float3(0, 0, 0)
#define SH_F4_0 make_float4(0, 0, 0, 0)
#define SH_F4V(v, w) make_float4((v).x, (v).y, (v).z, w)
#define SH_COPYSIGN(a, b) copysignf(a, b)
#define SH_SCALE_SIGN(v, a, b) ((v) * copysignf(a, b))
#define SH_DIV(v, s) ((v) * (1 / (s)))
#define SH_SEL(c, a, b) ((c) ? (a) : (b))
#define SH_CLAMP1(x) fmaxf(-1.0f, fminf(x, 1.0f))
#define SH_STRAND(scene, i) STRAND(scene, i)
#define SH_U2(x, y) make_uint2(x, y)
#define SH_U4(x, y, z, w) make_uint4(x, y, z, w)
#define SH_MAX(a, b) fmaxf(a, b)
#define SH_MIN(a, b) fminf(a, b)
#define SH_ABS(x) fabsf(x)
#define SH_ABS3(v) make_float3(fabsf((v).x), fabsf((v).y), fabsf((v).z))
#define SH_FLOOR(x) floorf(x)
#define SH_TRUNC(x) truncf(x)
#define SH_LOG(x) logf(x)
#define SH_POW(a, b) powf(a, b)
#define SH_FMOD(a, b) fmodf(a, b)
#define SH_SINPI(x) sinpif(x)
#define SH_COSPI(x) cospif(x)
#define SH_REM(a, b) ((a) % (b))
#define SH_SQRT(x) sqrtf(x)
#define SH_SIN(x) sinf(x)
#define SH_COS(x) cosf(x)
#define SH_TAN(x) tanf(x)
#define SH_ASIN(x) asinf(x)
#define SH_ACOS(x) acosf(x)
#define SH_ATAN(x) atanf(x)
#define SH_ATAN2(y, x) atan2f(y, x)
#define SH_NOINLINE __noinline__
#define SH_ASUINT(x) __float_as_uint(x)
#define SH_INOUT(T) T&
#define SH_EXP(x) expf(x)
#define SH_EXP2(x) exp2f(x)
#define SH_RSQRT(x) rsqrtf(x)
#define SH_FLOOR3(v) make_float3(floorf((v).x), floorf((v).y), floorf((v).z))
#define SH_CREF(T) const T&
#define SH_PTR(T) const T*
#define SH_MPTR(T) T*
#define SH_PIXEL(p) pixelIndex(p)
#define SH_SCENE const Scene&
#define SH_ASFLOAT(x) __uint_as_float(x)
#define SH_XYZ(v) make_float3((v).x, (v).y, (v).z)
#define SH_CLAMP(x, a, b) fminf(fmaxf(x, a), b)
#define SH_UNSET // Slang takes no variable read before it may be set
#define SH_NEW(T, ...) T{__VA_ARGS__}
#define SH_MADE(T, ...) {__VA_ARGS__} // What a function returns
#define SH_NO_UV // Zeros by itself
#define SH_HOOK(cuda, slang) fcpt##cuda // Of FlexKernels' scene
#define SH_RASTER(o, dir, c) rasterOf(camera, o, dir, c)
#define SH_HELD const Scene& scene = hookScene(); // Which Vulkan's holds
#define SH_HERE hookScene() // As it, asked in place
#define SH_MATERIAL Material&
#define NO_MEDIUM Medium{}
#define NO_HIT Hit{NONE}
#define NO_CASTER FKHit{{}, NONE, NONE, 0, 0}
#define POW32 4294967296.0f
#else
#define SH_FN
#define SH_INLINE
#define SH_FORCE [ForceInline]
#define SH_LOCAL
#define SH_APART
#define SH_U32 uint
#define SH_BYTE(x) uint(x)
#define SH_F2(x, y) float2(x, y)
#define SH_F3(x, y, z) float3(x, y, z)
#define SH_F3_0 float3(0)
#define SH_F4_0 float4(0)
#define SH_F4V(v, w) float4(v, w)
#define SH_COPYSIGN(a, b) (select((b) < 0, -1.0f, 1.0f) * (a))
#define SH_SCALE_SIGN(v, a, b) ((v) * select((b) < 0, -1.0f, 1.0f) * (a))
#define SH_DIV(v, s) ((v) / (s))
#define SH_SEL(c, a, b) select(c, a, b)
#define SH_CLAMP1(x) clamp(x, -1.0f, 1.0f)
#define SH_STRAND(scene, i) (used(CURVES) && scene.instances[i].world == STRANDS)
#define SH_U2(x, y) uint2(x, y)
#define SH_U4(x, y, z, w) uint4(x, y, z, w)
#define SH_MAX(a, b) max(a, b)
#define SH_MIN(a, b) min(a, b)
#define SH_ABS(x) abs(x)
#define SH_ABS3(v) abs(v)
#define SH_FLOOR(x) floor(x)
#define SH_TRUNC(x) trunc(x)
#define SH_LOG(x) log(x)
#define SH_POW(a, b) pow(a, b)
#define SH_FMOD(a, b) fmod(a, b)
#define SH_SINPI(x) sinpi(x)
#define SH_COSPI(x) cospi(x)
#define SH_REM(a, b) rem(a, b)
#define SH_SQRT(x) sqrt(x)
#define SH_SIN(x) sin(x)
#define SH_COS(x) cos(x)
#define SH_TAN(x) tan(x)
#define SH_ASIN(x) asin(x)
#define SH_ACOS(x) acos(x)
#define SH_ATAN(x) atan(x)
#define SH_ATAN2(y, x) atan2(y, x)
#define SH_NOINLINE [noinline]
#define SH_ASUINT(x) asuint(x)
#define SH_INOUT(T) inout T
#define SH_EXP(x) exp(x)
#define SH_EXP2(x) exp2(x)
#define SH_RSQRT(x) rsqrt(x)
#define SH_FLOOR3(v) floor(v)
#define SH_CREF(T) T
#define SH_PTR(T) T*
#define SH_MPTR(T) T*
#define SH_PIXEL(p) index(p)
#define SH_SCENE Scene*
#define SH_ASFLOAT(x) asfloat(x)
#define SH_XYZ(v) (v).xyz
#define SH_CLAMP(x, a, b) clamp(x, a, b)
#define SH_UNSET = float3(0)
#define SH_NEW(T, ...) T(__VA_ARGS__)
#define SH_MADE(T, ...) T(__VA_ARGS__)
#define SH_NO_UV , float2(0, 0)
#define SH_HOOK(cuda, slang) slang
#define SH_RASTER(o, dir, c) rasterOf(camera, scene.cameraProjection, o, dir, c, renderSize())
#define SH_HELD
#define SH_HERE scene
#define SH_MATERIAL SceneMaterial
#define NO_HIT Hit(NONE, NONE, float2(0, 0))
#define NO_CASTER FKHit(float2(0, 0), NONE, NONE, 0, 0)
#endif

#ifndef PASS_KERNELS
SH_FN float lightPath(SH_CREF(Ray) ray, int output) {
    switch (output) {
        case 0: return float(ray.camera);
        case 1: return float(ray.shadow);
        case 2: return float(ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_SHEEN_VELVET || ray.lobe == LOBE_TOON);
        case 3: return float(ray.lobe == LOBE_REFRACT || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_COAT);
        case 5: return float(ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_SHEEN_VELVET
            || ray.lobe == LOBE_TOON || ray.lobe == LOBE_COAT);
        case 6: return float(ray.lobe == LOBE_REFRACT);
        case 8: return ray.length;
        case 12: return float(SH_U32(ray.depth) >> 16); // Its transparent passes, above its bounces
        default: return float(SH_U32(ray.depth) & 65535);
    }
}
SH_FN float extent(float3 v) { return SH_ABS(v.x) + SH_ABS(v.y) + SH_ABS(v.z); }
SH_FN SH_U32 rotate(SH_U32 x, int k) { return x << k | x >> (32 - k); }
// Bob Jenkins' lookup3 hash of n keys
SH_FN SH_U32 jenkins(int n, SH_U32 x, SH_U32 y = 0, SH_U32 z = 0, SH_U32 w = 0) {
    SH_U32 a = 0xdeadbeefu + SH_U32(n << 2) + 13 + x, b = 0xdeadbeefu + SH_U32(n << 2) + 13 + y;
    SH_U32 c = 0xdeadbeefu + SH_U32(n << 2) + 13 + z;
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
SH_FN float hashed(int n, float x, float y = 0, float z = 0, float w = 0) {
    return float(jenkins(n, SH_ASUINT(x), SH_ASUINT(y), SH_ASUINT(z), SH_ASUINT(w))) / float(0xFFFFFFFFu);
}
// White noise of the first dims components of p, w the fourth, its value or color
SH_NOINLINE SH_FN float3 white(float3 p, int dims, bool color, float w) {
    const float v = dims == 1 ? hashed(1, p.x) : dims == 2 ? hashed(2, p.x, p.y) : dims == 3 ? hashed(3, p.x, p.y, p.z)
        : hashed(4, p.x, p.y, p.z, w);
    if (!color) return SH_F3(v, v, v);
    return dims == 1 ? SH_F3(v, hashed(2, p.x, 1), hashed(2, p.x, 2)) : dims == 2
        ? SH_F3(v, hashed(3, p.x, p.y, 1), hashed(3, p.x, p.y, 2)) : dims == 3
        ? SH_F3(v, hashed(4, p.x, p.y, p.z, 1), hashed(4, p.x, p.y, p.z, 2))
        : SH_F3(v, hashed(4, p.z, p.x, w, p.y), hashed(4, w, p.z, p.y, p.x));
}
// Logarithm of a to the base b, zero where undefined
SH_FN float logarithm(float a, float b) { return a > 0 && b > 0 && b != 1 ? SH_LOG(a) / SH_LOG(b) : 0; }
// sRGB to linear
SH_FN float decode(float c) { return c < 0.04045f ? SH_MAX(c, 0) / 12.92f : SH_POW((c + 0.055f) / 1.055f, 2.4f); }
// a to the power of b, zero where undefined
SH_FN float power(float a, float b) {
    return b == 0 ? 1 : a == 0 || a < 0 && b != SH_TRUNC(b) ? 0 : a > 0 ? SH_POW(a, b)
        : (SH_FMOD(b, 2) == 0 ? 1 : -1) * SH_POW(-a, b);
}
// RGB to HSV and HSL and back
SH_FN float3 toHsv(float3 c) {
    const float high = SH_MAX(c.x, SH_MAX(c.y, c.z)), delta = high - SH_MIN(c.x, SH_MIN(c.y, c.z));
    if (high == 0 || delta == 0) return SH_F3(0, 0, high);
    const float3 d = (SH_F3(high, high, high) - c) / delta;
    const float h = (c.x == high ? d.z - d.y : c.y == high ? 2 + d.x - d.z : 4 + d.y - d.x) / 6;
    return SH_F3(h < 0 ? h + 1 : h, delta / high, high);
}
SH_FN float3 fromHsv(float3 c) {
    const float s = c.y, v = c.z, h = (c.x == 1 ? 0 : c.x) * 6, i = SH_FLOOR(h), f = h - i;
    const float p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
    return s == 0 ? SH_F3(v, v, v) : i == 0 ? SH_F3(v, t, p) : i == 1 ? SH_F3(q, v, p)
        : i == 2 ? SH_F3(p, v, t) : i == 3 ? SH_F3(p, q, v) : i == 4 ? SH_F3(t, p, v)
        : SH_F3(v, p, q);
}
SH_FN float3 toHsl(float3 c) {
    const float high = SH_MAX(c.x, SH_MAX(c.y, c.z)), low = SH_MIN(c.x, SH_MIN(c.y, c.z));
    const float l = SH_MIN(1, (high + low) / 2), delta = high - low;
    if (delta == 0) return SH_F3(0, 0, l);
    const float h = c.x == high ? (c.y - c.z) / delta + (c.y < c.z ? 6 : 0) : c.y == high ? (c.z - c.x) / delta + 2
        : (c.x - c.y) / delta + 4;
    return SH_F3(h / 6, l > 0.5f ? delta / (2 - high - low) : delta / (high + low), l);
}
// Magic texture by the scale, depth and distortion in params
SH_FN float3 magic(float3 p, float3 params) {
    const float d = params.z;
    p = SH_F3(SH_FMOD(p.x * params.x, 2 * PI), SH_FMOD(p.y * params.x, 2 * PI), SH_FMOD(p.z * params.x, 2 * PI));
    float x = SH_SINPI((p.x + p.y + p.z) * 5 * INV_PI), y = SH_COSPI((-p.x + p.y - p.z) * 5 * INV_PI);
    float z = -SH_COSPI((-p.x - p.y + p.z) * 5 * INV_PI);
    if (params.y > 0) { x *= d; y *= d; z *= d; }
    for (int i = 0; i < SH_MIN(params.y, 10); ++i) switch (i) {
        case 0: y = -SH_COSPI((x - y + z) * INV_PI) * d; break;
        case 1: x = SH_COSPI((x - y - z) * INV_PI) * d; break;
        case 2: z = SH_SINPI((-x - y - z) * INV_PI) * d; break;
        case 3: x = -SH_COSPI((-x + y - z) * INV_PI) * d; break;
        case 4: y = -SH_SINPI((-x + y + z) * INV_PI) * d; break;
        case 5: y = -SH_COSPI((-x + y + z) * INV_PI) * d; break;
        case 6: x = SH_COSPI((x + y + z) * INV_PI) * d; break;
        case 7: z = SH_SINPI((x + y - z) * INV_PI) * d; break;
        case 8: x = -SH_COSPI((-x - y + z) * INV_PI) * d; break;
        default: y = -SH_SINPI((x - y + z) * INV_PI) * d; break;
    }
    return SH_F3(0.5f, 0.5f, 0.5f) - SH_F3(x, y, z) / (d != 0 ? 2 * d : 1);
}
// Brick texture's tint and mortar; a: mortar size, smoothness, bias; b: width, height, offset; c: frequencies
SH_FN float3 brick(float3 p, float3 a, float3 b, float3 c) {
    const int row = int(SH_FLOOR(p.y / b.y)), offset_frequency = int(c.x), squash_frequency = int(c.z);
    float width = b.x, offset = 0;
    if (offset_frequency != 0 && squash_frequency != 0) {
        width *= SH_REM(row, squash_frequency) != 0 ? 1 : c.y;
        offset = SH_REM(row, offset_frequency) != 0 ? 0 : width * b.z;
    }
    const int column = int(SH_FLOOR((p.x + offset) / width));
    const float x = p.x + offset - width * column, y = p.y - b.y * row;
    SH_U32 n = SH_U32(((row << 16) + (column & 0xFFFF) + 1013) & 0x7fffffff); // Integer noise of the brick
    n = (n >> 13) ^ n;
    const float noise = 0.5f * float((n * (n * n * 60493u + 19990303u) + 1376312589u) & 0x7fffffffu) / 1073741824.0f;
    float distance = SH_MIN(SH_MIN(x, y), SH_MIN(width - x, b.y - y)), mortar = float((distance) < a.x);
    if (mortar != 0 && a.y != 0) {
        distance = SH_MIN(SH_MAX((1 - distance / a.x) / a.y, 0), 1);
        mortar = distance * distance * (3 - 2 * distance);
    }
    return SH_F3(SH_MIN(SH_MAX(noise + a.z, 0), 1), mortar, 0);
}
SH_INLINE float ramp(float a, float b, float blend) {
    return SH_MIN(SH_MAX((a / (a + b) - 0.5f * (1 - blend)) / blend, 0), 1);
}
// Weights of the box projection's axes by the normal
SH_FN float3 box(float3 n, float blend) {
    n = SH_ABS3(n) / (SH_ABS(n.x) + SH_ABS(n.y) + SH_ABS(n.z));
    const float limit = 0.5f * (1 + blend);
    if (n.x > limit * (n.x + n.y) && n.x > limit * (n.x + n.z)) return SH_F3(1, 0, 0);
    if (n.y > limit * (n.x + n.y) && n.y > limit * (n.y + n.z)) return SH_F3(0, 1, 0);
    if (n.z > limit * (n.x + n.z) && n.z > limit * (n.y + n.z)) return SH_F3(0, 0, 1);
    if (blend <= 0) return SH_F3(1, 0, 0);
    if (n.z < (1 - limit) * (n.y + n.x)) return SH_F3(ramp(n.x, n.y, blend), 1 - ramp(n.x, n.y, blend), 0);
    if (n.x < (1 - limit) * (n.y + n.z)) return SH_F3(0, ramp(n.y, n.z, blend), 1 - ramp(n.y, n.z, blend));
    if (n.y < (1 - limit) * (n.x + n.z)) return SH_F3(ramp(n.x, n.z, blend), 0, 1 - ramp(n.x, n.z, blend));
    return (n * (2 - limit) + SH_F3(1, 1, 1) * (limit - 1)) / (2 * limit - 1);
}
// Cubic B-spline weights of the four texels around t
SH_FN float spline(float t, int k) {
    return k == 0 ? (1 - t) * (1 - t) * (1 - t) / 6 : k == 1 ? (t * t * (3 * t - 6) + 4) / 6
        : k == 2 ? (t * (t * (3 - 3 * t) + 3) + 1) / 6 : t * t * t / 6;
}
SH_FN float3 place(SH_CREF(Instance) instance, float3 p) { // Through the instance's transform
    return SH_F3(
        instance.matrix[0] * p.x + instance.matrix[1] * p.y + instance.matrix[2] * p.z + instance.matrix[3],
        instance.matrix[4] * p.x + instance.matrix[5] * p.y + instance.matrix[6] * p.z + instance.matrix[7],
        instance.matrix[8] * p.x + instance.matrix[9] * p.y + instance.matrix[10] * p.z + instance.matrix[11]);
}
SH_FN float3 turn(SH_CREF(Instance) instance, float3 n) { // Through the instance's adjugate, normalized
    return normalize(SH_F3(
        n.x * instance.adjugate[0] + n.y * instance.adjugate[3] + n.z * instance.adjugate[6],
        n.x * instance.adjugate[1] + n.y * instance.adjugate[4] + n.z * instance.adjugate[7],
        n.x * instance.adjugate[2] + n.y * instance.adjugate[5] + n.z * instance.adjugate[8]));
}
// Uniform point of the aperture, squeezed horizontally by ratio
// Disk: CDF(radius) = radius^2 / aperture^2 = u => radius = aperture * sqrt(u)
// Polygon: a blade's triangle of height aperture * cos(half), its width 2 * x * tan(half) growing with x
// CDF(x) = x^2 / (aperture * cos(half))^2 = u => x = radius * cos(half), y uniform across the width
// => y = radius * (2 * (sector - floor(sector)) - 1) * sin(half)
SH_INLINE float2 aperture(SH_CREF(Lens) lens, float2 lens_uv) {
    float angle = 2 * PI * lens_uv.x;
    float radius = lens.aperture * SH_SQRT(lens_uv.y), x = radius, y = 0;
    if (lens.blades >= 3) {
        const float sector = angle * lens.blades / (2 * PI), half = PI / lens.blades;
        x = radius * SH_COS(half);
        y = radius * (2 * (sector - SH_FLOOR(sector)) - 1) * SH_SIN(half);
        angle = 2 * half * SH_FLOOR(sector) + lens.rotation;
    }
    return SH_F2((x * SH_COS(angle) - y * SH_SIN(angle)) / lens.ratio, x * SH_SIN(angle) + y * SH_COS(angle));
}
#if defined(BDPT_MODULE) || defined(BDPT_ENTRY) // A bidirectional view's: the camera's forward, its image's area at
// depth 1 and its lens's
SH_INLINE float3 cameraForward(SH_CREF(Camera) camera) { return normalize(cross(camera.y, camera.x)); }
SH_INLINE float imageArea(SH_CREF(Camera) camera) {
    const float depth = dot(camera.z, cameraForward(camera));
    return 4 * length(camera.x) * length(camera.y) / (depth * depth);
}
SH_INLINE float lensArea(SH_CREF(Lens) lens) { // aperture()'s: the disk's, or the polygon's of its blades
    if (!(lens.aperture > 0)) return 1;
    const float r2 = lens.aperture * lens.aperture;
    return (lens.blades >= 3 ? 0.5f * lens.blades * r2 * SH_SIN(2 * PI / lens.blades) : PI * r2) / lens.ratio;
}
#endif
#if !defined(__CUDACC__) || defined(MAPPED_CASTERS)
SH_FN float splineSlope(float t, int k) { // Derivatives of spline's weights
    return k == 0 ? (t - 1) * (1 - t) / 2 : k == 1 ? t * (3 * t - 4) / 2 : k == 2
        ? (t * (2 - 3 * t) + 1) / 2 : t * t / 2;
}
// transform()'s modes 2 and 5 before they normalize: v by the inverse of the axes' transpose, or by their transpose
SH_FN float3 unnormalized(SH_CREF(Info) info, float3 v, int mode) {
    const float3 x = SH_F3(info.axes[0], info.axes[1], info.axes[2]);
    const float3 y = SH_F3(info.axes[3], info.axes[4], info.axes[5]);
    const float3 z = SH_F3(info.axes[6], info.axes[7], info.axes[8]);
    return mode == 5 ? SH_F3(dot(x, v), dot(y, v), dot(z, v))
        : (cross(y, z) * v.x + cross(z, x) * v.y + cross(x, y) * v.z) / dot(x, cross(y, z));
}
#endif
#if !defined(__CUDACC__) || defined(EXTENDED)
// A fisheye's frame, in its circle's radii (equidistant) or millimetres, and the angle off forward at a radius on it:
// equidistant in proportion, equisolid 2 asin(radius / 2f), lens polynomial -(k0 + k1 r + ... + k4 r^4) (its field of
// view last)
SH_FN float2 fisheyeFrame(SH_CREF(Projection) p) {
    return p.type == 6 ? SH_F2(p.range[5], p.range[6]) : SH_F2(p.range[2], p.range[3]);
}
SH_FN float fisheyeAngle(SH_CREF(Projection) p, float radius) {
    if (p.type == 6) {
        return -(p.range[0] + radius * (p.range[1] + radius * (p.range[2]
            + radius * (p.range[3] + radius * p.range[4]))));
    }
    return p.type == 4 ? radius * p.range[0] / 2 : 2 * SH_ASIN(SH_MIN(radius / (2 * p.range[1]), 1.0f));
}
// A panorama's direction at u, v of its window and back: x forward, y left, z up
SH_FN float3 panorama(SH_CREF(Projection) p, float u, float v) {
    if (p.type == 7) { // Central cylindrical: its angle about z over u, its height over v
        const float theta = p.range[0] + (p.range[1] - p.range[0]) * u;
        return SH_F3(SH_COS(theta), SH_SIN(theta), p.range[2] + (p.range[3] - p.range[2]) * v);
    }
    if (p.type == 2) { // Equiangular cubemap face: the forward face, a right angle over u and over v, evenly in angle
        return SH_F3(1, -SH_TAN((u - 0.5f) * PI / 2), SH_TAN((v - 0.5f) * PI / 2));
    }
    if (p.type == 3) { // Mirror ball: backward reflected off the ball whose normal at x, y of its disc is (c, -x, y),
        // the centre seeing forward and the rim straight back
        const float x = (u - 0.5f) * p.range[2], y = (v - 0.5f) * p.range[3];
        const float c = SH_SQRT(SH_MAX(1 - x * x - y * y, 0.0f));
        return SH_F3(2 * c * c - 1, -2 * c * x, 2 * c * y);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off forward by the angle its radius on the frame maps to, toward it
        const float2 f = fisheyeFrame(p);
        const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = SH_SQRT(x * x + y * y);
        const float theta = fisheyeAngle(p, radius), s = radius > 0 ? SH_SIN(theta) / radius : 0;
        return SH_F3(SH_COS(theta), -x * s, y * s);
    }
    // Equirectangular: longitude and polar angle
    const float phi = p.range[0] * u + p.range[1], theta = p.range[2] * v + p.range[3];
    return SH_F3(SH_SIN(theta) * SH_COS(phi), SH_SIN(theta) * SH_SIN(phi), SH_COS(theta));
}
// Whether a panorama sees anything at u, v: a fisheye only inside its circle and its field of view, a mirror ball
// inside its disc
SH_FN bool panoramaSees(SH_CREF(Projection) p, float u, float v) {
    if (p.type == 3)
        return (u - 0.5f) * (u - 0.5f) * p.range[2] * p.range[2]
            + (v - 0.5f) * (v - 0.5f) * p.range[3] * p.range[3] <= 1;
    if (p.type < 4 || p.type > 6) return true;
    const float2 f = fisheyeFrame(p);
    const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = SH_SQRT(x * x + y * y);
    if (p.type == 6) return fisheyeAngle(p, radius) <= p.range[7] / 2;
    return p.type == 4 ? radius <= 1
        : radius <= 2 * p.range[1] && 2 * SH_ASIN(radius / (2 * p.range[1])) <= p.range[0] / 2;
}
// From the camera's panorama frame to the world and back
SH_FN float3 world(SH_CREF(Camera) c, float3 d) {
    return normalize(cross(c.y, c.x)) * d.x - normalize(c.x) * d.y + normalize(c.y) * d.z;
}
SH_FN float3 local(SH_CREF(Camera) c, float3 d) {
    return SH_F3(dot(d, normalize(cross(c.y, c.x))), -dot(d, normalize(c.x)), dot(d, normalize(c.y)));
}
// A panorama's point of its lens from its center: aperture()'s across its ray d, x toward the camera's forward, as
// Blender has it, which a ray along forward has no side toward
SH_FN float3 lensPoint(SH_CREF(Camera) c, float3 d, float2 point) {
    const float3 y = cross(d, normalize(cross(c.y, c.x))), side = y * (1 / SH_MAX(length(y), 1e-30f));
    return cross(side, d) * point.x + side * point.y;
}
// The angle a pixel at u, v spans: the chord to the farther of its next pixels' directions, du and dv on
SH_FN float spread(SH_CREF(Projection) p, float u, float v, float du, float dv) {
    const float3 d = normalize(panorama(p, u, v));
    return SH_MAX(length(normalize(panorama(p, u + du, v)) - d), length(normalize(panorama(p, u, v + dv)) - d));
}
// Its window's u, v a direction is seen at, (-1, -1) for none
SH_FN float2 unpanorama(SH_CREF(Projection) p, float3 d) {
    if (p.type == 2) { // Equiangular cubemap face: behind it none
        if (d.x <= 0) return SH_F2(-1, -1);
        return SH_F2(0.5f - SH_ATAN(d.y / d.x) * 2 / PI, 0.5f + SH_ATAN(d.z / d.x) * 2 / PI);
    }
    if (p.type == 3) { // Mirror ball: the disc's point whose normal halves backward and the direction; none straight
        // back
        const float3 n = normalize(d) + SH_F3(1, 0, 0);
        const float l = length(n);
        if (l == 0) return SH_F2(-1, -1);
        return SH_F2(0.5f - n.y / l / p.range[2], 0.5f + n.z / l / p.range[3]);
    }
    if (p.type >= 4 && p.type <= 6) { // Fisheye: off the image past its field of view
        const float theta = SH_ACOS(SH_MIN(SH_MAX(d.x / length(d), -1.0f), 1.0f));
        const float side = SH_SQRT(d.y * d.y + d.z * d.z);
        if (theta > (p.type == 6 ? p.range[7] : p.range[0]) / 2) return SH_F2(-1, -1);
        float radius = p.type == 4 ? 2 * theta / p.range[0] : p.type == 5 ? 2 * p.range[1] * SH_SIN(theta / 2)
            : p.range[1] != 0 ? -theta / p.range[1] : 0;
        if (p.type == 6) { // The polynomial's radius at the angle: Newton's from its slope at the centre
            for (int i = 0; i < 8; ++i) {
                const float slope = -(p.range[1] + radius * (2 * p.range[2]
                    + radius * (3 * p.range[3] + radius * 4 * p.range[4])));
                if (slope == 0) break;
                radius -= (fisheyeAngle(p, radius) - theta) / slope;
            }
        }
        const float2 f = fisheyeFrame(p);
        const float s = side > 0 ? radius / side : 0;
        return SH_F2(0.5f - d.y * s / f.x, 0.5f + d.z * s / f.y);
    }
    const float phi = SH_ATAN2(d.y, d.x);
    if (p.type == 7) return SH_F2((phi - p.range[0]) / (p.range[1] - p.range[0]),
        (d.z / SH_SQRT(d.x * d.x + d.y * d.y) - p.range[2]) / (p.range[3] - p.range[2]));
    return SH_F2((phi - p.range[1]) / p.range[0], (SH_ACOS(d.z / length(d)) - p.range[3]) / p.range[2]);
}
SH_FN float iesCubic(float a, float b, float c, float d, float x) { // Catmull-Rom between b and c
    return 0.5f * (((d + 3.0f * (b - c) - a) * x + (2.0f * a - 5.0f * b + 4.0f * c - d)) * x + (c - a)) * x + b;
}
// The lattice coordinate x wrapped into [0, n), n = floor(period) where n >= 1: x - n floor(x / n) = (x % n + n) % n
SH_FN int tiled(int x, float period) {
    const int n = int(SH_FLOOR(period));
    return n >= 1 ? (SH_REM(x, n) + n) % n : x;
}
// The next uniform in [0, 1) of a cell's state, a linear congruential step: state = 1664525 state + 1013904223, its
// top 24 bits over 2^24
SH_FN float drawn(SH_INOUT(SH_U32) state) {
    state = state * 1664525u + 1013904223u;
    return (state >> 8) / 16777216.0f;
}
// Sparse convolution noise of a Gaussian times a cosine, 1 to 3D: a bandwidth of b octaves gives the Gaussian's width a
// = sqrt(pi) (2^b - 1) / (2^b + 1) at frequency 1, cut where it falls to 5%, exp(-pi a^2 r^2) = 0.05 => r = sqrt(-ln
// 0.05 / pi) / a, the lattice's cell; per cell around p's, impulses at hashed places and signs, each that Gaussian
// times cos(2 pi x . omega), omega a hashed direction (isotropic) or the given one; of n impulses per cell
// r^dims, the sum's variance n / r^dims * 1/2 * (2 a^2)^(-dims / 2) => the sum over 3 standard deviations
SH_FN float convolved(float3 p, int dims, float3 direction, float bandwidth, int impulses, bool anisotropic) {
    const float two = SH_EXP2(bandwidth), a = SH_SQRT(PI) * (two - 1) / (two + 1);
    const float radius = SH_SQRT(-SH_LOG(0.05f) / PI) / a;
    const float3 q = p / radius, low = SH_FLOOR3(q);
    // The given direction over its length, zero kept zero
    const float3 along = direction * SH_RSQRT(dot(direction, direction) + 1e-30f);
    float sum = 0;
    for (int cell = 0; cell < (dims == 1 ? 3 : dims == 2 ? 9 : 27); ++cell) {
        const int c[3] = {int(low.x) + cell % 3 - 1, dims > 1 ? int(low.y) + cell / 3 % 3 - 1 : 0,
            dims > 2 ? int(low.z) + cell / 9 - 1 : 0};
        SH_U32 state = jenkins(dims, SH_U32(c[0]), SH_U32(c[1]), SH_U32(c[2]));
        for (int i = 0; i < impulses; ++i) {
            const float ax = c[0] + drawn(state), ay = dims > 1 ? c[1] + drawn(state) : 0;
            const float3 at = SH_F3(ax, ay, dims > 2 ? c[2] + drawn(state) : 0), x = (q - at) * radius;
            const float sign = drawn(state) < 0.5f ? -1 : 1, phi = 2 * PI * drawn(state), z = 2 * drawn(state) - 1;
            const float3 omega = anisotropic ? along : dims == 1 ? SH_F3(1, 0, 0) : dims == 2
                ? SH_F3(SH_COS(phi), SH_SIN(phi), 0)
                : SH_F3(sine(z) * SH_COS(phi), sine(z) * SH_SIN(phi), z);
            if (dot(x, x) < radius * radius)
                sum += sign * SH_EXP(-PI * a * a * dot(x, x)) * SH_COS(2 * PI * dot(x, omega));
        }
    }
    const float variance = impulses / SH_POW(radius, float(dims)) * 0.5f * SH_POW(2 * a * a, -0.5f * dims);
    return sum / (3 * SH_SQRT(variance));
}
#endif
// v from object to world or back, or from world to camera or back, by mode: point, direction or normal
SH_INLINE float3 transform(SH_SCENE scene, float3 v, int mode, SH_CREF(Info) info) {
    const float3 x = SH_F3(info.axes[0], info.axes[1], info.axes[2]);
    const float3 y = SH_F3(info.axes[3], info.axes[4], info.axes[5]);
    const float3 z = SH_F3(info.axes[6], info.axes[7], info.axes[8]);
    const float3 t = SH_F3(info.location[0], info.location[1], info.location[2]);
    SH_CREF(Camera) c = scene.camera;
    const float3 r = normalize(c.x), u = normalize(c.y), f = normalize(cross(c.y, c.x));
    const float3 i = cross(y, z) / dot(x, cross(y, z)), j = cross(z, x) / dot(x, cross(y, z));
    const float3 k = cross(x, y) / dot(x, cross(y, z)); // The rows of the axes' inverse
    if (mode == 3) v = v - t;
    if (mode == 6) v = v - c.origin;
    switch (mode) {
        case 0: return x * v.x + y * v.y + z * v.z + t;
        case 1: return x * v.x + y * v.y + z * v.z;
        case 2: return normalize(i * v.x + j * v.y + k * v.z);
        case 3: case 4: return SH_F3(dot(i, v), dot(j, v), dot(k, v));
        case 5: return normalize(SH_F3(dot(x, v), dot(y, v), dot(z, v)));
        case 6: case 7: return SH_F3(dot(r, v), dot(u, v), dot(f, v));
        case 8: return c.origin + r * v.x + u * v.y + f * v.z;
        default: return r * v.x + u * v.y + f * v.z;
    }
}
// The marks a program runs no step for, told by its materials alone
#define IDLE_CASES \
    CASE(SPECULAR) break; CASE(TRANSLUCENT) break; CASE(SHEEN) break; CASE(ANISOTROPIC) break; CASE(PHASE) break; \
    CASE(VELVET) break; CASE(TOON) break; CASE(DISPERSION) break; CASE(COAT) break; CASE(SUBSURFACE) break; \
    CASE(DENSE) break; CASE(ROUGH_GLASS) break; CASE(METAL) break; CASE(MIXED_METAL) break; \
    CASE(RAY_LENGTH) break; CASE(CLOSURES) break;
#endif
