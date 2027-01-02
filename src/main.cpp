#include "shaders/renderer.h"
#include <optix_function_table_definition.h>
#include <optix_stack_size.h>
#include "loader.h"
#include "environment.h"
#include <cstring>
#include <cstddef>
#include <utility>
#include <thread>
#include <future>
#include <mutex>
#include <condition_variable>
#include <vector>
#include <algorithm>
#include <chrono>
#include <sys/mman.h>
#include <unistd.h>
#include "shaders.h"
#include <string>
#include <fcntl.h>
#include <sys/file.h>
#include <pwd.h>
#include <spawn.h>
#include <filesystem>
#include <span>
#include <signal.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <atomic>
#include <fstream>
#include <sstream>
#ifndef VK_VERSION_1_0
#include "native.h"
#include "sortpaths.h"
#endif
#ifdef DLSS
#include "dlss.h"
#endif

// Whether a scene's module, while it compiles, has its stand-in stand in: OptiX's compile runs as tasks beside
// frames; Vulkan compiles a pipeline whole, at once, so there each scene takes its own as before
// Whether the temporal round queues its shifts, Vulkan's faster way; OptiX's restir_temporal makes them itself
#ifdef VK_VERSION_1_0
constexpr bool TIERED = false, QUEUED_TEMPORAL = true;
#else
constexpr bool TIERED = true, QUEUED_TEMPORAL = false;
#endif
// Deferred light pass / light BVH flags accumulated across SCENE, UPDATE and STEPS until REQUEST
constexpr unsigned LIGHTS_LAMPS = 1, LIGHTS_FULL = 2, LIGHTS_UPLOAD = 4, LIGHTS_PASS = 8;
// Whether OptiX runs a pass as a program: not those FlexKernels' own kernels run (passes.cu), nor the temporal round's
// count and queue, which restir_temporal leaves unqueued; Vulkan's pipelines run every pass
constexpr bool programmed(unsigned pass) {
#ifdef VK_VERSION_1_0
    return true;
#else
    return pass != PASS_TEMPORAL_COUNT && pass != PASS_TEMPORAL_PREPASS && pass != PASS_COUNT && pass != PASS_PREPASS
        && pass != PASS_DUPLICATES;
#endif
}
// Frames a persisting view without reservoirs of its own runs past its samples, to fill them: their colours dropped
constexpr unsigned WARMUP = 4;
constexpr unsigned NATIVE_AFTER = 8; // Launches of the scene's steps whose calls choose its native programs
constexpr unsigned CACHED_WAIT = 100; // ms a frame awaits a scene's module OptiX's cache may hold, before a stand-in
constexpr unsigned NATIVE_WAIT = 500; // ms a frame awaits a cached native tier's modules
// Pixels a side of the tiles a view with a caster of a mapped normal is launched by, and seconds the tiles launched
// together may take by their last sample: by SMS's trials one launch of all could last seconds, which the driver
// ends
constexpr unsigned TILE = 64;
constexpr float LAUNCH_SECONDS = 0.1f;
constexpr size_t PARAMS_SIZE = offsetof(Params, noise) + sizeof(unsigned); // An op set's bytes, without its padding

// Kinds of what the extension pipes in
enum { SCENE, REQUEST, UPDATE, STEPS };
// The wave module's registers a thread: less of the walk's state spills; the native helper's compile of it alike
constexpr unsigned WAVE_REGISTERS = 192;
// Permanent stack growth automatic waves may add in a renderer that holds more than WAVE_MEMORY with them
constexpr size_t WAVE_STACK_DELTA_MAX = size_t(512) << 20, WAVE_MEMORY = size_t(16) << 30;

// Whether a mark of a scene is for High Fidelity Caustics alone: its width; its height tells whether they are on
inline bool causticsAlone(const Op& op) {
    const unsigned code = op.code & CODE;
    return (code == SUNWARD || code == VEILED) && op.width;
}
// Whether an op set holds an op. Ambient occlusion's step three built-in PTXs alone hold (Makefile): a stand-in, which is
// then the scene's own module too, one beside a caster's mapped normal and a bidirectional one; none regenerates or
// waves, as its native ones do
inline bool has(const Params& params, unsigned op) { return params.ops[op >> 6] >> (op & 63) & 1; }
inline bool occludes(const Params& params) { return has(params, OCCLUSION); }
inline bool mapped(const Params& params) { return has(params, MAPPED_CASTER); } // By programs of its derivatives alone
// The PTX built in for an op set's module, extended or not, its stand-in if quick
inline std::string_view builtIn(const Params& params, bool rare, bool quick) {
    const auto text = [](const unsigned char* ptx, unsigned length) {
        return std::string_view((const char*)ptx, length);
    };
    if (mapped(params) && occludes(params))
        return text(build_mapped_standin_occlusion_ptx, build_mapped_standin_occlusion_ptx_len);
    if (mapped(params)) return text(build_mapped_ptx, build_mapped_ptx_len);
    if (occludes(params)) return text(build_extended_standin_occlusion_ptx, build_extended_standin_occlusion_ptx_len);
    if (quick || has(params, DEEP)) // Whose programs need the stand-in's larger memory
        return rare ? text(build_extended_standin_ptx, build_extended_standin_ptx_len)
            : text(build_standin_ptx, build_standin_ptx_len);
    return rare ? text(build_extended_ptx, build_extended_ptx_len) : text(build_shaders_ptx, build_shaders_ptx_len);
}
inline std::string cacheDirectory() { // OptiX's
    const char* set = std::getenv("OPTIX_CACHE_PATH");
    return set ? set : "/var/tmp/OptixCache_" + std::string(getpwuid(getuid())->pw_name);
}
#ifndef VK_VERSION_1_0
// A process behind all else, ended once a tenth of the main memory is left, what it leaves unfinished removed
inline void recede(const std::vector<std::string>& unfinished = {}) {
    nice(19), std::thread([unfinished] {
        for (;; std::this_thread::sleep_for(std::chrono::seconds(1))) {
            const std::string memory = read("/proc/meminfo");
            const auto size = [&](const std::string& name) {
                return std::atol(memory.c_str() + memory.find(name) + name.size()); };
            if (memory.empty() || size("MemAvailable:") >= size("MemTotal:") / 10) continue;
            std::error_code absent;
            for (const std::string& path : unfinished) std::filesystem::remove_all(path, absent);
            std::_Exit(0);
        }
    }).detach();
}
// The op sets of the user's last scenes, a line each, the latest first, kept in the cache's directory: after a line of
// the stand-ins and the driver OptiX's cache holds their compiles of
constexpr size_t SETS = 8;
inline std::vector<std::string> recentSets() {
    std::istringstream text(read(cacheDirectory() + "/flex-sets"));
    std::vector<std::string> lines;
    for (std::string line; std::getline(text, line);) lines.push_back(line);
    return lines;
}
inline void storeSets(const std::vector<std::string>& lines) { // Whole or not at all, whoever else writes
    const std::string path = cacheDirectory() + "/flex-sets", part = path + "." + std::to_string(getpid());
    if (std::ofstream file(part); file) for (const std::string& line : lines) file << line << '\n';
    std::error_code absent;
    std::filesystem::rename(part, path, absent);
}
inline std::string standins() {
    const auto hash = [](const unsigned char* ptx, unsigned length) {
        return std::to_string(std::hash<std::string_view>{}({(const char*)ptx, length})) + ' '; };
    std::string driver = driverVersion();
    std::erase(driver, '\n');
    return hash(build_standin_ptx, build_standin_ptx_len) + hash(build_extended_standin_ptx,
        build_extended_standin_ptx_len) + driver;
}
#endif

