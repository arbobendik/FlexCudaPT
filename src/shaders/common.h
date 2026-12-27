#pragma once
// Shader helpers shared by CUDA (renderer.cu) and Slang/Vulkan (renderer.slang)
#ifdef __CUDACC__
#define SH_FN __device__
#define SH_U32 unsigned
#define SH_F2(x, y) make_float2(x, y)
#define SH_F3(x, y, z) make_float3(x, y, z)
#define SH_MAX(a, b) fmaxf(a, b)
#define SH_MIN(a, b) fminf(a, b)
#define SH_ABS(x) fabsf(x)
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
#define SH_CREF(T) const T&
#define SH_RANGE(p) const float* r = (p).range
#else
#define SH_FN
#define SH_U32 uint
#define SH_F2(x, y) float2(x, y)
#define SH_F3(x, y, z) float3(x, y, z)
#define SH_MAX(a, b) max(a, b)
#define SH_MIN(a, b) min(a, b)
#define SH_ABS(x) abs(x)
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
#define SH_CREF(T) T
#define SH_RANGE(p) const float r[8] = (p).range
#endif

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
SH_FN float3 fromHsl(float3 c) {
    const float3 n = SH_F3(SH_ABS(c.x * 6 - 3) - 1, 2 - SH_ABS(c.x * 6 - 2), 2 - SH_ABS(c.x * 6 - 4));
    const float chroma = (1 - SH_ABS(2 * c.z - 1)) * c.y;
    return SH_F3((SH_MIN(SH_MAX(n.x, 0), 1) - 0.5f) * chroma + c.z,
        (SH_MIN(SH_MAX(n.y, 0), 1) - 0.5f) * chroma + c.z,
        (SH_MIN(SH_MAX(n.z, 0), 1) - 0.5f) * chroma + c.z);
}
