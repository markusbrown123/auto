# Unreal Engine 5 migration notes

Written 2026-11-29 from the repository as it stands (branch `claude/hollow-reign-game-dev-srhrwr`). Research only:
nothing here has been built, exported or run in Unreal. Paths are relative to `hollow-reign/`.

**Decision this serves (owner):** finish Phone Test 03 in Godot. Then build a separate Unreal prototype (awakening
chamber, both knights, sword pickup, castle traversal, one fully playable combat encounter) and compare graphics,
animation, gameplay and measured iPhone 17 Pro Max performance. Move Chapter I to Unreal only if it is clearly better.
Hardware then: RTX 5070 Windows laptop, M5 Pro MacBook Pro (Xcode, device builds).

**Shape of the job:** about 57,700 lines of GDScript in `src/` and `tests/`. Models, audio, data and docs carry over.
Almost everything that makes the picture (the world, the shaders, the rig) is code, and is rewritten, not converted.

## 1. Asset inventory and preservation

### 1.1 What exists and where

| Class | Location | In git? | Notes |
|---|---|---|---|
| Tripo models (GLB) | `assets/models/*.glb`, 145 files, 689 MB | yes | Each has its textures embedded. 143 are byte-identical to `art/models/` copies |
| Tripo task ledger | `art/models/*.json`, 153 files | yes | Concept image, model and rig task ids, credits. Lets a model be re-downloaded by id |
| Tripo originals, second copy | `art/models/*.glb`, 157 files, 744 MB | **no** (`.gitignore`) | `forgotten_monarch` and `s_plank` differ from the shipped copy; `monarch_v2`, `knight_text_v0` exist only here |
| Extracted textures | `assets/models/*_Color/_NormalGL/_ORM.*` | only `knight_*`, `env_fu_*` | Godot's extraction of the embedded images. Regenerable from the GLB |
| Modular armour parts | `assets/models/parts/`, `parts_v3m/` (244 `.res`) | yes | **Godot binary meshes**, cut by `tools/armor_split.gd` from the suit GLBs. Not readable by Unreal |
| Procedural gear | `assets/models/gear/` (503 files) | yes | Built by `tools/gear_gen.py` (blades, hilts, shields, LODs, shared `tex/`). Regenerable |
| Hilt sources (Tripo) | `art/gear_hilts_src/*.glb` (10) | yes | Listed in `.gitignore` but tracked |
| The Witness | `assets/models/witness/` (155 files) | yes | Built by `tools/witness_gen.py`, parts are separate GLBs because they move |
| Baked animation library | `assets/anim/humanoid.res` (176 clips, 2.9 MB), `clip_meta.json` | yes | Godot resource, see 1.3 |
| Animation sources | `art/anim_src/` (1.2 GB, 1,267 FBX), `art/anim/` (2 Tripo GLB) | `anim_src` **no** | Game Dev Hero packs are licensed and not committable |
| Concept art | `art/concept/` (166 images, 415 MB) | yes | Inputs to the Tripo models |
| Ground textures | `art/floors/` (9 sources), `assets/textures/floor_*` (18) | yes | `tools/floors.py`, 1024 px |
| Voice | `assets/audio/vo/` (343 `.ogg`, `jobs.json`, `takes.json`, `lowered.json`) | yes | Processed, lossy |
| Voice masters | `art/vo_masters/` (117 files, 13 MB) | **no** | Exist only in this cloud container |
| Designed-voice masters | `art/vo_designed/` (one unprocessed ElevenLabs mp3 per line: Witness, Monarch, narrator, Lyra; slow first takes kept as `*_take1_slow.mp3`), auditions in `marketing/audition/designed_*` | yes | Owner's ElevenLabs plan, 2026-11-29. Lines and prompts `tools/vo_designed_lines.json`, job ids `tools/vo_designed_jobs.json`, `vo_designed_retakes.json`; game chain `tools/vo_designed.py` |
| Music | `assets/audio/music/` (12 `.ogg`), `art/music_pt03/` (10 `.mp3`), `art/music_audition/` (3) | yes | See 1.4 |
| Effects | `assets/audio/sfx/` (158 `.wav`), `amb/` (5), `sfx_synth_backup/` | yes | Synthesised by `tools/gen_audio*.py`, plus installed pack cuts |
| Effect sources | `art/sfx_pack_cuts/` (94 wav), `art/sfx_recorded/` (123 wav) | yes | Ledger in `docs/AUDIO_SOURCES_RECORDED.md` |
| Sound packs (raw) | `art/sfx_src/` | **no**, and not in this container | Only on the owner's Mac. Catalogue: `docs/sfx_catalog.tsv` |
| Clash masters | `art/sfx_masters/` (3 mp3) | **no** | Container only |
| Filmed duel footage | `assets/video/*.ogv` (138 MB), `art/takes/*.avi` (34, 1.8 GB) | `.ogv` yes, `.avi` no | Rendered in Godot. Would be re-rendered, not migrated |
| Fonts, icons, logo | `assets/fonts/` (Cinzel, EB Garamond, OFL), `assets/icons/`, `assets/ui/` | yes | Fonts ship as `.woff2`. Unreal wants TTF/OTF: fetch the originals |
| Data, docs, generators | `data/*.json`, `docs/`, `tools/` | yes | See section 3 |

### 1.2 Models, textures and skeletons (measured from the GLB files)

- **Textures:** every one of the 145 shipped GLBs embeds three 2048 x 2048 images (base colour, normal, ORM). Godot
  imports them at 1024 because of `project.godot` `[importer_defaults] texture "process/size_limit": 1024`
  (`tools/texture_freeze.gd` sets the same on the floors). The cap lives in the import, not in the source: Unreal gets
  the full 2048 px originals straight from the GLBs. The procedural gear and the floors have no larger original.
- **Geometry:** 13,600 triangles on average, 34,100 at most. Characters about 31,000 to 33,000, props 2,300 to 5,700.
- **Skeletons:** 38 humanoids (the 21 `knight_*` bodies and suits, 9 bosses, 7 `cls_*` foe classes, `merchant_v1`)
  carry the same **65-joint skeleton with Mixamo names** (`mixamorig:Hips` ... with fingers), from Tripo's rigging
  (`tools/tripo.py`, fixed up by `tools/fix_rigged_glb.py`). The three dragons have their own (78, 80, 86 joints).
  The other 104 are static.
