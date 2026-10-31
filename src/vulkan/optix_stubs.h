// The OptiX host API main.cpp and loader.h call, on Vulkan: the module is renderer.slang's SPIR-V, whose one compute
// shader runs the raygen program a launch's record names in its header; a BVH is OptiX's triangles under a top level
// of one instance; the denoiser is OptiX's alone
#pragma once
#include "cuda.h"
#include "../shaders/renderer.h"
#include <optix_types.h>
#include <cstdio>
#include <cstdint>
#include <string>
#include <vector>
#include <pwd.h>
#include <sys/stat.h>
#include <unistd.h>

// What a launch pushes: the address of its record and its size
struct Launch { CUdeviceptr record; unsigned width, height, depth; };
constexpr unsigned WORKGROUP = 8; // Square, as renderer.slang's main runs, its threads in a row for launches one high

// A module: its shader, op mask and the pipeline cache its pipeline is made through, read from the cache file of this
// release's SPIR-V, keyed by its hash
struct OptixModule_t { VkShaderModule shader; Params params; VkPipelineCache cache; uint64_t key; };
// One file, beside OptiX's disk cache, of one release's pipelines: the SPIR-V's FNV-1a hash, then the cache's data,
// whose header the driver checks against its own and device. Another release's or driver's loads as no data
inline std::string cacheFile() {
    const char* cache = std::getenv("OPTIX_CACHE_PATH");
    const std::string directory = cache ? cache : "/var/tmp/OptixCache_" + std::string(getpwuid(getuid())->pw_name);
    mkdir(directory.c_str(), 0700);
    return directory + "/flex-vulkan.bin";
}
struct OptixProgramGroup_t { OptixModule module; unsigned program; };
struct OptixPipeline_t { VkPipelineLayout layout; VkPipeline pipeline; };

inline OptixResult optixInit() { return OPTIX_SUCCESS; }

inline OptixResult optixDeviceContextCreate(CUcontext, const OptixDeviceContextOptions*, OptixDeviceContext* context) {
    *context = nullptr;
    return OPTIX_SUCCESS;
}

// Of the GPU's own traversal: none on the CPU
inline OptixResult optixDeviceContextGetProperty(OptixDeviceContext, OptixDeviceProperty, void* value, size_t) {
    *(unsigned*)value = vulkan.properties.deviceType != VK_PHYSICAL_DEVICE_TYPE_CPU;
    return OPTIX_SUCCESS;
}

inline OptixResult optixDenoiserCreate(OptixDeviceContext, OptixDenoiserModelKind, const OptixDenoiserOptions*,
    OptixDenoiser* denoiser) {
    *denoiser = nullptr;
    return OPTIX_SUCCESS;
}
inline OptixResult optixDenoiserComputeMemoryResources(OptixDenoiser, unsigned, unsigned, OptixDenoiserSizes*) {
    return OPTIX_ERROR_NOT_SUPPORTED;
}
inline OptixResult optixDenoiserSetup(OptixDenoiser, CUstream, unsigned, unsigned, CUdeviceptr, size_t, CUdeviceptr,
    size_t) {
    return OPTIX_ERROR_NOT_SUPPORTED;
}
inline OptixResult optixDenoiserInvoke(OptixDenoiser, CUstream, const OptixDenoiserParams*, CUdeviceptr, size_t,
    const OptixDenoiserGuideLayer*, const OptixDenoiserLayer*, unsigned, unsigned, unsigned, CUdeviceptr, size_t) {
    return OPTIX_ERROR_NOT_SUPPORTED;
}

inline OptixResult optixModuleCreate(OptixDeviceContext, const OptixModuleCompileOptions* options,
    const OptixPipelineCompileOptions*, const char* input, size_t size, char*, size_t*, OptixModule* module) {
    std::vector<uint32_t> code(size / 4);
    std::memcpy(code.data(), input, size);
    const VkShaderModuleCreateInfo info{.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO, .codeSize = size,
        .pCode = code.data()};
    *module = new OptixModule_t{.params = *(const Params*)options->boundValues[0].boundValuePtr, // Its op mask
        .key = 0xcbf29ce484222325ull};
    for (size_t k = 0; k < size; ++k) // FNV-1a of the SPIR-V
        (*module)->key = ((*module)->key ^ (unsigned char)input[k]) * 0x100000001b3ull;
    std::vector<char> data;
    if (FILE* file = std::fopen(cacheFile().c_str(), "rb")) {
        uint64_t key = 0;
        std::fseek(file, 0, SEEK_END);
        data.resize(std::max(std::ftell(file) - long(sizeof(key)), 0l));
        std::fseek(file, 0, SEEK_SET);
        if (!std::fread(&key, sizeof(key), 1, file) || key != (*module)->key) data.clear();
        data.resize(std::fread(data.data(), 1, data.size(), file));
        std::fclose(file);
    }
    const VkPipelineCacheCreateInfo cache{.sType = VK_STRUCTURE_TYPE_PIPELINE_CACHE_CREATE_INFO,
        .initialDataSize = data.size(), .pInitialData = data.data()};
    vkCreatePipelineCache(vulkan.device, &cache, nullptr, &(*module)->cache);
    return vkCreateShaderModule(vulkan.device, &info, nullptr, &(*module)->shader) ? OPTIX_ERROR_INVALID_INPUT
        : OPTIX_SUCCESS;
}

