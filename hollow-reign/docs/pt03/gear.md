# Phone Test 03: equipment, shop, forge, branding and loading (2026-11-29)

Stills: `marketing/pt03/gear/before/` and `after*/` (the last numbered folder is the current state; earlier ones are
the steps). Everything here was rendered with software Vulkan (lavapipe) at 1280x720; nothing has run on an iPhone.

## The grey knight (Armory and Shop)
**What it was.** On the display stage the knight read as one warm clay grey at quality 0 and 1, both bodies
(`before/armory_f_q0`, `before/armory_m_q1`, `before/shop_*`). The same knight in the plain hall (the old forge
sequence, `before/forgeseq_m_q0_hall`) reads as dark gunmetal with shape, so the textures and the part materials load;
it was the stage's light. The display key (`Backdrop.studio`, front-left, 9.0) and the backdrop's own key (front-right,
5.0) lit the satin coat of the monochrome finish (`ArmorParts.FINISH_COAT`) evenly from both sides: no shadow side,
no edge highlight, so the etched plate looked untextured.
Measured on the knight's middle (mean / stddev of RGB): before 84,79,73 / 58; lower ambient and a reflection
gradient alone 83,78,72 / 60 (no visible change, `after2/`); the new display light (`after3/`) visibly separates the
lit side, the shadow side and the plate edges.

**What changed** (all in `src/ui/armory/knight_stage.gd`; `armory_screen.gd` and `shop_screen.gd` call it instead of
`Backdrop.studio`):
- `KnightStage.light_up(on, mood)`: a key from the side and above (shadowed), two rims from behind (no shadow, on at
  every preset: they are what keeps the plate from reading flat at quality 0), a faint cool fill. Studio mood is
  neutral steel; forge mood has a warm key and an ember rim from the hearth side. Spot ranges stop short of the
  workshop's far walls.
- `KnightStage` "air" while the stage is up, given back on `close`: low ambient, a soft bright-above/dark-below sky
  for reflections only, fog cut to a fifth (studio) / third (forge), and the place's own lights (sun, rim, fill, the
  backdrop key) at a fifth / third.

**Not changed (not mine).** The finish itself (`src/chars/armor_parts.gd` `FINISH_COAT`: coat 1.0, coat_color 0.36,
metal 0.28, rough 0.5) is the owner's monochrome direction of 2026-11-27. Under hard light it is still a soft matte
grey by design. If the owner still reads it as "untextured", the lever is there (lower `coat` to about 0.85 so some of
the texture's own light and dark comes through, or `coat_metal` up to 0.4); I did not try it.

## Forge tab: Orren's own forge
- The Forge tab now stands in Orren's workshop (`KnightStage` "forge", no display light), held by the Sanctuary in
  `forge_room` while the tab is shown again after a piece is worked (not built twice); `--noworkshop` gives the plain
  hall and the old box anvil back.
- `ForgeSeq.room`: the piece is laid on the workshop's own anvil (`Workshop.anvil_top`; the hot bar is put aside while
  it lies there), Orren hammers it (`Orren.forge(true)`: the hammer act only, a blow every 0.85 s) and the sequence's
  hits are timed to his blows (`Orren.blow_times`), so the sparks, the flash and the sound land as the hammer meets the
  piece. At the reveal he stops and leans on the anvil. The camera glides in at 3.6 (the hub's 1.6 had not arrived by
  the first blow) to a framing from in front of the anvil, a little above; the knight is behind the camera and never
  in the frame, so it cannot be washed out.
- The grey wash of the earlier attempt came from the shop's display light being up while the old sequence filmed the
  knight beside a box anvil outside the room's floor. Neither is the case now.

## Branding
- `Emblem` (src/ui/emblem.gd) gained a `game_mark` argument: the chosen logo (`assets/ui/logo_crown.png`, logo A) is
  drawn instead of the drawn sigil. The studio card's mark (`Launch`), the credits roll and the loading mark use it, so
  the opening, the menu and the loading screens show the same crown. The story's own uses of `Emblem` (the family's
  mark in `cine_cards.gd`, `heir_return.gd`) are untouched.
