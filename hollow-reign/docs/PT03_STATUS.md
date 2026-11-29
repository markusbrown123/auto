# Phone Test 03: consolidated status (2026-11-29)

Scope: from opening the app, through defeating the Ashen Sentinel, and back to the sanctuary.

Key:
- **Finished**: done and checked here, from footage at normal speed, measurements or tests.
- **Needs work**: known wrong or not done.
- **Your approval**: something only you can judge (listening, taste, spending).

Nothing has run on an iPhone. Nobody has listened to any sound. Everything visual was judged from software-rendered
footage at normal gameplay speed.

## Summary
| Area | State |
|---|---|
| Continuous exploration | Finished: the Courtyard is one place, with no fades between stops. Needs work: the road camera (below). |
| Environments | Finished: the stone, ivy, puddles, banners and braziers pass. Needs work: the hillside door, rubble, lancet windows, far puddles. |
| Combat | Finished: unchanged from PT02, and all four bot runs won with clean logs. |
| Animations | Finished: the get-up, sword pickup, shield, seated and kneeling entrances, and the Sentinel's rise. Needs work: the get-up is one clip, and the fingers close by code. |
| Cutscenes | Finished: the opening chain for both bodies. In progress: re-filming the Witness scene; reviewing the Second Fall and the heir's return. |
| Equipment and customisation | Finished: the Armory, Shop and Forge, with the knight lit. Changed today: the plate now reads as steel. |
| Merchant (Orren) | Finished: his workshop and hammering. Your approval: his voice, by ear. |
| Voices | Finished: every recorded line now plays, including a bug fixed today. Your approval: Orren; the Archivist's two older takes. |
| Sound effects | Finished: your pack sounds, the timing fixes and the loop re-cuts. Your approval: everything, by ear. |
| Music | Finished: six new cues placed and looped. Your approval: everything, by ear. Optional: the Generation I cues (needs spending). |
| Logos, menus, loading | Finished: the crown on the launch card, credits, loading screens and icons; the title fits; loading screens are in. |

## Continuous exploration
**Finished**
- **The Courtyard.** 284 m from the doorway to the inner ward, streamed in sections, with no fade or rebuild between
  stops. There is a fork (the guardhouse or the rampart stair), a winch shortcut, a hidden room and Courtyard secrets.
- **The bot runs.** Four filmed runs at normal speed: male and female, the opening and the road, with two deliberate
  deaths and retries. A quit to the menu and Continue land back at the winch gate. All had 0 stuck steps, 0 missed
  taps and 0 script errors.
- **The Witness.** It travels with the knight from the chamber, along the road, at the stops and in fights. Its old
  under-the-floor station in road fights is fixed.
- **The stop's description.** It fades out while someone speaks (it used to sit under the subtitles).

**Needs work (fixing now)**
- **The road camera.**
  - It still grazes the guardhouse door and a pillar, and props at the winch.
  - After the Banneret, a fixed camera at a stop lets the knight walk out of the frame, and once looked out over
    the walls at the sky.
  - Done so far:
    - Obstacles are now checked nearest first, with up to 24 per sight line (the limit of 8 was used up on 34,000 sight
      lines in one run).
    - The width of the lens is checked too.
    - The bot now measures every second the knight is out of the frame or behind scenery.
  - A measured run is going now.

## Environments
**Finished**
- Stone that stops reading as wallpaper at a distance.
- Mixed paving stones, layered ivy, banners with folds, puddles that reflect the sky.
- Brighter braziers, and way markers that lie on the stones.

**Needs work**
- Far puddles look pale at a grazing angle.
- The ivy reads as a pattern beyond about 15 m.
- The Breaker is dark out in the yard.
- Not done: the hillside door (still a gatehouse against the hill), faceted rubble, the keep's lancet windows.
- **Video memory** on the road measured up to 265 MB in the software renderer, against a 150 MB budget. It is
  unknown on a phone; watch for stutter late in the Courtyard.

## Combat
**Finished**
- The PT02 combat is kept: free swiping, enemy guards, blocks, perfect blocks, unblockable warnings.
- New this round: swing and impact sounds land with the blade, and the Witness is above the ground in road fights.
- **Bot results.**
  - Ordinary foes: 8–17 s each.
  - The Sentinel: 74–95 s with 0 hits taken (skilled bot), or lost on purpose.
  - Checkpoints restore health, enemies and items.

**Needs work**
- In fights the Witness is sometimes hidden behind the foe.
- A dodged blow can visibly pass through empty space.

## Animations
**Finished**
- The get-up eases into a stand, and the reach uses a pickup clip.
- The shield is taken from its stand.
- The stair guard sits and gets up.
- The Sentinel kneels in vigil, draws his sword from the stone, rises and roars.

