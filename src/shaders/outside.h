// Medium enclosing instance given its parent key: parent's at p (triangle-less via inside() so surface AO is skipped);
// else the world's inside its box, else none. Homogeneous parents run only with SHADOWLESS so all-visible scenes pay
// nothing when MEDIUM is off
SH_FN Medium outsideOf(SH_SCENE scene, SH_U32 instance, float3 p, SH_U32 parent) {
    float3 glow;
    if ((used(MEDIUM) || (used(SHADOWLESS) && used(DENSE))) && parent != NONE)
        return inside(scene, parent, p, SH_F3(0, 0, 1), SH_NEW(Ray, false, false, LOBE_NONE, 0.0f, 0.0f), glow);
    if (!used(WORLD) || scene.box == NONE || instance == scene.box) return NO_MEDIUM;
    const SH_U32 first = scene.instances[scene.box].first;
    return volume(shade(scene, scene.box, first, 0, 0, cornerNormals(scene.normals, scene.instances[scene.box],
        first)[0], SH_F3(0, 0, 1), SH_NEW(Ray, false, false, LOBE_NONE, 0.0f, 0.0f)));
}
// Medium entered leaving a volume through the face of hit at p: none through its inner shell (bit 32), a cavity it
// encloses; else its parent's at p; else the world's inside its box, else none. Of one that varies
// its value at p, whose key outsideFills() gives
SH_FN Medium outside(SH_SCENE scene, Hit hit, float3 p) {
    if ((used(MEDIUM) || (used(SHADOWLESS) && used(DENSE))) && (scene.materials[key(scene, hit)].opaque & 32) != 0)
        return NO_MEDIUM;
    return outsideOf(scene, hit.instance, p, scene.instances[hit.instance].parent);
}
// The key of the medium outsideOf() enters where it varies, or FILL_HOMOG | parent for a homogeneous shadow-hidden
// surface+volume parent so shadow rays know slot 0's owner; else NONE
SH_FN SH_U32 outsideFillsOf(SH_SCENE scene, SH_U32 parent) {
    if (parent == NONE) return NONE;
    if (used(MEDIUM) && scene.instances[owner(scene, parent)].majorant != 0) return parent;
    if (used(SHADOWLESS) && used(DENSE) && (scene.materials[parent].opaque & 8) != 0
        && (scene.materials[parent].opaque & 16) == 0)
        return FILL_HOMOG | parent;
    return NONE;
}
SH_FN SH_U32 outsideFills(SH_SCENE scene, Hit hit) {
    if ((!used(MEDIUM) && !(used(SHADOWLESS) && used(DENSE)))
        || (scene.materials[key(scene, hit)].opaque & 32) != 0) return NONE;
    return outsideFillsOf(scene, scene.instances[hit.instance].parent);
}
// Medium and slot-0 key entered leaving hit at p; for shadow rays, skips shadow-hidden (bit 8) ancestors via lit
SH_FN void leaveSlot0(SH_SCENE scene, Hit hit, float3 p, bool shadow, SH_INOUT(Medium) medium, SH_INOUT(uint2) filling) {
    if ((used(MEDIUM) || (used(SHADOWLESS) && used(DENSE))) && (scene.materials[key(scene, hit)].opaque & 32) != 0) {
        medium = NO_MEDIUM;
        filling.x = NONE;
        return;
    }
    SH_U32 parent = scene.instances[hit.instance].parent;
    if (used(SHADOWLESS) && shadow) parent = scene.instances[hit.instance].lit;
    medium = outsideOf(scene, hit.instance, p, parent);
    filling.x = outsideFillsOf(scene, parent);
}
// Starting inside a shadow-hidden surface+volume (varying or FILL_HOMOG-tagged): replace slot 0 with its precomputed
// innermost shadow-visible ancestor in O(1) without any probe ray
SH_FN void sanitizeSlot0(SH_SCENE scene, float3 from, SH_INOUT(Medium) medium, SH_INOUT(uint2) filling) {
    if (filling.x == NONE) return;
    const SH_U32 k = filling.x & ~FILL_HOMOG;
    if ((scene.materials[k].opaque & 8) == 0) return;
    const SH_U32 inst = owner(scene, k);
    const SH_U32 parent = scene.instances[inst].lit;
    medium = outsideOf(scene, inst, from, parent);
    filling.x = outsideFillsOf(scene, parent);
}
