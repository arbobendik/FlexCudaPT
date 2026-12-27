import pathtracer;

// Imported types under names of their own
typealias FKHit = Hit;
typealias FKRay = Ray;
typealias FKSurface = Surface;
typealias FKMedium = Medium;
typealias FKDomain = Domain;
typealias FKLight = Light;

// Names apart from the imported ones
namespace fcpt {

struct Lens { float aperture, focus, blades, rotation, ratio, ortho, near, far; }; // Orthographic: rays along
// z's normal; near, far: depths rays start and end at
struct Camera { float3 origin, x, y, z; Lens lens; };
// A panorama: its number, 0 for none, its parameters (the range of directions over u and v, or a fisheye's) and the
// shift of its window
struct Projection { uint type; float range[8], shift[2]; };
static const uint CUSTOM_CAMERA = 8; // A custom camera's type: its program's first step in range[0], run per sample
[UnscopedEnum] enum Code : uint { END, PUSH, UV, NORMAL, IMAGE, ALPHA, NORMAL_MAP, ADD, SUBTRACT, MULTIPLY, DOT_PRODUCT,
    MAXIMUM, LOGARITHM, MULTIPLY_ADD, IMAGE_LINEAR, ALPHA_LINEAR, DIVIDE, SNAP, GENERATED, NOISE, IMAGE_CUBIC,
    ALPHA_CUBIC, POWER, EXPONENT, MINIMUM, LESS_THAN, FLOOR, MODULO, SINE, COSINE, TANGENT, ARCSINE, ARCCOSINE,
    ARCTANGENT, ARCTAN2, SINH, COSH, TANH, CROSS_PRODUCT, RGB_TO_HSV, HSV_TO_RGB, RGB_TO_HSL, HSL_TO_RGB,
    ROTATE, EQUIRECTANGULAR, MIRROR_BALL, POSITION, INCOMING, BACKFACING, DIELECTRIC,
    LIGHT_PATH, WHITE_NOISE, VORONOI, MAGIC, BRICK, OBJECT, VERTEX_COLOR, VERTEX_ALPHA,
    OBJECT_INFO, CAMERA_POINT, WINDOW, TRANSFORM, BOX, SHIFT, SHIFTED, BUMP, STORE, LOAD, ANIMATED, BAKED, SPECULAR,
    TRANSLUCENT, SHEEN, INSTANCER, ANISOTROPIC, MEDIUM, CURVES, HAIR_INFO, HAIR, PHASE, WORLD, GRID, VELVET, SKY,
    TOON, SELECT, PANORAMA, DISPERSION, WORLD_PATH, TRIANGLE, NOISE_EXTRA, COAT, LOOP, CARRIED, NEXT, GUIDED,
    DLSS_GUIDED, FOOTPRINT, LAMP, CLOSURES, IES, CAMERA_MEDIUM, MANIFOLD, DENSE, ROUGH_GLASS, METAL, RAY_LENGTH,
    FILM, PASSED, ROUGH_DIFFUSE, VEILED, SUBSURFACE, OCCLUSION, THIN, FOG_SKY,
    UNSEEN, RELIEF, SHADOWLESS, DEEP, MAPPED_CASTER, SUNWARD };
// MEDIUM, CURVES, WORLD, SKY and PANORAMA no program takes: a scene's varying media, strands, world volume, world
// sampled by its luminance and panoramic camera (CUDA's alone; its place kept, so the codes after it agree with the
// exporter's); PHASE marks a volume's Henyey-Greenstein asymmetry, VELVET a sheen of the Sheen BSDF's Ashikhmin
// distribution, TOON a toon lobe; SELECT, per channel, the second value where the first is not 0, else the third;
// DISPERSION a transmission's IOR spread by wavelength; WORLD_PATH, which no program takes, a world that reads
// Light Path; TRIANGLE of the hit's triangle its face normal, parameters or edges; NOISE_EXTRA periodic gradient,
// simplex or sparse convolution noise;
// COAT a coat's weight, roughness and IOR, its tint and normal following; FOOTPRINT the width of OSL's derivatives at
// the hit, as Cycles' ray differentials; LAMP, which no program takes, a scene with lamps; CLOSURES, one per closure at
// the start of a material's program whose Mix and Add Shaders keep several, which shading passes; IES an IES profile's
// intensity along a vector, its counts, wrap flags, angles and intensities floats from texel on; CAMERA_MEDIUM, which no
// program takes, a scene with a volume or a world volume the camera may start in; DENSE a material's density, of a
// volume or subsurface scattering, without which a scene compiles no medium; ROUGH_GLASS a share transmitted by a rough
// surface, without which none meets its facets again; METAL a material's metal, which only CUDA's programs of one scene fold;
// FILM, which no program takes, a transparent film, whose samples that see nothing are counted past the sums, a number
// a pixel (a request switching it recompiles);
// PASSED, which no program takes, a render giving passes beside its picture, four numbers a pixel between the sums and a
// transparent film's;
// ROUGH_DIFFUSE the diffuse's roughness, beside the specular's in its slot;
// SUBSURFACE the mark of a medium of subsurface scattering, on its phase;
// OCCLUSION the share of rays about a normal that leave the hit for a distance unblocked, by its own object alone where
// asked;
// THIN a rough Thin Wall's sheet in DISPERSION's place, below 0, which FlexKernels passes light through unbent: in
// extended programs alone, and no step to run;
// MAPPED_CASTER, taken by no program, a scene with a caster of caustics whose normal is mapped or bumped
struct Op { Code code; float3 value; };
// A step's code in its low byte; with IMMEDIATE an operation's second operand is its value, with LEFT its first
static const uint CODE = 255;
static const uint IMMEDIATE = 1u << 31;
static const uint LEFT = 1u << 30;
// With FROM an operand, the first with FIRST, is read from the slot in bits 8 on; with KEEP the result is kept in the
// slot in bits 13 on
static const uint FROM = 1u << 29;
static const uint FIRST = 1u << 28;
static const uint KEEP = 1u << 27, LAST = 1u << 26;
struct Surface {
    float3 normal, albedo; float metallic, roughness; float3 emissive; float transparency, ior; float3 tint;
    float level, coverage; float3 absorption; float density; float3 scatter, translucent, sheen; float sheen_roughness;
    float anisotropy, anisotropic_rotation; float3 tangent, glow, hair; float phase, velvet; float3 toon;
    float dispersion; float3 coat, coat_tint, coat_normal; float diffuse_roughness;
};
// Visibility bit of shadow rays; bits 6, 7 and 8 of SceneMaterial.opaque mark casters, surfaces passing no light and
// casters whose normal is mapped
static const uint SHADOWS = 1, MANIFOLD_CASTER = 64, SOLID = 128, MAPPED = 256, BENT = 32768;
static const uint LOBE_SAMPLED = 7; // The lobe of a light's sample, of no kind of ray, nor a camera's
static const uint BLOCKERS = 4; // Visibility bit of instances whose every triangle blocks shadow rays
// The first of the bits of SceneMaterial.opaque that hide an object from kinds of rays, and of its instance's
// visibility bits that show it to them, where such an instance has VEILS, and the mark
// of an open mesh so hidden
static const uint VEIL = 1024, KINDS = 8, VEILS = 128, OPENED = 16384;
struct SceneMaterial { float emitted; uint program, hidden, opaque, emission; };
struct Info { float location[3], color[4], index, random, axes[9]; uint attributes; };
struct LightNode { float3 low, high, w; float phi, cos_theta_o; uint child, instance; uint8_t leaf; uint2 padding; };
// texspace: location and size of the mesh's texture space; majorant: its volume's largest extinction
static const uint STRANDS = 2; // An instance's world flag of strands, in its object's space
static const uint LAMPS = 3, LAMPED = 2; // The lamps' instance's world flag, a box each, and their visibility bit
// parent: the key of the innermost volume of its kind holding its box's center, which leaving it enters, NONE for none
struct Instance { uint first, count, world; float matrix[12], adjugate[9]; Info info; float texspace[6], majorant;
    uint cells, parent, key; float size; };
static const uint MAJORANT_CELLS = 16; // Per axis over a varying volume's generated box, after that box's corners
static const uint NONE = ~0u;
struct Hit { uint triangle, instance; float2 uv; };
struct Settings {
    uint restir, decorrelation, neighbors, bounces, paths, denoise, noise, diffuse, glossy, transmission, volume,
        transparent, medium, alone, manifold;  // alone: the volume alone the camera is in; manifold: SMS guesses, or 0
};
static const int PAIRING_SIZES[] = {254, 230, 210};
static const uint QUEUE_HEADER = 3 + 2 * 40; // The shift queue's dispatch size, jobs per bin and jobs written per bin
// The passes by their indices in renderer.h's PROGRAMS
static const uint PASS_INITIAL = 0, PASS_TEMPORAL_COUNT = 1, PASS_TEMPORAL_PREPASS = 2, PASS_TEMPORAL_SHIFT = 3,
    PASS_TEMPORAL = 4, PASS_COUNT = 5, PASS_PREPASS = 6, PASS_SHIFT = 7, PASS_SPATIAL = 8, PASS_DUPLICATES = 9,
    PASS_BAKE = 10, PASS_LIGHTS = 11;
// Workgroups of a launch one high per row of them, the least count in x Vulkan guarantees, as FlexKernels' queue
// decodes them and optix_stubs.h dispatches them
static const uint ROW_GROUPS = 65535;
struct ClosureSlot { Material material; float weight; }; // A closure of a hit: its material and its weight there
// Split from 16-byte header
struct ReservoirTail { float3 f; float jac; uint4 rc; float3 dir, radiance; };
struct Scene {
    float4* accumulation; uint64_t handle; float3* vertices; float3* normals; float3* generated; float3* objects;
    float2* uvs; float4* colors; float4* tangents; Instance* instances; float4* attributes; float* passes;
    uint box; // The instance of the world's box, NONE without
    SceneMaterial* materials; LightNode* lights; uint64_t* trails; Op* ops; uint4* texels; uint count; Camera camera;
    ReservoirTail* previous; ReservoirTail* initial; ReservoirTail* temporal;
    uint4* previousHead; uint4* initialHead; uint4* temporalHead;
    uint* previousBounces; uint* initialBounces; uint* temporalBounces;
    float* duplication; Shift* shifts; int8_t* pairing[3];
    uint frame, sample; Camera previousCamera; Settings settings;
    float4* mean; float2* flow; float* trust; uint* seen; uint* previousSeen; float3* previousVertices;
    Camera denoisedCamera;
    uint64_t anchorHandle; float3* anchorVertices; float3* anchorNormals; LightNode* anchorLights;
    uint64_t* anchorTrails;
    uint4* bakeTexels; // Texels only bakes read, images and tiles
    uint64_t* images; // Of each image the materials read, its texture by its index
    float4* points; uint* segments; // Strands: their points and radius, per segment its first point and strand,
    float4* strands; // per strand its first point, point count and random number, its root's UV and color
    float4* hairs; // Per level of a hair table
    uint environmentWidth, environmentHeight; // The grid the world bakes over, none where the same every way
    float2* environmentCdf; uint cdfWidth, cdfHeight; // Its luminance CDF, its marginal in the last column
    float* cells; // The varying volumes' majorant cells, as renderer.h lists them
    float4* lamps; uint lampCount; // Per point, spot or area light its rows, as renderer.h lists them
    uint lampsSeen; // How many of them the camera sees: none, and camera rays look for no lamp
    uint* queue; // The shift queue
    Scene* anchor; // The anchor's scene, in its record
    uint width, height; // The image's size, which shift passes launched over their queue need
    Projection cameraProjection, previousCameraProjection, denoisedCameraProjection;
    uint64_t* bakeTextures; // Each bake's texture, filtered by the hardware
    uint* calls; // OptiX's alone: shade()'s calls per program at the hot call sites
    float3* lensed; // Of a custom camera, per pixel its sample's throughput; none for other cameras
    uint* noise; uint noiseSize; // The blue-noise tensor, of noiseSize^2 x 32 rank pairs by layer and row,
    float threshold; // The alpha from which on a surface tells its depth, negative where a pass tells none
    uint64_t noiseTexture; // while built; then as a layered texture of 32 layers
    float4* albedo; float4* normal; float4* specular; float* depth; // OptiX's alone: the denoisers' guides
    float2* specularFlow; float4* deferred; float4* mirrors; float2 jitter; float2 previousJitter; uint guiding;
    ClosureSlot* closures; uint closureCount; // Per launched thread its hit's closures as shaded
    uint items; float4* regenerated; // OptiX's alone: path regeneration's
    float3 sphereCenter; float sphereRadius; // The sphere about the scene, as renderer.h has it
    float3 sunAim; float sunWidth, sunShare, sunIor; // The mapped sky's sun and the glass before it, as there
#ifdef BDPT_ENTRY // The bidirectional entry's alone, so that the other entries' Scene stays as it was
    uint starts[4]; // And where its light paths start, as renderer.h has it
    float* pickCdf; uint* pickSlots; uint pickCount; float* slotShares;
    float3 boxExtent; uint lightBounces; // The box its light paths from the world start on and their bounces, as there
#endif
};
// The images' textures, bindless: RGBA8 ones as their bytes, others as their floats' words
[[vk::binding(0, 0)]] Texture2D<uint4> textures[];
[[vk::binding(1, 0)]] Texture2D<float4> filtered[]; // And as floats, RGBA8 as k / 255 decoded from sRGB if it is
[[vk::binding(2, 0)]] SamplerState samplers[4]; // Linear, by extension: repeated, extended, clipped to none, mirrored
// The blue-noise tensor's, once built (main.cpp): its view's R16G16_UINT, which a declared Rg32ui would contradict
[[vk::binding(3, 0)]] [[vk::image_format("rg16ui")]] Texture2DArray<uint2> noiseLayers;

static const int STACK = 64;
static const int SLOTS = 32; // Values a program keeps for reuse
float4 mix(float4 a, float4 b, float t) { return a * (1 - t) + b * t; }
// Repeats into [0, 1)
float wrap(float coordinate) { return min(coordinate - floor(coordinate), 0.99999994f); }
// C's remainder, of the dividend's sign
int rem(int a, int b) { return a < 0 ? -(-a % b) : a % b; }
// sin(PI * x) and cos(PI * x), x reduced exactly into [-1, 1] first
float sinpi(float x) { return sin(PI * (x - 2 * round(x / 2))); }
float cospi(float x) { return cos(PI * (x - 2 * round(x / 2))); }

// Share of a ray cone's width a mip level covers, 2^-1.5
static const float CONE_SHARE = 0.35355339;
// A hit's rounding off its face and what the walk takes it before the hit by, as in renderer.cu
static const float LIFT = 4 * 5.9604645e-8f, RETREAT = 4 * LIFT;
// Ray a surface or the world is shaded for: from the camera or a shadow ray, its lobe, bounce and length,
// and its cone: its width where it hits and the mip level of the hit's UVs that width covers
struct Ray { bool camera, shadow; uint lobe; float depth, length, width = 0, level = 0;
    float2 raster = float2(-1, -1); }; // Its sample's raster point at a camera ray's first hit, (-1, -1) else
float lightPath(Ray ray, int output) {
    switch (output) {
        case 0: return float(ray.camera);
        case 1: return float(ray.shadow);
        case 2: return float(ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_SHEEN_VELVET || ray.lobe == LOBE_TOON);
        case 3: return float(ray.lobe == LOBE_REFRACT || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_COAT);
        case 5: return float(ray.lobe == LOBE_DIFFUSE || ray.lobe == LOBE_REFLECT || ray.lobe == LOBE_SHEEN_VELVET
            || ray.lobe == LOBE_TOON || ray.lobe == LOBE_COAT);
        case 6: return float(ray.lobe == LOBE_REFRACT);
        case 8: return ray.length;
        case 12: return float(uint(ray.depth) >> 16); // Its transparent passes, above its bounces
        default: return float(uint(ray.depth) & 65535);
    }
}

// Logarithm of a to the base b, zero where undefined
float logarithm(float a, float b) { return a > 0 && b > 0 && b != 1 ? log(a) / log(b) : 0; }
float3 logarithm(float3 a, float3 b) { return float3(logarithm(a.x, b.x), logarithm(a.y, b.y), logarithm(a.z, b.z)); }
// sRGB to linear
float decode(float c) { return c < 0.04045f ? max(c, 0) / 12.92f : pow((c + 0.055f) / 1.055f, 2.4f); }
// a to the power of b, zero where undefined
float power(float a, float b) {
    return b == 0 ? 1 : a == 0 || a < 0 && b != trunc(b) ? 0 : a > 0 ? pow(a, b)
        : (fmod(b, 2) == 0 ? 1 : -1) * pow(-a, b);
}
float3 power(float3 a, float3 b) { return float3(power(a.x, b.x), power(a.y, b.y), power(a.z, b.z)); }
// RGB to HSV and HSL and back
float3 toHsv(float3 c) {
    const float high = max(c.x, max(c.y, c.z)), delta = high - min(c.x, min(c.y, c.z));
    if (high == 0 || delta == 0) return float3(0, 0, high);
    const float3 d = (float3(high, high, high) - c) / delta;
    const float h = (c.x == high ? d.z - d.y : c.y == high ? 2 + d.x - d.z : 4 + d.y - d.x) / 6;
    return float3(h < 0 ? h + 1 : h, delta / high, high);
}
float3 fromHsv(float3 c) {
    const float s = c.y, v = c.z, h = (c.x == 1 ? 0 : c.x) * 6, i = floor(h), f = h - i;
    const float p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
    return s == 0 ? float3(v, v, v) : i == 0 ? float3(v, t, p) : i == 1 ? float3(q, v, p)
        : i == 2 ? float3(p, v, t) : i == 3 ? float3(p, q, v) : i == 4 ? float3(t, p, v)
        : float3(v, p, q);
}
float3 toHsl(float3 c) {
    const float high = max(c.x, max(c.y, c.z)), low = min(c.x, min(c.y, c.z));
    const float l = min(1, (high + low) / 2), delta = high - low;
    if (delta == 0) return float3(0, 0, l);
    const float h = c.x == high ? (c.y - c.z) / delta + (c.y < c.z ? 6 : 0) : c.y == high ? (c.z - c.x) / delta + 2
        : (c.x - c.y) / delta + 4;
    return float3(h / 6, l > 0.5f ? delta / (2 - high - low) : delta / (high + low), l);
}
float3 fromHsl(float3 c) {
    const float3 n = float3(abs(c.x * 6 - 3) - 1, 2 - abs(c.x * 6 - 2), 2 - abs(c.x * 6 - 4));
    const float chroma = (1 - abs(2 * c.z - 1)) * c.y;
    return (min(max(n, 0), 1) - 0.5f) * chroma + c.z;
}
uint rotate(uint x, int k) { return x << k | x >> (32 - k); }
// Bob Jenkins' lookup3 hash of n keys
uint jenkins(int n, uint x, uint y = 0, uint z = 0, uint w = 0) {
    uint a = 0xdeadbeefu + uint(n << 2) + 13 + x, b = 0xdeadbeefu + uint(n << 2) + 13 + y;
    uint c = 0xdeadbeefu + uint(n << 2) + 13 + z;
    if (n == 4) {
        a -= c; a ^= rotate(c, 4); c += b; b -= a; b ^= rotate(a, 6); a += c; c -= b; c ^= rotate(b, 8); b += a;
        a -= c; a ^= rotate(c, 16); c += b; b -= a; b ^= rotate(a, 19); a += c; c -= b; c ^= rotate(b, 4); b += a;
        a += w;
    }
    c ^= b; c -= rotate(b, 14); a ^= c; a -= rotate(c, 11); b ^= a; b -= rotate(a, 25); c ^= b; c -= rotate(b, 16);
    a ^= c; a -= rotate(c, 4); b ^= a; b -= rotate(a, 14); c ^= b; c -= rotate(b, 24);
    return c;
}
// Hash of the bits of n floats, in [0, 1]
float hashed(int n, float x, float y = 0, float z = 0, float w = 0) {
    return float(jenkins(n, asuint(x), asuint(y), asuint(z), asuint(w))) / float(0xFFFFFFFFu);
}
// White noise of the first dims components of p, w the fourth, its value or color
[noinline] float3 white(float3 p, int dims, bool color, float w) {
    const float v = dims == 1 ? hashed(1, p.x) : dims == 2 ? hashed(2, p.x, p.y) : dims == 3 ? hashed(3, p.x, p.y, p.z)
        : hashed(4, p.x, p.y, p.z, w);
    if (!color) return float3(v, v, v);
    return dims == 1 ? float3(v, hashed(2, p.x, 1), hashed(2, p.x, 2)) : dims == 2
        ? float3(v, hashed(3, p.x, p.y, 1), hashed(3, p.x, p.y, 2)) : dims == 3
        ? float3(v, hashed(4, p.x, p.y, p.z, 1), hashed(4, p.x, p.y, p.z, 2))
        : float3(v, hashed(4, p.z, p.x, w, p.y), hashed(4, w, p.z, p.y, p.x));
}
// PCG hash of 2 to 4 integers, shifting signed
void pcg(inout uint v[4], int dims) {
    for (int k = 0; k < dims; ++k) v[k] = v[k] * 1664525u + 1013904223u;
    for (int round = 0; round < 2; ++round) {
        if (round != 0) for (int k = 0; k < dims; ++k) v[k] ^= uint(int(v[k]) >> 16);
        if (dims == 2) { v[0] += v[1] * 1664525u; v[1] += v[0] * 1664525u; }
        else if (dims == 3) { v[0] += v[1] * v[2]; v[1] += v[2] * v[0]; v[2] += v[0] * v[1]; }
        else { v[0] += v[1] * v[3]; v[1] += v[2] * v[0]; v[2] += v[0] * v[1]; v[3] += v[1] * v[2]; }
    }
    for (int k = 0; k < dims; ++k) v[k] &= 0x7FFFFFFFu;
}
// Voronoi cell's point offset into o, and its color: lookup3 in 1D, signed PCG in 2D to 4D
float3 site(int c[4], int dims, out float o[4]) {
    o = {0, 0, 0, 0};
    if (dims == 1) return float3(o[0] = hashed(1, c[0]), hashed(2, c[0], 1), hashed(2, c[0], 2));
    uint v[4] = {uint(c[0]), uint(c[1]), uint(c[2]), uint(c[3])}, u[4] = {v[0], v[1], 0, 0};
    pcg(v, dims);
    for (int k = 0; k < dims; ++k) o[k] = float(v[k]) / float(0x7FFFFFFF);
    if (dims == 2) pcg(u, 3);
    return dims == 2 ? float3(u[0], u[1], u[2]) / float(0x7FFFFFFF) : float3(o[0], o[1], o[2]);
}
struct Cell { float distance; float3 color; float position[4]; };
// Voronoi texture: F1, F2 or smooth F1 and the metric by kind, randomness and smoothness in extra
Cell voronoi(float q[4], int dims, float3 kind, float3 extra) {
    const int feature = int(kind.x), metric = int(kind.y);
    const float randomness = min(max(extra.x, 0), 1), smoothness = min(max(extra.y / 2, 0), 0.5f);
    const int reach = feature == 2 && smoothness != 0 ? 2 : 1;
    int cell[4] = {0, 0, 0, 0}, count = 1;
    for (int k = 0; k < dims; ++k) { cell[k] = int(floor(q[k])); count *= 2 * reach + 1; }
    float best[2] = {3.402823e38f, 3.402823e38f}, smooth = 0, h = -1, positions[2][4] = {{0, 0, 0, 0}, {0, 0, 0, 0}};
    float3 colors[2] = {float3(0), float3(0)};
    for (int n = 0; n < count; ++n) { // Through the cells around, the first axis fastest
        int c[4] = {0, 0, 0, 0};
        float o[4], position[4] = {0, 0, 0, 0}, sum = 0, high = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 2 * reach + 1) c[k] = cell[k] + m % (2 * reach + 1) - reach;
        const float3 color = site(c, dims, o);
        for (int k = 0; k < dims; ++k) {
            position[k] = c[k] - cell[k] + o[k] * randomness;
            const float d = abs(position[k] - (q[k] - cell[k]));
            sum += metric == 0 ? d * d : metric == 3 ? pow(d, kind.z) : d;
            high = max(high, d);
        }
        const float d = metric == 0 ? sqrt(sum) : metric == 2 ? high : metric == 3 ? pow(sum, 1 / kind.z) : sum;
        if (reach == 2) { // Smooth F1, blending every cell's in
            if (h == -1) h = 1;
            else {
                const float x = min(max(0.5f + 0.5f * (smooth - d) / smoothness, 0), 1);
                h = x * x * (3 - 2 * x);
            }
            const float correction = smoothness * h * (1 - h);
            smooth = smooth * (1 - h) + d * h - correction;
            colors[0] = mix(colors[0], color, h) - float3(1, 1, 1) * (correction / (1 + 3 * smoothness));
            for (int k = 0; k < dims; ++k)
                positions[0][k] = positions[0][k] * (1 - h) + position[k] * h - correction / (1 + 3 * smoothness);
        } else if (d < best[0]) {
            best[1] = best[0]; best[0] = d; colors[1] = colors[0]; colors[0] = color;
            for (int k = 0; k < 4; ++k) { positions[1][k] = positions[0][k]; positions[0][k] = position[k]; }
        } else if (d < best[1]) {
            best[1] = d; colors[1] = color;
            for (int k = 0; k < 4; ++k) positions[1][k] = position[k];
        }
    }
    const int f = int(feature == 1);
    Cell result = {reach == 2 ? smooth : best[f], colors[f], {0, 0, 0, 0}};
    for (int k = 0; k < dims; ++k) result.position[dims == 1 ? 3 : k] = positions[f][k] + cell[k];
    return result;
}
// From the point to the point of the cell at offset from its own
void vectorTo(int cell[4], float local[4], int dims, float randomness, int offset[4], out float v[4]) {
    int c[4] = {0, 0, 0, 0};
    float o[4];
    for (int k = 0; k < dims; ++k) c[k] = cell[k] + offset[k];
    site(c, dims, o);
    v = {0, 0, 0, 0};
    for (int k = 0; k < dims; ++k) v[k] = offset[k] + o[k] * randomness - local[k];
}
// Distance of a point to its Voronoi cell's edge, or the cell's n-sphere radius
float edge(float q[4], int dims, float randomness, bool sphere) {
    int cell[4] = {0, 0, 0, 0}, count = 1;
    float local[4] = {0, 0, 0, 0};
    for (int k = 0; k < dims; ++k) { cell[k] = int(floor(q[k])); local[k] = q[k] - cell[k]; count *= 3; }
    if (dims == 1 && !sphere) {
        float v[3];
        for (int i = -1; i <= 1; ++i) {
            int offset[4] = {i, 0, 0, 0};
            float w[4];
            vectorTo(cell, local, dims, randomness, offset, w);
            v[i + 1] = w[0];
        }
        return min(abs((v[1] + v[0]) / 2), abs((v[1] + v[2]) / 2));
    }
    float best = 3.402823e38f, closest[4] = {0, 0, 0, 0};
    int offset[4] = {0, 0, 0, 0};
    for (int n = 0; n < count; ++n) {
        int c[4] = {0, 0, 0, 0};
        float v[4], d = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 3) c[k] = m % 3 - 1;
        vectorTo(cell, local, dims, randomness, c, v);
        for (int k = 0; k < dims; ++k) d += v[k] * v[k];
        if (d < best) {
            best = d;
            for (int k = 0; k < dims; ++k) { closest[k] = v[k]; offset[k] = c[k]; }
        }
    }
    best = 3.402823e38f;
    for (int n = 0; n < count; ++n) {
        int c[4] = {0, 0, 0, 0};
        float v[4], perpendicular = 0, along = 0;
        for (int k = 0, m = n; k < dims; ++k, m /= 3) c[k] = m % 3 - 1 + (sphere ? offset[k] : 0);
        if (sphere && n == (count - 1) / 2) continue; // The nearest other point to the closest
        vectorTo(cell, local, dims, randomness, c, v);
        for (int k = 0; k < dims; ++k) {
            const float e = v[k] - closest[k];
            perpendicular += e * e;
            along += (closest[k] + v[k]) / 2 * e;
        }
        if (sphere) best = min(best, perpendicular);
        else if (perpendicular > 0.0001f) best = min(best, along / sqrt(perpendicular));
    }
    return sphere ? sqrt(best) / 2 : best;
}
// Fractal Voronoi: octaves up to the detail of distance, color or position, edge distance, or n-sphere radius
[noinline] float3 fractalVoronoi(float3 p, float3 kind, float3 extra, float3 fractal, float3 shape) {
    const float detail = min(max(fractal.x, 0), 15), roughness = min(max(fractal.y, 0), 1);
    const float rmd = detail - floor(detail), randomness = min(max(extra.x, 0), 1);
    const float farthest = shape.x;
    const int dims = int(shape.z);
    float q[4] = {p.x, p.y, p.z, shape.y};
    if (kind.x == 4) return float3(1, 1, 1) * edge(q, dims, randomness, true);
    float amplitude = 1, total = 0, scale = 1;
    if (kind.x == 3) {
        float distance = 8;
        total = farthest;
        for (int i = 0; i <= ceil(detail); ++i) {
            float r[4];
            for (int k = 0; k < 4; ++k) r[k] = q[k] * scale;
            const float octave = edge(r, dims, randomness, false);
            if (detail == 0 || roughness == 0) {
                distance = octave;
                break;
            }
            const float weight = amplitude * (i <= detail ? 1 : rmd);
            total = total * (1 - weight) + farthest / scale * weight;
            distance = distance * (1 - weight) + min(distance, octave / scale) * weight;
            scale *= fractal.z;
            amplitude *= roughness;
        }
        return float3(1, 1, 1) * (farthest > 0 ? distance / total : distance);
    }
    Cell sum = {0, float3(0), {0, 0, 0, 0}};
    for (int i = 0; i <= ceil(detail); ++i) {
        float r[4];
        for (int k = 0; k < 4; ++k) r[k] = q[k] * scale;
        const Cell octave = voronoi(r, dims, kind, extra);
        if (detail == 0 || roughness == 0) {
            total = 1;
            sum = octave;
            break;
        }
        const float weight = i <= detail ? 1 : rmd;
        total += amplitude * weight;
        sum.distance += octave.distance * amplitude * weight;
        sum.color = sum.color + octave.color * (amplitude * weight);
        for (int k = 0; k < 4; ++k)
            sum.position[k] = sum.position[k] * (1 - amplitude * weight) + octave.position[k] / scale * amplitude * weight;
        scale *= fractal.z;
        amplitude *= roughness;
    }
    if (farthest > 0) { sum.distance /= total * farthest; sum.color = sum.color / total; }
    return extra.z == 0 ? float3(1, 1, 1) * sum.distance : extra.z == 1 ? sum.color : extra.z == 2
        ? float3(sum.position[0], sum.position[1], sum.position[2]) : float3(1, 1, 1) * sum.position[3];
}
// Magic texture by the scale, depth and distortion in params
float3 magic(float3 p, float3 params) {
    const float d = params.z;
    p = float3(fmod(p.x * params.x, 2 * PI), fmod(p.y * params.x, 2 * PI), fmod(p.z * params.x, 2 * PI));
    float x = sinpi((p.x + p.y + p.z) * 5 * INV_PI), y = cospi((-p.x + p.y - p.z) * 5 * INV_PI);
    float z = -cospi((-p.x - p.y + p.z) * 5 * INV_PI);
    if (params.y > 0) { x *= d; y *= d; z *= d; }
    for (int i = 0; i < min(params.y, 10); ++i) switch (i) {
        case 0: y = -cospi((x - y + z) * INV_PI) * d; break;
        case 1: x = cospi((x - y - z) * INV_PI) * d; break;
        case 2: z = sinpi((-x - y - z) * INV_PI) * d; break;
        case 3: x = -cospi((-x + y - z) * INV_PI) * d; break;
        case 4: y = -sinpi((-x + y + z) * INV_PI) * d; break;
        case 5: y = -cospi((-x + y + z) * INV_PI) * d; break;
        case 6: x = cospi((x + y + z) * INV_PI) * d; break;
        case 7: z = sinpi((x + y - z) * INV_PI) * d; break;
        case 8: x = -cospi((-x - y + z) * INV_PI) * d; break;
        default: y = -sinpi((x - y + z) * INV_PI) * d; break;
    }
    return float3(0.5f, 0.5f, 0.5f) - float3(x, y, z) / (d != 0 ? 2 * d : 1);
}
// Brick texture's tint and mortar; a: mortar size, smoothness, bias; b: width, height, offset; c: frequencies
float3 brick(float3 p, float3 a, float3 b, float3 c) {
    const int row = int(floor(p.y / b.y)), offset_frequency = int(c.x), squash_frequency = int(c.z);
    float width = b.x, offset = 0;
    if (offset_frequency != 0 && squash_frequency != 0) {
        width *= rem(row, squash_frequency) != 0 ? 1 : c.y;
        offset = rem(row, offset_frequency) != 0 ? 0 : width * b.z;
    }
    const int column = int(floor((p.x + offset) / width));
    const float x = p.x + offset - width * column, y = p.y - b.y * row;
    uint n = uint(((row << 16) + (column & 0xFFFF) + 1013) & 0x7fffffff); // Integer noise of the brick
    n = (n >> 13) ^ n;
    const float noise = 0.5f * float((n * (n * n * 60493u + 19990303u) + 1376312589u) & 0x7fffffffu) / 1073741824.0f;
    float distance = min(min(x, y), min(width - x, b.y - y)), mortar = float((distance) < a.x);
    if (mortar != 0 && a.y != 0) {
        distance = min(max((1 - distance / a.x) / a.y, 0), 1);
        mortar = distance * distance * (3 - 2 * distance);
    }
    return float3(min(max(noise + a.z, 0), 1), mortar, 0);
}
float ramp(float a, float b, float blend) { return min(max((a / (a + b) - 0.5f * (1 - blend)) / blend, 0), 1); }
// Weights of the box projection's axes by the normal
float3 box(float3 n, float blend) {
    n = abs(n) / (abs(n.x) + abs(n.y) + abs(n.z));
    const float limit = 0.5f * (1 + blend);
    if (n.x > limit * (n.x + n.y) && n.x > limit * (n.x + n.z)) return float3(1, 0, 0);
    if (n.y > limit * (n.x + n.y) && n.y > limit * (n.y + n.z)) return float3(0, 1, 0);
    if (n.z > limit * (n.x + n.z) && n.z > limit * (n.y + n.z)) return float3(0, 0, 1);
    if (blend <= 0) return float3(1, 0, 0);
    if (n.z < (1 - limit) * (n.y + n.x)) return float3(ramp(n.x, n.y, blend), 1 - ramp(n.x, n.y, blend), 0);
    if (n.x < (1 - limit) * (n.y + n.z)) return float3(0, ramp(n.y, n.z, blend), 1 - ramp(n.y, n.z, blend));
    if (n.y < (1 - limit) * (n.x + n.z)) return float3(ramp(n.x, n.z, blend), 0, 1 - ramp(n.x, n.z, blend));
    return (n * (2 - limit) + float3(1, 1, 1) * (limit - 1)) / (2 * limit - 1);
}
// Gradient of a lattice point picked by its hash, at the offset f from it; the noise forward differentiable, so slope()
// takes its derivatives by its own steps
[ForwardDifferentiable] float gradient(uint h, float f[4], int dims) {
    if (dims == 1) return ((h & 8) != 0 ? -1 : 1) * float(1 + (h & 7)) * f[0];
    if (dims == 2) return ((h & 1) != 0 ? -1 : 1) * f[int((h & 7) >= 4)] + ((h & 2) != 0 ? -2 : 2) * f[int((h & 7) < 4)];
    if (dims == 3) h &= 15;
    const float u = f[int((h & 31) >= (dims == 3 ? 8 : 24))], v = dims == 3 ? f[h < 4 ? 1 : h == 12 || h == 14 ? 0 : 2]
        : f[(h & 31) < 16 ? 1 : 2], s = dims == 3 ? 0 : f[(h & 31) < 8 ? 2 : 3];
    return ((h & 1) != 0 ? -u : u) + ((h & 2) != 0 ? -v : v) + ((h & 4) != 0 ? -s : s);
}
[ForwardDifferentiable] float fade(float t) { return t * t * t * (t * (t * 6 - 15) + 10); }
// Repeats every 100000, half a cell off past a million, for float precision
[ForwardDifferentiable] float wrapped(float x) { return fmod(x, 100000) + 0.5f * float(abs(x) >= 1000000); }
// Signed Perlin noise of p's first components and w: lattice gradients blended by faded distances
[ForwardDifferentiable] float noise(float3 p, float w, int dims) {
    p = float3(wrapped(p.x), wrapped(p.y), wrapped(p.z));
    w = wrapped(w);
    if (dims == 3) {
        const float3 low = no_diff(floor(p));
        float sum = 0;
        for (uint corner = 0; corner < 8; ++corner) {
            const float3 d = float3(corner & 1, corner >> 1 & 1, corner >> 2), f = p - low - d;
            const uint h = jenkins(3, uint(int(low.x) + int(d.x)), uint(int(low.y) + int(d.y)),
                uint(int(low.z) + int(d.z))) & 15;
            const float u = h < 8 ? f.x : f.y, v = h < 4 ? f.y : h == 12 || h == 14 ? f.x : f.z;
            const float weight = (d.x != 0 ? fade(f.x + 1) : 1 - fade(f.x))
                * (d.y != 0 ? fade(f.y + 1) : 1 - fade(f.y)) * (d.z != 0 ? fade(f.z + 1) : 1 - fade(f.z));
            sum += weight * (((h & 1) != 0 ? -u : u) + ((h & 2) != 0 ? -v : v));
        }
        return 0.9820f * sum;
    }
    const float q[4] = {p.x, p.y, p.z, w}, scales[4] = {0.25f, 0.6616f, 0.9820f, 0.8344f};
    float sum = 0;
    [MaxIters(16)] for (int corner = 0; corner < 1 << dims; ++corner) {
        float weight = 1, f[4] = {0, 0, 0, 0};
        int x[4] = {0, 0, 0, 0};
        [MaxIters(4)] for (int k = 0; k < dims; ++k) {
            const int b = corner >> k & 1;
            x[k] = int(no_diff(floor(q[k]))) + b;
            f[k] = q[k] - no_diff(floor(q[k])) - b;
            weight *= b != 0 ? fade(f[k] + 1) : 1 - fade(f[k]);
        }
        sum += weight * gradient(jenkins(dims, uint(x[0]), uint(x[1]), uint(x[2]), uint(x[3])), f, dims);
    }
    return scales[dims - 1] * sum;
}
// Fractal noise: octaves up to the detail as fBm, multifractal, hetero terrain, hybrid or ridged multifractal
[noinline] [ForwardDifferentiable] float fractal(float3 p, float3 params, float3 extra, float w, int dims) {
    const float detail = min(max(params.x, 0), 15), roughness = max(params.y, 0), lacunarity = params.z;
    const float offset = extra.x, gain = extra.y, rmd = detail - no_diff(floor(detail));
    const int octaves = int(detail), type = int(extra.z);
    if (type < 2) {
        float scale = 1, amp = 1, maxamp = 0, sum = 0;
        [MaxIters(16)] for (int i = 0; i <= octaves; ++i, amp *= roughness, scale *= lacunarity) {
            sum += noise(p * scale, w * scale, dims) * amp;
            maxamp += amp;
        }
        const float whole = type != 0 ? sum : 0.5f * sum / maxamp + 0.5f;
        if (rmd == 0) return whole;
        sum += noise(p * scale, w * scale, dims) * amp;
        return whole * (1 - rmd) + (type != 0 ? sum : 0.5f * sum / (maxamp + amp) + 0.5f) * rmd;
    }
    float value = 0, pwr = 1, weight = 1, signal;
    switch (type) {
        case 2:
            value = 1;
            [MaxIters(16)] for (int i = 0; i <= octaves; ++i, pwr *= roughness, p = p * lacunarity, w *= lacunarity)
                value *= pwr * noise(p, w, dims) + 1;
            return rmd != 0 ? value * (rmd * pwr * noise(p, w, dims) + 1) : value;
        case 3:
            value = offset + noise(p, w, dims);
            pwr = roughness;
            p = p * lacunarity;
            w *= lacunarity;
            [MaxIters(16)] for (int i = 1; i <= octaves; ++i, pwr *= roughness, p = p * lacunarity, w *= lacunarity)
                value += (noise(p, w, dims) + offset) * pwr * value;
            return rmd != 0 ? value + rmd * (noise(p, w, dims) + offset) * pwr * value : value;
        case 4:
            [MaxIters(16)] for (int i = 0; weight > 0.001f && i <= octaves; ++i, p = p * lacunarity, w *= lacunarity) {
                weight = min(weight, 1);
                signal = (noise(p, w, dims) + offset) * pwr;
                pwr *= roughness;
                value += weight * signal;
                weight *= gain * signal;
            }
            return rmd != 0 && weight > 0.001f ? value + rmd * min(weight, 1) * (noise(p, w, dims) + offset) * pwr
                : value;
        default:
            signal = offset - abs(noise(p, w, dims));
            signal *= signal;
            value = signal;
            pwr = roughness;
            [MaxIters(16)] for (int i = 1; i <= octaves; ++i, pwr *= roughness) {
                p = p * lacunarity;
                w *= lacunarity;
                weight = min(max(signal * gain, 0), 1);
                signal = offset - abs(noise(p, w, dims));
                signal *= signal * weight;
                value += signal * pwr;
            }
            return value;
    }
}
#ifdef EXTENDED
// The lattice coordinate x wrapped into [0, n), n = floor(period) where n >= 1: x - n floor(x / n) = (x % n + n) % n
int tiled(int x, float period) { const int n = int(floor(period)); return n >= 1 ? (rem(x, n) + n) % n : x; }
// Signed gradient noise as noise()'s general loop, equal to it where no period applies, of corners tiled by the periods
float periodic(float3 p, float w, int dims, float3 period, float wPeriod) {
    const float q[4] = {wrapped(p.x), wrapped(p.y), wrapped(p.z), wrapped(w)};
    const float t[4] = {period.x, period.y, period.z, wPeriod}, scales[4] = {0.25f, 0.6616f, 0.9820f, 0.8344f};
    float sum = 0;
    for (int corner = 0; corner < 1 << dims; ++corner) {
        float weight = 1, f[4] = {0, 0, 0, 0};
        int x[4] = {0, 0, 0, 0};
        for (int k = 0; k < dims; ++k) {
            const int b = corner >> k & 1;
            x[k] = tiled(int(floor(q[k])) + b, t[k]);
            f[k] = q[k] - floor(q[k]) - b;
            weight *= b != 0 ? fade(f[k] + 1) : 1 - fade(f[k]);
        }
        sum += weight * gradient(jenkins(dims, uint(x[0]), uint(x[1]), uint(x[2]), uint(x[3])), f, dims);
    }
    return scales[dims - 1] * sum;
}
// Signed simplex noise: of n = dims, the lattice skewed by (sqrt(n + 1) - 1) / n so that its unit cubes split into
// simplices, p's cell i = floor(q + skew sum q) and its offset f0 = q - (i - unskew sum i), unskew = (1 - 1 /
// sqrt(n + 1)) / n; corner c steps by 1 along the c largest components of f0, its offset f = f0 - step + c unskew,
// weighted by (r2 - |f|^2)^4 where positive, r2 1, 0.5 or 0.6 => sum of the corners' weights times their gradients,
// scaled so that it spans [-1, 1]
float simplex(float3 p, float w, int dims) {
    const float q[4] = {p.x, p.y, p.z, w}, n = float(dims), skew = dims > 1 ? (sqrt(n + 1) - 1) / n : 0;
    const float unskew = dims > 1 ? (1 - 1 / sqrt(n + 1)) / n : 0, scales[4] = {0.4204f, 45.23f, 32.76f, 27.60f};
    float s = 0, t = 0, f0[4] = {0, 0, 0, 0}, sum = 0;
    int i[4] = {0, 0, 0, 0}, rank[4] = {0, 0, 0, 0};
    for (int k = 0; k < dims; ++k) s += q[k] * skew;
    for (int k = 0; k < dims; ++k) { i[k] = int(floor(q[k] + s)); t += i[k] * unskew; }
    for (int k = 0; k < dims; ++k) f0[k] = q[k] - (i[k] - t);
    for (int k = 0; k < dims; ++k)
        for (int j = 0; j < dims; ++j) rank[k] += int(f0[j] > f0[k] || f0[j] == f0[k] && j < k);
    for (int c = 0; c <= dims; ++c) {
        float f[4] = {0, 0, 0, 0}, d = dims == 1 ? 1.0f : dims == 2 ? 0.5f : 0.6f;
        int x[4] = {0, 0, 0, 0};
        for (int k = 0; k < dims; ++k) {
            const int step = int(rank[k] < c);
            x[k] = i[k] + step;
            f[k] = f0[k] - step + c * unskew;
            d -= f[k] * f[k];
        }
        if (d > 0) sum += d * d * d * d * gradient(jenkins(dims, uint(x[0]), uint(x[1]), uint(x[2]), uint(x[3])), f,
            dims);
    }
    return scales[dims - 1] * sum;
}
// The next uniform in [0, 1) of a cell's state, a linear congruential step: state = 1664525 state + 1013904223, its
// top 24 bits over 2^24
float drawn(inout uint state) { state = state * 1664525u + 1013904223u; return (state >> 8) / 16777216.0f; }
// Sparse convolution noise of a Gaussian times a cosine, 1 to 3D: a bandwidth of b octaves gives the Gaussian's width a
// = sqrt(pi) (2^b - 1) / (2^b + 1) at frequency 1, cut where it falls to 5%, exp(-pi a^2 r^2) = 0.05 => r = sqrt(-ln
// 0.05 / pi) / a, the lattice's cell; per cell around p's, impulses at hashed places and signs, each that Gaussian
// times cos(2 pi x . omega), omega a hashed direction (isotropic) or the given one; of n impulses per cell
// r^dims, the sum's variance n / r^dims * 1/2 * (2 a^2)^(-dims / 2) => the sum over 3 standard deviations
float convolved(float3 p, int dims, float3 direction, float bandwidth, int impulses, bool anisotropic) {
    const float two = exp2(bandwidth), a = sqrt(PI) * (two - 1) / (two + 1), radius = sqrt(-log(0.05f) / PI) / a;
    const float3 q = p / radius, low = floor(q);
    // The given direction over its length, zero kept zero
    const float3 along = direction * rsqrt(dot(direction, direction) + 1e-30f);
    float sum = 0;
    for (int cell = 0; cell < (dims == 1 ? 3 : dims == 2 ? 9 : 27); ++cell) {
        const int c[3] = {int(low.x) + cell % 3 - 1, dims > 1 ? int(low.y) + cell / 3 % 3 - 1 : 0,
            dims > 2 ? int(low.z) + cell / 9 - 1 : 0};
        uint state = jenkins(dims, uint(c[0]), uint(c[1]), uint(c[2]));
        for (int i = 0; i < impulses; ++i) {
            const float ax = c[0] + drawn(state), ay = dims > 1 ? c[1] + drawn(state) : 0;
            const float3 at = float3(ax, ay, dims > 2 ? c[2] + drawn(state) : 0), x = (q - at) * radius;
            const float sign = drawn(state) < 0.5f ? -1 : 1, phi = 2 * PI * drawn(state), z = 2 * drawn(state) - 1;
            const float3 omega = anisotropic ? along : dims == 1 ? float3(1, 0, 0) : dims == 2
                ? float3(cos(phi), sin(phi), 0) : float3(sine(z) * cos(phi), sine(z) * sin(phi), z);
            if (dot(x, x) < radius * radius) sum += sign * exp(-PI * a * a * dot(x, x)) * cos(2 * PI * dot(x, omega));
        }
    }
    const float variance = impulses / pow(radius, float(dims)) * 0.5f * pow(2 * a * a, -0.5f * dims);
    return sum / (3 * sqrt(variance));
}
// Of kind 0 and 1 periodic gradient noise, signed and in [0, 1], 2 and 3 simplex alike, 4 sparse convolution: a's w,
// dims and kind, b the periods or direction, c w's period or the bandwidth, impulses and whether anisotropic
[noinline] float noiseExtra(float3 p, float3 a, float3 b, float3 c) {
    const int dims = int(a.y), kind = int(a.z);
    const float v = kind < 2 ? periodic(p, a.x, dims, b, c.x) : kind < 4 ? simplex(p, a.x, dims)
        : convolved(p, dims, b, c.x, int(c.y), c.z != 0);
    return kind == 1 || kind == 3 ? 0.5f * v + 0.5f : v;
}
#endif
// Cubic B-spline weights of the four texels around t
float spline(float t, int k) {
    return k == 0 ? (1 - t) * (1 - t) * (1 - t) / 6 : k == 1 ? (t * t * (3 * t - 6) + 4) / 6
        : k == 2 ? (t * (t * (3 - 3 * t) + 3) + 1) / 6 : t * t * t / 6;
}
float splineSlope(float t, int k) { // Their derivatives
    return k == 0 ? (t - 1) * (1 - t) / 2 : k == 1 ? t * (3 * t - 4) / 2 : k == 2
        ? (t * (2 - 3 * t) + 1) / 2 : t * t / 2;
}
#ifdef EXTENDED
float iesCubic(float a, float b, float c, float d, float x) { // Catmull-Rom between b and c
    return 0.5f * (((d + 3.0f * (b - c) - a) * x + (2.0f * a - 5.0f * b + 4.0f * c - d)) * x + (c - a)) * x + b;
}
// The texels' kth float
float floatAt(Scene* scene, uint k) { return asfloat(scene.texels[k / 4][k % 4]); }
float iesColumn(Scene* scene, uint at, int j, int vn, int wraps, float vf) { // Cubic over the vertical angles
    const float b = floatAt(scene, at + j), c = floatAt(scene, at + j + 1);
    float a = b, d = c;
    if (j > 0) a = floatAt(scene, at + j - 1); else if ((wraps & 2) != 0) a = floatAt(scene, at + 1);
    if (j + 2 < vn) d = floatAt(scene, at + j + 2); else if ((wraps & 4) != 0) d = floatAt(scene, at + vn - 2);
    return iesCubic(a, b, c, d, vf);
}
float ies(Scene* scene, uint texel, float3 a) { // I(h, v), v = acos(-a.z), h = atan2(a.x, a.y) + pi: 0 outside
    // the table, else cubic over v per column, then over h; past an end its wrapped neighbour where flagged, else it
    const uint h = 4 * texel + 3; // Its counts and wraps, angles and intensities, four floats to a texel
    const int hn = int(floatAt(scene, h - 3)), vn = int(floatAt(scene, h - 2)), wraps = int(floatAt(scene, h - 1));
    const uint v = h + hn, rows = v + vn;
    if (!(dot(a, a) > 0)) return 0;
    const float3 d = normalize(a);
    const float va = acos(clamp(-d.z, -1.0f, 1.0f)), ha = atan2(d.x, d.y) + PI;
    if (va < floatAt(scene, v) || va >= floatAt(scene, v + vn - 1) || ha < floatAt(scene, h)
        || ha >= floatAt(scene, h + hn - 1)) return 0;
    int i = 0, j = 0;
    while (floatAt(scene, h + i + 1) < ha) ++i;
    while (floatAt(scene, v + j + 1) < va) ++j;
    const float hf = (ha - floatAt(scene, h + i)) / (floatAt(scene, h + i + 1) - floatAt(scene, h + i));
    const float vf = (va - floatAt(scene, v + j)) / (floatAt(scene, v + j + 1) - floatAt(scene, v + j));
    const float b = iesColumn(scene, rows + i * vn, j, vn, wraps, vf);
    const float c = iesColumn(scene, rows + (i + 1) * vn, j, vn, wraps, vf);
    float first = b, last = c;
    if (i > 0) first = iesColumn(scene, rows + (i - 1) * vn, j, vn, wraps, vf);
    else if ((wraps & 1) != 0) first = iesColumn(scene, rows + (hn - 2) * vn, j, vn, wraps, vf);
    if (i + 2 < hn) last = iesColumn(scene, rows + (i + 2) * vn, j, vn, wraps, vf);
    else if ((wraps & 1) != 0) last = iesColumn(scene, rows + vn, j, vn, wraps, vf);
    return max(iesCubic(first, b, c, last, hf), 0);
}
#endif
// Texel of the op's image by its extension; RGBA8 as k / 255, sRGB decoded to linear
float4 texel(Scene* scene, Op op, uint image, int x, int y) {
    const int width = int(asuint(op.value.y) & 0xFFFFF), height = int(asuint(op.value.z) & 0xFFFFFF);
    const int extension = int(asuint(op.value.z) >> 24 & 3);
    if (extension == 2 && (x < 0 || x >= width || y < 0 || y >= height)) return float4(0, 0, 0, 0);
    if (extension == 1) { x = min(max(x, 0), width - 1); y = min(max(y, 0), height - 1); }
    // Repeated images wrap once, mirrored ones over an image and its reflection; extended and clipped are in range
    if (extension == 0) { x = (rem(x, width) + width) % width; y = (rem(y, height) + height) % height; }
    if (extension == 3) {
        x = (rem(x, 2 * width) + 2 * width) % (2 * width);
        y = (rem(y, 2 * height) + 2 * height) % (2 * height);
        x = x < width ? x : 2 * width - 1 - x; y = y < height ? y : 2 * height - 1 - y;
    }
    const uint i = y * width + x;
    uint4* texels = ((asuint(op.value.z) >> 30 & 1) != 0 ? scene.bakeTexels : scene.texels) + asuint(op.value.x);
    const bool apart = asuint(op.value.z) >> 31 != 0; // Bit 31: an image's texture, the read's; 30: of only bakes'
    if ((asuint(op.value.z) >> 26 & 3) != 1) // Floats, halves or 16-bit UNORM, a texture's whole texel by its view of
        return apart ? filtered[NonUniformResourceIndex(image)].Load(int3(x, y, 0)) : asfloat(texels[i]); // floats
    const uint4 b = apart ? textures[NonUniformResourceIndex(image)].Load(int3(x, y, 0))
        : texels[i / 4][i % 4] >> uint4(0, 8, 16, 24) & 255;
    const float4 c = float4(b) * (1.0f / 255);
    return (asuint(op.value.z) >> 29 & 1) != 0 ? float4(decode(c.x), decode(c.y), decode(c.z), c.w) : c;
}
// v from object to world or back, or from world to camera or back, by mode: point, direction or normal
float3 transform(Scene* scene, float3 v, int mode, Info info) {
    const float3 x = float3(info.axes[0], info.axes[1], info.axes[2]), y = float3(info.axes[3], info.axes[4], info.axes[5]);
    const float3 z = float3(info.axes[6], info.axes[7], info.axes[8]);
    const float3 t = float3(info.location[0], info.location[1], info.location[2]);
    const Camera c = scene.camera;
    const float3 r = normalize(c.x), u = normalize(c.y), f = normalize(cross(c.y, c.x));
    const float3 i = cross(y, z) / dot(x, cross(y, z)), j = cross(z, x) / dot(x, cross(y, z));
    const float3 k = cross(x, y) / dot(x, cross(y, z)); // The rows of the axes' inverse
    if (mode == 3) v = v - t;
    if (mode == 6) v = v - c.origin;
    switch (mode) {
        case 0: return x * v.x + y * v.y + z * v.z + t;
        case 1: return x * v.x + y * v.y + z * v.z;
        case 2: return normalize(i * v.x + j * v.y + k * v.z);
        case 3: case 4: return float3(dot(i, v), dot(j, v), dot(k, v));
        case 5: return normalize(float3(dot(x, v), dot(y, v), dot(z, v)));
        case 6: case 7: return float3(dot(r, v), dot(u, v), dot(f, v));
        case 8: return c.origin + r * v.x + u * v.y + f * v.z;
        default: return r * v.x + u * v.y + f * v.z;
    }
}
// Point shaded: UV, generated and object points, color, position, barycentrics, triangle and instance
struct Point {
    float u, v; float3 generated, object; float4 color; float3 position; float s, t; uint triangle, instance;
};
// Whether the scene's programs take the step
[vk::constant_id(0)] const uint64_t OPS0 = 0xFFFFFFFFFFFFFFFFull;
[vk::constant_id(1)] const uint64_t OPS1 = 0xFFFFFFFFFFFFFFFFull;
// The part of the passes a pipeline runs, optix_stubs.h's Part
[vk::constant_id(2)] const uint PART = 0;
static const uint PART_INITIAL = 0, PART_SPATIAL = 1, PART_SHIFT = 3;
bool used(uint code) { return ((code >> 6 == 0 ? OPS0 : OPS1) >> (code & 63) & 1) != 0; }
#ifndef EXTENDED // Nor varying media, strands, panoramas, a hit's triangle and the rarer noises
#define used(code) (code != MEDIUM && code != CURVES && code != HAIR_INFO && code != HAIR && code != GRID \
    && code != PANORAMA && code != TRIANGLE && code != NOISE_EXTRA && code != LOOP && code != CARRIED && code != NEXT \
    && code != FOOTPRINT && code != IES && code != MANIFOLD && code != VEILED && code != OCCLUSION \
    && code != THIN && used(code)) // Nor loops, footprints, IES profiles, manifold caustics, occlusion or sheets
