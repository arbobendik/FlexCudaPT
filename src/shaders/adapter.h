// FlexKernels' ReSTIR walk (flexkernels/pathtracer.cuh) in place of its BSDFs alone: the types walk.slang leaves to it,
// laid out as walk.slang's, named apart from the renderer's own or of fields a native build folds to constants, and
// the hooks, which adapter.cuh defines past the renderer's functions they call
#define Matrix SlangMatrix
#include "slang-cuda-prelude.h"
#undef Matrix
#if defined(NATIVE) && defined(NATIVE_OPS0)
template <int T, class V, int N, int D> static __device__ V _slang_select(bool c, ConstV<T, V, N, D> a, V b) {
    return _slang_select(c, V(a), b);
}
template <int T, class V, int N, int D> static __device__ V _slang_select(bool c, V a, ConstV<T, V, N, D> b) {
    return _slang_select(c, a, V(b));
}
template <int T, int X, int Y, int Z, int D> static __device__ float3 _slang_select(bool c,
    ConstF3<T, X, Y, Z, D> a, float3 b) { return _slang_select(c, float3(a), b); }
template <int T, int X, int Y, int Z, int D> static __device__ float3 _slang_select(bool c, float3 a,
    ConstF3<T, X, Y, Z, D> b) { return _slang_select(c, a, float3(b)); }
template <int T, int X, int Y, int Z, int D> static __device__ bool3 operator!=(ConstF3<T, X, Y, Z, D> a, float3 b) {
    const float3 v = a;
    return make_bool3(v.x != b.x, v.y != b.y, v.z != b.z);
}
template <int T, int X, int Y, int Z, int D> static __device__ bool3 operator!=(float3 a, ConstF3<T, X, Y, Z, D> b) {
    const float3 v = b;
    return make_bool3(a.x != v.x, a.y != v.y, a.z != v.z);
}
template <int T, int X, int Y, int Z, int D> static __device__ bool3 operator==(ConstF3<T, X, Y, Z, D> a, float3 b) {
    const float3 v = a;
    return make_bool3(v.x == b.x, v.y == b.y, v.z == b.z);
}
template <int T, int X, int Y, int Z, int D> static __device__ bool3 operator==(float3 a, ConstF3<T, X, Y, Z, D> b) {
    const float3 v = b;
    return make_bool3(a.x == v.x, a.y == v.y, a.z == v.z);
}
#endif
struct FKHit { float2 uv; unsigned instance_index, triangle_index, is_point_light; float distance; };
struct FKRay { float3 origin, unit_direction; };
struct FKMedium { float3 scatter, extinction; float g; };
struct FKSurface {
    float3 smooth_n, geometry_n; float geometry_offset; BSDFMaterial material; FALSE_B(38) skip; unsigned random_state;
    float coverage; bool encloses; FKMedium volume; OPT_V(MEDIUM, unsigned, 39, -1) fills; OPT_F3(HAIR, 35, 0) hair;
    OPT_V(CLOSURES, unsigned, 36, 0) closure_offset; OPT_V(CLOSURES, unsigned, 37, 0) closure_count;
    bool alone;  // Of a volume alone, no surface around it: its faces change the ray's second slot alone
    OPT_F3(RELIEF, 40, 0) relief_n;  // The mesh's smooth normal where the shaded one is another, else 0; and where on the
    OPT_V(RELIEF, float, 41, 0) groove;  // bump's groove the view meets it, the walk's own
};
struct FKLight { float3 position; float is_area_light; float3 color; float intensity, variance; };
static __device__ FKHit fcptTraverseInstanceBVH(FKRay ray, bool consider_point_lights, float max_len, bool surface,
    FKHit left, bool viewed, unsigned kind, float gone);
static __device__ __noinline__ float3 fcptShadowTransmittanceIn(FKRay ray, float l, float3 extinction, uint2 filling,
    unsigned random_state, unsigned depth, unsigned lobe, bool surface, float length, float width, FKHit left,
    FKHit light);
static __device__ __noinline__ FKSurface fcptLightSurfaceAt(FKHit hit, float3 point, unsigned random_state, float3 dir,
    unsigned depth, float length);
