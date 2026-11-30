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

In order of how much each costs the picture:

1. **OURS (assets): the art is generated, and it shows.** Characters, props and their textures are AI-generated
   meshes and paintings with no authored fine detail, no occlusion and patchwork material maps; the Courtyard is flat
   planes with a drawn stone pattern. No renderer setting adds detail that is not in the assets: the maxed desktop
   renders in section 10 are sharper and better lit, and still show clay-like plate and printed walls. This is where
   "AI-generated video" and "unfinished prototype" come from.
2. **OURS: there is no indirect light, occlusion or real reflection.** One sun, one flat ambient colour, metal that
   mirrors a sky gradient. Godot's Mobile renderer has no screen-space or real-time versions of these, but it does
   have the baked ones (occlusion in textures, reflection probes, lightmaps) and we use none of them.
3. **OURS: the phone is set softer than it needs to be.** A first launch runs at three-quarter resolution with a
   bilinear stretch, no anti-aliasing and hard-edged shadows; textures are halved on import and stored in the lowest
   quality format (ETC2 4-bit); 28 normal maps are stored as colour.
4. **GODOT (Mobile renderer):** no TAA, no FSR 2 / MetalFX Temporal, no SSAO, SSR, SDFGI or volumetric fog. This
   matters, but less than 1 to 3: it is the difference between sets B and C in section 10.
5. **PHONE:** not the limit today. The game uses about 0.8 GiB and held 60 fps in the one device sample
   (`docs/DEVICE_PERF.md`); scenes are 280k to 550k primitives and under 270 draw calls. The phone can afford native
   resolution, MSAA, larger hero textures in ASTC and several times the geometry. It cannot afford real-time global
   illumination at its resolution in any engine.

The top ten fixes are in section 14 and the bottom line in section 15.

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
  (about 280k to 550k primitives, under 270 draw calls). It has to be measured (section 11) before it is promised.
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
  `knight_m_v4` is the male knight on screen in the section 10 sequence.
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
  the Courtyard sequence uses 194 MB of video memory at 1280 x 720, of which only 48 MB is the 88 textures the scene refers to. The one device sample (`docs/DEVICE_PERF.md`) measured an app footprint of about 800 MiB. Hero textures at 2048 and ASTC are affordable;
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
  the captures do not show. Measured on the RTX at 1080p with `--gfx=soft:0`: 2.3% of the frame changes visibly; shadow edges are stair-stepped and surfaces at a shallow angle to the sun (the shield's face) show shadow noise. Picture: `marketing/graphics_audit/shadow_filter_soft_vs_hard.jpg`.
- **OURS.** On Performance `shadow_atlas` is 0: spot and omni lights cast no shadows at all on a phone's first launch.
- **OURS.** No indirect light of any kind: no lightmaps, no probes; ambient is one flat colour (the Courtyard's is
  `#7e8ea6` at 0.95, about 15% of the sunlit level). Everything in shade gets exactly that blue-grey from every
  direction, so shade has no shape and no bounce colour: sunlit stone does not warm the wall next to it, a passage
  is as bright inside as at its mouth. Set C in section 10 shows the same frames with indirect light. This is the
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
- TAA was tried on Forward+ (section 10, set C): in stills it is slightly softer than MSAA 4x and otherwise the same; what it buys is stability in motion, which needs the films that are still to come.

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
  modelled suit has hard creases), the automatic rig bends limbs that have no edge loops to bend along, and the
  hands are closed mitten shapes (`marketing/knight_v4/pelvis_closeup_front_side_back.jpg` shows all three). This is
  what "looks AI-generated" is in a still. The Gate Colossus in section 10 is the plainest case: a 31k triangle
  figure that reads as unpainted clay in every set.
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
  the pattern is. Picture: `marketing/graphics_audit/a1080/a1080_30.0.jpg` (the winch yard as shipped) and `c_max1440/c_max1440_30.0.jpg` (the same view with every desktop effect on: better lit, the same flat walls).
- **OURS.** The pattern is regular (one running bond of similar blocks on every wall), battlements and broken
  edges are stepped cubes, the hillside is a smooth untextured slope, and the ivy is flat cards that read as a
  pattern beyond about 15 m (already in the phone build notes).
- **OURS (assets).** Kit props (statue, tower, wall, gate, tree, rubble) are generated meshes of 9k to 9.6k triangles
  each with the same soft surfaces as the characters and 42 to 65 px/m of texture. Scaled up to building size they
  are the blurriest things in a frame.
- Counts in the sequence: 269 visible meshes, 509k triangles at full detail, 337k to 396k primitives drawn a frame (shadow pass included), 182 to 264 draw calls. The heaviest single meshes are the Gate Colossus (`cls_giant`, 31k), the knight's undersuit (22.7k), six rubble piles (9.6k each) and three statues (9.1k each): the generated props, not the castle.
- **PHONE.** 280k to 550k primitives a frame is modest. There is room for several times the geometry: real stone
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

## 10. Hardware footage: the same sequence on the shipped settings, Mobile maxed and Forward+ maxed

Sequence: `--screen=routewalk --from=3 --until=5 --fight --bot=3 --body=m --want=4:gate_colossus` (the winch yard,
the winch, the walk through the gate passage, the Gate Colossus met and fought there). Rendered on the owner's RTX
laptop by the worker at commit `28b59cf`, 30 fps fixed, stills at 6, 20, 30, 42, 50, 56, 62, 70 and 80 s.
Everything is in `marketing/graphics_audit/`.

