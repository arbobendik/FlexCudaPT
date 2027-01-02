#pragma once
// renderer.slang includes this for Vulkan too, whose words for C++'s it defines, past what SLANG leaves out
#ifndef SLANG
#if !defined(__CUDACC_RTC__) && !defined(RENDERER_HOST_TYPES) // NVRTC and CPU unit tests provide their own
#include <vector_types.h>
#endif
#define STEP_CODES enum
using Word = unsigned long long;
using Texel = float4;
#endif

// Thin lens: aperture radius, depth of its focus plane, polygon sides (0 for a disk), rotation and anamorphic ratio.
struct Lens { float aperture, focus, blades, rotation, ratio, ortho, near, far; }; // Orthographic: rays along
// z's normal; rays start at the near plane's depth and end at the far one's
// Perspective: the pinhole ray through NDC (u, v) leaves origin along x * u + y * v + z.
struct Camera { float3 origin, x, y, z; Lens lens; };
// A panorama: its number, 0 for none, its parameters (the range of directions over u and v, or a fisheye's) and the
// shift of its window
struct Projection { unsigned type; float range[8], shift[2]; };
// A custom camera's type: its program's first step in range[0], run per sample
constexpr unsigned CUSTOM_CAMERA = 8;
// Step of a program on a stack of values: pushes its value, the UV or the normal, replaces a UV with the color or alpha
// there of the width * height linear texels from texel on or a color with the normal it encodes in tangent space, or
// combines the two or three topmost. It also pushes the generated point or replaces a point with the noise there, or a
// point in [0, 1] over a grid's box with the grid's value there.
// An animated value passes as it is, left to the program by frame rather than baked.
STEP_CODES { END, PUSH, UV, NORMAL, IMAGE, ALPHA, NORMAL_MAP, ADD, SUBTRACT, MULTIPLY, DOT_PRODUCT, MAXIMUM, LOGARITHM,
    MULTIPLY_ADD, IMAGE_LINEAR, ALPHA_LINEAR, DIVIDE, SNAP, GENERATED, NOISE, IMAGE_CUBIC, ALPHA_CUBIC,
    POWER, EXPONENT, MINIMUM, LESS_THAN, FLOOR, MODULO, SINE, COSINE, TANGENT, ARCSINE, ARCCOSINE, ARCTANGENT, ARCTAN2,
    SINH, COSH, TANH, CROSS_PRODUCT, RGB_TO_HSV, HSV_TO_RGB, RGB_TO_HSL, HSL_TO_RGB,
    ROTATE, EQUIRECTANGULAR, MIRROR_BALL, POSITION, INCOMING, BACKFACING, DIELECTRIC,
    LIGHT_PATH, WHITE_NOISE, VORONOI, MAGIC, BRICK, OBJECT, VERTEX_COLOR, VERTEX_ALPHA,
    OBJECT_INFO, CAMERA_POINT, WINDOW, TRANSFORM, BOX, SHIFT, SHIFTED, BUMP, MIXED_METAL, LOAD, ANIMATED, BAKED,
    SPECULAR,
    TRANSLUCENT, SHEEN, INSTANCER, ANISOTROPIC, MEDIUM, CURVES, HAIR_INFO, HAIR, PHASE, WORLD, GRID, VELVET, SKY,
    TOON, SELECT, PANORAMA, DISPERSION, WORLD_PATH, TRIANGLE, NOISE_EXTRA, COAT, LOOP, CARRIED, NEXT, GUIDED,
    DLSS_GUIDED, FOOTPRINT, LAMP, CLOSURES, IES, CAMERA_MEDIUM, MANIFOLD, DENSE, ROUGH_GLASS, METAL, RAY_LENGTH,
    FILM, PASSED, ROUGH_DIFFUSE, VEILED, SUBSURFACE, OCCLUSION, THIN, FOG_SKY,
    UNSEEN, RELIEF, SHADOWLESS, DEEP, MAPPED_CASTER, SUNWARD, LAMP_POINT, LAYERED, NOISE3 };
