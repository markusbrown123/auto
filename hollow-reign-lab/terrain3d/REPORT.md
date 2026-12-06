# Terrain3D prototype for Hollow Reign: measurements and verdict

Isolated lab (`hollow-reign-lab/terrain3d/`, its own `project.godot`, Godot 4.6, Mobile renderer setting). Nothing under
`hollow-reign/` was changed. Terrain3D commit `69699ff` (MIT), godot-cpp `507ed9d`, built from source with
`build_terrain3d.sh`. Contact sheet: `contact_sheet.jpg` (rows road / overview / far, columns Highland | Terrain3D).

## Build
| Target | Result |
|---|---|
| linux x86_64 template_debug / template_release | built, first try (about 7.6 min together, 4 cores). 5.6 MB / 4.9 MB |
| windows x86_64 template_release (mingw-w64, `use_mingw=yes`) | built, first try (about 6 min). 3.8 MB |
| iOS / macOS / Android | not built: iOS needs a Mac with Xcode, and the result is unsigned (`platforms.md`) |

Release libs (Linux 4.9 MB, Windows 3.8 MB, each under 15 MB) are committed; debug libs are git-ignored.

## What was built
1. Heightmap: `tools/export_highland.gd` runs in the main project (read-only; it is a scene outside the game folder passed on the
   command line) and samples `Highland.height()` on its own 4 m grid into `data/highland_height.exr` (1536x1280, sea moved to y=0).
   Behind it (-Z) a ridged-noise massif up to 1100 m, falling in a cliff to the sea on the east; 6 x 5 km, **30 regions**
   (region size 256, vertex spacing 4 m, so a region is 1 km). Not an exact like-for-like of the far hills (the game paints those).
2. Materials: 5 texture layers (turf, scree, rock, sand, road) from textures already in the game (floor_blackwood, floor_roost,
   floor_deep, floor_sanctuary tinted as a stand-in for sand since the repo has no sand, kit_pave), 512 px. Control map painted from
   slope/height/road line (turf to scree to rock, sand at the waterline, paved road); outside the headland the material's own
   auto-shader (slope) texturing is used. Color map carries heather/dry-grass drift.
3. Vegetation: Terrain3D instancer. Same placement rules as Highland's road-edge grass (density 0.8): 31,071 grass + 2,129 tussock +
   9,703 heath cards (Highland's own clump mesh and card textures, exported), 160 crags (Highland's own crag meshes), and a
   126-tree patch of the kit's `veg_dead_tree_a/b.glb` (the only tree meshes in the repo besides 5 MB `env_bw_*` models; no leafy
   tree exists and none was downloaded). Mesh LOD/fade ranges set per asset.
4. Cameras: three fixed cameras in `tools/cameras.json`, rendered in the real game (`highland_bench.tscn`, same Arena/Highland build as
   `sights_view.gd`, generation I) and in the lab from the same coordinates (+76 m for the sea shift).

## Measurements
Software rendering (llvmpipe, 1280x720): **relative numbers only**. Average of 120 frames after a 60-frame warm-up.
Terrain3D's default shader crashes lavapipe (Mobile/Vulkan) in this container (`OpDPdxCoarse is not supported`, SIGSEGV; a
standalone copy of the generated shader compiled fine, the cause was not isolated in two attempts). So the like-for-like
comparison runs **both** in the Compatibility renderer (llvmpipe GL). One Highland run on Mobile/lavapipe is given for reference.
The Mobile renderer path for Terrain3D is therefore **not verified here**; it must be tested on a device (see risks).

| Metric (Compatibility, software) | Highland road | overview | far | Terrain3D road | overview | far |
|---|---|---|---|---|---|---|
| frame ms (relative) | 1075 | 612 | 997 | 1005 | 960 | 1072 |
| draw calls | 93 | 72 | 84 | 143 | 124 | 108 |
| primitives | 317,874 | 213,726 | 315,270 | 409,102 | 330,226 | 388,396 |
| video memory MB (all cameras) | 59.6 | | | 100.5 | | |
| of which textures / buffers MB | 47.5 / 12.1 | | | 91.2 / 9.3 | | |
| static memory MB | 143.7 | | | 74.4 | | |
| load to first frame (ms from engine start) | 4,844 (2,317 build; 21,700 cold shader cache on Mobile) | | | 1,554 (1,194 build) | | |

Highland on Mobile/lavapipe, road camera only: 480 ms, 86 draw calls, 317,874 primitives, VRAM 92.2 MB (textures 68.5), static 153.4 MB.
Static memory is not comparable: the Highland harness runs inside the game, so autoloads (Db, Game, Story ...) are in that figure.
Frame time at about 1 fps is dominated by the software rasteriser; treat Terrain3D as roughly equal to Highland in fragment cost
here, with 1.3-1.5x the draw calls and primitives (instanced cards in 32 m cells + clipmap), not a measured GPU result.

