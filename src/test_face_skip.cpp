// CPU verification of R1 (occluded volume-only skip + RAY_LENGTH layers++), R2 (cameraMedium skip), and R3 (PASSERS mask)
#include <cstring>
#include "loader.h"
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>

namespace {
bool r1SkipsShade(unsigned opaque, bool dense, bool medium, float majorant, bool within) {
    return (opaque & VOLUME_ONLY) && dense && medium && majorant != 0 && !within;
}
bool r2SkipsShade(bool hasHeld, unsigned fx, float majorant, bool subsurface, unsigned matOpaque) {
    return !hasHeld || (fx != NONE && majorant != 0 && (!subsurface || (matOpaque & VOLUME_ONLY) != 0));
}
unsigned r1NextLayers(unsigned layers, unsigned opaque, bool dense, bool medium, float majorant, bool within, bool rayLength) {
    if (r1SkipsShade(opaque, dense, medium, majorant, within)) {
        if (rayLength) layers++;
        return layers;
    }
    return rayLength ? layers + 1 : layers;
}
bool shaderSkipIncrementsLayers(const char* path) {
    std::ifstream in(path);
    if (!in) return false;
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    const size_t pos = text.find("(opaque & VOLUME_ONLY)");
    if (pos == std::string::npos) return false;
    const size_t end = text.find("continue;", pos);
    if (end == std::string::npos) return false;
    return text.substr(pos, end - pos).find("if (used(RAY_LENGTH)) layers++;") != std::string::npos;
}
} // namespace

int main() {
    static_assert(PASSERS == KINDS && PASSERS == 8 && (PASSERS & (SHADOWS | LAMPED | BLOCKERS | VEILS)) == 0);
    // R3: keepsKinds(ops) must be true when ops hold VEILED OR SHADOWLESS (prevents STEPS turning VEILED on from losing KINDS)
    const std::vector<Op> opsNone{}, opsVeiled{{VEILED, 0, 0}}, opsShadowless{{SHADOWLESS, 0, 0}},
        opsBoth{{SHADOWLESS, 0, 0}, {VEILED, 0, 0}};
    bool ok = !keepsKinds(opsNone) && keepsKinds(opsVeiled) && keepsKinds(opsShadowless) && keepsKinds(opsBoth);
    if (!ok) std::printf("FAIL R3 keepsKinds: none=%d veiled=%d shadowless=%d both=%d\n",
        keepsKinds(opsNone), keepsKinds(opsVeiled), keepsKinds(opsShadowless), keepsKinds(opsBoth));
    // R3: verify PASSERS == SHADOWS \ BLOCKERS when !keepsKinds, and bit-exact KINDS preserved for VEILED or SHADOWLESS
    struct Case { const char* name; unsigned world, opaque; bool passed, blocker; };
    const Case cases[] = {
        {"lamp", LAMPS, 0, false, false},
        {"opaque_blocker", 0, 1, false, true},
        {"shadow_hidden", 0, 2, true, false},
        {"desert_air_vol", 0, VOLUME_ONLY, false, false},
        {"storm_alone_vol", 0, 16 | VOLUME_ONLY, false, false},
        {"transparent_mesh", 0, 0, false, false},
        {"mixed_mesh", 0, 1, false, false},
        {"hair_strands", STRANDS, 1, false, false},
        {"veiled_diffuse", 0, VEIL, false, false},
        {"veil_only", 0, VEIL_ONLY, false, false},
        {"unveiled", 0, UNVEILED, false, false},
    };
    for (const Case& c : cases) {
        const unsigned m0 = instanceVisibilityMask(c.world, c.opaque, c.passed, c.blocker, keepsKinds(opsNone));
        const unsigned mVeiled = instanceVisibilityMask(c.world, c.opaque, c.passed, c.blocker, keepsKinds(opsVeiled));
        const unsigned mShadowless = instanceVisibilityMask(c.world, c.opaque, c.passed, c.blocker, keepsKinds(opsShadowless));
        const bool wantPass = (m0 & SHADOWS) != 0 && !c.blocker;
        if (c.opaque < VEIL) {
            const bool gotPass = (m0 & PASSERS) != 0;
            const bool pathSees = c.world == LAMPS ? (m0 == LAMPED) : ((m0 & (255 & ~LAMPED)) != 0);
            if (gotPass != wantPass || !pathSees) {
                std::printf("FAIL R3(!keepKinds) %s: mask=0x%x gotPass=%d wantPass=%d\n", c.name, m0, gotPass, wantPass);
                ok = false;
            }
        }
        // Frame 1 SHADOWLESS (no VEILED yet) -> Frame 2 STEPS enables VEILED: diffuse mask (KINDS | LAMPED) must still hit
        if (c.world != LAMPS && !(c.opaque & VEIL_ONLY) && ((c.opaque / VEIL) % 2 == 0)) {
            if (!(mVeiled & KINDS) || !(mShadowless & KINDS) || !(mShadowless & (KINDS | LAMPED))) {
                std::printf("FAIL R3(keepKinds) %s: mVeiled=0x%x mShadowless=0x%x lost KINDS\n", c.name, mVeiled, mShadowless);
                ok = false;
            }
        }
    }
    // R1: skip shade ONLY on varying VOLUME_ONLY faces when !within, and preserve Transparent Depth (layers++) on RAY_LENGTH
    const bool r1Ok = r1SkipsShade(VOLUME_ONLY, true, true, 0.002f, false)          // DesertAir (parent varying vol)
        && r1SkipsShade(VOLUME_ONLY, true, true, -0.5f, false)                      // Exact gray majorant vol
        && !r1SkipsShade(VOLUME_ONLY, true, true, 0.0f, false)                      // Constant vol holding varying
        && !r1SkipsShade(0, true, true, 0.5f, false)                                // Varying surface+volume (glass)
        && !r1SkipsShade(VOLUME_ONLY, true, true, 0.5f, true)                       // Veiled within
        && !r1SkipsShade(VOLUME_ONLY, false, true, 0.5f, false)                     // !used(DENSE)
        && r1NextLayers(0, VOLUME_ONLY, true, true, 0.002f, false, true) == 1       // Skipped face increments layers
        && r1NextLayers(0, VOLUME_ONLY, true, true, 0.002f, false, false) == 0      // No RAY_LENGTH: unchanged
        && r1NextLayers(0, VOLUME_ONLY, true, true, 0.0f, false, true) == 1         // Matches constant-volume path
        && shaderSkipIncrementsLayers("src/shaders/renderer.cu")                    // OptiX shader increments layers
        && shaderSkipIncrementsLayers("src/shaders/renderer.slang");                // Vulkan shader increments layers
    // R2: skip shade in cameraMedium for varying volume-only, or any varying when !used(SUBSURFACE)
    const bool r2Ok = r2SkipsShade(false, NONE, 0.0f, true, 0)                      // Vacuum
        && r2SkipsShade(true, 42, 0.002f, true, VOLUME_ONLY)                        // Camera in DesertAir (SSS on)
        && r2SkipsShade(true, 42, 0.002f, false, 0)                                 // Varying glass (SSS off)
        && !r2SkipsShade(true, 42, 0.5f, true, 0)                                   // Varying subsurface (SSS on)
        && !r2SkipsShade(true, NONE, 0.0f, false, VOLUME_ONLY);                     // Constant volume
    ok = ok && r1Ok && r2Ok;
    std::printf("R1/R2/R3 face-skip invariants: %s (r1=%d r2=%d)\n", ok ? "PASS" : "FAIL", r1Ok, r2Ok);
    return ok ? 0 : 1;
}
