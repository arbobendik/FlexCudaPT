// CPU invariant tests for A2: selective BLAS refit, previousVertices skip, and emitter/lamp light-tree updates.
#include <cuda.h>
#include <optix_stubs.h>
#include <optix_function_table_definition.h>
#include <cassert>
#include <cstring>
#include <vector>

static size_t g_allocs = 0, g_dtod = 0, g_blasRefits = 0, g_tlasBuilds = 0;
static std::vector<unsigned long long> g_refitPtrs;
extern "C" {
CUresult cuMemAlloc_v2(CUdeviceptr* p, size_t n) { ++g_allocs; *p = (CUdeviceptr)std::calloc(1, n ? n : 1); return CUDA_SUCCESS; }
CUresult cuMemFree_v2(CUdeviceptr p) { std::free((void*)p); return CUDA_SUCCESS; }
CUresult cuMemGetAddressRange_v2(CUdeviceptr* b, size_t* s, CUdeviceptr p) { if (b) *b = p; if (s) *s = 0; return CUDA_SUCCESS; }
CUresult cuMemcpyHtoD_v2(CUdeviceptr d, const void* s, size_t n) { if (n) std::memcpy((void*)d, s, n); return CUDA_SUCCESS; }
CUresult cuMemcpyDtoH_v2(void* d, CUdeviceptr s, size_t n) { if (n) std::memcpy(d, (void*)s, n); return CUDA_SUCCESS; }
CUresult cuMemcpyDtoD_v2(CUdeviceptr d, CUdeviceptr s, size_t n) { ++g_dtod; if (n) std::memcpy((void*)d, (void*)s, n); return CUDA_SUCCESS; }
CUresult cuMemsetD32_v2(CUdeviceptr d, unsigned v, size_t n) { for (size_t i = 0; i < n; ++i) ((unsigned*)d)[i] = v; return CUDA_SUCCESS; }
CUresult cuMemGetInfo_v2(size_t* f, size_t* t) { *f = *t = 1ull << 32; return CUDA_SUCCESS; }
CUresult cuTexObjectDestroy(CUtexObject) { return CUDA_SUCCESS; }
CUresult cuMipmappedArrayDestroy(CUmipmappedArray) { return CUDA_SUCCESS; }
CUresult cuMipmappedArrayCreate(CUmipmappedArray*, const CUDA_ARRAY3D_DESCRIPTOR*, unsigned) { return CUDA_SUCCESS; }
CUresult cuMipmappedArrayGetLevel(CUarray*, CUmipmappedArray, unsigned) { return CUDA_SUCCESS; }
CUresult cuMemcpy2D_v2(const CUDA_MEMCPY2D*) { return CUDA_SUCCESS; }
CUresult cuTexObjectCreate(CUtexObject*, const CUDA_RESOURCE_DESC*, const CUDA_TEXTURE_DESC*, const CUDA_RESOURCE_VIEW_DESC*) { return CUDA_SUCCESS; }
}
static OptixResult mockMemUsage(OptixDeviceContext, const OptixAccelBuildOptions*, const OptixBuildInput*, unsigned, OptixAccelBufferSizes* s) {
    *s = {64, 64, 64}; return OPTIX_SUCCESS;
}
static OptixResult mockAccelBuild(OptixDeviceContext, CUstream, const OptixAccelBuildOptions* opt, const OptixBuildInput* in,
    unsigned, CUdeviceptr, size_t, CUdeviceptr out, size_t, OptixTraversableHandle* h, const OptixAccelEmitDesc*, unsigned) {
    *h = out ? out : 1;
    if (in->type == OPTIX_BUILD_INPUT_TYPE_INSTANCES) ++g_tlasBuilds;
    else if (opt->operation == OPTIX_BUILD_OPERATION_UPDATE) {
        ++g_blasRefits;
        g_refitPtrs.push_back(in->type == OPTIX_BUILD_INPUT_TYPE_TRIANGLES ? *in->triangleArray.vertexBuffers : *in->customPrimitiveArray.aabbBuffers);
    }
    return OPTIX_SUCCESS;
}
#include "loader.h"