**Needs work**
- The get-up is still one clip, with no weight on the cradle's edge.
- The fingers close by code.
- The idle sword in the Armory is seen nearly edge-on.

## Cutscenes
**Finished** (both bodies, the full opening at normal speed)
- The launch, title, character and sword select.
- Generation I: walks, the throne and its fights.
- The time jump and the dusk arrival.
- The chamber: waking, the sword offer and pickup, the door, and the dissolve onto the road with no white flash.

**Fixed today**
- **The Witness scene.**
  - The plate washed to cream clay under its lights: the lights are lowered, and the material is changed (see below).
  - The first shot framed the female knight's chest with her head cut off: it is now over her shoulder at head height.
  - The reply shots framed her hip: the camera is moved along the wall.

**In progress**
- Re-filming the Witness scene for both knights.
- Reviewing the Second Fall and the heir's return to the chamber.

**Needs work**
- The Generation I knight reads pale grey in the throne fights.
- Brief black frames between some story scenes.
- The door haul is dim.
- In the Second Fall, the Monarch's head is cropped for about a second.

## Equipment and customisation
**Finished**
- In the Armory and Shop, the knight has a key light with shadow, rim lights and a fill, instead of flat grey.
- The Forge is in Orren's workshop: he hammers the piece, and the sparks and sound land on his blows.
- Equipping, buying and forging were played in every road run.

**Changed today: the armour reads as metal**
- **What was wrong.** The plate's coat was barely metallic (0.28), with one even matte polish (0.5): clay under close
  warm light, plastic in daylight.
- **The change.** It is now worked steel: metalness 0.72, polish 0.33 that varies with the suit's own surface and a
  brushed grain, and a slightly lighter gunmetal.
- **How it was chosen.** From a study in the chamber, on the road, in a daylight duel and in the throne room
  (`marketing/pt03/material/`, current finish, A and the chosen C, top to bottom).
- It applies to both knights everywhere this armour is worn. Being checked now in the re-filmed scenes and the Armory.

## Merchant (Orren)
**Finished**
- His model, his workshop, and his hammering timed to the forge.

**Your approval**
- **His voice.** It is Barrett with the thick Scottish brogue, the audition you approved
  (`merchant_7_Barrett_brogue`).
- **Why the game sounded different.**
  1. PT02 shipped his older voice (Callum), pitched down.
  2. The first Barrett lines were pitched down 3 semitones.
  3. Two lines were then re-recorded without the brogue instruction.
  4. The current takes are right, but they had a heavier room effect than your sample.
- **Fixed today.** The four takes were processed again from their own audio with your sample's exact chain. Nothing
  was generated and nothing spent.
- **Measured similarity to your sample.** 0.86–0.94 for the new files. Other brogue voices score 0.72–0.78, and the
  old voice 0.53–0.56.
- **In-game check.** A recording of him in the game's shop is being made for you to listen to next to the sample.

## Voices
**Finished**
- 12 new Chapter I lines: Lyra (8) and the Witness (4).
- The Archivist (Knox, your pick) on the Sentinel's two memory lines.
- **Fixed today.** Those two Knox lines were never played in the game: the dialogue data still marked them as not
  recorded. They now play.
- A check of all 305 lines found no other gap, and a test now guards against it.

**Your approval**
- Orren, as above.
- The two Gravewarden lines of the Archivist are older takes in another voice. Re-recording them in Knox costs about
  0.9 credits and is not approved.
- The Devourer's voice is provisional.

## Sound effects
**Finished** (measured, not heard)
- Your pack sounds are in, and the confirm sound is the small metal tap.
- The synthesised shuffling noise is gone.
- Impacts strike on their first frame, the whoosh starts with the cut, and the body-fall waits for the landing.
- The fire and chamber loops were re-cut with long crossfades.
- Ducking under speech works every time.

**Needs work**
- Still synthesised: stagger, finisher, victory, death, bell, creature voices and some layers.
- There are no breath recordings.

**Your approval**
- All of it, by ear.

## Music
**Finished**
- Six new cues: the theme, the Awakening, the walk, the boss, the aftermath and the sanctuary.
- Each is placed and looped at measured seams, and levelled under dialogue.
- The boss cue waits for the fight.

**Your approval**
- Whether they are memorable, and the four loop joins, by ear.
- Optional: a Generation I throne and duel cue plus stings, about 21 credits (not approved).

## Logos, menus, loading screens
**Finished**
- The crown logo is on the launch card, the credits, the loading mark and the app icon, with the full iOS icon set
  including the dark and tinted variants.
- The title fits at 720 px high, with New Legacy visible.
- The loading screens are in.

**Not checked**
- Whether Xcode accepts the dark and tinted icons; this needs your Mac.
