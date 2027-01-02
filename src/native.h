#pragma once
// Native programs: a scene's chosen material programs as straight-line CUDA, each step the interpreter's own with its
// code and fields as literals, so the compiler folds its switch and keeps the stack in registers. They are compiled
// with the renderer's source by NVRTC in a helper process, off the frames; the interpreter renders until they swap in.
#include "shaders/renderer.h"
constexpr unsigned DYNAMIC = 1u << 25; // Payload changes by frame; native code reads it from scene.ops
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <mutex>
#include <regex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>
#include <dlfcn.h>
#include <fcntl.h>
#include <malloc.h>
#include <sys/file.h>
#include <unistd.h>

// Every program of the steps' first rows, by its first step
inline std::vector<unsigned> everyProgram(const std::vector<Op>& ops, size_t rows) {
    std::vector<unsigned> starts;
    for (unsigned start = 0, at = 0; at < rows; ++at) if (!ops[at].code) starts.push_back(start), start = at + 1;
    return starts;
}
// What a program's calls cost, by its first step: their number times its length
inline double callCost(const std::vector<Op>& ops, const std::vector<unsigned>& calls, unsigned start) {
    unsigned end = start;
    for (; ops[end].code; ++end) {}
    return double(calls[start]) * (end - start);
}
// The programs worth native code: by shade()'s calls at the hot call sites times their length, the fewest covering
// 99 %; of few steps all, met yet or not, so that no hit needs the interpreter's code beside it
constexpr size_t NATIVE_WHOLE = 512;
inline std::vector<unsigned> chooseNative(const std::vector<Op>& ops, const std::vector<unsigned>& calls) {
    if (calls.size() <= NATIVE_WHOLE) return everyProgram(ops, calls.size());
    std::vector<std::pair<double, unsigned>> costs;
    double total = 0;
    for (unsigned start = 0; start < calls.size(); ++start) {
        if (!calls[start]) continue;
        costs.push_back({callCost(ops, calls, start), start}), total += costs.back().first;
    }
    std::sort(costs.rbegin(), costs.rend());
    std::vector<unsigned> chosen;
    double covered = 0;
    for (const auto& [cost, start] : costs) {
        if (covered >= 0.99 * total) break;
        chosen.push_back(start), covered += cost;
    }
    std::sort(chosen.begin(), chosen.end()); // In the steps' order, not by cost: the same programs, the same source
    return chosen;
}

// How the generator writes each step: kind, the values it pops and the arguments before them (x the point, c its code,
// o its fields); a step without an entry leaves its program to the interpreter
struct Emitter { unsigned code; const char* name; char kind; int pops; const char* lead; };
#define E(code, kind, pops, lead) {code, #code, kind, pops, lead}
constexpr Emitter EMITTERS[] = {E(PUSH, 'p', 0, ""), E(LOAD, 'l', 0, ""), E(SHIFT, 'h', 0, ""),
    E(SHIFTED, 'H', 0, ""), E(CAMERA_POINT, 'c', 0, ""), E(WINDOW, 'c', 0, ""),
    E(SPECULAR, 'm', 0, ""), E(TRANSLUCENT, 'm', 0, ""), E(SHEEN, 'm', 0, ""), E(ANISOTROPIC, 'm', 0, ""),
    E(PHASE, 'm', 0, ""), E(VELVET, 'm', 0, ""), E(TOON, 'm', 0, ""), E(DISPERSION, 'm', 0, ""), E(COAT, 'm', 0, ""),
    E(CLOSURES, 'm', 0, ""), E(DENSE, 'm', 0, ""), E(ROUGH_GLASS, 'm', 0, ""), E(METAL, 'm', 0, ""),
    E(MIXED_METAL, 'm', 0, ""), E(RAY_LENGTH, 'm', 0, ""), E(ROUGH_DIFFUSE, 'm', 0, ""),
    E(UV, 'f', 0, "x"), E(GENERATED, 'f', 0, "x"), E(OBJECT, 'f', 0, "x"), E(VERTEX_COLOR, 'f', 0, "x"),
    E(SUBSURFACE, 'm', 0, ""),
    E(VERTEX_ALPHA, 'f', 0, "x"), E(NORMAL, 'f', 0, "x"), E(POSITION, 'f', 0, "x"), E(INCOMING, 'f', 0, "x"),
    E(BACKFACING, 'f', 0, "x"), E(ADD, 'b', 2, ""), E(SUBTRACT, 'b', 2, ""), E(MULTIPLY, 'b', 2, ""),
    E(DOT_PRODUCT, 'b', 2, ""), E(MAXIMUM, 'b', 2, ""), E(LOGARITHM, 'b', 2, ""), E(DIVIDE, 'b', 2, ""),
    E(POWER, 'b', 2, ""), E(MINIMUM, 'b', 2, ""), E(LESS_THAN, 'b', 2, ""), E(MODULO, 'b', 2, ""),
    E(ARCTAN2, 'b', 2, ""), E(CROSS_PRODUCT, 'b', 2, ""), E(EXPONENT, 'f', 1, ""), E(FLOOR, 'f', 1, ""),
    E(SINE, 'f', 1, ""), E(COSINE, 'f', 1, ""), E(TANGENT, 'f', 1, ""), E(ARCSINE, 'f', 1, ""),
    E(ARCCOSINE, 'f', 1, ""), E(ARCTANGENT, 'f', 1, ""), E(SINH, 'f', 1, ""), E(COSH, 'f', 1, ""),
    E(TANH, 'f', 1, ""), E(RGB_TO_HSV, 'f', 1, ""), E(HSV_TO_RGB, 'f', 1, ""), E(RGB_TO_HSL, 'f', 1, ""),
    E(HSL_TO_RGB, 'f', 1, ""), E(MIRROR_BALL, 'f', 1, ""), E(SNAP, 'f', 2, ""), E(BOX, 'f', 2, ""),
    E(MAGIC, 'f', 2, ""), E(WHITE_NOISE, 'f', 2, ""), E(DIELECTRIC, 'f', 2, ""), E(MULTIPLY_ADD, 'f', 3, ""),
    E(SELECT, 'f', 3, ""), E(ROTATE, 'f', 3, ""), E(BRICK, 'f', 4, ""), E(NOISE, 'f', 4, ""),
    E(VORONOI, 'f', 5, ""), E(HAIR, 'f', 1, "x"), E(OBJECT_INFO, 'f', 1, "x"), E(INSTANCER, 'f', 1, "x"),
    E(LIGHT_PATH, 'f', 1, "x"), E(NORMAL_MAP, 'f', 1, "x"), E(TRANSFORM, 'f', 2, "x"), E(BUMP, 'f', 5, "x"),
    E(OCCLUSION, 'f', 2, "x"), E(THIN, 'm', 0, ""), E(LAYERED, 'f', 6, "x"), E(NOISE3, 'f', 4, ""),
    E(BAKED, 'f', 1, "xo"), E(GRID, 'f', 1, "xo"), E(EQUIRECTANGULAR, 'f', 1, "o"), E(IMAGE, 'i', 1, "xco"),
    E(ALPHA, 'i', 1, "xco"), E(IMAGE_LINEAR, 'i', 1, "xco"), E(ALPHA_LINEAR, 'i', 1, "xco"),
    E(IMAGE_CUBIC, 'i', 1, "xco"), E(ALPHA_CUBIC, 'i', 1, "xco"), E(IES, 'f', 1, "xo")};
