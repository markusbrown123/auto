# The one fortress: assessment of every architectural asset, and how the Ring-Gate evolves

2026-11-30. Owner's direction: "Approve the consistent fortress design. Our existing environments should no longer
look like disconnected procedural castles. Use the four supplied reference images to establish one coherent
architectural identity, with grounded rocky fortress traversal, elegant monumental architecture, beautiful celestial
skies and subtle ancient technology. Realistic science fantasy at Infinity Blade's technological level, with
Destiny's scale and beauty. I want to see the same fortress evolve naturally across the three generations. Establish
which architectural assets need replacement and which can be improved. Do not spend additional money on architectural
assets until we review the options."

**This is a recommendation document. Nothing was bought, commissioned or changed in the game.** The only spend in
this pass was the approved concept round (`CONCEPTS_ROUND1.md`, `SPENDING_LOG.md` 2026-11-30); its fortress images
are #19 to #27 on `marketing/concepts_r1/index.html`.

**Read from:** the code that builds every place (`src/world/*.gd`, `src/ui/workshop.gd`, `src/ui/sanctuary.gd`), the
models in `assets/models/` and where code references them, the existing captures (`marketing/road_pass/`,
`marketing/pt03/`, `marketing/knight_v4/`, `marketing/generations_pass/`), `STORY_BIBLE.md` (the Ring-Gate),
`TIMELINE.md` section 8 (the fortress across the generations), `ART_DIRECTION_PLAN.md` sections 1, 3 and 5,
`GRAPHICS_AUDIT.md`, `UNREAL_MIGRATION.md`. No new in-game capture was made for this document (the silhouette renders
for the character rows were the only renders in this pass); where a capture is older than the newest code, that is said.

---

## 1. The four reference images

The owner's "four supplied reference images" are the four panels of `docs/art_reference/visual_direction_board.webp`
("The visual direction to maintain"). All four were found and used. `target_ruins.webp` (the detail level) was used as
a fifth, for the Courtyard's growth and ruin; `target_equipment_screen.jpg` is a UI reference and has no architecture.
The board was described in words only; no reference image was uploaded to a generator.

| Panel | Board caption | What the fortress takes from it | Where it lands in the Ring-Gate |
|---|---|---|---|
| 1, top left | Celestial scale | The sky as the largest thing in an exterior frame; the banded planet low over the horizon; haze layers; the small figure | The planet over the sea, the orbital ring arc, the ring of stones against the sky |
| 2, top right | Elegant architecture | Pale stone with fine vertical rhythm, stacked tiers, formal terraces; non-Earth vegetation in masses (crimson) | The citadel core inside the ring; the Gate Hall; crimson trees on its terraces and in the Lamphouse garden |
| 3, bottom left | Grounded traversal | A route visible before it is walked; building fronts cut into rock; colossal old metal beams across a gorge; ochre stone, rust, golden trees | The outer works stacked down the cliff; the bridges and beams over the ravine; the road's switchbacks |
| 4, bottom right | Realistic materials | Grey stone that follows the rock, towers where a mason would put them, wall walks, plain daylight, nothing glows | Every playable surface: the Courtyard, the barbican, the gate passage, the keep |

## 2. The architectural identity: five layers, one place

The Ring-Gate (`STORY_BIBLE.md`): a headland above the sea; a ring of forty standing stones a hundred metres high; the
Gate Hall and the citadel's spires inside; the Seal chamber and the Inheritance Engine under it; on the seaward side
the old outer fortress, ruined in the war, now the Fallen Courtyard; the Lamphouse cut into the cliff under the keep.
Read as five layers, from the ground up, each with its own material:

