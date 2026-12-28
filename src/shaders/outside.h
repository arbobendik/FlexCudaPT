// Medium entered leaving a volume through the face of hit at p: none through its inner shell (bit 32), a cavity it
// encloses; else its parent's at p; else the world's inside its box, else none. Of one that varies
// its value at p, whose key outsideFills() gives
SH_FN Medium outside(SH_SCENE scene, Hit hit, float3 p) {
    const SH_U32 instance = hit.instance, parent = scene.instances[instance].parent;
    float3 glow;
    if (used(MEDIUM) && (scene.materials[key(scene, hit)].opaque & 32) != 0) return NO_MEDIUM;
    if (used(MEDIUM) && parent != NONE)
        return inside(scene, parent, p, SH_F3(0, 0, 1), SH_NEW(Ray, false, false, LOBE_NONE, 0.0f, 0.0f), glow);
    if (!used(WORLD) || scene.box == NONE || instance == scene.box) return NO_MEDIUM;
    const SH_U32 first = scene.instances[scene.box].first;
    return volume(shade(scene, scene.box, first, 0, 0, cornerNormals(scene.normals, scene.instances[scene.box],
        first)[0], SH_F3(0, 0, 1), SH_NEW(Ray, false, false, LOBE_NONE, 0.0f, 0.0f)));
}
// The key of the medium outside() enters where it varies, the parent's, a varying world's box too, which a path goes on
// tracked by past the face; else NONE
SH_FN SH_U32 outsideFills(SH_SCENE scene, Hit hit) {
    const SH_U32 parent = scene.instances[hit.instance].parent;
    return used(MEDIUM) && (scene.materials[key(scene, hit)].opaque & 32) == 0 && parent != NONE
        && scene.instances[owner(scene, parent)].majorant != 0 ? parent : NONE;
}
// Volumes alone that overlap (OVERLAP) add up: a ray in any of them holds a set for its second slot's key, bit 31 and a
// bit each. Such a volume's parent is the set of it alone; of a set's bit k the volume's own key stands in the cells k
// past the place their first number tells, the volumes of larger bounds first; before that place, the first's nearest,
// each one's majorant cells with all later volumes' bounds there added
SH_INLINE bool several(SH_U32 key) { return used(OVERLAP) && key != NONE && key >> 31 != 0; }
SH_INLINE SH_U32 member(SH_SCENE scene, SH_U32 k) { return SH_ASUINT(scene.cells[SH_ASUINT(scene.cells[0]) + k]); }
SH_INLINE float together(SH_SCENE scene, SH_U32 k, SH_U32 cell) {
    return scene.cells[SH_ASUINT(scene.cells[0]) - (k + 1) * MAJORANT_CELLS * MAJORANT_CELLS * MAJORANT_CELLS + cell];
}
// Whether a set holds a volume from bit k on, which ends a loop over it at its last
SH_INLINE bool past(SH_U32 set, SH_U32 k) { return (set & 0x7FFFFFFFu) >> k != 0; }
SH_INLINE SH_U32 first(SH_U32 set) {
    SH_U32 k = 0;
    while (k < 30 && (set >> k & 1) == 0) ++k;
    return k;
}
// The key a ray holding one goes on with past a volume alone's face: entering it, whose own key is given, or leaving
// it. Of one of no set its own, and its parent's, NONE for none; within a set, one past those it can hold, not added
SH_INLINE SH_U32 joined(SH_SCENE scene, SH_U32 instance, SH_U32 own, SH_U32 held) {
    if (!used(OVERLAP)) return own;
    const SH_U32 one = scene.instances[instance].parent;
    return several(one) ? several(held) ? held | one : one : several(held) ? held : own;
}
SH_INLINE SH_U32 parted(SH_SCENE scene, SH_U32 instance, SH_U32 held) {
    const SH_U32 one = scene.instances[instance].parent;
    if (!several(one)) return several(held) ? held : one;
    const SH_U32 left = several(held) ? held & ~one : 0;
    return left == 0 ? NONE : left | 1u << 31;
}