#undef E

inline bool expensiveOp(unsigned code) {
    return code == NOISE || code == GRID || code == VORONOI || code == NOISE_EXTRA || code == BRICK || code == MAGIC
        || code == IMAGE || code == ALPHA || code == IMAGE_LINEAR || code == ALPHA_LINEAR || code == IMAGE_CUBIC
        || code == ALPHA_CUBIC;
}
inline bool guardSafeOp(const Op& op, bool loaded) {
    const unsigned word = op.code, code = word & CODE;
    switch (code) {
        case PUSH: case LOAD: case UV: case GENERATED: case OBJECT: case NORMAL: case POSITION: case INCOMING:
        case BACKFACING: case ADD: case SUBTRACT: case MULTIPLY: case DOT_PRODUCT: case MAXIMUM: case MINIMUM:
        case MULTIPLY_ADD: case SELECT: case LESS_THAN: case FLOOR: case MODULO: case SINE: case COSINE:
        case ARCSINE: case ARCCOSINE: case ARCTANGENT: case ARCTAN2: case CROSS_PRODUCT:
        case NOISE: case GRID: case VORONOI: case BRICK: case MAGIC: case WHITE_NOISE:
        case IMAGE: case ALPHA: case IMAGE_LINEAR: case ALPHA_LINEAR: case IMAGE_CUBIC: case ALPHA_CUBIC:
            return true;
        case DIVIDE:
            return !loaded && (word & IMMEDIATE) && !(word & LEFT) && !(word & DYNAMIC)
                && op.value.x * op.value.x >= 1e-12f && op.value.y * op.value.y >= 1e-12f
                && op.value.z * op.value.z >= 1e-12f;
        default: return false;
    }
}