#endif
// Asked by the kernels past the namespace, where the macro's names are not known (fkRoughGlassUsed)
bool frosted() { return used(ROUGH_GLASS); }
bool sheeted() { return used(THIN); } // For fkThinUsed past the namespace, where the macro finds no names
bool matte() { return used(ROUGH_DIFFUSE); } // For fkRoughDiffuseUsed
bool relieved() { return used(RELIEF); } // For fkReliefUsed
// For fkSheenUsed, fkVelvetUsed, fkAnisotropyUsed, fkTranslucencyUsed and fkCoatUsed
bool sheened() { return used(SHEEN); }
bool velvety() { return used(VELVET); }
bool brushed() { return used(ANISOTROPIC); }
bool lucent() { return used(TRANSLUCENT); }
bool coated() { return used(COAT); }
// A caster of a mapped normal: its derivatives' code in the program of scenes with one alone (the Makefile's mapped)
#ifdef MAPPED_CASTERS
#define NORMALS_SLOPED used(MAPPED_CASTER)
#else
#define NORMALS_SLOPED false
#endif
#define PANORAMIC(projection) (used(PANORAMA) && projection.type != 0)
#define CASE(code) case code: if (!used(code)) break;
// An operation on a and b, each on the stack, the step's own value or read from a slot; the n on the stack replaced
#define BINARY(name, result) CASE(name) { const uint c = uint(op.code); const bool own = (c & IMMEDIATE) != 0; \
    const bool from = (c & FROM) != 0, left = (c & LEFT) != 0, first = (c & FIRST) != 0; \
    const int p = top - 2 + int(own) + int(from); \
    const float3 a = own && left ? op.value : from && first ? saved[c >> 8 & 31] : stack[p]; \
    const float3 b = own && !left ? op.value : from && !first ? saved[c >> 8 & 31] : stack[top - 1]; \
    top = p + 1; stack[top - 1] = result; } break;
