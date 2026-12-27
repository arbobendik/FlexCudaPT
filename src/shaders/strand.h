// Nearest hit before t past lo of a ray and a strand's segment from a to b: the union of their spheres and
// tangent cone; uv its axis parameter and its normal's polar angles, 16 bits each
SH_FN bool strand(float3 o, float3 d, float4 a, float4 b, float lo, SH_INOUT(float) t, SH_INOUT(float2) uv) {
    const float3 axis = SH_XYZ(b) - SH_XYZ(a), w = normalize(axis);
    const float s = dot(SH_XYZ(a) + axis * 0.5f - o, d) / dot(d, d); // From beside the segment, for float precision
    o = o + d * s, lo -= s, t -= s; // t and lo shifted alike
    const float length2 = dot(axis, axis), k = (a.w - b.w) / SH_SQRT(length2), c = sine(k), t0 = t;
    float3 n SH_UNSET;
    for (int end = 0; end < 2; ++end) { // Each sphere
        const float3 center = end == 1 ? SH_XYZ(b) : SH_XYZ(a), oc = o - center;
        const float r = end == 1 ? b.w : a.w, q = dot(oc, d), h = q * q - dot(d, d) * (dot(oc, oc) - r * r);
        for (float sign = -1; sign <= 1; sign += 2) {
            const float root = (-q + sign * SH_SQRT(h)) / dot(d, d);
            if (h >= 0 && root > lo && root < t) t = root, n = (o + d * root - center) / r;
        }
    }
    // The cone, where the radius at height y along the axis is r0 - y m
    const float3 oa = o - SH_XYZ(a), dp = d - w * dot(d, w), op = oa - w * dot(oa, w);
    const float m = k / SH_MAX(c, 1e-6f), r0 = a.w / SH_MAX(c, 1e-6f) - dot(oa, w) * m;
    const float qa = dot(dp, dp) - dot(d, w) * dot(d, w) * m * m, qb = dot(op, dp) + r0 * dot(d, w) * m;
    const float h = qb * qb - qa * (dot(op, op) - r0 * r0);
    for (float sign = -1; sign <= 1; sign += 2) {
        const float root = (-qb + sign * SH_SQRT(h)) / qa, y = dot(oa + d * root, w);
        if (h >= 0 && c > 0 && root > lo && root < t && y >= a.w * k && y <= SH_SQRT(length2) + b.w * k && r0 - root
            * dot(d, w) * m >= 0) // Between its tangent circles
            t = root, n = normalize(oa + d * root - w * y) * c + w * k;
    }
    if (!(t < t0)) { t += s; return false; }
    uv = SH_F2(SH_CLAMP(dot(o + d * t - SH_XYZ(a), axis) / length2, 0.0f, 1.0f),
        SH_ASFLOAT(SH_U32(SH_ACOS(SH_CLAMP(n.z, -1.0f, 1.0f)) / PI * 65535.0f + 0.5f) << 16
        | SH_U32((SH_ATAN2(n.y, n.x) / (2 * PI) + 0.5f) * 65535.0f + 0.5f)));
    t += s;
    return true;
}
