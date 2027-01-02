// CPU physics test: verifies exact closed-form analytic medium integrals, cylinder clipping, and unbiased annulus
// ratio tracking in src/shaders/analytic.h directly against 10,000-point double-precision quadrature.
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <initializer_list>
struct float3 { float x, y, z; };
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
    std::printf("test_analytic: %s (desertair cyl mean=%.6f ref=%.6f se=%.6f)\n", errs ? "FAILED" : "PASSED", mean_T, ref_T, se_T);
    return errs ? 1 : 0;
}