static __device__ float3 fcptLightEmission(unsigned light, float2 uv, bool back);
static __device__ __noinline__ FKSurface fcptSurfaceAt(FKHit hit, float3 origin, unsigned random_state, float3 dir, float length);
static __device__ __noinline__ FKSurface fcptSurfaceAtPath(FKHit hit, float3 origin, unsigned random_state, float width,
    unsigned depth, unsigned lobe, float3 dir, float2 raster);
static __device__ __forceinline__ bool fcptHairUsed();
static __device__ __forceinline__ bool fcptDispersionUsed();
static __device__ __forceinline__ bool fcptThinUsed();
static __device__ __forceinline__ bool fcptLampsUsed();
static __device__ __forceinline__ bool fcptNarrowUsed();
static __device__ __forceinline__ float fcptLampWidth(unsigned index);
static __device__ __forceinline__ bool fcptCameraMediaUsed();
static __device__ __forceinline__ bool fcptSubsurfaceUsed();
static __device__ __forceinline__ bool fcptFogSkyUsed();
static __device__ __forceinline__ bool fcptMediaUsed();
static __device__ __forceinline__ bool fcptRoughGlassUsed();
static __device__ __forceinline__ bool fcptRoughDiffuseUsed();
#define FK_ROUGH_DIFFUSE fcptRoughDiffuseUsed()
// FlexKernels' text with a bump under a coat of another normal, which a scene's own program takes by the mark alone, asked by
// number as the preprocessor knows no enum; every other program takes it
#define COAT_BUMPED_STEP 125
static_assert(COAT_BUMPED == COAT_BUMPED_STEP, "the preprocessor asks for COAT_BUMPED by its number");
#if !defined(NATIVE_OPS1) || NATIVE_OPS1 >> (COAT_BUMPED_STEP - 64) & 1
#define FK_COAT_BUMPED
#endif
#ifndef PASS_KERNELS // The passes know no marks, their kernels then taking each as there
static __device__ __forceinline__ bool fcptCoatUsed();
static __device__ __forceinline__ bool fcptCoatTintUsed();
static __device__ __forceinline__ bool fcptCoatPartUsed();
static __device__ __forceinline__ bool fcptSheenUsed();
static __device__ __forceinline__ bool fcptVelvetUsed();
static __device__ __forceinline__ bool fcptAnisotropyUsed();
static __device__ __forceinline__ bool fcptTranslucentUsed();
static __device__ __forceinline__ bool fcptMixedMetalUsed();
#define FK_COAT fcptCoatUsed()
#ifdef HAS_OP // Known as the text is read, so that a program without them is what it was
#define FK_COAT_TINT HAS_OP(COAT_TINT)
#define FK_COAT_PART HAS_OP(COAT_PART)
#else
#define FK_COAT_TINT fcptCoatTintUsed()
#define FK_COAT_PART fcptCoatPartUsed()
#endif
#define FK_SHEEN fcptSheenUsed()
#define FK_VELVET fcptVelvetUsed()
#define FK_ANISOTROPY fcptAnisotropyUsed()
#define FK_TRANSLUCENT fcptTranslucentUsed()
#define FK_MIXED_METAL fcptMixedMetalUsed()
#endif
static __device__ float4 fcptSceneSphere();
static __device__ __forceinline__ constexpr bool fcptShadowFirst();
static __device__ __forceinline__ bool fcptWorldReadsPath();
static __device__ __forceinline__ bool fcptPassesSeen();
static __device__ __forceinline__ bool fcptShadowsApart();
static __device__ __forceinline__ bool fcptFlagsEscapes();
static __device__ __forceinline__ bool fcptClears(float share);
static __device__ float4 fcptHairRecord(unsigned index);
static __device__ float4 fcptHairTexel(unsigned image, float2 uv);
static __device__ __forceinline__ bool fcptManifoldUsed();
static __device__ __forceinline__ bool fcptPassUsed();
static __device__ void fcptViewedLight(unsigned, float3);
static __device__ SlangMatrix<float, 3, 3> fcptWorldNormals(unsigned instance, unsigned triangle);
static __device__ __forceinline__ bool fcptVeiledUsed();
static __device__ __forceinline__ bool fcptReliefUsed();
static __device__ __forceinline__ bool fcptShadowlessUsed();
static __device__ unsigned fcptShadowless(FKHit hit, FKHit light);
static __device__ unsigned fcptPassingKind(FKHit light);
static __device__ __noinline__ float3 fcptVeilTransmittance(FKRay ray, float l, unsigned kind, unsigned lobe,
    unsigned depth, FKHit light, unsigned random_state);
