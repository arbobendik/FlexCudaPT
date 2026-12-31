// Of the volume filling the inside of a surface, behind its faces
SH_FN Medium volume(SH_CREF(Surface) surface) {
    return SH_NEW(Medium, surface.scatter * surface.density,
        (surface.scatter + SH_F3(1, 1, 1) - surface.absorption) * surface.density, surface.phase);
}
// Of the volume behind a face of an instance's triangle: of one varying or alone (bit 16), its material's key; of a
// homogeneous shadow-hidden surface+volume (bit 8), its key tagged with FILL_HOMOG so shadow rays know slot 0's owner;
// else NONE
SH_FN SH_U32 fills(SH_SCENE scene, SH_U32 instance, SH_U32 triangle) {
    const SH_U32 k = key(scene, instance, triangle);
    const SH_U32 op = scene.materials[k].opaque;
    if (used(MEDIUM) && (scene.instances[instance].majorant != 0 || (op & 16) != 0)) return k;
    if (used(SHADOWLESS) && used(DENSE) && (op & 8) != 0 && (op & 16) == 0) return FILL_HOMOG | k;
    return NONE;
}
// Whether a face bounds a volume: shaded dense, or always of a varying one
SH_FN bool encloses(SH_SCENE scene, SH_CREF(Surface) surface, SH_U32 instance) {
    return used(DENSE) && (surface.density > 0 || used(MEDIUM) && scene.instances[instance].majorant != 0);
}
