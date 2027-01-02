// Where glass of a bent normal (BENT) bends the sun to a point: met along dir, its mesh's normal n there turns the sun to
// F(dir), past a pane entered on the way by its front's normal too; the sun's image is F's fixed point. Four turns from
// the sun's own direction on, each leaning on the last two (Anderson 1965): g = F(d) - d, b = g1 (g1 - g0) / |g1 - g0|^2
// => d = F(d1) - b (F(d1) - F(d0)), where waves focus the sun plain turns near it slowly
// The lobe as wide as the sun and the last turn together, 0 where nothing bends it: a function of the point alone, which
// the walk's PDF asks (samplePhaseAimed). The mesh's normal alone aims: what a bump spreads past it costs noise, no light
SH_APART float4 SH_HOOK(Aim, aim)(float3 origin) {
    SH_HELD
    if (!used(SUNWARD) || !(scene.sunShare > 0)) return SH_F4_0;
    const float3 sun = scene.sunAim;
    const float ior = scene.sunIor;
    float3 dir = sun, turned = sun, off = SH_F3_0; float width = 0;
    bool fell = false;
    for (SH_U32 k = 0; k < 4u;) {
        float3 pos = origin, entered = SH_F3_0, n = SH_F3_0; SH_U32 skip = NONE; bool left = false;
        for (SH_U32 hop = 0; hop < 8u && !left; ++hop) {
            float d = 0;
            const Hit h = traverse(scene, pos, dir, POW32, d, skip, SH_SEL(hop > 0, MARGIN, 0.0f), 255 & ~LAMPED);
            if (h.triangle == NONE) break;
            const SH_U32 mark = scene.materials[key(scene, h)].opaque;
            if (!SH_STRAND(scene, h.instance) && (mark & BENT) != 0) {
                n = smoothNormal(scene, h);
                if (dot(faceNormal(scene, h.instance, h.triangle), dir) > 0) left = true;
                else entered = n;
            } else if ((mark & 1) != 0) break;
            pos = pos + dir * d;
            skip = NONE; if (d >= MARGIN) skip = key(scene, h);
        }
        // Under a finite sheet (e.g. water), the unrefracted sun ray can miss past its edge while the refracted ray meets it
        if (!left && k == 0 && !fell && SH_ABS(sun.z) > 1e-3f) {
            const float within0 = 1 - (1 - sun.z * sun.z) / (ior * ior);
            if (within0 > 0) {
                dir = normalize(SH_F3(sun.x / ior, sun.y / ior, SH_COPYSIGN(SH_SQRT(within0), sun.z)));
                turned = dir; fell = true;
                continue;
            }
        }
        const float up = dot(n, sun), within = 1 - (1 - up * up) / (ior * ior); // Its cosine there squared, below 0 of an
        if (!left || !(up > 0) || !(within > 0)) break; // IOR below 1 where no light of the sun comes in
        float3 next = SH_DIV(sun - n * up, ior) + n * SH_SQRT(within);
        if (dot(entered, entered) > 0) {
            const float along = dot(next, entered);
            const float3 aside = (next - entered * along) * ior;
            if (dot(aside, aside) < 1) next = aside + SH_SCALE_SIGN(entered, SH_SQRT(1 - dot(aside, aside)), along);
        }
        next = normalize(next);
        const float3 apart = next - dir, change = apart - off;
        float lean = 0;
        if (k > 0) lean = SH_CLAMP1(dot(apart, change) / SH_MAX(dot(change, change), 1e-12f));
        width = scene.sunWidth + dot(apart, apart);
        dir = normalize(next - (next - turned) * lean);
        turned = next; off = apart;
        ++k;
    }
    return SH_F4V(dir, width);
}