// A program as straight-line CUDA: the stack simulated here, each value a const of its step's op function, a literal
// read from a constant array of the steps' words, which the compiler folds (loaded, an identity check's: from the
// scene as the interpreter reads them, none folded); then the Surface as shade() reads the stack. Empty if a step has
// no emitter.
inline std::string nativeProgram(const std::vector<Op>& ops, unsigned start, bool loaded) {
    unsigned end = start;
    for (; ops[end].code; ++end) {}
    const unsigned len = end - start;
    // Pre-pass: track stack depths to find pure, finite, non-leaking expensive MULTIPLY RHS subtrees that can be
    // skipped whenever the already-evaluated LHS factor is zero
    std::vector<int> depthBefore(len, 0), minDepth(len, 0);
    std::vector<unsigned> guardEnd(len, 0);
    {
        int d = 0;
        bool ok = true;
        for (unsigned i = 0; i < len && ok; ++i) {
            const unsigned word = ops[start + i].code, code = word & CODE;
            const Emitter* e = std::find_if(std::begin(EMITTERS), std::end(EMITTERS),
                [&](const Emitter& e) { return e.code == code; });
            const int pops = e == std::end(EMITTERS) ? 0 : e->kind == 'b'
                ? 2 - int(bool(word & IMMEDIATE)) - int(bool(word & FROM)) : e->kind == 'H' ? 1 : e->pops;
            if (e == std::end(EMITTERS) || d < pops) { ok = false; break; }
            depthBefore[i] = d;
            minDepth[i] = d - pops;
            d += (e->kind == 'm' || e->kind == 'h' || e->kind == 'H' ? 0 : 1) - pops;
        }
        for (unsigned m = 0; ok && m < len; ++m) {
            const unsigned word = ops[start + m].code;
            if ((word & CODE) != MULTIPLY || (word & (IMMEDIATE | FROM))) continue;
            const int d0 = depthBefore[m] - 1;
            if (d0 < 1) continue;
            unsigned s0 = m;
            bool hasExpensive = false, safe = true;
            unsigned written = 0;
            while (s0 > 0) {
                --s0;
                if (!guardSafeOp(ops[start + s0], loaded) || minDepth[s0] < d0) { safe = false; break; }
                const unsigned sw = ops[start + s0].code;
                if (expensiveOp(sw & CODE)) hasExpensive = true;
                if (sw & KEEP) written |= 1u << (sw >> 13 & 31);
                if (depthBefore[s0] == d0) break;
            }
            if (!safe || !hasExpensive || depthBefore[s0] != d0) continue;
            for (unsigned s = 0; s < 32 && safe; ++s) if (written & (1u << s)) {
                for (unsigned k = m + 1; k < len; ++k) {
                    const unsigned kw = ops[start + k].code, kc = kw & CODE;
                    const bool rd = (kc == LOAD && ops[start + k].texel == s)
                        || ((kw & FROM) && ((kw >> 8 & 31) == s));
                    if (rd) { safe = false; break; }
                    if ((kw & KEEP) && ((kw >> 13 & 31) == s)) break;
                }
            }
            if (safe && guardEnd[s0] < m) guardEnd[s0] = m;
        }
    }
    std::vector<std::string> stack, saved(32); // The slots, as many as the interpreter's
    struct ActiveGuard { unsigned end; std::string res; std::vector<std::string> saved; };
    std::vector<ActiveGuard> guards;
    std::string body, rough = "0"; // The diffuse's roughness, beside the specular's where marked
    unsigned n = 0;
    const auto indent = [&] { return std::string(4 * (1 + guards.size()), ' '); };
    const auto value = [&](const std::string& e) {
        body += indent() + "const float3 v" + std::to_string(++n) + " = " + e + ";\n";
        return "v" + std::to_string(n);
    };
    const auto pop = [&] { std::string top = stack.back(); stack.pop_back(); return top; };
    for (unsigned at = start; at < end; ++at) {
        const unsigned idx = at - start;
        if (guardEnd[idx] && (guards.empty() || guardEnd[idx] < guards.back().end)) {
            const std::string lhs = stack.back(), res = "v" + std::to_string(++n);
            body += indent() + "float3 " + res + " = make_float3(0, 0, 0);\n" + indent() + "if (" + lhs
                + ".x != 0.0f || " + lhs + ".y != 0.0f || " + lhs + ".z != 0.0f) {\n";
            guards.push_back({guardEnd[idx], res, saved});
        }
        const unsigned word = ops[at].code, code = word & CODE;
        if (!guards.empty() && idx == guards.back().end) {
            const std::string b = pop(), a = pop();
            const ActiveGuard g = std::move(guards.back());
            body += indent() + g.res + " = op_MULTIPLY(" + a + ", " + b + ");\n";
            guards.pop_back(), saved = g.saved;
            body += indent() + "}\n";
            stack.push_back(g.res);
            if (word & KEEP) saved[word >> 13 & 31] = g.res;
            continue;
        }
        const Emitter* e = std::find_if(std::begin(EMITTERS), std::end(EMITTERS),
            [&](const Emitter& e) { return e.code == code; });
        // A binary step pops two less its own and its saved operand, as the interpreter's
        if (e == std::end(EMITTERS) || stack.size() < (e->kind == 'b' ? 2u - bool(word & IMMEDIATE) - bool(word & FROM)
            : unsigned(e->pops))) return {};
        const std::string own = !loaded && (word & DYNAMIC) ? "x.scene.ops[" + std::to_string(at) + "]"
            : "o[" + std::to_string(idx) + "]";
        if (code == ROUGH_DIFFUSE) rough = stack.back() + ".y";
        if (e->kind == 'p') stack.push_back(own + ".value");
        else if (e->kind == 'l' && saved[ops[at].texel].empty()) return {};
        else if (e->kind == 'l') stack.push_back(saved[ops[at].texel]);
        else if (e->kind == 'h') body += indent() + "op_SHIFT(x, " + stack.back() + ");\n";
        else if (e->kind == 'H') { std::string b = pop(); stack.back() = b; body += indent() + "op_SHIFTED(x);\n"; }
        else if (e->kind == 'c') stack.push_back(value("op_CAMERA_POINT(x, " + std::to_string(code) + ")"));
        else if (e->kind == 'b') {
            const bool imm = word & IMMEDIATE, from = word & FROM, left = word & LEFT, first = word & FIRST;
            const std::string slot = saved[word >> 8 & 31];
            if (from && slot.empty()) return {};
            const std::string b = imm && !left ? own + ".value" : from && !first ? slot : pop();
            const std::string a = imm && left ? own + ".value" : from && first ? slot : pop();
            stack.push_back(value(std::string("op_") + e->name + "(" + a + ", " + b + ")"));
        } else if (e->kind != 'm') {
            std::string args;
            for (const char* r = e->lead; *r; ++r)
                args += *r == 'x' ? "x, " : *r == 'c' ? std::to_string(code) + ", " : own + ", ";
            for (unsigned k = stack.size() - e->pops; k < stack.size(); ++k) args += stack[k] + ", ";
            stack.resize(stack.size() - e->pops);
            stack.push_back(value(std::string("op_") + (e->kind == 'i' ? "IMAGE" : e->name) + "("
                + args.substr(0, args.size() - 2) + ")"));
        }
        if (word & KEEP) saved[word >> 13 & 31] = stack.back();
    }
    const size_t d = stack.size();
    if (d < 13) return {};
    const std::string z = "make_float3(0, 0, 0)";
    const auto opt = [&](size_t i, const char* mark, size_t more, const char* f, const std::string& zero) {
        return d > more ? "used(" + std::string(mark) + ") ? " + stack[i] + f + " : " + zero : zero;
    };
    const std::string fields[] = {"normalize(" + stack[0] + ")", stack[1], stack[2] + ".x", stack[3] + ".x", stack[4],
        stack[5] + ".x", stack[6] + ".x", stack[7], stack[8] + ".x", stack[9] + ".x", stack[10], stack[11] + ".x",
        stack[12], opt(13, "TRANSLUCENT", 13, "", z), opt(14, "SHEEN", 15, "", z), opt(15, "SHEEN", 15, ".x", "0.5f"),
        opt(16, "ANISOTROPIC", 18, ".x", "0"), opt(17, "ANISOTROPIC", 18, ".x", "0"), opt(18, "ANISOTROPIC", 18, "", z),
        opt(19, "MEDIUM", 19, "", z), opt(20, "HAIR", 20, "", z), opt(21, "PHASE", 21, ".x", "0"),
        opt(22, "VELVET", 22, ".x", "0"), opt(23, "TOON", 23, "", z), opt(24, "DISPERSION) || used(THIN", 24, ".x", "0"),
        opt(25, "COAT", 27, "", "make_float3(0, 0.03f, 1.5f)"), opt(26, "COAT", 27, "", "make_float3(1, 1, 1)"),
        opt(27, "COAT", 27, "", z), rough};
    std::string text, words; // Each step as an Op, its fields' bits cast to its value's floats, as no word array read
    for (unsigned k = start; k < end; ++k) { // through an Op* may be (its loads folded by the compiler as undefined)
        char word[160];
        const bool dynamic = ops[k].code & DYNAMIC;
        std::snprintf(word, sizeof(word), "%s{%#xu, {{__builtin_bit_cast(float, %#xu), "
            "__builtin_bit_cast(float, %#xu), __builtin_bit_cast(float, %#xu)}}}", k > start ? ", " : "", ops[k].code,
            dynamic ? 0u : ops[k].texel, dynamic ? 0u : ops[k].width, dynamic ? 0u : ops[k].height), words += word;
    }
    if (!loaded) text = "static __device__ const Op native" + std::to_string(start) + "_[] = {" + words + "};\n";
    text += "static __device__ __forceinline__ Surface native" + std::to_string(start) + "(Shading& x) {\n    const Op* o = "
        + (loaded ? "x.scene.ops + " + std::to_string(start) : "native" + std::to_string(start) + "_")
        + ";\n" + body + "    return {";
    for (const std::string& field : fields) text += field + (&field == std::end(fields) - 1 ? "" : ", ");
    return text + "};\n}\n";
}

