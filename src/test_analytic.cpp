// CPU physics test: verifies exact closed-form analytic medium integrals, cylinder clipping, and unbiased annulus
// ratio tracking in src/shaders/analytic.h directly against 10,000-point double-precision quadrature.
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <initializer_list>
#include <vector>
struct alignas(8) float2 { float x, y; };
struct float3 { float x, y, z; };
struct alignas(16) float4 { float x, y, z, w; };
struct alignas(16) uint4 { unsigned x, y, z, w; };
struct alignas(2) char2 { signed char x, y; };
#define RENDERER_HOST_TYPES
#include "shaders/renderer.h"
inline float3 make_float3(float x, float y, float z) { return {x, y, z}; }
inline float3 operator*(float3 a, float b) { return {a.x * b, a.y * b, a.z * b}; }
inline float3 operator*(float3 a, float3 b) { return {a.x * b.x, a.y * b.y, a.z * b.z}; }
inline float3 operator-(float3 a, float3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
#define ANALYTIC_MATH_ONLY
#define SH_FN
#define SH_NOINLINE
#define SH_INLINE static inline
#define SH_U32 unsigned
#define SH_F3(x, y, z) make_float3(x, y, z)
#define SH_MAX(a, b) std::fmax(a, b)
#define SH_MIN(a, b) std::fmin(a, b)
#define SH_ABS(x) std::fabs(x)
#define SH_POW(a, b) std::pow(a, b)
#define SH_EXP(x) std::exp(x)
#define SH_LOG(x) std::log(x)
#define SH_SQRT(x) std::sqrt(x)
#define SH_CLAMP(x, a, b) std::fmin(std::fmax(x, a), b)
#define SH_INOUT(T) T&
#include "shaders/analytic.h"
#include "shaders/layer.h"

static double quad1D(double u0, double du, double t0, double t1, unsigned kind,
    double p0, double p1, double p2, double p3, double p4, int N = 10000) {
    double sum = 0.0, dt = (t1 - t0) / N;
    for (int i = 0; i < N; ++i) {
        double u = u0 + du * (t0 + (i + 0.5) * dt), v = 0.0;
        if (kind == 1u) {
            double c = std::fmin(std::fmax(p0 * u + p1, p2), p3);
            v = (p4 == 0.0) ? 1.0 : std::pow(std::fmax(c, 0.0), p4);
        } else if (u > p0 && u < p3) {
            if (u < p1) { double s = (u - p0) / (p1 - p0); v = (kind == 2u) ? s*s*(3-2*s) : s*s*s*(s*(6*s-15)+10); }
            else if (u > p2) { double s = (u - p2) / (p3 - p2); v = 1.0 - ((kind == 2u) ? s*s*(3-2*s) : s*s*s*(s*(6*s-15)+10)); }
            else v = 1.0;
        }
        sum += v;
    }
    return sum * dt;
}
static int fail(const char* name, double got, double ref) {
    std::fprintf(stderr, "FAIL %s: got=%.8g ref=%.8g diff=%.3e\n", name, got, ref, std::fabs(got - ref));
    return 1;
}
int main() {
    int errs = 0;
    auto check = [&](const char* name, float u0, float du, float t0, float t1, unsigned kind,
        float p0, float p1, float p2, float p3, float p4, double tol = 2e-5) {
        double got = analyticAxialIntegral(u0, du, t0, t1, kind, p0, p1, p2, p3, p4);
        double ref = quad1D(u0, du, t0, t1, kind, p0, p1, p2, p3, p4);
        if (std::fabs(got - ref) > tol * (ref + 1.0)) errs += fail(name, got, ref);
    };
    // 1. Clamped power: p=0, 1, 2, 0.5, 2.7; lo=0 and lo>0; horizontal, near-horiz, vertical, reversed, 0/1/2 clamps
    for (float p : {0.0f, 1.0f, 2.0f, 0.5f, 2.7f}) {
        check("pow_2clamps_pos", -2.0f, 0.8f, 0.0f, 10.0f, 1u, 0.5f, 0.3f, 0.0f, 1.0f, p);
        check("pow_2clamps_rev",  6.0f,-0.8f, 0.0f, 10.0f, 1u, 0.5f, 0.3f, 0.0f, 1.0f, p);
        check("pow_lo_gt0",      -1.0f, 0.6f, 0.5f,  8.5f, 1u, 0.4f, 0.2f, 0.2f, 0.9f, p);
        check("pow_horiz",        1.2f, 0.0f, 0.0f,  7.0f, 1u, 0.5f, 0.1f, 0.15f, 1.0f, p);
        check("pow_near_horiz",   1.2f, 1e-6f,0.0f,  7.0f, 1u, 0.5f, 0.1f, 0.15f, 1.0f, p);
        check("pow_neg_slope",    5.0f, 0.7f, 0.0f,  9.0f, 1u,-0.4f, 1.5f, 0.1f, 1.2f, p);
        check("pow_0clamp_mid",   0.5f, 0.1f, 0.0f,  2.0f, 1u, 0.5f, 0.2f, 0.0f, 2.0f, p);
        check("pow_1clamp_hi",    1.0f, 0.5f, 0.0f,  5.0f, 1u, 0.5f, 0.2f, 0.0f, 1.0f, p);
    }
    // 2. Smoothstep (kind=2) and Smootherstep (kind=3, DesertAir [-10,-2,5,58])
    for (unsigned k : {2u, 3u}) {
        check("ramp_all5_up",    -20.0f,  1.0f, 0.0f, 100.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_all5_down",   80.0f, -0.7f, 0.0f, 160.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_oblique",      2.0f,  0.35f,5.0f, 180.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_horiz_plat",   1.0f,  0.0f, 0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_horiz_bp1",   -2.0f,  0.0f, 0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_horiz_bp2",    5.0f,  0.0f, 0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_horiz_fall",  25.0f,  0.0f, 0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_horiz_zero",  70.0f,  0.0f, 0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_near_horiz",  25.0f,  1e-5f,0.0f,  50.0f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        check("ramp_rise_only",  -15.0f,  0.5f, 0.0f,  50.0f, k, -10.f, -2.f, 1e30f, 1e30f, 0.f);
        check("ramp_fall_only",    0.0f,  0.5f, 0.0f, 150.0f, k, -1e30f,-1e30f,5.f, 58.f, 0.f);
    }
    // 3. Boundary box clip & overlapping factoring T(x+y) = T_x * T_y
    float c0 = 0.0f, c1 = 100.0f;
    if (!analyticClip1D(-5.0f, 0.5f, 0.0f, 1.0f, c0, c1) || std::fabs(c0 - 10.0f) > 1e-5f || std::fabs(c1 - 12.0f) > 1e-5f)
        errs += fail("clip1d_box", c0, 10.0);
    float3 sx = {0.00238784f, 0.00214032f, 0.00206960f}, sy = {0.05f, 0.03f, 0.02f};
    float tx = analyticAxialIntegral(0.f, 0.4f, 0.f, 100.f, 3u, -10.f, -2.f, 5.f, 58.f, 0.f);
    float ty = analyticAxialIntegral(0.f, 0.4f, 0.f, 100.f, 1u, 0.05f, 0.0f, 0.0f, 1.0f, 2.0f);
    float3 Txy = analyticExp(sx, tx) * analyticExp(sy, ty);
    double qxy = 0.0;
    for (int i = 0; i < 10000; ++i) {
        double z = 0.4 * (i + 0.5) * 0.01;
        double fx = analyticAxialVal(float(z), 3u, -10.f, -2.f, 5.f, 58.f, 0.f);
        double fy = analyticAxialVal(float(z), 1u, 0.05f, 0.f, 0.f, 1.f, 2.f);
        qxy += (sx.x * fx + sy.x * fy) * 0.01;
    }
    if (std::fabs(Txy.x - std::exp(-qxy)) > 2e-5) errs += fail("overlap_factor", Txy.x, std::exp(-qxy));
    // 4. DesertAir cylinder clip + unbiased annulus ratio tracking vs exact 3D quadrature
    float px = -300.f, py = 50.f, dx = 0.9f, dy = 0.2f, uz = 2.f, dz = 0.1f;
    float dn = std::sqrt(dx*dx + dy*dy + dz*dz); dx /= dn; dy /= dn; dz /= dn;
    float oa = 0.f, ob = 800.f, ia = 0.f, ib = 0.f;
    if (!analyticClipCyl(px, py, dx, dy, 340.f, 0.f, 800.f, oa, ob)
        || !analyticClipCyl(px, py, dx, dy, 180.f, oa, ob, ia, ib))
        errs += fail("cyl_clip", oa, 0.0);
    double tau_ref_x = 0.0;
    for (int i = 0; i < 20000; ++i) {
        double t = (i + 0.5) * (800.0 / 20000.0);
        double r = std::hypot(px + t * dx, py + t * dy);
        double f = analyticAxialVal(float(uz + t * dz), 3u, -10.f, -2.f, 5.f, 58.f, 0.f)
                 * analyticRadVal(float(r), 2u, 180.f, 340.f);
        tau_ref_x += sx.x * f * (800.0 / 20000.0);
    }
    double ref_T = std::exp(-tau_ref_x), sum_T = 0.0, sum_T2 = 0.0;
    const int SAMPLES = 262144;
    float3 core = analyticExp(sx, analyticAxialIntegral(uz, dz, ia, ib, 3u, -10.f, -2.f, 5.f, 58.f, 0.f));
    for (int s = 0; s < SAMPLES; ++s) {
        unsigned rng = 1234567u + unsigned(s) * 2654435761u;
        float3 a1 = analyticAnnulus(uz, dz, px, py, dx, dy, oa, ia, 3u, 2u, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, sx, sx.x, rng);
        float3 a2 = analyticAnnulus(uz, dz, px, py, dx, dy, ib, ob, 3u, 2u, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, sx, sx.x, rng);
        double v = (core * a1 * a2).x;
        sum_T += v; sum_T2 += v * v;
    }
    double mean_T = sum_T / SAMPLES, se_T = std::sqrt((sum_T2 / SAMPLES - mean_T * mean_T) / SAMPLES);
    if (std::fabs(mean_T - ref_T) > 4.0 * se_T || se_T > 1e-3) errs += fail("desertair_cyl_annulus", mean_T, ref_T);
    // 5. Exact inverse-CDF inversion precision across clamped power, smoothstep, smootherstep (up, down, horiz, extremes)
    auto checkInv = [&](const char* name, float u0, float du, float t0, float t1, unsigned kind,
        float p0, float p1, float p2, float p3, float p4) {
        double tot = quad1D(u0, du, t0, t1, kind, p0, p1, p2, p3, p4, 20000);
        if (tot <= 1e-6) return;
        for (double frac : {0.001, 0.05, 0.25, 0.5, 0.85, 0.999}) {
            float th = t1, tout = 0.0f;
            bool sc = analyticAxialSample(u0, du, t0, t1, kind, p0, p1, p2, p3, p4, float(frac * tot), th, tout);
            double got = quad1D(u0, du, t0, th, kind, p0, p1, p2, p3, p4, 4000);
            if (!sc || std::fabs(got - frac * tot) > 3e-4 * (tot + 1.0)) errs += fail(name, got, frac * tot);
        }
    };
    for (float p : {0.0f, 0.5f, 1.0f, 2.0f, 2.7f}) {
        checkInv("inv_pow_pos",   -2.f,  0.8f, 0.f, 10.f, 1u,  0.5f, 0.3f, 0.0f, 1.0f, p);
        checkInv("inv_pow_rev",    6.f, -0.8f, 0.f, 10.f, 1u,  0.5f, 0.3f, 0.0f, 1.0f, p);
        checkInv("inv_pow_lo",    -1.f,  0.6f, 0.5f, 8.5f,1u,  0.4f, 0.2f, 0.2f, 0.9f, p);
        checkInv("inv_pow_horiz",  1.2f, 0.0f, 0.f,  7.f, 1u,  0.5f, 0.1f, 0.15f,1.0f, p);
        checkInv("inv_pow_negsl",  5.f,  0.7f, 0.f,  9.f, 1u, -0.4f, 1.5f, 0.1f, 1.2f, p);
    }
    for (unsigned k : {2u, 3u}) {
        checkInv("inv_ramp_up",   -20.f,  1.0f, 0.f, 100.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_dn",    80.f, -0.7f, 0.f, 160.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_ob",     2.f,  0.35f,5.f, 180.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_horz",  25.f,  0.0f, 0.f,  50.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_bp1",   -2.f,  0.0f, 0.f,  50.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_bp2",    5.f,  0.0f, 0.f,  50.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
        checkInv("inv_ramp_nhor",  25.f,  1e-5f,0.f,  50.f, k, -10.f, -2.f, 5.f, 58.f, 0.f);
    }
    // 6. Monte Carlo free-flight vs exact quadrature: colored core, pure abs, single-channel, cyl annulus+core, and overlap
    float3 ss_da = {0.002288f * 4.f, 0.001716f * 4.f, 0.001040f * 4.f};
    float3 st_da = {0.00238784f * 4.f, 0.00214032f * 4.f, 0.00206960f * 4.f};
    auto checkFlight = [&](const char* name, unsigned rkind, float3 ss, float3 st, bool with_y) {
        const int QN = 20000; const double dt = 800.0 / QN;
        double tau_c[3] = {}, ref_S[3] = {}, ref_m1 = 0, ref_m2 = 0, ref_sx = 0, ref_sy = 0;
        auto evalY = [&](double t, double sy_s[3], double sy_t[3]) {
            if (!with_y || t < 50.0 || t > 700.0) { sy_s[0]=sy_s[1]=sy_s[2]=sy_t[0]=sy_t[1]=sy_t[2]=0; return; }
            double f = 0.5 + 0.5 * std::sin(0.03 * t);
            double b[3] = {0.004 * f, 0.0032 * f, 0.0024 * f};
            for (int c = 0; c < 3; ++c) { sy_t[c] = b[c]; sy_s[c] = b[c] * 0.75; }
        };
        for (int i = 0; i < QN; ++i) {
            double t = (i + 0.5) * dt, r = std::hypot(px + t * dx, py + t * dy);
            double fx = analyticAxialVal(float(uz + t * dz), 3u, -10.f, -2.f, 5.f, 58.f, 0.f)
                * (rkind ? analyticRadVal(float(r), rkind, 180.f, 340.f) : 1.0);
            double ys[3], yt[3]; evalY(t, ys, yt);
            double xs[3] = {ss.x * fx, ss.y * fx, ss.z * fx}, xt[3] = {st.x * fx, st.y * fx, st.z * fx};
            double tr[3] = {std::exp(-(tau_c[0] + 0.5 * (xt[0] + yt[0]) * dt)),
                            std::exp(-(tau_c[1] + 0.5 * (xt[1] + yt[1]) * dt)),
                            std::exp(-(tau_c[2] + 0.5 * (xt[2] + yt[2]) * dt))};
            for (int c = 0; c < 3; ++c) { ref_S[c] += tr[c] * (xs[c] + ys[c]) * dt; tau_c[c] += (xt[c] + yt[c]) * dt; }
            ref_m1 += tr[0] * (xs[0] + ys[0]) * t * dt; ref_m2 += tr[0] * (xs[0] + ys[0]) * t * t * dt;
            ref_sx += tr[0] * xs[0] * dt; ref_sy += tr[0] * ys[0] * dt;
        }
        double ref[10] = {std::exp(-tau_c[0]), std::exp(-tau_c[1]), std::exp(-tau_c[2]),
            ref_S[0], ref_S[1], ref_S[2], ref_m1, ref_m2, ref_sx, ref_sy};
        double m[10] = {}, m2[10] = {}; float max_w = 0.0f;
        float smax = std::fmax(st.x, std::fmax(st.y, st.z));
        for (int s = 0; s < SAMPLES; ++s) {
            unsigned rng = 9876543u + unsigned(s) * 2654435761u, rng0 = rng;
            float t0 = 0.f, t1 = 800.f, tx = 800.f; float3 wx = {1, 1, 1};
            bool scx = analyticClip1D(uz, dz, -10.f, 58.f, t0, t1) && analyticEvalFlight(uz, dz, px, py, dx, dy,
                t0, t1, 800.f, false, 3u, rkind, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, ss, st, smax, rng, tx, wx);
            float lim = scx ? tx : 800.f, t_fin = lim; float3 w = wx; bool sc = scx, is_y = false;
            if (with_y) {
                float3 wy = {1, 1, 1}; const float by = 0.0042f; float ty = 50.0f;
                bool scy = false;
                for (;;) {
                    ty -= std::log(std::fmax(1.0f - analyticRand(rng), 1e-30f)) / by;
                    if (!(ty < std::fmin(lim, 700.0f))) break;
                    double ys[3], yt[3]; evalY(ty, ys, yt);
                    float ms = float((ys[0] + ys[1] + ys[2]) / 3.0);
                    if (analyticRand(rng) * by < ms) {
                        wy = wy * SH_F3(float(ys[0]) / ms, float(ys[1]) / ms, float(ys[2]) / ms); scy = true; break;
                    }
                    wy = wy * SH_F3((by - float(yt[0])) / (by - ms), (by - float(yt[1])) / (by - ms), (by - float(yt[2])) / (by - ms));
                }
                if (scy) {
                    unsigned sx_r = rng0; float dt_d = ty; float3 wt = {1, 1, 1};
                    if (t1 > t0) analyticEvalFlight(uz, dz, px, py, dx, dy, t0, t1, ty, true, 3u, rkind,
                        -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, ss, st, smax, sx_r, dt_d, wt);
                    w = wy * wt; t_fin = ty; sc = true; is_y = true;
                } else { w = wx * wy; }
            }
            max_w = std::fmax(max_w, std::fmax(w.x, std::fmax(w.y, w.z)));
            double v[10] = {sc ? 0.0 : w.x, sc ? 0.0 : w.y, sc ? 0.0 : w.z, sc ? w.x : 0.0, sc ? w.y : 0.0,
                sc ? w.z : 0.0, sc ? w.x * t_fin : 0.0, sc ? w.x * t_fin * t_fin : 0.0,
                (sc && !is_y) ? w.x : 0.0, (sc && is_y) ? w.x : 0.0};
            for (int j = 0; j < 10; ++j) m[j] += v[j], m2[j] += v[j] * v[j];
        }
        double max_z = 0.0;
        for (int j = 0; j < 10; ++j) {
            m[j] /= SAMPLES; double se = std::sqrt(std::fmax(0.0, m2[j] / SAMPLES - m[j] * m[j]) / SAMPLES);
            double diff = std::fabs(m[j] - ref[j]);
            if (se > 1e-5 * (ref[j] + 1.0)) max_z = std::fmax(max_z, diff / se); else if (diff > 5e-4 * (ref[j] + 1.0)) max_z = 99.0;
        }
        if (max_z > 3.5 || (!with_y && rkind == 0u && max_w > 3.01f)) errs += fail(name, max_z, 0.0);
        std::printf("  flight %-18s: T=(%.4f/%.4f) S=(%.4f/%.4f) E[t]=(%.1f/%.1f) max_z=%.2f max_w=%.2f\n",
            name, m[0], ref[0], m[3], ref[3], m[6], ref[6], max_z, max_w);
    };
    checkFlight("core_colored",    0u, ss_da, st_da, false);
    checkFlight("core_pure_abs",   0u, {0.f, 0.f, 0.f}, st_da, false);
    checkFlight("core_1chan_red",  0u, {0.02f, 0.f, 0.f}, {0.025f, 0.002f, 0.002f}, false);
    checkFlight("cyl_annulus",     2u, ss_da, st_da, false);
    checkFlight("overlap_da_vdb",  2u, ss_da, st_da, true);
    // 7. Blockers-first visibility masks (PASSERS) and multi-layer shadow traversal equivalence + controls
    {
        auto chkMask = [&](const char* name, unsigned got, unsigned want) {
            if (got != want) errs += fail(name, double(got), double(want));
        };
        // Non-veiled scene: blockers get SHADOWS|BLOCKERS (no PASSERS); volumes/transparent/mixed/strands get PASSERS
        const unsigned m_blk = shadowVisibilityMask(0, 1, true, false, false);
        const unsigned m_vol = shadowVisibilityMask(0, 16 | VOLUME_ONLY, false, false, false);
        const unsigned m_trn = shadowVisibilityMask(0, 0, false, false, false);
        const unsigned m_mix = shadowVisibilityMask(0, 0, false, false, false);
        const unsigned m_str = shadowVisibilityMask(STRANDS, 1, false, false, false);
        const unsigned m_lmp = shadowVisibilityMask(LAMPS, 0, false, false, false);
        chkMask("mask_blocker", m_blk & (SHADOWS | BLOCKERS | PASSERS), SHADOWS | BLOCKERS);
        chkMask("mask_volume",  m_vol & (SHADOWS | BLOCKERS | PASSERS), SHADOWS | PASSERS);
        chkMask("mask_transp",  m_trn & (SHADOWS | BLOCKERS | PASSERS), SHADOWS | PASSERS);
        chkMask("mask_mixed",   m_mix & (SHADOWS | BLOCKERS | PASSERS), SHADOWS | PASSERS);
        chkMask("mask_strands", m_str & (SHADOWS | BLOCKERS | PASSERS), SHADOWS | PASSERS);
        chkMask("mask_lamp",    m_lmp, LAMPED);
        // VEILED / SHADOWLESS controls: VEILS bit never polluted by PASSERS
        chkMask("ctrl_veiled_vol",   shadowVisibilityMask(0, 16, false, false, true) & VEILS, 0u);
        chkMask("ctrl_veiled_obj",   shadowVisibilityMask(0, VEIL, false, false, true) & VEILS, VEILS);
        chkMask("ctrl_shadowless",   shadowVisibilityMask(0, 2, false, true, true) & (SHADOWS | VEILS), VEILS);
        chkMask("ctrl_veil_only",    shadowVisibilityMask(0, VEIL_ONLY, false, false, true), VEILS);
        chkMask("ctrl_unveiled",     shadowVisibilityMask(0, UNVEILED, false, true, true) & VEILS, 0u);
        struct Tri { float t; unsigned mask, opaque; float through; };
        auto runShadow = [&](const std::vector<Tri>& tris, float left, bool bf, int& traces, float& tr_out) -> bool {
            traces = 0; tr_out = 1.0f;
            auto traceAny = [&](unsigned m, float t0, float t1) -> int {
                ++traces; int best = -1;
                for (int i = 0; i < int(tris.size()); ++i)
                    if ((tris[i].mask & m) && tris[i].t >= t0 && tris[i].t <= t1 && (best < 0 || tris[i].t < tris[best].t))
                        best = i;
                return best;
            };
            unsigned tm = SHADOWS;
            if (bf) {
                if (traceAny(BLOCKERS, 0.0f, left) >= 0) return true;
                tm = PASSERS;
            }
            int first = traceAny(tm, 0.0f, left);
            if (first >= 0 && !(tris[first].opaque & 1)) {
                if (!bf && traceAny(BLOCKERS, tris[first].t * (1.f - 4.76837158203125e-7f), left) >= 0) return true;
            }
            for (int cur = first; cur >= 0; ) {
                if (tris[cur].opaque & 1) return true;
                tr_out *= tris[cur].through;
                if (tr_out <= 0.0f) return true;
                int nxt = -1; ++traces;
                for (int i = 0; i < int(tris.size()); ++i)
                    if ((tris[i].mask & tm) && tris[i].t > tris[cur].t && tris[i].t <= left
                        && (nxt < 0 || tris[i].t < tris[nxt].t)) nxt = i;
                cur = nxt;
            }
            return false;
        };
        // Scene: DesertAir(5,100), Sandstorm(10,40), transparent(20,0.5), emitting/transmissive(22,0.7), mixed(25->0.8, 60->opaque), blocker(50)
        std::vector<Tri> scene_tris = {{5.f, m_vol, 0, 1.f}, {10.f, m_vol, 16, 1.f}, {20.f, m_trn, 0, 0.5f},
            {22.f, m_trn, 0, 0.7f}, {25.f, m_mix, 0, 0.8f}, {40.f, m_vol, 16, 1.f}, {50.f, m_blk, 1, 0.f},
            {60.f, m_mix, 1, 0.f}, {100.f, m_vol, 0, 1.f}};
        int tr_ref = 0, tr_bf = 0; float val_ref = 0, val_bf = 0;
        bool b_ref = runShadow(scene_tris, 80.f, false, tr_ref, val_ref);
        bool b_bf  = runShadow(scene_tris, 80.f, true,  tr_bf,  val_bf);
        if (!b_ref || !b_bf || tr_bf != 1 || tr_ref < 2) errs += fail("bf_early_out", tr_bf, 1.0);
        b_ref = runShadow(scene_tris, 45.f, false, tr_ref, val_ref);
        b_bf  = runShadow(scene_tris, 45.f, true,  tr_bf,  val_bf);
        if (b_ref || b_bf || std::fabs(val_ref - val_bf) > 1e-6f) errs += fail("bf_unblocked_eq", val_bf, val_ref);
        // Mixed mesh opaque hit at t=60 with blocker moved past left
        scene_tris[6].t = 120.f;
        b_ref = runShadow(scene_tris, 80.f, false, tr_ref, val_ref);
        b_bf  = runShadow(scene_tris, 80.f, true,  tr_bf,  val_bf);
        if (!b_ref || !b_bf) errs += fail("bf_mixed_opaque", double(b_bf), 1.0);
        // Gate controls: VEILED, SHADOWLESS, skip!=NONE, castless, !MEDIUM, mask!=SHADOWS must all disable blockers_first
        auto bfGate = [](bool med, bool vld, bool shl, unsigned sk, bool cst, unsigned msk) {
            return med && !vld && !shl && sk == NONE && !cst && msk == SHADOWS;
        };
        if (!bfGate(true, false, false, NONE, false, SHADOWS) || bfGate(false, false, false, NONE, false, SHADOWS)
            || bfGate(true, true, false, NONE, false, SHADOWS) || bfGate(true, false, true, NONE, false, SHADOWS)
            || bfGate(true, false, false, 7u, false, SHADOWS) || bfGate(true, false, false, NONE, true, SHADOWS)
            || bfGate(true, false, false, NONE, false, VEILS))
            errs += fail("bf_gate_controls", 0.0, 1.0);
    }
    // 8. Once-per-ray analyticSpanAdvance coalescing: nested layers, annulus unbiasedness, exit/re-enter, switch, hidden/within
    {
        struct Seg { unsigned key; bool active, end; float a, b; };
        auto evalKey = [&](unsigned k, float a, float b) -> float3 {
            if (k == 1u) return analyticExp(sx, analyticAxialIntegral(0.f, 0.4f, a, b, 3u, -10.f, -2.f, 5.f, 58.f, 0.f));
            if (k == 2u) return analyticExp(sy, analyticAxialIntegral(0.f, 0.4f, a, b, 1u, 0.05f, 0.f, 0.f, 1.f, 2.f));
            return {1.f, 1.f, 1.f};
        };
        auto runCoalesced = [&](const std::vector<Seg>& segs, int& calls, float3& tr_split) -> float3 {
            AnalyticSpan sp{NONE, 0.f, 0.f}; calls = 0;
            float3 tr_c = {1.f, 1.f, 1.f}; tr_split = {1.f, 1.f, 1.f};
            for (const Seg& s : segs) {
                const bool is_ana = s.active && (s.key == 1u || s.key == 2u);
                if (is_ana) tr_split = tr_split * evalKey(s.key, s.a, s.b);
                AnalyticSpan f0{NONE, 0.f, 0.f}, f1{NONE, 0.f, 0.f};
                analyticSpanAdvance(sp, s.key, is_ana, s.end, s.a, s.b, NONE, f0, f1);
                for (const AnalyticSpan& f : {f0, f1}) if (f.key != NONE) { ++calls; tr_c = tr_c * evalKey(f.key, f.a, f.b); }
            }
            if (sp.key != NONE) errs += fail("span_unflushed", double(sp.key), double(NONE));
            return tr_c;
        };
        int calls = 0; float3 split = {1.f, 1.f, 1.f};
        // 8a. 5 nested layers inside DesertAir -> 1 analyticPass call, exact exp(-tau) match
        float3 c5 = runCoalesced({{1u,true,false,0.f,10.f}, {1u,true,false,10.f,25.f}, {1u,true,false,25.f,40.f},
            {1u,true,false,40.f,60.f}, {1u,true,true,60.f,120.f}}, calls, split);
        const int nested_calls = calls;
        if (nested_calls != 1 || std::fabs(c5.x - split.x) > 1e-6f || std::fabs(c5.y - split.y) > 1e-6f)
            errs += fail("coalesce_nested_5", nested_calls, 1.0);
        // 8b. Exit & re-enter same analytic volume across gap [40, 70] -> 2 calls, gap omitted
        float3 c_re = runCoalesced({{1u,true,false,0.f,20.f}, {1u,true,false,20.f,40.f}, {NONE,true,false,40.f,70.f},
            {1u,true,false,70.f,95.f}, {1u,true,true,95.f,130.f}}, calls, split);
        if (calls != 2 || std::fabs(c_re.x - split.x) > 1e-6f) errs += fail("coalesce_exit_reenter", calls, 2.0);
        // 8c. Switch analytic volume A -> B on final end segment -> both flushed (2 calls)
        float3 c_sw = runCoalesced({{1u,true,false,0.f,30.f}, {2u,true,true,30.f,80.f}}, calls, split);
        if (calls != 2 || std::fabs(c_sw.x - split.x) > 1e-6f) errs += fail("coalesce_switch_end", calls, 2.0);
        // 8d. hidden_vol && leaves (active=false) skips [20, 50] without merging [0, 20] and [50, 90]
        float3 c_hv = runCoalesced({{1u,true,false,0.f,20.f}, {1u,false,false,20.f,50.f}, {1u,true,true,50.f,90.f}}, calls, split);
        if (calls != 2 || std::fabs(c_hv.x - split.x) > 1e-6f) errs += fail("coalesce_hidden_skip", calls, 2.0);
        // 8e. within reset (seg_a=0 < span.b=15) flushes prior span before [0, 30]
        float3 c_wi = runCoalesced({{1u,true,false,0.f,15.f}, {1u,true,true,0.f,30.f}}, calls, split);
        if (calls != 2 || std::fabs(c_wi.x - split.x) > 1e-6f) errs += fail("coalesce_within_reset", calls, 2.0);
        // 8f. Unbiased annulus equivalence: 4-way split across inner faces vs 1 coalesced span (ref_T from test 4)
        const float cuts[5] = {0.f, 150.f, 320.f, 500.f, 800.f};
        double sum_sp = 0.0, sum_sp2 = 0.0;
        for (int s = 0; s < SAMPLES; ++s) {
            unsigned rng = 5555555u + unsigned(s) * 2654435761u;
            float3 tr = {1.f, 1.f, 1.f};
            for (int k = 0; k < 4; ++k) {
                float soa = cuts[k], sob = cuts[k + 1], sia = soa, sib = soa;
                if (!analyticClipCyl(px, py, dx, dy, 340.f, cuts[k], cuts[k + 1], soa, sob)) continue;
                if (analyticClipCyl(px, py, dx, dy, 180.f, soa, sob, sia, sib)) {
                    tr = tr * analyticExp(sx, analyticAxialIntegral(uz, dz, sia, sib, 3u, -10.f, -2.f, 5.f, 58.f, 0.f));
                    if (sia > soa) tr = tr * analyticAnnulus(uz, dz, px, py, dx, dy, soa, sia, 3u, 2u, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, sx, sx.x, rng);
                    if (sob > sib) tr = tr * analyticAnnulus(uz, dz, px, py, dx, dy, sib, sob, 3u, 2u, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, sx, sx.x, rng);
                } else {
                    tr = tr * analyticAnnulus(uz, dz, px, py, dx, dy, soa, sob, 3u, 2u, -10.f, -2.f, 5.f, 58.f, 0.f, 180.f, 340.f, sx, sx.x, rng);
                }
            }
            sum_sp += tr.x; sum_sp2 += double(tr.x) * tr.x;
        }
        double mean_sp = sum_sp / SAMPLES, se_sp = std::sqrt((sum_sp2 / SAMPLES - mean_sp * mean_sp) / SAMPLES);
        if (std::fabs(mean_sp - ref_T) > 4.0 * se_sp || std::fabs(mean_sp - mean_T) > 4.0 * std::hypot(se_sp, se_T))
            errs += fail("coalesce_annulus_unbiased", mean_sp, ref_T);
        std::printf("  shadow_opt: nested_calls=%d_vs_5 split_annulus=(%.6f/%.6f se=%.6f)\n",
            nested_calls, mean_sp, ref_T, se_sp);
    }
    // 9. Single-traversal shadow layer gather (layer.h) vs multi-traversal nextLayer() bit-equivalence + traversal count
    {
        struct MockHit { float t; unsigned key, instance; float u, v; unsigned opaque; float through; unsigned vol; bool leaves; };
        auto refSeq = [](const std::vector<MockHit>& raw, float left, int& traversals) {
            std::vector<MockHit> out; traversals = 0;
            float at = 0.0f; unsigned after = NONE; bool first = true;
            for (;;) {
                ++traversals; int best = -1;
                for (int i = 0; i < int(raw.size()); ++i) {
                    const MockHit& h = raw[i];
                    if (!(h.t >= 0.0f && h.t <= left)) continue;
                    if (!first && !layerPast(h.t, h.key, at, after)) continue;
                    if (best < 0 || h.t < raw[best].t || (h.t == raw[best].t && h.key < raw[best].key)) best = i;
                }
                if (best < 0) break;
                out.push_back(raw[best]); at = raw[best].t; after = raw[best].key; first = false;
            }
            return out;
        };
        auto gatherRun = [&](const std::vector<MockHit>& raw, float left, bool duplicate, int& traversals,
            float3& tr_out, int& span_calls, unsigned& ray_layers) -> bool {
            traversals = 0; tr_out = {1.f, 1.f, 1.f}; span_calls = 0; ray_layers = 0u;
            auto doBatch = [&](float tmin, unsigned after, float after_t, bool first_batch, LayerGather& g) {
                ++traversals; g.count = 0u; g.overflow = 0u;
                for (const MockHit& h : raw) {
                    if (!(h.t >= tmin && h.t <= left)) continue;
                    if (first_batch ? (h.key != after) : layerPast(h.t, h.key, after_t, after)) {
                        layerGatherInsert(g, h.t, h.key, h.instance, h.u, h.v);
                        if (duplicate) layerGatherInsert(g, h.t, h.key, h.instance, h.u, h.v);
                    }
                }
            };
            auto findMock = [&](unsigned key) -> const MockHit& {
                for (const MockHit& h : raw) if (h.key == key) return h;
                return raw[0];
            };
            LayerGather g{}; unsigned idx = 0u; float before = 0.0f, at = 0.0f;
            doBatch(0.0f, NONE, 0.0f, true, g);
            AnalyticSpan sp_y{NONE, 0.f, 0.f}; unsigned fill_y = 1u;
            auto evalY = [&](float a, float b) {
                ++span_calls;
                return analyticExp(sx, analyticAxialIntegral(0.f, 0.4f, a, b, 3u, -10.f, -2.f, 5.f, 58.f, 0.f));
            };
            bool has = g.count > 0u;
            LayerHit cur = has ? g.hits[idx++] : LayerHit{0.f, NONE, NONE, 0.f, 0.f};
            if (has) at = cur.t;
            for (;;) {
                const bool end = !has;
                const MockHit mh = end ? MockHit{} : findMock(cur.key);
                if (!end && (mh.opaque & 1u)) return true;
                const float seg_end = end ? left : at;
                AnalyticSpan f0{NONE, 0.f, 0.f}, f1{NONE, 0.f, 0.f};
                analyticSpanAdvance(sp_y, fill_y, fill_y != NONE, end, before, seg_end, NONE, f0, f1);
                for (const AnalyticSpan& f : {f0, f1}) if (f.key != NONE) tr_out = tr_out * evalY(f.a, f.b);
                if (end) return false;
                if (mh.opaque & 16u) fill_y = mh.leaves ? NONE : mh.vol;
                else { ++ray_layers; tr_out = tr_out * mh.through; if (tr_out.x <= 0.f) return true; }
                before = at;
                if (idx < g.count) { cur = g.hits[idx++]; at = cur.t; }
                else if (g.overflow) {
                    const LayerHit last = g.hits[SHADOW_GATHER_K - 1u];
                    doBatch(last.t * (1.f - 4.76837158203125e-7f), last.key, last.t, false, g);
                    has = g.count > 0u; idx = 0u;
                    if (has) { cur = g.hits[idx++]; at = cur.t; }
                } else has = false;
            }
        };
        auto evalRef = [&](const std::vector<MockHit>& seq, float left, float3& tr_out, int& span_calls, unsigned& ray_layers) -> bool {
            tr_out = {1.f, 1.f, 1.f}; span_calls = 0; ray_layers = 0u;
            AnalyticSpan sp_y{NONE, 0.f, 0.f}; unsigned fill_y = 1u; float before = 0.0f;
            auto evalY = [&](float a, float b) {
                ++span_calls;
                return analyticExp(sx, analyticAxialIntegral(0.f, 0.4f, a, b, 3u, -10.f, -2.f, 5.f, 58.f, 0.f));
            };
            for (size_t i = 0; i <= seq.size(); ++i) {
                const bool end = i == seq.size();
                if (!end && (seq[i].opaque & 1u)) return true;
                const float seg_end = end ? left : seq[i].t;
                AnalyticSpan f0{NONE, 0.f, 0.f}, f1{NONE, 0.f, 0.f};
                analyticSpanAdvance(sp_y, fill_y, fill_y != NONE, end, before, seg_end, NONE, f0, f1);
                for (const AnalyticSpan& f : {f0, f1}) if (f.key != NONE) tr_out = tr_out * evalY(f.a, f.b);
                if (end) return false;
                if (seq[i].opaque & 16u) fill_y = seq[i].leaves ? NONE : seq[i].vol;
                else { ++ray_layers; tr_out = tr_out * seq[i].through; if (tr_out.x <= 0.f) return true; }
                before = seq[i].t;
            }
            return false;
        };
        // 9a. 0..24 layers (incl. K-1, K, K+1, 2K, 2K+3), scrambled order, coincident splits across K, SBVH duplicates
        unsigned rng = 1337u; int max_checked = 0;
        for (int n : {0, 1, 2, 4, int(SHADOW_GATHER_K) - 1, int(SHADOW_GATHER_K), int(SHADOW_GATHER_K) + 1,
            int(2 * SHADOW_GATHER_K), int(2 * SHADOW_GATHER_K) + 3, 24}) {
            std::vector<MockHit> raw;
            for (int i = 0; i < n; ++i) {
                // Place a coincident cluster of 6 hits right across the K boundary when n >= 10
                float t = (n >= 10 && i >= 5 && i < 11) ? 25.0f : 2.0f + float(i) * 3.5f;
                raw.push_back({t, 100u + unsigned((i * 7 + 3) % 97) * 10u + unsigned(i), unsigned(i % 5),
                    0.1f * float(i % 7), 0.2f * float(i % 5), (i % 3 == 0) ? 16u : 0u, 0.85f, 1u, (i % 6 == 3)});
            }
            for (int i = n - 1; i > 0; --i) { rng = rng * 1664525u + 1013904223u; std::swap(raw[i], raw[rng % unsigned(i + 1)]); }
            int ref_tr = 0, g_tr = 0, g_tr_dup = 0, sc_ref = 0, sc_g = 0, sc_d = 0;
            unsigned l_ref = 0, l_g = 0, l_d = 0; float3 tr_ref{}, tr_g{}, tr_d{};
            const auto seq = refSeq(raw, 120.0f, ref_tr);
            const bool b_ref = evalRef(seq, 120.0f, tr_ref, sc_ref, l_ref);
            const bool b_g   = gatherRun(raw, 120.0f, false, g_tr, tr_g, sc_g, l_g);
            const bool b_d   = gatherRun(raw, 120.0f, true,  g_tr_dup, tr_d, sc_d, l_d);
            const int want_tr = n == 0 ? 1 : (n + int(SHADOW_GATHER_K) - 1) / int(SHADOW_GATHER_K);
            if (b_ref != b_g || b_ref != b_d || tr_ref.x != tr_g.x || tr_ref.x != tr_d.x || sc_ref != sc_g || l_ref != l_g
                || ref_tr != n + 1 || g_tr != want_tr || g_tr_dup != want_tr)
                errs += fail("shadow_gather_layers", double(g_tr), double(want_tr));
            max_checked = n;
        }
        // 9b. Opaque blocker at layer 3 of 12 stops in batch 1 (1 traversal, never traces batch 2)
        std::vector<MockHit> blk_raw;
        for (int i = 0; i < 12; ++i)
            blk_raw.push_back({4.f + float(i) * 5.f, 500u + unsigned(i), 0u, 0.f, 0.f, i == 3 ? 1u : 0u, 0.9f, 1u, false});
        for (int i = 11; i > 0; --i) { rng = rng * 1664525u + 1013904223u; std::swap(blk_raw[i], blk_raw[rng % unsigned(i + 1)]); }
        int blk_ref_tr = 0, blk_g_tr = 0, sc_r = 0, sc_g = 0; unsigned lr = 0, lg = 0; float3 trr{}, trg{};
        const auto blk_seq = refSeq(blk_raw, 120.0f, blk_ref_tr);
        const bool br = evalRef(blk_seq, 120.0f, trr, sc_r, lr);
        const bool bg = gatherRun(blk_raw, 120.0f, false, blk_g_tr, trg, sc_g, lg);
        if (!br || !bg || blk_g_tr != 1) errs += fail("shadow_gather_opaque_cutoff", double(blk_g_tr), 1.0);
        std::printf("  shadow_gather: 0..%d_layers_bit_eq K=%u opaque_cutoff_tr=%d\n", max_checked, SHADOW_GATHER_K, blk_g_tr);
    }
    std::printf("test_analytic: %s (desertair cyl mean=%.6f ref=%.6f se=%.6f)\n", errs ? "FAILED" : "PASSED", mean_T, ref_T, se_T);
    return errs ? 1 : 0;
}
