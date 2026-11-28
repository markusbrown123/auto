# Graphics bible

The look of Hollow Reign as it is in code after the 2026-11-26 graphics pass. Renderer: Godot 4.6 Mobile.
Values here are the ones in `src/world/arena.gd` (`THEMES`), `src/world/look.gd` (`SURFACE`) and `src/fx/`.
Judged on software-rendered captures only; nothing has been seen on a device.

## Principles

1. **The fighters always read.** Nothing in a frame is pure black, and the two bodies are the brightest, most
   contrasted things in it after fire. A dark region is dark in colour and fog, not in exposure.
2. **Old metal and old stone.** Steel is worn, never chrome. Stone is dry and rough, never glazed. Gold is dull.
3. **One colour per region,** carried by ambient, fog, rim light and firelight. The key light is near-neutral so
   silver armour stays silver everywhere.
4. **Light comes from somewhere.** Every glow has a source in the scene: brazier, lantern, crystal, window.
5. **Effects are small and brief.** They mark a contact and get out of the way.

## Palette

| Role | Colour |
|---|---|
| Knight's armour | worn silver-steel, cool highlights, blue heraldic shield |
| Sword trail | steel-white (0.82, 0.87, 0.94), leaning to a blade's own glow |
| Sparks | hot metal (1.0, 0.82, 0.5) cooling to orange-red |
| Fire | region `fire` colour: orange in Courtyard / Roost / Cathedral, amber-gold in the Throne, corpse-green in the Crypt, pale blue in the Citadel, violet in the Deep, sickly yellow-green in the Blackwood |
| Frost | (0.55, 0.8, 1.0) |
| Old energy (rift, machines) | pale cyan (0.62, 0.9, 1.0) |
| Corruption | near-black violet, never additive |
| UI (owned by the UI theme) | blackened steel, antique gold, silver, charcoal, muted crimson |

## Material rules by class

Every generated model passes through `Look.sanitise(root, class)` when it is loaded
(`PropModel.scenery / weapon / shield`, `SkinDriver._fit`, and the duel for dragons), which replaces its material
with the `pbr_clamp` shader and these limits. Roughness is clamped per pixel, metallic is capped per pixel.

| Class | Roughness | Metallic | Specular | Intent |
|---|---|---|---|---|
| stone | 0.78 - 1.0 | <= 0.05 | 0.30 | dry masonry; no highlights except at grazing angles |
| wood, cloth, plant | 0.80 - 1.0 | 0 | 0.25 | matte |
| scenery metal | 0.50 - 1.0 | <= 0.60 | 0.40 | sooty iron and bronze fittings |
| regal (throne room, altar) | 0.58 - 1.0 | <= 0.45 | 0.35 | dull gilding over dark stone: imposing, not glossy |
| ice, crystal | 0.38 - 0.9 | 0 | 0.50 | the only smooth scenery |
| weapons, shields | 0.30 - 1.0 | as authored | 0.50 | real metal, but never a mirror |
| characters, dragons | 0.33 - 1.0 | <= 0.85 | 0.35 | armour keeps its shape under light; no blown plates |

Other rules:
- Floors are rough stone (roughness 0.8; "wet" regions 0.6), metallic 0. The earlier wet floor
  (metallic 0.25, roughness 0.42) rendered as rippling foil and was removed.
- Albedo and normal maps are sampled with anisotropic mip filtering; all imported textures already carry mipmaps.
- Normal maps are always used when the source material has one.
- Emission is reserved for fire, runes, crystals, eyes and windows.
- Per-foe tint, the hit flash and the fresnel rim are shader uniforms on the fighter's own material instance.

## Lighting recipe

Each arena has the same five-part rig; only the numbers change.

1. **Sun / moon**: one shadow-casting directional light (`sun`, `sun_e`, orthogonal shadows, blur 1.5).
2. **Ambient**: flat colour (`amb`) at energy `amb_e`. This is what keeps the dark regions off black.
3. **Fill**: a shadowless directional from the camera's side (`fill_e`, ambient colour lifted 45% to white,
   no specular). Off in the two daylight regions.
4. **Rim**: a shadowless directional from behind the foe (`rim`, `rim_e`), and the same colour at 40% as a fresnel
   edge on both fighters (`rim_color` uniform), so silhouettes separate from the fog.
5. **Key**: the duel's spot light (`key`, `key_e`, 40 degree cone, no shadows). It follows the fight: `Fx.follow_key`
   keeps it over the camera's right shoulder, aimed between the two fighters.

Plus local fire and glow lights placed by each layout, flickering if they are firelight.

Values in code (`_e` = energy, `fog_d` = fog density, `exp` = exposure before the x1.25 tonemap compensation):

