# The World Builder: a modular architecture pipeline, its first section, and what it tells us about buying kits

2026-12-01. The owner's question: can we reach professional environment quality ourselves before buying architecture
packs? This is the first version of the pipeline, one section of the fortress built with it, the same views of the
existing fortress beside it, the measured cost, and a plain answer.

**Nothing was bought, no account was made, no credits were spent.** Every outside asset is CC0 (`art/world_kit/SOURCES.md`).
Nothing here has run on a phone. The default game is untouched: the section only appears with the dev flag `--worldkit`.

## Version 8 in one paragraph (2026-12-04, last)

**Section 14.** Dressed stone is weathered (tone in blotches, rain streaks, dirt in its occlusion) and no longer a
flat grey; the two outer-yard flights have raked masonry flanks, coping and dressed nosings; the gate towers'
courses are at the curtain wall's scale (a UV patch to the piece); the inner wall's face is out to its corbels.
Captures now pin the encounter (`--want=4:gate_colossus`). Every view is under 485k primitives on the RTX worker;
no texture added (**27.0 MB**). Sheets (v7 | v8) and the walk: `marketing/world_builder/rtx/v8/`. Open: 14.3.

## Version 7 in one paragraph (2026-12-04, later still)

**Section 13.** From the coordinator's four items and the first of an independent review's ten: all the fortress's
dressed stone (piers, frames, bands, arch rings, steps, coping) is one family of grey, the cream marble's colour
taken out; the inner wall is carried up to its wall-head on both sides of the gatehouse (the old Courtyard's merlons
stood two metres over the kit's wall: a beam in the air); paving under the two gate vaults is stone with water in
its joints; open-yard pools are fewer, feathered, and shallow water shows the stones; the winch housing's back has
straps and a hatch; the west wall's fallen length is broken wall and blocks. Every view is under 475k primitives on
the RTX worker; no texture added (**27.0 MB**). Most of the review's list is still open: 13.3.
Sheets (v6 | v7): `marketing/world_builder/rtx/v7/`.

## Version 6 in one paragraph (2026-12-04, later)

**Section 12.** The guardhouse's roof read as tan boards on the RTX worker because its slates were the kit's dressed
stone, which is a cream marble: found by drawing the same slates in a plain 50% grey there, which came out near white
and neutral, so the light is only the sun, strong on a slope that faces it, and the tan was the map's own colour. The
slates now lose that colour before their tint, are thick, in smaller courses out of bond, each its own tone; the
gables are coped; ridge, plate and coping are greyed towards the wall's stone; so are the stairs' steps. Far pools
have soft edges and a dimmer mirror. Seven 4,224-triangle spheres (six dropped pouches and the shrine's flame) are
now about 100 and 60 triangles: **the barbican view is 474k primitives on the RTX worker (v5 522k)**. No texture was
added: **27.0 MB** computed, as before. Sheets (BEFORE, v5, v6): `marketing/world_builder/rtx/v6/`.

## Version 5 in one paragraph (2026-12-04)

**Section 11.** The barbican seen from the forecourt is under the line: **530k primitives on the software renderer
(v4 651k), 522k on the RTX worker (v4 644k)**, by giving the rebuilt Courtyard one sun cascade to 50 m in place of the
presets' two to 80 m. Measured first: 112k of the 188k shadow primitives in that view were the knight and the foe
drawn into both cascades, not the hill. The outer yard, judged on the RTX worker against the old fortress: the paving
is cool grey setts, each stone its own tone, in dark damp joints (it was sandy and flat); standing water is dark,
smooth and mirrors the sky, and lies round the stones before it covers them; the ivy hangs from wall heads and eaves
in many small trailing cards (it was patches of hand-sized leaves); the guardhouse has a pitched roof of stone slates
on oak rafters, with gables, a ridge and a stack. No texture was added: phone textures stay at **27.0 MB** computed.
Sheets (BEFORE, v4, v5, RTX worker): `marketing/world_builder/rtx/v5/`.

## Version 4 in one paragraph (2026-12-03, later the same day)

The owner's order of work puts the Courtyard third, after combat, and names what v3 left wrong: **section 10**.
The outer yard has its growth and water back (puddles, damp, a walked way, moss in the joints, ivy on the guardhouse,
the guard post, the stair and the gate, chips of stone on the flags). The fallen wall lengths are broken slabs with
strewn blocks, not a box of wall on its side. Our own pieces have a trim sheet (`kit_hrtrim`, made from the CC0
ashlar); the plaster shares the wall's maps, so phone textures stay at **27.0 MB** computed. The forecourt views draw
110 to 130 thousand primitives fewer than v3 and the outer-yard view is back under 393 objects; **the barbican view
from the forecourt is still over 550k (651k; the old fortress draws 588k there)**. Each yard has its own cliff run.
Sheets (before, v3, v4): `marketing/world_builder/v4/` (software renderer) and `marketing/world_builder/rtx/v4/`.

## Version 3 in one paragraph (2026-12-03)

The owner decided against buying the fortress pack; this pass takes the free route as far as it goes: **section 9**.
CC0 only (Poly Haven, ambientCG), nothing bought. The kit has its own vegetation (ivy, grass and dead trees on cards
from scanned leaves, with wind and LODs), a cliff run with a close-up rock layer and feet blended into the turf,
walls broken in stepped courses with leaning sections, fallen lengths and loose blocks, and the causeway and outer
yard are built from it, so the old/new join is gone. Phone textures are computed at **27.0 MB**. It is on with
`--worldkit` or the setting "Rebuilt fortress", off by default. **Not done: the trim sheet. Not met: the outer-yard
view is at 426 drawn objects against the 393 asked for; the winch-yard view is under 550k primitives in the final
frame but within that counter's run-to-run noise.** Sheets (before, v2, v3) are in `marketing/world_builder/v3/`.

## Version 2 in one paragraph (2026-12-02)

A second pass with free assets only, to see how much of version 1's gap money is really needed for: **section 8**.
Seven more CC0 scans (five cliffs and three boulders in all) replace the one rock scaled up, and the road's faceted
stones; three wall runs have broken variants with rubble made from the very blocks that were cut away; the barbican
has its two round towers, braziers and banner back; the textures are at 1K and 512 (**about 26 MB on a phone, computed
the same way as version 1's 49 MB**); the standing stones are toned down; `--nohud` hides the subtitle line. Three-way
sheets (before, v1, v2) are in `marketing/world_builder/v2/`. **Not done: our own trim sheet** (section 8.4). Sections
1 to 7 below are version 1 as written; where version 2 changed a fact, section 8 says so.

## The short answer (version 1)

- **Yes for walls, gates, passages, mechanisms and the fortress's own identity; no for cliffs, vegetation, damage and
  variety.** With free scanned masonry and our own Blender pieces, the winch yard stops looking like planes with
  drawn blocks and starts looking like a built place (`marketing/world_builder/cmp_winch_yard.jpg`,
  `cmp_inner_gate.jpg`, `cmp_gate_passage_inside.jpg`). It is not yet what a good paid kit looks like close up.
- **The pipeline is the larger gain.** The next section costs hours, not days, and a bought kit would enter through the
  same scripts, grid, material library and catalogue.
- **Cost:** level with the existing section in the winch yard; over the primitive line from the forecourt (752k
  against a 550k line, where the existing fortress is 590k); about 49 MB of textures on a phone as built, 27 to 36 MB
  with the choices in section 5. Nothing has run on a phone.
- **Where money would most raise quality:** a cliff and rock set and a vegetation set first; then one damage-state
  castle kit. Not walls: free walls are good enough to carry our own pieces.

## 1. What exists now

| What | Where |
|---|---|
| The untouched 4K originals, outside git and outside Godot's import | `art/world_src/` (git-ignored); restored exactly by `python3 -B tools/fetch_polyhaven.py` from `tools/polyhaven_sources.json` (URL, size, md5 per file) |
| Sources and licences | `art/world_kit/SOURCES.md` |
| The pipeline | `tools/worldkit/` (below) |
| Editable source of our own pieces | `art/world_kit/hr_kit_custom.blend` (290 KB; textures linked, nothing packed) |
| Godot-ready pieces | `assets/world/kit/meshes/*.glb` (v1: 41 pieces: 22 fort, 18 ours, 1 rock; v2: 56: 28 fort with the damage states, 20 ours, 8 rocks; one GLB each, no textures inside) |
| Material library | `assets/world/kit/materials.json`, `assets/world/kit/tex/` (1K and 2K), `src/world/kit_surface.gdshader`, `src/world/world_kit.gd` |
| Catalogue with thumbnails | `docs/WORLD_KIT_CATALOGUE.md` (generated) |
| The section | `src/world/kit_section.gd`, behind `--worldkit` |
| Proof of breadth | `src/dev/kit_mood.gd` (`tools/dev/kit_mood.sh`), `marketing/world_builder/mood_*.jpg` |
| Before/after | `marketing/world_builder/` |

### The pipeline, in order

| Step | Command | Does |
|---|---|---|
| 0 | `python3 -B tools/fetch_polyhaven.py` | Restores and md5-checks the originals. `--add <id> --model` or `--maps diff,nor_gl,arm` adds a Poly Haven asset to the manifest |
| 1 | `blender -b <fort .blend> --python tools/worldkit/export_fort.py -- --bake-ao` | Each of Modular Fort 01's 22 pieces to its own GLB: modifiers applied, rescaled to the grid, kit material names, collision proxies, sockets; occlusion baked per piece on the unique UV |
| 1b | `blender -b <rock .blend> --python tools/worldkit/export_rocks.py -- <name> [tris]` | A scanned rock to a decimated cliff piece |
| 2 | `blender -b --python tools/worldkit/exr_to_png.py` then `python3 -B tools/worldkit/build_textures.py` | 1K and 2K albedo, normal and ORM per library entry; the masks |
| 3 | `blender -b --factory-startup --python tools/worldkit/build_custom.py` | First authoring of our own pieces as code into the editable .blend. Afterwards the .blend is the source |
| 4 | `blender -b art/world_kit/hr_kit_custom.blend --python tools/worldkit/export_custom.py -- --thumbs` | Our pieces to GLB: unique UV1 packed into one atlas, mask and occlusion baked, collision, sockets, thumbnails |
| 5 | `godot --headless --import`, then `godot --headless --editor --script tools/worldkit/import_kit.gd` | Import; normal-map flag, 2K size limit and mipmaps set through the editor's importer (as `tools/texture_import.gd` does), never by editing `.import` files |
| 6 | `python3 -B tools/worldkit/make_catalogue.py` | The catalogue |
| U | add `-- --unreal <dir>` to steps 1 and 4 | FBX per piece with LOD0, LOD1, LOD2 and UCX_ collision |

Blender 4.2.9 LTS, the official Linux build, lives in `/opt/blender` (not in the repository) and runs headless.

## 2. Conventions (region-agnostic)

These hold for every environment type, in Blender, in Godot and in the Unreal notes.

- **Units and axes.** Metres. Blender Z up, exported Y up. A run of wall starts at its pivot and extends along +X. What
  stands against a wall has its back on the wall plane and faces +Z in the engine (-Y in Blender). A free-standing
  piece's pivot is the middle of its foot.
- **Grid.** 1 m for placement, 0.5 m in height, **6 m structural module**: a full wall is 12 m, a half 6 m, a passage
  bay 6 m, an arcade bay 6 m, a stair 6 m wide. Fine dressing may use 0.25 m.
- **Why 6 m.** Modular Fort 01 is not on a round grid (14.563 m and 14.82 m runs). Each family is scaled once so a full
  run is exactly 12.000 m (thick x 0.8240, thin x 0.8097); walls come out 7.0 m high, the wall-walk at 6.2 m. A bought
  kit on a different module is rescaled the same way, once, in its export script.
- **Snapping.** Blender: the .blend has absolute grid snapping on at 1 m and the pieces laid out on it. Godot:
  `WorldKit.snap()` and whole-metre positions in `kit_section.gd`; in the editor, Transform > Configure Snap at 1 m and
  90 degrees gives the same result because every pivot is on a grid corner. Exceptions are commented at the piece
  (a floor edge of the existing route that is not on the grid).
- **Sockets.** Named empties in the GLB (`<piece>_socket_a`, `_b`, `_gate`, `_light`...), listed in the catalogue;
  `WorldKit.socket()` reads them.
- **Names.** `fort_*` Modular Fort 01; `hr_<region>_<piece>` ours (`hr_fort_`, `hr_tech_`, `hr_cit_`, `hr_ring_`);
  `rock_*` scans. Materials `kit_<surface>`. Collision `<piece>_colN-convcolonly` (Godot's suffix), `UCX_<piece>_NN`
  in the Unreal export.
- **UVs.** UV0 tiles (metres over the material's `tile_m`, box-mapped for our pieces). UV1 is unique: one shared
  atlas per family (the fort's own; an 8 x 8 cell atlas for ours) holding the mask (R leaks, G stains or dirt,
  B moss or verdigris) and the baked occlusion in alpha.
- **Trim sheet.** `kit_trim` is Poly Haven's trim sheet (mouldings in the upper 45%, coursed blocks below). Pieces that
  use it need trim-sheet UVs; ours use the plain `kit_ashlar` instead and do not depend on it. A trim sheet of our own
  (bronze bands, ceramic inlay, mouldings) is the first thing a second pass should add.
- **LOD.** LOD0 is the bevelled mesh in the GLB; the engine generates its automatic LODs at import. The exporters also
  make LOD1 (the same piece without bevels, about a quarter to a half of the triangles) and LOD2 (decimated), written
  to the Unreal FBX and counted in the catalogue.
- **Collision.** Convex proxies only: one hull for a run or a prop; two for a corner; jambs and lintel for anything
  with an opening, authored as boxes in the .blend (`<piece>_colN` children). The game walks on data
  (`CourtRoute.FLOORS`), not on physics, so in Godot they are for later use and for Unreal.
- **Regions.** A piece carries surface slots, not finished materials. `WorldKit.material(slot, region)` gives the same
  maps a region's tint and ageing: `fortress` (grey-warm, mossy), `citadel` (white, clean), `tech` (dark, dry),
  `underground` (cold, damp), `forest`. That is how one library serves all five environment types.
- **Texture tiers.** Every map at 1K; 2K only where a camera comes close to a large flat face (the rubble wall, the
  paving). `--kittex=1k|2k` forces a tier. ORM packing: R occlusion, G roughness, B metal (glTF and Unreal order).
  The phone's formats come from the project's VRAM compression setting (ASTC/ETC2).

## 3. The section

The barbican, the winch yard and the gate passage (stops 3 to 5 of the Courtyard road; sections 2 and 3 of
`court_route.gd`). Run it: `--screen=routewalk --from=2 --until=5 --worldkit` (or any road start with `--worldkit`).

Kept exactly: the floors, every way and stop, both portcullises by name, the winch and the well where their
interactions stand, the banner over the barbican's officer, the doorway into the murder hole, the encounters, the
lamps, the route's own grass, clutter, chain and dead. Changed: the architecture round them.

- **Modular Fort 01:** curtain walls east, west and south, the wall-walk arcade along the west side, the postern, the
  inner wall's two runs, two round towers.
- **Our own:** the gatehouse with its bronze ring band (used twice: barbican and inner gate), the vaulted passage bays
  (five, one with the murder hole's doorway), buttress piers with conduit risers at the wall joints, a seam of old
  machinery in the east wall, conduits and a junction, the winch, the well, the engine node, wall lamps.
- **Scan:** one rock face, four times as cliff behind the west curtain and twice as an outcrop in the yard.
- **Skyline:** forty standing stones of the Ring on the high ground beyond the keep (one piece, drawn forty times),
  under the planet and its ring that the far layer already had.

**Time.** About six and a half hours of wall time over two sittings, of which about four were work and the rest
waiting (the shared render lock, bakes, imports). Of the work, roughly: the pipeline and material library 2 hours; the
18 pieces of our own 1 hour; laying out the section (about 65 placements) 45 minutes, and two rounds of fixes from
stills another 30; the comparison and measurement harness 30 minutes. An agent's hours, not an artist's: a person
doing the same in Blender by hand would be slower at the scripts' part and better at the pieces.

## 4. Before and after

All in `marketing/world_builder/`. Each `cmp_<view>.jpg` is the two frames side by side, labelled; `<view>_before.jpg`
and `<view>_after.jpg` are the full 1920 x 1080 frames. Same camera position, target and field of view, same
resolution, same renderer (software Vulkan), same preset, same frame of the same dev walk. The only difference is
`--worldkit`.

The four named views of `marketing/graphics_pass/materials/` were re-shot rather than reused: their camera arguments
were not recorded, and two of them look at the outer yard, which this section does not rebuild. `winch_yard` and
`gate_passage` are matched to the originals by eye; `wall_section` and `yard_wide` are the same kinds of view moved
into the winch yard; `outer_yard` is the original `yard_wide` direction, where only the barbican in the distance changes.

| Sheet | What it shows | Read |
|---|---|---|
| `cmp_winch_yard.jpg` | The winch yard from its south side (the audit's winch-yard view) | **Better.** Real masonry, an arcade and a mechanism where there were ruled planes and a cylinder. Lost: the puddles, the ivy on the gate wall, the fallen crenels |
| `cmp_wall_section.jpg` | The east curtain from 10 m | **Better, and the clearest case.** Stone with depth, piers, the conduit and the seam of machinery: it is Hollow Reign's wall now |
| `cmp_yard_wide.jpg` | The yard toward the inner gate | **Better**, and it shows the repetition: one stone, one merlon, everywhere |
| `cmp_inner_gate.jpg` | The inner gate from 8 m | **Better.** A round arch with depth and the bronze ring band, against a flat face with a grille |
| `cmp_gate_passage_inside.jpg` | Inside the gate passage | **Better.** A barrel vault with ribs and a doorway, against a box |
| `cmp_west_wall.jpg` | The yard's west side | **Better** on the wall and arcade; the winch's plain white counterweight housing is the weakest piece of ours |
| `cmp_gate_passage.jpg` | The barbican from the forecourt (the audit's gate-passage view) | **Mixed.** The arch and passage are better. The barbican lost its two round towers, its braziers and its banner (the banner is still placed but hidden in the masonry): a plainer front |
| `cmp_forecourt.jpg` | Forecourt and barbican from the stair head | **Mixed**, the same reason |
| `cmp_barbican_inside.jpg` | Inside the barbican's passage | **Better** |
| `cmp_outer_yard.jpg` | From the outer yard, which is not rebuilt | **Worse as a picture.** The old towered barbican has the stronger silhouette; the kit's stone reads darker beside the old pale blocks, so the join between old and new shows; the standing stones are too pale and too close in the haze |
| `cmp_skyline.jpg` | The skyline north | **Mixed.** The Ring's standing stones are there at last, and they need art direction (size, spacing, tone) |

Also: `crop_close_ours.jpg`, `crop_close_scan.jpg`, `crop_cliff.jpg` (1:1 crops for section 6), `mood_citadel.jpg`,
`mood_citadel_close.jpg`, `mood_facility.jpg`, `mood_facility_close.jpg` (the proof of breadth: only kit pieces and the
library, the same grid and regions; the citadel's sky is blown out and its stone is beige rather than white: a mood
still, not a look), and `walk_worldkit.mp4` (42 s, 960 x 540: the dev walk from the forecourt through the barbican into
the winch yard; recorded before the last two fixes, the occluders and the piers' move).

## 5. Cost

Measured in the same runs that made the stills: 1920 x 1080, software renderer, desktop texture formats, the default
preset, `--screen=routewalk`, one frame per camera. Primitives include the shadow passes. **Nothing has run on a phone.**
Run-to-run variation is real: the same view of the existing fortress gave 390k and 494k primitives in two runs (what
has streamed in by the third second differs), so read differences under about 50k as noise.

| View | Before: draw calls / primitives | After: draw calls / primitives |
|---|---|---|
| winch_yard | 232 / 494k | 265 / 490k |
| wall_section | 76 / 96k | 94 / 145k |
| yard_wide | 178 / 450k | 237 / 446k |
| inner_gate | 160 / 351k | 201 / 422k |
| gate_passage_inside | 146 / 344k | 176 / 361k |
| west_wall | 136 / 211k | 149 / 307k |
| gate_passage (barbican) | 279 / 590k | 328 / 752k |
| forecourt | 276 / 446k | 297 / 588k |
| barbican_inside | 241 / 291k | 252 / 409k |
| outer_yard | 342 / 482k | 393 / 622k |
| skyline | 315 / 427k | 355 / 572k |

| Memory (engine counters, desktop formats) | Before | After | Difference |
|---|---|---|---|
| Video memory, winch-yard run | 352.7 MB | 386.3 MB | +33.6 MB |
| Video memory, forecourt run (both kit sections loaded) | 377.9 MB | 411.4 MB | +33.5 MB |
| Texture memory, winch-yard run | 201.2 MB | 233.2 MB | +32.0 MB |
| Texture memory with every kit map at 1K (`--kittex=1k`) | | 225.2 MB | +24.0 MB |
| Texture memory with wall, paving at 2K (`--kittex=2k`) | | 241.2 MB | +40.0 MB |

**Against the budgets** (`docs/GRAPHICS_AUDIT.md` sections 13 to 17):

- **Primitives, 550k line.** In the winch yard the kit is inside it and level with the existing section (490k against
  494k). From the forecourt, where the barbican, the winch yard beyond it and the outer yard are all drawn, it is
  **over: 752k against the existing fortress's own 590k** (which is already over the line there).
- **Draw calls, about 270.** 20 to 60 more than before in every view; over in the forecourt views (297 to 393), where
  the existing fortress is over too (276 to 342).
- **Texture memory, 60 MB for the phone.** The existing walls use almost no texture memory (their blocks are drawn by a
  shader); the kit's are photographs. In the phone's block formats at 8 bits a pixel with mipmaps, the section's maps
  are: 2K wall set 16.8 MB, seven 1K sets 4.2 MB each, two 1K masks 2.8 MB: **about 49 MB as built, about 36 MB
  with everything at 1K** (computed from the files, not measured on a device). The road already holds about 48 MB of
  figure textures. So the kit does not fit beside them inside 60 MB as built.
- Per-pixel cost: 5 texture reads on kit surfaces (3 maps, mask, detail) against the masonry shader's 3 and its
  arithmetic. Not measured.

**What was already done to bring it in** (and is in the numbers above):

- Every piece its own instance, not one merged mesh per material: the engine's automatic LODs and per-piece culling.
  Merged (`--kitmerge`) the winch-yard view was 601k to 720k primitives over four runs; instanced 490k to 508k over
  three. Draw calls were about the same either way.
- Bevels at one segment instead of two: our pieces came down by about half, to 28k triangles in total.
- The cliffs cast no sun shadows. Occluders inside the solid masonry (walls, gatehouse blocks, passage walls).

**What brings the rest in**, in order of how sure it is:

1. **Textures to 1K with the three small surfaces at 512** (trim, plaster, ceramic) and the masks at 512: about 27 MB
   on the phone. The 2K wall is only worth it within about 3 m; `crop_close_scan.jpg` is 2K.
2. **Share one map set between wall and plaster**, and build our own trim sheet in place of ashlar plus trim: two
   sets fewer, about 8 MB.
3. **Explicit LOD1 for the gatehouse, bays and piers in Godot** (the unbevelled meshes the exporters already make:
   a quarter to a half of the triangles) with a visibility range, rather than leaving it to the automatic LODs. The
   barbican view draws two gatehouses and five bays at full detail.
4. **The road's own streaming**: from the forecourt the winch yard is behind the barbican. The occluders hide part of
   it; shortening `AHEAD` for kit sections, or a door-sized portal test at the passage, hides the rest. The sun's
   second shadow cascade redraws every wall out to 80 m; kit pieces beyond 30 m could be left out of it.
5. If it is still over on a device: ASTC 6x6 for colour and ORM (not a setting this engine exposes; it would be in
   Unreal), which is another 55% off those maps.

## 6. Assessment

Read strictly, from the stills.

### 6.1 What we can make ourselves at this quality

- **Masonry structure from free scans: yes, now.** The curtain walls, towers and arcade are a professional CC0 kit with
  photographed stone, a real batter, copings and merlons with thickness. Seen from 3 m to 40 m they hold
  (`cmp_winch_yard.jpg`, `cmp_wall_section.jpg`, `cmp_west_wall.jpg`).
- **Our own architecture and mechanisms, modelled as code in Blender: yes, to a point.** The gatehouse, the vaulted
  passage, the piers, the winch, the conduits and the seam panel are clean, bevelled, correctly proportioned pieces
  with baked occlusion and rain marks. At 5 m and beyond they read as designed architecture and they are what makes
  the place Hollow Reign and not a castle pack (`cmp_inner_gate.jpg`, `cmp_gate_passage_inside.jpg`, `cmp_wall_section.jpg`).
- **The limit is the hand.** Everything of ours is built from boxes, cylinders, arcs and outlines by a script, with
  tiling textures box-mapped over it. There is no sculpting and no high-polygon bake: no chipped arris, no worn step,
  no carved moulding, no statue, no rubble that was once this wall. Within 2 m our dressed stone is a flat face with a
  photograph on it and a ruled edge (`crop_close_ours.jpg` beside `crop_close_scan.jpg`).
- **Time.** See section 3. The honest unit is: a new piece of this kind is 10 to 30 minutes including its export and
  bake; a section assembled from existing pieces is about an hour, most of it looking at stills.

### 6.2 Where a bought kit would clearly beat this (with the evidence)

1. **Cliffs and rock.** One scanned rock face, decimated to 6,000 triangles and drawn four times at 3 to 4.4 times its
   size, is what stands for the cliff. Scaled up, its 1K texture is about 25 texels a metre and its silhouette repeats
   (`crop_cliff.jpg`, `cmp_forecourt.jpg`). The concepts are half cliff. A professional cliff set (large pieces
   authored at this size, tiling plus macro maps, blended into the ground) is the single largest visible gap. Poly
   Haven's big coastal cliffs are free but 0.9 to 2.9 million triangles each: usable only after a real retopology and
   bake, which is days of work per piece and exactly what a bought mobile-ready set saves.
2. **Variety.** The yard is three wall variants and one stone. Every run of curtain has the same rubble face, the same
   merlon, the same coping (`cmp_yard_wide.jpg`: the east wall, the south wall and the inner wall are one surface).
   A paid castle kit brings 100 to 300 pieces: several wall bondings, doors, windows, buttresses, roofs, timber.
3. **Damage states.** The place is called the Fallen Courtyard and nothing in the kit has fallen. Modular Fort 01 has
   no broken variants; ours have none. The existing fortress fakes it (felled merlons, stains) and in that one respect
   reads as more ruined than the new one (`cmp_winch_yard.jpg`, the left wall's crenels). Broken walls, breaches,
   rubble piles that match the wall they came from: a bought ruin kit, or sculpting.
4. **Close-up detail.** Section 6.1's last point. Paid kits ship unique baked normals on their hero pieces.
5. **Vegetation.** The ivy and grass are the route's existing cards; nothing here improves them, and they now look
   cheaper against scanned stone (`cmp_winch_yard.jpg`, the grass tufts on the cobbles). A foliage set (ivy, grass,
   dead trees with proper cards and wind) is the second-largest gap and is not something we can model ourselves well.
6. **Roofs, timber, interiors, clutter.** No roof pieces, no doors, no carpentry. The winch-house became an open
   arcade because there was nothing to roof it with.
7. **Paving.** One cobble scan mapped from above. It reads as a road, not as a laid yard: no kerbs, drains, worn
   wheel lines or puddles (the existing shader's standing water is gone in the after frames).

What a purchase would **not** improve much: plain wall runs (the free ones are good), and anything that carries the
identity (bronze, ceramic, conduits, the ring gate, the standing stones), which no pack has and we must keep making.

### 6.3 The five environment types: what the system gives, what each still needs

| Environment | In the kit now | Free (CC0) sources that fit | Our own modelling needed | A purchase would help with |
|---|---|---|---|---|
| **Rocky fortress** | 22 fort pieces, gatehouse, vault bays, piers, winch, well; wall, trim, plaster, pave, rock sets | More Poly Haven masonry sets (castle_brick, medieval_blocks) as extra wall surfaces for the same pieces | A trim sheet of our own; broken variants of the wall runs; roofs | **Cliffs; damage states; variety** |
| **White citadel** | Column, arcade bay, stair, spire, standing stone; the pale ashlar set under the citadel region (`mood_citadel.jpg`) | Marble and limestone sets on Poly Haven and ambientCG | Most of it: domes, tiers, tracery, balustrades are geometric and suit scripted modelling; needs a designed motif set and a white trim sheet | Sculpted ornament and statuary only; a classical-architecture kit would save about a week of modelling |
| **Ancient technological facility** | Conduit run, elbow, junction, seam panel, lamp, engine node, round door; bronze and ceramic sets under the tech region (`mood_facility.jpg`) | Metal and ceramic scans (ambientCG has dozens); Poly Haven's modular pipe sets as geometry | All of it by design: this is the game's identity and no pack matches "bronze and ceramic, Infinity Blade level". Scripted hard-surface modelling is the right tool | Nothing structural. Possibly a sci-fi greeble/decal sheet |
| **Forest (Blackwood, the highlands)** | Rock piece; nothing else. Bark was fetched and then left out of the build (no piece uses it) | Poly Haven has scanned trunks, stumps, roots, rocks, ground textures; few game-ready trees with foliage cards and LODs | Ground blending, path pieces | **Trees and undergrowth with LODs and wind: buy.** This is the type the system helps least |
| **Underground (the Holding, crypts, the Lamphouse, the Engine)** | Vault bays (with and without a doorway), conduits, the murder-hole room built in code, the underground region's cold damp tint | Rock and cave-wall scans, brick vault textures | Vault variants (groin, pointed, a junction, a stair bay), cave-wall pieces from decimated scans | A cave/mine set if natural caverns are wanted; built vaults we can do |

### 6.4 What carries over to the bible's other regions

- **All of them:** the fetch-and-verify manifest, the export scripts, the grid and pivots, the material library with
  regions, the UV1 mask and occlusion convention, the collision and LOD rules, the catalogue generator, the before/after
  harness (`--nohud`, fixed cameras), the Unreal export.
- **Blackwood:** the rock piece and the fort walls for its ruined watch posts; needs trees (above).
- **The Holding:** vault bays, piers, conduits, lamps, the underground region; needs cell doors and a stair bay.
- **The Citadel:** the citadel pieces and the standing stones; the gatehouse's ring band as its recurring motif.
- **The Cathedral of Ash:** the arcade bay and column re-proportioned to a pointed arch, a new region ("ash": charred,
  no moss, soot in the dirt channel). Tracery and vault ribs suit scripted modelling.
- **The Lamphouse:** the tech pieces and the engine node are its vocabulary; needs the lamp itself and catwalks.
- **The highlands:** the Ring's standing stones (already on the Courtyard's skyline), rock pieces, the fort walls as
  distant outworks.

### 6.5 How much faster the next region is

Estimates from this pass, not measurements of a second one.

| Work | This first time | With the system in place |
|---|---|---|
| Bringing in a CC0 or bought kit (fetch, rescale to the grid, per-piece GLBs, collision, textures, import settings) | about 2 hours, mostly writing `export_fort.py` and `build_textures.py` | 20 to 40 minutes: a copy of the export script with the new kit's scale and names; the rest is the same commands |
| A new surface in the material library | about 30 minutes each at first | 5 minutes: one line in `materials.json`, one `fetch --add`, one build |
| A new piece of our own | 10 to 30 minutes | the same; this does not get faster, it is the real work |
| Assembling a section of about 70 pieces | about 1 hour | about 1 hour; less once more pieces exist to choose from |
| A new region with about 8 new pieces and 2 surfaces | (the whole of this pass: about a working day) | about 3 to 5 hours to a first lit still |

### 6.6 Recommendation

1. Keep the free walls and our own pieces for structure and identity. Do not buy a wall kit for walls.
2. If one thing is bought, buy **cliffs and rocks**, mobile-ready, with tiling and macro variation. If two, add
   **vegetation**. If three, a **ruined-castle kit** for damage states, roofs and timber, brought in through
   `export_fort.py`'s pattern and re-skinned with the library's stone so it matches.
3. Before any purchase, one more free pass is worth doing because it is cheap: our own trim sheet, broken variants of
   three wall runs (boolean cuts and a rubble pile from the cut pieces), and a second rock scan.
4. `docs/ARCHITECTURE_ASSET_OPTIONS.md` lists the candidate packs and prices; this document is the evidence to read
   it with.

## 7. Unreal import notes

Nothing in the kit depends on Godot: static meshes, two UV sets, three standard maps and one mask per surface, convex
collision, no Nanite and no Lumen needed. Not tested in Unreal (there is no Unreal here); the FBX files were written
and reopened in Blender only.

- **Export:** `-- --unreal <dir>` on `export_fort.py` and `export_custom.py` writes `SM_<piece>.fbx`: an FBX LOD group
  holding `<piece>_LOD0`, `_LOD1`, `_LOD2`, and `UCX_<piece>_NN` convex hulls. Metres with unit scale applied (Unreal
  reads 1 m as 100 units), -Y forward, Z up.
- **Import:** as static meshes with "Import Mesh LODs" on and "Combine Meshes" off. If the UCX hulls are not picked
  up from inside the LOD group, re-export with the hulls as siblings of the group or let Unreal build simple collision
  from the LOD2 mesh; pieces with openings (gatehouse, vault bays, arch bay) need their authored hulls.
- **Nanite:** leave off for the phone. On desktop the pieces are valid Nanite meshes if wanted.
- **Master material** (one, with instances per surface and region), the same as `kit_surface.gdshader`:
  albedo x tint -> lerp to leaks colour by mask.R x leaks -> multiply by stains colour by mask.G x stains -> lerp to
  moss colour by mask.B x moss -> base colour; ORM.G (+ detail) -> roughness; ORM.B -> metallic; ORM.R x mask.A ->
  ambient occlusion; normal map (OpenGL convention: flip green in Unreal's import, or tick "Flip Green Channel").
  Mask on UV channel 1. The detail layer is `detail_stone` / `detail_steel` from the materials pass, tiled.
  `world_uv` (floors) is Unreal's WorldAlignedTexture.
- **Textures:** import the 2K files from `assets/world/kit/tex/` (or rebuild 4K from the originals: add 4096 to a
  material's tiers in `materials.json`). ORM and masks with sRGB off; mobile compression ASTC 6x6 for colour and ORM,
  ASTC 4x4 for normals.
- **Placement:** `kit_section.gd` is a list of piece, position, yaw. Godot is right-handed with Y up, Unreal
  left-handed with Z up, in centimetres: place one wall and one gatehouse first and settle the axis and yaw sign on them
  before converting the list.
- **Lighting:** the stills use one sun, sky ambient and baked occlusion; no lightmaps, no probes. Unreal's mobile
  renderer would want baked lighting for the passages.

## 8. Version 2: the free pass (2026-12-02)

The question for this pass: before any purchase, how much of the gap in section 6.2 do free assets close, and what is
left for money? **Nothing was bought.** Every new asset is CC0 from Poly Haven (`art/world_kit/SOURCES.md`); nothing is
from Megascans or Fab. Still behind `--worldkit`; the default game is untouched; nothing has run on a phone.

### 8.1 What changed

| Gap (section 6.2) | What version 2 did | Where |
|---|---|---|
| Cliffs: one scan drawn four times | Five different scanned cliffs (`rock_face_a`, `rock_face_b`, `cliff_mountain`, `cliff_nama_a`, `cliff_nama_b`) and three boulders (`boulder_a/b/c`), each decimated to 2,400 to 7,000 triangles with LOD1 (a third) and LOD2 (a tenth) in the GLB, swapped by distance. Eight scans share **two** 1K map sets: each scan's own unwrap sits in one cell of a 2 x 2 atlas, colour-matched so rocks from different places sit together. Turf on what faces up, from the same shader | `tools/worldkit/rocks.json`, `export_rocks.py`, `build_rocks.sh`, `build_textures.py` (`atlas`), `WorldKit.lods` |
| Faceted boulders on the hill and in the yards | They were the existing fortress's own stones (`CourtRoute._rocks`, the dressing's crags). With `--worldkit` both are now the scanned boulders, batched | `KitSection.boulders` |
| Damage states: none | Three runs have a `_broken` variant and a `_rubble` heap: a breach in the middle of a full thin run, the fallen end of a thick run, a half run down to its lower courses. The wall is cut into upright strips, each broken off at its own height by a tilted plane and capped (slot `kit_core`: the wall's maps from the world's axes, darker). The rubble is the cut-away part itself, split into blocks by random planes and heaped under the breach, so it is made of that wall's stone and coping. In the winch yard: the east curtain breached over the sea, the west half run down, the inner wall's east end fallen into the corner, two scatters of fallen merlons in the open yard, one at the barbican's east tower | `export_fort.py --broken` (`BREACHES`), `kit_section.gd` |
| The barbican lost its towers, braziers, banner | Two round gate towers of our own (`hr_fort_gate_tower`, 16 m, UVs wrapped round the axis, a bronze ring band), the west one with a green copper roof (`hr_fort_tower_roof`), the east one open as it was; the route's own braziers lit either side of the gate; the banner on the west tower's face | `build_custom.py`, `kit_section.gd` |
| Old pale blocks beside darker kit stone | The fortress region's wall tint raised 12%. The join is still a join: the outer yard is not rebuilt (8.3) | `WorldKit.REGIONS` |
| Standing stones too pale in the haze | A weathered grey-blue instead of the citadel's white; the fog lifts them as it does the far keep | `KitSection.far` |
| Texture memory | Wall, paving, ashlar and the two rock atlases at 1K; trim, plaster, bronze, ceramic and both masks at 512 (`--kittex=512|1k|2k` still forces a tier; the 2K wall and paving stay in the library) | `materials.json` (`default`), `WorldKit._tier` |
| `--nohud` left the subtitle line in | Hides every canvas layer but the fader | `src/main.gd` |

The kit is now 56 pieces (28 from Modular Fort 01 including the six damage pieces, 20 of our own, 8 scanned rocks):
`docs/WORLD_KIT_CATALOGUE.md`.

### 8.2 Three-way sheets

`marketing/world_builder/v2/cmp_<view>.jpg`: BEFORE (today's default game) | v1 (the frames recorded for version 1) |
v2, the same eleven cameras, 1920 x 1080, fov 55, software renderer, default preset, the same frame of the same dev
walk. `<view>_before.jpg` and `<view>_v2.jpg` are the full frames. The BEFORE frames were shot again for this pass (the
default game has moved on since version 1 and `--nohud` now hides the subtitle); the v1 frames could not be re-shot
without rebuilding version 1, so they still carry the subtitle line. `crop_cliff.jpg` is the same 1:1 crop of the hill
from all three. `walk_worldkit_v2.mp4` (90 s, 960 x 540) is the dev walk from the forecourt through the barbican and the winch
yard, the winch turned, to the mouth of the gate passage, where the walk stops at the passage's foe; the HUD is on
(`--nohud` only acts with a fixed dev camera).

| Sheet | Read of v2 against v1 |
|---|---|
| `cmp_outer_yard.jpg` | **The largest change.** The towered gate is back (one roofed in green copper, one open), with braziers and the banner; the hill's faceted stones are scanned boulders and a varied cliff line; the standing stones no longer glow. The old pale wall beside the kit's stone is still a visible join |
| `cmp_skyline.jpg` | Better: towers against the sky, the stones grey in the haze |
| `cmp_gate_passage.jpg`, `cmp_forecourt.jpg` | Better: towers, braziers, banner. The towers' stone is one tiling wall surface wrapped round them and reads plain between the ring band and the parapet |
| `cmp_wall_section.jpg`, `cmp_yard_wide.jpg` | The east curtain is breached and steps down to the sky; small heaps at its foot. The breach's edges are straight cuts |
| `cmp_winch_yard.jpg`, `cmp_west_wall.jpg`, `cmp_inner_gate.jpg` | Little change from these cameras: the fallen masonry is modest and mostly outside these frames; the walls are a little lighter. The winch's plain white housing is still the weakest piece |
| `cmp_gate_passage_inside.jpg`, `cmp_barbican_inside.jpg` | Unchanged in substance (what stands in the passage differs between runs: it is the game, not the kit) |
| `crop_cliff.jpg` | The faceted stones of BEFORE and v1 are gone; the cliff is several different scans |

### 8.3 Cost, measured again

Same method as section 5 (one frame per camera; primitives include the shadow passes; desktop texture formats;
software renderer). BEFORE and v2 were measured in this pass; v1 is the number recorded in section 5. Run-to-run
variation of 50k to 100k primitives is normal (the BEFORE winch-yard view was 494k in version 1's run and 390k today).

| View | BEFORE today: draw calls / primitives | v1 (recorded) | v2 |
|---|---|---|---|
| winch_yard | 253 / 390k | 265 / 490k | 248 / 603k |
| wall_section | 68 / 96k | 94 / 145k | 94 / 168k |
| yard_wide | 199 / 346k | 237 / 446k | 209 / 539k |
| inner_gate | 183 / 339k | 201 / 422k | 171 / 417k |
| gate_passage_inside | 169 / 350k | 176 / 361k | 140 / 330k |
| west_wall | 128 / 211k | 149 / 307k | 166 / 324k |
| gate_passage (barbican) | 302 / 588k | 328 / 752k | 345 / 770k |
| forecourt | 281 / 446k | 297 / 588k | 321 / 609k |
| barbican_inside | 264 / 290k | 252 / 409k | 260 / 417k |
| outer_yard | 365 / 482k | 393 / 622k | 436 / 624k |
| skyline | 338 / 427k | 355 / 572k | 386 / 593k |

| Memory (engine counters, desktop formats) | BEFORE today | v1 (recorded, against its own before) | v2 |
|---|---|---|---|
| Texture memory, winch-yard run | 201.2 MB | 233.2 MB (+32.0) | 217.9 MB (+16.7) |
| Texture memory, forecourt run | 220.6 MB | not recorded | 237.2 MB (+16.6) |
| Video memory, winch-yard run | 352.9 MB | 386.3 MB (+33.6) | 373.8 MB (+20.9) |
| Video memory, forecourt run | 378.1 MB | 411.4 MB (+33.5) | 399.0 MB (+20.9) |

- **Texture memory on a phone (computed, as in section 5: block formats at 8 bits a pixel with mipmaps, from the
  files).** Five 1K sets (wall, paving, ashlar, two rock atlases) 4.2 MB each = 21.0 MB; four 512 sets (trim, plaster,
  bronze, ceramic) 1.05 MB each = 4.2 MB; two 512 masks 0.7 MB: **25.9 MB** against version 1's 49 MB and the 27 MB
  target. It still does not fit beside the road's 48 MB of figure textures inside 60 MB; it is now the smaller half.
- **Primitives and draw calls are not better than version 1, and in places worse.** The winch-yard view measured
  603k primitives in the final run (502k in an earlier run of the same build, 490k in version 1): the rubble heaps
  (2,000 to 3,500 triangles each, drawn again in the shadow passes) and the scanned boulders are the additions. The
  outer-yard view is at 436 draw calls (393 in version 1, 365 before): each batch of the road's stones is now up to six
  draws (three boulders at two levels of detail) where it was one. Both have cheap fixes that were not made in this
  pass: heaps without shadows or decimated, and one boulder at one level for the small stones. The forecourt views are
  still over both lines, as the existing fortress is; section 5's points 3 and 4 still apply.

### 8.4 Not done

- **Our own trim sheet.** Not built. Our pieces are box-mapped at a tiling density; a trim sheet needs each face cut
  and laid on a band of the sheet, which is a rewrite of how `build_custom.py` unwraps every piece, and it did not fit
  the time box with the rest. The memory target was reached without it (512 tiers). Its real value is detail, not
  memory: mouldings, rivet lines and worn arrises on faces that are plain today. It is the first thing to do in a third
  pass, and it is free.
- **The outer yard is still the old fortress.** The silhouette is restored; the material join between the old drawn
  blocks and the kit's stone is still visible from the outer yard (`cmp_outer_yard.jpg`). Rebuilding sections 0 and 1
  from the kit is about two hours with the pieces that exist.
- **Explicit LODs for the fort and our own pieces in Godot**, the passage portal, the shadow-cascade cut: section 5's
  list, unchanged.
- The mood stills (`mood_*.jpg`) were not re-rendered. No RTX renders were queued. The Unreal FBX export was not
  re-run for the new pieces (`export_rocks.py` has no `--unreal` path; the three LODs are in the GLB).
- The damage pieces have no LODs of their own beyond the engine's automatic ones, and their baked occlusion is the
  whole wall's (the cut faces have none).

### 8.5 Gap by gap: closed by free assets, partly, or still money

| Gap | Verdict | Evidence | What money would still add |
|---|---|---|---|
| **Cliffs and rock** | **Partly closed, most of the way at distance.** No faceted stones are left in the rebuilt area or on its skyline; five cliffs do not visibly repeat | `v2/crop_cliff.jpg`, `v2/cmp_outer_yard.jpg`, `v2/cmp_skyline.jpg` | Each scan has a 512 cell: fine at 20 m and beyond, soft within 5 m (the detail layer carries it). They are free-standing scans set into a hill, not a cliff system: no pieces authored to tile along a face, no blending into the ground, no sea cliff at its real 40 m. A mobile cliff set with tiling and macro maps is still the largest thing money buys here; it is now a quality step, not a rescue |
| **Damage states** | **Partly closed.** The Courtyard now has fallen walls and their own rubble | `v2/cmp_yard_wide.jpg`, `v2/cmp_wall_section.jpg`, `v2/cmp_winch_yard.jpg` | The breaks are planes: straight, clean, with a photograph of masonry on the cut. No sculpted broken stone, no exposed core with depth, no leaning or cracked sections, no timber. A ruin kit's hand-sculpted damage is still clearly better close up; at 10 m ours reads |
| **Barbican silhouette** | **Closed** | `v2/cmp_outer_yard.jpg`, `v2/cmp_gate_passage.jpg`, `v2/cmp_forecourt.jpg` | Nothing |
| **Old/new join** | **Open, and not a money question**: rebuild the outer yard from the kit | `v2/cmp_outer_yard.jpg` | Nothing |
| **Standing stones** | **Closed** as a tone; their size and spacing are still an art-direction choice | `v2/cmp_skyline.jpg` | Nothing |
| **Texture budget** | **Closed** against the 27 MB target (25.9 MB computed) | 8.3 | Nothing; bought kits usually cost more memory, not less |
| **Variety of walls** | **Open.** Still one rubble bond, one merlon, one coping; the damage pieces break the runs up but are the same stone | `v2/cmp_yard_wide.jpg` | A castle kit's several bondings, doors, windows, roofs, timber. Free alternative for part of it: two more Poly Haven masonry sets as wall surfaces (one line each in the library) |
| **Close-up detail of our pieces** | **Open** (the trim sheet was not built) | `crop_close_ours.jpg` (version 1, unchanged) | Sculpted hero pieces. The trim sheet (free) comes first |
| **Vegetation** | **Open, untouched.** The ivy and grass are the route's own cards | every sheet | **This is now the clearest purchase**: ivy, grass and dead trees with proper cards, LODs and wind. Nothing free at that standard was found for mobile |
| **Roofs, timber, interiors, clutter** | **Open** but for one copper tower roof | | A castle or village kit |
| **Paving** | **Open, untouched** | | Little: kerbs, drains and puddles are our own work on the existing shader |

**In one line for the purchasing recommendation:** after the free pass the order changes. Vegetation first (nothing
free closes it), then a cliff set (a quality step over what free scans now give), then a ruin or castle kit for
sculpted damage, roofs, timber and wall variety. Still not walls.

Time for this pass: about 4 hours of work, roughly: rocks and atlases 50 minutes, damage states 45, towers and the
barbican 30, texture tiers and loader 15, boulders on the road 20, renders and looking 50, documents 30.

## 9. Version 3: the free route finished (2026-12-03)

The owner decided against buying the fortress pack and asked for the free route to be taken as far as it goes.
**Nothing was bought, no account was used, nothing is from Megascans or Fab.** Every new source is CC0 from Poly Haven
or ambientCG and is listed with its licence in `art/world_kit/SOURCES.md`. The kit is still off by default: it is on
with the dev flag `--worldkit` or the setting "Rebuilt fortress" (`Game.settings.worldkit`, read when the Courtyard is
built). Nothing has run on a phone.

### 9.1 What changed

| Item | What version 3 did | Where |
|---|---|---|
| **1. Vegetation** | Two 1K card atlases composed from ambientCG's scanned leaves and grass (`kit_veg_a`: three ivy cards and a drawn twig card; `kit_veg_b`: two grasses, dry grass with seed heads, a weed). Three ivy cards (74 triangles, a bowed strip that hangs off the wall; 8 at distance), a grass card, two dead trees built in Blender (754 and 454 triangles, LOD1 half, LOD2 a 16 to 32 triangle card) with a bark set at 512. A foliage shader (`kit_foliage.gdshader`): alpha scissor, both sides, light through the leaf, wind from vertex colour (the cards' free ends and the trees' twigs move, feet and trunks do not), one of four atlas cells an instance. Under `--worldkit` the Courtyard's own grass tufts, joint weeds, ivy sheets and dead trees are all redrawn with these, in the same places and batches (grass is still one draw a batch; all of a section's ivy is one mesh) | `tools/worldkit/build_veg_atlas.py`, `build_veg.py`, `KitSection.turf`, `ivy_add`/`ivy_flush`, `tree` |
| **2. Cliffs** | A tiling rock detail (`kit_rock_detail_512.png`, normal and height from Poly Haven's Rock Face 03) laid on every scanned rock from the world's three axes at 1.4 m, so a rock's surface holds within 5 m where its 512 atlas cell goes soft. Ground blending: each rock's foot takes the turf colour up to a height above the ground it stands in, following the ground's slope. One **cliff run** (`cliff_run_a`: the four scans of one atlas turned one way, brought to one height and overlapped end to end, 35 m long, 9,000 / 3,000 / 900 triangles) set along the hill above the winch yard's west curtain, above the outer yard and behind the chamber's door, in place of free-standing cliffs | `build_rock_detail.py`, `build_cliff_run.py`, `kit_surface.gdshader` (`detail_tri`, `ground_*`), `WorldKit.grounded`, `KitSection.cliff` |
| **3. Damage and rubble** | The broken walls are cut again: strips half as wide, each broken off at a whole course (0.38 m) so the edge steps down like masonry and is not a ruled plane; every cut face roughened; the sections beside a breach lean out of true; a cracked section slipped along its crack. Three **fallen lengths** of wall lying whole (`fort_fallen_a/b/c`) and three **loose blocks** (`fort_block_a/b/c`, 155 to 210 triangles) strewn by chance round every breach, turned, tipped and sized apart, kept off the road and away from the winch and the well. A second breach (`_broken_b`) so the outer wall's two broken runs differ | `export_fort.py --broken`, `KitSection._blocks` |
| **4. The old/new join** | Sections 0 and 1 are built from the kit: the causeway's door stands in a cliff run with a dressed frame, the bridge has masonry piers and bronze rails, the outer wall is thick fort runs broken at the breach with what fell inside, the yard's west wall, the lane and the east curtain are thin runs, the guard post and guardhouse are plain masonry in the kit's wall. Floors, ways, stops, lamps, occluders and collision are the route's own, unchanged | `KitSection.hill`, `KitSection.outer`, two guarded lines in `court_route.gd` |
| **5. Trim sheet** | **Not done** (9.4) | |
| **6. Budgets** | 9.3 | `WorldKit.Set`, `KitSection` |
| **7. iOS readiness** | All 64 kit textures import with VRAM compression (`compress/mode=2`), mipmaps, and both the S3TC/BPTC and the ETC2/ASTC variants, as the rest of the project does (`textures/vram_compression/import_etc2_astc=true`); checked file by file by `tools/worldkit/import_kit.gd`. `WorldKit.on()` is true with `--worldkit` or with the setting | `world_kit.gd` |

The kit is now 65 pieces (`docs/WORLD_KIT_CATALOGUE.md`).

**How the vegetation is lit, plainly.** The foliage shader adds a small constant share of the leaf's own colour
(`sky_fill` 0.1, an emission term; zero underground) to stand in for sky light on shaded walls. The two renderers
disagree about foliage by a factor of two or more: on the software renderer the cards get almost no ambient light and
read near black in shade; on the owner's RTX worker the same build is properly lit. The first tint was set on the
software stills and was a pale lime on the GPU; the tint that is committed was set on the GPU frames
(`marketing/world_builder/rtx/`). **So in the software sheets (`v3/`) the kit's ivy and grass read too dark; judge
the vegetation from the RTX sheets.**

### 9.2 Sheets and the walk

`marketing/world_builder/v3/cmp_<view>.jpg`: BEFORE (today's default game) | v2 (the frames recorded for version 2) |
v3, the same eleven cameras, 1920 x 1080, fov 55, software renderer, default preset, the same frame of the same dev
walk. `<view>_before.jpg` and `<view>_v3.jpg` are the full frames. BEFORE was shot again in this pass; the v2 frames
could not be re-shot without rebuilding version 2. `walk_worldkit_v3.mp4` (90 s, 960 x 540, software renderer, no sound) and
`rtx/walk_worldkit_v3_rtx.mp4` (1280 x 720 from the GPU's 1080p, with sound) are the dev walk
(`--screen=routewalk --from=3 --until=7 --worldkit`) from the forecourt through the barbican and the winch yard, the
winch turned, the murder hole's chest opened, **to the mouth of the gate passage, where it stops**: the dev walk does
not step past the giant that holds the passage (it waits on that stop's card).
**`rtx/walk_passage_v3_rtx.mp4` goes through the gate passage**: the same dev walk started at the passage
(`--from=4 --until=6 --fight --bot=3`), the duel bot fights the passage's foe where he stands, and the knight walks on
through the three vaulted bays into the inner ward (which is the existing fortress, not the kit). GPU only; it was
not rendered on the software renderer.

**Real-GPU frames:** `marketing/world_builder/rtx/cmp_<view>.jpg` are the same eleven cameras rendered on the
owner's RTX worker (Mobile renderer, 1920 x 1080): BEFORE and v2 at commit eab7918, v3 at 26503c6. They are the honest
picture of the look (warmer, with the ambient light the software renderer lacks); the software stills stay as the
measured ones. `rtx/walk_worldkit_v3_rtx.mp4` is the same dev walk on the GPU, with sound.

| Sheet | Read of v3 against v2 (the vegetation as the RTX sheets show it) |
|---|---|
| `cmp_outer_yard.jpg` | **The join is gone**, and the yard is barer than it was: the old guardhouse wall's ivy sheet and the puddles on the old flags have no counterpart yet. The yard's walls are the kit's stone to the barbican; the hill behind is a cliff face with turf at its foot, scanned boulders and the kit's grass. The stair's side and the two pale milestones are the least convincing things left in the frame |
| `cmp_skyline.jpg`, `cmp_forecourt.jpg`, `cmp_gate_passage.jpg` | Ivy that reads as ivy on the gate and the curtain, grass with seed heads at the wall feet, a dead tree with twigs. The towers are as they were |
| `cmp_winch_yard.jpg`, `cmp_yard_wide.jpg` | Ivy sheets off the inner wall and the gatehouse, grass round the winch and the well, loose blocks and a fallen length of wall in the yard: "Fallen" now reads from these cameras. The fallen lengths are blunt (a block of wall on its side) |
| `cmp_inner_gate.jpg` | Ivy under the arch; loose blocks at the gate's foot. The ivy under the arch is a clump of leaves, not a plant with stems |
| `cmp_wall_section.jpg` | The breach steps down in courses, its end sections lean; blocks at the foot |
| `cmp_west_wall.jpg` | A different picture from v2: a fallen length lies in front of the arcade and a dead tree stands beyond the winch house; the cliff run closes the view where there was sky and a single scan |
| `cmp_gate_passage_inside.jpg`, `cmp_barbican_inside.jpg` | Unchanged in substance |

### 9.3 Cost, measured again

Same method as 8.3 (one frame a camera; primitives include every shadow pass; the engine's counter of drawn objects,
which this document has called draw calls throughout; desktop texture formats; software renderer). BEFORE and v3 were
measured in this pass; v2 is the number recorded in 8.3.

| View | BEFORE today: draw calls / primitives | v2 (recorded) | v3 |
|---|---|---|---|
| winch_yard | 224 / 494k | 248 / 603k | **269 / 502k** |
| wall_section | 68 / 96k | 94 / 168k | 74 / 153k |
| yard_wide | 170 / 449k | 209 / 539k | 215 / 514k |
| inner_gate | 152 / 351k | 171 / 417k | 189 / 378k |
| gate_passage_inside | 138 / 344k | 140 / 330k | 174 / 403k |
| west_wall | 128 / 211k | 166 / 324k | 148 / 415k |
| gate_passage (barbican) | 302 / 588k | 345 / 770k | 334 / 783k |
| forecourt | 280 / 446k | 321 / 609k | 292 / 636k |
| barbican_inside | 264 / 290k | 260 / 417k | 270 / 478k |
| outer_yard | 365 / 482k | 436 / 624k | **426 / 669k** |
| skyline | 338 / 427k | 386 / 593k | 374 / 628k |

| Memory (engine counters, desktop formats) | BEFORE today | v2 (recorded) | v3 |
|---|---|---|---|
| Texture memory, winch-yard run | 201.2 MB | 217.9 MB | 216.9 MB |
| Texture memory, forecourt run | 220.6 MB | 237.2 MB | 238.9 MB |
| Video memory, winch-yard run | 352.7 MB | 373.8 MB | 382.5 MB |
| Video memory, forecourt run | 410.1 MB | 399.0 MB | 443.1 MB |

On the RTX worker the same counters read, for the winch-yard view: BEFORE 205 / 487k, v2 273 / 494k, v3 265 / 497k
(236 / 600k in an earlier run of the same geometry); for the outer-yard view: BEFORE 309 / 477k, v2 394 / 604k,
v3 352 / 648k (383 in the earlier run). One frame each; the same run-to-run swing as on the software renderer.

- **Texture memory on a phone (computed as before: 8 bits a pixel with mipmaps, from the files): 27.0 MB**, on the
  target. Version 2's 25.9 MB, less the ashlar set taken from 1K to 512 (-3.1), plus the two 1K vegetation atlases
  (1.4 each), the bark set at 512 (1.05) and the rock detail at 512 (0.35).
- **The winch-yard view: 502k primitives in the software renderer's final frame, under the 550k line; 600k on the RTX worker. Not safely under.** This counter
  swings by about 100k between runs of the same build with the same picture: in four of the test runs of this pass
  the same view read 445k, 510k, 606k and 644k, and the two frames differ only in where the guide wisp hangs (BEFORE
  itself read 390k in version 2's run and 494k today). Like for like, version 3 is about 110k primitives and 16 to 45
  objects above BEFORE in this view, which is where version 2 was: the savings (no shadows from rubble, loose blocks,
  the west and north walls, the towers and the fittings; masonry dropping to its imported lower levels sooner; the
  small and middling stones one mesh each; the breached thick wall 6,700 to 4,000 triangles) paid for the vegetation,
  the blocks, the fallen lengths and the cliff run, and did not bring the view below version 2.
- **The outer-yard view: 426 objects, not 393.** 61 above BEFORE, where version 2 was 71 above and version 1 28. What
  was done: a merged set is now two objects (what casts a shadow and what does not, a surface a material) where it
  was one a material; the outer yard and the barbican are merged; loose blocks and code-built masonry are one or two
  objects a section; each batch of the road's stones is two draws, not up to six. With the winch yard merged as well
  the same view measured **394**, but its masonry is then drawn whole in every lamp's shadow pass and the winch-yard
  view rose by 40 to 60k primitives, so the winch yard keeps its shadow casters as pieces. The fix that gives both is
  a far stand-in: the winch yard's pieces as one shadowless mesh beyond 40 m (`visibility_parent`), about an hour.
  Not done in this pass.
- The forecourt views are still over 550k primitives, as before; nothing in this pass addressed them.
- Video memory in the forecourt run reads 443 MB against 410 MB before (it was 399 MB in version 2's run, when BEFORE
  read 378 MB): about 33 MB above BEFORE, as it has been since version 1. Merged meshes hold their own copy of
  each piece's vertices; that is part of it and was not measured apart.


### 9.4 Not done

- **The trim sheet (item 5).** Not built, for the reason in 8.4: it is a re-unwrap of every piece in `build_custom.py`,
  and the time went to the four items before it and to the budgets. It is still the first thing to do for the
  close-up quality of our own pieces (the winch's plain housing, the piers, the gatehouse's arch stones).
- **Sculpted damage.** The broken edges are stepped and roughened cut geometry carrying the wall's own photograph;
  there is no exposed rubble core with depth, no timber, and the fallen lengths are whole blocks of wall.
- **Ivy that grows.** The ivy is cards hung where the route hung its sheets. It does not follow joints, has no woody
  stems on the wall, and under an arch it is a clump.
- **A sea cliff, and more than one cliff run.** One run is used three times (turned and scaled); the east side over
  the sea is still the route's own ground.
- **Explicit LODs for the walls**, the passage portal, the Unreal export of the new pieces, the mood stills: not
  touched.

### 9.5 Gap by gap after version 3

| Gap | Verdict | Evidence | What a bought kit would still add |
|---|---|---|---|
| **Vegetation** | **Partly closed; it was the largest gap and is now a medium one.** Scanned leaves and grass on proper cards with wind and LODs; reads as ivy and grass at 2 to 10 m in the stills | `v3/cmp_winch_yard.jpg`, `v3/cmp_inner_gate.jpg`, `v3/cmp_forecourt.jpg` | Ivy modelled to grow over masonry with stems, several grass and fern species, shrubs, real tree models. Ours is three ivy cards, four tufts and two built trees, lit with a fill term |
| **Cliffs** | **Mostly closed at play distance.** Detail holds close up, feet sit in the turf, a face runs along the hill | `v3/cmp_outer_yard.jpg`, `v3/cmp_west_wall.jpg` | A cliff system authored to tile, with corners, overhangs and a sea cliff. Ours is one run used three times |
| **Damage and rubble** | **Partly closed.** "Fallen" reads from the winch-yard and inner-gate cameras: stepped breaches, leaning ends, blocks and fallen lengths | `v3/cmp_yard_wide.jpg`, `v3/cmp_wall_section.jpg`, `v3/cmp_winch_yard.jpg` | Sculpted broken stone, exposed core, timber. The clearest remaining difference from a ruin kit at 2 to 5 m |
| **Old/new join** | **Closed** | `v3/cmp_outer_yard.jpg` | Nothing |
| **Silhouettes** | **Improved**: breached parapets against the sky, a cliff line above the walls, dead trees with twigs. Towers as in v2 | `v3/cmp_skyline.jpg`, `v3/cmp_outer_yard.jpg` | Roofs, timber hoardings, more tower types |
| **Mobile texture optimisation** | **Closed** against the target (27.0 MB computed; every kit texture VRAM-compressed with ETC2/ASTC variants) | 9.3 | Nothing |
| **Close-up detail of our pieces (trim sheet)** | **Open** | `crop_close_ours.jpg` (version 1) | Sculpted hero pieces; the trim sheet is free and comes first |
| **Primitive and object budgets** | **Partly met**: winch yard under 550k in the final frame but within the counter's noise of it; outer yard 426 against 393 | 9.3 | Nothing; this is our own work (the far stand-in) |
| **Wall variety, roofs, interiors, clutter** | **Open, untouched** | | A castle or village kit |

**In one line:** the free route now gives a fortress that is built, overgrown and broken, at 27 MB of textures.
What still separates it from a premium kit is, in order: sculpted damage, the close-up finish of our own pieces (the
trim sheet), and plants that grow on the architecture.

## 10. Version 4: the owner's fix list (2026-12-03)

CC0 only, nothing bought, nothing run on a phone. Still behind `--worldkit` / the setting "Rebuilt fortress".

### 10.1 What changed, in the owner's order

| Item | What was done | Where |
|---|---|---|
| **1. Outer-yard dressing** | The yard's paving has a second layer in the kit's shader (`yard`): trodden-in grime in broad patches, a paler walked way down the middle, moss in the joints and over whole stones off the way, damp, and standing water in the hollows (smooth, dark, the sky's reflection held down as the old paving did). It is on every yard's paving, not the climbing road. Ivy hangs on the guardhouse (two faces and a fringe over its eave), the guard post, the stair's side, the west wall, the gatehouse's face and its flank wall; the route's own sheets that hung in the air under the kit's arches are no longer hung. Chips of stone lie over the flags. The stairs are dressed stone, not cobbles on edge. The two boundary stones are weathered and stained (`REGIONS.relic`), not chalk-white | `src/world/kit_surface.gdshader`, `WorldKit.material`, `KitSection.dress(…, 1)`, `KitSection.ivy_add`, `KitSection.after` |
| **2. Fallen wall lengths** | `collapse()` in the exporter: the wall's depth is drawn in to its face and the stone behind it (1.25 m, it was 3.4 m lying as a block), each strip is broken across in two or three, every length settles on its own (tilted, sunk, pushed apart so the breaks open), and the corner lengths and some edge ones go to blocks strewn outward. 3.6k to 5.7k triangles each (they were 1.7k to 2.7k) | `tools/worldkit/export_fort.py --broken` |
| **3. Shared material and trim sheet** | `kit_hrtrim`: one 512 set, four bands along U (slab, cornice, string, fillet), each a course of stones with its joints, worn arrises and occlusion, made from the ashlar by `tools/worldkit/build_trim.py`. `build_custom.py` (`trim_uv`) lays every narrow dressed face of our pieces on the band of its width: 615 faces (gatehouse 156, gate tower 264, vault bays 58 and 74, pier 13, well 20, iris door, seam panel, winch). The plaster slot is drawn with the wall's maps under a limewash tint; its own six files are deleted | `assets/world/kit/tex/kit_hrtrim_*`, `assets/world/kit/materials.json` (`maps`) |
| **4. Geometry cost** | (a) A merged set casts its shadow by a proxy: the same pieces at the coarse level their import made, one surface, drawn only into shadow maps (about 40k primitives a view). (b) The outer yard's merged meshes are cut in two bands (yard, lane): from the forecourt the yard behind the camera is not drawn. (c) The winch yard has a far stand-in: beyond 40 m from its middle its pieces and its shadowless mesh are not drawn; one shadowless mesh of their coarse levels stands in (`visibility_parent`) | `WorldKit.Set` (`_cast`, `cell`, `far_at`), `WorldKit.coarse` |
| **5. Cliffs, rocks, flecks** | Three cliff runs from the same four scans in other orders, heights, turns and steps (`cliff_run_a` on the causeway, `_b` above the outer yard, `_c` above the winch yard). The rock detail layer is finer (1.1 m a repeat) and up to 1.9 times stronger within 12 m, with no more samples. The dark flecks over the ridge were the dead trees' third level (16 to 28 triangles of bough, no tree): trees now keep their second level to the horizon | `tools/worldkit/build_cliff_run.py -- --variant b|c`, `KitSection.tree` |
| **6. Seams, floaters, repetition** | Found on the eleven cameras: ivy sheets in the air under the gate arch and the inner gate (removed), the pale milestones (weathered), the stair (dressed stone, darker). **Not done: sun shadows from the winch yard's west and north walls and towers.** It is not cheap (each is drawn again in every cascade) and their shadows fall outside the yard with the sun where it is | |

### 10.2 Cost (software renderer, 1920x1080, one frame a view; objects / primitives)

| View | BEFORE | v3 | v4 |
|---|---|---|---|
| gate_passage (barbican from the forecourt) | 302 / 588k | 334 / 783k | **306 / 651k** |
| forecourt (from the stair head) | | 292 / 636k | **264 / 522k** |
| barbican_inside | | 270 / 478k | 268 / 405k |
| outer_yard | 365 / 482k | 426 / 669k | **386 / 562k** |
| skyline | | 374 / 628k | 341 / 522k |
| winch_yard | 224 / 494k | 269 / 502k | 238 / 615k (see below) |
| yard_wide | | 215 / 514k | 183 / 538k |
| inner_gate | | 189 / 378k | 158 / 389k |
| gate_passage_inside | | 174 / 403k | 142 / 398k |
| west_wall | | 148 / 415k | 152 / 394k |
| wall_section | | 74 / 153k | 74 / 153k |

- **The counters have two states.** The same build with the same picture reads either about 30 objects fewer and
  100k primitives more, or the reverse (winch yard: 267 / 478k and 238 / 521k in two runs at 960x540 minutes apart; the
  RTX worker showed the same in v3). The winch-yard row above is the other state from v3's, not a regression: inside
  the yard v4 draws what v3 drew (the far stand-in is hidden there) plus the heavier fallen lengths.
- Measured one change at a time at 960x540 (same state): the shadow proxy saves 40k primitives in each of the five
  forecourt and outer-yard views; the two bands and hiding the winch yard's shadowless mesh a further 14k to 52k; the
  far stand-in takes 60 to 70 objects out of those views.
- **Not met: under 550k for the barbican seen from the forecourt.** 651k against v3's 783k; the old fortress is 588k
  there. Three characters in that view are 95k triangles before any shadow pass; the rest is the sun's cascades
  drawing the hill, the yard and the gate again.
- Texture memory on a phone, computed as before: **27.0 MB**, unchanged (the plaster's 512 set out, the trim sheet's
  512 set in).
- RTX worker numbers: section 10.3.

### 10.3 Sheets, the walk and the RTX frames

`marketing/world_builder/v4/cmp_<view>.jpg`: BEFORE, v3, v4 on the software renderer (which draws leaves in shade
nearly black; judge vegetation and water on the RTX sheets).

**Real-GPU frames:** `marketing/world_builder/rtx/v4/cmp_<view>.jpg` are the same eleven cameras on the owner's RTX
worker (Mobile renderer, 1920 x 1080): BEFORE at eab7918, v3 at 26503c6, v4 at 77e6fa4 (jobs `wb_v4_a`, `wb_v4_b`).
`<view>_v4.jpg` beside them are the v4 frames alone. `rtx/v4/walk_worldkit_v4_rtx.mp4` is the dev walk from the
rubble yard through the guardhouse, the barbican and the winch yard into the gate passage (job `wb_v4_walk`, 120 s,
1280 x 720 from the GPU's 1080p, with sound).

The RTX worker's counters, objects / primitives:

| View | BEFORE | v3 | v4 |
|---|---|---|---|
| gate_passage (barbican from the forecourt) | 262 / 576k | 278 / 769k | **283 / 644k** |
| forecourt | 258 / 445k | 267 / 630k | 254 / 517k |
| barbican_inside | 200 / 270k | 212 / 465k | 244 / 395k |
| outer_yard | 309 / 477k | 352 / 648k | 349 / 553k |
| skyline | 275 / 411k | 311 / 615k | 314 / 516k |
| winch_yard | 205 / 487k | 265 / 497k | 263 / 506k |
| wall_section | 68 / 96k | 74 / 153k | 74 / 153k |
| yard_wide | 167 / 448k | 212 / 514k | 209 / 433k |
| inner_gate | 150 / 346k | 188 / 378k | 188 / 378k |
| gate_passage_inside | 138 / 344k | 172 / 402k | 171 / 402k |
| west_wall | 128 / 211k | 146 / 414k | 150 / 394k |

The five forecourt and outer-yard views are 70k to 125k primitives lighter than v3 on the real GPU as on the software
renderer; the barbican view is 644k there, the same miss as 10.2's 651k. What the frames show that the software ones
do not: the ivy is green and lit, the yard's damp reads as dark wet stone in shade, and **the standing water in full
sun reads as pale grey patches, not as water** (outer_yard): it mirrors the sky's brightness flat. The guardhouse's
flat slab is the weakest thing in the outer-yard frame.

### 10.4 Still open

- ~~The guardhouse is still a plain room under a flat slab.~~ Roofed in v5 (11.2).
- ~~The puddles do not follow the paving's hollows.~~ They stand round the stones in v5 (11.2); they still mirror
  only the sky.
- The trim sheet is laid by rule (a face's width), not by hand: a round tower's ring is laid facet by facet, so its
  joints do not run on round it.
- ~~The barbican view's primitives.~~ Under the line in v5 by the sun's cascades (11.1); the characters' own levels
  of detail are still open.
- Sun shadows from the winch yard's west and north walls and towers (10.1, item 6).

## 11. Version 5: the shadow budget and the coordinator's outer-yard notes (2026-12-04)

CC0 only, nothing bought, nothing run on a phone. Still behind `--worldkit` / the setting "Rebuilt fortress".

### 11.1 The barbican view's primitives

Section 10.2 put the remaining cost on "the sun's cascades drawing the hill, the yard and the gate again". Measured
(dev flag `--casters`, which lists what casts a shadow from a camera, and one run with each group's shadows off;
960 x 540, software renderer, the barbican from the forecourt, 563k primitives in all):

| What | Primitives |
|---|---|
| The frame without sun shadows | 375k |
| Sun shadows, the Balanced preset's two cascades to 80 m | 188k |
| of which the knight, the foe, their weapons and shield (drawn into both cascades) | 112k |
| of which the kit's shadow proxies (10.1, item 4) | 30k |
| of which the hill, the far layer and the road behind (sections 0 and 4, 90 m and more away, sunward of the far cascade) | 21k |
| of which the winch yard beyond the gate (its far stand-in casts nothing) | 2k |
| The same with the far cascade drawn in to 50 m | 177k (11k saved) |
| One cascade to 30 m (what the route asks for; the preset stretches it) | 72k |
| **One cascade to 50 m** | **89k** |

So the hill was a tenth of it; coarser proxies for it would have bought 20k at most. The cost was the second cascade:
the sun stands behind the camera on this road, so whatever is near the camera is sunward of the far cascade and is
drawn into it as well. The figures are 80k triangles before any level of detail; they are not ours to change
(`src/chars`), but which cascades they are drawn into is the world's.

**What was done:** the rebuilt Courtyard keeps one cascade to 50 m (`CourtRoute.setup`, meta `hr_sun_own`;
`Game._fit_sun` leaves such a sun alone on the two-cascade presets, Balanced and High; Ultra keeps its four,
Performance its 16 m). One cascade has the whole shadow map, so a texel near the camera is the size it was in the
first of two (about 3 cm at 2048). What is lost is sun shadow 50 to 80 m off; side by side on the eleven cameras
nothing visible changed (the gatehouse's and towers' shadows on both yards, the stair's, the figures', the fallen
walls' are all there; `marketing/world_builder/rtx/v5/` against v4's frames). The old Courtyard (without the
setting) is untouched.

Software renderer, 1920 x 1080, objects / primitives (v4 from 10.2):

| View | v4 | v5 |
|---|---|---|
| gate_passage (barbican from the forecourt) | 306 / 651k | **313 / 530k** |
| forecourt | 264 / 522k | 269 / 432k |
| barbican_inside | 268 / 405k | 267 / 331k |
| outer_yard | 386 / 562k | 381 / 501k |
| skyline | 341 / 522k | 340 / 460k |
| winch_yard | 238 / 615k | 263 / 519k |
| wall_section | 74 / 153k | 74 / 130k |
| yard_wide | 183 / 538k | 190 / 445k |
| inner_gate | 158 / 389k | 165 / 315k |
| gate_passage_inside | 142 / 398k | 142 / 324k |
| west_wall | 152 / 394k | 143 / 316k |

RTX worker, the same (v4 from 10.3):

| View | v4 | v5 |
|---|---|---|
| gate_passage | 283 / 644k | **290 / 522k** |
| forecourt | 254 / 517k | 259 / 428k |
| barbican_inside | 244 / 395k | 243 / 321k |
| outer_yard | 349 / 553k | 344 / 492k |
| skyline | 314 / 516k | 313 / 454k |
| winch_yard | 263 / 506k | 259 / 514k |
| wall_section | 74 / 153k | 74 / 130k |
| yard_wide | 209 / 433k | 187 / 444k |
| inner_gate | 188 / 378k | 164 / 315k |
| gate_passage_inside | 171 / 402k | 140 / 323k |
| west_wall | 150 / 394k | 141 / 315k |

- Every view is under 550k on both renderers. These rows include the roof and the ivy of 11.2 (about 4k primitives
  in the outer-yard views); the shadow change alone read 526k for the barbican view.
- **The counters' two states (10.2):** in this pass the primitive count repeated to within 30 between runs of the same
  build (563,087 to 563,290 over six runs), while the object count read 275 or 305. The swing of 100k primitives that
  10.2 describes did not occur in any of some twenty runs here; v4's winch-yard row (615k) is from the state that did
  not recur, so its fall to 519k is partly that.
- **Left for the character side:** each foe standing on the road carries a 0.3 m sphere of 4,224 triangles (a default
  `SphereMesh`, 64 x 32) that casts a shadow: seven of them, 30k triangles, under `Props`. A sphere of 12 x 6 that
  casts none would take them out of the frame and the shadow pass. The foe at 12 m is 31.5k triangles in one mesh.

### 11.2 The outer yard, from the coordinator's notes on the RTX sheet

Each was judged on the RTX worker's frames, not the software renderer's.

| Note | What was done | Where |
|---|---|---|
| **1. The paving read flat and sandy** | The scan is cobbles set in sandy earth, and a third of a yard was that earth. In a yard the stones are now drawn cool grey and the bed between them dark and damp, so the joints read; each stone has its own tone and a slight lean warm or cool. To tell one stone from the next the paving's empty metalness channel (ORM blue) now carries a number a stone (426 stones in the tile, found on the 2K maps and joined over the tile's edges); the paving is drawn with metalness off. A yard's paving is laid a half larger than the road's (6 m a repeat), so its stones are setts about a foot across | `tools/worldkit/build_pave_ids.py`, `kit_surface.gdshader` (`yard`), `WorldKit.material` |
| **2. The puddles did not read** | Water is dark, smooth and flat and mirrors the sky (`water_sky`), with a ring of damp, darker stone round it. Its level is set against each stone's own height (its number), so it fills the joints first and stands round the prouder stones: a pool's edge is the paving's, not a blot of noise. This is 10.4's "puddles in the paving's hollows" | `kit_surface.gdshader` |
| **3. The ivy read as dark patches stuck on the wall** | A place was one 2 x 2 m panel stretched over it, so a leaf was a hand and a half across. Each place is now hung with many small cards: sprays along the wall's head that spill over its edge, and strands hung one from the last, a third of them to the foot and the rest giving out sooner, so the growth trails. A leaf is about a palm everywhere. The leaves are drawn closer to one grey-green (`soften`). A fringe hangs from the guardhouse's eave and a growth lies up its slates. A few hundred cards in the Courtyard, one draw, no shadow | `KitSection.ivy_flush`, `_ivy_card`, `kit_foliage.gdshader` |
| **4. The guardhouse's flat slab** | A pitched roof (32 degrees, ridge along the yard): gables of the wall's masonry, a wall plate of dressed stone, oak rafters and boards, ten courses of stone slates a side, each course broken into slates a little out of line, some slipped, some gone with the boards bare under them, a ridge of dressed stones with gaps, a stack at the north gable. About 3k triangles in the section's mesh. The slates are the ashlar's maps under a dark tint, rough and with their sheen held down (`spec_level`); the timber is the dead trees' bark under an oak tint: **no new texture**. On the RTX worker the slope that faces the sun reads as warm tan stone slates, not blue-grey slate as on the software renderer: the tint has little hold there (three tints from 0.45 to 0.24 moved it from 213 to 178 of 255), and why is not found | `KitSection._roof`, `_gable`; slots `kit_slate`, `kit_timber` |

`marketing/world_builder/rtx/v5/cmp_<view>.jpg`: BEFORE, v4, v5 on the RTX worker for the eleven cameras;
`close_*.jpg` are four nearer cameras in the outer yard (v5 only); `walk_worldkit_v5_rtx.mp4` is the dev walk
(rendered one commit earlier, 4fe514c: its slates are a shade paler than the stills').

Texture memory on a phone, computed as before: **27.0 MB**, unchanged. Nothing was added or resized; the three
`kit_pave_orm` files are the same size and format with their blue channel filled.

### 11.3 Still open

- The paving's stones are found by colour on a scan that is a third earth: some are two stones under one
  number or a stone in two. The big bare-earth patches of the scan are dark damp ground in a yard and repeat every
  6 m; moss and grime are laid over them from the world's axes, which hides most of it, not all.
- Standing water mirrors the sky only (the Mobile renderer has no screen reflections): a wall or a fire beside a
  pool is not in it. The braziers' light does glint on it.
- The ivy is still flat on the wall: cards a few centimetres off it, no depth of its own. The software renderer
  still draws it near black in shade.
- ~~The guardhouse's roof is boxes: no thickness at a slate's edge, no coping; its slates read warm tan on the RTX
  worker~~ (done and explained in section 12).
  Seen from the wall-walk, the room's occluder under the roof is where the slab was.
- The trim sheet laid by rule, and sun shadows from the winch yard's west and north walls and towers (10.4), as they
  were.
- The characters' cost in this view (11.1) is the largest single thing left in it.

## 12. Version 6: the roof's colour found, far water, seven spheres (2026-12-04)

Judged on RTX frames throughout. Sheets: `marketing/world_builder/rtx/v6/` (`cmp_<view>.jpg` BEFORE | v5 | v6,
`cmp_close_<view>.jpg` v5 | v6 for the four near cameras, `walk_worldkit_v6_rtx.mp4` the dev walk at the same commit
as the stills, dd9cb3e).

### 12.1 What changed

| Note | Found | Done |
|---|---|---|
| **1. The roof reads as tan wooden boards** | Not a lamp and not the sky: with a plain 50% grey material on the same slates (a dev probe, since removed) the RTX frame showed them near white and neutral (about 225 of 255), where a lamp would have shown orange. So the slope simply takes the sun nearly square on, and the worker's sun is strong; and the slates' maps are `kit_ashlar`, Poly Haven's marble_01, a cream stone, so every tint of it came out a shade of tan. Roughness and sheen were already dealt with in v5. | `kit_surface.gdshader` has `desat`: the map's colour taken out before the tint. Slates: fully, tint (0.11, 0.125, 0.15), each slate its own tone from its vertex colour (`vcol`) and its own piece of the map. They read as dark blue-grey slate. |
| Thickness, smaller staggered courses | | Slates are 7 cm thick with their lower edge showing, bedded on the course below; courses 36 cm (were 52), slates 40 to 72 cm long (were 0.7 to 1.6 m), each course started at its own length so the joints are out of bond; lengths down the slope vary, so the edges are ragged. About 600 slates, built without undersides (10 triangles each) and **not drawn in the sun's shadow pass**: the boards under them cast the roof's shadow. |
| Ridge stones cream-white and glowing | The same marble at the pier's tint, in full sun. | A slot `kit_cope` (the same maps, colour mostly taken out, tint (0.37, 0.355, 0.335), rougher): ridge, wall plate, coping and the stack's cap. |
| Coping on the gables | | The gables stand 28 cm above the boards with upright shoulders; on each rake a kneeler, coping stones of uneven length (one may be gone) and an apex stone. Slates, boards and rafters stop between the gables. |
| **2. Far puddles: pale blue cut-outs with hard edges** | At a low angle water mirrors nearly the whole sky, in shade as much as in sun, and the pool's edge is one texel of the stone map far off. | With distance (5 to 28 m) the edge is drawn over a wider band, the mirror is rougher and its share of the sky falls to about half; near water is as it was but mirrors a little less (`water_sky` 0.22, was 0.3). A surface shader cannot know it lies in shadow, so this dims all far water, lit or not: in shade it now reads as dark wet stone with a faint sheen. |
| **3. Seven default spheres casting shadows** | `--casters` named them: six pouches (`src/world/backdrop.gd`, "pouch") and the shrine's flame (`src/ui/explore.gd`), 4,224 triangles each, drawn again in the shadow pass. | Pouch 10 x 5 segments (100 triangles); flame 8 x 4 and casts no shadow (it glows). |
| 5. Own review of the v6 views | The outer yard's stair was a flight of pale sand blocks (the same marble). | Steps greyed the same way. |

### 12.2 Cost (RTX worker, 1920x1080, objects / primitives; v5 from 11.1)

| View | v5 | v6 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 290 / 522k | 258 / 474k |
| forecourt | 259 / 428k | 247 / 390k |
| barbican_inside | 243 / 321k | 211 / 285k |
| outer_yard | 344 / 492k | 312 / 443k |
| skyline | 313 / 454k | 281 / 410k |
| winch_yard | 259 / 514k | 258 / 477k |
| wall_section | 74 / 130k | 74 / 130k |
| yard_wide | 187 / 444k | 187 / 424k |
| inner_gate | 164 / 315k | 163 / 286k |
| gate_passage_inside | 140 / 323k | 139 / 302k |
| west_wall | 141 / 315k | 142 / 312k |

Software renderer, the barbican view alone: 525.7k before the spheres, 480.4k after (the roof already in both).
The roof: about 6k triangles of slates in the colour pass and none in the shadow pass (v5: 2.4k in each). Objects fall
because other agents' work landed between the two sets as well as ours; the primitives are ours to within that.
Textures: none added or resized; phone budget 27.0 MB computed, as in v5. Nothing has run on a phone.

### 12.3 Still open

- No independent reviewer pass was run: this agent cannot start one. The numbered list here is its own.
- West wall view: the fallen blocks under the arches are a lumpy brown heap with stretched maps; the winch's pale
  side panel is a blank slab. The gate passage's floor is more water than stone. A pier and the big dressed blocks
  by the passage door are still the cream marble in full sun.
- Water in shade is dimmed with all far water, not because it is in shade.
- Close-range cliffs and vegetation were not touched in this pass.

## 13. Version 7: one grey for dressed stone, the inner wall's mass, drier vaults (2026-12-04)

Judged on RTX frames. Sheets: `marketing/world_builder/rtx/v7/cmp_<view>.jpg` (v6 at dd9cb3e | v7 at 1601504), the
eleven views and the four close cameras. The walk clip was not rendered again (v6's stands).

### 13.1 What changed

| Item | Found | Done |
|---|---|---|
| Dressed stone reads as cream or peach marble (coordinator 1, review 3) | As the roof (section 12): `kit_ashlar` is a cream marble and full sun shows its own colour. | In the fortress the slots `kit_ashlar` and `kit_hrtrim` take 70% of the map's colour out and a tint of (0.6, 0.59, 0.565): piers, quoins, bands, arch rings, plinths and the standing stones are a light grey beside the rubble. Not done from the review: grime at the base and under bands, chipped arrises, quoins toothed into the rubble. |
| Gate passage floor is water with stones in it (coordinator 2, review 5) | One `Pave` mesh and one water level for yards and vaults alike. | `roofed_a`, `roofed_b` on the yard material: between those z the level falls (no rain under a vault), so both passages are stone with water in the joints and a few shallow pools. The walked way drains more everywhere. |
| Puddles (review 5) | | Less water in the open (level down), the edge feathered near as well as far, shallow water lets the stones' tops show. Not done: one sky tint at every distance; keeping the overlay off props (a block standing in a pool still meets it without a wet line). |
| The winch's blank side panel (coordinator 3) | The back and sides of the counterweight housing: the piece has straps on its face only. | Bronze straps as on the face, a band at half height, a boarded hatch with two straps, built in code beside the piece (26 boxes' worth of triangles, one object). |
| The fallen heap under the west-wall arches (coordinator 4) | The kit's own rubble mesh, scaled: its unwrap is stretched. | Replaced by a broken length of wall (`fort_fallen_c`, as in the outer yard) and eleven strewn blocks. |
| The wall-walk beside the inner gate (review 1) | The old Courtyard's wall-head dressing (CourtDress: corbels and merlons, still drawn with the rebuilt fortress) stands at 9 m; the kit's thick wall under it is 7 m and, east of the gate, broken down. So the merlons were a beam on the skyline with the ivy hanging in air. | The wall's masonry carried up to the wall-head on a dressed plinth, 12 m to each side of the gatehouse (four boxes). The ivy now has wall behind it. East of the gate this buries the kit's broken wall: the rubble at its foot stays. |
| Guardhouse (review 6, part) | | An oak door frame and lintel proud of the wall; kneelers a third smaller and canted. Not done: the roof plane the reviewer saw past the gable, the pale lower ivy and its straight card bottoms, the wall's yellow against the curtain's grey. |

### 13.2 Cost (RTX worker, 1920x1080, objects / primitives)

| View | v6 | v7 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 258 / 474k | 291 / 474k |
| forecourt | 247 / 390k | 260 / 392k |
| barbican_inside | 211 / 285k | 245 / 289k |
| outer_yard | 312 / 443k | 345 / 445k |
| skyline | 281 / 410k | 314 / 411k |
| winch_yard | 258 / 477k | 289 / 421k |
| wall_section | 74 / 130k | 76 / 131k |
| yard_wide | 187 / 424k | 218 / 363k |
| inner_gate | 163 / 286k | 196 / 280k |
| gate_passage_inside | 139 / 302k | 170 / 306k |
| west_wall | 142 / 312k | 145 / 319k |

All under the 550k line. (Corrected in v8: the winch yard's fall was the other encounter's foe, not the new wall;
with the encounter pinned the view is 483k, section 14.)
Objects are about 30 higher in most views: one is ours (the winch yard's boxes); the rest is the encounter the walk
now meets (in v7's frames the defenders' barricade stands across the gate passage, a state of the run and not of the
world: it is why `gate_passage_inside` looks different between the two columns). Textures: none added or resized,
27.0 MB computed. Nothing has run on a phone.

### 13.3 Still open (the review's numbering)

- 2, the outer-yard stair: only its colour is changed. The rubble flank, bevelled worn treads, a parapet, dirt at the
  foot and one material for the flight are not done (the treads are the route's own mesh).
- 3: wear on the dressed stone (grime, chips, toothed quoins).
- 4: the towers' and gate front's stretched courses, rings and soot blob; the west-wall arch's smeared voussoirs.
- 5: one sky tint for water at every distance; props standing in water.
- 6: the rest of the guardhouse list.
- 7: the hard-edged fog wedge, the light card on the west wall, the shards in the sky.
- 8: the inner gate's rib stubs, soffit patches, copper gloss.
- 9: the standing stones' shape, the dashed ray, the pale spires behind the gate, the yard tree, the winch drum and
  chain.
- 10: haze over the Sentinel's shins in the passage.
- Close-range cliffs and vegetation, as before.

## 14. Version 8: wear on dressed stone, the stair's flanks, the towers' courses (2026-12-04)

Judged on RTX frames. Sheets: `marketing/world_builder/rtx/v8/cmp_<view>.jpg` (v7 at 1601504 | v8 at e1bb429) and
`walk_worldkit_v8_rtx.mp4` (the dev walk at e1bb429, with sound). **Captures are pinned from v8 on**: the shot
arguments carry `--want=4:gate_colossus`, which picks a run whose fourth stop meets the seated guardian. Without it
the run's seed chose the foe, and v7's frames met the defenders' barricade instead: v7's `gate_passage_inside` and
`inner_gate` columns show it, v8's do not, so those two pairs differ by more than our change.

### 14.1 What changed

| Note | Found | Done |
|---|---|---|
| A. Grey dressed stone reads as concrete | One flat tone and a smooth map. | `wear` in `kit_surface.gdshader` (the fortress's `kit_ashlar`, `kit_hrtrim`, `kit_cope`, and the steps): tone in blotches a block or two across and finer ones, from the world's axes; dark rain streaks down upright faces; dirt where the piece's own baked occlusion is deep (bases, under bands). It uses the detail texture the material already reads: three more reads of it, no new texture. Not done: chipped arrises and quoins toothed into the rubble (geometry of the pieces; no Blender on this machine). |
| B. A pale rod from the winch wheel to a glowing point | Two things. The bronze band this pass's v7 put on the housing's side caught the sun as a pale bar: removed. The long thin line to the glow is the route's own guide to the next stop (it is in v6 as well, fainter): the route's, not the world's, left alone. | |
| C. Merlons still on a thin dark beam left of the gatehouse | The wall-head's corbel band overhung the new wall's face by 0.4 m, so from below its dark underside still showed. | The wall is 2.5 m thick, its face out to the corbels' own and up into them. |
| D. Captures not deterministic | See above. | `--want=4:gate_colossus` in every shot and the walk. |
| Review 4: towers' courses stretched | The round gate tower's wall UV went 6 times round 21.4 m (3.56 m a repeat) and once every 5.45 m of height: stones 1.5 times too tall. | `tools/worldkit/patch_tower_uv.py` rewrites that surface's UV0 in the GLB: 7 repeats round, 3.06 m a repeat both ways. The .blend still has the old unwrap (the script says so). Not done: the dark rings and the soot blob (the piece's mask), the gate front, the west-wall voussoirs (Poly Haven's piece). |
| Review 2: the outer-yard stair | The flights' flanks were the treads' own blank sides. | From the kit side, the route's mesh untouched: a raked wall of the yard's masonry up each flight's open flank, a parapet's height over the treads, coped; a dressed nosing on each of the 39 treads. Treads, nosings and coping are one stone. Not done: bevelled or worn treads, dirt at the foot. |

### 14.2 Cost (RTX worker, 1920x1080, objects / primitives; v6 is the like-for-like column, the same encounter)

| View | v6 | v8 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 258 / 474k | 261 / 476k |
| forecourt | 247 / 390k | 249 / 392k |
| barbican_inside | 211 / 285k | 214 / 290k |
| outer_yard | 312 / 443k | 314 / 445k |
| skyline | 281 / 410k | 283 / 412k |
| winch_yard | 258 / 477k | 260 / 483k |
| wall_section | 74 / 130k | 76 / 131k |
| yard_wide | 187 / 424k | 189 / 425k |
| inner_gate | 163 / 286k | 165 / 287k |
| gate_passage_inside | 139 / 302k | 141 / 302k |
| west_wall | 142 / 312k | 145 / 320k |

So v7 and v8 together cost two or three objects and up to 8k primitives a view. All under 550k. Textures: none
added or resized, 27.0 MB computed. Nothing has run on a phone.

### 14.3 Still open (the review's numbering)

- 3 / A: chipped arrises, toothed quoins. 4: rings and soot blob on the towers, the gate front, the voussoirs.
- 2: worn bevelled treads, dirt at the stair's foot.
- 7: the fog wedge over the hill, the light card on the west wall, the shards in the sky: not looked into.
- 8: the inner gate's rib stubs, soffit patches, copper gloss: not done.
- 6: the guardhouse's roof plane past the gable, its lower ivy, its wall's yellow: not done.
- 5: one sky tint for water at every distance; props standing in water: not done.
- 9 and 10: not done.
- Close-range cliffs and vegetation, as before.

## 15. Version 9: the stair's stone, the tower's mask (2026-12-04)

Judged on RTX frames, the encounter pinned as in v8. Sheets: `marketing/world_builder/rtx/v9/cmp_<view>.jpg`
(v8 at e1bb429 | v9 at f95e2e8) and `walk_worldkit_v9_rtx.mp4` (the worker's Godot ended with an access violation
after the last frame was written; the queue reports the clip complete, and it is the full 120 s).

| Note | Found | Done |
|---|---|---|
| A. Treads flat cream boxes | The wear's blotches ran along one axis only, so on a tread's top they were stripes too broad to see; and a grey tint under the worker's warm sun is beige. | On what faces up the blotches run over x and z; steps are darker, cooler, fully greyed, wear 1.6. |
| A. The coping one long plank | One box a flight. | Stones 0.8 to 1.3 m long with open joints, each a little out of line and width; the coping's tint cooler (0.3, 0.305, 0.31). |
| A. Tread edges | | A nosing is a square bar set on its edge at the tread's corner: a chamfer. Not done: dirt at the stair's foot. |
| B. Soot blob and seam on the right gate tower | The tower's wall surface read Poly Haven's wall mask through this piece's own atlas cells: marks that belong to another mesh. | `tools/worldkit/patch_tower_uv.py` rests that surface's mask UV on a clean spot of the mask. No grime gradient was put in its place: the tower is clean rubble with the brazier's light on it. |
| Review 8, part | | The fortress's bronze is rougher and less mirror-like (ribs, bands). The rib stubs and soffit patches are not done (piece geometry). |

Cost on the RTX worker: within 1k primitives of v8 in every view (gate_passage 261 / 476k, winch_yard 260 / 483k,
outer_yard 314 / 446k, the highest three). Textures: none added or resized, 27.0 MB computed. Nothing has run on a
phone.

Still open: review 7 (fog wedge, light card, shards: not looked into), 8 (rib stubs, soffit), 6 (guardhouse), 5
(water), 9, 10; chipped arrises and toothed quoins; a grime gradient on the towers; the gate front and west-wall
voussoirs; dirt at the stair's foot; close-range cliffs and vegetation.

## 16. Version 10: planes in the sky, the missing gables, the arch's ribs, water (2026-12-04)

Judged on RTX frames, the encounter pinned as before (`--want=4:gate_colossus`). Sheets:
`marketing/world_builder/rtx/v10/cmp_<view>.jpg` (v9 at f95e2e8 | v10 at 50ba25a) and `walk_worldkit_v10_rtx.mp4`
(walk rendered at 082dabb, which differs from 50ba25a only in the far spires' haze; the worker's Godot exited with code 0
this time, not the access violation v9's walk ended with). Four commits, each checked on the worker against the one
before: fe85706, 31778db, 082dabb, 50ba25a.

| Item | Found | Done |
|---|---|---|
| 1. Fog wedge over the hill (west wall) | The far layer's hills (`CourtRoute._far_layer`) took `terrain`, which climbs without end to the west (about 860 m at the field's edge): the field's straight far edge stood in the sky through the haze. | `CourtRoute._far_h`: west of the near hill the land tops out in a ridge about 84 m high and falls away behind it and toward the field's ends. The tall sheet is gone; a low straight ridge edge is still visible through the haze to the right of the boulders. |
| 1. Light card on the west wall | The winch yard's light shafts (`CourtDress._air_cards`, section 3). | Not built under the kit. |
| 1. Dashed white line in the sky | The orbital ring's built arc (`Future.sky`, plates and gaps). | Drawn as the soft band, at 15% of its strength (at 45% it was still a thin white line on the worker). |
| 1. Shards in the sky (outer yard) | The dead trees' twig cards, dark clumps hung in the air. | The kit's dead trees are bare (`KitSection._bare`). |
| 2. Coping one pale slab | | Each coping stone its own tone (the vertex colour, as the roof's slates), a slight twist, wider joints. |
| 2. Dark diagonal piece, far right of the forecourt | `KitSection._gable` and `_raked` added their faces one vertex at a time to a SurfaceTool that the boxes before them (`SurfaceTool.append_from`) had made indexed; at commit only the indexed boxes were drawn. The stair's raked flank walls were missing: the forecourt camera looked through them at the treads' bare ends. | `KitSection._append`: such faces go in as an indexed mesh of their own. The flanks stand; the piece is gone. |
| 2. Dirt at the stair's foot | | A soft earth blot at the foot of each flight (one draw for both). |
| 3. Roof plane overshooting the gable | The same bug: the guardhouse had no gables, so its roof's ends were open on the sky and its boards ran past nothing. | Gables drawn (see above). |
| 3. Pale lower ivy clump, straight card feet | A skirt of ivy over the wall's foot (`CourtDress`, a drop leaning out from the face) lies tilted to the sun. | Skirt cards drawn darker; every ivy card's foot cut ragged in the shader; the ivy's tint deeper and leaned less to the sky. On the worker the clump is now the hangings' green. |
| 3. Guardhouse walls yellow sand | Code-built rubble had no mask and the cream map's own colour. | Desaturated to the curtain's grey, deeper normal and occlusion, a damp band at its foot (`damp_y`). |
| 4. Square rib stubs | The ribs end 2.7 m up the jambs. | A two-course dressed corbel under each rib end on both gatehouses (`KitSection._corbels`). |
| 4. Soffit patches | The gatehouse's wall read the wall mask through its own atlas, as the tower did in v9. | `tools/worldkit/patch_gatehouse_mask.py` rests that UV on the mask's clean spot. |
| 5. Water | v6 to v9 dimmed the mirror with distance. | One Fresnel tint of the sky at every distance (`water_tint`, `water_sky` 0.42; at 1.0 the pools read as snow under the low sun); water draws back round the fallen blocks (`dry` spots, up to 24); under the vaults the mist keeps its lowest layer only, off the Sentinel's shins; a soft shade on the floor under his seat. |
| 6. Standing stones | | Weathered: the fortress's grey with leaks, stains and moss at full strength. Their shape is the same. |
| 6. Spires behind the gate | | Both far tools hazed toward the air's colour (court_stone `haze`). The change on the worker is slight: they still read pale. |
| 6. Yard tree | | Bare (above). |
| 6. Winch drum and chain | The chain was `CourtDress._chain`'s flat plates. | Open links of four bars each (`KitSection._ring_chain`); five turns of chain wound on the drum between two iron hoops (`KitSection._drum`). |
| 6. Tower grime | | The gate towers and the winch yard's round towers graded from a darker foot to a weathered head (`tgrime`, region `fortress_tower`, their rubble surface only). Subtle on the worker. |
| 7. Close cliffs and vegetation | | Not done. |

### 16.1 Cost (RTX worker, 1920x1080, objects / primitives)

| View | v9 | v10 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 261 / 476k | 262 / 487k |
| forecourt | 249 / 393k | 251 / 405k |
| barbican_inside | 214 / 290k | 213 / 300k |
| outer_yard | 314 / 446k | 317 / 459k |
| skyline | 283 / 412k | 286 / 425k |
| winch_yard | 260 / 483k | 257 / 494k |
| wall_section | 76 / 131k | 75 / 131k |
| yard_wide | 189 / 425k | 189 / 435k |
| inner_gate | 165 / 287k | 165 / 299k |
| gate_passage_inside | 141 / 302k | 140 / 303k |
| west_wall | 145 / 320k | 145 / 332k |

About 10 to 13k primitives more in most views (the chain's links and the wound drum are most of it). All under 550k;
the highest is the winch yard at 494k. Textures: none added or resized, 27.0 MB computed. Nothing has run on a phone.

### 16.2 Still open
- A low straight ridge edge through the haze in the west wall's view; the far spires still pale.
- The stair's flank walls are plain rubble faces from the forecourt; no chipped arrises or toothed quoins.
- Pools at a grazing angle are still pale at the yard's far side.
- Close-range cliffs and vegetation.

## 17. Version 11: close cliffs and the hill, the far stone, quoins (2026-12-04)

Judged on RTX frames, the encounter pinned as before (`--want=4:gate_colossus`). Sheets:
`marketing/world_builder/rtx/v11/cmp_<view>.jpg` (v10 at 50ba25a | v11 at 51f34bb for the eleven views and the four
close views; for the five new close views of cliffs and hill, the pass's starting commit 7be6493 | v11), stills
`<view>_v11.jpg` and `walk_worldkit_v11_rtx.mp4` (the dev walk at 51f34bb, with sound). Five commits, each checked on
the worker against the one before: b3ab7be, ab8babb (with ef187da, the new shader's uid), 9b2eb21, 51f34bb. All of it
is behind the rebuilt-fortress switch; the default Courtyard is as it was (`court_ground` takes a `kit_rock` uniform
that only the kit sets; the far sheet, the colossus's height and the crags' seat are gated on `WorldKit.on()`).

Five close views were added for this pass (no `--from`, so the walk starts at the door with sections 0 to 3 built):
`close_cliff_door` (8, 2.2, 44 toward the door's cliff), `close_hill_road` (9.5, 2.9, -6 up the hill from the road),
`close_ravine` (3.5, 4.6, -41 down into the ravine), `close_forecourt_hill` (-6, 6.2, -116) and `close_wallwalk_hill`
(-14, 12.5, -120) from the forecourt and the wall walk up the slope behind.

| Item | Found | Done |
|---|---|---|
| 1. Hill sheets in the sky (door, hill road) | The far layer's hills (`FarHills`) cover only x <= -88. The near hill is the sections' own ground: when a section is freed, its hill goes with it and the far field's edge hangs in the air; behind the door (z > 74) there was no land at all. | A coarse sheet of 12 m cells under the land (`CourtRoute._sheet_h`: `_far_h` 2 m down, faded into the far hills at x -89 to -77, a pit at -14 under the ravine), from the far hills to x 8 (to the sea cliff behind the door). The sheets and the straight edge are gone in every view. |
| 1. Ravine walls | The floor texture's own light and dark, ten metres across, under yellow lichen: pale blotches on black. | `court_ground` `kit_rock`: a grey stone in linear terms (step 1's greys were four times too light), tone in patches, the kit's tiling rock layer (`kit_rock_detail_512`) close up, beds about 1.7 m deep that dip and swell along the face (warped in height too, they curled like a map's contours), soft joints broken along their length, upright fractures, sparse grey lichen; scree and dark earth where a face meets gentler ground. |
| 1. Hill slopes | Turf to 0.62 of the slope, then earth. | Turf holds to 0.64, then dark earth and scree, then stone. From the road the upper hill now reads as turf thinning onto scree, not a flat green. |
| 1. Scanned rock faces | One colour from foot to head; a clean line where they meet the turf. | `kit_surface` `strata`: the same beds, joints and fractures on their steep faces; `soil`: dark earth and grey scree at the foot, under the turf blend (1.6 m up, was 1.1). |
| 1. Ground contact | Cliffs stood on the turf with nothing at their foot; hill stones, ravine stones and the dress's crags were set on the ground at their centre, so on a slope their downhill side stood clear. | Stones fallen at each cliff's foot (at about two spots in three, 0.18 to 0.5 m) with turf round them, placed from the scan's own outline where it meets the ground (`KitSection._foot_of`, `_feet_flush`). Hill and ravine stones and the crags seated part of the way toward the lowest ground under them (all the way, most sank out of sight on the steep hill). Tufts round the bigger stones. |
| 1. Floating scans | `cliff_nama_b` by the door stood 4 m and more off the slope; `rock_face_b` and `cliff_nama_a` by the forecourt hung over it; the colossus stood about 60 m over the capped far hills. | The door's piece turned along the contour and set 4 m in; the forecourt pair set 7 and 9 m in; the colossus on `_far_h`. |
| 1. Grass cards | Batched grass lit evenly to its foot: a clean card on the turf. | `kit_foliage` `foot_shade`: darker toward the foot. |
| 2. Ridge edge in the west wall's view | The freed hill (above). | Gone: continuous hill behind the boulders. The far citadel's tower now shows over them. |
| 2. Far spires and standing stones pale | At 300 to 700 m the scene's fog laid the pale sky over them whatever their colour (v10's `haze` toward the air, and step 1's toward a blue-grey, changed little). The pale columns behind the gate towers are the ring of standing stones (`KitRing`, 100 m tall). | `kit_far.gdshader` for the far citadel's pale and alloy stone and the ring: a grey weathered by the world's noise, under a blue-grey veil of its own (the shader writes `FOG`) that thickens with distance to 0.8. Step 2's darker veil made them flat blue slabs standing forward; step 3's reads as distant stone. |
| 2. Pools pale at a grazing angle | The sky mirror at the full Fresnel strength near the horizon. | Held under 0.2 (v10: up to 1.0 times `water_sky`). Shaded pools at the yard's far side are darker; they still read as water lit by the sky. |
| 2. Stair flanks plain rubble | | Quoins at the flanks' low ends and the guardhouse's four corners (`KitSection._quoins`): long and short courses toothed into the rubble, each a chamfered block with its arrises chipped at random (`_chipped`), in the coping's weathered grey. |
| 3. All views | | Checked: no new floaters or seams; geometry below. |

### 17.1 Cost (RTX worker, 1920x1080, objects / primitives)

| View | v10 | v11 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 262 / 487k | 265 / 512k |
| forecourt | 251 / 405k | 254 / 427k |
| barbican_inside | 213 / 300k | 216 / 320k |
| outer_yard | 317 / 459k | 321 / 471k |
| skyline | 286 / 425k | 288 / 446k |
| winch_yard | 257 / 494k | 260 / 513k |
| wall_section | 75 / 131k | 76 / 133k |
| yard_wide | 189 / 435k | 190 / 438k |
| inner_gate | 165 / 299k | 166 / 315k |
| gate_passage_inside | 140 / 303k | 140 / 304k |
| west_wall | 145 / 332k | 152 / 367k |
| close_yard_from_east | 312 / 455k | 316 / 468k |
| close_guardhouse_door | 157 / 300k | 163 / 318k |
| close_paving_low | 312 / 426k | 313 / 432k |
| close_guardhouse_roof | 307 / 450k | 311 / 463k |
| close_cliff_door (before: 7be6493) | 57 / 125k | 60 / 136k |
| close_hill_road (before: 7be6493) | 39 / 60k | 41 / 67k |
| close_ravine (before: 7be6493) | 102 / 132k | 102 / 135k |
| close_forecourt_hill (before: 7be6493) | 66 / 197k | 72 / 228k |
| close_wallwalk_hill (before: 7be6493) | 50 / 151k | 57 / 186k |

Every view is under 550k; the highest are the winch yard at 513k and the gate passage at 512k (the cliffs' fallen
stones are the kit's boulder at its lowest detail, 240 triangles each, and the far sheet adds 720). The winch yard read
513,486 in each of the last three runs (ef187da, 9b2eb21, 51f34bb). Textures: none added or resized, 27.0 MB computed (the new shader reads
the noise texture the far tools already had). Nothing has run on a phone.

### 17.2 Still open
- The ravine's walls are a 2 m height field: beds and fractures are painted on a smooth face, with no ledges or
  overhangs. Scanned faces set along them would be the next step.
- The hill is turf with few stones; from the road the stones read small.
- Ivy behind the guardhouse's quoins shows through the V of two chamfered stones as a dark wedge (one corner).
- The far citadel's tower over the west wall's boulders is plain weathered stone; no courses or openings at that range.
- Shaded pools are darker but still the brightest thing in a wall's shade at the yard's far side.

## 18. Version 12: phone headroom, the ravine's rock, the hill's stones, shade on water, a lost tint (2026-12-04)

Judged on RTX frames, the encounter pinned as before (`--want=4:gate_colossus`), the same twenty views as v11. Sheets:
`marketing/world_builder/rtx/v12/cmp_<view>.jpg` (v11 at 51f34bb | v12 at 9c9a4ea), stills `<view>_v12.jpg` and
`walk_worldkit_v12_rtx.mp4` (the dev walk at 9c9a4ea, with sound). Three commits, each measured on the worker: 9d30ab6,
6885ba8, 9c9a4ea. All of it is behind the rebuilt-fortress switch (`WorldKit.on()`); the default Courtyard is as it was
(`CourtRoute._tune` and the route's own code are untouched: the kit's levels are chained in the kit's code).

| Item | Found | Done |
|---|---|---|
| 1. Headroom: the winch yard | The barbican's merged mesh (one per set) reached z -138 and was drawn whole from the winch yard whenever its box touched the view. Every kit piece cast its shadow at full detail (the engine picks a shadow pass's detail from the camera's distance). `CourtRoute._tune`, run after each section, gives everything under 3 m an end of 48 m and under 9 m 110 m: the kit's own end ranges were overwritten and a crag drew its three levels at once out to 110 m; the boulders the same. | The barbican set banded every 30 m along z (`Set.cell`, `cell_off`), the outer set cut at z -100. A piece with one level and a shadow casts it from a copy drawn only into the shadow (`*_sh`, `SHADOWS_ONLY`, `lod_bias` 0.15); the piece itself casts none. The kit's levels hang on one another by `visibility_parent` (a level is drawn only while the next coarser one is beyond its begin range), not by end ranges, so `_tune` cannot overlap them. Boulders in bands of 20 m, the near batch on the far one. The far stand-in from a coarser cut (`coarse(piece, 10)`). The winch's chain: open links to 30 m, flat plate links beyond; middling stones the same at 30 m. |
| 1. Headroom: the gate passage | The same: the barbican's set, crags and boulders. | As above. |
| 2. Ravine walls | A height field with beds painted on; no ledges or overhangs. | `_ravine`: three rows of compact scanned faces (`rock_face_a/b`, `cliff_nama_a`, `cliff_mountain`) along each wall, one over another, set back and leaning out by row (`Set.lean`: 4 to 9 degrees on the upper rows), so their meeting lines are ledges and the upper faces overhang. Detail halved for them (`Set.lod_k` 0.5: they are seen from the bridge and the road above). Greyed to the gorge's own tone (tint x 0.62 / 0.64 / 0.68): in the scans' colour they were pale cream slabs in the sun. The falls' white water greyer (foam 0.44 / 0.49 / 0.52): it was the brightest thing in the ravine. |
| 2. Hill stones | Few, and small from the road. | The hill's stones 1.35 times larger (the same draws, so the same places). Six outcrops of scanned rock up the slope above the road (`_hill_outcrops`: 4 to 6 m, sunk a third of their height or more, across the slope), their feet in fallen stone and turf (`_feet_flush`). |
| 2. Ivy at a guardhouse corner | Hangings placed over the quoins: through the V between two chamfered stones the ivy behind read as a dark wedge. | The three hangings by the corners moved off the quoins and narrowed. |
| 2. The far citadel's tower | Plain weathered stone. | `kit_far.gdshader`, within 220 m (faded from 110): courses every 0.56 m in tone and joint, and dark slits in cells of 3.3 x 5.6 m picked by noise, on what stands upright. |
| 2. Shaded pools | The water's sky mirror is the same in sun and shade; in a wall's shade it was the brightest thing. | The tall solid boxes of each built section (and the guardhouse) are handed to the paving's shader (`shade_c`, `shade_s`, 28 at most) with the way to the sun; a pool tests a ray to the sun against them and mirrors a third of the sky where it is shaded. |
| 3. A lost tint (found this pass) | The guardhouse's quoins stayed white whatever their tint. Godot 4.6 drops a `Vector3` set on a `source_color` uniform when the material is duplicated, from the original and the copy alike (read back, it is null: white). Every shared kit surface that something duplicated was drawn at white: the yards' paving, the rubble and dressed stone built in code, the coping and quoins, the ravine's scans (`grounded`), the ivy's base. The region's tints (`REGIONS`) and the later passes' tints on those slots had not reached them; the ravine's greying (above) did nothing until this fix. | `WorldKit.material` sets its tints as `Color`. The paving and the code-built walls are a little darker and greyer, the stair's flanks and coping no longer pale slabs; the coping's own tint raised (x 1.5 of the region's 0.3, which on its own read near black). |
| 3. Pale housings | The makers' ceramic housings on the winch and the engine: clean white panels, the cheapest-looking thing in the winch yard. | Weathered as the dressed stone (`wear` 0.9) and a fifth darker. |
| 3. The room off the gate passage | A flat tan panel in its doorway. | Its walls are the yard's damp rubble now; the tan panel turned out to be the door piece's own (`hr_fort_vault_bay_door`), still open (18.2). |
| 3. All views | | Checked on the worker: no new floaters, seams or shader errors; geometry below. |

### 18.1 Cost (RTX worker, 1920x1080, objects / primitives)

| View | v11 | v12 |
|---|---|---|
| gate_passage (the barbican from the forecourt) | 265 / 512k | 266 / 457k |
| forecourt | 254 / 427k | 254 / 368k |
| barbican_inside | 216 / 320k | 218 / 307k |
| outer_yard | 321 / 471k | 323 / 431k |
| skyline | 288 / 446k | 286 / 389k |
| winch_yard | 260 / 513k | 261 / 471k |
| wall_section | 76 / 133k | 76 / 133k |
| yard_wide | 190 / 438k | 190 / 411k |
| inner_gate | 166 / 315k | 167 / 304k |
| gate_passage_inside | 140 / 304k | 142 / 287k |
| west_wall | 152 / 367k | 158 / 335k |
| close_yard_from_east | 316 / 468k | 318 / 429k |
| close_guardhouse_door | 163 / 318k | 166 / 281k |
| close_paving_low | 313 / 432k | 313 / 397k |
| close_guardhouse_roof | 311 / 463k | 314 / 423k |
| close_cliff_door | 60 / 136k | 66 / 145k |
| close_hill_road | 41 / 67k | 59 / 91k |
| close_ravine | 102 / 135k | 133 / 192k |
| close_forecourt_hill | 72 / 228k | 78 / 192k |
| close_wallwalk_hill | 57 / 186k | 66 / 180k |

Every view is under 480k. The winch yard 513,486 -> 470,561 (-43k) and the gate passage 511,863 -> 457,253 (-55k); the forecourt -59k, the skyline -57k. Three views rose with this pass's new rock: the ravine from the bridge (135k -> 192k: three rows of scanned faces; 246k before their detail was halved and the levels chained), the hill road (67k -> 91k: the outcrops) and the cliff by the door (136k -> 145k). Draw calls are about the same (the bands add a few; the shadow copies are drawn only in the shadow pass). Textures: none added or resized, 27.0 MB computed. No new sources. Nothing has run on a phone.

### 18.2 Still open
- The gate passage's side room: the door piece's door region reads as a flat tan panel.
- The ravine: a small slab of scan floats at the top of its left wall; the falls are still a ribbon, not water over rock.
- One hill outcrop (a flat face) shows a dark stripe along its top from the road.
- The far citadel's tower has courses and slits but is still pale against the haze.
- The pools' shade test knows only the tall solid boxes (walls, towers, the guardhouse), not pieces or props.
- Not the World Builder's, seen in the v12 walk: the barbican fight now ends sooner, and the dev walk presses the winch's
  PULL twice (frames 2799 and 2966; once in v11). The second turn frees the knight's reach while the first turn's tween
  still calls it: 36 `SCRIPT ERROR`s at `src/ui/explore.gd:2284` (`r.lean` on a freed reach). Nothing shows in the frames.

## 19. Version 13: v12's leftovers, one weathered family, the walk, the gate fight (2026-12-04)

Judged on RTX frames, the encounter pinned (`--want=4:gate_colossus`), the twenty views of v12 plus five at walking
height (`walk_*`, their before shot at 8f300f3). Sheets: `marketing/world_builder/rtx/v13/cmp_<view>.jpg` (v12 | v13),
stills `<view>_v13.jpg`, the walk's findings `walk_findings_v12.jpg` (numbered, from `walk_worldkit_v12_rtx.mp4`) and
the gate fight `duel_v12_v13.jpg`. Commits 528319f, 5ba8986, 2c012e3. All of it is behind the rebuilt-fortress switch;
the default Courtyard is unchanged (the new water uniform `strands` is 0 there; the gate fight's new place is read only
with `WorldKit.on()`). No v13 walk film: the pass was cut short by the owner's usage cut (19.2).

| Item | Found | Done |
|---|---|---|
| Side room's door | The flat tan panel is the door piece's north jamb (dressed stone, 1.5 m deep, z -163.96), lit by the room's lamp, seen through the doorway from up the passage. | A plank door (`_door_leaf`: planks, two battens, a bronze strap) pushed open flat against it, under the lintel. The guardhouse's and the guard post's doors, black slabs, are plank leaves too. |
| Ravine | Upper rows of scan stood on the terrain at their own front: row 2 hung about 3 m over row 1 (the floating slab). The falls one even pale sheet. | Each upper face stands on the heads of the row below (half its width over them at least, else left out). The falls in strands with thin water between and ragged edges (`highland_water` `strands`, ravine only); boulders along the stream. |
| Hill outcrop | The `rock_face_a` atlas cell has a black band along its top edge. | That outcrop is `rock_face_b`. |
| Far tower | Still the palest thing over the hill. | `kit_far` `near_tone`: within 110 m the fortress's own grey (x 0.55 / 0.52 / 0.48). From the guardhouse door it reads 135 against the haze's 175 (was 151). |
| Shaded pools | Only the tall boxes. | Every built box from 1.5 m up, the two stair flights in steps, the guard post; 40 at most. Also no standing water on the guardhouse's and guard post's floors (`rooms`). |
| Tints (family) | Bronze lost its verdigris on copy (a Vector3 colour); the ravine's scans greyed to near black-brown beside the gorge's walls; the winch's plinth mossed all over its top; the vault bays' rust blotches (another piece's mask through their atlas); the housings' posts pale. The wall ivy's own tint, applied since v12's fix, made it dark cut-outs. | Verdigris as Color; ravine greying x 0.84 / 0.85 / 0.88; the winch in `fortress_dry` (moss x 0.2); the bays' mask moved to its clean cell; ceramic a third darker; ivy 0.82 / 0.86 / 0.76. Paving, rubble, dressed stone, coping, quoins, ivy and ravine measured in one sun (sat 0.04 to 0.12). |
| The walk | Ten findings (sheet). | 1, 2, 3, 5, 6, 8, 9, 10 fixed above; 7 the housing darkened (the engine's light bars left); the guard post's open door showed a black void (its back wall was the doorway dark): rubble now, lit by its lamp. 4 is the explore camera's jump at the guardhouse door: not the World Builder's. |
| The gate fight | The foe stood inside the kit gatehouse's arch (z -156.5), its piers forward to z -154.2; the duel lens (3.5 m out, 56 to 82 degrees) stood in the piers, which filled the screen for up to six seconds. Close up, the dressed stone was smooth grey boards. | Under the kit only, the fight is met 4 m out in the winch yard (`ENCOUNTERS[4].kit_meet`, z -149.6: knight -147.8, foe -152.5): the arch stands behind the Colossus. The strew of blocks at x 4.5 moved to x 8 (they stood in the lens next). Fortress dressed stone: detail 0.9, normal 1.35. |

### 19.1 Cost (RTX worker, 1920x1080, objects / primitives)

| View | v12 | v13 |
|---|---|---|
| gate_passage | 266 / 457k | 266 / 458k |
| forecourt | 254 / 368k | 254 / 368k |
| barbican_inside | 218 / 307k | 220 / 308k |
| outer_yard | 323 / 431k | 323 / 431k |
| skyline | 286 / 389k | 285 / 384k |
| winch_yard | 261 / 471k | 263 / 471k |
| wall_section | 76 / 133k | 76 / 133k |
| yard_wide | 190 / 411k | 192 / 412k |
| inner_gate | 167 / 304k | 169 / 305k |
| gate_passage_inside | 142 / 287k | 144 / 287k |
| west_wall | 158 / 335k | 157 / 331k |
| close_yard_from_east | 318 / 429k | 318 / 429k |
| close_guardhouse_door | 166 / 281k | 166 / 281k |
| close_paving_low | 313 / 397k | 312 / 392k |
| close_guardhouse_roof | 314 / 423k | 314 / 424k |
| close_cliff_door | 66 / 145k | 66 / 145k |
| close_hill_road | 59 / 91k | 58 / 87k |
| close_ravine | 133 / 192k | 138 / 191k |
| close_forecourt_hill | 78 / 192k | 78 / 193k |
| close_wallwalk_hill | 66 / 180k | 67 / 181k |
| walk_stair_foot | 102 / 228k | 101 / 224k |
| walk_guardhouse_corner | 231 / 286k | 231 / 286k |
| walk_barbican_front | 180 / 210k | 180 / 210k |
| walk_winch | 136 / 182k | 137 / 182k |
| walk_ravine_road | 123 / 216k | 129 / 219k |

Every view under 480k; the highest is still the winch yard (470,561 -> 471,078; views a at 2c012e3, the rest at
5ba8986, which differs only in the strew moved). Textures: none added or resized, 27.0 MB. No new sources.
Nothing has run on a phone.

### 19.2 Still open
- The duel lens has no wall test (`CamDirector`, not the World Builder's): moving the fight out fixes this arena only.
- (Closed in v14, section 20: the salmon step, the engine's light bars, the pale far column.)
- The explore camera's jump at the guardhouse doorway (walk finding 4, `explore.gd`).
- Not done (usage cut): a v13 walk film; a second pass over the ravine's stacked faces (they read as a rock buttress).

## 20. Version 14: v13's leftovers (2026-12-05)

All behind the rebuilt-fortress switch (`WorldKit.on()` / `--worldkit`); the default game is unchanged. Seen on lavapipe
(software) frames at 640x360, so colour is judged relatively. Sheets (left before, right after):
`marketing/world_builder/rtx/v14/item1_stair_foot_before_after.jpg`, `item2_engine_bars_before_after.jpg`,
`item3_far_column_before_after.jpg`.

| Item | Cause | Fix | Evidence |
|---|---|---|---|
| Stair foot, salmon first step | Not the stone: the barbican braziers' lamps (theme fire #ff8a3a, energy 1.8 x 1.9) lit the near-grey step and the tower face red-orange. | Those two lamps (`KitSection`, forecourt) are `#ffbf78` at 1.35: a yellower, weaker firelight. | item1 sheet: first step grey, tower face warm not pink. Fixed. |
| Engine's light bars | `kit_glow` (emission 1.6, white after tone mapping) on the engine node's ring and the east pier's seam panel and conduits; v13 darkened only the housing. | New material region `fortress_engine` (`WorldKit.material`): same teal, emission 0.55, darker albedo; used for the engine node, seam panel, junction and conduits. | item2 sheet: thin teal lines, no white strips. Fixed. |
| Pale far column over the NE wall | The broken tether (`CourtRoute._far`, 340 m tall at x 240, z -300), pale stone under the sky's veil, stood over the wall-head like a pillar. Found by leaving it out. | Kept (story landmark). Under the kit only: at x 560, z -330 (twice as far, well off the wall line), its shaft in the darker alloy under kit_far's veil. Default game unchanged. | `item3_far_tether_v2.jpg` (original, first removal, v2): a thin distant spire in the sky, not on the wall. Fixed. |

Budget: no textures or meshes added (27.0 MB as in 19.1). My two worst fixed cameras read 140k and 216k primitives
(software renderer); the item changes only recolour materials and drop one far mesh, so no view grows. Nothing has run
on a phone.