constexpr unsigned ROLE_SURFACE = 1, ROLE_EMISSION = 2, ROLE_VOLUME = 4, ROLE_WORLD = 8;
// Which hot call sites may invoke each program start: surfaces, triangle lights, varying/alone volumes, or world/lamps;
// dynamic programs join volumes only on volume-filling instances, volume parents, or materials carrying volume flags
inline std::vector<unsigned char> programRoles(const std::vector<Op>& ops, const std::vector<Material>& materials,
    const std::vector<Instance>& instances, unsigned count, size_t rows) {
    std::vector<unsigned char> roles(rows, 0), dynamic(rows + 1, 0); // Whether a step from there to its end is
    for (size_t k = rows; k-- > 0;) dynamic[k] = ops[k].code && (ops[k].code & DYNAMIC || dynamic[k + 1]);
    for (size_t k = 0; k < count && k < materials.size(); ++k) {
        const Material& m = materials[k];
        if (m.program < rows) roles[m.program] |= ROLE_SURFACE;
        if (m.emission < rows && (m.emitted > 0 || m.emission != m.program || dynamic[m.emission]))
            roles[m.emission] |= ROLE_EMISSION;
        if (m.program < rows && (m.opaque & (24 | VOLUME_ONLY))) roles[m.program] |= ROLE_VOLUME;
    }
    for (const Instance& inst : instances) {
        if (inst.world != LAMPS && (inst.majorant != 0 || inst.world == 1))
            for (unsigned j = 0; j < inst.count && inst.key + j < materials.size(); ++j) {
                const unsigned p = materials[inst.key + j].program;
                if (p < rows && (inst.majorant != 0 || dynamic[p])) roles[p] |= ROLE_VOLUME;
            }
        if (inst.parent != NONE && inst.parent < materials.size() && materials[inst.parent].program < rows)
            roles[materials[inst.parent].program] |= ROLE_VOLUME;
    }
    for (size_t k = count; k < materials.size(); ++k)
        if (materials[k].program < rows) roles[materials[k].program] |= ROLE_WORLD;
    return roles;
}
// The chosen programs' functions and shade()'s cases calling them, split by call-site role when given; those without
// one left to the interpreter; where every program of the steps' first rows has one, nothing past them
inline std::string generateNative(const std::vector<Op>& ops, const std::vector<unsigned>& chosen, bool loaded,
    size_t rows, const std::vector<unsigned char>& roles = {}) {
    std::string functions, cases = "#define NATIVE_CASES";
    const char* const roleNames[4] = {"NATIVE_SURFACE_CASES", "NATIVE_EMISSION_CASES", "NATIVE_VOLUME_CASES",
        "NATIVE_WORLD_CASES"};
    std::string roleCases[4];
    size_t written = 0, roleWritten[4] = {};
    for (int r = 0; r < 4; ++r) roleCases[r] = std::string("#define ") + roleNames[r];
    for (const unsigned start : chosen) {
        if (const std::string program = nativeProgram(ops, start, loaded); !program.empty()) {
            const std::string arm = " case " + std::to_string(start) + ": return native" + std::to_string(start) + "(x);";
            functions += program, ++written, cases += arm;
            if (!roles.empty() && start < roles.size())
                for (int r = 0; r < 4; ++r)
                    if (roles[start] & (1u << r)) roleCases[r] += arm, ++roleWritten[r];
        }
    }
    const bool complete = written == everyProgram(ops, rows).size();
    if (complete) cases += " default: __builtin_unreachable();";
    std::string out = functions + cases + "\n";
    for (int r = 0; r < 4; ++r) {
        if (roles.empty()) out += roleCases[r] + " NATIVE_CASES\n";
        else out += roleCases[r] + (complete && roleWritten[r] ? " default: __builtin_unreachable();" : "") + "\n";
    }
    return out;
}
// Steps' bytes for native keying, with dynamic payloads zeroed so animated values keep one key; static scenes match raw
inline std::string maskedSteps(const Op* ops, size_t rows) {
    std::string bytes((const char*)ops, rows * sizeof(Op));
    Op* const out = (Op*)bytes.data();
    for (size_t k = 0; k < rows; ++k) if (out[k].code & DYNAMIC) out[k].texel = out[k].width = out[k].height = 0;
    return bytes;
}
// Whether two step lists compile to the exact same native programs (same codes and static payloads)
inline bool sameNative(const std::vector<Op>& a, const std::vector<Op>& b) {
    if (a.size() != b.size()) return false;
    for (size_t k = 0; k < a.size(); ++k) {
        if (a[k].code != b[k].code) return false;
        if (!(a[k].code & DYNAMIC) && (a[k].texel != b[k].texel || a[k].width != b[k].width
            || a[k].height != b[k].height)) return false;
    }
    return true;
}