#ifdef EXTENDED
// Width of OSL's derivatives at a hit, as Cycles' compact ray differentials: a camera ray's change over one pixel,
// across and down, averaged, orthographic its pixel's, perspective its direction's times its length
// dD = (|normalize(plane + dx) - D| + |normalize(plane + dy) - D|) / 2, plane = D |z|^2 / (D . z) => width = t dD;
// a panorama's, a custom camera's, a shadow ray's or a bounce's its cone's, as the mips read it
float footprint(Scene* scene, Ray ray, float3 position, bool world) { // The world's position its direction
    const Camera c = scene.camera;
    const float3 dx = 2 * c.x / float(scene.width), dy = 2 * c.y / float(scene.height); // Up, as Cycles' raster
    if (!ray.camera || ray.shadow || world || scene.cameraProjection.type != 0) return ray.width;
    if (c.lens.ortho != 0) return (length(dx) + length(dy)) / 2;
    const float3 d = normalize(position - c.origin), plane = d * (dot(c.z, c.z) / dot(d, c.z));
    return length(position - c.origin) * (length(normalize(plane + dx) - d) + length(normalize(plane + dy) - d)) / 2;
}
#endif
// Derivatives of a program's values along its point's s, t and the length of the segment arriving (shade<true>): of
// the stack's and slots' values, the operands before a step and the stack's height then, the raw normal, and the edge
// a Bump's shift moves the point along (0 none) and the derivative of its offset by the length over the edge's;
// of up to two Bumps the height's slopes halfway along the step, the next one's place and whether this pass keeps them
static const int SLOPES = 10, SLOPE_SLOTS = 4; // Values and slots followed (Python's)
struct Slopes { float3 d[SLOPES][3], kept[SLOPE_SLOTS][3], in[5], raw; int at, axis, bump;
    float along; float2 middle[2]; bool halfway; };
