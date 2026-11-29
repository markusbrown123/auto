# iPhone test build 3 (opening to the Ashen Sentinel and back), 2026-11-29

Branch `claude/hollow-reign-game-dev-srhrwr`. The final commit is the one given in chat. The game code in it is the
code every check below ran on. Any later checkpoint commits only add logs. Phone Test 02 (977c70a) is still the
fallback.

## What was checked on this code
- `tools/check.sh`: no script errors.
- `tools/test.sh`: CHECK_TESTS
- Four filmed playthroughs at normal gameplay speed. In each, the game was played by synthetic touch through the real
  screens and recorded at 30 fps of game time, so the videos play at normal speed. Each was reviewed from frames every
  2 to 4 seconds, plus full frames wherever something looked wrong.
  - **Male knight, opening.** Launch, title, New Legacy, character and sword select, Generation I, the time jump, the
    heir's arrival, the Awakening, the walk out, the Breach and the start of the first fight.
  - **Male knight, road.** The Courtyard from the Breach to the Sentinel, with two deliberate deaths (the first fight
    and the Sentinel), each followed by Retry from checkpoint. It includes a visit to the sanctuary (Armory, Shop,
    Forge, Settings), a quit to the menu and Continue, then the Sentinel won and the return to the sanctuary.
    6 fights, 2 defeats, 0 taps missed, 0 stuck steps, 0 script errors.
  - **Female knight, opening.** CHECK_OPEN_F
  - **Female knight, road.** CHECK_ROAD_F
  - Logs: `marketing/pt03/playthrough/*.log`. The recordings were sent in chat.
- The pass notes record what each part changed and how it was checked: `docs/pt03/opening.md`, `castle.md`,
  `audio.md` and `gear.md`.
- **Not checked:** anything on a phone, a real finger, frame rate, memory, heat, and the Xcode icon variants. Nobody
  has listened to any sound, voice or piece of music in this build.

## Changes since Phone Test 02
**The opening chamber**
- **Close-ups.** The two nearly black close-ups now have a warm key light on the face and a cool fill. The Witness's
  housing lamp stays lit once it wakes.
- **The starting sword.** It now gets an insert shot in its holder with its own light. The offer shot then frames the
  whole blade, with the ring over the hilt kept fully on screen.
- **Getting up, reaching, taking the sword.**
  - The get-up eases into a relaxed stand; the old version snapped into a fighting guard.
  - The reach uses a real pick-up animation.
  - The shield hangs on a stand by the door. The knight takes it down once the door is open, so it is on the arm
    outside and no longer vanishes.
- **The doorway.** The white flash is gone. The doorway shows the hillside's own colours, and the chamber dissolves
  straight onto the road.
- **The Witness.** It travels with you: out of the chamber, along the road ahead of the knight as an amber light, at
  every stop, and in every fight. In road fights it used to hang under the floor; that is fixed. It moves around
  walls, stays clear of the subtitles and turns to whoever is speaking.
- **The Second Fall.** The camera no longer passes through the Monarch's cloak.
- **Both bodies.** Male and female were both played through.

**The castle**
- The Courtyard is one continuous place (284 m from the door to the inner ward), with no fades or rebuilds between
  stops. There is a fork through the guardhouse or up the rampart stair, a winch shortcut, a hidden murder-hole room,
  and Courtyard secrets.
- **Enemy entrances.**
  - The stair-foot guard sits on a bench and gets up.
  - The barricade has its brazier.
  - The Ashen Sentinel kneels in vigil before the keep with his sword planted. When you come, he rises, draws it from
    the stone and roars.
- **Detail.**
  - Puddles reflect the sky.
  - Distant masonry no longer reads as wallpaper.
  - The paving has mixed stone sizes.
  - The ivy is layered.
  - The banners have folds.
  - The braziers are brighter.
  - The way markers lie on the stones.
- **Cost.** Enemies are drawn only when in view. Shadows are shorter.
- **Camera.**
  - On the road it no longer passes into walls; it pulled into a wall at the winch gate after Continue.
  - In the playthrough, the stop's description fades out while someone is speaking.

**Equipment, shop and branding**
- **Armory and Shop.** The knight is lit properly: a key light with shadow, rim lights and a cool fill, instead of
  flat grey clay.
- **The Forge.** The Forge tab stands in Orren's workshop. He hammers the piece on his anvil, and the sparks and
  sound land on his blows.
