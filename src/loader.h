#pragma once
#include "shaders/renderer.h"
#include <algorithm>
#include <vector>
#include <string_view>
#include <map>
#include <set>
#include <mutex>
#include <optional>
#include <tuple>
#include <utility>
#include <unordered_map>
#include <random>
#include <bit>
#include <array>
#include <thread>
#include <future>
#include <functional>
#include <atomic>
#include <cmath>
#include <cuda.h>
#include <optix_stubs.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>
#include <filesystem>
#include <sys/file.h>
inline bool serving = false; // Whether this process is a renderer, no probe or helper, whose input may be a renderer's
inline size_t memory_used = 0, memory_peak = 0; // Of the scene's allocations
inline size_t memory_had = 0, memory_free = 0; // The device's free before any scene, and as last seen
inline size_t stacks = 0, stacks_held = 0; // The bytes the largest stacks linked so far take of it, and those launched
inline size_t stacks_taken = 0; // And those of launches begun
inline std::function<bool()> reclaim; // Releases transient denoiser or trace buffers on OOM so the call can proceed
// Of bytes free those that count: a test has the renderer take others to hold FLEX_HELD MiB, none of the card's taken
inline size_t counted(size_t free) {
    static const char* held = std::getenv("FLEX_HELD");
    return free - std::min(free, held ? size_t(std::atoll(held)) << 20 : 0);
}

// The directory every Blender of the user shares: its runtime directory, its cache root without one
inline std::filesystem::path sharedDirectory() {
    const char* runtime = std::getenv("XDG_RUNTIME_DIR");
    std::error_code absent;
    const std::filesystem::path shared = runtime && std::filesystem::is_directory(runtime, absent) ? runtime
        : std::getenv("XDG_CACHE_HOME") ? std::getenv("XDG_CACHE_HOME")
        : std::filesystem::path(std::getenv("HOME") ? std::getenv("HOME") : ".") / ".cache";
    std::filesystem::create_directories(shared, absent);
    return shared;
}
// The card's memory to one of the user's renderers alone while it lives: from asking what is free until what counted on
// it is taken, as two that start at once would count on the same. Past 30 s, as of a hung holder, without it
struct Alone {
    int file = open((sharedDirectory() / "flex-card.lock").c_str(), O_CREAT | O_RDWR | O_CLOEXEC, 0644);
    Alone() {
        for (unsigned waited = 0; file >= 0 && waited < 3000 && flock(file, LOCK_EX | LOCK_NB); ++waited) usleep(10000);
    }
    ~Alone() { if (file >= 0) close(file); }
};

