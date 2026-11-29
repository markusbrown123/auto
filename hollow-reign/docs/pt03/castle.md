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

### Cost (`route_life.gd`)
- A foe on the road is drawn only while it is in the picture (a 2.5 m margin round the frustum), casts a shadow only
  within 20 m of the lens (times its scale), and the far foes are not read or stood until the knight is within 105 m
  (the Sentinel is 144 m from the breach). Bodies left lying get the same shadow and frustum rule. `--nolod` measures
  the road without any of it.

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