| Cost | Highland (ours) | Terrain3D |
|---|---|---|
| Disk, code | 2,804 lines (highland.gd 1,986 + 11 shaders/inc); no data files, the height field is computed at start | addon source 220 KB + libs 4.9 / 3.8 MB (release) |
| Disk, data | none | 30 regions 2.9 MB; textures 7.2 MB PNG source (19 MB as mipmapped RGBA8 in memory/assets, VRAM-compress to cut); EXR 1.7 MB |
| Lines written for the lab | n/a (existing) | 601 lines (GDScript 485, python 30, shell 40, json 5, config) |
| Hours (this session) | n/a | about 1.5 h wall, of which about 25 min were builds and about 35 min were renders (1 fps software) |
| Errors/warnings in the log | none | 22 warnings ("texture is saved in the scene": textures were built at runtime, harmless); `ERR_CANT_OPEN` ALSA (container, both) |
| Features we have that Terrain3D lacks | road mask at 2 texel/m, painted shadow map, cloud shadow, sea shader with surf, far hill ranges, per-generation seasons | needs porting as custom shader/other nodes |

## Visual verdict (one look at the sheet)
Terrain3D gave the same landform (it is our height data) and a large mountain range and coast at 6 km for almost no extra effort
(30 regions, 2.9 MB). Out of the box, the ground is **worse** than ours: our shader is tinted and lit for this place (green turf, grey
rock, laid road with kerb, surf line, cloud shadow, painted far hills, Ring-Gate scene); Terrain3D's textures are flat and
over-saturated after tinting, the heath cards are solid-colour blobs because our card shader (colour control in RGB, wind, fade) is
not reproduced, the road is a 4 m wide stair-stepped paving strip because the control map is one pixel per vertex (4 m here), and
the mountains came out pale yellow and spiky (my noise and the unshaped rock tint, not a Terrain3D limit). With work these are
fixable (custom shader, lower vertex spacing); this is a tuning gap, not a capability gap. None of the sheet's differences comes
from Terrain3D being unable to draw the same land.

## Risks (iOS / mobile)
- iOS needs a Mac build (`scons platform=ios target=template_release`), unsigned; `platforms.md` reports it working as of Godot 4.2,
  with `max_regions` 64-256 (we use 64 for 30 regions), PNG/TGA (not DDS) textures, ETC2/ASTC import on. Not testable here.
- The Mobile renderer was not verified (lavapipe crash above): the first thing to test on an iPhone.
- Heavy shader: 5 layers x (albedo/normal) texture-array sampling with 4-tap control blending; `performance.md` itself says not to
  expect all features on mobile and offers a `lightweight` shader. Needs a real-device frame-time test; none was possible.
- Control-map resolution equals vertex spacing: a narrow road needs spacing 1-2 m (more regions: 16 for the headland at 1 m) or
  a decal/mesh road.
- Region data is VRAM-resident (height + control + colour per region); no streaming yet (planned v1.2).
- Dependence on a native library built per platform per Godot version (`compatibility_minimum = 4.6`); Godot minor upgrades
  may need a rebuild.
- Estimated costs of dropping our terrain: lose our per-generation look and collision-free height lookups (`Highland.height`
  is used by gameplay and cinematics; Terrain3D has `data.get_height`, a different API).

## Recommendation
**Do not adopt for Highland now.** Our code gives a better-matched, cheaper (no native dependency, no data) result for a 520 x 720 m
headland already tuned for the phone. **Adopt/pilot for a new large outdoor environment** where the player crosses km of land
(a mountain pass, a coast road) or needs editor sculpting, and only after an iPhone test of one region with the `lightweight`
shader. A cheaper way to get Highland's "real mountains behind" is a second, low-resolution Terrain3D node (spacing 16 m, 4-8 km)
used only as scenery behind our own terrain; that needs no change to Highland's ground.

Migrating one real environment (for example Highland) would take: re-author the ground shader as a Terrain3D override shader
(tint, seasons, cloud shadow, surf, road mask: 2-3 days), repaint control maps at 1-2 m with a road mask (1 day), replace the grass
card shader with an instancer-compatible one (1-2 days), port the lookups used by gameplay (`Highland.height/normal/on_road`) to
`Terrain3DData` (1 day), an iOS build and device profiling (1-2 days, Mac needed), and per-generation looks (1 day). About 7-10 days.

## Reproduce
`./build_terrain3d.sh` (libs), `python3 -B tools/prep_textures.py ../../hollow-reign`, run `tools/export_highland.gd` as in its
header, `godot --headless --path . --import`, `godot --headless --path . res://tools/build_world.tscn`, then `tools/run_bench.sh`
and `tools/contact_sheet.sh`.