// MEDIUM, CURVES, WORLD, SKY and PANORAMA no program takes: a scene's varying media, strands, world volume, world
// sampled by its luminance and panoramic camera; PHASE marks a volume's Henyey-Greenstein asymmetry, VELVET a sheen
// of the Sheen BSDF's Ashikhmin distribution, TOON a toon lobe; SELECT, per channel, the second value where the first
// is not 0, else the third; DISPERSION a transmission's IOR spread by wavelength; WORLD_PATH, which no program takes,
// a world that reads Light Path; TRIANGLE of the hit's triangle its face normal, parameters or edges; NOISE_EXTRA
// periodic gradient, simplex or sparse convolution noise;
// COAT a coat's weight, roughness and IOR, its tint and normal following; GUIDED, which no program takes, a denoiser
// reading the guides (adapter.cuh's guide), its guides bound in alone where its view is denoised (a request switching
// it recompiles); DLSS_GUIDED, which no program takes either, DLSS reading its own guides too; FOOTPRINT the width of
// OSL's derivatives at the hit, as Cycles' ray differentials; LAMP, which no program takes, a scene with lamps;
// CLOSURES, one per closure at the start of a material's program whose Mix and Add Shaders keep several, which shading
// passes: its closure's surface program, its weight program and the closures' count; IES an IES profile's intensity
// along a vector, its counts, wrap flags, angles and intensities floats from texel on; CAMERA_MEDIUM, which no program
// takes, a scene with a volume or a world volume the camera may start in; DENSE a material's density, of a volume or
// subsurface scattering, without which a scene compiles no medium; ROUGH_GLASS a share transmitted by a rough
// surface, without which none meets its facets again, as what a cutout passes is smooth; METAL a material's metal,
// without which a program compiled for a scene knows it as 0; MIXED_METAL, beside METAL, one of a mix that is whole or
// may be, without which the kernels weigh every mix's by the facet drawn; VEILED, which no program takes, a scene of
// objects hidden from kinds of rays; UNSEEN, which none takes either, one of lamps and something hidden from the camera,
// read on CUDA alone; DEEP, which none takes, a scene whose programs need
// more memory than its module's interpreter has; RELIEF, which none takes either, one of
// bumps, normal maps or displacements; SHADOWLESS, which none takes either, one of a surface that shadow rays pass otherwise
// than paths, or of a lamp casting none; RAY_LENGTH Light Path's length or a depth, for which the
// walk tells a path's straight passes from its bounces;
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
// FOG_SKY, which no program takes, a scene of fog whose scattering vertices sample a mapped sky, as shadow rays may reach
// it from there or pass what stops a path's rays; without it its phase rays alone meet that sky
// MAPPED_CASTER, which no program takes, a scene with a caster of caustics whose normal is mapped or bumped, for whose
// derivatives a program of its own compiles
// LAMP_POINT, which no program takes, a scene with a lamp that reads its light's point, which a scene's own programs on
// CUDA hand on for it alone; renderer.slang always does
// SUNWARD, which no program takes, a scene with glass of a bent normal whose caustics are asked for but left to paths,
// under a mapped sky: fog's paths aim at its sun through that glass; its texel the glass's IOR, as a float's bits
// LAYERED what a surface's own coat and sheen pass of its emission toward the incoming direction, by FlexKernels
// NOISE3 three 3D fBm (type 0) values returned in one float3, sharing lattice corner hashes per octave where cells match
#ifndef SLANG
struct Op { unsigned code; union { float3 value; struct { unsigned texel, width, height; }; }; };
#endif
// A step's code in its low byte; with IMMEDIATE an operation's second operand is its value, with LEFT its first
constexpr unsigned CODE = 255, CLEAR_CLOSURE = 1u << 8, IMMEDIATE = 1u << 31, LEFT = 1u << 30;
// With FROM an operand, the first with FIRST, is read from the slot in bits 8 on; with KEEP the result is kept in the
// slot in bits 13 on; with LAST it ends the normal of a caster whose normal is mapped
constexpr unsigned FROM = 1u << 29, FIRST = 1u << 28, KEEP = 1u << 27, LAST = 1u << 26;
#ifndef SLANG
// Raygen programs of a frame's passes, numbered as renderer.slang's main runs them: each round's count, queue and
// queued shifts before its reuse pass, the temporal round's, then the spatial round's
constexpr const char* PROGRAMS[] = {"__raygen__initial", "__raygen__temporal_count", "__raygen__temporal_prepass",
    "__raygen__temporal_shift", "__raygen__temporal", "__raygen__count", "__raygen__prepass", "__raygen__shift",
    "__raygen__spatial", "__raygen__duplicates", "__raygen__bake", "__raygen__lights", "__raygen__denoise"};