static Slopes slopes;
// Surface the program resolves to at the point; SLOPED, its values' derivatives too, in slopes
[noinline] Surface shade<let SLOPED : bool>(Scene* scene, uint program, float3 normal, float3x3 tbn, Point point,
    float3 incoming, bool backfacing, Ray ray, Info info, float material = 0) {
    Point at = point;
    float3 stack[STACK], saved[SLOTS];
    float diffuse_roughness = 0;
    int top = 0, left = 0; // Runs its loop has left, from back: its values carried in the last slots, the first
    Op* back = scene.ops + program; // not 0 when done
    for (Op* op = scene.ops + program; op.code != END; ++op) {
        const Code code = Code(uint(op.code) & CODE);
        if (SLOPED) {
            slopes.at = top;
            for (int k = 0; k < 5; ++k) slopes.in[k] = top >= 5 - k ? stack[top + k - 5] : float3(0, 0, 0);
        }
        // Asked before the switch, whose compile a case more turns over in scenes without the step too
#ifdef EXTENDED
        if (used(OCCLUSION) && code == OCCLUSION) {
            --top; stack[top - 1] = float3(1, 1, 1) * unoccluded(scene, point, at.position, stack[top - 1],
            stack[top], ray.camera && !ray.shadow ? incoming : float3(0, 0, 0));
        } else
#endif
        if (used(ROUGH_DIFFUSE) && code == ROUGH_DIFFUSE) {
            diffuse_roughness = stack[top - 1].y;
        } else
        switch (code) {
        CASE(PUSH) stack[top++] = op.value; break;
        CASE(STORE) saved[asuint(op.value.x)] = stack[top - 1]; break;
        CASE(LOAD) stack[top++] = saved[asuint(op.value.x)]; break;
        CASE(LOOP) top -= int(asuint(op.value.y)); left = int(asuint(op.value.x)); back = op;
            for (int i = 0; i < int(asuint(op.value.y)); ++i) saved[SLOTS - 1 - i] = stack[top + i];
            break;
        CASE(NEXT) top -= int(asuint(op.value.y));
            for (int i = 0; i < int(asuint(op.value.y)); ++i) saved[SLOTS - 1 - i] = stack[top + i];
            if (--left > 0 && saved[SLOTS - 1].x == 0) op = back;
            break;
        CASE(CARRIED) stack[top++] = saved[SLOTS - 1 - asuint(op.value.x)]; break;
        CASE(SPECULAR) break;
        CASE(TRANSLUCENT) break;
        CASE(SHEEN) break;
        CASE(ANISOTROPIC) break;
        CASE(PHASE) break;
        CASE(VELVET) break;
        CASE(TOON) break;
        CASE(DISPERSION) break;
        CASE(COAT) break;
        CASE(SUBSURFACE) break;
        CASE(DENSE) break;
        CASE(ROUGH_GLASS) break;
        CASE(METAL) break;
        CASE(RAY_LENGTH) break;
        CASE(CLOSURES) break;
        CASE(HAIR) stack[top - 1] = normalize(transform(scene, tbn[0], 1, info)) * stack[top - 1].x; break; // Its fiber
        CASE(UV) stack[top++] = float3(at.u, at.v, 0); break;
        CASE(GENERATED) stack[top++] = at.generated; break;
        CASE(OBJECT) stack[top++] = at.object; break;
        CASE(TRANSFORM) --top; stack[top - 1] = transform(scene, stack[top - 1], int(stack[top].x), info); break;
        case CAMERA_POINT: case WINDOW: { // In the camera's space, right, up and forward, or of its window, of the
            if (!used(CAMERA_POINT) && !used(WINDOW)) break;
            const Camera c = scene.camera; // world along its direction from the camera
            const float3 d = program == scene.materials[scene.count].program ? at.position : at.position - c.origin;
            const float3 forward = normalize(cross(c.y, c.x));
            const float3 q = c.lens.ortho != 0 ? d - c.z : d * (dot(c.z, forward) / dot(d, forward)) - c.z; // On its
            // image plane
            const float2 uv = code == WINDOW && PANORAMIC(scene.cameraProjection)
                && scene.cameraProjection.type != CUSTOM_CAMERA ? unpanorama(scene.cameraProjection, local(c, d))
                : code == WINDOW && PANORAMIC(scene.cameraProjection) && ray.raster.x >= 0 ? ray.raster // A custom
                : float2(dot(q, c.x) / dot(c.x, c.x) + 1, dot(q, c.y) / dot(c.y, c.y) + 1) / 2; // camera's first hit
            stack[top++] = code == CAMERA_POINT ? float3(dot(d, normalize(c.x)), dot(d, normalize(c.y)),
                dot(d, forward)) : float3(uv, 0);
        } break;
        CASE(VERTEX_COLOR) stack[top++] = at.color.xyz; break;
        CASE(VERTEX_ALPHA) stack[top++] = float3(1, 1, 1) * at.color.w; break;
        CASE(OBJECT_INFO) { // Its location, color, alpha, pass index, material's pass index or random number
            const int output = int(stack[top - 1].x);
            stack[top - 1] = output == 0 ? float3(info.location[0], info.location[1], info.location[2]) : output == 1
                ? float3(info.color[0], info.color[1], info.color[2]) : float3(1, 1, 1)
                * (output == 2 ? info.color[3] : output == 3 ? info.index : output == 4 ? material : info.random);
        } break;
#ifdef EXTENDED
        CASE(TRIANGLE) { // Of the hit's triangle in the world, none off one: its face normal toward the ray, the
            // hit's parameters u and v along its edges from vertex 0, P = v0 + u (v1 - v0) + v (v2 - v0)
            // => dP/du = v1 - v0, dP/dv = v2 - v0
            const int output = int(stack[top - 1].x);
            if (point.triangle == NONE || used(CURVES) && scene.instances[point.instance].world == STRANDS) {
                stack[top - 1] = float3(0, 0, 0); break; }
            const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
            stack[top - 1] = output == 0 ? normalize(vertex.face()) * (backfacing ? -1.0f : 1.0f) : output == 1
                ? float3(point.s, point.t, 0) : output == 2 ? vertex[1] - vertex[0] : vertex[2] - vertex[0];
        } break;
        CASE(IES) stack[top - 1] = float3(1, 1, 1) * ies(scene, asuint(op.value.x), stack[top - 1]); break;
        CASE(FOOTPRINT) stack[top++] = float3(1, 1, 1) * footprint(scene, ray, at.position,
            program == scene.materials[scene.count].program); break;
        CASE(NOISE_EXTRA) top -= 3;
            stack[top - 1] = float3(1, 1, 1) * noiseExtra(stack[top - 1], stack[top], stack[top + 1], stack[top + 2]);
            break;
#endif
        CASE(HAIR_INFO) { // Of the strand at the point, else none: whether one, its intercept, by its points from the
            const bool strand = scene.instances[point.instance].world == STRANDS; // root, or random
            const float4 root = strand ? scene.strands[3 * scene.segments[2 * point.triangle + 1]] : float4(0, 0, 0, 0);
            const float output = stack[top - 1].x;
            stack[top - 1] = float3(1, 1, 1) * (output == 5 ? root.z : !strand ? 0 : output == 0 ? 1 : output == 1
                ? (point.s + scene.segments[2 * point.triangle] - asuint(root.x)) / (asuint(root.y) - 1) : 0);
        } break;
        CASE(INSTANCER) { // An instancer attribute of its instance, its color or, odd, its alpha
            const int k = int(stack[top - 1].x);
            const float4 v = scene.attributes[info.attributes + k / 2];
            stack[top - 1] = k % 2 != 0 ? float3(1, 1, 1) * v.w : v.xyz;
        } break;
        CASE(NORMAL) stack[top++] = normal; break;
        CASE(POSITION) stack[top++] = at.position; break;
        CASE(SHIFT) // Pushes its own point's index before the height there
            at = shifted(scene, point, ray, int(stack[top - 1].x)); break;
        CASE(SHIFTED) --top; stack[top - 1] = stack[top]; at = point; break;
        CASE(BUMP) { // The normal bent by the height's gradient
            top -= 4;
            const float3 n = stack[top - 1], dx = shifted(scene, point, ray, 1).position - at.position,
                dy = shifted(scene, point, ray, 2).position - at.position;
            const float3 rx = cross(dy, n), ry = cross(n, dx);
            const float det = dot(dx, rx);
            const float3 bent = n * abs(det) - ((stack[top + 1].x - stack[top].x) * rx
                + (stack[top + 2].x - stack[top].x) * ry) * (stack[top + 3].y * sign(det));
            stack[top - 1] = dot(bent, bent) > 0 ? normalize(normalize(bent) * max(stack[top + 3].x, 0)
                + n * (1 - max(stack[top + 3].x, 0))) : n;
        } break;
        CASE(INCOMING) stack[top++] = incoming; break;
        CASE(BACKFACING) stack[top++] = float3(1, 1, 1) * float(backfacing); break;
        CASE(LIGHT_PATH) stack[top - 1] = float3(1, 1, 1) * lightPath(ray, int(stack[top - 1].x)); break;
        CASE(BAKED) { // A bake's texels, halves two to a texel, read linearly at the UV, extended at its edges or
            if ((asuint(op.value.z) >> 27 & 1) != 0) { // repeating: through its texture, its index in place of its
                stack[top - 1] = filtered[NonUniformResourceIndex(uint(scene.bakeTextures[asuint(op.value.y)]))]
                    .SampleLevel(samplers[(asuint(op.value.z) >> 29 & 1) != 0 ? 0 : 1], stack[top - 1].xy, 0).xyz;
                break;
            }
            const int width = int(asuint(op.value.y)), height = int(asuint(op.value.z) & 0xFFFFFF); // width; else
            const float x = stack[top - 1].x * width - 0.5f, y = stack[top - 1].y * height - 0.5f; // its texels
            const int i = int(floor(x)), j = int(floor(y));
            const bool repeating = (asuint(op.value.z) >> 29 & 1) != 0;
            float3 c[4];
            for (int k = 0; k < 4; ++k) {
                const int a = j + k / 2, b = i + k % 2;
                const uint t = (repeating ? (rem(a, height) + height) % height : min(max(a, 0), height - 1)) * width
                    + (repeating ? (rem(b, width) + width) % width : min(max(b, 0), width - 1));
                const uint4 pair = scene.texels[asuint(op.value.x) + t / 2];
                const uint2 h = t % 2 == 0 ? pair.xy : pair.zw;
                c[k] = float3(f16tof32(h.x), f16tof32(h.x >> 16), f16tof32(h.y));
            }
            stack[top - 1] = mix(mix(c[0], c[1], x - i), mix(c[2], c[3], x - i), y - j);
        } break;
        CASE(GRID) { // A grid's voxels, halves eight to a texel, read linearly at its point in [0, 1], 0 past it
            const int n[3] = {int(asuint(op.value.y)), int(asuint(op.value.z) & 0xFFFF), int(asuint(op.value.z) >> 16)};
            const float3 g = stack[top - 1];
            const float x = g.x * n[0] - 0.5f, y = g.y * n[1] - 0.5f, z = g.z * n[2] - 0.5f;
            const int i = int(floor(x)), j = int(floor(y)), k = int(floor(z));
            // Per axis: the two neighbours' indices, clamped for a safe read (a displaced point may lie far past the
            // grid), and their weights, 0 for one past it
            const int ix[2] = {min(max(i, 0), n[0] - 1), min(max(i + 1, 0), n[0] - 1)};
            const float wx[2] = {float(uint(i) < uint(n[0])) * (1 - (x - i)),
                float(uint(i + 1) < uint(n[0])) * (x - i)};
            const int iy[2] = {min(max(j, 0), n[1] - 1), min(max(j + 1, 0), n[1] - 1)};
            const float wy[2] = {float(uint(j) < uint(n[1])) * (1 - (y - j)),
                float(uint(j + 1) < uint(n[1])) * (y - j)};
            const int iz[2] = {min(max(k, 0), n[2] - 1), min(max(k + 1, 0), n[2] - 1)};
            const float wz[2] = {float(uint(k) < uint(n[2])) * (1 - (z - k)),
                float(uint(k + 1) < uint(n[2])) * (z - k)};
            float c = 0;
            for (int m = 0; m < 8; ++m) {
                const uint t = uint((iz[m >> 2] * n[1] + iy[m >> 1 & 1]) * n[0] + ix[m & 1]);
                const uint word = scene.texels[asuint(op.value.x) + t / 8][t / 2 % 4];
                c += wx[m & 1] * wy[m >> 1 & 1] * wz[m >> 2] * f16tof32(t % 2 == 0 ? word : word >> 16);
            }
            stack[top - 1] = float3(c, c, c);
        } break;
        case IMAGE: case ALPHA: case IMAGE_LINEAR: case ALPHA_LINEAR: case IMAGE_CUBIC: case ALPHA_CUBIC: { // Repeating
            if (!used(IMAGE) && !used(ALPHA) && !used(IMAGE_LINEAR) && !used(ALPHA_LINEAR) && !used(IMAGE_CUBIC)
                && !used(ALPHA_CUBIC)) break;
            const uint width = asuint(op.value.y), height = asuint(op.value.z);
            const bool repeat = (height >> 24 & 3) == 0;
            const uint image = height >> 31 != 0 ? uint(scene.images[2 * asuint(op.value.x)]) : 0; // Its texture, once
            float x = (repeat ? wrap(stack[top - 1].x) : stack[top - 1].x) * (width & 0xFFFFF);
            float y = (repeat ? wrap(stack[top - 1].y) : stack[top - 1].y) * (height & 0xFFFFFF);
            float4 color;
            if (code == IMAGE || code == ALPHA) color = texel(scene, *op, image, int(floor(x)), int(floor(y)));
            if ((code == IMAGE_LINEAR || code == ALPHA_LINEAR) && height >> 31 != 0) // In hardware, by its
                color = filtered[NonUniformResourceIndex(uint(scene.images[2 * asuint(op.value.x) + 1]))].SampleLevel(
                    samplers[height >> 24 & 3], stack[top - 1].xy, ray.width > 0 ? ray.level + log2(float(width
                    & 0xFFFFF) * (height & 0xFFFFFF)) / 2 + (int(width) >> 20) / 64.0f : 0); // extension, at the level
                    // of its cone, its texels and the change of its point by the UVs
            else if (code == IMAGE_LINEAR || code == ALPHA_LINEAR) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floor(x)), j = int(floor(y));
                color = mix(mix(texel(scene, *op, image, i, j), texel(scene, *op, image, i + 1, j), x - i),
                    mix(texel(scene, *op, image, i, j + 1), texel(scene, *op, image, i + 1, j + 1), x - i), y - j);
            }
            if (code == IMAGE_CUBIC || code == ALPHA_CUBIC) {
                x -= 0.5f; y -= 0.5f;
                const int i = int(floor(x)), j = int(floor(y));
                color = float4(0, 0, 0, 0);
                for (int k = 0; k < 16; ++k) {
                    const float4 t = texel(scene, *op, image, i + k % 4 - 1, j + k / 4 - 1);
                    const float w = spline(x - i, k % 4) * spline(y - j, k / 4);
                    color = float4(color.x + t.x * w, color.y + t.y * w, color.z + t.z * w, color.w + t.w * w);
                }
            }
            stack[top - 1] = code == IMAGE || code == IMAGE_LINEAR || code == IMAGE_CUBIC
                ? color.xyz
                : float3(1, 1, 1) * color.w;
        } break;
        CASE(NORMAL_MAP) {
            const float3 n = transform(scene, tangentToWorldNormalMap(stack[top - 1] * 2 - float3(1, 1, 1), tbn), 2,
                info);
            stack[top - 1] = isfinite(dot(n, n)) ? n : normal;
        } break;
        BINARY(ADD, a + b)
        BINARY(SUBTRACT, a - b)
        BINARY(MULTIPLY, a * b)
        BINARY(DOT_PRODUCT, float3(1, 1, 1) * dot(a, b))
        BINARY(MAXIMUM, max(a, b))
        BINARY(LOGARITHM, logarithm(a, b))
        CASE(MULTIPLY_ADD) top -= 2; stack[top - 1] = stack[top - 1] * stack[top] + stack[top + 1]; break;
        CASE(SELECT) top -= 2; stack[top - 1] = select(stack[top - 1] != float3(0, 0, 0), stack[top], stack[top + 1]);
            break;
        BINARY(DIVIDE, safeDivide(a, b))
        CASE(SNAP) { --top;
            const float3 q = safeDivide(stack[top - 1], stack[top]);
            stack[top - 1] = floor(q) * stack[top];
        } break;
        CASE(BOX) --top; stack[top - 1] = box(stack[top - 1], stack[top].x); break;
        CASE(BRICK) top -= 3; stack[top - 1] = brick(stack[top - 1], stack[top], stack[top + 1], stack[top + 2]); break;
        CASE(MAGIC) --top; stack[top - 1] = magic(stack[top - 1], stack[top]); break;
        CASE(VORONOI) top -= 4;
            stack[top - 1] = fractalVoronoi(stack[top - 1], stack[top], stack[top + 1], stack[top + 2], stack[top + 3]);
            break;
        CASE(WHITE_NOISE) --top;
            stack[top - 1] = white(stack[top - 1], int(stack[top].x), stack[top].y != 0, stack[top].z);
            break;
        CASE(NOISE) top -= 3;
            stack[top - 1] = float3(1, 1, 1) * fractal(stack[top - 1], stack[top], stack[top + 1], stack[top + 2].x,
                int(stack[top + 2].y));
            break;
        BINARY(POWER, power(a, b))
        CASE(EXPONENT) stack[top - 1] = exp(stack[top - 1]); break;
        BINARY(MINIMUM, min(a, b))
        BINARY(LESS_THAN, float3(a < b))
        CASE(FLOOR) stack[top - 1] = floor(stack[top - 1]); break;
        BINARY(MODULO, float3(b.x != 0 ? fmod(a.x, b.x) : 0, b.y != 0 ? fmod(a.y, b.y) : 0,
            b.z != 0 ? fmod(a.z, b.z) : 0))
        // Reduced exactly
        CASE(SINE) stack[top - 1] = float3(sinpi(stack[top - 1].x * INV_PI), sinpi(stack[top - 1].y * INV_PI),
            sinpi(stack[top - 1].z * INV_PI)); break;
        CASE(COSINE) stack[top - 1] = float3(cospi(stack[top - 1].x * INV_PI), cospi(stack[top - 1].y * INV_PI),
            cospi(stack[top - 1].z * INV_PI)); break;
        CASE(TANGENT) stack[top - 1] = float3(sinpi(stack[top - 1].x * INV_PI) / cospi(stack[top - 1].x * INV_PI),
            sinpi(stack[top - 1].y * INV_PI) / cospi(stack[top - 1].y * INV_PI),
            sinpi(stack[top - 1].z * INV_PI) / cospi(stack[top - 1].z * INV_PI)); break;
        CASE(ARCSINE) stack[top - 1] = asin(min(max(stack[top - 1], -1), 1)); break;
        CASE(ARCCOSINE) stack[top - 1] = acos(min(max(stack[top - 1], -1), 1)); break;
        CASE(ARCTANGENT) stack[top - 1] = atan(stack[top - 1]); break;
        BINARY(ARCTAN2, atan2(a, b))
        CASE(SINH) stack[top - 1] = sinh(stack[top - 1]); break;
        CASE(COSH) stack[top - 1] = cosh(stack[top - 1]); break;
        CASE(TANH) stack[top - 1] = tanh(stack[top - 1]); break;
        BINARY(CROSS_PRODUCT, cross(a, b))
        CASE(RGB_TO_HSV) stack[top - 1] = toHsv(stack[top - 1]); break;
        CASE(HSV_TO_RGB) stack[top - 1] = fromHsv(stack[top - 1]); break;
        CASE(RGB_TO_HSL) stack[top - 1] = toHsl(stack[top - 1]); break;
        CASE(HSL_TO_RGB) stack[top - 1] = fromHsl(stack[top - 1]); break;
        CASE(ROTATE) { // Around the unit axis by the angle, as Rodrigues'
            top -= 2;
            const float3 v = stack[top - 1], k = stack[top];
            const float c = cospi(stack[top + 1].x * INV_PI), s = sinpi(stack[top + 1].x * INV_PI);
            stack[top - 1] = v * c + cross(k, v) * s + k * (dot(k, v) * (1 - c));
        } break;
        // Image coordinates (u, v) of a direction; with rows (its texel), v a sky table's row, as equirectangular()
        CASE(EQUIRECTANGULAR) {
            const float3 d = stack[top - 1];
            const float v = 0.5f + atan2(d.z, sqrt(d.x * d.x + d.y * d.y)) / PI;
            stack[top - 1] = float3(0.5f - atan2(d.y, d.x) / (2 * PI),
                asuint(op.value.x) != 0 ? (0.5f + 128 * (1 + sign(2 * v - 1) * pow(abs(2 * v - 1), 1.0f / 3))) / 257
                : v, 0);
        } break;
        CASE(MIRROR_BALL) { // Image coordinates of a direction on a mirror ball
            float3 d = stack[top - 1] / (length(stack[top - 1]) > 0 ? length(stack[top - 1]) : 1) - float3(0, 1, 0);
            d = d / (d.y < 0 ? 2 * sqrt(-0.5f * d.y) : 1);
            stack[top - 1] = float3(0.5f * (d.x + 1), 0.5f * (d.z + 1), 0);
        } break;
        CASE(DIELECTRIC) --top; stack[top - 1] = float3(1, 1, 1) * fresnel(abs(stack[top - 1].x), 1, stack[top].x); break;
    } if (SLOPED) slope(scene, point, normal, tbn, ray, info, *op, stack, top, saved);
    if (SLOPED && (uint(op.code) & LAST) != 0) break; // Its normal alone
    if ((uint(op.code) & KEEP) != 0) saved[uint(op.code) >> 13 & 31] = stack[top - 1]; } // Kept in its slot
    if (SLOPED) slopes.raw = stack[0];
    return Surface(normalize(stack[0]), stack[1], stack[2].x, stack[3].x, stack[4], stack[5].x, stack[6].x, stack[7],
        stack[8].x, stack[9].x, stack[10], stack[11].x, stack[12],
        used(TRANSLUCENT) && top > 13 ? stack[13] : float3(0, 0, 0), used(SHEEN) && top > 15 ? stack[14]
        : float3(0, 0, 0), used(SHEEN) && top > 15 ? stack[15].x : 0.5f, used(ANISOTROPIC) && top > 18 ? stack[16].x : 0,
        used(ANISOTROPIC) && top > 18 ? stack[17].x : 0, used(ANISOTROPIC) && top > 18 ? stack[18] : float3(0, 0, 0),
        used(MEDIUM) && top > 19 ? stack[19] : float3(0, 0, 0), used(HAIR) && top > 20 ? stack[20] : float3(0, 0, 0),
        used(PHASE) && top > 21 ? stack[21].x : 0, used(VELVET) && top > 22 ? stack[22].x : 0,
        used(TOON) && top > 23 ? stack[23] : float3(0, 0, 0),
        (used(DISPERSION) || used(THIN)) && top > 24 ? stack[24].x : 0,
        used(COAT) && top > 27 ? stack[25] : float3(0, 0.03f, 1.5f),
        used(COAT) && top > 27 ? stack[26] : float3(1, 1, 1),
        used(COAT) && top > 27 ? stack[27] : float3(0, 0, 0), diffuse_roughness);
}
// Object-space MikkTSpace frame interpolated at the triangle's barycentrics
float3x3 tangentSpace(float4* p, float3 n, float s, float t) {
    const float3 a = p[0].xyz, b = p[1].xyz;
    const float3 tangent = a + (b - a) * s + (p[2].xyz - a) * t;
    return float3x3(tangent, cross(n, tangent) * p[0].w, n);
}
float3 place(Instance instance, float3 p) { // Through the instance's transform
    return float3(instance.matrix[0] * p.x + instance.matrix[1] * p.y + instance.matrix[2] * p.z + instance.matrix[3],
        instance.matrix[4] * p.x + instance.matrix[5] * p.y + instance.matrix[6] * p.z + instance.matrix[7],
        instance.matrix[8] * p.x + instance.matrix[9] * p.y + instance.matrix[10] * p.z + instance.matrix[11]);
}
float3 turn(Instance instance, float3 n) { // Through the instance's adjugate, normalized
    return normalize(float3(n.x * instance.adjugate[0] + n.y * instance.adjugate[3] + n.z * instance.adjugate[6],
        n.x * instance.adjugate[1] + n.y * instance.adjugate[4] + n.z * instance.adjugate[7],
        n.x * instance.adjugate[2] + n.y * instance.adjugate[5] + n.z * instance.adjugate[8]));
}
// Corner normal in its object's space, mirrored where the transform mirrors faces
float3 objectNormal(Scene* scene, Instance instance, float3 n) {
    return instance.world != 0 ? transform(scene, n, 5, instance.info) : n * sign(instance.matrix[0]
        * instance.adjugate[0] + instance.matrix[1] * instance.adjugate[3] + instance.matrix[2] * instance.adjugate[6]);
}
// A triangle's corners and normals in the world, placed and turned by the instance
struct Corners {
    float3* p; Instance instance; bool normal;
    __subscript(int k) -> float3 { get { return normal ? turn(instance, p[k]) : place(instance, p[k]); } }
    float3 at(float s, float t) { return place(instance, p[0] + (p[1] - p[0]) * s + (p[2] - p[0]) * t); }
    float3 face() { return turn(instance, cross(p[1] - p[0], p[2] - p[0])); }
};
Corners corners(float3* vertices, Instance instance, uint triangle) {
    return Corners(vertices + 3 * triangle, instance, false);
}
Corners cornerNormals(float3* normals, Instance instance, uint triangle) {
    return Corners(normals + 3 * triangle, instance, true);
}
// Instance of a triangle by its number in the scene's order
uint owner(Scene* scene, uint number) { return scene.materials[number].hidden >> 1; }
// Number of an instance's triangle in the scene's order, and the triangle a number names
uint key(Scene* scene, uint instance, uint triangle) {
    return scene.instances[instance].key + triangle - scene.instances[instance].first;
}
uint key(Scene* scene, Hit hit) { return key(scene, hit.instance, hit.triangle); }
Hit owned(Scene* scene, uint key) {
    const uint instance = owner(scene, key);
    return Hit(scene.instances[instance].first + key - scene.instances[instance].key, instance, float2(0, 0));
}
// Of a triangle of an instance at its barycentrics
Point at(Scene* scene, uint instance, uint triangle, float s, float t) {
    float2* uv = scene.uvs + 3 * triangle;
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    float3* generated = scene.generated + 3 * triangle;
    float3* object = scene.objects + 3 * triangle;
    float4* color = scene.colors + 3 * triangle;
    return Point(uv[0].x + (uv[1].x - uv[0].x) * s + (uv[2].x - uv[0].x) * t,
        uv[0].y + (uv[1].y - uv[0].y) * s + (uv[2].y - uv[0].y) * t,
        generated[0] + (generated[1] - generated[0]) * s + (generated[2] - generated[0]) * t,
        object[0] + (object[1] - object[0]) * s + (object[2] - object[0]) * t,
        color[0] + (color[1] - color[0]) * s + (color[2] - color[0]) * t,
        vertex.at(s, t), s, t, triangle, instance);
}
// A strand segment's point and normal in its object, at its uv as hit
float3 strandPoint(Scene* scene, uint segment, float2 uv, out float3 n) {
    const uint code = asuint(uv.y), p = scene.segments[2 * segment];
    const float theta = (code >> 16) * (PI / 65535), phi = ((code & 65535) / 65535.0f - 0.5f) * (2 * PI);
    const float4 a = scene.points[p], b = scene.points[p + 1];
    n = float3(sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta));
    return a.xyz + (b.xyz - a.xyz) * uv.x + n * (a.w + (b.w - a.w) * uv.x);
}
// Along an edge only when a bump program asks for its height or position; the world's point stays fixed
Point shifted(Scene* scene, Point point, Ray ray, int axis) {
    if (point.triangle == NONE || used(CURVES) && scene.instances[point.instance].world == STRANDS) return point;
    const Corners vertex = corners(scene.vertices, scene.instances[point.instance], point.triangle);
    const float step = 1e-4f * max(ray.length, 1e-3f);
    return at(scene, point.instance, point.triangle,
        axis == 1 ? point.s + step / length(vertex[1] - vertex[0]) : point.s,
        axis == 2 ? point.t + step / length(vertex[2] - vertex[0]) : point.t);
}
// Surface of an instance's triangle at its barycentrics
Surface shade(Scene* scene, uint instance, uint triangle, float s, float t, float3 normal, float3 direction, Ray ray,
    bool emission = false, uint other = NONE) { // Or another program at the hit: a closure's
    if (used(CURVES) && scene.instances[instance].world == STRANDS) { // A strand's segment, its frame along its axis
        float3 n; // and normal
        const float3 o = strandPoint(scene, triangle, float2(s, t), n);
        const uint p = scene.segments[2 * triangle];
        const float3 along = normalize(scene.points[p + 1].xyz - scene.points[p].xyz);
        uint program = other != NONE ? other : emission ? scene.materials[key(scene, instance, triangle)].emission
            : scene.materials[key(scene, instance, triangle)].program;
        float4* root = scene.strands + 3 * scene.segments[2 * triangle + 1]; // Its UV and color, and generated point
        const Instance placed = scene.instances[instance]; // by its emitter's texture space
        const float3 low = float3(placed.texspace[0], placed.texspace[1], placed.texspace[2]);
        const float3 size = float3(placed.texspace[3], placed.texspace[4], placed.texspace[5]);
        return shade<false>(scene, program, normal, float3x3(along, cross(n, along), n), Point(root[1].x, root[1].y,
            (o - low) / (2 * size) + 0.5f, o, root[2], place(placed, o), s, t, triangle, instance), -direction, false,
            ray, placed.info);
    }
    const Corners vertex = corners(scene.vertices, scene.instances[instance], triangle);
    float3* normals = scene.normals + 3 * triangle;
    const Info object = scene.instances[instance].info;
    const float3 a = objectNormal(scene, vertex.instance, normals[0]);
    const float3 b = objectNormal(scene, vertex.instance, normals[1]);
    const float3 c = objectNormal(scene, vertex.instance, normals[2]);
    const SceneMaterial material = scene.materials[key(scene, instance, triangle)];
    uint program = other != NONE ? other : emission ? material.emission : material.program;
    // Footprint of the ray cone over the UVs
    // FOOTPRINT = width^2 / |cos| * UV_AREA / AREA, |cos| = |dot(face, direction)| / |face|
    // uv_cross = (uv[1] - uv[0]) x (uv[2] - uv[0]), UV_AREA / AREA = |uv_cross| / |face|
    // => level = log2(width * CONE_SHARE * sqrt(|uv_cross| / |dot(face, direction)|))
    float2* uv = scene.uvs + 3 * triangle;
    const float3 face = cross(vertex[1] - vertex[0], vertex[2] - vertex[0]);
    Ray cone = ray;
    cone.level = log2(ray.width * CONE_SHARE * sqrt(abs(((uv[1].x - uv[0].x) * (uv[2].y - uv[0].y) - (uv[2].x - uv[0].x)
        * (uv[1].y - uv[0].y)) / dot(face, direction))));
    return shade<false>(scene, program, normal,
        tangentSpace(scene.tangents + 3 * triangle, normalize(a + (b - a) * s + (c - a) * t), s, t),
        at(scene, instance, triangle, s, t), -direction,
        dot(vertex.face(), direction) > 0, cone, object, scene.passes[triangle]);
}
// transform()'s modes 2 and 5 before they normalize: v by the inverse of the axes' transpose, or by their transpose
float3 unnormalized(Info info, float3 v, int mode) {
    const float3 x = float3(info.axes[0], info.axes[1], info.axes[2]), y = float3(info.axes[3], info.axes[4],
        info.axes[5]), z = float3(info.axes[6], info.axes[7], info.axes[8]);
    return mode == 5 ? float3(dot(x, v), dot(y, v), dot(z, v))
        : (cross(y, z) * v.x + cross(z, x) * v.y + cross(x, y) * v.z) / dot(x, cross(y, z));
}
// The derivatives of a step's result from its operands' as they were before it, along s, t and the length: exact where
// it is a function of the point's barycentrics, the length and its operands alone; a step none follows for, NaN
[ForceInline] void slope(Scene* scene, Point p, float3 normal, float3x3 tbn, Ray ray, Info info, Op op,
    inout float3 stack[STACK], int top, float3 saved[SLOTS]) {
    const uint c = uint(op.code), slot = c >> 8 & 31;
    const Code code = Code(c & CODE); // As BINARY reads its operands:
    const bool own = (c & IMMEDIATE) != 0, from = (c & FROM) != 0, left = (c & LEFT) != 0, first = (c & FIRST) != 0;
    const int o = slopes.at; // The stack's height before the step
    const float3 zero = float3(0, 0, 0), nan = float3(1, 1, 1) * asfloat(0x7FC00000u);
    float3 r[3] = {nan, nan, nan}; // Its result's
    const Instance instance = scene.instances[p.instance];
    const uint triangle = p.triangle;
    switch (code) {
    case SPECULAR: case TRANSLUCENT: case SHEEN: case ANISOTROPIC: case PHASE: case VELVET: case TOON:
    case DISPERSION: case COAT: case CLOSURES: case LOOP: case NEXT: return; // Marks, and loops' moves
    case STORE: for (int k = 0; k < 3; ++k) slopes.kept[asuint(op.value.x)][k] = slopes.d[top - 1][k]; return;
    case LOAD: for (int k = 0; k < 3; ++k) r[k] = slopes.kept[asuint(op.value.x)][k]; break;
    case PUSH: case LESS_THAN: case FLOOR: r[0] = r[1] = r[2] = zero; break;
    case UV: case POSITION: case GENERATED: case OBJECT: case VERTEX_COLOR: case VERTEX_ALPHA: { // Linear in the
        float3 a[3]; // barycentrics, of their corners; at a shifted point along the length too
        const Corners corner = corners(scene.vertices, instance, triangle);
        for (int k = 0; k < 3; ++k) {
            const float2 uv = scene.uvs[3 * triangle + k];
            const float4 color = scene.colors[3 * triangle + k];
            a[k] = code == UV ? float3(uv, 0) : code == POSITION ? corner[k] : code == GENERATED
                ? scene.generated[3 * triangle + k] : code == OBJECT ? scene.objects[3 * triangle + k]
                : code == VERTEX_COLOR ? color.xyz : float3(1, 1, 1) * color.w;
        }
        r[0] = a[1] - a[0], r[1] = a[2] - a[0];
        r[2] = slopes.axis == 1 ? r[0] * slopes.along : slopes.axis == 2 ? r[1] * slopes.along : zero;
    } break;
    case NORMAL: r = normalSlope(scene, p, normal); break;
    case ADD: case SUBTRACT: case MULTIPLY: case DIVIDE: case DOT_PRODUCT: case CROSS_PRODUCT: case MAXIMUM:
    case MINIMUM: {
        const int at = o - 2 + int(own) + int(from);
        const float3 a = own && left ? op.value : from && first ? saved[slot] : slopes.in[at - o + 5];
        const float3 b = own && !left ? op.value : from && !first ? saved[slot] : slopes.in[4], q = stack[top - 1];
        for (int k = 0; k < 3; ++k) {
            const float3 da = own && left ? zero : from && first ? slopes.kept[slot][k] : slopes.d[at][k];
            const float3 db = own && !left ? zero : from && !first ? slopes.kept[slot][k] : slopes.d[o - 1][k];
            r[k] = code == ADD ? da + db : code == SUBTRACT ? da - db : code == MULTIPLY ? da * b + a * db
                : code == DIVIDE ? safeDivide(da - q * db, b) : code == CROSS_PRODUCT ? cross(da, b) + cross(a, db)
                : code == DOT_PRODUCT ? float3(1, 1, 1) * (dot(da, b) + dot(a, db))
                : code == MAXIMUM ? select(a < b, db, da) : select(b < a, db, da);
        }
    } break;
    case MULTIPLY_ADD: for (int k = 0; k < 3; ++k)
        r[k] = slopes.d[o - 3][k] * slopes.in[3] + slopes.in[2] * slopes.d[o - 2][k] + slopes.d[o - 1][k]; break;
    case SELECT:
        for (int k = 0; k < 3; ++k) r[k] = select(slopes.in[2] != zero, slopes.d[o - 2][k], slopes.d[o - 1][k]); break;
    case TRANSFORM: { // Affine but where it normalizes (modes 2 and 5)
        const int mode = int(slopes.in[4].x);
        for (int k = 0; k < 3; ++k)
            r[k] = mode == 2 || mode == 5 ? unit(stack[top - 1], unnormalized(info, slopes.d[o - 2][k], mode),
                1 / length(unnormalized(info, slopes.in[3], mode)))
                : transform(scene, slopes.d[o - 2][k], mode < 2 ? 1 : mode < 5 ? 4 : mode < 8 ? 7 : 9, info);
    } break;
    case NORMAL_MAP: { // tbn's rows: the tangent, linear in the barycentrics, its bitangent and the object's normal
        const float3 v = slopes.in[4] * 2 - float3(1, 1, 1), n = stack[top - 1];
        const float3 m = tbn[0] * v.x + tbn[1] * v.y + tbn[2] * v.z, mapped = transform(scene, m, 2, info);
        if (!isfinite(dot(mapped, mapped))) { r = normalSlope(scene, p, normal); break; } // Its fallback
        float4* t = scene.tangents + 3 * triangle;
        float3* corner = scene.normals + 3 * triangle;
        const float3 a = objectNormal(scene, instance, corner[0]), b = objectNormal(scene, instance, corner[1]);
        const float3 cn = objectNormal(scene, instance, corner[2]);
        const float inverse = 1 / length(a + (b - a) * p.s + (cn - a) * p.t);
        for (int k = 0; k < 3; ++k) {
            const float3 dt = k == 2 ? zero : t[k + 1].xyz - t[0].xyz, dv = slopes.d[o - 1][k] * 2;
            const float3 dn = k == 2 ? zero : unit(tbn[2], (k != 0 ? cn : b) - a, inverse);
            const float3 dm = tbn[0] * dv.x + dt * v.x + tbn[1] * dv.y
                + (cross(dn, tbn[0]) + cross(tbn[2], dt)) * (t[0].w * v.y) + tbn[2] * dv.z + dn * v.z;
            r[k] = unit(n, unnormalized(info, dm, 2), 1 / length(unnormalized(info, m, 2)));
        }
    } break;
    case SHIFT: { // To a point along an edge, its offset 1e-4 max(length, 1e-3) over the edge's length (shifted())
        const Corners corner = corners(scene.vertices, instance, triangle);
        slopes.axis = int(slopes.in[4].x);
        slopes.along = (ray.length > 1e-3f ? 1e-4f : 0) / length(corner[slopes.axis] - corner[0]);
    } return; // Its index left on the stack
    case SHIFTED: for (int k = 0; k < 3; ++k) r[k] = slopes.d[o - 1][k]; slopes.axis = 0; break;
    case IMAGE_LINEAR: case IMAGE_CUBIC: { // Of its texels' weights, at full resolution; its value by them too, as the
        // hardware's filter, whose weights have 8 bits, would scatter one solution's walks
        const float3 a = slopes.in[4];
        const uint width = asuint(op.value.y), height = asuint(op.value.z);
        const bool repeat = (height >> 24 & 3) == 0, cubic = code == IMAGE_CUBIC;
        const uint image = height >> 31 != 0 ? uint(scene.images[2 * asuint(op.value.x)]) : 0;
        const float w = width & 0xFFFFF, h = height & 0xFFFFFF;
        const float px = (repeat ? wrap(a.x) : a.x) * w - 0.5f, py = (repeat ? wrap(a.y) : a.y) * h - 0.5f;
        const float fx = px - floor(px), fy = py - floor(py);
        const int n = cubic ? 4 : 2, i = int(floor(px)) - int(cubic), j = int(floor(py)) - int(cubic);
        float3 value = zero, du = zero, dv = zero;
        for (int k = 0; k < n * n; ++k) {
            const float3 t = texel(scene, op, image, i + k % n, j + k / n).xyz;
            const float wx = cubic ? spline(fx, k % n) : k % n != 0 ? fx : 1 - fx;
            const float wy = cubic ? spline(fy, k / n) : k / n != 0 ? fy : 1 - fy;
            value += t * (wx * wy);
            du += t * ((cubic ? splineSlope(fx, k % n) : k % n != 0 ? 1.0f : -1.0f) * wy * w);
            dv += t * ((cubic ? splineSlope(fy, k / n) : k / n != 0 ? 1.0f : -1.0f) * wx * h);
        }
        stack[top - 1] = value;
        for (int k = 0; k < 3; ++k) r[k] = du * slopes.d[o - 1][k].x + dv * slopes.d[o - 1][k].y;
    } break;
    case NOISE: // By the noise's own steps on its point and w, of their derivatives; its scales and kind constant
        for (int k = 0; k < 3; ++k)
            r[k] = float3(1, 1, 1) * fwd_diff(fractal)(diffPair(slopes.in[1], slopes.d[o - 4][k]),
                diffPair(slopes.in[2], zero), diffPair(slopes.in[3], zero),
                diffPair(slopes.in[4].x, slopes.d[o - 1][k].x), int(slopes.in[4].y)).d;
        break;
    case BUMP: { // op BUMP's normal, but its height's gain along either edge integrated from its exact slopes, by
        // Simpson's rule over the step: as a difference of nearly equal heights its rounding would hide each solution
        // among many beside it. The slopes halfway are those a first pass kept, at half the length arriving
        const Corners c = corners(scene.vertices, instance, triangle);
        const float3 n = slopes.in[0], strength = slopes.in[4], eu = c[1] - c[0], ev = c[2] - c[0];
        const float iu = 1 / length(eu), iv = 1 / length(ev), step = 1e-4f * max(ray.length, 1e-3f);
        // Per unit of length: at the shifted points by how the gains grow with the length, 1e-4 of which is their
        // offset
        const float u0 = slopes.d[o - 4][0].x * iu, v0 = slopes.d[o - 4][1].x * iv;
        const float u1 = slopes.d[o - 3][2].x / 1e-4f, v1 = slopes.d[o - 2][2].x / 1e-4f;
        const int which = slopes.bump++ & 1;
        if (slopes.halfway) slopes.middle[which] = float2(u1, v1);
        const float2 middle = slopes.middle[which];
        float hu = (u0 + 4 * middle[0] + u1) / 6, hv = (v0 + 4 * middle[1] + v1) / 6;
        const float grow = ray.length > 1e-3f ? 1 / ray.length : 0, keep = max(strength.x, 0);
        const float3 u = eu * iu, v = ev * iv, rx = cross(v, n), ry = cross(n, u);
        const float det = dot(u, rx), side = sign(det);
        // Where the slopes at both ends alone sum to a gain over 15 MANIFOLD_EPS off, Simpson's may err by one: they
        // jump in between, as at a texel's edge, or wave within the step. There the difference itself, and where half the
        // length is under 1 mm, whose shifts no longer grow with it
        if (ray.length <= 2e-3f || (abs(hu - (u0 + u1) / 2) * length(rx) + abs(hv - (v0 + v1) / 2) * length(ry))
            * abs(strength.y) > 1.5e-4f * abs(det))
            hu = (slopes.in[2].x - slopes.in[1].x) / step, hv = (slopes.in[3].x - slopes.in[1].x) / step;
        const float3 bent = n * abs(det) - (hu * rx + hv * ry) * (strength.y * side);
        const float3 b = dot(bent, bent) > 0 ? normalize(bent) : n;
        const float3 m = b * keep + n * (1 - keep), unbent = normalize(m);
        stack[top - 1] = unbent;
        for (int k = 0; k < 3; ++k) { // The gains' exact derivatives, along the length by the step's growth
            const float3 dn = slopes.d[o - 5][k], drx = cross(v, dn), dry = cross(dn, u);
            const float du = k == 2 ? (u1 - hu) * grow : (slopes.d[o - 3][k].x - slopes.d[o - 4][k].x) / step;
            const float dv = k == 2 ? (v1 - hv) * grow : (slopes.d[o - 2][k].x - slopes.d[o - 4][k].x) / step;
            const float3 dbent = dn * abs(det) + n * (side * dot(u, drx))
                - (du * rx + hu * drx + dv * ry + hv * dry) * (strength.y * side);
            r[k] = dot(bent, bent) > 0 ? unit(unbent, unit(b, dbent, 1 / length(bent)) * keep + dn * (1 - keep),
                1 / length(m)) : dn;
        }
    } break;
    default: break;
    }
    for (int k = 0; k < 3; ++k) slopes.d[top - 1][k] = r[k];
    if ((c & KEEP) != 0) for (int k = 0; k < 3; ++k) slopes.kept[c >> 13 & 31][k] = r[k];
}
float3 unit(float3 n, float3 change, float inverse) { return (change - n * dot(n, change)) * inverse; }
// The point's smooth normal's derivatives, as smoothNormal() interpolates it, unmoved by a shift
Array<float3, 3> normalSlope(Scene* scene, Point p, float3 normal) {
    const Corners n = cornerNormals(scene.normals, scene.instances[p.instance], p.triangle);
    const float inverse = 1 / length(n[0] + (n[1] - n[0]) * p.s + (n[2] - n[0]) * p.t);
    return {unit(normal, n[1] - n[0], inverse), unit(normal, n[2] - n[0], inverse), float3(0, 0, 0)};
}

// ReSTIR PT Enhanced (Lin, Kettunen and Wyman 2026), paths in primary sample space

// Random streams besides the per vertex ones
static const uint STREAM_JITTER = 192u; // A custom camera's uniforms, white

// Camera and primary hit of a pixel
struct Domain {
    float3 x0;
    float3 x1;
    Hit hit;
    float width, spread;
    float2 raster; // A custom camera's raster point of the sample, else (-1, -1)
    float3 throughput; // A custom camera's sample's, else one
};

// Nearest hit before t past lo of a ray and a strand's segment from a to b: the union of their spheres and
// tangent cone; uv its axis parameter and its normal's polar angles, 16 bits each
bool strand(float3 o, float3 d, float4 a, float4 b, float lo, inout float t, inout float2 uv) {
    const float3 axis = b.xyz - a.xyz, w = normalize(axis);
    const float s = dot(a.xyz + axis * 0.5f - o, d) / dot(d, d); // From beside the segment, for float precision
    o = o + d * s, lo -= s, t -= s; // t and lo shifted alike
    const float length2 = dot(axis, axis), k = (a.w - b.w) / sqrt(length2), c = sine(k), t0 = t;
    float3 n = float3(0);
    for (int end = 0; end < 2; ++end) { // Each sphere
        const float3 center = end == 1 ? b.xyz : a.xyz, oc = o - center;
        const float r = end == 1 ? b.w : a.w, q = dot(oc, d), h = q * q - dot(d, d) * (dot(oc, oc) - r * r);
        for (float sign = -1; sign <= 1; sign += 2) {
            const float root = (-q + sign * sqrt(h)) / dot(d, d);
            if (h >= 0 && root > lo && root < t) t = root, n = (o + d * root - center) / r;
        }
    }
    const float3 oa = o - a.xyz, dp = d - w * dot(d, w), op = oa - w * dot(oa, w); // The cone, where the radius at
    const float m = k / max(c, 1e-6f), r0 = a.w / max(c, 1e-6f) - dot(oa, w) * m; // height y along the axis is r0 - y m
    const float qa = dot(dp, dp) - dot(d, w) * dot(d, w) * m * m, qb = dot(op, dp) + r0 * dot(d, w) * m;
    const float h = qb * qb - qa * (dot(op, op) - r0 * r0);
    for (float sign = -1; sign <= 1; sign += 2) {
        const float root = (-qb + sign * sqrt(h)) / qa, y = dot(oa + d * root, w);
        if (h >= 0 && c > 0 && root > lo && root < t && y >= a.w * k && y <= sqrt(length2) + b.w * k && r0 - root
            * dot(d, w) * m >= 0) t = root, n = normalize(oa + d * root - w * y) * c + w * k; // Between its circles
    }
    if (!(t < t0)) { t += s; return false; }
    uv = float2(clamp(dot(o + d * t - a.xyz, axis) / length2, 0.0f, 1.0f), asfloat(uint(acos(clamp(n.z, -1.0f, 1.0f))
        / PI * 65535.0f + 0.5f) << 16 | uint((atan2(n.y, n.x) / (2 * PI) + 0.5f) * 65535.0f + 0.5f)));
    t += s;
    return true;
}
// Whether segment number lies apart from segment other: not next to it in its strand
bool apart(Scene* scene, uint instance, uint number, uint other) {
    Instance* placed = &scene.instances[instance];
    const uint at = placed.first + number - placed.key, then = placed.first + other - placed.key;
    return placed.world != STRANDS || other - placed.key >= placed.count || scene.segments[2 * then + 1]
        != scene.segments[2 * at + 1] || scene.segments[2 * then] - scene.segments[2 * at] + 1 > 2;
}
// Whether a candidate is a triangle, as all are without strands and lamps
bool triangular(RayQuery<RAY_FLAG_NONE> query) {
    return !used(CURVES) && !used(LAMP) || query.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE;
}
// Whether a candidate is number skip: its instance's number is read only where its custom index, that number's low 24
// bits, agrees
bool skipped(Scene* scene, RayQuery<RAY_FLAG_NONE> query, uint skip) {
    return ((query.CandidateInstanceID() + query.CandidatePrimitiveIndex() ^ skip) & 0xFFFFFF) == 0
        && scene.instances[query.CandidateInstanceIndex()].key + query.CandidatePrimitiveIndex() == skip;
}
// Distance of a candidate: a triangle's, or a strand segment's met before t; -1 if missed or next to skip
float candidate(Scene* scene, inout RayQuery<RAY_FLAG_NONE> query, uint skip, float t, inout float2 uv,
    float gone = 0) {
    const uint instance = query.CandidateInstanceIndex(), primitive = query.CandidatePrimitiveIndex();
    if (triangular(query)) return query.CandidateTriangleRayT();
    if (scene.instances[instance].world == LAMPS) { // A lamp, as the walk meets it
        float4* lamp = scene.lamps + 4 * primitive;
        const float3 dir = query.CandidateObjectRayDirection(), n = cross(lamp[1].xyz, lamp[2].xyz);
        // A flat one before the face it lies on, by that much off it
        const float before = lamp[0].w < 0 ? -lamp[0].w * length(n) / max(dot(dir, n), 1e-3f * length(n)) : 0;
        const float s = rayLight({lamp[0].xyz, 0, float3(0), 0, max(lamp[0].w, 0)}, lamp[1], lamp[2],
            FKRay(query.CandidateObjectRayOrigin(), dir), t + before, gone);
        return s < 4294967296.0f && s - before > query.RayTMin() && s - before < t ? s - before : -1;
    }
    const uint point = scene.segments[2 * (scene.instances[instance].first + primitive)];
    return used(CURVES) && apart(scene, instance, scene.instances[instance].key + primitive, skip) && strand(
        query.CandidateObjectRayOrigin(), query.CandidateObjectRayDirection(), scene.points[point],
        scene.points[point + 1], query.RayTMin(), t, uv) ? t : -1;
}

