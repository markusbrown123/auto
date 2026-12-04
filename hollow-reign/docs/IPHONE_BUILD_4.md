# iPhone playtest build 4: Phone Test 03 plus every new system, switchable (2026-12-03)

Branch `claude/hollow-reign-game-dev-srhrwr`, at the commit given in chat. With everything under **Settings > In
testing** off, this build plays as Phone Test 03. Each new system is a switch there, so you can try them one at a time
and turn any of them back off. Nothing has run on a phone yet: frame rate, memory, heat, touch feel and sound are all
unverified, which is what this build is for.

## Building it
Follow `docs/IPHONE_BUILD_3.md` section 1 (update the repository) and `docs/IOS_BUILD.md` "Quick start" steps 4 to 7
(import with `tools/mac_import.sh`, export, sign with your Personal Team, Run). Delete the hidden `hollow-reign/.godot`
folder before the import: the new fortress pieces and textures need a fresh import (several minutes).

## Settings > In testing
| Switch | What it changes | When it applies |
|---|---|---|
| Revised combat timing | Enemy attacks follow their animation; paired hit reactions | Next fight |
| New enemy behaviour | Chapter I foes fight in their own styles (best with the timing on) | Next fight |
| Combat feel pass | Cuts land on the body; you and the foe keep your footing apart; foes' blades stay clear of the knight; sparks where the blade meets; a wider sword trail; the cut prompt fades while your cut is in the air; a duel camera that keeps clear air between you and the foe (figures a little smaller on screen). Off plays combat exactly as Phone Test 03 | Next fight |
| New animation | New walking, turns, idles and hand placement on the knights | Next scene |
| Rebuilt fortress | The winch yard, barbican and gate passage built from real stone and machinery (World Builder) | Next time the Courtyard loads |
| Reflection probes | Truer reflections on armour and stone; may cost frame rate | Next place loaded |
| Performance readout | Frame rate and memory in the top-left corner | At once |
| Progression v2 | Eight equipment categories, weapon cores, relic sockets, Orren's five services, gold only | At once; nothing you hold is lost |
| Revised Chapter I | The revised first chapter, with Progression v2 | A **new legacy** only; journeys already begun keep their chapter |

**Settings > Other > Performance report** shows a summary per place (average and worst frame time, slow frames,
peak memory) and copies it. Paste it into chat after a session.

## Suggested sessions (about 20 minutes each)
1. **Baseline.** Everything off except Performance readout. Continue your Phone Test 03 journey for ten minutes, then
   copy the report. This is the reference the others are judged against.
2. **Combat.** Revised combat timing, New enemy behaviour, Combat feel pass and New animation on. Fight on the Courtyard road and the
   Ashen Sentinel. Do parries and dodges feel fair? Can you read the attacks?
3. **Equipment and the blacksmith.** Progression v2 on. In the Lamphouse: the Armory's eight categories, relic sockets,
   a weapon core; then Orren: Upgrade, Reinforce, Sockets, Cores, Recipes.
4. **The revised story.** Revised Chapter I on, then **New Legacy** (use a new save slot; your Phone Test 03 save is
   kept). The time jump, "Who returns" (son or daughter, the name, one of four blades), the arrival, the objective
   line, the reunion in the Lamphouse.
5. **Graphics.** Rebuilt fortress on, then Reflection probes on, at Balanced, then High. Walk from the forecourt into
   the winch yard and copy the report after each.

## What to send back
- The performance report text from each session.
- What felt wrong or good, roughly where (a screenshot helps).
- Whether the app was ever closed by iOS, and in which place.

## Known limits in this build
- **Revised Chapter I** is partly unvoiced: new and changed lines show as subtitles over silence until recording is
  approved. Relic models are placeholders.
- **Rebuilt fortress** (World Builder thirteenth pass): the outer yard's paving is cool grey setts in dark, damp joints,
  with standing water that lies round the stones and mirrors the sky faintly, and less of it where a wall's shade falls;
  ivy hangs and trails from wall heads and eaves, clear of the stone corners; the guardhouse has a pitched roof of thick
  dark slates between stone gables, its walls the curtain's grey, its corners and the stair flanks' ends bonded with
  chipped quoins in a weathered grey; dressed stone is one weathered grey throughout, and the makers' pale housings on
  the winch and the engine are weathered with it; the outer yard's stairs have masonry flanks and coping; the gate
  arches' bronze ribs rest on stone corbels; the winch's chain is open iron links, wound on its drum; the inner wall
  stands to its full height beside the gatehouse; under the gate vaults the floor is stone with water in its joints, and
  the low room off the gate passage is built of the yard's own rubble; fallen wall lengths are broken slabs and strewn
  blocks; gate, towers and piers have moulded stone bands. Outside the walls, the ravine is lined with scanned rock
  faces in rows, one over another, with ledges where they meet and the upper ones leaning out over the gorge; the falls
  come down it grey in strands, boulders along the stream; outcrops of scanned rock stand on the hill above the road among bigger stones; the
  hill's steeps are grey bedded stone with scree and dark earth at their foot; the hill stays whole behind you as you
  walk on; the tower on the hill and the far citadel stand back in a blue-grey haze, the tower with courses and slits in the
  fortress's own grey. Doors left open are plank doors; the fight at the gate passage is fought out in the winch yard,
  the gatehouse's arch behind the guardian.
  With the setting on, sun shadows in the Courtyard are drawn to 50 m in one pass (the old Courtyard draws them to 80 m
  in two), and close masonry casts its shadow from a simpler copy of itself. Known limits: water mirrors only the sky;
  the winch yard's west and north walls cast no sun shadow; far walls beyond 50 m cast none. None of this has run on a
  phone.
- **Reflection probes** made scenery lose sunlight on the software renderer used for our captures. Whether the iPhone
  shows them correctly is exactly what this build checks: if surfaces look dark or flat, turn them off and say so.
- **The forge with Progression v2:** while Orren speaks as you open it, the four tracks may scroll a little until he
  finishes.
- App size is around 1 GB (cable install is fine). First visits to a place may hitch while shaders compile.
- Nobody has listened to any sound, voice or music in this build.