int main(int, char** argv) { // Usage: renderer file parent < scenes, requests > an answer per request, sums in the file
    serving = argv[1] && std::atoi(argv[1]); // Given the file, no probe nor helper
#ifndef VK_VERSION_1_0
    const bool nativeHelper = argv[1] && !std::strcmp(argv[1], "native"); // NVRTC first, without a context
    if (nativeHelper) {
        // None of its renderer's descriptors, which one outliving it would hold open, their readers waiting on it
        // (Blender on its answers, a caller on Blender's output): stdin and stdout /dev/null, stderr a log in the cache
        std::vector<int> inherited;
        for (const auto& entry : std::filesystem::directory_iterator("/proc/self/fd"))
            if (const int fd = std::atoi(entry.path().filename().c_str()); fd > 2) inherited.push_back(fd);
        for (const int fd : inherited) close(fd);
        const int none = open("/dev/null", O_RDWR), log = open((std::filesystem::path(argv[4]).parent_path()
            / "flex-helper.log").c_str(), O_WRONLY | O_CREAT | O_APPEND, 0644);
        dup2(none, 0), dup2(none, 1), dup2(log >= 0 ? log : none, 2);
        for (const int fd : {none, log}) if (fd > 2) close(fd); // Opened onto a free standard descriptor: kept there
        std::error_code absent;
        const std::filesystem::path shared = sharedDirectory();
        // Ended with its renderer (pid argv[7]), looked for each second, but for one helper of the user, which may
        // outlive its renderer to finish the op set it holds: the survivor, by a lock taken without waiting as its
        // renderer ends. One waiting for another of its op set, or finding the survivor taken, leaves, its partial
        // PTX (store()'s, named by its pid) removed first; one finding it taken while compiling stores its PTX first
        static std::atomic<bool> holding = false, decided = false; // Its op set's lock; its end or modules chosen, once
        // For a renderer that ended before its scene's own module had compiled, that one too, or without a directory it
        // alone: as the survivor, or where one is not at all, the scene's next short render trying again; behind all
        // else, ended once a tenth of the main memory is left
        const std::string survivor = (shared / "flex-helper-survivor.lock").string();
        const bool own = argv[3][2] == '1';
        const std::string partial = "." + std::to_string(getpid()), ptx = argv[4]; // Of its PTX, as store() names them
        recede({argv[2], ptx + partial, ptx + ".regen" + partial, ptx + ".wave" + partial});
        if (!own) std::thread([parent = std::atoi(argv[7]), cached = std::string(argv[4]), survivor] {
            for (;; std::this_thread::sleep_for(std::chrono::seconds(1))) {
                if (getppid() == parent) continue;
                const int file = holding ? open(survivor.c_str(), O_CREAT | O_RDWR, 0644) : -1;
                if (file >= 0 && !flock(file, LOCK_EX | LOCK_NB)) return; // The survivor: on to its end
                if (file >= 0) close(file); // Not the survivor: the lock's descriptor not kept
                if (holding && !decided.exchange(true)) return; // Compiling: its PTX stored, then no more
                const std::string pid = "." + std::to_string(getpid());
                for (const char* half : {"", ".regen", ".wave"}) std::remove((cached + half + pid).c_str());
                std::_Exit(0);
            }
        }).detach();
        // An exclusive lock on path, waited for polling each second up to FLEX_HELPER_WAIT seconds (600; a hung
        // holder) times scale: whether taken. The kernel releases it as its holder ends, however it ends
        const unsigned wait = std::getenv("FLEX_HELPER_WAIT") ? std::atoi(std::getenv("FLEX_HELPER_WAIT")) : 600;
        const auto locked = [wait](const std::string& path, unsigned scale) {
            const int file = open(path.c_str(), O_CREAT | O_RDWR, 0644);
            for (unsigned waited = 0; file >= 0 && flock(file, LOCK_EX | LOCK_NB); ++waited) {
                if (waited >= wait * scale) return false;
                std::this_thread::sleep_for(std::chrono::seconds(1));
            }
            return file >= 0;
        };
        if (own && !locked(survivor, 0)) return std::filesystem::remove_all(argv[2], absent), 0;
        // One helper per op set: another one compiling the same key, this one waits for it to end, then leaves if it
        // marked the modules cached, else (killed first, as on new steps) does the rest itself: a PTX stored without
        // them, or with another driver's, is not compiled again
        if (!locked(std::string(argv[4]) + ".lock", 2) || (!own && translated(argv[4])))
            return std::filesystem::remove_all(argv[2], absent), 0;
        holding = true;
        if (!translated(argv[4])) // Another driver's mark, or of a PTX gone
            std::filesystem::remove(std::string(argv[4]) + ".modules", absent);
        int failed = 0;
        if (std::filesystem::exists(argv[4])) std::filesystem::remove_all(argv[2], absent);
        else if (*argv[2]) failed = compileNative(argv[2], argv[3][0] == '1', argv[3][4] == '1', argv[4],
            argv[5], argv[6]);
        if (failed && !own) return failed;
        boundNative(std::filesystem::path(argv[4]).parent_path(), NATIVE_BYTES); // Its own set held, so kept
        if (decided.exchange(true)) return 0; // Its renderer gone, not the survivor: no GPU context, no modules
        // Its PTX stored, one helper's GPU context at a time for the user, whoever its renderer and whatever its
        // cache, the survivor among them: by a lock of the shared directory. It waits holding no GPU memory, and
        // leaves the modules to the renderers if the wait runs out. The scene's own module's keeps no other waiting
        if (!own && !locked(shared / "flex-helper.lock", 1)) return 0;
    }
#endif
#ifndef VK_VERSION_1_0
    // As the add-on starts: after an update of it or the driver, the stand-ins of the last scenes' op sets are compiled
    // into OptiX's cache, one after another on one thread, so that the first scene opened finds its own
    const bool warming = argv[1] && !std::strcmp(argv[1], "sets");
    if (warming) {
        const std::vector<std::string> sets = recentSets();
        if (sets.size() < 2 || sets[0] == standins()) return 0;
        if (flock(open((cacheDirectory() + "/flex-sets.lock").c_str(), O_CREAT | O_RDWR, 0644), LOCK_EX | LOCK_NB))
            return 0; // Another Blender's does
        recede();
    }
#endif
    // CUDA + OptiX contexts
    CUcontext cuda;
    OptixDeviceContext context;
    CHECK(cuInit(0));
    {
        const Alone alone;
        CHECK_OF(cuCtxCreate(&cuda, nullptr, 0, 0), size_t(512) << 20); // About what it takes
    }
    memory_had = freeMemory();
    memory_free = memory_had;
    if (argv[1] && !std::strcmp(argv[1], "free")) // Probe: whether its device has the MiB given free
        return memory_had >> 20 < std::strtoull(argv[2], nullptr, 10);
    CHECK(optixInit());
    CHECK(optixDeviceContextCreate(cuda, nullptr, &context));
    // Require RT cores
    unsigned rtcore;
    CHECK(optixDeviceContextGetProperty(context, OPTIX_DEVICE_PROPERTY_RTCORE_VERSION, &rtcore, sizeof(rtcore)));
    CHECK(!rtcore); // RT cores required: built-in triangles then use hardware traversal and intersection.
    OptixPipelineCompileOptions compile{ // Rays traverse instances of BVHs of triangles
        .traversableGraphFlags = OPTIX_TRAVERSABLE_GRAPH_FLAG_ALLOW_SINGLE_LEVEL_INSTANCING,
        .numPayloadValues = 7, // The triangle a ray skips, a layer and its gathering
        .pipelineLaunchParamsVariableName = "params"};
#ifndef VK_VERSION_1_0
    if (nativeHelper) { // Its module of the PTX cached, as the renderer compiles it for the op set's words given, so
        // OptiX's disk cache holds it once the helper ends
        // Beside it, compiled by the same threads so that all are cached as it ends: its regenerating half's, the
        // scene's module's regenerating module's of the PTX built in, whose compile a renderer ending first leaves out,
        // and its wavefront half's for the view's ReSTIR mode (options[1]), with the options a renderer's beginWave
        // compiles it with, so that the next renderer finds it in the cache and waves at once
        const bool rare = argv[3][0] == '1';
        const unsigned mode = argv[3][1] == '1';
        std::string ptxs[5] = {read(argv[4]), read(argv[4] + std::string(".regen")), std::string(
            (const char*)(rare ? build_extended_regen_ptx : build_regen_ptx), rare ? build_extended_regen_ptx_len
            : build_regen_ptx_len), read(argv[4] + std::string(".wave"))};
        const Params words{{std::strtoull(argv[5], nullptr, 10), std::strtoull(argv[6], nullptr, 10)}};
        if (argv[3][2] == '1') ptxs[4] = builtIn(words, rare, false); // The scene's own
        if (!*argv[2] && mode || occludes(words) || argv[3][4] == '1') ptxs[2].clear(); // A ReSTIR view regenerates
        // none, nor does a bidirectional one, whose half ptxs[1] is
        const OptixModuleCompileBoundValueEntry bound[] = {{0, sizeof(words.ops), &words},
            {offsetof(Params, restir), sizeof(mode), &mode}};
        const OptixModuleCompileOptions options{.boundValues = bound, .numBoundValues = 1};
        const OptixModuleCompileOptions waved{.maxRegisterCount = WAVE_REGISTERS, .boundValues = bound,
            .numBoundValues = 2};
        OptixModule modules[5]{};
        // Their compiles' tasks on every core, as the renderer's workers run them: each task run leaves more for the
        // rest. The native tier's own modules first, the cache told as they end (the .ptx.modules mark, which a
        // renderer adopts the tier on, its modules then in the cache), its wavefront half's after them; before them all
        // the scene's own, which the next render of a short one takes first. Of a scene with a volume or a world volume
        // (options[3]), whose modules are the largest, one after another, as several at once take their memory together,
        // gigabytes each: the cache told once it holds what the view's launches take, the native tier's module, without
        // ReSTIR its regenerating half's too
        const bool single = argv[3][3] == '1';
        std::vector<OptixTask> tasks;
        std::mutex mutex;
        std::condition_variable changed;
        for (const unsigned turn : {4u, 0u, 1u, 2u, 3u}) {
            for (unsigned k = 0; k < 5; ++k) if (!ptxs[k].empty() && (k < 3 && !single ? 0 : k) == turn) {
                OptixTask first;
                CHECK(optixModuleCreateWithTasks(context, k == 3 ? &waved : &options, &compile, ptxs[k].data(),
                    ptxs[k].size(), nullptr, nullptr, &modules[k], &first));
                tasks.push_back(first);
            }
            unsigned running = 0;
            const unsigned hw = std::thread::hardware_concurrency();
            std::vector<std::thread> threads;
            for (unsigned k = 0; k < std::max(1u, std::min(4u, hw / 4)); ++k) threads.emplace_back([&] {
                setpriority(PRIO_PROCESS, syscall(SYS_gettid), 19);
                std::unique_lock lock(mutex);
                while (true) {
                    changed.wait(lock, [&] { return !tasks.empty() || !running; });
                    if (tasks.empty()) return;
                    const OptixTask task = tasks.back();
                    tasks.pop_back(), ++running, lock.unlock();
                    OptixTask more[16];
                    unsigned count;
                    CHECK(optixTaskExecute(task, more, std::size(more), &count));
                    lock.lock(), --running, tasks.insert(tasks.end(), more, more + count), changed.notify_all();
                }
            });
            for (std::thread& thread : threads) thread.join();
            for (OptixModule& module : modules) if (module) CHECK(optixModuleDestroy(std::exchange(module, nullptr)));
            if (turn == (single && !mode) && (!ptxs[0].empty() || !*argv[2])) // Not of native programs that failed
                if (FILE* mark = std::fopen((std::string(argv[4]) + ".modules").c_str(), "wb"))
                    std::fputs(driverVersion().c_str(), mark), std::fclose(mark);
        }
        CHECK(optixDeviceContextDestroy(context));
        CHECK(cuCtxDestroy(cuda));
        return 0;
    }
    if (warming) {
        for (const std::string& set : recentSets()) {
            Params params{};
            int rare;
            if (std::sscanf(set.c_str(), "%llu %llu %d", &params.ops[0], &params.ops[1], &rare) != 3 || rare > 1)
                continue; // The first line
            const OptixModuleCompileBoundValueEntry bound{0, sizeof(params.ops), &params};
            const OptixModuleCompileOptions options{.boundValues = &bound, .numBoundValues = 1};
            OptixModule module;
            const std::string_view ptx = builtIn(params, rare, true);
            CHECK(optixModuleCreate(context, &options, &compile, ptx.data(), ptx.size(), nullptr, nullptr, &module));
            CHECK(optixModuleDestroy(module));
        }
        std::vector<std::string> sets = recentSets(); // As scenes opened meanwhile left them
        if (!sets.empty()) sets[0] = standins(), storeSets(sets);
        return 0;
    }
#endif
    if (!argv[1]) return 0; // Probe: whether this machine's device runs it
#ifdef DLSS // Probe: whether it runs DLSS Ray Reconstruction, 2 if built without
    if (!std::strcmp(argv[1], "dlss")) return !dlssStart();
#else
    if (!std::strcmp(argv[1], "dlss")) return 2;
#endif
#ifdef VK_VERSION_1_0
    if (!std::strcmp(argv[1], "compile")) { // A helper renderer: of the op mask and SPIR-V given, the parts of the
        helping = argv[6]; // passes given into the renderer's cache (optixPipelineCreate)
        Params params{{std::strtoull(argv[2], nullptr, 10), std::strtoull(argv[3], nullptr, 10)}};
        const OptixModuleCompileBoundValueEntry bound{0, sizeof(params), &params};
        const OptixModuleCompileOptions options{.boundValues = &bound, .numBoundValues = 1};
        const bool extended = argv[4][0] == '1';
        OptixModule module;
        CHECK(optixModuleCreate(context, &options, nullptr, (const char*)(extended ? build_extended_ptx
            : build_shaders_ptx), extended ? build_extended_ptx_len : build_shaders_ptx_len, nullptr, nullptr,
            &module));
        module->key = std::strtoull(argv[5], nullptr, 10); // Its renderer's, of a mapped caster's program too
        OptixProgramGroup_t group{module, 0};
        const OptixProgramGroup groups[] = {&group};
        OptixPipeline pipeline;
        CHECK(optixPipelineCreate(context, nullptr, nullptr, groups, 1, nullptr, nullptr, &pipeline));
        return 0;
    }
#endif
    // Once the extension's process, its parent, is gone, closed, crashed or killed, the renderer ends with it within a
    // tenth of a second, whatever it is doing
    std::thread([parent = std::atoi(argv[2])] {
        while (getppid() == parent) std::this_thread::sleep_for(std::chrono::milliseconds(100));
        std::_Exit(0);
    }).detach();
    const int shared = std::atoi(argv[1]);
    const bool tiered = TIERED && !argv[3]; // Headless (a third argument): awaiting the scene's own module, as it
    // has no first frame to hurry
    // Scenes keep the reuse textures; the arrays of the last one loaded
    Scene scene{.pairing = {loadPairing(PAIRING_SIZES[0]), loadPairing(PAIRING_SIZES[1]),
        loadPairing(PAIRING_SIZES[2])}};
    Loaded loaded;
    // Temporal denoiser of the means, guided by their motion, albedo and normal
    OptixDenoiserOptions denoiserOptions{.guideAlbedo = 1, .guideNormal = 1};
    OptixDenoiser denoiser;
    CHECK(optixDenoiserCreate(context, OPTIX_DENOISER_MODEL_KIND_TEMPORAL_AOV, &denoiserOptions, &denoiser));
#ifdef DLSS
    // DLSS views where it runs, each upscaled into its own; NGX failing to start here leaves them undenoised
    const bool ngx = dlssStart();
    if (ngx) std::atexit([] { NVSDK_NGX_CUDA_Shutdown(); });
    Dlss upscaler; CUdeviceptr upscaled;
#endif

    // Embedded PTX compiled for the steps the scene's programs take, bound in params, once the first scene's arrive
    Params params{}; // Those of the module launches take
    const CUdeviceptr launch = allocate(sizeof(params));
    size_t launchSize = offsetof(Params, left); // Of them, those the programs launches take declare
    // Raygen programs of a frame's passes, then the any-hit program skipping a triangle: rays are only traversed, so
    // none runs on a miss or a closest hit
    constexpr unsigned PASSES = std::size(PROGRAMS);
    OptixProgramGroupOptions groupOptions{};
    // Link pipeline, no recursion
    OptixPipelineLinkOptions link{.maxTraceDepth = 1};
    OptixPipeline pipeline = nullptr; // That launches take: none until then
    // A module compiled for an op set, bound in its params, with its programs and pipeline once linked
    // quick: from the stand-in PTX, its shading not inlined, quicker to compile, to stand in while the module of its
    // op set compiles
    // ptx: a native tier's, compiled from source with the scene's programs, else the embedded PTX
    // Of a tier's groups past its passes' and walks': its SMS callable's, then its regenerating walk's SMS callable's;
    // then those of each that find a path's light again by SMS
    constexpr unsigned GROUP_TIER_SMS = PASSES + 10, GROUP_REGEN_SMS = PASSES + 11, GROUP_TIER_REFOUND = PASSES + 12,
        GROUP_REGEN_REFOUND = PASSES + 13;
    struct Tier {
        Params params; OptixModule module; OptixProgramGroup groups[PASSES + 14]; OptixPipeline pipeline, regen;
        bool quick;
        std::string ptx;
        OptixModule regenModule; std::string regenPtx; // Its regenerating raygen's and walk's, the native PTX's half;
        // of a bidirectional view's set that half is bdpt's
        std::string cached; // A native tier's PTX in the cache, which keys its programs, options and op set
        int held = -1; // That PTX, open and locked shared while the tier lives, so that boundNative leaves its set
        // Its callable apart, of its own module and its regenerating one; none of a scene without ambient occlusion and
        OptixProgramGroup apart, regenApart; // hidden objects
        struct Wave {
            OptixModule module; OptixProgramGroup groups[7]; OptixPipeline pipeline; bool failed;
            OptixProgramGroup apart;
        };
        Wave waves[2]; std::string wavePtx; // One wave module per ReSTIR mode (off/on, bound in params.restir)
        // Its bidirectional module, of its own half or the built-in PTX at its op set, begun once such a view asks:
        // its raygen, any-hit and lamps' and strands' intersection programs, callables (bdptCalled) and own pipeline
        struct Bdpt {
            OptixModule module; OptixProgramGroup groups[11]; OptixPipeline pipeline; bool failed;
            OptixProgramGroup apart;
        } bdpt;
        std::future<void> linking; // Async link before swapping, so optixPipelineCreate never stalls a frame
    };
    // SBT records carrying scene: first the anchor's, scene in the BVH, triangles and lights its reservoirs were last
    // traced in, which a view's first temporal pass reprojects into, then one per pass
    struct alignas(OPTIX_SBT_RECORD_ALIGNMENT) Record { char header[OPTIX_SBT_RECORD_HEADER_SIZE]; Scene data; };
    // after them the walk's three, holding the scene its hooks read: the first pass's, the pass's; then the shift's,
    // the pass's and the anchor's, uploaded with them
    // Then the tier's SMS callable's (walk[3]); a regenerating launch's walk's, its SMS callable's and its raygen's;
    // its waves' raygen's, walk's and SMS callable's; and a bidirectional launch's raygen's: each pipeline's callables
    // adjacent, SMS's past its walks, holding the scene of the walk that calls it, then the callable
    // apart's (Scene::apart), on the tier two: the anchor's last; then that which finds a path's light again by SMS
    constexpr unsigned RECORD_TIER_SMS = PASSES + 4, RECORD_TIER_APART = PASSES + 5, RECORD_TIER_REFOUND = PASSES + 7,
        RECORD_REGEN_WALK = PASSES + 8, RECORD_REGEN_SMS = PASSES + 9, RECORD_REGEN_APART = PASSES + 10,
        RECORD_REGEN_REFOUND = PASSES + 11, RECORD_REGEN_RAYGEN = PASSES + 12, RECORD_WAVE_RAYGEN = PASSES + 13,
        RECORD_WAVE_WALK = PASSES + 14, RECORD_WAVE_SMS = PASSES + 15, RECORD_WAVE_APART = PASSES + 16,
        RECORD_WAVE_REFOUND = PASSES + 17, RECORD_BIDIRECTIONAL = PASSES + 18, RECORDS = PASSES + 19;
    Record records[RECORDS]{};
    Record* const walk = records + PASSES + 1;
#ifndef VK_VERSION_1_0
    scene.apart = RECORD_TIER_APART - PASSES - 1;
#endif
    const CUdeviceptr table = allocate(sizeof(records));
    struct alignas(OPTIX_SBT_RECORD_ALIGNMENT) HitRecord { // The triangles', then the strands' and the lamps' with
        char header[OPTIX_SBT_RECORD_HEADER_SIZE]; const Instance* instances; const unsigned* segments; // what their
        const float4 *points, *lamps; // programs read
    } hit[3]{}, waveHit[3]{}, bdptHit[3]{}; // waveHit: wave and regenerating launches', bdptHit: bidirectional
    // ones', of their module's
    OptixShaderBindingTable sbt = {.hitgroupRecordBase = allocate(sizeof(hit)),
        .hitgroupRecordStrideInBytes = sizeof(HitRecord), .hitgroupRecordCount = 3,
        .callablesRecordBase = table + (PASSES + 1) * sizeof(Record), .callablesRecordStrideInBytes = sizeof(Record),
        .callablesRecordCount = 7};
    const CUdeviceptr regenHitBase = allocate(sizeof(waveHit)), waveHitBase = allocate(sizeof(waveHit));
    const CUdeviceptr bdptHitBase = allocate(sizeof(bdptHit));
    // The bidirectional pipeline's callables' records: outer sample, light phase, camera phase, its light samples and
    // joins, SMS's two, then the callable apart's
    Record bdptCalled[8]{};
    const CUdeviceptr bdptCalledBase = allocate(sizeof(bdptCalled));
    // OptiX's compile tasks, taken by a worker on every core while any is given: the renderer's for its lifetime, never
    // freed, as its workers wait on it to the end
    struct Workers {
        std::vector<OptixTask> tasks; std::mutex mutex; std::condition_variable changed;
    };
    Workers& workers = *new Workers{};
    // OptiX's disk cache, by the user's name
    // Wavefront path regeneration, where a view regenerates (FLEX_WAVE=N): a sample's paths walk in waves of the
    // regenerating module, wave k's walks suspending at vertex k + 1 for k < N and the last's walking to their ends
    // (N = 0: one wave), the live paths sorted by their keys between waves, or compacted in index order under
    // FLEX_WAVE_NOSORT (movement without sorting); unset: the switch, which times waves against regenerating launches
    // in a view's first samples and keeps the faster (waves WAVE_AUTO_DEPTH deep); off: regenerating launches alone
    // The same path may end a last bit apart in waves, as nvcc fuses multiplies and adds by its own choice in each program;
    // compare to the bit by the scene's own programs under FLEX_NATIVE_EXACT, which fuse none
    const char* waveEnv = std::getenv("FLEX_WAVE");
    constexpr int WAVE_AUTO_DEPTH = 8;
    constexpr unsigned WAVE_TAIL = 32768; // Live paths under which the next wave is the last, walking each to its end
    const bool waveAuto = !waveEnv, waveOff = waveEnv && !std::strcmp(waveEnv, "off");
    int waveDepth = -1, waveStops = WAVE_AUTO_DEPTH; // Waves forced at their depth, or none; the depth waves run at
    if (waveEnv && !waveOff) waveDepth = waveStops = std::atoi(waveEnv);
    unsigned waveModules = 0; // Wave modules begun since the renderer started, answered
    const bool waveSort = !std::getenv("FLEX_WAVE_NOSORT");
    const std::string cache = cacheDirectory();
    const unsigned hw = std::thread::hardware_concurrency();
    for (unsigned k = 0; k < std::max(1u, hw > 4 ? hw - 4 : hw); ++k) std::thread([&workers] {
        setpriority(PRIO_PROCESS, syscall(SYS_gettid), 19);
        std::unique_lock lock(workers.mutex);
        while (true) {
            workers.changed.wait(lock, [&] { return !workers.tasks.empty(); });
            const OptixTask task = workers.tasks.back();
            workers.tasks.pop_back();
            lock.unlock();
            OptixTask more[16];
            unsigned count = 0;
            CHECK(optixTaskExecute(task, more, std::size(more), &count));
            lock.lock();
            workers.tasks.insert(workers.tasks.end(), more, more + count);
            workers.changed.notify_all();
        }
    }).detach();
    const auto extended = [](const Params& params) { // Varying media, strands or hair, the steps after MEDIUM, a
        return params.ops[MEDIUM >> 6] >> (MEDIUM & 63) & 15 // panoramic camera, a script reading its hit's
            || params.ops[PANORAMA >> 6] >> (PANORAMA & 63) & 1 // triangle or a rarer noise: the extended PTX alone
            || params.ops[TRIANGLE >> 6] >> (TRIANGLE & 63) & 1
            || params.ops[NOISE_EXTRA >> 6] >> (NOISE_EXTRA & 63) & 1
            || params.ops[LOOP >> 6] >> (LOOP & 63) & 7 // Or a loop's steps, LOOP, CARRIED and NEXT, or a footprint
            || params.ops[FOOTPRINT >> 6] >> (FOOTPRINT & 63) & 1
            || params.ops[IES >> 6] >> (IES & 63) & 1 // Or an IES profile
#ifdef VK_VERSION_1_0 // On OptiX the plain PTX takes them too: the extended one's noises need several times the memory
            || params.ops[VEILED >> 6] >> (VEILED & 63) & 1 // Or objects hidden from kinds of rays
#endif
            || params.ops[OCCLUSION >> 6] >> (OCCLUSION & 63) & 1 // Or ambient occlusion
            || params.ops[THIN >> 6] >> (THIN & 63) & 1 // Or a frosted sheet
            || params.ops[MANIFOLD >> 6] >> (MANIFOLD & 63) & 1;
    };
    const auto begin = [&](Tier& tier) { // Its module created: its compile's first task
        const OptixModuleCompileBoundValueEntry bound{0, sizeof(tier.params.ops), &tier.params}; // Not the noise side
        const OptixModuleCompileOptions options{.boundValues = &bound, .numBoundValues = 1};
        OptixTask first;
        const std::string_view ptx = tier.ptx.empty() ? builtIn(tier.params, extended(tier.params), tier.quick)
            : std::string_view(tier.ptx);
        CHECK(optixModuleCreateWithTasks(context, &options, &compile, ptx.data(), ptx.size(), nullptr, nullptr, &tier.module, &first));
        return first;
    };
    const auto compiled = [&](OptixModule module) { // OptiX's disk cache holding it, it is so at once
        OptixModuleCompileState state;
        CHECK(optixModuleGetCompilationState(module, &state));
        return state == OPTIX_MODULE_COMPILE_STATE_COMPLETED;
    };
    const auto give = [&](OptixTask task) {
        const std::lock_guard lock(workers.mutex);
        workers.tasks.push_back(task);
        workers.changed.notify_all();
    };
    const auto settled = [&](OptixModule module) { // Compiled, or none begun
        OptixModuleCompileState state = OPTIX_MODULE_COMPILE_STATE_COMPLETED;
        if (module) CHECK(optixModuleGetCompilationState(module, &state));
        return state == OPTIX_MODULE_COMPILE_STATE_COMPLETED || state == OPTIX_MODULE_COMPILE_STATE_FAILED;
    };
#ifndef VK_VERSION_1_0
    // Its regenerating module, the regenerating raygen and walk alone beside its own, of the same bound values, so
    // that no other launch's code moves
    const auto beginRegen = [&](Tier& tier) {
        const OptixModuleCompileBoundValueEntry bound{0, sizeof(tier.params.ops), &tier.params};
        const OptixModuleCompileOptions options{.boundValues = &bound, .numBoundValues = 1};
        const bool rare = extended(tier.params), own = !tier.regenPtx.empty();
        if (!own && occludes(tier.params)) return;
        const char* ptx = own ? tier.regenPtx.data() : (const char*)(rare ? build_extended_regen_ptx : build_regen_ptx);
        const size_t length = own ? tier.regenPtx.size() : rare ? build_extended_regen_ptx_len : build_regen_ptx_len;
        OptixTask first;
        CHECK(optixModuleCreateWithTasks(context, &options, &compile, ptx, length, nullptr, nullptr, &tier.regenModule,
            &first));
        // Off the launch's path: its launches regenerate once it compiled, at once where OptiX's cache holds it, as
        // the native helper leaves the native tier's
        give(first);
    };
#endif
    const auto start = [&](Tier& tier) { // Its compile's first task run here: OptiX's cache holding the module, it is
        OptixTask more[16]; // compiled then (in some 0.02 s), else its caller drops the tier
        unsigned count = 0;
        CHECK(optixTaskExecute(begin(tier), more, std::size(more), &count));
    };
    const auto finish = [&](const Tier& tier) {
        std::unique_lock lock(workers.mutex);
        workers.changed.wait(lock, [&] { return compiled(tier.module); });
    };
    // The walk's stack beside the passes', which OptiX's default leaves out
    // Under the first callables sets of others, one of a set called at a time by those before it, as SMS's by the walk
    // (null where a scene has none): the largest's own stack on top of theirs; on top of all the one apart's, which
    // shading calls for ambient occlusion, once more where it shades itself, past hidden objects
    const auto stacked = [&](OptixPipeline pipeline, const OptixProgramGroup* programs, unsigned made,
        std::initializer_list<std::vector<OptixProgramGroup>> under, OptixProgramGroup apart, const Params& params,
        bool optional = false) {
        const auto own = [&](OptixProgramGroup group) {
            OptixStackSizes its{};
            if (group) CHECK(optixUtilAccumulateStackSizes(group, &its, pipeline));
            return its.dssDC;
        };
        OptixStackSizes sizes{}; // Of all
        for (unsigned k = 0; k < made; ++k) CHECK(optixUtilAccumulateStackSizes(programs[k], &sizes, pipeline));
        unsigned traversal, state, continuation;
        CHECK(optixUtilComputeStackSizes(&sizes, 1, 0, 1, &traversal, &state, &continuation));
        state = 0; // Of those that call the first of these, whose own the largest of all would tell as these' where
        // these are larger, counted twice then
        for (unsigned k = 0; k < made; ++k) if (programs[k] != apart && std::none_of(under.begin(), under.end(),
            [&](const auto& set) { return std::find(set.begin(), set.end(), programs[k]) != set.end(); }))
            state = std::max(state, own(programs[k]));
        for (const auto& set : under) {
            unsigned most = 0;
            for (OptixProgramGroup group : set) most = std::max(most, own(group));
            state += most;
        }
        state += (has(params, OCCLUSION) && has(params, VEILED) ? 2 : 1) * own(apart);
        CHECK(optixPipelineSetStackSize(pipeline, traversal, state, continuation, 2));
#ifndef VK_VERSION_1_0
        // A launch takes them for each of 96 warps of 32 threads a core, past the ~1.6 KB a thread CUDA holds before
        // first launch (measured +103..105 MiB over a 2 KB base across 900..1,714 MiB stacks; 1.5 KB leaves ~19 MiB margin)
        CUdevice device;
        int cores;
        CHECK(cuCtxGetDevice(&device));
        CHECK(cuDeviceGetAttribute(&cores, CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT, device));
        const size_t bytes = size_t(cores) * 96 * 32 * (std::max(state + continuation, 1536u) - 1536);
        const std::lock_guard lock(stacking);
        stacks_of[pipeline] = bytes;
        if (!optional) stacks = std::max(stacks, bytes);
#else
        (void)optional;
#endif
    };
    const auto make = [&](const OptixProgramGroupDesc& desc, OptixProgramGroup& group) {
        CHECK(optixProgramGroupCreate(context, &desc, 1, &groupOptions, nullptr, nullptr, &group)); };
    // The hit groups of lamps and strands beside skip's, the triangles', of its module and any-hit program
    const auto makeOthers = [&](const Params& params, OptixProgramGroupDesc skip, OptixProgramGroup& lamps,
        OptixProgramGroup& strands) {
        skip.hitgroup.moduleIS = skip.hitgroup.moduleAH, skip.hitgroup.entryFunctionNameIS = "__intersection__lamp";
        if (has(params, LAMP)) make(skip, lamps); // Lamps met, of a scene with lamps alone
        skip.hitgroup.entryFunctionNameIS = "__intersection__strand";
        if (has(params, CURVES)) make(skip, strands); // Their segments intersected as well
    };
    // The direct callable of a step, of a module compiled with it: MANIFOLD's, the one copy of FlexKernels'
    // manifoldSample, or the one apart, OCCLUSION's and VEILED's
    const auto stepCallable = [&](unsigned op, const char* name, const Params& params, OptixModule module,
        OptixProgramGroup& group) {
        group = nullptr;
#ifndef VK_VERSION_1_0
        if (!(params.ops[op >> 6] >> (op & 63) & 1)) return;
        OptixProgramGroupDesc called{.kind = OPTIX_PROGRAM_GROUP_KIND_CALLABLES,
            .callables = {.moduleDC = module, .entryFunctionNameDC = name}};
        make(called, group);
#endif
    };
    const auto smsCallable = [&](const Params& params, OptixModule module, OptixProgramGroup& group) {
        stepCallable(MANIFOLD, "__direct_callable__manifold", params, module, group); };
    const auto refoundCallable = [&](const Params& params, OptixModule module, OptixProgramGroup& group) {
        stepCallable(MANIFOLD, "__direct_callable__refound", params, module, group); };
    const auto apartCallable = [&](const Params& params, OptixModule module, OptixProgramGroup& group) {
        stepCallable(has(params, VEILED) ? VEILED : OCCLUSION, "__direct_callable__apart", params, module, group); };
    const auto linked = [&](Tier& tier) { // Its programs and pipeline
        for (unsigned pass = 0; pass < PASSES; ++pass) {
            OptixProgramGroupDesc desc{.kind = OPTIX_PROGRAM_GROUP_KIND_RAYGEN,
                .raygen = {tier.module, PROGRAMS[pass]}};
            tier.groups[pass] = nullptr;
            if (programmed(pass)) make(desc, tier.groups[pass]);
        }
        OptixProgramGroupDesc skip{.kind = OPTIX_PROGRAM_GROUP_KIND_HITGROUP,
            .hitgroup = {.moduleAH = tier.module, .entryFunctionNameAH = "__anyhit__skip"}};
        make(skip, tier.groups[PASSES]);
        OptixProgramGroupDesc callable{.kind = OPTIX_PROGRAM_GROUP_KIND_CALLABLES,
            .callables = {.moduleDC = tier.module, .entryFunctionNameDC = "__direct_callable__walk"}};
        make(callable, tier.groups[PASSES + 1]);
        callable.callables.entryFunctionNameDC = "__direct_callable__first";
        make(callable, tier.groups[PASSES + 2]);
        makeOthers(tier.params, skip, tier.groups[PASSES + 3], tier.groups[PASSES + 4]);
        smsCallable(tier.params, tier.module, tier.groups[GROUP_TIER_SMS]);
        refoundCallable(tier.params, tier.module, tier.groups[GROUP_TIER_REFOUND]);
        apartCallable(tier.params, tier.module, tier.apart);
        OptixProgramGroup programs[PASSES + 9]; // Those made, in order
        unsigned made = 0;
        for (unsigned k = 0; k < PASSES + 5; ++k) if (tier.groups[k]) programs[made++] = tier.groups[k];
        for (unsigned k : {GROUP_TIER_SMS, GROUP_TIER_REFOUND}) if (tier.groups[k]) programs[made++] = tier.groups[k];
        if (tier.apart) programs[made++] = tier.apart;
        CHECK(optixPipelineCreate(context, &compile, &link, programs, made, nullptr, nullptr, &tier.pipeline));
        stacked(tier.pipeline, programs, made, {{tier.groups[GROUP_TIER_SMS], tier.groups[GROUP_TIER_REFOUND]}},
            tier.apart, tier.params);
    };
    const auto beginLink = [&](Tier& tier) {
        if (tier.linking.valid() || tier.pipeline) return;
        tier.linking = std::async(std::launch::async, [&linked, cuda, &tier] {
#ifndef VK_VERSION_1_0
            setpriority(PRIO_PROCESS, syscall(SYS_gettid), 19);
            CHECK(cuCtxSetCurrent(cuda));
#endif
            linked(tier);
        });
    };
    const auto linkReady = [&](Tier& tier, bool wait = false) {
        if (tier.linking.valid()) {
            if (!wait && tier.linking.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return false;
            tier.linking.get();
        }
        if (wait && !tier.pipeline) linked(tier);
        return tier.pipeline != nullptr;
    };
#ifndef VK_VERSION_1_0
    // Regenerating launches' own pipeline, linked on the tier's first regenerating launch alone, as linking it moves
    // the code of the tier's other launches: their programs, the regenerating initial pass's and walk's beside
    const auto regenLinked = [&](Tier& tier, Tier::Wave* w = nullptr) { // All of its module's, whose symbols another
        // module's would duplicate; or a wave module's own (w), its walk's callable last
        const OptixModule module = w ? w->module : tier.regenModule;
        OptixProgramGroup* const groups = w ? w->groups : tier.groups + PASSES + 5;
        const unsigned at = w ? 0 : 1; // Its raygen's group, past the regenerating walk's
        OptixProgramGroupDesc callable{.kind = OPTIX_PROGRAM_GROUP_KIND_CALLABLES, // The walk's callable
            .callables = {.moduleDC = module, .entryFunctionNameDC = w ? "__direct_callable__wave"
            : "__direct_callable__regen"}};
        make(callable, groups[w ? 4 : 0]);
        OptixProgramGroupDesc regen{.kind = OPTIX_PROGRAM_GROUP_KIND_RAYGEN,
            .raygen = {module, w ? "__raygen__wave" : "__raygen__regen"}};
        make(regen, groups[at]);
        OptixProgramGroupDesc skip{.kind = OPTIX_PROGRAM_GROUP_KIND_HITGROUP,
            .hitgroup = {.moduleAH = module, .entryFunctionNameAH = "__anyhit__skip"}};
        make(skip, groups[at + 1]);
        makeOthers(tier.params, skip, groups[at + 2], groups[at + 3]);
        OptixProgramGroup& sms = w ? w->groups[5] : tier.groups[GROUP_REGEN_SMS]; // SMS's callable, past the walk's
        smsCallable(tier.params, module, sms);
        OptixProgramGroup& refound = w ? w->groups[6] : tier.groups[GROUP_REGEN_REFOUND];
        refoundCallable(tier.params, module, refound);
        OptixProgramGroup& apart = w ? w->apart : tier.regenApart;
        apartCallable(tier.params, module, apart);
        OptixProgramGroup programs[8];
        unsigned made = 0;
        for (unsigned k = 0; k < 5; ++k) if (groups[k]) programs[made++] = groups[k];
        for (OptixProgramGroup called : {sms, refound, apart}) if (called) programs[made++] = called;
        OptixPipeline& own = w ? w->pipeline : tier.regen;
        CHECK(optixPipelineCreate(context, &compile, &link, programs, made, nullptr, nullptr, &own));
        stacked(own, programs, made, {{sms, refound}}, apart, tier.params, w != nullptr);
    };
    // The wave module, begun once a view's switch asks for waves, off the launch's path as the regenerating one: from
    // the embedded wave PTX on the special tier, the native PTX's .wave half on a native one, none without it
    const auto beginWave = [&](Tier& tier, bool restir) {
        Tier::Wave& w = tier.waves[restir];
        const bool native = !tier.ptx.empty(), rare = extended(tier.params);
        if (w.module || w.failed || !native && occludes(tier.params)) return;
        if (mapped(tier.params)) { // Launched by tiles, whose waves no program knows
            w.failed = true;
            return;
        }
        ++waveModules;
        const char* ptx = native ? tier.wavePtx.data() : (const char*)(rare ? build_extended_wave_ptx : build_wave_ptx);
        const size_t length = native ? tier.wavePtx.size() : rare ? build_extended_wave_ptx_len : build_wave_ptx_len;
        const unsigned mode = restir;
        const OptixModuleCompileBoundValueEntry bound[] = {{0, sizeof(tier.params.ops), &tier.params},
            {offsetof(Params, restir), sizeof(mode), &mode}};
        const OptixModuleCompileOptions options{.maxRegisterCount = WAVE_REGISTERS, .boundValues = bound,
            .numBoundValues = 2};
        OptixTask first;
        if (!length || optixModuleCreateWithTasks(context, &options, &compile, ptx, length, nullptr, nullptr,
            &w.module, &first)) {
            w.failed = true, w.module = nullptr;
            return;
        }
        give(first);
    };
    // Whether a wave launch can run on the tier: its module compiled, its programs and pipeline then linked once
    const auto waveReady = [&](Tier& tier, bool restir) {
        Tier::Wave& w = tier.waves[restir];
        if (!w.module || w.failed) return false;
        OptixModuleCompileState state;
        CHECK(optixModuleGetCompilationState(w.module, &state));
        if (state == OPTIX_MODULE_COMPILE_STATE_FAILED || state == OPTIX_MODULE_COMPILE_STATE_IMPENDING_FAILURE) {
            w.failed = true;
            return false;
        }
        if (state != OPTIX_MODULE_COMPILE_STATE_COMPLETED) return false;
        if (!w.pipeline) regenLinked(tier, &w);
        return true;
    };
#endif
    // A bidirectional view's module on the tier, native or of the built-in PTX at its op set, begun on its first launch
    // and awaited there, as no launch of the view traces another way; then its programs and pipeline, linked once.
    // False where it failed to compile: the view path traced, as where waves fail
    const auto bidirectionalModule = [&](Tier& tier) {
        Tier::Bdpt& b = tier.bdpt;
        if (b.failed) return false;
        while (!b.module) {
            const OptixModuleCompileBoundValueEntry bound{0, sizeof(tier.params.ops), &tier.params};
            const OptixModuleCompileOptions options{.boundValues = &bound, .numBoundValues = 1};
            const bool rare = extended(tier.params), step = occludes(tier.params), own = !tier.regenPtx.empty();
            OptixTask first = nullptr;
            if (optixModuleCreateWithTasks(context, &options, &compile, own ? tier.regenPtx.data() : (const char*)(step
                ? build_extended_bdpt_occlusion_ptx : rare ? build_extended_bdpt_ptx : build_bdpt_ptx), own
                ? tier.regenPtx.size() : step ? build_extended_bdpt_occlusion_ptx_len : rare
                ? build_extended_bdpt_ptx_len : build_bdpt_ptx_len, nullptr, nullptr, &b.module, &first))
                b.module = nullptr;
            else {
                if (first) give(first);
                std::unique_lock lock(workers.mutex);
                workers.changed.wait(lock, [&] { return settled(b.module); });
                OptixModuleCompileState state;
                CHECK(optixModuleGetCompilationState(b.module, &state));
                if (state == OPTIX_MODULE_COMPILE_STATE_COMPLETED) break;
            }
            if (!own) return !(b.failed = true);
            if (b.module) CHECK(optixModuleDestroy(std::exchange(b.module, nullptr)));
            tier.regenPtx.clear(); // Its own half refused: the built-in one in its place
        }
        if (b.pipeline) return true;
        OptixProgramGroupDesc raygen{.kind = OPTIX_PROGRAM_GROUP_KIND_RAYGEN, .raygen = {b.module, "__raygen__bdpt"}};
        make(raygen, b.groups[0]);
        OptixProgramGroupDesc skip{.kind = OPTIX_PROGRAM_GROUP_KIND_HITGROUP,
            .hitgroup = {.moduleAH = b.module, .entryFunctionNameAH = "__anyhit__skip"}};
        make(skip, b.groups[1]);
        makeOthers(tier.params, skip, b.groups[2], b.groups[3]);
        OptixProgramGroupDesc sample{.kind = OPTIX_PROGRAM_GROUP_KIND_CALLABLES,
            .callables = {.moduleDC = b.module, .entryFunctionNameDC = "__direct_callable__bdpt"}};
        make(sample, b.groups[4]);
        sample.callables.entryFunctionNameDC = "__direct_callable__bdpt_light";
        make(sample, b.groups[5]);
        sample.callables.entryFunctionNameDC = "__direct_callable__bdpt_sample";
        make(sample, b.groups[6]);
        stepCallable(MANIFOLD, "__direct_callable__bdpt_lit", tier.params, b.module, b.groups[7]);
        stepCallable(MANIFOLD, "__direct_callable__bdpt_joined", tier.params, b.module, b.groups[8]);
        smsCallable(tier.params, b.module, b.groups[9]);
        refoundCallable(tier.params, b.module, b.groups[10]);
        apartCallable(tier.params, b.module, b.apart);
        OptixProgramGroup programs[12];
        unsigned made = 0;
        for (OptixProgramGroup group : b.groups) if (group) programs[made++] = group;
        if (b.apart) programs[made++] = b.apart;
        CHECK(optixPipelineCreate(context, &compile, &link, programs, made, nullptr, nullptr, &b.pipeline));
        // The light phase calls none of the last four: beside them where a scene has them, else beside the camera's
        stacked(b.pipeline, programs, made, {{b.groups[7] ? nullptr : b.groups[5], b.groups[6]},
            {b.groups[7] ? b.groups[5] : nullptr, b.groups[7], b.groups[8], b.groups[9], b.groups[10]}}, b.apart,
            tier.params);
        return true;
    };
    Tier* current = nullptr; // The tier launches take
    const auto use = [&](Tier& tier) { // Launches take it from here on: its params and its programs' headers
        params = tier.params, params.noise = scene.noiseSize, pipeline = tier.pipeline, current = &tier;
        launchSize = mapped(params) ? sizeof(params) : offsetof(Params, left);
        CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
        for (unsigned pass = 0; pass < PASSES; ++pass)
            if (tier.groups[pass]) CHECK(optixSbtRecordPackHeader(tier.groups[pass], &records[pass + 1]));
        CHECK(optixSbtRecordPackHeader(tier.groups[PASSES], &hit[0])); // Triangles, strands, lamps
        if (tier.params.ops[CURVES >> 6] >> (CURVES & 63) & 1)
            CHECK(optixSbtRecordPackHeader(tier.groups[PASSES + 4], &hit[1]));
        if (tier.params.ops[LAMP >> 6] >> (LAMP & 63) & 1)
            CHECK(optixSbtRecordPackHeader(tier.groups[PASSES + 3], &hit[2]));
        CHECK(cuMemcpyHtoD(sbt.hitgroupRecordBase, hit, sizeof(hit)));
        for (unsigned k = 0; k < 3; ++k) CHECK(optixSbtRecordPackHeader(tier.groups[PASSES + 1 + !k], &walk[k]));
        if (tier.groups[GROUP_TIER_SMS])
            CHECK(optixSbtRecordPackHeader(tier.groups[GROUP_TIER_SMS], &records[RECORD_TIER_SMS]));
        if (tier.groups[GROUP_TIER_REFOUND])
            CHECK(optixSbtRecordPackHeader(tier.groups[GROUP_TIER_REFOUND], &records[RECORD_TIER_REFOUND]));
        // On the card at once, as the lights pass calls it before the first view's records are
        if (tier.apart) for (unsigned at : {RECORD_TIER_APART, RECORD_TIER_APART + 1}) {
            CHECK(optixSbtRecordPackHeader(tier.apart, &records[at]));
            CHECK(cuMemcpyHtoD(table + at * sizeof(Record), &records[at], sizeof(Record)));
        }
    };
    const auto drop = [&](Tier* tier) {
        if (tier->linking.valid()) tier->linking.wait();
        if (tier->pipeline) {
            CHECK(optixPipelineDestroy(tier->pipeline));
            if (tier->regen) CHECK(optixPipelineDestroy(tier->regen));
            for (Tier::Wave& w : tier->waves) {
                if (w.pipeline) CHECK(optixPipelineDestroy(w.pipeline));
                for (OptixProgramGroup group : w.groups) if (group) CHECK(optixProgramGroupDestroy(group));
            }
            if (tier->bdpt.pipeline) CHECK(optixPipelineDestroy(tier->bdpt.pipeline));
            for (OptixProgramGroup group : tier->bdpt.groups) if (group) CHECK(optixProgramGroupDestroy(group));
            for (OptixProgramGroup group : tier->groups) if (group) CHECK(optixProgramGroupDestroy(group));
            for (OptixProgramGroup group : {tier->apart, tier->regenApart, tier->waves[0].apart,
                tier->waves[1].apart, tier->bdpt.apart}) if (group) CHECK(optixProgramGroupDestroy(group));
        }
        CHECK(optixModuleDestroy(tier->module));
        if (tier->regenModule) CHECK(optixModuleDestroy(tier->regenModule));
        for (Tier::Wave& w : tier->waves) if (w.module) CHECK(optixModuleDestroy(w.module));
        if (tier->bdpt.module) CHECK(optixModuleDestroy(tier->bdpt.module));
        if (tier->held >= 0) close(tier->held);
        delete tier;
    };
    Tier* special = nullptr; // The module of the scene's op set, launches taking it once compiled
    Tier* interim = nullptr; // Its stand-in's, standing in until it is
    // The scene's native programs: once its steps ran so many launches, those chosen by their calls are compiled by a
    // helper process, into a tier of the special's params that launches take once compiled, until the steps change
    std::vector<std::pair<CUmipmappedArray, CUtexObject>> bakes; // The bakes' textures, their readers filter through
    std::map<unsigned long long, unsigned> placed; // Each bake's texture by its texels' place and wrapping
    std::vector<std::array<unsigned, 3>> baked; // Each bake texture's texels in the room: their first, width, height
    Tier* native = nullptr;
    pid_t helper = 0;
    std::string helping, cached; // Its directory, of the programs' source and the PTX; the PTX's in OptiX's cache
    unsigned counted = 0; // Launches since the steps changed
    unsigned regenerated = 0; // The view's samples run in regenerating launches
    unsigned waved = 0, temporals = 0; // The view's samples run in waves, and those that reuse reservoirs
    bool unfit = false; // Whether the view's waves' state didn't fit the device's free memory: it regenerates
    bool chosen = false; // Whether their programs were chosen since, none or some
    bool sought = false, known = false; // Whether a set an earlier view of the scene chose was looked for; it is noted
    std::vector<unsigned> programs; // Those chosen
    std::vector<unsigned char> roles; // The call sites that may ask each program, as the scene last loaded has them
    // Whether they are the last render's, this one's calls not yet held against them; the calls before the first sample;
    // and what a pixel's sample of them cost where the programs were chosen by them
    bool early = false;
    unsigned* tally = nullptr; // The calls' counts on the card, scene.calls while they are asked for
    std::vector<unsigned> before;
    double spent = 0;
    const bool anew = std::getenv("FLEX_NATIVE_ANEW"); // No earlier view's choices taken, as tests to the bit ask
    std::vector<Tier*> retiring; // Those of earlier op sets, compiling still or awaiting their end
    // The native tier set aside as new steps came, its modules and pipelines kept: taken again as the steps' native
    // tier where its PTX is theirs, not compiled anew
    Tier* kept = nullptr;
    // Each request accumulates up to launches more samples of its view, samples at most, and is answered with the
    // number launched, MiB used and peak, the denoising run, the sums in the shared file if any were. A new view starts
    // over: it persists the last one if it has its size and settings and its camera did not jump, move farther than
    // distance or turn further than the angle of cosine, keeping its reservoirs and denoised sequence and tracing reuse
    // samples at most; otherwise all of the view's arrays are freed and allocated zeroed. So does the view after a new
    // scene, persisting the last one only if it has as many triangles. A persisted view starts from the reservoirs the
    // last view starting over ended with, against the scene they were traced in, and jumps by that view's camera.
    // persist: 1 where its reservoirs run on over an animation's frames, 2 at a later moment of a frame's shutter, 3 of a
    // still, whose reservoirs and scene no later view takes, so that no copy of them is kept
    // DLSS's Upscale Mode and the output's size, DLSS's upscaled, apart from the scene's settings: the host's alone, as
    // is whether it traces bidirectionally, by its own module, without ReSTIR, regeneration or waves (bit 0), whether its
    // scene has volumes (bit 1) and, past them, the light paths per sample asked; whether its film is transparent;
    // and, giving passes beside its picture, 1 and the bits of the alpha from which on a surface tells its depth, else 0;
    // then the bounces of its light paths
    struct View {
        unsigned width, height; Settings settings; unsigned box, bidirectional, film, passes, lightBounces, upscale,
            outputWidth, outputHeight;
        Camera camera; Projection projection;
    } view{};
    struct { unsigned samples, reuse; float distance, cosine; unsigned persist, launches; View view; } request;
    bool reused = false, interactive = false;
    size_t pixels = 1, reservoirs = 1; // The view's pixels, and of them those with reservoirs: one without ReSTIR
    bool regenerating = false, waveEligible = false; // Whether the view's launches regenerate or can wave
    // The initial pass by tiles, those beside one another together as far as their last seconds allow, the first
    // sample's each alone; a tile of more by its starting guesses, each launch giving the sample its share along the
    // same paths
    std::vector<float> seconds; // Of each tile, 0 not launched yet
    unsigned across = 0, down = 0; // Of the view they are of
    const auto tiled = [&](const OptixShaderBindingTable& table) {
        const unsigned columns = (view.width + TILE - 1) / TILE, rows = (view.height + TILE - 1) / TILE;
        if (std::exchange(across, view.width) != view.width | std::exchange(down, view.height) != view.height)
            seconds.assign(columns * rows, 0);
        for (unsigned row = 0; row < rows; ++row) for (unsigned first = 0, last; first < columns; first = last) {
            float* const tile = seconds.data() + row * columns;
            float sum = tile[last = first];
            while (++last < columns && tile[first] && tile[last] && sum + tile[last] < LAUNCH_SECONDS)
                sum += tile[last];
            const unsigned left = first * TILE, top = row * TILE, width = std::min(last * TILE, view.width) - left;
            const unsigned height = std::min(TILE, view.height - top), all = std::max(view.settings.manifold, 1u);
            float each = sum / all, whole = 0; // Seconds a guess by the last launch, and of all
            // The first launch of a few guesses, a new tile's of one, and each later one of at most eight times the last's
            for (unsigned guess = 0, guesses = 0; guess < all; guess += guesses) {
                const unsigned most = guesses ? 8 * guesses : each > 0 ? 8 : 1;
                guesses = std::clamp(unsigned(LAUNCH_SECONDS / std::max(each, 1e-6f)), 1u, std::min(most, all - guess));
                const auto began = std::chrono::steady_clock::now();
#ifdef VK_VERSION_1_0
                CHECK(launchTile(pipeline, &table, view.width, view.height, 1, left, top, width, height, guess,
                    guesses));
#else
                params.left = left, params.top = top, params.width = view.width, params.height = view.height;
                params.guess = guess, params.guesses = guesses;
                CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
                CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &table, width, height, 1));
                CHECK(cuStreamSynchronize(nullptr));
#endif
                const float took = std::chrono::duration<float>(std::chrono::steady_clock::now() - began).count();
                each = took / guesses, whole += took;
                if (std::getenv("FLEX_TILES")) std::fprintf(stderr, "tile %u %u %u %u %.4f s %u\n", left, top, width,
                    height, took, guesses);
            }
            std::fill(tile + first, tile + last, std::max(whole / (last - first), 1e-6f));
        }
#ifndef VK_VERSION_1_0
        params.left = params.top = params.width = params.height = params.guess = params.guesses = 0;
        CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
#endif
    };
    size_t closureSlots = 0; // The closure slots allocated
    size_t shown = 1, planes = 1; // Its output's pixels, DLSS's upscaled, and how often they stand in the file: once
    // more for its passes
    // Whether its scene has dispersive glass: past the view's sums of light and of its passes the partings', light's by
    // wavelength with every fourth sample, a mean of its own over its count in w (adapter.cuh)
    bool parted = false;
    const auto summed = [&](const View& v) { // The numbers its sums take: four a pixel, four of its passes, light and
        // depth, four of its light's partings, then a transparent film's clear samples
        return (4 * (1 + (v.passes != 0) + parted) + v.film) * pixels; };
    // A sum of n samples steps by up to n / 2^24 of itself, and samples that fall between two steps are rounded one way:
    // past FOLDED samples its running sums are added to whole ones, on OptiX at every answer too, and begin anew with
    // what that rounded off. The whole ones lie on the GPU, where the denoiser reads them, but go without where it lacks
    // the room, asked once a view; Vulkan, which has none, keeps them here and adds them to what an answer reads
    constexpr unsigned FOLDED = 1024;
    unsigned running = 0; // Samples in the running sums
    bool roomy = true;