| Layer | What it is | Material and colour | Rule |
|---|---|---|---|
| **Rock** | The headland, cliffs, the ravine with its falls, scree | Grey-brown rock with lichen; turf, heather, dry grass | The fortress follows the rock; nothing sits on a flat plinth |
| **Outer works** (the Courtyard, barbican, gate, keep, waystation, Lamphouse) | Military, older, ruined since S.0 | Weathered grey-gold limestone `#C9B79A` to `#A8957A` in sun, `#5E6470` in shade; iron; oak | Battered (sloped) wall bases, rounded bastions, broken wall tops; **no ruled crenellations against the sky** (concepts A and C fall back to a story-book castle here: avoid) |
| **The Ring** | Forty monoliths on a common wall; the one impossible thing | Dressed pale stone with thin inlaid bronze seams; coin-sized lenses at the foot | The single piece of ancient technology on the skyline; it is stone, not ceramic; its seam lights only in Generation III |
| **The citadel core** (Gate Hall, the spires) | Ceremonial, preserved, "sacred" | Honed white stone `#E4E2D6` with a faint jade cast `#CFE0D2`, staining in the joints; pale gold; ink-blue hangings | Fine vertical rhythm and tiers; seen mostly at distance; crimson-leaved trees on its terraces |
| **Sky** | The planet, the orbital ring, cloud | As `ART_DIRECTION_PLAN.md` 1.3 and 3.7 | The planet keeps its bearing per place; the ring arc is whole in I, broken in II, seam-lit in III |