// Their indices, which the passes are picked by: here and as renderer.slang's PASS_ constants
enum Pass : unsigned { PASS_INITIAL, PASS_TEMPORAL_COUNT, PASS_TEMPORAL_PREPASS, PASS_TEMPORAL_SHIFT, PASS_TEMPORAL,
    PASS_COUNT, PASS_PREPASS, PASS_SHIFT, PASS_SPATIAL, PASS_DUPLICATES, PASS_BAKE, PASS_LIGHTS, PASS_DENOISE };
static_assert(sizeof(PROGRAMS) / sizeof(*PROGRAMS) == PASS_DENOISE + 1, "a pass named per program");
// The shift queue: dispatch size, jobs per bin and jobs written per bin of 40 bins, then the jobs
constexpr unsigned QUEUE_HEADER = 3 + 2 * 40;
// Path regeneration's samples per launch at most: a walk whose path ends takes the next of their paths
constexpr unsigned REGENERATED = 4;
// Launch parameters, bound at compile time: per step code whether the scene's programs take it
// noise: the blue-noise tensor's side, launched, not bound
// A launch of a program with a caster's mapped normal, a tile's: its corner, the view's size, 0 of a launch over all
struct Params {
    unsigned long long ops[2]; unsigned noise, restir;
#if !defined(__CUDACC__) && !defined(__CUDACC_RTC__) || defined(MAPPED_CASTERS)
    unsigned left, top, width, height, guess, guesses; // Of a view, a tile, and of SMS's starting guesses those of its
#endif // launch, 0 for all
};
// What a material's program leaves on the stack, from the bottom
#if defined(NATIVE) && defined(NATIVE_OPS0)
constexpr unsigned long long NATIVE_OPS[2] = {NATIVE_OPS0, NATIVE_OPS1};
#define HAS_OP(code) (NATIVE_OPS[(code) >> 6] >> ((code) & 63) & 1)
template <bool, typename T, typename E> struct OptField { using type = T; };
template <typename T, typename E> struct OptField<false, T, E> { using type = E; };
template <int Tag, typename T, int Num = 0, int Den = 1> struct ConstV {
    constexpr ConstV() = default; __device__ constexpr ConstV(T) {} __device__ ConstV& operator=(T) { return *this; }
    template <int A, int B, int C> __device__ constexpr ConstV(ConstV<A, T, B, C>) { static_assert(Num * C == B * Den); }
    __device__ constexpr operator T() const { return T(Num) / Den; }
};
template <int Tag, int X, int Y = X, int Z = X, int Den = 1> struct ConstF3 {
    static constexpr float x = float(X) / Den, y = float(Y) / Den, z = float(Z) / Den;
    constexpr ConstF3() = default; __device__ constexpr ConstF3(float3) {}
    __device__ constexpr ConstF3(float, float, float) {}
    template <int T, int A, int B, int C, int D> __device__ constexpr ConstF3(ConstF3<T, A, B, C, D>) {}
    // Not constexpr: NVCC would keep the constant float3 in memory, read at run time, its 0 never folded
    __device__ operator float3() const { float3 v; v.x = x, v.y = y, v.z = z; return v; }
    __device__ ConstF3& operator=(float3) { return *this; }
#define C3OP(op) __device__ friend float3 operator op(ConstF3, float3 b) { return {x op b.x, y op b.y, z op b.z}; } \
    __device__ friend float3 operator op(float3 a, ConstF3) { return {a.x op x, a.y op y, a.z op z}; }
    C3OP(+) C3OP(-) C3OP(*) C3OP(/)
#undef C3OP
};
#define OPT_V(op, T, t, ...) [[no_unique_address]] typename OptField<HAS_OP(op), T, ConstV<t, T, __VA_ARGS__>>::type
#define OPT_EITHER(a, b, T, t, ...) [[no_unique_address]] \
    typename OptField<HAS_OP(a) || HAS_OP(b), T, ConstV<t, T, __VA_ARGS__>>::type