- **No model carries animation.** Rest poses are Tripo's, per model. The game corrects for this in code
  (`src/chars/skin_driver.gd`), so expect per-model retarget poses in Unreal (section 5).
- **Not Mixamo-certified:** the names match, the proportions and bone rolls are Tripo's. Treat "Mixamo-compatible" as
  "same hierarchy and names", to be confirmed in the IK Retargeter.

### 1.3 Animation

`tools/bake_anims.gd` reads sources and writes `assets/anim/humanoid.res`: 22 bones plus one hip-position track per clip,
stored as model-space rotations away from rest in a canonical frame, no fingers. That format is the game's own and
only `skin_driver.gd` plays it. **It does not go to Unreal. The sources do.**

| Source | Clips baked | Licence | Where |
|---|---|---|---|
| Game Dev Hero: Sword & Shield V3, Two-Handed V3, Dual Sword V1 | 128 (`ss_`, `th_`, `dw_`), chosen in `tools/anim_pack_clips.json` | Paid, commercial, **source files not redistributable** | `art/anim_src/gamedevhero/` (1,181 FBX, Mixamo skeleton, in-place `IP/` and root-motion `RM/`) |
| Quaternius UAL 1 and 2 (Standard) | 29 | CC0 | `art/anim_src/quaternius_ual*/` |
| Explosive RPG free sample | 16 | MIT | `art/anim_src/explosive_rpg_free/` |
| Tripo retargeted clips | 3 | owner-owned | `art/anim/knight_set_*.glb` (tracked) |

`art/anim_src/` is git-ignored. It is present in this cloud container today, and per `docs/SPENDING_LOG.md` also on the
owner's Mac and in the private repo `hollow-reign-anims` (not verifiable from here). Only the Mixamo-skeleton zips are
unpacked here. `docs/ANIMATION_SOURCES.md` records that the packs are also sold with a UE5 Manny skeleton and an Unreal
project: **for Unreal, use those from the owner's itch.io library** (to verify at download).

Keep as data: `assets/anim/clip_meta.json` (per clip: swing direction, wind-up, contact, recovery, tip speed, hip
travel) and the tables in `docs/ANIMATION_LIBRARY.md`. They are measurements of the source clips, valid in any engine.

### 1.4 Audio

- **Voice.** The game plays 343 processed Ogg Vorbis takes (pitch, tempo, room and helmet chains applied by
  `tools/voices.py`). `assets/audio/vo/jobs.json` records a Higgsfield job id for 161 of them (plus 12 superseded
  takes): those can be fetched again by id at no cost, as the tool already does. **The other 182 takes have no job id
  on record**: the committed `.ogg` is the only copy the repository knows of.