// Where the add-on ships what the helper compiles with: beside the renderer's binary
inline std::string nativeDirectory() {
    return std::filesystem::read_symlink("/proc/self/exe").parent_path() / "native";
}

inline std::string read(const std::string& path) { // A file's bytes, none where it is not read
    std::string text;
    if (FILE* file = std::fopen(path.c_str(), "rb")) {
        char buffer[1 << 16];
        for (size_t n; (n = std::fread(buffer, 1, sizeof(buffer), file));) text.append(buffer, n);
        std::fclose(file);
    }
    return text;
}

// The driver's version, whose OptiX compiles a stored PTX's modules and alone finds them in its cache: what the mark
// beside the PTX holds once they are there, empty on a system not telling it
inline std::string driverVersion() { return read("/sys/module/nvidia/version"); }
inline bool translated(const std::string& cached) { // Whether the PTX is stored, this driver's modules marked cached
    return std::filesystem::exists(cached) && std::filesystem::exists(cached + ".modules")
        && read(cached + ".modules") == driverVersion();
}

// Whether a file of the cache's directory is the add-on's, of any version, by its name, as the pattern has it, and by
// its bytes: a PTX of renderer.cu's names, or a Vulkan cache's header after the key before it (optix_stubs.h)
inline bool flexFile(const std::filesystem::path& path, const char* pattern) {
    if (!std::regex_match(path.filename().string(), std::regex(pattern))) return false;
    std::string head(4096, 0);
    std::ifstream(path, std::ios::binary).read(head.data(), head.size());
    return head.find("renderer_cu") != std::string::npos
        || head.compare(8, 8, std::string("\x20\0\0\0\1\0\0\0", 8)) == 0;
}
// The native sets of the cache's directory (each a PTX, its halves and its mark) bounded, those of every version of the
// add-on together, as an earlier one's are else left for good once it is gone: the longest unused go until the rest take
// limit bytes, none used within a day, as by another Blender of another version, nor held by a helper or a renderer. A
// set's use is its files' latest time, the mark's renewed as a renderer takes it. With them go the files a renderer or
// helper ended while writing left a day ago or more, its pid in their names
constexpr const char* NATIVE_SET = "flex-native-bounded-";
constexpr const char* SET_NAMES = "flex-native-(bounded-)?[0-9a-f]{16}\\.ptx"; // An earlier version's too
constexpr const char* UNFINISHED = "(flex-native-(bounded-)?[0-9a-f]{16}\\.ptx(\\.regen|\\.wave)?|"
    "flex-vulkan(-bdpt)?\\.bin(\\.[0-9]+\\.helper)?)\\.[0-9]+|flex-vulkan\\.bin\\.[0-9]+\\.helper|"
    "flex-native-(bounded-)?[0-9a-f]{16}\\.ptx\\.failed(\\.[0-9]+)?";