| Set | Renderer and settings | Output | Wall s per game s | Video memory | Primitives a frame | Folder |
|---|---|---|---|---|---|---|
| A | Mobile, as shipped (Balanced: MSAA 2x, sun map 2048, one cascade) | 1280 x 720 | 0.30 | 193 MB | 337k | `a720/` |
| A | the same | 1920 x 1080 | 0.32 | 293 MB | 384k | `a1080/` |
| phone | Mobile, Performance (the phone's first launch: 0.75 scale, no MSAA, 16 m shadows) | 2564 x 1320 (asked 2868) | 0.39 | 266 MB | 278k | `phone_q0/` |
| phone | Mobile, High (1.15 scale, MSAA 4x) | 2564 x 1320 | 0.38 | 509 MB | 436k | `phone_q2/` |
| B | Mobile maxed: High, MSAA 4x, sun map 8192, 4 cascades to 120 m, soft filter Ultra, 16x anisotropic, full model detail | 2560 x 1440 | 0.94 | 629 MB | 821k | `b1440/` |
| B | the same with MSAA 8x | 2564 x 1570 (asked 3840 x 2160) | 0.92 | 858 MB | 813k | `b4k/` |
| C | Forward+ with the shipped settings (the renderer alone) | 1920 x 1080 | 0.37 | 347 MB | 384k | `c_plain1080/` |
| C | Forward+ maxed: B plus SSAO, SSIL, SSR, SDFGI, volumetric fog, debanding | 2560 x 1440 | 1.11 | 1548 MB | 821k | `c_max1440/` |
| C | the same with TAA instead of MSAA | 2560 x 1440 | 1.10 | 1347 MB | 821k | `c_taa1440/` |
| A | Mobile 1080p with the phone's hard shadow filter | 1920 x 1080 | n/a | 293 MB | n/a | `a1080_hardshadow/` |

"Wall s per game s" is the whole job (start-up and loading included) over 80 s of game time; the cheap sets run at
about 100 frames a second and are limited by the game's own work, not the graphics card, so the table does not show
how much faster the card could go. Counters are the engine's at t = 30 s. `jobs.txt` has the raw job list.

Pictures:
- `sheet_<t>.jpg`: all sets, whole frame, one sheet per moment. `sheet_30.0.jpg` (the winch yard) and
  `sheet_62.0.jpg` (the gate passage, the Colossus ahead) line up best between sets; from the fight on (70, 80) the
  runs differ, because the fight is not frame-identical between runs.
- `crop_<t>.jpg`: the same part of the frame from each set at that set's own pixels, enlarged without smoothing.
- `shadow_filter_soft_vs_hard.jpg`: the desktop's shadow filter against the phone's (section 5).
- `tex_source_vs_1024_vs_etc2.png`: section 2.
- Short films, **software renderer, not the RTX** (see below): `duel_sw_a_shipped.mp4`, `duel_sw_b_mobile_max.mp4`,
  `duel_sw_c_fplus_max.mp4` and `duel_sw_abc_side_by_side.mp4`: seven seconds of the Gate Colossus duel
  (`--demo=gate_colossus --skip_intro --bot=3 --body=m`) at 1280 x 720 on A, B and C. The three runs are
  frame-identical in content, so the side-by-side is a true comparison. Cost on the cloud's software renderer:
  13.4, 35.7 and 54.9 wall seconds per game second (361, 1102 and 1718 ms a frame); video memory 124, 184 and 682 MB.

What the pictures show:

1. **A against B (settings alone): small.** At the same output size B has cleaner edges, sharper distant shadows
   and shadows on the far walls. The stone, the plate and the Colossus look the same. Mobile "maxed" costs three times
   the frame time and three times the video memory for a picture most people would not tell from A on a phone.
2. **A at 720p against A at 1080p and the phone presets: resolution is most of "crisp".** The 720p frame that nearly
   every review has used holds a quarter of the phone's pixels. The Performance crop is visibly softer than High, and
   it loses the shade beyond 16 m: in `crop_30.0.jpg` the paving through the gate is sunlit on Performance and
   shaded on every other set.
3. **Forward+ with the shipped settings against A: no visible difference.** The renderer is not the gain; its extra
   passes are.
4. **B against C: this is what Godot's Mobile renderer cannot do.** With SSAO, SSIL and SDFGI the passage is dark
   where it should be, the shaded side of a wall is darker at its foot and in its corners, sunlit paving throws warm
   light onto the stone beside it, and the fog has depth. The frame reads as a place with light in it; A and B read
   as evenly lit models. It costs 2.5 times B's video memory at 1440p (1.5 GB) and is the heaviest set.
5. **What no set fixes.** In C at 1440p the walls are still flat faces with drawn blocks and cube-stepped crenels,
   the Gate Colossus is still an even grey figure with no surface detail, the knight's plate still has soft, melted
   edges, and the ivy is still flat cards. Better light makes these clearer, not better. That is the asset limit.
6. TAA against MSAA in stills: slightly softer, no other difference. Its gain is in motion (shimmer), which needs
   the films.

Not done, and why:
- **RTX films of the road sequence.** The worker on the laptop is running a copy of `hr_worker.py` from before its
  self-restart existed, so it does not pick up new options, and its FFmpeg cannot encode AAC: every film since
  02:50 UTC has failed at the encode, this audit's 720p film included (it rendered in 66 s, 0.57 wall s per game s,
  and was then lost). The Forward+ stills were made through the worker's plain "godot" job kind, which the running
  copy does support. The fix is committed (a film is now kept without sound). **The owner needs to stop the worker
  and start it again once** (`docs/REMOTE_RENDER_SETUP.md`, step 6); then:
  ```sh
  S="--screen=routewalk --from=3 --until=5 --fight --bot=3 --body=m --want=4:gate_colossus"
  M="sun:8192,splits:4,sdist:120,atlas:8192,aniso:16,soft:5,lod:0"
  python3 tools/hr_jobs.py submit ga_a1080_film --frames 3500 --res 1920x1080 --crf 23 --tag rtx -- $S
  python3 tools/hr_jobs.py submit ga_b1080ss_film --frames 3500 --res 1920x1080 --crf 23 --tag rtx -- $S --quality=2 --gfx=scale:2.0,msaa:4,$M
  python3 tools/hr_jobs.py submit ga_c1080ss_film --frames 3500 --res 1920x1080 --crf 23 --tag rtx --method forward_plus -- $S --quality=2 --gfx=scale:2.0,msaa:4,$M,ssao,ssil,ssr,sdfgi,volfog,deband
  python3 tools/gfx_audit_collect.py        # when they are done: copies films and stills into marketing/graphics_audit/
  ```
  (B and C at 1080p with a 3D scale of 2.0 are rendered at 3840 x 2160 inside and shown at 1080p.)
- **True 4K and 2868 x 1320 stills.** The laptop's screen is 2560 x 1600 and Windows clamps the game window to it:
  the 3840 x 2160 job came back at 2564 x 1570 and the phone-sized ones at 2564 x 1320. The phone presets were
  therefore rendered 11% narrower than the phone; the scale and anti-aliasing are the phone's.
- **The iPhone itself:** section 11.

## 11. The iPhone side: steps for the owner's Mac session (not run)

Goal: the same sequence, on the iPhone 17 Pro Max, on each preset, as a screen recording plus frame times.
`docs/DEVICE_PERF.md` (2026-11-29) is the first look this builds on: it measured 59.7 fps and about 800 MiB in
ordinary play, and found that arguments given to `devicectl ... launch` after `--` did not reach the game.

Two things were added for this (both do nothing in a normal launch):
- **A one-shot argument file** (debug builds only, `src/main.gd`): if `Documents/dev_args.txt` exists in the app's
  container, the game reads its dev arguments from it and deletes it. The next launch is an ordinary one. The dev
  screens use their own save folder (`hollow_reign_dev...` in the cache), so the owner's save is not touched.
- **`--gfx=perf`** (`src/dev/gfx_dev.gd`): prints one `GFXPERF` line every two seconds with the real frame interval
  (average, worst, frames over 20 ms), the 3D resolution and scale, MSAA, draw calls, primitives and video memory.

Steps. Run them only when the owner says the phone is free: each launch closes the game if it is open.

1. Update and build as in `docs/IPHONE_BUILD_3.md` sections 1 to 3, keeping the existing signing values, with a
   **debug** export (the argument file is ignored by release builds). From a terminal, as on 2026-11-29:
   ```sh
   cd ~/Developer/auto && git pull --ff-only origin claude/hollow-reign-game-dev-srhrwr
   cd hollow-reign && tools/mac_import.sh
   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-debug "iOS" ~/hr-build/HollowReign.ipa
   xcrun devicectl list devices                      # note the iPhone's identifier
   xcrun devicectl device install app --device <ID> ~/hr-build/HollowReign.ipa
   ```
   Do not commit `export_presets.cfg` or `project.godot`. Check free disk space first (the last trace filled the disk).
