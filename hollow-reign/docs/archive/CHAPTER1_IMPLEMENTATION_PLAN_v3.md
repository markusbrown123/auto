# Hollow Reign: Chapter I implementation plan

Version 1, 2026-11-30, for the owner's review. It turns `CHAPTER1_SCRIPT.md` into work. **Nothing here starts until the
owner has approved the canon and the script** (direction sections 20 to 22): no recording, no new models, no spending.
Phone Test 03 is not to be disturbed: the revised chapter is built behind a switch (section 6) and the current
chapter stays playable until the owner signs off.

Abbreviations: **R** reused as is; **C** changed; **N** new. File paths are the ones that exist today.

## 1. Scene by scene

### 1.0 Title and New Legacy
- R: `src/ui/title_screen.gd`, the menu, the theme music start.
- C: `src/main.gd _new_journey`: the order becomes prologue → years → **choice** → arrival → door → awakening (today the
  choice is inside the awakening).

### 1.1 Generation I, beat 1: the road (`src/cine/prologue.gd _beat_road`, `src/cine/high_road.gd`)
- R: the six designed shots, the walker, the card, the opening narration (opening_01 to _06), gen1_open_02/_03 takes.
- C: gen1_open_01 new take; shot 6 dressed as a living court (two guards in the Steward's blue, petitioners on benches,
  banners, braziers: reuse `env_banner`, `env_brazier`, `env_ca_pew`, knight bodies in garrison kit as guards).
- N: the letter insert at the gate: a hand-held folded letter prop, a close-up shot, an on-screen handwritten card (the
  letter text as an image, legible on a phone), Lyra's letter line (no machine processing). A short "take out, read,
  fold, put away" hand animation: the existing reach/hold clips plus a procedural wrist layer, like the sword pickup.
- Approval: whether the letter is voiced (recommended) or text only.

### 1.2 Beat 2: before the throne (`prologue.gd _beat_throne`, `src/world/arena.gd` layout "command")
- R: the hall, the seated Monarch, the cutting pattern, the four recorded exchange lines and gen1_guard_01.
- C: the father takes the helm off mid-hall and puts it back on after "Show the warden to the gate". Until a face
  exists: visor raised, the face kept in shadow by the key light (technical limits, 4.1).
- N: three lines (gen1_sister_01 to _03); a held two-shot on the Monarch's pause; a helm off/on animation (one clip
  each way: check the purchased library first, `docs/ANIMATION_LIBRARY.md`; else a procedural arm-and-helm move).

### 1.3 Beat 3: the Royal Gatekeeper
- R: entirely (the duel, the prompts, the retry).

### 1.4 Beat 4: records, clash, wound (`prologue.gd _beat_records`, `_take_clash`, `_sealed`)
- R: the walk to the panel, gen1_records_01/_02, the playable clash and its cut rule (CLASH_MIN, CLASH_CUTS).
- C: what the story does on the deciding cut: today a guard-break sound, a bell and a fade; now a cutscene (below).
  monarch_restored_01 (recorded) is moved here from `second_fall.gd`.
- N: (1) the Monarch to one knee (a kneel/stagger clip from the library); (2) restoration: the throne ring brightens and
  light runs along floor conduits into the armour's seams (an emission mask on the Monarch's armour plus a light
  travelling along a path; the hall already has guide lines in the floor); (3) the Monarch's thrust (`ss_thrust`,
  slowed) and the father's stagger; the father's gauntlet close-up with a dark wet decal; (4) the records panel cracks
  open: a two-second legible text insert ("WENMERE · CALLOW · STAYNE — CONSIGNED" / "MARREK, LYRA — INTEGRATED");
  (5) the narrow archive door beside the panel with the Marrek mark on the lintel (a decal of the existing emblem);
  (6) the three-note chime (sound design, new; the same asset is reused when Rook wakes).
- Note: the Monarch model in Generation I is the old masked design. The art plan recommends a new bare-faced model
  (its decision 2). The restoration effect should be built so it moves to the new model unchanged (a material mask, not
  baked geometry).

