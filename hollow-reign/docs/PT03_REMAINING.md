# Phone Test 03: what remains (living list; newest state at the top of each section)

Resume here. Each item: what, where, how it is verified. Done items move to the bottom with their commit.

## In flight (check first after a break) — 2026-11-29 night
Fable 5.2 agents (each commits its own work to this branch; reports come back to the coordinator):
- Capture speed: `tools/film.sh` (PREVIEW mode), `tools/mac_bench.sh`.
- Grips and carry: sword carried trailing behind after the pickup; shield hand 7-9 cm off the grip; two-handed foes'
  off hand off the handle (src/chars/fighter_rig.gd, skin_driver.gd, awakening.gd).
- Environment geometry: every finding in docs/qc_geometry.md (chains, floating/sunk props, hung pieces, props through
  walls), incl. the winch chain into the wall over the gate (src/world/court_dress.gd, court_route.gd).
- Performance and memory: ground textures lossless/no mipmaps, iPhone-estimated video memory, draws/primitives.
- Cameras and combat visuals: winch-gate arrival, guardhouse/winch grazing, after-fight camera, Witness hidden behind
  the foe, dodged blows through empty space (src/ui/explore.gd, cam_follow.gd, duel.gd, witness_drone.gd).
Coordinator: QC stills A-E (dev camera fixed in 77fd5ef), re-films v_shield_f / v_heirexit / v_gate_f / v_fall2,
the numbered QC report (images in scratchpad qcreport/img).

## 1. Visual QC report and fixes (owner asked: numbered screenshots, problems shown, fix every issue)
- [ ] Publish the numbered QC report (artifact) from the stills and film frames, by location and scene.
- [ ] Winch chain ends in the air at the inner gate's jamb: fix ready in scratchpad `fix_chains.py` (chain and beam into
      an iron-lined hole in the wall over the gate). Apply after the "before" stills (runs A, B) are captured.
- [ ] Barbican chain swags float 0.35 m off the wall: staples, same script.
- [ ] Gatehouse-ruin chains at y 19.55 (x ±2.2, ±5..6.4, z -197/-198): check whether anything holds their tops (run C).
- [ ] Floating/sunk props and unattached ends from the geometry check.
- [ ] Sword carried trailing horizontally behind her after the pickup (awakening, female, ~17-18 s of `awake_f`).
- [ ] Scabbard (new, a5dc6f4): verify on both bodies at the hip, at the winch, in the Armory.
- [x] Winch-gate arrival after Continue: verified in v_gate_f (she comes through the passage toward the lens, then a
      clean hand-over to the follow camera; no wall in shot).
- [ ] The empty scabbard at her left hip reads like a second blade while the sword is drawn (v_gate_f frames 5-6):
      shorter/lighter, or hide it while the sword is in hand.
- [ ] The Monarch's after-blow shot aimed at his face (a5dc6f4): verify with `--screen=gen2fall --won --auto` 1500 frames.

## 2. Environment and memory (prioritised together)
- [x] The 18 ground textures (assets/textures/floor_*) are video-memory compressed with mipmaps, `_n` files as normal
      maps, nothing left on "Detect" (`tools/texture_freeze.gd`, then Godot's own import). Measured (software renderer,
      1280x720): texture memory road 127.0 -> 117.7 MB, hillside 89.3 -> 80.0, sanctuary 69.7 -> 63.7.
- [ ] Video memory against the 150 MB budget. Measured after the ground textures: road 200 MB, shop 180, hillside 137,
      sanctuary 103, chamber 109 (before). `tools/vram_estimate.py <log>` (log from `--shots --meshes`) gives a phone
      estimate; render targets cost ~30 bytes a pixel (measured at two sizes), so at a 2556x1179 screen, 3D scale 1.0 and
      MSAA 2x they alone are ~80-87 MB and the road comes to ~211 MB (181 at 3D scale 0.75). Nothing has run on a device.
      Next cuts, largest first (each needs a look): 3D scale below 1.0 on phones (owner/coordinator decision); the
      Normal and ORM maps of background-only kit pieces at 512 px (~15 MB on the road); the 26 small gear detail maps
      are still lossless without mipmaps (~5 MB, on the knight); KEEP/AHEAD keep every section built mid-road.