Technology at Infinity Blade's level, in this fortress: bronze-framed ports in the masonry, a mechanism behind the
gate, the winch's bronze counterweight housing, coin-sized lenses on the ring's wall and along the wall walk, the
Engine and the Lamphouse's heat line underground. **No light strips, no ceramic bulkheads, no cyan.** One emissive
event per generation at most (the watch fires in I; nothing in II; the ring's seam in III).

**One contradiction for the owner.** The story bible says "a ring of forty standing stones". The game builds **one
engineered ring of pale ceramic**, a single hoop over the hill (`highland.gd` header; `marketing/road_pass/
sheet_vistas.jpg`). The concepts follow the bible. Recommended: the standing stones, because a hoop reads as a
science-fiction portal (spaceship language), while forty monoliths read as ancient, monumental and grounded, and
"the eastern arc dropped across the landward approach" (S.279) is then a row of fallen monoliths, which is a far
stronger image of the lockdown than a broken hoop. Either way it is layout data in `highland.gd`, not a purchase.

**Which concept.** Of the three designs (#19 to #27), my recommendation is **B's outer works and traversal** (the cliff
city, the bronze beams, the stacked levels: panels 3 and 4) with **A's legible ring** and **C's citadel tiers and
crimson trees** used sparingly. All three held the same fortress from Generation I to II; A drifted in Generation III
(it lost stones it still had in II, and the crop changed). B's planet copies Jupiter's great storm spot; the game's
planet should not.

## 3. Every architectural asset and environment in use today

Verdicts: **keep** (as is) / **improve in place** (materials, dressing, light, layout data on the existing build) /
**re-skin** (same layout and code, different surface language) / **replace** (new geometry or a new asset).
Effort: S = under a day, M = one to three days, L = a week or more (one developer with the existing tools).
Money: "none" means code, layout data and free CC0 materials only.

### 3.1 Generation I approach: the high road (`src/world/highland.gd`, `highland_sights.gd`, `highland_*.gdshader`)

| Part | Today | Verdict | Why | Effort | Money |
|---|---|---|---|---|---|
| Land, road, switchbacks, sea cliff, falls, far ranges | Height field, road mask, turf and rock shaders; grass and heather cards | **Improve in place** | The composition is right and already changes per generation (`SEASONS`); greens are too saturated, rock is soft | M | none (CC0 rock and ground from Poly Haven / ambientCG) |
| Generation system (`Highland.generation`: light, turf, weather, `whole`, kept/ruin/woken sets, fires, banners) | Built and working | **Keep** | It is exactly the mechanism the evolving fortress needs; the changes in section 4 are new entries in it | none | none |
| The Ring-Gate (the ceramic hoop, `HLRingArc` / `HLRingFallen` / `HLSeamArc`) | One hoop of pale ceramic | **Replace** (geometry, in code) | Story says forty standing stones; the hoop reads as a portal | M | none: monoliths are simple masses with a stone shader and a bronze seam inlay |
| The citadel spires behind | Silver needles | **Re-skin** | Same placement; pale honed stone with tiers instead of metal | M | none |
| The door court (the gate into the hill, `env_road_gate_future` plus bulkhead walls, lit seams) | Ceramic bulkheads, amber/cyan seams (`sheet_vistas.jpg`, bottom row) | **Replace the dressing, keep the layout** | Most spaceship-like place in Chapter I | M | none if built from the outer-works stone kit; optional one Tripo prop for the door leaves ($0.30) after review |
| The Colossus, the Tether (`highland_sights.gd`, `fu_colossus` drawn big) | Kit props, far away | **Improve in place** (Colossus re-tinted to stone and bronze); Tether keep | Distance hides the kit's seams; at this size only colour and the lit lines matter | S | none |
| Kerbs, milestones | Laid kerb lines | **Keep**; add milestone posts with a coin lens instead of any lit road guide | | S | none |
| Sky: planet, ring arc, aurora, clouds | Shader cards | **Improve in place** | Cloud shape and lit edge; bearing fixed per place | S | none (CC0 HDRI for cloud reference optional) |

### 3.2 Generation I audience hall (Arena theme `command`, `Arena._layout_command`)

| Today | Verdict | Why | Effort | Money |
|---|---|---|---|---|
| Dark block-pattern wall, light columns, cyan floor and wall strips (`marketing/pt03/material/f_throne_rows_old-A-C.jpg`) | **Replace the dressing, keep the layout** | It is the Gate Hall in the citadel core: pale stone, clerestory daylight, an opening to the sky behind the seat, ink-blue hangings, inlaid unlit metal lines in the floor. None of the present surface language survives | M | none (built in code from the citadel material; CC0 marble/limestone) |

Note: the art plan treated this hall as the Hollow Throne in Generation III. The story bible puts the Hollow Throne in
the capital far to the north, so they are two halls; they should share the citadel language, not the room.

### 3.3 The Inheritance Engine chamber (`src/world/chamber.gd`, `env_fu_cradle`, `env_fu_pod`, `env_fu_engine`, `env_fu_core`)

| Part | Verdict | Why | Effort | Money |
|---|---|---|---|---|
| Room layout: twelve bays, ribs, oculus, cradle, sword holder, Rook's housing, Lyra's grille | **Keep** | The owner's process already converged here; no light strips | none | none |
| Gunmetal ribs and panels | **Re-skin** to stone ribs and vault with bronze fittings | It is under the Ring-Gate; the ribs should be the ring's stone | S to M | none |
| Cradle and pod shells (generated props) | **Improve in place** (material: bronze frame, worn enamel instead of smooth white), **replace later** if the shells still read as plastic in the Unreal comparison | | S now | none now; $0.30 per prop later, only after review |
| The father's traces (helm on the console, blood on the step) | **Add** from existing parts | Storytelling | S | none |

### 3.4 The Fallen Courtyard, its gate and barbican (`court_route.gd`, `court_dress.gd`, `court_stone.gdshader`, `route_kit.gd`, `route_life.gd`)

| Part | Today | Verdict | Why | Effort | Money |
|---|---|---|---|---|---|
| Route and layout (causeway, ravine bridge, breach, rubble yard, barbican, winch yard, gate passage, chapel court, inner ward; streamed sections) | Strong; the hillside view is the best composition in the build | **Keep** | It is the outer works of the one fortress already; only its surface and skyline are wrong | none | none |
| Masonry (Future.Kit court mode: coursed stone, plinths, string courses, merlons, round towers with slate cones) | Flat planes with a drawn block pattern, cold grey, ruled crenellations (`marketing/pt03/material/f_road_rows_old-A-C.jpg`) | **Improve in place** | Warm the stone; real blocks at corners and edges; broken, stepped wall tops; battered bases; fewer and broken merlons; slate cones only where a roof survives | M to L | none (CC0 stone wall, moss, ground) |
| Skyline from the Courtyard | The keep and towers; the planet | **Improve in place**: add the ring of stones and the citadel above the keep, as in the concepts | It is what makes the Courtyard part of the Ring-Gate rather than a separate castle | S | none |
| Gate, portcullis, winch, barricade (`route_kit.gd`) | Built from the kit's ceramic, alloy and lit seam | **Re-skin** to iron, oak and one bronze counterweight housing | The mechanisms are good; the materials are spaceship | S | none |
| Kneeling Gate Colossus (`env_fu_colossus`) | Kit prop, ceramic with lit lines | **Re-skin** (stone body, bronze joints, dark lenses); replace later only if it fails at close range | The one large machine of the Courtyard; it may keep a little technology | S | none now |
| Dressing: rubble, statue head, banners, braziers, carts, the dead (`env_rubble`, `env_statue_head`, `env_banner`, primitives) | Dense, placed by place | **Keep** the placement; **replace** red heraldic banners and tripod braziers with the fortress's own fittings (bronze lamp brackets, ink-blue rags) | | S | none |
| Growth: ivy, grass, saplings (`court_ivy.gdshader`, grass cards) | Flat cards | **Improve in place**; scanned CC0 plants where the licence allows | The ruins target | M | none |
| The green slope behind the inner ward | Smooth turf | **Replace** with rock and scree | Procedural-looking terrain | S | none |
| The waystation under the keep | Does not exist | **New**, built from the outer-works stone kit plus benches, desk, name-plate wall (texture), luggage, carriage cradle | Concepts #17 and #18 | M | none from existing props and primitives; optional four or five Tripo props ($1.20 to $1.50) only after review |

### 3.5 The duel arenas (`src/world/future.gd`; eleven `env_fu_*` props; `DUEL_LOOKS` courtyard, blackwood, cathedral, cathedral_steps, crypt, citadel, throne)

| Part | Today | Verdict | Why | Effort | Money |
|---|---|---|---|---|---|
| Courtyard duel arena (the Sentinel; the Kept in Generation III) | White ceramic bulkheads, a plated deck, cyan seams (`marketing/knight_v4/courtyard_duel_06.0.jpg`) | **Replace**: fight in the inner ward the player walked into (the route already places foes where they are met: `route_life.gd`), or build the arena from the Courtyard's stone kit | The single largest break in the "one fortress": the player walks a stone castle and fights in a spaceship | M | none |
| Deck, ring, bulkheads, spires, monoliths, masts (built in code, `future_built.gdshader`) | Shared by all seven looks | **Re-skin** per region as each region enters production; the arena size, ring and hooks stay | Same code, the region's own stone | S to M per region | none |
| `env_fu_*` props (pylon, tower, wall, colossus, engine, wreck, core, husk, throne, cradle, pod) | Ceramic with painted light lines | **Keep the meshes where silhouettes work, re-skin their material** (`future_prop.gdshader` can turn the painted lines off); **replace** `fu_wall`, `fu_tower`, `fu_pylon` in Ring-Gate scenes with stone kit pieces | | S | none |

### 3.6 The sanctuary and Orren's workshop (`Arena` theme `sanctuary` / `_layout_chapel`; `src/ui/sanctuary.gd`; `src/ui/workshop.gd`)

| Part | Today | Verdict | Why | Effort | Money |
|---|---|---|---|---|---|
| Sanctuary (a small dark round chapel) | Generic, dark | **Replace the dressing** with the Lamphouse: the cliff cloister, garden, crimson tree, basin, Lyra's grille, sea stair (#28) | Canon now places the sanctuary in the Lamphouse under the Courtyard's keep, so it is part of the fortress | M | none; one generated crimson tree is a candidate later ($0.30) |
| Workshop (`workshop.gd`: forge, racks, armour on stands, Orren's anvil, the old-tech bench; primitives and existing models) | Warm, right spirit, generic medieval, no working machinery | **Improve in place**: vault in the cliff, the lamp niche, the heat line in bronze, a belt-driven lathe from a waterwheel shaft, cores on cloth (#29, #30). Keep it low and dark behind the knight, as now | It is the screen players see most | M | none (primitives and existing gear models) |

### 3.7 Generations II and III of the same places

| Place | Today | Verdict |
|---|---|---|
| High road, Gen II and III | `SEASONS` 2 and 3 already: autumn dusk, arc fallen, banners down; winter, snow, seam lit (`sheet_vistas.jpg`) | **Keep the system**; the visual changes follow 3.1 |
| Courtyard, Gen III (the Kept) | The courtyard duel look in bright ceramic (`marketing/generations_pass/kept_turn_28.0.png`) | **Replace** with the snowbound inner ward; "new plate on the soldiers" is a dressing change |
| Engine chamber, Gen II and III | Same room; decay and the cradle mended are dressing | **Keep**, add per-generation dressing |

### 3.8 Later regions, in brief

All later regions use the `future.gd` arena looks today; the generated region kits (42 props: `env_ca_*`, `env_cr_*`,
`env_ro_*`, `env_ci_*`, `env_de_*`, `env_th_*`, and the 12 `env_bw_*`) are referenced only by the old layouts behind the
`--oldworld` dev flag, except two `env_de_conduit` placements in the final hall (`src/cine/final_hall.gd`) and
`env_bw_giant_tree` in the future kit's Blackwood look. They are
first-generation Tripo props at 42 to 65 px/m when scaled to building size.

| Region | Verdict | Money |
|---|---|---|
| Blackwood | **Re-skin** the arena from a forest-and-transit-line kit when it enters production; keep `env_bw_*` trees and rocks where they hold up | none now |
| Cathedral of Ash, Sunken Crypt, Frozen Citadel | **Re-skin** to the citadel-core language (white stone, the elegant panel); region kits kept on disk, unused | none now |
| Wyrm's Roost | **Re-skin** to the canyon language (panel 3) | none now |
| Hollow Deep | The deliberate exception (no sky); keep the abyss | none now |
| Hollow Throne (the capital) | **Replace the dressing** with the citadel language at its grandest; shares materials with the Gen I hall, not the room | none now |

Do not re-buy any region kit now. Each region gets a concept pair (round 3, `ART_DIRECTION_PLAN.md` section 6) when it
enters production.

### 3.9 Bought props no longer used

`env_wall`, `env_gate`, `env_tower`, `env_pillar`, `env_tree`, `env_brazier`, `env_obelisk`, `env_peak`, `env_chest`
(the first Courtyard set, $0.30 each, 2026-11-26) and `env_road_gatehouse` are referenced only by the old layouts.
Ironically the stone wall, gate and tower are closer to the new direction than the ceramic kit that replaced them.
**Keep them**; test them as distant fillers in the Ring-Gate's outer works before anything new is bought. Their
textures are low-resolution, so they will not hold up close.

## 4. How the one fortress evolves across Generations I, II and III

Years and states are `TIMELINE.md` section 8. Gaps: **22 years** from Generation I (S.278) to II (S.300), **25 years**
from II to III (S.325). The fortress was already old: the outer works have been a ruin since S.0, so the change
between generations is mostly to the Ring and the Gate Hall (abandoned in S.279) and to growth and weather.

| | Generation I, S.278, summer dawn | Generation II, S.300, autumn dusk (22 years) | Generation III, S.325, late winter (25 years) |
|---|---|---|---|
| The Ring | Whole; forty stones; seam dark | The eastern (landward) arc deliberately dropped across the approach in S.279: fallen monoliths lying on the slope, burying the Engine's door | Unchanged, snow on the fallen stones; **the seam round the feet of the standing stones alight** (pale teal-white: the failing Crown has woken everything) |
| Gate Hall and citadel | The Monarch's autumn court: fires, banners, a living guard | Abandoned; banners gone, fires dead; glass dull | Snow on the terraces; dark (the ring's seam is the one emissive event) |
| Road | Worn clear, kerbs whole, carts | Grown over; kerbs broken; one track | Deep snow, one line of footprints |
| Outer works (the Courtyard) | Ruin since S.0, but kept tidy at the road; the waystation working; guardians woken (S.275) | More overgrown; saplings, ivy on north faces; guardians on their rounds; the Sentinel at the inner ward | Snow; the Kept at the inner ward; **new plate on the soldiers** ("He has been replacing what your house broke") |
| Engine chamber | Sealed; red alarm after the lockdown | Dust, decay; the cradle mended; Taren's blade in the block | The cradle used twice; the blade frosted |
| Lamphouse | The Calders' secret workshop (not seen in Gen I) | Tidy and full; Orren at 40 | Fuller tree, a second stool nobody uses, half the tools hung up; Orren at 64 |
| Sky | Planet low and pale; ring arc whole; serene | Planet bright in a dusky sky; one segment of the orbital ring missing; falling trails | Cold; the orbital ring lit along its seam |
| Vegetation | Green-gold turf, heather, amber trees in leaf | Dry gold and rust; amber trees bare, leaves on the ground | Frost, snow, bare trees |

### Layout data versus new assets

| Change | Layout data / code (free) | New asset |
|---|---|---|
| Ring whole / arc fallen / seam lit | Already three node sets in `highland.gd` (`HLRingArc`, `HLRingFallen`, `HLSeamArc`) toggled by `SEASONS[g].whole` and `seam`; the monolith geometry replaces the hoop inside the same sets | none |
| Fires, banners, guards | `st.kept` / `st.ruin` / `st.woken` sets, `a.fires` | none |
| Light, sky, weather, turf colour, snow | `SEASONS` and `SKY` tables | none |
| Road wear, kerbs broken, footprints | Road mask and `wear`; a footprint decal strip for Gen III | none |
| Courtyard growth per generation | `court_dress.gd` placement with a generation key (same pattern as `highland.gd`) | none |
| Snow in the Courtyard (Gen III) | Shader parameter (the highland already has `snow`) and the Courtyard's ground and stone shaders | none |
| New plate on the soldiers (Gen III) | Modular armour parts on `route_life.gd`'s foes | none (existing parts) |
| Standing stones, citadel tiers, the outer works' broken skyline | Built in code from simple masses and the stone shader | none |
| A door for the Engine in the hill; a crimson tree; waystation props; a better Colossus | could be primitives | **Optional**, after the owner's review: Tripo statics at $0.30 each, about $2 to $3 in all |
| Stone, rock, moss, ground, bark materials | | **Free**: CC0 from Poly Haven and ambientCG (see 5) |
| A commissioned modular stone kit | | **Not recommended now**: about $1,500 to $4,000 freelance, or $30 to $200 marketplace; only if the free route fails in the Unreal comparison |

## 5. Free sources (recommended, not downloaded)

- **Poly Haven** (polyhaven.com): textures, HDRIs and models under **CC0** (public domain dedication; commercial use,
  no attribution required). Useful: rock and cliff faces, castle and limestone walls, mossy ground, forest floor,
  bark, sky HDRIs for cloud reference and reflection.
- **ambientCG** (ambientcg.com): PBR materials under **CC0**. Useful: rock, paving stones, bricks and blocks, ground,
  moss, rust and bronze patinas.
- Check the licence on each asset's own page at download time and record it in `docs/licenses/` (the art plan's rule).
  Fab/Quixel scans are not assumed free. Keep the phone budget: no texture streaming in Godot, so limit the number of
  2048 sets per place (`ART_DIRECTION_PLAN.md` 7.1).

## 6. Summary

- **One identity:** rock, limestone outer works, the ring of forty stones, the white citadel core, the celestial sky.
  Technology only inlaid in stone and bronze; one emissive event per generation.
- **Keep** the layouts and systems: the high road and its generation tables, the Courtyard route, the Engine chamber's
  room, the arena code. **Improve in place** the Courtyard's masonry, skyline and growth, the sky, the workshop.
  **Re-skin** the citadel spires, the chamber ribs, the winch and gate mechanisms, the arena kit per region.
  **Replace** the ceramic hoop (with standing stones), the door court's bulkheads, the Gen I hall's dressing, the
  Courtyard duel arena (fight in the inner ward), the sanctuary's dressing (the Lamphouse), the slope behind the ward.
  **New**: the waystation.
- **Money:** none is needed for any of the above. Optional later: about $2 to $3 of Tripo statics (door, crimson tree,
  waystation props), only after the owner reviews the options. No kit purchase or commission is recommended now.
- **Decisions for the owner:** (1) standing stones (concepts, story bible) or the single ring the game has now;
  (2) which fortress design (recommended: B's outer works with A's ring and C's citadel); (3) whether the Courtyard
  duels move into the walked space (recommended) or keep a separate arena dressed in stone.
