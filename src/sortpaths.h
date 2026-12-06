// The paths' sort between a wavefront's launches (shaders/sortpaths.cu): each live path's index in perm, grouped by
// its key, on the default stream, unsynchronized; the live paths' count in live, which the caller reads only for the
// next launch's size
#pragma once
inline void sortPaths(CUfunction count, CUfunction scan, CUfunction scatter, CUdeviceptr keys, unsigned n,
    unsigned keyCount, CUdeviceptr counts /* keyCount + 1 */, CUdeviceptr perm /* n */, CUdeviceptr live /* 1 */) {
    CHECK(cuMemsetD32Async(counts, 0, keyCount + 1, nullptr));
    const unsigned blocks = (n + 255) / 256; // None for no paths: the scan alone, live 0
    void* counted[] = {&keys, &n, &counts};
    if (n) CHECK(cuLaunchKernel(count, blocks, 1, 1, 256, 1, 1, 0, nullptr, counted, nullptr));
    void* scanned[] = {&counts, &keyCount, &live};
    CHECK(cuLaunchKernel(scan, 1, 1, 1, 1024, 1, 1, 0, nullptr, scanned, nullptr));
    void* scattered[] = {&keys, &n, &counts, &perm};
    if (n) CHECK(cuLaunchKernel(scatter, blocks, 1, 1, 256, 1, 1, 0, nullptr, scattered, nullptr));
}
// The sort's control: the live paths in index order, ungrouped, by the same stream and read back the same way;
// counts of (n + 255) / 256 + 1
inline void compactPaths(CUfunction count, CUfunction scan, CUfunction scatter, CUdeviceptr keys, unsigned n,
    CUdeviceptr counts, CUdeviceptr perm, CUdeviceptr live) {
    unsigned blocks = (n + 255) / 256; // None for no paths: the scan alone, live 0
    void* counted[] = {&keys, &n, &counts};
    if (n) CHECK(cuLaunchKernel(count, blocks, 1, 1, 256, 1, 1, 0, nullptr, counted, nullptr));
    void* scanned[] = {&counts, &blocks, &live};
    CHECK(cuLaunchKernel(scan, 1, 1, 1, 1024, 1, 1, 0, nullptr, scanned, nullptr));
    void* scattered[] = {&keys, &n, &counts, &perm};
    if (n) CHECK(cuLaunchKernel(scatter, blocks, 1, 1, 256, 1, 1, 0, nullptr, scattered, nullptr));
}