#ifndef VK_VERSION_1_0
    CUdeviceptr whole = 0;
    CUfunction folds, joins;
#else
    std::vector<float> whole;
#endif
    const auto depth = [&](size_t i) { // Whether a sum's number is a first surface's depth, told once, no sum
        return view.passes && i % 4 == 3 && i >= 4 * pixels && i < 8 * pixels; };
    const auto fold = [&] {
        const size_t n = summed(view);
        running = 0;
#ifndef VK_VERSION_1_0
        if (!whole && !(roomy = freeMemory() > n * sizeof(float) + (size_t(256) << 20))) return;
        if (!whole) whole = (CUdeviceptr)zeros<float>(n);
        const size_t depths = view.passes ? 4 * pixels : n, ends = 2 * depths;
        void* const arguments[] = {&scene.accumulation, &whole, (void*)&n, (void*)&depths, (void*)&ends};
        CHECK(cuLaunchKernel(folds, unsigned((n + 255) / 256), 1, 1, 256, 1, 1, 0, nullptr, (void**)arguments, nullptr));
#else
        std::vector<float> part(n);
        CHECK(cuMemcpyDtoH(part.data(), (CUdeviceptr)scene.accumulation, n * sizeof(float)));
        whole.resize(n);
        for (size_t i = 0; i < n; ++i) if (!depth(i)) {
            const float sum = whole[i] + part[i];
            part[i] -= sum - whole[i], whole[i] = sum;
        }
        CHECK(cuMemcpyHtoD((CUdeviceptr)scene.accumulation, part.data(), n * sizeof(float)));
#endif
    };
    const auto swapped = [&] { // The scene's sums and its whole ones trade places, where it has whole ones
#ifndef VK_VERSION_1_0
        if (whole) std::swap((CUdeviceptr&)scene.accumulation, whole);
#else
        if (whole.empty()) return;
        std::vector<float> part(whole.size());
        CHECK(cuMemcpyDtoH(part.data(), (CUdeviceptr)scene.accumulation, part.size() * sizeof(float)));
        for (size_t i = 0; i < part.size(); ++i) if (depth(i)) whole[i] = part[i];
        CHECK(cuMemcpyHtoD((CUdeviceptr)scene.accumulation, whole.data(), part.size() * sizeof(float)));
        whole.swap(part);
#endif
    };
    const auto begun = [&] { // Without whole sums, as a view begins
#ifndef VK_VERSION_1_0
        if (whole) release(std::exchange(whole, 0));
        roomy = true;
#else
        whole = {};
#endif
        running = 0;
    };
    const auto read_sums = [&](void* to, size_t at, size_t count) { // Of the sums' numbers those from at on
        CHECK(cuMemcpyDtoH(to, (CUdeviceptr)((float*)scene.accumulation + at), count * sizeof(float)));
#ifdef VK_VERSION_1_0
        if (!whole.empty()) for (size_t i = 0; i < count; ++i) if (!depth(at + i)) ((float*)to)[i] += whole[at + i];
#endif
    };
    const auto join = [&](float4* light) { // The partings' means added to the light's sums
        std::vector<float4> partings(parted * pixels);
        if (parted) read_sums(partings.data(), 4 * planes * pixels, 4 * pixels);
        for (size_t i = 0; i < partings.size(); ++i) if (const float4& own = partings[i]; own.w > 0) {
            const float share = std::min(light[i].w, float(scene.sample)) / own.w; // Of a shutter's moment, its own
            light[i] = {light[i].x + own.x * share, light[i].y + own.y * share, light[i].z + own.z * share, light[i].w};
        }
    };
    float4* sums = (float4*)mmap(nullptr, sizeof(float4), PROT_WRITE, MAP_SHARED, shared, 0);
    loadView(scene, 1, 1, 4); // For the first view to free like any later one's
    scene.vertices = scene.previousVertices = (float3*)allocate(0); // For the first scene to keep or free
    // The reservoirs the last view starting over ended with and their duplication, its camera and the BVHs of the
    // meshes of the scene it was traced in and over its instances
    CUdeviceptr anchor = allocate(0), anchorTop = allocate(0);
    std::map<unsigned, Mesh> anchorMeshes;
    Camera anchorCamera{};
    float2 anchorJitter{};
    Projection anchorProjection{};
    scene.anchorVertices = (float3*)allocate(0), scene.anchorNormals = (float3*)allocate(0);
    scene.anchorLights = (LightNode*)allocate(0), scene.anchorTrails = (unsigned long long*)allocate(0);
    // Its instances and shading state as then, which a view's first temporal pass reads
    Instance* anchorInstances = (Instance*)allocate(0);
    float3 *anchorGenerated = (float3*)allocate(0), *anchorObjects = (float3*)allocate(0);
    Material* anchorMaterials = (Material*)allocate(0);
    Op* anchorOps = (Op*)allocate(0);
    float4 *anchorTexels = (float4*)allocate(0), *anchorLamps = (float4*)allocate(0);
    float* anchorCells = (float*)allocate(0);
    float2* anchorEnvCdf = nullptr;
    unsigned anchorCdfWidth = 0, anchorCdfHeight = 0, anchorMedium = NONE, anchorAlone = NONE;
    float3 anchorSunAim{};
    float anchorSunWidth = 0, anchorSunShare = 0, anchorSunIor = 0;
    bool stale = false; // Whether the scene changed since otherwise: a new scene, a mesh deformed or other triangles
    // and lamps emitting, which the reservoirs' lights are numbered among, a texture, a world sampled or not, or
    // the values of steps, by whose light the reservoirs were weighed and stored; not steps sent again alike
    bool bounded = false, sphered = false; // Whether the scene's bounding sphere is current, which views of flat lamps
    // and bidirectional ones find first, and where the light paths of these start
    double sky = 0; // The world's mean luminance over the sphere, where it bakes over a grid, else none
    double carried = 1; // The CDF's total over the emitters' power, below 1 of flat lamps of a narrow spread
    std::vector<std::pair<unsigned, float>> emitters; // The light tree's leaves light paths start from, by slot and
    // power
    unsigned lightsNeed = 0;
    // Of a denoised view's state and scratch, besides its denoised means and the internal guides of the frame last
    // denoised and the next; whether those hold one of its sequence
    OptixDenoiserSizes sizes;
    CUdeviceptr state = 0, scratch = 0, denoised = 0, guides[2]{};
    bool history = false;
    std::string lacking, lackingTold; // The compiler's words on the scene's native programs that failed, and those told
    CUarray noiseArray = nullptr; // The blue-noise tensor's layers, once built or read