// Ends on a fatal error, asked: the bytes it found no memory for, a launch's those of the stacks it is the first to
// take. A renderer tells the extension why in place of an answer, unbuffered as one may be half written: the error
// and the MiB the scene took, OptiX's stacks among them, but others' memory freed meanwhile, nor what they took past
// the 1 GiB this process's programs may take besides, those free and those asked for. Its answers end at once, by which
// the extension reports it stopped, while a reader in its place, its threads and memory gone, takes its input to the
// end: a write cut off would leave Blender no result
[[noreturn]] inline void fail(int error, size_t asked = 0) {
    static std::atomic_flag failed;
    while (failed.test_and_set()) pause(); // Another thread's failure ends this one
    if (error == 719 && !asked && stacks > stacks_held) asked = stacks - stacks_held;
    if (size_t total; serving) {
        // As last seen where the error broke the context
        if (size_t free; !cuMemGetInfo(&free, &total)) memory_free = counted(free);
        size_t taken = memory_had - std::min(memory_had, memory_free);
#ifndef VK_VERSION_1_0 // Whose threads' memory the driver alone knows
        taken = std::min(taken, memory_used + std::max(stacks_held, stacks_taken) + (size_t(1) << 30));
#endif
        taken = std::max(taken, memory_used);
        const struct { int error; float taken, free, asked; } words{error, taken / 1048576.0f, memory_free / 1048576.0f,
            asked / 1048576.0f};
        const int none = open("/dev/null", O_WRONLY);
        if (write(1, &words, sizeof(words)) == sizeof(words) && dup2(none, 1) == 1)
            execl("/bin/sh", "sh", "-c", "cat; exit 1", nullptr);
    }
    std::_Exit(1);
}
#define CHECK_OF(call, asked) do { int error = (call); if (error) { \
    std::fprintf(stderr, "%s failed (%d)\n", #call, error); fail(error, asked); } } while (0)
#define CHECK(call) CHECK_OF(call, 0)

inline size_t freeMemory() {
    size_t free, total;
    CHECK(cuMemGetInfo(&free, &total));
    return counted(free);
}
// The bytes of stacks each pipeline linked takes at its launch, linked by a thread beside those that launch, and the most
// that launches took so far: the device holds them from then on, and once for all pipelines
inline std::mutex stacking;
inline std::map<OptixPipeline, size_t> stacks_of;
// An OptiX launch. Where it is the first to take larger stacks and the device surely lacks what they take beyond those it
// holds, known to 1 %, it ends as one that failed for them would, but before the driver finds it out, whose error every
// program on the card may feel; what may fit is launched
template<class... Arguments> OptixResult launchFitting(OptixPipeline pipeline, Arguments... arguments) {
    size_t bytes = 0;
    if (std::lock_guard lock(stacking); stacks_of.contains(pipeline)) bytes = stacks_of[pipeline];
    if (bytes > stacks_taken) {
        const Alone alone;
        const size_t more = bytes - stacks_taken;
#ifndef VK_VERSION_1_0
        if (more > freeMemory() && (!reclaim || !reclaim() || more > freeMemory()))
#else
        if (more - more / 64 > freeMemory() && (!reclaim || !reclaim() || more - more / 64 > freeMemory()))
#endif
            fail(719, more);
        stacks_taken = bytes;
        const OptixResult result = optixLaunch(pipeline, arguments...);
#ifndef VK_VERSION_1_0 // Whose launches wait for their end
        if (!result) CHECK(cuStreamSynchronize(nullptr)); // Its stacks taken
#endif
        return result;
    }
    return optixLaunch(pipeline, arguments...);
}

// Count items of size piped in by the extension into data. Its pipe ends only once the extension is gone, closed,
// crashed or killed, when the renderer ends too, whatever it was reading, rather than go on with what never came: true
// as it returns only with them all. Ended without exit handlers: those of OptiX unload its compiler under its threads
inline bool receive(void* data, size_t size, size_t count) {
    if (std::fread(data, size, count, stdin) != count) std::_Exit(0);
    return true;
}

inline CUdeviceptr allocate(size_t bytes, const void* data = nullptr) {
    CUdeviceptr ptr;
    {
        std::optional<Alone> alone; // Of a size to count
        if (bytes >> 20) alone.emplace();
        if (int rc = cuMemAlloc(&ptr, bytes ? bytes : 1)) { // CUDA allocates no empty arrays, as without triangles
            if ((rc != 2 && rc != -2) || !reclaim || !reclaim()) CHECK_OF(rc, bytes);
            CHECK_OF(cuMemAlloc(&ptr, bytes ? bytes : 1), bytes);
        }
    }
    memory_used += bytes ? bytes : 1;
    memory_peak = std::max(memory_peak, memory_used);
    if (bytes >> 20) memory_free = freeMemory();
    if (data) CHECK(cuMemcpyHtoD(ptr, data, bytes));
    return ptr;
}

inline void release(CUdeviceptr ptr) {
    CUdeviceptr base;
    size_t bytes;
    CHECK(cuMemGetAddressRange(&base, &bytes, ptr));
    CHECK(cuMemFree(ptr));
    memory_used -= bytes;
}

// Copy of an array on the GPU
inline CUdeviceptr copy(CUdeviceptr array) {
    CUdeviceptr base;
    size_t bytes;
    CHECK(cuMemGetAddressRange(&base, &bytes, array));
    const CUdeviceptr ptr = allocate(bytes);
    CHECK(cuMemcpyDtoD(ptr, array, bytes));
    return ptr;
}

// Zeroed array on the GPU
template <typename T> T* zeros(size_t count) {
    const CUdeviceptr ptr = allocate(count * sizeof(T));
    CHECK(cuMemsetD8(ptr, 0, count * sizeof(T)));
    return (T*)ptr;
}

// Per pixel arrays of a view, its sums of so many numbers
inline void loadView(Scene& scene, size_t pixels, size_t reservoirs, size_t summed) {
    scene.accumulation = (float4*)zeros<float>(summed);
    scene.initialHead = (uint4*)zeros<char>(reservoirs * RESERVOIR_BYTES);
    scene.initial = (ReservoirTail*)(scene.initialHead + reservoirs);
    scene.initialBounces = (unsigned*)(scene.initial + reservoirs);
    scene.previousHead = scene.temporalHead = nullptr; // Until a sample keeps or reuses them, as a still's never do
    scene.shifts = (Shift*)zeros<char>(3 * reservoirs * SHIFT_BYTES);
    scene.queue = zeros<unsigned>(QUEUE_HEADER + (3 * reservoirs + 63) / 64 * 64 + 64 * 40); // Its jobs, padded per bin
}

// The reservoirs a sample ends with where they are kept, and those of its temporal reuse
inline void loadKept(Scene& scene, size_t reservoirs) {
    if (scene.previousHead) return;
    scene.previousHead = (uint4*)zeros<char>(reservoirs * (RESERVOIR_BYTES + sizeof(float)));
    scene.previous = (ReservoirTail*)(scene.previousHead + reservoirs);
    scene.previousBounces = (unsigned*)(scene.previous + reservoirs);
    scene.duplication = (float*)(scene.previousBounces + reservoirs); // After the reservoirs, as the anchor keeps them
}
inline void loadTemporal(Scene& scene, size_t reservoirs) {
    if (scene.temporalHead) return;
    scene.temporalHead = (uint4*)zeros<char>(reservoirs * RESERVOIR_BYTES);
    scene.temporal = (ReservoirTail*)(scene.temporalHead + reservoirs);
    scene.temporalBounces = (unsigned*)(scene.temporal + reservoirs);
}

// Gaussian standard deviation with the mean distance of a 30 pixel uniform disk (Sec. 7)
constexpr float PAIRING_SIGMA = 16;

// Reuse texture pairing pixels by random 2 x 2 shuffles of consecutive link indices, giving Gaussian distributed
// offsets (Sec. 3.1): per pixel the offset to the pixel sharing its link index, wrapped to keep the texture tileable
inline char2* loadPairing(int size) {
    std::vector<int> link(size * size);
    for (int i = 0; i < size * size; ++i) link[i] = i >> 1;
    const int shuffles = PAIRING_SIGMA * PAIRING_SIGMA / 2 + 1.46f / PAIRING_SIGMA
        + 1.76f / (PAIRING_SIGMA * PAIRING_SIGMA) + 0.656f / (PAIRING_SIGMA * PAIRING_SIGMA * PAIRING_SIGMA) + 0.5f;
    std::minstd_rand random; // Seeded alike every run, for renders to repeat
    for (int s = 0; s < shuffles; ++s) // Every other shuffle is offset diagonally by one, looping over the edge
        for (int y = s % 2; y < size + s % 2; y += 2) for (int x = s % 2; x < size + s % 2; x += 2) {
            int block[4];
            for (int c = 0; c < 4; ++c) block[c] = (y + (c >> 1)) % size * size + (x + (c & 1)) % size;
            for (int c = 3; c > 0; --c) std::swap(link[block[c]], link[block[random() % (c + 1)]]);
        }
    const auto wrap = [size](int d) { return d > size / 2 ? d - size : d < -size / 2 ? d + size : d; };
    std::vector<int> first(size * size / 2, -1);
    std::vector<char2> deltas(size * size);
    for (int i = 0; i < size * size; ++i) {
        int& j = first[link[i]];
        if (j < 0) { j = i; continue; }
        const int dx = wrap(j % size - i % size), dy = wrap(j / size - i / size);
        deltas[i] = {(signed char)dx, (signed char)dy};
        deltas[j] = {(signed char)-dx, (signed char)-dy};
    }
    return (char2*)allocate(deltas.size() * sizeof(char2), deltas.data());
}

// Count elements piped in by the extension into data, uploaded into array from first on
template <typename T> void update(T* array, size_t first, size_t count, void* data) {
    receive(data, sizeof(T), count);
    CHECK(cuMemcpyHtoD((CUdeviceptr)(array + first), data, count * sizeof(T)));
}
// The same, and whether any differs from the last, on the device alone and read back
template <typename T> bool renew(T* array, size_t first, size_t count, void* data) {
    std::vector<T> last(count);
    if (count) CHECK(cuMemcpyDtoH(last.data(), (CUdeviceptr)(array + first), count * sizeof(T)));
    update(array, first, count, data);
    return std::memcmp(last.data(), data, count * sizeof(T)) != 0;
}

inline float3 operator+(float3 a, float3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
inline float3 operator-(float3 a, float3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
inline float3 operator*(float3 a, float s) { return {a.x * s, a.y * s, a.z * s}; }
inline float dot(float3 a, float3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline float3 cross(float3 a, float3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline float length(float3 a) { return std::sqrt(dot(a, a)); }
inline float3 lower(float3 a, float3 b) { return {std::min(a.x, b.x), std::min(a.y, b.y), std::min(a.z, b.z)}; }
inline float3 upper(float3 a, float3 b) { return {std::max(a.x, b.x), std::max(a.y, b.y), std::max(a.z, b.z)}; }

// Union of light bounds and of their normal cones, either for the other of no power (pbrt-v4's Union)
inline LightNode merge(const LightNode& a, const LightNode& b) {
    if (a.phi == 0) return b;
    if (b.phi == 0) return a;
    LightNode node{lower(a.low, b.low), upper(a.high, b.high), a.w, a.phi + b.phi, a.cos_theta_o};
    const float pi = M_PI, theta_a = std::acos(a.cos_theta_o), theta_b = std::acos(b.cos_theta_o);
    const float theta_d = std::acos(std::clamp(dot(a.w, b.w), -1.0f, 1.0f));
    if (std::min(theta_d + theta_b, pi) <= theta_a) return node;
    if (std::min(theta_d + theta_a, pi) <= theta_b) return node.w = b.w, node.cos_theta_o = b.cos_theta_o, node;
    // Spread over the entire sphere, else a's axis turned about the normal of both axes
    const float theta_o = (theta_a + theta_d + theta_b) / 2;
    const float3 wr = cross(a.w, b.w);
    if (theta_o >= pi || dot(wr, wr) == 0) return node.cos_theta_o = -1, node;
    node.w = a.w * std::cos(theta_o - theta_a) + cross(wr * (1 / length(wr)), a.w) * std::sin(theta_o - theta_a);
    node.cos_theta_o = std::cos(theta_o);
    return node;
}

// Surface area orientation heuristic of light bounds b in node bounds split along dimension, diffuse emitters spreading
// a quarter turn (pbrt-v4's EvaluateCost)
inline float cost(const LightNode& b, const LightNode& bounds, int dimension) {
    const float pi = M_PI, theta_o = std::acos(b.cos_theta_o), theta_w = std::min(theta_o + pi / 2, pi);
    const float sin_theta_o = std::sqrt(std::max(1 - b.cos_theta_o * b.cos_theta_o, 0.0f));
    const float m_omega = 2 * pi * (1 - b.cos_theta_o) + pi / 2 * (2 * theta_w * sin_theta_o
        - std::cos(theta_o - 2 * theta_w) - 2 * theta_o * sin_theta_o + b.cos_theta_o);
    const float3 d = bounds.high - bounds.low, e = b.high - b.low;
    return b.phi * m_omega * std::max({d.x, d.y, d.z}) / (&d.x)[dimension] * 2 * (e.x * e.y + e.y * e.z + e.z * e.x);
}

constexpr int LIGHT_BUCKETS = 12;
// Top levels of the light BVH whose second halves are built in threads of their own, 31 at most
constexpr int LIGHT_FORKS = 5;

// Light BVH over lights[start, end) appended to nodes, split between the buckets of their centroids per dimension of
// least cost, else in the middle (pbrt-v4's buildBVH), the second halves of its top levels, forks deep, each in a
// thread of its own into nodes of its own, spliced in after the first's. Returns the bounds of its root.
inline LightNode buildLights(std::vector<LightNode>& nodes, std::vector<LightNode>& lights, size_t start, size_t end,
    int forks = LIGHT_FORKS) {
    if (end - start == 1) return nodes.push_back(lights[start]), lights[start];
    LightNode bounds{};
    float3 low{INFINITY, INFINITY, INFINITY}, high = low * -1;
    for (size_t i = start; i < end; ++i) {
        bounds = merge(bounds, lights[i]);
        low = lower(low, (lights[i].low + lights[i].high) * 0.5f);
        high = upper(high, (lights[i].low + lights[i].high) * 0.5f);
    }
    const auto bucket = [&](const LightNode& light, int dimension) {
        const float3 centroid = (light.low + light.high) * 0.5f;
        return std::min(int(LIGHT_BUCKETS * ((&centroid.x)[dimension] - (&low.x)[dimension])
            / ((&high.x)[dimension] - (&low.x)[dimension])), LIGHT_BUCKETS - 1);
    };
    float least = INFINITY;
    int along = -1, split = 0;
    for (int dimension = 0; dimension < 3; ++dimension) if ((&high.x)[dimension] > (&low.x)[dimension]) {
        LightNode buckets[LIGHT_BUCKETS] = {};
        for (size_t i = start; i < end; ++i)
            buckets[bucket(lights[i], dimension)] = merge(buckets[bucket(lights[i], dimension)], lights[i]);
        for (int s = 1; s < LIGHT_BUCKETS - 1; ++s) {
            LightNode below{}, above{};
            for (int j = 0; j <= s; ++j) below = merge(below, buckets[j]);
            for (int j = s + 1; j < LIGHT_BUCKETS; ++j) above = merge(above, buckets[j]);
            const float total = cost(below, bounds, dimension) + cost(above, bounds, dimension);
            if (total > 0 && total < least) least = total, along = dimension, split = s;
        }
    }
    size_t middle = along < 0 ? start : std::partition(lights.begin() + start, lights.begin() + end,
        [&](const LightNode& light) { return bucket(light, along) <= split; }) - lights.begin();
    if (middle == start || middle == end) middle = (start + end) / 2;
    const size_t index = nodes.size();
    nodes.emplace_back();
    std::vector<LightNode> apart; // The second half's nodes, numbered from its own root
    std::future<LightNode> later;
    if (forks)
        later = std::async(std::launch::async, [&] { return buildLights(apart, lights, middle, end, forks - 1); });
    const LightNode first = buildLights(nodes, lights, start, middle, std::max(forks - 1, 0));
    const unsigned second = nodes.size();
    LightNode node = merge(first, forks ? later.get() : buildLights(nodes, lights, middle, end, 0));
    for (LightNode& below : apart) below.child += below.leaf ? 0 : second; // A leaf's child is its triangle
    nodes.insert(nodes.end(), apart.begin(), apart.end());
    node.child = second;
    node.leaf = false;
    return nodes[index] = node;
}

// A point of a mesh through an instance's transform, in doubles
inline float3 place(const Instance& instance, float3 p) {
    const float* m = instance.matrix;
    const auto row = [&](int j) { return float(double(p.x) * m[4 * j] + double(p.y) * m[4 * j + 1]
        + double(p.z) * m[4 * j + 2] + m[4 * j + 3]); };
    return {row(0), row(1), row(2)};
}

// A lamp's bounds of its rows: its sphere's, or its area light's rectangle's
inline OptixAabb lampBox(const float* row) {
    const float3 c{row[0], row[1], row[2]}, e{row[3] + std::abs(row[4]) + std::abs(row[8]),
        row[3] + std::abs(row[5]) + std::abs(row[9]), row[3] + std::abs(row[6]) + std::abs(row[10])};
    return {c.x - e.x, c.y - e.y, c.z - e.z, c.x + e.x, c.y + e.y, c.z + e.z};
}

// Light BVH over the instances' emitting triangles, as leaves of their bounds, normal and power pi * emitted * area in
// the world and over the lamps, else a leaf of no power, uploaded to the GPU with the trails to the triangles' leaves
// by their numbers in the scene's order, then the lamps' (pbrt-v4's bit trails)
// Its leaves into emitters too, each its slot (lightSlot's) and power, none for a lamp of a radius of 1e4 or more (a
// sun, a sphere far off): where bidirectional views' light paths start, by power, soft lamps' as beams
inline LightNode* loadLights(const std::vector<float3>& vertices, const std::vector<Instance>& instances,
    const std::vector<Material>& materials, const std::vector<float4>& lamps, unsigned long long*& trails,
    std::vector<std::pair<unsigned, float>>& emitters, bool meshEmitters = true, bool fullTrails = true) {
    std::vector<LightNode> lights, nodes;
    if (meshEmitters) for (unsigned i = 0; i < instances.size(); ++i) for (unsigned m = instances[i].first; m < instances[i].first +
        instances[i].count; ++m) {
        const unsigned t = instances[i].key + m - instances[i].first;
        if (!(materials[t].emitted > 0) || instances[i].world >= STRANDS)
            continue; // Strands sampled by no light
        const float3 a = place(instances[i], vertices[3 * m]), b = place(instances[i], vertices[3 * m + 1]);
        const float3 c = place(instances[i], vertices[3 * m + 2]), n = cross(b - a, c - a);
        if (length(n) > 0)
            lights.push_back({lower(lower(a, b), c), upper(upper(a, b), c), n * (1 / length(n)),
                float(M_PI) * materials[t].emitted * length(n) / 2, 1, m, i, true});
    }
    for (unsigned k = 0; 4 * k < lamps.size(); ++k) {
        const float* row = &lamps[4 * k].x;
        if (!(row[11] > 0)) continue; // Of no power, sampled by no light
        const OptixAabb box = lampBox(row);
        lights.push_back({{box.minX, box.minY, box.minZ}, {box.maxX, box.maxY, box.maxZ}, {row[12], row[13], row[14]},
            row[11], row[3] > 0 ? row[15] : 1, // A flat one's spread is its light paths' alone
            unsigned(materials.size() - lamps.size() / 4) + k, k,
            row[3] > 0 ? 2 + 3 * (row[7] > 0) : 3 + (row[7] > 0)}); // A soft sphere's 5
    }
    emitters.clear();
    for (const LightNode& light : lights) if (light.phi > 0 && !(light.leaf >= 2
        && lamps[4 * light.instance].w >= 1e4f)) emitters.push_back({light.leaf >= 2 ? light.child
        : instances[light.instance].key + light.child - instances[light.instance].first, light.phi});
    if (lights.empty()) lights.push_back({.leaf = true});
    buildLights(nodes, lights, 0, lights.size());
    std::vector<unsigned long long> trail(nodes.size());
    std::vector<unsigned> depth(nodes.size());
    for (size_t i = 0; i < nodes.size(); ++i)
        if (!nodes[i].leaf) trail[i + 1] = trail[i], trail[nodes[i].child] = trail[i] | 1ull << depth[i],
            depth[i + 1] = depth[nodes[i].child] = depth[i] + 1;
    if (!meshEmitters) {
        const size_t lampCount = lamps.size() / 4, base = materials.size() - lampCount;
        std::vector<unsigned long long> lampLeaves(lampCount);
        for (size_t i = 0; i < nodes.size(); ++i)
            if (nodes[i].leaf >= 2 && nodes[i].phi > 0) lampLeaves[nodes[i].child - base] = trail[i];
        if (fullTrails) {
            trails = (unsigned long long*)allocate(materials.size() * sizeof(unsigned long long));
            if (!materials.empty()) CHECK(cuMemsetD32((CUdeviceptr)trails, 0, 2 * materials.size()));
        }
        if (lampCount)
            CHECK(cuMemcpyHtoD((CUdeviceptr)(trails + base), lampLeaves.data(), lampCount * sizeof(unsigned long long)));
        return (LightNode*)allocate(nodes.size() * sizeof(LightNode), nodes.data());
    }
    std::vector<unsigned long long> leaves(materials.size());
    for (size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].leaf && nodes[i].phi > 0) leaves[nodes[i].leaf >= 2 ? nodes[i].child : instances[nodes[i].instance].key
            + nodes[i].child - instances[nodes[i].instance].first] = trail[i]; // Not the placeholder of a scene
            // without emitters
    trails = (unsigned long long*)allocate(leaves.size() * sizeof(unsigned long long), leaves.data());
    return (LightNode*)allocate(nodes.size() * sizeof(LightNode), nodes.data());
}

// BVH of a mesh's triangles and the scratch and output it is refit in
struct Mesh { unsigned long long handle; CUdeviceptr temp, output; };
// An instance's size (Instance::size), of the coordinates its mesh reaches at most, once a mesh, and of its materials:
// so few numbers where a mesh is small and near that no ray's start needs its triangle's own
struct Reach { float x = 0, y = 0, z = 0; };
inline Reach reached(const float3* vertices, size_t count) {
    Reach r;
    for (const float3* p = vertices; p < vertices + count; ++p)
        r.x = std::max(r.x, std::abs(p->x)), r.y = std::max(r.y, std::abs(p->y)), r.z = std::max(r.z, std::abs(p->z));
    return r;
}
inline float sized(const Instance& instance, const Reach& reach, const std::vector<Material>& materials) {
    if (instance.world >= STRANDS || !instance.count) return 0;
    double size = 0;
    for (const float* m = instance.matrix; m < instance.matrix + 12; m += 4) size += std::abs(double(m[0])) * reach.x
        + std::abs(double(m[1])) * reach.y + std::abs(double(m[2])) * reach.z + std::abs(double(m[3]));
    if (!(size <= SIZES / 1.001)) return 0;
    const auto first = materials.begin() + instance.key, last = first + instance.count;
    const float told = std::max(float(size * 1.001), 1e-30f);
    return std::all_of(first, last, [](const Material& m) { return (m.opaque & SOLID) != 0; }) ? -told : told;
}
// Of the scene last loaded: its arrays besides the vertices, the meshes' vertices, the instances and materials its
// light BVH is built from, the BVHs of its meshes by first triangle and the buffer of the BVH over its instances
struct HairTable;
struct Loaded { std::vector<CUdeviceptr> arrays; std::vector<float3> vertices; std::vector<Instance> instances;
    std::vector<Material> materials; std::map<unsigned, Mesh> meshes; CUdeviceptr top{};
    std::vector<Op> ops; std::vector<unsigned> bakes, rebakes; CUdeviceptr bakeOps, bounds; unsigned rows;
    std::vector<std::tuple<CUtexObject, CUtexObject, CUmipmappedArray, size_t>> textures;
    std::vector<HairTable> tables; std::vector<float4> hairs; std::future<void> baking; // Hair tables, as they bake
    std::vector<float4> lamps; // The lamps' rows, which the light tree bounds
    std::array<float3, 2> box{}; // About a scene with a flat lamp, found as it loads or moves (boundingBox)
    size_t piped{}, baked{}; bool shrunk{}; // The piped texels, the bakes' room past them, and whether it was let go
    std::vector<bool> blockers, passed; // Per instance, whether its every triangle blocks shadow rays, and whether some
    // passes them otherwise than paths, which VEILS then marks too
    bool deformed{}; // Whether an update since last asked changed a mesh in its own space, not only moved its
    // instances, or a texture, or what its materials read of the mesh or of its object
    std::vector<Op> sent; // The materials' steps as last piped, which the kept ones' bakes mark since
    std::unordered_map<unsigned, size_t> looks; // Per mesh, by its first triangle, as instances share it, the hash of
    // its UVs, colors and passes as last piped, 0 not known
    unsigned changed{}; // What the last steps changed, not only sent again: a material's (1), the world's (2)
    bool sceneSame{}; // Whether the last SCENE kept topology, rigid meshes, images, lamp geometry and material flags
    size_t sceneDigest{}; // Fingerprint of those across SCENE loads, 0 when incompatible
    std::vector<unsigned char> meshPrograms; // Programs used by non-strand mesh triangles
    bool meshEmitters{}, hadMeshEmitters{}, lampsChanged{}; // Non-strand mesh emission and lamp moves
    struct { unsigned count, ops, texels, baked, bakes, rows, only, triangles, instances, images; } header; }; // Its counts
inline size_t hashBytes(size_t h, const void* data, size_t bytes) {
    return h * 1099511628211ull ^ std::hash<std::string_view>{}({(const char*)data, bytes});
}

// Of an image's texels in its format, a level's of half its width and height, odd ones floored, each texel the mean of
// the 2 x 2 it covers in linear light: floats as they are, halves rounded back, RGBA8 and 16-bit UNORM rounded to their
// nearest, RGBA8 decoded from sRGB first and encoded again if it is
inline std::vector<char> halved(const std::vector<char>& above, unsigned width, unsigned height, unsigned form,
    bool srgb) {
    const unsigned w = std::max(width / 2, 1u), h = std::max(height / 2, 1u), sizes[] = {16, 4, 8, 8};
    std::vector<char> below(size_t(w) * h * sizes[form]);
    static const auto decoded = [] { // Of sRGB bytes, as read below
        std::array<float, 256> table;
        for (int k = 0; k < 256; ++k) table[k] = k / 255.0f <= 0.04045f ? k / 255.0f / 12.92f
            : std::pow((k / 255.0f + 0.055f) / 1.055f, 2.4f);
        return table;
    }();
    static const auto encoded = [] { // Exact linear thresholds where sRGB byte encoding rounds up to k + 1
        std::array<float, 255> table;
        const auto encode = [](float v) {
            const float s = v <= 0.0031308f ? v * 12.92f : 1.055f * std::pow(v, 1 / 2.4f) - 0.055f;
            return std::lround(std::clamp(s, 0.0f, 1.0f) * 255);
        };
        for (int k = 0; k < 255; ++k) {
            uint32_t lo = 0, hi = 0x3f800000u;
            while (lo < hi) {
                const uint32_t mid = lo + (hi - lo) / 2;
                if (encode(std::bit_cast<float>(mid)) > k) hi = mid;
                else lo = mid + 1;
            }
            table[k] = std::bit_cast<float>(lo);
        }
        return table;
    }();
    const auto encodeSrgb = [](float v) -> unsigned char {
        unsigned lo = 0;
        if (v >= encoded[lo + 127]) lo += 128;
        if (v >= encoded[lo + 63]) lo += 64;
        if (v >= encoded[lo + 31]) lo += 32;
        if (v >= encoded[lo + 15]) lo += 16;
        if (v >= encoded[lo + 7]) lo += 8;
        if (v >= encoded[lo + 3]) lo += 4;
        if (v >= encoded[lo + 1]) lo += 2;
        if (v >= encoded[lo]) lo += 1;
        return (unsigned char)lo;
    };
    const unsigned dx = width > 1 ? 1u : 0u;
    const size_t dy = height > 1 ? width : 0u;
    const auto rows = [&](unsigned y0, unsigned y1) {
        if (form == 0) {
            const float* const src = (const float*)above.data();
            float* const dst = (float*)below.data();
            for (unsigned y = y0; y < y1; ++y) {
                const size_t r0 = size_t(2 * y) * width, r1 = r0 + dy, out = size_t(y) * w;
                for (unsigned x = 0; x < w; ++x) {
                    const size_t p00 = 4 * (r0 + 2 * x), p01 = p00 + 4 * dx, p10 = 4 * (r1 + 2 * x), p11 = p10 + 4 * dx;
                    for (int c = 0; c < 4; ++c)
                        dst[4 * (out + x) + c] = (src[p00 + c] + src[p01 + c] + src[p10 + c] + src[p11 + c]) / 4;
                }
            }
        } else if (form == 2) {
            const _Float16* const src = (const _Float16*)above.data();
            _Float16* const dst = (_Float16*)below.data();
            for (unsigned y = y0; y < y1; ++y) {
                const size_t r0 = size_t(2 * y) * width, r1 = r0 + dy, out = size_t(y) * w;
                for (unsigned x = 0; x < w; ++x) {
                    const size_t p00 = 4 * (r0 + 2 * x), p01 = p00 + 4 * dx, p10 = 4 * (r1 + 2 * x), p11 = p10 + 4 * dx;
                    for (int c = 0; c < 4; ++c)
                        dst[4 * (out + x) + c] = _Float16((float(src[p00 + c]) + float(src[p01 + c])
                            + float(src[p10 + c]) + float(src[p11 + c])) / 4);
                }
            }
        } else if (form == 3) {
            const uint16_t* const src = (const uint16_t*)above.data();
            uint16_t* const dst = (uint16_t*)below.data();
            for (unsigned y = y0; y < y1; ++y) {
                const size_t r0 = size_t(2 * y) * width, r1 = r0 + dy, out = size_t(y) * w;
                for (unsigned x = 0; x < w; ++x) {
                    const size_t p00 = 4 * (r0 + 2 * x), p01 = p00 + 4 * dx, p10 = 4 * (r1 + 2 * x), p11 = p10 + 4 * dx;
                    for (int c = 0; c < 4; ++c)
                        dst[4 * (out + x) + c] = uint16_t(std::lround(((src[p00 + c] / 65535.0f
                            + src[p01 + c] / 65535.0f + src[p10 + c] / 65535.0f + src[p11 + c] / 65535.0f) / 4) * 65535));
                }
            }
        } else if (srgb) {
            const unsigned char* const src = (const unsigned char*)above.data();
            unsigned char* const dst = (unsigned char*)below.data();
            for (unsigned y = y0; y < y1; ++y) {
                const size_t r0 = size_t(2 * y) * width, r1 = r0 + dy, out = size_t(y) * w;
                for (unsigned x = 0; x < w; ++x) {
                    const size_t p00 = 4 * (r0 + 2 * x), p01 = p00 + 4 * dx, p10 = 4 * (r1 + 2 * x), p11 = p10 + 4 * dx;
                    const size_t d = 4 * (out + x);
                    for (int c = 0; c < 3; ++c)
                        dst[d + c] = encodeSrgb((decoded[src[p00 + c]] + decoded[src[p01 + c]] + decoded[src[p10 + c]]
                            + decoded[src[p11 + c]]) / 4);
                    dst[d + 3] = (unsigned char)std::lround(((src[p00 + 3] / 255.0f + src[p01 + 3] / 255.0f
                        + src[p10 + 3] / 255.0f + src[p11 + 3] / 255.0f) / 4) * 255);
                }
            }
        } else {
            const unsigned char* const src = (const unsigned char*)above.data();
            unsigned char* const dst = (unsigned char*)below.data();
            for (unsigned y = y0; y < y1; ++y) {
                const size_t r0 = size_t(2 * y) * width, r1 = r0 + dy, out = size_t(y) * w;
                for (unsigned x = 0; x < w; ++x) {
                    const size_t p00 = 4 * (r0 + 2 * x), p01 = p00 + 4 * dx, p10 = 4 * (r1 + 2 * x), p11 = p10 + 4 * dx;
                    const size_t d = 4 * (out + x);
                    for (int c = 0; c < 4; ++c)
                        dst[d + c] = (unsigned char)std::lround(((src[p00 + c] / 255.0f + src[p01 + c] / 255.0f
                            + src[p10 + c] / 255.0f + src[p11 + c] / 255.0f) / 4) * 255);
                }
            }
        }
    };
    const unsigned threads = size_t(w) * h < 4096 ? 1u : std::max(1u, std::min(h, std::thread::hardware_concurrency()));
    if (threads == 1) rows(0, h);
    else {
        std::vector<std::thread> workers(threads);
        for (unsigned t = 0; t < threads; ++t)
            workers[t] = std::thread(rows, unsigned(size_t(h) * t / threads), unsigned(size_t(h) * (t + 1) / threads));
        for (std::thread& worker : workers) worker.join();
    }
    return below;
}

// An image piped in, of its width and height, its extension in bits 24 and 25, in 26 and 27 its format (floats, RGBA8,
// halves or 16-bit UNORM, read as k / 65535 rounded) and sRGB in 29, with its mip chain down to one texel if bit 31
// of its width asks for one, as some read samples it by its ray's cone, as two
// textures: one the shaders read whole texels of its first level, RGBA8 as their bytes, others as their floats; and one
// that filters linearly, by its extension, RGBA8 as k / 255 decoded from sRGB if it is, to the image's index's place
// and the next. Its texels baked here instead where given
inline void texture(unsigned width, unsigned shape, Loaded& loaded, CUtexObject* objects, const void* baked = nullptr,
    size_t* digest = nullptr) {
    const bool chained = width >> 31;
    width &= ~(1u << 31);
    const unsigned form = shape >> 26 & 3, height = shape & 0xFFFFFF, sizes[] = {16, 4, 8, 8};
    std::vector<char> texels((size_t(width) * sizes[form] * height + 15) / 16 * 16); // As piped, in whole float4s
    if (baked) std::copy_n((const char*)baked, texels.size(), texels.data());
    else receive(texels.data(), 1, texels.size());
    if (digest) {
        const unsigned meta[] = {width | (unsigned(chained) << 31), shape};
        *digest = hashBytes(hashBytes(*digest, meta, sizeof(meta)), texels.data(), texels.size());
    }
    const decltype(CU_AD_FORMAT_FLOAT) formats[] = {CU_AD_FORMAT_FLOAT, CU_AD_FORMAT_UNSIGNED_INT8, CU_AD_FORMAT_HALF,
        CU_AD_FORMAT_UNSIGNED_INT16};
    const unsigned levels = chained ? std::bit_width(std::max(width, height)) : 1;
    const CUDA_ARRAY3D_DESCRIPTOR array{width, height, 0, formats[form], 4, 0};
    CUmipmappedArray chain;
    CHECK(cuMipmappedArrayCreate(&chain, &array, levels));
    CUarray first;
    size_t bytes = 0;
    for (unsigned k = 0, w = width, h = height; k < levels; ++k) {
        if (k) texels = halved(texels, w, h, form, shape >> 29 & 1), w = std::max(w / 2, 1u), h = std::max(h / 2, 1u);
        CUarray level;
        CHECK(cuMipmappedArrayGetLevel(&level, chain, k));
        if (!k) first = level;
        const CUDA_MEMCPY2D copy{.srcMemoryType = CU_MEMORYTYPE_HOST, .srcHost = texels.data(),
            .srcPitch = w * sizes[form], .dstMemoryType = CU_MEMORYTYPE_ARRAY, .dstArray = level,
            .WidthInBytes = w * sizes[form], .Height = h};
        CHECK(cuMemcpy2D(&copy));
        bytes += size_t(w) * sizes[form] * h;
    }
    const CUDA_RESOURCE_DESC resource{.resType = CU_RESOURCE_TYPE_ARRAY, .res = {.array = {first}}};
    const CUDA_TEXTURE_DESC sampling{.addressMode = {CU_TR_ADDRESS_MODE_CLAMP, CU_TR_ADDRESS_MODE_CLAMP},
        .filterMode = CU_TR_FILTER_MODE_POINT, .flags = form == 1 ? unsigned(CU_TRSF_READ_AS_INTEGER) : 0};
    const decltype(CU_TR_ADDRESS_MODE_WRAP) extensions[] = {CU_TR_ADDRESS_MODE_WRAP, CU_TR_ADDRESS_MODE_CLAMP,
        CU_TR_ADDRESS_MODE_BORDER, CU_TR_ADDRESS_MODE_MIRROR}, extension = extensions[shape >> 24 & 3];
    CUDA_RESOURCE_DESC mipmapped{.resType = CU_RESOURCE_TYPE_MIPMAPPED_ARRAY};
    mipmapped.res.mipmap.hMipmappedArray = chain;
    const CUDA_TEXTURE_DESC filtering{.addressMode = {extension, extension}, .filterMode = CU_TR_FILTER_MODE_LINEAR,
        .flags = CU_TRSF_NORMALIZED_COORDINATES | (shape >> 29 & 1 ? CU_TRSF_SRGB : 0),
        .mipmapFilterMode = CU_TR_FILTER_MODE_LINEAR, .maxMipmapLevelClamp = float(levels - 1)};
    CHECK(cuTexObjectCreate(&objects[0], &resource, &sampling, nullptr));
    CHECK(cuTexObjectCreate(&objects[1], &mipmapped, &filtering, nullptr));
    memory_peak = std::max(memory_peak, memory_used += bytes);
    loaded.textures.emplace_back(objects[0], objects[1], chain, bytes);
}

// Chiang's far field of hair, per lobe p (R, TT, TRT, the rest) the product of a longitudinal term M_p in the light's
// angle and an azimuthal one N_p in its azimuth about the fiber, at the viewer's sine so, averaged over the offset h
// across the fiber: M_p's integral over each of the rows of FK's hairRow, uniform in asinh of the light's angle from
// lobe p's cone (tilted by alpha times -2, 1, 4, 0) over its width (w times 1, 1/2, 2, 2, the first times r0), by
// 4-point Gauss-Legendre; N_p's over each of np columns of the azimuth, for each absorption sigma, the lobes' centres
// over 64 h per column histogrammed and convolved with the trimmed logistic of scale s integrated over the column, the
// rest uniform. v is the lobes' variance (w its width), v0 that of R's alone, eta the index. Into rows (4 per row) and
// columns (4 per column and sigma)
inline void bakeHair(double so, double v, double v0, double r0, double s, double alpha, double eta, unsigned nt,
    unsigned np, const std::vector<double>& sigmas, double* rows, double* columns) {
    const double pi = M_PI, to = std::asin(so), vs[4] = {v0, v / 4, 4 * v, 4 * v}, tilts[4] = {-2, 1, 4, 0};
    const double w = std::max(std::sqrt(v) / 2, 1e-5), widths[4] = {w * r0, w / 2, 2 * w, 2 * w};
    const double gx[4] = {-0.8611363116, -0.3399810436, 0.3399810436, 0.8611363116},
        gw[4] = {0.3478548451, 0.6521451549, 0.6521451549, 0.3478548451};
    const auto logI0 = [](double x) { x = std::abs(x); return x < 500 ? std::log(std::cyl_bessel_i(0.0, x))
        : x - std::log(2 * M_PI * x) / 2 + std::log1p(1 / (8 * x) + 9 / (128 * x * x)); };
    for (int p = 0; p < 4; ++p) {
        const double cone = tilts[p] * alpha - to, a = std::asinh(pi / widths[p]);
        for (unsigned i = 0; i < nt; ++i) {
            double m = 0;
            for (int g = 0; g < 4; ++g) {
                const double u = (i + 0.5 + gx[g] / 2) * 2 / nt - 1, ti = cone + widths[p] * std::sinh(u * a);
                if (std::abs(ti) >= pi / 2) continue;
                const double tilted = to - tilts[p] * alpha, log_m = -std::sin(ti) * std::sin(tilted) / vs[p]
                    + logI0(std::cos(ti) * std::cos(tilted) / vs[p]) - std::log(vs[p]) - 1 / vs[p]
                    - std::log1p(-std::exp(-2 / vs[p]));
                m += gw[g] / 2 * std::exp(log_m) * std::cos(ti) * widths[p] * std::cosh(u * a) * a * 2 / nt;
            }
            rows[4 * i + p] = m;
        }
    }
    const double d = 2 * pi / np, st = so / eta, ct = std::sqrt(1 - st * st), trim = 1 - 2 / (1 + std::exp(pi / s));
    const long nh = long(np) * 64;
    const int half = int(np / 2), reach = std::min(half, int(std::ceil(20 * s / d)) + 1),
        first = reach == half ? -half + 1 : -reach;
    const auto logistic = [&](double x) { return 1 / (1 + std::exp(-x / s)); };
    std::vector<double> histogram(3 * np);
    for (size_t k = 0; k < sigmas.size(); ++k) {
        std::fill(histogram.begin(), histogram.end(), 0.0);
        double rest = 0;
        for (long n = 0; n < nh; ++n) {
            const double h = -1 + (n + 0.5) * 2 / nh, go = std::asin(h), gt = std::asin(h * std::cos(to) / eta / ct);
            const double c = std::cos(to) * std::cos(go), s2 = (1 - c * c) / (eta * eta);
            const double t = s2 >= 1 ? 0 : std::sqrt(1 - s2), rs = (c - eta * t) / (c + eta * t),
                rp = (eta * c - t) / (eta * c + t), f = s2 >= 1 ? 1 : (rs * rs + rp * rp) / 2;
            const double through = std::exp(-sigmas[k] * 2 * std::cos(gt) / ct), a1 = (1 - f) * (1 - f) * through,
                a2 = a1 * through * f, energy[3] = {f, a1, a2};
            rest += a2 > 0 ? a2 * through * f / (1 - through * f) / nh : 0;
            for (int p = 0; p < 3; ++p) {
                double centre = 2 * p * gt - 2 * go + p * pi;
                centre -= 2 * pi * std::floor((centre + pi) / (2 * pi));
                histogram[p * np + std::min(np - 1, unsigned((centre + pi) / d))] += energy[p] / nh;
            }
        }
        double* into = columns + 4 * np * k;
        for (unsigned j = 0; j < np; ++j) {
            for (int p = 0; p < 3; ++p) {
                double m = 0; // Each centre uniform in its column: the logistic over one column's box of another
                for (int q = first; q <= reach; ++q) m += histogram[p * np + (j - q + np) % np]
                    * (q == half ? (logistic(pi) - logistic((q - 1) * d)) / trim
                        : (logistic((q + 1) * d) - logistic((q - 1) * d)) / 2 / trim);
                into[4 * j + p] = m;
            }
            into[4 * j + 3] = rest / np;
        }
    }
}

// A hair material's tables, by bakeHair at no viewer angles evenly from pole to pole, nt = 4 no rows and np = 8 no columns, as
// running sums from 0, RGBA its lobes: its rows' (nt + 1 wide), and its columns' for each sigma in turn (np + 2 wide,
// the last past the total by the first column's, across the seam), which the renderer reads as differences of adjacent
// sums and samples by their search
struct HairTable { double v, v0, r0, s, alpha, eta; unsigned no; std::vector<float4> rows, columns; };
// Each table's, their slices taken in turn by a worker on every core, the largest tables' first
inline void hairTables(std::vector<HairTable>& tables, const std::vector<double>& sigmas) {
    const size_t k = sigmas.size();
    std::vector<std::pair<HairTable*, unsigned>> slices;
    for (HairTable& t : tables) {
        t.rows.assign(size_t(t.no) * (4 * t.no + 1), {}), t.columns.assign(t.no * k * (8 * t.no + 2), {});
        for (unsigned o = 0; o < t.no; ++o) slices.push_back({&t, o});
    }
    std::stable_sort(slices.begin(), slices.end(), [](auto& a, auto& b) { return a.first->no > b.first->no; });
    std::atomic<size_t> next = 0;
    std::vector<std::thread> workers(std::max<size_t>(1, std::min<size_t>(slices.size(),
        std::thread::hardware_concurrency())));
    for (std::thread& worker : workers) worker = std::thread([&] {
        std::vector<double> m, n;
        const auto sums = [](const double* x, unsigned count, bool seam, float4* into) {
            double a[4] = {};
            for (unsigned i = 0; i <= count + seam; ++i) {
                into[i] = {float(a[0]), float(a[1]), float(a[2]), float(a[3])};
                for (int p = 0; p < 4; ++p) a[p] += x[4 * (i % count) + p];
            }
        };
        for (size_t i; (i = next++) < slices.size();) {
            const auto [t, o] = slices[i];
            const unsigned no = t->no, nt = 4 * no, np = 8 * no;
            m.resize(4 * nt), n.resize(4 * np * k);
            bakeHair(std::sin(M_PI * o / (no - 1) - M_PI / 2), t->v, t->v0, t->r0, t->s, t->alpha, t->eta, nt, np,
                sigmas, m.data(), n.data());
            sums(m.data(), nt, false, &t->rows[size_t(o) * (nt + 1)]);
            for (size_t q = 0; q < k; ++q) sums(&n[4 * np * q], np, true, &t->columns[(o * k + q) * (np + 2)]);
        }
    });
    for (std::thread& worker : workers) worker.join();
}

// Refittable BVH over count triangles of vertices, or segments of strands by their bounds, built into temp and output
// allocated for it or refit in them
inline unsigned long long buildBVH(OptixDeviceContext context, CUdeviceptr vertices, unsigned count,
    OptixBuildOperation operation, CUdeviceptr& temp, CUdeviceptr& output, bool strands = false) {
    unsigned flags = OPTIX_GEOMETRY_FLAG_NONE; // Any-hit only skips triangles, of rays enabling it
    OptixBuildInput input{.type = OPTIX_BUILD_INPUT_TYPE_TRIANGLES, .triangleArray = {
        .vertexBuffers = count ? &vertices : nullptr, .numVertices = 3 * count,
        .vertexFormat = OPTIX_VERTEX_FORMAT_FLOAT3, .flags = &flags, .numSbtRecords = 1}};
    if (strands) input = {.type = OPTIX_BUILD_INPUT_TYPE_CUSTOM_PRIMITIVES, .customPrimitiveArray = {
        .aabbBuffers = &vertices, .numPrimitives = count, .flags = &flags, .numSbtRecords = 1}};
    OptixAccelBuildOptions build{.buildFlags = OPTIX_BUILD_FLAG_ALLOW_UPDATE, .operation = operation};
    OptixAccelBufferSizes sizes{};
    CHECK(optixAccelComputeMemoryUsage(context, &build, &input, 1, &sizes));
    const size_t scratch = std::max(sizes.tempSizeInBytes, sizes.tempUpdateSizeInBytes);
    if (operation == OPTIX_BUILD_OPERATION_BUILD) temp = allocate(scratch), output = allocate(sizes.outputSizeInBytes);
    unsigned long long handle;
    CHECK(optixAccelBuild(context, nullptr, &build, &input, 1, temp, scratch, output, sizes.outputSizeInBytes, &handle,
        nullptr, 0));
    return handle;
}

// BVH rays traverse, over instances of BVHs of triangles by their transforms, built into the buffer allocated for it
// at its start, as Vulkan's levels start at multiples of 256, then the instances and its scratch, in place of the one it
// held
inline unsigned long long buildInstances(OptixDeviceContext context, const std::vector<OptixInstance>& instances,
    CUdeviceptr& buffer) {
    OptixBuildInput input{.type = OPTIX_BUILD_INPUT_TYPE_INSTANCES,
        .instanceArray = {.numInstances = unsigned(instances.size())}};
    const OptixAccelBuildOptions build{.operation = OPTIX_BUILD_OPERATION_BUILD};
    OptixAccelBufferSizes sizes{};
    CHECK(optixAccelComputeMemoryUsage(context, &build, &input, 1, &sizes));
    const auto aligned = [](size_t bytes) { return (bytes + OPTIX_ACCEL_BUFFER_BYTE_ALIGNMENT - 1)
        & ~size_t(OPTIX_ACCEL_BUFFER_BYTE_ALIGNMENT - 1); };
    const size_t placed = aligned(sizes.outputSizeInBytes);
    const size_t temp = placed + aligned(instances.size() * sizeof(OptixInstance));
    if (buffer) release(buffer);
    buffer = allocate(temp + sizes.tempSizeInBytes);
    CHECK(cuMemcpyHtoD(buffer + placed, instances.data(), instances.size() * sizeof(OptixInstance)));
    input.instanceArray.instances = buffer + placed;
    unsigned long long handle;
    CHECK(optixAccelBuild(context, nullptr, &build, &input, 1, buffer + temp, sizes.tempSizeInBytes, buffer,
        sizes.outputSizeInBytes, &handle, nullptr, 0));
    return handle;
}
// Whether a lamp is flat, a rectangle or an ellipse, by its rows (lampBox)
inline bool flat(const std::vector<float4>& lamps) {
    for (size_t k = 0; k < lamps.size(); k += 4) if (!(lamps[k].w > 0) && lamps[k + 1].x * lamps[k + 1].x + lamps[k + 1].y
        * lamps[k + 1].y + lamps[k + 1].z * lamps[k + 1].z > 0) return true;
    return false;
}
// The box about the scene's triangles and strands, of their instances' boxes in the world: its center and half extent,
// which a bidirectional view's light paths from the world start on; each mesh's box once, the strands'
// segments' boxes read back from the device; without the world's box, the last instance of a scene marked WORLD,
// whose fog goes on far past the scene
inline std::array<float3, 2> boundingBox(const Loaded& loaded) {
    std::map<unsigned, OptixAabb> meshes;
    float3 low = {INFINITY, INFINITY, INFINITY}, high = {-INFINITY, -INFINITY, -INFINITY};
    const Instance* fog = nullptr;
    if (std::any_of(loaded.ops.begin(), loaded.ops.end(), [](const Op& op) { return (op.code & CODE) == WORLD; }))
        for (const Instance& instance : loaded.instances)
            if (instance.world != LAMPS && instance.count) fog = &instance;
    for (const Instance& instance : loaded.instances) {
        if (instance.world == LAMPS || !instance.count || &instance == fog) continue;
        OptixAabb box{INFINITY, INFINITY, INFINITY, -INFINITY, -INFINITY, -INFINITY};
        const auto grow = [&](float3 p) {
            box = {std::min(box.minX, p.x), std::min(box.minY, p.y), std::min(box.minZ, p.z),
                std::max(box.maxX, p.x), std::max(box.maxY, p.y), std::max(box.maxZ, p.z)};
        };
        if (instance.world == STRANDS) {
            std::vector<OptixAabb> segments(instance.count);
            CHECK(cuMemcpyDtoH(segments.data(), loaded.bounds + instance.first * sizeof(OptixAabb),
                instance.count * sizeof(OptixAabb)));
            for (const OptixAabb& s : segments) grow({s.minX, s.minY, s.minZ}), grow({s.maxX, s.maxY, s.maxZ});
        } else if (const auto [mesh, fresh] = meshes.try_emplace(instance.first); fresh) {
            for (size_t k = 3 * size_t(instance.first); k < 3 * size_t(instance.first + instance.count); ++k)
                grow(loaded.vertices[k]);
            mesh->second = box;
        } else box = mesh->second;
        const float* m = instance.matrix;
        for (unsigned corner = 0; corner < 8; ++corner) {
            const float x = corner & 1 ? box.maxX : box.minX, y = corner & 2 ? box.maxY : box.minY,
                z = corner & 4 ? box.maxZ : box.minZ;
            const float3 p = {m[0] * x + m[1] * y + m[2] * z + m[3], m[4] * x + m[5] * y + m[6] * z + m[7],
                m[8] * x + m[9] * y + m[10] * z + m[11]};
            low = {std::min(low.x, p.x), std::min(low.y, p.y), std::min(low.z, p.z)};
            high = {std::max(high.x, p.x), std::max(high.y, p.y), std::max(high.z, p.z)};
        }
    }
    if (!(low.x <= high.x)) return {}; // Nothing in the scene
    return {float3{(low.x + high.x) / 2, (low.y + high.y) / 2, (low.z + high.z) / 2},
        float3{(high.x - low.x) / 2, (high.y - low.y) / 2, (high.z - low.z) / 2}};
}

// Rays meet a flat lamp before the face it lies on, by FlexKernels' FACE_ROUNDING of the scene's size, as shadow rays
// end short of it: that length below 0 in its row's radius, and its box grown by it
inline void offFaces(const Scene& scene, Loaded& loaded) {
    if (!flat(loaded.lamps)) return;
    const auto [middle, extent] = loaded.box = boundingBox(loaded);
    const float radius = std::sqrt(extent.x * extent.x + extent.y * extent.y + extent.z * extent.z);
    const float off = 0x1p-20f * (std::max({std::abs(middle.x), std::abs(middle.y), std::abs(middle.z)}) + radius);
    for (size_t k = 0; k < loaded.lamps.size(); k += 4) if (flat({&loaded.lamps[k], &loaded.lamps[k] + 4})) {
        const float below = -off;
        CHECK(cuMemcpyHtoD((CUdeviceptr)&scene.lamps[k].w, &below, sizeof(below)));
        OptixAabb box = lampBox(&loaded.lamps[k].x);
        for (float* low : {&box.minX, &box.minY, &box.minZ}) *low -= 2 * off;
        for (float* high : {&box.maxX, &box.maxY, &box.maxZ}) *high += 2 * off;
        CHECK(cuMemcpyHtoD(loaded.bounds + (loaded.instances.back().first + k / 4) * sizeof(OptixAabb), &box,
            sizeof(box)));
    }
}

inline bool keepsKinds(const std::vector<Op>& ops) {
    return std::any_of(ops.begin(), ops.end(),
        [](const Op& op) { return (op.code & CODE) == VEILED || (op.code & CODE) == SHADOWLESS; });
}

// BVH rays traverse over the instances of the meshes of vertices by their transforms, each instance's id its first
// triangle's number in the scene's order: each mesh's BVH built or refit in its own, the instances' anew in top
inline unsigned long long buildScene(OptixDeviceContext context, const float3* vertices,
    const std::vector<Instance>& instances, std::map<unsigned, Mesh>& meshes, OptixBuildOperation operation,
    CUdeviceptr& top, const Loaded& loaded, const std::set<unsigned>* dirty = nullptr) {
    if (operation == OPTIX_BUILD_OPERATION_BUILD)
        for (auto& [first, mesh] : std::exchange(meshes, {})) release(mesh.temp), release(mesh.output);
    std::map<unsigned, unsigned> counts; // Of each mesh by first triangle its triangle count, of strands by first
    for (const Instance& instance : instances) // segment flagged in bit 31; a scene of no instance traces one of no
        counts[instance.first | (instance.world >= STRANDS) << 31] = instance.count; // triangles; lamps by boxes too
    if (instances.empty()) counts[0] = 0;
    for (auto [key, count] : counts) { // Strands by their segments' bounds
        if (operation == OPTIX_BUILD_OPERATION_UPDATE && dirty && !dirty->contains(key)) continue;
        const unsigned first = key & ~(1u << 31);
        meshes[key].handle = buildBVH(context, key >> 31 ? loaded.bounds + first * sizeof(OptixAabb)
            : (CUdeviceptr)(vertices + 3 * first), count, operation, meshes[key].temp, meshes[key].output, key >> 31);
    }
    std::vector<OptixInstance> placed(std::max<size_t>(instances.size(), 1), {.transform = {1, 0, 0, 0, 0, 1, 0, 0, 0,
        0, 1, 0}, .visibilityMask = 255, .traversableHandle = meshes.begin()->second.handle});
    const bool keepKinds = keepsKinds(loaded.ops);
    for (size_t i = 0; i < instances.size(); ++i) {
        std::copy_n(instances[i].matrix, 12, placed[i].transform);
        const unsigned opaque = instances[i].count && instances[i].world != LAMPS
            ? loaded.materials[instances[i].key].opaque : 0;
        placed[i].instanceId = instances[i].key;
        placed[i].visibilityMask = instanceVisibilityMask(instances[i].world, opaque,
            i < loaded.passed.size() && loaded.passed[i],
            i < loaded.blockers.size() && loaded.blockers[i], keepKinds);
        placed[i].sbtOffset = instances[i].world >= STRANDS ? instances[i].world - 1 : 0; // Strands and lamps by theirs
        placed[i].traversableHandle = meshes.at(instances[i].first | (instances[i].world >= STRANDS) << 31).handle;
    }
    return buildInstances(context, placed, top);
}

template <typename T> T* upload(const std::vector<T>& data) {
    return (T*)allocate(data.size() * sizeof(T), data.data());
}
template <typename T> std::vector<T> read(size_t count) { // Piped in
    std::vector<T> data(count);
    receive(data.data(), sizeof(T), count);
    return data;
}
// Rows and adjugate of no transform, of an instance of a mesh in world space
constexpr float IDENTITY_ROWS[12] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0};
constexpr float IDENTITY_ADJUGATE[9] = {1, 0, 0, 0, 1, 0, 0, 0, 1};

// Scene piped in by the extension into scene, in place of the one of arrays: triangle, step, texel, baked texel, bake,
// mesh triangle, instance and image counts and the steps, which its module compiles from as the rest loads; then the
// meshes' arrays, the instances, the texels, the programs of its bakes, which the bake pass fills the baked texels
// after those piped with, each image's float4 count and its texels, the instancer attributes and the grid the world
// bakes over. The meshes keep their own space, those of instances in world space untransformed. The vertices last
// denoised stay the previous ones while the meshes' triangle count does, others are freed.
inline void loadSteps(Scene& scene, Loaded& loaded) {
    for (CUdeviceptr array : loaded.arrays) release(array);
    for (auto [object, filtering, data, bytes] : loaded.textures) {
        CHECK(cuTexObjectDestroy(object));
        CHECK(cuTexObjectDestroy(filtering));
        CHECK(cuMipmappedArrayDestroy(data));
        memory_used -= bytes;
    }
    loaded.textures.clear();
    auto& header = loaded.header;
    receive(&header, sizeof(header), 1);
    loaded.ops.resize(header.ops), loaded.rows = header.rows, scene.count = header.count;
    receive(loaded.ops.data(), sizeof(Op), header.ops); // The materials' programs, then the bakes', apart
    loaded.sent.assign(loaded.ops.begin(), loaded.ops.begin() + loaded.rows);
    scene.ops = (Op*)allocate(header.rows * sizeof(Op), loaded.ops.data());
    loaded.bakeOps = allocate((header.ops - header.rows) * sizeof(Op), loaded.ops.data() + header.rows);
    // Then the hair tables, of their roughness, radial roughness, offset, coat, IOR, Random Roughness, level count and
    // lobe weights: per level, at the midpoint in its random number of its bin uniform in the square root, its record
    // and its tables at 16 absorptions uniform in u = e^(-2 sigma), baked as the rest loads and the module compiles
    unsigned tables;
    receive(&tables, sizeof(unsigned), 1);
    const std::vector<float> entries = read<float>(11 * tables);
    loaded.tables.clear(), loaded.hairs.clear();
    for (const float* e = entries.data(); e < entries.data() + entries.size(); e += 11)
        for (unsigned k = 0; k < unsigned(e[6]); ++k) {
            const double f = 1 + 2 * ((k * k + (k + 1) * (k + 1)) / 512.0 - 0.5) * e[5], coat = std::max(1.0 - e[3], 1e-3),
                r = std::max(e[1] * f, 0.001), s = (0.265 * r + 1.194 * r * r + 5.372 * std::pow(r, 22)) * std::sqrt(M_PI / 8);
            const auto variance = [](double r) { r = std::max(r, 0.001); return std::pow(0.726 * r + 0.812 * r * r + 3.7
                * std::pow(r, 20), 2); };
            const unsigned no = e[0] >= 0.05 ? 32 : e[0] >= 0.02 || e[1] >= 0.02 ? 64 : 128;
            loaded.hairs.insert(loaded.hairs.end(), {{float(std::max(std::sqrt(variance(e[0] * f)) / 2, 1e-5)),
                float(coat), e[2], float(header.images + 2 * loaded.tables.size())}, {float(no), float(4 * no),
                float(8 * no), 16}, {e[7], e[8], e[9], e[10]}});
            loaded.tables.push_back({variance(e[0] * f), variance(e[0] * f * coat), coat, s, e[2], e[4], no});
        }
    loaded.baking = std::async(std::launch::async, [&tables = loaded.tables] {
        std::vector<double> sigmas(16);
        for (int q = 0; q < 16; ++q) sigmas[q] = q ? -std::log(q / 15.0) / 2 : INFINITY;
        hairTables(tables, sigmas);
    });
}
inline void loadScene(OptixDeviceContext context, Scene& scene, Loaded& loaded, bool keepPrevious = true) {
    const auto& header = loaded.header;
    float3* const last = scene.vertices;
    const size_t corners = loaded.vertices.size();
    const size_t meshes = header.triangles;
    std::vector<Instance>& instances = loaded.instances; // Each piped without its first number in the scene's order
    instances.resize(header.instances), loaded.looks.clear();
    for (Instance& instance : instances) receive(&instance, offsetof(Instance, key), 1);
    std::erase_if(instances, [](const Instance& instance) { return !instance.count; }); // Of no triangles, nothing
    loaded.vertices = read<float3>(3 * meshes), scene.vertices = upload(loaded.vertices);
    const std::vector<float3> normals = read<float3>(3 * meshes);
    scene.normals = upload(normals), scene.generated = upload(read<float3>(3 * meshes));
    scene.objects = upload(read<float3>(3 * meshes));
    const std::vector<float2> uvs = read<float2>(3 * meshes);
    const std::vector<float4> colors = read<float4>(3 * meshes);
    scene.uvs = upload(uvs), scene.colors = upload(colors), scene.tangents = upload(read<float4>(3 * meshes));
    const std::vector<float> passes = read<float>(meshes);
    scene.passes = upload(passes); // Per triangle of the meshes its material's pass index, then its
    receive(&scene.lampCount, sizeof(unsigned), 1); // material, the world's and the lamps'
    loaded.lamps = read<float4>(4 * scene.lampCount), scene.lamps = upload(loaded.lamps);
    unsigned cells; // The varying volumes' majorant cells
    receive(&cells, sizeof(unsigned), 1), scene.cells = upload(read<float>(cells));
    const std::vector<Material> table = read<Material>(meshes + 1 + scene.lampCount);
    scene.lampsSeen = unsigned(std::count_if(table.end() - scene.lampCount, table.end(), [](const Material& m) {
        return !m.hidden; }));
    struct { unsigned points, segments, strands; } hair; // Strands: their points, per segment its first point and
    receive(&hair, sizeof(hair), 1); // strand and its bounds, per strand its first point, count and random, its root's
    scene.points = upload(read<float4>(hair.points)), scene.segments = upload(read<unsigned>(2 * hair.segments));
    std::vector<OptixAabb> bounds = read<OptixAabb>(hair.segments); // UV and color, per segment its material; then
    for (unsigned k = 0; k < scene.lampCount; ++k) bounds.push_back(lampBox(&loaded.lamps[4 * k].x)); // the lamps'
    loaded.bounds = (CUdeviceptr)upload(bounds);
    scene.strands = upload(read<float4>(3 * hair.strands));
    const std::vector<Material> strands = read<Material>(hair.segments);
    loaded.materials.clear(), loaded.blockers.clear(), loaded.passed.clear();
    for (Instance& instance : instances) {
        instance.key = loaded.materials.size();
        const auto mesh = (instance.world == STRANDS ? strands : table).begin() + instance.first;
        loaded.materials.insert(loaded.materials.end(), mesh, mesh + instance.count);
        loaded.blockers.push_back(instance.count && instance.world < STRANDS && std::all_of(mesh, mesh + instance.count,
            [](const Material& m) { return (m.opaque & 3) == 1; }));
        loaded.passed.push_back(std::any_of(mesh, mesh + instance.count, [](const Material& m) {
            return m.opaque & (2 | 8 | 512); }));
        if (instance.world == 1)
            std::copy_n(IDENTITY_ROWS, 12, instance.matrix), std::copy_n(IDENTITY_ADJUGATE, 9, instance.adjugate);
    }
    loaded.materials.insert(loaded.materials.end(), table.begin() + meshes, table.end());
    if (scene.lampCount) instances.push_back({hair.segments, scene.lampCount, LAMPS, {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1},
        {1, 0, 0, 0, 1, 0, 0, 0, 1}, {}, {}, 0, /* cells */ NONE, /* parent */ NONE, /* key */
        unsigned(loaded.materials.size()) - scene.lampCount}); // Its rows'
    std::map<unsigned, Reach> reaches; // Of each mesh, by its first triangle
    loaded.meshPrograms.assign(loaded.rows, 0), loaded.meshEmitters = loaded.hadMeshEmitters = loaded.lampsChanged = false;
    for (Instance& instance : instances) {
        for (unsigned k = 0; k < instance.count; ++k) {
            Material& m = loaded.materials[instance.key + k];
            m.hidden |= unsigned(&instance - instances.data()) << 1;
            if (instance.world < STRANDS) {
                if (m.program < loaded.rows) loaded.meshPrograms[m.program] = 1;
                if (m.emitted > 0) loaded.meshEmitters = true;
            }
        }
        if (instance.world >= STRANDS) continue;
        const auto [mesh, fresh] = reaches.try_emplace(instance.first);
        if (fresh) mesh->second = reached(&loaded.vertices[3 * size_t(instance.first)], 3 * size_t(instance.count));
        instance.size = sized(instance, mesh->second, loaded.materials);
    }
    for (Instance& instance : instances) {
        unsigned p = instance.parent;
        for (size_t hops = 0; p != NONE && (loaded.materials[p].opaque & 8) && hops < instances.size(); ++hops)
            p = instances[loaded.materials[p].hidden >> 1].parent;
        instance.lit = p != NONE && (loaded.materials[p].opaque & 8) ? NONE : p;
    }
    scene.instances = upload(instances);
    scene.materials = upload(loaded.materials);
    scene.lights = (LightNode*)allocate(0), scene.trails = (unsigned long long*)allocate(0);
    // The piped texels, those only bakes read apart, then the baked ones' room, zeroed on the device: none is piped
    const std::vector<float4> texels = read<float4>(header.texels), only = read<float4>(header.only);
    scene.texels = (float4*)allocate((texels.size() + header.baked) * sizeof(float4));
    loaded.piped = texels.size(), loaded.baked = header.baked, loaded.shrunk = false;
    if (!texels.empty())
        CHECK(cuMemcpyHtoD((CUdeviceptr)scene.texels, texels.data(), texels.size() * sizeof(float4)));
    if (header.baked) CHECK(cuMemsetD32((CUdeviceptr)(scene.texels + texels.size()), 0, 4 * size_t(header.baked)));
    scene.bakeTexels = (float4*)allocate(only.size() * sizeof(float4), only.data());
    loaded.bakes = read<unsigned>(header.bakes);
    const std::vector<unsigned> shapes = read<unsigned>(2 * header.images); // Each image a texture, found by its index
    std::vector<CUtexObject> images(2 * header.images); // Each image's two textures
    size_t digest = 14695981039346656037ull;
    const bool compatible = !hair.segments && !header.bakes;
    if (compatible) {
        const unsigned meta[] = {header.count, header.triangles, header.images, scene.lampCount,
            unsigned(instances.size())};
        digest = hashBytes(digest, meta, sizeof(meta));
        std::set<unsigned> hashed;
        for (const Instance& inst : instances) {
            const unsigned row[] = {inst.first, inst.count, inst.world, std::bit_cast<unsigned>(inst.info.random)};
            digest = hashBytes(digest, row, sizeof(row));
            if (!inst.world && hashed.insert(inst.first).second) {
                digest = hashBytes(digest, &loaded.vertices[3 * size_t(inst.first)], 3 * size_t(inst.count) * sizeof(float3));
                digest = hashBytes(digest, &normals[3 * size_t(inst.first)], 3 * size_t(inst.count) * sizeof(float3));
            }
        }
        digest = hashBytes(digest, uvs.data(), uvs.size() * sizeof(float2));
        digest = hashBytes(digest, colors.data(), colors.size() * sizeof(float4));
        digest = hashBytes(digest, passes.data(), passes.size() * sizeof(float));
        for (unsigned k = 0; k < scene.lampCount; ++k) {
            float4 rows[4] = {loaded.lamps[4 * k], loaded.lamps[4 * k + 1], loaded.lamps[4 * k + 2],
                loaded.lamps[4 * k + 3]};
            rows[2].w = 0; // Power may vary across frames without moving lamp geometry
            digest = hashBytes(digest, rows, sizeof(rows));
        }
        for (const Material& m : loaded.materials) {
            const unsigned flags[] = {m.program, m.hidden, m.opaque, m.emission};
            digest = hashBytes(digest, flags, sizeof(flags));
        }
    }
    for (unsigned k = 0; k < header.images; ++k)
        texture(shapes[2 * k], shapes[2 * k + 1], loaded, &images[2 * k], nullptr, compatible ? &digest : nullptr);
    unsigned attributes; // Instancer attributes, float4 each, each instance's info naming its first
    receive(&attributes, sizeof(unsigned), 1);
    const std::vector<float4> attrs = read<float4>(attributes);
    if (compatible) digest = hashBytes(digest, attrs.data(), attrs.size() * sizeof(float4));
    loaded.sceneSame = compatible && loaded.sceneDigest && loaded.sceneDigest == digest;
    loaded.sceneDigest = compatible ? (digest ? digest : 1) : 0;
    scene.attributes = upload(attrs);
    receive(&scene.environmentWidth, sizeof(unsigned), 2);
    offFaces(scene, loaded);
    scene.handle = buildScene(context, scene.vertices, instances, loaded.meshes, OPTIX_BUILD_OPERATION_BUILD,
        loaded.top, loaded);
    loaded.baking.wait(); // The hair tables baked as the rest loaded: each level's rows' and columns' images after them
    for (const HairTable& t : loaded.tables) {
        images.resize(images.size() + 4);
        texture(4 * t.no + 1, t.no | 1u << 24, loaded, &images[images.size() - 4], t.rows.data());
        texture(8 * t.no + 2, 16 * t.no | 1u << 24, loaded, &images[images.size() - 2], t.columns.data());
    }
    loaded.tables.clear();
    scene.hairs = upload(loaded.hairs);
    scene.images = (CUtexObject*)allocate(images.size() * sizeof(CUtexObject), images.data());
    if (last != scene.previousVertices) release((CUdeviceptr)last);
    if (!keepPrevious || 3 * meshes != corners) {
        if (scene.previousVertices != scene.vertices) release((CUdeviceptr)scene.previousVertices);
        scene.previousVertices = scene.vertices;
    }
    loaded.arrays = {(CUdeviceptr)scene.normals, (CUdeviceptr)scene.generated, (CUdeviceptr)scene.objects,
        (CUdeviceptr)scene.uvs, (CUdeviceptr)scene.colors, (CUdeviceptr)scene.tangents, (CUdeviceptr)scene.instances,
        (CUdeviceptr)scene.passes, (CUdeviceptr)scene.materials, (CUdeviceptr)scene.lights, (CUdeviceptr)scene.trails,
        (CUdeviceptr)scene.cells,
        (CUdeviceptr)scene.ops, (CUdeviceptr)scene.texels, (CUdeviceptr)scene.images, (CUdeviceptr)scene.attributes,
        (CUdeviceptr)scene.points, (CUdeviceptr)scene.segments, loaded.bounds, (CUdeviceptr)scene.strands,
        (CUdeviceptr)scene.hairs, (CUdeviceptr)scene.lamps};
}

// The steps of all programs anew, piped in by the extension as their count, the same, then the steps, as when only
// materials' values changed, an animated one's by frame; then the tables the programs read, rebuilt, each as its first
// texel and texel count and its texels, until a count of 0; then per program its first step and light power hint,
// until a first of 2^32 - 1, which the materials of the programs take; then the bakes to run again and the grid the
// world bakes over again, none where it keeps its last
inline void updateSteps(Scene& scene, Loaded& loaded) {
    unsigned count;
    receive(&count, sizeof(count), 1);
    update(scene.ops, 0, loaded.rows, loaded.ops.data());
    loaded.ops.resize(count); // Its marks may be more or fewer than the last's, as the views' denoising changed
    receive(loaded.ops.data() + loaded.rows, sizeof(Op), count - loaded.rows);
    std::vector<float4> only; // Texels only bakes read, sent again for bakes to run again: first flagged in bit 31
    for (unsigned table[2]; receive(table, sizeof(table), 1) && table[1];)
        if (table[0] >> 31) only.resize(std::max<size_t>(only.size(), (table[0] & ~(1u << 31)) + table[1])),
            receive(only.data() + (table[0] & ~(1u << 31)), sizeof(float4), table[1]);
        else update(scene.texels, table[0], table[1], std::vector<float4>(table[1]).data()); // Ramps and dynamic grids
    std::unordered_map<unsigned, float> hints;
    for (std::pair<unsigned, float> hint; receive(&hint, sizeof(hint), 1) && hint.first != ~0u;)
        hints[hint.first] = hint.second;
    loaded.hadMeshEmitters = loaded.meshEmitters, loaded.meshEmitters = false;
    for (const auto& [first, hint] : hints)
        if (first < loaded.meshPrograms.size() && loaded.meshPrograms[first] && hint > 0)
            loaded.meshEmitters = true;
    if (loaded.hadMeshEmitters || loaded.meshEmitters)
        for (Material& material : loaded.materials) material.emitted = hints.at(material.program);
    const unsigned world = loaded.materials[scene.count].program; // Its steps until the next program's first
    unsigned end = loaded.rows;
    for (const auto& [first, hint] : hints) if (first > world) end = std::min(end, first);
    loaded.changed = 0;
    for (unsigned k = 0; k < loaded.rows; ++k)
        if (std::memcmp(&loaded.sent[k], &loaded.ops[k], sizeof(Op))) loaded.changed |= k >= world && k < end ? 2 : 1;
    loaded.sent.assign(loaded.ops.begin(), loaded.ops.begin() + loaded.rows);
    receive(&count, sizeof(count), 1);
    loaded.rebakes = read<unsigned>(count);
    loaded.deformed |= count > 0;
    receive(&scene.environmentWidth, sizeof(unsigned), 2);
    if (count) // Those bakes' programs and texels for their pass alone, as a scene's
        loaded.bakeOps = allocate((loaded.ops.size() - loaded.rows) * sizeof(Op), loaded.ops.data() + loaded.rows),
        scene.bakeTexels = (float4*)allocate(only.size() * sizeof(float4), only.data());
}

// Triangles of objects that moved or deformed, piped in by the extension into the scene in place, as FlexLight updates
// the slots of its instances: a count of ranges, then per range its first triangle's number and triangle count in the
// scene's order, each an instance's, then their arrays, in place, and its transform's rows and adjugate. The light BVH
// is built anew and the meshes' BVHs refit. The vertices last denoised stay the previous ones.
inline void updateScene(OptixDeviceContext context, Scene& scene, Loaded& loaded, bool keepPrevious = true) {
    unsigned ranges;
    receive(&ranges, sizeof(ranges), 1);
    std::set<unsigned> dirty;
    bool movedTransform = false;
    for (unsigned r = 0; r < ranges; ++r) {
        struct { unsigned first, count; } range;
        receive(&range, sizeof(range), 1);
        const auto instance = std::upper_bound(loaded.instances.begin(), loaded.instances.end(), range.first,
            [](unsigned key, const Instance& instance) { return key < instance.key; }) - loaded.instances.begin() - 1;
        const unsigned first = loaded.instances[instance].first; // Of the instance's mesh, in place
        std::vector<Info> scratch(range.count); // As large as any of the range's arrays piped in
        const std::vector<float3> last(&loaded.vertices[3 * first], &loaded.vertices[3 * (first + range.count)]);
        if (keepPrevious && range.count && scene.previousVertices == scene.vertices) {
            const size_t bytes = loaded.vertices.size() * sizeof(float3);
            scene.previousVertices = (float3*)allocate(bytes);
            CHECK(cuMemcpyDtoD((CUdeviceptr)scene.previousVertices, (CUdeviceptr)scene.vertices, bytes));
        }
        update(scene.vertices, 3 * first, 3 * range.count, &loaded.vertices[3 * first]);
        const bool vertsChanged = range.count && !std::equal(last.begin(), last.end(), &loaded.vertices[3 * first],
            [](float3 a, float3 b) { return a.x == b.x && a.y == b.y && a.z == b.z; });
        loaded.deformed |= !loaded.instances[instance].world && vertsChanged;
        if (vertsChanged) dirty.insert(first);
        update(scene.normals, 3 * first, 3 * range.count, scratch.data());
        update(scene.generated, 3 * first, 3 * range.count, scratch.data());
        update(scene.objects, 3 * first, 3 * range.count, scratch.data());
        // What its materials read of it, compared unless the frame starts anew already, as of a deformed mesh: by their
        // hash, the last ones read back only where it is not known
        const size_t known = range.count ? std::exchange(loaded.looks[first], 0) : 0;
        size_t hash = 0;
        const auto look = [&](auto* array, size_t at, size_t count) {
            if (known || loaded.deformed || !count) update(array, at, count, scratch.data());
            else loaded.deformed = renew(array, at, count, scratch.data());
            if (!loaded.deformed) hash = 31 * hash + std::hash<std::string_view>{}({(const char*)scratch.data(),
                count * sizeof(*array)});
        };
        look(scene.uvs, 3 * first, 3 * range.count), look(scene.colors, 3 * first, 3 * range.count);
        update(scene.tangents, 3 * first, 3 * range.count, scratch.data());
        look(scene.passes, first, range.count);
        if (range.count && !loaded.deformed) loaded.looks[first] = hash, loaded.deformed = known && hash != known;
        Info info; // Its object's info
        receive(&info, sizeof(Info), 1);
        float rows[21]; // Its transform's rows and adjugate, of no use to a mesh in world space
        receive(rows, sizeof(float), 21);
        Instance& entry = loaded.instances[instance];
        if (range.count || entry.world != 1) { // Of strands and of a mesh that moved as it is, piped without arrays
            if (entry.world != 1) {
                movedTransform |= std::memcmp(entry.matrix, rows, 12 * sizeof(float)) != 0;
                std::copy_n(rows, 12, entry.matrix), std::copy_n(rows + 12, 9, entry.adjugate);
            }
            const unsigned attributes = entry.info.attributes; // Its instancer attributes as last piped
            entry.info = info, entry.info.attributes = attributes;
            if (entry.world < STRANDS) entry.size = sized(entry, reached(&loaded.vertices[3 * size_t(entry.first)],
                3 * size_t(entry.count)), loaded.materials);
            CHECK(cuMemcpyHtoD((CUdeviceptr)&scene.instances[instance], &entry, sizeof(Instance)));
        }
    }
    unsigned lamps; // The lamps moved: each its number and rows, as a scene pipes them
    receive(&lamps, sizeof(lamps), 1);
    loaded.lampsChanged = lamps > 0;
    if (lamps) dirty.insert(loaded.instances.back().first | 1u << 31);
    for (unsigned k = 0, j; k < lamps; ++k) {
        receive(&j, sizeof(j), 1);
        float4 was[4] = {loaded.lamps[4 * j], loaded.lamps[4 * j + 1], loaded.lamps[4 * j + 2], loaded.lamps[4 * j + 3]};
        update(scene.lamps, 4 * j, 4, &loaded.lamps[4 * j]);
        float4 now[4] = {loaded.lamps[4 * j], loaded.lamps[4 * j + 1], loaded.lamps[4 * j + 2], loaded.lamps[4 * j + 3]};
        was[2].w = now[2].w = 0; // Power-only updates keep hit[2] lamp geometry valid
        loaded.deformed |= std::memcmp(was, now, sizeof(was)) != 0;
        const OptixAabb box = lampBox(&loaded.lamps[4 * j].x); // Its box, refit with the rest
        CHECK(cuMemcpyHtoD(loaded.bounds + (loaded.instances.back().first + j) * sizeof(OptixAabb), &box, sizeof(box)));
    }
    unsigned bounds; // Varying/lone volumes' bounds and majorant cells, updated in place
    receive(&bounds, sizeof(bounds), 1);
    for (unsigned k = 0; k < bounds; ++k) {
        unsigned first, cells;
        receive(&first, sizeof(first), 1);
        const auto instance = std::upper_bound(loaded.instances.begin(), loaded.instances.end(), first,
            [](unsigned key, const Instance& instance) { return key < instance.key; }) - loaded.instances.begin() - 1;
        Instance& entry = loaded.instances[instance];
        receive(entry.texspace, sizeof(float), 6);
        receive(&entry.majorant, sizeof(float), 1);
        receive(&cells, sizeof(cells), 1);
        CHECK(cuMemcpyHtoD((CUdeviceptr)&scene.instances[instance], &entry, sizeof(Instance)));
        if (cells) update(scene.cells, entry.cells, cells, std::vector<float>(cells).data());
    }
    if (!dirty.empty() || movedTransform) {
        offFaces(scene, loaded);
        if (flat(loaded.lamps)) dirty.insert(loaded.instances.back().first | 1u << 31);
        scene.handle = buildScene(context, scene.vertices, loaded.instances, loaded.meshes, OPTIX_BUILD_OPERATION_UPDATE,
            loaded.top, loaded, &dirty);
    }
}