#define OPT_F3(op, t, ...) [[no_unique_address]] typename OptField<HAS_OP(op), float3, ConstF3<t, __VA_ARGS__>>::type
#define ONE_F3(t) [[no_unique_address]] ConstF3<t, 1>
#define FALSE_B(t) [[no_unique_address]] ConstV<t, bool, 0>
#else
#define OPT_V(op, T, t, ...) T
#define OPT_EITHER(a, b, T, t, ...) T
#define OPT_F3(op, t, ...) float3
#define ONE_F3(t) float3
#define FALSE_B(t) bool
#endif
struct Surface {
    float3 normal, albedo; OPT_V(METAL, float, 36, 0) metallic; float roughness; float3 emissive;
    float transparency, ior;
    OPT_F3(SPECULAR, 1, 1) tint; OPT_V(SPECULAR, float, 2, 1) level; float coverage; float3 absorption; float density;
    float3 scatter; OPT_F3(TRANSLUCENT, 3, 0) translucent; OPT_F3(SHEEN, 4, 0) sheen;
    OPT_V(SHEEN, float, 5, 1, 2) sheen_roughness; OPT_V(ANISOTROPIC, float, 6, 0) anisotropy;
    OPT_V(ANISOTROPIC, float, 7, 0) anisotropic_rotation; OPT_F3(ANISOTROPIC, 8, 0) tangent;
    OPT_F3(MEDIUM, 9, 0) glow; OPT_F3(HAIR, 10, 0) hair; OPT_V(PHASE, float, 11, 0) phase;
    OPT_V(VELVET, float, 12, 0) velvet; OPT_F3(TOON, 13, 0) toon;
    OPT_EITHER(DISPERSION, THIN, float, 14, 0) dispersion;
    OPT_F3(COAT, 15, 0, 3, 150, 100) coat; OPT_F3(COAT, 16, 1) coat_tint; OPT_F3(COAT, 17, 0) coat_normal;
    OPT_V(ROUGH_DIFFUSE, float, 38, 0) diffuse_roughness;
};
// FlexLight's Material, which the shared BSDF takes of a surface; the specular tint and level factor FlexKernels' BSDF
// will read, the color of Blender's Translucent BSDF, the color and roughness of its sheen, and its anisotropy, the
// anisotropy's rotation and the hit's tangent, which change nothing by default; whether the sheen is velvet; its toon;
// its dispersion, k = Scale / Abbe, none at 0; and its coat's weight, none at 0, roughness, IOR, tint and normal, the
// shading normal at 0
struct BSDFMaterial {
    float3 albedo, emissive; float roughness; OPT_V(METAL, float, 37, 0) metallic; float transmission, ior;
    ONE_F3(18) absorption;
    OPT_F3(SPECULAR, 19, 1) specular_tint{1, 1, 1}; OPT_V(SPECULAR, float, 20, 1) specular_level = 1;
    OPT_F3(TRANSLUCENT, 21, 0) translucent{0, 0, 0}; OPT_F3(SHEEN, 22, 0) sheen{0, 0, 0};
    OPT_V(SHEEN, float, 23, 1, 2) sheen_roughness = 0.5f; OPT_V(ANISOTROPIC, float, 24, 0) anisotropy = 0;
    OPT_V(ANISOTROPIC, float, 25, 0) anisotropic_rotation = 0; OPT_F3(ANISOTROPIC, 26, 0) tangent{0, 0, 0};
    OPT_V(VELVET, float, 27, 0) velvet = 0; OPT_F3(TOON, 28, 0) toon{0, 0, 0};
    OPT_EITHER(DISPERSION, THIN, float, 29, 0) dispersion = 0; OPT_V(COAT, float, 30, 0) coat = 0;
    OPT_V(COAT, float, 31, 3, 100) coat_roughness = 0.03f; OPT_V(COAT, float, 32, 3, 2) coat_ior = 1.5f;
    OPT_F3(COAT, 33, 1) coat_tint{1, 1, 1}; OPT_F3(COAT, 34, 0) coat_normal{0, 0, 0};
    OPT_V(ROUGH_DIFFUSE, float, 39, 0) diffuse_roughness = 0;
};
// A closure of a hit as the walk weighs it: its material and its weight there
struct ClosureSlot { BSDFMaterial material; float weight; };
#endif
// Initial light power hint, refined over each triangle by the lights pass; hidden surfaces (bit 0) let camera rays
// through, the triangle's instance in the bits above: 2^31 of them, 8 times what one OptiX acceleration structure takes.
// Opaque ones block shadow rays whatever the point; bit 1 marks a surface they pass whole, its instance outside their
// mask, bit 2 a light whose shadow rays pass all. Light sampling shades the program of its emission alone.
// Bit 6 marks casters, bit 7 surfaces passing no light whatever the point, bit 8 casters whose normal is mapped, bit 9
// ones whose program reads Is Shadow Ray
constexpr unsigned SHADOWS = 1, MANIFOLD_CASTER = 64, SOLID = 128, MAPPED = 256, BENT = 32768; // Visibility bit of shadow rays, marks
constexpr unsigned BLOCKERS = 4; // Visibility bit of instances whose every triangle blocks shadow rays
// Bits 10 to 13 of opaque mark an object hidden from diffuse, glossy, transmitted and volume scattered rays, whose
// visibility bits, from KINDS on in that order, its instance lacks, having VEILS; bit 14 one of an open mesh,
// which no ray starts within but in its volume; bits 16 and 17 split volume copies clearing VEILS or keeping VEILS alone;
// bit 18 marks a volume-only face (no surface shader), kept even when standing() clears slot-1 bit 16.
constexpr unsigned VEIL = 1024, KINDS = 8, VEILS = 128, OPENED = 16384, UNVEILED = 65536, VEIL_ONLY = 131072,
    VOLUME_ONLY = 262144, DEPTH_CLEAR = 524288;