### 1.5 Beat 5: the fall (`prologue.gd _beat_fall`, `src/world/chamber.gd`)
- R: the room, the slab and bars, the alarm light, the walk to the block, gen1_seal_01 to _03, the strike into the
  block, the kneel, the light passing to the cradle, gen1_kneel_02, the emblem, gen1_close_m.
- C: the father walks wounded (a hand-to-side layer, a slower walk, a blood trail decal on the deck); gen1_kneel_01 new
  take; the end of the scene: after the narration, his last line, the hand slipping, the slump against the block, the
  grille's light going out, three seconds held without music.
- N: Lyra's grille in this scene (the chamber already has the grille and its light, "Lyra"): four lines, the voice
  processed heavier and broken (a new processing preset in `tools/vo_designed.py`'s chain); gen1_engine_02 and
  gen1_last_01 for the father; the slump (procedural from the kneel pose, or a library death clip played from the knee).
- Approval: helm off at the death (needs a face) or visor raised.

### 1.6 The years (`src/cine/time_jump.gd`)
- R: the view, the card, the dissolve to the aged fortress, gen1_years_01.
- C: gen1_years_02 new take (longer by about 2 seconds: the push toward the gate should be re-timed to the take).

### 1.7 Who returns (new screen; code moved, not written from nothing)
- C/N: the body and name choice and the blade choice now live in `src/cine/awakening.gd` (`_choose`, `select_body`,
  `select_weapon`, `_select_frames`). Move them into a small screen over the aged fortress view (a new
  `src/ui/heir_choice.gd`), reusing the same Game calls (`Game.choose_blade` and the body/name setters). Labels: "WHO
  RETURNS", "THEIR NAME", "THE BLADE ORREN MADE YOU". Defaults Corran / Elin.
- Data: four new starter blade items (section 2) replacing `basic_swords`.

### 1.8 The arrival (`src/cine/arrival.gd`)
- R: the dusk road, the title, the three shots up the road; gen2_arrive_m_01 (recorded).
- C: the "unchosen, says nothing" branch is no longer used in a new journey: the chosen knight walks, with their blade,
  no shield, and says the line. gen2_arrive_f_01's take is replaced (Father, and the female voice).

### 1.9 The buried door (new)
- N, kept small on purpose:
  - Outside: on the high road's Generation II state (the fallen arc already exists in `highland.gd`), a low metal door
    between two fallen stones (a new simple prop, or `env_road_gate_future` scaled down and half buried), the family
    mark decal, a lamp. The heir removes a gauntlet and lays the hand on the plate; a line of light runs round the hand;
    the door slides into the hill. Three shots.
  - Inside: the existing chamber. **No second passage is built.** The heir enters from the dark on the cradle's foot side
    (the side the camera normally sits on), and a door is heard closing off-screen. This keeps the room as it is.
  - The father's sword in the block (as Generation I left it: the prologue already places it) with an empty pommel.
  - The father in a pod: one of the two `env_fu_pod` props gets a frosted window and a dim shape with a silver gauntlet
    (PROPOSAL; the camera stays on the heir's face). Approval needed.
  - `LAY DOWN YOUR BLADE`: the heir sets their blade into the holder's clamps. Today the holder holds one blade; the
    father's must stand in the slotted block behind it. Two blades on the rack (a staging change in `chamber.gd` and
    `awakening.gd _stand_sword`).
  - The heir lies down (a library lie-down clip, or the get-up clip reversed and slowed), the cage swings over, the
    clamps close; one line (entry_01).
  - The time-lapse: the oculus light cycles dusk → night → day → night over about five seconds (the key light's
    colour and energy animated; no new geometry).

### 1.10 The awakening (`src/cine/awakening.gd`)
- R: the cage, the first breaths, the get-up, awakening_01 to _07, the memory flash, the holder light, `TAKE UP YOUR
  SWORD`, the door that will not open, witness_call_01, `WAKE IT`, the witness discovery lines 02 to 09,
  witness_chamber_01/_02, the door opening, the passage, first_road_01/_02, the dissolve to the hillside.
- C: the in-cradle body choice is removed (the lamp-pulse body change is no longer needed in a new journey); the get-up
  a little less slowed (a night and a day, not years); the shield on the stand becomes the father's round shield
  (`s_round` look with the family mark on the boss); the heir's blade shows a glowing core in the pommel (a small
  emissive mesh attached at the pommel of whatever starter blade was chosen).