static __device__ __noinline__ bool fcptInsideVeiled(FKRay ray, unsigned kind);
static __device__ unsigned fcptLightHidden(FKHit light);
static __device__ __noinline__ float3 fcptLobeTransmittance(FKRay ray, float3 extinction, uint2 filling,
    unsigned random_state, unsigned depth, unsigned lobe, unsigned sampled, unsigned kind, bool surface, float length,
    float width);
static __device__ __forceinline__ bool fcptManifoldNormalUsed();
static __device__ SlangMatrix<float, 4, 4> fcptManifoldNormal(FKHit hit, float length);
static __device__ bool fcptIsManifoldCaster(FKHit hit);
static __device__ unsigned fcptManifoldMaterial(FKHit hit);
static __device__ __forceinline__ bool fcptAimUsed();
static __device__ __forceinline__ float fcptAimShare();
static __device__ __noinline__ float4 fcptAim(float3 origin);
static __device__ __noinline__ FKHit fcptSampleManifoldCaster(float3 origin, float3 axis, float3 u);
static __device__ __noinline__ float3 fcptManifoldSegment(FKRay ray, float l, float3* extinction, uint2* filling,
    unsigned random_state, unsigned depth, unsigned lobe, bool surface, float length, float width, FKHit left,
    FKHit light);
// SMS at a vertex by its direct callable (adapter.cuh), the one copy of FlexKernels' manifoldSample in the module: of
// any type of the walk's vertex, as the walk lays it out
template <class V> static __device__ float3 fcptManifoldCallable(const V& v, unsigned seed, float3 throughput,
    float3 spectral_weight);
// Whether SMS finds the light a path met past casters again, by a direct callable of its own as well
template <class T> static __device__ bool fcptManifoldRefound(const T& trail, float3 light, FKHit lit, unsigned seed);
#ifdef BDPT_MODULE
// Bidirectional phases by sibling direct callables (adapter.cuh), so their stacks don't sum
template <class L, class S> static __device__ unsigned fcptBdptLight(unsigned seed, uint2 bundle, unsigned last,
    float scale, float share, float hero, float3 spectral_weight, bool parted, unsigned* parts, L* lights, S* start);
template <class D, class L, class S> static __device__ void fcptBdptSample(const D& dom, unsigned seed, unsigned last,
    float share, unsigned count, L* lights, const S& start, float hero, unsigned* parts, float3* color);
template <class J> static __device__ float3 fcptBdptLit(J* joining, float dvc, float hero, float share, bool passing,
    unsigned last);
template <class J, class V, class S> static __device__ float3 fcptBdptJoined(J* joining, V* y, unsigned index, S* start,
    float dvcm, float dvc, float hero, unsigned limits);
#endif
static __device__ float fcptMajorant(unsigned filling);
static __device__ float4 fcptMajorantCells(unsigned filling, float3 p);
static __device__ float fcptMajorantCell(unsigned filling, unsigned cell);
static __device__ __forceinline__ bool fcptVaryingUsed();
static __device__ FKMedium fcptOutsideMedium(FKHit hit);
static __device__ unsigned fcptOutsideAlone(FKHit hit);
static __device__ unsigned fcptOutsideFills(FKHit hit);
static __device__ __noinline__ FKMedium fcptCameraMedium(float3 direction, float distance, uint2* filling);
struct MediumRay;  // FlexKernels' path a varying medium is shaded for, which mediumAt takes
static __device__ __noinline__ FKMedium fcptMediumAt(unsigned filling, float3 p, float3 dir, MediumRay ray, float3* glow);
static __device__ void fcptScattered(float3 scatter, float3 extinction);
static __device__ float3 fcptHitPosition(FKHit hit);
static __device__ SlangMatrix<float, 3, 3> fcptWorldTriangle(unsigned instance, unsigned triangle);
struct LightBounds;
static __device__ LightBounds fcptLightBounds(unsigned n);
static __device__ uint4 fcptLightNode(unsigned n);
static __device__ unsigned fcptLightSecond(unsigned n);
static __device__ unsigned fcptLightSlot(FKHit hit);
static __device__ uint4 fcptLightTrail(unsigned j);
static __device__ bool fcptSlotLeaf(unsigned n, unsigned j);
static __device__ FKLight fcptLight(unsigned index);
static __device__ float4 fcptLightShape(unsigned index, unsigned row);
static __device__ float fcptLightSpread(unsigned index);
static __device__ unsigned fcptTriangleOffset(unsigned instance);
static __device__ float3 fcptCalculatePointLightContrib(unsigned index, float3 dir, unsigned depth, unsigned lobe,
    float length, float3 point);