// Visibility bit of shadow-visible non-blockers in scenes without VEILED or SHADOWLESS (reuses KINDS bit 3)
constexpr unsigned PASSERS = KINDS;
struct Material { float emitted; unsigned program, hidden, opaque, emission; };
// Of the object a triangle is of, as Cycles' object info node tells: its location, color, pass index and its random
// number, then its axes, which with its location transform it into the world
struct Info { float location[3], color[4], index, random, axes[9]; unsigned attributes; };
// Light BVH node (Conty Estevez and Kulla 2018, as in pbrt-v4) over two sided, diffuse emitting triangles: bounds of
// their points, their power and the cone of their normals around w. A leaf holds triangle child of the instance, an
// interior node is followed by its first child, child is its second. A lamp's leaf, 2, 3, 4 or 5 of a sphere,
// rectangle, ellipse or soft sphere's disk, holds its slot as child and its FK light number as instance. Padded to 64
// bytes, so that a node spans two of the GPU's 32-byte sectors, not up to three.
#ifndef SLANG
struct LightNode { float3 low, high, w; float phi, cos_theta_o; unsigned child, instance; unsigned char leaf;
    unsigned padding[2]; };
#endif
// Per instance of a mesh: its first triangle and count, whether its mesh is in world space, its transform's rows, the
// adjugate turning its normals, its object's info and its first triangle in the scene's order
// Of an instance filling a volume: its mesh's texture space (location and size), by which a point inside has its
// generated point, and the largest extinction its volume reaches, 0 unless it varies from point to point
constexpr unsigned STRANDS = 2; // An instance's world flag of strands, in its object's space
constexpr unsigned LAMPS = 3, LAMPED = 2; // The lamps' instance's world flag, a box each, and their visibility bit
#if !defined(SLANG) && !defined(__CUDACC__) && !defined(__CUDACC_RTC__)
// Instance visibility mask for BVH placement; PASSERS reuses KINDS bit 3 when VEILED and SHADOWLESS are off
inline unsigned instanceVisibilityMask(unsigned world, unsigned opaque, bool passed, bool blocker, bool keepKinds) {
    unsigned mask = world == LAMPS ? LAMPED : opaque & VEIL_ONLY ? VEILS
        : opaque & 2 ? 255 & ~SHADOWS & ~LAMPED : 255 & ~LAMPED; // Hidden from shadows; the lamps apart
    const unsigned kinds = opaque / VEIL % 16; // And from the kinds of rays it is hidden from
    if (!(opaque & VEIL_ONLY))
        mask &= ~(kinds ? kinds * KINDS : passed ? 0 : VEILS) & ~(opaque & UNVEILED ? VEILS : 0);
    if (!blocker) mask &= ~BLOCKERS;
    if (!keepKinds && (!(mask & SHADOWS) || blocker)) mask &= ~PASSERS;
    return mask;
}
#endif
// cells: the first of its majorant cells in the scene's, NONE for none (a volume constant or none); parent: the key
// of the innermost volume of its kind (alone or not) holding its box's center, which leaving it enters, NONE for none
// Past what is piped, key, size and lit: size bounds the sum of |x|, |y| and |z|, its transform's terms each, at any
// of its points, negative where its every triangle is SOLID, 0 past SIZES (loader.h's sized()); lit is the first
// shadow-visible ancestor in the parent chain, NONE for none
struct Instance { unsigned first, count, world; float matrix[12], adjugate[9]; Info info; float texspace[6], majorant;
    unsigned cells, parent, key; float size; unsigned lit; };
