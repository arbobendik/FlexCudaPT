// The light tree's nodes as FlexLight's texels: x whether a leaf (0 a node, 1 a triangle, 2 a lamp, of shape w), a
// leaf's y its instance and z its triangle within it, a lamp's y its FK light, which a node's leave meaningless; a
// node's second child, the first following it
SH_LOCAL LightBounds SH_HOOK(LightBounds, lightBounds)(SH_U32 n) {
    SH_CREF(LightNode) node = SH_HERE.lights[n];
    return {node.low, node.high, node.w, node.phi, node.cos_theta_o};
}
SH_LOCAL uint4 SH_HOOK(LightNode, lightNode)(SH_U32 n) {
    SH_CREF(LightNode) node = SH_HERE.lights[n];
    return SH_U4(min(SH_BYTE(node.leaf), 2), node.instance,
        node.leaf == 1 ? node.child - SH_HERE.instances[node.instance].first : 0, max(SH_BYTE(node.leaf), 2) - 2);
}
SH_LOCAL SH_U32 SH_HOOK(LightSecond, lightSecond)(SH_U32 n) { return SH_HERE.lights[n].child; }
// A light's slot, its triangle's number or a lamp's material's, whose trail of 64 bits is x low and y high; none of a
// strand, which no light sampling picks
SH_LOCAL SH_U32 SH_HOOK(LightSlot, lightSlot)(FKHit hit) {
    return hit.is_point_light != 0 ? SH_HERE.count + 1 + hit.instance_index
        : STRAND(SH_HERE, hit.instance_index) ? NONE : key(SH_HERE, nativeHit(hit));
}
// The kinds of rays a light is hidden from, a bit each from a diffuse one's on
SH_LOCAL SH_U32 SH_HOOK(LightHidden, lightHidden)(FKHit light) {
    const SH_U32 slot = used(VEILED) && light.instance_index != NONE ? SH_HOOK(LightSlot, lightSlot)(light) : NONE;
    return slot != NONE ? SH_HERE.materials[slot].opaque / VEIL % 16 : 0;
}
SH_LOCAL uint4 SH_HOOK(LightTrail, lightTrail)(SH_U32 j) {
    const Word trail = SH_HERE.trails[j];
    return SH_U4(SH_U32(trail), SH_U32(trail >> 32), 0, 0);
}
// FK: its lights the lamps, each at its center of its radius, shaded as emitters
SH_LOCAL FKLight SH_HOOK(Light, light)(SH_U32 index) {
    const float4 lamp = SH_HERE.lamps[4 * index];
    return {SH_XYZ(lamp), 0, {}, 0, SH_MAX(lamp.w, 0)};
}
SH_LOCAL float4 SH_HOOK(LightShape, lightShape)(SH_U32 index, SH_U32 row) {
    return SH_HERE.lamps[4 * index + 1 + row];
}
SH_LOCAL SH_U32 SH_HOOK(TriangleOffset, triangleOffset)(SH_U32 instance) {
    return SH_HERE.instances[instance].first;
}
SH_LOCAL uint2 SH_HOOK(EnvironmentCdfSize, environmentCdfSize)() {
    return used(SKY) ? SH_U2(SH_HERE.cdfWidth, SH_HERE.cdfHeight) : SH_U2(0, 0);
}
SH_LOCAL uint2 SH_HOOK(EnvironmentMapSize, environmentMapSize)() { return SH_U2(2, 2); }
SH_LOCAL float3 SH_HOOK(Ambient, ambient)() { return SH_F3(0, 0, 0); }
SH_LOCAL SH_U32 SH_HOOK(MaxBounces, maxBounces)() { return SH_HERE.settings.bounces; }
// The Cycles light paths past the bounces, as Blender holds them: the per-kind bounces in six bits each (diffuse,
// glossy, transmission, volume, transparent)
SH_LOCAL SH_U32 SH_HOOK(BounceLimits, bounceLimits)() {
    SH_CREF(Settings) s = SH_HERE.settings;
    return s.diffuse | s.glossy << 6 | s.transmission << 12 | s.volume << 18 | s.transparent << 24;
}