constexpr size_t NATIVE_BYTES = size_t(2) << 30;
inline void boundNative(const std::string& directory, size_t limit) {
    struct Set { std::filesystem::file_time_type used; std::string ptx; size_t bytes; };
    std::vector<Set> sets;
    size_t total = 0;
    std::error_code absent;
    const auto recent = std::filesystem::file_time_type::clock::now() - std::chrono::hours(24);
    const char* const parts[] = {".modules", "", ".regen", ".wave", ".failed"}; // Its mark first, by which one takes it
    for (const auto& entry : std::filesystem::directory_iterator(directory, absent)) {
        if (flexFile(entry.path(), UNFINISHED) && entry.last_write_time(absent) < recent)
            std::filesystem::remove(entry.path(), absent);
        if (!flexFile(entry.path(), SET_NAMES)) continue;
        Set set{std::filesystem::file_time_type::min(), entry.path(), 0};
        for (const char* part : parts) {
            const size_t bytes = std::filesystem::file_size(set.ptx + part, absent);
            if (absent) continue;
            set.bytes += bytes;
            set.used = std::max(set.used, std::filesystem::last_write_time(set.ptx + part, absent));
        }
        sets.push_back(set), total += set.bytes;
    }
    std::sort(sets.begin(), sets.end(), [](const Set& a, const Set& b) { return a.used < b.used; });
    for (const Set& set : sets) {
        if (total <= limit || set.used > recent) return;
        const int lock = open((set.ptx + ".lock").c_str(), O_CREAT | O_RDWR, 0644); // A helper's
        const int taken = open(set.ptx.c_str(), O_RDONLY); // A renderer's
        if (lock >= 0 && taken >= 0 && !flock(lock, LOCK_EX | LOCK_NB) && !flock(taken, LOCK_EX | LOCK_NB)) {
            for (const char* part : parts) std::filesystem::remove(set.ptx + part, absent);
            total -= set.bytes;
        }
        for (const int file : {lock, taken}) if (file >= 0) close(file);
    }
}

// What a native PTX is compiled from besides its programs, which its place in the cache is keyed by too: the shipped
// sources and headers, NVRTC by its size, and the native compile policy version
constexpr unsigned NATIVE_BUILD_VERSION = 2;
constexpr int INTERPRETER_APART_OPS = 48;
inline bool waveInterpreterApart(uint64_t mask0, uint64_t mask1) {
    const bool varying = (MEDIUM < 64 ? mask0 : mask1) >> (MEDIUM & 63) & 1;
    return varying && std::popcount(mask0) + std::popcount(mask1) >= INTERPRETER_APART_OPS;
}
inline std::string nativeBuild() {
    std::vector<std::filesystem::path> paths; // In order, so that the key is the same whatever the directory's
    std::error_code ignored;
    for (const auto& entry : std::filesystem::recursive_directory_iterator(nativeDirectory(), ignored))
        if (entry.is_regular_file()) paths.push_back(entry.path());
    std::sort(paths.begin(), paths.end());
    std::string build = "v" + std::to_string(NATIVE_BUILD_VERSION) + "\n";
    for (const auto& path : paths) {
        build += std::to_string(std::filesystem::file_size(path, ignored)) + "\n";
        if (path.filename().string().find(".so") == std::string::npos) build += read(path);
    }
    return build;
}

