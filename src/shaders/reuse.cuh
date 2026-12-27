// The hooks the reuse passes' own kernels (passes.cu) read as well, of the scene hookScene() gives
static __device__ unsigned pixelIndex(int2 p) { return p.y * hookScene().width + p.x; }
static __device__ bool onImage(int2 p) {
    return p.x >= 0 && p.y >= 0 && p.x < int(hookScene().width) && p.y < int(hookScene().height);
}
static __device__ uint2 fcptRenderSize() { return make_uint2(hookScene().width, hookScene().height); }
static __device__ unsigned fcptFrame() { return hookScene().frame; }
static __device__ unsigned fcptSamples() { return hookScene().settings.paths; }
static __device__ unsigned fcptRestirNeighbours() { return hookScene().settings.neighbors; }
static __device__ int4 fcptPairing(int2 texel, unsigned t) {
    const int sizes[] = {PAIRING_SIZES[0], PAIRING_SIZES[1], PAIRING_SIZES[2]};
    const char2 delta = hookScene().pairing[t][texel.y * sizes[t] + texel.x];
    return make_int4(delta.x, delta.y, 0, 0);
}
static __device__ Reservoir loadReservoir(const uint4* heads, const ReservoirTail* tails, const unsigned* bounces,
    unsigned i) {
    const uint4 h = heads[i]; const ReservoirTail t = tails[i];
    return {h.x, h.y, __uint_as_float(h.z), __uint_as_float(h.w), t.f, t.jac, t.rc, t.dir, t.radiance, bounces[i]};
}
static __device__ Reservoir fcptLoadReservoirTemporal(int2 p) {
    const Scene& scene = hookScene();
    return loadReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, pixelIndex(p));
}
// A reservoir's layer 0 as the passes read it: seed, path, unbiased contribution weight, confidence
static __device__ uint4 fcptReservoirPrevious(int2 q, unsigned layer) {
    return hookScene().previousHead[pixelIndex(q)];
}
static __device__ uint4 fcptReservoirTemporal(int2 q, unsigned layer) { // Layer 1: its integrand and densities
    if (!layer) return hookScene().temporalHead[pixelIndex(q)];
    const ReservoirTail& t = hookScene().temporal[pixelIndex(q)];
    return make_uint4(__float_as_uint(t.f.x), __float_as_uint(t.f.y), __float_as_uint(t.f.z), __float_as_uint(t.jac));
}
static __device__ void fcptStoreDuplication(int2 p, uint4 value) {
    if (onImage(p)) hookScene().duplication[pixelIndex(p)] = __uint_as_float(value.x);
}
static __device__ Shift texelShift(uint4 v) {
    return {make_float3(__uint_as_float(v.x), __uint_as_float(v.y), __uint_as_float(v.z)), __uint_as_float(v.w)};
}
static __device__ void fcptStoreShiftData(int2 p, unsigned layer, uint4 value) {
    if (onImage(p)) hookScene().shifts[3 * pixelIndex(p) + layer] = texelShift(value);
}
// The queue by global atomics, once per workgroup and bin
static __device__ unsigned fcptQueueCountAdd(unsigned bin, unsigned jobs) {
    return atomicAdd(hookScene().queue + 3 + bin, jobs);
}
static __device__ unsigned fcptQueueCountLoad(unsigned bin) { return hookScene().queue[3 + bin]; }
static __device__ unsigned fcptQueueCursorAdd(unsigned bin, unsigned jobs) {
    return atomicAdd(hookScene().queue + 43 + bin, jobs);
}
static __device__ void fcptQueueJobStore(unsigned index, unsigned job) {
    hookScene().queue[QUEUE_HEADER + index] = job;
}
// The indirect dispatch's size, which launches over the whole queue leave unread
static __device__ void fcptQueueDispatchStore(unsigned x, unsigned y, unsigned z) {}
