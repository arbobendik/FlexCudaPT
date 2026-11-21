// A scene's native programs keep one source whatever order their costs rank them in, so that one scene's programs keep
// one PTX: two programs of 13 fields (at 0 pushes alone, at 14 pushes and a multiply), their calls in either order
#include "native.h"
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
    return !same;
}
