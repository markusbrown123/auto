# Development backlog

## Checkpoint — read this first when resuming
Last written 2026-12-03. The owner's revised priorities are in `docs/OWNER_DECISIONS_2026-11-30.md`, "Later decisions",
last entry: Infinity Blade I is the model, combat first, the world over faces, no purchases. The Character Builder is
frozen (kept, not developed). Testing foundation: the iPhone playtest build at 9c68a31 (`docs/IPHONE_BUILD_4.md`).
Order of work:
1. The owner's iPhone playtest of 9c68a31 (waiting on the owner's Mac and phone; read the performance reports when they
   arrive).
2. Combat, camera and movement faults, verified through play-driven captures (section L below).
3. Courtyard polish and mobile performance: outer-yard dressing, the blunt broken walls, the trim sheet, forecourt
   geometry, close cliffs and plants, seams, floating and repeated pieces (World Builder v4).
4. Progression v2, equipment and new enemy behaviour integrated and made the default, with fallbacks kept.
5. The revised Chapter I with simple cinematic presentation (Infinity Blade I style: short shots, subtitles, existing
   takes, little exposition).
6. Chapter I perfected through repeated human playtests. 7. The Blackwood and other regions. 8. The generational story
   and endings. 9. Campaign testing and final polish.

## L. Combat, camera and movement (owner, 2026-12-03) — the most important part of the game
- [done 2026-12-03, passes 1-2] Play-driven audit with the intended defaults (revised timing, new foes, new animation):
  feel suite `tests/feel.tscn` (recognition, cut latency, buffering, pads, defence windows, the punish after a defended
  blow), bot captures of all six Chapter I foes, both bodies, sword/greatsword/axe/twin. Fixed CF1-CF12 in
  `docs/BUG_REGISTER.md` (stroke misreads, eaten sidestep swipes, cuts and blows landing short, dodged blades through
  the body, wind-up whip on every cut, greatsword point flips, the Colossus' blade through the knight, parry met at the
  neck, weapon-weight hit feedback). Evidence: `marketing/combat_feel_pass/`.
- [done 2026-12-04, pass 3] CF13 big foes' blows scored overhead (fighters now bow into a blow toward the opponent's
  chest), CF14 foe guard pin snap (eased in over 0.07 s), CF17 bodies pressed together (a body-spacing floor from both
  fighters' radii for every weapon and foe size, measured in the feel suite's punish section), CF18 the first cut after
  a dodge 0.8 m short, CF19 the short feel run (`recog,latency,buffer,pads`, switches on) is now in `tools/test.sh`.
- [done 2026-12-04, pass 4] CF20 cuts reach the body on big foes (the arm carried to the nearest trunk, thigh or upper
  arm at contact: 91 of 98 punish cuts at the body, was 72), CF16 the step into a cut at up to 9 m/s, CF21 foe blade
  wind-up pops (clearance turn rate-limited; Soldier foe pops 52 → 7), CF22 the duel camera keeps the two bodies
  apart on screen (seed-7 Sentinel fight: 26 overlapping frames → 0).