#ifndef VK_VERSION_1_0
    CUmodule noiseModule; // FlexKernels' generation of the tensor, its own kernels
    CUfunction noiseStart, noiseSweep;
    CHECK(cuModuleLoadData(&noiseModule, build_noise_ptx));
    CHECK(cuModuleGetFunction(&noiseStart, noiseModule, "noiseStart"));
    CHECK(cuModuleGetFunction(&noiseSweep, noiseModule, "noiseSweep"));
    // The reuse passes sharing a workgroup's memory, FlexKernels' own kernels, per pass, of the scene the count's
    // record holds, as every pass's but the anchor's
    CUmodule passModule;
    CUfunction kernels[PASSES]{};
    CHECK(cuModuleLoadData(&passModule, build_passes_ptx));
    CHECK(cuModuleGetFunction(&kernels[PASS_COUNT], passModule, "count"));
    CHECK(cuModuleGetFunction(&kernels[PASS_PREPASS], passModule, "prepass"));
    CHECK(cuModuleGetFunction(&kernels[PASS_DUPLICATES], passModule, "duplicates"));
    CUdeviceptr passScene;
    const CUdeviceptr held = table + (PASS_COUNT + 1) * sizeof(Record) + offsetof(Record, data);
    CHECK(cuModuleGetGlobal(&passScene, nullptr, passModule, "passScene"));
    CHECK(cuMemcpyHtoD(passScene, &held, sizeof(held)));
    CUmodule gatherModule; // Path regeneration's gather, of the same record's scene
    CUfunction gather;
    CHECK(cuModuleLoadData(&gatherModule, build_gather_ptx));
    CHECK(cuModuleGetFunction(&gather, gatherModule, "gather"));
    CHECK(cuModuleGetFunction(&folds, gatherModule, "fold"));
    CHECK(cuModuleGetFunction(&joins, gatherModule, "join"));
    CUfunction wideGamut;
    CHECK(cuModuleGetFunction(&wideGamut, gatherModule, "wideGamut"));
    CUdeviceptr gatherPartings; // Where it finds the partings' sums, none without dispersive glass
    CHECK(cuModuleGetGlobal(&gatherPartings, nullptr, gatherModule, "gatherPartings"));
    CHECK(cuModuleGetGlobal(&passScene, nullptr, gatherModule, "gatherScene"));
    CHECK(cuMemcpyHtoD(passScene, &held, sizeof(held)));
    CUmodule sortModule; // The paths' sort between a wavefront's launches: its count, scan and scatter, then its
    [[maybe_unused]] CUfunction sorts[5]; // control's compaction in index order: its count and scatter (sortpaths.h)
    CHECK(cuModuleLoadData(&sortModule, build_sortpaths_ptx));
    CHECK(cuModuleGetFunction(&sorts[0], sortModule, "sortCount"));
    CHECK(cuModuleGetFunction(&sorts[1], sortModule, "sortScan"));
    CHECK(cuModuleGetFunction(&sorts[2], sortModule, "sortScatter"));
    CHECK(cuModuleGetFunction(&sorts[3], sortModule, "compactCount"));
    CHECK(cuModuleGetFunction(&sorts[4], sortModule, "compactScatter"));
    CUdeviceptr waveCounts = 0, waveLive = allocate(sizeof(unsigned)); // The sort's counts and its live paths' count
    size_t waveCountsSize = 0;
    // The switch's trial: its tier and view size, samples timed (waves, regenerating, waves, regenerating), its choice; of
    // a view whose light parts, eight, by turns as TRIAL_PARTED tells, so that each way takes every kind of sample once
    constexpr unsigned TRIAL_PARTED = 0xA5; // Bit k: whether step k is a wave's, samples 0, 2, 1 and 3 of four
    struct { Tier* tier; unsigned width, height, restir, step, seen; float ms[2]; bool waves, warm; } trial{}; // warm: its waves
    // launched once, untimed, so no timed sample holds their first launch's cost
    CUevent trialFrom, trialTo;
    CHECK(cuEventCreate(&trialFrom, 0));
    CHECK(cuEventCreate(&trialTo, 0));
    int resident; // The threads the device runs at once at most: 48 warps of 32 a multiprocessor
    CHECK(cuDeviceGetAttribute(&resident, CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT, 0));
    resident *= 48 * 32;
#endif
    const std::string addon = std::filesystem::canonical("/proc/self/exe").parent_path(); // Its shipped tensor
    // The blue-noise tensor of a side: stored by the user, else shipped with the add-on, else generated once by
    // FlexKernels' own kernels, before any frame, and stored; then read as a layered texture
    const auto noised = [&](unsigned size) {
        const size_t texels = size_t(size) * size * 32, bytes = texels * sizeof(unsigned);
        if (scene.noiseTexture) { CHECK(cuTexObjectDestroy(scene.noiseTexture)); CHECK(cuArrayDestroy(noiseArray)); }
        if (scene.noise) release((CUdeviceptr)scene.noise);
        std::vector<unsigned> ranks(texels);
        const std::string name = "/bluenoise-" + std::to_string(size) + "x" + std::to_string(size) + "x32.bin";
        const char* directory = std::getenv("FLEX_NOISE");
        bool read = false;
        for (const std::string& file : {directory ? directory + name : std::string(), addon + name})
            if (FILE* stored = !read && !file.empty() ? std::fopen(file.c_str(), "rb") : nullptr) {
                read = std::fread(ranks.data(), 1, bytes, stored) == bytes && std::fgetc(stored) == EOF;
                std::fclose(stored);
            }
        scene.noise = (unsigned*)allocate(bytes, read ? ranks.data() : nullptr), scene.noiseSize = size;
        scene.noiseTexture = 0, params.noise = size;
        CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
        if (!read) { // White, then 64 sweeps of 8 colours' blocks, by FlexKernels' own kernels or pipelines
#ifdef VK_VERSION_1_0
            CHECK(noiseGenerate((CUdeviceptr)scene.noise, size, 64));
#else
            struct { unsigned* data; size_t count; } tensor{scene.noise, texels}; // A RWStructuredBuffer<uint>
            const unsigned blocks = size / 16 * (size / 16) * 2;
            void* start[] = {&tensor, &size};
            CHECK(cuLaunchKernel(noiseStart, unsigned((texels + 63) / 64), 1, 1, 64, 1, 1, 0, nullptr, start, nullptr));
            for (unsigned sweep = 0; sweep < 64; ++sweep) for (unsigned colour = 0; colour < 8; ++colour) {
                void* step[] = {&tensor, &size, &sweep, &colour};
                CHECK(cuLaunchKernel(noiseSweep, (blocks + 63) / 64, 1, 1, 64, 1, 1, 0, nullptr, step, nullptr));
            }
#endif
            if (directory) { // Whole or not at all, a renderer storing it at once with another
                CHECK(cuMemcpyDtoH(ranks.data(), (CUdeviceptr)scene.noise, bytes));
                const std::string file = directory + name, part = file + "." + std::to_string(getpid());
                if (FILE* storing = std::fopen(part.c_str(), "wb")) {
                    const bool whole = std::fwrite(ranks.data(), 1, bytes, storing) == bytes;
                    if (!std::fclose(storing) && whole) std::rename(part.c_str(), file.c_str());
                    else std::remove(part.c_str());
                }
            }
        }
        // Read from here on as a layered texture: a warp's tile of pixels reads one tile of it per draw
        const CUDA_ARRAY3D_DESCRIPTOR layers{size, size, 32, CU_AD_FORMAT_UNSIGNED_INT16, 2, CUDA_ARRAY3D_LAYERED};
        CHECK(cuArray3DCreate(&noiseArray, &layers));
        CUDA_MEMCPY3D copy{.srcMemoryType = CU_MEMORYTYPE_DEVICE, .srcDevice = (CUdeviceptr)scene.noise,
            .srcPitch = size * sizeof(unsigned), .srcHeight = size, .dstMemoryType = CU_MEMORYTYPE_ARRAY,
            .dstArray = noiseArray, .WidthInBytes = size * sizeof(unsigned), .Height = size, .Depth = 32};
        CHECK(cuMemcpy3D(&copy));
        const CUDA_RESOURCE_DESC resource{.resType = CU_RESOURCE_TYPE_ARRAY, .res = {.array = {noiseArray}}};
        const CUDA_TEXTURE_DESC texture{.filterMode = CU_TR_FILTER_MODE_POINT, .flags = CU_TRSF_READ_AS_INTEGER};
        CHECK(cuTexObjectCreate(&scene.noiseTexture, &resource, &texture, nullptr));
        release((CUdeviceptr)scene.noise), scene.noise = nullptr;
    };
    bool hasManifold = false, hasMapped = false, hasBent = false, hasVeiled = false, hidesCaustics = false;
    const auto manifolded = [&](Params params, unsigned mode) {
        const bool on = mode != 0;
        for (const auto [code, has] : {std::pair(unsigned(MANIFOLD), on && hasManifold),
                {MAPPED_CASTER, on && hasMapped}, {SUNWARD, on && hasBent}, {VEILED, hasVeiled || on && hidesCaustics}})
            params.ops[code >> 6] = params.ops[code >> 6] & ~(1ull << (code & 63))
                | (unsigned long long)has << (code & 63);
        return params;
    };
    const auto imaged = [&](size_t pixels) { // What the denoiser's own pass alone writes and reads
        scene.mean = zeros<float4>(pixels), scene.flow = zeros<float2>(pixels), scene.trust = zeros<float>(pixels);
        scene.previousSeen = zeros<unsigned>(pixels);
    };
    // OptiX's denoiser made ready for a view of the size, of the memory sizes tells
    const auto readied = [&](unsigned width, unsigned height) {
        const CUdeviceptr s = allocate(sizes.stateSizeInBytes), w = allocate(sizes.withoutOverlapScratchSizeInBytes);
        state = s, scratch = w;
        if (!denoised) {
            imaged(size_t(width) * height);
            denoised = (CUdeviceptr)zeros<float4>(size_t(width) * height);
            for (CUdeviceptr& guide : guides)
                guide = (CUdeviceptr)zeros<char>(size_t(width) * height * sizes.internalGuideLayerPixelSizeInBytes);
        }
        CHECK(optixDenoiserSetup(denoiser, nullptr, width, height, state, sizes.stateSizeInBytes, scratch,
            sizes.withoutOverlapScratchSizeInBytes));
    };
#ifndef VK_VERSION_1_0
    // Of params, the ops of a request's denoising, as the steps have them: its guides, DLSS's too
    const auto guided = [](Params params, unsigned denoise) {
        params.ops[GUIDED >> 6] = params.ops[GUIDED >> 6] & ~(1ull << (GUIDED & 63))
            | (unsigned long long)(denoise != 0) << (GUIDED & 63);
        params.ops[DLSS_GUIDED >> 6] = params.ops[DLSS_GUIDED >> 6] & ~(1ull << (DLSS_GUIDED & 63))
            | (unsigned long long)(denoise == 3) << (DLSS_GUIDED & 63);
        return params;
    };
    const auto trimSpecial = [&] { // Once native takes over, drop special's regen and wave modules/pipelines
        if (!special || !native || current != native) return;
        const bool dropRegen = (special->regen || special->regenModule) && settled(special->regenModule);
        bool dropWave = false;
        for (const Tier::Wave& w : special->waves)
            if ((w.pipeline || w.module) && settled(w.module)) dropWave = true;
        if (!dropRegen && !dropWave) return;
        CHECK(cuStreamSynchronize(nullptr));
        if (dropRegen) {
            if (special->regen) CHECK(optixPipelineDestroy(std::exchange(special->regen, nullptr)));
            for (unsigned k = PASSES + 5; k < PASSES + 10; ++k)
                if (special->groups[k]) CHECK(optixProgramGroupDestroy(std::exchange(special->groups[k], nullptr)));
            for (unsigned k : {GROUP_REGEN_SMS, GROUP_REGEN_REFOUND})
                if (special->groups[k]) CHECK(optixProgramGroupDestroy(std::exchange(special->groups[k], nullptr)));
            if (special->regenApart) CHECK(optixProgramGroupDestroy(std::exchange(special->regenApart, nullptr)));
            if (special->regenModule) CHECK(optixModuleDestroy(std::exchange(special->regenModule, nullptr)));
        }
        for (Tier::Wave& w : special->waves) if ((w.pipeline || w.module) && settled(w.module)) {
            if (w.pipeline) CHECK(optixPipelineDestroy(std::exchange(w.pipeline, nullptr)));
            for (OptixProgramGroup& group : w.groups)
                if (group) CHECK(optixProgramGroupDestroy(std::exchange(group, nullptr)));
            if (w.apart) CHECK(optixProgramGroupDestroy(std::exchange(w.apart, nullptr)));
            if (w.module) CHECK(optixModuleDestroy(std::exchange(w.module, nullptr)));
            w.failed = false;
        }
    };
    const auto unnative = [&] { // The native programs dropped, their helper ended, calls counted anew
        if (helper) kill(helper, SIGKILL), waitpid(helper, nullptr, 0), helper = 0,
            std::filesystem::remove_all(helping);
        if (native && current == native) use(*special);
        if (native) {
            if (kept) retiring.push_back(kept);
            kept = std::exchange(native, nullptr);
        }
        counted = 0, chosen = sought = known = early = false;
    };
    bool waveTrails = false; // Whether the waves' state holds the paths' trails through casters, behind their states
    const auto unwave = [&] { // The waves' state let go
        for (CUdeviceptr wave : {(CUdeviceptr)scene.waveState, (CUdeviceptr)scene.waveKeys,
            (CUdeviceptr)scene.wavePerm, (CUdeviceptr)scene.waveRestir}) if (wave) release(wave);
        scene.waveState = scene.waveRestir = nullptr, scene.waveKeys = scene.wavePerm = nullptr, waveTrails = false;
    };
#endif
    const auto dropTrace = [&] { // Closures and waves let go so denoiser allocations can take their place
        bool freed = scene.closures != nullptr;
        if (scene.closures) release((CUdeviceptr)scene.closures);
        scene.closures = nullptr, closureSlots = 0;
#ifndef VK_VERSION_1_0
        freed |= scene.waveState || scene.waveKeys || scene.wavePerm || scene.waveRestir;
        unwave();
#endif
        return freed;
    };
    bool denoising = false;
    reclaim = [&] {
        if (view.settings.denoise != 1) return false;
        if (denoising) return dropTrace();
        if (!state && !scratch) return false;
        if (state) release(state);
        if (scratch) release(scratch);
        state = scratch = 0;
        return true;
    };
#ifndef VK_VERSION_1_0
    std::string remembered; // The op set this renderer added to them
    const auto remember = [&](const Params& params) { // Its op set the last scene's, for the one its edits had before
        std::vector<std::string> sets = recentSets();
        if (sets.empty()) sets.push_back(standins());
        const std::string set = std::to_string(params.ops[0]) + ' ' + std::to_string(params.ops[1]) + ' '
            + char('0' + extended(params));
        std::erase(sets, remembered);
        remembered = std::erase(sets, set) ? "" : set, sets.insert(sets.begin() + 1, set);
        if (sets.size() > SETS + 1) sets.resize(SETS + 1);
        storeSets(sets);
    };
