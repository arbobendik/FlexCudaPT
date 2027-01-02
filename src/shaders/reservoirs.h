// Reservoir and temporal shift hooks shared by CUDA (adapter.cuh) and Vulkan (renderer.slang)
SH_LOCAL void storeReservoir(SH_MPTR(uint4) heads, SH_MPTR(ReservoirTail) tails, SH_MPTR(SH_U32) bounces, SH_U32 i,
    SH_CREF(Reservoir) r) {
    heads[i] = SH_U4(r.seed, r.path, SH_ASUINT(r.w), SH_ASUINT(r.c));
    tails[i] = SH_NEW(ReservoirTail, r.f, r.jac, r.rc, r.dir, r.radiance);
    bounces[i] = r.bounces;
}
SH_LOCAL Reservoir SH_HOOK(LoadReservoirInitial, loadReservoirInitial)(int2 p) {
    SH_HELD
    return loadReservoir(scene.initialHead, scene.initial, scene.initialBounces, SH_PIXEL(p));
}
SH_LOCAL Reservoir SH_HOOK(LoadReservoirPrevious, loadReservoirPrevious)(int2 q) {
    SH_HELD
    return loadReservoir(scene.previousHead, scene.previous, scene.previousBounces, SH_PIXEL(q));
}
SH_LOCAL void SH_HOOK(StoreReservoirInitial, storeReservoirInitial)(int2 p, Reservoir r, FKHit x1) {
    SH_HELD
    if (onImage(p) && scene.settings.restir != 0)
        storeReservoir(scene.initialHead, scene.initial, scene.initialBounces, SH_PIXEL(p), r);
}
SH_LOCAL void SH_HOOK(StoreReservoirTemporal, storeReservoirTemporal)(int2 p, Reservoir r, FKHit x1) {
    SH_HELD
    if (onImage(p)) storeReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, SH_PIXEL(p), r);
}
SH_LOCAL void SH_HOOK(StoreReservoirPrevious, storeReservoirPrevious)(int2 p, Reservoir r, FKHit x1) {
    SH_HELD
    if (onImage(p)) storeReservoir(scene.previousHead, scene.previous, scene.previousBounces, SH_PIXEL(p), r);
}
SH_LOCAL void SH_HOOK(StorePreviousLayer, storePreviousLayer)(int2 p, SH_U32 layer, uint4 value) {}
SH_LOCAL uint4 SH_HOOK(Duplication, duplication)(int2 q) {
    return SH_U4(SH_ASUINT(SH_HERE.duplication[SH_PIXEL(q)]), 0, 0, 0);
}
SH_LOCAL uint4 SH_HOOK(TemporalShift, temporalShift)(int2 p, SH_U32 layer) { return SH_HOOK(ShiftData, shiftData)(p, layer); }
SH_LOCAL void SH_HOOK(StoreTemporalShift, storeTemporalShift)(int2 p, SH_U32 layer, uint4 value) { SH_HOOK(StoreShiftData, storeShiftData)(p, layer, value); }
#ifndef WAVE_MODULE
SH_LOCAL float3 SH_HOOK(LoadTemporalRadiance, loadTemporalRadiance)(int2 p) {
    SH_CREF(Shift) slot = SH_HERE.shifts[3 * SH_PIXEL(p) + 2];
    return SH_F3(slot.f.y, slot.f.z, slot.jac);
}
#endif