static void feedPipe(const std::vector<char>& bytes) {
    int fd[2]; assert(pipe(fd) == 0);
    assert(write(fd[1], bytes.data(), bytes.size()) == (ssize_t)bytes.size());
    close(fd[1]); assert(dup2(fd[0], 0) == 0); close(fd[0]);
    std::clearerr(stdin);
}
template <typename T> static void append(std::vector<char>& b, const T& v) {
    b.insert(b.end(), (const char*)&v, (const char*)&v + sizeof(v));
}

int main() {
    OPTIX_FUNCTION_TABLE_SYMBOL.optixAccelComputeMemoryUsage = mockMemUsage;
    OPTIX_FUNCTION_TABLE_SYMBOL.optixAccelBuild = mockAccelBuild;
    Scene scene{}; Loaded loaded{};
    // 3 meshes (1 tri each) + 1 world + 1 lamp
    loaded.vertices = {{0,0,0},{1,0,0},{0,1,0}, {0,0,0},{2,0,0},{0,2,0}, {0,0,0},{3,0,0},{0,3,0}};
    scene.vertices = scene.previousVertices = upload(loaded.vertices);
    scene.normals = upload(loaded.vertices); scene.generated = upload(loaded.vertices); scene.objects = upload(loaded.vertices);
    std::vector<float2> uvs(9); std::vector<float4> cols(9), tans(9); std::vector<float> passes(3);
    scene.uvs = upload(uvs); scene.colors = upload(cols); scene.tangents = upload(tans); scene.passes = upload(passes);
    loaded.lamps = {{0,0,5,1}, {0,0,0,0}, {0,0,0,10}, {0,0,-1,-1}}; scene.lampCount = 1; scene.lamps = upload(loaded.lamps);
    std::vector<OptixAabb> bounds(1, lampBox(&loaded.lamps[0].x)); loaded.bounds = (CUdeviceptr)upload(bounds);
    loaded.materials.resize(5); loaded.rows = 4; loaded.ops.resize(4); loaded.sent.resize(4); scene.ops = upload(loaded.ops);
    loaded.materials[0].program = 0; loaded.materials[1].program = 1; loaded.materials[2].program = 2; loaded.materials[3].program = 3;
    loaded.meshPrograms = {1, 1, 1, 0}; scene.count = 3;
    for (unsigned i = 0; i < 3; ++i) {
        Instance inst{}; inst.first = i; inst.count = 1; inst.key = i;
        std::copy_n(IDENTITY_ROWS, 12, inst.matrix); std::copy_n(IDENTITY_ADJUGATE, 9, inst.adjugate);
        loaded.instances.push_back(inst);
    }
    Instance lampInst{}; lampInst.first = 0; lampInst.count = 1; lampInst.world = LAMPS; lampInst.key = 4;
    loaded.instances.push_back(lampInst);
    scene.instances = upload(loaded.instances); scene.materials = upload(loaded.materials);
    scene.handle = buildScene(nullptr, scene.vertices, loaded.instances, loaded.meshes, OPTIX_BUILD_OPERATION_BUILD, loaded.top, loaded);
    // 1) Rigid move on mesh 1 (range.count=0): 0 BLAS refits, 1 TLAS rebuild, no previousVertices copy
    std::vector<char> pkt; append(pkt, 1u); append(pkt, 1u); append(pkt, 0u); append(pkt, Info{});
    float rows[21] = {1,0,0,5, 0,1,0,0, 0,0,1,0, 1,0,0, 0,1,0, 0,0,1}; append(pkt, rows); append(pkt, 0u); append(pkt, 0u); // No volume bounds
    g_blasRefits = g_tlasBuilds = g_dtod = 0; g_refitPtrs.clear(); feedPipe(pkt);
    updateScene(nullptr, scene, loaded, false);
    assert(g_blasRefits == 0 && g_tlasBuilds == 1 && scene.previousVertices == scene.vertices && g_dtod == 0);
    // 2) Deform mesh 2 with keepPrevious=false: only mesh 2 BLAS refitted, still no previousVertices copy
    pkt.clear(); append(pkt, 1u); append(pkt, 2u); append(pkt, 1u);
    float3 v2[3] = {{0,0,0},{4,0,0},{0,4,0}}; append(pkt, v2); append(pkt, v2); append(pkt, v2); append(pkt, v2);
    float2 uv2[3]{}; float4 c2[3]{}; float p2 = 0; append(pkt, uv2); append(pkt, c2); append(pkt, c2); append(pkt, p2);
    append(pkt, Info{}); float id[21] = {1,0,0,0, 0,1,0,0, 0,0,1,0, 1,0,0, 0,1,0, 0,0,1}; append(pkt, id); append(pkt, 0u); append(pkt, 0u); // No volume bounds
    g_blasRefits = g_tlasBuilds = g_dtod = 0; g_refitPtrs.clear(); feedPipe(pkt);
    updateScene(nullptr, scene, loaded, false);
    assert(g_blasRefits == 1 && g_refitPtrs[0] == (CUdeviceptr)(scene.vertices + 6) && scene.previousVertices == scene.vertices);
    // 3) Positive control: deform mesh 2 with keepPrevious=true copies old vertices before overwriting
    v2[1] = {5,0,0}; std::memcpy(pkt.data() + 12, v2, sizeof(v2));
    g_blasRefits = g_dtod = 0; feedPipe(pkt);
    updateScene(nullptr, scene, loaded, true);
    assert(scene.previousVertices != scene.vertices && g_dtod == 1 && scene.previousVertices[7].x == 4.0f && scene.vertices[7].x == 5.0f);
    // 4) No-op update (0 ranges, 0 lamps): 0 BLAS refits, 0 TLAS builds; lamp move refits only lamp BLAS
    pkt.clear(); append(pkt, 0u); append(pkt, 0u); append(pkt, 0u); g_blasRefits = g_tlasBuilds = 0; feedPipe(pkt);
    updateScene(nullptr, scene, loaded, false); assert(g_blasRefits == 0 && g_tlasBuilds == 0 && !loaded.lampsChanged);
    pkt.clear(); append(pkt, 0u); append(pkt, 1u); append(pkt, 0u);
    float4 lamp[4] = {{1,0,5,1}, {0,0,0,0}, {0,0,0,20}, {0,0,-1,-1}}; append(pkt, lamp); append(pkt, 0u); // No volume bounds
    g_blasRefits = g_tlasBuilds = 0; g_refitPtrs.clear(); feedPipe(pkt);
    updateScene(nullptr, scene, loaded, false);
    assert(g_blasRefits == 1 && g_tlasBuilds == 1 && g_refitPtrs[0] == loaded.bounds && loaded.lampsChanged);
    // 5) Emitter turn-on / turn-off in updateSteps & lamp-only loadLights in-place trail update
    std::vector<std::pair<unsigned, float>> emitters;
    unsigned long long* trails = nullptr;
    LightNode* ln = loadLights(loaded.vertices, loaded.instances, loaded.materials, loaded.lamps, trails, emitters, false, true);
    assert(emitters.size() == 1 && ln != nullptr && trails != nullptr);
    unsigned long long* const savedTrails = trails;
    loadLights(loaded.vertices, loaded.instances, loaded.materials, loaded.lamps, trails, emitters, false, false);
    assert(trails == savedTrails && emitters.size() == 1);
    // updateSteps: zero -> zero skips; zero -> emitter turns on; emitter -> zero turns off
    auto mkSteps = [&](float h1) {
        std::vector<char> s; append(s, 4u); Op ops[4]{}; append(s, ops); append(s, 0u); append(s, 0u);
        for (unsigned p = 0; p < 4; ++p) { append(s, p); append(s, p == 1 ? h1 : 0.0f); }
        append(s, ~0u); append(s, 0.0f); append(s, 0u); append(s, 0u); append(s, 0u); return s;
    };
    feedPipe(mkSteps(0.0f)); updateSteps(scene, loaded); assert(!loaded.hadMeshEmitters && !loaded.meshEmitters);
    feedPipe(mkSteps(5.0f)); updateSteps(scene, loaded); assert(!loaded.hadMeshEmitters && loaded.meshEmitters && loaded.materials[1].emitted == 5.0f);
    feedPipe(mkSteps(0.0f)); updateSteps(scene, loaded); assert(loaded.hadMeshEmitters && !loaded.meshEmitters && loaded.materials[1].emitted == 0.0f);
    std::printf("test_update_skip: ALL PASSED\n");
    return 0;
}
