// FlexKernels' scene hooks (walk.slang's HookScene) by the renderer's own functions, in the order walk.slang lists
// them: thin calls, its types converted to and from the renderer's. The scene is the one the raygens read
static __device__ const Scene& hookScene() { return *(const Scene*)optixGetSbtDataPointer(); }
static __device__ Hit nativeHit(FKHit hit) { return {hit.triangle_index, hit.instance_index, hit.uv}; }
// A miss has no instance, as the walk tests it; no point lights exist to consider. Off a surface from its lifted start; past
// a margin from a straight pass, skipping the face it leaves by, if it was reached past that margin; from no
// margin, as from a medium's vertex or past a lamp, skipping the face or lamp it starts on, if any. Seen straight from
// the camera, hidden layers passed as pixelDomain passes them
static __device__ FKHit fcptTraverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len, bool surface,
    FKHit left, bool viewed) {
    const Scene& scene = hookScene();
    float distance = 0;
    Hit hit = traverse(scene, ray.origin, ray.unit_direction, max_len, distance,
        left.instance_index != NONE && (!surface || left.distance >= MARGIN) ? key(scene, nativeHit(left)) : NONE,
        surface && left.instance_index != NONE ? MARGIN : 0);
    for (bool first = true; viewed && hit.triangle != NONE && scene.materials[key(scene, hit)].hidden != 0;
        first = false) {
        if (first) distance = __uint_as_float(__float_as_uint(distance) - 1);
        hit = nextLayer(scene, ray.origin, ray.unit_direction, max_len, distance, first ? NONE : key(scene, hit));
    }
    return {hit.uv, hit.triangle == NONE ? NONE : hit.instance, hit.triangle, 0,
        distance - retreat(scene, hit, ray.origin, distance)};
}
// FK: the sky's shadow toward a sample of the environment's CDF, which the renderer has none of until it samples its
// world by a luminance CDF
static __device__ float3 fcptShadowTransmittance(FKRay ray, float l) { return make_float3(0, 0, 0); }
// Blocked, all zero; the medium's scattering passing reads none of. The vertex's ray: its incoming segment and cone
// width
static __device__ __noinline__ float3 fcptShadowTransmittanceIn(FKRay ray, float l, float3 extinction, unsigned filling,
    unsigned random_state, unsigned depth, unsigned lobe, bool surface, float length, float width, FKHit left,
    FKHit light) {
    float3 transmitted;
    return occluded(hookScene(), ray.origin, ray.unit_direction, l, Medium{make_float3(0, 0, 0), extinction}, filling,
        random_state, Ray{depth == 0, false, lobe, float(depth), length, width}, transmitted,
        left.instance_index != NONE ? key(hookScene(), nativeHit(left)) : NONE,  // A light casting none: past all
        light.instance_index != NONE && hookScene().materials[key(hookScene(), nativeHit(light))].opaque & 4 ? 0
        : SHADOWS)
        ? make_float3(0, 0, 0) : transmitted;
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
static __device__ FKSurface walkSurface(const Scene& scene, Hit at, const Surface& surface, float3 position,
    unsigned random_state, float3 dir, float distance) {
    const float3 face = faceNormal(scene, at);
    const bool enclosed = encloses(scene, surface, at.instance);
    const bool hair = used(HAIR) && dot(surface.hair, surface.hair) > 0;  // Its fiber, which rays leave from the vertex
    const bool passes = surface.transparency > 0 || used(TRANSLUCENT) && rgb_to_greyscale(surface.translucent) > 0;
    return {surface.normal, face, hair ? 0.0f : geometryOffsetAt(scene, at, face, position, surface.normal, dir,
        distance, passes), {surface.albedo,
        surface.emissive,
        surface.roughness, surface.metallic, surface.transparency, surface.ior, make_float3(1, 1, 1),
        used(SPECULAR) ? surface.tint : make_float3(1, 1, 1), used(SPECULAR) ? surface.level : 1,
        used(TRANSLUCENT) ? surface.translucent : make_float3(0, 0, 0),
        used(SHEEN) ? surface.sheen : make_float3(0, 0, 0), used(SHEEN) ? surface.sheen_roughness : 0.5f,
        used(ANISOTROPIC) ? surface.anisotropy : 0, used(ANISOTROPIC) ? surface.anisotropic_rotation : 0,
        used(ANISOTROPIC) ? surface.tangent : make_float3(0, 0, 0), used(VELVET) ? surface.velvet : 0}, false,
        random_state, surface.coverage,
        enclosed, enclosed ? FKMedium{volume(surface).scatter, volume(surface).extinction, volume(surface).g}
        : FKMedium{},
        enclosed ? fills(scene, at.instance, at.triangle) : NONE, surface.hair};
}
// A light sample's emission as the renderer's light sampling shaded it: its emission program toward the triangle's
// face, for no ray a bounce past the vertex sampling it, and its smooth normal; the shadow ray ends at the sampled
// point itself, not lifted
static __device__ __noinline__ FKSurface fcptLightSurfaceAt(FKHit hit, float3 point, unsigned random_state, float3 dir,
    unsigned depth, float length) {
    const Scene& scene = hookScene();
    const Hit at = nativeHit(hit);
    const Corners corner = corners(scene.vertices, scene.instances[at.instance], at.triangle);
    FKSurface light = walkSurface(scene, at, shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y,
        cross(corner[1] - corner[0], corner[2] - corner[0]), dir,
        Ray{false, false, LOBE_NONE, float(depth + 1), length}, 0, true), point, random_state, dir, 0);
    light.smooth_n = smoothNormal(scene, at);
    return light;
}
// The surface as the walk's loop shades a hit
static __device__ __noinline__ FKSurface fcptSurfaceAtPath(FKHit hit, float3 origin, unsigned random_state, float width,
    unsigned layer, unsigned depth, unsigned lobe, float3 dir) {
    const Scene& scene = hookScene();
    const Hit at = nativeHit(hit);
    const float3 position = hitPosition(scene, scene.vertices, at);
    return walkSurface(scene, at, shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, smoothNormal(scene, at), dir,
        Ray{depth == 0, false, lobe, float(depth), hit.distance, width}, layer), position, random_state, dir,
        hit.distance);
}
// Whether hair is compiled in: the renderer's own switch, false in the PTX compiled without it, which folds the walk's
// hair code out; bound per scene where it is compiled
static __device__ __forceinline__ bool fcptHairUsed() { return used(HAIR); }
// Whether the walk shades a light sample's emitter only once its shadow ray lets light through: on OptiX, where many
// emitters each shaded before the test cost more than the test's branch
static __device__ __forceinline__ constexpr bool fcptShadowFirst() { return true; }
// A hair fiber's scattering, as the renderer's walk takes it: of its fiber along hair by its level, its color and the
// specular tint, which are all the hair's BSDF reads of a surface
static __device__ SampleBSDF fcptConnectHair(float3 hair, float3 albedo, float3 tint, float3 in_dir, float3 out_dir) {
    Surface fiber{};
    fiber.hair = hair, fiber.albedo = albedo, fiber.tint = tint;
    return connectHair(hookScene(), fiber, in_dir, out_dir);
}
static __device__ SampleBSDF fcptSampleHair(float3 hair, float3 albedo, float3 tint, float3 in_dir,
    unsigned random_state) {
    Surface fiber{};
    fiber.hair = hair, fiber.albedo = albedo, fiber.tint = tint;
    return sampleHair(hookScene(), fiber, in_dir, random_state);
}
static __device__ unsigned fcptLayers(FKHit hit) {
    return hookScene().materials[key(hookScene(), nativeHit(hit))].layers;
}
// Its size: stored negative, it marks an extinction drawn exactly, which FlexKernels' track() reads by its sign
static __device__ float fcptMajorant(unsigned filling) {
    return hookScene().instances[owner(hookScene(), filling)].majorant;
}
// Whether varying media are compiled in: the renderer's own constant, which folds the walk's code for them
static __device__ __forceinline__ bool fcptVaryingUsed() { return used(MEDIUM); }
// The medium a ray leaving a volume through the face of hit enters
static __device__ FKMedium fcptOutsideMedium(FKHit hit) {
    const Medium medium = outside(hookScene(), hit.instance_index);
    return {medium.scatter, medium.extinction, medium.g};
}
static __device__ __noinline__ FKMedium fcptCameraMedium(float3 direction, float distance, unsigned* filling) {
    const Medium medium = cameraMedium(hookScene(), direction, distance, *filling);
    return {medium.scatter, medium.extinction, medium.g};
}
// Coefficients of a varying medium at a point inside: the renderer's inside(), behind FlexKernels' track()
static __device__ __noinline__ FKMedium fcptMediumAt(unsigned filling, float3 p, float3 dir, MediumRay ray, float3* glow) {
    const Medium medium = inside(hookScene(), filling, p, dir, Ray{ray.camera, false, ray.lobe, float(ray.depth),
        ray.length, ray.width}, *glow);
    return {medium.scatter, medium.extinction, medium.g};
}
static __device__ float3 fcptHitPosition(FKHit hit) {
    return hitPosition(hookScene(), hookScene().vertices, nativeHit(hit));
}
static __device__ SlangMatrix<float, 3, 3> fcptWorldTriangle(unsigned instance, unsigned triangle) {
    const Corners corner = corners(hookScene().vertices, hookScene().instances[instance], triangle);
    return makeMatrix<float, 3, 3>(corner[0], corner[1], corner[2]);
}
// The light tree's nodes as FlexLight's texels: x whether a leaf (0 a node, 1 a triangle, 2 a point light, none here),
// a leaf's y its instance and z its triangle within it, which a node's leave meaningless, w unused; a node's second
// child, the first following it
static __device__ LightNode fcptLightBounds(unsigned n) { return hookScene().lights[n]; }
static __device__ uint4 fcptLightNode(unsigned n) {
    const LightNode& node = hookScene().lights[n];
    return make_uint4(node.leaf, node.instance, node.child - hookScene().instances[node.instance].first, 0);
}
static __device__ unsigned fcptLightSecond(unsigned n) { return hookScene().lights[n].child; }
// A light's slot, its triangle's number, whose trail of 64 bits is x low and y high; none of a strand, which no light
// sampling picks
static __device__ unsigned fcptLightSlot(FKHit hit) {
    return STRAND(hookScene(), hit.instance_index) ? NONE : key(hookScene(), nativeHit(hit));
}
static __device__ uint4 fcptLightTrail(unsigned j) {
    const unsigned long long trail = hookScene().trails[j];
    return make_uint4(unsigned(trail), unsigned(trail >> 32), 0, 0);
}
static __device__ bool fcptSlotLeaf(unsigned n, unsigned j) {
    const Hit light = owned(hookScene(), j);
    return hookScene().lights[n].child == light.triangle && hookScene().lights[n].instance == light.instance;
}
// FK: point lights, which the renderer has none of; no node names one
static __device__ FKLight fcptLight(unsigned index) { return {}; }
static __device__ unsigned fcptTriangleOffset(unsigned instance) { return hookScene().instances[instance].first; }
static __device__ float3 fcptCalculatePointLightContrib(unsigned index) { return make_float3(0, 0, 0); }
// The world the renderer shades escapes by, along an escape's direction from FK's vertex b, the renderer's bounce
// b + 2, left by FK's lobe; FK takes it for its environment map wherever its size passes 1 x 1, which none has: the
// world always shades. Its luminance CDF none (FK: sky sampling, which the renderer has none of until it samples its
// world by a luminance CDF), nor an ambient color without a world
static __device__ float3 fcptEnvMapSample(float3 dir, unsigned depth, unsigned lobe) {
    return environment(hookScene(), dir, Ray{false, false, lobe, float(depth + 2u), 0});
}
static __device__ float4 fcptEnvironmentCdf(uint2 cell) { return make_float4(0, 0, 0, 0); }
static __device__ uint2 fcptEnvironmentCdfSize() { return make_uint2(0, 0); }
static __device__ uint2 fcptEnvironmentMapSize() { return make_uint2(2, 2); }
static __device__ float3 fcptAmbient() { return make_float3(0, 0, 0); }
static __device__ unsigned fcptMaxBounces() { return hookScene().settings.bounces; }
static __device__ FKHit fcptReservoirHit(Reservoir r) { return {r.rc.uv, r.rc.instance, r.rc.triangle, 0, 0}; }
static __device__ void fcptWithReservoirHit(Reservoir* r, const FKHit* hit) { r->rc = nativeHit(*hit); }