| Region | sun | sun_e | amb | amb_e | fill_e | key | key_e | rim | rim_e | fog | fog_d | exp | sat | con |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| courtyard | #fff2dc | 2.1 | #7e8ea6 | 0.95 | 0.0 | #fff6ea | 2.0 | #ffe6c4 | 0.35 | #a8bccc | 0.005 | 1.0 | 0.95 | 1.06 |
| roost | #ffcf9a | 2.0 | #8a7068 | 0.95 | 0.0 | #fff0e0 | 2.0 | #ffb070 | 0.4 | #d09868 | 0.006 | 1.0 | 0.98 | 1.06 |
| deep | #a48ae0 | 0.95 | #3a2e54 | 1.7 | 0.45 | #ece6ff | 4.0 | #b890ff | 0.75 | #1a1030 | 0.026 | 1.18 | 0.9 | 1.05 |
| blackwood | #b4d0ba | 1.45 | #2e4234 | 1.6 | 0.4 | #f0f4ea | 3.8 | #c8e09a | 0.6 | #1e2c24 | 0.022 | 1.15 | 0.88 | 1.06 |
| cathedral | #ffb47a | 1.25 | #4e382c | 1.6 | 0.4 | #fff0e2 | 3.6 | #ff9a58 | 0.6 | #2e1c14 | 0.024 | 1.15 | 0.9 | 1.06 |
| cathedral_steps | #ffb47a | 1.25 | #4e382c | 1.6 | 0.4 | #fff0e2 | 3.6 | #ff9a58 | 0.6 | #2e1c14 | 0.022 | 1.15 | 0.9 | 1.06 |
| crypt | #7cc4b0 | 0.9 | #2a443a | 1.7 | 0.5 | #e8f6f0 | 4.0 | #7ef0cc | 0.7 | #122620 | 0.024 | 1.2 | 0.88 | 1.05 |
| citadel | #c8dcf4 | 1.5 | #46586e | 1.45 | 0.3 | #eef4ff | 3.4 | #a4dcff | 0.55 | #4a5e74 | 0.026 | 1.1 | 0.9 | 1.08 |
| sanctuary | #c8b8a0 | 0.6 | #3e342c | 1.5 | 0.25 | #fff2e0 | 3.6 | #ffc888 | 0.5 | #15120f | 0.04 | 1.15 | 0.9 | 1.06 |
| throne | #ffdcaa | 1.15 | #42342a | 1.55 | 0.35 | #fff4e6 | 3.6 | #ffd080 | 0.55 | #1c140e | 0.014 | 1.12 | 0.95 | 1.12 |

Region notes:
- **Courtyard**: rich daylight, hard architectural shadows, light haze only at distance. Sun lowered slightly
  (2.3 to 2.1) and exposure curve given headroom; clipped pixels fell from 4.1% to 0.1% of the frame.
- **Blackwood**: green dusk under the canopy; lanterns are the warm note. Fog density 0.035 to 0.022.
- **Cathedral**: ember-orange gloom; ash falls, embers rise. Fog 0.04 to 0.024.
- **Crypt**: corpse-light teal. Was the darkest region (sun 0.35, fog 0.07); now sun 0.9, fog 0.024, ambient
  doubled in value, ground mist added.
- **Roost**: low orange sun, long shadows, embers and ash.
- **Citadel**: blue-white with depth: fog thinned 0.045 to 0.026 so the far hall shows, snow halved to fit the budget.
- **Deep**: violet, lit by crystals and fungus; spores drift. Fog 0.05 to 0.026, floor lifted off black.
- **Throne**: warm, royal, dark red and dull gold; fog 0.03 to 0.014, contrast 1.12, brazier flames added.

## Post-processing

Set in `Arena._environment()`; identical in every region apart from the grade.

| Setting | Value | Why |
|---|---|---|
| Tonemap | Filmic, white point 3.0, exposure = `exp` x 1.25 | headroom above 1.0 so silver and fire roll off instead of clipping |
| Glow | on, intensity 0.55, strength 0.9, bloom 0.0, HDR threshold 1.05, screen blend | only emissive surfaces and fire cross the threshold; lit stone and armour do not bloom |
| Fog | exponential depth fog, per-region colour and density (0.005 - 0.04) | depth cue; far walls stay visible |
| Grade | `sat` 0.88 - 0.98, `con` 1.05 - 1.12, `bri` 1.0 | slight, per region |
| Not used | film grain, chromatic aberration, motion blur, vignette, depth of field, SSR, SSAO, SDFGI, volumetric fog | brief, and Mobile renderer limits |

Anti-aliasing, render scale and shadow resolution belong to the Game's graphics presets (`Game.GRAPHICS`), not to this file.
`project.godot` rendering settings were not changed in this pass.

## Known weak points

See the end of the pass report; in short: armour still reads a little bright in the two daylight regions, the
Throne is slightly hazy, the dragon's fireball is an untextured disc, there are no reflections of any kind, and
none of this has been seen on a phone screen.

## High road (the opening's place; `src/world/highland.gd`, 2026-11-27)

Art direction from the owner: **the land is natural, everything built on it is futuristic, and the sky is not Earth's.**
Nothing on the road, in the gate court, or in the opening's two interiors uses the medieval kit models
(`env_gate`, `env_wall`, `env_statue*`, `env_banner`, `env_brazier`, `env_pillar`, `env_peak`, `env_th_*`, `env_cr_*`);
the first generated gatehouse (`env_road_gatehouse.glb`) is left unused. What is used: `env_road_gate_future.glb`
(the blast-door bulkhead at the gate) and `env_road_dead_tree.glb` (nature). Everything else is built in code.
Judged on software-rendered captures only (`marketing/road_pass/`).

### The land
- **Height field** 4 m cells, built once and cached: a calm crown for the road, two rock steps across the climb,
  ground tipping east to a banded sea cliff with a rock shelf at its foot, a 50 degree rock wall behind the gate.
- **Ground shader** (`highland_ground.gdshader`): turf in two tones with a large-scale colour drift and heather
  patches; slope decides turf, then earth and scree, then rock (triplanar `floor_deep`, soft beds, dark and wet near
  the sea). `floor_blackwood` and its normal map are the detail layer at two scales so neither repeat shows.
