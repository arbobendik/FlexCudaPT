// Whether a material casts for SMS; bidirectional tracing's program has no derivatives of a mapped normal: such a
// caster stays its paths'
SH_INLINE bool castsManifold(SH_U32 opaque) {
#if defined(BDPT_MODULE) || defined(BDPT_ENTRY)
    return (opaque & (MANIFOLD_CASTER | MAPPED)) == MANIFOLD_CASTER;
#else
    return (opaque & MANIFOLD_CASTER) != 0;
#endif
}
SH_LOCAL bool SH_HOOK(IsManifoldCaster, isManifoldCaster)(FKHit hit) {
    if (!used(MANIFOLD) || hit.instance_index == NONE || hit.is_point_light != 0) return false;
    SH_HELD
    if (STRAND(scene, hit.instance_index)) return false;
    return castsManifold(scene.materials[key(scene, nativeHit(hit))].opaque);
}
// A caster's material by its program, which one object's slots may differ in
SH_LOCAL SH_U32 SH_HOOK(ManifoldMaterial, manifoldMaterial)(FKHit hit) {
    if (!used(MANIFOLD)) return 0;
    return SH_HERE.materials[key(SH_HERE, nativeHit(hit))].program;
}
// Light-axis-localized mixture-cone caster seeding (Snell cone + medium cone + full sphere for strict support)
SH_APART FKHit SH_HOOK(SampleManifoldCaster, sampleManifoldCaster)(float3 origin, float3 axis, float3 u) {
    if (!used(MANIFOLD)) return NO_CASTER;
    const float3 up = SH_ABS(axis.z) < 0.999f ? SH_F3(0, 0, 1) : SH_F3(1, 0, 0);
    const float3 t1 = normalize(cross(up, axis)), t2 = cross(axis, t1);
    const float cos_max = u.x < 0.50f ? 0.94f : u.x < 0.85f ? 0.57f : -1.0f;
    const float cos_t = 1.0f - u.y * (1.0f - cos_max), sin_t = SH_SQRT(SH_MAX(0.0f, 1.0f - cos_t * cos_t));
    const float phi = 2.0f * PI * u.z;
    const float3 dir = (t1 * SH_COS(phi) + t2 * SH_SIN(phi)) * sin_t + axis * cos_t;
    SH_HELD
    float3 pos = origin; float total = 0; SH_U32 skip = NONE;
    for (SH_U32 hop = 0; hop < 32u; ++hop) {
        float d = 0;
        const Hit h = traverse(scene, pos, dir, POW32, d, skip, hop > 0 ? MARGIN : 0, 255 & ~LAMPED);
        if (h.triangle == NONE) return NO_CASTER;
        total += d;
        const SH_U32 opq = scene.materials[key(scene, h)].opaque;
        if (!STRAND(scene, h.instance) && castsManifold(opq))
            return SH_NEW(FKHit, h.uv, h.instance, h.triangle, 0, total);
        // Past what diffuse or a medium's rays may pass: a seed alone, whose chain's own rays are held to their kinds
        if ((opq & 1) != 0 && !(used(VEILED) && (opq & (VEIL | VEIL << 3)) != 0)) return NO_CASTER;
        pos = pos + dir * d;
        skip = d >= MARGIN ? key(scene, h) : NONE;
    }
    return NO_CASTER;
}