// Nearest hit of a ray within far and its distance, NONE on a miss
// Rays start past near; leaving the skipped triangle, back by near, to keep triangles there. Gone: how far the ray came
// straight from the surface it left last, which a soft lamp's disk faces; past a layer hidden from it as well
Hit traverse(Scene* scene, float3 origin, float3 direction, float far, inout float distance, uint skip = NONE,
    float near = 1e-4f, uint mask = 255 & ~LAMPED, float gone = 0) {
    const float back = skip == NONE || skip > scene.count ? 0 : near;
    // Every candidate but the skipped triangle committed
    RayQuery<RAY_FLAG_NONE> query;
    query.TraceRayInline(RaytracingAccelerationStructure(scene.handle),
        skip == NONE ? RAY_FLAG_FORCE_OPAQUE : RAY_FLAG_NONE, mask,
        RayDesc(origin - direction * back, back == 0 ? near : 0, direction, far + back));
    float2 uv = float2(0, 0);
    while (query.Proceed()) {
        const float t = candidate(scene, query, skip, query.CommittedStatus() == COMMITTED_NOTHING ? far + back
            : query.CommittedRayT(), uv, max(gone - back, 0.0f));
        if (t >= 0 && !skipped(scene, query, skip))
            if (triangular(query)) query.CommitNonOpaqueTriangleHit();
            else query.CommitProceduralPrimitiveHit(t);
    }
    if (query.CommittedStatus() == COMMITTED_NOTHING) return Hit(NONE, NONE, float2(0, 0));
    distance = query.CommittedRayT() - back;
    const uint instance = query.CommittedInstanceIndex();
    return Hit(scene.instances[instance].first + query.CommittedPrimitiveIndex(), instance,
        query.CommittedStatus() == COMMITTED_TRIANGLE_HIT ? query.CommittedTriangleBarycentrics() : uv);
}

// Next layer past the triangle after at distance at, by distance then index; at becomes its distance; known: the
// first one, at itself the distance of the ray's nearest hit
Hit nextLayer(Scene* scene, float3 origin, float3 direction, float far, inout float at, uint after,
    uint mask = 255 & ~LAMPED, bool known = false) {
    RayQuery<RAY_FLAG_NONE> query;
    query.TraceRayInline(RaytracingAccelerationStructure(scene.handle), RAY_FLAG_NONE, mask,
        RayDesc(origin, at * (1 - 4.76837158203125e-7f), direction, far));
    float2 uv = float2(0, 0), met = uv; // The committed hit's, uv any candidate's
    while (!known && query.Proceed()) {
        const float t = candidate(scene, query, after, query.CommittedStatus() == COMMITTED_NOTHING ? far
            : query.CommittedRayT(), uv);
        if (t >= 0 && (t > at || pastLayer(t, scene.instances[query.CandidateInstanceIndex()].key
            + query.CandidatePrimitiveIndex(), at, after)))
            if (triangular(query)) query.CommitNonOpaqueTriangleHit();
            else query.CommitProceduralPrimitiveHit(t), met = uv;
    }
    if (!known && query.CommittedStatus() == COMMITTED_NOTHING) return Hit(NONE, NONE, float2(0, 0));
    const float t = known ? at : query.CommittedRayT();
    if (known) at = asfloat(asuint(at) - 1);
    Hit hit = Hit(NONE, NONE, float2(0, 0));
    RayQuery<RAY_FLAG_NONE> gather;
    gather.TraceRayInline(RaytracingAccelerationStructure(scene.handle), RAY_FLAG_NONE, mask,
        RayDesc(origin, t * (1 - 4.76837158203125e-7f), direction, t * (1 + 4.76837158203125e-7f)));
    uint lowest = NONE; // Number of the hit kept
    // The hit itself, as the short ray may meet a strand's a rounding off t, or not at all
    if (!known && used(CURVES)) {
        const uint instance = query.CommittedInstanceIndex();
        lowest = scene.instances[instance].key + query.CommittedPrimitiveIndex();
        hit = Hit(scene.instances[instance].first + query.CommittedPrimitiveIndex(), instance,
            query.CommittedStatus() == COMMITTED_TRIANGLE_HIT ? query.CommittedTriangleBarycentrics() : met);
    }
    while (gather.Proceed()) {
        const uint instance = gather.CandidateInstanceIndex();
        const uint number = scene.instances[instance].key + gather.CandidatePrimitiveIndex();
        if (candidate(scene, gather, after, t * (1 + 4.76837158203125e-7f), uv) == t && number < lowest
            && pastLayer(t, number, at, after))
            lowest = number, hit = Hit(scene.instances[instance].first + gather.CandidatePrimitiveIndex(), instance,
                gather.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE ? gather.CandidateTriangleBarycentrics() : uv);
    }
    at = t;
    return hit;
}

// Whether a hit at distance t of triangle lies past the layer of triangle after at distance at, by distance then index
bool pastLayer(float t, uint triangle, float at, uint after) { return t > at || (t == at && triangle > after); }

#ifdef EXTENDED
// As renderer.cu's __direct_callable__occlusion
[noinline] float unoccluded(Scene* scene, Point point, float3 from, float3 normal, float3 asked, float3 view) {
    const bool local = asked.y != 0;
    const int samples = int(asked.z);
    if (point.triangle == NONE || !(asked.x > 0)) return 1; // The world and a volume's inside have none
    float3 u = white(float3(point.s, point.t, float(point.triangle)), 4, true, float(point.instance));
    if (dot(view, view) > 0) u = white(u + view, 3, true, 0); // Hashed anew, as their sums may cancel
    const float3 n = normalize(normal), x = normalize(cross(abs(n.x) > 0.5f ? float3(0, 1, 0) : float3(1, 0, 0), n));
    int open = 0;
    for (int k = 0; k < samples; ++k) {
        const float s = (k + u.x) / samples, r = sqrt(s), phi = 2 * PI * frac(u.y + k * 0.618034f);
        const float3 toward = normalize(x * (r * cos(phi)) + cross(n, x) * (r * sin(phi)) + n * sqrt(max(1 - s, 0)));
        float at = 0;
        Hit hit = traverse(scene, from, toward, asked.x, at, key(scene, point.instance, point.triangle), 0, SHADOWS);
        while (hit.triangle != NONE && (local && hit.instance != point.instance || hit.instance == scene.box
            || (scene.materials[key(scene, hit)].opaque & VOLUME_ONLY) != 0))
            hit = nextLayer(scene, from, toward, asked.x, at, key(scene, hit), SHADOWS);
        open += hit.triangle == NONE ? 1 : 0;
    }
    return float(open) / samples;
}
#endif

float3 hitPosition(Scene* scene, float3* vertices, Hit hit) { // Of those vertices
    float3 n;
    if (used(CURVES) && scene.instances[hit.instance].world == STRANDS)
        return place(scene.instances[hit.instance], strandPoint(scene, hit.triangle, hit.uv, n));
    return corners(vertices, scene.instances[hit.instance], hit.triangle).at(hit.uv.x, hit.uv.y);
}

float3 faceNormal(Scene* scene, uint instance, uint triangle) {
    return corners(scene.vertices, scene.instances[instance], triangle).face();
}

// Of a hit, a strand's as smooth
float3 faceNormal(Scene* scene, Hit hit) {
    float3 n;
    if (used(CURVES) && scene.instances[hit.instance].world == STRANDS)
        return strandPoint(scene, hit.triangle, hit.uv, n), turn(scene.instances[hit.instance], n);
    return faceNormal(scene, hit.instance, hit.triangle);
}

float3 smoothNormal(Scene* scene, Hit hit) {
    if (used(CURVES) && scene.instances[hit.instance].world == STRANDS) return faceNormal(scene, hit);
    const Corners normals = cornerNormals(scene.normals, scene.instances[hit.instance], hit.triangle);
    return normalize(normals[0] * (1 - hit.uv.x - hit.uv.y) + normals[1] * hit.uv.x + normals[2] * hit.uv.y);
}

// Uniform point of the aperture, squeezed horizontally by ratio
// Disk: CDF(radius) = radius^2 / aperture^2 = u => radius = aperture * sqrt(u)
// Polygon: a blade's triangle of height aperture * cos(half), its width 2 * x * tan(half) growing with x
// CDF(x) = x^2 / (aperture * cos(half))^2 = u => x = radius * cos(half), y uniform across the width
// => y = radius * (2 * (sector - floor(sector)) - 1) * sin(half)
float2 aperture(Lens lens, float2 lens_uv) {
    float angle = 2 * PI * lens_uv.x;
    float radius = lens.aperture * sqrt(lens_uv.y), x = radius, y = 0;
    if (lens.blades >= 3) {
        const float sector = angle * lens.blades / (2 * PI), half = PI / lens.blades;
        x = radius * cos(half);
        y = radius * (2 * (sector - floor(sector)) - 1) * sin(half);
        angle = 2 * half * floor(sector) + lens.rotation;
    }
    return float2((x * cos(angle) - y * sin(angle)) / lens.ratio, x * sin(angle) + y * cos(angle));
}
float2 aperture(Lens lens, uint seed) { return aperture(lens, drawPair(seed, NOISE_LENS_X)); }
#ifdef BDPT_ENTRY
// A bidirectional view's camera, perspective alone, as renderer.cu's adapter.cuh has it (pbrt-v3's PerspectiveCamera):
// its forward, its image's area at depth 1, its lens's, and the pixel a ray from a lens point reaches
float3 cameraForward(Camera camera) { return normalize(cross(camera.y, camera.x)); }
float imageArea(Camera camera) {
    const float depth = dot(camera.z, cameraForward(camera));
    return 4 * length(camera.x) * length(camera.y) / (depth * depth);
}
float lensArea(Lens lens) {
    if (!(lens.aperture > 0)) return 1;
    const float r2 = lens.aperture * lens.aperture;
    return (lens.blades >= 3 ? 0.5f * lens.blades * r2 * sin(2 * PI / lens.blades) : PI * r2) / lens.ratio;
}
float2 rasterOf(Camera camera, Projection projection, float3 o, float3 dir, float c, uint2 size) {
    const float3 q = camera.lens.aperture > 0 ? o + dir * (camera.lens.focus / c) : o + dir;
    const float2 raster = project(camera, projection, q, uint3(size, 1));
    return all(raster >= float2(0)) && raster.x < size.x && raster.y < size.y ? raster : float2(-1, -1);
}
// Adds v to *p atomically, its word compared and swapped: no float atomics asked of the device
void atomicAddFloat(float* p, float v) {
    if (v == 0) return;
    uint* word = (uint*)p;
    uint seen = *word;
    for (;;) {
        uint was;
        InterlockedCompareExchange(*word, seen, asuint(asfloat(seen) + v), was);
        if (was == seen) return;
        seen = was;
    }
}
#endif

// A panorama's direction at u, v of its window, whether it sees there and a pixel's angle, as renderer.cu's
float2 fisheyeFrame(Projection p) {
    return p.type == 6 ? float2(p.range[5], p.range[6]) : float2(p.range[2], p.range[3]);
}
float fisheyeAngle(Projection p, float radius) {
    const float r[8] = p.range;
    if (p.type == 6) return -(r[0] + radius * (r[1] + radius * (r[2] + radius * (r[3] + radius * r[4]))));
    return p.type == 4 ? radius * r[0] / 2 : 2 * asin(min(radius / (2 * r[1]), 1.0f));
}
float3 panorama(Projection p, float u, float v) {
    const float r[8] = p.range;
    if (p.type == 7) {
        const float theta = r[0] + (r[1] - r[0]) * u;
        return float3(cos(theta), sin(theta), r[2] + (r[3] - r[2]) * v);
    }
    if (p.type == 2) return float3(1, -tan((u - 0.5f) * PI / 2), tan((v - 0.5f) * PI / 2));
    if (p.type == 3) {
        const float x = (u - 0.5f) * r[2], y = (v - 0.5f) * r[3], c = sqrt(max(1 - x * x - y * y, 0.0f));
        return float3(2 * c * c - 1, -2 * c * x, 2 * c * y);
    }
    if (p.type >= 4 && p.type <= 6) {
        const float2 f = fisheyeFrame(p);
        const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrt(x * x + y * y);
        const float theta = fisheyeAngle(p, radius), s = radius > 0 ? sin(theta) / radius : 0;
        return float3(cos(theta), -x * s, y * s);
    }
    const float phi = r[0] * u + r[1], theta = r[2] * v + r[3];
    return float3(sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta));
}
bool panoramaSees(Projection p, float u, float v) {
    const float r[8] = p.range;
    if (p.type == 3) return (u - 0.5f) * (u - 0.5f) * r[2] * r[2] + (v - 0.5f) * (v - 0.5f) * r[3] * r[3] <= 1;
    if (p.type < 4 || p.type > 6) return true;
    const float2 f = fisheyeFrame(p);
    const float x = (u - 0.5f) * f.x, y = (v - 0.5f) * f.y, radius = sqrt(x * x + y * y);
    if (p.type == 6) return fisheyeAngle(p, radius) <= r[7] / 2;
    return p.type == 4 ? radius <= 1 : radius <= 2 * r[1] && 2 * asin(radius / (2 * r[1])) <= r[0] / 2;
}
float3 world(Camera c, float3 d) {
    return normalize(cross(c.y, c.x)) * d.x - normalize(c.x) * d.y + normalize(c.y) * d.z;
}
float3 local(Camera c, float3 d) {
    return float3(dot(d, normalize(cross(c.y, c.x))), -dot(d, normalize(c.x)), dot(d, normalize(c.y)));
}
// Its window's u, v a direction is seen at, (-1, -1) for none
float2 unpanorama(Projection p, float3 d) {
    const float r[8] = p.range;
    if (p.type == 2) {
        if (d.x <= 0) return float2(-1, -1);
        return float2(0.5f - atan(d.y / d.x) * 2 / PI, 0.5f + atan(d.z / d.x) * 2 / PI);
    }
    if (p.type == 3) {
        const float3 n = normalize(d) + float3(1, 0, 0);
        const float l = length(n);
        if (l == 0) return float2(-1, -1);
        return float2(0.5f - n.y / l / r[2], 0.5f + n.z / l / r[3]);
    }
    if (p.type >= 4 && p.type <= 6) {
        const float theta = acos(min(max(d.x / length(d), -1.0f), 1.0f)), side = sqrt(d.y * d.y + d.z * d.z);
        if (theta > (p.type == 6 ? r[7] : r[0]) / 2) return float2(-1, -1);
        float radius = p.type == 4 ? 2 * theta / r[0] : p.type == 5 ? 2 * r[1] * sin(theta / 2)
            : r[1] != 0 ? -theta / r[1] : 0;
        if (p.type == 6) {
            for (int i = 0; i < 8; ++i) {
                const float slope = -(r[1] + radius * (2 * r[2] + radius * (3 * r[3] + radius * 4 * r[4])));
                if (slope == 0) break;
                radius -= (fisheyeAngle(p, radius) - theta) / slope;
            }
        }
        const float2 f = fisheyeFrame(p);
        const float s = side > 0 ? radius / side : 0;
        return float2(0.5f - d.y * s / f.x, 0.5f + d.z * s / f.y);
    }
    const float phi = atan2(d.y, d.x);
    if (p.type == 7) return float2((phi - r[0]) / (r[1] - r[0]),
        (d.z / sqrt(d.x * d.x + d.y * d.y) - r[2]) / (r[3] - r[2]));
    return float2((phi - r[1]) / r[0], (acos(d.z / length(d)) - r[3]) / r[2]);
}
float spread(Projection p, float u, float v, float du, float dv) {
    const float3 d = normalize(panorama(p, u, v));
    return max(length(normalize(panorama(p, u + du, v)) - d), length(normalize(panorama(p, u, v + dv)) - d));
}

// Nearest forward hit of a ray with the world volume's box past the camera's far plane, up to POW32, NONE if missed
Hit hitBox(Scene* scene, float3 origin, float3 direction) {
    const Instance box = scene.instances[scene.box];
    Hit best = Hit(NONE, NONE, float2(0, 0));
    float far = POW32;
    for (uint k = 0; k < box.count; ++k) {
        const uint tri = box.first + k;
        const Corners c = corners(scene.vertices, box, tri);
        const float3 e1 = c[1] - c[0], e2 = c[2] - c[0], p = cross(direction, e2);
        const float det = dot(e1, p);
        if (det == 0) continue;
        const float inv = 1 / det;
        const float3 s = origin - c[0];
        const float u = dot(s, p) * inv;
        const float3 q = cross(s, e1);
        const float v = dot(direction, q) * inv;
        const float t = dot(e2, q) * inv;
        if (u >= -1e-5f && v >= -1e-5f && u + v <= 1 + 1e-5f && t > 0 && t < far) {
            const float cu = min(max(u, 0.0f), 1.0f);
            far = t, best = Hit(tri, scene.box, float2(cu, min(max(v, 0.0f), 1.0f - cu)));
        }
    }
    return best;
}

// Camera and primary hit of a pixel by its seed's jitter and lens point, or by both centers; on a miss x1 is one along
// the ray
Domain pixelDomain(Scene* scene, Camera camera, Projection projection, int pixel, uint3 size, uint seed,
    bool center = false) {
    const float2 jitter = center ? float2(0.5f, 0.5f) : drawPair(seed, NOISE_CAMERA_X);
    const float x = pixel % size.x + jitter.x;
    const float y = pixel / size.x + jitter.y;
    const float3 plane = camera.x * (2 * x / size.x - 1) + camera.y * (1 - 2 * y / size.y) + camera.z;
    float3 direction = camera.lens.ortho != 0 ? normalize(cross(camera.y, camera.x)) : normalize(plane);
    float3 origin = camera.lens.ortho != 0 ? camera.origin + plane : camera.origin;
    const float u = x / size.x + projection.shift[0], v = 1 - y / size.y + projection.shift[1];
    const bool custom = PANORAMIC(projection) && projection.type == CUSTOM_CAMERA;
    if (PANORAMIC(projection) && !custom) direction = normalize(world(camera, panorama(projection, u, v)));
    bool blind = PANORAMIC(projection) && !custom && !panoramaSees(projection, u, v); // Off its circle or disc: black
    float3 through = float3(1, 1, 1);
    if (custom) { // Its program's ray at the raster point u, v up from the bottom left and three uniforms, from its
        // space (x right, y up, z forward) into the world's by the panorama frame's (x forward, y left, z up)
        uint state = stream(seed, STREAM_JITTER);
        const float3 sample = float3(random(state), random(state), random(state));
        const Info info = {{0, 0, 0}, {0, 0, 0, 0}, 0, 0, {1, 0, 0, 0, 1, 0, 0, 0, 1}};
        const Surface lens = shade<false>(scene, uint(projection.range[0]), sample, float3x3(float3(0), float3(0),
            float3(0)),
            Point(u, v, float3(0), float3(0), float4(0), float3(u, v, 0), 0, 0, NONE, 0), sample, false,
            Ray(true, false, LOBE_NONE, 0, 0), info);
        origin = camera.origin + world(camera, float3(lens.albedo.z, -lens.albedo.x, lens.albedo.y));
        direction = normalize(world(camera, float3(lens.normal.z, -lens.normal.x, lens.normal.y)));
        blind = all(lens.emissive == float3(0, 0, 0)) || !isfinite(dot(direction, direction));
        through = lens.emissive;
    }
    if (camera.lens.aperture > 0 && !center) {
        const float2 point = aperture(camera.lens, seed);
        const float3 offset = normalize(camera.x) * point.x + normalize(camera.y) * point.y;
        const float3 forward = normalize(cross(camera.y, camera.x));
        direction = normalize(direction * (camera.lens.focus / dot(direction, forward)) - offset);
        origin = origin + offset;
    }
    const float along = PANORAMIC(projection) ? 1 : dot(direction, normalize(cross(camera.y, camera.x))); // Clipped:
    // from the near plane to the far, along a panorama's rays
    origin = origin + direction * (camera.lens.near / along);
    const float reach = blind ? 0 : (camera.lens.far - camera.lens.near) / along;
    const float3 start = origin;
    float at = 0;
    Hit hit = traverse(scene, origin, direction, reach, at);
    // Past hidden surfaces layer by layer, from an ulp short of a hidden first hit
    for (bool first = true; hit.triangle != NONE && scene.materials[key(scene, hit)].hidden % 2 != 0; first = false) {
        if (first) at = asfloat(asuint(at) - 1);
        hit = nextLayer(scene, origin, direction, reach, at, first ? NONE : key(scene, hit));
    }
    // Past clip_end, intersect only the enclosing world volume box so sky rays still integrate world media
    if (used(WORLD) && hit.triangle == NONE && reach > 0 && scene.box != NONE && scene.settings.medium != NONE)
        hit = hitBox(scene, origin, direction);
    float3 end = start + direction;
    if (hit.triangle != NONE) {
        end = hitPosition(scene, scene.vertices, hit);
        const float distance = length(end - start);
        end -= (end - start) * (retreat(scene, hit, start, distance) / distance);
    }
    // A pixel's cone: from the lens a point spreading by the angle the pixel spans, orthographic a pixel wide
    const float across = 2 * length(camera.x) / size.x;
    return Domain(start, end, hit, camera.lens.ortho != 0 ? across : 0, camera.lens.ortho != 0 ? 0 : blind ? -1
        : custom ? 1.0f / size.x : PANORAMIC(projection) ? spread(projection, u, v, 1.0f / size.x, 1.0f / size.y)
        : across / length(plane), custom ? float2(u, v) : float2(-1, -1), through);
    // Blind: -1; a panorama's cone by its pixel's span, a custom camera's a radian's share of a pixel
}

// World: equirectangular texture along the direction; world 1 on the lamps'
float3 environment(Scene* scene, float3 direction, Ray ray, uint world = 0) {
    const Point point = Point(0.5f - atan2(direction.y, direction.x) / (2 * PI),
        0.5f + atan2(direction.z, sqrt(direction.x * direction.x + direction.y * direction.y)) / PI, direction,
        direction, float4(0, 0, 0, 0), direction, 0, 0, NONE, NONE);
    const Info info = {{0, 0, 0}, {0, 0, 0, 0}, 0, 0, {1, 0, 0, 0, 1, 0, 0, 0, 1}};
    return shade<false>(scene, scene.materials[scene.count + world].program, direction,
        float3x3(float3(0), float3(0), float3(0)), point, -direction, false, ray, info).emissive;
}

static const Medium NO_MEDIUM = {float3(0), float3(0), 0};
// Of the volume filling the inside of a surface, behind its faces
Medium volume(Surface surface) {
    return Medium(surface.scatter * surface.density,
        (surface.scatter + float3(1, 1, 1) - surface.absorption) * surface.density, surface.phase);
}
// Of the volume behind a face of an instance's triangle: of one varying or alone (bit 16), its material's key, else NONE
uint fills(Scene* scene, uint instance, uint triangle) {
    return used(MEDIUM) && (scene.instances[instance].majorant != 0
        || (scene.materials[key(scene, instance, triangle)].opaque & 16) != 0) ? key(scene, instance, triangle) : NONE;
}
// Whether a face bounds a volume: shaded dense, or always of a varying one
bool encloses(Scene* scene, Surface surface, uint instance) {
    return used(DENSE) && (surface.density > 0 || used(MEDIUM) && scene.instances[instance].majorant != 0);
}
// Coefficients of a varying medium at a point inside, by its material's volume there
[noinline] Medium inside(Scene* scene, uint material, float3 p, float3 direction, Ray ray, out float3 glow) {
    const uint filled = owner(scene, material);
    const Instance instance = scene.instances[filled];
    const float3 o = transform(scene, p, 3, instance.info);
    const float3 low = float3(instance.texspace[0], instance.texspace[1], instance.texspace[2]);
    const float3 size = float3(instance.texspace[3], instance.texspace[4], instance.texspace[5]);
    const Point point = Point(0, 0, (o - low) / (2 * size) + 0.5f, o, float4(0), p, 0, 0, NONE, filled);
    const Surface surface = shade<false>(scene, scene.materials[material].program, -direction,
        float3x3(float3(1, 0, 0), float3(0, 1, 0), -direction), point, -direction, false, ray, instance.info);
    glow = surface.glow;
    return volume(surface);
}
// Medium entered leaving a volume through the face of hit at p: none through its inner shell (bit 32), a cavity it
// encloses; else its parent's at p; else the world's inside its box, else none. Of one that varies
// its value at p, whose key outsideFills() gives
Medium outside(Scene* scene, Hit hit, float3 p) {
    const uint instance = hit.instance, parent = scene.instances[instance].parent;
    float3 glow;
    if (used(MEDIUM) && (scene.materials[key(scene, hit)].opaque & 32) != 0) return NO_MEDIUM;
    if (used(MEDIUM) && parent != NONE)
        return inside(scene, parent, p, float3(0, 0, 1), Ray(false, false, LOBE_NONE, 0.0f, 0.0f), glow);
    if (!used(WORLD) || scene.box == NONE || instance == scene.box) return NO_MEDIUM;
    const uint first = scene.instances[scene.box].first;
    return volume(shade(scene, scene.box, first, 0, 0, cornerNormals(scene.normals, scene.instances[scene.box],
        first)[0], float3(0, 0, 1), Ray(false, false, LOBE_NONE, 0.0f, 0.0f)));
}
// The key of the medium outside() enters where it varies, the parent's, a varying world's box too, which a path goes on
// tracked by past the face; else NONE
uint outsideFills(Scene* scene, Hit hit) {
    const uint parent = scene.instances[hit.instance].parent;
    return used(MEDIUM) && (scene.materials[key(scene, hit)].opaque & 32) == 0 && parent != NONE
        && scene.instances[owner(scene, parent)].majorant != 0 ? parent : NONE;
}

