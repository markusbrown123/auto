# Phone Test 03: the continuous castle, the Witness on the road, entrances, detail (2026-11-29)

Scope: the Fallen Courtyard from the chamber's outer door to the Ashen Sentinel and back. Files: `src/ui/explore.gd`,
`src/world/court_route.gd`, `route_life.gd`, `route_kit.gd`, `future.gd`, `court_*.gdshader`,
`src/chars/witness_drone.gd`. Judged on software-rendered captures only (lavapipe, 1280x720 stills, 960x540 clips at a
fixed 30 fps); nothing here has run on a phone. Captures and logs: `marketing/pt03/castle/`; tools in
`marketing/pt03/castle/tools/` (`stops.sh` stills and cost per stop, `record.sh` / `clips.sh` recordings with the
Witness's trace, `witness_trace.py` reads a trace, `stills.sh` fixed dev-camera views).

## What changed

### The Witness on the road (`witness_drone.gd`, `explore.gd`)
- **Walls.** Where it wants to be is looked at from the knight's head about seven times a second
  (`WitnessDrone._clear_walls`, the same drawn-surface ray test the road camera uses, `CamFollow._first_hit`); if
  something solid stands between, it comes in to this side of it. Free only (roaming or in a duel); at the shoulder it
  is beside the knight by design.
- **Words on screen.** It is kept above the subtitle's name and words wherever they are (`_subtitle_rect`): a
  remark on the road is lifted 236 px up the screen (`Explore.ASIDE_LIFT`) and the old fixed bottom margin let the
  instrument sit right on the speaker's name at the barbican (`stage3c/after/stop2_02.5.png`).
- **Who it turns to.** While the knight or the Witness speaks it turns to the knight in a duel too (before, a duel's
  foe took its attention even when the knight was the one talking); a foe's own words still turn it to the foe.
- **Over the first body.** While the camera holds on the first fallen foe (`Explore._over_body`) it goes over to the
  plate and works its light over it (`_witness_inspect`).
- **Seen on the causeway.** Free on the road with nothing to fight, its halo never shows thinner than `ROAD_HALO`
  (glow 1.1; idle was 0.5-0.8 mixed in at 0.8 of that): five or six metres ahead of the road camera against the pale
  overcast it all but vanished (`road/before_walk_out_long_100s.png`, a faint smudge right of the knight's head; after:
  `road/causeway_20.0/35.0/50.0.png`, an amber orb leading the knight). Cinematic actors and duels are untouched.
- **Halo in close shots.** `HALO_MAX_M := 0.15` caps the ball's halo quad (was the manifest's 0.3 m); at a distance
  `HALO_MIN_PX` still sets its width on screen, so only shots nearer than about 2.7 m change.
- Dev: `HR_WITNESS_TRACE=<file>` appends every drone's state ten times a second of game time (frame, which drone,
  state, mood, shown, positions, camera, screen point, wall between it and the knight's head, who speaks);
  `marketing/pt03/castle/tools/witness_trace.py` reports hidden/off-screen/far/behind-a-wall spans, pops and the
  hand-overs between the road's drone and each duel's.

### Entrances (`route_life.gd`, `court_route.gd` ENCOUNTERS)
- **The Sentinel keeps a vigil** (`ENCOUNTERS[6].vigil`): on his knees before the keep (`CineSeat`, kneeling, head
  bowed), his greatsword planted point-down in front of him, the light in his helm breathing low. Met, the light comes
  up first, then his head, he takes the sword out of the stone and gets up off his knees under its weight, stands to his
  full height and roars (camera jolt) before he comes down from his post; the meeting camera comes down to the knight's
  shoulder and back for anyone bigger than a man (`Explore._meet_cam_tick`).
- **The stair-foot guard sits** on the post's bench in its doorway (`ENCOUNTERS[1].seated`, a plank on trestles) and
  gets up off it before he comes out (`RouteLife._rise`, the colossus's own get-up now shared).
- **The barricade has its fire**: the last defender kept a brazier burning behind it (`RouteKit.barricade`; one
  unshadowed flickering light), which is what shows the Breaker in the passage's gloom; it stays when the barricade goes.
- Held poses settle wherever the figure is: every foe gets twelve frames of its own after it is stood (a seated or
  kneeling figure frozen from its first frame stood bolt upright until the knight came within 62 m).

### Cost (`route_life.gd`, `court_route.gd`)
- A foe on the road is drawn only while it is in the picture (a 2.5 m margin round the frustum), casts a shadow only
  within 20 m of the lens (times its scale), and the far foes are not read or stood until the knight is within 105 m
  (the Sentinel is 144 m from the breach). Bodies left lying get the same shadow and frustum rule. `--nolod` measures
  the road without any of it.
- The road's sun shadow ends at 30 m (was 40); the two low rubble heaps at the breach cast no shadow (9.6k triangles
  each drawn again for a shadow a hand high).