// What the latest views chose, 256 lines at most, each of a key: a scene's steps, a native set of them and its
// programs, so that the next renderer of the scene takes a set that covers its own first launch's calls from its second
// launch on, where they would first be counted for NATIVE_AFTER; its last rendered view and that one's set; or a view's
// ReSTIR mode and size and how its trial of waves ended
constexpr const char* NATIVE_VIEWS = "/flex-native-views";
inline std::string viewed(const std::string& directory, const std::string& view) {
    const std::string views = read(directory + NATIVE_VIEWS);
    const size_t at = views.find(view + ' ');
    const size_t set = at + view.size() + 1;
    return at == std::string::npos ? "" : views.substr(set, views.find('\n', at) - set);
}
// Its line in place of the key's last one, or with programs of the key's last one of the same set
inline void keepView(const std::string& directory, const std::string& view, const std::string& set,
    const std::vector<unsigned>& programs = {}) {
    std::string kept = view + ' ' + set, line;
    const std::string same = programs.empty() ? view + ' ' : kept + ' ';
    for (const unsigned program : programs) kept += ' ' + std::to_string(program);
    kept += '\n';
    std::istringstream views(read(directory + NATIVE_VIEWS));
    if (views.str().starts_with(kept)) return;
    for (unsigned k = 1; k < 256 && std::getline(views, line);) if (line.rfind(same, 0)) kept += line + '\n', ++k;
    const std::string whole = directory + NATIVE_VIEWS + '.' + std::to_string(getpid()); // Written whole, then renamed
    std::ofstream(whole, std::ios::binary) << kept;
    std::error_code ignored;
    std::filesystem::rename(whole, directory + NATIVE_VIEWS, ignored);
}
// What the calls of the steps' programs cost: each program's times its length
inline double callCost(const std::vector<Op>& ops, const std::vector<unsigned>& calls) {
    double cost = 0;
    for (unsigned start = 0, at = 0; at < calls.size(); ++at)
        if (!ops[at].code) cost += double(calls[start]) * (at - start), start = at + 1;
    return cost;
}
// The set of the scene's lines whose programs cover the most of the calls' cost, 98 % at least (chooseNative takes
// 99 %, of which another view of a scene keeps all but a little), its modules cached: none empty
inline std::string covering(const std::string& directory, const std::string& scene, const std::vector<Op>& ops,
    const std::vector<unsigned>& calls) {
    std::istringstream views(read(directory + NATIVE_VIEWS));
    std::string line, best;
    double most = 0.98;
    const double total = callCost(ops, calls);
    while (std::getline(views, line)) if (line.starts_with(scene + ' ')) {
        std::istringstream words(line.substr(scene.size() + 1));
        std::string set;
        double covered = 0;
        words >> set;
        for (unsigned program; words >> program;)
            if (program < calls.size() && calls[program]) covered += callCost(ops, calls, program);
        if (total > 0 && covered >= most * total && translated(directory + "/" + set))
            best = set, most = covered / total;
    }
    return best;
}