- **The crown logo.** It appears on the launch card, the credits and the new loading screens.
- **The title.** It fits the screen with New Legacy visible.
- **The full iOS icon set**, including dark and tinted variants.
- **The hub.** The knight stands clear of the panels.

**Sound, music and voices**
- **Your sound picks.** The pack sounds you chose are in the game. The confirm sound is your pick, the small metal tap.
- **The shuffling noise is gone.** The last synthesised movement sounds no longer play; sidesteps and rolls use the
  pack recordings. Armour movement is rarer and quieter, and two armour sounds never play within a second.
- **Timing.** Impacts strike on their first frame. The sword whoosh starts with the cut, not the swipe. A body-fall
  sound waits for the body to land.
- **Ambience.**
  - The fire and chamber loops were re-cut with long crossfades, so there is no click at the seam.
  - Wind and fire are your picks.
- **The soundtrack.** Six new cues: the theme, the Awakening, the walk, the boss, the aftermath and the sanctuary.
  The boss cue waits for the fight to start.
- **Dialogue.** The music now ducks under speech every time.
- **Voices.**
  - 12 new Chapter I lines: Lyra (8, including the Courtyard secrets) and the Witness (4).
  - Orren is back to your Barrett brogue pick.
  - The Archivist is Knox, your pick, on the Sentinel's two memory lines.

## Known issues and unfinished
- Nothing has run on a phone. Performance, memory, heat and audio are unverified.
- **Video memory.** On the road it measured up to about 265 MB with the software renderer, against a 150 MB budget.
  It may differ on a phone; watch for stutter or a crash late in the Courtyard.
- **Nothing has been listened to.**
  - The trimmed impacts, the loop seams and the music joins.
  - Some sounds are still synthesised: the stagger, finisher, victory, death, bell, creature voices and some layers.
  - Generation I's throne fights still use older music.
  - There are no breath recordings, so the knight does not breathe audibly.
- **Opening.**
  - The get-up is still a single clip, with no weight on the cradle's edge.
  - The fingers close by code.
  - The door haul is dim.
  - In the Second Fall, the Monarch's head is cropped for about a second.
  - The Generation I knight looks pale grey in the throne fights.
  - There are short black frames between some story scenes.
- **Road.**
  - In fights the Witness is sometimes hidden behind the enemy.
  - The Breaker is dark once out in the yard.
  - Far puddles are pale.
  - The ivy reads as a pattern beyond about 15 m.
  - The hillside door, faceted rubble and the keep's lancet windows are not done.
- **Armory.** The idle sword is seen almost edge-on and reads as a thin rod. The plate's matte finish is your
  monochrome direction; if it still looks untextured on the phone, it can be made shinier.
- **Voices.**
  - Orren's brogue still needs your approval by ear.
  - The two Gravewarden lines of the Archivist are older takes in a different voice; re-recording them in Knox costs
    about 0.9 credits.
  - The Devourer's voice is provisional.

## 1. Update the repository (Terminal, copy and paste)
```sh
cd ~/Developer/auto
git status --short | head
cp hollow-reign/export_presets.cfg ~/Desktop/hollow-reign-export_presets.backup.cfg
git stash push --include-untracked -m "local changes before iPhone build 3"
git fetch origin claude/hollow-reign-game-dev-srhrwr
git checkout claude/hollow-reign-game-dev-srhrwr
git merge --ff-only FETCH_HEAD
git log -1 --oneline
B=~/Desktop/hollow-reign-export_presets.backup.cfg
for k in app_store_team_id bundle_identifier code_sign_identity_debug code_sign_identity_release export_method_debug export_method_release; do
  v=$(grep "^application/$k=" "$B") && sed -i '' "s|^application/$k=.*|$v|" hollow-reign/export_presets.cfg
done
grep -E "^application/(app_store_team_id|bundle_identifier)=" hollow-reign/export_presets.cfg
cd hollow-reign && tools/mac_import.sh
```
- `git log -1 --oneline` must show the final commit given in chat, or a later checkpoint commit that only adds logs.
- **Your export settings.** This build adds the app icons to the repository's export settings, so do **not** copy your
  old file back whole, as you did for build 2. The `for` loop copies only your own signing values (team, bundle
  identifier, signing identities, export methods) into the new file. The last `grep` should show your team and your
  bundle identifier.
- If `git stash` says "No local changes to save", that is fine.
- `tools/mac_import.sh` takes several minutes and should end with "Import files changed by this Mac: 0". If Godot is
  not in /Applications, run `tools/mac_import.sh /path/to/Godot.app`.

