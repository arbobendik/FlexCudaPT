# SMS caustic test scenes

Test scenes for comparing unbiased specular manifold sampling (SMS) in the Flex render engine against plain path tracing.
`make_scenes.py` builds every scene procedurally on the CPU. Run it as follows.

```
export BLENDER_USER_RESOURCES=$PWD/.agent/sms/blender-res-scenes  # private, never ~/.config/blender
/usr/bin/blender -b --factory-startup --python-exit-code 1 \
    -P make_scenes.py [-- scene_name ...]
```

With no names it builds every scene. With names it rebuilds only those and merges their entries into `regions.json`.
The script registers a stub engine with id `FLEX`, so the files are saved with `scene.render.engine == 'FLEX'`.
When the real add-on is registered it reads that id as its own.

Every file was reopened in `blender -b` with a stub `FLEX` engine. Each load reported engine `FLEX` and the stated resolution, bounces, objects, materials and lights.
Every mesh is closed: each edge is shared by two faces, and the signed volume is positive, so normals point outward.
The one deliberate exception is the closed furnace's room, a hollow shell whose cavity faces point into the room.
The largest .blend is 0.83 MB, and no .blend1 backups are kept.

## Toggling the renderer per run (none of this is stored in the files)

These are Scene properties registered by the add-on, taken from `src/__init__.py` on `arbobendik/feat/sms-mnee-fcpt`.
Final renders read the `flex_` names; the viewport reads the `flex_preview_` copies (PREFIXES, :4134-4136).

| setting | property | values / default | exporter |
|---|---|---|---|
| Caustics mode | `scene.flex_manifold` | `'OFF'` (plain PT), `'SMS'` (default) | :4110-4114, MANIFOLDS :2681, Settings.manifold :2689 |
| ReSTIR | `scene.flex_restir` | bool, default **True** | :4117 |
| ReSTIR reuse | `scene.flex_reuse`, `scene.flex_reuse_samples`, `scene.flex_neighbors`, `scene.flex_decorrelation` | | :4121-4127 |
| samples | `scene.flex_samples` (default 1024), `scene.flex_paths` | | :4104-4108 |
| denoiser | `scene.flex_denoise` (default False) | | :4115 |
| world light sampling | `world.flex_sample_light` (default True) | | :4183-4185 |

The renderer only gets the MANIFOLD op when at least one material is flagged as a caster (:3662, :3712-3713).

## Conventions for the regions

Each rectangle is `[x0, y0, x1, y1)` in pixels. The origin is the top-left, x points right and y points down.
In numpy it is `img[y0:y1, x0:x1]` for an image whose row 0 is the top, which is how EXR and PNG files written by Blender are read.
Blender's in-memory `Image.pixels` buffer is bottom-up, so flip it first.
Every rectangle in this file is also in `regions.json`, along with the statistics behind it.

The regions come from a CPU sketch of the caustic. Light rays leave the lamp toward the casters and refract only, with Snell's law at the interpolated corner normals. Reflections and paths that totally internally reflect are dropped.
Each path deposits its emitter-cosine weight on the receiver it hits, in 1 cm cells (2 cm for the pool).
Camera rays, also refracted through the casters, read those cells back at 5 subpixels per pixel.
The result is a proxy for caustic irradiance as seen in the image. It ignores bump maps, roughness, Fresnel, media and bounce limits.

- **core**: bounding box of the brightest pixels holding 50 % of the caustic, padded 1 px. This is the high-frequency hot spot and the place to look for bias.
- **main**: bounding box of the brightest pixels holding 80 %, padded 2 px. Per caster or per wavelength it is written `main[name]`.
- **extent**: bounding box of every pixel any refracted path reached. For spheres this is very wide, because rays refracted near the rim fly far.
- **overlap[2 solutions]**: pixels inside both casters' `main` masks, so at least two manifold solutions exist there.
- **control**: a 16x16 window (8x8 at 128 px) of the diffuse receiver, seen directly and lit directly by the lamp's center. It stays at least 4 px clear of the mask holding 99 % of the caustic (90 % in `sms_two_spheres`, where 99 % fills the frame).
  SMS and plain PT must agree there easily. `control_kind: unlit` means no lit window existed, so the window is in shadow and should be near zero in both.
  `caustic_share_in_control` gives the fraction of the caustic proxy that falls inside it.