- [done 2026-12-04, pass 5] CF22b the camera's on-screen check measures the whole figures at the size their armour
  is drawn (it had read the SURGE frames, knight against the Sentinel's legs, as 0.06-0.16 rad clear), and the lens
  separates on it; CF24 foe pops on the first crossfade frame (one frame's time per drawn frame, changes of pose eased
  from the pose as last drawn, a foe's crossfade from its blade before its own clearances, the pin let go over 0.07 s:
  full-suite foe pops Colossus 5 → 0, Soldier 7 → 1); CF25 the twin last-instant dodge graze (new with pass 3's bow:
  the bow eases out while the knight dodges a blow not yet past); CF23 the feel test's hips and legs are as wide as
  their armour (Colossus twin cuts now at the body).
- [done 2026-12-04, pass 6] CF26 the knight's lunging front leg against the Sentinel's legs: the spacing floor kept
  only the trunks apart, and a staggered Sentinel leans its trunk away from its feet. A second floor along the line
  between the two keeps 0.08 m of floor between the knight's foremost hip, knee or foot and the foe's legs and feet
  (`duel.gd` `LEG_ROOM`, `FighterRig.leg_front` / `leg_back`). Seed-7 Sentinel fight, sword: frames with a leg past the
  foe's 93 → 5 of 430, at SURGE 14 → 0 of 25; centres at SURGE 1.14 → 1.72 m; punish matrix 94 → 92 of 98 at the body,
  worst 0.42 → 0.32 m.
- [done 2026-12-04, pass 7] CF27 twin blades plant short of a giant's legs like every other blade: a lunge's leading
  foot stays behind the place its own blade meets the body (`FighterRig._feet_short`), the knight leans in from the
  hips for what a straight arm cannot give, the reach comes down to a forward thigh, and a buffered cut's clip is no
  longer a frame ahead of the rules (`Duel` "player_swing", `cut_late`). The 0.8 m blade threshold is gone and the
  floor is 0.2 m (`LEG_ROOM`). Punish matrix 92 → 94 of 98 at the body, worst 0.32 → 0.11 m, no cut more than 0.15 m
  off, no feel FAIL; twin blades' legs 0.6 m past the foe's toes → 0.08-0.12 m short of them; seed-7 Sentinel fight
  DOUBLE SLASH floor 0.02-0.10 → 0.11-0.26 m.
- [done 2026-12-04, pass 8] CF28 posture: pass 7's hip lean folded the knight to 52-87 degrees (helmet at the floor,
  the sword's point on the paving); an independent review judged the strips worse than before. The hips are now driven
  forward over the planted feet first (a deeper lunge, at most 0.28 m), and the lean after it never pitches the trunk
  past 32 degrees in all. Seed-7 Sentinel fight: cutting frames past 45 degrees 91 → 0 (sword), 7 → 0 (twin); punish
  matrix 94 → 97 of 98 at the body, worst 0.11 m; legs and bodies clear as before. Also CF29 hit sparks where the blade
  meets the body, CF30 a spent foe's blade stood clear of the knight in the picture, CF31 the scabbard hangs from the
  belt, CF32 the knight kept further inside the frame, CF33 the seam prompt stands back during a cut, CF34 a broader
  swing trail. The punish section measures the trunk's pitch.
- [done 2026-12-04] CF38 the combat feel pass is a switch in testing, off by default: Settings > In testing >
  Combat feel pass (`combat_feel`), or `--combat_feel` for captures; read once a fight (`Duel.setup` sets
  `FighterRig.feel`). Off, the duel is Phone Test 03's (9c68a31): seven seeded bot fights (`--feeltrace`, every frame's
  positions, blades, clips, lens and hit-stop, every rules event) are identical line for line to 9c68a31's; on, to
  3452e26's. The feel suite and `tools/test.sh` turn it on; RTX jobs of the combat feel pass at a later commit need
  `--combat_feel` among their game arguments.
- [done 2026-12-04, pass 9] Coverage beyond the three first foes: 48 seeded fights (six Chapter I foes, four weapons,
  both bodies) with the pose, leg and blade logs. CF39 a struck knight is no longer thrown flat and left cutting from
  the paving (trunk 97 -> 40 degrees), CF40 a foe's wind-up stride stays out of the knight's legs (frames with legs
  crossed 702 -> 87, parts inside 138 -> 11), CF37 the clip's own pitch is counted in the bow (cutting frames past
  45 degrees 167 -> 0), CF35 the lens stands off with the distance between the two, CF23 a reeling foe keeps its feet
  (punish matrix on the first three foes 98 of 98, worst 0.06 m; body f 94 of 98, worst 0.14), CF15 the return to
  guard's point held to 18 m/s (partly). All behind `FighterRig.feel`; the seven switch-off traces still equal 9c68a31.
  Evidence: `marketing/combat_feel_pass/feel9_*`, `rtx_before9_*`, `rtx_after9_*`.