// The module made at once, as its compile is the pipeline's: no tasks
inline OptixResult optixModuleCreateWithTasks(OptixDeviceContext context, const OptixModuleCompileOptions* options,
    const OptixPipelineCompileOptions* compile, const char* input, size_t size, char* log, size_t* logSize,
    OptixModule* module, OptixTask* first) {
    *first = nullptr;
    return optixModuleCreate(context, options, compile, input, size, log, logSize, module);
}
inline OptixResult optixTaskExecute(OptixTask, OptixTask*, unsigned, unsigned* count) {
    *count = 0;
    return OPTIX_SUCCESS;
}
inline OptixResult optixModuleGetCompilationState(OptixModule, OptixModuleCompileState* state) {
    *state = OPTIX_MODULE_COMPILE_STATE_COMPLETED;
    return OPTIX_SUCCESS;
}

// Of a raygen program its number, of the any-hit program none: traversal skips the triangle a ray leaves itself
inline OptixResult optixProgramGroupCreate(OptixDeviceContext, const OptixProgramGroupDesc* desc, unsigned count,
    const OptixProgramGroupOptions*, char*, size_t*, OptixProgramGroup* groups) {
    for (unsigned i = 0; i < count; ++i) {
        if (desc[i].kind != OPTIX_PROGRAM_GROUP_KIND_RAYGEN) {
            groups[i] = new OptixProgramGroup_t{.program = ~0u};
            continue;
        }
        const auto program = std::find_if(std::begin(PROGRAMS), std::end(PROGRAMS),
            [&](const char* name) { return !std::strcmp(name, desc[i].raygen.entryFunctionName); });
        if (program == std::end(PROGRAMS)) return OPTIX_ERROR_INVALID_VALUE;
        groups[i] = new OptixProgramGroup_t{desc[i].raygen.module, unsigned(program - std::begin(PROGRAMS))};
    }
    return OPTIX_SUCCESS;
}

inline OptixResult optixPipelineCreate(OptixDeviceContext, const OptixPipelineCompileOptions*,
    const OptixPipelineLinkOptions*, const OptixProgramGroup* groups, unsigned, char*, size_t*,
    OptixPipeline* pipeline) {
    *pipeline = new OptixPipeline_t;
    const VkPushConstantRange range{.stageFlags = VK_SHADER_STAGE_COMPUTE_BIT, .size = sizeof(Launch)};
    const VkPipelineLayoutCreateInfo layout{.sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO,
        .setLayoutCount = 1, .pSetLayouts = &vulkan.texturesLayout, .pushConstantRangeCount = 1,
        .pPushConstantRanges = &range};
    if (vkCreatePipelineLayout(vulkan.device, &layout, nullptr, &(*pipeline)->layout)) return OPTIX_ERROR_INVALID_VALUE;
    // The module's op mask as renderer.slang's OPS0 and OPS1
    const VkSpecializationMapEntry entries[] = {{0, 0, 8}, {1, 8, 8}};
    const VkSpecializationInfo specialization{2, entries, sizeof(Params), &groups[0]->module->params};
    const VkComputePipelineCreateInfo info{.sType = VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO,
        .stage = {.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_COMPUTE_BIT,
        .module = groups[0]->module->shader, .pName = "main", .pSpecializationInfo = &specialization},
        .layout = (*pipeline)->layout};
    const OptixModule module = groups[0]->module;
    if (vkCreateComputePipelines(vulkan.device, module->cache, 1, &info, nullptr, &(*pipeline)->pipeline))
        return OPTIX_ERROR_PIPELINE_LINK_ERROR;
    // The cache saved whole after the key, through a file of its own renamed into place: two renderers saving at once
    // leave one's whole, the other's pipeline coming again on its next save
    size_t size = 0;
    vkGetPipelineCacheData(vulkan.device, module->cache, &size, nullptr);
    std::vector<char> data(size);
    vkGetPipelineCacheData(vulkan.device, module->cache, &size, data.data());
    const std::string file = cacheFile(), part = file + "." + std::to_string(getpid());
    if (FILE* out = std::fopen(part.c_str(), "wb")) {
        std::fwrite(&module->key, sizeof(module->key), 1, out), std::fwrite(data.data(), 1, size, out);
        std::fclose(out);
        std::rename(part.c_str(), file.c_str());
    }
    return OPTIX_SUCCESS;
}