- The loading mark: the small crown, breathing a little, inside a thin ring whose gap travels while there is work.
- iOS icons: `assets/icons/ios/` holds every size the iOS export lists (40 to 192, resampled from the approved
  `icon_1024.png` with Lanczos, a light sharpen at 120 and below) and the iOS 18 variants (`icon_1024_dark.png`: the
  ground taken down, the crown kept; `icon_1024_tinted.png`: grayscale, the crown bright on black). All are set in
  `export_presets.cfg`. Godot would generate the sizes from the 1024 icon on its own; these are here so the set is
  explicit. The option names were read from the 4.6 binary; whether Xcode accepts the dark and tinted variants has not
  been checked (no Mac here).

## Hub framing and title fit (seen in captures)
- Character / Journey / Journal / Settings tabs: the knight stood in profile with the shield running under the right
  panel. `Sanctuary.CAM_LOOK` x 1.15 -> 1.55 and the hub yaw PI*0.92 -> PI*1.06: the knight now stands clear in the
  open space, three-quarters on (`after/character_f_q0`).
- Title with a journey: at 720 px high the menu ran off the bottom and New Legacy was not on screen
  (`after4/title`). With the full menu the crown is 104 px and the name 54 px (170 / 64 on the first launch's short
  menu); New Legacy and the version show (`after/title`).

## Captures (what I looked at)
| What | Before | After |
|---|---|---|
| Armory, f, q0 | `before/armory_f_q0` | `after3/armory_f_q0`, side by side in `compare_armory_f_q0_before_after.png` |
| Armory, m, q1 | `before/armory_m_q1` | `after/armory_m_q1`, `compare_armory_m_q1_before_after.png` |
| Shield slot, m, q0 | - | `after4/armory_shield_m_q0` (shield face, rim and sigil read) |
| Shop, f q0 / m q1 | `before/shop_f_q0`, `before/shop_m_q1` | `after/shop_f_q0`, `after4/shop_m_q1` (the top-right sky patch in after4 is fixed in after) |
| Forge tab | - | `after4/forge_tab_f_q0` |
| Forge sequence | `before/forgeseq_m_q0_hall` (box anvil, no smith) | `after/forgeseq_f_q0` (2.6 s blow, 3.6 s strike, 5.8 s reveal); `after4/forgeseq_f_q1` is the earlier, too-tight framing |
| Character | - (after4 is the old framing) | `after/character_f_q0` |
| Title | `after4/title` (old sizes) | `after/title` |
| Launch | - | `after4/launch` |
| Loading | - | `after4/loading`, `after/loading` (larger crown in the mark) |
No "before" exists for the launch, loading and title marks: the batch was cut off by the shared lock problem and by
then the code had changed. The old marks were the drawn sigil (`Emblem` without `game_mark`).

## Tests
`tools/check.sh` clean. Suites: armory PASS, shop_forge PASS, equipment 3829 passed / 0 failed, tests 3957 passed /
0 failed (all run after the lighting and forge changes; armory and shop_forge again after the last changes).
touch: 8 FAILED (swipes, dodge and shield buttons, the TAKE UP YOUR SWORD ring) - duel and awakening input, none of
it in the files of this pass; not investigated.

## Still not right
- The knight's sword in the stage idle is seen nearly edge-on and reads as a thin dark rod (all bodies, both
  presets). It is the idle pose and the camera's angle, not a material; not changed.
- The coated plate is still matte by design (see above). The knight now has a lit side, a shadow side and lit edges;
  whether that is enough for the owner is their call on the phone.
- The forge's strike flash was toned down in the room (0.4 of the old 7.0) after the last capture of it; not seen.
- The Forge tab's panels still cover almost the whole room (only the beams show above the bar); left as it was.
- Wares in the shop row (the Wayfarer boots and pauldrons) look darker in the case than on the knight: the case has
  its own softer light (`ItemCarousel`); not changed.

## Not verified here
Anything on an iPhone (look on the real screen, frame time of the extra lights, touch), the Forge sequence's sound
(the hit sound line was left as it was).
