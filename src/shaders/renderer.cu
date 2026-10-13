#include "renderer.h"
#include <optix.h>
#include <cuda_runtime.h>

constexpr int MAX_BOUNCES = 8;
constexpr int STACK = 64;
constexpr int SLOTS = 32; // Values a program keeps for reuse
constexpr float PI = 3.14159265f;
__device__ float3 operator+(float3 a, float3 b) { return make_float3(a.x + b.x, a.y + b.y, a.z + b.z); }
__device__ float3 operator-(float3 a, float3 b) { return make_float3(a.x - b.x, a.y - b.y, a.z - b.z); }
__device__ float3 operator*(float3 a, float3 b) { return make_float3(a.x * b.x, a.y * b.y, a.z * b.z); }
__device__ float3 operator*(float3 a, float s) { return make_float3(a.x * s, a.y * s, a.z * s); }
__device__ float4 mix(float4 a, float4 b, float t) {
    return make_float4(a.x * (1 - t) + b.x * t, a.y * (1 - t) + b.y * t,
        a.z * (1 - t) + b.z * t, a.w * (1 - t) + b.w * t);
}
__device__ float dot(float3 a, float3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
__device__ float3 cross(float3 a, float3 b) {
    return make_float3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
}
__device__ float3 normalize(float3 a) { return a * rnorm3df(a.x, a.y, a.z); }
// Repeats into [0, 1)
__device__ float wrap(float coordinate) { return fminf(coordinate - floorf(coordinate), 0x1.fffffep-1f); }
__device__ unsigned hash(unsigned x) { // PCG
    x = x * 747796405u + 2891336453u;
    x = ((x >> ((x >> 28) + 4)) ^ x) * 277803737u;
    return (x >> 22) ^ x;
}
__device__ float random(unsigned& state) { return ((state = hash(state)) >> 8) * 0x1p-24f; }
// In [0, 1) to double precision, from 27 and 26 bits of two draws
__device__ double random53(unsigned& state) {
    const unsigned high = (state = hash(state)) >> 5;
    const unsigned low = (state = hash(state)) >> 6;
    return (high * 0x1p26 + low) * 0x1p-53;
}
// Cubic B-spline weights of the four texels around t
__device__ float spline(float t, int k) {
    return k == 0 ? (1 - t) * (1 - t) * (1 - t) / 6 : k == 1 ? (t * t * (3 * t - 6) + 4) / 6
        : k == 2 ? (t * (t * (3 - 3 * t) + 3) + 1) / 6 : t * t * t / 6;
}
__device__ float4 texel(const Scene& scene, const Op& op, int x, int y) {
    return scene.texels[op.texel + ((y + op.height) % op.height) * op.width + (x + op.width) % op.width];
}
// Surface a program resolves to at a UV, facing along the normal
__device__ Surface shade(const Scene& scene, unsigned program, float3 normal, float u, float v) {
    float3 stack[STACK], *top = stack, saved[SLOTS];
    for (const Op* op = scene.ops + program; op->code; ++op) switch (op->code) {
        case PUSH: *top++ = op->value; break;
        case STORE: saved[op->texel] = top[-1]; break;
        case LOAD: *top++ = saved[op->texel]; break;
        case UV: *top++ = make_float3(u, v, 0); break;
        case NORMAL: *top++ = normal; break;
        case IMAGE: case ALPHA: case IMAGE_LINEAR: case ALPHA_LINEAR: case IMAGE_CUBIC: case ALPHA_CUBIC: { // Repeating
            float x = wrap(top[-1].x) * op->width, y = wrap(top[-1].y) * op->height;
            float4 color = texel(scene, *op, int(x), int(y));
            if (op->code == IMAGE_LINEAR || op->code == ALPHA_LINEAR) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floorf(x)), j = int(floorf(y));
                color = mix(mix(texel(scene, *op, i, j), texel(scene, *op, i + 1, j), x - i),
                    mix(texel(scene, *op, i, j + 1), texel(scene, *op, i + 1, j + 1), x - i), y - j);
            }
            if (op->code == IMAGE_CUBIC || op->code == ALPHA_CUBIC) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floorf(x)), j = int(floorf(y));
                color = make_float4(0, 0, 0, 0);
                for (int k = 0; k < 16; ++k) {
                    const float4 t = texel(scene, *op, i + k % 4 - 1, j + k / 4 - 1);
                    const float w = spline(x - i, k % 4) * spline(y - j, k / 4);
                    color = make_float4(color.x + t.x * w, color.y + t.y * w, color.z + t.z * w, color.w + t.w * w);
                }
            }
            top[-1] = op->code == IMAGE || op->code == IMAGE_LINEAR || op->code == IMAGE_CUBIC
                ? make_float3(color.x, color.y, color.z)
                : make_float3(1, 1, 1) * color.w;
        } break;
        case ADD: --top; top[-1] = top[-1] + *top; break;
        case SUBTRACT: --top; top[-1] = top[-1] - *top; break;
        case MULTIPLY: --top; top[-1] = top[-1] * *top; break;
        case DOT_PRODUCT: --top; top[-1] = make_float3(1, 1, 1) * dot(top[-1], *top); break;
    }
    return {normalize(stack[0]), stack[1], stack[2].x, stack[3].x, stack[4], stack[5].x, stack[6].x};
}
// Of a triangle at its barycentrics
__device__ Surface shade(const Scene& scene, unsigned triangle, float s, float t, float3 normal) {
    const float2* uv = scene.uvs + 3 * triangle;
    return shade(scene, scene.materials[triangle].program, normal,
        uv[0].x + (uv[1].x - uv[0].x) * s + (uv[2].x - uv[0].x) * t,
        uv[0].y + (uv[1].y - uv[0].y) * s + (uv[2].y - uv[0].y) * t);
}
// Cosine-weighted direction around axis.
__device__ float3 sampleCosine(float3 axis, unsigned& state) {
    const float cosine = sqrtf(random(state));
    const float sine = sqrtf(1 - cosine * cosine);
    const float phi = 2 * PI * random(state);
    const float3 tangent = normalize(cross(fabsf(axis.x) > 0.5f ? make_float3(0, 1, 0) : make_float3(1, 0, 0), axis));
    return tangent * (sine * cosf(phi)) + cross(axis, tangent) * (sine * sinf(phi)) + axis * cosine;
}
extern "C" __global__ void __raygen__camera() {
    const uint3 p = optixGetLaunchIndex();
    const uint3 size = optixGetLaunchDimensions();
    const unsigned index = p.y * size.x + p.x;
    const Scene& scene = *(Scene*)optixGetSbtDataPointer();
    float4& sum = scene.accumulation[index];
    unsigned state = hash(index + hash((unsigned)sum.w));
    float3 origin = scene.camera.origin;
    float3 radiance = make_float3(0, 0, 0);
    float3 throughput = make_float3(1, 1, 1);
    float3 direction = normalize(scene.camera.x * (2 * (p.x + random(state)) / size.x - 1)
                               + scene.camera.y * (1 - 2 * (p.y + random(state)) / size.y) + scene.camera.z);
    for (int bounce = 0; bounce < MAX_BOUNCES; ++bounce) {
        // Traverse only; hit data is read from the hit object below.
        optixTraverse(scene.handle, origin, direction, 1e-4f, 1e16f, 0.0f, 255, OPTIX_RAY_FLAG_NONE, 0, 1, 0);
        if (!optixHitObjectIsHit()) { // World: equirectangular texture along the direction
            const Material world = scene.materials[scene.count];
            radiance = radiance + throughput * shade(scene, world.program, direction,
                0.5f - atan2f(direction.y, direction.x) / (2 * PI),
                0.5f + atan2f(direction.z, sqrtf(direction.x * direction.x + direction.y * direction.y)) / PI).emissive;
            break;
        }
        // Bounce data: position, face normal facing the ray, material.
        const unsigned i = optixHitObjectGetPrimitiveIndex();
        const float3 a = scene.vertices[3 * i];
        const float3 b = scene.vertices[3 * i + 1];
        const float3 c = scene.vertices[3 * i + 2];
        float3 normal = normalize(cross(b - a, c - a));
        if (dot(normal, direction) > 0) normal = normal * -1;
        origin = origin + direction * optixHitObjectGetRayTmax();
        const Material material = scene.materials[i];
        if (bounce == 0 && material.hidden) {
            --bounce;
            continue;
        }
        // Barycentrics from the first two attributes
        const float s = __uint_as_float(optixHitObjectGetAttribute_0());
        const float t = __uint_as_float(optixHitObjectGetAttribute_1());
        // Emitters seen by the camera; later bounces reach them through light sampling instead.
        const Surface surface = shade(scene, i, s, t, normal);
        if (bounce == 0) radiance = radiance + throughput * surface.emissive;
        throughput = throughput * surface.albedo;
        // Light sampling: a triangle picked by emitted power, a uniform point on it
        // First triangle whose cumulative power exceeds pick
        const double total = scene.power[scene.count - 1];
        const double pick = random53(state) * total;
        unsigned light = 0;
        for (unsigned last = scene.count - 1; light < last;) {
            const unsigned middle = (light + last) / 2;
            if (scene.power[middle] <= pick) light = middle + 1; else last = middle;
        }
        const float3 la = scene.vertices[3 * light];
        const float3 lb = scene.vertices[3 * light + 1];
        const float3 lc = scene.vertices[3 * light + 2];
        const float3 lightNormal = cross(lb - la, lc - la);
        const float side = sqrtf(random(state));
        const float along = random(state);
        const float emitted = scene.materials[light].emitted;
        const float3 toLight = la * (1 - side) + lb * (side * (1 - along)) + lc * (side * along) - origin;
        const float distance = sqrtf(dot(toLight, toLight));
        const float cosine = dot(surface.normal, toLight) / distance;
        if (emitted > 0 && cosine > 0) {
            optixTraverse(scene.handle, origin, toLight * (1 / distance), 1e-4f, distance * (1 - 1e-4f), 0.0f, 255,
                OPTIX_RAY_FLAG_NONE, 0, 1, 0);
            // PDF = power / total / AREA, power = 2 * AREA * emitted => PDF = 2 * emitted / total
            // cos_light = |dot(lightNormal, toLight)| / (|lightNormal| * distance)
            // radiance += throughput / PI * emission * cosine * cos_light / distance^2 / PDF
            // => throughput * emission * total / (2 * PI * emitted) * cosine * |dot(lightNormal, toLight)|
            //    / (distance^3 * |lightNormal|)
            if (!optixHitObjectIsHit()) radiance = radiance + throughput
                * shade(scene, light, side * (1 - along), side * along, lightNormal).emissive
                * (float(total) / (2 * PI * emitted) * cosine * fabsf(dot(lightNormal, toLight))
                / (distance * distance * distance * sqrtf(dot(lightNormal, lightNormal))));
        }
        // Lambert, cosine sampled: BSDF * cosine / PDF = baseColor / PI * cosine / (cosine / PI) = baseColor
        direction = sampleCosine(surface.normal, state);
    }
    sum = make_float4(sum.x + radiance.x, sum.y + radiance.y, sum.z + radiance.z, sum.w + 1);
}
