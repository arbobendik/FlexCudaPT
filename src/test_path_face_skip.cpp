// CPU verification of Fix 1a: path-ray VOLUME_ONLY face skip, volumePass hook, and split-ray traverse (OptiX + Vulkan)
#include <cmath>
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>
#include "shaders/renderer.h"

namespace {
constexpr float TEST_MARGIN = 1e-4f;
bool pathSkipsShade(bool dense, bool medium, unsigned opaque, float majorant) {
    return dense && medium && (opaque & VOLUME_ONLY) != 0 && majorant != 0.0f;
}
bool volumePassEligible(bool dense, bool medium, bool hasHit, bool isLight, bool dlssGuiding, unsigned opaque,
    float majorant) {
    return dense && medium && hasHit && !isLight && !dlssGuiding && (opaque & VOLUME_ONLY) != 0 && majorant != 0.0f;
}
struct TriHit { unsigned key; float t; };
struct TraceStats { int anyhitCalls = 0, noAnyhitCalls = 0; };
// Exact model of traverse() single ray and split ray on identical shifted origin
TriHit traceOne(const std::vector<TriHit>& scene, float tmin, float tmax, unsigned skip, bool useAnyhit, TraceStats& st) {
    if (useAnyhit) st.anyhitCalls++; else st.noAnyhitCalls++;
    TriHit best{NONE, tmax + 1.0f};
    for (const TriHit& tri : scene) {
        if (tri.t < tmin || tri.t > tmax) continue;
        if (useAnyhit && tri.key == skip) continue;
        if (tri.t < best.t) best = tri;
    }
    return best.key == NONE ? TriHit{NONE, 0.0f} : best;
}
TriHit traceRef(const std::vector<TriHit>& scene, float far, unsigned skip, float near, unsigned count) {
    const float back = skip == NONE || skip > count ? 0.0f : near;
    const float tmin = back == 0.0f ? near : 0.0f, tmax = far + back;
    TraceStats dummy;
    TriHit h = traceOne(scene, tmin, tmax, skip, skip != NONE, dummy);
    if (h.key != NONE) h.t -= back;
    return h;
}
TriHit traceSplit(const std::vector<TriHit>& scene, float far, unsigned skip, float near, unsigned count,
    bool dense, unsigned skipOpaque, TraceStats& st) {
    const float back = skip == NONE || skip > count ? 0.0f : near;
    const float tmin = back == 0.0f ? near : 0.0f, tmax = far + back;
    TriHit h{NONE, 0.0f};
    if (dense && skip < count && (skipOpaque & VOLUME_ONLY) != 0 && far > TEST_MARGIN) {
        h = traceOne(scene, tmin, back + TEST_MARGIN, skip, true, st);
        if (h.key == NONE) {
            h = traceOne(scene, back + TEST_MARGIN * 0.9375f, tmax, NONE, false, st);
            if (h.key == NONE) return {NONE, 0.0f};
            if (h.key == skip) h = traceOne(scene, tmin, tmax, skip, true, st);
        }
    } else {
        h = traceOne(scene, tmin, tmax, skip, skip != NONE, st);
    }
    if (h.key != NONE) h.t -= back;
    return h;
}
std::string readFile(const char* path) {
    std::ifstream in(path);
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}
bool hasSubstr(const std::string& s, const char* needle) { return s.find(needle) != std::string::npos; }
} // namespace