2. For each preset `Q` in 0 (Performance, the phone's default), 1 (Balanced), 2 (High):
   ```sh
   echo "--screen=routewalk --from=3 --until=5 --fight --bot=3 --body=m --want=4:gate_colossus --quality=Q --gfx=perf" > /tmp/dev_args.txt
   xcrun devicectl device copy to --device <ID> --domain-type appDataContainer \
     --domain-identifier com.hollowreign.game --source /tmp/dev_args.txt --destination Documents/dev_args.txt
   xcrun devicectl device process launch --device <ID> --terminate-existing --console com.hollowreign.game 2>&1 | tee ~/hr-build/phone_qQ.log
   ```
   The sequence plays by itself for about two minutes (the winch, the walk to the gate, the Gate Colossus fight)
   and the game quits at the next stop. The log should contain `GFXDEV`, `ROUTEWALK` and `GFXPERF` lines. If it has
   none, the file was not read: check with `xcrun devicectl device info files --device <ID> --domain-type
   appDataContainer --domain-identifier com.hollowreign.game` that `Documents/dev_args.txt` arrived (Godot's
   `user://` is the container's `Documents` folder), and that the build is a debug build.
   First try without the file, in case arguments do arrive when Godot's `++` separator is used instead of `--`
   (`devicectl` may have swallowed the `--`): `... launch --console com.hollowreign.game ++ --screen=routewalk ...`.
3. Recording, while step 2 plays: QuickTime Player > File > New Movie Recording > the arrow beside the record button
   > Camera: the iPhone, Quality: Maximum. That records the phone's screen at its own resolution over the cable, on
   the Mac, with no encoder running on the phone. (The phone's own Control Centre recording works too but costs frame
   time; say which was used.) Save as `~/hr-build/phone_qQ.mov`.
4. Frame time and heat, attached and without launching, for the same two minutes (no GPU instrument: small trace):
   ```sh
   xcrun xctrace record --device <ID> --template "Activity Monitor" --instrument "Thermal State" \
     --instrument "Display" --attach HollowReign --time-limit 130s --output ~/hr-build/phone_qQ.trace
   ```
   `GFXPERF` gives the game's own frame interval; the Display instrument gives presented frames and hitches, as in
   `DEVICE_PERF.md`. The frame interval cannot go below the display's refresh (8.3 ms at 120 Hz, 16.7 ms at the
   game's 60 fps cap), so for head-room also record once with Settings > Developer > Graphics HUD on, which shows
   GPU time per frame.
5. Bring back: the three logs, three recordings (or 20 s cut from each: `ffmpeg -ss 60 -t 20 -i phone_q1.mov -c copy
   phone_q1_fight.mov`), one still from each at the same moment of the fight, and the trace summaries. Put stills and
   short clips in `hollow-reign/marketing/graphics_audit/phone/` and the numbers in this file's section 10 table.
6. What to look at, against the RTX stills in section 10: the knight's plate in the fight (blotches, pale sheen),
   shadow edges under the fighters (hard filter), the masonry at a glancing angle, the ivy and grass in motion
   (shimmer), and whether Performance (0.75 scale, no MSAA) is visibly softer than Balanced on the phone's own screen.

## 12. Tools added for this audit

- `tools/hr_worker.py`, `tools/hr_jobs.py`: a job may carry `"method": "forward_plus"` (`--method forward_plus`) and
  `"engine_args"` (`--engine "..."`); `--crf` sets a film's quality. Default unchanged (Mobile). A film is now kept
  without sound when the machine's FFmpeg cannot encode AAC (five films had failed on that).
- `src/dev/gfx_dev.gd`, hooked from `src/main.gd` only when `--gfx=` is given:
  `--gfx=scale:1.5,msaa:8,sun:8192,splits:4,sdist:120,atlas:8192,aniso:16,lod:0,soft:5,fxaa,taa,deband,ssao,ssil,ssr,sdfgi,volfog,perf`.
  Each key overrides one image setting for that run; nothing is saved; without the flag nothing runs.
- `user://dev_args.txt` (debug builds, read once and removed): dev arguments for a phone launch (section 11).
- Scratch scripts used for the tables (not committed; they are short and can be rewritten from the descriptions):
  `texscan.py` reads every texture's `.import` and the header of its imported `.ctex` (source size, imported size,
  format, mipmaps, flags); `texloss.gd` compares a source image with its 1024 copy and with the ETC2 and S3TC copies
  (PSNR, and the crops in the picture); `glbscan.py` counts triangles, joints and maps per GLB and measures texel
  density from the UVs.
- Worker limits found: the RTX worker ran one job at a time behind 31 queued jobs from other passes; a job pinned to
  an older commit brings that commit's `hr_worker.py` with it, so a worker option exists only from the commit that
  added it.
- `tools/gfx_audit_collect.py`: fetches the audit's results from the queue and builds `marketing/graphics_audit/`
  (stills as JPEG per set, films, the sheets and crops, `jobs.txt`).
- Forward+ on a worker that predates `"method"`: a job of kind `godot` with
  `"godot_args": ["--rendering-method", "forward_plus"]` (the later option wins) and the game arguments
  `--shots=../../tmp/<job id>/shots --at=... --name=...` (the worker sends back any PNG in that folder).

## 13. Every finding, classified

Gain is the expected visual gain on the phone (large, medium, small). Cost is our work plus what it costs the phone.
"Carries over" says whether the work survives a move to Unreal (the engine-direction rule in `CLAUDE.md`).

| # | Finding | Class | Fix | Gain | Cost | Carries over |
|---|---|---|---|---|---|---|
| 1 | Phone starts on Performance: 0.75 scale, bilinear, no MSAA, no positional shadows, 16 m sun shadows | OURS | Start the 17 Pro Max class on Balanced (native, 2x MSAA); keep Performance for older phones | large | one line, after one device measurement; phone: 1.8x the pixels plus MSAA | no (setting) |
| 2 | Hard shadow filter on phones (`soft_shadow_filter_quality.mobile=0`) | OURS (engine default) | Set the `.mobile` values to Soft Low | medium | one project setting; phone: a few shadow samples a pixel | no |
| 3 | Sky reflection 128 px, 16 samples on phones | OURS (engine default) | `reflection_size.mobile=256`, `ggx_samples.mobile=32` | small alone | one setting; phone: small | no |
| 4 | No reflection probes: metal mirrors a sky gradient everywhere | OURS | One box `ReflectionProbe` per arena and per Courtyard section (update once) | large for armour | a day; phone: one cube map a probe, one extra lookup | idea yes, nodes no |
| 5 | No ambient occlusion anywhere (maps are white, shaders ignore AO, no SSAO on Mobile) | OURS (assets) + GODOT | Bake AO into the ORM red channel offline (Blender, per model) and write `AO` in the two shaders | large | tool script and a re-export of about 40 models; phone: free | **yes** |
| 6 | No indirect light: flat ambient colour | OURS + GODOT (no real-time GI on Mobile) | Per-scene ambient from the sky (`AMBIENT_SOURCE_SKY`) now; baked `LightmapGI` for arenas later | large | sky ambient: minutes, needs a look pass. Lightmaps: days, Godot-only, needs UV2 on code-built meshes | no |
| 7 | Plate is a 72% metal with one flat colour | OURS | Metal 1.0 on plate with a steel base colour (about 0.55 linear), dielectric trims; needs 4 and 5 to look right | large | a material pass with the owner's eye; phone: free | values yes |
| 8 | Generated colour, roughness and metal maps are soft patchwork with no fine detail | OURS (assets) | Tiling detail layer (steel, leather, cloth: albedo variation and normal) blended by material mask; or authored textures | large | detail layer: two days, one extra texture read; authored: artist time or paid assets | **yes** |
| 9 | 2048 sources imported at 1024 | OURS | Raise the limit to 2048 for the two knights, the equipped suit, the Sentinel and the current boss | medium (small until 8 is done) | import settings; phone: about +16 MB a model in ASTC | **yes** |
| 10 | ETC2 4 bpp, ORM at 28 dB | OURS | `high_quality` (ASTC 4x4) on hero textures; split or ASTC the ORM | medium on plate | import settings, re-import; phone: 2x the memory of those textures | idea yes |
| 11 | 28 normal maps stored as colour | OURS | Flag them (`compress/normal_map=1`) | medium on those models (colossus, `knight_m_v4`, Monarch) | import settings | n/a |
| 12 | Mip bias -0.6 with no temporal AA: shimmer | OURS | Bias 0 (or -0.25) | medium in motion, slightly softer stills | one setting | no |
| 13 | High-frequency procedural roughness and weave on the plate | OURS | Fade them with distance (`fwidth`), mipmaps on gear detail textures | medium in motion | an afternoon in one shader | no (shader) |
| 14 | Ivy and grass cut-outs alias | OURS | Alpha-to-coverage with MSAA, or alpha hash | small to medium | a material flag; needs MSAA on | no |
| 15 | No TAA, FSR 2 or MetalFX Temporal | GODOT (Mobile) | None on Mobile. Forward+ has them | medium | Forward+ on a phone: unmeasured, heavy | Unreal has TAA/TSR on mobile |
| 16 | No SSAO, SSIL, SSR, SDFGI, VoxelGI, volumetric fog | GODOT (Mobile) | None on Mobile; bake instead (5, 6) and use probes (4) | large in total | see 4 to 6 | Unreal mobile has SSAO and SSR-lite |
| 17 | One shadow cascade, 30 m (16 m on Performance) | OURS | Two cascades to 80 m on Balanced and up | medium in wide Courtyard views | settings; phone: the shadow pass again for the far split | no |
| 18 | No contact shadows under feet and props in shade | OURS + GODOT | A soft blob decal under each fighter and large prop; AO bake (5) | medium | half a day; phone: a decal each | idea yes |
| 19 | Generated character meshes: soft silhouettes, even triangles, no edge loops at joints, mitten hands | OURS (assets) | Authored or cleaned-up meshes for the two knights and the Sentinel first | large | artist time or purchased base meshes; no phone cost | **yes** |
| 20 | One texture set a body, 360 px/m | OURS (assets) | Separate head/helm set, or 2048 (9) | medium in close-ups | asset work | **yes** |
| 21 | Courtyard masonry is flat planes with a drawn pattern; stepped-cube crenels | OURS | A small authored modular stone kit (blocks, trims, broken edges, arches) with baked normals, placed by the same layout code | large | the biggest item: days of modelling or a bought kit; phone has room (4x geometry) | **yes** |
| 22 | Kit props at 33 to 65 px/m | OURS (assets) | Detail layer (8), or do not scale generated props to building size | medium | with 8 | **yes** |
| 23 | No depth of field in close shots and dialogue | OURS | `CameraAttributesPractical` far blur in cinematic and dialogue shots only | medium, cheap | hours; phone: one blur pass in those shots | idea yes |
| 24 | Bright pale fog over the far keep | OURS | Lower fog light energy, add height falloff, aerial tint | small to medium | a look pass (another agent owns the Courtyard look) | values yes |
| 25 | Review clips at 540p, CRF 28 | OURS (process) | Material review on 1080p or phone-resolution stills from the RTX worker (now possible with `--res`) | changes what is judged, not the game | none | n/a |
| 26 | UI art imported at 1024 x 576 and stretched 2.8x | OURS | No size limit on full-screen UI art; 2x sources | small | import settings | yes |
| 27 | Texture memory on the phone | PHONE | Not a limit at this content size (446 MB for everything at 1024; about 800 MiB app footprint measured in play) | n/a | watch after 9 and 10 | n/a |
| 28 | 3.8 megapixels at 60 fps with MSAA | PHONE | Likely fine for this scene size on an A19 Pro; measure (section 11) | n/a | n/a | n/a |
| 29 | Real-time global illumination at phone resolution | PHONE | Not at 60 fps on any engine today; bake | n/a | n/a | n/a |

## 14. Top ten fixes, by visual gain for the cost

Numbers in brackets are rows of the table in section 13. None of these has been applied: shipped visual settings
need the coordinator's approval, and several touch files other passes own.

| Rank | Fix | Gain | Cost | Where |
|---|---|---|---|---|
| 1 | Phone starts on Balanced: native 2868 x 1320, 2x MSAA, positional shadows, 30 m sun shadows [1] | large | one line, after the device run in section 11 confirms the frame time | `Game.default_quality` |
| 2 | Soft shadow filter and 256 px reflections on phones [2, 3]; flag the 28 normal maps [11] | medium | three project settings and 28 import files; minutes plus a re-import | `project.godot`, `.import` |
| 3 | Bake ambient occlusion into every character and prop's ORM red channel and use it in the two shaders [5] | large | one offline tool script (Blender), re-export of about 40 models; free on the phone | assets, `pbr_clamp.gdshader`, `armor_part.gdshader` |
| 4 | Reflection probes per arena and per Courtyard section, and ambient light from the sky instead of one colour [4, 6] | large for armour and for shade | a day, then a look pass | `Arena._environment`, the Courtyard (owned by the art pass) |
| 5 | Make the plate a real metal: metal 1.0 with a steel base colour, non-metal trims; after 3 and 4, or it will read as chrome again [7] | large | a material pass with the owner | `ArmorParts.FINISH_COAT` |
| 6 | Tiling detail layer on characters and kit props: brushed steel, leather, cloth, stone at 5 to 10 cm repeat, masked by the material map [8, 22] | large in fights and close-ups | two days; one extra texture read | the two character shaders, `court_prop.gdshader` |
| 7 | 2048 and ASTC for what the camera is close to: both knights, the equipped suit, the current foe [9, 10] | medium | import settings; about +30 MB a figure | `.import` |
| 8 | Stop the shimmer: mip bias 0, distance fade on the plate's fine noise, mipmaps on gear detail, alpha-to-coverage on ivy and grass [12, 13, 14] | medium in motion | an afternoon | `project.godot`, shaders |
| 9 | Depth of field in close-ups and dialogue; two shadow cascades to 80 m; blob shadows under figures in shade [23, 17, 18] | medium | a day | cameras, `Arena`, presets |
| 10 | An authored modular stone kit for the Courtyard, and authored (or cleaned-up) meshes for the two knights and the Sentinel [21, 19] | the largest of all | the most expensive: artist time or bought assets, which needs the owner (budget) | assets |

Ranks 1, 2, 7 and 8 are settings. Ranks 3, 5, 6 and 10 live in assets and data and carry over to Unreal. Rank 4 and
the lightmap route are Godot-specific work.

## 15. Bottom line

What makes a Souls-style game look professionally made, and where each can come from:

| Ingredient | Godot Mobile on the phone | Needs Forward+ on the phone | Needs Unreal | Needs better assets |
|---|---|---|---|---|
| Sharp, stable image (native resolution, edges and shimmer under control) | native + MSAA: yes. Temporal AA: no | TAA, FSR 2, MetalFX Temporal | temporal AA on its mobile renderer | |
| Believable materials (metal that is metal, leather, cloth, stone with fine detail) | yes, fully | | | **yes: this is authored, in any engine** |
| Grounding: occlusion and contact shadow | baked into textures and lightmaps: yes. Screen-space: no | SSAO, SSIL | mobile SSAO | baked AO is an asset step |
| Indirect light and bounce colour | baked lightmaps and probes: yes. Real-time: no | SDFGI or VoxelGI (too heavy for 60 fps at phone resolution) | baked lighting on mobile as well; Lumen is not a phone feature | |
| Reflections that show the place | reflection probes: yes. SSR: no | SSR | probes; screen-space options on high-end devices (to check in the prototype) | |
| Atmosphere (depth haze, light shafts) | depth and height fog, cards for shafts: yes. Volumetric fog: no | volumetric fog | mobile has height fog, not full volumetrics | |
| Geometry with real silhouettes | yes; the phone has room for several times today's triangle count | | Nanite is not something to count on on an iPhone | **yes: authored kit and characters** |
| Characters that hold up close | yes | | | **yes: modelled topology, hand-made or cleaned textures, 2K+ sets** |
| Cinematic camera (depth of field, grain, exposure) | depth of field, glow, grade: yes. Motion blur: no | motion blur by custom effect | built in | |
| Animation quality | not covered here (another pass) | | | |

Honest reading:

- **Most of the gap is ours, and most of that is assets.** If the game were moved to Unreal tomorrow with the same
  generated meshes and textures, it would still look generated. If the assets were authored to a professional
  standard, Godot's Mobile renderer with baked occlusion, probes and lightmaps would show them well: that is how
  shipped mobile games in every engine are lit.
- **What Godot's Mobile renderer cannot give at all** is temporal anti-aliasing and the screen-space and real-time
  lighting passes. Section 10's set C shows how much those add to the same assets: contact darkening and bounce
  light, which baking gives too; a steadier image, which it does not.
- **Forward+ on the phone** is technically possible in Godot 4.6 on Metal and would bring TAA, SSAO and SSR. Nothing
  about its frame time on an iPhone is known; on the RTX laptop it costs 1.11 wall seconds per game second against 0.94 for Mobile maxed at 2560 x 1440, and 1.5 GB of video memory against 0.6 GB. It is a measurement to make
  (one build with the renderer switched, the section 11 steps), not something to plan on.
- **Unreal** would bring a mobile renderer with temporal upscaling, mobile SSAO, a mature baked-lighting pipeline
  and material tooling. It would not bring Lumen or Nanite to an iPhone, and it would not fix generated assets. The
  comparison prototype in `docs/UNREAL_MIGRATION.md` should use the same assets in both engines, otherwise it
  measures the assets and not the engine.
- **The cheapest large step** is ranks 1 to 5: settings, baked occlusion, probes, and an honest metal. They cost days,
  not weeks, most of it carries over, and they address the two things the owner named: crispness (1, 2) and the
  plastic, pale plate (3, 4, 5). The step that changes "prototype" into "game" is rank 10, and it needs artist-made
  geometry.

## 16. The phone settings and texture import pass (fixes 1, 2, 7 and 8, settings side)

Applied on 2026-11-30 in commits `2a0c232` (settings), `6ffc09d` (imports) and `b0a7954` (probe atlas). The baked
occlusion, the materials, the probes and the sky light (fixes 3 to 6) are the materials pass's and are not described
here. Nothing below has run on an iPhone: the pictures and counters are from the cloud's software renderer and the
texture figures are computed from the phone's own formats. Frame rate on the phone is not known.

### 16.1 What changed

Presets (`Game.GRAPHICS`, `src/core/game.gd`; the Settings row now has four choices):

| Stored value | Preset | 3D resolution | MSAA | Sun shadows | Spot and omni shadows | Shadow filter | Anisotropic | Model detail (LOD px) |
|---|---|---|---|---|---|---|---|---|
| 0 | Performance (unchanged) | 0.75 | none | 1024 map, one cascade, 16 m | off | hard | 8x | 4 |
| 1 | **Balanced (first launch)** | native | 2x | 2048 map, **two cascades to 80 m** | 2048 atlas | soft low | 8x | 1 |
| 2 | High | **native** (was 1.15) | 4x | 4096 map, two cascades to 80 m | 4096 atlas | soft low | 16x | 0.5 |
| 3 | **Ultra (new)** | native | 4x | 4096 map, four cascades to 120 m, blended | 4096 atlas | soft medium | 16x | 0.25 |

- **First launch is Balanced** on a phone (`Game.default_quality`), no longer Performance.
- **Save compatibility.** The setting is stored as the preset's index in `settings.json`. Indices 0 to 2 mean what
  they always did and Ultra was added as 3. A settings file that holds a quality keeps it (tests: "a saved quality of
  N is kept"); only a missing file or a file with no quality starts on Balanced. Consequence: **a phone that already
  has a settings file stays on the preset stored in it.** The game writes the whole file whenever any setting is
  changed, so a tester who once moved a volume slider has `quality: 0` stored and stays on Performance until
  Balanced is chosen in Settings. That is the rule as asked (the file cannot tell a chosen Performance from the old
  default).
- **High is now native resolution.** It was 1.15 scale with a bilinear downscale, which cost 32% more pixels than
  Ultra would have and does not sharpen a non-integer ratio. This changes what an existing High player gets
  (fewer pixels, the same MSAA). It is the one preset whose meaning moved; put `"scale": 1.15` back in the table if
  that is not wanted.
- **Sun cascades** (`Game._fit_sun`): from Balanced up, a scene whose sun has one short cascade (the Courtyard road
  and the duel arenas: 30 to 70 m) gets two cascades to 80 m (Ultra: four to 120 m). The first split stays at the
  scene's own distance or 22 m, whichever is less, so shadows near the camera keep about their old sharpness
  (2 cm a texel on Balanced). A scene that already asks for more (the highland: 85 m, two cascades) is left alone;
  Balanced's cap went from 45 to 85 m so that it gets it.
- **Project settings** (`project.godot`): `soft_shadow_filter_quality.mobile=2` for sun and positional shadows (was
  the engine's hard filter), `sky_reflections/ggx_samples.mobile=32` (16), `reflection_atlas/reflection_size.mobile=256`
  (128), `reflection_atlas/reflection_count=8` (64; asked for by the materials pass: the first probe allocates the
  whole atlas, 27 MB at this size against 215 MB), and `texture_mipmap_bias` back to 0 (was -0.6).
- **Foliage**: alpha-to-coverage on the ivy (`court_ivy.gdshader`), the grass (`grass_sway.gdshader`,
  `highland_grass.gdshader`) and the highland's ivy cards (`highland.gd`). The scissor threshold is halved and the
  feather centred on the old threshold, so the cut-outs keep their size. It needs MSAA: on Performance the edge is
  the old hard cut. The dressing layout is untouched.
- **Dev switch `--oldgfx`**: the three old presets, the old phone default, mip bias -0.6, the hard filter on phones,
  one cascade, no alpha-to-coverage. It does not undo the imports or the reflection atlas (start-up settings).
  It also works from `user://dev_args.txt`. `--quality=3` selects Ultra. `--gfx=texdump:<frame>` prints video
  memory split into textures and buffers and lists the texture files in memory.

Texture imports (`tools/texture_import.gd`, 106 textures reimported):

| Change | Textures | Phone format before | After |
|---|---|---|---|
| Normal maps flagged as normal maps | 27: the 11 future-kit sets, `knight_m_v4`, `forgotten_monarch`, `merchant_v1`, the relic bone, 12 gear detail normals (the audit counted 28; there are 27) | ETC2 RGB8 (gear: RGB8) | ETC2 RG11 (gear: RGB8, mips renormalised) |
| 2048 instead of 1024 | 7 figures, 21 textures: `knight_m_v4`, `knight_f_v3` (the starting suit of each body), `ashen_sentinel`, `cls_humanoid`, `cls_heavy`, `cls_giant`, `cls_double_weapon` (the Courtyard's foes) | 1024, ETC2 | 2048; colour and ORM ASTC 4x4, normal ETC2 RG11 |
| High quality format on ORM maps | every figure, 48 with the above: all 21 knight suits, the 7 classes, the bosses, the merchant | ETC2 RGB8 (4 bits) | ASTC 4x4 (8 bits) |
| Mipmaps | the 37 gear detail textures (`assets/models/gear/tex`) | none | generated |

- **How.** No `.import` file was edited as text. The script runs in the headless editor and does what the Import
  dock does: it sets the parameter in the file's import configuration with `ConfigFile` and has
  `EditorFileSystem.reimport_files` reimport it, which rewrites the whole `.import` and both imported copies. Godot
  4.6 has no other scripting entry for a single file's import parameters (`ResourceImporterTexture` exposes no
  methods). A second run changes nothing. No source image was changed or removed.
- **Not everything is in the repository.** Textures that Godot extracts from a model file are ignored by git, with
  their `.import` (the knights, the future kit and the ORM maps are exceptions and are committed). The colour and
  normal maps of the five Courtyard foes and the normal maps of the merchant and the Monarch therefore get their
  settings from the script on each machine: `tools/mac_import.sh` now runs it as a third pass and the render worker
  runs it once per version of the script. Committing only their `.import` does not work: with the `.import` there
  and the image not yet extracted, the model import does not extract it and embeds the texture uncompressed
  (tried in a scratch project). If the script is not run, those textures are simply as they were.
- Normal maps stay ETC2 RG11 on purpose: it is the same 8 bits a pixel as ASTC 4x4 and better for two channels.
- ASTC is used where it pays. Measured against the 2048 source (PSNR, higher is closer):

  | Texture | Old phone copy (1024, ETC2) | New phone copy |
  |---|---|---|
  | `knight_m_v4` colour | 36.6 dB | 56.4 dB (2048, ASTC) |
  | `knight_m_v4` ORM | 28.7 dB | 45.2 dB (2048, ASTC) |
  | `knight_m_v4` normal | 34.5 dB (stored as colour) | 51.9 dB (2048, RG11) |
  | `knight_f_v3` colour | 37.3 dB | 54.7 dB |
  | `knight_f_v3` ORM | 30.7 dB | 46.2 dB |
  | `knight_f_v3` normal | 35.3 dB (1024, RG11) | 50.3 dB |
  | ORM kept at 1024 (the other suits and foes) | 28 to 31 dB | 41 to 43 dB (ASTC) |

### 16.2 Cost

Memory, computed from the phone's formats (a 2048 set is 16.0 MB with mipmaps against 2.7 MB: +13.3 MB a figure;
an ORM map moved to ASTC at 1024 is +0.7 MB; a flagged normal map +0.7 MB):

| Where | Figures at 2048 in memory | Texture memory added |
|---|---|---|
| A duel (`--demo=gate_colossus`, female knight) | the knight, the foe | **+32 MB** |
| The Courtyard road at the winch (stops 4 to 5) | the knight, the Sentinel, one class foe | **+48 MB** |
| The same once a road fight has loaded a second class foe | four | about +61 MB |
| App size (all phone copies under `assets/models`) | | about +127 MB (386 to 513 MB) |

The owner's limit was about 60 MB. A duel and the road are inside it; the road with two different class foes in
memory at once touches it. To come back down, take names out of `HERO` in `tools/texture_import.gd` and run it
(each is 13.3 MB in memory and in the app). The other suits a player can wear are still 1024 (only their ORM
changed): giving all 21 suits 2048 would add 250 MB to the app and up to 80 MB in memory for a mixed outfit.

The presets also cost render-target and shadow memory, which is not texture detail: MSAA 4x at 2868 x 1320 and the
4096 maps. Counters at the winch yard (`--screen=routewalk --from=3 --until=5 --body=m`, t = 3 s, 2868 x 1320, the
cloud's software renderer, desktop texture formats; draw calls and objects vary by about 30 between runs because the
yard is still filling at 3 s):

| Preset | Draw calls | Primitives a frame | Video memory |
|---|---|---|---|
| Old Performance (`--oldgfx --quality=0`) | 225 | 313k | 422 MB |
| Old Balanced (`--oldgfx --quality=1`) | 284 | 390k | 489 MB |
| Old High (`--oldgfx --quality=2`, 1.15 scale) | 284 | 441k | 661 MB |
| **Balanced** | 260 | **573k** | 489 MB |
| **High** | 289 | 542k | 600 MB |
| **Ultra** | 260 | **874k** | 600 MB |

- The "old" rows are the old settings on today's textures and probe atlas, so they isolate the settings.
- **The second cascade is the real cost on Balanced: about 45% more primitives** (the walls and towers out to 80 m
  drawn once more, depth only). `court_route.gd` had cut the road's shadow distance to 30 m to stay under its own
  550k line, and Balanced is now over that line in this view. The brief asked for about 80 m; if the phone does not
  hold 60 fps on Balanced, `sun_reach` in the Balanced row is the first number to lower (0 restores one cascade).
- Ultra draws 2.2 times old Balanced's primitives. It is the preset to test, not to ship as a default.
- Video memory on Balanced is unchanged by the settings (same maps, same samples). High and Ultra hold 111 MB more
  than Balanced (4x samples and the 4096 maps); old High was larger still (1.15 scale).

### 16.3 Pictures (`marketing/graphics_pass/`)

All at 2868 x 1320 from the cloud's software renderer. The Courtyard sequence at 30, 62 and 70 s was queued on the
RTX worker for every preset, old and new (`gp_*` jobs), but the worker took the first of them (`gp_old_q0`,
`--quality=0 --oldgfx`) at 17:47 UTC and did not return it, which holds every job behind it until that job's two
hour limit. The software renderer needs hours to reach those moments at this size, so the stills here are the same
sequence at its start (the winch yard, 3 s). When the worker is free again, `python3 tools/hr_jobs.py fetch` brings
the sequence stills; the jobs `gp_c_q1`, `gp_c_q2`, `gp_c_q3` and `gp_c_old_q1` are the final state.

- `yard_old_q0.jpg`, `yard_old_q1.jpg`, `yard_old_q2.jpg`: the old Performance (the phone's old first launch),
  Balanced and High. `yard_new_q1.jpg`, `yard_new_q2.jpg`, `yard_new_q3.jpg`: Balanced, High, Ultra now.
- `yard_crop_gate.jpg`: the gate and the ivy from each, at the frame's own pixels. `yard_crop_knight.jpg`: the knight.
- `knight_m_upper.jpg`, `knight_f_upper.jpg`: both knights close (`--screen=partsbench --cam=upper`), new imports.
- `tex_knight_m_v4_source_old_new.png`, `tex_knight_f_v3_source_old_new.png`: a 256 px square of each knight's
  colour, ORM and normal map, enlarged twice: the 2048 source, the old phone copy, the new phone copy.

What they show, honestly:

1. **Old Performance against new Balanced is the large step**, and it is the step a first launch now gets: 1.8 times
   the pixels, edges anti-aliased, shade beyond 16 m.
2. **Old Balanced against new Balanced is a change of look more than of sharpness.** The far wall and the gatehouse
   are now in the shade the near walls cast, so the wide view is darker and flatter there: with one flat ambient
   colour, shade has no shape. This is correct light, and it leans on the materials pass's sky ambient and probes to
   look good. Stone texture is slightly softer in a still (mip bias 0); that was bought to stop shimmer in motion,
   which stills cannot show.
3. **Balanced, High and Ultra are hard to tell apart in a still** at this size: 4x against 2x MSAA on thin lines (the
   portcullis, the rope), slightly firmer far shadows on Ultra.
4. **The texture sheets show the old copies were softer than the sources and the new ones match them**, and also
   that the sources themselves are soft paintings: 2048 makes the knight's panel lines and seams firmer, it does not
   add detail that was never painted (audit section 2).
5. Alpha-to-coverage cannot be judged from stills on a software renderer with two samples; it is a motion fix, to
   be looked at on the phone (the ivy and grass while walking).

Seen once and not explained: one software-renderer run of `--quality=0 --oldgfx` at 2868 x 1320 took its still and
then never exited (no processor use for 25 minutes); the worker's stuck job has the same arguments. Eight later runs
of Performance, with and without `--oldgfx`, at both sizes, exited normally, and no run on Balanced, High or Ultra
has hung. It is recorded here in case it returns; on a phone an app is not asked to exit, so a hang on exit would not
show there.

### 16.4 iPhone test steps for the Mac session (not run)

Goal: Balanced, High and Ultra for ten minutes each on the iPhone 17 Pro Max: frame time, memory, heat. Run only
when the owner says the phone is free; each launch closes the game. The owner's save is not touched (the dev screens
use their own save folder and the preset is given on the command line, not stored).

1. Build as in section 11, step 1 (debug export, signing values untouched). `tools/mac_import.sh` now has a third
   step, "Texture import settings": the first time it re-encodes about 100 textures (several minutes); it must end
   with a line `TEXIMPORT 0 of 230 textures to reimport` on a second run. Check free disk space first.
2. Let the phone cool for ten minutes off the charger's heat, screen brightness at half, Low Power Mode off, and note
   the starting thermal state. Same conditions before each preset.
3. For each preset `Q` in 1 (Balanced), 2 (High), 3 (Ultra), run the whole Courtyard road with its fights. One pass
   takes a few minutes and the game then quits, so it is launched again until ten minutes have passed:
   ```sh
   ID=<the iPhone's identifier>; Q=1
   END=$(( $(date +%s) + 600 )); N=0
   xcrun xctrace record --device $ID --template "Activity Monitor" --instrument "Thermal State" --instrument "Display" \
     --all-processes --time-limit 620s --output ~/hr-build/pass_q$Q.trace &
   while [ $(date +%s) -lt $END ]; do
     N=$((N+1))
     echo "--screen=routewalk --fight --bot=3 --body=m --quality=$Q --gfx=perf" > /tmp/dev_args.txt
     xcrun devicectl device copy to --device $ID --domain-type appDataContainer \
       --domain-identifier com.hollowreign.game --source /tmp/dev_args.txt --destination Documents/dev_args.txt
     xcrun devicectl device process launch --device $ID --terminate-existing --console com.hollowreign.game 2>&1 \
       | tee -a ~/hr-build/pass_q$Q.log
   done; wait
   ```
   (`--console` returns when the game quits. If a pass does not quit by itself, stop it with Ctrl+C; the loop goes
   on. Use `--body=f` on every second pass if both knights should be covered.)
4. One short comparison run on the old settings, so the phone's before and after are on record:
   `--screen=routewalk --from=3 --until=5 --fight --bot=3 --body=m --want=4:gate_colossus --quality=0 --oldgfx --gfx=perf`
   (the old first launch) and the same with `--quality=1` and no `--oldgfx`.
5. From each log, `grep GFXPERF`: one line every two seconds with the average and worst frame interval, the frames
   over 20 ms, the resolution, MSAA, draw calls, primitives and the engine's video memory. Wanted on each preset:
   average at 16.7 ms, no growing count of frames over 20 ms in the last five minutes, video memory flat.
6. From each trace: the thermal state over the ten minutes (Nominal or Fair is the target; Serious means the preset
   will not hold), dropped frames from the Display instrument, and the game's memory footprint at the start and the
   end (the 2026-11-29 sample was about 800 MiB; expect 50 to 110 MB more on Balanced, more on High and Ultra).
   Xcode's Debug navigator memory gauge gives the same footprint if the trace does not.
7. Look at, on the phone's own screen: the ivy and grass while walking (shimmer), the stone at a glancing angle
   (mip bias), shadow edges under the fighters (soft filter), the far walls (now shaded), the knight's plate close in
   a fight (the 2048 set), and whether High or Ultra is visibly better than Balanced at arm's length.
8. Bring back the three logs, the trace summaries and one still from each preset at the same place; put the numbers
   in a table under this section and the stills in `marketing/graphics_pass/phone/`.
9. Decide the default from the numbers: Balanced stays the first launch only if it holds 16.7 ms for the ten
   minutes at Nominal or Fair. If it does not, lower `sun_reach` first (16.2), then MSAA.

## 17. The materials pass (fixes 3, 4, 5 and 6): baked occlusion, steel, detail layers, the Sentinel, probes

Applied 2026-11-30. `--oldmat` shows materials and lighting as they were, for identical-camera comparisons
(`--lookdev=key=value,...` tries the pass's values without an edit; `--probes` turns the reflection probes on).
Pictures: `marketing/graphics_pass/materials/` (1920 x 1080, software renderer, Balanced preset as it is now; every
`*_old.jpg` has a `*_new.jpg` from the same camera and frame; `sheet_old_new.jpg` is the numbered sheet, `crop_*` the
close crops).

### What changed, by material family

| Family | Before | Now | Where |
|---|---|---|---|
| Occlusion (all) | ORM red channel 0.99 to 1.00, ignored by every shader | Baked from each model's own mesh on its own UVs (64 rays a point, reach 9% of the model's size) into the red channel of 82 models and the 10 gear hilts; `AO` written by the character, armour and masonry shaders, 30 to 40% of it also dims direct light (there is no other contact shadow on this renderer) | `tools/bake_ao.py`, `pbr_clamp.gdshader`, `armor_part.gdshader`; originals in `art/textures_original/` |
| Steel (the knights' plate) | 72% metal, one dark colour (0.15 linear), procedural noise at 70 to 900 cycles | Metal 1.0, steel colour (0.5, 0.51, 0.53 sRGB), roughness 0.45 varied by the suit's own map, darker, duller and less of a mirror in the recesses the bake finds, a scanned scratched-steel detail layer; the fine procedural noise and etched ripples fade out before they are smaller than a pixel | `ArmorParts.FINISH_STEEL`, `ArmorParts.PASS` |
| Steel (weapons, foes, scenery metal) | Whatever the generated metal map said, in between included | Metal map snapped to metal or not (`metal_snap`), the same steel detail layer on what is metal | `Look.PASS` |
| Cloth (the knights' undersuit) | Roughness 0.5 with a drawn weave: it read as rubber | Roughness 0.74, scanned linen detail (normal, roughness, brightness) | `under_rough`, `FINISH_STEEL.fam` |
| Leather (non-metal parts of foes, weapons, the other suits) | Generated maps only | Scanned leather grain as the detail layer on what is not metal | `Look.PASS`, `ArmorParts.PASS` |
| Stone (Courtyard masonry and paving, stone kit props) | Drawn blocks with one coarse rock grain repeating every 8 m | A scanned stone face at 0.8 repeats a metre over it, each block cut from its own part: pitting and tooling close up | `court_stone.gdshader` (`detail`), `Look.PASS.stone` |
| Ashen Sentinel | Roughness 0.17 to 0.39, metal 0.11 to 0.34 (the two maps nearly the same picture): wet plastic | Burnt, rusted iron: roughness 0.51 to 0.78 keeping the map's own variation, metal only on the brightest 5% (worn bare), ember cracks rough and not metal. Written into its ORM map; `--oldmat` loads the original | `fix_sentinel` in `tools/bake_ao.py` |
| Ambient light (day regions) | One flat colour from every side | 70% from the sky (blue from above, pale from the horizon, the ground's colour from below), 30% the flat colour | `Arena._environment` |

The four detail textures are CC0 scans (ambientCG Metal039; Poly Haven brown_leather, rough_linen, rock_face_03),
packed to 512 x 512 by `tools/make_detail.py`; sources, pages and licence in `docs/UNREAL_MIGRATION.md` section 1.6 and
`art/detail_src/SOURCES.md`. Nothing was bought.

### Reflection probes: written, measured, and left off

`src/world/light_probes.gd` places one box probe per arena and one per Courtyard section (rendered once, from head
height on the road; figures are not drawn into them). They are **off unless `--probes` is given**, for this reason:

- On the RTX worker (first version of the pass, commit cbd3e48, 1280 x 720, before the two-cascade presets) they did
  what was wanted: the plate mirrors the yard instead of a sky gradient and the shade in the gate passage loses its
  flat blue (`probes_rtx_720p_knight_old_new.jpg`, `probes_rtx_720p_gate_passage_old_new.jpg`).
- On the software renderer with the current presets, as soon as any probe is in the scene the ivy, the grass and the
  kit props lose their direct sunlight (`probes_lavapipe_lost_sunlight.jpg`: probes off, probes on, difference). It
  does not depend on the probe's ambient mode, its shadows, or its masks (each was switched off in turn). A bare scene
  shows the same (`tools/dev/probe_test.tscn`: on the Mobile renderer a plane is sunlit only while a probe is paired
  with it; on Forward+ it is right in every case). Whether this is the software Vulkan driver or the Mobile renderer
  itself could not be settled: the RTX worker stopped taking jobs for the rest of the session (23 jobs of this pass
  are still queued).
- A second finding, for whoever turns them on: a probe's ambient light is what was seen from one point, so upward
  faces take the sky's deep blue (the sky colour is chosen to look right, not to light with) and green foliage lost a
  fifth of its red and green. Leaves and grass are therefore kept on the open sky's ambient (`keep_foliage`).
- Memory: the first probe makes the engine allocate the whole probe atlas. With the default 64 probes at 256 px that
  was +212 to +216 MB (measured, RTX). `reflection_count=8` is now in `project.godot` (b0a7954): +48 MB for an arena
  (one probe) and +53 to +67 MB on the Courtyard road (five alive), measured on the software renderer at 256 px.

To turn them on: run the same cameras with `--probes` on a real GPU with the current presets; if leaves and props
keep their sun, make `LightProbes.enabled()` return true without the flag.

### Cost on the phone (as shipped: probes off)

| | Before | After |
|---|---|---|
| Video memory, Courtyard road, 1080p, same frame | 356.2 MB (winch yard), 375.4 MB (outer yard) | 352.2 MB, 376.8 MB (the four detail textures are 1.4 MB; the difference is run-to-run) |
| Video memory, duel | 226.4 MB | 227.4 MB |
| Draw calls, primitives | 283 / 356,497 (winch yard); 106 / 251,152 (duel) | the same |
| Texture reads a pixel | 3 on characters and armour | 5 (two detail textures); masonry one more |
| Baked occlusion | | free: the same textures at the same size |

Nothing here has run on a phone. The two extra texture reads on figures and one on masonry are the only per-pixel
cost; if the device run shows them, `detail = 0` in `Look.PASS` and `ArmorParts.PASS` removes them.

### Strict read of the stills (no reviewer subagent could be started from this pass)

1. **Knights' plate: better, clearly.** Old: glossy blue-violet lacquer with a plastic sheen. New: dark worn steel
   with broad soft reflections, scratches that show close up and vanish at distance, dark recesses under the pauldrons
   and plate overlaps, a matt woven undersuit (`crop_knight_m_old_new.jpg`, `crop_knight_f_old_new.jpg`). The first
   attempt at steel's true colour (0.66) read as kitchen foil in the Courtyard sun and was thrown out for 0.5.
2. **Still wrong on the knights:** the lower plates pick up an orange cast from the sun's warm colour that reads as a
   coppery stain in some frames; the stepped, pixelated border between plate and undersuit is the 1024 px mask and is
   unchanged; the meshes are still soft generated shapes. In full sun the female knight's plate (all of her is plate)
   is bright: with only the sky to mirror, large flat plates still show a gradient, which is what probes are for.
3. **Ashen Sentinel: better.** No longer wet plastic: matt burnt iron with the ember cracks reading as the only bright
   thing on it (`crop_sentinel_old_new.jpg`). It is now rather uniformly brown: an authored map would separate plate,
   rust and soot.
4. **Gate Colossus: slightly better.** A little surface grain and darker joints (`crop_colossus_old_new.jpg`); at
   fighting distance the difference is small. Its maps say non-metal stone-grey throughout and that is what it stays.
5. **Courtyard walls: surface better, shape unchanged.** Blocks now have a stone face with pitting instead of a smooth
   gradient (`crop_wall_old_new.jpg`), visible to about 10 m. **The walls are still flat planes with a drawn block
   pattern**: no relief at the joints, ruled edges, stepped-cube crenels. Fix 10 (an authored modular stone kit) is
   untouched by this pass and remains the largest item.
6. **Shaded stone under the new two-cascade presets:** the winch yard's far wall and gatehouse are 2 to 3% brighter
   than with `--oldmat` (mean of the wall band 90, 92, 95 to 93, 95, 96 out of 255): the sky ambient gives a trace of
   direction, it does **not** give the shaded walls their light back. That needs bounce light: the probes' ambient
   (which did it on the RTX stills) or baked lightmaps.
7. **Foliage, ground, sky:** unchanged within a few per cent (ivy and grass mean 74, 86, 61 to 78, 90, 64).
8. **Not verified:** the chamber, the throne room and the shop at full resolution with the final values (the RTX stills
   of the first version showed the sanctuary and the highland opening unchanged apart from the figures); the other
   nine armour suits and most foes got the occlusion, metal snap and detail layer without a per-model look.

### What still needs authored assets

- Masonry geometry (fix 10): the walls read as planes.
- The knights' and the Sentinel's material masks: plate against cloth is found by darkness of the generated colour
  map, at 1024 px; an authored mask (or 2048 with the settings pass's imports) would remove the stepped borders.
- Curvature: edge wear still comes from the steepness of the generated normal map; a baked curvature map needs a
  fourth channel or a second texture.
- Foes' roughness and metal maps other than the Sentinel's are generated patchwork, clamped and snapped, not authored.
