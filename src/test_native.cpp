// A scene's native programs keep one source whatever order their costs rank them in, so that one scene's programs keep
// one PTX: two programs of 13 fields (at 0 pushes alone, at 14 pushes and a multiply), their calls in either order
#include "native.h"
#include "environment.h"
#include <cstdio>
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
    // The world's luminance CDF of a 4 x 2 map of 1 with a sun of 114500, past a half's range: finite, the sun's cell
    // nearly all of its row's share and its row nearly all of the map's
    LuminanceCDF luminance{4, 2};
    std::vector<float4> texels(8, float4{1, 1, 1, 0});
    texels[1] = float4{114500, 114500, 114500, 0};
    luminance.add(texels.data(), 0, 2);
    const std::vector<float2> cdf = luminance.finish();
    const bool sun = cdf[1].y > 0.99f && cdf[4].y > 0.99f;
    std::printf("world CDF of a sun past a half's range: cell %g, row %g%s\n", cdf[1].y, cdf[4].y,
        sun ? "" : "  FAILED");
    return !same || !sun;
}
