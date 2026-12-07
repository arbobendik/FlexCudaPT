// The paths' sort between a wavefront's launches: each live path's index grouped by its key (the material its next
// vertex shades), a counting sort in three kernels: count, scan, scatter; a key of 2^32 - 1 is a path ended, dropped.
// The lanes of a warp holding one key add to its count, or take its places, by one atomic: a few keys over millions
// of paths would otherwise serialize on their counters
#define ENDED 0xFFFFFFFFu
extern "C" __global__ void sortCount(const unsigned* keys, unsigned n, unsigned* counts) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned key = ENDED; // Past the paths: ended, as every lane takes part in the match
    if (i < n) key = keys[i];
    const unsigned same = __match_any_sync(0xFFFFFFFFu, key); // The lanes of this key, the lowest adding for all
    if (key != ENDED && (threadIdx.x & 31) == __ffs(same) - 1) atomicAdd(counts + key, __popc(same));
}
// The counts' exclusive scan in place, *live their total: one block of 1024 threads, each a run of keyCount / 1024
extern "C" __global__ void sortScan(unsigned* counts, unsigned keyCount, unsigned* live) {
    __shared__ unsigned sums[1024];
    const unsigned run = (keyCount + 1023) / 1024, first = threadIdx.x * run, last = min(first + run, keyCount);
    unsigned sum = 0;
    for (unsigned k = first; k < last; ++k) sum += counts[k];
    sums[threadIdx.x] = sum;
    __syncthreads();
    for (unsigned step = 1; step < 1024; step *= 2) { // Inclusive over the runs (Hillis-Steele)
        unsigned add = 0;
        if (threadIdx.x >= step) add = sums[threadIdx.x - step];
        __syncthreads();
        sums[threadIdx.x] += add;
        __syncthreads();
    }
    unsigned at = sums[threadIdx.x] - sum; // This run's first place
    for (unsigned k = first; k < last; ++k) {
        const unsigned count = counts[k];
        counts[k] = at, at += count;
    }
    if (threadIdx.x == 1023) *live = sums[1023];
}
// Each live path's index at its key's next place; the order within a key is free, as each path is its own
extern "C" __global__ void sortScatter(const unsigned* keys, unsigned n, unsigned* offsets, unsigned* perm) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x, lane = threadIdx.x & 31;
    unsigned key = ENDED;
    if (i < n) key = keys[i];
    const unsigned same = __match_any_sync(0xFFFFFFFFu, key), leader = __ffs(same) - 1;
    unsigned base = 0;
    if (key != ENDED && lane == leader) base = atomicAdd(offsets + key, __popc(same));
    base = __shfl_sync(same, base, leader);
    if (key != ENDED) perm[base + __popc(same & ((1u << lane) - 1))] = i;
}
// The sort's control, which moves the paths as it does without grouping them: the live paths in index order, by
// each block's live count (of 256 paths), the scan of those (sortScan) and each live path at its block's place plus
// its rank among the block's live ones
extern "C" __global__ void compactCount(const unsigned* keys, unsigned n, unsigned* counts) {
    __shared__ unsigned warps[8];
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    const unsigned live = __ballot_sync(0xFFFFFFFFu, i < n && keys[i] != ENDED);
    if ((threadIdx.x & 31) == 0) warps[threadIdx.x / 32] = __popc(live);
    __syncthreads();
    if (threadIdx.x != 0) return;
    unsigned sum = 0;
    for (unsigned k = 0; k < 8; ++k) sum += warps[k];
    counts[blockIdx.x] = sum;
}
extern "C" __global__ void compactScatter(const unsigned* keys, unsigned n, const unsigned* offsets, unsigned* perm) {
    __shared__ unsigned warps[8];
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x, lane = threadIdx.x & 31;
    const bool alive = i < n && keys[i] != ENDED;
    const unsigned live = __ballot_sync(0xFFFFFFFFu, alive);
    if (lane == 0) warps[threadIdx.x / 32] = __popc(live);
    __syncthreads();
    unsigned place = offsets[blockIdx.x] + __popc(live & ((1u << lane) - 1));
    for (unsigned k = 0; k < threadIdx.x / 32; ++k) place += warps[k];
    if (alive) perm[place] = i;
}
// A sample's last wave on a stream of its own: its live paths' states copied aside at their own slots, one thread a
// 16-byte word, and their order; then its colours, summed aside, added to the image and cleared
extern "C" __global__ void copyStates(const unsigned* perm, unsigned n, const uint4* from, uint4* to, unsigned* order,
    unsigned words) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= n * words) return;
    const unsigned t = i / words, word = i % words, path = perm[t];
    to[size_t(path) * words + word] = from[size_t(path) * words + word];
    if (word == 0) order[t] = path;
}
extern "C" __global__ void addColors(float4* to, float4* from, unsigned n) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= n) return;
    const float4 a = to[i], b = from[i];
    to[i] = make_float4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w), from[i] = make_float4(0, 0, 0, 0);
}