- N: awakening_08 to _13, witness_name_01/_02, first_road_03/_04 (12 lines); the chime when Rook wakes; the objective
  UI text "REACH THE KEEP".

### 1.11 The Courtyard road (`src/ui/explore.gd`, `src/world/court_route.gd`, `src/core/companion.gd`)
- R: the whole route, all seven stops, every fight and the lesson, the chests, the winch, the shrine, every record, the
  three secrets, every recorded Lyra and Rook remark listed as KEEP in the script.
- C: courtyard_6_01 new take; rebirth_2_01 played at stop 3 after the memory (a new companion hook "memory"); the
  Relief Order record text; the inner gate beside the Sentinel gets a visible lock-plate with a faint blue light that
  goes dark when he falls (a prop on the existing gate).
- N:
  - **The memory at the winch-house** (stop 3): two seconds of night in red-black from behind the winch drum: a line of
    people walking between hollow soldiers. There are no civilian models in `assets/models`. Cheapest honest option:
    dark silhouettes (existing body meshes under a plain cloth material, unlit but for a red rim) and two hollow
    soldiers; one small figure (a child) looks back. A night grade of the existing courtyard. Approval: whether that is
    good enough until real civilian models exist.
  - courtyard_3_02, courtyard_6_02, the optional sky line (w_courtyard_sky_01, a new optional companion trigger at the
    causeway's high point), the optional relief interaction (`RELIEVE HIM`, only if the Relief Order secret was found)
    and its line.
  - The Sentinel's death: kneel, plant the blade, fist to chest, the light under the plate goes out. A library kneel
    clip plus a procedural arm pose for the salute; the existing ember light (`RouteLife._ember`) turned off on cue.
  - A small brass recorder prop at the Sentinel's collar, from which the Archive's lines are heard (positional audio).
- Data: the 22% phase subtitle (`tools/gen_bosses.py`).

### 1.12 The waystation (new)
- N: the one genuinely new environment in the chapter, kept to one room and one tunnel mouth.
  - A long white hall under the keep: build it in code like the chamber, from the far-future kit (`src/world/future.gd`)
    and the court materials; props reused: `env_ca_pew` (benches), `env_fu_cradle` (quieting couches), `env_bw_cart` on a
    rail (the cart line), `env_fu_core` or a dark-glass panel (the terminal); new small props: numbered collars on hooks,
    a child's shoe, footprints in dust (decals), the "BLACKWOOD HOLDING" inscription.
  - A new cinematic script `src/cine/waystation.gd` in the style of the others: walk in, Rook's light over the room,
    `READ THE RECORD` (Rook docks at the terminal, as the art plan describes), the record text on the glass, eleven
    lines, then the stair.
  - Hook in `src/main.gd` after the Sentinel's victory screen and before `_region_done`.
- Approval: the set (it is new geometry, built in code; no purchase).

### 1.13 The Lamphouse and Orren (`src/ui/sanctuary.gd`, the "sanctuary" arena, KnightStage "forge")
- R: the hub, the walk-in shot pattern (room wide, then over the shoulder to Orren), the forge and shop screens,
  orren_intro_03 and orren_idle_01, the Rook topics marked KEEP, the region card.
- C: `_greet` no longer plays rebirth lines after deaths; sanctuary_return_01/_02 are not played; orren_intro_01 (trim)
  and orren_intro_02 (new take); the hub is dressed as the Lamphouse (the lamp in its niche with Lyra's light, the sea
  window, the sea stair, Orren's bench with a cup for Rook, per the art plan); three Rook topic lines re-recorded;
  "Coming Back" removed from the topic list.
- N: the reunion (orren_meet_01 to _10: Orren turns, puts the hammer down, takes the sword, looks at the core), the lamp
  brightening on Lyra's line, the closing exchange at the sea door (chapter1_close_01 and rebirth_5_01), the objective
  "THE BLACKWOOD · FIND THE HOLDING", the optional Orren talk "The Warden" (a new entry in the sanctuary topics with
  Orren as a speaker).
- Model: the art plan's younger Orren (about 40) is needed for this scene to match the canon; the present
  `merchant_v1` (about 65) becomes Generation III's Orren. Approval and concept round first (art plan decision 6).

### 1.14 Defeat
- R: the retry screen. C: `src/ui/sanctuary.gd _greet` death greetings removed (above).

## 2. Data changes (all through the generators named in CLAUDE.md where one exists)
| File | Change |
|---|---|
| `tools/gen_dialogue.py` → `data/dialogue.json`, `docs/DIALOGUE_DATABASE.json` | 51 new lines and 10 revised (each `recorded: false` until a take of the new words exists, using the existing hash check); scenes for the new beats; display names: "The Witness" → "Rook", "The Archivist" → "Archive", Lyra shown as "Voice" until a story flag set in the Cathedral (needs a small change in `src/core/story.gd` where names are looked up); retire gen1_close_f, sanctuary_return, w_talk_return and the four death greetings from Chapter I; the stale Sentinel comment corrected |
| `tools/gen_bosses.py` → `data/bosses.json` | ashen_sentinel phase subtitle at 22% |
| `tools/gen_equipment.py` → `data/equipment.json`, plus `data/items.json` | four starter blades (new ids, the existing four models, Orren's plain finish, a core socket in the pommel); `basic_swords` points at them; w_rusted_sword renamed "The Warden's Blade" and removed from the player's start; the father's round shield as the starting shield |
| `tools/gen_regions.py` → `data/generations.json` | Generation I relation "Father" for both bodies; kin "-2" "Grandfather" for both; Generation I's sword fixed to the Warden's Blade (`src/cine/prologue.gd inherited_sword()` stops following the profile) |
| `data/quests.json` | "The Relief of the Gate" text; quest givers shown as "the Voice" until the Cathedral flag |
| `tools/gen_secrets.py` → `data/secrets.json` | the Relief Order's found text names Sergeant Hal Brannock and his term of one winter (its line, sx_cy_loose_stone_01, is KEEP) |

## 3. Lines to record, by voice
Only after the owner approves the script, and in the order of section 7. Every take uses the line's own delivery
direction as its tag, as the cast lines were recorded (`tools/vo_designed.py`). Characters are the spoken words, which
is what the plan bills. Totals: **79 takes, 3,520 characters** (69 new lines, 10 revised), of which 656 characters are
optional lines; plus the female knight's 9 KEEP lines (198 characters) once she is cast. On the owner's ElevenLabs plan
(51,710 characters a month) this is about 7 percent of one month.

Recording notes:
- **Taren** and the **male heir** both use designed voice D today (open decision 17 in the bible). Record Taren's four
  lines only after that decision.
- **Female heir**: blocked until the female knight's voice is chosen (candidate D). Record all 28 of her Chapter I lines
  together then (the 18 new, the revised arrival line and the 9 KEEP lines), so her chapter is one voice.
- **Lyra**: gen1_letter_01 is processed without the machine edge; gen1_engine_01, _03, _04 with a heavier, broken edge
  (a new preset); all her other lines with the approved stronger edge.
- **Orren**: the brogue tag (`text_prefix`) as recorded before; check each take by transcription for doubled readings
  (two earlier brogue takes said their line twice). Try trimming orren_intro_01 from its existing take first.
- **Archive**: the same voice and settings as sentinel_memory_01/_02.

#### Narrator (designed C)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| REVISE | gen1_open_01 | A steward was left to keep their machines running. | 50 | slow, grave |  |
| REVISE | gen1_kneel_01 | He could not end the Monarch. So he chose what his death would leave behind. | 76 | grave, plain; no rise |  |
| REVISE | gen1_years_02 | The machine would give what he left only to a grown heir. Now the child is grown, and climbs the same road. | 107 | measured; near whisper on 'the same road' |  |
| | | **Total** | **233** | | |

#### Monarch (designed B)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | gen1_sister_02 | She was clever. Clever people find the edges of things. | 55 | almost regret; then nothing |  |
| | | **Total** | **55** | | |

#### Taren (male knight D)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | gen1_sister_01 | And my sister. Lyra Marrek. Your record says she died in your lower works. | 74 | lower; this is why he came |  |
| NEW | gen1_sister_03 | Where is she? | 13 | quiet, very hard |  |
| NEW | gen1_engine_02 | ...You're alive. | 16 | disbelief; the first relief and the worst |  |
| NEW | gen1_last_01 | Tell them I'll be late home. | 28 | the last breath; gentle, to her and to no one |  |
| | | **Total** | **131** | | |

#### Heir (male D; female undecided)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| REVISE | gen2_arrive_f_01 (female only) | I know where you died, Father. I would know why. | 48 | low, to the gate |  |
| NEW | entry_01 | Orren said it would be cold. | 28 | to themself, a breath of humour against fear |  |
| NEW | awakening_08 | He was here. All this time. | 27 | quiet |  |
| NEW | awakening_10 | Why are you helping me? | 23 | still wary |  |
| NEW | witness_name_01 | Have you a name? | 16 | a little thrown |  |
| NEW | first_road_03 | There's a keep out there. He saw people taken into it. | 54 | slowly; the memory surfacing as they speak |  |
| NEW | courtyard_3_02 | He hid here. They walked them past in a line. Nobody fought. | 60 | quiet, shaken |  |
| NEW | courtyard_6_02 | The station's behind him. He was standing there then, too. | 58 | low; the father's memory |  |
| NEW | sentinel_relief_01 | Sergeant. You're relieved. | 26 | plain; no ceremony in the voice | optional |
| NEW | station_03 | The villages he asked about. | 28 | barely aloud |  |
| NEW | station_06 | Then some of them could still be alive. | 39 | a decision, not a hope |  |
| NEW | station_09 | And whoever sends them? | 23 | cold |  |
| NEW | station_12 | Orren. | 6 | relief cracking through |  |
| NEW | orren_meet_02 | Mostly. | 7 | the first easy word in the chapter |  |
| NEW | orren_meet_05 | Her. The voice. Who is she? | 27 | sharp |  |
| NEW | orren_meet_09 | Harrowby's people were sent to the Blackwood. | 45 | flat, already moving on |  |
| NEW | chapter1_close_01 | Harrowby first. Then him. | 25 | low, certain |  |
| NEW | orren_talk_warden_01 | What was he like? Not the stories. | 34 | quiet | optional |
| NEW | orren_talk_warden_03 | He left me with your da for a fortnight. | 40 | not a complaint; a fact they have carried | optional |
| | | **Total** | **614** | | |

#### Lyra (designed B, machine edge)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | gen1_letter_01 | Taren. They aren't moving the villages. They're taking them. Don't come here. | 77 | her own voice, no machine; written in a hurry, frightened and trying not to be; subtitle speaker "Letter" |  |
| NEW | gen1_engine_01 | Taren. | 6 | the machine edge heavy and broken, as if through water; barely a voice |  |
| NEW | gen1_engine_03 | Not the way you mean. The sword. Put it in the block. | 53 | urgent; holding herself together |  |
| NEW | gen1_engine_04 | It will keep what you know. For your child. | 43 | breaking on 'child' |  |
| NEW | awakening_09 | What he knew, and how he fought. Pieces of what he saw. Not him. | 64 | careful, kind; she has thought about how to say this |  |
| NEW | awakening_11 | He asked me to. | 15 | a beat before; the truth, not all of it |  |
| NEW | awakening_12 | His blade gave yours its core. | 30 | gentle |  |
| NEW | awakening_13 | That was his, too. | 18 | quiet |  |
| NEW | first_road_04 | The station under it. That's where he was going. It's the only way out, too. | 76 | plain |  |
| REVISE | courtyard_6_01 | He is still at his post. Nobody ever told him the war was over. | 63 | sad |  |
| NEW | station_05 | Eleven days. They're still doing it. | 36 | shaken; the steadiness goes out of her |  |
| NEW | station_07 | If they are, they're in the Blackwood. | 38 | recovering; precise again |  |
| NEW | station_10 | Every road in this kingdom ends at him. Start with the forest. | 62 | firm; she means both halves |  |
| NEW | station_11 | There's a stair at the back. Someone's been waiting at the bottom of it. | 72 | warm, a smile in it |  |
| NEW | orren_meet_07 | Thank you, Orren. | 17 | soft; from the lamp, not the air |  |
| | | **Total** | **670** | | |

#### Rook (designed C)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | witness_name_02 | Rook. That much they left me. | 29 | light, with something under it |  |
| NEW | w_courtyard_sky_01 | Still the same sky. I'd hoped someone would have done something about that. | 75 | dry; then he looks up a moment too long | optional |
| NEW | station_01 | A waystation. People came in at that end, and went on by cart. | 62 | quiet; for once nothing clever |  |
| NEW | station_08 | The old royal forest. I know the road, and I've never liked it. | 63 | dry, low |  |
| REVISE | w_talk_lyra_01 | Our voice in the walls says she has waited a very long time. Ask her how she knows how long. | 92 | needling | optional |
| REVISE | w_talk_smith_02 | Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart. | 89 | approving | optional |
| REVISE | w_talk_smith_03 | I should like him, if he would stop looking at my seam. | 55 | dry | optional |
| | | **Total** | **465** | | |

#### Archive (Knox)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | station_02 | Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding. | 108 | the same clerk; no weight on anything |  |
| NEW | station_04 | Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago. | 78 | the same |  |
| | | **Total** | **186** | | |

#### Orren (Barrett, brogue)

| Tag | Id | Line | Chars | Delivery | |
|---|---|---|---|---|---|
| NEW | orren_meet_01 | Look at you. Still in one piece. | 32 | gruff; the relief gets out anyway, half a laugh |  |
| REVISE | orren_intro_01 | Come here. Let's see what you've brought me. | 44 | a craftsman sizing up a job, to hide everything else |  |
| NEW | orren_meet_03 | That's his core. In the blade I made you. | 41 | quiet; the joke gone |  |
| REVISE | orren_intro_02 | That core's older than my whole line. Mind you don't drop it. | 61 | dry; 'Mind you' a plain warning, not a joke |  |
| NEW | orren_meet_04 | Twenty-two years mending that thing for her. You'd better have come out right. | 78 | back to gruff; 'for her' slips out |  |
| NEW | orren_meet_06 | Someone who asked to tell you herself. I gave my word. | 54 | steady, not unkind; he does not like it |  |
| NEW | orren_meet_08 | Aye. Don't leave it too long. | 29 | to the lamp, gruff; an old argument |  |
| NEW | orren_meet_10 | Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair. | 116 | practical, worried, hiding it |  |
| NEW | orren_talk_warden_02 | Late for everything but a fight. He'd bring me broken things and say they'd do better with me. | 94 | fond | optional |
| NEW | orren_talk_warden_04 | Aye. My ma kept your place at the table for a year. | 51 | gently; then back to the work | optional |
| | | **Total** | **600** | | |

The heir table lists each line once; record it for both bodies. Male total 566 characters; female 614 (it includes the
revised arrival line, which the male does not need).

## 4. Technical limits
### 4.1 Faces, eyes and lip sync
- The knights are helmeted and today have no faces built for close-ups. The script asks for helm-off moments (Taren
  before the Monarch and at his death; the heir lying down in the cradle and meeting Orren). The Godot build has no
  facial animation or lip-sync system, and the art plan recommends that believable faces arrive with the Unreal
  prototype (MetaHuman, free) rather than being commissioned now (art plan decision 3).
- **Fallback for Phone Test 03 and any Godot render of the revised chapter:** helms stay on; where the script says the
  helm comes off, the visor is raised and the face is kept in shadow by the key light, and the moment is carried by the
  body (the hand to the side, the kneel, the slump, the hand on the pod's glass). The script is written so that every
  helm-off line also works with the helm on.
- **Orren and the Monarch are bare-faced in every scene.** Both need faces in Chapter I: Orren's reunion is the
  representative conversation the direction asks to be made excellent first, and the Monarch speaks four lines face
  to the camera. Until real heads exist: frame Orren mostly in three-quarter and over the shoulder, his face lit from
  the forge and partly hidden by the work; the Monarch from below and at a distance, with his stillness doing the work.
  No lip sync is attempted on placeholder heads (a moving jaw on a bad face is worse than a still one).
- Eye lines: the existing look-at layer (Awakening's `_look`) can point heads at the speaker; use it everywhere a
  character listens.
### 4.2 Lyra's and Rook's visual reveals
- Chapter I needs neither: Lyra is a light behind a grille, in the Lamphouse lamp and in the Generation I chamber; Rook
  is the mote. Both already exist.
- The letter's handwriting and the records panel are text inserts on a phone screen: keep them short (two lines), large
  and on screen long enough to read twice (about 2.5 to 3 seconds), and repeat them in the journal so nobody misses them.
- Lyra's first face (the Cathedral recordings) and Rook's projected man (the confession) are later chapters; their
  concepts belong to the art plan's concept round.
### 4.3 Other limits
- No civilian models exist (the winch-house memory, the court of petitioners). Silhouettes or garrison bodies in plain
  cloth are the fallback; real villagers need models (a later purchase decision).
- The Monarch model in Generation I is the old masked design until the art plan's replacement exists.
- Timing: every scene waits on its lines (`Story.play` and `_until`). Text-only lines run on subtitle timing until
  recorded, so shot lengths change again when takes arrive. Time the shots on the recorded takes, not on the text.
- Old saves: a profile that already chose its knight in the cradle, or found Rook under the plinth, must keep working
  (`witness_discovery` fallback, `Prologue.body()`'s old-save branch). The new flow applies to new journeys only.
- The female knight's voice is undecided, so a full female playthrough of the revised chapter cannot be recorded until
  she is cast.
- Performance: the waystation is a new room and the only new streamed section; it must meet the Courtyard's budget
  (`docs/PERFORMANCE_REPORT.md`). Nothing about iPhone performance can be claimed until it runs on the device.

## 5. What needs the owner's approval (before the work it blocks)
| # | Decision | Blocks |
|---|---|---|
| 1 | The canon, timeline, character bible and this script | everything below |
| 2 | Proposed names (`STORY_BIBLE.md`, open decisions 1 and 2) | text in data; any recording that says a name (gen1_sister_01, the Relief Order) |
| 3 | The father's voice: D, as recorded, or a separate cast (bible decision 17) | Taren's four new lines |
| 4 | The female knight's voice (candidate D) | all female heir takes |
| 5 | Recording the 79 takes (3,520 characters on the owner's plan) | stream H |
| 6 | The father's body in the pod, or not shown (bible decision 9) | the door scene dressing |
| 7 | Lyra named in Generation I (bible decision 10) | gen1_sister_01 wording, the panel text |
| 8 | Silhouettes for the winch-house memory until civilian models exist | stream E's memory beat |
| 9 | The waystation set, built in code (no purchase) | stream F |
| 10 | The younger Orren model and the new Monarch (art plan decisions 2 and 6; concept round first) | final quality of 1.2, 1.4 and 1.13 (the work can proceed with the present models) |
| 11 | Helm-off fallback (visor raised) for Phone Test 03 renders | how 1.2, 1.5, 1.9, 1.13 are staged |
| 12 | Starter blade names and the treatment of the duplicates (`STORY_COMPARISON.md` section 4) | data stream A2 |

## 6. Risks, and keeping Phone Test 03 safe
- **Phone Test 03 must not be disturbed** (direction section 20). Build the revised chapter behind a profile flag
  (`story_v2`, set by New Legacy only when a dev argument or a settings switch asks for it) so the current chapter stays
  the default until the owner signs off. Every changed scene keeps its present path for the old flow. Do not run full
  rebuilds for it; use the scene-only dev starts (`--screen=cine`, `--demo`, the prologue's `start_beat`, the
  awakening's `start_at`).
- **Scope:** the waystation, the door and the reunion are the three new pieces; everything else is changes to working
  scenes. Hold the line at that.
- **Script churn after recording:** record only after approval, scene by scene, and re-time shots on the takes. Lines
  marked `recorded: false` play as subtitles, so nothing breaks while takes are missing.
- **Voice consistency:** new takes in an approved designed voice may not match takes recorded days earlier in tone or
  pace. Listen to each new line beside its neighbours; re-record a whole short scene rather than mix (cheap: the scenes
  are short).
- **Unreal comparison** (CLAUDE.md, engine direction): keep the work in data, timing and assets wherever possible; the
  restoration effect, the time-lapse and the inserts are material and light changes that port directly.
- **Save migration:** the new fields (the Cathedral reveal flag, the relief flag, the new starter blade ids) need
  defaults for old profiles; `tests/` must cover a profile from before the change.
- **Text reveals on a phone:** the panel and the letter must be readable at iPhone size; check on the device, not on a
  desktop capture.
- **The male father and son share a voice** until decision 3; if the owner keeps it, say so in the voice bible so nobody
  "fixes" it later.

## 7. Order of work, so streams can run in parallel without touching the same files
Each stream owns its files. A stream that needs a change in another stream's file asks that stream's owner. `src/main.gd`
is owned by stream C only; others give it a function to call.

| Stream | Owns (files) | Work | Can start | Depends on |
|---|---|---|---|---|
| **A1 Dialogue** | `tools/gen_dialogue.py`, `data/dialogue.json`, `docs/DIALOGUE_DATABASE.json`, `src/core/story.gd` (name lookup only), `src/core/companion.gd` | all lines, scenes, names, the "Voice" flag, the new companion hooks (memory, sky, station), retired lines | after approval 1 | nothing; everyone else reads its scene ids, so it goes first (one day) |
| **A2 Content data** | `tools/gen_bosses.py`, `tools/gen_equipment.py`, `tools/gen_regions.py`, `tools/gen_secrets.py`, `data/quests.json`, `data/lore.json`, `data/items.json` | phase text, starter blades, the Warden's Blade, the father's shield, relations, quest and secret texts | after approvals 1, 2, 12 | nothing |
| **B Generation I** | `src/cine/prologue.gd`, `src/cine/high_road.gd`, `src/world/arena.gd` (the command layout only) | sections 1.1 to 1.5 | after A1 | A1 (scene ids), A2 (the Warden's Blade) |
| **C Flow, choice, arrival, door** | `src/main.gd`, `src/cine/time_jump.gd`, `src/cine/arrival.gd`, new `src/ui/heir_choice.gd`, `src/world/highland.gd` (the door prop) | sections 1.0, 1.6 to 1.9 outside the chamber; the `story_v2` switch; wiring of the waystation and the reunion | after A1 | A1; D for the hand-off into the chamber |
| **D Chamber** | `src/cine/awakening.gd`, `src/world/chamber.gd` | the inside of 1.9 (entry, pod, two blades, lying down, time-lapse) and 1.10 | after A1 | A1, A2 (blades and shield) |
| **E Courtyard** | `src/ui/explore.gd`, `src/world/court_route.gd`, `src/world/route_life.gd`, `src/combat/duel.gd` (the Sentinel's death staging and recorder only), `data/dressing_courtyard.json` | section 1.11 | after A1 | A1 |
| **F Waystation** | new `src/world/waystation.gd`, new `src/cine/waystation.gd` | section 1.12 | after approval 9 | A1; C wires it into main.gd |
| **G Lamphouse** | `src/ui/sanctuary.gd`, the sanctuary arena entry in `src/world/arena.gd` (coordinate with B: different layout functions in the same file, so one at a time, or B lands first) | section 1.13 | after A1 | A1; C wires the close |
| **H Recording** | `tools/vo_designed.py`, new `tools/vo_designed_lines_ch1.json`, `assets/audio/vo/`, `art/vo_designed/` | section 3, one voice at a time, never two speech jobs at once | after approvals 3, 4, 5 | A1 (final text) |
| **I Tests and checks** | `tests/` | dialogue ids exist for every Story.play; no Sentinel line; no death-greeting line in Chapter I; old-profile migration; the new flow on both bodies | alongside A1 | each stream adds its own test |

Suggested sequence: A1 and A2 first (about a day); then B, C, D, E, F, G in parallel (B and G take turns in
`arena.gd`); H as soon as approvals 3 to 5 arrive, voice by voice; then one integration pass by C, `tools/check.sh` and
`tools/test.sh`, then low-resolution clips of each changed scene for review (CLAUDE.md verification workflow), then the
direction's representative pieces first: **the Orren reunion** (one excellent conversation) and **the buried door and
the cradle** (one excellent environmental interaction), reviewed in real footage before the rest is polished.

Renders stay serialised (`flock -o /tmp/hr_render.lock`). No stream runs a full playthrough until the integration pass.