static __device__ float3 fcptEnvMapSample(float3 dir, unsigned depth, unsigned lobe);
static __device__ float4 fcptEnvironmentCdf(uint2 cell);
static __device__ uint2 fcptEnvironmentCdfSize();
static __device__ uint2 fcptEnvironmentMapSize();
static __device__ float3 fcptAmbient();
static __device__ unsigned fcptMaxBounces();
static __device__ unsigned fcptBounceLimits();
static __device__ FKHit fcptReservoirHit(Reservoir r);
static __device__ void fcptWithReservoirHit(Reservoir* r, const FKHit* hit);
// The reuse passes' hooks (FK_RESTIR_PASSES), over the pixels the image's size spans
struct Domain;
struct Selection;
static __device__ bool fcptCurrentDomain(int2 p, Domain* dom);
static __device__ bool fcptStoredDomainInitial(int2 p, unsigned seed, Domain* dom);
static __device__ bool fcptStoredDomainTemporal(int2 p, unsigned seed, Domain* dom);
static __device__ Domain fcptPreviousDomain(int2 q, unsigned seed);
static __device__ Domain fcptCenterDomain(int2 p, bool previous);
static __device__ float2 fcptPixelOf(float3 position, bool previous);
static __device__ bool fcptSceneUnchanged();
static __device__ bool fcptPreviousScenes();
static __device__ bool fcptReservoirsKept();
static __device__ Shift fcptWalk(Domain dom, const Reservoir& r, bool replay, float scale, Selection* sel);
static __device__ Shift fcptWalkRegen(Domain dom, Reservoir r, float scale, Selection* sel);
static __device__ Shift fcptShiftPrevious(Domain dom, Reservoir r);
static __device__ uint2 fcptRenderSize();
static __device__ unsigned fcptFrame();
static __device__ unsigned fcptSamples();
static __device__ unsigned fcptRestirNeighbours();
static __device__ unsigned fcptRestirDecorrelation();
static __device__ int4 fcptPairing(int2 texel, unsigned t);
static __device__ Reservoir fcptLoadReservoirInitial(int2 p);
static __device__ Reservoir fcptLoadReservoirTemporal(int2 p);
static __device__ Reservoir fcptLoadReservoirPrevious(int2 q);
static __device__ uint4 fcptReservoirPrevious(int2 q, unsigned layer);
static __device__ uint4 fcptReservoirTemporal(int2 q, unsigned layer);
static __device__ void fcptStoreReservoirInitial(int2 p, Reservoir r, FKHit x1);
static __device__ void fcptStoreReservoirTemporal(int2 p, Reservoir r, FKHit x1);
static __device__ void fcptStoreReservoirPrevious(int2 p, Reservoir r, FKHit x1);
static __device__ void fcptStorePreviousLayer(int2 p, unsigned layer, uint4 value);
static __device__ uint4 fcptDuplication(int2 q);
static __device__ void fcptStoreDuplication(int2 p, uint4 value);
static __device__ uint4 fcptTemporalShift(int2 p, unsigned layer);
static __device__ void fcptStoreTemporalShift(int2 p, unsigned layer, uint4 value);
static __device__ void fcptStoreTemporalNeighbor(int2 p, int2 q);
static __device__ int2 fcptLoadTemporalNeighbor(int2 p);
static __device__ bool fcptTemporalQueued();
static __device__ uint4 fcptShiftData(int2 p, unsigned layer);
static __device__ void fcptStoreShiftData(int2 p, unsigned layer, uint4 value);
static __device__ __forceinline__ bool fcptRestirUsed();
static __device__ float3 fcptMissed(int2 p, Domain dom, float scale);
static __device__ void fcptAddColor(int2 p, float4 color);
static __device__ bool fcptRegenerates();
static __device__ unsigned fcptTakeItem();
static __device__ void fcptStorePathColor(unsigned item, float4 color);
static __device__ __forceinline__ bool fcptPartsApart();
static __device__ unsigned fcptPartingTurn(unsigned k);
static __device__ void fcptAddParting(int2 p, float4 parting);
static __device__ void fcptStoreParting(unsigned item, float4 parting);
static __device__ bool fcptForesees(unsigned item);
static __device__ void fcptForetell(unsigned item, bool wide);
static __device__ unsigned fcptQueueCountAdd(unsigned bin, unsigned jobs);
static __device__ unsigned fcptQueueCountLoad(unsigned bin);
static __device__ unsigned fcptQueueCursorAdd(unsigned bin, unsigned jobs);
static __device__ void fcptQueueJobStore(unsigned index, unsigned job);
static __device__ void fcptQueueDispatchStore(unsigned x, unsigned y, unsigned z);
static __device__ unsigned fcptQueuedShifts(unsigned index);
// The blue-noise tensor's rank at texel (x, y) of layer t, white (0xFFFFFFFF) without one, and its side
static __device__ unsigned fkBlueNoise(unsigned x, unsigned y, unsigned t);
static __device__ unsigned fkBlueNoiseSize();
// A hit's closures, which FlexKernels' closure BSDFs read by these calls, closure k of the slots from offset on
static __device__ BSDFMaterial fkClosureMaterial(unsigned offset, unsigned k);
static __device__ float fkClosureWeight(unsigned offset, unsigned k);
#ifdef PASS_KERNELS  // Or of the passes alone, FlexKernels' own kernels' (passes.cu)
#include "flexkernels/passes.cuh"
#else
#ifdef WAVE_MODULE // A wave path's state and key stored where its walk suspends, its state loaded where it resumes,
// and a hit's key, which waves are sorted by (adapter.cuh): the wave module's alone
template <class T> static __device__ void fcptWaveSave(unsigned path, const T& state, unsigned key);
template <class T> static __device__ void fcptWaveLoad(unsigned path, T* state);
template <class T> static __device__ void fcptWaveSaveRestir(unsigned path, const T& state);
template <class T> static __device__ void fcptWaveLoadRestir(unsigned path, T* state);
template <class T> static __device__ void fcptWaveTrailSave(unsigned path, const T& trail);
template <class T> static __device__ void fcptWaveTrailLoad(unsigned path, T* trail);
static __device__ unsigned fcptWaveKey(FKHit hit);
#endif
#ifdef BDPT_MODULE // A bidirectional view's: its splats onto the film and the camera's importance (adapter.cuh)
struct CameraSample;
struct CameraPdf;
static __device__ void fcptSplat(float2 raster, float3 value);
static __device__ void fcptSplatParting(float2 raster, float3 value);
static __device__ CameraSample fcptSampleCamera(float3 p, float2 u);
static __device__ CameraPdf fcptCameraPdf(float3 x0, float3 dir);
static __device__ float3 fcptSceneExtent();
static __device__ uint4 fcptBdptLights();
static __device__ unsigned fcptBdptPick(float u);
static __device__ float fcptBdptShare(unsigned j);
static __device__ unsigned fcptLampLimit(unsigned index);
static __device__ unsigned fcptLightBounces();
#endif
#ifdef NATIVE // Past 128 bytes NVVM reads a surface or a material handed whole through its parameter's address, which a
// small program of OptiX's loses, ending with error 700: a scene's own has what takes one written into its callers
#define FK_WHOLE(otherwise) __forceinline__
#endif
#ifdef WAVE_MODULE // The wave walk alone, a module of its own, compiled only when a view's switch asks for waves
#include "flexkernels/wave.cuh"
#elif defined(BDPT_MODULE) // The bidirectional walk alone, a module of its own, compiled only for bidirectional views
#include "flexkernels/bdpt.cuh"
#elif defined(REGEN_MODULE) // The regenerating walk and initial pass alone, a module of their own
#include "flexkernels/regen.cuh"
#else
#include "flexkernels/pathtracer.cuh"
#endif
#endif
// The walk's camera domain beside the renderer's own, which its pixels keep
typedef Domain FKDomain;
#define Domain NativeDomain