// The helper process: renderer.cu shipped beside the binary, with dir/native.cuh, which it removes once read, through
// NVRTC into the cache's file, written whole under a name of its own first, so another renderer may read it at once;
// then its module (main()). It outlives its renderer, so a scene ended before its compile finds both cached next time,
// and exits once done. Extended as the scene's module is. Without NVRTC (libnvrtc beside it), none: the scene keeps
// the interpreter. The regenerating module's half (REGEN_MODULE) beside it on a thread of its own, cached first under
// the name's .regen, none where it fails, with the compiler's words under .failed, which the renderer tells. Of a view
// traced bidirectionally that half is BDPT_MODULE's in its place, and none of waves
inline int compileNative(const char* dir, bool extended, bool bidirectional, const char* cached, const char* ops0,
    const char* ops1) {
    const std::string here = nativeDirectory();
    const std::string source = read(here + "/renderer.cu"), cases = read(std::string(dir) + "/native.cuh");
    std::filesystem::remove_all(dir); // Read, so removed on any outcome
    std::vector<void*> loaded; // Unloaded as it returns, with what NVRTC held, so that a helper waiting on holds little
    for (const auto& entry : std::filesystem::directory_iterator(here)) // Its builtins first, which it opens by name
        if (entry.path().filename().string().starts_with("libnvrtc-builtins.so"))
            if (void* builtins = dlopen(entry.path().c_str(), RTLD_NOW | RTLD_GLOBAL)) loaded.push_back(builtins);
    void* nvrtc = dlopen((here + "/libnvrtc.so.13").c_str(), RTLD_NOW);
    if (!nvrtc) return 1;
    using Create = int (*)(void**, const char*, const char*, int, const char* const*, const char* const*);
    using Compile = int (*)(void*, int, const char* const*);
    using Size = int (*)(void*, size_t*);
    using Get = int (*)(void*, char*);
    const auto create = (Create)dlsym(nvrtc, "nvrtcCreateProgram");
    const auto compile = (Compile)dlsym(nvrtc, "nvrtcCompileProgram");
    const auto size = (Size)dlsym(nvrtc, "nvrtcGetPTXSize");
    const auto get = (Get)dlsym(nvrtc, "nvrtcGetPTX");
    const auto logged = (Size)dlsym(nvrtc, "nvrtcGetProgramLogSize");
    const auto log = (Get)dlsym(nvrtc, "nvrtcGetProgramLog");
    const auto destroy = (int (*)(void**))dlsym(nvrtc, "nvrtcDestroyProgram");
    std::string failures; // What the compiler says of the halves that fail, their first error's lines
    const char* header = cases.c_str();
    const char* name = "native.cuh";
    if (source.empty()) return 1;
    const std::string include = "-I" + here, define0 = "-DNATIVE_OPS0=" + std::string(ops0) + "ULL",
        define1 = "-DNATIVE_OPS1=" + std::string(ops1) + "ULL"; // The Makefile's PTXFLAGS, the scene's steps native
    std::vector<const char*> options = {"-std=c++20", "-arch=compute_75", "--use_fast_math", "-rdc=true",
        include.c_str(), "-DNATIVE", define0.c_str(), define1.c_str(), "-DINFINITY=__int_as_float(0x7f800000)",
        "-DNAN=__int_as_float(0x7fc00000)"};
    if (extended) options.push_back("-DEXTENDED");
    const uint64_t mask0 = std::strtoull(ops0, nullptr, 10), mask1 = std::strtoull(ops1, nullptr, 10);
    if (mask1 >> (MAPPED_CASTER & 63) & 1) // The derivatives of a
        options.push_back("-DMAPPED_CASTERS"); // caster's mapped normal
    const bool casters = (MANIFOLD < 64 ? mask0 : mask1) >> (MANIFOLD & 63) & 1;
    if (casters) options.push_back("-DCASTERS");
    // Keep the shading interpreter out of line in the main ReSTIR/non-wave and the bidirectional native modules when
    // manifold casters and a large op set blow up local stack, and in WAVE_MODULE when varying media (MEDIUM) and a
    // large op set do: threshold 48 is drawn between classroom+ball (pop=45, +1.62%) and reef (pop=51/52), keeping
    // non-varying scenes like monster (pop=52, +1.34% regressed when apart) inline and byte-identical
    const bool largeOps = std::popcount(mask0) + std::popcount(mask1) >= INTERPRETER_APART_OPS;
    const bool mainApart = casters && largeOps;
    const bool waveApart = waveInterpreterApart(mask0, mask1);
    if (std::getenv("FLEX_NATIVE_EXACT")) options.push_back("--fmad=false"); // An identity check's, as its build
    const auto half = [&](const char* module, bool apart = false) { // Its PTX, of the module's define given (none:
        std::vector<const char*> these = options; // the scene's), empty where it fails
        if (module) these.push_back(module);
        if (apart) these.push_back("-DINTERPRETER_APART");
        void* program;
        size_t bytes = 0;
        if (create(&program, source.c_str(), "renderer.cu", 1, &header, &name)) return std::string();
        std::string ptx;
        if (!compile(program, these.size(), these.data()) && !size(program, &bytes) && bytes)
            ptx.resize(bytes), get(program, ptx.data());
        else if (!logged(program, &bytes) && bytes) {
            std::string said(bytes, 0);
            log(program, said.data());
            failures += said.substr(std::min(said.find("error"), said.size()), 400) + "\n";
        }
        destroy(&program);
        return ptx;
    };
    const auto store = [&](const std::string& ptx, const std::string& path) {
        const std::string partial = path + "." + std::to_string(getpid());
        FILE* file = std::fopen(partial.c_str(), "wb");
        const bool whole = file && std::fwrite(ptx.data(), 1, ptx.size() - 1, file) == ptx.size() - 1;
        if (!file || std::fclose(file) || !whole || std::rename(partial.c_str(), path.c_str()))
            return std::remove(partial.c_str()), false;
        return true;
    };
    // Halves compiled sequentially to avoid parallel NVRTC CPU/RAM spikes; always emit .regen so cached keys work
    // under both ReSTIR on and off
    const std::string ptx = half(nullptr, mainApart);
    const std::string regen = !ptx.empty() ? half(bidirectional ? "-DBDPT_MODULE" : "-DREGEN_MODULE",
        bidirectional && mainApart) : std::string();
    const std::string wave = !ptx.empty() && !bidirectional ? half("-DWAVE_MODULE", waveApart) : std::string();
    dlclose(nvrtc);
    for (void* builtins : loaded) dlclose(builtins);
    malloc_trim(0); // The compiles' freed heap given back
    failures.empty() ? (void)std::remove((std::string(cached) + ".failed").c_str())
        : (void)store(failures, std::string(cached) + ".failed"); // For its renderer to tell
    if (ptx.empty()) return 1;
    if (!regen.empty()) store(regen, std::string(cached) + ".regen");
    if (!wave.empty()) store(wave, std::string(cached) + ".wave"); // Compiled by a renderer alone, as it wants waves
    return store(ptx, cached) ? 0 : 1;
}