#endif
    // The scene's module of the op set next: another's its own, one still compiling taken back, a stand-in rendering
    // as it compiles, or without one awaited; meanwhile, what else changed loads as those compile
    const auto retier = [&](const Params& next, const auto& meanwhile) {
        const bool another = !special || std::memcmp(&next, &special->params, PARAMS_SIZE);
        Tier* last = nullptr; // The last op set's stand-in: dropped once replaced
        if (another) { // Another op set
#ifndef VK_VERSION_1_0
            if (tiered) remember(next);
#endif
            if (special) retiring.push_back(special);
            const auto again = std::find_if(retiring.begin(), retiring.end(),
                [&](const Tier* tier) { return !tier->quick && tier->ptx.empty()
                    && !std::memcmp(&tier->params, &next, PARAMS_SIZE); });
            if (again != retiring.end()) special = *again, retiring.erase(again);
            else special = new Tier{.params = next}, give(begin(*special)); // Its compile, to the workers
            last = std::exchange(interim, nullptr);
            if (compiled(special->module)) beginLink(*special);
        }
        meanwhile();
        if (another) {
            std::unique_lock lock(workers.mutex); // Until its first task ran, which OptiX's cache holding it compiles
            workers.changed.wait(lock, [&] { // in some 0.02 s, else in some 2 s, beside the stand-in's
                OptixModuleCompileState state;
                CHECK(optixModuleGetCompilationState(special->module, &state));
                return state != OPTIX_MODULE_COMPILE_STATE_NOT_STARTED;
            }); // And up to CACHED_WAIT ms for it compiled, as one OptiX's cache holds is: no stand-in begun beside it
            workers.changed.wait_for(lock, std::chrono::milliseconds(CACHED_WAIT),
                [&] { return compiled(special->module); });
            lock.unlock();
            // Its module from the stand-in PTX, quicker, stands in once its own's first task ran (one OptiX's cache
            // holds is taken at once)
            // A caster of a mapped normal has none, whose caustics it would leave out: its own awaited
            if (tiered && !occludes(next) && !mapped(next) && !compiled(special->module))
                interim = new Tier{.params = next, .quick = true}, give(begin(*interim));
            if (interim && compiled(special->module)) retiring.push_back(std::exchange(interim, nullptr)); // Not needed
            if (interim) finish(*interim), linked(*interim);
#ifndef VK_VERSION_1_0
            size_t peakStacks;
            if (std::lock_guard guard(stacking); true) peakStacks = stacks;
            if (interim && peakStacks > stacks_held + freeMemory()) finish(*special); // Whose stacks may fit where its don't
#endif
            if (!interim) finish(*special);
            if (compiled(special->module)) {
                if (special->linking.valid()) special->linking.get();
                if (!special->pipeline) linked(*special);
            }
            use(compiled(special->module) ? *special : *interim);
            if (last) drop(last);
        }
    };
#ifndef VK_VERSION_1_0
    const auto stored = [&] { return (kept && kept->cached == cached) || translated(cached); };
    // The key by which a scene's native programs are found again, its steps, op set, count of lamps and this build, and
    // a view's by which its trial of waves is, with its camera and count of triangles
    const auto viewKey = [&](bool camera) {
        static const size_t build = std::hash<std::string>{}(nativeBuild());
        const auto bytes = [](const auto& value) { return std::string((const char*)&value, sizeof(value)); };
        const std::string steps = maskedSteps(loaded.ops.data(), loaded.rows); // None of the bakes
        char key[17];
        std::snprintf(key, sizeof(key), "%016zx", std::hash<std::string>{}(steps
            + std::string((const char*)roles.data(), roles.size()) + bytes(special->params.ops)
            + (camera ? bytes(scene.camera) + bytes(scene.cameraProjection) + bytes(scene.count) : "")
            + bytes(scene.lampCount) + bytes(build)
            + char('0' + 2 * (view.bidirectional != 0) + (std::getenv("FLEX_NATIVE_EXACT") != nullptr))));
        return std::string(key);
    };
    const auto called = [&] { // The calls of its programs so far
        std::vector<unsigned> calls(loaded.rows);
        CHECK(cuMemcpyDtoH(calls.data(), (CUdeviceptr)tally, calls.size() * sizeof(unsigned)));
        return calls;
    };
    const auto sampled = [&] { // Those of the samples so far
        std::vector<unsigned> calls = called();
        std::transform(calls.begin(), calls.end(), before.begin(), calls.begin(), std::minus{});
        return calls;
    };
    // The scene's native programs, chosen by their calls so far: whether they need a helper, their source in its
    // directory, their modules not cached
    const auto choose = [&] {
        programs = chooseNative(loaded.ops, called());
        const bool exact = std::getenv("FLEX_NATIVE_EXACT"), rare = extended(special->params);
        const std::string text = generateNative(loaded.ops, programs, exact, loaded.rows, roles);
        const std::string words[2] = {std::to_string(special->params.ops[0]),
            std::to_string(special->params.ops[1])}; // Of its op set, which its module binds
        char key[17]; // Its source's, of this build, its options and its op set
        std::snprintf(key, sizeof(key), "%016zx", std::hash<std::string>{}(text
            + char('0' + 4 * (view.bidirectional != 0) + 2 * exact + rare)
            + words[0] + ',' + words[1] + nativeBuild()));
        cached = cache + "/" + NATIVE_SET + key + ".ptx";
        char dir[] = "/tmp/flex-native-XXXXXX";
        if (programs.empty() || stored() || !mkdtemp(dir)) return false;
        helping = dir;
        FILE* file = std::fopen((helping + "/native.cuh").c_str(), "wb");
        std::fwrite(text.data(), 1, text.size(), file), std::fclose(file);
        return true;
    };
    const auto assist = [&](bool own) { // The helper started for them; own: also for the scene's module, or it alone
        std::string words[2] = {std::to_string(special->params.ops[0]), std::to_string(special->params.ops[1])};
        char self[] = "/proc/self/exe", mode[] = "native", options[] = {char('0' + extended(special->params)),
            char('0' + (scene.settings.restir != 0 && !view.bidirectional)), char('0' + own),
            char('0' + (special->params.ops[CAMERA_MEDIUM >> 6] >> (CAMERA_MEDIUM & 63) & 1)),
            char('0' + (view.bidirectional != 0)), 0};
            // Extended, the view's ReSTIR mode, whether a volume or world volume may hold its camera: one by one; and
            // whether it is traced bidirectionally, by a half of its own
        std::string parent = std::to_string(getpid()); // Which the helper ends with
        char* args[] = {self, mode, helping.data(), options, cached.data(), words[0].data(), words[1].data(),
            parent.data(), nullptr};
        if (posix_spawn(&helper, self, nullptr, nullptr, args, environ))
            helper = 0, std::filesystem::remove_all(helping); // None started (this build replaced), none left
    };
    // Whether the card has no room for the stacks a pipeline's launch takes past those held and for so many bytes more
    const auto lacks = [&](OptixPipeline pipeline, size_t bytes = 0) {
        {
            const std::lock_guard lock(stacking);
            if (const auto at = stacks_of.find(pipeline); at != stacks_of.end() && at->second > stacks_taken)
                bytes += at->second - stacks_taken;
        }
        return bytes > 0 && bytes > freeMemory() && (!reclaim() || bytes > freeMemory());
    };
#endif
    const auto swapNative = [&](bool asyncLink) { // The native tier once compiled: at a frame's start, or before a batch
        if (native && current == special && compiled(native->module)) { // Linked once, a kept tier already
            if (!linkReady(*native, !asyncLink)) return beginLink(*native);
#ifndef VK_VERSION_1_0
            if (!view.bidirectional && lacks(native->pipeline)) return; // The scene's module goes on, its stacks held
#endif
            use(*native);
#ifndef VK_VERSION_1_0
            trimSpecial();
#endif
        }
    };
    const auto swapSpecial = [&](bool asyncLink) { // The scene's module once compiled: at a frame's start, or a stand-in's batch's
        if (special && current != special && current != native && compiled(special->module)) {
            if (!linkReady(*special, !asyncLink)) return beginLink(*special);
            use(*special);
            if (interim) {
#ifndef VK_VERSION_1_0
                CHECK(cuStreamSynchronize(nullptr));
#endif
                drop(interim), interim = nullptr;
            }
        }
    };
    const auto ended = [&]() -> bool { // The pipe, and with it the renderer, as receive() ends it
#ifndef VK_VERSION_1_0
        // The scene's module still compiling: left to a helper that outlives the renderer, with the native programs its
        // launches would have chosen, so that the caches hold them for the next render, not a stand-in's again
        if (special && !compiled(special->module)) {
            if (counted < NATIVE_AFTER || !choose()) helping.clear(), cached = cache + "/flex-own";
            assist(true);
        // Or the native tier's waves of a ReSTIR mode the helper of its set compiled none for
        } else if (native && !helper && native->waves[scene.settings.restir != 0].module
            && !settled(native->waves[scene.settings.restir != 0].module)) helping.clear(), assist(true);
#endif
        std::_Exit(0);
    };
    for (unsigned done = 0, launched, kind; std::fread(&kind, sizeof(kind), 1, stdin) || ended(); std::fflush(stdout)) {
        // At a frame's start, every launch before it ended: the scene's module swapped in once compiled, its renders
        // a stand-in's to rounding; those of earlier op sets dropped once compiled
        swapSpecial(interactive);
#ifndef VK_VERSION_1_0
        const auto adopt = [&] { // The PTX cached, compiled as the special's module
            if (kept && kept->cached == cached) { // Kept from earlier steps: taken again, its modules as they are
                native = std::exchange(kept, nullptr);
                if (regenerating && !native->regenPtx.empty() && !native->regenModule) beginRegen(*native);
                return;
            }
            const int held = open(cached.c_str(), O_RDONLY | O_CLOEXEC);
            flock(held, LOCK_SH | LOCK_NB);
            if (const std::string ptx = read(cached); !ptx.empty()) {
                std::error_code absent; // Its use, by which boundNative keeps it
                std::filesystem::last_write_time(cached + ".modules",
                    std::filesystem::file_time_type::clock::now(), absent);
                native = new Tier{.params = special->params, .ptx = ptx, .cached = cached, .held = held};
                give(begin(*native));
                native->regenPtx = read(cached + ".regen"); // Its regenerating half
                // Its wavefront half, which a trial compiles as it wants waves
                native->wavePtx = read(cached + ".wave");
                // Its regenerating module begun beside its own, so that a regenerating view's launches regenerate as
                // the native tier takes over, not a module's compile later
                if (regenerating && !native->regenPtx.empty()) beginRegen(*native);
            } else if (held >= 0) close(held);
        };
        const auto awaitNative = [&] { // Up to NATIVE_WAIT ms, so that this frame takes the native tier
            std::unique_lock lock(workers.mutex);
            workers.changed.wait_for(lock, std::chrono::milliseconds(NATIVE_WAIT),
                [&] { return !native || (compiled(native->module) && settled(native->regenModule)); });
        };
        int status;
        // Its native modules compiled and cached by its helper, which compiles the tier's wave half on: adopted now
        if (helper && !native && translated(cached)) adopt();
        if (helper && waitpid(helper, &status, WNOHANG) == helper) {
            helper = 0, std::filesystem::remove_all(helping); // Its PTX in the cache; its directory gone,
            // however it ran
            lacking = read(cached + ".failed");
            if (WIFEXITED(status) && !WEXITSTATUS(status) && !native) adopt();
        }
        // Its helper gone with no PTX, another helper compiling the same op set: adopted as that one stores it
        if (chosen && !helper && !native && !cached.empty() && std::filesystem::exists(cached)) adopt();
        // The last render's set, once this one's calls tell what of them the interpreter ran: chosen anew where that is
        // more than covering() lets go
        if (early && counted >= NATIVE_AFTER) {
            early = false;
            std::vector<unsigned> lacked = sampled(); // Not those of the set's own that have no native form
            std::istringstream own(viewed(cache, viewKey(false) + cached.substr(cache.size()).replace(0, 1, " ")));
            for (unsigned program; own >> program;) lacked.at(program) = 0;
            if (callCost(loaded.ops, lacked) > 0.02 * spent * pixels * counted) {
                // The waves' state let go, whose room the built-in program's stacks may need
                unnative(), unwave(), keepView(cache, viewKey(false) + 'v', "none");
                CHECK(cuMemsetD32((CUdeviceptr)tally, 0, loaded.rows));
            }
        }
        if (!chosen && counted && !sought && !anew && special && current == special) { // Once: those of an earlier view
            sought = true;
            const std::string set = covering(cache, viewKey(false), loaded.ops, called());
            if (!set.empty()) cached = cache + "/" + set, known = true;
        }
        if (!chosen && (counted >= NATIVE_AFTER || known) && special && current == special) {
            chosen = true, spent = callCost(loaded.ops, sampled()) / (double(pixels) * counted);
            if (!known && choose()) lacking = read(cached + ".failed"), assist(false); // Compiled by the helper, which
            // outlives this renderer, whose failure the next one tells then
            else if (stored()) {
                adopt(); // Its modules OptiX's cache holds, loaded behind launches only between frames: awaited here
                if (!interactive) awaitNative();
            }
        }
        if (chosen && !known && !programs.empty())
            keepView(cache, viewKey(false), cached.substr(cache.size() + 1), programs), known = true;
        swapNative(interactive);
        trimSpecial();
#endif
        std::erase_if(retiring, [&](Tier* tier) {
            return compiled(tier->module) && settled(tier->regenModule) && settled(tier->waves[0].module)
                && settled(tier->waves[1].module)
                && (!tier->linking.valid() || tier->linking.wait_for(std::chrono::seconds(0)) == std::future_status::ready)
                && (drop(tier), true); });
        if (kind != REQUEST) {
            const std::vector<Op> prevSent = loaded.sent;
            const Params prevParams = special ? special->params : Params{};
            const unsigned count = scene.count;
            const bool keepPrevious = history && view.settings.denoise;
            kind == SCENE ? loadSteps(scene, loaded) : kind == UPDATE ? updateScene(context, scene, loaded, keepPrevious)
                : updateSteps(scene, loaded);
            // A light's power is told as in a renderer just started, not by the camera of the view before, as a stereo
            // eye's, where its emission reads the point in the camera
            if (kind == SCENE) scene.camera = Camera{.x = {1, 0, 0}, .y = {0, 1, 0}}, scene.cameraProjection = {};
            // Moved objects change no step: the op set as the last request left it, not as exported
            Params next = kind == UPDATE ? special->params : Params{};
            if (kind != UPDATE)
                for (const Op& op : loaded.ops)
                    if (!causticsAlone(op) || op.height) next.ops[(op.code & CODE) >> 6] |= 1ull << (op.code & 63);
            const bool sameParams = special && !std::memcmp(&next, &prevParams, PARAMS_SIZE);
#ifndef VK_VERSION_1_0
            if (kind != UPDATE && (!sameParams || !sameNative(prevSent, loaded.sent))) {
                unnative(), trial = {}; // Program shape or op set changed: drop native and count calls anew
                if (tally) release((CUdeviceptr)tally);
                scene.calls = tally = (unsigned*)allocate(loaded.rows * sizeof(unsigned));
                CHECK(cuMemsetD32((CUdeviceptr)tally, 0, loaded.rows));
            }
#endif
            stale |= kind != UPDATE && !sameParams;
            scene.closureCount = 0; // The most closures a material keeps
            for (const Op& op : std::span(loaded.ops.data(), loaded.rows))
                if ((op.code & CODE) == CLOSURES) scene.closureCount = std::max(scene.closureCount, op.height);
            retier(next, [&] {
                if (kind == SCENE) loadScene(context, scene, loaded, keepPrevious); // The rest of a scene, as those compile
                hit[1].instances = hit[2].instances = scene.instances, hit[1].segments = scene.segments;
                hit[1].points = scene.points, hit[2].lamps = scene.lamps;
                CHECK(cuMemcpyHtoD(sbt.hitgroupRecordBase, hit, sizeof(hit))); // The strands' program reads them, loaded
            });
#ifndef VK_VERSION_1_0
            if (kind != UPDATE) { // Moves that change them pipe a scene. A set of the same steps lacks the case of a
                const std::vector<unsigned char> last = std::exchange(roles, programRoles(loaded.ops, loaded.materials,
                    loaded.instances, scene.count, loaded.rows)); // program a call site asks anew: dropped, calls anew
                if (last.size() == roles.size() && !std::equal(roles.begin(), roles.end(), last.begin(),
                    [](unsigned char now, unsigned char was) { return !(now & ~was); })) {
                    unnative(), trial = {};
                    CHECK(cuMemsetD32((CUdeviceptr)tally, 0, loaded.rows));
                }
            }
#endif
            hasManifold = std::any_of(loaded.materials.begin(), loaded.materials.end(),
                [](const Material& m) { return (m.opaque & MANIFOLD_CASTER) != 0; });
            hasMapped = std::any_of(loaded.materials.begin(), loaded.materials.end(),
                [](const Material& m) { return (m.opaque & MAPPED) != 0; });
            hasBent = hasVeiled = hidesCaustics = false;
            for (const Op& op : loaded.ops)
                if ((op.code & CODE) == SUNWARD) hasBent = true, scene.sunIor = std::bit_cast<float>(op.texel);
                else if ((op.code & CODE) == VEILED) (causticsAlone(op) ? hidesCaustics : hasVeiled) = true;
            if (!scene.noiseSize) noised(512); // Its prepass, the first scene's: the default side, or a request's later
            // The piped texels in a buffer of so many: the room past them, zeroed, or none
            const auto room = [&](size_t texels) {
                const CUdeviceptr next = allocate(texels * sizeof(float4)), last = (CUdeviceptr)scene.texels;
                if (loaded.piped) CHECK(cuMemcpyDtoD(next, last, loaded.piped * sizeof(float4)));
                CHECK(cuMemsetD32(next + loaded.piped * sizeof(float4), 0, 4 * (texels - loaded.piped)));
                std::replace(loaded.arrays.begin(), loaded.arrays.end(), last, next), release(last);
                scene.texels = (float4*)next, loaded.shrunk = texels == loaded.piped;
            };
            const auto keyed = [](const Op& op) { return op.texel * 2ull | (op.height >> 29 & 1); };
            // Steps over the room let go keep the textures where no bake runs again and their readers read no other;
            // else the room comes again, each texture's texels back in it, as the bakes and textures below take it
            const bool kept = kind == STEPS && loaded.shrunk && loaded.rebakes.empty() && std::ranges::all_of(
                std::span(loaded.ops.data(), loaded.rows), [&](const Op& op) {
                    return (op.code & CODE) != BAKED || placed.contains(keyed(op)); });
            if (kind == STEPS && loaded.shrunk && !kept) {
                room(loaded.piped + loaded.baked);
                for (size_t k = 0; k < bakes.size(); ++k) {
                    CUarray level;
                    CHECK(cuMipmappedArrayGetLevel(&level, bakes[k].first, 0));
                    const auto [texel, width, height] = baked[k];
                    const CUDA_MEMCPY2D copy{.srcMemoryType = CU_MEMORYTYPE_ARRAY, .srcArray = level,
                        .dstMemoryType = CU_MEMORYTYPE_DEVICE, .dstDevice = (CUdeviceptr)(scene.texels + texel),
                        .dstPitch = width * 8, .WidthInBytes = width * 8, .Height = height};
                    CHECK(cuMemcpy2D(&copy));
                }
            }
            for (unsigned bake : std::exchange(kind == SCENE ? loaded.bakes : loaded.rebakes, {})) { // A scene's, or
                const Op& texture = loaded.ops[bake - 1]; // those new steps run again, once: numbered by its frame,
                CHECK(cuMemsetD32((CUdeviceptr)(scene.texels + texture.texel), 0, 2 * texture.width * texture.height));
                for (unsigned pass = 0, tiles = loaded.ops[bake - 2].width; pass < (tiles ? 2 : 1); ++pass) {
                    records[PASSES - 2].data = scene; // before the lights pass: 16 x 16 texels per tile, inside their
                    records[PASSES - 2].data.frame = bake | pass << 31; // triangles, then off their edges, as halves;
                    records[PASSES - 2].data.ops = (Op*)loaded.bakeOps - loaded.rows; // the bakes' steps, numbered on
                    CHECK(cuMemcpyHtoD(table + (PASSES - 2) * sizeof(Record), &records[PASSES - 2], sizeof(Record)));
                    const OptixShaderBindingTable sbt = {.raygenRecord = table + (PASSES - 2) * sizeof(Record)};
                    CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &sbt, tiles ? 16 * tiles // or,
                        : texture.width, tiles ? 16 : texture.height, 1)); // without tiles, every texel at once
                }
            }
            if (loaded.bakeOps) // Freed once baked, as nothing else reads them: those the next steps need come again
                release(loaded.bakeOps), release((CUdeviceptr)scene.bakeTexels), loaded.bakeOps = 0,
                    scene.bakeTexels = {};
            if (kind != UPDATE) { // The bakes' texels copied into textures, their readers' ops marked to read those
                for (const auto& [chain, object] : bakes) {
                    if (kept) break; // Each texture kept, as its texels
                    CHECK(cuTexObjectDestroy(object));
                    CHECK(cuMipmappedArrayDestroy(chain));
                }
                if (!kept) bakes.clear(), placed.clear(), baked.clear();
                for (Op& op : std::span(loaded.ops.data(), loaded.rows)) {
                    if ((op.code & CODE) != BAKED) continue;
                    const unsigned width = op.width, height = op.height & 0xFFFFFF;
                    const auto [at, fresh] = placed.try_emplace(keyed(op), unsigned(bakes.size()));
                    if (fresh) {
                        baked.push_back({op.texel, width, height});
                        const CUDA_ARRAY3D_DESCRIPTOR array{width, height, 0, CU_AD_FORMAT_HALF, 4, 0};
                        auto& [chain, object] = bakes.emplace_back();
                        CHECK(cuMipmappedArrayCreate(&chain, &array, 1));
                        CUarray level;
                        CHECK(cuMipmappedArrayGetLevel(&level, chain, 0));
                        const CUDA_MEMCPY2D copy{.srcMemoryType = CU_MEMORYTYPE_DEVICE,
                            .srcDevice = (CUdeviceptr)(scene.texels + op.texel), .srcPitch = width * 8,
                            .dstMemoryType = CU_MEMORYTYPE_ARRAY, .dstArray = level, .WidthInBytes = width * 8,
                            .Height = height};
                        CHECK(cuMemcpy2D(&copy));
                        const CUDA_RESOURCE_DESC resource{.resType = CU_RESOURCE_TYPE_ARRAY,
                            .res = {.array = {level}}};
                        const auto mode = op.height >> 29 & 1 ? CU_TR_ADDRESS_MODE_WRAP : CU_TR_ADDRESS_MODE_CLAMP;
                        const CUDA_TEXTURE_DESC filtering{.addressMode = {mode, mode},
                            .filterMode = CU_TR_FILTER_MODE_LINEAR, .flags = CU_TRSF_NORMALIZED_COORDINATES};
                        CHECK(cuTexObjectCreate(&object, &resource, &filtering, nullptr));
                    }
                    op.width = at->second, op.height |= 1u << 27;
                }
                std::vector<CUtexObject> objects;
                for (const auto& bake : bakes) objects.push_back(bake.second);
                if (scene.bakeTextures) release((CUdeviceptr)scene.bakeTextures);
                scene.bakeTextures = (unsigned long long*)allocate(objects.size() * sizeof(CUtexObject),
                    objects.data());
                CHECK(cuMemcpyHtoD((CUdeviceptr)scene.ops, loaded.ops.data(), loaded.rows * sizeof(Op)));
                const bool chained = std::ranges::any_of(std::span(loaded.ops).subspan(loaded.rows), [](const Op& op) {
                    return (op.code & CODE) == BAKED; }); // A bake reading another's room, which keeps it
                if (!loaded.shrunk && loaded.baked && !chained) room(loaded.piped); // Read through textures alone now
            }
