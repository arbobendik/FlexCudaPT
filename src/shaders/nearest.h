#ifdef __CUDACC__
static __device__ __forceinline__ FKHit fcptTraverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len,
    bool surface, FKHit left, bool viewed, unsigned kind, float gone) {
    const Scene& scene = hookScene();
#else // Of VkScene, whose scene it reads
FKHit traverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len, bool surface, FKHit left, bool viewed,
    uint kind, float gone) {
#endif
    const SH_U32 mask = SH_HOOK(Seen, seen)(kind);
    float distance = 0;
    Hit hit = traverse(scene, ray.origin, ray.unit_direction, max_len, distance, left.is_point_light != 0
        ? SH_HOOK(LightSlot, lightSlot)(left) : left.instance_index != NONE && (!surface || left.distance >= MARGIN)
        ? key(scene, nativeHit(left)) : NONE, surface && left.instance_index != NONE ? MARGIN : 0, mask, gone);
    const SH_U32 veil = used(VEILED) && kind <= 18 ? VEIL << kind / 6 : 0; // Of lamps, one instance all
    bool first = true; // From what is hidden on, if a scene hides any, a soft lamp's disk facing as
#ifdef __CUDACC__
    bool straight = used(LAMP) && (used(VEILED) || used(UNSEEN)) && gone > 0;
#else
    bool straight = used(LAMP) && gone > 0;
#endif
    while ((viewed || veil != 0) && hit.triangle != NONE && (viewed && scene.materials[key(scene, hit)].hidden % 2 != 0
        || (scene.materials[key(scene, hit)].opaque & veil) != 0)) // before, but by layers once that gets no further
        if (straight) {
            const float last = distance, past = last * (1 - 4.76837158203125e-7f);
            hit = traverse(scene, ray.origin + ray.unit_direction * past, ray.unit_direction, max_len - past, distance,
                key(scene, hit), 0, mask, gone + past);
            distance += past, straight = distance > last, first = true;
        } else {
            if (first) distance = SH_ASFLOAT(SH_ASUINT(distance) - 1);
            hit = nextLayer(scene, ray.origin, ray.unit_direction, max_len, distance, first ? NONE : key(scene, hit),
                mask);
            first = false;
        }
    // At its FK light number, where the scene has lamps
    const bool lamp = used(LAMP) && hit.triangle != NONE && scene.instances[hit.instance].world == LAMPS;
    return SH_NEW(FKHit, hit.uv, hit.triangle == NONE ? NONE : lamp ? hit.triangle - scene.instances[hit.instance].first
        : hit.instance, lamp ? 0 : hit.triangle, SH_U32(lamp),
        lamp ? distance : distance - retreat(scene, hit, ray.origin, distance));
}
