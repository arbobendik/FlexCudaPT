// FlexKernels' hooks of a medium by its key, one volume's or a set's of volumes alone that overlap (joined()), whose
// scattering, extinction and glow add: a set's bound is the sum of theirs, its cells those of its volume of the largest
// bound, its first, each with what the others' cells there hold
SH_HOOKED float SH_HOOK(Majorant, majorant)(SH_U32 filling) {
    const SH_U32 only = single(SH_HOOKING, filling);
    if (!several(only)) return majorantOf(only);
    float sum = 0;
    bool exact = true;  // Negative as one's own, where all are constant
    for (SH_U32 rest = only & SET_BITS; rest != 0; rest &= rest - 1) {
        const float one = majorantOf(member(SH_HOOKING, SH_FIRST(rest)));
        sum += SH_ABS(one), exact = exact && one < 0;
    }
    return exact ? -sum : sum;
}
SH_HOOKED float4 SH_HOOK(MajorantCells, majorantCells)(SH_U32 filling, float3 p) {
    return cellsOf(several(filling) ? member(SH_HOOKING, SH_FIRST(filling & SET_BITS)) : filling, p);
}
SH_HOOKED float SH_HOOK(MajorantCell, majorantCell)(SH_U32 filling, SH_U32 cell) {
    const SH_U32 only = single(SH_HOOKING, filling);
    return several(only) ? together(SH_HOOKING, SH_FIRST(only & SET_BITS), cell) : cellOf(only, cell);
}
// Whether a volume's box holds a point, by its place in its cells: a face a ray missed leaves one in a set past its box
SH_HOOKED bool within(float4 c) {
    return c.x >= 0 && c.y >= 0 && c.z >= 0 && c.x <= c.w && c.y <= c.w && c.z <= c.w;
}
// The sum of a set's coefficients at a point, or one volume's
SH_HOOKED Medium summed(SH_U32 filling, float3 p, float3 dir, SH_CREF(Ray) ray, SH_INOUT(float3) glow) {
    const bool set = several(filling);
    Medium sum = NO_MEDIUM;
    glow = SH_F3(0, 0, 0);
    for (SH_U32 rest = set ? filling & SET_BITS : 1; rest != 0; rest &= rest - 1) {
        const SH_U32 key = set ? member(SH_HOOKING, SH_FIRST(rest)) : filling;
        if (set && !within(cellsOf(key, p))) continue;
        float3 lit = SH_F3(0, 0, 0);
        const Medium one = SH_OURS inside(SH_HOOKING, key, p, dir, ray, lit);
        if (!set) {
            glow = lit;
            return one;
        }
        sum.scatter = sum.scatter + one.scatter;
        sum.extinction = sum.extinction + one.extinction;
        glow = glow + lit;
    }
    return sum;
}
// The one of a set a collision under its bound there meets, u of that bound along their own cells' bounds, the last's
// what the others leave of it; over its share of the bound, so that their mean is the sum. Of a set of one that one, as
// it is: its box bounds the ray's way through it
SH_HOOKED Medium met(SH_U32 filling, float3 p, float3 dir, SH_CREF(Ray) ray, float bound, float u,
    SH_INOUT(float3) glow) {
    SH_U32 key = single(SH_HOOKING, filling);
    float share = 1;
    glow = SH_F3(0, 0, 0);
    if (several(key)) {
        float left = u * bound, own = bound;
        for (SH_U32 rest = key & SET_BITS;;) {
            key = member(SH_HOOKING, SH_FIRST(rest));
            rest &= rest - 1;
            const float4 c = cellsOf(key, p);
            const bool here = within(c);
            if (rest == 0) {
                if (!here) return NO_MEDIUM;
                break;
            }
            float cell = 0;  // None past its box
            if (here && c.x < c.w && c.y < c.w && c.z < c.w)
                cell = cellOf(key, (SH_U32(c.z) * MAJORANT_CELLS + SH_U32(c.y)) * MAJORANT_CELLS + SH_U32(c.x));
            if (left < cell) {
                own = SH_MIN(cell, own);
                break;
            }
            left -= cell, own -= cell;
        }
        if (!(own > 0)) return NO_MEDIUM;
        share = bound / own;
    }
    Medium medium = SH_OURS inside(SH_HOOKING, key, p, dir, ray, glow);
    medium.scatter = medium.scatter * share;
    medium.extinction = medium.extinction * share;
    glow = glow * share;
    return medium;
}
