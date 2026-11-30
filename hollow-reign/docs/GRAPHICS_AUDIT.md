# Graphics audit: why the game does not look crisp and detailed yet

2026-11-30. An investigation and measurement pass: no game behaviour or look was changed. The owner's question was why
the game "sometimes looks like an AI-generated video or an unfinished prototype rather than a real premium video
game", and which limits come from Godot, which from the phone, and which from our own work.

Every finding is marked **GODOT** (engine or renderer limit), **PHONE** (what an iPhone 17 Pro Max can afford) or
**OURS** (our implementation or our assets; fixable here).

Nothing in this file is an iPhone measurement. The phone numbers are arithmetic from the settings; the pictures are
from the owner's RTX laptop and from the cloud's software renderer. Section 11 has the steps to capture the same
sequence on the phone.

## The short answer

@@SHORT@@

## 1. Rendering resolution and upscaling

Settings: `project.godot` (1280x720 base, stretch `canvas_items`, aspect `expand`, Mobile renderer, MSAA 2x default),
and the presets in `Game.GRAPHICS` (`src/core/game.gd`), applied by `Game.apply_settings()`.

With `canvas_items` the 3D view is not rendered at 1280x720 and stretched: it is rendered at the window's real pixel
size times the preset's 3D scale. So the phone gets:

| Where | Preset | 3D resolution | Megapixels | MSAA | Upscale |
|---|---|---|---|---|---|
| iPhone 17 Pro Max, **first launch** | Performance (phone default, `default_quality`) | 2151 x 990 (0.75 of 2868 x 1320) | 2.13 | none | bilinear, 1.33x |
| iPhone, Balanced | Balanced | 2868 x 1320 | 3.79 | 2x | none |
| iPhone, High | High | 3298 x 1518 (1.15) | 5.01 | 4x | supersampled |
| Cloud and RTX captures | Balanced (desktop default) | 1280 x 720 | 0.92 | 2x | none |
| Most review clips | Balanced | 960 x 540 or 640 x 360, then H.264 at CRF 28 | 0.52 / 0.23 | 2x | none |

- `scaling_3d/mode` is 0 (bilinear). FSR 1, FSR 2 and MetalFX are not used anywhere.
- **OURS.** The phone starts on Performance: three-quarter resolution stretched with a plain bilinear filter, no
  anti-aliasing, no spot or omni shadows, sun shadows to 16 m only, half the particles, coarser model detail
  (`lod` 4 px). That is the softest, most aliased picture the game can make, and it is what a first launch on the
  phone shows. It was chosen before anything had been measured on a device.
- **OURS.** Almost every picture anyone has judged so far is 0.2 to 0.9 megapixels and, for clips, compressed hard
  (CRF 28). A 960x540 clip shown full-screen on a 2868x1320 phone or a laptop is magnified about 2.4 to 3 times. Part
  of "not crisp" is the review material, not the game.
- **GODOT.** On the Mobile renderer the only upscalers are bilinear, FSR 1 and MetalFX Spatial. FSR 2 and MetalFX
  Temporal (the ones that add real detail) need Forward+.
- **PHONE.** 3.8 megapixels with 2x MSAA at 60 fps is a normal load for an A19 Pro in a scene of this size
  (about 240k to 550k primitives, under 200 draw calls). It has to be measured (section 11) before it is promised.
- UI: text is drawn at the phone's resolution (crisp). Full-screen UI pictures are 1280x720 sources imported at
  1024x576 (the 1024 size limit) and stretched to 2868 wide, a 2.8x magnification: soft.

## 2. Original versus imported textures

Measured with `texscan.py` and `texloss.gd` (scratch tools, section 12) over all 561 imported textures.