- **Light on the land** is custom (`light()` in the ground, rock and grass shaders, shared in
  `highland_common.gdshaderinc`): the directional light is multiplied by (1) the land's own shadow, baked per
  generation on the CPU from the height field (one 66 x 91 R8 texture each, about a quarter of a second), (2) the
  Ring-Gate's shadow, computed analytically, (3) cloud shadow, a scrolling noise that moves with the wind.
  The real shadow map only covers 85 m and is for the figure and props.
- **Grass**: clumps of three crossed cards in MultiMeshes per 40 m of road (fine near the road, coarser to 40 m,
  tussocks to 130 m, heather and gorse in their own batches where the ground shader paints heather). Blade texture
  is generated (120 thin blades, seed heads). Each clump stands square to its ground and is lit with that normal;
  roots dark, tips pale; gusts are fronts in a scrolling noise; far clumps sink into ground of the same colour.
  Density follows `Game.particle_scale()` (0.5 / 0.8 / 1.0).
  **Renderer trap found here:** on the Mobile renderer a non-constant `ALPHA_SCISSOR_THRESHOLD` rendered the whole
  material black once the specialised pipeline replaced the ubershader (lavapipe). Keep the threshold constant and
  scale `ALPHA` with distance instead.
- **Crags** (`highland_rock.gdshader`): three faceted meshes in MultiMeshes: outcrops, the lip of the cliff, sea
  stacks, the shoulders of the gate. Turf or snow lies on upward faces.
- **Sea** (`highland_sea.gdshader`): reads the height field as a texture to find its shore; surf bands, a paler
  shelf, a path of light toward the sun.
- **Far country** (`highland_far.gdshader`): six ranges in one mesh, each with a crest, shoulder and foot so its
  faces take the sun, each thinner in the air than the last (vertex alpha), all standing in sea haze. Fog is off for
  them and for the landmarks: recession is done by hand, in layers, so nothing washes out.
- **Cloud** (`highland_cloud.gdshader`): two sheets bowed down to the horizon (a low broken deck, high streaks),
  lit edge and dark belly from a second sample toward the sun. Light shafts are additive cards laid along the sun's
  direction (`highland_shaft.gdshader`).