#ifndef VK_VERSION_1_0
            scene.waveKeyCount = loaded.rows + 2; // Waves' keys: the programs' first rows, then a miss bucket
#endif
            if (kind == SCENE)
                lightsNeed = LIGHTS_FULL | (loaded.meshEmitters ? LIGHTS_PASS : 0);
            else if (kind == UPDATE)
                lightsNeed |= (loaded.meshEmitters ? LIGHTS_PASS | LIGHTS_FULL : 0)
                    | (std::exchange(loaded.lampsChanged, false) ? LIGHTS_LAMPS : 0);
            else if (loaded.meshEmitters)
                lightsNeed |= LIGHTS_PASS | LIGHTS_FULL;
            else if (loaded.hadMeshEmitters)
                lightsNeed |= LIGHTS_UPLOAD | LIGHTS_FULL;
            const unsigned prevCdfW = scene.cdfWidth, prevCdfH = scene.cdfHeight;
            if (kind == SCENE) scene.environmentCdf = {}, scene.cdfWidth = scene.cdfHeight = 0, scene.sunShare = 0; // Freed with its arrays
            if (kind == SCENE || !(next.ops[SKY >> 6] >> (SKY & 63) & 1)) sky = 0; // Kept while its world is as it was
            if (kind != UPDATE && scene.environmentWidth) { // The world over its grid, 64 rows a launch, and its CDF
                const unsigned width = scene.environmentWidth, height = scene.environmentHeight;
                LuminanceCDF luminance{width, height};
                std::vector<float4> texels(64 * size_t(width));
                const CUdeviceptr band = allocate(texels.size() * sizeof(float4));
                for (unsigned row = 0; row < height; row += 64) {
                    const unsigned span = std::min(64u, height - row);
                    records[PASSES - 1].data = scene, records[PASSES - 1].data.bakeTexels = (float4*)band;
                    records[PASSES - 1].data.frame = 1u << 30 | row;
                    CHECK(cuMemcpyHtoD(table + (PASSES - 1) * sizeof(Record), &records[PASSES - 1], sizeof(Record)));
                    OptixShaderBindingTable own = sbt; // As above
                    own.raygenRecord = table + (PASSES - 1) * sizeof(Record);
                    CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &own, width, span, 1));
                    CHECK(cuMemcpyDtoH(texels.data(), band, span * size_t(width) * sizeof(float4)));
                    luminance.add(texels.data(), row, span);
                }
                release(band);
                const std::vector<float2> cdf = luminance.finish();
                const LuminanceCDF::Sun sun = luminance.sun(); // z up in the scene, as FlexKernels' skyFrame turns it
                scene.sunAim = {float(-sun.x), float(sun.z), float(sun.y)}, scene.sunWidth = float(sun.width);
                // Half of a sky that is all sun; none where that degree holds under a hundredth of the light, as of an
                // overcast sky, whose brightest spot isn't worth the aim's rays
                scene.sunShare = sun.share > 0.01 ? float(sun.share / 2) : 0;
                // cells = sum of L sin over texels, each of solid angle sin (2 PI / width) (PI / height): its mean
                // over 4 PI
                sky = luminance.total() * M_PI / (2.0 * width * height);
                const CUdeviceptr next = allocate(cdf.size() * sizeof(float2), cdf.data());
                if (scene.environmentCdf) std::replace(loaded.arrays.begin(), loaded.arrays.end(),
                    (CUdeviceptr)scene.environmentCdf, next), release((CUdeviceptr)scene.environmentCdf);
                else loaded.arrays.push_back(next);
                stale |= prevCdfW != luminance.w + 1 || prevCdfH != luminance.h; // Other cells, which the
                // last frame's sky samples were not drawn from
                scene.environmentCdf = (float2*)next, scene.cdfWidth = luminance.w + 1, scene.cdfHeight = luminance.h;
            }
            view.camera = {};
            if (scene.count != count) view.width = 0;
            stale |= (kind == SCENE && !loaded.sceneSame) || std::exchange(loaded.deformed, false);
            bounded = sphered = false, scene.sphereRadius = 0; // Not told where no view asks
            continue;
        }
        receive(&request, sizeof(request), 1);
        if (const unsigned need = std::exchange(lightsNeed, 0)) {
            const bool pass = (need & LIGHTS_PASS) && loaded.meshEmitters && scene.count;
            std::vector<Material> shaded;
            if (pass) {
                shaded = loaded.materials;
                CHECK(cuMemcpyHtoD((CUdeviceptr)scene.materials, shaded.data(), shaded.size() * sizeof(Material)));
                records[PASSES - 1].data = scene, records[PASSES - 1].data.frame = 0;
                CHECK(cuMemcpyHtoD(table + (PASSES - 1) * sizeof(Record), &records[PASSES - 1], sizeof(Record)));
                OptixShaderBindingTable own = sbt; // An emission's ambient occlusion calls and traces
                own.raygenRecord = table + (PASSES - 1) * sizeof(Record);
                CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &own, scene.count, 1, 1));
                CHECK(cuMemcpyDtoH(shaded.data(), (CUdeviceptr)scene.materials, shaded.size() * sizeof(Material)));
            } else if ((need & (LIGHTS_UPLOAD | LIGHTS_PASS)) && scene.count)
                CHECK(cuMemcpyHtoD((CUdeviceptr)scene.materials, loaded.materials.data(),
                    loaded.materials.size() * sizeof(Material)));
            unsigned long long* trails = scene.trails;
            const auto lit = emitters; // The slots emitting before
            LightNode* const lights = loadLights(loaded.vertices, loaded.instances, pass ? shaded : loaded.materials,
                loaded.lamps, trails, emitters, loaded.meshEmitters, (need & LIGHTS_FULL) != 0);
            std::replace(loaded.arrays.begin(), loaded.arrays.end(), (CUdeviceptr)scene.lights, (CUdeviceptr)lights);
            release((CUdeviceptr)scene.lights);
            if (trails != scene.trails) {
                std::replace(loaded.arrays.begin(), loaded.arrays.end(), (CUdeviceptr)scene.trails, (CUdeviceptr)trails);
                release((CUdeviceptr)scene.trails);
            }
            scene.lights = lights, scene.trails = trails;
            stale |= !std::ranges::equal(lit, emitters, {}, &std::pair<unsigned, float>::first,
                &std::pair<unsigned, float>::first);
        }
        interactive = request.persist == 0 && request.distance >= 0 && request.launches <= 4;
        // Whether its reservoirs run on from sample to sample, over an animation's frames
        const bool persist = request.persist == 1 && request.view.settings.restir;
#ifdef DLSS
        if (!ngx && request.view.settings.denoise == 3) // Undenoised at its traced size, as the answer tells
            request.view.settings.denoise = 0, request.view.outputWidth = request.view.width,
            request.view.outputHeight = request.view.height;
#endif
        {
            Params next = manifolded(special->params, request.view.settings.manifold);
#ifndef VK_VERSION_1_0
            next = guided(next, request.view.settings.denoise);
#endif
            for (const auto [op, on] : {std::pair{FILM, request.view.film != 0}, {PASSED, request.view.passes != 0}})
                next.ops[op >> 6] = next.ops[op >> 6] & ~(1ull << (op & 63)) | (unsigned long long)on << (op & 63);
            if (std::memcmp(&next, &special->params, PARAMS_SIZE)) {
#ifndef VK_VERSION_1_0
                unnative();
#endif
                retier(next, [] {});
            }
#ifndef VK_VERSION_1_0
            if (!view.bidirectional != !request.view.bidirectional) unnative(); // Each way's programs its own
#endif
        }
        if (request.view.settings.noise != scene.noiseSize) noised(request.view.settings.noise); // A size changed
        // Fewer samples than the view has done, as a kept engine's later render asks, against the limit the view runs
        // to (a reused one's its reuse samples, which may pass the samples): the view anew, not persisted
        const bool fewer = done > (reused ? request.reuse : request.samples);
        const bool parts = special->params.ops[DISPERSION >> 6] >> (DISPERSION & 63) & 1;
        if (fewer || parts != parted || std::memcmp(&view, &request.view, sizeof(View))) {
            // A later moment of the shutter (persist 2), the scene or camera moved since: the view anew, its reservoirs
            // empty, but its sums, guides, samples and random numbers run on, so that they average over the moments
            const unsigned past = request.persist == 2 && !fewer && parts == parted ? done : 0, drawn = scene.frame;
            if (!past) begun();
#ifndef VK_VERSION_1_0
            else if (whole) fold();
#else
            else if (!whole.empty()) fold();
#endif
            swapped();
            if (past && parted) { // The moments so far as one light: the next one's partings are a mean of its own
                std::vector<float4> light(pixels);
                CHECK(cuMemcpyDtoH(light.data(), (CUdeviceptr)scene.accumulation, pixels * sizeof(float4)));
                join(light.data());
                CHECK(cuMemcpyHtoD((CUdeviceptr)scene.accumulation, light.data(), pixels * sizeof(float4)));
                CHECK(cuMemsetD32((CUdeviceptr)(scene.accumulation + planes * pixels), 0, 4 * pixels));
            }
            swapped();
            const auto kept = [&] { return std::array{(CUdeviceptr)scene.accumulation, view.settings.denoise ?
                (CUdeviceptr)scene.albedo : 0, view.settings.denoise ? (CUdeviceptr)scene.normal : 0}; };
            std::vector<CUdeviceptr> held;
            if (past) for (const CUdeviceptr array : kept()) held.push_back(array ? copy(array) : 0);
            const Camera &last = anchorCamera, &next = request.view.camera;
            reused = !fewer && !stale && length(next.origin - last.origin) <= request.distance
                && dot(next.z, last.z) >= request.cosine * length(next.z) * length(last.z)
                && !std::memcmp(&next.lens, &last.lens, sizeof(Lens))
                && !std::memcmp(&request.view.projection, &anchorProjection, sizeof(Projection));
            if (!reused || parts != parted || std::memcmp(&view, &request.view, offsetof(View, camera))) {
                reused = false, parted = parts;
                for (void* array : {(void*)scene.accumulation, (void*)scene.previousHead, (void*)scene.initialHead,
                    (void*)scene.temporalHead, (void*)scene.shifts, (void*)scene.queue, (void*)anchor})
                    if (array) release((CUdeviceptr)array);
                cuMemHostUnregister(sums); // The first view's not registered yet: refused
                CHECK(munmap(sums, planes * shown * sizeof(float4)));
                pixels = request.view.width * request.view.height;
                shown = request.view.outputWidth * request.view.outputHeight;
                reservoirs = request.view.settings.restir ? pixels : 1;
                loadView(scene, pixels, reservoirs, summed(request.view) // And on a transparent film the pixel each
                    + request.view.film * pixels); // thread of a regenerating launch walks
                planes = 1 + (request.view.passes != 0);
                CHECK(ftruncate(shared, planes * shown * sizeof(float4)));
                sums = (float4*)mmap(nullptr, planes * shown * sizeof(float4), PROT_WRITE, MAP_SHARED, shared, 0);
                CHECK(sums == MAP_FAILED);
                cuMemHostRegister(sums, planes * shown * sizeof(float4), 0); // Pinned, copied to at the bus's speed,
                // else as before
                anchor = 0; // Until a view that another may follow ends
                anchorCamera = request.view.camera, anchorProjection = request.view.projection;
                if (!request.view.settings.restir) { // Without ReSTIR no anchor's scene, as before the first view
                    for (CUdeviceptr array : {(CUdeviceptr)scene.anchorVertices, (CUdeviceptr)scene.anchorNormals,
                        (CUdeviceptr)scene.anchorLights, (CUdeviceptr)scene.anchorTrails, anchorTop,
                        (CUdeviceptr)anchorInstances, (CUdeviceptr)anchorGenerated, (CUdeviceptr)anchorObjects,
                        (CUdeviceptr)anchorMaterials, (CUdeviceptr)anchorOps, (CUdeviceptr)anchorTexels,
                        (CUdeviceptr)anchorLamps, (CUdeviceptr)anchorCells}) release(array);
                    if (anchorEnvCdf) release((CUdeviceptr)anchorEnvCdf), anchorEnvCdf = nullptr;
                    for (auto& [first, mesh] : std::exchange(anchorMeshes, {}))
                        release(mesh.temp), release(mesh.output);
                    scene.anchorVertices = (float3*)allocate(0), scene.anchorNormals = (float3*)allocate(0);
                    scene.anchorLights = (LightNode*)allocate(0), scene.anchorTrails = (unsigned long long*)allocate(0);
                    anchorTop = allocate(0), scene.anchorHandle = 0, anchorInstances = (Instance*)allocate(0);
                    anchorGenerated = (float3*)allocate(0), anchorObjects = (float3*)allocate(0);
                    anchorMaterials = (Material*)allocate(0), anchorOps = (Op*)allocate(0);
                    anchorTexels = (float4*)allocate(0), anchorLamps = (float4*)allocate(0);
                    anchorCells = (float*)allocate(0), anchorCdfWidth = anchorCdfHeight = 0;
                }
                if (view.settings.denoise) for (CUdeviceptr array : {state, scratch, denoised, guides[0], guides[1],
                    (CUdeviceptr)scene.mean, (CUdeviceptr)scene.flow, (CUdeviceptr)scene.trust,
                    (CUdeviceptr)scene.seen, (CUdeviceptr)scene.previousSeen, (CUdeviceptr)scene.albedo,
                    (CUdeviceptr)scene.normal, (CUdeviceptr)scene.specular, (CUdeviceptr)scene.depth,
                    (CUdeviceptr)scene.specularFlow, (CUdeviceptr)scene.deferred, (CUdeviceptr)scene.mirrors})
                    if (array) release(array);
                if (!request.view.settings.denoise && scene.previousVertices != scene.vertices)
                    release((CUdeviceptr)scene.previousVertices), scene.previousVertices = scene.vertices;
#ifdef DLSS
                if (view.settings.denoise == 3) dlssDestroy(upscaler), release(upscaled);
#endif
                if (request.view.settings.denoise) {
                    const unsigned width = request.view.width, height = request.view.height;
                    CHECK(optixDenoiserComputeMemoryResources(denoiser, width, height, &sizes));
                    state = scratch = denoised = guides[0] = guides[1] = 0;
                    scene.mean = nullptr, scene.flow = nullptr, scene.trust = nullptr, scene.previousSeen = nullptr;
                    // OptiX's denoiser's, DLSS's none; a denoise-1 view's (still, animation, motion blur), denoised
                    // once its samples are done, as they end (readied)
                    if (request.view.settings.denoise == 2) readied(width, height);
                    if (request.view.settings.denoise == 3) imaged(pixels);
                    scene.albedo = zeros<float4>(pixels), scene.normal = zeros<float4>(pixels);
                    const size_t upscaling = request.view.settings.denoise == 3 ? pixels : 0; // DLSS's alone
                    scene.specular = zeros<float4>(upscaling), scene.depth = zeros<float>(upscaling);
                    scene.specularFlow = zeros<float2>(upscaling), scene.mirrors = zeros<float4>(2 * upscaling);
                    scene.deferred = zeros<float4>(pixels);
#ifdef DLSS
                    const View& set = request.view;
                    if (set.settings.denoise == 3) upscaler = dlssCreate(width, height, set.outputWidth,
                        set.outputHeight, set.upscale), upscaled = (CUdeviceptr)zeros<float4>(shown);
#endif
                    scene.seen = zeros<unsigned>(pixels);
                }
            } else {
                loadKept(scene, reservoirs);
                if (anchor) CHECK(cuMemcpyDtoD((CUdeviceptr)scene.previousHead, anchor,
                    reservoirs * (RESERVOIR_BYTES + sizeof(float))));
                else CHECK(cuMemsetD8((CUdeviceptr)scene.previousHead, 0,
                    reservoirs * (RESERVOIR_BYTES + sizeof(float))));
                scene.previousCamera = anchorCamera, scene.previousCameraProjection = anchorProjection;
                scene.previousJitter = anchorJitter;
            }
            view = request.view;
            if (scene.lensed) release((CUdeviceptr)scene.lensed); // A custom camera's throughput per pixel, none for
            // other cameras
            scene.lensed = view.projection.type == CUSTOM_CAMERA ? zeros<float3>(pixels) : nullptr;
            // Path regeneration where each path adds its own colour alone: without ReSTIR, at one path per pixel, not
            // DLSS, not through a custom camera, on OptiX
            if (scene.regenerated) release((CUdeviceptr)scene.regenerated);
#ifndef VK_VERSION_1_0
            for (CUdeviceptr array : {(CUdeviceptr)scene.regenAlbedo, (CUdeviceptr)scene.regenNormal})
                if (array) release(array);
            scene.regenAlbedo = scene.regenNormal = nullptr;
            waveEligible = view.settings.paths == 1 && view.settings.denoise < 3 && !scene.lensed
                && !view.bidirectional; // Bidirectional views by their own module alone
            regenerating = waveEligible && !view.settings.restir;
            unwave(); // By a wave sample
#endif
            scene.regenerated = nullptr; // Allocated once a launch of the view regenerates
            history = history && reused;
            done = scene.sample = regenerated = waved = temporals = 0, unfit = false;
            if (!(persist && reused)) scene.frame = 0; // Random numbers repeat per view, run on where they persist
            scene.camera = view.camera, scene.cameraProjection = view.projection;
            scene.settings = view.settings, scene.box = view.box;
            CHECK(cuMemsetD32((CUdeviceptr)scene.accumulation, 0, summed(view)));
            if (view.settings.denoise) for (CUdeviceptr guide : {(CUdeviceptr)scene.albedo, (CUdeviceptr)scene.normal})
                CHECK(cuMemsetD32(guide, 0, 4 * pixels));
            if (past) done = past, scene.frame = drawn;
            for (unsigned k = 0; k < held.size(); ++k) if (held[k]) {
                CHECK(cuMemcpyDtoD(kept()[k], held[k], k ? pixels * sizeof(float4) : summed(view) * sizeof(float)));
                release(held[k]);
            }
        }
        // A ReSTIR frame per sample: its passes in order over the pixels times their depth, none of depth 0, then its
        // camera is the one the next frame reprojects from. Without ReSTIR only the initial pass runs, the duplication
        // map only for decorrelation. Each round's queued shifts launch once per job the queue can hold, two a pixel in
        // the temporal round, three in the spatial, in groups of 64 a bin each, those past their bin's jobs returning;
        // each round's count starts from an empty queue
        const unsigned restir = scene.settings.restir;
        const unsigned depths[PASSES] = {1, restir, restir, restir, restir, restir, restir, restir, restir,
            restir * scene.settings.decorrelation, 0};
        const unsigned jobs[] = {(2 * pixels + 63) / 64 * 64 + 64 * 40, (3 * pixels + 63) / 64 * 64 + 64 * 40};
        scene.width = view.width, scene.height = view.height;
        // The closure slots of the largest launch's threads, each its scene's most closures: a pixel's thread, the
        // regenerating launch's too (width x height x 1), and the queued shifts', which take no more at once: three a
        // pixel would hold slots for all, gigabytes of them
#ifdef VK_VERSION_1_0
        const size_t shifting = jobs[1];
#else
        const size_t shifting = std::max<size_t>(pixels / 64, 1) * 64;
#endif
        // A bidirectional launch's light paths' vertices in a second slot each, for the pixels of the tiles that have them
        size_t lights = view.bidirectional ? pixels : 0;
#ifndef VK_VERSION_1_0
        if (lights && view.settings.paths == 1) {
            const unsigned tiles = (view.width + 7) / 8 * ((view.height + 7) / 8), asked = view.bidirectional >> 2;
            lights = size_t(asked ? std::min((asked + 63) / 64, tiles) : tiles) * 64;
        }
#endif
        const size_t threads = std::max(pixels * *std::max_element(depths, depths + PASSES),
            shifting * size_t(restir != 0)) + lights;
        const unsigned samples = reused ? request.reuse : request.samples;
        const auto tracing = [&] { return done < samples || (persist && !reused && scene.sample - done < WARMUP); };
        // Skip growing or reallocating closures on a denoise-1 request that has no samples left to trace
        if (scene.closureCount && threads * scene.closureCount > closureSlots
            && (view.settings.denoise != 1 || tracing())) {
            if (scene.closures) release((CUdeviceptr)scene.closures);
            closureSlots = threads * scene.closureCount;
            scene.closures = (ClosureSlot*)allocate(closureSlots * sizeof(ClosureSlot));
        }
        scene.anchor = (Scene*)(table + offsetof(Record, data));