| Family | Source | Imported | Phone format | Notes |
|---|---|---|---|---|
| Knights (21 suits), enemy classes, bosses, dragons | 2048 x 2048 | **1024 x 1024**, mipmapped | ETC2 RGB8 colour and ORM, ETC2 RG11 normal | one texture set for the whole body |
| Weapons, shields (`w_*`, `s_*`) | 2048 x 2048 | 1024 x 1024 | same | |
| Environment kits (`env_*`, 70 sets) | 2048 x 2048 | 1024 x 1024 | same | |
| Future kit (`env_fu_*`, 11 sets) | 2048 x 2048 | 1024 x 1024 | **normal map as ETC2 RGB8** | not flagged as a normal map |
| Arena floors (9) | 1024 x 1024 | 1024 x 1024 | ETC2 | tiled every 4.5 m |
| Gear detail (`gear/tex`, 25) | 128 x 512, 256 x 256 | same, **uncompressed, no mipmaps** | RGB8 | shimmer when small on screen |
| Courtyard masonry, paving | none | none | none | drawn by a shader (section 8) |

Findings:

- **OURS.** `importer_defaults` sets `process/size_limit=1024`, so every 2048 source loses three quarters of its
  texels on import. Measured loss (PSNR against the 2048 source, higher is closer): knight colour 37.7 dB, knight
  normal 36.6 dB, gate colour 33.0 dB.
- **OURS (assets).** The bigger problem is what is in the sources. The generated (Tripo) textures are soft, blotchy
  paintings of a surface: no scratches, rivets, weave, pitting or edge wear at the scale of a centimetre. Halving them
  costs only about 37 dB because there is little fine detail to lose; the ORM maps lose almost nothing at 1024
  (46.6 dB) because they are flat patches. Picture: `marketing/graphics_audit/tex_source_vs_1024_vs_etc2.png`
  (left: 2048 source, middle: the 1024 import, right: what the phone loads; rows: knight colour, knight ORM, Sentinel
  colour; each a 256 px square of the source, enlarged twice). This is the main reason close shots look like
  AI-generated footage: the surfaces are AI-generated and carry no authored fine detail.