// Light a shaded occluder passes toward the light: FlexKernels' occluderTransmittance of its material
float3 occluding(float3 toward, Surface surface) {
    return occluderTransmittance(toward, surface.normal, Material(surface.albedo, float3(0),
        surface.roughness, surface.metallic, surface.transparency, surface.ior, float3(0), float3(1), 1, float3(0),
        used(SHEEN) ? surface.sheen : float3(0), used(SHEEN) ? surface.sheen_roughness : 0.5f,
        used(ANISOTROPIC) ? surface.anisotropy : 0, used(ANISOTROPIC) ? surface.anisotropic_rotation : 0,
        used(ANISOTROPIC) ? surface.tangent : float3(0), used(VELVET) ? surface.velvet : 0,
        used(TOON) ? surface.toon : float3(0), 0, used(COAT) ? surface.coat.x : 0,
        used(COAT) ? surface.coat.y : 0.03f,
        used(COAT) ? surface.coat.z : 1.5f, used(COAT) ? surface.coat_tint : float3(1),
        used(COAT) ? surface.coat_normal : float3(0), 0), surface.coverage);
}
// A closure's weight at a hit seen along direction, by its program. Of a function of its own: NVIDIA's Vulkan driver
// writes what a function returns over a structure it returned before, which is still read, so no surface is kept over
// another shade(), nor a weight over its closure's
[noinline] float closureWeight(Scene* scene, Hit hit, float3 n, float3 direction, Ray ray, uint program) {
    return shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, direction, ray, false, program).emissive.x;
}
// Light the layer at a hit passes of a ray along toward where its material is a mix, which it tells: by each closure's
// own IOR, times its weight, as the walk's closures each refract by their own. Asked before the layer's own surface is
// shaded
[ForceInline] bool throughClosures(Scene* scene, Hit hit, float3 n, float3 toward, Ray ray, out float3 through) {
    through = float3(0);
    const uint program = scene.materials[key(scene, hit)].program;
    if (!used(CLOSURES) || (scene.ops[program].code & CODE) != CLOSURES) return false;
    for (uint k = 0; k < asuint(scene.ops[program].value.z); ++k) {
        const Op closure = scene.ops[program + k];
        const float weight = max(closureWeight(scene, hit, n, toward, ray, asuint(closure.value.y)), 0.0f);
        if (weight > 0) through += occluding(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x,
            hit.uv.y, n, toward, ray, false, asuint(closure.value.x))) * weight;
    }
    return true;
}
// Light a hit passes for the Depth pass, as renderer.cu's depthPass and depthThrough
[ForceInline] float3 depthPass(float3 toward, Surface surface, bool clear) {
    return select(float3(1 - surface.coverage), occluding(toward, surface), clear);
}
[ForceInline] float3 depthThrough(Scene* scene, Hit hit, float3 n, float3 toward, Ray ray, bool clear) {
    const uint program = scene.materials[key(scene, hit)].program;
    if (used(CLOSURES) && (scene.ops[program].code & CODE) == CLOSURES) {
        float3 through = float3(0);
        for (uint k = 0; k < asuint(scene.ops[program].value.z); ++k) {
            const Op closure = scene.ops[program + k];
            const float weight = max(closureWeight(scene, hit, n, toward, ray, asuint(closure.value.y)), 0.0f);
            if (weight > 0) through += depthPass(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x,
                hit.uv.y, n, toward, ray, false, asuint(closure.value.x)), (closure.code & CLEAR_CLOSURE) != 0) * weight;
        }
        return through;
    }
    return depthPass(toward, shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, ray), clear);
}
// A camera ray's Depth, as renderer.cu's depthOf
float depthOf(Scene* scene, Domain dom) {
    const float3 dir = normalize(dom.x1 - dom.x0), forward = normalize(cross(scene.camera.y, scene.camera.x));
    const bool panoramic = PANORAMIC(scene.cameraProjection);
    const float far = (scene.camera.lens.far - scene.camera.lens.near) / (panoramic ? 1 : dot(dir, forward));
    float at = length(dom.x1 - dom.x0);
    for (Hit hit = dom.hit; hit.triangle != NONE; hit = nextLayer(scene, dom.x0, dir, far, at, key(scene, hit))) {
        const SceneMaterial material = scene.materials[key(scene, hit)];
        if (material.hidden % 2 != 0 || hit.instance == scene.box || (material.opaque & VOLUME_ONLY) != 0) continue;
        if (scene.threshold > 0 && (material.opaque & 1) == 0) {
            const float3 n = smoothNormal(scene, hit);
            const Ray ray = Ray(true, false, LOBE_NONE, 0, at);
            const float3 through = depthThrough(scene, hit, n, dir, ray, (material.opaque & DEPTH_CLEAR) != 0);
            if (1 - (through.x + through.y + through.z) / 3 < scene.threshold) continue;
        }
        const float3 p = dom.x0 + dir * at - scene.camera.origin;
        return panoramic ? length(p) : dot(p, forward);
    }
    return 0;
}
// Whether a shadow ray is blocked; transmitted: the light passing its occluders and media. PAST: past what is hidden
// from the kinds of rays in veils alone, a function of its own: told apart by veils as it runs, NVIDIA's driver never
// came back from a soft lamp's light past a hidden body with a volume in a fog that varies (Xid 109)
[noinline] bool occluded<let PAST : bool>(Scene* scene, float3 from, float3 toward, float left, inout Medium medium,
    inout uint2 filling, inout uint state, Ray ray, out float3 transmitted, uint skip = NONE, uint rays = SHADOWS,
    uint veils = 0) {
    const uint veil = PAST ? veils : 0; // Bits of opaque: past what has none of them
    const bool castless = !PAST && used(SHADOWLESS) && rays == 0;
    const uint mask = veil != 0 ? VEILS : castless ? SHADOWS : rays;
    bool entered = false;
    float before = 0, at = 0, occluder, layers = 0; // Those passed, each a transparent pass to the next
    const bool shadow = (rays & ~SHADOWS) == 0; // Else a segment of SMS's, whose layers and volumes a path's ray meets
    transmitted = float3(1, 1, 1);
    if (castless && !used(DENSE)) return false;
    // First hit from the start, lifted off its surface, a hair vertex's segment skipped;
    // where it lets light through, an instance blocking all light past it blocks the ray before any medium is
    // tracked or layer shaded, else the layers start at it, whose distance is known: no ray more than finding it anew
    Hit first = traverse(scene, from, toward, left, at, skip, 0, mask);
    if (first.triangle != NONE && (veil != 0 || castless || (scene.materials[key(scene, first)].opaque & 1) == 0)) {
        if (!castless && (!used(VEILED) || mask == SHADOWS)) { // Not where the ray passes what may block shadow rays
            RayQuery<RAY_FLAG_FORCE_OPAQUE | RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH> query;
            query.TraceRayInline(RaytracingAccelerationStructure(scene.handle), RAY_FLAG_NONE, BLOCKERS,
                RayDesc(from, at * (1 - 4.76837158203125e-7f), toward, left));
            query.Proceed();
            if (query.CommittedStatus() != COMMITTED_NOTHING) return true;
        }
        // The hit itself where the short ray loses a strand's, as nextLayer() keeps it
        const Hit again = nextLayer(scene, from, toward, left, at, NONE, mask, true);
        if (!used(CURVES) || again.triangle != NONE && key(scene, again) <= key(scene, first)) first = again;
    }
    for (Hit hit = first; hit.triangle != NONE;
        before = at, hit = nextLayer(scene, from, toward, left, at, key(scene, hit), mask)) {
        occluder = used(RAY_LENGTH) ? at : at - before; // As Light Path tells it, from the ray's start
        const uint opaque = scene.materials[key(scene, hit)].opaque;
        if (veil != 0 && ((opaque & veil) == 0 || (opaque & 2) != 0)) { // Or shadow rays do
            transmitted = transmitted * passing(VkScene(scene), {medium.scatter, medium.extinction, medium.g},
                filling, from, toward, before, at, state,
                MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
            continue;
        }
        if (!castless && (opaque & 1) != 0) return true;  // Shading it would pass nothing
        const bool leaves = dot(faceNormal(scene, hit), toward) > 0;
        // The first face of a body that hides from a path's rays and is left, never entered: the ray starts within it
        const bool within = veil != 0 && leaves && !entered;
        entered = true;
        if (within) before = 0, filling.y = (opaque & 16) != 0 ? fills(scene, hit.instance, hit.triangle) : NONE;
        if ((opaque & 16) != 0) {  // A volume alone's face: past it its second slot alone changes, entered or left;
            // one hidden from shadows leaves it as it is. One slot: one entered inside another replaces it
            transmitted = transmitted * passing(VkScene(scene), {medium.scatter, medium.extinction, medium.g},
                filling, from, toward, before, at, state,
                MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
            if ((opaque & 8) == 0 || !shadow)
                filling.y = !leaves ? fills(scene, hit.instance, hit.triangle)
                    : veil != 0 ? NONE : scene.instances[hit.instance].parent;
            continue;
        }
        if ((opaque & 8) != 0 && shadow) {  // A volume hidden from shadows: its faces and medium pass them whole
            if (!leaves)
                transmitted = transmitted * passing(VkScene(scene), {medium.scatter, medium.extinction, medium.g},
                    filling, from, toward, before, at, state,
                    MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
            medium = leaves && veil == 0 ? outside(scene, hit, from + toward * at) : NO_MEDIUM;
            filling.x = leaves && veil == 0 ? outsideFills(scene, hit) : NONE;
            continue;
        }
        transmitted = transmitted * passing(VkScene(scene), {medium.scatter, medium.extinction, medium.g}, filling,
            from, toward, before, at, state, MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
        if (castless && !used(SUBSURFACE) && scene.instances[hit.instance].world != 1) continue;
        const float3 n = smoothNormal(scene, hit);
        const Ray shadowed = Ray(ray.camera && shadow, shadow, ray.lobe, ray.depth + 1 + (used(RAY_LENGTH)
            ? layers++ * 65536 : 0), occluder);
        if (within) { // Shaded for its medium alone, as media passed may shade others over it (closureWeight)
            const Surface around = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, shadowed);
            if (encloses(scene, around, hit.instance)) {
                const Medium held = volume(around);
                transmitted = transmitted * passing(VkScene(scene), {held.scatter, held.extinction, held.g},
                    uint2(fills(scene, hit.instance, hit.triangle), NONE), from, toward, 0, at, state,
                    MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
            }
        }
        float3 through;
        const bool mixed = !castless && throughClosures(scene, hit, n, toward, shadowed, through);
        const Surface surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, n, toward, shadowed);
        if (!castless) transmitted = transmitted * (mixed ? through : occluding(toward, surface));
        if (encloses(scene, surface, hit.instance)) {
            medium = !leaves ? volume(surface) : veil != 0 ? NO_MEDIUM : outside(scene, hit, from + toward * at);
            filling.x = !leaves ? fills(scene, hit.instance, hit.triangle) : veil != 0 ? NONE : outsideFills(scene, hit);
        }
        if (rgb_to_greyscale(transmitted) <= 0)
            return true;
    }
    transmitted = transmitted * passing(VkScene(scene), {medium.scatter, medium.extinction, medium.g}, filling, from,
        toward, before, left, state, MediumRay(ray.camera, ray.lobe, uint(ray.depth), ray.length, ray.width));
    return false;
}

// Medium the camera is in; filling: its material's key if varying, else NONE, and the volume alone's it is in
[ForceInline] Medium cameraMedium(Scene* scene, float3 direction, float distance, out uint2 filling) {
    const Hit held = scene.settings.medium == NONE ? Hit(NONE, NONE, float2(0, 0))
        : owned(scene, scene.settings.medium);
    const Medium medium = held.triangle == NONE ? NO_MEDIUM : volume(shade(scene, held.instance, held.triangle, 0,
        0, cornerNormals(scene.normals, scene.instances[held.instance], held.triangle)[0], direction,
        Ray(true, false, LOBE_NONE, 0.0f, distance)));
    const Hit alone = scene.settings.alone == NONE ? Hit(NONE, NONE, float2(0, 0)) : owned(scene, scene.settings.alone);
    filling = uint2(held.triangle == NONE ? NONE : fills(scene, held.instance, held.triangle),
        alone.triangle == NONE ? NONE : fills(scene, alone.instance, alone.triangle));
    return medium;
}

static const float MARGIN = 1e-4f; // Rays passing a surface straight, a lamp or leaving a strand start past
float extent(float3 v) { return abs(v.x) + abs(v.y) + abs(v.z); }
// How far before the hit the walk takes it, half the way at most, so that the ray keeps its direction: by its instance's
// size where that is told, as |o| <= size + sqrt(3) t, else by the ray's own start
float retreat(Scene* scene, Hit hit, float3 origin, float distance) {
    if (hit.triangle == NONE) return 0;
    const float size = scene.instances[hit.instance].size;
    if (!(size < 0 || (scene.materials[key(scene, hit)].opaque & SOLID) != 0)) return 0;
    return min(RETREAT * (size != 0 ? abs(size) + 2.75f * distance : extent(origin) + distance), distance / 2);
}
Hit nativeHit(FKHit hit) { return Hit(hit.triangle_index, hit.instance_index, hit.uv); }
// Geometry offset of a triangle's point along its smooth normal by its corners' normals' tilt, at least its hit's
// rounding, that alone where light passes, reached along dir from distance away; a strand's a margin; negative where the shaded
// normal points through the face
float geometryOffsetAt(Scene* scene, Hit at, float3 face, float3 position, float3 shaded, float3 dir,
    float distance, bool passes) {
    if (used(CURVES) && scene.instances[at.instance].world == STRANDS) return MARGIN;
    const Corners corner = corners(scene.vertices, scene.instances[at.instance], at.triangle);
    float size = 2 * abs(corner.instance.size) + 2.75f * distance; // As |o| <= size + sqrt(3) t
    if (corner.instance.size == 0) { // By the triangle's own corners
        const float3 reach = max(max(abs(corner.p[0]), abs(corner.p[1])), abs(corner.p[2]));
        size = extent(position - dir * distance) + distance;
        for (int k = 0; k < 12; k += 4) size += dot(abs(float3(corner.instance.matrix[k], corner.instance.matrix[k + 1],
            corner.instance.matrix[k + 2])), reach) + abs(corner.instance.matrix[k + 3]);
    }
    const float along = dot(shaded, face), lift = LIFT * size / max(abs(along), 0.0625f);
    if (passes) return along < 0 ? -lift : lift;
    const Corners normal = cornerNormals(scene.normals, scene.instances[at.instance], at.triangle);
    const float offset = max(lift, geometryOffset(corner[0], corner[1], corner[2], normal[0], normal[1], normal[2],
        face, float3(1 - at.uv.x - at.uv.y, at.uv.x, at.uv.y), position));
    return along < 0 ? -offset : offset;
}
// The surface as the walk takes it: unfaced, offset only where it lets no light through
Material walkMaterial(Surface surface) {
    return {surface.albedo, surface.emissive, surface.roughness, surface.metallic, surface.transparency,
        surface.ior, float3(1, 1, 1), used(SPECULAR) ? surface.tint : float3(1, 1, 1),
        used(SPECULAR) ? surface.level : 1, used(TRANSLUCENT) ? surface.translucent : float3(0, 0, 0),
        used(SHEEN) ? surface.sheen : float3(0, 0, 0), used(SHEEN) ? surface.sheen_roughness : 0.5f,
        used(ANISOTROPIC) ? surface.anisotropy : 0, used(ANISOTROPIC) ? surface.anisotropic_rotation : 0,
        used(ANISOTROPIC) ? surface.tangent : float3(0, 0, 0), used(VELVET) ? surface.velvet : 0,
        used(TOON) ? surface.toon : float3(0, 0, 0),
        used(DISPERSION) || used(THIN) ? surface.dispersion : 0,
        used(COAT) ? surface.coat.x : 0, used(COAT) ? surface.coat.y : 0.03f, used(COAT) ? surface.coat.z : 1.5f,
        used(COAT) ? surface.coat_tint : float3(1, 1, 1), used(COAT) ? surface.coat_normal : float3(0, 0, 0),
        used(ROUGH_DIFFUSE) ? surface.diffuse_roughness : 0};
}
FKSurface walkSurface(Scene* scene, Hit at, Surface surface, float3 position, uint random_state, float3 dir,
    float distance) {
    const float3 face = faceNormal(scene, at);
    const Material material = walkMaterial(surface);
    const bool enclosed = encloses(scene, surface, at.instance);  // The medium it fills, only where it encloses one
    const Medium filled = enclosed ? volume(surface) : Medium(float3(0, 0, 0), float3(0, 0, 0));
    const bool hair = used(HAIR) && dot(surface.hair, surface.hair) > 0;  // Its fiber, which rays leave from the vertex
    const bool passes = surface.transparency > 0 || used(TRANSLUCENT) && rgb_to_greyscale(surface.translucent) > 0;
    FKSurface walked = {surface.normal, face, hair ? 0.0f : geometryOffsetAt(scene, at, face, position,
        surface.normal, dir, distance, passes),
        material, false, random_state,
        surface.coverage, enclosed, filled,
        enclosed ? fills(scene, at.instance, at.triangle) : NONE, surface.hair};
    walked.alone = enclosed && (scene.materials[key(scene, at)].opaque & 16) != 0;  // A volume alone's face: bit 16
    return walked;
}
static int2 initialPixel = int2(-1, -1); // The initial pass's invocation's own pixel, none in the other passes
static uint closureFirst = 0; // The invocation's first closure slot: closureCount per launched thread
struct VkScene : IScene {
    Scene* scene;
    // The walk's domain of a renderer's domain, a miss of no instance; a lamp seen first at its point, none blind
    FKDomain fkDomain(Domain dom) {
        const FKDomain own = FKDomain(dom.x0, dom.x1, FKHit(dom.hit.uv, dom.hit.triangle == NONE ? NONE
            : dom.hit.instance, dom.hit.triangle, 0, length(dom.x1 - dom.x0)), dom.width, dom.spread, dom.raster);
        const float reach = dom.hit.triangle != NONE ? own.hit.distance : dom.spread < 0 ? 0 : POW32;
        if (scene.lampsSeen == 0 || !(reach > 0)) return own;
        const float3 dir = normalize(dom.x1 - dom.x0);
        float t = 0; // Its lamps alone, which pixelDomain passes, but those hidden from it, as the walk's traversal
        Hit lamp = traverse(scene, dom.x0, dir, reach, t, NONE, 0, LAMPED);
        for (bool first = true; lamp.triangle != NONE && scene.materials[key(scene, lamp)].hidden % 2 != 0; first = false) {
            if (first) t = asfloat(asuint(t) - 1);
            lamp = nextLayer(scene, dom.x0, dir, reach, t, first ? NONE : key(scene, lamp), LAMPED);
        }
        return lamp.triangle != NONE ? FKDomain(dom.x0, dom.x0 + t * dir, FKHit(float2(0),
            lamp.triangle - scene.instances[lamp.instance].first, 0, 1, t), dom.width, dom.spread, dom.raster) : own;
    }
    bool veiledUsed() { return used(VEILED); }
    bool reliefUsed() { return used(RELIEF); }
    bool shadowlessUsed() { return used(SHADOWLESS); }
    // 1 to 15 where shadow rays to a light, none the sky, pass the surface hit otherwise than paths: a bit for each kind of rays that
    // meets it; 16 where it glows and is the light's own object, whose light paths alone bring (FlexKernels' MET_*)
    uint shadowless(FKHit hit, FKHit light) {
        const bool lit = light.instance_index != NONE;
        const uint slot = lit ? lightSlot(light) : NONE;
        const SceneMaterial material = scene.materials[key(scene, nativeHit(hit))];
        if ((material.opaque & (2 | 8 | 512)) == 0 && !(slot != NONE && (scene.materials[slot].opaque & 4) != 0)) return 0;
        return lit && light.is_point_light == 0 && light.instance_index == hit.instance_index && material.emitted > 0
            ? 16 : 15 & ~(material.opaque / VEIL);
    }
    // The visibility bits of a ray by the last bounce of its path, 0 a diffuse one, 6 glossy, 12 transmitted, 18 a
    // volume's, past them the camera's: of all but the objects hidden from it
    uint seen(uint kind) {
        if (used(SHADOWLESS) && kind == 36) return VEILS; // Of KIND_PASSING: what shadow rays pass otherwise
        return used(VEILED) && kind <= 18 ? KINDS << kind / 6 | LAMPED : 255;
    }
    uint passingKind(FKHit light) {
        const uint slot = light.instance_index != NONE ? lightSlot(light) : NONE;
        return slot != NONE && (scene.materials[slot].opaque & 4) != 0 ? 30 : 36;
    }
    // Nearest hit, from past a surface's margin or from a medium's vertex or a lamp; from the camera past hidden layers;
    // the lamps but one left
    FKHit traverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len, bool surface, FKHit left,
        bool viewed, uint kind, float gone) {
        const uint mask = seen(kind);
        float distance = 0;
        Hit hit = traverse(scene, ray.origin, ray.unit_direction, max_len, distance,
            left.is_point_light != 0 ? lightSlot(left) : left.instance_index != NONE && (!surface
            || left.distance >= MARGIN) ? key(scene, nativeHit(left)) : NONE,
            surface && left.instance_index != NONE ? MARGIN : 0, mask, gone);
        const uint veil = used(VEILED) && kind <= 18 ? VEIL << kind / 6 : 0;  // Of lamps, one instance all
        bool first = true, straight = used(LAMP) && gone > 0; // From what is hidden on, a soft lamp's disk facing as
        while ((viewed || veil != 0) && hit.triangle != NONE && (viewed && scene.materials[key(scene, hit)].hidden % 2
            != 0 || (scene.materials[key(scene, hit)].opaque & veil) != 0)) // before; by layers where that ends
            if (straight) {
                const float last = distance, past = last * (1 - 4.76837158203125e-7f);
                hit = traverse(scene, ray.origin + ray.unit_direction * past, ray.unit_direction, max_len - past,
                    distance, key(scene, hit), 0, mask, gone + past);
                distance += past, straight = distance > last, first = true;
            } else {
                if (first) distance = asfloat(asuint(distance) - 1);
                hit = nextLayer(scene, ray.origin, ray.unit_direction, max_len, distance, first ? NONE
                    : key(scene, hit), mask);
                first = false;
            }
        // At its FK number, where the scene has lamps
        const bool lamp = used(LAMP) && hit.triangle != NONE && scene.instances[hit.instance].world == LAMPS;
        return FKHit(hit.uv, hit.triangle == NONE ? NONE : lamp ? hit.triangle - scene.instances[hit.instance].first
            : hit.instance, lamp ? 0 : hit.triangle, uint(lamp), lamp ? distance
            : distance - retreat(scene, hit, ray.origin, distance));
    }
    // What objects hidden from a path's rays of a kind let through of its vertex's shadow ray, of the lobe and depth given
    float3 veilTransmittance(FKRay ray, float l, uint kind, uint lobe, uint depth, FKHit light, uint random_state) {
        if (!used(VEILED) || light.instance_index != NONE && (light.is_point_light != 0 || lightSlot(light) != NONE)
            && (scene.materials[lightSlot(light)].opaque & 4) != 0) return float3(1);  // Or a light casting none
        float3 transmitted;
        Medium medium = NO_MEDIUM;
        uint2 filling = uint2(NONE, NONE);
        uint state = random_state;
        return occluded<true>(scene, ray.origin, ray.unit_direction, l, medium, filling, state, Ray(lobe == LOBE_NONE,
            false, lobe, float(depth), 0.0f), transmitted, NONE, SHADOWS, VEIL << kind / 6) ? float3(0) : transmitted;
    }
    // Whether a ray starts within a body, a medium's or a transmitting one, hidden from its kind: the first face of such
    // a one along it is left
    [noinline] bool insideVeiled(FKRay ray, uint kind) {
        if (!used(VEILED)) return false;
        float at = 0;
        for (Hit hit = traverse(scene, ray.origin, ray.unit_direction, POW32, at, NONE, 0, VEILS); hit.triangle != NONE;
            hit = nextLayer(scene, ray.origin, ray.unit_direction, POW32, at, key(scene, hit), VEILS)) {
            const uint opaque = scene.materials[key(scene, hit)].opaque;
            if ((opaque & VEIL << kind / 6) == 0 || (opaque & 1) != 0
                || used(CURVES) && scene.instances[hit.instance].world == STRANDS) continue;
            const Surface surface = shade(scene, hit.instance, hit.triangle, hit.uv.x, hit.uv.y, smoothNormal(scene,
                hit), ray.unit_direction, Ray(false, false, LOBE_NONE, 1.0f, at));
            if ((opaque & 16) != 0 || surface.transparency > 0 && (opaque & OPENED) == 0
                || encloses(scene, surface, hit.instance))
                return dot(faceNormal(scene, hit), ray.unit_direction) > 0;
        }
        return false;
    }
    // A light sample's ray to the sky for the lobe sampled: a diffuse one's a shadow ray, else past what is hidden from
    // its kind, as the ray the lobe sends there
    float3 lobeTransmittance(FKRay ray, float3 extinction, uint2 filling, uint random_state, uint depth, uint lobe,
        uint sampled, uint kind, bool surface, float length, float width) {
        if (!used(VEILED)) return float3(1);
        float3 transmitted;
        Medium medium = Medium(float3(0, 0, 0), extinction);
        uint2 fill = filling;
        uint state = random_state;
        return occluded<false>(scene, ray.origin, ray.unit_direction, POW32, medium, fill, state, Ray(kind == 0
            && lobe == LOBE_NONE, false, kind == 0 ? lobe : sampled, float(depth), length, width), transmitted, NONE,
            kind == 0 ? SHADOWS : seen(kind) & ~LAMPED) ? float3(0) : transmitted;
    }
    // Transmittance toward the light, zero if blocked
    float3 shadowTransmittanceIn(FKRay ray, float l, float3 extinction, uint2 filling, uint random_state, uint depth,
        uint lobe, bool surface, float length, float width, FKHit left, FKHit light) {
        float3 transmitted;
        Medium medium = Medium(float3(0, 0, 0), extinction);
        uint2 fill = filling;
        uint state = random_state;
        uint mask = SHADOWS;
#ifdef BDPT_ENTRY // Bidirectional tracing's inner edges, whose surfaces pass them as a path's ray, as SMS's segments
        if ((lobe & LOBE_PASSING) != 0) lobe &= ~LOBE_PASSING, mask = 255 & ~LAMPED;
#endif
        return occluded<false>(scene, ray.origin, ray.unit_direction, l, medium, fill, state,
            Ray(lobe == LOBE_NONE, false, lobe, float(depth), length, width), transmitted,
            left.instance_index != NONE ? key(scene, nativeHit(left)) : NONE, light.instance_index != NONE
            && (scene.materials[lightSlot(light)].opaque & 4) != 0 ? 0 : mask) ? float3(0, 0, 0)
            : transmitted;
    }
    // A surface as SMS's walks read it (manifoldSurfaceAt): without a path's side effects, as a ray arriving along dir
    // sees it
    FKSurface manifoldSurfaceAt(FKHit hit, float3 origin, uint init_random_state, float3 dir, float length) {
        if (!used(MANIFOLD)) return {};
        const Hit at = nativeHit(hit);
        const float3 n = smoothNormal(scene, at);
        return walkSurface(scene, at, shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, n, dir,
            Ray(false, false, LOBE_NONE, 1.0f, length)), fcpt.hitPosition(scene, scene.vertices, at), init_random_state,
            dir, 0);
    }
    // A light sample's emission: its emission program toward the face, and its smooth normal, all the walk reads of it
    FKSurface lightSurfaceAt(FKHit hit, float3 point, uint init_random_state, float3 dir, uint depth, float length) {
        if (hit.is_point_light != 0) {  // A lamp's, its emission alone
            FKSurface lamp = {};
            lamp.material.emissive = calculatePointLightContrib(hit.instance_index, dir, depth + 1, LOBE_SAMPLED,
                length);
            lamp.random_state = init_random_state;
            return lamp;
        }
        const Hit at = nativeHit(hit);
        FKSurface light = {};
        light.smooth_n = smoothNormal(scene, at);
        light.material.emissive = shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, light.smooth_n, dir,
            Ray(false, false, LOBE_NONE, float(depth + 1), length), true).emissive;
        light.random_state = init_random_state;
        return light;
    }
    // A light triangle's emission at uv as its light power takes it: its emission program toward its front, or its back
    float3 lightEmission(uint light, float2 uv, bool back) {
        const Hit at = owned(scene, light);
        const float3 n = faceNormal(scene, at.instance, at.triangle);
        return shade(scene, at.instance, at.triangle, uv.x, uv.y, n, back ? n : -n, Ray(false, false, LOBE_NONE, 0, 0),
            true).emissive;
    }
    // The emitter shaded before its shadow query
    [ForceInline] bool shadowFirst() { return false; }
    // Whether the world reads Light Path, its sky samples then asked per lobe
    [ForceInline] bool worldReadsPath() { return used(WORLD_PATH); }
    [ForceInline] bool shadowsApart() { return used(LIGHT_PATH); } // By Is Shadow Ray
    [ForceInline] bool passesSeen() { return used(RAY_LENGTH); } // Its depths' transparent passes from bit 16 on
    bool flagsEscapes() { return false; } // No denoising guides on Vulkan
    // Past cutouts and clear panes of IOR 1 a transparent film shows no sky either, counting the share they let through
    [ForceInline] bool clears(float share) {
        if (!used(FILM)) return false;
        if (share > 0) clearSamples()[index(initialPixel)] += share * launchShare();
        return true;
    }
    [ForceInline] bool manifoldUsed() { return used(MANIFOLD); }
    [ForceInline] bool passUsed() { return used(PASSED); }
    float3x3 worldNormals(uint instance_index, uint triangle_index) {
        const Corners normal = cornerNormals(scene.normals, scene.instances[instance_index], triangle_index);
        return float3x3(normal[0], normal[1], normal[2]);
    }
    [ForceInline] bool manifoldNormalUsed() { return NORMALS_SLOPED; }
    // A caster's mapped normal and its derivatives along the hit's barycentrics and the length of the segment arriving,
    // shaded at the hit as shade() of a triangle, shade<true>; of casters whose normal is mapped (MAPPED), else none
    float4x4 manifoldNormal(FKHit hit, float arriving) {
        if (!NORMALS_SLOPED) return float4x4(0);
        const Hit on = nativeHit(hit);
        const uint instance = on.instance, triangle = on.triangle;
        if ((scene.materials[key(scene, instance, triangle)].opaque & MAPPED) == 0) return float4x4(0);
        const Instance placed = scene.instances[instance];
        const float s = on.uv.x, t = on.uv.y;
        const float3 smooth = smoothNormal(scene, on);
        const float3 a = objectNormal(scene, placed, scene.normals[3 * triangle]), c = objectNormal(scene, placed,
            scene.normals[3 * triangle + 2]), b = objectNormal(scene, placed, scene.normals[3 * triangle + 1]);
        float3 n;
        for (slopes.halfway = used(BUMP); ; slopes.halfway = false) { // At half the length first, for a Bump's step
            slopes.axis = slopes.bump = 0;
            n = shade<true>(scene, scene.materials[key(scene, instance, triangle)].program, smooth,
            tangentSpace(scene.tangents + 3 * triangle, normalize(a + (b - a) * s + (c - a) * t), s, t),
            at(scene, instance, triangle, s, t), -smooth, dot(corners(scene.vertices, placed, triangle).face(),
            -smooth) > 0, Ray(false, false, LOBE_NONE, 1, slopes.halfway ? arriving / 2 : arriving), placed.info,
                scene.passes[triangle]).normal;
            if (!slopes.halfway) break;
        }
        float4x4 mapped = float4x4(float4(n, 0), float4(0), float4(0), float4(0));
        for (int k = 0; k < 3; ++k) mapped[k + 1] = float4(unit(n, slopes.d[0][k], 1 / length(slopes.raw)), 0);
        return mapped;
    }
    // Whether a material casts for SMS; the bidirectional entry has no derivatives of a mapped normal: such a caster stays
    // its paths'
    bool castsManifold(uint opaque) {
#ifdef BDPT_ENTRY
        return (opaque & (MANIFOLD_CASTER | MAPPED)) == MANIFOLD_CASTER;
#else
        return (opaque & MANIFOLD_CASTER) != 0;
#endif
    }
    bool isManifoldCaster(FKHit hit) {
        if (!used(MANIFOLD) || hit.instance_index == NONE || hit.is_point_light != 0) return false;
        if (used(CURVES) && scene.instances[hit.instance_index].world == STRANDS) return false;
        return castsManifold(scene.materials[key(scene, nativeHit(hit))].opaque);
    }
    uint manifoldMaterial(FKHit hit) {
        return used(MANIFOLD) ? scene.materials[key(scene, nativeHit(hit))].program : 0;
    }
    FKHit sampleManifoldCaster(float3 origin, float3 axis, float3 u) {
        if (!used(MANIFOLD)) return FKHit(float2(0), NONE, NONE, 0, 0);
        const float3 up = abs(axis.z) < 0.999f ? float3(0, 0, 1) : float3(1, 0, 0);
        const float3 t1 = normalize(cross(up, axis)), t2 = cross(axis, t1);
        const float cos_max = u.x < 0.50f ? 0.94f : u.x < 0.85f ? 0.57f : -1.0f;
        const float cos_t = 1.0f - u.y * (1.0f - cos_max), sin_t = sqrt(max(0.0f, 1.0f - cos_t * cos_t));
        const float phi = 2.0f * PI * u.z;
        const float3 dir = (t1 * cos(phi) + t2 * sin(phi)) * sin_t + axis * cos_t;
        float3 pos = origin; float total = 0; uint skip = NONE;
        for (uint hop = 0; hop < 32u; ++hop) {
            float d = 0;
            const Hit h = traverse(scene, pos, dir, POW32, d, skip, hop > 0 ? MARGIN : 0, 255 & ~LAMPED);
            if (h.triangle == NONE) return FKHit(float2(0), NONE, NONE, 0, 0);
            total += d;
            const uint opq = scene.materials[key(scene, h)].opaque;
            if (!(used(CURVES) && scene.instances[h.instance].world == STRANDS) && castsManifold(opq))
                return FKHit(h.uv, h.instance, h.triangle, 0, total);
            // Past what diffuse or a medium's rays may pass: a seed alone, whose chain's own rays are held to their kinds
            if ((opq & 1) != 0 && !(used(VEILED) && (opq & (VEIL | VEIL << 3)) != 0))
                return FKHit(float2(0), NONE, NONE, 0, 0);
            pos = pos + dir * d;
            skip = d >= MARGIN ? key(scene, h) : NONE;
        }
        return FKHit(float2(0), NONE, NONE, 0, 0);
    }
    // SMS at a vertex: FlexKernels' own, called straight (CUDA's runs it as a direct callable), the mean over the
    // starting guesses asked, the first by the walk's own seed
    float3 manifoldCallable(ManifoldVertex v, uint seed, float3 throughput, float3 spectral_weight) {
        float3 sum = float3(0);
        uint first = 0, guesses = scene.settings.manifold;
#ifdef MAPPED_CASTERS
        if (launch.guesses != 0) first = launch.guess, guesses = launch.guesses;
#endif
        for (uint k = first; k < first + guesses; ++k)
            sum += manifoldSample(this, v, seed + k * 0x9e3779b9u, throughput, spectral_weight);
        return sum / float(guesses);
    }
    bool manifoldRefound(ManifoldTrail trail, float3 light, FKHit lit, uint seed) {
        return manifoldAgain(this, trail, light, lit, seed);
    }
    float3 manifoldSegment(FKRay ray, float l, inout float3 extinction, inout uint2 filling, uint random_state,
        uint depth, uint lobe, bool surface, float length, float width, FKHit left, FKHit light) {
        if (!used(MANIFOLD)) return float3(1, 1, 1);
        float3 transmitted;
        Medium medium = Medium(float3(0, 0, 0), extinction);
        uint state = random_state;
        uint mask = 255 & ~LAMPED;
        if (used(VEILED))  // By the kind of its ray, x's lobes taken for diffuse ones; to a light by the shadow rays' switch
            mask = seen(left.instance_index != NONE ? lobe == LOBE_REFRACT ? 12 : 6 : surface ? 0 : 18) & ~LAMPED
                | (light.instance_index != NONE ? SHADOWS : 0);
        const bool blocked = occluded<false>(scene, ray.origin, ray.unit_direction, l, medium, filling, state,
            Ray(lobe == LOBE_NONE, false, lobe, float(depth), length, width), transmitted,
            left.instance_index != NONE ? key(scene, nativeHit(left)) : NONE, mask);
        extinction = medium.extinction;
        return blocked ? float3(0, 0, 0) : transmitted;
    }
    // The surface at a path's hit; where its material keeps several closures, each one's material and weight shaded
    // at the hit into the invocation's slots, which the walk reads through fkClosureMaterial and fkClosureWeight
    FKSurface surfaceAtPath(FKHit hit, float3 origin, uint init_random_state, float width, uint depth, uint lobe,
        float3 dir, float2 raster) {
        const bool camera = lobe == LOBE_NONE; // As far as it passed straight, past a cutout too
#ifdef BDPT_ENTRY // A light path's vertex, flagged LOBE_LIGHT by bidirectional tracing, which no camera path reaches
        const bool light = (lobe & LOBE_LIGHT) != 0;
        lobe &= ~LOBE_LIGHT;
#endif
        const Hit at = nativeHit(hit);
        const float3 n = smoothNormal(scene, at);
        Ray ray = Ray(camera, false, lobe, float(depth), hit.distance, width, 0,
            depth == 0 ? raster : float2(-1, -1));
        const float3 position = fcpt.hitPosition(scene, scene.vertices, at);
        if (used(RAY_LENGTH)) ray.length = length(position - origin);
        const uint program = scene.materials[key(scene, at)].program;
        uint first = 0, count = 0;
        // Its closures before its own surface, which closures shaded after it wrote over (closureWeight)
        float total = 0;
        if (used(CLOSURES) && (scene.ops[program].code & CODE) == CLOSURES) {
            first = closureFirst, count = asuint(scene.ops[program].value.z);
#ifdef BDPT_ENTRY // A light path's vertex's into the invocation's second slots, past every invocation's first, so
            // that the camera path's vertex keeps its own meanwhile
            if (light) first += launch.width * launch.height * launch.depth * scene.closureCount;
#endif
            for (uint k = 0; k < count; ++k) {
                const Op closure = scene.ops[program + k];
                const float w = closureWeight(scene, at, n, dir, ray, asuint(closure.value.y));
                scene.closures[first + k].weight = w;
                scene.closures[first + k].material = walkMaterial(shade(scene, at.instance, at.triangle, at.uv.x,
                    at.uv.y, n, dir, ray, false, asuint(closure.value.x)));
                total += w;
            }
        }
        FKSurface surface = walkSurface(scene, at, shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, n, dir,
            ray), position, init_random_state, dir, hit.distance);
        surface.closure_offset = first, surface.closure_count = count;
        if (used(CLOSURES) && used(SUBSURFACE) && surface.encloses && !surface.alone && count > 0 && total > 0) {
            float u = draw(init_random_state, 0x80000002u).value * total;
            uint pick = 0;
            while (pick + 1 < count && u >= scene.closures[first + pick].weight)
                u -= scene.closures[first + pick++].weight;
            const Surface chosen = shade(scene, at.instance, at.triangle, at.uv.x, at.uv.y, n, dir, ray, false,
                asuint(scene.ops[program + pick].value.x));
            if (encloses(scene, chosen, at.instance)) surface.volume = volume(chosen);
            else { surface.volume = NO_MEDIUM; surface.fills = NONE; }
        }
        // Bumps stand for their relief, those of a mix where no closure passes light
        if (reliefUsed() && any(surface.smooth_n != n) && !(used(HAIR) && dot(surface.hair, surface.hair) > 0)) {
            surface.relief_n = n;
            if (used(CLOSURES)) for (uint k = 0; k < surface.closure_count; ++k) {
                const Material closure = scene.closures[surface.closure_offset + k].material;
                if (closure.transmission > 0 || rgb_to_greyscale(closure.translucent) > 0) surface.relief_n = float3(0);
            }
        }
        return surface;
    }
    // Its size: stored negative, it marks an extinction drawn exactly, which FlexKernels' track() reads by its sign
    float majorant(uint filling) {
        const float stored = scene.instances[owner(scene, filling)].majorant;
        if (stored != 0) return stored;
        float3 glow;  // A constant volume alone's, keyed for its slot: its extinction anywhere, exact (negative)
        const Medium medium = fcpt.inside(scene, filling, float3(0, 0, 0), float3(0, 0, 1),
            Ray(false, false, LOBE_NONE, 0.0f, 0.0f), glow);
        return -max(medium.extinction.x, max(medium.extinction.y, medium.extinction.z));
    }
    // A varying medium's point in units of its majorant cells, w their count per axis, 0 for none; a cell's bound
    float4 majorantCells(uint filling, float3 p) {
        const Instance filled = scene.instances[owner(scene, filling)];
        if (filled.cells == NONE) return float4(0);
        const float3 o = transform(scene, p, 3, filled.info), low = float3(scene.cells[filled.cells],
            scene.cells[filled.cells + 1], scene.cells[filled.cells + 2]), high = float3(scene.cells[filled.cells + 3],
            scene.cells[filled.cells + 4], scene.cells[filled.cells + 5]);
        const float3 g = (o - float3(filled.texspace[0], filled.texspace[1], filled.texspace[2])) / (2 * float3(
            filled.texspace[3], filled.texspace[4], filled.texspace[5])) + 0.5f;
        return float4((g - low) / (high - low) * MAJORANT_CELLS, MAJORANT_CELLS);
    }
    float majorantCell(uint filling, uint cell) {
        return scene.cells[scene.instances[owner(scene, filling)].cells + 6 + cell];
    }
    // Whether varying media are compiled in
    bool varyingUsed() { return used(MEDIUM); }
    // The medium a ray leaving a volume through the face of hit enters
    FKMedium outsideMedium(FKHit hit) {
        return outside(scene, nativeHit(hit), hitPosition(scene, scene.vertices, nativeHit(hit)));
    }
    // The key of that medium where it varies, else NONE
    uint outsideFills(FKHit hit) { return fcpt.outsideFills(scene, nativeHit(hit)); }
    // Whether hair is compiled in
    bool hairUsed() { return used(HAIR); }
    bool dispersionUsed() { return used(DISPERSION); }
    bool lampsUsed() { return used(LAMP); }
    bool cameraMediaUsed() { return used(CAMERA_MEDIUM); }
    bool subsurfaceUsed() { return used(SUBSURFACE); }
    bool fogSkyUsed() { return used(FOG_SKY); }
    [ForceInline] bool aimUsed() { return used(SUNWARD); }
    float aimShare() { return scene.sunShare; }
    // Where glass of a bent normal, its mesh's normal alone taken, bends the sun to a point, as fcptAim
    float4 aim(float3 origin) {
        if (!used(SUNWARD) || !(scene.sunShare > 0)) return float4(0);
        const float3 sun = scene.sunAim;
        const float ior = scene.sunIor;
        float3 dir = sun, turned = sun, off = float3(0); float width = 0;
        bool fell = false;
        for (uint k = 0; k < 4u;) {
            float3 pos = origin, entered = float3(0), n = float3(0); uint skip = NONE; bool left = false;
            for (uint hop = 0; hop < 8u && !left; ++hop) {
                float d = 0;
                const Hit h = traverse(scene, pos, dir, POW32, d, skip, hop > 0 ? MARGIN : 0, 255 & ~LAMPED);
                if (h.triangle == NONE) break;
                const uint mark = scene.materials[key(scene, h)].opaque;
                if (!(used(CURVES) && scene.instances[h.instance].world == STRANDS) && (mark & BENT) != 0) {
                    n = smoothNormal(scene, h);
                    if (dot(faceNormal(scene, h.instance, h.triangle), dir) > 0) left = true;
                    else entered = n;
                } else if ((mark & 1) != 0) break;
                pos = pos + dir * d;
                skip = d >= MARGIN ? key(scene, h) : NONE;
            }
            if (!left && k == 0 && !fell && abs(sun.z) > 1e-3f) {
                const float within0 = 1 - (1 - sun.z * sun.z) / (ior * ior);
                if (within0 > 0) {
                    dir = normalize(float3(sun.x / ior, sun.y / ior, (sun.z < 0 ? -1.0f : 1.0f) * sqrt(within0)));
                    turned = dir; fell = true;
                    continue;
                }
            }
            const float up = dot(n, sun), within = 1 - (1 - up * up) / (ior * ior);
            if (!left || !(up > 0) || !(within > 0)) break;
            float3 next = (sun - n * up) / ior + n * sqrt(within);
            if (dot(entered, entered) > 0) {
                const float along = dot(next, entered);
                const float3 aside = (next - entered * along) * ior;
                if (dot(aside, aside) < 1) next = aside + entered * (along < 0 ? -1.0f : 1.0f) * sqrt(1 - dot(aside, aside));
            }
            next = normalize(next);
            const float3 apart = next - dir, change = apart - off;
            const float lean = k > 0 ? clamp(dot(apart, change) / max(dot(change, change), 1e-12f), -1.0f, 1.0f) : 0;
            width = scene.sunWidth + dot(apart, apart);
            dir = normalize(next - (next - turned) * lean);
            turned = next; off = apart;
            ++k;
        }
        return float4(dir, width);
    }
    bool mediaUsed() { return used(DENSE); }
    // The volume alone a ray leaving one alone through the face of hit enters: its parent's, NONE for none
    uint outsideAlone(FKHit hit) { return scene.instances[hit.instance_index].parent; }
    FKMedium cameraMedium(float3 direction, float distance, out uint2 filling) {
        return fcpt.cameraMedium(scene, direction, distance, filling);
    }
    // Coefficients of a varying medium at a point inside: the renderer's inside(), behind FlexKernels' track()
    FKMedium mediumAt(uint filling, float3 p, float3 dir, MediumRay ray, out float3 glow) {
        return fcpt.inside(scene, filling, p, dir,
            fcpt.Ray(ray.camera, false, ray.lobe, float(ray.depth), ray.length, ray.width), glow);
    }
    void scattered(float3 scatter, float3 extinction) {} // No denoising guides on Vulkan
    float3 hitPosition(FKHit hit) { return fcpt.hitPosition(scene, scene.vertices, nativeHit(hit)); }
    float3x3 worldTriangle(uint instance_index, uint triangle_index) {
        if (triangle_index == NONE) {  // A lamp's: its center and half axes' ends
            const float3 c = light(instance_index).position;
            return float3x3(c, c + lightShape(instance_index, 0).xyz, c + lightShape(instance_index, 1).xyz);
        }
        const Corners corner = corners(scene.vertices, scene.instances[instance_index], triangle_index);
        return float3x3(corner[0], corner[1], corner[2]);
    }
    // Light tree node: x 0 a node, 1 a triangle, 2 a lamp; a leaf's y its instance, z its triangle, a lamp's y its FK
    // light number; the first child next
    LightBounds lightBounds(uint n) {
        const LightNode node = scene.lights[n];
        return {node.low, node.high, node.w, node.phi, node.cos_theta_o};
    }
    uint4 lightNode(uint n) {
        const LightNode node = scene.lights[n];
        return uint4(min(uint(node.leaf), 2), node.instance,
            node.leaf == 1 ? node.child - scene.instances[node.instance].first : 0, max(uint(node.leaf), 2) - 2);
    }
    uint lightSecond(uint n) { return scene.lights[n].child; }
    // A light's slot, its triangle's number or a lamp's material's; none of a strand
    uint lightSlot(FKHit hit) {
        return hit.is_point_light != 0 ? scene.count + 1 + hit.instance_index
            : used(CURVES) && scene.instances[hit.instance_index].world == STRANDS ? NONE : key(scene, nativeHit(hit));
    }
    // The kinds of rays a light is hidden from, a bit each from a diffuse one's on
    uint lightHidden(FKHit light) {
        const uint slot = used(VEILED) && light.instance_index != NONE ? lightSlot(light) : NONE;
        return slot != NONE ? scene.materials[slot].opaque / VEIL % 16 : 0;
    }
    uint4 lightTrail(uint j) {
        const uint64_t trail = scene.trails[j];
        return uint4(uint(trail), uint(trail >> 32), 0, 0);
    }
    bool slotLeaf(uint n, uint j, uint4 trail_texel) {
        if (j >= scene.count + 1) // A lamp's slot, owned by none, held by a lamp's leaf alone
            return scene.lights[n].leaf >= 2 && scene.lights[n].child == j;
        const Hit light = owned(scene, j);
        return scene.lights[n].child == light.triangle && scene.lights[n].instance == light.instance;
    }
    // The lamps, each at its center of its radius, shaded as emitters
    FKLight light(uint index) {
        return {scene.lamps[4 * index].xyz, 0, float3(0), 0, max(scene.lamps[4 * index].w, 0)};
    }
    float4 lightShape(uint index, uint row) { return scene.lamps[4 * index + 1 + row]; }
    uint triangleOffset(uint instance_index) { return scene.instances[instance_index].first; }
    // A lamp's, by its program, as the world's
    float3 calculatePointLightContrib(uint index, float3 dir, uint depth, uint lobe, float length) {
        if (!used(LAMP)) return float3(0, 0, 0); // None compiled where the scene has no lamp
        return environment(scene, dir, Ray(lobe == LOBE_NONE, false, lobe, float(depth), length), 1 + index);
    }
    // The world along an escape's direction, shaded at bounce depth + 2 by lobe, by none a camera ray's, past a cutout:
    // where the world tells rays apart, its light samples ask by each lobe
    float3 env_map_sample(float3 dir, uint depth, uint lobe) {
        return environment(scene, dir, Ray(lobe == LOBE_NONE, false, lobe, float(depth + 2u), 0));
    }
    // Blender's z up
    [ForceInline] bool zUp() { return true; }
    // Emitters emit on both sides
    [ForceInline] bool twoSided() { return true; }
    // Its luminance CDF by cell, (cdf, share), the marginal in the last column; none where the world is not sampled
    float4 environmentCdf(uint2 cell) {
        const float2 c = scene.environmentCdf[cell.y * scene.cdfWidth + cell.x];
        return float4(c, 0, 0);
    }
    uint2 environmentCdfSize() { return used(SKY) ? uint2(scene.cdfWidth, scene.cdfHeight) : uint2(0, 0); }
    uint2 environmentMapSize() { return uint2(2, 2); }
    float3 ambient() { return float3(0, 0, 0); }
    uint maxBounces() { return scene.settings.bounces; }
    // The Cycles light paths past the bounces, as Blender holds them: the per-kind bounces in six bits each (diffuse,
    // glossy, transmission, volume, transparent)
    uint bounceLimits() {
        const Settings s = scene.settings;
        return s.diffuse | s.glossy << 6 | s.transmission << 12 | s.volume << 18 | s.transparent << 24;
    }
    // Hair's tables, which FlexKernels' baked hair reads: a level's record texel, and a texel of its running sums
    float4 hairRecord(uint index) { return scene.hairs[index]; }
    float4 hairTexel(uint image, float2 uv) {
        return filtered[NonUniformResourceIndex(uint(scene.images[image]))].SampleLevel(samplers[1], uv, 0);
    }
    // Reuse-pass hooks: a pixel's domain is its seed's camera ray (pixelDomain); none off the image or on a miss
    uint index(int2 p) { return p.y * scene.width + p.x; }
    bool onImage(int2 p) { return all(p >= int2(0)) && p.x < int(scene.width) && p.y < int(scene.height); }
    // The scene the previous frame traced: the anchor's on a view's first frame, which reuses its reservoirs
    Scene* previousScene() { return scene.sample == 0 ? scene.anchor : scene; }
    uint2 renderSize() { return uint2(scene.width, scene.height); }
    uint frame() { return scene.frame; }
    int4 pairing(int2 texel, uint t) {
        int8_t* delta = scene.pairing[t] + 2 * (texel.y * PAIRING_SIZES[t] + texel.x);
        return int4(delta[0], delta[1], 0, 0);
    }
    // A reservoir's layer 0 as the passes read it: seed, path, unbiased contribution weight, confidence
    uint4 reservoirPrevious(int2 q, uint layer) { return scene.previousHead[index(q)]; }
    FKDomain previousDomain(int2 q, uint seed) {
        return fkDomain(pixelDomain(previousScene(), scene.previousCamera, scene.previousCameraProjection,
            index(q), uint3(renderSize(), 1), seed));
    }
    // As adapter.cuh's fcptCenterDomain
    FKDomain centerDomain(int2 p, bool previous) {
        const uint3 size = uint3(renderSize(), 1);
        return fkDomain(previous
            ? pixelDomain(previousScene(), scene.previousCamera, scene.previousCameraProjection, index(p), size, 0, true)
            : pixelDomain(scene, scene.camera, scene.cameraProjection, index(p), size, 0, true));
    }
    uint restirNeighbours() { return scene.settings.neighbors; }
    Reservoir loadReservoir(uint4* heads, ReservoirTail* tails, uint* bounces, uint i) {
        const uint4 h = heads[i];
        const ReservoirTail t = tails[i];
        return Reservoir(h.x, h.y, asfloat(h.z), asfloat(h.w), t.f, t.jac, t.rc, t.dir, t.radiance, bounces[i]);
    }
    void storeReservoir(uint4* heads, ReservoirTail* tails, uint* bounces, uint i, Reservoir r) {
        heads[i] = uint4(r.seed, r.path, asuint(r.w), asuint(r.c));
        tails[i] = ReservoirTail(r.f, r.jac, r.rc, r.dir, r.radiance);
        bounces[i] = r.bounces;
    }
    Reservoir loadReservoirPrevious(int2 q) {
        return loadReservoir(scene.previousHead, scene.previous, scene.previousBounces, index(q));
    }
    Reservoir loadReservoirInitial(int2 p) {
        return loadReservoir(scene.initialHead, scene.initial, scene.initialBounces, index(p));
    }
    Reservoir loadReservoirTemporal(int2 p) {
        return loadReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, index(p));
    }
    bool storedDomainInitial(int2 p, uint seed, out FKDomain dom) {
        dom = {};
        if (!onImage(p)) return false;
        const Domain own = pixelDomain(scene, scene.camera, scene.cameraProjection, index(p), uint3(renderSize(), 1),
            seed);
        if (used(PASSED) && scene.threshold >= 0) {
            float4* told = scene.accumulation + scene.width * scene.height + index(p);
            if (told.w == 0) told.w = depthOf(scene, own);
        }
        // A custom camera's throughput of the pixel's own sample, by its own thread in the initial pass
        if (scene.lensed != nullptr && all(p == initialPixel)) scene.lensed[index(p)] = own.throughput;
        dom = fkDomain(own);
        return dom.hit.instance_index != NONE;
    }
    bool storedDomainTemporal(int2 p, uint seed, out FKDomain dom) { return storedDomainInitial(p, seed, dom); }
    // Within a view the camera and the scene stay, so every sample keeps its domain; a view's first frame reuses the
    // anchor's, whose scene it shifts into
    bool sceneUnchanged() { return scene.sample > 0; }
    bool previousScenes() { return true; }
    bool reservoirsKept() { return scene.previousHead != nullptr; } // None in a frame nobody reads them of
    Shift shiftPrevious(FKDomain dom, Reservoir r) {
        Selection sel = {};
        // Nothing to shift, or nothing seen there
        if (r.w <= 0.0f || dom.hit.instance_index == NONE) return Shift(float3(0, 0, 0), 0.0f);
        return walkDomain<true>(VkScene(previousScene()), dom, r, 0.0f, sel);
    }
    Shift walkCallable(FKDomain dom, Reservoir r, bool replay, float scale, inout Selection sel) {
        return replay ? walkDomain<true>(this, dom, r, scale, sel) : walkDomain<false>(this, dom, r, scale, sel);
    }
    float2 pixelOf(float3 position, bool previous) {
        return previous ? project(scene.previousCamera, scene.previousCameraProjection, position,
            uint3(renderSize(), 1)) : project(scene.camera, scene.cameraProjection, position, uint3(renderSize(), 1));
    }
    // The queue by the workgroup's counts in shared memory, FlexKernels' branch outside CUDA
    uint queueCountAdd(uint bin, uint jobs) {
        uint old;
        InterlockedAdd(scene.queue[3 + bin], jobs, old);
        return old;
    }
    uint queueCountLoad(uint bin) { return scene.queue[3 + bin]; }
    uint queueCursorAdd(uint bin, uint jobs) {
        uint old;
        InterlockedAdd(scene.queue[43 + bin], jobs, old);
        return old;
    }
    void queueJobStore(uint index, uint job) { scene.queue[QUEUE_HEADER + index] = job; }
    // The indirect dispatch's size, which launches over the whole queue leave unread
    void queueDispatchStore(uint x, uint y, uint z) {}
    uint queuedShifts(uint index) { return scene.queue[index]; }
    // Every pixel on the image is current, a miss keeping its confidence; the passes draw its domain from the seed
    bool currentDomain(int2 p, out FKDomain dom) {
        dom = {};
        dom.hit.instance_index = NONE;
        return onImage(p);
    }
    uint samples() { return scene.settings.paths; }
    uint restirDecorrelation() { return scene.settings.decorrelation; }
    // Without ReSTIR the scene holds one reservoir and the initial pass stores none
    void storeReservoirInitial(int2 p, Reservoir r, FKHit x1) {
        if (onImage(p) && scene.settings.restir != 0)
            storeReservoir(scene.initialHead, scene.initial, scene.initialBounces, index(p), r);
    }
    void storeReservoirTemporal(int2 p, Reservoir r, FKHit x1) {
        if (onImage(p)) storeReservoir(scene.temporalHead, scene.temporal, scene.temporalBounces, index(p), r);
    }
    void storeReservoirPrevious(int2 p, Reservoir r, FKHit x1) {
        if (onImage(p)) storeReservoir(scene.previousHead, scene.previous, scene.previousBounces, index(p), r);
    }
    // No layer stored beside the reservoir: its primary hit is drawn again from the sample's seed
    void storePreviousLayer(int2 p, uint layer, uint4 value) {}
    uint4 duplication(int2 q) { return uint4(asuint(scene.duplication[index(q)]), 0, 0, 0); }
    void storeDuplication(int2 p, uint4 value) { if (onImage(p)) scene.duplication[index(p)] = asfloat(value.x); }
    uint4 shiftData(int2 p, uint layer) {
        const Shift shift = scene.shifts[3 * index(p) + layer];
        return uint4(asuint(shift.f), asuint(shift.jac));
    }
    void storeShiftData(int2 p, uint layer, uint4 value) {
        if (onImage(p)) scene.shifts[3 * index(p) + layer] = Shift(asfloat(value.xyz), asfloat(value.w));
    }
    // The temporal round's shifts in the spatial round's first two slots and its neighbours, a pixel index, -1 for
    // none, in the third: all three free until the spatial round's prepass rewrites them
    uint4 temporalShift(int2 p, uint layer) { return shiftData(p, layer); }
    void storeTemporalShift(int2 p, uint layer, uint4 value) { storeShiftData(p, layer, value); }
    void storeTemporalNeighbor(int2 p, int2 q) {
        if (onImage(p)) scene.shifts[3 * index(p) + 2].f.x = asfloat(q.x < 0 ? -1 : int(index(q)));
    }
    // Vulkan's temporal round queued, its passes in pipelines of their own
    bool temporalQueued() { return true; }
    int2 loadTemporalNeighbor(int2 p) {
        const int q = asint(scene.shifts[3 * index(p) + 2].f.x);
        return q < 0 ? int2(-1) : int2(q % int(scene.width), q / int(scene.width));
    }
    uint4 reservoirTemporal(int2 q, uint layer) { // Layer 1: its integrand and densities
        if (layer == 0) return scene.temporalHead[index(q)];
        return uint4(asuint(scene.temporal[index(q)].f), asuint(scene.temporal[index(q)].jac));
    }
    bool restirUsed() { return scene.settings.restir != 0; }
    // The world seen along a path whose camera ray hits nothing, at its share of the pixel's paths; none blind, nor on
    // a transparent film, which counts it as clear
    float3 missed(int2 p, FKDomain dom, float scale) {
        if (dom.spread < 0) return float3(0, 0, 0);
        if (used(FILM)) {
            clearSamples()[index(p)] += launchShare() / scene.settings.paths;
            return float3(0, 0, 0);
        }
        return environment(scene, normalize(dom.x1 - dom.x0), Ray(true, false, LOBE_NONE, 1, 0)) / scene.settings.paths;
    }
    // Emission a camera's ray meets, in its share of the pixel's sum, to the launched pixel's passes, through a custom
    // camera as the sum is
    void viewedLight(uint item, float3 light) {
        const uint i = index(initialPixel);
        const float3 through = scene.lensed != nullptr ? scene.lensed[i] : float3(1, 1, 1);
        scene.accumulation[scene.width * scene.height + i].xyz += light * through * launchShare();
    }
    // What light parts by past dispersive glass, a pixel's sum each, then a transparent film's clear samples
    float4* partings() { return scene.accumulation + (used(PASSED) ? 2 : 1) * scene.width * scene.height; }
    float* clearSamples() { return (float*)(partings() + (used(DISPERSION) ? scene.width * scene.height : 0)); }
    // Added to the pixel's sum: the initial pass's with its sample counted, the spatial pass's without; through a
    // custom camera times the throughput of the pixel's own sample, stored by its own thread in the initial pass
    void addTo(float4* sums, int2 p, float4 color) {
#ifdef BDPT_ENTRY // Atomically, as other pixels' light paths splat onto it meanwhile
        float* sum = (float*)(sums + index(p));
        for (uint k = 0; k < 4; ++k) atomicAddFloat(sum + k, color[k]);
#else
        const float3 through = scene.lensed != nullptr ? scene.lensed[index(p)] : float3(1, 1, 1);
        sums[index(p)] += float4(color.xyz * through * launchShare(), launchLater() ? 0 : color.w);
#endif
    }
    void addColor(int2 p, float4 color) { addTo(scene.accumulation, p, color); }
    // Light's parting in a sum of its own, with every fourth sample of the view, the first one with it, as adapter.cuh
    [ForceInline] override bool partsApart() { return used(DISPERSION); }
    override uint partingTurn(uint k) {
        const uint s = k - (scene.frame - scene.sample) * scene.settings.paths;
        return s % 4 == 0 ? s / 4 : NONE;
    }
    override void addParting(int2 p, float4 parting) { addTo(partings(), p, parting); }
    float4 sceneSphere() { return float4(scene.sphereCenter, scene.sphereRadius); }