### The sky that is not Earth's
`Highland._sky`: a pale banded planet low in the north-west (`highland_planet.gdshader`, lit from the sun's side,
gone to sky colour on the other), the arc of an orbital ring crossing the sky plate by plate, stars near the zenith
by day, aurora curtains, and in Generation II the trails of what is falling from the arc
(`highland_skyline.gdshader`). Five draws, all additive or alpha cards beyond the hills; they need a camera far
plane of 6000 (CineCam and the menu's vista set it).

### What is built (`Highland.built`, `_panels`, `_arc`, `_prism`, `_beam`)
- **Materials**: one generated panel-line sheet (plates of slightly different tone with grooves; albedo and normal),
  world-triplanar. `built(tint, metal, rough, scale)` gives matte pale ceramic (metal 0.1-0.2, roughness 0.5) or
  brushed alloy and gunmetal (metal 0.5-0.6). Lights are their own unshaded emissive materials so a generation can
  recolour or kill them (`_set_lamp`).
- **Ring-Gate**: 24 curved ceramic segments with seams, a darker spine showing in the seams, a channel of light in
  the inner face, fins cantilevered off the rim, plates hovering over the crown, stays to the rock, angled housings
  at its feet. Two segments are down by Generation II.
- **Citadel**: seven tapering hexagonal towers in three setbacks with lines of light, thin spans, terraces.
- **Gate court**: `env_road_gate_future.glb` (14.5 m) with an emissive strip laid over its seam so generations can
  switch it; leaning bulkhead walls with ribs, alcoves and a top line of light; lamp posts; pennants of light on
  masts; a landing ring inlaid in the pad. Without the model the same court builds its own frame and two door leaves.
- **Road**: laid slabs (joint every 3 m, kerb line, a lit guide strip down the middle) drawn in the ground shader
  from a two-channel mask; marker pylons with lit heads; a gantry at the head of the climb; signal masts; a conduit
  along the verge; half-buried pipes, hoops and a sensor dome in the turf.

### The three generations (`Highland.generation(arena, 1|2|3)`; values in `SEASONS` and `SKY`)
| | I, kept | II, breached | III, waking |
|---|---|---|---|
| Sun | dawn gold from the sea (east), 15 degrees up | amber dusk from behind the moor (west), 7 degrees | pale, from behind the ring |
| Ambient | cool blue 0.72 | blue 1.1 (warm sun against cool shadow) | steel 0.8 |
| Fog density | 0.00028 | 0.00045 | 0.0005 |
| Structure lights | amber, fed | dead | the Engine's teal |
| Ring | whole, halo plates up | two segments down, a gantry at the break | seam alight (emission 6) |
| Gate | square, seam amber | settled, dark, ivy, plates down | seam and landing ring teal |
| Road | clear, guide strip dim | half taken back by turf, strip dead | snow at the edges, strip lit |
| Sky | serene, planet pale | amber planet, debris trails | orbital arc lit, strong aurora |

### The opening's interiors
- **Command hall** (`Arena` theme `command`, `_layout_command`): the first generation's throne room. Leaning alloy
  ribs with a column of light in each, plated walls, guide lines in the floor, and at the head a ceramic ring on end
  with the throne in its mouth. The Generation I scenes and both Generation I duels use it (the duels by lending the
  foe record another `arena` for their length); the gothic `throne` theme is untouched for the later game.
- **Engine room** (`chamber`), rebuilt in Stage 1 (`src/world/chamber.gd`, `chamber_surface.gdshader`; the earlier
  room stays behind the dev flag `--oldchamber`): twelve bays of chamfered plating between gunmetal ribs that rise into
  a ribbed vault and meet at an oculus (the room's one working lamp, a shadowed spot on the cradle, with dust hanging in
  its beam); a stasis cradle flush in the deck (articulated bed, side rails, a cage of bronze hoops that swings back, a
  head unit with canisters and gauges, seal clamps with small lamps, life-support lines from the oculus and floor
  trenches with gratings); a console; the sword holder (stepped plinth, slotted block, clamp arms, engraved bronze
  frame, a hooded spot); the Witness's maintenance housing by the door; Lyra's grille; a barred bulkhead door (slab
  rises into the lintel); a ribbed passage to an outer doorway; two dead stasis pods. No light strips: light comes
  from the oculus, two caged maintenance lamps, small round lenses, a cool high bounce and a lifted ambient. Surfaces:
  triplanar panel sheet + the gear kit's worn steel + generated scratches, dust on up faces, rust/verdigris runs,
  a height-based occlusion term. All geometry merged by material (six draws) plus the moving parts.

### Measured cost (software renderer, 1280x720, engine monitors after 4 s; not a device measurement)
The envelope is the Balanced courtyard duel in `PERFORMANCE_REPORT.md`: 133 draws, 549k primitives, 351 MB.

| Shot (Generation I) | Balanced draws | primitives | video MB | Performance draws | primitives | video MB |
|---|---|---|---|---|---|---|
| 1 vista | 96 | 380,707 | 143 | 96 | 308,193 | 120 |
| 2 low, beside the walker | 50 | 389,365 | 143 | 51 | 315,858 | 120 |
| 3 the switchback (heaviest) | 102 | 478,423 | 143 | 102 | 339,083 | 120 |
| 4 over the shoulder | 94 | 467,443 | 143 | 93 | 356,733 | 120 |
| 5 the dead tree | 80 | 418,657 | 143 | 80 | 296,165 | 120 |
| 6 the gate court | 73 | 322,341 | 143 | 68 | 264,077 | 120 |

Those six were taken without the story overlay; through the game's own capture path (overlay and SKIP on) the same
shots read 5 draws and about 30 MB higher. Generation II's vista is the heaviest vista (105 draws, 431,701
primitives). The menu over the vista: 133 draws, 432,705 primitives, 167 MB. Command hall scenes: 33-57 draws,
93k-205k primitives; the guardian duel in it 126 draws, 218k. The Engine room in the fall: 74-144 draws (it is many
separate boxes; the peak is while the dust and sparks are live), 137k-174k primitives, 131 MB. The Approach is the
Courtyard's own arena plus one foe: 587k primitives and 335 MB at its first shot, which is over the courtyard duel's
figure by the weight of that one rig.
The High preset was not measured. The kit props the road no longer loads are why its video memory is under half
what the first version of the road used (274 MB).

## The duel regions as the far future left them (`src/world/future.gd`, 2026-11-27)

Owner's direction: "Environment more new and space but land like futuristic not medieval at all." The same rule as the
high road now holds in the duel arenas: **the land is natural, everything built on it is far-future, and it is old.**
Seven arenas are rebuilt (Fallen Courtyard, Blackwood, Cathedral of Ash and its steps, Sunken Crypt, Frozen Citadel,
Hollow Throne). The Wyrm's Roost, the Hollow Deep and the Sanctuary are as they were. `--oldworld` (dev flag) loads the
earlier medieval layouts; they also load by themselves if the kit's models are missing.
Judged on software-rendered captures only (`marketing/world_future_pass/`); nothing has been seen on a device.

What did not change: the arena's size, the duelling ring (4.38 m), the flat floor, the theme table (`Arena.THEMES`:
every light, fog and grade value above still applies), the hooks other code uses (`theme`, `env`, `sun`, `fires`,
`tint()`), and the rule that nothing stands nearer the ring's centre than about 7 m (the camera keeps inside 6.4 m).

### The shared kit
- **Eleven generated props** (`assets/models/env_fu_*.glb`): `pylon` (a leaning monolith with a seam of light),
  `tower` (a watch spire), `wall` (a length of bulkhead, torn at one end), `colossus` (a guardian machine that knelt
  and never got up), `engine` (a turbine in the ground), `wreck` (a fallen arc of ring), `core` (a machine core: a
  sphere held in an upright ring), `husk` (a dead walker by a slab), `pod` (an upright stasis pod), `throne` and
  `cradle`. 2,300 to 5,700 triangles each. They come facing +X; `Future.prop` turns them so yaw 0 faces the camera's
  side, sinks their own skirt of turf a few centimetres, and gives them `future_prop.gdshader`.
- **`future_prop.gdshader`**: the clamped PBR read (roughness >= 0.55, metal <= 0.45: weathered, never chrome) plus
  three things that let one model serve every region: `tint`; `seam`, the region's own light, put wherever the
  texture has a painted light line (found by colour: cyan in most props, amber in the throne); and `snow` on faces
  turned up.
