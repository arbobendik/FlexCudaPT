// FlexKernels' scene hooks (walk.slang's HookScene) by the renderer's own functions, in the order walk.slang lists
// them: thin calls, its types converted to and from the renderer's. The scene is the one the raygens read
static __device__ const Scene& hookScene() { return *(const Scene*)optixGetSbtDataPointer(); }
#include "reuse.cuh"
static __device__ unsigned fkBlueNoise(unsigned x, unsigned y, unsigned t) {
    const Scene& scene = hookScene();
    if (scene.noiseTexture) {
        const ushort2 pair = tex2DLayered<ushort2>(scene.noiseTexture, x + 0.5f, y + 0.5f, t);
        return pair.x | unsigned(pair.y) << 16;
    }
    return scene.noise ? scene.noise[(size_t(t) * scene.noiseSize + y) * scene.noiseSize + x] : 0xFFFFFFFFu;
}
static __device__ unsigned fkBlueNoiseSize() { return params.noise ? params.noise : 512; }
static __device__ Hit nativeHit(FKHit hit) { return {hit.triangle_index, hit.instance_index, hit.uv}; }
// The visibility bits of a ray by the last bounce of its path, 0 a diffuse one, 6 glossy, 12 transmitted, 18 a volume's,
// past them the camera's: of all but the objects hidden from it
static __device__ __forceinline__ unsigned fcptSeen(unsigned kind) {
    if (used(SHADOWLESS) && kind == 36) return VEILS; // Of FlexKernels' KIND_PASSING: what shadow rays pass otherwise
    return used(VEILED) && kind <= 18 ? KINDS << kind / 6 | LAMPED : 255;
}
// A miss has no instance, as the walk tests it; every lamp but one left met. Off a surface from its lifted start; past
// a margin from a straight pass, skipping the face it leaves by, if it was reached past that margin; from no
// margin, as from a medium's vertex or past a lamp, skipping the face or lamp it starts on, if any. Seen straight from
// the camera, hidden layers passed as pixelDomain passes them
// Inlined as the one walk had it, whose caller it was alone, beside the regenerating walk's calls
static __device__ __forceinline__ FKHit fcptTraverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len,
    bool surface, FKHit left, bool viewed, unsigned kind, float gone) {
    const unsigned mask = fcptSeen(kind);
    const Scene& scene = hookScene();
    float distance = 0;
    Hit hit = traverse(scene, ray.origin, ray.unit_direction, max_len, distance, left.is_point_light
        ? fcptLightSlot(left) : left.instance_index != NONE && (!surface || left.distance >= MARGIN)
        ? key(scene, nativeHit(left)) : NONE, surface && left.instance_index != NONE ? MARGIN : 0, mask, gone);
    const unsigned veil = used(VEILED) && kind <= 18 ? VEIL << kind / 6 : 0; // Of lamps, one instance all
    bool first = true; // From what is hidden on, if a scene hides any, a soft lamp's disk facing as
    bool straight = used(LAMP) && (used(VEILED) || used(UNSEEN)) && gone > 0;
    while ((viewed || veil) && hit.triangle != NONE && (viewed && scene.materials[key(scene, hit)].hidden & 1
        || scene.materials[key(scene, hit)].opaque & veil)) // before, but by layers once that gets no further
        if (straight) {
            const float last = distance, past = last * (1 - 4.76837158203125e-7f);
            hit = traverse(scene, ray.origin + ray.unit_direction * past, ray.unit_direction, max_len - past, distance,
                key(scene, hit), 0, mask, gone + past);
            distance += past, straight = distance > last, first = true;
        } else {
            if (first) distance = __uint_as_float(__float_as_uint(distance) - 1);
            hit = nextLayer(scene, ray.origin, ray.unit_direction, max_len, distance, first ? NONE : key(scene, hit),
                mask);
            first = false;
        }
    // At its FK light number, where the scene has lamps
    const bool lamp = used(LAMP) && hit.triangle != NONE && scene.instances[hit.instance].world == LAMPS;
    return {hit.uv, hit.triangle == NONE ? NONE : lamp ? hit.triangle - scene.instances[hit.instance].first
        : hit.instance, lamp ? 0 : hit.triangle, lamp,
        lamp ? distance : distance - retreat(scene, hit, ray.origin, distance)};
}
// Blocked, all zero; the medium's scattering passing reads none of. The vertex's ray: its incoming segment and cone
// width
static __device__ __noinline__ float3 fcptShadowTransmittanceIn(FKRay ray, float l, float3 extinction, uint2 filling,
    unsigned random_state, unsigned depth, unsigned lobe, bool surface, float length, float width, FKHit left,
    FKHit light) {
    float3 transmitted;
    unsigned mask = SHADOWS;
#ifdef BDPT_MODULE // Bidirectional tracing's inner edges, whose surfaces pass them as a path's ray, as SMS's segments
    if (lobe & LOBE_PASSING) lobe &= ~LOBE_PASSING, mask = 255 & ~LAMPED;
#endif
    return occluded(hookScene(), ray.origin, ray.unit_direction, l, Medium{make_float3(0, 0, 0), extinction}, filling,
        random_state, Ray{lobe == LOBE_NONE, false, lobe, float(depth), length, width}, transmitted,
        left.instance_index != NONE ? key(hookScene(), nativeHit(left)) : NONE,  // A light casting none: past all
        light.instance_index != NONE && hookScene().materials[fcptLightSlot(light)].opaque & 4 ? 0
        : mask)
        ? make_float3(0, 0, 0) : transmitted;
}
static __device__ __forceinline__ bool fcptVeiledUsed() { return used(VEILED); }
static __device__ __forceinline__ bool fcptShadowlessUsed() { return used(SHADOWLESS); }
// 1 to 15 where shadow rays to a light, none the sky, pass the surface hit otherwise than paths: a bit for each kind of rays that
// meets it; 16 where it glows and is the light's own object, whose light paths alone bring (FlexKernels' MET_*)
static __device__ unsigned fcptShadowless(FKHit hit, FKHit light) {
    const Scene& scene = hookScene();
    const bool lit = light.instance_index != NONE;
    const unsigned slot = lit ? fcptLightSlot(light) : NONE;
    const Material& material = scene.materials[key(scene, nativeHit(hit))];
    if (!(material.opaque & (2 | 8 | 512)) && !(slot != NONE && scene.materials[slot].opaque & 4)) return 0; // Or it casts none
    return lit && !light.is_point_light && light.instance_index == hit.instance_index && material.emitted > 0 ? 16
        : 15 & ~(material.opaque / VEIL);
}
// Whether a light casts shadows
static __device__ bool fcptCasts(FKHit light) {
    return !light.is_point_light && fcptLightSlot(light) == NONE
        || !(hookScene().materials[fcptLightSlot(light)].opaque & 4);
}
static __device__ unsigned fcptPassingKind(FKHit light) {
    return light.instance_index == NONE || fcptCasts(light) ? 36 : 30;
}
// The three questions about objects hidden from kinds of rays, asked of the callable apart: what they let through of a
// shadow ray or of a sky's light sample, and whether a ray starts within one
struct VeiledRays {
    enum { SHADOWED, SKYWARD, INSIDE } asked;
    FKRay ray; float l; float3 extinction; uint2 filling;
    unsigned kind, sampled, lobe, depth; float length, width; mutable unsigned random_state;
};
static __device__ __forceinline__ float3 fcptVeiled(const VeiledRays& rays) {
    const Scene& scene = hookScene();
    const float3 from = rays.ray.origin, toward = rays.ray.unit_direction;
    const unsigned kind = rays.kind;
    if (rays.asked == VeiledRays::INSIDE) {
        float at = 0;
        for (Hit hit = traverse(scene, from, toward, rays.l, at, NONE, 0, VEILS); hit.triangle != NONE;
            hit = nextLayer(scene, from, toward, rays.l, at, key(scene, hit), VEILS)) {
            const unsigned opaque = scene.materials[key(scene, hit)].opaque;
            if (!(opaque & VEIL << kind / 6) || opaque & 1 || STRAND(scene, hit.instance)) continue;
            Surface surface;
            throughApart(scene, hit, smoothNormal(scene, hit), toward, Ray{false, false, LOBE_NONE, 1.0f, at}, surface);
            if (opaque & 16 || surface.transparency > 0 && !(opaque & OPENED) || encloses(scene, surface, hit.instance))
                return make_float3(dot(faceNormal(scene, hit), toward) > 0, 0, 0);
        }
        return make_float3(0, 0, 0);
    }
    const bool sky = rays.asked == VeiledRays::SKYWARD;
    float3 transmitted;
    return occluded<true>(scene, from, toward, rays.l, Medium{make_float3(0, 0, 0), rays.extinction}, rays.filling,
        rays.random_state, sky && kind ? Ray{false, false, rays.sampled, float(rays.depth), rays.length, rays.width}
        : Ray{rays.lobe == LOBE_NONE, false, rays.lobe, float(rays.depth), rays.length, rays.width}, transmitted, NONE,
        sky && kind ? fcptSeen(kind) & ~LAMPED : SHADOWS, sky ? 0 : VEIL << kind / 6) ? make_float3(0, 0, 0)
        : transmitted;
}
// What objects hidden from a path's rays of a kind let through of its vertex's shadow ray, of the lobe and depth given
static __device__ __noinline__ float3 fcptVeilTransmittance(FKRay ray, float l, unsigned kind, unsigned lobe,
    unsigned depth, FKHit light, unsigned random_state) {
    if (!used(VEILED) || light.instance_index != NONE && !fcptCasts(light)) return make_float3(1, 1, 1);
    const VeiledRays rays{VeiledRays::SHADOWED, ray, l, make_float3(0, 0, 0), make_uint2(NONE, NONE), kind, LOBE_NONE,
        lobe, depth, 0.0f, 0.0f, random_state};
    return apart(&rays, true);
}
// Whether a ray starts within a body, a medium's or a transmitting one, hidden from its kind: the first face of such a
// one along it is left
static __device__ __noinline__ bool fcptInsideVeiled(FKRay ray, unsigned kind) {
    if (!used(VEILED)) return false;
    const VeiledRays rays{VeiledRays::INSIDE, ray, 4294967296.0f, {}, {}, kind};
    return apart(&rays, true).x != 0;
}
// A light sample's ray to the sky for the lobe sampled: a diffuse one's a shadow ray, else past what is hidden from its
// kind, as the ray the lobe sends there
static __device__ __noinline__ float3 fcptLobeTransmittance(FKRay ray, float3 extinction, uint2 filling,
    unsigned random_state, unsigned depth, unsigned lobe, unsigned sampled, unsigned kind, bool surface, float length,
    float width) {
    if (!used(VEILED)) return make_float3(1, 1, 1);
    const VeiledRays rays{VeiledRays::SKYWARD, ray, 4294967296.0f, extinction, filling, kind, sampled, lobe, depth,
        length, width, random_state};
    return apart(&rays, true);
}
// FlexLight's geometry offset of a triangle's point at position, along its smooth normal, by its corners' normals' tilt
// off the face, at least the rounding of a hit reached along dir from distance away, along the shaded normal; that alone
// where light passes; a strand's a margin. Negative where the shaded normal points through the face, so that the start
// lies on the face's side the walk leaves by
static __device__ float geometryOffsetAt(const Scene& scene, Hit at, float3 face, float3 position, float3 shaded,
    float3 dir, float distance, bool passes) {
    if (STRAND(scene, at.instance)) return MARGIN;
    const Corners corner = corners(scene.vertices, scene.instances[at.instance], at.triangle);
    float size = 2 * fabsf(corner.instance.size) + 2.75f * distance; // As |o| <= size + sqrt(3) t
    if (corner.instance.size == 0) { // By the triangle's own corners
        const float3 *p = corner.p, reach = make_float3(fmaxf(fmaxf(fabsf(p[0].x), fabsf(p[1].x)), fabsf(p[2].x)),
            fmaxf(fmaxf(fabsf(p[0].y), fabsf(p[1].y)), fabsf(p[2].y)),
            fmaxf(fmaxf(fabsf(p[0].z), fabsf(p[1].z)), fabsf(p[2].z)));
        size = extent(position - dir * distance) + distance;
        for (const float* m = corner.instance.matrix; m < corner.instance.matrix + 12; m += 4)
            size += fabsf(m[0]) * reach.x + fabsf(m[1]) * reach.y + fabsf(m[2]) * reach.z + fabsf(m[3]);
    }
    const float along = dot(shaded, face), lift = LIFT * size / fmaxf(fabsf(along), 0.0625f);
    if (passes) return copysignf(lift, along);
    const Corners normal = cornerNormals(scene.normals, scene.instances[at.instance], at.triangle);
    return copysignf(fmaxf(lift, geometryOffset(corner[0], corner[1], corner[2], normal[0], normal[1], normal[2], face,
        make_float3(1 - at.uv.x - at.uv.y, at.uv.x, at.uv.y), position)), along);
}
// A shaded surface as the walk takes it, unfaced, its material as the walk's BSDF takes it, absorbing nothing (FK's
// walk keeps FlexLight's absorption; the renderer's media absorb); shading takes no random number. Rays leave a
// surface letting no light through by FlexLight's geometry offset; one transmitting or translucent by its hit's
// rounding, and a fiber from the hit: a start lifted along the smooth normal passes the far side of a shell thinner
// than the lift, which an eighth of the face's shortest edge reaches on any thin closed mesh shaded smooth
static __device__ BSDFMaterial walkMaterial(const Surface& surface) {
    return {surface.albedo, surface.emissive, surface.roughness, surface.metallic, surface.transparency, surface.ior,
        make_float3(1, 1, 1), used(SPECULAR) ? float3(surface.tint) : make_float3(1, 1, 1),
        used(SPECULAR) ? float(surface.level) : 1.0f,
        used(TRANSLUCENT) ? float3(surface.translucent) : make_float3(0, 0, 0),
        used(SHEEN) ? float3(surface.sheen) : make_float3(0, 0, 0),
        used(SHEEN) ? float(surface.sheen_roughness) : 0.5f,
        used(ANISOTROPIC) ? float(surface.anisotropy) : 0.0f,
        used(ANISOTROPIC) ? float(surface.anisotropic_rotation) : 0.0f,
        used(ANISOTROPIC) ? float3(surface.tangent) : make_float3(0, 0, 0),
        used(VELVET) ? float(surface.velvet) : 0.0f,
        used(TOON) ? float3(surface.toon) : make_float3(0, 0, 0),
        used(DISPERSION) || used(THIN) ? float(surface.dispersion) : 0.0f,
        used(COAT) ? float(surface.coat.x) : 0.0f, used(COAT) ? float(surface.coat.y) : 0.03f,
        used(COAT) ? float(surface.coat.z) : 1.5f,
        used(COAT) ? float3(surface.coat_tint) : make_float3(1, 1, 1),
        used(COAT) ? float3(surface.coat_normal) : make_float3(0, 0, 0),
        used(ROUGH_DIFFUSE) ? float(surface.diffuse_roughness) : 0.0f};
}
static __device__ FKSurface walkSurface(const Scene& scene, Hit at, const Surface& surface, float3 position,
    unsigned random_state, float3 dir, float distance) {
    const float3 face = faceNormal(scene, at);
    const bool enclosed = encloses(scene, surface, at.instance);
    const bool hair = used(HAIR) && dot(surface.hair, surface.hair) > 0;  // Its fiber, which rays leave from the vertex
    const bool passes = passesLight(surface.transparency,
        used(TRANSLUCENT) ? float3(surface.translucent) : make_float3(0, 0, 0));
    float offset = 0;
    if (!hair) offset = geometryOffsetAt(scene, at, face, position, surface.normal, dir, distance, passes);
    FKSurface walked = {surface.normal, face, offset, walkMaterial(surface), false, random_state, surface.coverage,
        enclosed, enclosed ? volume(surface) : FKMedium{},
        enclosed ? fills(scene, at.instance, at.triangle) : NONE, surface.hair};
    walked.alone = enclosed && scene.materials[key(scene, at)].opaque & 16;  // A volume alone's face: bit 16
    return walked;
}
// A light sample's emission as the renderer's light sampling shaded it: its emission program toward the triangle's
// face, for no ray a bounce past the vertex sampling it, and its smooth normal; the shadow ray ends at the sampled
// point itself, not lifted
static __device__ __noinline__ FKSurface fcptLightSurfaceAt(FKHit hit, float3 point, unsigned random_state, float3 dir,
    unsigned depth, float length) {
    const Scene& scene = hookScene();
    if (hit.is_point_light) {  // A lamp's, its emission alone
        FKSurface lamp{};
        lamp.material.emissive = fcptCalculatePointLightContrib(hit.instance_index, dir, depth + 1, LOBE_SAMPLED,
            length);
        lamp.random_state = random_state;
        return lamp;
    }
    const Hit at = nativeHit(hit);
    FKSurface light{};
    light.smooth_n = smoothNormal(scene, at);
    light.material.emissive = shade<true>(scene, at.instance, at.triangle, at.uv.x, at.uv.y, light.smooth_n, dir,
        Ray{false, false, LOBE_NONE, float(depth + 1), length}, true).emissive;
    light.random_state = random_state;
    return light;
}
// A light triangle's emission at uv as its light power takes it: its emission program toward its front, or its back
static __device__ float3 fcptLightEmission(unsigned light, float2 uv, bool back) {
    const Scene& scene = hookScene();
    const Hit at = owned(scene, light);
    const float3 n = faceNormal(scene, at.instance, at.triangle);
    return shade(scene, at.instance, at.triangle, uv.x, uv.y, n, back ? n : -n, {false, false, LOBE_NONE, 0, 0},
        true).emissive;
}
// Denoising guides of the initial pass's own paths, as Cycles writes its denoising features (film/denoising_passes.h,
// Denoising Pass Reflections on), each the running mean over the pixel's paths in the image the denoiser reads:
// diffuse albedo (w the paths), normal (w perceptual roughness); DLSS's specular albedo, depth and specular motion
// too. Each lobe a closure, its albedo FlexKernels' normalWeights', a refraction's per crossing as FlexKernels tints
// it, a diffuse, translucent or toon one of roughness 1, a fiber's along it. Deferred through smooth specular chains by
// the path's feature throughput in deferred (w 1 while it follows), into the sky it escapes to, stopped where a volume
// scatters it; the specular motion from its first hit's mirrors
static __device__ float rise(float edge, float x) { x = fminf(fmaxf(x / edge, 0), 1); return x * x * (3 - 2 * x); }
static __device__ float along(const Scene& scene, float3 dir) { // A camera ray's cosine to the view, a panorama's 1
    return PANORAMIC(scene.camera) || scene.camera.lens.ortho ? 1 : dot(dir, normalize(cross(scene.camera.y,
        scene.camera.x)));
}
// A path's part of pixel i's guides: its first, at its first hit or miss, counts it among the paths; a later one adds
static __device__ void blend(const Scene& scene, unsigned i, bool first, float3 albedo, float3 normal) {
#ifdef REGEN_MODULE
    if (albedo.x != 0) atomicAdd(&scene.regenAlbedo[i].x, albedo.x);
    if (albedo.y != 0) atomicAdd(&scene.regenAlbedo[i].y, albedo.y);
    if (albedo.z != 0) atomicAdd(&scene.regenAlbedo[i].z, albedo.z);
    if (first) atomicAdd(&scene.regenAlbedo[i].w, 1.0f);
    if (normal.x != 0) atomicAdd(&scene.regenNormal[i].x, normal.x);
    if (normal.y != 0) atomicAdd(&scene.regenNormal[i].y, normal.y);
    if (normal.z != 0) atomicAdd(&scene.regenNormal[i].z, normal.z);
#else
    float4 &a = scene.albedo[i], &n = scene.normal[i];
    const float count = a.w + first, keep = first ? 1 - 1 / count : 1, share = 1 / count;
    a = make_float4(a.x * keep + albedo.x * share, a.y * keep + albedo.y * share, a.z * keep + albedo.z * share, count);
    n = make_float4(n.x * keep + normal.x * share, n.y * keep + normal.y * share, n.z * keep + normal.z * share, n.w);
#endif
}
// DLSS's of them, after blend's: roughness, specular albedo, depth and specular motion
static __device__ __noinline__ void dlssBlend(const Scene& scene, unsigned i, bool first, float roughness,
    float3 specular, float depth, float2 motion) {
    float4 &n = scene.normal[i], &s = scene.specular[i];
    const float count = scene.albedo[i].w, keep = first ? 1 - 1 / count : 1, share = 1 / count;
    n.w = n.w * keep + roughness * share;
    s = make_float4(s.x * keep + specular.x * share, s.y * keep + specular.y * share, s.z * keep + specular.z * share,
        1);
    const float2 f = scene.specularFlow[i];
    scene.depth[i] = scene.depth[i] * keep + depth * share;
    scene.specularFlow[i] = make_float2(f.x * keep + motion.x * share, f.y * keep + motion.y * share);
}
static __device__ unsigned threadIndex() {
    const uint3 p = optixGetLaunchIndex();
    return p.y * optixGetLaunchDimensions().x + p.x;
}
static __device__ unsigned guideSlot() { // The deferred slot of the active path: the thread's when regenerating
#ifdef WAVE_MODULE
    const unsigned t = threadIndex();
    return hookScene().waveResume ? hookScene().wavePerm[t] : t;
#else
    return threadIndex();
#endif
}
static __device__ float4* partings() { // What light parts by past dispersive glass, a pixel's sum each, its turns in w
    return hookScene().accumulation + (used(PASSED) ? 2 : 1) * hookScene().width * hookScene().height;
}
static __device__ float* clearSamples() { // A transparent film's, a pixel each (loadView)
    return (float*)(partings() + (used(DISPERSION) ? hookScene().width * hookScene().height : 0));
}
static __device__ unsigned guided() { // The pixel the initial pass's thread walks
#ifdef REGEN_MODULE
    return hookScene().seen[threadIndex()];
#else
    return guideSlot();
#endif
}
// DLSS's guides of a hit, its closures' roughness given: the first hit's roughness, specular albedo and depth, the
// first reflection's motion, its image's point behind the mirror
static __device__ __noinline__ void dlssGuide(const Scene& scene, unsigned i, bool first, float roughness,
    float3 specular, float t, float3 dir, float distance, unsigned depth, unsigned lobe, float3 position) {
    float2 motion = make_float2(0, 0);
    float4* mirror = scene.mirrors + 2 * i;
    if (depth == 0)
        mirror[0] = make_float4(position.x, position.y, position.z, 0), mirror[1] = make_float4(dir.x, dir.y, dir.z, 0);
    if (depth == 1 && lobe != LOBE_REFRACT && lobe != LOBE_NONE) { // None through a cutout
        const float3 at = make_float3(mirror[0].x, mirror[0].y, mirror[0].z);
        const float3 image = at + make_float3(mirror[1].x, mirror[1].y, mirror[1].z) * length(position - at);
        const uint3 size = make_uint3(scene.width, scene.height, 1);
        motion = project(VIEW(scene.camera), image, size) - project(VIEW(scene.denoisedCamera), image, size);
    }
    const float near = scene.camera.lens.ortho ? 0 : scene.camera.lens.near / along(scene, dir); // As Cycles' nearclip
    dlssBlend(scene, i, first, depth == 0 ? roughness : 0, depth == 0 ? specular : make_float3(0, 0, 0),
        (distance + (depth == 0 ? near : 0)) * t, motion);
}
static __device__ void guide(const Scene& scene, const FKSurface& s, float3 dir, float distance, unsigned depth,
    unsigned lobe, float3 position) {
    const unsigned i = guided();
    float4& path = scene.deferred[guideSlot()];
    if (path.w == 0) return; // Its features ended, 1 before counted, 2 after
    const float3 through = make_float3(path.x, path.y, path.z);
    const float t = (through.x + through.y + through.z) / 3;
    const BSDFMaterial& m = s.material;
    const bool front = dot(s.geometry_n, dir) < 0, hair = dot(s.hair, s.hair) > 0;
    const Weights w = hair ? Weights{} : normalWeights(dir, s.smooth_n, m, front ? 1 : m.ior, front ? m.ior : 1);
    const float3 tint = make_float3(sqrtf(m.albedo.x), sqrtf(m.albedo.y), sqrtf(m.albedo.z)); // A crossing's
    const float3 albedos[] = {m.albedo * w.diffuse_weight, w.F, tint * w.refract_weight, w.sheen, w.coat,
        m.translucent * w.diffuse_weight, w.toon};
    const float roughnesses[] = {1, m.roughness, m.roughness, 1, m.coat_roughness, 1, 1};
    float3 diffuse = make_float3(0, 0, 0), specular = make_float3(0, 0, 0);
    const bool dlss = used(DLSS_GUIDED) && scene.settings.denoise == 3; // DLSS's too: the closures' roughness
    float sum = 0, rough = 0, roughness = 0; // The closures' albedo, the share of the rough ones, their roughness
    for (unsigned k = 0; k < (hair ? 1 : 7); ++k) {
        const float3 a = (hair ? m.albedo : albedos[k]) * s.coverage;
        const float weight = (a.x + a.y + a.z) / 3, share = hair ? 1 : rise(0.15f, roughnesses[k] * roughnesses[k]);
        diffuse = diffuse + a * share, specular = specular + a * (1 - share), sum += weight, rough += weight * share;
        if (dlss) roughness += (hair ? 1 : roughnesses[k]) * weight;
    }
    const float feature = sum > 0 ? rise(0.5f, rough / sum) : 0;
    const float3 faced = dot(s.smooth_n, dir) > 0 ? -s.smooth_n : s.smooth_n; // Toward the ray, as Cycles' N
    blend(scene, i, path.w == 1, diffuse * through * feature + m.emissive * through, (hair ? normalize(s.hair)
        : faced) * (sum > 0 ? sum * feature * t / (sum + 1 - s.coverage) : 0));
    if (dlss) dlssGuide(scene, i, path.w == 1, sum > 0 ? roughness / sum * t : 0, specular * through, t, dir, distance,
        depth, lobe, position);
    const float3 deferred = specular * (1 - feature) + make_float3(1, 1, 1) * (1 - s.coverage);
    path = fmaxf(fmaxf(deferred.x, deferred.y), deferred.z) > 1e-4f ? make_float4(through.x * deferred.x,
        through.y * deferred.y, through.z * deferred.z, 2) : make_float4(0, 0, 0, 0);
}
// A path its features follow escaping to the sky it sees, its albedo as Cycles' background; scattering in a volume,
// the volume's albedo and the view's opposite, unweighted, its features ending
static __device__ void escaped(const Scene& scene, float3 seen) {
    const unsigned i = guided();
    float4& path = scene.deferred[guideSlot()];
    if (path.w != 0) blend(scene, i, path.w == 1, make_float3(path.x * seen.x, path.y * seen.y, path.z * seen.z),
        make_float3(0, 0, 0));
    path.w = 0;
}
static __device__ void scattered(const Scene& scene, float3 scatter, float3 extinction) {
    const unsigned i = guided();
    float4& path = scene.deferred[guideSlot()];
    if (path.w != 0) blend(scene, i, path.w == 1, make_float3(path.x * scatter.x / fmaxf(extinction.x, BIAS),
        path.y * scatter.y / fmaxf(extinction.y, BIAS), path.z * scatter.z / fmaxf(extinction.z, BIAS)),
        normalize(cross(scene.camera.x, scene.camera.y)));
    if (used(DLSS_GUIDED) && path.w == 1 && scene.settings.denoise == 3)
        dlssBlend(scene, i, true, 0, make_float3(0, 0, 0), 0, make_float2(0, 0));
    path.w = 0;
}
// The thread's first closure slot: closureCount per launched thread, each launch's threads numbered from 0
static __device__ unsigned closureSlots() {
    const uint3 i = optixGetLaunchIndex(), n = optixGetLaunchDimensions();
    return ((i.z * n.y + i.y) * n.x + i.x) * hookScene().closureCount;
}
// The surface as the walk's loop shades a hit; the initial pass's own guiding the denoiser. Where its material keeps
// several closures, each one's material and weight shaded at the hit into the thread's slots, which the walk reads
// through fkClosureMaterial and fkClosureWeight until the next hit's
static __device__ __noinline__ FKSurface fcptSurfaceAtPath(FKHit hit, float3 origin, unsigned random_state, float width,
    unsigned depth, unsigned lobe, float3 dir, float2 raster) {
    const Scene& scene = hookScene();
    const bool camera = lobe == LOBE_NONE; // As far as it passed straight, past a cutout too
#ifdef BDPT_MODULE // A light path's vertex, flagged LOBE_LIGHT by bidirectional tracing, which no camera path reaches
    const bool light = lobe & LOBE_LIGHT;
    lobe &= ~LOBE_LIGHT;
#endif
    const Hit at = nativeHit(hit);
    const float3 n = smoothNormal(scene, at);
    Ray ray{camera, false, lobe, float(depth), hit.distance, width, 0,
        depth == 0 ? raster : make_float2(-1, -1)};
    const float3 position = hitPosition(scene, scene.vertices, at);
    if (used(RAY_LENGTH)) ray.length = length(position - origin);
    FKSurface surface = walkSurface(scene, at, shade<true>(scene, at.instance, at.triangle, at.uv.x, at.uv.y, n, dir,
        ray), position, random_state, dir, hit.distance);
    const Op* table = scene.ops + scene.materials[key(scene, at)].program;
    if (used(CLOSURES) && (table->code & CODE) == CLOSURES) {
        surface.closure_offset = closureSlots(), surface.closure_count = table->height;
#ifdef BDPT_MODULE // A light path's vertex's into the thread's second slots, past every launched thread's first
        // (main.cpp allocates both), so that the camera path's vertex keeps its own meanwhile
        if (light) {
            const uint3 size = optixGetLaunchDimensions();
            surface.closure_offset += size.x * size.y * size.z * scene.closureCount;
        }
#endif
        for (unsigned k = 0; k < table->height; ++k)
            scene.closures[surface.closure_offset + k] = {walkMaterial(shade(scene, at.instance, at.triangle, at.uv.x,
                at.uv.y, n, dir, ray, false, table[k].texel)), shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y,
                n, dir, ray, false, table[k].width).emissive.x};
    }
    // Bumps stand for their relief, those of a mix where no closure passes light
    if (used(RELIEF) && !(surface.smooth_n == n) && !(used(HAIR) && dot(surface.hair, surface.hair) > 0)) {
        surface.relief_n = n;
        if (used(CLOSURES)) for (unsigned k = 0; k < unsigned(surface.closure_count); ++k) {
            const BSDFMaterial& closure = scene.closures[surface.closure_offset + k].material;
            if (passesLight(closure.transmission, closure.translucent)) surface.relief_n = make_float3(0, 0, 0);
        }
    }