#ifdef BDPT_ENTRY
    // A light path's vertex p connected to the camera (t = 1), as adapter.cuh's fcptSampleCamera
    CameraSample sampleCamera(float3 p, float2 u) {
        const Camera camera = scene.camera;
        float3 o = camera.origin;
        if (camera.lens.aperture > 0) {
            const float2 point = aperture(camera.lens, u);
            o = o + normalize(camera.x) * point.x + normalize(camera.y) * point.y;
        }
        const float3 d = p - o;
        const float distance = length(d);
        const float3 dir = d / distance;
        const float c = dot(dir, cameraForward(camera)), area = lensArea(camera.lens);
        CameraSample sample = {};
        sample.origin = o, sample.start = o, sample.raster = float2(-1, -1);
        if (!(c > 0) || !(distance > 0)) return sample;
        sample.start = o + dir * (camera.lens.near / c);
        sample.raster = rasterOf(camera, scene.cameraProjection, o, dir, c, renderSize());
        const float depth = distance * c;
        if (sample.raster.x < 0 || depth < camera.lens.near || depth > camera.lens.far) return sample;
        sample.importance = 1 / (imageArea(camera) * area * c * c * c * c);
        sample.pdf = distance * distance / (c * area);
        return sample;
    }
    // The camera's density of a camera ray from x0 along dir, as adapter.cuh's fcptCameraPdf
    CameraPdf cameraPdf(float3 x0, float3 dir) {
        const Camera camera = scene.camera;
        const float c = dot(dir, cameraForward(camera));
        CameraPdf pdf = {};
        pdf.origin = x0;
        if (!(c > 0)) return pdf;
        pdf.origin = x0 - dir * (camera.lens.near / c);
        if (rasterOf(camera, scene.cameraProjection, pdf.origin, dir, c, renderSize()).x >= 0)
            pdf.pdf_dir = 1 / (imageArea(camera) * c * c * c);
        return pdf;
    }
    // A light path's contribution to the pixel at raster, of the camera's 1 px box: added to its sum, uncounted
    void splatTo(float4* sums, float2 raster, float3 value) {
        const int2 p = int2(floor(raster));
        if (!onImage(p)) return;
        float* sum = (float*)(sums + index(p));
        for (uint k = 0; k < 3; ++k) atomicAddFloat(sum + k, value[k]);
    }
    void splat(float2 raster, float3 value) { splatTo(scene.accumulation, raster, value); }
    override void splatParting(float2 raster, float3 value) { splatTo(partings(), raster, value); }
    float3 sceneExtent() { return scene.boxExtent; }
    uint4 bdptLights() { return uint4(scene.starts[0], scene.starts[1], scene.starts[2], scene.starts[3]); }
    uint lightBounces() { return scene.lightBounces; }
    // An emitter by u over the CDF of their power, and a slot's share of it, as adapter.cuh's
    uint bdptPick(float u) {
        if (scene.pickCount == 0) return NONE;
        uint low = 0, high = scene.pickCount - 1;
        while (low < high) {
            const uint middle = (low + high) / 2;
            if (scene.pickCdf[middle] > u) high = middle;
            else low = middle + 1;
        }
        return scene.pickSlots[low];
    }
    float bdptShare(uint j) { return j == NONE ? 0 : scene.slotShares[j]; }
    uint lampLimit(uint index) { return (scene.materials[scene.count + 1 + index].opaque >> 15) - 1; }  // As adapter.cuh's
