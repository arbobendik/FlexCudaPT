// Reuse-pass hooks shared by CUDA (reuse.cuh) and Vulkan (renderer.slang)
SH_LOCAL uint2 SH_HOOK(RenderSize, renderSize)() { return SH_U2(SH_HERE.width, SH_HERE.height); }
SH_LOCAL SH_U32 SH_HOOK(Frame, frame)() { return SH_HERE.frame; }
SH_LOCAL SH_U32 SH_HOOK(RestirNeighbours, restirNeighbours)() { return SH_HERE.settings.neighbors; }
SH_LOCAL Reservoir loadReservoir(SH_PTR(uint4) heads, SH_PTR(ReservoirTail) tails, SH_PTR(SH_U32) bounces, SH_U32 i) {
    const uint4 h = heads[i]; const ReservoirTail t = tails[i];
    return SH_NEW(Reservoir, h.x, h.y, SH_ASFLOAT(h.z), SH_ASFLOAT(h.w), t.f, t.jac, t.rc, t.dir, t.radiance, bounces[i]);
}
SH_LOCAL Reservoir SH_HOOK(LoadReservoirTemporal, loadReservoirTemporal)(int2 p) {
    SH_HELD
    return loadReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, SH_PIXEL(p));
}
SH_LOCAL uint4 SH_HOOK(ReservoirPrevious, reservoirPrevious)(int2 q, SH_U32 layer) {
    return SH_HERE.previousHead[SH_PIXEL(q)];
}
SH_LOCAL void SH_HOOK(StoreDuplication, storeDuplication)(int2 p, uint4 value) {
    if (onImage(p)) SH_HERE.duplication[SH_PIXEL(p)] = SH_ASFLOAT(value.x);
}
SH_LOCAL SH_U32 SH_HOOK(QueueCountLoad, queueCountLoad)(SH_U32 bin) { return SH_HERE.queue[3 + bin]; }
SH_LOCAL void SH_HOOK(QueueJobStore, queueJobStore)(SH_U32 index, SH_U32 job) { SH_HERE.queue[QUEUE_HEADER + index] = job; }
SH_LOCAL void SH_HOOK(QueueDispatchStore, queueDispatchStore)(SH_U32 x, SH_U32 y, SH_U32 z) {}
