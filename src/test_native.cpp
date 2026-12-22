// A scene's native programs keep one source whatever order their costs rank them in, so that one scene's programs keep
// one PTX: two programs of 13 fields (at 0 pushes alone, at 14 pushes and a multiply), their calls in either order
#include "native.h"
#include "environment.h"
#include <cstdio>
#include <fstream>
int main() {
    std::vector<Op> ops(29, Op{});
    for (unsigned k = 0; k < 13; ++k) ops[k].code = ops[14 + k].code = PUSH;
    ops[27].code = MULTIPLY | IMMEDIATE;
    std::vector<unsigned> first(29), second(29);
    first[0] = second[14] = 10, first[14] = second[0] = 9;
    const std::string a = generateNative(ops, chooseNative(ops, first), false);
    const std::string b = generateNative(ops, chooseNative(ops, second), false);
    const bool same = a == b && a.find("native14") != std::string::npos;
    std::printf("native source of the same programs in two cost orders: %s\n", same ? "one" : "two  FAILED");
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
    // nor one used within a day, over the limit or not; an earlier version's are neither counted nor removed
    using Clock = std::filesystem::file_time_type::clock;
    char directory[] = "/tmp/flex-bound-XXXXXX";
    const std::string sets = std::string(mkdtemp(directory)) + "/" + NATIVE_SET;
    const std::string held = sets + "held.ptx", used = sets + "used.ptx";
    const std::string ptxs[] = {directory + std::string("/flex-native-0.ptx"), held, used, sets + "3.ptx",
        sets + "2.ptx"};
    const char* const parts[] = {"", ".regen", ".wave", ".modules"};
    for (unsigned days = 6; const std::string& ptx : ptxs) {
        for (const char* part : parts) {
            std::ofstream(ptx + part) << std::string(250, ' ');
            std::filesystem::last_write_time(ptx + part, Clock::now() - std::chrono::hours(24 * days));
        }
        --days;
    }
    std::filesystem::last_write_time(used + ".modules", Clock::now()); // As a renderer takes it
    flock(open((held + ".lock").c_str(), O_CREAT | O_RDWR, 0644), LOCK_EX);
    std::string bounds; // Per limit, each set's files left
    for (const size_t limit : {4000, 3500, 0}) {
        boundNative(directory, limit), bounds += ' ';
        for (const std::string& ptx : ptxs) bounds += std::to_string(std::count_if(std::begin(parts), std::end(parts),
            [&](const char* part) { return std::filesystem::exists(ptx + part); }));
    }
    const bool bounded = bounds == " 44444 44404 44400";
    std::filesystem::remove_all(directory);
    std::printf("native sets kept under three limits:%s%s\n", bounds.c_str(), bounded ? "" : "  FAILED");
    return !same || !sun || !bounded;
}
