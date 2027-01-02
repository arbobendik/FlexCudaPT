// Feature switches shared by CUDA (adapter.cuh) and Vulkan (renderer.slang)
SH_INLINE bool SH_HOOK(VeiledUsed, veiledUsed)() { return used(VEILED); }
SH_INLINE bool SH_HOOK(ReliefUsed, reliefUsed)() { return used(RELIEF); }
SH_INLINE bool SH_HOOK(ShadowlessUsed, shadowlessUsed)() { return used(SHADOWLESS); }
SH_FORCE bool SH_HOOK(WorldReadsPath, worldReadsPath)() { return used(WORLD_PATH); }
SH_FORCE bool SH_HOOK(ShadowsApart, shadowsApart)() { return used(LIGHT_PATH); }
SH_FORCE bool SH_HOOK(PassesSeen, passesSeen)() { return used(RAY_LENGTH); }
SH_FORCE bool SH_HOOK(ManifoldUsed, manifoldUsed)() { return used(MANIFOLD); }
SH_FORCE bool SH_HOOK(PassUsed, passUsed)() { return used(PASSED); }
SH_FORCE bool SH_HOOK(ManifoldNormalUsed, manifoldNormalUsed)() { return NORMALS_SLOPED; }
SH_INLINE bool SH_HOOK(VaryingUsed, varyingUsed)() { return used(MEDIUM); }
SH_INLINE bool SH_HOOK(HairUsed, hairUsed)() { return used(HAIR); }
SH_INLINE bool SH_HOOK(DispersionUsed, dispersionUsed)() { return used(DISPERSION); }
SH_INLINE bool SH_HOOK(LampsUsed, lampsUsed)() { return used(LAMP); }
SH_INLINE bool SH_HOOK(CameraMediaUsed, cameraMediaUsed)() { return used(CAMERA_MEDIUM); }
SH_INLINE bool SH_HOOK(SubsurfaceUsed, subsurfaceUsed)() { return used(SUBSURFACE); }
SH_INLINE bool SH_HOOK(FogSkyUsed, fogSkyUsed)() { return used(FOG_SKY); }
SH_FORCE bool SH_HOOK(AimUsed, aimUsed)() { return used(SUNWARD); }
SH_INLINE float SH_HOOK(AimShare, aimShare)() { return SH_HERE.sunShare; }
SH_INLINE bool SH_HOOK(MediaUsed, mediaUsed)() { return used(DENSE); }
#ifdef WAVE_MODULE
SH_LOCAL bool SH_HOOK(PreviousScenes, previousScenes)() { return true; }
SH_INLINE bool SH_HOOK(RestirUsed, restirUsed)() { return params.restir != 0; }
#else
SH_LOCAL bool SH_HOOK(PreviousScenes, previousScenes)() { return SH_HERE.sample == 0; }
SH_INLINE bool SH_HOOK(RestirUsed, restirUsed)() { return SH_HERE.settings.restir != 0; }
#endif
SH_LOCAL SH_U32 SH_HOOK(Samples, samples)() { return SH_HERE.settings.paths; }
SH_LOCAL SH_U32 SH_HOOK(RestirDecorrelation, restirDecorrelation)() { return SH_HERE.settings.decorrelation; }