## 2. Import cache
You do not need to delete `.godot`; `tools/mac_import.sh` re-imports only what changed (models, sounds, music, voices,
icons). Only if Godot shows missing or white textures afterwards:
1. Quit Godot.
2. Run `rm -rf ~/Developer/auto/hollow-reign/.godot && ~/Developer/auto/hollow-reign/tools/mac_import.sh` (a full
   re-import).

## 3. Export to Xcode (Godot 4.6)
1. Open Godot, open `~/Developer/auto/hollow-reign/project.godot`, and wait until the import bar at the bottom is
   finished.
2. Project > Export… > select your existing **iOS** preset (do not add a new one).
3. Check that Bundle Identifier and Team are what you used last time.
4. Under Icons, the slots should now be filled with the crown icons.
5. Click **Export Project…**, choose the **same folder and name** as last time, untick "Export With Debug", Save, and
   allow it to overwrite.

## 4. Install over the existing app (Xcode)
1. If Xcode has the old project open, use File > Close Project. Then open the `.xcodeproj` in the export folder.
2. Select the target > Signing & Capabilities. Turn on "Automatically manage signing" and set Team to the same team as
   before. The Bundle Identifier must be exactly the one installed on the phone: with the same identifier the app is
   replaced, not added.
3. Connect the iPhone by cable, unlock it, and choose it as the run destination at the top of the window.
4. Product > Run (⌘R). Xcode builds and installs over the existing Hollow Reign. Saves are kept (same identifier).
   - Start a **New Legacy** to see the new opening.
   - An old save continues on the road.
5. With a free Personal Team, the 7-day limit restarts from this install. If the phone asks, trust the developer again
   in Settings > General > VPN & Device Management.
6. If Xcode reports a problem with the app icon (the dark or tinted variant), tell me the message. Those two variants
   are the only part of the export not checked on a Mac.

## 5. Phone checklist
**Start**
- [ ] The app icon and the launch card show the crown. The title fits, with New Legacy visible.
- [ ] Loading screens show the crown in a turning ring.
- [ ] The confirm sound is a small, quiet metal tap.

**Opening (New Legacy, both bodies if you can)**
- [ ] Generation I, the time jump and the heir's arrival play without a white or long black screen.
- [ ] In the chamber, the close-ups of the knight and of the Witness are clearly lit, not nearly black.
- [ ] The sword in its holder is clearly visible and lit. The "Take up your sword" ring is fully on screen and easy to
      tap.
- [ ] Getting up, reaching and taking the sword look natural.
- [ ] The shield is taken from its stand by the door and is still on the arm outside.
- [ ] The doorway dissolves onto the hillside road with no white flash.
- [ ] The Witness comes out with you and leads you along the road (a small amber light), and is there at the stops
      and in fights.

**The Courtyard**
- [ ] Walking from the Breach to the inner ward has no fades between stops. The guardhouse and the rampart stair both
      work.
- [ ] The camera never goes inside a wall or a pillar, including just after Continue at the winch gate.
- [ ] The seated stair guard gets up. The Sentinel kneels, rises, draws his sword from the stone and roars.
- [ ] Puddles, ivy, banners and braziers look right; nothing flickers or looks like wallpaper up close.
- [ ] Die on purpose once and use Retry from checkpoint: full health, the enemy is back, gold and items are kept.
- [ ] Beat the Sentinel. His memory lines (the Archivist, Knox) play, then the aftermath music and the walk back to the
      sanctuary.

**Sanctuary**
- [ ] In the Armory and Shop the knight is lit, with a light side and a dark side, not flat grey.
- [ ] In the Forge, Orren hammers the piece and the sparks and sound land on his blows.
- [ ] Orren's voice is the Scottish brogue you picked. Tell me if it is wrong.

**Sound (please listen; nobody has yet)**
- [ ] No shuffling noise in fights; sidesteps and rolls sound like armour. Breathing and armour rattle are subtle.
- [ ] Hits, parries and blocks land with the blade. The whoosh comes with the cut, not the swipe.
- [ ] No click in the fire loop by the braziers or the chamber hum.
- [ ] The music is memorable in the opening, on the walk and at the Sentinel. It drops under speech, so every line is
      clear.

**Whole run**
- [ ] From a New Legacy to the Sentinel's defeat and back to the sanctuary, with no crash and without getting stuck.
- [ ] Note any stutter (especially late in the Courtyard), heat, battery drain, or a place where the app closed by
      itself, and which scene it was in.
