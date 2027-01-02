// Pixel coordinates a camera sees a direction or offset from camera.origin at
SH_FN float2 projectDir(SH_CREF(Camera) camera,
#if !defined(__CUDACC__) || defined(EXTENDED)
    SH_CREF(Projection) projection,
#endif
    float3 d, uint3 size) {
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
    // depth = dot(cross(x, y), d) = s * det, dot(d, cross(y, z)) = u * s * det, dot(d, cross(z, x)) = v * s * det
    // => u = dot(d, cross(y, z)) / depth, v = dot(d, cross(z, x)) / depth
    const float depth = dot(cross(camera.x, camera.y), d);
    return SH_F2((1 + dot(d, cross(camera.y, camera.z)) / depth) * 0.5f * size.x,
        (1 - dot(d, cross(camera.z, camera.x)) / depth) * 0.5f * size.y);
}
// Pixel coordinates a camera sees a position at
SH_FN float2 project(SH_CREF(Camera) camera,
#if !defined(__CUDACC__) || defined(EXTENDED)
    SH_CREF(Projection) projection,
#endif
    float3 position, uint3 size) {
    return projectDir(camera,
#if !defined(__CUDACC__) || defined(EXTENDED)
        projection,
#endif
        position - camera.origin, size);
}