inline OptixResult optixModuleDestroy(OptixModule module) {
    vkDestroyShaderModule(vulkan.device, module->shader, nullptr);
    vkDestroyPipelineCache(vulkan.device, module->cache, nullptr);
    delete module;
    return OPTIX_SUCCESS;
}
inline OptixResult optixProgramGroupDestroy(OptixProgramGroup group) {
    delete group;
    return OPTIX_SUCCESS;
}
inline OptixResult optixPipelineDestroy(OptixPipeline pipeline) {
    vkDestroyPipeline(vulkan.device, pipeline->pipeline, nullptr);
    vkDestroyPipelineLayout(vulkan.device, pipeline->layout, nullptr);
    delete pipeline;
    return OPTIX_SUCCESS;
}

inline OptixResult optixSbtRecordPackHeader(OptixProgramGroup group, void* header) {
    std::memset(header, 0, OPTIX_SBT_RECORD_HEADER_SIZE);
    *(unsigned*)header = group->program;
    return OPTIX_SUCCESS;
}

inline OptixResult optixLaunch(OptixPipeline pipeline, CUstream, CUdeviceptr, size_t,
    const OptixShaderBindingTable* sbt, unsigned width, unsigned height, unsigned depth) {
    const Launch launch{sbt->raygenRecord, width, height, depth};
    const bool row = height == 1 && depth == 1;
    return run([&](VkCommandBuffer commands) {
        vkCmdBindPipeline(commands, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline->pipeline);
        vkCmdBindDescriptorSets(commands, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline->layout, 0, 1, &vulkan.textures, 0,
            nullptr);
        vkCmdPushConstants(commands, pipeline->layout, VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(launch), &launch);
        vkCmdDispatch(commands, row ? (width + WORKGROUP * WORKGROUP - 1) / (WORKGROUP * WORKGROUP)
            : (width + WORKGROUP - 1) / WORKGROUP, (height + WORKGROUP - 1) / WORKGROUP, depth);
    }) ? OPTIX_ERROR_LAUNCH_FAILURE : OPTIX_SUCCESS;
}

// The triangles of a build input, as the bottom level takes them, and the one instance of it the top level takes
struct Geometry {
    VkAccelerationStructureGeometryKHR triangles, instances;
    VkAccelerationStructureBuildGeometryInfoKHR bottom, top;
    uint32_t count;
};
inline void describe(Geometry& geometry, const OptixBuildInput& input, const OptixAccelBuildOptions& options) {
    const OptixBuildInputTriangleArray& array = input.triangleArray;
    geometry.count = array.numVertices / 3;
    geometry.triangles = {.sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
        .geometryType = VK_GEOMETRY_TYPE_TRIANGLES_KHR, .geometry = {.triangles = {
        .sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_TRIANGLES_DATA_KHR,
        .vertexFormat = VK_FORMAT_R32G32B32_SFLOAT,
        .vertexData = {.deviceAddress = array.vertexBuffers ? *array.vertexBuffers : 0},
        .vertexStride = 3 * sizeof(float), .maxVertex = array.numVertices ? array.numVertices - 1 : 0, .indexType = VK_INDEX_TYPE_NONE_KHR}}};
    geometry.instances = {.sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
        .geometryType = VK_GEOMETRY_TYPE_INSTANCES_KHR, .geometry = {.instances = {
        .sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_INSTANCES_DATA_KHR}}};
    geometry.bottom = {.sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
        .type = VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR,
        .flags = VK_BUILD_ACCELERATION_STRUCTURE_ALLOW_UPDATE_BIT_KHR,
        .mode = options.operation == OPTIX_BUILD_OPERATION_UPDATE ? VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR
        : VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR, .geometryCount = 1, .pGeometries = &geometry.triangles};
    geometry.top = {.sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
        .type = VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR, .mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR,
        .geometryCount = 1, .pGeometries = &geometry.instances};
}

// Of each level, the offsets of the top level and its instance after the bottom level in the output, each at the
// alignment of BVHs, and of the scratch for building or updating either
struct Layout { VkDeviceSize bottom, top, offset, instance, output, scratch; };
inline Layout layout(const Geometry& geometry) {
    VkAccelerationStructureBuildSizesInfoKHR bottom{.sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_SIZES_INFO_KHR},
        top = bottom;
    const uint32_t instances = 1;
    vulkan.vkGetAccelerationStructureBuildSizesKHR(vulkan.device, VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR,
        &geometry.bottom, &geometry.count, &bottom);
    vulkan.vkGetAccelerationStructureBuildSizesKHR(vulkan.device, VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR,
        &geometry.top, &instances, &top);
    const auto aligned = [](VkDeviceSize bytes) { return (bytes + 255) & ~VkDeviceSize(255); };
    const VkDeviceSize offset = aligned(bottom.accelerationStructureSize);
    const VkDeviceSize instance = offset + aligned(top.accelerationStructureSize);
    return {bottom.accelerationStructureSize, top.accelerationStructureSize, offset, instance,
        instance + sizeof(VkAccelerationStructureInstanceKHR),
        std::max({bottom.buildScratchSize, bottom.updateScratchSize, top.buildScratchSize})};
}

