// FlexKernels' hooks of a medium by its key, one volume's or a set's of volumes alone that overlap (joined()), whose
// scattering, extinction and glow add: a set's bound is the sum of theirs, its cells those of its volume of the largest
// bound, its first, each with what the others' cells there hold
SH_HOOKED float SH_HOOK(Majorant, majorant)(SH_U32 filling) {
    if (!several(filling)) return majorantOf(filling);
    float sum = 0;
    bool exact = true;  // Negative as one's own, where all are constant
    for (SH_U32 k = 0; past(filling, k); ++k)
        if ((filling >> k & 1) != 0) {
            const float one = majorantOf(member(SH_HOOKING, k));
            sum += SH_ABS(one), exact = exact && one < 0;
        }
    return exact ? -sum : sum;
}
SH_HOOKED float4 SH_HOOK(MajorantCells, majorantCells)(SH_U32 filling, float3 p) {
    return cellsOf(several(filling) ? member(SH_HOOKING, first(filling)) : filling, p);
}
SH_HOOKED float SH_HOOK(MajorantCell, majorantCell)(SH_U32 filling, SH_U32 cell) {
    return several(filling) ? together(SH_HOOKING, first(filling), cell) : cellOf(filling, cell);
}
// A volume's coefficients at a point its box holds, else none: a face a ray missed leaves one in a set past its box
SH_HOOKED Medium held(SH_U32 key, float3 p, float3 dir, SH_CREF(Ray) ray, SH_INOUT(float3) glow) {
    const float4 c = cellsOf(key, p);
    glow = SH_F3(0, 0, 0);
    if (!(c.x >= 0 && c.y >= 0 && c.z >= 0 && c.x <= c.w && c.y <= c.w && c.z <= c.w)) return NO_MEDIUM;
    return SH_OURS inside(SH_HOOKING, key, p, dir, ray, glow);
}
// The sum of a set's
SH_HOOKED Medium summed(SH_U32 filling, float3 p, float3 dir, SH_CREF(Ray) ray, SH_INOUT(float3) glow) {
    Medium sum = NO_MEDIUM;
    glow = SH_F3(0, 0, 0);
    for (SH_U32 k = 0; past(filling, k); ++k)
        if ((filling >> k & 1) != 0) {
            float3 lit = SH_F3(0, 0, 0);
            const Medium one = held(member(SH_HOOKING, k), p, dir, ray, lit);
            sum.scatter = sum.scatter + one.scatter;
            sum.extinction = sum.extinction + one.extinction;
            glow = glow + lit;
        }
    return sum;
}
// The one of a set a collision meets by u, each by its own share of its cell's bound with those after it, the last by
// all that is left; over its share, whose mean is their sum
SH_HOOKED Medium met(SH_U32 filling, float3 p, float3 dir, SH_CREF(Ray) ray, float u, SH_INOUT(float3) glow) {
    SH_U32 k = first(filling);
    float share = 1;
    for (; past(filling, k + 1); ++k) {
        if ((filling >> k & 1) == 0) continue;
        const SH_U32 key = member(SH_HOOKING, k);
        const float4 c = cellsOf(key, p);
        float own = 0;  // None past its box
        if (c.x >= 0 && c.y >= 0 && c.z >= 0 && c.x < c.w && c.y < c.w && c.z < c.w) {
            const SH_U32 cell = (SH_U32(c.z) * MAJORANT_CELLS + SH_U32(c.y)) * MAJORANT_CELLS + SH_U32(c.x);
            const float all = together(SH_HOOKING, k, cell);
            if (all > 0) own = cellOf(key, cell) / all;
        }
        if (u < own) {
            share *= own;
            break;
        }
        u = (u - own) / (1 - own), share *= 1 - own;
    }
    glow = SH_F3(0, 0, 0);
    if (!(share > 0)) return NO_MEDIUM;
    Medium medium = held(member(SH_HOOKING, k), p, dir, ray, glow);
    medium.scatter = medium.scatter * (1 / share);
    medium.extinction = medium.extinction * (1 / share);
    glow = glow * (1 / share);
    return medium;
}