- **OURS (assets).** Texel density (texture pixels per metre of surface, measured from the meshes' UVs):

  | Model | UV use | At the imported 1024 | At the 2048 source |
  |---|---|---|---|
  | Knight (`knight_m_v4`, 1.85 m) | 44% | 360 px/m (3.6 px/cm) | 720 px/m |
  | Ashen Sentinel (taken as 2.6 m) | 34% | 143 px/m | 287 px/m |
  | Courtyard wall piece (4 m) | 51% | 65 px/m | 130 px/m |
  | Gate (8 m) | 54% | 42 px/m | 84 px/m |
  | Colossus (12 m) | 56% | 33 px/m | 66 px/m |

  On the phone a figure 2.5 m from the duel camera (54 degree lens) is drawn at about 520 screen pixels per metre, and
  a cinematic close-up at 0.8 m at about 1600. So the knight's texture is magnified 1.4x in a fight and 4.5x in a
  close-up; the Sentinel 3.6x in a fight. A current third-person game aims for about 1000 px/m on the hero and adds a
  tiling detail layer on top.
- **OURS.** 28 normal maps are not flagged as normal maps (`compress/normal_map=0`): the 11 future-kit sets (the
  kneeling colossus among them), `knight_m_v4`, `forgotten_monarch`, `merchant_v1`, the Witness's relic bone and the
  12 gear detail normals. They are stored as three-channel ETC2/DXT1 colour, the worst format for a normal map
  (blocky lighting on smooth curves): `knight_m_v4` normal 34.9 dB against 46 to 53 dB for the flagged ones.
- **OURS (assets).** Every generated ORM map has **no ambient occlusion**: the R channel is 0.99 to 1.00 everywhere
  (knights, Sentinel, classes, kit). The shaders do not read it as occlusion either (`pbr_clamp.gdshader` and
  `armor_part.gdshader` never write `AO`). Creases, armpits, the gaps between plates and the undersides of ledges get
  full ambient light.
- No sRGB mistakes found: colour is sampled as `source_color`, ORM and normal as linear, in both character shaders.
- Mipmaps are generated for everything except the gear detail textures.

## 3. Texture compression

- `rendering/textures/vram_compression/import_etc2_astc=true`, and every texture has `compress/high_quality=false`.
  In Godot 4 that means the phone copy is **ETC2**, not ASTC: ETC2 RGB8 (4 bits a pixel) for colour and ORM, ETC2 RG11
  (8 bits) for flagged normals. ASTC 4x4 (8 bits, much cleaner) is only made when `high_quality` is on. The desktop
  copy is DXT1 / RGTC.
- Measured against the uncompressed 1024 copy:

  | Texture | ETC2 (phone) | S3TC (desktop captures) |
  |---|---|---|
  | Knight colour | 38.7 dB | 34.9 dB |
  | Knight ORM | **27.9 dB** | 27.7 dB |
  | Female knight ORM | 29.7 dB | 29.1 dB |
  | Sentinel colour | 38.4 dB | 34.6 dB |
  | Sentinel normal (RG11) | 53.5 dB | 46.9 dB |
  | `knight_m_v4` normal (unflagged, RGB8) | 34.9 dB | 31.7 dB |

- **OURS.** The ORM maps compress badly (28 to 30 dB) because roughness and metal are unrelated channels packed in one
  4-bit block. The armour shader then multiplies the roughness error (`rough_gain` 1.7). On the plate this shows as
  4x4 pixel blocks and blotches in the highlights: one reason the metal looks patchy or "plasticky" up close.
- **OURS.** Colour at ETC2 4 bpp is acceptable (38 dB); ASTC 4x4 would be cleaner on gradients at twice the memory.
- **PHONE.** Memory is not the constraint it was assumed to be: all 561 phone textures total 446 MB on disk at 1024;
  the Courtyard sequence uses @@VMEM@@. An iPhone 17 Pro Max has 12 GB. Hero textures at 2048 and ASTC are affordable;
  2048 for every kit piece at once is not needed.
- **GODOT.** No limit here: ASTC (4x4 to 8x8), mip streaming aside, is all supported. Godot has no texture streaming,
  so everything a scene references is fully in memory; that caps how many 2048 sets one scene can hold, not whether
  the hero can have them.

## 4. Armour materials and reflections

Code: `src/fx/armor_part.gdshader`, `ArmorParts.FINISH*` (`src/chars/armor_parts.gd`), `src/fx/pbr_clamp.gdshader`
with `Look.SURFACE` for whole-suit models, `Arena._environment()` for what the metal reflects.

What the knight's plate is today (`FINISH_COAT`, the monochrome direction): every plate texel is replaced by one
colour (`coat_color` 0.42, 0.43, 0.45 sRGB, which is 0.15 linear), `coat_metal` 0.72, `coat_rough` 0.33 with
procedural variation, specular 0.42. The suit's own colour texture survives only as a 0.8 to 1.05 brightness
variation.

Why it reads pale, glossy or plasticky in some light:

1. **OURS. It is a 72% metal.** Real surfaces are metal (1.0) or not (0.0); in between is a blend of a grey painted
   surface and a dark mirror. With a dark base colour the diffuse part (28%) is a flat mid-grey that takes the flat
   ambient light, and the mirror part is weak (steel reflects about 55 to 60%, this reflects about 12%). Grey diffuse
   plus a weak highlight is how painted plastic renders. The earlier direction was softer still (metal 0.28).
2. **OURS. There is nothing to reflect.** `reflected_light_source = SKY` and there is not one `ReflectionProbe` in the
   project. Every metal surface, indoors or out, beside a wall or in a gateway, mirrors the same procedural sky
   gradient (blue above, pale horizon, darkened floor colour below). Metal looks like metal because it mirrors its
   surroundings; here it mirrors a gradient, so it reads as a pale sheen. In the Courtyard the horizon colour is
   `#c4d6e6`, nearly white: that is the pale cast on the plate.
3. **OURS (engine default on phones).** `reflection_size.mobile=128` and `ggx_samples.mobile=16`,
   `texture_array_reflections.mobile=false`: on the phone the sky's reflection is a 128 px cube map with fewer
   roughness steps (256 px on the desktop captures). Polished plate (roughness 0.33) shows it as a blur.
4. **OURS. Flat ambient light.** `ambient_light_source = COLOR`: one colour from every direction (Courtyard
   `#7e8ea6` at 0.95 against a sun of 2.1). The shaded side of the armour is a flat blue-grey with no shape in it.
5. **OURS (assets). No occlusion** (section 2): plates do not darken where they meet or overlap.
6. **OURS (assets). The generated roughness and metal maps are patchwork.** Median and spread measured:

   | Model | Roughness (5% .. 95%) | Metal (5% .. 95%) | Texels with metal > 0.5 |
   |---|---|---|---|
   | `knight_m_v4` | 0.46 .. 0.75 | 0.00 .. 0.98 | 44% |
   | `knight_f` | 0.37 .. 0.62 | 0.01 .. 0.95 | 62% |
   | Ashen Sentinel | **0.17 .. 0.39** | **0.11 .. 0.34** | 0% |
   | Enemy class (giant) | 0.53 .. 0.65 | 0.02 .. 0.06 | 0% |
   | Courtyard gate | 0.88 .. 0.98 | 0.00 .. 0.03 | 0% |

   The Sentinel is a glossy non-metal in its own maps (that is wet plastic); the knights are metal in patches that do
   not follow the plates. The shaders clamp and re-spread these values, which stops the worst (liquid chrome) but
   cannot put back a believable material: the material definition has to be authored.
7. **OURS. High-frequency procedural roughness.** The coat adds noise at 70, 260 and 300 cycles across the texture, a
   380-cycle weave on the undersuit and etched ripples at 520 to 900. With no temporal anti-aliasing, these sparkle
   when the figure is small or moving (section 6).
8. **GODOT (Mobile).** No screen-space reflections, no ambient occlusion pass, no global illumination. Reflection
   probes and baked lightmaps are supported and are the Mobile renderer's intended answer to 2, 4 and 5.

## 5. Lighting and shadows

Code: `Arena._environment()` and `Arena.THEMES` (the same rig everywhere), `court_route.gd` `setup()` for the
continuous Courtyard, the presets for shadow sizes. Documented in `docs/GRAPHICS_BIBLE.md`.

- Rig per scene: one shadow-casting sun, a flat ambient colour, in dark regions a shadowless fill from the camera's
  side, a shadowless rim from behind the foe, a shadowless 40 degree key spot that follows the fight, and local
  fire lights (shadowless). Everything is dynamic. Nothing is baked.
- Sun shadows: one cascade (`SHADOW_ORTHOGONAL`), 30 m (Courtyard road and duels; other arenas 40 to 70 m),
  blur 1.5. Map size 2048 on Balanced, 1024 on Performance, 4096 on High.

  | Preset | Map | Distance | Texel on the ground |
  |---|---|---|---|
  | Performance (phone default) | 1024 | 16 m | 1.6 cm |
  | Balanced | 2048 | 30 m | 1.5 cm |
  | High | 4096 | 30 m | 0.7 cm |

  Resolution near the camera is fine. The cost of one cascade is range: nothing beyond 30 m (16 m on the phone's
  default) casts or receives a sun shadow, so the far walls, towers and the colossus on the ridge are unshadowed
  shapes in flat light.
- **OURS (engine default on phones).** `soft_shadow_filter_quality.mobile=0` for both sun and positional shadows:
  on the phone shadows are drawn with the **hard** filter (one sample), on the desktop captures with Soft Low. The
  `shadow_blur = 1.5` the scenes set does nothing with the hard filter. Phone shadows have a stair-stepped edge that
  the captures do not show. @@HARD@@
- **OURS.** On Performance `shadow_atlas` is 0: spot and omni lights cast no shadows at all on a phone's first launch.
- **OURS.** No indirect light of any kind: no lightmaps, no probes; ambient is one flat colour, and the Courtyard's is
  bright (0.95 against a sun of 2.1). Shadows are filled to nearly half the lit level with a single blue-grey, so
  the picture has low contrast and no bounce colour: sunlit stone does not warm the shade next to it. This is the
  largest single lighting difference from a shipped Souls-style game, where every scene has baked or probe-based
  indirect light.
- **OURS.** No contact shadows and no occlusion. Feet, props and plinths meet the ground with only the sun's shadow;
  in shade (most of the Courtyard road) they have none, so figures and props look placed on the scene, not standing
  in it.
- **GODOT (Mobile).** SSAO, SSIL, SDFGI, VoxelGI, volumetric fog and screen-space reflections do not exist on the
  Mobile renderer. LightmapGI (baked direct and indirect light, with probes for moving figures) and ReflectionProbe
  do. A baked lightmap needs UV2 on the level's meshes; ours are built in code, so they would need unwrapping
  (`ArrayMesh.lightmap_unwrap`) and a bake step per section. That is real work, and it is Godot-only work (the
  engine-direction rule in CLAUDE.md applies).
- **PHONE.** Screen-space ambient occlusion and a second shadow cascade are affordable on an A19 Pro in engines that
  have them on their mobile path (Unreal's mobile renderer has both). Full real-time GI (SDFGI, Lumen) is not a
  realistic 60 fps phone feature at 3.8 megapixels.

## 6. Anti-aliasing

- MSAA: none on Performance (phone default), 2x on Balanced, 4x on High. Project default 2x.
- **GODOT (Mobile).** MSAA, FXAA and SMAA are available; TAA, FSR 2 and MetalFX Temporal are not. MSAA only smooths
  the edges of triangles. It does nothing for shimmer inside a surface: specular highlights on normal-mapped metal,
  alpha-cut foliage (the ivy, the grass), thin procedural lines.
- **OURS.** `texture_mipmap_bias = -0.6`: textures are sampled sharper than their correct mip level. That makes a
  still frame crisper and makes moving frames shimmer (stone grain, ivy, the armour's fine noise). Without TAA a
  negative bias has nothing to hide behind.
- **OURS.** Specular aliasing on the armour: roughness 0.33 with a normal map, plus the procedural high-frequency
  roughness of section 4.7, with the roughness limiter left at its default (on, amount 0.25, limit 0.18). The gear
  detail textures have no mipmaps at all.
- **OURS.** Alpha-cut ivy and grass alias at every preset; alpha-to-coverage (which lets MSAA smooth cut-outs) is not
  used.
- @@AA@@

## 7. Character model quality

| | Knights | Enemy classes | Ashen Sentinel |
|---|---|---|---|
| Triangles | 30k to 34k | 27k to 33k | 33k |
| Skeleton | 65 joints, 4 weights a vertex | same | same |
| Textures | one 2048 set (imported 1024) for the whole body | same | same |
| Normal map | yes (generated) | yes | yes |
| Tangents | none in the file; Godot computes them | same | same |
| LODs | Godot's automatic LODs; `lod_bias = 1.0` on the rig | same | same |

- **PHONE.** 31k triangles is in the right range for a phone hero (shipped mobile action games use 20k to 60k). The
  count is not the problem.
- **OURS (assets).** Where the triangles are is the problem. Generated meshes spread triangles evenly, with no edge
  loops at joints and no topology following the plates. Silhouettes are soft (rounded, melted edges where a
  modelled suit has hard creases), elbows, knees and shoulders collapse or stretch when bent because the automatic
  rig's four weights have no geometry to bend, and fingers are fused. This is what "looks AI-generated" is in a
  still.
- **OURS (assets).** One texture set for a whole body gives 360 px/m (section 2). Head and helm, which the camera
  favours, get the same density as a shin.
- **OURS.** No per-character ambient occlusion, no cavity detail, no detail normal layer (a small tiling texture of
  brushed steel, leather or cloth weave multiplied over the generated maps is the standard cheap fix and costs one
  texture sample).
- **GODOT.** Nothing here is an engine limit. Skinning is 4 or 8 weights, normal maps, LODs: all normal.

## 8. Environmental geometry

- The continuous Courtyard is built in code (`court_route.gd`, `court_dress.gd`: `SurfaceTool` meshes and
  `MultiMesh` scatter) and textured by a shader (`court_stone.gdshader`): courses, blocks, bevels, joints, moss,
  stains and puddles are computed per pixel on flat faces. The only image is a rock grain (`floor_roost`, 1024 px
  every 8 m, about 120 px/m). The older duel arenas use 256 px noise textures tiled every 2.9 m (about 90 px/m) and
  generated kit props.
- **OURS.** Walls are flat planes with a drawn block pattern. The joints have no depth: no geometry, no parallax, no
  displaced silhouette. A wall's edge against the sky is a ruled line, and a corner shows the courses as a printed
  pattern. Up close and at glancing angles this reads as a prototype ("greybox with a brick shader"), however good
  the pattern is. Picture: @@ENV@@
- **OURS.** Procedural patterns are too regular: equal block sizes and a visible repeat in the stains, and the ivy
  is flat cards that read as a pattern beyond about 15 m (already in the phone build notes).
- **OURS (assets).** Kit props (statue, tower, wall, gate, tree, rubble) are generated meshes of 9k to 9.6k triangles
  each with the same soft surfaces as the characters and 42 to 65 px/m of texture. Scaled up to building size they
  are the blurriest things in a frame.
- Counts in the sequence: @@COST@@
- **PHONE.** 240k to 550k primitives a frame is modest. There is room for several times the geometry: real stone
  blocks at the edges, sculpted trims, broken silhouettes.
- **GODOT.** No Nanite-style virtual geometry and no built-in tessellation or parallax occlusion on Mobile beyond the
  standard material's height mapping. Authored modular kits (meshes with baked normal maps, as every shipped
  Souls-style game uses) work exactly as in any engine.

## 9. Camera movement and composition

Code: `src/combat/cam_director.gd` (duels), `src/ui/explore.gd` (the road), `docs/CAMERA_BIBLE.md`.

- Lenses: 54 degrees in a fight (60 for giants), 46 to 50 on the road, 32 to 56 in cinematic shots. Movement is
  eased (exponential, critically damped turn in rolls), cuts only in intro, finisher and death, with a keep-out
  distance and a keep-in-frame rule. This part is designed and measured more carefully than anything else in the
  renderer.
- **OURS.** No depth of field anywhere (no `CameraAttributes` in the project). The Mobile renderer supports it.
  Close-ups and dialogue shots show the soft generated background as sharply as the subject, which removes the
  one cheap tool that hides weak scenery and makes a shot look photographed. It is also why close shots show the
  texture magnification of section 2 so plainly.
- **OURS.** No motion blur (not available on Mobile in 4.6 without a custom effect), no film grain, no vignette,
  no camera exposure adaptation between dark interiors and the sunlit yard (exposure is set per scene by hand).
- **OURS.** The low flank camera puts a cropped knight in the left foreground at 1 to 2.5 m: the composition that
  shows the hero's texture at its largest magnification, every frame of every fight.
- **GODOT.** Nothing here is an engine limit except motion blur.

@@FOOTAGE@@

@@IPHONE@@

@@TOOLS@@

@@CLASS@@