- **Built in code and merged by material** (`Future.Kit`; four structural meshes and up to five of light an arena):
  `bulkhead` (leaning plates between ribs with a cap, a kerb, buttress feet, a line of light), `plates` and `door`
  (interior walls), `ribs` (a pair of leaning ribs meeting overhead, a column of light in each), `ring` (a ring of
  ceramic on end with a light channel), `monolith`, `spire`, `column`, `mast` and `beacon` (the lamp post that replaces
  every brazier, lantern and candelabra), `conduit`, `console`; and the land's own: `trunk` (the Blackwood's colossal
  trees), `crystals` (ice), `drift` (snow), `tufts` (grass).
- **`future_built.gdshader`**: the high road's panel sheet laid on in world space from three sides, with age added in
  the shader: rain streaks down upright faces, broad stains, the region's grime climbing from the ground (moss, soot,
  rime), snow on top faces. Two tints a region: `pale` (matte ceramic, metal 0.12) and `alloy` (brushed, metal 0.5).
- **`future_ground.gdshader`** (replaces the flagstone floor): a deck of plates round the duelling ring (the ring is an
  inlaid alloy band with a broken line of light), joints in rings and spokes, a second band at the deck's edge, and
  beyond the deck the region's land from its ground texture: turf, leaf mould, ash, wet rock, ice. The land takes
  the deck back at its edge and in patches (`lost`); indoors the deck is the whole floor and the patches are what
  has come through it.
- **Outside** (`Future.ranges`, `Future.sky`): two ranges of hills and the planet and orbital arc of the high road,
  brought inside the duel camera's 120 m far plane; drawn by their own light (`highland_far`, `highland_planet`,
  `highland_skyline`), three draws.

### Region by region (`Future.LOOKS`)
| Region | What it is now | Land | Light in the seams | Deck |
|---|---|---|---|---|
| Fallen Courtyard | the landing court of a hill fortress: blast door between leaning bulkheads, spires, the kneeling guardian, an engine in the grass, beacons | turf, one dead tree (not on Performance) | pale cyan, amber beacons | 8.4 m, grey |
| Blackwood | the forest has had it a long time: colossal trunks, a machine shrine still giving off its sick light, a guardian among the trees | leaf mould, trees | sickly yellow-green | 6.6 m, mostly lost |
| Cathedral of Ash | an archive hall that burned: leaning ribs with ember columns, half the roof gone, the core in a ring let into the end wall | ash through the deck | ember orange | whole floor |
| Cathedral steps | the deck climbs in treads to a blast door in a bulkhead front | ash | ember orange | whole floor |
| Sunken Crypt | a stasis vault, flooded: columns with a band of corpse-light, pods along the walls, cradles open on the floor | wet rock through the deck | teal | whole floor, wet |
| Frozen Citadel | a hall of monoliths open to the snow, the seat iced into its machine, a guardian under a drift | ice, drifts, crystals | cold cyan | 9 m, snowed |
| Hollow Throne | the last hall: whole ribs, dull gold light, the machine's ring on end behind the seat | none | dull gold | whole floor, dark |

Material rule added to the table above: **far-future scenery** (class of the kit): roughness 0.55 - 1.0, metallic
<= 0.45 on props, 0.12 (ceramic) or 0.5 (alloy) on built surfaces; emission only in seams, beacons and channels.

### The opening's two interiors
`env_fu_throne.glb` is the command hall's throne (node `Throne`; `Arena.THRONE_TALL`, `THRONE_SINK`, `THRONE_OFF`: 6 m
tall with its own dais sunk under the floor, so the seat is 0.9 m up and where the built seat was) and
`env_fu_cradle.glb` is the Engine room's cradle (node `Cradle`; `Arena.CRADLE_AT`, `CRADLE_TALL`, `CRADLE_YAW`).
Both fall back to the earlier boxes under `--oldworld` or without the model.

## The walking corridor, pace and landmarks (traversal pass, 2026-11-27)

**Corridor** (`src/world/corridor.gd`). Before a road screen's place is built (`Backdrop.build`, using `Explore.road_lanes`), the
lanes the knight will walk are registered: from 5.5 m behind the knight to each way's marker, and, at the first stop, the
line they walked in on (2 m either side). `Corridor.HALF` is 1.5 m. `Future.prop` and the code-built beacon, mast,
monolith, column and trunk ask `Corridor.clear`: a piece inside a lane is pushed sideways to the lane's edge plus its own
radius and a hand's breadth; one that would have to move more than 4.5 m is left out. What moved is logged in
`Corridor.moves` (`Corridor.report()`). The high road's hand-placed pieces were already 2.3 m or more from its middle line
(markers 2.6 to 3.0, conduit 2.3, gantry and signal masts 3.4 to 3.8); the new kerbs sit at 1.52 m and are 15 cm high.
`--oldworld` and duels are untouched (no lanes are set outside a road screen).

**Pace.** `FighterRig.ROAD_SPEED` = 1.12 m/s (measured before: 1.35 to 1.38 m/s in the Approach, the Generation I road and
`CineScene.walk`, and 3.7 m/s average, 5.8 peak, in the stop-to-marker walk); the walk clip's own pace on the skeleton is
0.96 m/s, so it plays at 1.16 times (104 steps a minute) where it was played at 1.6 times (about 135). `STRIDE_FIT` is 1.0:
the clip's own stride is the ground's. The body gathers way and settles as a damped mass (W 6.5, about 0.7 s each way), the
head leads into a bend (up to 0.5 rad ahead of the shoulders), a footfall gives the body 3 cm.

