// A light path's vertex p connected to the camera (t = 1): a lens point by u, as aperture() draws it from its pair,
// the start of the ray from it toward p on the near plane, the pixel that ray reaches, its importance, and the lens
// point's density over solid angle at p; no importance where p is behind, off the image or outside the near and far
// planes
SH_LOCAL CameraSample SH_HOOK(SampleCamera, sampleCamera)(float3 p, float2 u) {
    SH_CREF(Camera) camera = SH_HERE.camera;
    float3 o = camera.origin;
    if (camera.lens.aperture > 0) {
        const float2 point = aperture(camera.lens, u);
        o = o + normalize(camera.x) * point.x + normalize(camera.y) * point.y;
    }
    const float3 d = p - o;
    const float distance = length(d);
    const float3 dir = d / distance;
    const float c = dot(dir, cameraForward(camera)), area = lensArea(camera.lens);
    CameraSample sample = {};
    sample.origin = o, sample.start = o, sample.raster = SH_F2(-1, -1);
    if (!(c > 0) || !(distance > 0)) return sample;
    sample.start = o + dir * (camera.lens.near / c), sample.raster = SH_RASTER(o, dir, c);
    const float depth = distance * c; // Along forward, between the planes
    if (sample.raster.x < 0 || depth < camera.lens.near || depth > camera.lens.far) return sample;
    sample.importance = 1 / (imageArea(camera) * area * c * c * c * c);
    sample.pdf = distance * distance / (c * area);
    return sample;
}
// The camera's density of a camera ray starting at x0 along dir over solid angle, which it drew from its lens point:
// that point, back from the near plane; none off the image
SH_LOCAL CameraPdf SH_HOOK(CameraPdf, cameraPdf)(float3 x0, float3 dir) {
    SH_CREF(Camera) camera = SH_HERE.camera;
    const float c = dot(dir, cameraForward(camera));
    CameraPdf pdf = {};
    pdf.origin = x0;
    if (!(c > 0)) return pdf;
    pdf.origin = x0 - dir * (camera.lens.near / c);
    if (SH_RASTER(pdf.origin, dir, c).x >= 0) pdf.pdf_dir = 1 / (imageArea(camera) * c * c * c);
    return pdf;
}
// An emitter by u over the CDF of their power (main.cpp), its light slot, NONE for none; a slot's share of that power
SH_LOCAL SH_U32 SH_HOOK(BdptPick, bdptPick)(float u) {
    SH_HELD
    if (scene.pickCount == 0) return NONE;
    SH_U32 low = 0, high = scene.pickCount - 1;
    while (low < high) {
        const SH_U32 middle = (low + high) / 2;
        if (scene.pickCdf[middle] > u) high = middle;
        else low = middle + 1;
    }
    return scene.pickSlots[low];
}
SH_LOCAL float SH_HOOK(BdptShare, bdptShare)(SH_U32 j) { return j == NONE ? 0 : SH_HERE.slotShares[j]; }
// The most bounces a lamp's light takes, NONE without a limit: one more in its material's bits from 15 on
SH_LOCAL SH_U32 SH_HOOK(LampLimit, lampLimit)(SH_U32 index) {
    return (SH_HERE.materials[SH_HERE.count + 1 + index].opaque >> 15) - 1;
}
// The bounces of light paths, at most the scene's Total bounces (main.cpp)
SH_LOCAL SH_U32 SH_HOOK(LightBounces, lightBounces)() { return SH_HERE.lightBounces; }
// Half the extent of the box about the scene's triangles and strands (main.cpp's boundingBox), about whose center
// fcptSceneSphere lies
SH_LOCAL float3 SH_HOOK(SceneExtent, sceneExtent)() { return SH_HERE.boxExtent; }
