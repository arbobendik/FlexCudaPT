// FlexKernels' hooks of a medium by its key, one volume's or a set's of volumes alone that overlap (joined()), whose
// scattering, extinction and glow add: a set's bound is the sum of theirs, its cells those of its volume of the largest
// bound, its first, under the others' whole bounds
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
    if (!several(filling)) return cellOf(filling, cell);
    const SH_U32 most = first(filling);
    float sum = cellOf(member(SH_HOOKING, most), cell);
    for (SH_U32 k = most + 1; past(filling, k); ++k)
        if ((filling >> k & 1) != 0) sum += SH_ABS(majorantOf(member(SH_HOOKING, k)));
    return sum;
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
// The one of a set a collision under its bound there meets, u of that bound along theirs, the first's what the others'
// whole ones leave of it; over its share of the bound
SH_HOOKED Medium met(SH_U32 filling, float3 p, float3 dir, SH_CREF(Ray) ray, float bound, float u,
    SH_INOUT(float3) glow) {
    const SH_U32 most = first(filling);
    SH_U32 one = most;
    float left = u * bound, own = bound;
    for (SH_U32 k = most + 1; past(filling, k) && one == most; ++k)
        if ((filling >> k & 1) != 0) {
            const float next = SH_ABS(majorantOf(member(SH_HOOKING, k)));
            if (left < next) one = k, own = next;
            else left -= next, own -= next;
        }
    glow = SH_F3(0, 0, 0);
    if (!(own > 0)) return NO_MEDIUM;
    Medium medium = held(member(SH_HOOKING, one), p, dir, ray, glow);
    medium.scatter = medium.scatter * (bound / own);
    medium.extinction = medium.extinction * (bound / own);
    glow = glow * (bound / own);
    return medium;
}