**Footfalls** are heard when a foot is put down, read from the walk clip's own foot height (`_feet_walk`), once per plant
and never two feet inside 0.12 s; none while standing. The surface comes from the ground (`Highland.surface_at`: stone on
the laid road, grass, snow in the third generation, water at the stream; `Backdrop.SURFACES` by region).

**Landmarks, the high road** (`src/world/highland_sights.gd`, `--nosights` leaves them out): the Colossus (the kit's
`fu_colossus` drawn 58 m tall, kneeling on the west moor, no shadow), the Tether (a broken orbital tower standing in the sea
off the cliff, 640 m, through both cloud decks, its torn ribs and hanging cable lit like the road's markers), the Falls (a
stream across the road under a footbridge, over the banded cliff in one fall to the sea, mist at its foot, ice in winter:
`highland_water.gdshader`), and a laid kerb along both sides of the road (whole in the first generation, broken after).
**The Fallen Courtyard** gets, behind its walls, a ring of the makers' ceramic on the horizon and a tower, the broken
tether, in the north-east (`Future._court_sights`).
`src/dev/sights_view.tscn` shoots each landmark from a free camera.

## The continuous Courtyard (Stage 3A, 2026-11-28; `src/world/court_route.gd`)
One place from the hillside door to the inner ward, same rule as above: natural land, far-future building, old.
- **Land**: a height field per section (2 m cells) and a coarse far field to the west (12 m), drawn with
  `court_ground.gdshader`: turf (`floor_blackwood` grain, two drifting tones) on gentle slopes, earth, then rock
  (`floor_roost`, mapped from three sides) on the cliff and the ravine walls; dark and wet near the sea. Faceted rocks
  (`Highland._crag_mesh`) in one batch per section: the cliff's lip, sea stacks, outcrops, the breach's heaped stone,
  broken stone on the paving. Grass tufts (`grass_sway`) on the turf and in the joints of the yards (never on a way).
- **Water**: the falls off the west hill into the ravine, the stream along its floor and over the sea cliff
  (`highland_water`), the sea (`highland_sea`, a flat depth so no shoreline band).
- **Built**: the kit's bulkheads for the walls (leaning away from each yard's own centre: `Future.bulkhead(..., centre)`),
  spires for the barbican's towers and the keep, the paving and treads as slabs of the kit's ceramic and alloy
  (`Future.built`, retinted), the guardhouse, winch-house, murder hole and chapel alcove as plain built rooms with one warm
  lamp each; the keep's face has setback bands, buttresses and slit windows (a few still lit).
