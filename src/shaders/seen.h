// 1 to 15 where shadow rays to a light, none the sky, pass the surface hit otherwise than paths: a bit for each kind of
// rays that meets it; 16 where it glows and is the light's own object, whose light paths alone bring (FlexKernels'
// MET_*)
SH_LOCAL SH_U32 SH_HOOK(Shadowless, shadowless)(FKHit hit, FKHit light) {
    SH_HELD
    const bool lit = light.instance_index != NONE;
    const SH_U32 slot = lit ? SH_HOOK(LightSlot, lightSlot)(light) : NONE;
    const SH_MATERIAL material = scene.materials[key(scene, nativeHit(hit))];
    if ((material.opaque & (2 | 8 | 512)) == 0 && !(slot != NONE && (scene.materials[slot].opaque & 4) != 0))
        return 0; // Or it casts none
    return lit && light.is_point_light == 0 && light.instance_index == hit.instance_index && material.emitted > 0 ? 16
        : 15 & ~(material.opaque / VEIL);
}
// The visibility bits of a ray by the last bounce of its path, 0 a diffuse one, 6 glossy, 12 transmitted, 18 a
// volume's, past them the camera's: of all but the objects hidden from it
SH_INLINE SH_U32 SH_HOOK(Seen, seen)(SH_U32 kind) {
    if (used(SHADOWLESS) && kind == 36) return VEILS; // Of FlexKernels' KIND_PASSING: what shadow rays pass otherwise
    return used(VEILED) && kind <= 18 ? KINDS << kind / 6 | LAMPED : 255;
}
