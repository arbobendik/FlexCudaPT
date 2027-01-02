#pragma once
// Exact 1D clamped-power / smoothstep / smootherstep and optional 2D cylinder analytic medium evaluation and shadow
// transmittance, shared by CUDA (renderer.cu) and Slang/Vulkan (renderer.slang). No ternary operators for Slang parity.
SH_INLINE float analyticSmooth(float s, SH_U32 kind) {
    if (kind == 2u) return s * s * (3.0f - 2.0f * s);
    return s * s * s * (s * (6.0f * s - 15.0f) + 10.0f);
}
SH_INLINE float analyticSmoothInt(float s, SH_U32 kind) {
    const float s2 = s * s;
    if (kind == 2u) return s2 * s * (1.0f - 0.5f * s);
    return s2 * s2 * (s * (s - 3.0f) + 2.5f);
}
SH_INLINE float analyticPow(float v, float p) {
    if (p == 0.0f) return 1.0f;
    const float m = SH_MAX(v, 0.0f);
    if (p == 1.0f) return m;
    if (p == 2.0f) return m * m;
    return SH_POW(m, p);
}
SH_INLINE float analyticAxialVal(float u, SH_U32 kind, float p0, float p1, float p2, float p3, float p4) {
    if (kind == 1u) return analyticPow(SH_CLAMP(p0 * u + p1, p2, p3), p4);
    if (u <= p0 || u >= p3) return 0.0f;
    if (u < p1) return analyticSmooth((u - p0) / (p1 - p0), kind);
    if (u > p2) return 1.0f - analyticSmooth((u - p2) / (p3 - p2), kind);
    return 1.0f;
}
SH_INLINE float analyticRadVal(float r, SH_U32 rad_kind, float r0, float r1) {
    if (rad_kind == 0u || r <= r0) return 1.0f;
    if (r >= r1) return 0.0f;
    return 1.0f - analyticSmooth((r - r0) / (r1 - r0), rad_kind + 1u);
}
SH_INLINE bool analyticClip1D(float u0, float du, float lo, float hi, SH_INOUT(float) t0, SH_INOUT(float) t1) {
    if (SH_ABS(du) < 1e-20f) return u0 >= lo && u0 <= hi && t1 > t0;
    const float a = (lo - u0) / du, b = (hi - u0) / du;
    t0 = SH_MAX(t0, SH_MIN(a, b)); t1 = SH_MIN(t1, SH_MAX(a, b));
    return t1 > t0;
}
SH_INLINE float analyticRampInt(float u_start, float du, float ta, float tb, float lo, float hi, SH_U32 kind) {
    const float inv = 1.0f / (hi - lo), dt = tb - ta;
    const float sa = SH_CLAMP((u_start + du * ta - lo) * inv, 0.0f, 1.0f);
    const float sb = SH_CLAMP((u_start + du * tb - lo) * inv, 0.0f, 1.0f), ds = sb - sa;
    if (SH_ABS(ds) <= 1e-4f) return analyticSmooth(0.5f * (sa + sb), kind) * dt;
    return (analyticSmoothInt(sb, kind) - analyticSmoothInt(sa, kind)) * (dt / ds);
}
SH_FN float analyticAxialIntegral(float u_start, float du, float t0, float t1, SH_U32 kind,
    float p0, float p1, float p2, float p3, float p4) {
    if (!(t1 > t0)) return 0.0f;
    if (kind == 1u) {
        const float v0 = p0 * u_start + p1, dv = p0 * du;
        if (SH_ABS(dv) <= 1e-12f * (SH_ABS(v0) + 1.0f))
            return analyticPow(SH_CLAMP(v0 + dv * (0.5f * (t0 + t1)), p2, p3), p4) * (t1 - t0);
        const float t_lo = (p2 - v0) / dv, t_hi = (p3 - v0) / dv;
        float tau = 0.0f, la = t0, lb = SH_MIN(t1, t_lo), ha = SH_MAX(t0, t_hi), hb = t1;
        if (dv < 0.0f) { la = SH_MAX(t0, t_lo); lb = t1; ha = t0; hb = SH_MIN(t1, t_hi); }
        if ((p2 > 0.0f || p4 == 0.0f) && lb > la) tau += analyticPow(p2, p4) * (lb - la);
        if (hb > ha) tau += analyticPow(p3, p4) * (hb - ha);
        const float ma = SH_MAX(t0, SH_MIN(t_lo, t_hi)), mb = SH_MIN(t1, SH_MAX(t_lo, t_hi));
        if (mb > ma) {
            const float va = SH_CLAMP(v0 + dv * ma, p2, p3), vb = SH_CLAMP(v0 + dv * mb, p2, p3);
            if (SH_ABS(vb - va) <= 1e-4f * (va + vb + 1e-6f))
                tau += analyticPow(0.5f * (va + vb), p4) * (mb - ma);
            else
                tau += (SH_POW(SH_MAX(vb, 0.0f), p4 + 1.0f) - SH_POW(SH_MAX(va, 0.0f), p4 + 1.0f)) / (dv * (p4 + 1.0f));
        }
        return SH_MAX(tau, 0.0f);
    }
    if (SH_ABS(du) < 1e-20f) return analyticAxialVal(u_start, kind, p0, p1, p2, p3, p4) * (t1 - t0);
    float tau = 0.0f, ta = t0, tb = t1;
    if (p1 > p0 && analyticClip1D(u_start, du, p0, p1, ta, tb)) tau += analyticRampInt(u_start, du, ta, tb, p0, p1, kind);
    ta = t0; tb = t1;
    if (p2 > p1 && analyticClip1D(u_start, du, p1, p2, ta, tb)) tau += tb - ta;
    ta = t0; tb = t1;
    if (p3 > p2 && analyticClip1D(u_start, du, p2, p3, ta, tb))
        tau += (tb - ta) - analyticRampInt(u_start, du, ta, tb, p2, p3, kind);
    return SH_MAX(tau, 0.0f);
}
SH_INLINE bool analyticClipCyl(float px, float py, float dx, float dy, float R, float t0, float t1,
    SH_INOUT(float) ta, SH_INOUT(float) tb) {
    const float A = dx * dx + dy * dy;
    if (A <= 1e-20f) {
        if (px * px + py * py > R * R) return false;
        ta = t0; tb = t1; return tb > ta;
    }
    const float tc = -(px * dx + py * dy) / A, cx = px + tc * dx, cy = py + tc * dy;
    const float half2 = R * R - (cx * cx + cy * cy);
    if (half2 <= 0.0f) return false;
    const float dt = SH_SQRT(half2 / A);
    ta = SH_MAX(t0, tc - dt); tb = SH_MIN(t1, tc + dt);
    return tb > ta;
}
SH_INLINE float analyticRand(SH_INOUT(SH_U32) state) {
    state = state * 747796405u + 2891336453u;
    const SH_U32 w = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return float(((w >> 22u) ^ w) >> 8u) * (1.0f / 16777216.0f);
}
SH_FN float3 analyticAnnulus(float u_start, float du, float px, float py, float dx, float dy, float s0, float s1,
    SH_U32 axial_kind, SH_U32 rad_kind, float p0, float p1, float p2, float p3, float p4, float r0, float r1,
    float3 sigma_t, float sigma_max, SH_INOUT(SH_U32) state) {
    if (!(s1 > s0) || !(sigma_max > 0.0f)) return SH_F3(1.0f, 1.0f, 1.0f);
    const float A = dx * dx + dy * dy, B = px * dx + py * dy;
    float tc = s0;
    if (A > 1e-20f) tc = SH_CLAMP(-B / A, s0, s1);
    const float rx = px + tc * dx, ry = py + tc * dy, r_min = SH_SQRT(rx * rx + ry * ry);
    float f_ax_max = 1.0f;
    if (axial_kind == 1u) f_ax_max = analyticPow(p3, p4);
    const float bound = sigma_max * f_ax_max * SH_MIN(1.0f,
        analyticRadVal(SH_MAX(r_min - 1e-4f, r0), rad_kind, r0, r1) + 1e-5f);
    if (!(bound > 0.0f)) return SH_F3(1.0f, 1.0f, 1.0f);
    const float inv_b = 1.0f / bound;
    float3 w = SH_F3(1.0f, 1.0f, 1.0f);
    for (float t = s0; ;) {
        t -= SH_LOG(1.0f - analyticRand(state)) * inv_b;
        if (!(t < s1)) break;
        const float f_ax = analyticAxialVal(u_start + du * t, axial_kind, p0, p1, p2, p3, p4);
        const float qx = px + t * dx, qy = py + t * dy;
        const float3 ext = sigma_t * (f_ax * analyticRadVal(SH_SQRT(qx * qx + qy * qy), rad_kind, r0, r1));
        w = w * ((SH_F3(bound, bound, bound) - ext) * inv_b);
        if (w.x <= 0.0f && w.y <= 0.0f && w.z <= 0.0f) return SH_F3(0.0f, 0.0f, 0.0f);
    }
    return w;
}
SH_INLINE float3 analyticExp(float3 sigma_t, float tau) {
    return SH_F3(SH_EXP(-sigma_t.x * tau), SH_EXP(-sigma_t.y * tau), SH_EXP(-sigma_t.z * tau));
}
SH_INLINE float analyticScatterTau(float3 sigma_s, float u3) {
    float s = sigma_s.x, frac = u3;
    if (u3 >= 2.0f) { s = sigma_s.z; frac = u3 - 2.0f; }
    else if (u3 >= 1.0f) { s = sigma_s.y; frac = u3 - 1.0f; }
    if (!(s > 0.0f)) return 1e38f;
    return -SH_LOG(SH_MAX(1.0f - frac, 1e-30f)) / s;
}
SH_INLINE float3 analyticFlightWeight(float3 sigma_s, float3 sigma_t, float tau, bool scatters) {
    float m = SH_MIN(sigma_s.x, SH_MIN(sigma_s.y, sigma_s.z));
    if (scatters) {
        m = 1e30f;
        if (sigma_s.x > 0.0f) m = SH_MIN(m, sigma_s.x);
        if (sigma_s.y > 0.0f) m = SH_MIN(m, sigma_s.y);
        if (sigma_s.z > 0.0f) m = SH_MIN(m, sigma_s.z);
        if (m >= 1e29f) return SH_F3(0.0f, 0.0f, 0.0f);
    }
    const float3 shift = SH_F3(m, m, m);
    const float3 surv = analyticExp(sigma_s - shift, tau);
    const float3 pass = analyticExp(sigma_t - shift, tau) * 3.0f;
    if (scatters) {
        const float d = sigma_s.x * surv.x + sigma_s.y * surv.y + sigma_s.z * surv.z;
        if (!(d > 0.0f)) return SH_F3(0.0f, 0.0f, 0.0f);
        return (sigma_s * pass) * (1.0f / d);
    }
    const float s = surv.x + surv.y + surv.z;
    if (!(s > 0.0f)) return SH_F3(0.0f, 0.0f, 0.0f);
    return pass * (1.0f / s);
}
SH_FN float analyticInvertSmoothInt(float y, float lo, float hi, SH_U32 kind) {
    float s = 0.5f * (lo + hi);
    if (y > 0.0f) {
        float g = y + 0.5f;
        if (y < 0.2f) {
            if (kind == 2u) g = SH_POW(y, 1.0f / 3.0f);
            else g = SH_SQRT(SH_SQRT(0.4f * y));
        }
        s = SH_CLAMP(g, lo, hi);
    }
    for (int it = 0; it < 6; ++it) {
        const float err = analyticSmoothInt(s, kind) - y;
        if (SH_ABS(err) <= 1e-7f) return s;
        if (err < 0.0f) lo = s; else hi = s;
        const float deriv = analyticSmooth(s, kind);
        float next = 0.5f * (lo + hi);
        if (deriv > 1e-12f) {
            const float cand = s - err / deriv;
            if (cand >= lo && cand <= hi) next = cand;
        }
        s = next;
    }
    return s;
}
SH_FN bool analyticRampSample(float u_start, float du, float ta, float tb, float lo, float hi, SH_U32 kind,
    bool flipped, float tau_rem, SH_INOUT(float) t_hit, SH_INOUT(float) dtau) {
    const float inv = 1.0f / (hi - lo), dt = tb - ta;
    float sa = SH_CLAMP((u_start + du * ta - lo) * inv, 0.0f, 1.0f);
    float sb = SH_CLAMP((u_start + du * tb - lo) * inv, 0.0f, 1.0f);
    if (flipped) { sa = 1.0f - sa; sb = 1.0f - sb; }
    const float ds = sb - sa;
    if (SH_ABS(ds) <= 1e-4f) {
        dtau = analyticSmooth(0.5f * (sa + sb), kind) * dt;
        if (tau_rem < dtau && dtau > 0.0f) { t_hit = ta + dt * (tau_rem / dtau); return true; }
        return false;
    }
    const float ia = analyticSmoothInt(sa, kind), ib = analyticSmoothInt(sb, kind);
    dtau = SH_MAX((ib - ia) * (dt / ds), 0.0f);
    if (tau_rem < dtau && dtau > 0.0f) {
        const float y = SH_CLAMP(ia + tau_rem * (ds / dt), SH_MIN(ia, ib), SH_MAX(ia, ib));
        const float s = analyticInvertSmoothInt(y, SH_MIN(sa, sb), SH_MAX(sa, sb), kind);
        t_hit = SH_CLAMP(ta + ((s - sa) / ds) * dt, ta, tb);
        return true;
    }
    return false;
}
SH_FN bool analyticAxialSample(float u_start, float du, float t0, float t1, SH_U32 kind,
    float p0, float p1, float p2, float p3, float p4, float tau_target,
    SH_INOUT(float) t_hit, SH_INOUT(float) tau_out) {
    tau_out = 0.0f;
    if (!(t1 > t0)) return false;
    if (kind == 1u) {
        const float v0 = p0 * u_start + p1, dv = p0 * du;
        if (SH_ABS(dv) <= 1e-12f * (SH_ABS(v0) + 1.0f)) {
            const float c = analyticPow(SH_CLAMP(v0 + dv * (0.5f * (t0 + t1)), p2, p3), p4);
            tau_out = c * (t1 - t0);
            if (tau_target < tau_out && c > 0.0f) { t_hit = t0 + tau_target / c; tau_out = tau_target; return true; }
            return false;
        }
        const float t_lo = (p2 - v0) / dv, t_hi = (p3 - v0) / dv;
        float b0 = SH_CLAMP(t_lo, t0, t1), mb = SH_CLAMP(t_hi, t0, t1);
        float c0 = analyticPow(p2, p4), c2 = analyticPow(p3, p4);
        if (dv < 0.0f) { b0 = SH_CLAMP(t_hi, t0, t1); mb = SH_CLAMP(t_lo, t0, t1); c0 = analyticPow(p3, p4); c2 = analyticPow(p2, p4); }
        float acc = 0.0f, dtau = c0 * (b0 - t0);
        if (tau_target < dtau && c0 > 0.0f) { t_hit = t0 + tau_target / c0; tau_out = tau_target; return true; }
        acc += dtau;
        if (mb > b0) {
            const float va = SH_CLAMP(v0 + dv * b0, p2, p3), vb = SH_CLAMP(v0 + dv * mb, p2, p3);
            if (SH_ABS(vb - va) <= 1e-4f * (va + vb + 1e-6f)) {
                dtau = analyticPow(0.5f * (va + vb), p4) * (mb - b0);
                if (tau_target < acc + dtau && dtau > 0.0f) {
                    t_hit = b0 + (mb - b0) * ((tau_target - acc) / dtau); tau_out = tau_target; return true;
                }
            } else {
                const float p1e = p4 + 1.0f;
                const float pa = SH_POW(SH_MAX(va, 0.0f), p1e), pb = SH_POW(SH_MAX(vb, 0.0f), p1e);
                dtau = SH_MAX((pb - pa) / (dv * p1e), 0.0f);
                if (tau_target < acc + dtau && dtau > 0.0f) {
                    const float v = SH_POW(SH_MAX(pa + (tau_target - acc) * dv * p1e, 0.0f), 1.0f / p1e);
                    t_hit = SH_CLAMP(b0 + (v - va) / dv, b0, mb); tau_out = tau_target; return true;
                }
            }
            acc += dtau;
        }
        dtau = c2 * (t1 - mb);
        if (tau_target < acc + dtau && c2 > 0.0f) { t_hit = mb + (tau_target - acc) / c2; tau_out = tau_target; return true; }
        tau_out = acc + dtau;
        return false;
    }
    if (SH_ABS(du) < 1e-20f) {
        const float c = analyticAxialVal(u_start, kind, p0, p1, p2, p3, p4);
        tau_out = c * (t1 - t0);
        if (tau_target < tau_out && c > 0.0f) { t_hit = t0 + tau_target / c; tau_out = tau_target; return true; }
        return false;
    }
    float acc = 0.0f;
    for (int step = 0; step < 3; ++step) {
        int zone = step;
        if (du < 0.0f) zone = 2 - step;
        float ta = t0, tb = t1, dtau = 0.0f;
        if (zone == 0 && p1 > p0 && analyticClip1D(u_start, du, p0, p1, ta, tb)) {
            if (analyticRampSample(u_start, du, ta, tb, p0, p1, kind, false, tau_target - acc, t_hit, dtau)) {
                tau_out = tau_target; return true;
            }
            acc += dtau;
        } else if (zone == 1 && p2 > p1 && analyticClip1D(u_start, du, p1, p2, ta, tb)) {
            dtau = tb - ta;
            if (tau_target - acc < dtau) { t_hit = ta + (tau_target - acc); tau_out = tau_target; return true; }
            acc += dtau;
        } else if (zone == 2 && p3 > p2 && analyticClip1D(u_start, du, p2, p3, ta, tb)) {
            if (analyticRampSample(u_start, du, ta, tb, p2, p3, kind, true, tau_target - acc, t_hit, dtau)) {
                tau_out = tau_target; return true;
            }
            acc += dtau;
        }
    }
    tau_out = acc;
    return false;
}
SH_FN bool analyticAnnulusFlight(float u_start, float du, float px, float py, float dx, float dy,
    float s0, float s1_bound, float s_stop, bool replay_through, SH_U32 axial_kind, SH_U32 rad_kind,
    float p0, float p1, float p2, float p3, float p4, float r0, float r1,
    float3 sigma_s, float3 sigma_t, float sigma_max, SH_INOUT(SH_U32) state,
    SH_INOUT(float) t_hit, SH_INOUT(float3) w) {
    if (!(s_stop > s0) || !(sigma_max > 0.0f)) return false;
    const float A = dx * dx + dy * dy, B = px * dx + py * dy;
    float tc = s0;
    if (A > 1e-20f) tc = SH_CLAMP(-B / A, s0, s1_bound);
    const float rx = px + tc * dx, ry = py + tc * dy, r_min = SH_SQRT(rx * rx + ry * ry);
    float f_ax_max = 1.0f;
    if (axial_kind == 1u) f_ax_max = analyticPow(p3, p4);
    const float bound = sigma_max * f_ax_max * SH_MIN(1.0f,
        analyticRadVal(SH_MAX(r_min - 1e-4f, r0), rad_kind, r0, r1) + 1e-5f) * (1.0f + 1e-5f);
    if (!(bound > 0.0f)) return false;
    const float inv_b = 1.0f / bound;
    const float mean_s = (sigma_s.x + sigma_s.y + sigma_s.z) * (1.0f / 3.0f);
    for (float t = s0; ;) {
        t -= SH_LOG(SH_MAX(1.0f - analyticRand(state), 1e-30f)) * inv_b;
        if (!(t < s_stop)) break;
        const float f_ax = analyticAxialVal(u_start + du * t, axial_kind, p0, p1, p2, p3, p4);
        const float qx = px + t * dx, qy = py + t * dy;
        const float f = f_ax * analyticRadVal(SH_SQRT(qx * qx + qy * qy), rad_kind, r0, r1);
        const float m = mean_s * f, u_coin = analyticRand(state);
        if (!replay_through && u_coin * bound < m) {
            w = w * (sigma_s * (1.0f / mean_s)); t_hit = t; return true;
        }
        w = w * ((SH_F3(bound, bound, bound) - sigma_t * f) * (1.0f / (bound - m)));
    }
    return false;
}
SH_FN bool analyticCoreFlight(float u0, float du, float a, float b, float stop_t, bool replay_through,
    SH_U32 axial_kind, float p0, float p1, float p2, float p3, float p4, float3 sigma_s, float3 sigma_t,
    SH_INOUT(SH_U32) state, SH_INOUT(float) t_hit, SH_INOUT(float3) w) {
    const float u3 = 3.0f * analyticRand(state);
    if (replay_through) {
        const float cb = SH_MIN(b, stop_t);
        if (cb > a) w = w * analyticFlightWeight(sigma_s, sigma_t, analyticAxialIntegral(u0, du, a, cb, axial_kind, p0, p1, p2, p3, p4), false);
        return false;
    }
    float tau_out = 0.0f;
    const bool sc = analyticAxialSample(u0, du, a, b, axial_kind, p0, p1, p2, p3, p4, analyticScatterTau(sigma_s, u3), t_hit, tau_out);
    w = w * analyticFlightWeight(sigma_s, sigma_t, tau_out, sc);
    return sc;
}
SH_NOINLINE SH_FN bool analyticEvalFlight(float u0, float du, float px, float py, float da, float db, float t0, float t1,
    float stop_t, bool replay_through, SH_U32 axial_kind, SH_U32 rad_kind, float p0, float p1, float p2, float p3,
    float p4, float r0, float r1, float3 sigma_s, float3 sigma_t, float sigma_max, SH_INOUT(SH_U32) state,
    SH_INOUT(float) t_hit, SH_INOUT(float3) w) {
    w = SH_F3(1.0f, 1.0f, 1.0f);
    if (!(t1 > t0) || !(stop_t > t0)) return false;
    if (rad_kind == 0u)
        return analyticCoreFlight(u0, du, t0, t1, stop_t, replay_through, axial_kind, p0, p1, p2, p3, p4, sigma_s, sigma_t, state, t_hit, w);
    float oa = t0, ob = t1, ia = oa, ib = oa;
    if (!analyticClipCyl(px, py, da, db, r1, t0, t1, oa, ob)) return false;
    if (r0 > 0.0f && analyticClipCyl(px, py, da, db, r0, oa, ob, ia, ib)) {
        if (ia > oa && stop_t > oa && analyticAnnulusFlight(u0, du, px, py, da, db, oa, ia, SH_MIN(ia, stop_t),
            replay_through, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_s, sigma_t, sigma_max, state, t_hit, w))
            return true;
        if (replay_through && !(stop_t > ia)) return false;
        if (ib > ia && stop_t > ia && analyticCoreFlight(u0, du, ia, ib, stop_t, replay_through, axial_kind,
            p0, p1, p2, p3, p4, sigma_s, sigma_t, state, t_hit, w))
            return true;
        if (replay_through && !(stop_t > ib)) return false;
        if (ob > ib && stop_t > ib && analyticAnnulusFlight(u0, du, px, py, da, db, ib, ob, SH_MIN(ob, stop_t),
            replay_through, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_s, sigma_t, sigma_max, state, t_hit, w))
            return true;
        return false;
    }
    return analyticAnnulusFlight(u0, du, px, py, da, db, oa, ob, SH_MIN(ob, stop_t), replay_through,
        axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_s, sigma_t, sigma_max, state, t_hit, w);
}
struct AnalyticSpan { SH_U32 key; float a, b; };
SH_INLINE bool analyticSpanAdvance(SH_INOUT(AnalyticSpan) span, SH_U32 key, bool is_ana, bool flush_after,
    float seg_a, float seg_b, SH_U32 none_key, SH_INOUT(AnalyticSpan) flush0, SH_INOUT(AnalyticSpan) flush1) {
    flush0.key = none_key; flush0.a = 0.0f; flush0.b = 0.0f;
    flush1.key = none_key; flush1.a = 0.0f; flush1.b = 0.0f;
    if (is_ana && span.key == key && span.b == seg_a) {
        span.b = seg_b;
        if (flush_after) { flush0 = span; span.key = none_key; }
        return true;
    }
    if (span.key != none_key) { flush0 = span; span.key = none_key; }
    if (!is_ana) return false;
    if (flush_after) {
        if (flush0.key == none_key) { flush0.key = key; flush0.a = seg_a; flush0.b = seg_b; }
        else { flush1.key = key; flush1.a = seg_a; flush1.b = seg_b; }
        return true;
    }
    span.key = key; span.a = seg_a; span.b = seg_b;
    return true;
}
#ifndef ANALYTIC_MATH_ONLY
SH_INLINE bool analyticHas(SH_SCENE scene, SH_U32 filling) {
    if ((filling & FILL_HOMOG) != 0u) return false;
    const SH_U32 base = scene.instances[owner(scene, filling)].cells;
    return base != NONE && scene.cells[base + 6u] < 0.0f;
}
SH_INLINE float3 analyticPoint(SH_SCENE scene, SH_CREF(Instance) filled, float3 p, SH_U32 space) {
    if (space == 0u) return p;
    const float3 o = transform(scene, p, 3, filled.info);
    if (space == 1u) return o;
    return SH_F3((o.x - filled.texspace[0]) / (2.0f * filled.texspace[3]) + 0.5f,
        (o.y - filled.texspace[1]) / (2.0f * filled.texspace[4]) + 0.5f,
        (o.z - filled.texspace[2]) / (2.0f * filled.texspace[5]) + 0.5f);
}
SH_FN Medium analyticInside(SH_SCENE scene, SH_CREF(Instance) filled, float3 p, SH_INOUT(float3) glow) {
    const SH_U32 n = SH_U32(-scene.cells[filled.cells + 6u]), d = filled.cells + 7u + n * n * n;
    const SH_U32 flags = SH_U32(scene.cells[d + 7u]), axis = flags & 3u, space = (flags >> 2u) & 3u;
    const SH_U32 axial_kind = (flags >> 4u) & 7u, rad_kind = (flags >> 7u) & 3u;
    const float3 q = analyticPoint(scene, filled, p, space);
    float u = q.z, pa = q.x, pb = q.y;
    if (axis == 0u) { u = q.x; pa = q.y; pb = q.z; } else if (axis == 1u) { u = q.y; pa = q.z; pb = q.x; }
    float f = analyticAxialVal(u, axial_kind, scene.cells[d + 8u], scene.cells[d + 9u], scene.cells[d + 10u],
        scene.cells[d + 11u], scene.cells[d + 12u]);
    if (rad_kind != 0u && f > 0.0f) {
        const float da = pa - scene.cells[d + 14u], db = pb - scene.cells[d + 15u];
        f *= analyticRadVal(SH_SQRT(da * da + db * db), rad_kind, scene.cells[d + 16u], scene.cells[d + 17u]);
    }
    glow = SH_F3(0.0f, 0.0f, 0.0f);
    return SH_NEW(Medium, SH_F3(scene.cells[d + 3u], scene.cells[d + 4u], scene.cells[d + 5u]) * f,
        SH_F3(scene.cells[d + 0u], scene.cells[d + 1u], scene.cells[d + 2u]) * f, scene.cells[d + 6u]);
}
SH_FN float3 analyticPass(SH_SCENE scene, SH_U32 filling, bool is_alone, float3 from, float3 toward,
    float a, float b, SH_INOUT(SH_U32) state) {
    if (!(b > a)) return SH_F3(1.0f, 1.0f, 1.0f);
    SH_CREF(Instance) filled = scene.instances[owner(scene, filling)];
    const SH_U32 base = filled.cells, n = SH_U32(-scene.cells[base + 6u]);
    float t0 = a, t1 = b;
    if (is_alone) {
        const float3 g0 = analyticPoint(scene, filled, from, 2u), gd = analyticPoint(scene, filled, from + toward, 2u) - g0;
        if (!analyticClip1D(g0.x, gd.x, scene.cells[base + 0u], scene.cells[base + 3u], t0, t1)
            || !analyticClip1D(g0.y, gd.y, scene.cells[base + 1u], scene.cells[base + 4u], t0, t1)
            || !analyticClip1D(g0.z, gd.z, scene.cells[base + 2u], scene.cells[base + 5u], t0, t1))
            return SH_F3(1.0f, 1.0f, 1.0f);
    }
    const SH_U32 d = base + 7u + n * n * n, flags = SH_U32(scene.cells[d + 7u]);
    const SH_U32 axis = flags & 3u, space = (flags >> 2u) & 3u, axial_kind = (flags >> 4u) & 7u, rad_kind = (flags >> 7u) & 3u;
    const float3 sigma_t = SH_F3(scene.cells[d + 0u], scene.cells[d + 1u], scene.cells[d + 2u]);
    const float p0 = scene.cells[d + 8u], p1 = scene.cells[d + 9u], p2 = scene.cells[d + 10u], p3 = scene.cells[d + 11u], p4 = scene.cells[d + 12u];
    const float3 q0 = analyticPoint(scene, filled, from, space), qd = analyticPoint(scene, filled, from + toward, space) - q0;
    float u0 = q0.z, du = qd.z, qa = q0.x, qb = q0.y, da = qd.x, db = qd.y;
    if (axis == 0u) { u0 = q0.x; du = qd.x; qa = q0.y; qb = q0.z; da = qd.y; db = qd.z; }
    else if (axis == 1u) { u0 = q0.y; du = qd.y; qa = q0.z; qb = q0.x; da = qd.z; db = qd.x; }
    if (rad_kind == 0u) return analyticExp(sigma_t, analyticAxialIntegral(u0, du, t0, t1, axial_kind, p0, p1, p2, p3, p4));
    if (axial_kind != 1u && !analyticClip1D(u0, du, p0, p3, t0, t1)) return SH_F3(1.0f, 1.0f, 1.0f);
    const float px = qa - scene.cells[d + 14u], py = qb - scene.cells[d + 15u];
    const float r0 = scene.cells[d + 16u], r1 = scene.cells[d + 17u], sigma_max = scene.cells[d + 18u];
    float oa = t0, ob = t1;
    if (!analyticClipCyl(px, py, da, db, r1, t0, t1, oa, ob)) return SH_F3(1.0f, 1.0f, 1.0f);
    float ia = oa, ib = oa;
    if (r0 > 0.0f && analyticClipCyl(px, py, da, db, r0, oa, ob, ia, ib)) {
        float3 tr = analyticExp(sigma_t, analyticAxialIntegral(u0, du, ia, ib, axial_kind, p0, p1, p2, p3, p4));
        if (ia > oa) tr = tr * analyticAnnulus(u0, du, px, py, da, db, oa, ia, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_t, sigma_max, state);
        if (ob > ib) tr = tr * analyticAnnulus(u0, du, px, py, da, db, ib, ob, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_t, sigma_max, state);
        return tr;
    }
    return analyticAnnulus(u0, du, px, py, da, db, oa, ob, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_t, sigma_max, state);
}
SH_INLINE bool analyticStep(SH_SCENE scene, SH_INOUT(AnalyticSpan) span, bool is_alone, SH_U32 key, bool active,
    bool flush_after, float3 from, float3 toward, float seg_a, float seg_b,
    SH_INOUT(SH_U32) state, SH_INOUT(float3) tr) {
    const bool is_ana = active && key != NONE && analyticHas(scene, key);
    AnalyticSpan f0 = SH_NEW(AnalyticSpan, NONE, 0.0f, 0.0f), f1 = SH_NEW(AnalyticSpan, NONE, 0.0f, 0.0f);
    const bool handled = analyticSpanAdvance(span, key, is_ana, flush_after, seg_a, seg_b, NONE, f0, f1);
    for (int p = 0; p < 2; ++p) {
        AnalyticSpan cur = f0;
        if (p != 0) cur = f1;
        if (cur.key == NONE) break;
        tr = tr * analyticPass(scene, cur.key, is_alone, from, toward, cur.a, cur.b, state);
    }
    return handled;
}
SH_NOINLINE SH_FN bool analyticFlight(SH_SCENE scene, SH_U32 filling, bool is_alone, float3 from, float3 toward, float distance,
    float stop_t, bool replay_through, SH_INOUT(SH_U32) state, SH_INOUT(float) along, SH_INOUT(float3) weight,
    SH_INOUT(Medium) medium) {
    SH_CREF(Instance) filled = scene.instances[owner(scene, filling)];
    const SH_U32 base = filled.cells;
    if (base == NONE || !(scene.cells[base + 6u] < 0.0f)) return false;
    along = distance; weight = SH_F3(1.0f, 1.0f, 1.0f);
    if (!(distance > 0.0f) || !(stop_t > 0.0f)) return true;
    const SH_U32 n = SH_U32(-scene.cells[base + 6u]);
    float t0 = 0.0f, t1 = distance;
    if (is_alone) {
        const float3 g0 = analyticPoint(scene, filled, from, 2u), gd = analyticPoint(scene, filled, from + toward, 2u) - g0;
        if (!analyticClip1D(g0.x, gd.x, scene.cells[base + 0u], scene.cells[base + 3u], t0, t1)
            || !analyticClip1D(g0.y, gd.y, scene.cells[base + 1u], scene.cells[base + 4u], t0, t1)
            || !analyticClip1D(g0.z, gd.z, scene.cells[base + 2u], scene.cells[base + 5u], t0, t1)) return true;
    }
    const SH_U32 d = base + 7u + n * n * n, flags = SH_U32(scene.cells[d + 7u]);
    const SH_U32 axis = flags & 3u, space = (flags >> 2u) & 3u, axial_kind = (flags >> 4u) & 7u, rad_kind = (flags >> 7u) & 3u;
    const float3 sigma_t = SH_F3(scene.cells[d + 0u], scene.cells[d + 1u], scene.cells[d + 2u]);
    const float3 sigma_s = SH_F3(scene.cells[d + 3u], scene.cells[d + 4u], scene.cells[d + 5u]);
    const float phase = scene.cells[d + 6u], p0 = scene.cells[d + 8u], p1 = scene.cells[d + 9u];
    const float p2 = scene.cells[d + 10u], p3 = scene.cells[d + 11u], p4 = scene.cells[d + 12u];
    const float3 q0 = analyticPoint(scene, filled, from, space), qd = analyticPoint(scene, filled, from + toward, space) - q0;
    float u0 = q0.z, du = qd.z, qa = q0.x, qb = q0.y, da = qd.x, db = qd.y;
    if (axis == 0u) { u0 = q0.x; du = qd.x; qa = q0.y; qb = q0.z; da = qd.y; db = qd.z; }
    else if (axis == 1u) { u0 = q0.y; du = qd.y; qa = q0.z; qb = q0.x; da = qd.z; db = qd.x; }
    const float px = qa - scene.cells[d + 14u], py = qb - scene.cells[d + 15u];
    const float r0 = scene.cells[d + 16u], r1 = scene.cells[d + 17u], sigma_max = scene.cells[d + 18u];
    float t_hit = distance;
    if ((axial_kind == 1u || analyticClip1D(u0, du, p0, p3, t0, t1)) && analyticEvalFlight(u0, du, px, py, da, db,
        t0, t1, stop_t, replay_through, axial_kind, rad_kind, p0, p1, p2, p3, p4, r0, r1, sigma_s, sigma_t,
        sigma_max, state, t_hit, weight)) {
        along = t_hit;
        float f = analyticAxialVal(u0 + du * t_hit, axial_kind, p0, p1, p2, p3, p4);
        if (rad_kind != 0u && f > 0.0f) { const float qx = px + t_hit * da, qy = py + t_hit * db; f *= analyticRadVal(SH_SQRT(qx * qx + qy * qy), rad_kind, r0, r1); }
        medium = SH_NEW(Medium, sigma_s * f, sigma_t * f, phase);
    } else if (replay_through) {
        float f = analyticAxialVal(u0 + du * stop_t, axial_kind, p0, p1, p2, p3, p4);
        if (rad_kind != 0u && f > 0.0f) { const float qx = px + stop_t * da, qy = py + stop_t * db; f *= analyticRadVal(SH_SQRT(qx * qx + qy * qy), rad_kind, r0, r1); }
        medium = SH_NEW(Medium, sigma_s * f, sigma_t * f, phase);
    }
    return true;
}
#endif
