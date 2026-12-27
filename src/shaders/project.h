// Pixel coordinates a camera sees a position at
SH_FN float2 project(SH_CREF(Camera) camera,
#if !defined(__CUDACC__) || defined(EXTENDED)
    SH_CREF(Projection) projection,
#endif
    float3 position, uint3 size) {
    const float3 d = position - camera.origin;
#if !defined(__CUDACC__) || defined(EXTENDED)
    if (used(PANORAMA) && projection.type != 0 && projection.type == CUSTOM_CAMERA)
        return SH_F2(-1, -1); // None to reproject
    if (used(PANORAMA) && projection.type != 0) {
        const float2 uv = unpanorama(projection, local(camera, d));
        return SH_F2((uv.x - projection.shift[0]) * size.x, (1 - uv.y + projection.shift[1]) * size.y);
    }
#endif
    if (camera.lens.ortho != 0)
        return SH_F2((1 + dot(d - camera.z, camera.x) / dot(camera.x, camera.x)) * 0.5f * size.x,
            (1 - dot(d - camera.z, camera.y) / dot(camera.y, camera.y)) * 0.5f * size.y);
    // d = (x * u + y * v + z) * s, det = dot(cross(x, y), z)
    // depth = dot(cross(x, y), d) = s * det, dot(cross(d, y), z) = u * s * det, dot(cross(x, d), z) = v * s * det
    // => u = dot(cross(d, y), z) / depth, v = dot(cross(x, d), z) / depth
    const float depth = dot(cross(camera.x, camera.y), d);
    return SH_F2((1 + dot(cross(d, camera.y), camera.z) / depth) * 0.5f * size.x,
        (1 - dot(cross(camera.x, d), camera.z) / depth) * 0.5f * size.y);
}
