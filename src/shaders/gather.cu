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
// What OptiX's denoiser is given of a scene with dispersive glass. It takes a channel below 0 for 0, which brightens
// the picture by all that lies there: light taken off where colours part, and a wavelength's own colour, outside
// sRGB. So it gets XYZ, scaled to keep white, where no colour is below 0, and what is still owed there is paid by the
// pixels around, each by its share of their light, over 3 x 3, then twice as wide while any is, up to 129 x 129: the
// sums stay as they were
__constant__ const float TONES[2][9] = { // Linear sRGB to it and back
    {0.4339499f, 0.3762098f, 0.1898403f, 0.2126729f, 0.7151521f, 0.0721750f, 0.0177566f, 0.1094680f, 0.8727755f},
    {3.0799551f, -1.5371390f, -0.5428161f, -0.9212586f, 1.8760111f, 0.0452475f, 0.0528874f, -0.2040259f, 1.1511385f}};
extern "C" __global__ void tone(const float4* from, float4* to, unsigned pixels, unsigned back) {
    const unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= pixels) return;
    const float* m = TONES[back];
    const float4 c = from[i];
    to[i] = make_float4(m[0] * c.x + m[1] * c.y + m[2] * c.z, m[3] * c.x + m[4] * c.y + m[5] * c.z,
        m[6] * c.x + m[7] * c.y + m[8] * c.z, c.w);
}
__device__ unsigned owing; // Whether any pixel was below 0 as owed() last ran
// What lies above 0 in from, summed over the 2 radius + 1 pixels of the row or the column about pixel (x, y)
static __device__ float3 above(const float4* from, int x, int y, int width, int height, int radius, bool column) {
    float3 sum = make_float3(0, 0, 0);
    const int at = column ? y : x, last = min(at + radius, (column ? height : width) - 1);
    for (int k = max(at - radius, 0); k <= last; ++k) {
        const float4 c = from[column ? k * width + x : y * width + k];
        sum.x += fmaxf(c.x, 0), sum.y += fmaxf(c.y, 0), sum.z += fmaxf(c.z, 0);
    }
    return sum;
}
extern "C" __global__ void rows(const float4* from, float4* sums, int width, int height, int radius) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= width * height) return;
    const float3 sum = above(from, i % width, i / width, width, height, radius, false);
    sums[i] = make_float4(sum.x, sum.y, sum.z, 0);
}
// Each pixel's debt over the light about it, of rows' sums of the light, or below 0 the debt itself where that is dark
extern "C" __global__ void owed(const float4* light, const float4* sums, float4* debts, int width, int height,
    int radius) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= width * height) return;
    const float4 c = light[i];
    debts[i] = make_float4(0, 0, 0, 0);
    if (!(c.x < 0 || c.y < 0 || c.z < 0)) return;
    owing = 1;
    const float3 sum = above(sums, i % width, i / width, width, height, radius, true);
    const auto share = [](float c, float sum) { return c < 0 ? sum > 0 ? -c / sum : c : 0; };
    debts[i] = make_float4(share(c.x, sum.x), share(c.y, sum.y), share(c.z, sum.z), 0);
}
// Each pixel's light less its part of the debts about it, of rows' sums of these: below 0 again where it can't pay all
extern "C" __global__ void pay(float4* light, const float4* sums, const float4* debts, int width, int height,
    int radius) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= width * height) return;
    const float3 sum = above(sums, i % width, i / width, width, height, radius, true);
    const float4 c = light[i], own = debts[i];
    light[i] = make_float4(fmaxf(c.x, 0) * (1 - sum.x) + fminf(own.x, 0), fmaxf(c.y, 0) * (1 - sum.y) + fminf(own.y, 0),
        fmaxf(c.z, 0) * (1 - sum.z) + fminf(own.z, 0), c.w);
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
