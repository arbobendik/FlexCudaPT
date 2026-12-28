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