- **Designed voices (2026-11-29).** The owner cast four ElevenLabs Voice Design voices (saved in the owner's ElevenLabs
  library: Witness `Pz1IXpz14GiDa71kYNKC`, Monarch `F6tGPL5SpuKxRDMmTf3h`, narrator `wBCAfWwUsOSkOreXF8jI`, Lyra
  `Y3o5JdaFLXXh61P8GBzw`; female knight candidate `Cftm1EJEZIbx8fg187B3`). Their game lines have clean, unprocessed
  masters in `art/vo_designed/` (committed): Unreal should start from these and rebuild the chains in MetaSounds or
  offline (`tools/vo_designed.py` holds each role's chain and loudness targets). New lines can be recorded in the same
  voices with model `eleven_v4`, the line's direction as a bracketed tag.
- **Voice masters.** `art/vo_masters/` holds clean pre-effect takes for the knight (45 `player_m` wav, 45
  `player_f_pre_helm`), earlier Orren takes and audition rounds. Git-ignored, **only in this container**.
- **Music.** Ten delivered masters in `art/music_pt03/` (mp3 as delivered by the service, so already lossy). Six cues
  in the game have no master in the repository: `boss_forgotten_monarch`, `combat_a`, `combat_b`, `final`, `menu`,
  `sanctuary` (looped `.ogg` only). Prompts are in `tools/music.py` and `tools/music_pt03.py`.
- **Effects.** The synthesised set is regenerable from `tools/gen_audio*.py`. Pack cuts in `art/sfx_pack_cuts/` are
  committed. The raw packs (9,226 files) are only on the Mac.

### 1.5 At risk, and what to back up before migration

| Item | Why at risk | Action |
|---|---|---|
| `art/vo_masters/` (117 files) | Only copy is this container, which is ephemeral | Copy to the Mac or private storage now. 13 MB |
| 182 voice takes without job ids | Only a processed lossy `.ogg` exists. Clean audio cannot be rebuilt | Accept, or check the Higgsfield account history for the originals (unverified that it keeps them) |
| `art/models/*.glb` extras: `monarch_v2`, `knight_text_v0`, and the differing `forgotten_monarch`, `s_plank` | Untracked, container only | `monarch_v2.json` has task ids. Copy the four files out, or decide they are discarded |
| `art/sfx_masters/` (3 mp3), `art/voice_catalog/` (114 mp3) | Untracked, container only | Low value. Copy `sfx_masters` with the voice masters |
| `art/anim_src/gamedevhero/` | Cannot be in this repo. Unreal needs the FBX | Confirm the private repo and the Mac copy are complete (1,181 FBX), and keep the itch.io receipt |
| `art/sfx_src/` raw packs | One copy, on the Mac | Back up the Mac folder. Keep licences and receipts beside it |
| `art/takes/*.avi` (1.8 GB) | Untracked | Not needed for Unreal. No action |
| Tripo and Higgsfield recovery by id | Depends on those services keeping old tasks | Do not rely on it for anything listed above |
| Six music cues without masters | Only looped `.ogg` | Fine for a prototype. Regenerating costs credits and needs the owner |

Everything else is in git. A tagged commit at the end of Phone Test 03 is the preservation point for the Godot game.

### 1.6 Materials pass (2026-11-30): baked maps, detail textures and their sources

What `docs/GRAPHICS_AUDIT.md` section 17 added, and what of it carries over. Everything here is data: textures and
numbers, no engine feature.

| Item | Where | Carries over as |
|---|---|---|
| Baked ambient occlusion, red channel of the packed ORM map (occlusion, roughness, metal: Unreal's own packing) | `assets/models/<model>_ORM_<id>.jpg` for 82 models (the 21 knight suits, 16 foes, the merchant, the relic, 15 weapons, 6 shields, 22 Courtyard and throne-room props) and the 10 gear hilts in `assets/models/gear/hilts/` | The map as it is: plug R into Ambient Occlusion. Baked on the model's own UVs, so it follows the model wherever it goes |
| The untouched originals of those maps | `art/textures_original/` (same file names; `README.md` there) | Bake again with other settings, or compare |
| The bake itself | `tools/bake_ao.py` (Python, Embree ray casting; no Blender, no Godot) | Runs on any GLB with a packed ORM map; also the record of the settings (64 rays, reach 9% of the model's size, 1024 bake) |
| Ashen Sentinel: corrected roughness and metal (it was a glossy non-metal) | the same ORM file; rule in `fix_sentinel` in `tools/bake_ao.py` | The map as it is |
| Tiling detail textures: scratched steel, leather, linen, stone face | `assets/textures/detail/detail_<family>.png` (512 x 512; R, G normal x and y; B roughness about its mean; A brightness about its mean), packed by `tools/make_detail.py` from `art/detail_src/` | Either the packed textures (a detail-normal and roughness-offset node per family) or the unmodified sources as ordinary Unreal detail maps |
| Material values | `ArmorParts.FINISH_STEEL` and `ArmorParts.PASS` (the knights' plate: metal 1.0, steel base colour, roughness 0.4), `Look.PASS` (per asset class: occlusion, metal snapped to metal or not, detail family and repeat) | The numbers. The shader maths is small: occlusion to AO, a metal threshold, one added detail layer |
| Reflection probes (written, off by default: `--probes`) and sky ambient | `src/world/light_probes.gd`, `Arena._environment`, `CourtRoute._probe` | The idea and the positions (one box per arena and per Courtyard section, captured from head height on the road); Unreal has its own reflection captures and sky light |

Sources and licences of the detail textures (all free, no account, no attribution required; nothing was bought):

| Family | Asset | Library | Page | Licence |
|---|---|---|---|---|
| steel | Metal039 (1K: Color, NormalGL, Roughness) | ambientCG | https://ambientcg.com/a/Metal039 | CC0 1.0 |
| leather | brown_leather (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/brown_leather | CC0 1.0 |
| cloth | rough_linen (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/rough_linen | CC0 1.0 |
| stone | rock_face_03 (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/rock_face_03 | CC0 1.0 |

The unmodified downloads are in `art/detail_src/` with the same table (`SOURCES.md`).

## 2. World

### 2.1 Procedural versus imported

There are **no authored level scenes**. `src/main.tscn` is a router. Every environment is built at run time.

| Place | Built by | Imported models it places | Shaders |
|---|---|---|---|
| Awakening chamber | `src/world/chamber.gd` (1,264 lines) | few. Ribs, cradle, oculus, console, door are primitives merged by material | `chamber_surface`, `chamber_shaft` |
| Fallen Courtyard road (about 255 m, 8 m rise) | `court_route.gd` (layout, floors, streaming), `court_dress.gd` (masonry, dressing), `route_kit.gd` (chests, winch, barricade, door), `route_life.gd` (inhabitants) | `env_fu_*`, `env_road_*`, `env_rubble`, `env_statue_head`, `env_banner` | `court_stone`, `court_ground`, `court_prop`, `court_ivy`, `court_cloth`, `court_flame`, `court_decal` |
| High road | `highland.gd`, `highland_sights.gd` (height field, MultiMesh grass and crags, Ring-Gate, colossus, tether, falls) | `env_fu_colossus` and kit props | eleven `highland_*` shaders |
| Duel arenas, all regions | `arena.gd` (`THEMES` table: sky, fog, sun, lights, grade, particles), `future.gd` (shared far-future kit, `LAYOUTS`, `LOOKS`) | eleven `env_fu_*` props, region sets `env_bw_*`, `env_ca_*`, `env_ci_*`, `env_cr_*`, `env_de_*`, `env_ro_*`, `env_th_*` | `future_built`, `future_ground`, `future_prop` |
| Menu backdrops | `backdrop.gd` on top of `Arena` | as the region | as the region |
| Shared materials | `look.gd` (noise textures and materials made in code) | none | `src/fx/pbr_clamp`, `grass_sway`, `recall`, `armor_part` |

So the 81 `env_*` GLBs are props. Walls, floors, towers, terrain, sky and light are code.

### 2.2 Getting procedural places into Unreal

Two routes, and they can be mixed per place:

1. **Export the built geometry** from Godot as static meshes (below). Fast, exact, good for the comparison.
2. **Rebuild in Unreal** from the layout data with Unreal's own tools (modular kit, PCG, Landscape). Better long term
   and the only route that gets Unreal-quality lighting and materials, but it is level-art work.

For the prototype, route 1 for the chamber and the courtyard shell, with Unreal materials on top.

### 2.3 Proposed exporter: `tools/export_world.gd` (described, not written, not run)

A `SceneTree` script in the style of `tools/bake_anims.gd`.

- **Input:** `-- --place=chamber|courtyard|highland|arena:<theme> --out=build/ue_export/<place>/`.
- **Build:** instantiate the place exactly as the game does (`Arena` with the theme; `CourtRoute` with streaming
  overridden so each of the five `SECTIONS` and the far layer is built to completion; one fixed generation and season).
- **Split:** one GLB per section or logical group, named for it (`courtyard_s0.glb` ... `courtyard_far.glb`,
  `chamber_shell.glb`, `chamber_cradle.glb`). Moving parts (`route_kit.gd` chests, winch, barricade, door, the cradle's
  `Hoops`, the chamber door) go out as their own files with their pivots, so Unreal can animate them.
- **Write:** `GLTFDocument.append_from_scene(node, GLTFState)` then `write_to_filesystem(state, path)`.
- **Materials:** `GLTFDocument` writes `BaseMaterial3D` as glTF PBR and knows nothing about `ShaderMaterial`. Before
  export, replace each shader material with a stub `StandardMaterial3D` named after its shader and variant
  (`MI_court_stone_wet`), carrying any albedo and normal textures it has. Write a sidecar `materials.json`: shader
  file, every uniform value, textures. In Unreal the name maps the slot to a hand-authored material instance.
- **Instances:** do not bake MultiMeshes (grass, heath, crags) into the GLB. Write `instances.json` (mesh name plus a
  transform list) for Unreal instanced static meshes or foliage. Imported props placed by code go the same way:
  `props.json` with model name and transform, so Unreal places its own import of `env_fu_wall.glb` and not a copy.
- **Also write:** `lights.json` (type, colour, energy, range, shadows, transform), `environment.json` (the theme's
  sky, fog, exposure and grade from `Arena.THEMES`), and `layout.json` (section 2.5).
- **Checks it prints:** triangle and material counts per file, bounds, anything skipped.
- **Caveats to verify when it is written:** whether `GLTFDocument` can read back noise and generated textures under
  `--headless` (image data may need a real rendering driver, which means the serialised render lock); how it treats
  `MultiMeshInstance3D`; vertex colours and second UV sets, which several shaders read; Godot is Y-up in metres,
  Unreal Z-up in centimetres (Interchange converts, confirm scale and handedness on the first file).

The modular armour needs a sibling step: `tools/armor_split.gd` writes Godot `.res` meshes. For Unreal either export
the parts as skinned GLB on the base knight skeleton from the same tool, or import the whole suits
(`assets/models/knight_{m,f}_<suit>.glb`) first and decide on modular parts after the comparison.

### 2.4 What is lost and must be re-authored

- **All 26 shaders** (`src/world/*.gdshader`, `src/fx/*.gdshader`, two `.gdshaderinc`) become Unreal materials or
  material functions. Largest: `armor_part.gdshader` (269 lines: tint, flash, rim, wear), `court_stone` (block
  pattern, chipped edges, rain streaks, moss, wetness), `future_built` (panel lines, grime), `highland_ground` (slope
  blending, road mask, computed Ring-Gate shadow), `highland_sea`, `highland_cloud`. Catalogue: `docs/SHADER_LIBRARY.md`.
- **Procedural textures** from `look.gd` (noise): bake to images or rebuild as material noise.
- **Lighting and grade:** `Arena.THEMES` and `LIGHT_DEFAULTS` are tuned for Godot's Mobile renderer. The numbers do
  not transfer. The intent does (`docs/GRAPHICS_BIBLE.md`).
- **Particles and effects** (`src/fx/fx.gd`, `recall.gd`, arena particles): rebuilt in Niagara.
- **Streaming and build-ahead** in `court_route.gd` (three sections ahead, two behind): replaced by level streaming.
- **`Corridor`** (`corridor.gd`, keeps the walking lane clear at build time) has no use once geometry is static, but
  its lane data says where nothing may stand.
- **No colliders exist.** The game has no physics: feet follow `ground_y()` and the camera tests rendered triangles
  (`cam_follow.gd`). Unreal needs collision generated on the exported meshes.

### 2.5 Layout data to keep (engine-neutral, export as `layout.json`)

| Data | Where | Meaning |
|---|---|---|
| `ANCHORS`, and `anchor` per stage | `court_route.gd`, `data/regions.json` (from `tools/gen_regions.py`) | Where each stop of the road is: x, y, z, facing |
| `SECTIONS` | `court_route.gd` | Five z-ranges: the streaming units |
| `FLOORS`, `SPINE`, `ground_y()` | `court_route.gd` | Paving, ramps, stairs: the walkable surface as data |
| `LEGS`, `SPOTS`, `ROOFED`, `AIR`, `ENCOUNTERS`, `FOE_X`, `POUCH_REACH` | `court_route.gd` | Paths between stops, interaction spots, covered areas, who stands where |
| `ROAD`, `PROFILE`, `SEASONS`, `SKY`, `RING_SECTION` | `highland.gd` | Road line, height profile, per-generation look |
| `EXIT_PATH`, `EXIT_END`, cradle and holder positions | `chamber.gd`, `src/cine/awakening.gd` | The chamber's walk and marks |
| `THEMES`, `LAYOUTS`, `LOOKS` | `arena.gd`, `future.gd` | Per-region look and arena arrangement |
| Courtyard dressing plan | `data/dressing_courtyard.json` | Growth rules, single placements, mist pools, light shafts, the road's key light (section 2.6) |

### 2.6 Courtyard overgrowth, air and framing (end of Phone Test 03)

The owner's target is `docs/art_reference/target_ruins.webp` (reference only). What was added to the Fallen Courtyard
is driven by one data file, `data/dressing_courtyard.json`, read by `src/world/court_dress.gd` (`plan()`, `_grow`,
`_foot_growth`, `_air_cards`, `_light`). `--nogrow` builds the place without it. Rebuild in Unreal from the data, not
from the Godot meshes:

| Piece | Kind | Data | Godot now | Unreal |
|---|---|---|---|---|
| Tufts at wall feet | rule | `growth.wall_foot`, `growth.species` | Clumps per metre of wall, more on the sunless side and in buttress corners, taller against the stone; crossed cards in one MultiMesh per section, three "species" by proportion, tinted lush, dry or dead by 5 m patch | Foliage instances (scanned grass, dock, fern) spawned by the same rule along the wall splines |
| Soil in the paving | rule | `growth.cracks` | Patches off the worn ways (`CourtRoute.near_way`, the fighting grounds), thicker near masonry, each on a damp-earth decal and stretched along a joint | Decals plus foliage; mask by the walkable-path data |
| Creeper | rule and table | `growth.ivy`, `sections.N.ivy_hang` | Extra hangings by how sheltered the face is, a skirt over the wall's foot, hangings in the gate arches; alpha-cut cards (`court_ivy.gdshader`) | Ivy meshes or a procedural ivy tool on the same faces |
| Green under drips | rule | `growth.drip` | Damp decal and thick tufts under broken wall-heads and hangings | Same, with wetness in the wall material |
| Broken wall-heads | rule | `ruin` | Merlons missing in runs with stumps beside the gaps (box walls, east curtain, barbican gate block); the fallen blocks lie under each gap | Modular broken-merlon pieces; rubble under the gaps |
| Dead trees | table (asset) | `sections.N.props` | `assets/models/env_road_dead_tree.glb` at x, z, height, yaw; lifted slabs and litter at each root | The source model (see 1.2) or a scanned dead tree at the same marks |
| Crags | table (procedural) | `sections.N.crags` | `Highland._crag_mesh` in one MultiMesh, each with two smaller ones against it | Scanned rock at the same marks and sizes |
| Old camps | table (procedural) | `sections.N.camps` | Sooted stone ring, charred logs, bedroll, pot, a box (merged boxes and prisms) | Authored props at the same marks |
| The knight's remains | table (procedural) | `sections.0.remains` | A seated figure in plate against the dead tree on the terrace before the breach, creeper on the trunk, grass to his chest, his sword driven in beside him | A modelled set piece at the same mark |
| Soot over torch brackets | rule | (in `_bay`) | A dark stain on the wall above each bracket | Decal |
| Ground mist | table | `sections.N.mist` | Three flat cards per pool just off the floor (`court_mist.gdshader`), one MultiMesh per section; one card on the Performance preset | Local volumetric fog volumes of the same footprint |
| Light shafts | table | `sections.N.shafts` | Two crossed additive cards per gap along the sun's direction (`court_shaft.gdshader`) | Real shafts from volumetric fog and the directional light; the table says where the gaps are |
| Key light and haze | data | `light` | Sun pitch, yaw and colour, sky-fill colour, contrast, fog scatter toward the sun, aerial perspective; applied to the road's own environment | Directional light and sky atmosphere settings; exponential height fog |

Positions are world metres (x east, the road runs toward -z); a height is given only where the piece hangs on a wall,
everything else stands on the floor or the land under it. A prop whose mark is in a walked way is moved to the
nearest clear ground within 3 m (`_grow`); on the Performance preset only the first prop of a section is built. Rules use their own random streams seeded from the wall or
section they belong to, so the result is the same every run.

## 3. Data that transfers as it is

| What | Files | Use in Unreal |
|---|---|---|
| Content tables | `data/dialogue.json`, `regions.json`, `bosses.json` (foes), `items.json`, `equipment.json`, `combos.json`, `generations.json`, `secrets.json`, `quests.json`, `lore.json`, `weapon_history.json`, `loading_tips.json`, `credits.json`, `legal.json` | Read the JSON directly in C++ at start (as `src/core/db.gd` does), or convert to Data Tables or Data Assets with a small Python step. Keep JSON as the source so both engines read one truth during the comparison |
| Generators | `tools/gen_regions.py`, `gen_bosses.py`, `gen_dialogue.py`, `gen_equipment.py`, `gen_secrets.py` | Unchanged. Rule stays: edit the generator, not the JSON |
| Asset generators | `tools/gear_gen.py`, `witness_gen.py`, `floors.py`, `tripo.py`, `voices.py`, `music*.py`, `gen_audio*.py` | Unchanged, engine-independent |
| Design docs | `docs/STORY_BIBLE.md`, `CAMPAIGN_SCRIPT.md`, `CINEMATIC_SCRIPT.md`, `CAMERA_BIBLE.md`, `GRAPHICS_BIBLE.md`, `VFX_BIBLE.md`, `SOUND_DESIGN_BIBLE.md`, `VOICE_BIBLE.md`, `CHARACTER_BIBLE.md`, `EQUIPMENT_DESIGN_BIBLE.md`, `MASTER_REQUIREMENTS.md`, `AAA_STAGES.md`, `TRAVERSAL_PLAN.md`, `QUALITY_CHECKLIST.md` | Unchanged |
| Legal and ledgers | `docs/CREDITS.md`, `docs/licenses/`, `SPENDING_LOG.md`, `ASSET_MANIFEST.*`, `AUDIO_ASSET_MANIFEST.*`, `VOICE_CATALOG.json` | Unchanged |
| Save fixtures | `tests/fixtures/save_v0..v5.json` | Only if old Godot saves must load. No save has shipped, so they need not |

**Cinematics.** Two different things exist:

- **Filmed-footage duel** (`src/cine/cine_player.gd`, `cine_duel.gd`, `cine_fight.gd`, `cine_road.gd`): timings are
  already data, in `data/cine_sentinel.json` (clip lengths, poses, waits) and `data/cine_courtyard.json`. Unreal would
  not use prerendered footage. Drop it.
- **In-engine scenes** (`awakening.gd` 1,339 lines, `prologue.gd`, `opening.gd`, `second_fall.gd`, `kept_scene.gd`,
  `heir_return.gd`, `ending_scene.gd`, `facility.gd`, `aftermath.gd`, `high_road.gd`, `time_jump.gd` on the base
  `cine_scene.gd`): shots are **code, not data**. Each is a coroutine of `cam.cut(pos, look, fov)`,
  `cam.move(pos, look, seconds)`, `await _wait(t)` and waits on spoken lines (`CineCam` in `cine_cam.gd`: eased
  position and look-at, handheld drift, `ride()` for walking shots). About 160 such calls, 54 of them in the awakening.
  Many positions are computed from marks (`SEAT + Vector3(...)`, over-the-shoulder helpers), so a text scrape would
  miss them.
- **Extraction to a neutral table:** a logging mode in `CineCam` that, on every `cut` and `move`, records scene, shot
  index, time since scene start, resolved world position, look-at point, field of view, duration and easing, with the
  dialogue line id active at that time. Run each scene once with `auto = true` (as the tests and captures already do)
  and write `shots_<scene>.json`. That table can be turned into Sequencer camera cuts by a Python script. Actor marks
  and clip cues (`cine_actor.gd`) can be logged the same way. This is a small Godot-side change for after Phone Test 03.

## 4. Systems to rewrite

Sizes: S about a week or less, M one to three weeks, L a month or more, for one experienced Unreal developer. They are
rough, and assume the content above is already imported.

| System | Godot source | Unreal approach | Size |
|---|---|---|---|
| Combat rules | `src/combat/duel_sim.gd` (1,223 lines, 55 functions) | **C++, ported nearly line for line.** It is already pure: `RefCounted`, no nodes, one seeded `RandomNumberGenerator`, output through a single `ev(name, dict)` signal. Port as a plain C++ class (or `UObject`) with a delegate, and a small PRNG whose sequence is implemented by hand so both engines can replay the same seeded fights. Its only engine call is `Time.get_ticks_usec()` for an unseeded start | M |
| Duel presentation | `duel.gd` (1,358), `duel_bot.gd` | C++ actor that owns the sim and translates events to montages, Niagara, sound, haptics, hit-stop. Blueprint for tuning | L |
| Combat camera | `cam_director.gd` (683), `docs/CAMERA_BIBLE.md` | C++ camera modifier or a custom `PlayerCameraManager`. Shots are small functions in a ring frame: port the functions. Compare against the Gameplay Cameras plugin first (verify its status in the chosen version) | M |
| Character animation | `fighter_rig.gd` (3,381), `skin_driver.gd` (1,146) | **Not ported.** The procedural rig exists because clips were missing. In Unreal: Animation Blueprint with a state machine, montages from the bought packs, **Control Rig** (two-bone and full-body IK) for aimed cuts, foot placement and the off-hand, Motion Warping for reach and contact. Keep the ideas: swipe direction aims the cut, `clip_meta.json` gives contact times | L |
| Grips and held weapons | `skin_driver.gd`, `gear_model.gd`, `prop_model.gd` | Sockets on the hand bones, per-weapon grip offsets as data, a Control Rig pass for the second hand on two-handed weapons | M |
| Modular armour | `armor_parts.gd`, `armor_part.gdshader`, `tools/armor_split.gd` | Leader-pose (or Mutable, to verify on iOS) skeletal parts on one skeleton, one material with instance parameters | M |
| Dragons | `dragon_rig.gd`, `dragon_skin.gd` | Not in the prototype. Later: own skeleton, Control Rig | L, later |
| Exploration and road | `src/ui/explore.gd` (2,270), `route_life.gd`, `route_kit.gd`, `core/encounters.gd` | Character with Enhanced Input, interaction components, encounter director in C++. Here the knight walks between anchors on rails. Decide in the prototype whether Unreal gets free movement, which changes scope a great deal | L |
| Follow camera | `src/cine/cam_follow.gd` (216) | Spring arm with collision probe replaces the triangle ray test. Port the damping values | S |
| Cutscenes | `src/cine/*` | **Sequencer**: camera cuts from the extracted shot table, actors bound to spawned characters, dialogue as audio tracks, branches and prompts through event tracks | M for the awakening, L for all |
| Dialogue and subtitles | `core/story.gd` (214), `data/dialogue.json` | C++ subsystem reading the same JSON. Subtitles in UMG. Per-body voice files (`_m`, `_f`) by naming rule | S |
| Companion logic | `core/companion.gd` (274) | C++ subsystem: heard-once, cooldowns, silence in duels. Plain rules, easy port | S |
| The Witness | `chars/witness_drone.gd` (1,148), `tools/witness_gen.py` parts | Actor with separate part meshes, station-keeping and avoidance in C++ or Blueprint, light pulse from the dialogue subsystem | M |
| Save, profile, checkpoints | `core/game.gd` (1,997: three slots, atomic write, backup, versions 0 to 5, road checkpoint), `generations.gd`, `rewards.gd`, `secrets.gd`, `stats.gd` | C++ `USaveGame` or JSON through a game-instance subsystem. Keep temp-file-then-rename and the backup. Progression rules are pure logic: port with their tests | L |
| Audio | `core/sfx.gd` (733: six buses Music, Dialogue, Combat, Ambience, Interface, Cinematics with fixed trims, variant pools with pitch and level jitter, master limiter, panned whooshes), ducking in `story.gd` (music down 9 dB under a line) | Sound Classes and Submixes for the six buses, Sound Mix or Audio Modulation for sliders and ducking, **MetaSounds** for the variant pools, Quartz only if music must be beat-synced | M |
| UI | `src/ui/*` (about 11,000 lines, all built in code, palette and widgets in `ui.gd`) | **UMG** with C++ base classes. Common UI is worth a look for navigation. 3D item previews by scene capture. Every screen is a rebuild | L |
| Touch input | `combat/swipe_input.gd` (eight-way swipe fired on distance and speed, not on release), `duel_hud.gd` | C++ on raw touch events with the same thresholds (`min_dist_frac` 0.085, `max_time` 0.35, `min_speed_frac` 0.55). Do not use a stock gesture recogniser: the feel is in firing early | S |
| Streaming | `court_route.gd` sections | Level streaming volumes or World Partition. For a 255 m corridor, plain sublevels are enough. World Partition on iOS is something to verify, not assume | S |
| Router and dev tools | `src/main.gd` (1,491: flow, dev screens, capture flags), `src/dev/*` | Game mode and game instance. Dev capture through Movie Render Queue and automation screenshots | M |

**Tests to carry over.** `tests/` holds twelve suites (about 8,000 lines) run by `tools/test.sh`. They are the
specification of the rules:

| Suite | Covers | Unreal form |
|---|---|---|
| `tests.gd` (2,178) | Duel rules through `DuelSim`: timing windows, parry, block, dodge, stamina, combos, phases, seeded outcomes | Automation Spec tests on the C++ sim, headless. Port first, with the sim. Record seeded event logs from Godot as golden files and replay them in C++ |
| `equipment.gd`, `shop_forge.gd`, `armory.gd` | Data integrity, save migration, rewards, economy guards, that browsing writes nothing | Spec tests on the progression code. Screen behaviour as functional tests |
| `generations.gd`, `campaign.gd`, `secrets.gd` | The three-generation campaign played by bots through the real rules, completion adds to 100 | Spec tests for rules, one functional campaign test |
| `integration.gd`, `fix_pass.gd` | Every screen builds, whole duels by bot, each closed bug held fixed | Functional tests in a test map. The bug list is `docs/BUG_REGISTER.md` |
| `touch.gd` | Synthetic multi-touch into the swipe recogniser | Spec test feeding touch events to the C++ recogniser |
| `cine.gd`, `cine_playback.gd` | The filmed-footage duel | Drop with that system |

## 5. Export and import workflow

1. **Collect** into one folder outside the repo: the 145 GLBs, the knight suits, gear and Witness GLBs, exported world
   GLBs and JSON sidecars (2.3), audio, data. Keep the folder layout of `assets/`.
2. **Static meshes:** import GLB through **Interchange** (Unreal's import framework, which handles glTF). Check the
   first import for scale (metres to centimetres), up axis, normal-map green channel (the files are named `NormalGL`,
   OpenGL convention, while Unreal expects DirectX: confirm whether the glTF path flips it or the texture needs
   "Flip Green Channel") and ORM channel packing.
3. **Textures:** import the 2048 px originals, never Godot's 1024 imports. Let Unreal make mips and compress to ASTC
   for iOS. Set a per-group maximum size or LOD bias per device profile instead of shrinking sources. ORM textures:
   masks compression, sRGB off.
4. **Knights and humanoids:** import one knight as the reference skeletal mesh and create its Skeleton asset. Because
   every humanoid shares bone names and hierarchy, either import the others onto that Skeleton, or keep one Skeleton
   per body and use an **IK Rig plus IK Retargeter** per source. The second is the safer start, since Tripo rest poses
   differ per model (1.2). Reports of glTF skinned-mesh import trouble exist (influences cut to four per vertex, one
   skin split into several meshes in a recent version): if a knight imports badly, convert GLB to FBX through Blender
   and import that. The knight GLBs use a single `JOINTS_0` set, so the four-influence limit should not bite.
5. **Animation:** import the Game Dev Hero FBX (the UE5-skeleton set if the purchase includes it, else the Mixamo set
   in `art/anim_src/gamedevhero/*_Mixamo/`), then retarget to the knights in the IK Retargeter. Import only the 128
   clips named in `tools/anim_pack_clips.json` first, plus locomotion. Root-motion (`RM/`) versions exist and suit
   Unreal better than the in-place ones Godot uses. The CC0 and MIT sets (UAL, Explosive) import the same way. UAL
   already uses Unreal-style bone names.
6. **Audio:** Unreal imports WAV. Effects are already WAV. Voice and music are Ogg in the game: decode to WAV for
   import (no quality gained, the loss is already in) and let Unreal compress for iOS. Where a clean master exists
   (`art/vo_masters/`, `art/music_pt03/`) decide per file whether to start from it, since the game's effect chain and
   loop points would have to be reapplied.
7. **Automate** with Unreal Editor Python (`unreal` module), one script per asset class, driven by a manifest:
   - manifest built from `docs/ASSET_MANIFEST.json` and `docs/AUDIO_ASSET_MANIFEST.json` plus the export folder;
   - static meshes and textures through Interchange import tasks with a fixed pipeline asset; naming and folders by
     prefix (`env_fu_` to `/Game/Env/Future/`);
   - skeletal meshes and animations through Interchange with the target Skeleton set (the Blueprint route does not
     cover skeletal data, Python does);
   - material slots assigned by name to hand-authored material instances, parameters from `materials.json`;
   - a level-building script that reads `props.json`, `instances.json`, `lights.json` and spawns actors;
   - data: JSON to Data Tables if that route is chosen;
   - re-runnable: skip what is unchanged (hash in the manifest), so a new Godot export refreshes Unreal in one command.
   Property names differ between engine versions: write it against the version chosen, from the current API reference.

**Licensing.**

| Asset | Constraint |
|---|---|
| Game Dev Hero animation packs | Commercial use in games is granted and Unreal is named in the licence text quoted in `docs/ANIMATION_SOURCES.md`. Source files must not be redistributed: keep the Unreal project **private**, never in a public repo, and ship clips only inside the packaged game. No-AI-training clause. Re-read the licence page before starting |
| Tripo models, Higgsfield images, voice and music | Generated on the owner's paid accounts and treated as owner-owned in `docs/CREDITS.md`. Confirm each service's current terms for commercial use before release (not re-checked for this note) |
| Quaternius UAL, KayKit | CC0 (`docs/licenses/`) |
| Explosive sample | MIT. Keep the notice |
| Recorded effects | CC0 and some CC BY 4.0: attributions listed in `docs/AUDIO_SOURCES_RECORDED.md` |
| Purchased sound packs | Royalty-free per the sellers. Raw files stay private. Only cut, processed sounds ship |
| Fonts | SIL OFL. Licence files in `assets/fonts/` |
| Unreal Engine itself | Epic's EULA and royalty terms apply to a shipped paid game. Read the current terms before deciding |

## 6. iOS performance: what to measure in the prototype

Nothing has run on a device in either engine (`docs/PERFORMANCE_REPORT.md` is software-renderer counters only). These
are questions for the prototype, not findings.

| Topic | Consideration | Measure |
|---|---|---|
| Renderer choice | Unreal on iOS runs on Metal with a mobile renderer (forward or deferred shading) or the desktop renderer. Epic's documentation says the desktop renderer costs significantly more on mobile | Frame time and heat for mobile forward, mobile deferred, and desktop if it runs, on the same scene |
| Lumen | Epic's mobile Lumen page says Lumen does not currently work on iOS. Assume baked or simple dynamic lighting. Re-check for the engine version in use | Whether static lighting plus one shadowed key light matches the Godot look |
| Nanite | Not listed as supported on iOS, and a recent forum report describes it failing there. Plan on ordinary LODs. The assets are low-poly already (2,000 to 34,000 triangles), so the loss is small | Triangle and draw-call counts per view |
| Shadows | Godot uses one 1536 px directional shadow on mobile (`project.godot`) | Cascade count and resolution that hold the frame rate |
| Anti-aliasing | Godot runs 2x MSAA. Mobile forward supports MSAA, deferred relies on temporal methods | Edge quality on armour at native resolution |
| Resolution and frame rate | The phone has a high-resolution 120 Hz panel (confirm exact figures) | Mobile content scale, 60 against 120 Hz, sustained not peak |
| Thermal | A sword game is played in long sessions | Frame rate after 15 to 20 minutes of continuous combat, device temperature state |
| Texture memory | 145 models x three 2048 px maps is roughly 2 to 3 GB uncompressed. ASTC and streaming cut that sharply, but the budget must be set on purpose | Memory in Xcode Instruments per scene, pool size, ASTC block size against visible quality |
| Shader compilation | First-use hitches on Metal are a known Unreal issue | PSO precaching or a bundled PSO cache, hitch count on first play |
| Loading and streaming | The Godot road builds sections ahead in a few milliseconds a frame | Hitches crossing section boundaries, load time into the chamber |
| App size | The Godot assets are about 1.5 GB before export. An Unreal build adds its own engine weight | Size of the installed app. Check the App Store's current cellular-download and size limits |
| Input latency | The swipe must fire before the finger lifts | Touch-to-cut latency with high-speed video, both engines |
| Audio | Six buses, many short one-shots | Voice count, decode cost, latency of impact sounds |
| Build pipeline | Epic's requirements: a Mac with a compatible Xcode and an Apple developer account. Signed builds of C++ projects need the Mac. Engine and Xcode versions must match Epic's table (one recent Xcode release is listed as incompatible) | Time from commit to build on the phone. Author on the Windows laptop, build and profile on the MacBook |

Sources checked 2026-11-29 (confirm against the engine version chosen):
[Lumen on mobile](https://dev.epicgames.com/documentation/unreal-engine/using-lumen-global-illumination-on-mobile-in-unreal-engine),
[mobile rendering features](https://dev.epicgames.com/documentation/unreal-engine/rendering-features-for-mobile-games-in-unreal-engine),
[iOS development requirements](https://dev.epicgames.com/documentation/unreal-engine/ios-ipados-and-tvos-development-requirements-for-unreal-engine),
[Interchange import](https://dev.epicgames.com/documentation/unreal-engine/importing-assets-using-interchange-in-unreal-engine),
[glTF import](https://dev.epicgames.com/documentation/en-us/unreal-engine/importing-gltf-files-into-unreal-engine),
forum reports (not official): [Nanite on iOS](https://forums.unrealengine.com/t/ios-nanite/2687586),
[glTF bone influences](https://forums.unrealengine.com/t/interchange-gltf-importer-truncates-skeletal-mesh-bone-influences-to-4-per-vertex/2745391).

## 7. Prototype plan

Each step ends in something that can be looked at beside the Godot build. Stop and compare after step 6.

| # | Step | Reuses | New work |
|---|---|---|---|
| 0 | Back up the at-risk files (1.5). Tag the Godot commit. Pick one Unreal version and confirm its Xcode pairing. Empty C++ project, mobile renderer, built and running on the phone | Nothing | Project setup, signing. Proves the pipeline before any content |
| 1 | Both knights in a grey room: import `knight_m_v4.glb` and `knight_f_v3.glb` (or the pair Phone Test 03 ends on), materials, one idle and walk retargeted | Knight GLBs with 2048 px textures, pack FBX, `armor_part` shader as reference | Skeleton, IK Rig, retarget, armour material. First device frame-rate reading |
| 2 | Awakening chamber shell: export from `chamber.gd` with the exporter (2.3), import, author two or three Unreal materials, light it | Chamber geometry, `env_fu_cradle`, `env_fu_pod`, marks from `chamber.gd` | Exporter tool, materials, lighting. First graphics comparison |
| 3 | The awakening, short form: knight in the cradle, get-up, walk to the holder, take the sword. One Sequencer scene from the extracted shot table, voiced lines from `data/dialogue.json` | Shot table from `awakening.gd`, voice `.ogg`, `awakening` music cue, sword from `assets/models/gear/` or `w_knight_sword.glb` | Sequencer scene, hand IK on the grip (Control Rig), dialogue subsystem with subtitles |
| 4 | The Witness wakes and follows | `assets/models/witness/` parts, `witness_discovery` lines | Drone actor (station-keeping, light pulse) |
| 5 | Castle traversal: courtyard sections 0 to 2 (hillside door to the breach, about 130 m) exported per section, streamed, knight under player control with the follow camera | `court_route.gd` and `court_dress.gd` geometry, `env_fu_*` and `env_road_*` props, `layout.json` (anchors, floors), `explore_courtyard` music, footsteps | Stone and ground materials, collision, movement and camera, streaming, ambience |
| 6 | One fully playable encounter, the first on the road (`hollow_soldier` at The Breach) or the Ashen Sentinel if time allows: C++ port of `duel_sim.gd` with its tests, swipe input, animation-driven presentation, duel camera, HUD, sounds | `duel_sim.gd` rules, `tests/tests.gd` cases as golden logs, `data/bosses.json`, `combos.json`, `clip_meta.json`, pack clips, `cls_humanoid.glb` or `ashen_sentinel.glb`, combat effects, `boss_ashen_sentinel` music | Everything in the duel rows of section 4. This is the largest step and decides the comparison |
| 7 | Measure on the phone: section 6 table, the same route and fight in both engines. Capture video of both for side-by-side review | Godot Phone Test 03 build | Measurements, a short written comparison for the owner |

**What the comparison should decide on:** picture (materials, light, shadow, anti-aliasing), animation (do retargeted
pack clips with Control Rig beat the procedural rig for contact, grips and feet), feel (swipe latency, hit timing),
sustained frame rate and heat on the phone, app size, and how many weeks steps 1 to 6 took against the estimate. If
Unreal wins, section 4 is the Chapter I migration list. If not, the exporter, the shot table and the backups are still
worth having.