- [ ] Shop: 852k primitives a frame (was 971k; the forge light's shadow is two maps instead of six). The wares all cast
      shadows from three lights: the next cut is shadows off on the shelved wares.
- [ ] The hillside door (still a gatehouse against the hill), faceted rubble, the keep's lancet windows.
- [ ] Far puddles pale at a grazing angle; ivy reads as a pattern beyond ~15 m; the Breaker dark in the yard.

## 3. Animation, interactions, cinematics
- [ ] Get-up is one clip with no weight on the cradle's edge; fingers close by code.
- [ ] Witness sometimes hidden behind the foe in road fights; a dodged blow passes through empty space.
- [ ] Armory idle sword seen nearly edge-on.
- [ ] Door haul dim; Generation I knight pale grey in the throne fights.

## 4. Audio and music
- [ ] Owner runs on the Mac: `cd ~/Developer/auto && git pull --rebase --autostash && python3 hollow-reign/tools/sfx_cut.py docs/sfx_picks_3.tsv`
      then install the cuts (stagger, finisher, death, bell, crack, thump, shield_heavy, shield_scrape, step_water,
      roar, breath/effort/pain for both bodies) and wire breaths/efforts subtly (new code: when the knight exerts).
- [x] Generation I throne cue and three stings in the game (116a966). Unheard.

## 5. Story flow (Chapter I only; no later chapters)
- [ ] One pass over the opening → Sentinel → sanctuary for continuity: lines, transitions, music hand-offs.

## 6. Final verification (only at the end)
- [ ] `tools/check.sh` (empty = clean), `tools/test.sh` (all PASS; last full run passed on 2026-11-29 evening).
- [ ] Full filmed playthroughs at normal speed: male and female, opening and road (deaths, retries, quit/Continue,
      shop, equip persistence). Review, fix, re-check only what changed.
- [ ] `docs/IPHONE_BUILD_3.md`: fill CHECK_TESTS / CHECK_OPEN_F / CHECK_ROAD_F; list today's changes; final commit.

## Verified by measurement or footage (late evening)
- [x] Generation I mix no longer clips: v_gen1 film peak -1.0 dBFS, 0 clipped samples (was 1.5x full scale).
- [x] Heir's exit: no white or black frame in 1,150 frames of v_heirexit (per-frame brightness).

## Voices (owner's ElevenLabs plan)
- [x] Cast and in the game (9d48cab): Witness designed C, Monarch designed B, narrator designed C, Lyra designed B with
      the stronger machine edge. 194 lines, every line's own direction as the delivery tag; masters in art/vo_designed;
      game files by tools/vo_designed.py; whispered/frightened lines 3.5 dB under. Three slow takes retaken.
- [x] The four new narration lines (gen1_kneel, gen1_years) recorded and playing.
- [x] Wind bed 3 dB lower (b43a8e8).
- [?] Male knight recast (owner, on clip 2: "I don't like main knight's voice"; the others are fine): designed
      candidates D/E/F on the casting page, waiting for the pick. Then his lines are recorded like the others.
- [ ] Female knight: voice D ("D, helmet not bad") in five situations on the casting page; waiting for the owner.
      Male knight: kept as is.
- [ ] Gameplay clips with all voices together (owner asked): vo1_road_m, vo2_throne_m, vo3_fall_f, vo4_awake_f queued.
- [ ] By-ear review of pacing and delivery by the owner on those clips.


## Animation (grips agent report)
- [x] Sword carried point-down beside the leg (both bodies); at-ease stance 24 degrees out; shield in the hand (grip
      0.004 m from the hand, was 0.08-0.09); foe weapons in the hand, two-handers' second hand on the handle; Gate
      Colossus sword 0.8x with both fists below the guard.
- [x] Road pace 1.12 to 1.5 m/s (118 steps a minute, no sliding plants); hold to jog (3.8 m/s) on the road.
- [ ] Jog never seen in motion (captures starved by the render queue); no on-screen hint for the hold.
- [ ] Prologue and arrival walks are computed from seconds x pace: check staging at the new pace (presentation agent).
- [ ] W6 flurry and parries look (duel.gd struggle lock, FighterRig.clash/halt): not started.
- [ ] W7 winch, chest and shrine hand animation; hold to hurry through seen interactions: not started.
- [ ] qc_check: skip hidden weapons (the kneeling vigil's) so the check stops reporting a false off-hand.


## Cameras and combat (camera agent report)
- [x] Winch gate after Continue: the shortcut leg went through the winch-house wall; now round it, gate shot clear.
      Verified in footage (gate_after). A post in the foreground at the cut: re-film queued.
- [x] Empty passage / flat blue plane after the Banneret: occlusion-culling boxes contained the knight or the lens;
      guarded in explore.gd. Barbican walk verified clean in footage (barb_after). Proper data fix (wall slabs) and the
      shortcut leg in court_route.gd: agent working.
- [x] Leaving the winch, shrine and rooms: camera cuts to the clear side; through/occluder/blocked 0 on the road audit.
- [x] Witness behind the foe: pushed out to the side of the foe's outline (covered 16/503 to 5/515 samples).
- [x] Foes announce themselves (W5): a pace short, roar pose and voice, then the fight. Not yet seen in a render.
- [x] The Sentinel's last words (W3): he kneels, head up, says them, then falls. Not yet seen in a render.
- [ ] Dodged blow through empty air: not reproduced in about 30 bot dodges; needs a frame-by-frame late dodge.
- New: `--camaudit` runs headless (a full road in about 100 s instead of an hour of rendering).


## Opening, story and shop (presentation agent report)
- [x] Journey first: New Legacy goes straight to the story; body and name are chosen over the figure in the cradle,
      the blade at the holder (camera on the blade). Title knight faces the player.
- [x] Generation I's end restaged (seal, answer at the block, sword driven in, the kneel, the light to the cradle); the
      years told over the fortress changing (the new narration is recorded, 14afe23).
- [x] Shop: Orren's walk-in on the first visit, camera to the piece in focus, larger previews; workshop floor, window,
      lantern. Walk-in facing fix and last floor darkening not yet seen in a render (RTX job queued).
- [?] OWNER DECISION: Generation I is now always the male knight (the heir's body is chosen later, so the forebear
      cannot follow it). The female forebear takes are no longer played. Female heirs have a father and grandfather.
- [ ] The kneel is the get-up clip run backwards: reads as a deep crouch, not a one-knee kneel (needs a kneel clip).
- [ ] At the blade choice the knight stands with empty arms held back (calmer idle wanted).
- [ ] src/dev/slice_bot.gd still looks for the old character select on the menu (dev bot only).

## Final clipping pass (owner: "look at clipping with feet, arms")
- [~] Whole chapter filmed on the RTX for both bodies at 960x540 (fin_* jobs: awakening, road in three legs with the
      fights, Sentinel, Generation I beats 1-5, Second Fall, heir's return).
- [ ] Independent frame-by-frame review of every film for feet through floors and steps, arms and hands through
      armour, shields and props, weapons through bodies; numbered list with timestamps.
- [ ] Fix pass on that list (animation agent), then re-film only the affected moments.

## Look
- [~] Female starter helmet reads as an alien skull (swept fin crest): being reshaped into a restrained close helm
      (Fable agent); original kept. The other female suits' helms are all more exaggerated (spikes, fins, horns).
- [ ] Empty scabbard reads like a second blade while the sword is drawn.

## Owner decisions still open
- Orren's voice, by ear (listening pack: marketing/pt03/orren_check/).
- Sound packs: the Mac command above.

## Done today (2026-11-29)
- Orren verified in game (0b71490); Archivist lines fixed; steel finish; sky below the horizon; Witness framing;
  Second Fall and heir's return framing and the heir's exit dissolve (c39e31e); scabbard; Generation I music and stings;
  spending log reconciled (a3fba0e); render-worker tooling for later (746390c, not in use tonight).