#endif
};

// Pixel coordinates a camera sees a position at
float2 project(Camera camera, Projection projection, float3 position, uint3 size) {
    const float3 d = position - camera.origin;
    if (PANORAMIC(projection) && projection.type == CUSTOM_CAMERA) return float2(-1, -1); // None to reproject
    if (PANORAMIC(projection)) {
        const float2 uv = unpanorama(projection, local(camera, d));
        return float2((uv.x - projection.shift[0]) * size.x, (1 - uv.y + projection.shift[1]) * size.y);
    }
    if (camera.lens.ortho != 0)
        return float2((1 + dot(d - camera.z, camera.x) / dot(camera.x, camera.x)) * 0.5f * size.x,
            (1 - dot(d - camera.z, camera.y) / dot(camera.y, camera.y)) * 0.5f * size.y);
    // d = (x * u + y * v + z) * s, det = dot(cross(x, y), z)
    // depth = dot(cross(x, y), d) = s * det, dot(cross(d, y), z) = u * s * det, dot(cross(x, d), z) = v * s * det
    // => u = dot(cross(d, y), z) / depth, v = dot(cross(x, d), z) / depth
    const float depth = dot(cross(camera.x, camera.y), d);
    return float2((1 + dot(cross(d, camera.y), camera.z) / depth) * 0.5f * size.x,
        (1 - dot(cross(camera.x, d), camera.z) / depth) * 0.5f * size.y);
}


// A texel of the bake the frame numbers, its top bit the pass: the albedo the program's surface takes there
// Tiles of 16 x 16 texels over a triangle's UVs: owned by one triangle in the first pass, padding baked
// texels in the second
void bake(uint3 p, Scene* scene) {
    const uint program = scene.frame & ~(1u << 31);
    const uint first = asuint(scene.ops[program - 1].value.x), width = asuint(scene.ops[program - 1].value.y);
    const uint height = asuint(scene.ops[program - 1].value.z);
    uint2* texels = (uint2*)(scene.texels + first);
    const Info info = {{0, 0, 0}, {0, 0, 0, 0}, 0, 0, {0, 0, 0, 0, 0, 0, 0, 0, 0}};
    if (asuint(scene.ops[program - 2].value.y) == 0) { // Over UV space, without tiles: each texel at its UV
        if (p.x >= width || p.y >= (height & 0xFFFFFF)) return;
        Point point = {};
        point.u = (p.x + 0.5f) / width; point.v = (p.y + 0.5f) / (height & 0xFFFFFF);
        const float3 c = shade<false>(scene, program, float3(0, 0, 1), float3x3(float3(0), float3(0), float3(0)), point,
            float3(0, 0, 1), false, Ray(false, false, LOBE_NONE, 0, 0), info).albedo;
        texels[p.y * width + p.x] = uint2(f32tof16(c.x) | f32tof16(c.y) << 16, f32tof16(c.z) | f32tof16(1.0f) << 16);
        return;
    }
    const uint4 tile = scene.bakeTexels[asuint(scene.ops[program - 2].value.x) + p.x / 16];
    const uint x = tile.y * 16 + p.x % 16, y = tile.z * 16 + p.y;
    if (x >= width || y >= height) return;
    if ((scene.frame >> 31) != 0) {
        const int u[] = {int(x) - 1, int(x) + 1, int(x), int(x)}, v[] = {int(y), int(y), int(y) - 1, int(y) + 1};
        for (int k = 0; k < 4 && texels[y * width + x].y >> 16 == 0; ++k) {
            if (u[k] < 0 || v[k] < 0 || u[k] >= int(width) || v[k] >= int(height)) continue;
            const uint2 texel = texels[v[k] * width + u[k]];
            if (texel.y >> 16 == 0x3C00) texels[y * width + x] = uint2(texel.x, texel.y & 0xFFFF | 0x38000000);
        }
        return;
    }
    const Hit unit = owned(scene, tile.x); // Its mesh's triangle, whose UVs it bakes over
    float2* uv = scene.uvs + 3 * unit.triangle;
    int64_t px[3], py[3];
    for (int k = 0; k < 3; ++k) {
        px[k] = int64_t(floor(uv[k].x * width * 512)); py[k] = int64_t(floor(uv[k].y * height * 512));
    }
    const int64_t area = (px[1] - px[0]) * (py[2] - py[0]) - (py[1] - py[0]) * (px[2] - px[0]);
    for (int k = 0; k < 3; ++k) {
        const int a = area > 0 ? k : (3 - k) % 3, b = area > 0 ? (k + 1) % 3 : (5 - k) % 3;
        const int64_t dx = px[b] - px[a], dy = py[b] - py[a];
        const int64_t w = dx * (int64_t(2 * y + 1) * 256 - py[a]) - dy * (int64_t(2 * x + 1) * 256 - px[a]);
        if (area == 0 || w < 0 || w == 0 && !(dy > 0 || dy == 0 && dx > 0)) return;
    }
    const float2 e = uv[1] - uv[0], f = uv[2] - uv[0], c = float2((x + 0.5f) / width, (y + 0.5f) / height) - uv[0];
    const float det = e.x * f.y - e.y * f.x;
    const Point point = at(scene, unit.instance, unit.triangle, (c.x * f.y - c.y * f.x) / det,
        (e.x * c.y - e.y * c.x) / det);
    const float3 albedo = shade<false>(scene, program, float3(0, 0, 1), float3x3(float3(0), float3(0), float3(0)),
        point, float3(0, 0, 1), false, Ray(false, false, LOBE_NONE, 0, 0), info).albedo;
    texels[y * width + x] =
        uint2(f32tof16(albedo.x) | f32tof16(albedo.y) << 16, f32tof16(albedo.z) | f32tof16(1.0f) << 16);
}

// Mean emission over the triangle's UVs and generated coordinates
// Its frame's bit 30 set, the world instead at each texel center of a band of rows of its grid, from the frame's row
// phi = 2 * PI * (x + 0.5) / environmentWidth, theta = PI * (y + 0.5) / environmentHeight
// direction = (-sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta))
// => u = 0.5 - atan2(direction.y, direction.x) / (2 * PI) = phi / (2 * PI), v = 1 - theta / PI, row 0 the zenith
void lights(uint3 p, Scene* scene) {
    if ((scene.frame >> 30 & 1) != 0) {
        const float phi = 2 * PI * (p.x + 0.5f) / scene.environmentWidth;
        const float theta = PI * ((scene.frame & 0xFFFFFF) + p.y + 0.5f) / scene.environmentHeight;
        const float3 c = environment(scene, float3(-sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta)),
            Ray(false, false, LOBE_NONE, 2, 0)); // At the depth and lobe its sky samples see it
        scene.bakeTexels[p.y * scene.environmentWidth + p.x] = asuint(float4(c, 0));
        return;
    }
    const uint triangle = p.x;
    const float emitted = scene.materials[triangle].emitted;
    const Hit light = owned(scene, triangle);
    if (!(emitted > 0) || scene.instances[light.instance].world == STRANDS) return; // Sampled by no light
    scene.materials[triangle].emitted = meanEmission(VkScene(scene), triangle, emitted);
}

// Denoiser input and guides of the pixel, and the motion of what it sees since the last denoised frame
void denoise(uint3 p, uint3 size, Scene* scene) {
    const uint index = p.y * size.x + p.x;
    const float4 sum = scene.accumulation[index];
    scene.mean[index] = float4(sum.xyz / sum.w, 1.0f);
    const Domain dom = pixelDomain(scene, scene.camera, scene.cameraProjection, index, size, index);
    const Camera last = scene.denoisedCamera;
    const uint seen = dom.hit.triangle == NONE ? NONE : key(scene, dom.hit);
    const float3 before = dom.hit.triangle == NONE ? last.origin + dom.x1 - dom.x0
        : hitPosition(scene, scene.previousVertices, dom.hit);
    const float2 then = project(last, scene.denoisedCameraProjection, before, size);
    scene.flow[index] = project(scene.camera, scene.cameraProjection, dom.hit.triangle == NONE ? dom.x1
        : hitPosition(scene, scene.vertices, dom.hit), size) - then;
    const int x = int(floor(then.x)), y = int(floor(then.y));
    const float3 back = cross(last.x, last.y);
    scene.trust[index] = float(dot(back, before - last.origin) * dot(back, last.z) > 0.0f && x >= 0 && y >= 0
        && x < int(size.x) && y < int(size.y) && scene.previousSeen[y * size.x + x] == seen);
    scene.seen[index] = seen;
}

// A pass's record: its raygen program's number, then its scene
struct Record { uint program; uint header[7]; Scene scene; };
struct Launch { // Of SMS's starting guesses those of its launch, from guess on, 0 for all; each launch along the same paths
    Record* record; uint width, height, depth;
#ifdef MAPPED_CASTERS
    uint guess, guesses;
#endif
};
[[vk::push_constant]] Launch launch;
// The share of a sample a launch gives, that of the starting guesses it runs of all; whether it is one past the first,
// which alone counts the sample
float launchShare() {
#ifdef MAPPED_CASTERS
    return launch.guesses != 0 ? float(launch.guesses) / launch.record.scene.settings.manifold : 1;
#else
    return 1;
#endif
}
bool launchLater() {
#ifdef MAPPED_CASTERS
    return launch.guess != 0;
#else
    return false;
#endif
}

// The launch's raygen program at its index; a group's threads in a row for launches one high, its workgroups in rows of
// ROW_GROUPS
// The temporal round's count and queue in a pipeline of their own: every invocation of a workgroup, for their barriers
void runQueue(uint3 thread, uint3 group, uint index) {
    Scene* scene = &launch.record.scene;
    if (launch.record.program == PASS_TEMPORAL_COUNT) restir_temporal_count(VkScene(scene), thread, index);
    else restir_temporal_prepass(VkScene(scene), thread, index);
}
// The temporal round's queued shifts and reuse in a third pipeline, as run takes the passes
void runTemporal(uint3 thread, uint3 group, uint index) {
    const uint3 size = uint3(launch.width, launch.height, launch.depth);
    const uint3 p = size.y == 1 && size.z == 1 ? uint3((group.y * ROW_GROUPS + group.x) * 64 + index, 0, 0) : thread;
    Scene* scene = &launch.record.scene;
    if (any(p >= size)) return;
    closureFirst = ((p.z * size.y + p.y) * size.x + p.x) * scene.closureCount;
    if (PART == PART_SHIFT) restir_temporal_shift(VkScene(scene), uint3(group.xy, 0), index);
    else restir_temporal(VkScene(scene), thread);
}
void run(uint3 thread, uint3 group, uint index) {
    const uint3 size = uint3(launch.width, launch.height, launch.depth);
    const uint3 p = size.y == 1 && size.z == 1 ? uint3((group.y * ROW_GROUPS + group.x) * 64 + index, 0, 0) : thread;
    Scene* scene = &launch.record.scene;
    // The spatial round's count and queue: every invocation of a workgroup, past the image too, which have no job,
    // for their barriers
    if (PART == PART_SPATIAL && launch.record.program == PASS_COUNT) return restir_count(VkScene(scene), thread, index);
    if (PART == PART_SPATIAL && launch.record.program == PASS_PREPASS)
        return restir_prepass(VkScene(scene), thread, index);
    // The duplication over a shared tile of each workgroup's neighbourhood: every invocation, for its barrier
    if (PART == PART_SPATIAL && launch.record.program == PASS_DUPLICATES)
        return restir_duplicates(VkScene(scene), thread, thread - group * uint3(8, 8, 1), index);
    if (any(p >= size)) return;
    closureFirst = ((p.z * size.y + p.y) * size.x + p.x) * scene.closureCount;
    if (PART == PART_INITIAL) initialPixel = int2(thread.xy), restir_initial(VkScene(scene), thread);
    else if (PART == PART_SPATIAL) {
        if (launch.record.program == PASS_SHIFT) restir_shift(VkScene(scene), uint3(group.xy, 0), index); // Jobs of the
        else restir_spatial(VkScene(scene), thread); // queue, 64 a bin
    } else switch (launch.record.program) {
        case PASS_BAKE: if (used(BAKED)) bake(p, scene); break; // Only for scenes that bake
        case PASS_LIGHTS: lights(p, scene); break;
        default: denoise(p, size, scene); break;
    }
}
}

// FlexKernels' blue-noise hooks: the tensor's rank pair at texel (x, y) of layer t, white without one, and its side
export public uint fkBlueNoise(uint x, uint y, uint t) {
    fcpt.Scene* scene = &fcpt.launch.record.scene;
    if (scene.noiseTexture != 0) {
        const uint2 pair = fcpt.noiseLayers.Load(int4(x, y, t, 0));
        return pair.x | pair.y << 16;
    }
    return scene.noise != nullptr ? scene.noise[(uint64_t(t) * scene.noiseSize + y) * scene.noiseSize + x]
        : 0xFFFFFFFFu;
}
// FlexKernels' closure hooks: closure k of a hit and its weight, from the slots its surface shaded them into, offset
// the first
export public Material fkClosureMaterial(uint offset, uint k) {
    return fcpt.launch.record.scene.closures[offset + k].material;
}
export public float fkClosureWeight(uint offset, uint k) { return fcpt.launch.record.scene.closures[offset + k].weight; }
// Whether some surface transmits and is rough, whose facets the kernels then bounce light between
export public bool fkRoughGlassUsed() { return fcpt.frosted(); }
export public bool fkThinUsed() { return fcpt.sheeted(); } // Whether some surface is a thin sheet
export public bool fkRoughDiffuseUsed() { return fcpt.matte(); } // Whether some surface's diffuse is rough
export public bool fkReliefUsed() { return fcpt.relieved(); } // Whether some surface's normal is a bump's
// Whether some surface has the lobe or layer, whose tables a scene without any then doesn't compile
export public bool fkSheenUsed() { return fcpt.sheened(); }
export public bool fkVelvetUsed() { return fcpt.velvety(); }
export public bool fkAnisotropyUsed() { return fcpt.brushed(); }
export public bool fkTranslucencyUsed() { return fcpt.lucent(); }
export public bool fkCoatUsed() { return fcpt.coated(); }
export public uint fkBlueNoiseSize() {
    const uint size = fcpt.launch.record.scene.noiseSize;
    return size != 0 ? size : 512;
}

// The walk through the scene hooks, of the walk's domain
[noinline] Shift walkDomain<let REPLAY: bool>(fcpt.VkScene scene, FKDomain dom, Reservoir r, float scale,
    inout Selection sel) {
    return walk(scene, dom, r, REPLAY, scale, sel);
}

#ifdef BDPT_ENTRY
// A bidirectional view's launch in a pipeline of its own, FlexKernels' bdpt over the pixels
namespace fcpt {
void runBdpt(uint3 thread) {
    const uint3 size = uint3(launch.width, launch.height, launch.depth);
    Scene* scene = &launch.record.scene;
    if (any(thread >= size)) return;
    closureFirst = ((thread.z * size.y + thread.y) * size.x + thread.x) * scene.closureCount;
    initialPixel = int2(thread.xy);
    bdpt(VkScene(scene), thread);
}
}
#endif

// The entry point
[shader("compute")] [numthreads(8, 8, 1)]
void main(uint3 thread : SV_DispatchThreadID, uint3 group : SV_GroupID, uint index : SV_GroupIndex) {
    fcpt.run(thread, group, index);
}
[shader("compute")] [numthreads(8, 8, 1)]
void queue(uint3 thread : SV_DispatchThreadID, uint3 group : SV_GroupID, uint index : SV_GroupIndex) {
    fcpt.runQueue(thread, group, index);
}
[shader("compute")] [numthreads(8, 8, 1)]
void temporal(uint3 thread : SV_DispatchThreadID, uint3 group : SV_GroupID, uint index : SV_GroupIndex) {
    fcpt.runTemporal(thread, group, index);
}
#ifdef BDPT_ENTRY
[shader("compute")] [numthreads(8, 8, 1)]
void bidirectional(uint3 thread : SV_DispatchThreadID) { fcpt.runBdpt(thread); }
#endif