- The barbican's foe now stands under the banner he keeps (`ENCOUNTERS[2].post` (-4.5, -123.6), was 2 m off by the
  weapon rack); the gate's guardian and anyone else within 60 m of where the road opens is stood behind the opening
  (was 50 m: from the barbican the guardian sat 51 m off and was seen between the portcullis's bars, which fix_pass
  reported as "stood in view" on a run whose pool put him there).

### Fixed on the way (`witness_drone.gd`)
- **The Witness was under the floor in every duel fought on the road.** Its station at the far edge of the ring was
  worked out from height 0 (`_duel_station`: `mid.y = 0.0`, written for duels at the world's origin); on the road the
  ground is 3-8 m up, so it hung inside the paving for the whole fight (Sentinel capture before the fix: 442 of 457
  samples below the knight's knees, 60% of the fight off the picture). Now from the fighters' own ground: 0 samples
  below the knees, 1.2% off the picture.
- **Seated figures stood.** The library's `sit_idle` clip bends the trunk but does not sit the figure: the colossus and
  the stair-foot guard stood upright beside their own seats in the captures (`v1_enc1_seated`). Both now sit on
  `CineSeat` (the Prologue's and the Aftermath's) and rise by easing it out (`RouteLife._rise`).

### The place (`explore.gd`, `court_route.gd`, `future.gd`, `court_*.gdshader`)
- **Way markers** on the road lie on the stones (they sat at the anchor's height, floating or sunk on a slope) in the
  Witness's amber, quieter, with a smaller light.
- **Puddles** are a mirror of the sky (roughness 0.05, specular 0.62) instead of a dark stain.
- **Masonry at a distance**: from about 25 m the block tones and joints give way to the wall's broad weathering
  (`court_stone.gdshader`, `fd`), so the keep's face and the inner walls stop reading as brick wallpaper.
- **Paving**: flagstones are not one size: about a third are laid as two narrow or two short stones.
- **Ivy**: three layers of leaves of their own sizes and places, the lower ones in the upper ones' shade, and under
  thick growth the dark of stems and leaves behind instead of the wall (it read as dots on a card). Its normal map was
  normalized before being handed to Godot (tilted every leaf); now passed as a texture value.
- **Banners** have folds hanging from the pole, deeper toward the hem, drifting with the wind (shade and normal).
- **Braziers**: the fires' lights are 1.9 times stronger and reach 2 m further (`CourtRoute.FIRE_K`).
- **The makers' props under the fortress** (`fu_*` in court mode) take the stone's tone, no sheen (rough at least 0.8,
  metal at most 0.2).

## Measured (software renderer, 1280x720, 2.5 s after arriving; nothing has run on a phone)
Before = Stage 3C's `after` logs (`marketing/stage3c/after/stopN.log`, the same command, before this pass) and, for
stop 1, this pass's own run before any change (`marketing/pt03/castle/before/stop0.log`). After = `marketing/pt03/
castle/after/` (stops 2-7, measured with a 34 m shadow and the low rubble still casting) and `final3/` (stop 1, as
committed). `nolod/stop0.log` is stop 1 with `--nolod` (shadow 34 m): the foe culling alone is 614k -> 558k there.

| stop | before draws / primitives / video | after | change |
|---|---|---|---|
| 1 Breach | 339 / 637k / 204.5 MB | 292 / 548k / 200.5 MB | -47 / -89k (-14%) / -4 |
| 2 yard | 260 / 438k / 211.5 | 284 / 399k / 206.0 | +24 / -40k / -5.5 |
| 3 barbican | 200 / 303k / 204.4 | 174 / 275k / 204.4 | -26 / -29k / 0 |
| 4 winch yard | 245 / 379k / 190.3 | 267 / 333k / 190.5 | +22 / -46k / 0 |
| 5 inner gate | 224 / 355k / 186.7 | 222 / 329k / 192.7 | -2 / -26k / +6 |
| 6 chapel | 162 / 309k / 164.9 | 159 / 287k / 164.6 | -3 / -22k / 0 |
| 7 ward | 108 / 327k / 164.4 | 107 / 326k / 164.1 | -1 / 0 / 0 |

The breach is under the 550k line (548k on arrival, 550k at 11 s; 637-639k before). Draws rose at stops 2 and 4
(the bench, the barricade's brazier, the markers' lights are small; not split out exactly); video memory is still
150-200 MB, over the 150 MB slice budget on the road (textures of five sections and the far layer; not addressed).

## The Witness on the road, measured (`HR_WITNESS_TRACE`, `tools/witness_trace.py`; clips in `clips/`)
| capture | drones | shown off the picture | pops (>9 m/s) | hand-over jumps | behind a wall from the knight's head |
|---|---|---|---|---|---|
| `enc0_breach` (breach: meeting, duel, victory, over the body, walk on to stop 2) | road + duel | 0.9% | 0 | 1 cm in, 4 cm out | 3 samples |
| `enc6_sentinel` (vigil, rise, intro, fight) | road + duel | 1.2% (was 60% in `v1_`) | 0 | 0 cm in | 21 samples |
| `enc4_barricade` (smash, duel) | road + duel | 0.9% | 0 | 5 cm in, 3 cm out | 11 |
| `enc4_colossus` (wakes, duel) | road + duel | 3.3% | 0 | 4 cm in, 2 cm out | 13 |
| `enc2_banner` (salute under the banner, duel, over the body) | road + duel | 2.0% | 0 | 4 cm in, 4 cm out | 0 |
| `walk_out_long` (chamber from before its door, the passage, the hillside door, the causeway) | chamber + road | 4.2% | 0 | across the dissolve: 0.93 m ahead of the knight on the road against 0.46 m in the passage (the chamber is its own scene; the 68 m in the trace is the two scenes' coordinates) | 2 |

"Hand-over jump" is the distance between the drone that stops being shown and the one that starts, in the same frame
(the road's is hidden under a duel and the duel's takes its place: `WitnessDrone._latest`; out of it,
`Explore.unpark` calls `continue_from`).

## Seen by eye (normal-speed clips and stills, software renderer)
- The Witness comes out of the chamber's passage with the knight and leads down the causeway ahead and to the sword
  side, visible the whole way after the halo floor; goes ahead at the forks and to whoever is waiting (it flew to the
  kneeling Sentinel and to the banneret and hovered over them while Lyra spoke); goes over to the first body and its
  light works over the plate while the camera holds there; hands into and out of every duel without a jump.
- The Sentinel kneels with his greatsword planted, visible from the chapel 28 m off (`after/stop5_11.0.png`, a
  crop shows the pose), rises and roars with the sword aloft; the meeting camera now has the knight on the left third
  and the Sentinel clear on the right (the first take, `v1_enc6_sentinel`, had the knight's back over him).
- The stair-foot guard sits on his bench in the post's door and gets up before he comes out (`enc1_seated`, about
  5-9 s); in `v1_enc1_seated` he stood in front of an empty bench. The gate's guardian sits on its block in the
  passage and gets up, then roars (`enc4_colossus`).
- The barricade's brazier lights the passage's right wall and the Breaker's flank as he comes through
  (`enc4_barricade`); he still reads dark against the bright yard beyond.
- The banneret now stands under the banner pole beside the barbican's left brazier and is fought there
  (`enc2_banner`).
- Puddles read as water (sky and the braziers in them) close to; ivy reads as a leafy mass (fewer orange leaves after
  a second pass); paving has mixed slab sizes; the makers' shards and engine are stone-toned. Compare
  `marketing/stage3c/after/stopN_*.png` (before) with `after/stopN_*.png`.

## Still wrong, or not checked
- In a duel the Witness at the far edge of the ring is often behind the foe from the duel camera (on screen, but
  covered by the figure); `_clear_view` only keeps it out from in front of the fighters.
- Far puddles at a grazing angle are still paler than the stones round them (the sky is all there is to reflect).
- The Breaker is still the darkest figure on the road once he is out in the yard; the brazier only helps in the
  passage.
- Video memory on the road is 160-205 MB against the slice's 150 MB budget.
- The ivy still reads as a regular pattern from about 15 m.
- Not done: the hillside door (still a gatehouse against the hill), faceted rubble (`Highland._crag_mesh`, not this
  pass's file), the keep's lancets.
- In the `walk_out_long` capture (`--screen=awakening --from=door`, a dev start with no armour chosen) the knight in
  the chamber is pale untextured; not this pass's files, noted for the cinematics owner.
- Nothing measured or seen on a phone; nobody listened to the sounds the entrances use (`armor`, `roar`, `bell`,
  `thump`).