constexpr float SIZES = 64; // Rays start by an instance's size up to it, 3e-5 off at most, else by each triangle's
// Point of a triangle of an instance at its barycentrics, triangle NONE for no point
constexpr unsigned NONE = ~0u;
struct Hit { unsigned triangle, instance; float2 uv; };
#ifndef SLANG
// ReSTIR sample of a pixel: the path its seed draws, described by path, and how to reconnect to it
struct Reservoir {
    unsigned seed, path;
    // Unbiased contribution weight and confidence
    float w, c;
    // Integrand of the sample in the owning pixel
    float3 f;
    // Source densities p(x_k-1 -> x_k) G(x_k-1 -> x_k) p(x_k -> x_k+1) of the reconnection
    float jac;
    // Reconnection vertex
    Hit rc;
    // Direction leaving the reconnection vertex and the radiance arriving along it
    float3 dir, radiance;
    // Bounces of each kind of the path past the reconnection vertex, as fcptBounceLimits() packs them
    unsigned bounces;
};
// The 56-byte tail of a reservoir stored apart from its 16-byte header (seed, path, w, c) and its bounces, which would
// pad it to 64
struct ReservoirTail { float3 f; float jac; Hit rc; float3 dir, radiance; };
static_assert(sizeof(ReservoirTail) == 56, "a tail of no padding");
// A stored reservoir's bytes: its header, tail and bounces
constexpr unsigned long long RESERVOIR_BYTES = sizeof(uint4) + sizeof(ReservoirTail) + sizeof(unsigned);
// FlexKernels' Shift, which the device alone defines: the integrand of a sample shifted into another pixel times the
// Jacobian determinant of the shift, and the latter
struct Shift;
constexpr unsigned SHIFT_BYTES = 16;
#endif
// Of the scene: whether ReSTIR reuses paths, whether it lowers temporal reuse where samples repeat, which biases it, the
// spatial neighbors it reuses from, the bounces of a path after the camera's hit and the paths per pixel and sample,
// its denoising (1 once, 2 every result, 3 by DLSS), the side of its blue-noise tensor; its Cycles light paths, as
// Blender holds them: the diffuse, glossy, transmission, volume and transparent bounces; and a triangle of the volume
// the camera is in, or none
struct Settings {
    unsigned restir, decorrelation, neighbors, bounces, paths, denoise, noise, diffuse, glossy, transmission, volume,
        transparent, medium, alone, manifold;  // alone: the volume alone the camera is in; manifold: SMS guesses, or 0
};
// Reuse texture sizes, different per neighbor to avoid repeating patterns (Sec. 3.2)
constexpr int PAIRING_SIZES[] = {254, 230, 210};
// Per triangle of the meshes, in their own space: three vertices, normals, generated points, points in their object,
// UVs, colors and tangents, and its material's pass index. Per instance its entry, then the instancer attributes its
// info names the first of, and their count. Per triangle of
// the instances in the scene's order one material; the world's material last.
// The light BVH from its root and per triangle the trail to its leaf, from the first bit: whether it takes the second
// child.
// Per pixel: the reservoir the last frame ended with and the share of its neighborhood holding the same sample, this
// frame's initial and temporal reservoir and the shifts of the latter to the pixel's partner in each reuse texture.
// The frame's number seeds it.
// Denoised, per pixel: the mean radiance, the motion of what the pixel sees since the frame last denoised, through its
// camera and vertices, how far the motion is trusted, and the triangle the pixel sees now and saw then.
// Of the scene the reservoirs a view's first frame reuses were traced in: its BVH, vertices, normals, light BVH and
// trails.
struct Scene {
    float4* accumulation; Word handle; float3 *vertices, *normals, *generated, *objects; float2* uvs;
    float4 *colors, *tangents; Instance* instances; float4* attributes; float* passes;
    unsigned box; // The instance of the world's box, NONE without
    Material* materials; LightNode* lights; Word* trails; Op* ops; Texel* texels; unsigned count; Camera camera;
    ReservoirTail *previous, *initial, *temporal; uint4 *previousHead, *initialHead, *temporalHead;
    unsigned *previousBounces, *initialBounces, *temporalBounces;
    float* duplication; Shift* shifts; char2* pairing[3];
    unsigned frame, sample; Camera previousCamera; Settings settings; // Random numbers, run on over frames; samples
    float4* mean; float2* flow; float* trust; unsigned *seen, *previousSeen; float3* previousVertices;
    Camera denoisedCamera;
    Word anchorHandle; float3 *anchorVertices, *anchorNormals; LightNode* anchorLights;
    Word* anchorTrails;
    Texel* bakeTexels; // Of the texels only bakes read, images and tiles: in the bake pass alone, then freed
    Word* images; // Of each image the materials read, its texture by its index
    float4* points; unsigned* segments; // Strands: their points and radius, per segment its first point and strand,
    float4* strands; // per strand its first point, point count and random number, its root's UV and color
    float4* hairs; // Per level of a hair table: R's width and coat, offset, its rows' image; its slices, rows, columns
    // and absorptions; its lobes' weights
    unsigned environmentWidth, environmentHeight; // The grid the world bakes over, none where the same every way
    float2* environmentCdf; unsigned cdfWidth, cdfHeight; // Its luminance CDF, its marginal in the last column
    float* cells; // The varying volumes' majorant cells, each volume's box's corners, its cells' count per
        // axis, then its cells, x fastest
    float4* lamps; unsigned lampCount; // Per point, spot or area light, whose material follows the world's, its center
    // and radius, a flat one's below 0 how far off its face rays meet it, FK's shape rows, the second's w its power,
    // and the axis it shines along and its cone's cosine
    unsigned lampsSeen; // How many of them the camera sees: none, and camera rays look for no lamp
    unsigned* queue; // The shift queue
    Scene* anchor; // The anchor's scene, in its record
    unsigned width, height; // The image's size, which shift passes launched over their queue need
    Projection cameraProjection, previousCameraProjection, denoisedCameraProjection;
    Word* bakeTextures; // Each bake's texture, filtered by the hardware, which its readers take
    // OptiX's alone, empty on Vulkan: calls, the denoisers' guides from albedo to guiding, items and regenerated
    unsigned* calls; // Per program, shade()'s calls at the hot call sites, which choose the native ones; null once they did
    float3* lensed; // Of a custom camera, per pixel its sample's throughput; none for other cameras
    unsigned* noise; unsigned noiseSize; // The blue-noise tensor, of noiseSize^2 x 32 rank pairs by layer and row,
    float threshold; // In its padding, the alpha from which on a surface tells its depth, below 0 where a pass tells none
    Word noiseTexture; // while built; then as a layered texture of 32 layers
    float4 *albedo, *normal; // Denoised, per pixel: the guides, means of its paths' diffuse albedo (w their count) and
    float4* specular; float* depth; // normal; DLSS's too: specular albedo, roughness in the normal's w, linear depth
    float2* specularFlow; // and the first reflection's motion
    float4 *deferred, *mirrors; // The paths' feature throughput, DLSS's their first hits' (adapter.cuh's guide)
    float2 jitter, previousJitter; // A DLSS frame's offset from its pixels' centers, its samples', and the last frame's
    unsigned guiding; // Whether a pass sums the guides: the initial pass's, where denoised
    ClosureSlot* closures; unsigned closureCount; // Per launched thread its hit's closures as shaded, of at most
    // closureCount a material
    unsigned items; float4* regenerated; // Path regeneration's items, none where a launch regenerates none, and colour
    // per item, a launch's sample times the pixels plus the pixel: in closureCount's padding and the record's, so that
    // the records keep their size and every field its place
#if !defined(VK_VERSION_1_0) && !defined(SLANG)
    // Wavefront path regeneration (OptiX): each path's state where its walk suspended and the key it suspended with,
    // WAVE_ENDED once it ended; the order a resuming launch takes them in, the vertex its walks suspend at (WAVE_ENDED:
    // none), whether it resumes, and the keys' count (material slots, then a miss bucket)
    unsigned char* waveState; unsigned* waveKeys; unsigned* wavePerm; unsigned waveStop, waveResume, waveKeyCount;
    unsigned apart; // The place of the direct callable whose record holds this scene (__direct_callable__apart)
    unsigned char* waveRestir; // ReSTIR's part of a wave path's state, stored apart where ReSTIR is on
    float4 *regenAlbedo, *regenNormal; // Path regeneration's per-batch guide sums, folded into albedo and normal
#endif
    float3 sphereCenter; float sphereRadius; // The sphere about the scene's triangles and strands (FlexKernels'
    // sceneSphere): last, so that no field moves
    float3 sunAim; float sunWidth, sunShare, sunIor; // The mapped sky's sun: toward it, the squared half-width of the lobe
    // paths aim into, the share of them that do, 0 for none; and the IOR of the glass they aim through (fcptAim)
#if !defined(SLANG) || defined(BDPT_ENTRY) // There the bidirectional entry's alone
    unsigned starts[4]; // And where they start (FlexKernels' bdptLights): the sun's lamp, NONE for none, and the
    // shares of light paths starting from the sky and from the sun, by the power each sends into the box, then
    // whether the scene has volumes (bit 0) and, past it, the light paths per sample asked; the rest from the light
    // tree: its emitters' CDF by power, each one's slot, their count, and per light slot its chance
    float* pickCdf; unsigned* pickSlots; unsigned pickCount;
#ifndef SLANG
    float turn; // In pickCount's padding, so that no field moves, OptiX's alone: the share a turn of light's parting
    // has of a whole one's four samples (fcptAddParting)
#endif
    float* slotShares;
    float3 boxExtent; // Half the extent of the box in that sphere, which its light paths from the world start on
    // (FlexKernels' sceneExtent)
    unsigned lightBounces; // And their bounces (FlexKernels' lightBounces)
#endif
};
#ifdef __CUDACC__
// Past the regenerated items' colours and partings, a word per pixel of a scene with dispersive glass: bit 0 whether its
// paths leave it parted too wide, then how many did, in PARTED_WIDE, of how many that met it, in PARTED
constexpr unsigned PARTED_WIDE = 2, PARTED = 1u << 17, PARTINGS_KEPT = 64; // Halved from so many on
static __device__ __forceinline__ unsigned* partingsKnown(const Scene& scene) {
    return (unsigned*)(scene.regenerated + 2 * REGENERATED * scene.width * scene.height);
}
#endif
#ifndef SLANG
// A wave path's state, the walk's WaveState exactly (checked where it is stored), and the key of a path that ended
// Of a scene with casters the paths' trails through them (its ManifoldTrail) lie behind all the states
constexpr unsigned WAVE_STATE_BYTES = 240, WAVE_RESTIR_BYTES = 128, WAVE_TRAIL_BYTES = 120, WAVE_ENDED = 0xFFFFFFFFu;
#endif