#ifdef BDPT_MODULE // A light path's vertex writes no guides
    if (light) return surface;
#endif
    if (used(GUIDED) && scene.guiding)
        guide(scene, surface, dir, hit.distance, depth, lobe, hitPosition(scene, scene.vertices, at));
    return surface;
}
// Closure k of a hit and its weight, from the slots fcptSurfaceAtPath shaded them into, offset the first
static __device__ BSDFMaterial fkClosureMaterial(unsigned offset, unsigned k) {
    return hookScene().closures[offset + k].material;
}
static __device__ float fkClosureWeight(unsigned offset, unsigned k) { return hookScene().closures[offset + k].weight; }
// Whether hair is compiled in: the renderer's own switch, false in the PTX compiled without it, which folds the walk's
// hair code out; bound per scene where it is compiled
static __device__ __forceinline__ bool fcptHairUsed() { return used(HAIR); }
static __device__ __forceinline__ bool fcptDispersionUsed() { return used(DISPERSION); }
static __device__ __forceinline__ bool fcptThinUsed() { return used(THIN); }
static __device__ __forceinline__ bool fcptLampsUsed() { return used(LAMP); }  // Folding lamps out where none is
// The camera's medium crossed at a path's start only in a scene with a volume it may start in
static __device__ __forceinline__ bool fcptCameraMediaUsed() { return used(CAMERA_MEDIUM); }
static __device__ __forceinline__ bool fcptSubsurfaceUsed() { return used(SUBSURFACE); }
static __device__ __forceinline__ bool fcptFogSkyUsed() { return used(FOG_SKY); }
static __device__ __forceinline__ bool fcptMediaUsed() { return used(DENSE); }  // Folding them out where none is
static __device__ __forceinline__ bool fcptRoughGlassUsed() { return used(ROUGH_GLASS); }
static __device__ __forceinline__ bool fcptRoughDiffuseUsed() { return used(ROUGH_DIFFUSE); }
// A coat, a sheen or a velvet of any material, whose laws of the light they pass the kernels then fold out: without its
// mark walkMaterial hands none, a weight of a texture, a node or an animation marked like any
static __device__ __forceinline__ bool fcptCoatUsed() { return used(COAT); }
static __device__ __forceinline__ bool fcptSheenUsed() { return used(SHEEN); }
static __device__ __forceinline__ bool fcptVelvetUsed() { return used(VELVET); }
static __device__ __forceinline__ bool fcptAnisotropyUsed() { return used(ANISOTROPIC); }
static __device__ __forceinline__ bool fcptTranslucentUsed() { return used(TRANSLUCENT); }
// The sphere about the scene's triangles and strands (main.cpp's boundingSphere): its center and radius,
// 0 where neither a bidirectional view nor a flat lamp asks for it
static __device__ float4 fcptSceneSphere() {
    const Scene& scene = hookScene();
    return make_float4(scene.sphereCenter.x, scene.sphereCenter.y, scene.sphereCenter.z, scene.sphereRadius);
}
// Whether a surface's bump, normal map or displacement stands for its relief
static __device__ __forceinline__ bool fcptReliefUsed() { return used(RELIEF); }
// Whether the walk shades a light sample's emitter only once its shadow ray lets light through: on OptiX, where many
// emitters each shaded before the test cost more than the test's branch
static __device__ __forceinline__ constexpr bool fcptShadowFirst() { return true; }
// Whether the world reads Light Path, so that a sky sample asks it as each lobe's ray at the next depth sees it
static __device__ __forceinline__ bool fcptWorldReadsPath() { return used(WORLD_PATH); }
static __device__ __forceinline__ bool fcptShadowsApart() { return used(LIGHT_PATH); } // By Is Shadow Ray
// Whether a program reads a ray's length or depth, which straight passes neither start anew nor add to: the walk hands
// surfaceAtPath where the ray set out and, with every depth, its transparent passes in the bits from 16 on
static __device__ __forceinline__ bool fcptPassesSeen() { return used(RAY_LENGTH); }
// Whether the walk flags an escape's lobe, for the denoising guides following escapes: where they are compiled in
static __device__ __forceinline__ bool fcptFlagsEscapes() { return used(GUIDED); }
// Past cutouts and clear panes of IOR 1 a transparent film shows no sky either, counting the share they let through
static __device__ __forceinline__ bool fcptClears(float share) {
    if (!used(FILM)) return false;
#ifdef REGEN_MODULE
    const unsigned i = __float_as_uint(clearSamples()[hookScene().width * hookScene().height + threadIndex()]);
#else
    const unsigned i = guideSlot();
#endif
    if (share > 0) atomicAdd(clearSamples() + i, share * SHARE);
    if (used(GUIDED) && share > 0 && hookScene().guiding) escaped(hookScene(), make_float3(0, 0, 0)); // Its guides end
    return true;
}
static __device__ __forceinline__ bool fcptManifoldUsed() { return used(MANIFOLD); }
static __device__ __forceinline__ bool fcptPassUsed() { return used(PASSED); }
// Side-effect-free surface evaluation for manifold walks (no denoising guides or closure slot writes), as a ray arriving
// along dir sees it
static __device__ __noinline__ FKSurface fcptSurfaceAt(FKHit hit, float3 origin, unsigned random_state, float3 dir, float length) {
    if (!used(MANIFOLD)) return FKSurface{};
    const Scene& scene = hookScene();
    const Hit at = nativeHit(hit);
    const float3 n = smoothNormal(scene, at);
    return walkSurface(scene, at, shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, n, dir,
        Ray{false, false, LOBE_NONE, 1.0f, length}), hitPosition(scene, scene.vertices, at), random_state, dir, 0);
}
static __device__ SlangMatrix<float, 3, 3> fcptWorldNormals(unsigned instance, unsigned triangle) {
    const Corners normal = cornerNormals(hookScene().normals, hookScene().instances[instance], triangle);
    return makeMatrix<float, 3, 3>(normal[0], normal[1], normal[2]);
}
#ifdef MAPPED_CASTERS
// A caster's mapped normal and its derivatives along the hit's barycentrics and the length of the segment arriving, as
// shaded SLOPED on a path arriving along it; of casters whose normal is mapped (MAPPED), else none (vertex normals)
// Out of line and apart from OptiX's calls, which it would inline into every caller, its arrays on the stack each time
static __device__ __noinline__ SlangMatrix<float, 4, 4> mappedNormal(const Scene& scene, Hit at, float arriving) {
    SlangMatrix<float, 4, 4> mapped{};
    if (!(scene.materials[key(scene, at)].opaque & MAPPED)) return mapped;
    Slopes slopes;
    const float3 smooth = smoothNormal(scene, at);
    float3 n;
    for (slopes.halfway = used(BUMP); ; slopes.halfway = false) { // At half the length first, for a Bump's step
        slopes.axis = slopes.bump = 0;
        n = shade<false, true>(scene, at.instance, at.triangle, at.uv.x, at.uv.y, smooth, -smooth, Ray{false, false,
            LOBE_NONE, 1.0f, slopes.halfway ? arriving / 2 : arriving}, false, NONE, &slopes).normal;
        if (!slopes.halfway) break;
    }
    mapped.rows[0] = make_float4(n.x, n.y, n.z, 0);
    for (int k = 0; k < 3; ++k) {
        const float3 d = (slopes.d[0][k] - n * dot(n, slopes.d[0][k])) / length(slopes.raw);
        mapped.rows[k + 1] = make_float4(d.x, d.y, d.z, 0);
    }
    return mapped;
}
#endif
static __device__ __forceinline__ bool fcptManifoldNormalUsed() { return NORMALS_SLOPED; }
static __device__ SlangMatrix<float, 4, 4> fcptManifoldNormal(FKHit hit, float arriving) {
#ifdef MAPPED_CASTERS
    if (NORMALS_SLOPED) return mappedNormal(hookScene(), nativeHit(hit), arriving);
#endif
    return {};
}
// Whether a material casts for SMS; bidirectional tracing's program has no derivatives of a mapped normal: such a caster
// stays its paths'
static __device__ __forceinline__ bool castsManifold(unsigned opaque) {
#ifdef BDPT_MODULE
    return (opaque & (MANIFOLD_CASTER | MAPPED)) == MANIFOLD_CASTER;
#else
    return (opaque & MANIFOLD_CASTER) != 0;
#endif
}
static __device__ bool fcptIsManifoldCaster(FKHit hit) {
    if (!used(MANIFOLD) || hit.instance_index == NONE || hit.is_point_light) return false;
    const Scene& scene = hookScene();
    if (STRAND(scene, hit.instance_index)) return false;
    return castsManifold(scene.materials[key(scene, nativeHit(hit))].opaque);
}
// A caster's material by its program, which one object's slots may differ in
static __device__ unsigned fcptManifoldMaterial(FKHit hit) {
    if (!used(MANIFOLD)) return 0;
    return hookScene().materials[key(hookScene(), nativeHit(hit))].program;
}
// Light-axis-localized mixture-cone caster seeding (Snell cone + medium cone + full sphere for strict support)
static __device__ __noinline__ FKHit fcptSampleManifoldCaster(float3 origin, float3 axis, float3 u) {
    if (!used(MANIFOLD)) return FKHit{{}, NONE, NONE, 0, 0};
    const float3 up = fabsf(axis.z) < 0.999f ? make_float3(0, 0, 1) : make_float3(1, 0, 0);
    const float3 t1 = normalize(cross(up, axis)), t2 = cross(axis, t1);
    const float cos_max = u.x < 0.50f ? 0.94f : u.x < 0.85f ? 0.57f : -1.0f;
    const float cos_t = 1.0f - u.y * (1.0f - cos_max), sin_t = sqrtf(fmaxf(0.0f, 1.0f - cos_t * cos_t));
    const float phi = 2.0f * PI * u.z;
    const float3 dir = (t1 * cosf(phi) + t2 * sinf(phi)) * sin_t + axis * cos_t;
    const Scene& scene = hookScene();
    float3 pos = origin; float total = 0; unsigned skip = NONE;
    for (unsigned hop = 0; hop < 32u; ++hop) {
        float d = 0;
        const Hit h = traverse(scene, pos, dir, 4294967296.0f, d, skip, hop ? MARGIN : 0, 255 & ~LAMPED);
        if (h.triangle == NONE) return FKHit{{}, NONE, NONE, 0, 0};
        total += d;
        const unsigned opq = scene.materials[key(scene, h)].opaque;
        if (!STRAND(scene, h.instance) && castsManifold(opq))
            return FKHit{h.uv, h.instance, h.triangle, 0, total};
        // Past what diffuse or a medium's rays may pass: a seed alone, whose chain's own rays are held to their kinds
        if (opq & 1 && !(used(VEILED) && opq & (VEIL | VEIL << 3))) return FKHit{{}, NONE, NONE, 0, 0};
        pos = pos + dir * d;
        skip = d >= MARGIN ? key(scene, h) : NONE;
    }
    return FKHit{{}, NONE, NONE, 0, 0};
}
static __device__ __forceinline__ bool fcptAimUsed() { return used(SUNWARD); }
static __device__ __forceinline__ float fcptAimShare() { return hookScene().sunShare; }
// Where glass of a bent normal (BENT) bends the sun to a point: met along dir, its mesh's normal n there turns the sun to
// F(dir), past a pane entered on the way by its front's normal too; the sun's image is F's fixed point. Four turns from
// the sun's own direction on, each leaning on the last two (Anderson 1965): g = F(d) - d, b = g1 (g1 - g0) / |g1 - g0|^2
// => d = F(d1) - b (F(d1) - F(d0)), where waves focus the sun plain turns near it slowly
// The lobe as wide as the sun and the last turn together, 0 where nothing bends it: a function of the point alone, which
// the walk's PDF asks (samplePhaseAimed). The mesh's normal alone aims: what a bump spreads past it costs noise, no light
static __device__ __noinline__ float4 fcptAim(float3 origin) {
    const Scene& scene = hookScene();
    if (!used(SUNWARD) || !(scene.sunShare > 0)) return make_float4(0, 0, 0, 0);
    const float3 sun = scene.sunAim;
    const float ior = scene.sunIor;
    float3 dir = sun, turned = sun, off = make_float3(0, 0, 0); float width = 0;
    bool fell = false;
    for (unsigned k = 0; k < 4u;) {
        float3 pos = origin, entered = make_float3(0, 0, 0), n = entered; unsigned skip = NONE; bool left = false;
        for (unsigned hop = 0; hop < 8u && !left; ++hop) {
            float d = 0;
            const Hit h = traverse(scene, pos, dir, 4294967296.0f, d, skip, hop ? MARGIN : 0, 255 & ~LAMPED);
            if (h.triangle == NONE) break;
            const unsigned mark = scene.materials[key(scene, h)].opaque;
            if (!STRAND(scene, h.instance) && mark & BENT) {
                n = smoothNormal(scene, h);
                if (dot(faceNormal(scene, h.instance, h.triangle), dir) > 0) left = true;
                else entered = n;
            } else if (mark & 1) break;
            pos = pos + dir * d;
            skip = d >= MARGIN ? key(scene, h) : NONE;
        }
        // Under a finite sheet (e.g. water), the unrefracted sun ray can miss past its edge while the refracted ray meets it
        if (!left && k == 0 && !fell && fabsf(sun.z) > 1e-3f) {
            const float within0 = 1 - (1 - sun.z * sun.z) / (ior * ior);
            if (within0 > 0) {
                dir = normalize(make_float3(sun.x / ior, sun.y / ior, copysignf(sqrtf(within0), sun.z)));
                turned = dir; fell = true;
                continue;
            }
        }
        const float up = dot(n, sun), within = 1 - (1 - up * up) / (ior * ior); // Its cosine there squared, below 0 of an
        if (!left || !(up > 0) || !(within > 0)) break; // IOR below 1 where no light of the sun comes in
        float3 next = (sun - n * up) * (1 / ior) + n * sqrtf(within);
        if (dot(entered, entered) > 0) {
            const float along = dot(next, entered);
            const float3 aside = (next - entered * along) * ior;
            if (dot(aside, aside) < 1) next = aside + entered * copysignf(sqrtf(1 - dot(aside, aside)), along);
        }
        next = normalize(next);
        const float3 apart = next - dir, change = apart - off;
        const float lean = k ? fmaxf(-1.0f, fminf(dot(apart, change) / fmaxf(dot(change, change), 1e-12f), 1.0f)) : 0;
        width = scene.sunWidth + dot(apart, apart);
        dir = normalize(next - (next - turned) * lean);
        turned = next, off = apart;
        ++k;
    }
    return make_float4(dir.x, dir.y, dir.z, width);
}
#ifdef BDPT_MODULE // Within its sample's callable, functions of its own (renderer.cu), not callables of the tier's
static __device__ __noinline__ float3 manifoldSampled(const void* v, unsigned seed, float3 throughput, float3 weight);
static __device__ __noinline__ bool manifoldMet(const void* trail, float3 light, const FKHit* lit, unsigned seed);
#endif
// SMS's callable past the pipeline's walks: the tier's three, else the regenerating or wave walk's one
template <class V> static __device__ float3 fcptManifoldCallable(const V& v, unsigned seed, float3 throughput,
    float3 spectral_weight) {
#ifdef BDPT_MODULE
    return used(MANIFOLD) ? manifoldSampled(&v, seed, throughput, spectral_weight) : make_float3(0, 0, 0);
#else
#if defined(REGEN_MODULE) || defined(WAVE_MODULE)
    constexpr unsigned SMS_CALLABLE = 1;
#else
    constexpr unsigned SMS_CALLABLE = 3;
#endif
    return optixDirectCall<float3, const V*, unsigned, float3, float3>(SMS_CALLABLE, &v, seed, throughput,
        spectral_weight);
#endif
}
// Its other callable, past the one apart's: whether SMS finds the light a path met past casters again
template <class T> static __device__ bool fcptManifoldRefound(const T& trail, float3 light, FKHit lit, unsigned seed) {
#ifdef BDPT_MODULE
    return used(MANIFOLD) && manifoldMet(&trail, light, &lit, seed);
#else
#if defined(REGEN_MODULE) || defined(WAVE_MODULE)
    constexpr unsigned REFOUND_CALLABLE = 3;
#else
    constexpr unsigned REFOUND_CALLABLE = 6;
#endif
    return optixDirectCall<unsigned, const T*, float3, const FKHit*, unsigned>(REFOUND_CALLABLE, &trail, light, &lit,
        seed) != 0;
#endif
}
static __device__ __noinline__ float3 fcptManifoldSegment(FKRay ray, float l, float3* extinction, uint2* filling,
    unsigned random_state, unsigned depth, unsigned lobe, bool surface, float length, float width, FKHit left,
    FKHit light) {
    if (!used(MANIFOLD)) return make_float3(1, 1, 1);
    float3 transmitted;
    Medium medium{make_float3(0, 0, 0), *extinction};
    uint2 fill = *filling;
    unsigned mask = 255 & ~LAMPED;
    if (used(VEILED))  // By the kind of its ray, x's lobes taken for diffuse ones; to a light by the shadow rays' switch too
        mask = fcptSeen(left.instance_index != NONE ? lobe == LOBE_REFRACT ? 12 : 6 : surface ? 0 : 18) & ~LAMPED
            | (light.instance_index != NONE ? SHADOWS : 0);
    const bool blocked = occluded<true, Medium&, uint2&>(hookScene(), ray.origin, ray.unit_direction, l, medium, fill,
        random_state, Ray{lobe == LOBE_NONE, false, lobe, float(depth), length, width}, transmitted,
        left.instance_index != NONE ? key(hookScene(), nativeHit(left)) : NONE, mask);
    *extinction = medium.extinction, *filling = fill;
    return blocked ? make_float3(0, 0, 0) : transmitted;
}
// Hair's tables, which FlexKernels' baked hair reads: a level's record texel, and a texel of its running sums
static __device__ float4 fcptHairRecord(unsigned index) { return hookScene().hairs[index]; }
static __device__ float4 fcptHairTexel(unsigned image, float2 uv) {
    return tex2DLod<float4>(hookScene().images[image], uv.x, uv.y, 0);
}
// Its size: stored negative, it marks an extinction drawn exactly, which FlexKernels' track() reads by its sign
static __device__ float fcptMajorant(unsigned filling) {
    const float stored = hookScene().instances[owner(hookScene(), filling)].majorant;
    if (stored != 0) return stored;
    float3 glow;  // A constant volume alone's, keyed for its slot: its extinction anywhere, exact (negative)
    const Medium medium = inside(hookScene(), filling, make_float3(0, 0, 0), make_float3(0, 0, 1),
        Ray{false, false, LOBE_NONE, 0.0f, 0.0f}, glow);
    return -fmaxf(medium.extinction.x, fmaxf(medium.extinction.y, medium.extinction.z));
}
// A varying medium's point in units of its majorant cells, its generated point's over their box, w their count per
// axis, 0 for none (a volume constant or none); a cell's bound
static __device__ float4 fcptMajorantCells(unsigned filling, float3 p) {
    const Scene& scene = hookScene();
    const Instance& filled = scene.instances[owner(scene, filling)];
    if (filled.cells == NONE) return make_float4(0, 0, 0, 0);
    const float *cells = scene.cells + filled.cells, *space = filled.texspace, n = MAJORANT_CELLS;
    const float3 o = transform(scene, p, 3, filled.info);
    return make_float4(((o.x - space[0]) / (2 * space[3]) + 0.5f - cells[0]) / (cells[3] - cells[0]) * n,
        ((o.y - space[1]) / (2 * space[4]) + 0.5f - cells[1]) / (cells[4] - cells[1]) * n,
        ((o.z - space[2]) / (2 * space[5]) + 0.5f - cells[2]) / (cells[5] - cells[2]) * n, n);
}
static __device__ float fcptMajorantCell(unsigned filling, unsigned cell) {
    return hookScene().cells[hookScene().instances[owner(hookScene(), filling)].cells + 6 + cell];
}
// Whether varying media are compiled in: the renderer's own constant, which folds the walk's code for them
static __device__ __forceinline__ bool fcptVaryingUsed() { return used(MEDIUM); }
// The medium a ray leaving a volume through the face of hit enters
static __device__ FKMedium fcptOutsideMedium(FKHit hit) {
    return outside(hookScene(), nativeHit(hit), fcptHitPosition(hit));
}
// The key of that medium where it varies, else NONE
static __device__ unsigned fcptOutsideFills(FKHit hit) { return outsideFills(hookScene(), nativeHit(hit)); }
// The volume alone a ray leaving one alone through the face of hit enters: its parent's, NONE for none
static __device__ unsigned fcptOutsideAlone(FKHit hit) { return hookScene().instances[hit.instance_index].parent; }
static __device__ __noinline__ FKMedium fcptCameraMedium(float3 direction, float distance, uint2* filling) {
    return cameraMedium(hookScene(), direction, distance, *filling);
}
// Coefficients of a varying medium at a point inside: the renderer's inside(), behind FlexKernels' track()
static __device__ __noinline__ FKMedium fcptMediumAt(unsigned filling, float3 p, float3 dir, MediumRay ray, float3* glow) {
    return inside(hookScene(), filling, p, dir, Ray{ray.camera, false, ray.lobe, float(ray.depth), ray.length,
        ray.width}, *glow);
}
static __device__ void fcptScattered(float3 scatter, float3 extinction) { // A scattering vertex's: its guides
    if (used(GUIDED) && hookScene().guiding) scattered(hookScene(), scatter, extinction);
}
static __device__ float3 fcptHitPosition(FKHit hit) {
    return hitPosition(hookScene(), hookScene().vertices, nativeHit(hit));
}
static __device__ SlangMatrix<float, 3, 3> fcptWorldTriangle(unsigned instance, unsigned triangle) {
    if (triangle == NONE) {  // A lamp's: its center and half axes' ends
        const float3 c = fcptLight(instance).position;
        const float4 a = fcptLightShape(instance, 0), b = fcptLightShape(instance, 1);
        return makeMatrix<float, 3, 3>(c, c + make_float3(a.x, a.y, a.z), c + make_float3(b.x, b.y, b.z));
    }
    const Corners corner = corners(hookScene().vertices, hookScene().instances[instance], triangle);
    return makeMatrix<float, 3, 3>(corner[0], corner[1], corner[2]);
}
// The light tree's nodes as FlexLight's texels: x whether a leaf (0 a node, 1 a triangle, 2 a lamp, of shape w), a
// leaf's y its instance and z its triangle within it, a lamp's y its FK light, which a node's leave meaningless; a
// node's second child, the first following it
static __device__ LightBounds fcptLightBounds(unsigned n) {
    const LightNode& node = hookScene().lights[n];
    return {node.low, node.high, node.w, node.phi, node.cos_theta_o};
}
static __device__ uint4 fcptLightNode(unsigned n) {
    const LightNode& node = hookScene().lights[n];
    return make_uint4(min(node.leaf, 2), node.instance,
        node.leaf == 1 ? node.child - hookScene().instances[node.instance].first : 0, max(node.leaf, 2) - 2);
}
static __device__ unsigned fcptLightSecond(unsigned n) { return hookScene().lights[n].child; }
// A light's slot, its triangle's number or a lamp's material's, whose trail of 64 bits is x low and y high; none of a
// strand, which no light sampling picks
static __device__ unsigned fcptLightSlot(FKHit hit) {
    return hit.is_point_light ? hookScene().count + 1 + hit.instance_index
        : STRAND(hookScene(), hit.instance_index) ? NONE : key(hookScene(), nativeHit(hit));
}
// The kinds of rays a light is hidden from, a bit each from a diffuse one's on
static __device__ unsigned fcptLightHidden(FKHit light) {
    const unsigned slot = used(VEILED) && light.instance_index != NONE ? fcptLightSlot(light) : NONE;
    return slot != NONE ? hookScene().materials[slot].opaque / VEIL % 16 : 0;
}
static __device__ uint4 fcptLightTrail(unsigned j) {
    const unsigned long long trail = hookScene().trails[j];
    return make_uint4(unsigned(trail), unsigned(trail >> 32), 0, 0);
}
static __device__ bool fcptSlotLeaf(unsigned n, unsigned j) {
    if (j >= hookScene().count + 1) // A lamp's slot, owned by none, held by a lamp's leaf alone
        return hookScene().lights[n].leaf >= 2 && hookScene().lights[n].child == j;
    const Hit light = owned(hookScene(), j);
    return hookScene().lights[n].child == light.triangle && hookScene().lights[n].instance == light.instance;
}
// FK: its lights the lamps, each at its center of its radius, shaded as emitters
static __device__ FKLight fcptLight(unsigned index) {
    const float4 lamp = hookScene().lamps[4 * index];
    return {make_float3(lamp.x, lamp.y, lamp.z), 0, {}, 0, fmaxf(lamp.w, 0)};
}
static __device__ float4 fcptLightShape(unsigned index, unsigned row) { return hookScene().lamps[4 * index + 1 + row]; }
static __device__ float fcptLightSpread(unsigned index) { return hookScene().lamps[4 * index + 3].w; }
static __device__ unsigned fcptTriangleOffset(unsigned instance) { return hookScene().instances[instance].first; }
static __device__ __noinline__ float3 fcptCalculatePointLightContrib(unsigned index, float3 dir, unsigned depth,
    unsigned lobe, float length) {  // A lamp's, by its program, as the world's, kept out of the walk's hit path; none
    if (!used(LAMP)) return make_float3(0, 0, 0); // compiled where the scene has no lamp
    return environment(hookScene(), dir, Ray{lobe == LOBE_NONE, false, lobe, float(depth), length}, 1 + index);
}
// The world the renderer shades escapes by, along an escape's direction from FK's vertex b, the renderer's bounce
// b + 2, left by FK's lobe; FK takes it for its environment map wherever its size passes 1 x 1, which none has: the
// world always shades. No ambient color without a world. By no lobe a camera ray's, past a cutout: where the world
// tells rays apart, its light samples ask by each lobe
static __device__ float3 fcptEnvMapSample(float3 dir, unsigned depth, unsigned lobe) {
    const bool escape = used(GUIDED) && lobe & LOBE_ESCAPE; // An escape's, flagged where guided: its guides
    if (escape) lobe &= ~LOBE_ESCAPE;
    const float3 seen = environment(hookScene(), dir, Ray{lobe == LOBE_NONE, false, lobe, float(depth + 2u), 0});
    if (escape && hookScene().guiding) escaped(hookScene(), seen);
    return seen;
}
// Its luminance CDF by cell, (cdf, share), the marginal in the last column; none where the world is not sampled
static __device__ float4 fcptEnvironmentCdf(uint2 cell) {
    const float2 c = hookScene().environmentCdf[cell.y * hookScene().cdfWidth + cell.x];
    return make_float4(c.x, c.y, 0, 0);
}
static __device__ uint2 fcptEnvironmentCdfSize() {
    return used(SKY) ? make_uint2(hookScene().cdfWidth, hookScene().cdfHeight) : make_uint2(0, 0);
}
static __device__ uint2 fcptEnvironmentMapSize() { return make_uint2(2, 2); }
static __device__ float3 fcptAmbient() { return make_float3(0, 0, 0); }
static __device__ unsigned fcptMaxBounces() { return hookScene().settings.bounces; }
// The Cycles light paths past the bounces, as Blender holds them: the per-kind bounces in six bits each (diffuse,
// glossy, transmission, volume, transparent)
static __device__ unsigned fcptBounceLimits() {
    const Settings& s = hookScene().settings;
    return s.diffuse | s.glossy << 6 | s.transmission << 12 | s.volume << 18 | s.transparent << 24;
}
static __device__ FKHit fcptReservoirHit(Reservoir r) { return {r.rc.uv, r.rc.instance, r.rc.triangle, 0, 0}; }
static __device__ void fcptWithReservoirHit(Reservoir* r, const FKHit* hit) { r->rc = nativeHit(*hit); }
// Reuse-pass hooks: a pixel's domain is its seed's camera ray (pixelDomain); none off the image or on a miss
// A lamp seen first, at its point, none along a blind ray, else within FK's POW32; to the renderer a miss
static __device__ FKDomain fkDomain(const Domain& dom) {
    const Scene& scene = hookScene();
    const FKDomain own = {dom.x0, dom.x1, {dom.hit.uv, dom.hit.triangle == NONE ? NONE : dom.hit.instance,
        dom.hit.triangle, 0, length(dom.x1 - dom.x0)}, dom.width, dom.spread, dom.raster};
    const float reach = dom.hit.triangle != NONE ? own.hit.distance : dom.spread < 0 ? 0 : 4294967296.0f;
    if (!scene.lampsSeen || !(reach > 0)) return own; // No lamp the camera sees: none to look for
    const float3 dir = normalize(dom.x1 - dom.x0);
    float t = 0; // Its lamps alone, which pixelDomain passes, but those hidden from it, as the walk's traversal
    Hit lamp = traverse(scene, dom.x0, dir, reach, t, NONE, 0, LAMPED);
    for (bool first = true; lamp.triangle != NONE && scene.materials[key(scene, lamp)].hidden & 1; first = false) {
        if (first) t = __uint_as_float(__float_as_uint(t) - 1);
        lamp = nextLayer(scene, dom.x0, dir, reach, t, first ? NONE : key(scene, lamp), LAMPED);
    }
    return lamp.triangle != NONE ? FKDomain{dom.x0, dom.x0 + t * dir,
        {{}, lamp.triangle - scene.instances[lamp.instance].first, 0, 1, t}, dom.width, dom.spread, dom.raster} : own;
}
static __device__ Domain nativeDomain(const FKDomain& dom) {
    return {dom.x0, dom.x1, dom.hit.is_point_light ? Hit{NONE, NONE} : nativeHit(dom.hit), dom.width, dom.spread,
        dom.raster};
}
// The scene the previous frame traced: the anchor's on a view's first frame, which reuses its reservoirs
static __device__ const Scene& previousScene() { return hookScene().sample == 0 ? *hookScene().anchor : hookScene(); }
static __device__ uint3 imageSize() { return make_uint3(hookScene().width, hookScene().height, 1); }
// Every pixel on the image is current, a miss keeping its confidence; the passes draw its domain from the seed
static __device__ bool fcptCurrentDomain(int2 p, FKDomain* dom) {
    *dom = {};
    dom->hit.instance_index = NONE;
    return onImage(p);
}
static __device__ bool fcptStoredDomainInitial(int2 p, unsigned seed, FKDomain* dom) {
    if (used(GUIDED) && hookScene().guiding) { // A path's guides start, its pixel's own
#ifdef REGEN_MODULE
        const unsigned t = threadIndex();
        hookScene().deferred[t] = make_float4(1, 1, 1, 1), hookScene().seen[t] = pixelIndex(p);
#else
        hookScene().deferred[pixelIndex(p)] = make_float4(1, 1, 1, LATER ? 0 : 1);
#endif
    }
#ifdef REGEN_MODULE
    if (used(FILM)) clearSamples()[hookScene().width * hookScene().height + threadIndex()] = __uint_as_float(pixelIndex(p));
#endif
    if (!onImage(p)) return false;
    const Domain own = pixelDomain(hookScene(), VIEW(hookScene().camera), pixelIndex(p), imageSize(), seed,
        hookScene().jitter);
#if !defined(REGEN_MODULE) && !defined(WAVE_MODULE) // The first sample's, which neither runs of a render giving passes
    if (used(PASSED) && hookScene().threshold >= 0) {
        float& told = hookScene().accumulation[hookScene().width * hookScene().height + pixelIndex(p)].w;
        if (told == 0) told = depthOf(hookScene(), own);
    }
#endif
#ifdef EXTENDED // A custom camera's throughput of the pixel's own sample, in a launch over the image its own thread's
    const uint3 at = optixGetLaunchIndex();
    if (hookScene().lensed && optixGetLaunchDimensions().y > 1 && int(at.x) == p.x && int(at.y) == p.y)
        hookScene().lensed[pixelIndex(p)] = own.throughput;
#endif
    *dom = fkDomain(own);
    return dom->hit.instance_index != NONE;
}
static __device__ bool fcptStoredDomainTemporal(int2 p, unsigned seed, FKDomain* dom) {
    return fcptStoredDomainInitial(p, seed, dom);
}
static __device__ FKDomain fcptPreviousDomain(int2 q, unsigned seed) {
    return fkDomain(pixelDomain(previousScene(), VIEW(hookScene().previousCamera), pixelIndex(q), imageSize(), seed,
        hookScene().previousJitter));
}
// By no sample's seed: what finds a pixel's history must depend on none of the samples reused
static __device__ FKDomain fcptCenterDomain(int2 p, bool previous) {
    const Scene& scene = hookScene();
    return fkDomain(previous ? pixelDomain(previousScene(), VIEW(scene.previousCamera), pixelIndex(p), imageSize(), 0,
        scene.previousJitter, true)
        : pixelDomain(scene, VIEW(scene.camera), pixelIndex(p), imageSize(), 0, scene.jitter, true));
}
static __device__ float2 fcptPixelOf(float3 position, bool previous) {
    return previous ? project(VIEW(hookScene().previousCamera), position, imageSize())
        : project(VIEW(hookScene().camera), position, imageSize());
}
// Within a view the camera and the scene stay, so every sample keeps its domain; a view's first frame reuses the
// anchor's, whose scene it shifts into
static __device__ bool fcptSceneUnchanged() { // A view's later frames, but where a DLSS frame's jitter stepped
    const Scene& scene = hookScene();
    return scene.sample > 0 && !(used(DLSS_GUIDED) && (scene.jitter.x != scene.previousJitter.x
        || scene.jitter.y != scene.previousJitter.y));
}
static __device__ bool fcptPreviousScenes() { return true; }
static __device__ bool fcptReservoirsKept() { return hookScene().previousHead; } // None in a frame nobody reads them of
// The walk as the callables run it: generating, or replaying in this scene or the previous frame's
static __device__ Shift fcptWalk(FKDomain dom, const Reservoir& r, bool replay, float scale, Selection* sel) {
    const Domain native = nativeDomain(dom);
    return optixDirectCall<Shift>(replay ? 1 : 0, &native, &r, scale, replay ? nullptr : sel);
}
// A regenerating launch's first walks, by the walk's instance that regenerates
static __device__ Shift fcptWalkRegen(FKDomain dom, Reservoir r, float scale, Selection* sel) {
    const Domain native = nativeDomain(dom);
    return optixDirectCall<Shift>(0, &native, &r, scale, sel); // Its pipeline's one callable
}
static __device__ Shift fcptShiftPrevious(FKDomain dom, Reservoir r) {
    // Nothing to shift, or nothing seen there
    if (r.w <= 0.0f || dom.hit.instance_index == NONE) return Shift{make_float3(0, 0, 0), 0};
    const Domain native = nativeDomain(dom);
    return optixDirectCall<Shift>(hookScene().sample == 0 ? 2 : 1, &native, &r, 0.0f, (Selection*)nullptr);
}
#ifdef BDPT_MODULE
static __device__ unsigned probeProgram(unsigned instance, unsigned triangle) { // The step a material's program starts at, which tells the material
    return instance == NONE ? 0 : hookScene().materials[key(hookScene(), instance, triangle)].program;
}
template <class P> static __device__ __noinline__ void fcptProbe(P* path, unsigned seed, unsigned kind, unsigned t, float3 light, float weight, float hero) {
    const uint3 at = optixGetLaunchIndex();
    printf("PT %u %u %u k %u t %u L %.4g %.4g %.4g w %.3g hero %.4f n %u\n", at.x, at.y, seed, kind, t, light.x, light.y, light.z, weight, hero, path->n);
    for (unsigned i = 0; i < path->n && i < 14u; ++i) printf("PS %u %u %u %u %u %u %.4g %.4g %.4g %.3g\n", at.x, at.y, seed, i, path->code[i], probeProgram(path->instance[i], path->triangle[i]),
        path->a[i].x, path->a[i].y, path->a[i].z, path->a[i].w);
}
static __device__ __noinline__ void fcptProbeLight(unsigned seed, unsigned i, unsigned instance, unsigned triangle, float3 p, float beta) {
    printf("PL %u %u %u %.4g %.4g %.4g %.3g\n", seed, i, instance == NONE ? 1u : probeProgram(instance, triangle), p.x, p.y, p.z, beta);
}
static __device__ __noinline__ void fcptProbeSplat(float2 raster, unsigned seed, unsigned n, unsigned kind, float3 light, float weight, float hero) {
    printf("PX %.1f %.1f %u n %u k %u L %.4g %.4g %.4g w %.3g hero %.4f\n", raster.x, raster.y, seed, n, kind, light.x, light.y, light.z, weight, hero);
}
// Bidirectional phases in sibling direct callables (slots 1 and 2) so OptiX takes max, not sum, of their stacks
template <class L, class S> static __device__ unsigned fcptBdptLight(unsigned seed, uint2 bundle, unsigned last,
    float scale, float share, float hero, float3 spectral_weight, bool parted, unsigned* parts, L* lights, S* start) {
    return optixDirectCall<unsigned, unsigned, uint2, unsigned, float, float, float, float3, unsigned, unsigned*, L*, S*>(
        1, seed, bundle, last, scale, share, hero, spectral_weight, parted, parts, lights, start);
}
template <class D, class L, class S> static __device__ void fcptBdptSample(const D& dom, unsigned seed, unsigned last,
    float share, unsigned count, L* lights, const S& start, float hero, unsigned* parts, float3* color) {
    optixDirectCall<void, const D*, unsigned, unsigned, float, unsigned, L*, const S*, float, unsigned*, float3*>(
        2, &dom, seed, last, share, count, lights, &start, hero, parts, color);
}
#endif
static __device__ unsigned fcptSamples() { return hookScene().settings.paths; }
static __device__ unsigned fcptRestirDecorrelation() { return hookScene().settings.decorrelation; }
static __device__ void storeReservoir(uint4* heads, ReservoirTail* tails, unsigned* bounces, unsigned i,
    const Reservoir& r) {
    heads[i] = make_uint4(r.seed, r.path, __float_as_uint(r.w), __float_as_uint(r.c));
    tails[i] = {r.f, r.jac, r.rc, r.dir, r.radiance};
    bounces[i] = r.bounces;
}
static __device__ Reservoir fcptLoadReservoirInitial(int2 p) {
    const Scene& scene = hookScene();
    return loadReservoir(scene.initialHead, scene.initial, scene.initialBounces, pixelIndex(p));
}
static __device__ Reservoir fcptLoadReservoirPrevious(int2 q) {
    const Scene& scene = hookScene();
    return loadReservoir(scene.previousHead, scene.previous, scene.previousBounces, pixelIndex(q));
}
// Without ReSTIR the scene holds one reservoir and the initial pass stores none
static __device__ void fcptStoreReservoirInitial(int2 p, Reservoir r, FKHit x1) {
    const Scene& scene = hookScene();
    if (onImage(p) && scene.settings.restir)
        storeReservoir(scene.initialHead, scene.initial, scene.initialBounces, pixelIndex(p), r);
}
static __device__ void fcptStoreReservoirTemporal(int2 p, Reservoir r, FKHit x1) {
    const Scene& scene = hookScene();
    if (onImage(p)) storeReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, pixelIndex(p), r);
}
static __device__ void fcptStoreReservoirPrevious(int2 p, Reservoir r, FKHit x1) {
    const Scene& scene = hookScene();
    if (onImage(p)) storeReservoir(scene.previousHead, scene.previous, scene.previousBounces, pixelIndex(p), r);
}
// No layer stored beside the reservoir: its primary hit is drawn again from the sample's seed
static __device__ void fcptStorePreviousLayer(int2 p, unsigned layer, uint4 value) {}
static __device__ uint4 fcptDuplication(int2 q) {
    return make_uint4(__float_as_uint(hookScene().duplication[pixelIndex(q)]), 0, 0, 0);
}
static_assert(sizeof(Shift) == SHIFT_BYTES, "the shifts the host allocates");
static __device__ uint4 shiftTexel(const Shift& shift) {
    return make_uint4(__float_as_uint(shift.f.x), __float_as_uint(shift.f.y), __float_as_uint(shift.f.z),
        __float_as_uint(shift.jac));
}
static __device__ uint4 fcptShiftData(int2 p, unsigned layer) {
    return shiftTexel(hookScene().shifts[3 * pixelIndex(p) + layer]);
}
// The temporal round's shifts in the spatial round's first two slots and its neighbours, a pixel index, -1 for none,
// in the third: all three free until the spatial round's prepass rewrites them
static __device__ uint4 fcptTemporalShift(int2 p, unsigned layer) { return fcptShiftData(p, layer); }
static __device__ void fcptStoreTemporalShift(int2 p, unsigned layer, uint4 value) { fcptStoreShiftData(p, layer, value); }
static __device__ void fcptStoreTemporalNeighbor(int2 p, int2 q) {
    if (onImage(p)) hookScene().shifts[3 * pixelIndex(p) + 2].f.x = __int_as_float(q.x < 0 ? -1 : int(pixelIndex(q)));
}
// OptiX's temporal round unqueued: restir_temporal makes each pixel's two shifts itself
static __device__ bool fcptTemporalQueued() { return false; }
static __device__ int2 fcptLoadTemporalNeighbor(int2 p) {
    const int q = __float_as_int(hookScene().shifts[3 * pixelIndex(p) + 2].f.x);
    return q < 0 ? make_int2(-1, -1) : make_int2(q % int(hookScene().width), q / int(hookScene().width));
}
#ifdef WAVE_MODULE
static __device__ __forceinline__ bool fcptRestirUsed() { return params.restir != 0; }
#else
static __device__ __forceinline__ bool fcptRestirUsed() { return hookScene().settings.restir; }
#endif
// The world seen along a path whose camera ray hits nothing, at its share of the pixel's paths; none along a blind one
// (spread -1), off a fisheye's circle, nor on a transparent film, which counts it as clear, atomically, as a
// regenerating launch's threads trace a pixel's samples together
static __device__ float3 fcptMissed(int2 p, FKDomain dom, float scale) {
    if (dom.spread < 0) return make_float3(0, 0, 0);
    const Scene& scene = hookScene();
    if (used(FILM)) atomicAdd(clearSamples() + pixelIndex(p), SHARE * 1.0f / scene.settings.paths);
    const float3 dir = normalize(dom.x1 - dom.x0);
    float3 seen = environment(scene, dir, {true, false, LOBE_NONE, 1, 0});
    if (used(FILM)) seen = make_float3(0, 0, 0); // No conditional, whose copy turns the compile over without it too
    const unsigned slot = guideSlot();
    if (used(GUIDED) && scene.guiding && !LATER) // Its guides: the world's albedo, as Cycles' background, depth the far plane's
        blend(scene, pixelIndex(p), scene.deferred[slot].w == 1, seen, make_float3(0, 0, 0));
    if (used(DLSS_GUIDED) && scene.guiding && scene.settings.denoise == 3 && !LATER)
        dlssBlend(scene, pixelIndex(p), scene.deferred[slot].w == 1, 0, make_float3(0, 0, 0),
            scene.camera.lens.ortho ? scene.camera.lens.far - scene.camera.lens.near : scene.camera.lens.far
            / along(scene, dir), make_float2(0, 0));
    return seen / scene.settings.paths;
}
// Emission a camera's ray meets, in its share of the pixel's sum, to the pixel's passes, through a custom camera as the
// sum is; atomically, as a regenerating launch's threads trace a pixel's samples together, whose item gives the pixel, a
// wave's thread its path's
static __device__ void fcptViewedLight(unsigned item, float3 light) {
    const Scene& scene = hookScene();
#ifdef REGEN_MODULE // Its walk always tells the item: asked, the thread's index would stay alive through all of it
    const unsigned pixels = scene.width * scene.height, i = item % pixels;
#else
    const unsigned pixels = scene.width * scene.height, i = item == NONE ? guideSlot() : item % pixels;
#endif
#ifdef EXTENDED
    if (scene.lensed) light = light * scene.lensed[i];
#endif
    float4& told = scene.accumulation[pixels + i];
    light = light * SHARE;
    atomicAdd(&told.x, light.x), atomicAdd(&told.y, light.y), atomicAdd(&told.z, light.z);
}
// Added to the pixel's sum: the initial pass's with its sample counted, the spatial pass's without; through a custom
// camera times the throughput of the pixel's own sample, which its own thread stored as the initial pass drew it. A
// bidirectional launch's atomically, as other pixels' light paths splat onto it meanwhile
static __device__ void addTo(float4* sums, int2 p, float4 color) {
#ifdef BDPT_MODULE
    float4& total = sums[pixelIndex(p)];
    atomicAdd(&total.x, color.x), atomicAdd(&total.y, color.y), atomicAdd(&total.z, color.z);
    atomicAdd(&total.w, color.w);
#else
#ifdef EXTENDED
    const float3 through = hookScene().lensed ? hookScene().lensed[pixelIndex(p)] : make_float3(1, 1, 1);
    color = make_float4(color.x * through.x, color.y * through.y, color.z * through.z, color.w);
#endif
    float4& sum = sums[pixelIndex(p)];
    sum = make_float4(sum.x + color.x * SHARE, sum.y + color.y * SHARE, sum.z + color.z * SHARE,
        sum.w + (LATER ? 0 : color.w));
#endif
}
static __device__ void fcptAddColor(int2 p, float4 color) { addTo(hookScene().accumulation, p, color); }
// Light's parting past dispersive glass in a sum of its own, with every fourth sample of the view, the first one with
// it: a mean apart, added to the other's (main.cpp's join)
static __device__ __forceinline__ bool fcptPartsApart() { return used(DISPERSION); }
static __device__ unsigned fcptPartingTurn(unsigned k) {
    const unsigned s = k - (hookScene().frame - hookScene().sample) * hookScene().settings.paths;
    return s % 4 == 0 ? s / 4 : NONE;
}
// A turn weighs the samples it stands for, the view's last one fewer than four where they are no multiple of it: turns of
// foreseen partings (fcptForesees) have none, so that the others' mean over all is right for their own samples alone
static __device__ float4 turned(float4 parting) {
#ifdef BDPT_MODULE // Bidirectional's foresee none, whose light rays splat theirs unweighed
    return parting;
#else
    const float share = hookScene().turn;
    return make_float4(parting.x * share, parting.y * share, parting.z * share, parting.w * share);
#endif
}
static __device__ void fcptAddParting(int2 p, float4 parting) { addTo(partings(), p, turned(parting)); }
static __device__ unsigned fcptQueuedShifts(unsigned index) { return hookScene().queue[index]; }
// Path regeneration: a launch's items, each thread's own pixel's the first, the next taken by the queue's first word,
// which counts from the threads; each item's colour stored for the gather kernel to add in sample order
static __device__ bool fcptRegenerates() { return hookScene().items != 0; }
static __device__ unsigned fcptTakeItem() {
    const unsigned item = atomicAdd(hookScene().queue, 1u);
    return item < hookScene().items ? item : NONE;
}
static __device__ void fcptStorePathColor(unsigned item, float4 color) { hookScene().regenerated[item] = color; }
static __device__ void fcptStoreParting(unsigned item, float4 parting) { // Past the items' colours
    hookScene().regenerated[hookScene().items + item] = turned(parting);
}
// Whether a pixel's paths leave dispersive glass parted too wide, as gather found by its earlier launches (partingsKnown):
// asked by launches of a whole turn alone, so that a turn and the samples it stands for are of one kind
static __device__ bool fcptForesees(unsigned item) {
    const Scene& scene = hookScene();
    const unsigned pixels = scene.width * scene.height;
    return scene.items == REGENERATED * pixels && scene.sample % REGENERATED == 0
        && partingsKnown(scene)[item % pixels] & 1;
}
static __device__ void fcptForetell(unsigned item, bool wide) { // No launch reads what its own paths tell
    const Scene& scene = hookScene();
    atomicAdd(&partingsKnown(scene)[item % (scene.width * scene.height)], wide ? PARTED_WIDE : PARTED);
}
#ifdef WAVE_MODULE
// A wave path's state, at its index in states of the walk's own size, and its key, alone where the path ended
template <class T> static __device__ void fcptWaveSave(unsigned path, const T& state, unsigned key) {
    static_assert(sizeof(T) == WAVE_STATE_BYTES && alignof(T) <= 16, "a wave path's state the buffer's stride exactly");
    if (key != WAVE_ENDED) ((T*)hookScene().waveState)[path] = state;
    hookScene().waveKeys[path] = key;
}
template <class T> static __device__ void fcptWaveLoad(unsigned path, T* state) {
    *state = ((const T*)hookScene().waveState)[path];
}
// ReSTIR's part of a wave path's state, in a buffer of its own of the walk's size
template <class T> static __device__ void fcptWaveSaveRestir(unsigned path, const T& state) {
    static_assert(sizeof(T) == WAVE_RESTIR_BYTES && alignof(T) <= 16, "a wave path's ReSTIR state the buffer's stride");
    ((T*)hookScene().waveRestir)[path] = state;
}
template <class T> static __device__ void fcptWaveLoadRestir(unsigned path, T* state) {
    *state = ((const T*)hookScene().waveRestir)[path];
}
// The path's trail through casters, behind the states of the view's every path, in a scene with casters alone
template <class T> static __device__ void fcptWaveTrailSave(unsigned path, const T& trail) {
    static_assert(sizeof(T) == WAVE_TRAIL_BYTES && alignof(T) <= 16, "a wave path's trail the buffer's stride exactly");
    const Scene& scene = hookScene();
    ((T*)(scene.waveState + size_t(scene.width) * scene.height * WAVE_STATE_BYTES))[path] = trail;
}
template <class T> static __device__ void fcptWaveTrailLoad(unsigned path, T* trail) {
    const Scene& scene = hookScene();
    *trail = ((const T*)(scene.waveState + size_t(scene.width) * scene.height * WAVE_STATE_BYTES))[path];
}
// The hit's material's program (its first row), the last key for a miss (the path escapes at its next vertex)
static __device__ unsigned fcptWaveKey(FKHit hit) {
    const unsigned n = hookScene().waveKeyCount;
    return hit.instance_index == NONE ? n - 1 : min(hookScene().materials[hit.is_point_light // A lamp's material's slot
        ? hookScene().count + 1 + hit.instance_index : key(hookScene(), nativeHit(hit))].program, n - 2);
}
#endif
#ifdef BDPT_MODULE
// A bidirectional view's camera, perspective alone (main.cpp): a pinhole, or a thin lens of aperture() over its disk or
// polygon, as pbrt-v3's PerspectiveCamera has its importance. Its image plane at depth d along forward spans the
// half-axes x and y, A_z1 = 4 |x| |y| / d^2 at depth 1; the lens's area, a pinhole's 1. A ray along dir at cosine c to
// forward: pdf_dir = 1 / (A_z1 c^3) over solid angle, pdf_pos = 1 / lens area, importance We = 1 / (A_z1 area c^4),
// so that a camera ray's We c / (pdf_pos pdf_dir) is 1, as the camera paths' throughput starts; We over the whole
// image, so that a light path's splats sum to the pixels' means over the samples, one light path each
static __device__ float3 cameraForward(const Camera& camera) { return normalize(cross(camera.y, camera.x)); }
static __device__ float imageArea(const Camera& camera) {
    const float depth = dot(camera.z, cameraForward(camera));
    return 4 * length(camera.x) * length(camera.y) / (depth * depth);
}
static __device__ float lensArea(const Lens& lens) { // aperture()'s: the disk's, or the polygon's of its blades
    if (!(lens.aperture > 0)) return 1;
    const float r2 = lens.aperture * lens.aperture;
    return (lens.blades >= 3 ? 0.5f * lens.blades * r2 * sinf(2 * PI / lens.blades) : PI * r2) / lens.ratio;
}
// The pixel a ray from the lens point o along dir reaches: through the focus plane's point, which the pinhole sees
// there, a pinhole's own; (-1, -1) off the image
static __device__ float2 rasterOf(const Camera& camera, float3 o, float3 dir, float c) {
    [[maybe_unused]] const Projection& cameraProjection = hookScene().cameraProjection; // None: perspective alone
    const float3 q = camera.lens.aperture > 0 ? o + dir * (camera.lens.focus / c) : o + dir;
    const float2 raster = project(VIEW(camera), q, imageSize());
    return raster.x >= 0 && raster.y >= 0 && raster.x < hookScene().width && raster.y < hookScene().height ? raster
        : make_float2(-1, -1);
}
// A light path's vertex p connected to the camera (t = 1): a lens point by u, as aperture() draws it from its pair,
// the start of the ray from it toward p on the near plane, the pixel that ray reaches, its importance, and the lens
// point's density over solid angle at p; no importance where p is behind, off the image or outside the near and far
// planes
static __device__ CameraSample fcptSampleCamera(float3 p, float2 u) {
    const Camera& camera = hookScene().camera;
    float3 o = camera.origin;
    if (camera.lens.aperture > 0) {
        const float2 point = aperture(camera.lens, u);
        o = o + normalize(camera.x) * point.x + normalize(camera.y) * point.y;
    }
    const float3 d = p - o;
    const float distance = length(d);
    const float3 dir = d / distance;
    const float c = dot(dir, cameraForward(camera)), area = lensArea(camera.lens);
    CameraSample sample{};
    sample.origin = o, sample.start = o, sample.raster = make_float2(-1, -1);
    if (!(c > 0) || !(distance > 0)) return sample;
    sample.start = o + dir * (camera.lens.near / c), sample.raster = rasterOf(camera, o, dir, c);
    const float depth = distance * c; // Along forward, between the planes
    if (sample.raster.x < 0 || depth < camera.lens.near || depth > camera.lens.far) return sample;
    sample.importance = 1 / (imageArea(camera) * area * c * c * c * c);
    sample.pdf = distance * distance / (c * area);
    return sample;
}
// The camera's density of a camera ray starting at x0 along dir over solid angle, which it drew from its lens point:
// that point, back from the near plane; none off the image
static __device__ CameraPdf fcptCameraPdf(float3 x0, float3 dir) {
    const Camera& camera = hookScene().camera;
    const float c = dot(dir, cameraForward(camera));
    CameraPdf pdf{};
    pdf.origin = x0;
    if (!(c > 0)) return pdf;
    pdf.origin = x0 - dir * (camera.lens.near / c);
    if (rasterOf(camera, pdf.origin, dir, c).x >= 0) pdf.pdf_dir = 1 / (imageArea(camera) * c * c * c);
    return pdf;
}
// Where light paths start (main.cpp): the sun's lamp, NONE for none, then the shares of the sky and of the sun, then
// whether the scene has volumes (bit 0) and the light paths per sample asked (past it)
static __device__ uint4 fcptBdptLights() {
    const unsigned* starts = hookScene().starts;
    return make_uint4(starts[0], starts[1], starts[2], starts[3]);
}
// An emitter by u over the CDF of their power (main.cpp), its light slot, NONE for none; a slot's share of that power
static __device__ unsigned fcptBdptPick(float u) {
    const Scene& scene = hookScene();
    if (!scene.pickCount) return NONE;
    unsigned low = 0, high = scene.pickCount - 1;
    while (low < high) {
        const unsigned middle = (low + high) / 2;
        if (scene.pickCdf[middle] > u) high = middle;
        else low = middle + 1;
    }
    return scene.pickSlots[low];
}
static __device__ float fcptBdptShare(unsigned j) { return j == NONE ? 0 : hookScene().slotShares[j]; }
// The most bounces a lamp's light takes, NONE without a limit: one more in its material's bits from 15 on
static __device__ unsigned fcptLampLimit(unsigned index) {
    return (hookScene().materials[hookScene().count + 1 + index].opaque >> 15) - 1;
}
// The bounces of light paths, at most the scene's Total bounces (main.cpp)
static __device__ unsigned fcptLightBounces() { return hookScene().lightBounces; }
// Half the extent of the box about the scene's triangles and strands (main.cpp's boundingBox), about whose center
// fcptSceneSphere lies
static __device__ float3 fcptSceneExtent() { return hookScene().boxExtent; }
// A light path's contribution to the pixel at raster, of the 1 px box filter the camera's jitter draws: added to its
// sum, its samples not counted, as every pixel's sample traces one light path
static __device__ void splatTo(float4* sums, float2 raster, float3 value) {
    const int2 p = make_int2(int(floorf(raster.x)), int(floorf(raster.y)));
    if (!onImage(p)) return;
    float4& total = sums[pixelIndex(p)];
    atomicAdd(&total.x, value.x), atomicAdd(&total.y, value.y), atomicAdd(&total.z, value.z);
}
static __device__ void fcptSplat(float2 raster, float3 value) { splatTo(hookScene().accumulation, raster, value); }
static __device__ void fcptSplatParting(float2 raster, float3 value) { splatTo(partings(), raster, value); }
#endif