- **Props**: `fu_husk`, `fu_wreck`, `fu_pylon`, `fu_wall`, `fu_engine`, `fu_colossus` (7.6 m in the ward, 46 m on the
  west ridge as a landmark), `fu_tower`, `road_dead_tree`, `statue_head` (the Witness's monument), `rubble`, `banner`.
- **Air** (`CourtRoute.AIR`, eased as the knight crosses sections): hill fog 0.0024 (the sea and the mountains read),
  yards 0.0045-0.005, the winch yard and passage 0.007 and dimmer, the ward 0.006 with a warm haze and embers.
- **Far**: the mountains (`Future.ranges` scaled ×7 round the route), the planet and the orbital arc (×6), the broken
  tether in the sea, the keep and two spires: built once, always drawn, no shadows.

**Cost** (software renderer, 1280×720 window, `--screen=routewalk --routecost`, logs in `marketing/stage3a/`; nothing has run on
a phone). At the seven stops: 193/376k/172 MB (Breach), 184/310k/173 (yard), 138/224k/173 (barbican), 159-161/243-249k/168-181
(winch yard), 128/279k/169 (inner gate), 121/199k/169 (chapel), 76/182k/170-174 (ward) as draws/primitives/video memory.
Walking (142 samples every 2 s): 49-185 draws (mean 115), 75k-436k primitives (mean 245k), 147-181 MB. In a whole slice run (duels
and the opening's scenes cached) the road read 220-242 MB. The slice's courtyard duel budget was 400-550k primitives and about
150 MB: primitives are under it everywhere; video memory is 0-30 MB over it on the road alone and about 90 MB over it late in a full
run (the far layer, five sections' textures, and whatever the earlier scenes left cached).

## The Courtyard's environment detail (Stage 3C, 2026-11-28; `src/world/court_dress.gd`)
Owner direction: places that feel AAA (attention to detail, atmosphere, storytelling; Dark Souls, Elden Ring and
Destiny 1 as the bar; nothing copied). For the continuous Courtyard only, the rule above changes to: **a medieval
fortress on the surface, the far future kept underneath it and quiet** (the makers' metal where masonry broke, the
kit's props with their seams nearly out, the ring on the keep, the broken tether at sea). The duel arenas, the high
road and the other regions are untouched (the court mode only switches on under a `CourtRoute`).
Judged on software-rendered captures only (`marketing/stage3c/`); nothing has been seen on a device.

**How it hooks in.** No change to `court_route.gd`. `Future.Kit` notices that its host is a `CourtRoute` section
(`SectionN`) or its far layer (`Far`) and runs in *court mode*: `bulkhead`, `spire`, `beacon`, `mast`, `door` and
`console` build masonry instead (`Future._court_wall/_court_tower/_court_brazier/_court_post/_court_gate/_court_table`),
`commit` swaps the materials, joins the kit's wood/iron/dark tools into one mesh and calls `CourtDress.dress(kit)`,
which dresses that section (in the background, inside the route's per-frame build budget) or the keep's face.
`CourtDress.build(route, i, host)` is the same entry if Stage 3B ever wants to call it by hand.

**Materials** (no new textures: the patterns are worked out in the shaders; the grain is the rock texture the route
already loads):
- `court_stone.gdshader`: coursed masonry laid in each face's own plane (courses of their own height, blocks of their
  own length, tone and offset, bevelled and chipped arrises, recessed joints, the odd stone fallen out), rock grain per
  block, broad stains and blackening that ignore the blocks, rain streaks, earth and damp and moss at a wall's foot
  (the route's ground height comes from a 512x1 strip, `CourtDress.lut()`: spine height, sea-cliff x, the way's x),
  moss on what faces up, darker and smoother toward the sea cliff. Its paving mode lays flagstones on faces turned up:
  stones gone to earth and moss, cracked stones, grass in joints, trodden-in dirt, damp hollows and standing water
  (kept rough: a mirror-smooth puddle reflected the white sky and read as snow), the walked way paler and smoother.
  Instances: stone, trim (string courses, plinths, caps), roof (slate), pave, tread, rubble.
- `court_prop.gdshader`: wood, iron (pitted, rusting), bone and rag in one material, told apart by vertex alpha.
- `court_cloth.gdshader` (banners: wind in the vertex, torn hem and holes by a *constant* alpha scissor, faded,
  a device of a ring over a bar or a chevron), `court_ivy.gdshader` (two offset grids of leaves, dense in the body,
  thinning at the sides, hanging strands, some leaves brown), `court_flame.gdshader` (additive crossed cards),
  `court_decal.gdshader` (soot, old blood, damp, wax, moss on the ground).
- `court_ground.gdshader` (the route's land) gained dry and lush turf, clover, trodden earth along the causeway, strata,
  water streaks and lichen on rock, moss on ledges; the route's crags use it too (`turf_bias`: moss only on their
  flattest tops) instead of flat dark stone. Trap found here: the shared noise texture is 256 px and tiles; sampled
  above about 0.3 per metre it repeats visibly (rows of identical "hooks" on slopes, a dotted look on walls). Keep its
  frequencies low or offset them per block.

**What is built** (per section; everything merged by material, small things in 40 m cells with visibility ranges):
- Walls: plinth, buttresses stepped and weathered on the enclosed side (left out where a way passes), pilasters on the
  outer face, string course, corbelled band, merlons with a few missing, arrow slits with sills; broken bays step down
  with the makers' rib and a dim seam showing. Towers: battered foot, two courses, slits, a machicolated gallery,
  crenels, slate cone and finial, or a ragged crown. Box walls (curtain, inner wall, gatehouse ruin, chapel wall)
  get crenels and corbels; arches of voussoirs over the barbican and inner gates and across the gate passage.
- Along every wall's foot and face: heaps of fallen masonry (big under broken bays), stains, weeds, ivy, barrels and
  crates, the dead sitting against the wall, bones, a chain from the wall-head, torch brackets.
- The hillside door: a portal cut in the rock (three receding orders, a lintel, a carved roundel, hewn blocks the hill
  grows over), the facility's plated and framed passage behind it in chamber.gd's make, a torn leaf in its mouth, ivy.
- The hill: waymarker stones, a dry-stone field wall, the dead of a fight on the causeway with spears, arrows and an
  overturned cart, two cairns; the bridge gets parapets and corbels; before the breach a failed siege (a ram under its
  broken roof, a ladder on the wall, scaffolding where they tried to mend it from outside).
- The yards: stores, carts, weapon racks, scaffolding, a barricade of stakes, the winch's chain to the gate, the well's
  frame and bucket, firewood, lifted paving, chips, soot under braziers.
- Chapel court: graves, candles and bones in the alcove, a toppled statue (the kit's `env_statue`).
- The ward: the kneeling colossus chained to rings in the floor, its paving broken round it, the weapons and shields of
  those who tried it heaped at its knees with candles; the dead along the walls; banners from the wall-walks; the keep's
  gate (three orders, oak leaves with straps) between two statues (`env_statue`) and two lit braziers (the only new
  lights: two omni lights in the route's own fire list). The keep's face: two rows of lancets (a few with a little warm
  light left), a rose over the gate, a gallery on corbels, four long banners, crenels on both blocks, ivy.
- Kept clear (`CourtDress.blocked`): every way (`CourtRoute.near_way` + 0.4-0.9 m), each stop's anchor (8.5 m), each
  encounter's duel middle (`ENCOUNTERS.meet`, 8 m), foe posts, patrol beats, entrance paths and barricades, every
  interaction's prop, stand and approach, the hillside door, the shortcut's postern, the Witness's monument, the lane.

**Dev flags**: `--nodress` (the route exactly as Stage 3A built it), `--dressbare` (masonry without dressing),
`--dresscam=x,y,z,yaw,pitch` (a still camera, for views the road camera never turns to), and with `--routecost` the
log prints each section's kit and dressing triangles and build time.

**Kept clear of Stage 3B** (added when its encounters landed): `blocked()` reads `CourtRoute.ENCOUNTERS` by name (posts,
patrol beats, `out` paths, meeting points with their 8 m duel ring) and also keeps out of the gate passage's barricade
(`RouteKit.barricade`, 5.4 m wide at (0, -165.4)) and the ground its pieces are thrown onto when it gives way, the
dormant guardian's seat behind it, and the stair-foot guard post (x 12.4..15.8, z -89..-93.8). The dressing builds no
barricade or colossus in the passage: those are Stage 3B's (`route_life.gd`, `route_kit.gd`). The yard's stake
barricade at the barbican is its own thing, and the kneeling colossus dressed in the ward is Stage 3A's prop at
(-13.5, -224), not the gate's guardian.

**Cost** (software renderer, 1280×720, `marketing/stage3c/tools/stops.sh before|after`, logs in `marketing/stage3c/before`
and `after`; `before` is `--nodress`, i.e. the route as Stage 3A built it but with Stage 3B's people standing in it).
Draws / primitives / video memory 2.5 s after arriving:

| stop | before | after | change |
|---|---|---|---|
| 1 Breach | 260 / 572k / 199 MB | 339 / 637k / 213 MB | +79 / +65k / +14 |
| 2 yard | 199 / 379k / 197 | 260 / 438k / 212 | +61 / +60k / +15 |
| 3 barbican | 148 / 264k / 194 | 200 / 303k / 204 | +52 / +39k / +10 |
| 4 winch yard | 193 / 328k / 182 | 245 / 379k / 190 | +52 / +51k / +9 |
| 5 inner gate | 178 / 310k / 184 | 224 / 355k / 187 | +46 / +45k / +3 |
| 6 chapel | 131 / 257k / 157 | 162 / 309k / 165 | +31 / +52k / +8 |
| 7 ward | 80 / 277k / 157 | 108 / 327k / 164 | +28 / +50k / +7 |

Walking (`marketing/stage3c/tools/walk.sh`, 1280x720, fixed 10 fps, a sample every 2 s of game time; the same 104
samples from the hillside door to stop 5, `walk_before.log` / `walk_after.log`): before 52-248 draws (mean 175),
99k-575k primitives (mean 343k), 192-208 MB; after 68-338 draws (mean 228), 133k-653k (mean 386k), 195-214 MB. So
about +53 draws, +43k primitives (+13%) and +3-6 MB on the walk; 3 samples over 550k before, 6 after, all at the breach
(see below). The after walk was measured before two late fixes (the box walls' crenels put back on their walls, an 80 m
draw distance on the keep gate's statues); neither adds triangles. Stops 6-7 were measured at the stops only.

The dressing itself is small (3.6k-17.6k triangles a section, 3.1k for the keep's face; the `DRESS` lines of a
`--routecost` log); the rest of the rise is most likely the court-mode masonry (towers of 12 sides, merlons, buttresses)
drawn again in the shadow passes, since walls, towers and crenels cast (not split out exactly).
**Stop 1 is over the 550k line before any dressing**: Stage 3A measured it at 357k; the five foes Stage 3B stands in
the place (~32k-triangle models, all casting shadows, all in the mesh dump at the breach) account for most of the rise to 572k. Mesh dump:
`--screen=routewalk --from=0 --meshes`. If the budget matters there, the cheapest win is the foes' shadows or a
distance cut on them, not the walls.

**Captures** (`marketing/stage3c/`): `before/` and `after/stopN_02.5.png`, `_11.0.png` (each stop on arrival and as the
way on is offered; `after_v1/` is the first after pass, which still had the box walls' crenels floating ~5 m above
their walls: `a.y` counted twice, fixed); clips at 960x540, 30 fps, two-pass to under 3 MB with a `_sheet.jpg`:
`clips/courtyard_walk_hill` (the first 75 s: from the hillside door down the causeway toward the outer wall), `clips/courtyard_walk_gate` (the
inner gate, the murder hole's room and back), `clips/courtyard_walk_ward` (the chapel court and the ward to the
Sentinel). Tools: `marketing/stage3c/tools/` (stops, walk cost, recording, encoding).

**What still looks cheap** (judged on those captures):
- The masonry is one shader pattern on boxes and prisms: at a distance the keep's face and the inner walls read as a
  regular brick wallpaper. No real geometry breaks the silhouette except merlons and buttresses; corners are hard.
- Stage 3A's far-future props (`fu_pylon` white slabs with cyan seams, `fu_wall` shards, the ward's colossus) are clean
  pale plastic next to weathered stone; they need the stone's dirt and age, or fewer of them on the surface.
- Ivy is leaf cards on two grids: up close a dotted pattern on a flat card, not a mass with depth.
- The breach's heaped stone and the outcrops (`Highland._crag_mesh`) are low faceted lumps with moss on top.
- Paving is better (worn, cracked, grass in joints, puddles) but the slabs are still one size on a straight grid, and
  the puddles read as dark patches rather than water under an overcast sky.
- Light is flat overcast; the two braziers and the rooms' lamps barely show in the software captures. No contact
  shadows or ambient occlusion pulls the props down onto the ground; small props look placed.
- The banners are flat cards; the keep's lancets are dark rectangles.
- The hillside door (`after/door_05.0.png`, a still camera from the causeway) reads as a masonry gatehouse set against
  the hill rather than a portal cut into rock: the hill round it is the coarse faceted height field, its carved roundel
  reads like a vent, and there is no rock overhang or rubble fan to seat it.