## Exporter features relied on (`git show arbobendik/feat/sms-mnee-fcpt:src/__init__.py`)

| feature | line(s) |
|---|---|
| engine id `FLEX` | :2793 |
| Principled BSDF: Base Color, Metallic, Roughness, Emission, Transmission Weight, IOR | SHADERS :145-146 |
| Glass BSDF: Color, Roughness, IOR, transparency 1 | :150 |
| Diffuse BSDF: any shader not in SHADERS is diffuse with albedo `Color`, roughness 1, IOR 1 | comment :140-144, default :2238 |
| Glossy BSDF | :150 |
| Emission / Background | :152 |
| Add Shader, Mix Shader | :1552, :1581, closures :2530-2535 |
| Principled coat (Coat Weight / Roughness / IOR) | :2353-2356 |
| Anisotropic / Anisotropic Rotation / Tangent | :2329-2332, :2345 |
| Bump node, Noise Texture | :1562, :1579 |
| Environment Texture (world), Mapping, Gamma | :1497, NODES :1529-1581 |
| **Dispersion**: Principled `Transmission Dispersion Scale / Abbe Number`, k = Scale / Abbe, only where Transmission Weight ≠ 0 | :2357-2362 |
| **Volumes**: Principled Volume / Volume Absorption / Volume Scatter / Volume Coefficients | VOLUMES :155-158, :2279-2300, HG anisotropy :2333-2335 |
| volume-only material (Surface unlinked): faces pass rays straight | :2583; volume objects "alone" :3564-3565 |
| world volume, boxed around the scene | :3339-3349, Boxed :2623-2628 |
| camera starting inside a closed volume mesh | point-in-mesh :2639-2662, :3831 |
| lights: POINT/SPOT spheres of radius max(shadow_soft_size, 0.01), AREA square/rect/disk/ellipse, SUN; spot cone and area spread evaluated on the incoming direction at the lamp | :3495-3552 (radius :3500, area shape :3501-3505, spot cone :3526-3533) |
| lamps are hittable by BSDF rays (LAMPED traversal) | renderer.slang :1617, :1642 |
| emissive meshes sampled by their emission program | :2620-2621 |
| world: Background (constant or Environment Texture), its light sampled when `flex_sample_light` | :3650-3657 |
| bounces from `scene.cycles` max/diffuse/glossy/transmission/volume/transparent, each capped at 30 | :2673-2676, MAX_BOUNCES :18 |
| corner normals (smooth, sharp, custom) | :3401 |
| **caster flag (bit 64)**: a single closure (no CLOSURES prefix), coverage ≠ 0, a constant transparency ≠ 0, a constant IOR ≠ 1 and a constant roughness ≤ 0.15. The normal is **not** checked | :3191-3196 |

Confirmed facts and gaps:

- The exporter does export dispersion, but only from the **Principled BSDF**. In Blender 5.3 the Glass BSDF has no dispersion input at all, so the prisms use a Principled BSDF with Transmission Weight 1.
- The exporter does export volumes, both world volumes and per-object volumes.
- The Principled `Thin Wall` input is never read by the exporter. It is False everywhere here.
- A roughness ≤ 0.15 still counts as a caster. That is why the rough sphere (0.1), the anisotropic glass (0.1) and the tank water (0.05) are all flagged.
- A Mix or Add Shader of two closures with a nonzero weight is never flagged, even when the weight varies (for example Light Path).
- The tracer's caster prediction was rechecked against the files with the same rule, and each scene's caster status is listed below.

## Plain-PT convergence (finite lamps)

No scene uses a point lamp. Every lamp is a disk area lamp with a finite size, or a sphere lamp with a radius, so plain PT can hit it through the specular chain with nonzero probability.

