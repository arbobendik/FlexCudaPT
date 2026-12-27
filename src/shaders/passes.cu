// FlexKernels' reuse passes sharing a workgroup's memory, its own kernels of 8 x 8 threads over the pixels beside the
// pipeline: the spatial round's count and prepass and the duplication map, of the scene a pass's record holds
#include "renderer.h"
#define PASS_KERNELS
#include "adapter.h"
__constant__ const Scene* passScene;
static __device__ const Scene& hookScene() { return *passScene; }
#include "reuse.cuh"
// The prepass judges partners by the image alone: no domain drawn; the passes draw no blue noise
static __device__ bool fcptStoredDomainTemporal(int2, unsigned, FKDomain*) { return false; }
static __device__ unsigned fkBlueNoise(unsigned, unsigned, unsigned) { return 0xFFFFFFFFu; }
static __device__ unsigned fkBlueNoiseSize() { return 512; }
// Nor shade a surface, whose closures these would read
static __device__ BSDFMaterial fkClosureMaterial(unsigned, unsigned) { return {}; }
static __device__ float fkClosureWeight(unsigned, unsigned) { return 0; }
static __device__ __forceinline__ bool fcptRoughGlassUsed() { return false; }
static __device__ __forceinline__ bool fcptThinUsed() { return false; }  // Nor ask whether one is a sheet
// Nor replay a sample, at any wavelength
static __device__ __forceinline__ bool fcptDispersionUsed() { return false; }
static __device__ uint3 pixel() {
    return make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z);
}
extern "C" __global__ void count() { restir_count_hook(pixel(), threadIdx.y * blockDim.x + threadIdx.x); }
extern "C" __global__ void prepass() { restir_prepass_hook(pixel(), threadIdx.y * blockDim.x + threadIdx.x); }
extern "C" __global__ void duplicates() {
    restir_duplicates_hook(pixel(), threadIdx, threadIdx.y * blockDim.x + threadIdx.x);
}