#ifdef DLSS
        if (view.settings.denoise == 3) { // A DLSS frame of each request: its samples alone, at its offset
            running = 0;
            CHECK(cuMemsetD32((CUdeviceptr)scene.accumulation, 0, 4 * pixels));
            if (parted) CHECK(cuMemsetD32((CUdeviceptr)(scene.accumulation + planes * pixels), 0, 4 * pixels));
            for (CUdeviceptr guide : {(CUdeviceptr)scene.albedo, (CUdeviceptr)scene.normal,
                (CUdeviceptr)scene.specular}) CHECK(cuMemsetD32(guide, 0, 4 * pixels));
            CHECK(cuMemsetD32((CUdeviceptr)scene.depth, 0, pixels));
            CHECK(cuMemsetD32((CUdeviceptr)scene.specularFlow, 0, 2 * pixels));
            scene.jitter = dlssJitter(scene.frame / DLSS_SAMPLES % 256 + 1); // Halton's first 256, as of 1024 samples
        }
#endif
#ifndef VK_VERSION_1_0
        // A view rendered last in its scene takes the set it ended on from its first launch on, whose built-in program
        // would hold its own stacks to the end, 7.7 GB more in a reef
        if (!counted) before = called();
        if (!counted && !chosen && !anew && !interactive && current == special) {
            std::istringstream last(viewed(cache, viewKey(false) + 'v'));
            std::string key, set;
            if (last >> key >> set >> spent && key == viewKey(true) && translated(cache + "/" + set)) {
                cached = cache + "/" + set, chosen = sought = known = early = true, adopt(), awaitNative();
                swapNative(false);
                if (current != native) unnative(); // Not loaded in time: taken as another view's, by calls
            }
        }
#endif
        scene.calls = chosen && !early ? nullptr : tally;
        // Samples launched: regenerating, up to REGENERATED a launch, each a frame
        launched = 0;
        bool warm = false; // Whether this frame fills the reservoirs, counting as none of the samples
        CUdeviceptr held = 0; // The view's sums, which its warm-up's frames leave as they were
        for (unsigned batch = 1; launched < request.launches && tracing(); launched += !warm * batch, done += !warm * batch, scene.sample += batch,
            scene.frame += batch) {
            batch = 1;
            warm = done == samples; // Past the samples, each reusing the last: the samples' own stay independent
            if (warm && !held) held = copy((CUdeviceptr)scene.accumulation);
            [[maybe_unused]] bool waving = false; // This sample's paths in waves, of the tier's wave module
            swapSpecial(interactive), swapNative(interactive); // The faster module once compiled, before each batch too
#ifndef VK_VERSION_1_0
            // Regenerating once the tier's regenerating module compiled, begun at the view's first launch on the tier
            // Not on a stand-in, nor on a native tier without its own regenerating half (adopted before
            // that half was stored): its regenerated samples would run another tier's code than its others
            // Nor on one of a caster's mapped normal, launched by tiles
            if (regenerating && !mapped(current->params)
                && (current == special || (current == native && !native->regenPtx.empty()))
                && !current->regenModule) beginRegen(*current);
            // Its wave module begun beside it, so the switch finds waves compiled when it first asks for them; the
            // native tier's as soon as it is adopted, still compiling, so that its waves are compiled as it takes over,
            // a ReSTIR view's too, which waves without regenerating
            if (!waveOff && (waveDepth >= 0 || (!interactive && (trial.warm || samples - done >= 12)))) {
                if (regenerating && current == special) beginWave(*special, restir);
                if (waveEligible && native && !native->wavePtx.empty() && !helper) beginWave(*native, restir);
            }
            // Waves where the view regenerates, forced (FLEX_WAVE=N) or as the switch chose (unset), once the tier's
            // wave module compiled: begun when forced, or when the switch asks, on a tier final for now, special or
            // native; the view regenerating meanwhile. The switch's trial: waves, regenerating launches, waves,
            // regenerating launches, each sample timed, then the faster. Where light parts past dispersive glass, every fourth
            // sample walks a part more, so each way is timed over all four
            const unsigned steps = parted ? 8 : 4, least = parted && !restir ? 24 : 12;
            const bool compiledRegen = regenerating && current->regenModule && compiled(current->regenModule);
            const bool canWave = compiledRegen || (waveEligible && restir && (current == special || (current == native && !native->wavePtx.empty())));
            const bool ready = waveAuto && !interactive && canWave && (current == special || current == native) && (trial.warm
                || samples - done >= least); // Asked only with the samples for it: a wave, half the steps each, four at a time
            if (ready && (trial.tier != current || trial.width != view.width || trial.height != view.height || trial.restir != restir))
                trial = {current, view.width, view.height, restir}, unfit = false;
            // A short render of a view whose trial a render of it before ended on this set: its choice, no trial again
            const auto trialled = [&] { return viewKey(true) + (restir ? "r" : "-") + std::to_string(view.width) + "x"
                + std::to_string(view.height) + '.'; }; // Ended, as 128 begins 1280
            if (ready && !trial.step && !trial.warm && !anew && current == native && samples <= 128)
                if (const std::string waves = viewed(cache, trialled()); !waves.empty()) {
                    trial.step = steps, trial.warm = true, trial.waves = waves == "waves";
                    if (!trial.waves) unwave(); // Begun by the tier before it
                }
            // Not a native tier's while its helper compiles that wave module: begun as the helper ends, from the cache
            if (canWave && (waveDepth >= 0 || ready) && !(helper && current == native)) beginWave(*current, restir);
            const bool waveable = canWave && (waveDepth >= 0 || ready) && (done || !view.passes) // Not the sample that
                && waveReady(*current, restir); // tells the Depth pass, the initial pass's alone
            bool timing = waveable && ready && trial.step < steps;
            waving = waveable && (waveDepth >= 0 || (ready && trial.step == steps && trial.waves));
            if (timing) waving = parted ? TRIAL_PARTED >> trial.step & 1 : trial.step % 2 == 0;
            // Beside each path's state its trail through casters, of scenes with any
            const bool trails = current->params.ops[MANIFOLD >> 6] >> (MANIFOLD & 63) & 1;
            if (waving && trails && scene.waveState && !waveTrails) unwave();
            const size_t stateBytes = WAVE_STATE_BYTES + (trails ? WAVE_TRAIL_BYTES : 0);
            size_t waveStacks = 0;
            if (waving) {
                const std::lock_guard lock(stacking);
                if (const auto at = stacks_of.find(current->waves[restir].pipeline); at != stacks_of.end())
                    waveStacks = at->second;
            }
            const size_t stackDelta = waveStacks > stacks_taken ? waveStacks - stacks_taken : 0;
            size_t free = 0; // The waves' state and stack delta (FLEX_WAVE_FREE: a test's cap in MiB),
            const bool fresh = !scene.waveState || (restir && !scene.waveRestir) || stackDelta > 0;
            if (waving && fresh && !unfit) free = freeMemory();
            if (const char* cap = std::getenv("FLEX_WAVE_FREE")) free = std::min(free, size_t(std::atoll(cap)) << 20);
            const size_t need = pixels * ((scene.waveState ? 0 : stateBytes + 2 * sizeof(unsigned))
                + (restir && !scene.waveRestir ? WAVE_RESTIR_BYTES : 0)) + stackDelta + (size_t(256) << 20);
            if (waving && fresh && !unfit && (free < need || (waveAuto && stackDelta > WAVE_STACK_DELTA_MAX
                && memory_used + stacks_taken + need > WAVE_MEMORY)))
                unfit = true;
            if (unfit) waving = timing = false;
            if (waving && stackDelta > 0) {
                const std::lock_guard lock(stacking);
                stacks = std::max(stacks, waveStacks);
            }
            if (compiledRegen && !waving && (done || !view.passes)) batch = std::min({REGENERATED
                - (parted ? scene.sample % REGENERATED : 0), request.launches - launched, samples - done}); // Whole turns
            // One a launch, as a view's first, where the card has no room for what they store beside the sums
            if (batch > 1 && !current->regen) regenLinked(*current);
            if (batch > 1 && lacks(current->regen, scene.regenerated ? 0 : sizeof(float4) * pixels
                * ((1 + parted) * REGENERATED + parted + 2 * (view.settings.denoise != 0)))) batch = 1;
            timing = timing && (waving || batch > 1 || restir); // A regenerating arm timed only where it regenerates: the
            // viewport's single launches and a render's last samples run, their trial step waiting
            if (timing && waving && !trial.warm) timing = false, trial.warm = true; // The waves' first, untimed
            if (timing && parted && batch == 1) { // Nor a sample of a kind this way took already
                const unsigned kind = 1u << (scene.sample % 4 + 4 * waving);
                timing = !(trial.seen & kind), trial.seen |= kind;
            } else if (timing && parted) timing = batch == REGENERATED; // Regenerating, four at a time, all kinds at once
            if (waving && !scene.waveState) scene.waveState = (unsigned char*)allocate(pixels * stateBytes),
                waveTrails = trails,
                scene.waveKeys = (unsigned*)allocate(pixels * sizeof(unsigned)),
                scene.wavePerm = (unsigned*)allocate(pixels * sizeof(unsigned));
            if (waving && restir && !scene.waveRestir)
                scene.waveRestir = (unsigned char*)allocate(pixels * WAVE_RESTIR_BYTES);
            waved += waving && !warm;
            if (timing) CHECK(cuEventRecord(trialFrom, nullptr));
#endif
            scene.items = batch > 1 ? batch * unsigned(pixels) : 0;
            if (scene.sample % REGENERATED == 0) scene.turn = std::min(REGENERATED, std::max(samples - done, 1u))
                / float(REGENERATED);
            regenerated += batch > 1 ? batch : 0;
            if (scene.items && !scene.regenerated) {
                scene.regenerated = zeros<float4>((1 + parted) * REGENERATED * pixels + (parted ? (pixels + 3) / 4 : 0));
#ifndef VK_VERSION_1_0
                const float4* partings = parted ? scene.accumulation + planes * pixels : nullptr;
                CHECK(cuMemcpyHtoD(gatherPartings, &partings, sizeof(partings)));
#endif
            }
#ifndef VK_VERSION_1_0
            if (scene.items && view.settings.denoise && !scene.regenAlbedo)
                scene.regenAlbedo = zeros<float4>(pixels), scene.regenNormal = zeros<float4>(pixels);
            if (scene.items)
                CHECK(optixSbtRecordPackHeader(current->groups[PASSES + 5], &records[RECORD_REGEN_WALK]));
            if (scene.items && current->groups[GROUP_REGEN_SMS])
                CHECK(optixSbtRecordPackHeader(current->groups[GROUP_REGEN_SMS], &records[RECORD_REGEN_SMS]));
            if (scene.items && current->groups[GROUP_REGEN_REFOUND])
                CHECK(optixSbtRecordPackHeader(current->groups[GROUP_REGEN_REFOUND], &records[RECORD_REGEN_REFOUND]));
            if (scene.items && current->regenApart)
                CHECK(optixSbtRecordPackHeader(current->regenApart, &records[RECORD_REGEN_APART]));
            if (scene.items)
                CHECK(optixSbtRecordPackHeader(current->groups[PASSES + 6], &records[RECORD_REGEN_RAYGEN]));
#endif
            // Temporal reuse on the first sample of a view reusing the last one's, and on every sample of a persisting
            // view with reservoirs of its own; a still's samples, one image, would only replay, so their spatial round
            // reads the initial reservoirs as its temporal ones, the records' pointer naming them
            const bool reproject = scene.sample == 0 && reused;
            const bool temporal = reproject || (persist && (reused || warm));
            temporals += temporal && restir && !warm; // Where its pass launches
            // The box about the scene and the sphere about that, by whose size shadow rays end short of a flat lamp
            if (!bounded && (view.bidirectional || flat(loaded.lamps))) {
                const auto [middle, extent] = flat(loaded.lamps) ? loaded.box : boundingBox(loaded);
                scene.sphereCenter = middle, scene.boxExtent = extent, bounded = true;
                scene.sphereRadius = std::sqrt(extent.x * extent.x + extent.y * extent.y + extent.z * extent.z);
            }
            if (view.bidirectional && !sphered) { // The light paths' starts by the
                // power each sends into it: the sky's PI L A, A the box's area seen on average, a quarter of its
                // surface, the sun's E A, A its area seen from the sun, at irradiance E = power / (4 PI d^2) (its
                // sphere's at distance d), the tree's emitters' phi; the sun the brightest lamp of a radius of 1e4 or
                // more, a sphere far off
                sphered = true;
                unsigned sun = NONE;
                for (unsigned k = 0; 4 * k < loaded.lamps.size(); ++k) if (loaded.lamps[4 * k].w >= 1e4f && (sun == NONE
                    || loaded.lamps[4 * k + 2].w > loaded.lamps[4 * sun + 2].w)) sun = k;
                // Of a world's fog, which goes on far past the sphere, none from the world: paths alone meet its light
                const bool fogged = std::any_of(loaded.ops.begin(), loaded.ops.end(), [](const Op& op) {
                    return (op.code & CODE) == WORLD; });
                const float3 extent = scene.boxExtent;
                const double x = 4. * extent.y * extent.z, y = 4. * extent.z * extent.x, z = 4. * extent.x * extent.y;
                const double fromSky = !fogged && scene.environmentCdf ? (x + y + z) / 2 * M_PI * sky : 0;
                double fromSun = 0;
                if (!fogged && sun != NONE) {
                    const float4 center = loaded.lamps[4 * sun];
                    const double d2 = center.x * center.x + center.y * center.y + center.z * center.z;
                    fromSun = (x * std::abs(center.x) + y * std::abs(center.y) + z * std::abs(center.z)) / std::sqrt(d2)
                        * loaded.lamps[4 * sun + 2].w / (4 * M_PI * d2);
                }
                // The emitters' CDF by power, a flat lamp's times the share of its half-sphere's cosines within its spread,
                // where all its paths start: as many as would of a whole half-sphere's, but no fewer than of 1 / 64, about
                // 14 degrees, as a few paths alone would leave a narrower one's light noisy. Each slot's share of it, and
                // the total, in double
                const auto spread = [&](unsigned slot) {
                    const unsigned k = slot - scene.count - 1;
                    return slot > scene.count && loaded.lamps[4 * k].w <= 0
                        ? std::max(double(loaded.lamps[4 * k + 3].w), 1. / 64) : 1.;
                };
                double phis = fromSky + fromSun, fromTree = 0;
                for (const auto& [slot, phi] : emitters) phis += phi, fromTree += phi * spread(slot);
                std::vector<float> cdf(emitters.size()), shares(scene.count + 1 + scene.lampCount);
                std::vector<unsigned> slots(emitters.size());
                double sum = 0;
                for (size_t k = 0; k < emitters.size(); ++k)
                    sum += emitters[k].second * spread(emitters[k].first),
                    cdf[k] = k + 1 < cdf.size() ? float(sum / fromTree) : 1,
                    slots[k] = emitters[k].first, shares[emitters[k].first] = cdf[k] - (k ? cdf[k - 1] : 0); // As
                    // picked: by the CDF's floats
                for (CUdeviceptr array : {(CUdeviceptr)scene.pickCdf, (CUdeviceptr)scene.pickSlots,
                    (CUdeviceptr)scene.slotShares}) if (array) release(array);
                scene.pickCdf = upload(cdf), scene.pickSlots = upload(slots), scene.slotShares = upload(shares);
                scene.pickCount = emitters.size();
                const double total = fromSky + fromSun + fromTree;
                carried = phis > 0 ? total / phis : 1;
                const float sky = total > 0 ? fromSky / total : 0, sunny = total > 0 ? fromSun / total : 0;
                const unsigned starts[] = {sun, std::bit_cast<unsigned>(sky), std::bit_cast<unsigned>(sunny), 0};
                std::copy(starts, starts + 3, scene.starts);
            }
            // Whether the scene has volumes and, past it, the light paths per sample asked, and their bounces, as the
            // view has them
            if (view.bidirectional) scene.starts[3] = view.bidirectional >> 1, scene.lightBounces = view.lightBounces;
            // Fewer bundles of 64 where narrow lamps' paths all start within their spread, by the CDF's total
            if (view.bidirectional && carried < 1) {
                const unsigned tiles = (view.width + 7) / 8 * ((view.height + 7) / 8), asked = scene.starts[3] >> 1;
                const unsigned bundles = asked ? std::min((asked + 63) / 64, tiles) : tiles;
                scene.starts[3] = scene.starts[3] & 1 | std::max(1l, std::lround(bundles * carried)) * 64 << 1;
            }
            // The reservoirs it ends with kept for the next sample's temporal reuse, and after the last for the anchor, which
            // a still has none of
            const bool kept = temporal || (done + 1 == samples && request.persist != 3);
            if (kept) loadKept(scene, reservoirs);
            if (temporal) loadTemporal(scene, reservoirs);
            Scene framed = scene;
            if (temporal) framed.temporal = scene.temporal, framed.temporalHead = scene.temporalHead,
                framed.temporalBounces = scene.temporalBounces;
            else framed.temporal = scene.initial, framed.temporalHead = scene.initialHead,
                framed.temporalBounces = scene.initialBounces;
            if (!kept) framed.previousHead = nullptr;
            // A render's Depth its first sample's, of its initial pass alone, which launches it alone, a thread a pixel
            framed.threshold = -1;
            const float telling = view.passes && !done ? std::bit_cast<float>(view.passes - 1) : -1;
            for (Record& record : records) record.data = framed;
            Scene& anchored = records[0].data;
            anchored.handle = scene.anchorHandle, anchored.vertices = scene.anchorVertices;
            anchored.normals = scene.anchorNormals, anchored.generated = anchorGenerated, anchored.objects = anchorObjects;
            anchored.lights = scene.anchorLights, anchored.trails = scene.anchorTrails, anchored.instances = anchorInstances;
            anchored.materials = anchorMaterials, anchored.ops = anchorOps, anchored.texels = anchorTexels;
            anchored.lamps = anchorLamps, anchored.cells = anchorCells;
            anchored.environmentCdf = anchorEnvCdf, anchored.cdfWidth = anchorCdfWidth, anchored.cdfHeight = anchorCdfHeight;
            anchored.sunAim = anchorSunAim, anchored.sunWidth = anchorSunWidth, anchored.sunShare = anchorSunShare;
            anchored.sunIor = anchorSunIor, anchored.settings.medium = anchorMedium, anchored.settings.alone = anchorAlone;
            walk[0].data = walk[1].data = walk[3].data = records[RECORD_REGEN_WALK].data
                = records[RECORD_REGEN_SMS].data = records[RECORD_REGEN_RAYGEN].data = framed, walk[2].data = anchored;
#ifndef VK_VERSION_1_0
            ++walk[2].data.apart, records[RECORD_TIER_APART + 1].data = walk[2].data;
#endif
            // The initial pass's own paths, its raygen's, its walk's and their SMS callable's, sum the denoiser's
            // guides, but a warm-up's, whose colours are dropped too
            records[PASS_INITIAL + 1].data.guiding = walk[0].data.guiding = walk[3].data.guiding
                = records[RECORD_REGEN_WALK].data.guiding = records[RECORD_REGEN_SMS].data.guiding
                = records[RECORD_REGEN_RAYGEN].data.guiding = view.settings.denoise != 0 && !warm;
            records[PASS_INITIAL + 1].data.threshold = walk[0].data.threshold = walk[3].data.threshold
                = records[RECORD_REGEN_RAYGEN].data.threshold = telling;
            const bool bidirectional = view.bidirectional && bidirectionalModule(*current);
            if (bidirectional) { // Its module's raygen on the scene of the frame
                records[RECORD_BIDIRECTIONAL].data = framed;
                // Its camera paths sum the guides
                records[RECORD_BIDIRECTIONAL].data.guiding = view.settings.denoise != 0;
                records[RECORD_BIDIRECTIONAL].data.threshold = telling;
                CHECK(optixSbtRecordPackHeader(current->bdpt.groups[0], &records[RECORD_BIDIRECTIONAL]));
            }
            CHECK(cuMemcpyHtoD(table, records, sizeof(records)));
#ifndef VK_VERSION_1_0
            if (scene.items && scene.regenAlbedo)
                for (CUdeviceptr guide : {(CUdeviceptr)scene.regenAlbedo, (CUdeviceptr)scene.regenNormal})
                    CHECK(cuMemsetD32(guide, 0, 4 * pixels));
#endif
            // A view's later frames keep its camera and scene, where the temporal round's queue finds no job: only a
            // view's first frame launches its count, queue and queued shifts, where the round queues them
            for (unsigned pass = 0; pass < PASSES; ++pass) if (depths[pass] && (QUEUED_TEMPORAL && reproject
                || pass < PASS_TEMPORAL_COUNT || pass > PASS_TEMPORAL_SHIFT) && (pass != PASS_TEMPORAL || temporal)
                && (pass != PASS_DUPLICATES || kept)) { // The duplication map read with the reservoirs kept alone
                if (pass == PASS_TEMPORAL_COUNT || pass == PASS_COUNT)
                    CHECK(cuMemsetD32((CUdeviceptr)scene.queue, 0, QUEUE_HEADER));
                sbt.raygenRecord = table + (pass + 1) * sizeof(Record);
                if (pass == PASS_INITIAL && bidirectional) { // Bidirectional, by its module's pipeline
                    const Tier::Bdpt& b = current->bdpt;
                    std::copy(hit, hit + 3, bdptHit); // Its hit programs' headers, the data the scene's
                    CHECK(optixSbtRecordPackHeader(b.groups[1], &bdptHit[0]));
                    for (unsigned k = 1; k < 3; ++k) // The strands', the lamps'
                        if (b.groups[4 - k]) CHECK(optixSbtRecordPackHeader(b.groups[4 - k], &bdptHit[k]));
                    CHECK(cuMemcpyHtoD(bdptHitBase, bdptHit, sizeof(bdptHit)));
                    for (unsigned k = 0; k < 8; ++k) bdptCalled[k].data = records[RECORD_BIDIRECTIONAL].data;
                    for (unsigned k = 0; k < 7; ++k)
                        if (b.groups[4 + k]) CHECK(optixSbtRecordPackHeader(b.groups[4 + k], &bdptCalled[k]));
                    if (b.apart) CHECK(optixSbtRecordPackHeader(b.apart, &bdptCalled[7]));
                    CHECK(cuMemcpyHtoD(bdptCalledBase, bdptCalled, sizeof(bdptCalled)));
                    const OptixShaderBindingTable own{.raygenRecord = table + RECORD_BIDIRECTIONAL * sizeof(Record),
                        .hitgroupRecordBase = bdptHitBase, .hitgroupRecordStrideInBytes = sizeof(HitRecord),
                        .hitgroupRecordCount = 3, .callablesRecordBase = bdptCalledBase,
                        .callablesRecordStrideInBytes = sizeof(Record), .callablesRecordCount = b.apart ? 8u : 7u};
                    // The native half of a caster's mapped normal knows tiles, unlike the built-in one: told of none
                    CHECK(launchFitting(b.pipeline, nullptr, launch, current->regenPtx.empty() ? offsetof(Params, left)
                        : launchSize, &own, view.width, view.height, 1));
                    continue;
                }
#ifndef VK_VERSION_1_0
                if (pass == PASS_INITIAL && (waving || scene.items)) { // Of the wave or the regenerating module
                    const auto* groups = waving ? current->waves[restir].groups : current->groups + PASSES + 6;
                    std::copy(hit, hit + 3, waveHit); // Its hit programs' headers, the data the scene's
                    CHECK(optixSbtRecordPackHeader(groups[1], &waveHit[0]));
                    for (unsigned k = 1; k < 3; ++k) // The strands', the lamps'
                        if (groups[4 - k]) CHECK(optixSbtRecordPackHeader(groups[4 - k], &waveHit[k]));
                    CHECK(cuMemcpyHtoD(waving ? waveHitBase : regenHitBase, waveHit, sizeof(waveHit)));
                }
                if (pass == PASS_INITIAL && waving) { // In waves of the tier's wave module, by its own pipeline
                    const Tier::Wave& w = current->waves[restir];
                    const unsigned long long scenePtr = table + RECORD_WAVE_WALK * sizeof(Record) + offsetof(Record, data);
                    if (params.restir != unsigned(restir) || params.scene != scenePtr) {
                        params.restir = restir, params.scene = scenePtr;
                        CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
                    }
                    Record& wave = records[RECORD_WAVE_RAYGEN], & walked = records[RECORD_WAVE_WALK],
                        & sms = records[RECORD_WAVE_SMS];
                    wave.data = records[RECORD_REGEN_RAYGEN].data;
                    CHECK(optixSbtRecordPackHeader(w.groups[0], &wave));
                    CHECK(optixSbtRecordPackHeader(w.groups[4], &walked));
                    if (w.groups[5]) CHECK(optixSbtRecordPackHeader(w.groups[5], &sms));
                    if (w.apart) CHECK(optixSbtRecordPackHeader(w.apart, &records[RECORD_WAVE_APART]));
                    if (w.groups[6]) CHECK(optixSbtRecordPackHeader(w.groups[6], &records[RECORD_WAVE_REFOUND]));
                    const unsigned called = w.groups[6] ? 4 : w.apart ? 3 : 1;
                    OptixShaderBindingTable own = sbt; // The walk's callable, its record next, then SMS's, apart's
                    own.raygenRecord = table + RECORD_WAVE_RAYGEN * sizeof(Record);
                    own.hitgroupRecordBase = waveHitBase;
                    own.callablesRecordBase = table + RECORD_WAVE_WALK * sizeof(Record);
                    own.callablesRecordCount = called;
                    CHECK(cuMemsetD32((CUdeviceptr)scene.waveKeys, WAVE_ENDED, pixels));
                    const size_t countsSize = std::max<size_t>(scene.waveKeyCount, (pixels + 255) / 256) + 1;
                    if (waveCountsSize < countsSize) {
                        if (waveCounts) release(waveCounts);
                        waveCounts = allocate((waveCountsSize = countsSize) * sizeof(unsigned));
                    }
                    for (unsigned k = 0, n = unsigned(pixels); n; ++k) {
                        wave.data.waveStop = k < unsigned(waveStops) && (!k || n >= WAVE_TAIL) ? k + 1 : WAVE_ENDED,
                            wave.data.waveResume = k; // The first wave always suspends
                        walked.data = sms.data = records[RECORD_WAVE_REFOUND].data = wave.data; // The records,
                        // adjacent, at once: SMS's where it runs
                        CHECK(cuMemcpyHtoD(own.raygenRecord, &wave, (1 + called) * sizeof(Record)));
                        CHECK(launchFitting(w.pipeline, nullptr, launch, launchSize, &own,
                            k ? n : view.width, k ? 1 : view.height, 1));
                        if (wave.data.waveStop == WAVE_ENDED) break;
                        if (waveSort) sortPaths(sorts[0], sorts[1], sorts[2], (CUdeviceptr)scene.waveKeys,
                            unsigned(pixels), scene.waveKeyCount, waveCounts, (CUdeviceptr)scene.wavePerm, waveLive);
                        else compactPaths(sorts[3], sorts[1], sorts[4], (CUdeviceptr)scene.waveKeys,
                            unsigned(pixels), waveCounts, (CUdeviceptr)scene.wavePerm, waveLive);
                        CHECK(cuMemcpyDtoH(&n, waveLive, sizeof(unsigned)));
                    }
                    continue;
                }
                if (pass == PASS_INITIAL && scene.items) { // Regenerating, by its own pipeline, raygen and walk
                    const unsigned long long scenePtr = table + RECORD_REGEN_RAYGEN * sizeof(Record) + offsetof(Record, data);
                    if (params.scene != scenePtr) {
                        params.scene = scenePtr;
                        CHECK(cuMemcpyHtoD(launch, &params, sizeof(params)));
                    }
                    OptixShaderBindingTable own = sbt; // Its walk's callable, then SMS's
                    own.raygenRecord = table + RECORD_REGEN_RAYGEN * sizeof(Record);
                    own.hitgroupRecordBase = regenHitBase;
                    own.callablesRecordBase = table + RECORD_REGEN_WALK * sizeof(Record);
                    own.callablesRecordCount = current->groups[GROUP_REGEN_REFOUND] ? 4 : current->regenApart ? 3 : 1;
                    // Only threads the device may run at once: those of a later block would walk their own paths alone,
                    // the queue taken by then; the items past the threads' own are taken from its first word on
                    const unsigned rows = std::min(view.height, resident / view.width + 1);
                    CHECK(cuMemsetD32((CUdeviceptr)scene.queue, view.width * rows, 1));
                    CHECK(launchFitting(current->regen, nullptr, launch, launchSize, &own, view.width, rows, 1));
                    continue;
                }
                if (kernels[pass]) { // In workgroups of 8 x 8 pixels
                    CHECK(cuLaunchKernel(kernels[pass], (view.width + 7) / 8, (view.height + 7) / 8, depths[pass], 8,
                        8, 1, 0, nullptr, nullptr, nullptr));
                    continue;
                }
                if (pass == PASS_SHIFT) { // Only the queued jobs, in groups of 64 a bin each, by the count's tallies
                    unsigned counts[40], groups = 0; // read back, as no OptiX launch takes its size from the device
                    CHECK(cuMemcpyDtoH(counts, (CUdeviceptr)(scene.queue + 3), sizeof(counts)));
                    for (const unsigned count : counts) groups += (count + 63) / 64;
                    // In turns of as many threads as have closure slots, each from the job its record names on
                    for (size_t first = 0; first < size_t(groups) * 64; first += shifting) {
                        const unsigned from = first;
                        CHECK(cuMemcpyHtoD(sbt.raygenRecord + offsetof(Record, data) + offsetof(Scene, items), &from,
                            sizeof(from)));
                        CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &sbt,
                            std::min(shifting, size_t(groups) * 64 - first), 1, 1));
                    }
                    continue;
                }
