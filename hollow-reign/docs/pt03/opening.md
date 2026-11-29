# Phone Test 03: the opening chamber and the cutscenes

Pass owner: the opening/cutscene agent. Files: `src/cine/awakening.gd`, `heir_return.gd`, `prologue.gd`,
`arrival.gd`, `high_road.gd`, `cine_actor.gd`, `src/world/chamber.gd`. Stills and clips: `marketing/pt03/opening/`.
All renders: Performance preset (`--quality=0`), 960x540, normal speed, software Vulkan. "Before" stills are taken
from `marketing/stage4/clips/awakening_m_*` (the build the owner watched; the chamber code had not changed since).

## What the owner asked, and what was done

| Ask | Change | Seen in |
|---|---|---|
| Two nearly black close-ups in the Awakening | The Witness's housing scene was lit only by the housing's failing lamp, which went **out** the moment the Witness woke (`_flicker = 0`). Now: a warm key from the housing onto the face (`_talk_key`), a low cool fill off the plating (`_talk_fill`), and the housing's lamp settles to a steady glow once the Witness is up (`_glow`). The close on the lid is shot from the knight's lit left side (from the right, the knight's back was a black mass over half the frame). The memory flash is lit from the camera's side. | `01_housing_close_before_after.jpg`, `02_witness_profile_before_after.jpg` |
| The starting sword clearly visible and lit | "Then it worked" now cuts to an insert of the sword in the holder (the blade the height of the frame, its key light coming up), then pulls back to the offer shot: from in front of the holder, the whole blade in the middle of the frame with the ring over the hilt (before: over the knight's shoulder, the back a third of the frame and the sword a small line 5 m off). | `08_sword_offer_before_after.jpg` (insert), `08b_sword_offer_ring_before_after.jpg` (offer; the shield on its stand is in the background) |
| Natural get-up, reach and pickup | Get-up: the clip's last second is a fighter's guard (arms up as if holding a sword and shield); it is now held where the body comes upright and eased into the relaxed standing loop (`idle`), which settles before the rig's stance takes over (it was a 0.45 s snap from the guard). Reach: the body now plays the baked `pickup_table` clip (UAL 1, slowed to half speed) under the IK hand, so the weight shifts, the shoulder drops and the trunk turns with the reach; the hand is drawn onto the grip as it comes down. Shield: the free arm plays `interact` (UAL 1) under the IK hand. New camera for the reach from the knight's free side (face, reaching arm and hilt in one frame); the draw's camera moves down from it instead of cutting between two near-identical angles. No re-bake: both clips were already in `humanoid.res`. | `09_reach_before_after.jpg` |
| The disappearing shield | The knight's own shield (a copy of the model the rig carries) now hangs on a stand right of the door (new geometry, `Chamber._shield_stand`, node `ShieldHook`). Once the Witness has opened the door the knight takes it off the hook with the free hand and it goes onto the arm, so it is on the arm when the courtyard takes over, as it always was outside. (Taken after the door because the free hand is needed on the lock bar first.) HeirReturn: the heir walks in with their own shield on the arm (only the blade was left behind); `CineActor` now carries a shield without the sword. | `06_shield_taken_by_the_door.jpg`, heir clips |
| The white fade between chamber and courtyard | The outer doorway was a white card at emission 3.2: the knight walked into a blank white frame and the dissolve onto the causeway read as a fade through white. It is now the causeway's own colours (pale sky over green hillside, horizon at eye height; a quad, unshaded). The Awakening's own white veil at the doorway (used when the road does not take over) is removed; HeirReturn's white fade at the end is removed. What is left is main.gd's `FADE_WHITE` in `show_approach`, which is not mine: patch below. | `04_doorway_before_after.jpg` |
| Second fall, return to the chamber | Second Fall rendered (won, m): one fault seen, the Monarch walking into the lens on his way to the knight (a frame of red cloak, then the blow's white flash). The camera now draws back to the knight's side as he comes (`second_fall.gd`). Re-rendered: no cloak frame; he is still large and his head is cropped for about a second there. Time jump (seen at the end of the Prologue fall and of the Second Fall) and the naming card: nothing wrong seen. HeirReturn (f): see the shield row; the white fade at its end is removed (after the render). Arrival (f): see the list below. | `14_second_fall_approach_before_after.jpg`, `second_fall_m_*`, `heir_return_f_*`, `arrival_f_*` |
| Both bodies | Full Awakening rendered for m and f. | `awakening_m_*`, `awakening_f_*` |

The previous agent's list:

| Item | Change |
|---|---|
| Knight dimly lit on the walk to the door | `_walk_key`, a spot from the door's side onto the walk, up while the knight crosses the room. |
| Hand on the bar small | The haul is cut to a shot from inside the door's left jamb, in front of the knight: face, hand on the bar, the bar's run; the lamp over the door is brought up and its blink no longer drops it to 0.3. |
| Witness dialogue held one two-shot ~30 s | Lyra's line: the knight's face past the Witness. The Witness's reply: the Witness alone, from beside the knight's head. "They set me here to watch that cradle": from the cradle's side of the room on a long lens. "This door answers…": the knight kept in the frame. |
| Cradle rails cross the seated forebear (Prologue) | `Awakening.SEAT` moved from z 1.78 to 2.1 (clear of the cage's hoops); the Prologue's last shot and the memory flash are taken from the forebear's sword side, a little higher. |
| Dusk Arrival: knight a silhouette | `HighRoad.walker_fill`: a soft light from the lens's side of the walker that rides with them shot to shot; Arrival turns it on for the second generation only. |
| Forebear's shield large in the memory flash | Camera moved to the sword side. |

## Dev starts added (`--screen=awakening --from=…`)
`getup` (seal open, straight into the get-up, then the sword), `witness` (sword in hand at the housing, shield still on
its stand). Existing: `sword`, `door` (both now leave the shield on its stand, so the take is seen).

## Patch asked of main.gd (not mine)
The non-hand-off way out of the chamber and HeirReturn's end both go to `show_approach`, which swaps in with
`FADE_WHITE` (a 0.5 s white frame). A dissolve from the last frame instead:

```gdscript
# src/main.gd, show_approach()
	if Explore.continuous() and int(Game.run.stage) == 0:
		Explore.arrive = {"intro": true}
-		_swap(_explore(), 0.5, FADE_WHITE)
+		_cross_then(func(): _swap(_explore(), 0.0), 1.0)
		return
	var ap := Approach.new()
	ap.finished.connect(func(): _approach_done(ap))
-	_swap(ap, 0.5, FADE_WHITE)
+	_cross_then(func(): _swap(ap, 0.0), 1.0)
```
(The new-journey path does not use this: the Awakening hands over to the courtyard at its doorway with `_cross_then`
already.)

## Clips (normal speed, Performance preset, 960x540)
- `awakening_m_part1-3.mp4`, `awakening_m_part4_handoff.mp4`, `awakening_m_sheet.jpg`: the whole Awakening, male, to the
  courtyard hand-off. `awakening_f_*`: the same, female. (Both were rendered before the last two changes to the offer
  shot; `08b_…` shows the final one, which `tests/touch.gd` needed: the ring over the hilt must be wholly on screen.)
- `getup_sword_f.mp4`: `--from=getup`, female: get-up, offer (the version before the final one), walk, reach, draw,
  the walk to the door, the haul.
- `prologue_fall_f_after.mp4` (+ sheet), `prologue_fall_m_before_sheet.jpg`.
- `heir_return_f_part1-2.mp4`: rendered before the white fade at its end was removed (the shield carried in is shown).
- `arrival_f_part1-2.mp4` (part 1 re-encoded at CRF 32 to stay under 3 MB).
- `second_fall_m_first40s.mp4`, before/after sheets.

## Still wrong, or not checked
- The get-up is the Explosive clip, slowed, now eased into a relaxed stand; seen at the distance of its shot it reads as
  a body getting up, but it is still one clip with no weight on the bed's edge, and the cradle's rails are not
  touched by the hands. A better source (a get-up from lying on the back, using the hands) would help; none of the
  baked clips is that. Not re-baked: `humanoid.res` is unchanged.
- The reach for the sword and the shield are clips under IK hands and read in the renders at normal speed; the fingers
  are still closed by code, not animated. Looked at in contact sheets and a few full frames, not frame by frame.
- The Witness's reply shot ("The voice in the walls…") is from just beside the knight's helmet: the helmet takes the
  left third of the frame. Readable, not ideal.
- The haul at the door reads (face, hand on the bar), but the frame is still dim.
- Second Fall: as the Monarch steps to the knight he is large in the frame and his head is cropped for about a second.
- Dual blades: the second blade has no place on the stand; it appears in the off hand when the first is taken, as
  before. No starting kit is dual, so the new journey does not show it.
- The dusk Arrival fill (1.6) lights the knight clearly; it may be a little bright and grey for dusk.
- Not seen: the non-hand-off way out of the chamber (`handoff = false`) after the veil was removed; the HeirReturn
  ending after its white fade was removed (only by reading the code: it ends on the passage, and main's swap does the
  rest); anything on a phone.

## Checks run (all with `flock -o /tmp/hr_render.lock`)
`tools/check.sh` clean. Headless: tests 3957 passed / 0 failed, cine 83/0, integration PASS, campaign PASS, fix_pass
PASS (including "hand-off: the shield is back on the arm outside"). Windowed (as `tools/test.sh` runs them): touch PASS
(after the offer shot was widened: the first run failed "the TAKE UP YOUR SWORD ring is on screen"), cine playback PASS.
Not run: equipment, generations, secrets, armory, shop_forge (no file of theirs touched).