int main() {
    bool ok = true;
    // 1. Path face-skip predicate: varying VOLUME_ONLY only (positive or negative majorant), never constant/surface/SSS
    const bool predOk = pathSkipsShade(true, true, VOLUME_ONLY, 0.002f)           // Parent varying vol (DesertAir)
        && pathSkipsShade(true, true, 16u | VOLUME_ONLY, 0.5f)                    // Slot-2 alone varying vol (Sandstorm)
        && pathSkipsShade(true, true, VOLUME_ONLY, -0.5f)                         // Exact gray majorant
        && !pathSkipsShade(true, true, VOLUME_ONLY, 0.0f)                         // Constant volume (majorant == 0)
        && !pathSkipsShade(true, true, 16u, 0.5f)                                 // Surface+volume (!VOLUME_ONLY)
        && !pathSkipsShade(true, true, 0u, 0.5f)                                  // Subsurface / glass (!VOLUME_ONLY)
        && !pathSkipsShade(false, true, VOLUME_ONLY, 0.5f)                        // !used(DENSE)
        && !pathSkipsShade(true, false, VOLUME_ONLY, 0.5f)                        // !used(MEDIUM)
        && volumePassEligible(true, true, true, false, false, VOLUME_ONLY, 0.2f)
        && !volumePassEligible(true, true, true, true, false, VOLUME_ONLY, 0.2f)  // Lamp hit
        && !volumePassEligible(true, true, true, false, true, VOLUME_ONLY, 0.2f)  // DLSS guiding guard
        && !volumePassEligible(true, true, true, false, false, VOLUME_ONLY, 0.0f);
    if (!predOk) { std::printf("FAIL predicate invariants\n"); ok = false; }

    // 2. Split-ray traverse bit-equality and any-hit avoidance across boundary, grazing, nested, lamp, short-ray cases
    constexpr unsigned COUNT = 100u, SKIP = 10u;
    struct SplitCase { const char* name; std::vector<TriHit> tris; float far, near; unsigned skip, opaque; int wantNoAh; };
    const SplitCase cases[] = {
        {"far_surface", {{SKIP, TEST_MARGIN}, {20u, 5.0f}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 1},
        {"near_within_margin", {{SKIP, TEST_MARGIN}, {21u, TEST_MARGIN + 4e-5f}, {20u, 5.0f}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 0},
        {"exact_margin_boundary", {{SKIP, TEST_MARGIN}, {22u, 2.0f * TEST_MARGIN}, {20u, 5.0f}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 0},
        {"just_past_margin", {{SKIP, TEST_MARGIN}, {23u, 2.0f * TEST_MARGIN + 1e-6f}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 1},
        {"grazing_rehit_skip", {{SKIP, 2.5f * TEST_MARGIN}, {24u, 3.0f}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 1},
        {"back_zero_surface_false", {{SKIP, 0.0f}, {25u, 2.0f}}, 1e9f, 0.0f, SKIP, VOLUME_ONLY, 1},
        {"short_far_no_split", {{SKIP, TEST_MARGIN}, {26u, TEST_MARGIN + 5e-5f}}, 0.5f * TEST_MARGIN, TEST_MARGIN, SKIP, VOLUME_ONLY, 0},
        {"miss_sky", {{SKIP, TEST_MARGIN}}, 1e9f, TEST_MARGIN, SKIP, VOLUME_ONLY, 1},
        {"non_vol_skip", {{SKIP, TEST_MARGIN}, {27u, 4.0f}}, 1e9f, TEST_MARGIN, SKIP, 0u, 0},
        {"lamp_skip", {{COUNT + 1u, 0.0f}, {28u, 4.0f}}, 1e9f, TEST_MARGIN, COUNT + 1u, VOLUME_ONLY, 0},
        {"no_skip", {{29u, 4.0f}}, 1e9f, TEST_MARGIN, NONE, 0u, 1},
    };
    bool splitOk = true;
    for (const SplitCase& c : cases) {
        TraceStats st;
        const TriHit ref = traceRef(c.tris, c.far, c.skip, c.near, COUNT);
        const TriHit got = traceSplit(c.tris, c.far, c.skip, c.near, COUNT, true, c.opaque, st);
        if (ref.key != got.key || ref.t != got.t || st.noAnyhitCalls != c.wantNoAh) {
            std::printf("FAIL split %s: ref=(%u,%.9g) got=(%u,%.9g) noAh=%d want=%d\n",
                c.name, ref.key, ref.t, got.key, got.t, st.noAnyhitCalls, c.wantNoAh);
            splitOk = false;
        }
    }
    if (!splitOk) ok = false;

    // 3. OptiX + Vulkan shader parity verification
    const std::string cuh = readFile("src/shaders/adapter.cuh");
    const std::string cu = readFile("src/shaders/renderer.cu");
    const std::string sl = readFile("src/shaders/renderer.slang");
    const bool cudaFaceSkip = hasSubstr(cuh, "opaque & VOLUME_ONLY") && hasSubstr(cuh, "fcptVolumePass");
    const bool vkFaceSkip = hasSubstr(sl, "opaque & VOLUME_ONLY") && hasSubstr(sl, "bool volumePass(");
    const bool cudaSplit = hasSubstr(cu, "scene.materials[skip].opaque & VOLUME_ONLY")
        && hasSubstr(cu, "optixHitObjectGetInstanceId() + optixHitObjectGetPrimitiveIndex() == skip");
    const bool vkSplit = hasSubstr(sl, "scene.materials[skip].opaque & VOLUME_ONLY")
        && hasSubstr(sl, "0.9375e-4f") && hasSubstr(sl, "key(scene, hit) != skip");
    const bool parityOk = cudaFaceSkip && vkFaceSkip && cudaSplit && vkSplit;
    if (!parityOk) {
        std::printf("FAIL shader parity: cudaFace=%d vkFace=%d cudaSplit=%d vkSplit=%d\n",
            cudaFaceSkip, vkFaceSkip, cudaSplit, vkSplit);
        ok = false;
    }
    std::printf("Fix 1a path-face-skip invariants: %s (pred=%d split=%d parity=%d)\n",
        ok ? "PASS" : "FAIL", predOk, splitOk, parityOk);
    return ok ? 0 : 1;
}