- [done 2026-12-04, pass 10] CF42 a foe's blade is kept out of the knight's figure in the wind-up, in locked blades
  and while spent (whole figure as drawn, a bound blade stood clear, a spent foe's hand drawn in): 48 fights 584 -> 294
  frames. CF39 the struck knight is rocked back on both feet (feet kept under his hips), and a giant bowed over its
  thrust holds him short of its head. CF43 a foe stepping in to strike leaves 0.3 m of floor between the legs (Rampart
  Breaker wind-up 1.54 -> 1.84 m). CF41 twin blades at the body on the Banneret and the Pike Sergeant (no feel FAIL;
  the three later foes 73 of 74 at the body, worst 0.07 m). Original three foes 98 of 98, worst 0.04. All behind
  `FighterRig.feel`; the seven switch-off traces still equal 9c68a31. Dev: `--oldwind`. Evidence:
  `marketing/combat_feel_pass/feel10_*`, `rtx_before10_*`, `rtx_after10_*`.
- [done 2026-12-04, pass 11] CF43 the duel lens (`CamDirector._duel_station`): the fight is filmed from a bearing off
  the line between the two (56 degrees at rest, to 64 while the foe can strike, to 82 while it is open), going round
  only until 0.18 of the frame is clear between them; aim and field of view solved so feet, head and a raised blade
  stay in frame; the view's turn held to 90 degrees a second. 48 fights, old lens -> new at the same build: frames the
  figures overlap 3190 -> 1363 (bodies without the arms 1017 -> 173), knight taller than the frame 6819 -> 0, turns
  over 120 degrees a second 188 -> 0, wind-up readable 93.2% -> 95.5%. World-space totals, the punish matrix (98 of
  98) and the seven switch-off traces unchanged. Dev: `--oldlens`, `--lenslog`. Evidence:
  `marketing/combat_feel_pass/feel11_*`, `rtx_before11_*`, `rtx_after11_*`. `docs/CAMERA_BIBLE.md` not yet updated.
- [done 2026-12-04, pass 12, stopped early on the owner's usage cut] The blade-lock shot from the duel station, the
  TAP ring over the crossing (feet out of the frame 277 -> 6). CF42 a foe's thrust no longer runs through the knight's
  shoulder, a turned blow is stood out of him sooner and without the stepped jumps (48 fights 285 -> 160). CF15 the
  greatsword hand jump (changes of pose keep one way round) and the wind-up pop. CF36 the empty scabbard at 0.72 of the
  blade. `docs/CAMERA_BIBLE.md` has the duel lens. Dev: `--oldrise`, `--oldclear`. Evidence: `feel12_*`.
- [open] CF43 the Rampart Breaker's weapon arm over the knight's (three approaches tried, none kept: see the register;
  recommended to accept). Pass 12 has no RTX strip yet for the scabbard, the thrust or the pops, and its punish matrix
  was not completed. Not yet felt on a phone.

## M. Revised Chapter I presentation (step 5, after combat and the Courtyard)
- [measured 2026-12-03] All of Chapter I v2 is about 6.7 minutes of dialogue (5,611 characters, 35 scenes); most
  scenes are under 20 s. Long ones: witness_chamber 50 s (recorded; Rook's introduction, keep his voice), station_record
  41 s (11 lines, unvoiced), awakening_inherit 33 s (11 lines, unvoiced). Plan: trim station_record and
  awakening_inherit to about 6 lines each in `tools/gen_dialogue.py`, cut witness_name_03/04, keep every recorded take
  and every revelation; play unvoiced lines as short subtitles over gestures and the scene, Infinity Blade I style.
  No new voice generation.

## A. First encounter to standard (Fallen Courtyard, Ashen Sentinel)
| # | Task | Status |
|---|---|---|
| A1 | Stance and footwork: both fighters move | DONE — captures in `marketing/overhaul_pass_1.jpg` |
| A2 | Sidestep dodge moves the body, foe turns, camera follows | DONE |
| A3 | 16-combo library, discovery, journal, training ground | DONE — `t_meters_combos` |
| A4 | Timed block | DONE |
| A5 | Pads fade to 20%, glow, visibility setting | DONE |
| A6 | Authored walk and death on male knight | DONE — `marketing/overhaul_walk_fall.jpg` |
| A7 | Rerun all suites; make cinematic playback suite finish | DONE — all five suites pass; the earlier non-finish was the 120 s command limit, the suite takes about 3 min |
| A8 | Sentinel greatsword through its own head while open | DONE — two-handed guard holds the point forward |
| A9 | Parry: blades visibly meet | DONE — stopped blade + pinned knight blade; `--snap=parried` captures |
| A10 | Block: incoming weapon lands on the shield; shield recoil | DOING — shield braces to the contact point; not yet captured (bot rarely blocks) |
| A11 | Dodge: blow visibly passes through empty space | TODO |
| A12 | Hits visibly connect (blade reaches the body at the contact frame) | DONE — fighters step to striking range; `--snap=boss_hit,hit` |
| A13 | Animation library research (`docs/ANIMATION_SOURCES.md`) | DONE — free CC0 Quaternius UAL downloaded to `art/anim_src/`; paid top-ups listed for the owner |
| A14 | Import chosen library: bone map, bake, directional cuts, parries, blocks, rolls, reactions, stances | DOING — 41 clips baked skeleton-independently; body motion live for cuts, steps, rolls, hits, stagger, stance, walk, death. Sword arm still IK. Missing from free sets: 8 labelled directions, directional parries, high/low blocks, greatsword and dual sets |
| A15 | Left/right dodge rolls (deeper than sidestep) | DONE — second tap on the same pad; tests; needs a capture |
| A16 | Each of the 16 combos visually distinct | DOING — finishing cut uses a body clip per combo kind (overhead, lunge, shield dash, long swing); needs captures per combo |
| A17 | Authored clips verified on female knight and each boss (`--screen=animtest --model=…`) | DOING — clean on knight_f, Sentinel, Executioner, Widow, Gravewarden; Beast, Frost King, Huntsman, Monarch, Devourer unchecked |
| A18 | Sentinel: richer attack set, own movement style | DONE — 20 patterns, three phases, drill/thrust/give-ground identity; balance tests pass |
| A19 | Subtle temporary sword trails; replace drawn parry arrow with blade glint | DONE — trails exist; prompts shrunk and dimmed; blade glints as each blow commits; needs a capture |
| A20 | Camera redesign for the duel | DOING — camera now tracks the knight's real position and sits wider |
| A21 | Courtyard art pass | TODO |
| A22 | Visual regression test (golden captures, tolerance) | DONE — nine golden images in `tests/golden/`, compared by structural similarity (`tools/visual_test.sh`); covers static scenes only, not motion |
| A23 | Triangle reduction / LOD | DOING — duel frame 548k → 402k triangles via LOD threshold and scenery bias; characters (32k each) not yet reduced |
| A24 | Onboarding as an interactive lesson | DONE — five do-it-once steps before the first fight; rule test; needs a capture |

## B. Audio
| # | Task | Status |
|---|---|---|
| B1 | Six buses: Music, Dialogue, Combat, Ambience, Interface, Cinematics | DONE — routed with trims, master limiter, dialogue ducks music and ambience. Unheard |
| B2 | Casting profiles (`docs/VOICE_BIBLE.md`) and audition reel with several candidates per role | DOING — profiles written; measured catalogue building; reel next, then BLOCKED on owner's ears |
| B3 | Combat effects synchronised to contact frames; footsteps, armour, effort sounds | TODO |
| B4 | Adaptive music layers | TODO |
| B5 | `SOUND_DESIGN_BIBLE.md`, `SOUNDTRACK_PLAN.md`, `AUDIO_ASSET_MANIFEST.md` | DONE — written; all audio labelled unheard |

## C. Cinematics
| # | Task | Status |
|---|---|---|
| C1 | Hybrid: live knight over filmed backgrounds, so equipment and body show | DONE (as far as chosen) — road now filmed per body with the authored walk and picked by the player's knight; investigated (`CINEMATIC_COMBAT.md`): compositing rejected; road is being re-filmed per body with the authored walk; live-rendered road is the route to equipment-accurate walks |
| C2 | Re-film crowded Courtyard stops 3 and 5 | TODO — all stops were re-filmed with the same camera spots; framing of 3 and 5 not yet changed |
| C3 | Memories, conversations, finishers | TODO |
| C4 | `CAMPAIGN_SCRIPT.md`, `CINEMATIC_SCRIPT.md` | DONE — written; new lines marked proposed |

## D. Campaign roll-out (after A is accepted)
| # | Task | Status |
|---|---|---|
| D1 | Unique mechanics and movement per boss (8 remaining + Devourer) | DOING — one rule trait each (`TRAITS` in `tools/gen_bosses.py`), tested; pattern sets not yet widened like the Sentinel's |
| D2 | Dragons on the stance system | DONE — three generated, quadruped-rigged dragons driven by `dragon_skin.gd` (neck aim, claw swipe, tail, wings) on the turning line; captures in `marketing/dragon*`. No jaw bone found, so mouths do not open; no walk cycle for the legs |
| D3 | Environment kits for the six regions still on primitive geometry | DONE — all six kits generated (42 models) and seen in game: `marketing/region_*_kit.png`; 231k–298k triangles per duel frame |
| D4 | Optional quests, lore collectibles, memories | DOING — 50 records found on the road, 8 tasks claimable from the Journal, third ending needs 30 records; quests are profile conditions (the scripted steps are not built); needs captures |
| D5 | Three endings, New Game Plus check | DOING — choice after the Monarch, three written epilogues, post-credits text, third ending gated on the side roads; text only, no footage or voice; needs a capture (`--screen=ending`) |
| D6 | Modular armour customisation | TODO |

## E. Delivery
| # | Task | Status |
|---|---|---|
| E1 | 20 demonstration recordings | DOING — `tools/record.sh`, `--showcase=` driver; files land in `marketing/demos/` |
| E2 | iOS export preparation | BLOCKED — needs a Mac with Xcode and an iPhone (owner) |
| E3 | Device performance | BLOCKED — same |
| E4 | Audio sign-off | BLOCKED — needs the owner to listen |

## F. Story and data consistency (found while writing the campaign and audio documents)
| # | Task | Status |
|---|---|---|
| F1 | Boss intro cards, region blurbs and some item text still tell the older story (a returning servant of the crown); the story bible says the Unbound is a newly made person | DONE — intro cards, titles, region blurbs and two items rewritten to the story bible |
| F2 | Master brief asks for nine guardians and three dragons; data has eight guardians, the Devourer and two dragons (no Azhurion) | DOING — Azhurion added (optional, throne hall, three phases, 2,821 checks pass); a ninth guardian is still undesigned |
| F3 | Story bible wants the Roost and the Deep optional; data chains all eight regions, so the third ending's condition cannot fail | DONE — Roost and Deep are side roads; throne follows the Citadel; test `t_endings` |
| F4 | Missing scenes: Huntsman, Veyrath and Devourer deaths; all of Skeldra; the Unbound's origin; stage remarks outside the Courtyard | TODO — proposed text in `CAMPAIGN_SCRIPT.md`; recording waits on casting |
| F5 | Memory clip is 5 s under about 20 s of speech; `sentinel_travel` clip missing; all footage shows the male knight | TODO (see C1) |
| F6 | Phase music layer is hard-coded to one cue and may not fit generated boss tracks; one roar set for every boss; `menu` cue still used as exploration music in seven regions | TODO — see `SOUNDTRACK_PLAN.md` |

## G. Final production brief (2026-11-26)
| # | Task | Status |
|---|---|---|
| G1 | The Witness: bible entries, dialogue (travel, landmarks, boss approaches, victories, sanctuary talks), cooldowns, no repeats after death, archive | DONE (text) — 95 Witness lines in 69 scenes, `Companion` autoload, once-per-save, cooldown, silent in combat, test `t_companion`; unrecorded (subtitles only); sanctuary-topics and archive UI still to build |
| G2 | Enemy speech categories: creatures silent, guardians sparse, Devourer whispers | DONE — categories in data and enforced by the generator and the duel; creature sound libraries play instead |
| G3 | Witness relic model on the knight's belt; discovery scene | DOING — relic modelled and worn behind the sword-side hip once found (`marketing/witness_on_knight.png`); discovery is dialogue only, no staged scene yet |
| G4 | UI theme; launch; animated main menu; save slots; character selection; loading screens with lore; world map | DONE (first pass) — theme, launch, animated menu, three save slots, character selection, loading screens with gated lore, world map, chronicle, credits, victory/defeat; captures in `marketing/ui_pass/`; notes and gaps in `UI_NOTES.md` (studio name placeholder, slot cards without 3D knight, loading art only for the Courtyard) |
| G5 | Equipment screen with live rotatable knight, comparison, weapon collection with 3D preview, rarity, sorting, favourites; forge; settings (graphics presets, five audio sliders, accessibility); victory/defeat screens | DONE (first pass) — Armory with live turning knight, preview-before-equip, deltas, 3D weapon preview, rarity, sorting, favourites; forge sequence, sell, wares; full settings with working presets and five audio sliders; mastery tiers. Not done: side-by-side compare, real armour geometry (tint only), victory/defeat screens (menu agent), touch-exercised captures. Notes in `UI_INVENTORY_NOTES.md` |
| G6 | Graphics: materials audit, lighting per region, post-processing, thin sword trails, contact sparks, dust, elemental and environmental effects, budgets; GRAPHICS_BIBLE, SHADER_LIBRARY, VFX_BIBLE, PERFORMANCE_REPORT | DONE (first pass) — thin ribbon trails, pooled contact sparks at the true point, dust and chips, material clamp shader, fill/rim/key lighting per region (no black backgrounds), restrained post, ambient life within a 150-particle budget, four docs. Open: knight slightly bright in daylight, Throne a little flat, elemental bursts hidden under the hurt flash, chips fall through the floor, female knight and presets unviewed; Courtyard and Blackwood still 550k–760k triangles |
| G7 | Sixteen combos individually animated | TODO — limited by owned clips; see ANIMATION_SOURCES |
| G8 | Dragons: jaw, walk, wing fold/flap, death | TODO |
| G9 | Creature sound libraries; layered combat effects; interface sounds | TODO |
| G10 | Voice: third reel cast by character (Witness first), no blanket pitch shift; then rewrite and record | DOING — owner chose from reel 4: Witness = Hamish, male knight = Malcolm, narrator = Graham, pre-battle human = Mortimer; those 144 lines are recorded (one refused by the content filter). Still provisional and awaiting the owner: Lyra, female knight, Orren, Monarch, Widow, Frostbound King, Huntsman, Gravewarden, Archivist, Devourer |
| G11 | Real modular armour geometry (8 named sets × 2 bodies) | DOING — allocation confirmed on Tripo; 16 concepts made from the knight references, 16 suit models generating (`tools/armor_sets.py`); the game swaps the knight model by equipped chest piece. Per-slot pieces (helm, gauntlets, legs separately) are not modular: a suit is one model |
| G12 | Directed endings, opening, awakening, memories, technology revelation, boss intros and defeats | TODO — in-engine first; generated footage needs the added allocation |
| G13 | Scripted quests | TODO |
| G14 | Ninth guardian design | TODO |
| G15 | End-to-end flow test; demonstration package; iOS export preparation | TODO |

## H. Frame-based reference brief (2026-11-26)
| # | Task | Status |
|---|---|---|
| H1 | Camera director with named shots driven by events (duel, intro, finisher, dialogue) | DOING (agent) |
| H2 | Combat rhythm: consecutive attacks, posture-based openings, parry break; blade struggle; mid-battle story beat | DOING (agent) |
| H3 | Opening, awakening, weapon, walk to the first enemy, continuous flow without loading between short steps; staged Witness discovery | DOING (agent) |
| H4 | First-encounter teaching extended: rolls, counters, three-hit combination, stamina | TODO |
| H5 | Unique finishers per major boss | TODO |
| H6 | Cathedral technology revelation as a staged scene | TODO |
| H7 | Measured responsiveness report (input-to-acknowledgement, transition, contact accuracy) | TODO |
| H8 | The complete Sentinel encounter recorded end to end and compared with the reference principles | TODO |

## I. Equipment, redesign and progression brief (2026-11-26, Addendum 3)
Order: benchmark set first, then roll out.
1. [running] Hard-surface sword and shield benchmark (3 swords, 2 shields, modelled by code, with grips) + Recall shader/particles.
2. [running] Modular armour study: split the 16 suits by skeleton region, mix parts across suits, measure seams; honest verdict per suit. De-spike/material fixes on existing suits.
3. [running] Armory rebuild: swipe carousel + live knight, slot camera, preview without saving, compare vs equipped, locked items.
4. [open] Item data architecture (stable ids, slots incl. shoulders/boots, rarity incl. Relic, armour weight classes, ownership separate) + save migration. Starts when the flow pass releases `game.gd`.
5. [open] Rewards after every fight, discovery states, reveal presentation, economy guards.
6. [open] Forge: armour-piece and shield upgrades, craft/buy/sell, upgrade sequence with the real item.
7. [open] Wire authored pack clips into the rig (cuts by swipe, blocks, draw/sheath, Preview Attack); needs `fighter_rig.gd` from the clipping pass.
8. [open] Knight redesign to the sleeker language: decide from item 2 which suits are kept, edited or regenerated; concept sheets, then models (Tripo allocation). Rename families to Crownless/Ashbound/Frostwarden/Widow/Gravekeeper/Sovereign/Dragonforged/Architect.
9. [open] Recall and draw/sheath in awakening, lesson, boss introductions, previews; shield deployment.
10. [open] Sanctuary as a place; main menu shows equipped knight; equipped gear in all in-engine cinematics.
11. [open] Review captures listed in Addendum 3; full equipment loop test.

## J. Generational campaign (Addendum 4, 2026-11-26) — the definitive story structure
1. [running] Story docs rewritten to three generations; recorded-line audit; Generation I playable opening on the scenic road; time-jump scene; Generation II arrival.
2. [open, after 1 and after the secrets pass releases `game.gd`] Generation/world/campaign data separation, save migration v3, encounter director, canonical-death transitions, inheritance of everything earned.
3. [open] Second Monarch fight (real duel, records choice, honest outcome if the player wins) and second transition.
4. [open] Generation III: changed encounters, final three-phase Monarch, facility reveal, endings re-fitted, hidden endgame.
5. [open] Lineage screen; menu wording (Continue, New Legacy); legacy journeys.
6. [open, owner approval first] Casting and recording for father, son, heir and female equivalents; family and Monarch musical motifs.
7. [open] Full-campaign test list in the brief; recordings.

## PRIORITY (owner, 2026-11-27): a phone build playable up to the first boss
Slice: launch → character and sword choice → Generation I opening and fall → time jump → heir's arrival → Courtyard road, Witness, lesson → Ashen Sentinel. Order: (1) land the running passes; (2) all suites together, touch failures first; (3) bot recording of the slice, watch, fix; (4) phone prep (ASTC/compressed textures, Performance preset default on device, export preset check); (5) name a commit for the owner. Hold the other armour families and the region restyle until the owner has played it. Voices: cast is final (`tools/cast_final.json`); recording waits for the story-line pass, not on the slice's critical path.

## K. Finalising for the first phone test (owner, 2026-11-27) — do in this order
1. [running] Finish the two agent passes (opening visuals; generations II and III playable).
2. [running] Casting files: four candidates per character in `marketing/audition/final_cast/`; owner chooses; then record all unrecorded lines with the chosen voices and regenerate dialogue.
3. [open] Sculpted guard trial on two swords (generated hilt, code-built blade); if better, roll out.
4. [open] Remaining armour families in the mixed medieval/future language on the v3 body (concepts, models, split into parts), replacing the spiky suits; bosses and the Monarch brought into line where cheap.
5. [partly done 2026-11-27, campaign fix pass: King's Remnant class, Awakened Beast patterns, late-game balance, endings as scenes, facility/hall/fall dressing, the Kept on re-walk, the ending-skip button, road save, pouches, lesson steps, slice camera and road defects; see `docs/BUG_REGISTER.md` "Campaign fix pass". Still open from this line: shield through body in rolls, elbow through shield, shield facing in swings, tab bar crowding, forge layout, tells as plain boxes] Stabilise: run every suite together on a quiet machine (touch suite's two failures first), fix all failures, then a bug sweep from `docs/BUG_REGISTER.md` open rows (shield through body in rolls, elbow through shield, shield facing in swings, King's Remnant class, Awakened Beast patterns, late-game balance, tab bar crowding, forge layout at 16:9, tells as plain boxes).
6. [open] Full playthrough recording by bot from New Legacy to an ending; watch the contact sheets; fix what breaks. (2026-11-27: done for the first-boss slice only, by touch: `--screen=slice`, sheets in `marketing/slice_pass/`; the rest of the campaign is still to do.)
7. [partly done 2026-11-27: preset checked and privacy reasons set, model textures VRAM-compressed, Performance default on a phone, IOS_BUILD.md extended; the tagged commit and a Mac check remain] iOS readiness: export preset checked against the current project (icons, orientation, bundle id placeholder, privacy reasons), ASTC import for all textures, Performance preset as the device default, a tagged commit named for the owner to build from, `docs/IOS_BUILD.md` quick start verified against that commit.
8. [open] Stale docs brought into line (story bible, character bible, world history, credits).

## Owner decisions made 2026-11-26 (act on these)
- **Animation library: buy the Game Dev Hero packs ($59.97)** — Sword And Shield Animation V3, Two Handed Sword Animation V3, Dual Sword Animation V1 (itch.io, $19.99 each). The owner buys them and supplies the `*_Mixamo.zip` from each. WAITING on the files. When they arrive: unpack under `art/anim_src/gamedevhero/` (git-ignored: the licence forbids redistribution, so never commit the sources), read the licence text and save it to `docs/licenses/`, list the clips, extend `tools/bake_anims.gd` (FBX via `FBXDocument`; Mixamo names need no bone map) and bake: eight directional cuts, combo chains, directional parries, shield blocks high/low, rolls, greatsword and dual sets, hit reactions, finishers. Then replace the IK sword arm with authored full-body clips per direction and give each of the sixteen combos its own chain.
- **iOS:** the owner has a Mac with Xcode and an iPhone; the Apple Developer account is awaiting approval. Building needs a session on that Mac (this cloud container cannot reach it; no folders are shared with it yet). Prepare: `docs/IOS_BUILD.md` exact steps, export presets, icon, launch screen.
- **Female knight voice:** Victoria with the clarity treatment (recorded).

## Decisions waiting on the owner (do not block other work)
- Paid animation library, if the free ones leave gaps (see A13).
- Title: "Hollow Reign" in use; trademark search not done.

## WS5 Narrative and cinematics: the revised Chapter I behind `story_v2` (2026-11-30)
Roadmap step 4 (WS5 part). The switch: `--story_v2` (dev argument, also through `user://dev_args.txt`) or
`Game.settings.story_v2` (requested from WS2, below). New Legacy writes the profile flag `story_v2`; every Phone Test 03
save and every journey without the switch plays Phone Test 03 unchanged (`data/dialogue.json` is byte for byte the same).
- [done] Chapter I script v3 as data: `tools/gen_dialogue.py` → `data/dialogue_v2.json` (+ `docs/DIALOGUE_DATABASE_V2.json`),
  laid over `dialogue.json` by `src/core/story.gd` for a story_v2 profile. 164 spoken ids (70 NEW, 10 CHANGED, 84 KEEP)
  and 2 on screen; each with speaker, voice, subtitle, status, voices still to record and the take it may play
  (checked against `takes.json`: never a take of other words). Checked row by row against the script's table.
- [done] Lyra "Voice" until `lyra_revealed`; the device in the chamber unnamed until `rook_named`; Archive; the letter
  and the records panel as words on screen (`StoryV2.insert`).
- [done] The flow (`src/main.gd`): prologue (new lines, letter, panel, grille, last words) → years (family shots as
  captions) → Who returns (placeholder buttons) → arrival (THE BROKEN CROWN) → door, pod, cradle (placeholder) →
  awakening (new lines, Rook's name, the shield line) → Courtyard (REACH THE KEEP; the winch-house memory at stop 3) →
  Sentinel → waystation (placeholder) → Orren (placeholder) → hub → the close at the sea door → the Blackwood.
- [done] Objectives per unit: `data/quests.json` "chapter1_v2"; journal wording "the Voice"; the Relief Order names
  Hal Brannock (under the switch only).
- [done] `tests/campaign.gd` runs the revised chapter headless from New Legacy to the road to the Blackwood.
- [done] `docs/CHAPTER1_RECORDING_SHEET.md`: 126 takes, 5,234 characters, per voice. Waiting on the owner (listen to
  the picks, approve the recording). Nothing recorded.
- [open] Requests to other workstreams (each owner's call):
  - WS2: a `story_v2` key in `Game.settings` (default false). The four starter blades arrived with `rpg2` (commit
    a3eba1e) on the same ids unit 1.7 already uses (w_rusted_sword, w_dawnline, w_censer_sword, w_starfall); decide
    whether `story_v2` should switch `rpg2` on with it, so the blades carry their names in the revised chapter.
  - WS6: the Settings row (In testing > Revised Chapter I); `src/ui/heir_choice.gd` to replace the placeholder buttons
    (unit 1.7 carries the labels, defaults and each blade's line); an objective line in the HUD and journal reading
    `StoryV2.objective()`; Orren's two talks under Orren rather than Rook in the Lamphouse menu.
  - WS3: call `Companion.on_cue("sky", "courtyard")` at the causeway's high point and `on_cue("memory", "courtyard")`
    behind the winch drum (with its two seconds of picture), and offer RELIEVE HIM over the fallen Sentinel when
    `Companion.cue_pending("relief", "courtyard")` and the Relief Order was found; the waystation and Lamphouse sets.
  - WS1: the Sentinel's 22% phase subtitle; the RELIEVE HIM interaction after his death (`on_cue("relief", ...)`).
  - WS7: record per the sheet once approved, to `assets/audio/vo/ch1/` with `takes.json` keys `ch1/<file>`
    (`tools/vo_designed.py` reads `data/dialogue_v2.json` for those); a `lyra_g1` chain preset; correct the stale
    `takes.json` hash of `orren_intro_03.ogg` (its transcript matches its words).
  - WS4: Orren at 40, the Monarch of concept 02, the pod, the door, the child, youth and partner figures.
- [done 2026-12-02] WS6 delivered (7e4eea3…5e89d14): settings rows for rpg2/story_v2/new_foes, the eight-category
  Armory, Orren's forge services, `HeirChoice` and `ObjectiveLine`, Orren's talks under Orren. Integrated in b3e79d4:
  `_after_years` now opens `HeirChoice` (campaign test drives `HeirChoice.pick`), the road HUD shows the objective,
  the forge uses the public `Game.cost_block`.
- [open] The v2 forge at 16:9 fits by a hair: the tracks need 434 px and the scroll measured 433–461 across runs
  (one full-suite run failed `shop_forge` "v2: they fit without scrolling (434 of 433)"; reruns pass). Find what
  varies above the tracks (likely a wrapping line) and fix the height, or trim the tracks by a few pixels.
- [open] WS3: the remaining Companion cues and RELIEVE HIM (above). WS1: the Sentinel's 22% phase subtitle.
- [done 2026-12-03] Reflection probes on real hardware (RTX, 1080p, six scenes, commit 1f678f1): they render
  correctly, with no lost sunlight on scenery (the lavapipe fault does not occur), and the effect is a modest richer
  reflection on the armour. Decision: keep them as Settings > In testing > Reflection probes for the iPhone, where
  their cost is judged; default stays off until the phone report. Sheet: marketing/probes_rtx/probes_off_on.jpg.
- [done 2026-12-03] Combat before/after on the RTX with sound: marketing/combat_compare/duel_before_after.mp4
  (the Sentinel, Phone Test 03 timing and foes left, revised timing + new enemy behaviour + new animation right).
  The Courtyard road fight the same way, 60 s: marketing/combat_compare/road_before_after.mp4 (both sides' sound mixed).
