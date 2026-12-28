// Path regeneration's colours added to their pixel's sum in sample order, as one launch per sample adds them, an item
// of no domain (w 0) none: a module of its own, which leaves the reuse passes' as they were
#include "renderer.h"
__constant__ const Scene* gatherScene;
__constant__ float4* gatherPartings; // Of a scene with dispersive glass, its light's partings' sums, else none
extern "C" __global__ void gather() {
    const Scene& scene = *gatherScene;
    const unsigned pixels = scene.width * scene.height, i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= pixels) return;
    float4 sum = scene.accumulation[i];
    for (unsigned item = i; item < scene.items; item += pixels) {
        const float4 color = scene.regenerated[item];
        if (color.w != 0) sum = make_float4(sum.x + color.x, sum.y + color.y, sum.z + color.z, sum.w + color.w);
    }
    scene.accumulation[i] = sum;
    if (gatherPartings) { // Theirs past the items' colours
        sum = gatherPartings[i];
        for (unsigned item = scene.items + i; item < 2 * scene.items; item += pixels) {
            const float4 parting = scene.regenerated[item];
            if (parting.w != 0)
                sum = make_float4(sum.x + parting.x, sum.y + parting.y, sum.z + parting.z, sum.w + parting.w);
        }
        gatherPartings[i] = sum;
        // Whether half of the pixel's paths into dispersive glass or more left it parted too wide, of its last ones
        unsigned& known = partingsKnown(scene)[i];
        unsigned wide = known % PARTED / PARTED_WIDE, met = known / PARTED;
        if (met >= PARTINGS_KEPT) wide /= 2, met /= 2;
        known = met * PARTED + wide * PARTED_WIDE + (met > 0 && 2 * wide >= met);
    }
    if (scene.regenAlbedo) {
        const float4 ba = scene.regenAlbedo[i], bn = scene.regenNormal[i];
        if (ba.w != 0) {
            const float4 a = scene.albedo[i], n = scene.normal[i];
            const float count = a.w + ba.w, keep = a.w / count, share = 1.0f / count;
            scene.albedo[i] = make_float4(a.x * keep + ba.x * share, a.y * keep + ba.y * share,
                a.z * keep + ba.z * share, count);
            scene.normal[i] = make_float4(n.x * keep + bn.x * share, n.y * keep + bn.y * share,
                n.z * keep + bn.z * share, n.w);
        }
    }
}
// The light's sums with the partings' means added, where a scene has any, over the samples so far or a pixel's own of a
// shutter's moment, by name rounded as the processor does; of a transparent film with done less what passed as w
extern "C" __global__ void join(const float4* sums, const float4* partings, const float* clear, float4* light,
    unsigned pixels, float samples, float done) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= pixels) return;
    const float4 sum = sums[i], own = partings ? partings[i] : make_float4(0, 0, 0, 0);
    const float share = own.w > 0 ? __fdiv_rn(fminf(sum.w, samples), own.w) : 0;
    light[i] = own.w > 0 ? make_float4(__fadd_rn(sum.x, __fmul_rn(own.x, share)), __fadd_rn(sum.y, __fmul_rn(own.y,
        share)), __fadd_rn(sum.z, __fmul_rn(own.z, share)), sum.w) : sum;
    if (clear) light[i].w = __fsub_rn(done, clear[i]);
}
// OptiX's denoiser takes a channel below 0 for 0, which brightens a picture past dispersive glass by all that lies
// there: light taken off where colours part, and a wavelength's own colour, outside sRGB. So the light of a tile of
// side x side pixels pays what is below 0 in it first, each channel its own and in proportion, but no pixel more than
// SETTLED of its light, as one speck may lie further below 0 than all about it above: the rest stays below 0, and the
// tile's sums as they were. An infinite number or none at all neither owes nor pays
constexpr float SETTLED = 0.15f; // Under half a pixel's light in all four sizes of tiles, 1 - (1 - SETTLED)^4 = 0.48
extern "C" __global__ void settle(float4* light, unsigned width, unsigned height, unsigned side) {
    const unsigned across = (width + side - 1) / side, i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= across * ((height + side - 1) / side)) return;
    const unsigned left = i % across * side, top = i / across * side;
    const unsigned right = min(left + side, width), bottom = min(top + side, height);
    const auto finite = [](float c) { return fabsf(c) <= 3.4028234e38f; };
    float above[3]{}, below[3]{};
    for (unsigned y = top; y < bottom; ++y) for (unsigned x = left; x < right; ++x) for (unsigned k = 0; k < 3; ++k) {
        const float c = (&light[y * width + x].x)[k];
        if (finite(c)) (c > 0 ? above : below)[k] += fabsf(c);
    }
    if (!(below[0] > 0 || below[1] > 0 || below[2] > 0)) return;
    for (unsigned k = 0; k < 3; ++k) {
        const float most = SETTLED * above[k], paid = fminf(below[k], most);
        if (!(paid > 0 && finite(paid))) continue;
        const float gives = 1 - paid / above[k], owes = 1 - paid / below[k];
        for (unsigned y = top; y < bottom; ++y) for (unsigned x = left; x < right; ++x) {
            float& c = (&light[y * width + x].x)[k];
            if (finite(c)) c *= c < 0 ? owes : gives;
        }
    }
}
// The view's running sums, n numbers, added to its whole ones and begun anew with what that addition rounded off; but its
// first surface's depth, told once: each fourth number of the passes' plane, which begins at depths and ends at ends
extern "C" __global__ void fold(float* sums, float* whole, size_t n, size_t depths, size_t ends) {
    const size_t i = size_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (i >= n) return;
    if (i % 4 == 3 && i >= depths && i < ends) whole[i] = sums[i];
    else { // By name: fast math would find t - whole to be the part
        const float t = __fadd_rn(whole[i], sums[i]);
        sums[i] = __fsub_rn(sums[i], __fsub_rn(t, whole[i])), whole[i] = t;
    }
}
