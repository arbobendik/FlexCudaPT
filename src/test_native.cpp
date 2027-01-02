// A scene's native programs keep one source whatever order their costs rank them in, so that one scene's programs keep
// one PTX: two programs of 13 fields (at 0 pushes alone, at 14 pushes and a multiply), their calls in either order
#include "native.h"
#include "environment.h"
#include "loader.h"
#include <cstdio>
#include <fstream>
#include <sys/wait.h>
int main() {
    std::vector<Op> ops(29, Op{});
    for (unsigned k = 0; k < 13; ++k) ops[k].code = ops[14 + k].code = PUSH;
    ops[27].code = MULTIPLY | IMMEDIATE;
    std::vector<unsigned> first(29), second(29);
    first[0] = second[14] = 10, first[14] = second[0] = 9;
    const std::string a = generateNative(ops, chooseNative(ops, first), false, 29);
    const std::string b = generateNative(ops, chooseNative(ops, second), false, 29);
    // Of few steps both are native though one alone is met, and nothing is left past them; one alone chosen, or one
    // with a step that no native program has, leaves the interpreter
    std::vector<unsigned> met(29);
    met[0] = 1;
    const std::string c = generateNative(ops, chooseNative(ops, met), false, 29);
    const std::string d = generateNative(ops, {0}, false, 29);
    std::vector<Op> foreign = ops;
    foreign[27].code = HAIR_INFO;
    const std::string e = generateNative(foreign, chooseNative(foreign, met), false, 29);
    const auto has = [](const std::string& text, const char* part) { return text.find(part) != std::string::npos; };
    const bool same = a == b && a == c && has(a, "native14") && has(a, "default:") && !has(d, "default:")
        && has(e, "native0(") && !has(e, "native14(") && !has(e, "default:");
    std::printf("native source of the same programs in two cost orders, or one unmet: %s\n", same ? "one"
        : "two  FAILED");
    // The world's luminance CDF of an 8 x 4 map of 0 with a sun of 114500, past a half's range, its light linear between
    // the texels' centers: 3 / 4 of its row's in its own cell, 1 / 8 in each beside it, a share in the rows about it too
    LuminanceCDF luminance{8, 4};
    std::vector<float4> texels(32, float4{0, 0, 0, 0});
    texels[8 + 3] = float4{114500, 114500, 114500, 0};
    luminance.add(texels.data(), 0, 2), luminance.add(texels.data() + 16, 2, 2);
    const std::vector<float2> cdf = luminance.finish();
    const float2* const row = &cdf[9];
    const auto near = [](float value, double due) { return std::abs(value - due) < 1e-6; };
    const double high = std::sin(M_PI * 0.375), low = std::sin(M_PI * 0.125);
    const bool sun = near(row[3].y, 0.75) && near(row[2].y, 0.125) && near(row[4].y, 0.125) && near(row[5].y, 0)
        && near(row[8].y, 0.75 * high / (0.875 * high + 0.125 * low)) && cdf[8].y > 0 && cdf[2 * 9 + 8].y > 0;
    std::printf("world CDF of a sun past a half's range: cell %g, beside it %g, row %g%s\n", row[3].y, row[4].y,
        row[8].y, sun ? "" : "  FAILED");
    // The cache's native sets, 1000 bytes each, under falling limits: the oldest goes first, but not one a helper holds
    // or a renderer nor one used within a day, over the limit or not; an earlier version's as any. What a renderer or
    // helper ended while writing left goes after a day. Another program's files stay, of a name alike or not
    using Clock = std::filesystem::file_time_type::clock;
    char directory[] = "/tmp/flex-bound-XXXXXX";
    const std::string sets = std::string(mkdtemp(directory)) + "/" + NATIVE_SET;
    const std::string key = "0123456789abcde", held = sets + key + "0.ptx", used = sets + key + "1.ptx";
    const std::string taken = sets + key + "4.ptx", here = directory + std::string("/");
    const std::string ptxs[] = {here + "flex-native-" + key + "0.ptx", taken, held, used, sets + key + "3.ptx",
        sets + key + "2.ptx"};
    // After three that go: another program's, by their bytes or names, the cache itself and one written now
    const std::string vulkan("12345678\x20\0\0\0\1\0\0\0", 16), ours = "_renderer_cu_";
    const std::pair<std::string, std::string> left[] = {{used + ".regen.12", ours}, {here + "flex-vulkan.bin.12.helper",
        vulkan}, {here + "flex-vulkan.bin.12.helper.13", vulkan}, {here + "flex-native-" + key + "9.ptx", "another's"},
        {here + "flex-vulkan.bin.15.helper", "another's"}, {here + "flex-native-notes.ptx", ours}, {here
        + "optix7cache.db", ours}, {here + "flex-vulkan.bin", vulkan}, {here + "flex-vulkan.bin.14", vulkan}};
    for (const auto& [file, text] : left) {
        std::ofstream(file) << text;
        if (&file != &std::end(left)[-1].first)
            std::filesystem::last_write_time(file, Clock::now() - std::chrono::hours(48));
    }
    const char* const parts[] = {"", ".regen", ".wave", ".modules"};
    for (unsigned days = 7; const std::string& ptx : ptxs) {
        for (const char* part : parts) {
            std::ofstream(ptx + part) << ours << std::string(250 - ours.size(), ' ');
            std::filesystem::last_write_time(ptx + part, Clock::now() - std::chrono::hours(24 * days));
        }
        --days;
    }
    std::filesystem::last_write_time(used + ".modules", Clock::now()); // As a renderer takes it
    flock(open((held + ".lock").c_str(), O_CREAT | O_RDWR, 0644), LOCK_EX);
    int ready[2];
    const pid_t renderer = pipe(ready) ? -1 : fork(); // Another process, a set taken as main.cpp takes one
    if (!renderer) flock(open(taken.c_str(), O_RDONLY | O_CLOEXEC), LOCK_SH), (void)!write(ready[1], "", 1), pause();
    char locked;
    (void)!read(ready[0], &locked, 1);
    std::string bounds; // Per limit, each set's files left
    for (const size_t limit : {5000, 4500, 0, 0}) {
        if (bounds.size() == 21) kill(renderer, SIGKILL), waitpid(renderer, nullptr, 0); // Then its set goes too
        boundNative(directory, limit), bounds += ' ';
        for (const std::string& ptx : ptxs) bounds += std::to_string(std::count_if(std::begin(parts), std::end(parts),
            [&](const char* part) { return std::filesystem::exists(ptx + part); }));
    }
    bounds += ' ';
    for (const auto& [file, text] : left) bounds += std::to_string(std::filesystem::exists(file));
    const bool bounded = bounds == " 044444 044404 044400 004400 000111111";
    std::filesystem::remove_all(directory);
    std::printf("native sets kept under three limits:%s%s\n", bounds.c_str(), bounded ? "" : "  FAILED");
    // Of a scene's noted sets, the one whose programs cover the most of a view's calls, 98 % at least and its modules
    // cached: of calls 99 to 1, with both's set and without it, 97 to 3 and none
    char notes[] = "/tmp/flex-noted-XXXXXX";
    const std::string noted = mkdtemp(notes), scene = "scene";
    keepView(noted, scene, "first.ptx", {0}), keepView(noted, scene, "gone.ptx", {0, 14});
    keepView(noted, scene, "both.ptx", {0, 14}), keepView(noted, "other", "second.ptx", {14});
    for (const char* set : {"first.ptx", "both.ptx", "second.ptx"})
        std::ofstream(noted + "/" + set) << ours, std::ofstream(noted + "/" + set + ".modules") << driverVersion();
    std::string covers;
    for (const auto& [one, other] : {std::pair{99, 1}, {97, 3}, {0, 0}}) {
        std::vector<unsigned> calls(29);
        calls[0] = one, calls[14] = other, covers += ' ' + covering(noted, scene, ops, calls);
        if (one == 99) std::filesystem::remove(noted + "/both.ptx"), covers += ' ' + covering(noted, scene, ops, calls),
            std::ofstream(noted + "/both.ptx") << ours;
    }
    std::filesystem::remove_all(noted);
    const bool covered = covers == " both.ptx first.ptx both.ptx ";
    std::printf("noted sets that cover a view:%s%s\n", covers.c_str(), covered ? "" : "  FAILED");
    // Dynamic steps read scene.ops at runtime so changing their payloads keeps identical native source and view key
    std::vector<Op> dynA = ops, dynB = ops;
    dynA[14].code = dynB[14].code = PUSH | DYNAMIC, dynA[27].code = dynB[27].code = MULTIPLY | IMMEDIATE | DYNAMIC;
    dynA[14].value = {1, 2, 3}, dynB[14].value = {4, 5, 6};
    dynA[27].value = {0.5f, 0.5f, 0.5f}, dynB[27].value = {2.0f, 2.0f, 2.0f};
    const std::string da = generateNative(dynA, {0, 14}, false, 29), db = generateNative(dynB, {0, 14}, false, 29);
    const bool dynamic = da == db && has(da, "x.scene.ops[14].value") && has(da, "x.scene.ops[27].value")
        && sameNative(dynA, dynB) && !sameNative(dynA, ops)
        && maskedSteps(dynA.data(), 29) == maskedSteps(dynB.data(), 29);
    std::printf("dynamic steps keep native source and key: %s\n", dynamic ? "yes" : "no  FAILED");
    // Role-splitting routes surface, emission, volume, and world programs only to their own call-site switches
    std::vector<Op> rops(56, Op{});
    for (unsigned p = 0; p < 4; ++p) for (unsigned k = 0; k < 13; ++k) rops[14 * p + k].code = PUSH;
    std::vector<Material> rmats = {{0.0f, 0, 0, 1, 0}, {1.0f, 0, 0, 1, 14}, {0.0f, 28, 0, 16, 28},
        {0.0f, 42, 0, 0, 42}};
    const std::vector<unsigned char> rmask = programRoles(rops, rmats, {}, 3, 56);
    const std::string rtext = generateNative(rops, {0, 14, 28, 42}, false, 56, rmask);
    const auto lineOf = [&](const char* macro) {
        const size_t at = rtext.find(macro);
        return at == std::string::npos ? std::string() : rtext.substr(at, rtext.find('\n', at) - at);
    };
    const std::string sLine = lineOf("#define NATIVE_SURFACE_CASES"), eLine = lineOf("#define NATIVE_EMISSION_CASES");
    const std::string vLine = lineOf("#define NATIVE_VOLUME_CASES"), wLine = lineOf("#define NATIVE_WORLD_CASES");
    const bool split = has(sLine, "native0(") && has(sLine, "native28(") && !has(sLine, "native14(")
        && !has(sLine, "native42(") && has(eLine, "native14(") && !has(eLine, "native0(")
        && has(vLine, "native28(") && !has(vLine, "native0(") && has(wLine, "native42(") && !has(wLine, "native0(")
        && has(rtext, "static __device__");
    // Values that change by frame on a volume-filling instance and a volume alone, nested or not, keep their roles
    rops[0].code |= DYNAMIC, rmats[2].opaque = VOLUME_ONLY;
    std::vector<Instance> filled(1);
    filled[0].world = 1, filled[0].majorant = 0, filled[0].count = 1, filled[0].key = 0, filled[0].parent = NONE;
    const std::vector<unsigned char> still = programRoles(rops, rmats, filled, 3, 56);
    rmats[0].emitted = 1, rmats[2].opaque |= 16, filled[0].majorant = 2;
    const bool steady = still == programRoles(rops, rmats, filled, 3, 56) && (still[0] & ROLE_VOLUME)
        && (still[28] & ROLE_VOLUME);
    // Dynamic surface shaders without volume fill, parent, or flags stay out of inside(); parents and flags stay in
    std::vector<Instance> surface(1);
    surface[0].world = 0, surface[0].majorant = 0, surface[0].count = 1, surface[0].key = 0, surface[0].parent = NONE;
    const std::vector<unsigned char> sroles = programRoles(rops, rmats, surface, 3, 56);
    const std::string stext = generateNative(rops, {0, 14, 28, 42}, false, 56, sroles);
    const size_t svAt = stext.find("#define NATIVE_VOLUME_CASES");
    const std::string svLine = svAt == std::string::npos ? "" : stext.substr(svAt, stext.find('\n', svAt) - svAt);
    surface[0].parent = 0;
    const bool asParent = programRoles(rops, rmats, surface, 3, 56)[0] & ROLE_VOLUME;
    surface[0].parent = NONE, rmats[0].opaque = 8;
    const bool asFlagged = programRoles(rops, rmats, surface, 3, 56)[0] & ROLE_VOLUME;
    const bool narrow = !(sroles[0] & ROLE_VOLUME) && (sroles[0] & ROLE_SURFACE) && !has(svLine, "native0(")
        && has(svLine, "native28(") && asParent && asFlagged;
    const auto bit = [](unsigned c) { return 1ULL << (c & 63); };
    const uint64_t denseOnly = bit(DENSE) | bit(SUBSURFACE), varying = bit(MEDIUM) | bit(DENSE) | bit(CAMERA_MEDIUM);
    const bool wavePolicy = !waveInterpreterApart((1ULL << 51) - 1, denseOnly)
        && !waveInterpreterApart((1ULL << 44) - 1, varying)
        && waveInterpreterApart((1ULL << 45) - 1, varying)
        && waveInterpreterApart((1ULL << 50) - 1, varying | bit(MANIFOLD));
    std::printf("wave interpreter-apart requires varying media and >=48 ops: %s\n", wavePolicy ? "yes" : "no  FAILED");
    std::printf("roles kept as values change and volumes nest: %s\n", steady ? "yes" : "no  FAILED");
    std::printf("dynamic surface excluded from volume role unless volume-linked: %s\n", narrow ? "yes" : "no  FAILED");
    std::printf("native cases split by call-site role: %s\n", split ? "yes" : "no  FAILED");
    // NOISE3 emits op_NOISE3 with its 4 stack operands (p0, p1, p2, params)
    std::vector<Op> n3(18, Op{});
    for (unsigned k = 0; k < 16; ++k) n3[k].code = PUSH;
    n3[16].code = NOISE3;
    const std::string n3text = generateNative(n3, {0}, false, 18);
    const bool noise3 = has(n3text, "op_NOISE3(") && has(n3text, "native0(");
    std::printf("NOISE3 emits native op_NOISE3: %s\n", noise3 ? "yes" : "no  FAILED");
    // Mipmap halving matches scalar reference bit-for-bit across all 4 formats, sRGB/linear, and odd/1D/large sizes
    const auto refHalved = [](const std::vector<char>& above, unsigned width, unsigned height, unsigned form, bool srgb) {
        const unsigned w = std::max(width / 2, 1u), h = std::max(height / 2, 1u), sizes[] = {16, 4, 8, 8};
        std::vector<char> out(size_t(w) * h * sizes[form]);
        auto dec = [](int k) { return k / 255.0f <= 0.04045f ? k / 255.0f / 12.92f : std::pow((k / 255.0f + 0.055f) / 1.055f, 2.4f); };
        auto rd = [&](size_t i, int c) -> float {
            if (form == 0) return ((const float*)above.data())[4 * i + c];
            if (form == 2) return float(((const _Float16*)above.data())[4 * i + c]);
            if (form == 3) return ((const uint16_t*)above.data())[4 * i + c] / 65535.0f;
            const unsigned char b = above[4 * i + c];
            return srgb && c < 3 ? dec(b) : b / 255.0f;
        };
        for (unsigned y = 0; y < h; ++y) for (unsigned x = 0; x < w; ++x) for (int c = 0; c < 4; ++c) {
            const unsigned x0 = std::min(2 * x, width - 1), x1 = std::min(2 * x + 1, width - 1);
            const unsigned y0 = std::min(2 * y, height - 1), y1 = std::min(2 * y + 1, height - 1);
            float v = (rd(size_t(y0) * width + x0, c) + rd(size_t(y0) * width + x1, c) + rd(size_t(y1) * width + x0, c) + rd(size_t(y1) * width + x1, c)) / 4;
            const size_t i = 4 * (size_t(y) * w + x) + c;
            if (form == 0) ((float*)out.data())[i] = v;
            else if (form == 2) ((_Float16*)out.data())[i] = _Float16(v);
            else if (form == 3) ((uint16_t*)out.data())[i] = uint16_t(std::lround(v * 65535));
            else {
                if (srgb && c < 3) v = v <= 0.0031308f ? v * 12.92f : 1.055f * std::pow(v, 1 / 2.4f) - 0.055f;
                out[i] = char(std::lround(std::clamp(v, 0.0f, 1.0f) * 255));
            }
        }
        return out;
    };
    bool mips = true;
    std::mt19937 rng(42);
    for (const auto [W, H] : {std::pair{1u, 1u}, {1u, 5u}, {7u, 1u}, {13u, 11u}, {256u, 128u}}) {
        for (unsigned form = 0; form < 4; ++form) for (bool srgb : {false, true}) {
            if (form != 1 && srgb) continue;
            const unsigned sizes[] = {16, 4, 8, 8};
            std::vector<char> buf(size_t(W) * H * sizes[form]);
            if (form == 0) for (size_t i = 0; i < size_t(W) * H * 4; ++i) ((float*)buf.data())[i] = (rng() % 1000) / 1000.0f;
            else if (form == 2) for (size_t i = 0; i < size_t(W) * H * 4; ++i) ((_Float16*)buf.data())[i] = _Float16((rng() % 1000) / 1000.0f);
            else for (char& b : buf) b = char(rng());
            if (halved(buf, W, H, form, srgb) != refHalved(buf, W, H, form, srgb)) mips = false;
        }
    }
    std::printf("halved mipmaps match scalar reference bit-for-bit: %s\n", mips ? "yes" : "no  FAILED");
    // Zero-factor guard skips pure expensive MULTIPLY RHS when LHS is zero, and declines if RHS leaks a live slot
    std::vector<Op> gops(20, Op{});
    for (unsigned k = 0; k < 12; ++k) gops[k].code = PUSH;
    gops[12].code = POSITION, gops[13].code = PUSH, gops[14].code = PUSH, gops[15].code = PUSH;
    gops[16].code = NOISE | KEEP, gops[17].code = MULTIPLY, gops[18].code = PUSH;
    const std::string gYes = generateNative(gops, {0}, false, 20);
    std::vector<Op> gleak = gops;
    gleak[18].code = LOAD, gleak[18].texel = 0;
    const std::string gNo = generateNative(gleak, {0}, false, 20);
    const bool guarded = has(gYes, "if (") && has(gYes, "op_NOISE(") && !has(gNo, "if (");
    std::printf("zero-factor guard wraps pure expensive RHS only: %s\n", guarded ? "yes" : "no  FAILED");
    return !same || !sun || !bounded || !covered || !dynamic || !split || !steady || !narrow || !wavePolicy || !noise3 || !mips
        || !guarded;
}