#endif
                if (pass == PASS_INITIAL && mapped(current->params)) {
                    tiled(sbt);
                    continue;
                }
                CHECK(pass == PASS_TEMPORAL_SHIFT || pass == PASS_SHIFT ? launchFitting(pipeline, nullptr, launch,
                    launchSize, &sbt, jobs[pass == PASS_SHIFT], 1, 1) : launchFitting(pipeline, nullptr, launch,
                    launchSize, &sbt, view.width, view.height, depths[pass]));
            }
#ifndef VK_VERSION_1_0
            if (scene.items) CHECK(cuLaunchKernel(gather, (unsigned(pixels) + 255) / 256, 1, 1, 256, 1, 1, 0, nullptr,
                nullptr, nullptr));
            if (timing) { // The frame's GPU time a sample; after four, the choice: waves where 3 % faster
                CHECK(cuEventRecord(trialTo, nullptr));
                CHECK(cuEventSynchronize(trialTo));
                float ms;
                CHECK(cuEventElapsedTime(&ms, trialFrom, trialTo));
                trial.ms[waving] += ms / batch, ++trial.step;
                trial.waves = trial.ms[1] < 0.97f * trial.ms[0];
                if (trial.step == steps && !trial.waves) unwave(); // Regenerating launches': the waves' state let go
                if (trial.step == steps && current == native)
                    keepView(cache, trialled(), trial.waves ? "waves" : "none");
            }
#endif
            scene.previousCamera = scene.camera, scene.previousCameraProjection = scene.cameraProjection;
            scene.previousJitter = scene.jitter;
            if (warm) CHECK(cuMemcpyDtoD((CUdeviceptr)scene.accumulation, held, summed(view) * sizeof(float)));
            else if ((running += batch) >= FOLDED && roomy) fold();
        }
        if (held) release(held);
        // On a persisting view each frame, whose reservoirs and camera the next frame reprojects from
        if ((!reused || persist) && (launched || warm) && done == samples && view.settings.restir
            && request.persist != 3) {
            if (!anchor) anchor = allocate(pixels * (RESERVOIR_BYTES + sizeof(float)));
            CHECK(cuMemcpyDtoD(anchor, (CUdeviceptr)scene.previousHead, pixels * (RESERVOIR_BYTES + sizeof(float))));
            anchorCamera = view.camera, anchorJitter = scene.jitter;
            for (CUdeviceptr array : {(CUdeviceptr)scene.anchorVertices, (CUdeviceptr)scene.anchorNormals,
                (CUdeviceptr)scene.anchorLights, (CUdeviceptr)scene.anchorTrails, (CUdeviceptr)anchorInstances,
                (CUdeviceptr)anchorGenerated, (CUdeviceptr)anchorObjects, (CUdeviceptr)anchorMaterials,
                (CUdeviceptr)anchorOps, (CUdeviceptr)anchorTexels, (CUdeviceptr)anchorLamps,
                (CUdeviceptr)anchorCells})
                release(array);
            if (anchorEnvCdf) release((CUdeviceptr)anchorEnvCdf), anchorEnvCdf = nullptr;
            anchorInstances = (Instance*)copy((CUdeviceptr)scene.instances), stale = false;
            scene.anchorVertices = (float3*)copy((CUdeviceptr)scene.vertices);
            scene.anchorNormals = (float3*)copy((CUdeviceptr)scene.normals);
            anchorGenerated = (float3*)copy((CUdeviceptr)scene.generated);
            anchorObjects = (float3*)copy((CUdeviceptr)scene.objects);
            anchorMaterials = (Material*)copy((CUdeviceptr)scene.materials);
            anchorOps = (Op*)copy((CUdeviceptr)scene.ops);
            anchorTexels = (float4*)copy((CUdeviceptr)scene.texels);
            anchorLamps = (float4*)copy((CUdeviceptr)scene.lamps);
            anchorCells = (float*)copy((CUdeviceptr)scene.cells);
            if (scene.environmentCdf) anchorEnvCdf = (float2*)copy((CUdeviceptr)scene.environmentCdf);
            anchorCdfWidth = scene.cdfWidth, anchorCdfHeight = scene.cdfHeight;
            anchorSunAim = scene.sunAim, anchorSunWidth = scene.sunWidth, anchorSunShare = scene.sunShare;
            anchorSunIor = scene.sunIor, anchorMedium = scene.settings.medium, anchorAlone = scene.settings.alone;
            scene.anchorLights = (LightNode*)copy((CUdeviceptr)scene.lights);
            scene.anchorTrails = (unsigned long long*)copy((CUdeviceptr)scene.trails);
            scene.anchorHandle = buildScene(context, scene.anchorVertices, loaded.instances, anchorMeshes,
                OPTIX_BUILD_OPERATION_BUILD, anchorTop, loaded);
        }
        stale |= request.persist == 3; // An animation from the frame after it starts anew, not from an older anchor
        std::fwrite(&launched, sizeof(launched), 1, stdout);
        counted += launched;
#ifndef VK_VERSION_1_0
        if (launched && done == samples && chosen && !early && !anew && !interactive) // Else as noted still
            keepView(cache, viewKey(false) + 'v', viewKey(true) + ' ' + cached.substr(cache.size() + 1) + ' '
                + std::to_string(spent));
#endif
        const float memory[] = {float(memory_used) / (1024 * 1024), float(memory_peak) / (1024 * 1024)};
        std::fwrite(memory, sizeof(memory), 1, stdout);
        std::fwrite(&view.settings.denoise, sizeof(view.settings.denoise), 1, stdout);
        std::fwrite(&regenerated, sizeof(regenerated), 1, stdout); // Then the view's samples run regenerating
        std::fwrite(&waved, sizeof(waved), 1, stdout); // And those in waves, and the wave modules begun
        std::fwrite(&waveModules, sizeof(waveModules), 1, stdout);
        std::fwrite(&temporals, sizeof(temporals), 1, stdout); // And those that reuse reservoirs
        std::fwrite(&done, sizeof(done), 1, stdout); // And all it has
        // Then, once, what the compiler said of a native program it failed on, of so many bytes
        const unsigned length = lacking == lackingTold ? 0 : lacking.size();
        std::fwrite(&length, sizeof(length), 1, stdout), std::fwrite(lacking.data(), 1, length, stdout);
        lackingTold = lacking;
        if (!launched) continue;
        // Raw linear sums with the sample count in w, less on a transparent film those seeing nothing, by the pixel an
        // upscaled one lies in, never denoised; rows top to bottom, denoised if so set: once the view has its
        // samples, or every time at a denoise level above 1, continuing the sequence of the frame last denoised if the
        // view reused its reservoirs
#ifndef VK_VERSION_1_0
        if (whole) fold();
        swapped(); // Read from here on, until the answer is told
#endif
        CUdeviceptr result = (CUdeviceptr)scene.accumulation;
        const bool denoise = view.settings.denoise && (done == samples || view.settings.denoise > 1);
        if (denoise) {
            denoising = true;
            if (!state && view.settings.denoise < 3) {
                const size_t need = sizes.stateSizeInBytes + sizes.withoutOverlapScratchSizeInBytes
                    + (denoised ? 0 : size_t(view.width) * view.height
                        * (3 * sizeof(float4) + 2 * sizes.internalGuideLayerPixelSizeInBytes)); // imaged's too
                // Free closures and waves for a still (done with) or whenever the card lacks room for both
                if (request.persist == 3 || freeMemory() < need) dropTrace();
                readied(view.width, view.height);
            }
            for (unsigned k = 0; k <= PASSES; ++k) records[k].data = scene;
            // The walk's kept as the sample left them
            CHECK(cuMemcpyHtoD(table, records, (PASSES + 1) * sizeof(Record)));
            sbt.raygenRecord = table + PASSES * sizeof(Record);
            CHECK(launchFitting(pipeline, nullptr, launch, launchSize, &sbt, view.width, view.height, 1));
            if (!history) { // The first of a sequence moves nowhere
                CHECK(cuMemsetD32((CUdeviceptr)scene.flow, 0, 2 * pixels));
                CHECK(cuMemsetD32((CUdeviceptr)scene.trust, 0, pixels));
                if (view.settings.denoise == 3) CHECK(cuMemsetD32((CUdeviceptr)scene.specularFlow, 0, 2 * pixels));
            }
            const auto image = [&](CUdeviceptr data, unsigned bytes, OptixPixelFormat format) {
                return OptixImage2D{data, view.width, view.height, view.width * bytes, bytes, format}; };
            const unsigned stride = sizes.internalGuideLayerPixelSizeInBytes;
            const OptixImage2D beauty = image((CUdeviceptr)scene.mean, sizeof(float4), OPTIX_PIXEL_FORMAT_FLOAT4);
            OptixDenoiserLayer layer{.input = beauty, .previousOutput = beauty, .output = beauty,
                .type = OPTIX_DENOISER_AOV_TYPE_BEAUTY};
            layer.output.data = result = denoised;
            if (history) layer.previousOutput.data = denoised;
            const OptixDenoiserParams params{.temporalModeUsePreviousLayers = history};
            const OptixDenoiserGuideLayer guide{
                .albedo = image((CUdeviceptr)scene.albedo, sizeof(float4), OPTIX_PIXEL_FORMAT_FLOAT4),
                .normal = image((CUdeviceptr)scene.normal, sizeof(float4), OPTIX_PIXEL_FORMAT_FLOAT4),
                .flow = image((CUdeviceptr)scene.flow, sizeof(float2), OPTIX_PIXEL_FORMAT_FLOAT2),
                .previousOutputInternalGuideLayer = image(guides[0], stride, OPTIX_PIXEL_FORMAT_INTERNAL_GUIDE_LAYER),
                .outputInternalGuideLayer = image(guides[1], stride, OPTIX_PIXEL_FORMAT_INTERNAL_GUIDE_LAYER),
                .flowTrustworthiness = image((CUdeviceptr)scene.trust, sizeof(float), OPTIX_PIXEL_FORMAT_FLOAT1)};
#ifndef VK_VERSION_1_0
            const auto convert = [&](CUdeviceptr src, CUdeviceptr dst, int inverse) {
                const unsigned count = pixels;
                void* arguments[] = {&src, &dst, (void*)&count, &inverse};
                CHECK(cuLaunchKernel(wideGamut, (count + 255) / 256, 1, 1, 256, 1, 1, 0, nullptr, arguments, nullptr));
            };
            if (parted && view.settings.denoise < 3) convert((CUdeviceptr)scene.mean, (CUdeviceptr)scene.mean, 0);
#endif
            if (view.settings.denoise < 3) CHECK(optixDenoiserInvoke(denoiser, nullptr, &params, state,
                sizes.stateSizeInBytes, &guide, &layer, 1, 0, 0, scratch, sizes.withoutOverlapScratchSizeInBytes));
#ifdef DLSS
            else dlssRun(upscaler, {(CUdeviceptr)scene.mean, (CUdeviceptr)scene.depth, (CUdeviceptr)scene.albedo,
                (CUdeviceptr)scene.specular, (CUdeviceptr)scene.normal, (CUdeviceptr)scene.flow,
                (CUdeviceptr)scene.specularFlow}, scene.jitter, result = upscaled, !history);
#endif
#ifndef VK_VERSION_1_0
            if (parted && view.settings.denoise < 3) convert(denoised, result = (CUdeviceptr)scene.mean, 1);
#endif
            // The frame denoised is the last one now
            std::swap(guides[0], guides[1]);
            std::swap(scene.seen, scene.previousSeen);
            if (scene.previousVertices != scene.vertices) release((CUdeviceptr)scene.previousVertices);
            scene.previousVertices = scene.vertices;
            scene.denoisedCamera = scene.camera, scene.denoisedCameraProjection = scene.cameraProjection;
            history = true;
            denoising = false;
        }
#ifndef VK_VERSION_1_0
        const bool joined = !denoise && (parted || view.film) && shown == pixels
            && freeMemory() > pixels * sizeof(float4) + (size_t(256) << 20);
        if (joined) { // On the card, else below
            const CUdeviceptr light = allocate(pixels * sizeof(float4));
            const float4* const past = scene.accumulation + planes * pixels, * const partings = parted ? past : nullptr;
            const float* const clear = view.film ? (const float*)(past + parted * pixels) : nullptr;
            const unsigned count = pixels;
            const float samples = scene.sample, all = done;
            void* const arguments[] = {&scene.accumulation, (void*)&partings, (void*)&clear, (void*)&light,
                (void*)&count, (void*)&samples, (void*)&all};
            CHECK(cuLaunchKernel(joins, (count + 255) / 256, 1, 1, 256, 1, 1, 0, nullptr, (void**)arguments, nullptr));
            CHECK(cuMemcpyDtoH(sums, light, pixels * sizeof(float4)));
            release(light);
        } else
#else
        const bool joined = false;
#endif
        if (denoise) CHECK(cuMemcpyDtoH(sums, result, shown * sizeof(float4)));
        else read_sums(sums, 0, 4 * shown);
        stacks_held = stacks_taken; // Their launches ended well, one linked and never launched no part of it
        if (!denoise && !joined) join(sums);
        else if (denoise) for (size_t i = 0; i < shown; ++i) sums[i] = {sums[i].x * done, sums[i].y * done,
            sums[i].z * done, float(done)};
        if (view.film && !joined) {
            std::vector<float> clear(pixels);
            read_sums(clear.data(), 4 * (planes + parted) * pixels, pixels);
            for (size_t i = 0; i < shown; ++i) sums[i].w = done - clear[i / view.outputWidth * view.height
                / view.outputHeight * view.width + i % view.outputWidth * view.width / view.outputWidth];
        }
        if (view.passes) // Its passes past them, as they are: light's sums, then the depth, 0 where none was met
            read_sums(sums + shown, 4 * pixels, 4 * pixels);
#ifndef VK_VERSION_1_0
        swapped();
#endif
    }
#ifndef VK_VERSION_1_0
    std::error_code absent; // At the end, the helper's directory, unless a running helper removes it on reading it
    if (!helper || waitpid(helper, nullptr, WNOHANG) == helper) std::filesystem::remove_all(helping, absent);
#endif
}
