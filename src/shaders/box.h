// A hit's smooth normal, a strand's its face's
SH_FN float3 smoothNormal(SH_SCENE scene, Hit hit) {
    if (STRAND(scene, hit.instance)) return faceNormal(scene, hit);
    const Corners normals = cornerNormals(scene.normals, scene.instances[hit.instance], hit.triangle);
    return normalize(normals[0] * (1 - hit.uv.x - hit.uv.y) + normals[1] * hit.uv.x + normals[2] * hit.uv.y);
}

SH_FN float2 aperture(SH_CREF(Lens) lens, SH_U32 seed) { return aperture(lens, drawPair(seed, NOISE_LENS_X)); }

// Nearest forward hit of a ray with the world volume's box past the camera's far plane, up to POW32, NONE if missed
SH_FN Hit hitBox(SH_SCENE scene, float3 origin, float3 direction) {
    SH_CREF(Instance) box = scene.instances[scene.box];
    Hit best = NO_HIT;
    float far = POW32;
    for (SH_U32 k = 0; k < box.count; ++k) {
        const SH_U32 tri = box.first + k;
        const Corners c = corners(scene.vertices, box, tri);
        const float3 e1 = c[1] - c[0], e2 = c[2] - c[0], p = cross(direction, e2);
        const float det = dot(e1, p);
        if (det == 0) continue;
        const float inv = 1 / det;
        const float3 s = origin - c[0];
        const float u = dot(s, p) * inv;
        const float3 q = cross(s, e1);
        const float v = dot(direction, q) * inv;
        const float t = dot(e2, q) * inv;
        if (u >= -1e-5f && v >= -1e-5f && u + v <= 1 + 1e-5f && t > 0 && t < far) {
            const float cu = SH_MIN(SH_MAX(u, 0.0f), 1.0f);
            far = t, best = SH_NEW(Hit, tri, scene.box, SH_F2(cu, SH_MIN(SH_MAX(v, 0.0f), 1.0f - cu)));
        }
    }
    return best;
}
