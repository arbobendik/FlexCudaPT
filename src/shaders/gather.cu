// Path regeneration's colours added to their pixel's sum in sample order, as one launch per sample adds them, an item
// of no domain (w 0) none: a module of its own, which leaves the reuse passes' as they were; and what the denoiser owes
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
static __device__ float brightness(float4 light) { return fmaxf((light.x + light.y + light.z) / 3, 0); }
// What OptiX's denoiser left out of the light that parts past dispersive glass, in the means' second layer: that light,
// less its denoised layers, above 0 and below. Light past FIREFLY times the denoised one, which the denoiser ends,
// takes what it parted into along, by the share left
extern "C" __global__ void owed(const float4* denoised) {
    constexpr float FIREFLY = 16;
    const Scene& scene = *gatherScene;
    const unsigned pixels = scene.width * scene.height, i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= pixels) return;
    const float4 above = scene.mean[pixels + i], below = scene.mean[2 * pixels + i];
    const float4 kept = denoised[pixels + i], lost = denoised[2 * pixels + i];
    const float light = brightness(scene.mean[i]), left = FIREFLY * brightness(denoised[i]);
    const float share = light > left ? left / light : 1;
    scene.mean[pixels + i] = make_float4((above.x - below.x) * share - kept.x + lost.x,
        (above.y - below.y) * share - kept.y + lost.y, (above.z - below.z) * share - kept.z + lost.z, 0);
}
// Spread over a pixel's neighbours a step apart, by the B3 spline of an a-trous wavelet: each pair exchanges a share of
// its difference, by how alike their normals and their denoised light are, so that what one gives the other receives
// and the mean stays, and dark pixels owe nothing for bright ones. The last step adds the denoised layers
extern "C" __global__ void settle(const float4* from, float4* to, int step, const float4* denoised, bool last) {
    const Scene& scene = *gatherScene;
    const int width = scene.width, height = scene.height, i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= width * height) return;
    const float SPLINE[] = {0.375f, 0.25f, 0.0625f};
    const float4 own = from[i], normal = scene.normal[i];
    const float light = brightness(denoised[i]) + 1e-6f;
    float4 sum = own;
    for (int k = 0; k < 25; ++k) {
        const int dx = k % 5 - 2, dy = k / 5 - 2, x = i % width + dx * step, y = i / width + dy * step;
        if (x < 0 || y < 0 || x >= width || y >= height) continue;
        const int j = y * width + x;
        const float4 other = from[j], n = scene.normal[j];
        const float turned = (n.x - normal.x) * (n.x - normal.x) + (n.y - normal.y) * (n.y - normal.y)
            + (n.z - normal.z) * (n.z - normal.z), lit = brightness(denoised[j]) + 1e-6f;
        const float share = SPLINE[abs(dx)] * SPLINE[abs(dy)] * expf(-2 * turned) * fminf(light, lit)
            / fmaxf(light, lit);
        sum.x += share * (other.x - own.x), sum.y += share * (other.y - own.y), sum.z += share * (other.z - own.z);
    }
    if (last) {
        const int pixels = width * height;
        const float4 clean = denoised[i], above = denoised[pixels + i], below = denoised[2 * pixels + i];
        sum = make_float4(sum.x + clean.x + above.x - below.x, sum.y + clean.y + above.y - below.y,
            sum.z + clean.z + above.z - below.z, clean.w);
    }
    to[i] = sum;
}
