// Corners of a triangle of an instance, and their normals, in the world
SH_FN Corners corners(SH_PTR(float3) vertices, SH_CREF(Instance) instance, SH_U32 triangle) {
    return SH_MADE(Corners, vertices + 3 * triangle, instance, false);
}
SH_FN Corners cornerNormals(SH_PTR(float3) normals, SH_CREF(Instance) instance, SH_U32 triangle) {
    return SH_MADE(Corners, normals + 3 * triangle, instance, true);
}
// Instance of a triangle by its number in the scene's order
SH_FN SH_U32 owner(SH_SCENE scene, SH_U32 number) { return scene.materials[number].hidden >> 1; }
// Number of an instance's triangle in the scene's order, and the triangle a number names
SH_FN SH_U32 key(SH_SCENE scene, SH_U32 instance, SH_U32 triangle) {
    return scene.instances[instance].key + triangle - scene.instances[instance].first;
}
SH_FN SH_U32 key(SH_SCENE scene, Hit hit) { return key(scene, hit.instance, hit.triangle); }
SH_FN Hit owned(SH_SCENE scene, SH_U32 key) {
    const SH_U32 instance = owner(scene, key);
    return SH_MADE(Hit, scene.instances[instance].first + key - scene.instances[instance].key, instance SH_NO_UV);
}
// Of a triangle of an instance at its barycentrics
SH_FN Point at(SH_SCENE scene, SH_U32 instance, SH_U32 triangle, float s, float t) {
    SH_PTR(float2) uv = scene.uvs + cornerOf(triangle, scene.instances[instance].uvs);
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    SH_PTR(float3) generated = scene.generated + 3 * triangle;
    SH_PTR(float3) object = scene.objects + cornerOf(triangle, scene.instances[instance].objects);
    SH_PTR(float4) color = scene.colors + cornerOf(triangle, scene.instances[instance].colors);
    return SH_MADE(Point, uv[0].x + (uv[1].x - uv[0].x) * s + (uv[2].x - uv[0].x) * t,
        uv[0].y + (uv[1].y - uv[0].y) * s + (uv[2].y - uv[0].y) * t,
        generated[0] + (generated[1] - generated[0]) * s + (generated[2] - generated[0]) * t,
        object[0] + (object[1] - object[0]) * s + (object[2] - object[0]) * t,
        color[0] + (color[1] - color[0]) * s + (color[2] - color[0]) * t,
        vertex.at(s, t), s, t, triangle, instance);
}
// Along an edge only when a bump program asks for its height or position; the world's point stays fixed
SH_FN Point shifted(SH_SCENE scene, SH_CREF(Point) point, SH_CREF(Ray) ray, int axis) {
#ifdef SLANG // Each as its compiler had it, whose programs differ by it
    if (point.triangle == NONE || STRAND(scene, point.instance)) return point; // No bump along a strand
#else
    if (point.triangle == NONE) return point;
    if (STRAND(scene, point.instance)) return point; // No bump along a strand
#endif
    const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
    const float step = 1e-4f * SH_MAX(ray.length, 1e-3f);
    return at(scene, point.instance, point.triangle,
        axis == 1 ? point.s + step / length(vertex[1] - vertex[0]) : point.s,
        axis == 2 ? point.t + step / length(vertex[2] - vertex[0]) : point.t);
}