inline OptixResult optixAccelComputeMemoryUsage(OptixDeviceContext, const OptixAccelBuildOptions* options,
    const OptixBuildInput* inputs, unsigned, OptixAccelBufferSizes* sizes) {
    Geometry geometry;
    describe(geometry, *inputs, *options);
    const Layout bytes = layout(geometry);
    *sizes = {.outputSizeInBytes = bytes.output, .tempSizeInBytes = bytes.scratch,
        .tempUpdateSizeInBytes = bytes.scratch};
    return OPTIX_SUCCESS;
}

// Builds or updates the bottom level, created in the output on a build, then builds the top level over it, the handle
// its address
inline OptixResult optixAccelBuild(OptixDeviceContext, CUstream, const OptixAccelBuildOptions* options,
    const OptixBuildInput* inputs, unsigned, CUdeviceptr temp, size_t, CUdeviceptr output, size_t,
    OptixTraversableHandle* handle, const OptixAccelEmitDesc*, unsigned) {
    Geometry geometry;
    describe(geometry, *inputs, *options);
    const Layout bytes = layout(geometry);
    auto [allocation, offset] = find(output);
    if (options->operation == OPTIX_BUILD_OPERATION_BUILD) {
        allocation.bvhs.resize(2);
        for (int level = 0; level < 2; ++level) {
            const VkAccelerationStructureCreateInfoKHR info{
                .sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_CREATE_INFO_KHR, .buffer = allocation.buffer,
                .offset = offset + (level ? bytes.offset : 0),
                .size = level ? bytes.top : bytes.bottom,
                .type = level ? VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR : VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR};
            if (vulkan.vkCreateAccelerationStructureKHR(vulkan.device, &info, nullptr, &allocation.bvhs[level]))
                return OPTIX_ERROR_INVALID_VALUE;
        }
    }
    geometry.bottom.srcAccelerationStructure = geometry.bottom.mode == VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR
        ? allocation.bvhs[0] : VK_NULL_HANDLE;
    geometry.bottom.dstAccelerationStructure = allocation.bvhs[0];
    geometry.top.dstAccelerationStructure = allocation.bvhs[1];
    geometry.bottom.scratchData.deviceAddress = geometry.top.scratchData.deviceAddress = temp;
    const VkAccelerationStructureDeviceAddressInfoKHR bottom{
        .sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_DEVICE_ADDRESS_INFO_KHR,
        .accelerationStructure = allocation.bvhs[0]}, top{bottom.sType, nullptr, allocation.bvhs[1]};
    const VkAccelerationStructureInstanceKHR instance{.transform = {.matrix = {{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}}},
        .mask = 0xFF, .accelerationStructureReference = vulkan.vkGetAccelerationStructureDeviceAddressKHR(vulkan.device,
        &bottom)};
    geometry.instances.geometry.instances.data.deviceAddress = output + bytes.instance;
    const VkAccelerationStructureBuildRangeInfoKHR triangles{.primitiveCount = geometry.count}, instances{1};
    const VkAccelerationStructureBuildRangeInfoKHR *bottomRange = &triangles, *topRange = &instances;
    if (run([&](VkCommandBuffer commands) {
        vulkan.vkCmdBuildAccelerationStructuresKHR(commands, 1, &geometry.bottom, &bottomRange);
        vkCmdUpdateBuffer(commands, allocation.buffer, offset + bytes.instance, sizeof(instance), &instance);
        barrier(VK_PIPELINE_STAGE_ACCELERATION_STRUCTURE_BUILD_BIT_KHR,
            VK_ACCESS_ACCELERATION_STRUCTURE_READ_BIT_KHR | VK_ACCESS_ACCELERATION_STRUCTURE_WRITE_BIT_KHR
            | VK_ACCESS_SHADER_READ_BIT);
        vulkan.vkCmdBuildAccelerationStructuresKHR(commands, 1, &geometry.top, &topRange);
    })) return OPTIX_ERROR_INVALID_VALUE;
    *handle = vulkan.vkGetAccelerationStructureDeviceAddressKHR(vulkan.device, &top);
    return OPTIX_SUCCESS;
}