- For the 0.1 m disk at 4.6 m in the sphere scenes, a diffuse bounce at the caustic sees the lamp's image through the sphere. The sphere magnifies the lamp's solid angle roughly by (s/s')² ≈ 15, so plain PT converges, but slowly.
- The prism is the hardest case. The 0.05 m disk at about 3.6 m through two flat faces gives a hit probability of roughly 2e-5 per diffuse sample, so the plain-PT reference needs about 1e6 spp per pixel.

## Scenes

The shared sphere layout (scenes 1, 4, 5a and G1-G7) is:

- floor: closed box 8x8 m, top at z = 0, Diffuse BSDF grey 0.5
- glass sphere: icosphere of 20480 triangles, smooth shaded, r = 0.5, center (0, 0, 0.85)
- lamp: disk area lamp, diameter 0.1 m, 100 W normalized, at center + 3.7 m·(−sin 25°, 0, cos 25°) = (−1.564, 0, 4.203), aimed at the sphere's center
- world: black
- camera: at (1.0, −4.4, 2.6), aimed at (0.25, 0, 0.3), 60 mm lens on a 36 mm sensor
- bounces (max, diffuse, glossy, transmission, volume, transparent): 16/8/8/16/8/8

The paraxial focus lands at the floor, and the core spot sits about 0.4 m toward +x from below the sphere.
About 4219 pixels at 256 px (1058 at 128 px) look through the sphere itself.

### 1. sms_sphere_ring.blend (256²)

Purpose: a sharp focused spot with a spherical-aberration ring and halo.
The glass is a Glass BSDF with IOR 1.5, roughness 0 and color 1, and it is flagged as a caster.

| region | rect |
|---|---|
| core | [129, 145, 149, 157] |
| main | [102, 134, 177, 170] |
| extent | [31, 37, 256, 256] |
| control | [57, 123, 73, 139] (lit, 0 % caustic) |

The peak is about 61x the mean of the main mask. Expected: SMS and plain PT agree, and plain PT shows fireflies in the core.

### 4. sms_medium_caustic.blend / 4b sms_medium_camera.blend / 4c sms_medium_world.blend (256²)

These use scene 1's geometry, lamp, camera and regions, which are identical to scene 1 because the tracer ignores media.
The medium is a Principled Volume with Density 0.1, Color 0.8 and Absorption Color black, anisotropy 0. That gives σs = 0.08/m and σa = 0.02/m, so the optical depth from camera to caustic is about 0.5.

- **4 (sms_medium_caustic)**: the volume-only box spans (−6, −6, −0.5) to (6, 6, 6) and holds everything, including the camera, which starts inside it (:3831). Every traced light path, light to sphere to floor, crosses the medium.
  As in Cycles, the medium also continues inside the glass sphere, because the glass carries no volume of its own and there is no nested-dielectric priority.
- **4b (sms_medium_camera)**: the box spans (−3, −3.8, 0.05) to (3.5, −1.0, 3.2) and sits between the camera and the caustic only. No light-to-sphere segment crosses it (0 of 129 528 traced).
  0.7 % of the paths' last sphere-to-floor segments do cross it, but those are stray rim rays that land at y < −1, not the core. All camera rays to the caustic cross it.
- **4c (sms_medium_world)**: the same Principled Volume is used as the world volume, which the exporter boxes around the scene (:3339-3349).

Expected: the caustic and the background are both dimmed and fogged. SMS and plain PT agree, and the SMS chain has to carry medium transmittance along the light segments.

### 2. sms_pool.blend (256²)

Purpose: a pool caustic network.

- **Basin**: a closed, thick-walled cup (inner 3x3 m, floor at z = 0, walls 1 m high and 0.1 m thick), Diffuse BSDF grey 0.5.
- **Water**: a closed slab with a 1 cm gap to the floor and walls.
  - Its top is a 128x128 grid at a mean z of 0.6 with three sine waves of amplitude 0.0128, 0.0228 and 0.0092 m and wavelengths 0.45, 0.60 and 0.38 m (A·k² ≈ 2.5 each, so the foci fall near the floor).
  - The top is smooth shaded. The sides and bottom are flat, with sharp edges between them and the top.
  - Material: Glass BSDF, IOR 1.33, roughness 0, flagged as a caster.
- **Lamp**: 0.1 m disk, 200 W, at (0.6, 0.4, 5), aimed at the origin.
- **Camera**: at (0, −3.3, 3.6), aimed at (0, −0.15, 0), 42 mm lens.

The specular chain has **two** refractive vertices: the waved top, then the flat bottom (water to air). Everything the camera sees on the pool floor is seen through the water.

| region | rect |
|---|---|
| core | [27, 48, 235, 163] |
| main | [23, 47, 236, 164] |
| control | [115, 22, 131, 38] (far wall above the water, lit) |

The whole pool floor is caustic, with a peak of about 6.8x the main mean.

### 3. sms_prism.blend / 3b sms_prism_nodisp.blend (256²)

- **Prism**: an equilateral prism, apex up, with 0.8 m sides and 2 m long along y, centered at (0, 0, 1.2) and rotated 38.59° about y.
  At that rotation a beam falling at 20° meets the left face's midpoint at minimum deviation, a 37.2° deviation toward the floor. The prism is flat shaded.
- **Material**: Principled BSDF, Base Color white, Transmission 1, IOR 1.5, Roughness 0.
  - 3a: Transmission Dispersion Abbe Number 20, Scale 1.
  - 3b: Scale 0, so the exporter emits no dispersion (:2361).
  - Both are flagged as casters.
- **Lamp**: 0.05 m disk, 200 W, at (−2.903, 0, 2.441), 3 m up-beam from the face midpoint.
- **Slit**: an opaque black wall of four boxes standing at 1.4 m along the beam, with a 2.4 cm tall by 0.5 m wide slit. The wall shades the floor around the rainbow.
- **Camera**: at (1.6, −3.2, 2.4), aimed at (0.93, 0, 0), 85 mm lens.

On the floor the rainbow is a stripe at x 0.81-1.06 m and y ±0.8 m. In the image it is a tall slanted stripe that disperses horizontally: blue (400 nm) lies toward smaller x.

Wavelength centroids (x, y) under Cauchy dispersion through n_d = 1.5 and V = 20 (n = 1.544, 1.505 and 1.489 at 400, 550 and 700 nm):

| nm | 400 | 450 | 500 | 550 | 600 | 650 | 700 |
|---|---|---|---|---|---|---|---|
| (x, y) | (112.1, 140.5) | (118.5, 142.6) | (122.9, 144.2) | (126.3, 145.0) | (129.6, 143.8) | (132.0, 144.0) | (133.7, 143.7) |

The lamp's blur is about the same size as the 22 px spectral spread, so blue and red edges show around a whitish middle.

| region | 3a (dispersion) | 3b (no dispersion) |
|---|---|---|
| core | [86, 66, 159, 215] | [94, 66, 158, 214] |
| main | [77, 64, 163, 217] | [92, 65, 160, 218] |
| main[400 nm] / main[700 nm] | [72, 63, 146, 215] / [94, 64, 165, 221] | |
| control | [84, 128, 100, 144] (unlit) | [100, 127, 116, 143] (unlit) |

There is no lit control because the wall shades the whole floor in view except the stripe.

### 5a. sms_rough_sphere.blend (256²)

This is scene 1 with a Glass BSDF roughness of 0.1. Because 0.1 ≤ 0.15 it is **still flagged as a caster**, so SMS runs on a glossy caster.
The regions are scene 1's, which ignore roughness; expect the core to blur by a few pixels. Use main [102, 134, 177, 170].

### 5b. sms_two_spheres.blend (256²)

- **Spheres**: two glass spheres (r = 0.4, IOR 1.5, roughness 0) at (±0.42, 0, 1.6), with a 4 cm gap between them.
- **Lamp**: 0.1 m disk, 100 W, at (0, 0, 5), pointing straight down.
- **Camera**: at (0, −4.2, 3), aimed at (0, 0, 0.3), 30 mm lens.

The floor sits well beyond each sphere's focus, so the two broad, aberrated caustic disks overlap in the middle of the image. A floor point there has at least two manifold solutions, one through each sphere.

| region | rect |
|---|---|
| core | [62, 51, 187, 166] |
| overlap[2 solutions] | [61, 51, 182, 225] (632 px inside both 80 % masks) |
| main[A] | [0, 50, 234, 256] |
| main[B] | [2, 50, 256, 256] |
| control | [73, 82, 89, 98] (lit, 0.016 % caustic) |

### Furnaces (256², bounces 30 everywhere)

- **sms_furnace.blend**: a white world with Background color 1 and strength 1 (L = 1).
  - Objects: a glass sphere (r = 0.45, IOR 1.5, roughness 0) at (−0.6, 0, 0), flagged as a caster, and a Diffuse BSDF sphere of albedo 1.0 at (0.6, 0, 0).
  - Camera at (0, −3.5, 0.4), 40 mm lens.
  - **Expected: every pixel is exactly 1.0 in R, G and B.** A lossless dielectric and an albedo-1 diffuse surface in a uniform radiance field both return L = 1.
  - The only loss is the energy in paths longer than the 30-bounce cap, mostly long total-internal-reflection chains inside the glass: a deficit well under 1e-3.
  - Any SMS double counting or missed MIS weight against the world shows up as a value ≠ 1, either on the glass or on the diffuse sphere near it.
- **sms_furnace_closed.blend**: a black world, and a closed hollow room (interior 4x4x4 m, walls 0.1 m thick) whose cavity faces point inward.
  - The room's material is an Add Shader of a Diffuse BSDF (albedo 0.8) and Emission (strength 0.2, white).
  - The same glass sphere is inside; camera at (0, −1.7, 0.3), 24 mm lens.
  - **Expected: L = 0.2 / (1 − 0.8) = 1 everywhere.** With a diffuse cap of B = 30 the value is 1 − 0.8^(B+1) ≈ 0.9990. Through the glass it is the same value, less the bounces the glass uses.
  - There are no lamps or sky here, only an emissive mesh.

## Partition gap scenes (128², sphere layout unless noted)

Each scene targets one path class where SMS and plain PT could disagree. Every expectation is that SMS equals plain PT, which is the reference for the same scene with `flex_manifold = 'OFF'`.
Unless noted the regions are the 128-px versions of scene 1's:

| region | rect |
|---|---|
| core | [64, 73, 75, 79] |
| main | [52, 67, 89, 85] |
| control | [28, 64, 36, 72] |

| file | what changes | caster flag | regions / notes |
|---|---|---|---|
| **G1 sms_gap_delta_x** | Floor is a Principled BSDF: Base 0.5, Roughness 1, Specular IOR Level 0 (no base specular), Coat Weight 1, Coat Roughness 0, Coat IOR 1.5. That puts a delta lobe at x on top of a diffuse base. | sphere yes, floor no | Standard regions. The coat also mirrors the lamp seen through the sphere. SMS must use only the diffuse base at x; the coat-reflected caustic comes from BSDF sampling. |
| **G2 sms_gap_light_away** | Floor 12x12 m. Sphere at (0, 0, 0.55). Disk lamp (0.1 m, 400 W) at (−1.5, 0, 0.55) with its normal tilted 85° from +x toward +z, (0.087, 0, 0.996). It faces the sphere (cos 0.087 to its center), but the floor is almost entirely behind the lamp's plane. Camera at (2.6, −4.6, 3.2), aimed at (2.4, 0, 0), 35 mm lens. | yes | core [24, 52, 128, 81], main [22, 40, 128, 128], control [104, 33, 112, 41] (lit, far floor in front of the plane). **91.8 % of the caustic lands where the lamp emits nothing along the straight line from x**, x 0.8-5.9 m. |
| **G2b sms_gap_light_away_spot** | Same layout with a spot lamp instead: radius 0.05, 1000 W, axis 10° above +x, spot_size 24° (cone half-angle 12°), blend 0. | yes | core [25, 47, 128, 82], main [23, 46, 128, 91], control [74, 43, 82, 51] (unlit). **100 %** of the caustic lands outside the cone along the direct line, so the cone must be evaluated on the last caster-to-lamp segment (:3526-3533). |
| **G3 sms_gap_soft_disk** | Disk lamp 0.5 m in diameter (r = 0.25). | yes | core [64, 72, 75, 79], main [51, 66, 87, 86], control [85, 39, 93, 47]. The peak drops from 51x to 12x the main mean. |
| **G3b sms_gap_soft_sphere** | Point lamp as a sphere lamp of radius 0.25, 100 W, soft falloff off. | yes | core [64, 72, 75, 79], main [52, 66, 90, 86], control [27, 54, 35, 62] |
| **G4 sms_gap_caster_beyond_light** | Adds a second glass sphere (r = 0.3, IOR 1.5) 0.8 m beyond the lamp on the sphere-to-lamp line, behind the lamp's back. | both yes | Standard regions. The image should match plain PT; a chain through the far sphere must not count, because the lamp emits nothing toward it. |
| **G5 sms_gap_mixed** | The caster is a Mix Shader (factor 0.5) of a Glass BSDF (IOR 1.5, roughness 0) and a Glossy BSDF (roughness 0). | **no**: two closures, so the CLOSURES prefix applies (:3193) and the MANIFOLD op is absent | Standard regions. SMS on and off must give identical images. |
| **G6 sms_gap_normalmap** | The Glass BSDF normal comes from a Bump node (Strength 0.2, Distance 0.1) of a Noise Texture (Scale 6, Detail 2). | **yes**: the normal is not checked | Standard regions, from the unbumped geometry. The bumped shading normal changes the true caustic, so SMS solving on the geometric or interpolated normal would disagree with plain PT. |
| **G6b sms_gap_anisotropic** | The caster is a Principled BSDF: Transmission 1, IOR 1.5, Roughness 0.1, Anisotropic 0.5. | yes (roughness ≤ 0.15; anisotropy ignored) | Standard regions |
| **G7 sms_gap_low_bounces** | Cycles light paths: max 3, transmission 1 (the rest 8). | yes | Plain PT cannot pass two refractions, so **there should be no caustic at all**: the core stays dark, inside the sphere's shadow. SMS must respect the transmission limit. |
| **sms_gap_axis_pane** | A glass cube from (−0.9, −0.3, 0.3) to (−0.3, 0.3, 0.9) and a pane 4 cm thick along x, from (0.4, −0.4, 0.2) to (0.44, 0.4, 1.0). Both are axis-aligned boxes with no rotation, so their face normals are exactly ±X, ±Y and ±Z. They use a Glass BSDF (IOR 1.5, roughness 0) and are flat shaded. A 0.1 m disk lamp of 100 W sits straight overhead at (0, 0, 3.5) with identity rotation, emitting along −Z. Camera at (0, −4.5, 3), aimed at (0, 0, 0.3), 45 mm lens. | both yes | core [33, 66, 82, 80], main [31, 62, 84, 82], main[cube] [31, 67, 55, 79], main[pane] [74, 62, 85, 83], control [57, 69, 65, 77]. The flat faces do not focus (peak 1.9x the mean). This tests degenerate tangent frames when a normal is exactly an axis or parallel to the light direction. |

## sms_tank_sun.blend / sms_tank_sun_caster.blend (256²): reduced reef

This mirrors `/home/bendik/projects/test-scenes/reef/reef_ref.blend`, which was inspected read-only.

- **WaterVolume**: one closed mesh. Its top is a 96x96 grid over 12x12 m at a mean z of 4 with three sine waves (A = 0.061, 0.032 and 0.100 m; λ = 2.2, 1.6 and 2.8 m), smooth shaded. Its sides and bottom are at z = −0.5, flat.
  - Slot 0 on the top, `Mat_WaterSurface`: a Principled BSDF with Base (0.76, 0.97, 1.0), Transmission 1, IOR 1.333, Roughness **0.05** (reef uses 0.025) and Specular 0.5.
    Its normal comes from a Bump (Strength 0.34, Distance 0.05) of a Noise Texture (Object coordinates, Scale 4.2, Detail 9, Roughness 0.55), as in reef.
  - Slot 1 on the rest, `Mat_WaterBoundary`: a black Principled BSDF with Roughness 1 and Specular 0, as in reef.
  - Both slots fill the mesh with reef's seawater Principled Volume: Color (0.024, 0.125, 0.165), Absorption Color (0.002, 0.065, 0.16), Anisotropy 0.85, and Density **0.6** (reef uses 0.155; raised so the shafts show within 12 m).
- **Seafloor**: a closed box with its top at z = 0, using a Principled BSDF with sand color (0.62, 0.52, 0.36), Roughness 0.8 and Specular 0.32 (reef's values, without its textures).
- **Camera**: inside the water at (0, −4, 1.4), aimed at (0, 3, 1.9), 14 mm lens (reef uses 12.5 mm). It starts in the medium by the point-in-mesh test (:3831).
- **Lamps**: none.
- **World**: reef's chain of Texture Coordinate Generated, Mapping (identity), Environment Texture (Linear), Gamma 1 and Background with strength 1.
  The environment image is `sms_tank_sky.exr`, linked relatively as `//sms_tank_sky.exr`. It is 2048x1024 float32 RGB with ZIP compression, 43.6 KB.
  - The sky is dim and graded by elevation (zenith 0.06/0.11/0.22, horizon 0.16/0.20/0.26), with ground 0.03 below the horizon.
  - The sun is a 0.75° disk at **60° elevation toward +y**, in front of the camera. It covers 28 pixels at a radiance of 303 361, so its normal irradiance is 40.
  - On reload the image's maximum was 303 360.9, at row 851 from the bottom and column 1534, which corresponds to 59.7° elevation and azimuth +y. No view transform was applied.
- **Bounces**: reef's 18/4/8/14/4/8.

| region | rect |
|---|---|
| sand (floor caustics, all of it lit through the waves) | [0, 149, 256, 256] |
| boundary (far black walls; the god-ray shafts show against them) | [0, 81, 256, 165] |
| surface (underside of the water) | [0, 0, 256, 111] |

There are no sun-glint pixels: no surface pixel refracts to within 2° of the sun.

**Key difference between the two files: the caster flag.**

- **sms_tank_sun** keeps reef's shadow trick. A Mix Shader whose factor is Light Path → Is Shadow Ray mixes the glass with a Transparent BSDF.
  That Transparent BSDF is tinted by two Voronoi distance-to-edge patterns (Scale 1.15 and 2.1). Their Color Ramps have stops [0: 1/1/1, 0.16: 0.015/0.035/0.045] and [0: 0.8/0.95/1, 0.14: 0.01/0.025/0.035], are added (factor 0.55, clamped) and multiplied by (0.48, 0.9, 1.0).
  That makes two closures with a varying weight, so the **water is not flagged as a caster (:3193) and SMS never engages**, exactly as in the reef scene on this branch.
- **sms_tank_sun_caster** is identical but has no shadow trick: the surface is the plain Principled glass with its bump. Roughness 0.05 ≤ 0.15, the IOR is 1.333 and the transmission is 1, so it is flagged as a caster even though its normal is bumped (the G6 class).

Expected: god rays in the middle band, slanting about 22° from vertical toward the camera, and a caustic network on the sand.
With `flex_manifold = 'OFF'` against `'SMS'`, the first file should give identical images. The second file tests SMS through a rough, bumped, waved surface with an HDRI-only sun, connecting through the medium.

## Known gaps and caveats

- The region tracer is a sketch. It refracts only and ignores reflection, total internal reflection, Fresnel, roughness, bump, media, dispersion (except the prism's explicit wavelengths) and bounce limits. Pad the rectangles for the rough and soft-lamp variants.
- The prism's Cauchy model is an assumption matching Cycles' Abbe-number dispersion. How Flex applies k = Scale / Abbe to wavelengths (:2359) was not checked in the kernel.
- The two-spheres and pool caustics cover most of the frame, so use their core and overlap rectangles rather than the extents.
- `sms_medium_caustic`: the medium fills the inside of the glass sphere too, following Cycles' volume-stack semantics.
- Each lamp's emitting side was checked through the world matrix (`emits_toward` in the verification). G2's lamp faces up and away from the floor on purpose.
