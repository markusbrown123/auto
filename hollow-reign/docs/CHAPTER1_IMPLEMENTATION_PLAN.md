# Hollow Reign: Chapter I implementation plan

Version 2, 2026-11-30 (story revision 3). It turns `CHAPTER1_SCRIPT.md` (version 3) into work for **Phone Test 04**.
The canon and every story decision are settled (`docs/OWNER_DECISIONS_2026-11-30.md`); the voice picks are in
`docs/VOICE_SELECTION.md`. Phone Test 03 is not to be disturbed: it keeps the current story, and the revised chapter is
built behind a switch (section 6). No recording happens until the owner has listened to the voice picks; no new models
or spending beyond approved budgets. The version before this revision is `docs/archive/CHAPTER1_IMPLEMENTATION_PLAN_v3.md`.

Abbreviations: **R** reused as is; **C** changed; **N** new. File paths are the ones that exist today.

## 1. Scene by scene

### 1.0 Title and New Legacy
- R: `src/ui/title_screen.gd`, the menu, the theme music start.
- C: `src/main.gd _new_journey`: the order becomes prologue → years → **choice** → arrival → door → awakening (today the
  choice is inside the awakening).

### 1.1 Generation I, beat 1: the road (`src/cine/prologue.gd _beat_road`, `src/cine/high_road.gd`)
- R: the six designed shots, the walker, the card, opening_01 to _06, gen1_open_02/_03.
- C: gen1_open_01 new take; shot 6 dressed as a living court (two guards in the Steward's blue, petitioners on benches,
  banners, braziers: reuse `env_banner`, `env_brazier`, `env_ca_pew`, garrison bodies as guards); the fortress dressed
  toward the settled design (art plan 1.8) only where it is data or layout.
- N: the letter insert at the gate: a hand-held folded letter prop, a close-up, an on-screen handwritten card (the
  letter text as an image, legible on a phone for about three seconds and repeated in the journal). **Unvoiced** (owner
  decision 29): no recording. A short "take out, read, fold, put away" hand animation: the existing reach/hold clips plus
  a procedural wrist layer, like the sword pickup.

### 1.2 Beat 2: before the throne (`prologue.gd _beat_throne`, `src/world/arena.gd` layout "command")
- R: the hall, the seated Monarch, the cutting pattern, gen1_throne_01 to _04 and gen1_guard_01 (Taren's lines keep
  their male D takes in every playthrough; the female takes are retired).
- C: the father takes the helm off mid-hall and puts it back on after "Show the warden to the gate" (owner A2: visor
  raised, face in shadow, until a convincing head exists).
- N: four lines (gen1_monarch_01, gen1_sister_01 to _03); a held two-shot on the Monarch's pause and on the unanswered
  "Where is she?"; a helm off/on animation (check the purchased library first, `docs/ANIMATION_LIBRARY.md`).

### 1.3 Beat 3: the Royal Gatekeeper
- R: entirely (the duel, the prompts, the retry).

### 1.4 Beat 4: records, clash, wound (`prologue.gd _beat_records`, `_take_clash`, `_sealed`)
- R: the walk to the panel, gen1_records_01/_02, the playable clash and its cut rule (CLASH_MIN, CLASH_CUTS).
- C: on the deciding cut, a cutscene instead of a guard-break sound, a bell and a fade. monarch_restored_01 (recorded)
  is moved here from `second_fall.gd`.
- N: (1) the Monarch to one knee (library kneel/stagger); (2) restoration: the throne ring brightens and light runs
  along floor conduits into the armour's seams and the seams at jaw and hands (an emission mask plus a light travelling
  along a path); (3) the thrust (`ss_thrust`, slowed), the father's stagger, the gauntlet close-up with a dark wet
  decal; (4) the records panel cracks open: a three-second text insert ("WENMERE · CALLOW · STAYNE — CONSIGNED" /
  "LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED"); (5) the narrow door beside the panel with the Marrek mark (a decal of the
  existing emblem); (6) the three-note chime (new sound; reused when Rook wakes).
- Model: the Monarch is replaced by concept 02 (bare-faced, gaunt, ivory and gold; art plan 2.8). Until that model
  exists the old one stands in; build the restoration as a material mask so it moves to the new model unchanged.

### 1.5 Beat 5: the fall (`prologue.gd _beat_fall`, `src/world/chamber.gd`)
- R: the room, the slab and bars, the alarm light, the walk to the block, gen1_seal_01 to _03, the strike into the
  block, the kneel, the light passing to the cradle, gen1_kneel_02, the emblem, gen1_close_m.
- C: the father walks wounded (a hand-to-side layer, a slower walk, a blood trail decal); gen1_kneel_01 new take; after
  the narration, his last line, the hand slipping, the slump against the block, the grille's light going out, three
  seconds held without music.
- N: Lyra's grille lines gen1_engine_01, _03, _04 with a heavier, broken machine edge (a new preset in
  `tools/vo_designed.py`'s chain); Taren's gen1_engine_02, _05 and gen1_last_01 in male voice D; the bare hand closing
  on the grip; the light climbing into the pommel; the slump (procedural from the kneel pose, or a library death clip
  played from the knee).

### 1.6 The years (`src/cine/time_jump.gd`)
- R: the view, the card, the dissolve to the aged fortress, gen1_years_01.
- C: gen1_years_02 new take ("...to no one under thirty. Now the child is thirty..."; re-time the push to the take).
- N: the three wordless family shots (`TIMELINE.md` 10.4): the child of eight at the forge door with the empty place at
  the table; the youth of eighteen at drill on the beach, young Orren watching; the heir at thirty at the door with the
  partner and a child of five. Needs a child figure, a youth figure and the partner (no civilian models exist; section
  4.3): until real ones exist, silhouettes against the door light and the dawn, which suits the shots.

### 1.7 Who returns (new screen; code moved, not written from nothing)
- C/N: the body, name and blade choices now live in `src/cine/awakening.gd` (`_choose`, `select_body`,
  `select_weapon`, `_select_frames`). Move them into a small screen over the aged fortress (a new
  `src/ui/heir_choice.gd`), reusing the same Game calls. Labels: "WHO RETURNS", "THEIR NAME", "THE BLADE ORREN MADE
  YOU". Defaults Corran / Elin. The same screen serves Generation III after the second jump (defaults Ansel / Neve).
- Each blade card shows its name, role and Orren's line (script section 7; `STORY_BIBLE.md` 3.3). Each pommel shows a
  pale, unlit core.

### 1.8 The arrival (`src/cine/arrival.gd`)
- R: the dusk road, the title, the three shots up the road.
- C: the chosen knight walks, with their blade, no shield, and says the line. The chapter card "THE BROKEN CROWN" in
  Generation I's card style. gen2_arrive_m_01 is re-recorded in Corran's voice E; gen2_arrive_f_01 ("Father") in Elin's
  female voice D.

### 1.9 The buried door, the father, the cradle (new)
- N, kept small on purpose:
  - Outside: on the high road's Generation II state (the fallen arc already exists in `highland.gd`), a low metal door
    under a roof of fallen stone, the turf cut back, the family mark decal, a lamp. The heir removes a gauntlet and lays
    the hand on the plate; a line of light runs round the hand; the door slides into the hill. Three shots.
  - Inside: the existing chamber. **No second passage is built.** The heir enters from the dark on the cradle's foot
    side, and a door is heard closing off-screen.
  - **The father's sword in the block, its core in the pommel, dim** (the house core never leaves it): dust, two notches
    near the hilt, dried blood along the fuller, a scorched ring at the block, and the print of a bare right hand on the
    grip (decals on the prologue's sword). The heir lays their bare hand over the print.
  - **The father in a pod** (owner decision 9): one of the two `env_fu_pod` props gets a frosted window with a lamp that
    stays dark, the heir's hand wiping the frost, a still grey face with frost on the lashes, folded hands, a bare right
    hand. The camera stays on the heir; their breath fogs the glass (a small particle puff) and nothing behind it does.
    Until a convincing head exists (owner A1, A2), the face stays behind the frost and the gauntlet and folded hands
    carry the shot.
  - `LAY DOWN YOUR BLADE`: the heir's blade goes into the holder's clamps, the father's stays in the block behind it
    (a staging change in `chamber.gd` and `awakening.gd _stand_sword`).
  - The heir lies down (a library lie-down clip, or the get-up reversed and slowed), the cage swings over; entry_01.
  - The time-lapse: the oculus light cycles dusk → night → day → night over about five seconds; a band of light passes
    over the cradle through the night; through the day light runs from the father's pommel along the block into the
    heir's blade and the cradle (key light animation and two light paths; no new geometry).

### 1.10 The awakening (`src/cine/awakening.gd`)
- R: the cage, the first breaths, the get-up, awakening_01 to _07, the memory flash, the holder light, `TAKE UP YOUR
  SWORD`, the door that will not open, witness_call_01, `WAKE IT`, witness_discovery_02 to _09, witness_chamber_01/_02,
  the door opening, the passage, first_road_01/_02, the dissolve to the hillside.
- C: the in-cradle body choice is removed in a new journey; the get-up a little less slowed; the shield on the stand
  becomes the father's round shield (`s_round` look with the family mark on the boss); the heir's blade shows a glowing
  core in the pommel (a small emissive mesh at the pommel of whichever starter blade was chosen).
- N: awakening_08 to _20, witness_name_01 to _04, first_road_03/_04; a look toward the pod on awakening_10; held
  silences after awakening_12 and _18 (timed, not filled); the chime when Rook wakes; the objective "REACH THE KEEP".

### 1.11 The Courtyard road (`src/ui/explore.gd`, `src/world/court_route.gd`, `src/core/companion.gd`)
- R: the whole route, all seven stops, every fight and the lesson, the chests, the winch, the shrine, every record, the
  three secrets, every Lyra and Rook remark marked KEEP in the script.
- C: courtyard_6_01 new take; rebirth_2_01 played at stop 3 after the memory (a new companion hook "memory"); the Relief
  Order record text; the inner gate gets a visible lock-plate with a faint blue light that goes dark when the Sentinel
  falls.
- N:
  - **The memory at the winch-house** (stop 3): two seconds of red-black night from behind the winch drum: a line of
    people walking between hollow soldiers; one small figure looks back; Taren's gauntlet in the foreground. Dark
    silhouettes (existing body meshes under a plain cloth material, unlit but for a red rim) until civilian models exist.
  - courtyard_3_02, courtyard_6_02, the optional sky line (a new optional companion trigger at the causeway's high
    point), the optional `RELIEVE HIM` interaction and its line.
  - The Sentinel's death: kneel, plant the blade, fist to chest, the visor lens goes out (the existing ember light
    turned off on cue). The Sentinel's look moves toward concept 14 made bulkier (owner A4): a shader re-read of the
    existing model now, a new model later.
  - A small brass recorder prop at the Sentinel's collar, from which the Archive's lines are heard.
- Data: the 22% phase subtitle (`tools/gen_bosses.py`).

### 1.12 The waystation (new)
- N: the one genuinely new environment in the chapter, kept to one room and one tunnel mouth.
  - A long pale hall under the keep, clerestory light in bars: built in code from the Courtyard's stone kit
    (`court_route.gd` materials) with props reused: `env_ca_pew` (benches), `env_fu_cradle` (couches with a ring of
    needles), `env_bw_cart` on a rail, a dark-glass panel (the terminal); new small props: numbered collars on hooks, a
    child's shoe (it is picked up and set down: one hand pose), stacked luggage with tags, footprints in dust (decals),
    the "BLACKWOOD HOLDING" inscription.
  - A new cinematic script `src/cine/waystation.gd` in the style of the others: walk in, Rook's light over the room,
    `READ THE RECORD` (Rook docks at the terminal), the record text on the glass, fourteen lines, the shoe, the stair.
  - Hook in `src/main.gd` after the Sentinel's victory screen and before `_region_done`.

### 1.13 The Lamphouse and Orren (`src/ui/sanctuary.gd`, the "sanctuary" arena, KnightStage "forge")
- R: the hub, the walk-in shot pattern (room wide, then over the heir's shoulder to Orren), the forge and shop screens,
  orren_intro_03 and orren_idle_01, the Rook topics marked KEEP, the region card.
- C: `_greet` no longer plays death greetings; sanctuary_return_01/_02 are not played; orren_intro_01 and orren_intro_02
  new takes; the hub dressed as the Lamphouse (the lamp in its niche with Lyra's light, the sea window, the sea stair,
  the kettle and cot, Orren's bench with a cup for Rook; art plan 3.6); three Rook topic lines re-recorded; "Coming
  Back" removed.
- N: the reunion (orren_meet_01 to _12: Orren does not turn round, then does, puts the hammer down, takes the sword,
  looks at the core; the heir turns to the lamp; the lamp brightens on Lyra's two lines); the closing exchange at the
  sea door (chapter1_close_01, rebirth_5_01, chapter1_close_02); the objective "THE BLACKWOOD · FIND THE HOLDING"; the
  optional Orren talks "The Warden" and "The Luck of the House" (new sanctuary topics with Orren as a speaker).
- Model: Orren at 40 (concept 05) is needed for this scene; the present `merchant_v1` (about 65) becomes Generation
  III's Orren.

### 1.14 Defeat
- R: the retry screen. C: `src/ui/sanctuary.gd _greet` death greetings removed (above).

## 2. Data changes (Phone Test 04 only; all through the generators named in CLAUDE.md where one exists)
None of these is made while Phone Test 03 is open: the build keeps its data until the `story_v2` switch work begins.
| File | Change |
|---|---|
| `tools/gen_dialogue.py` → `data/dialogue.json`, `docs/DIALOGUE_DATABASE.json` | the 70 NEW and 9 CHANGED lines of the script's **Lines to record** table (each `recorded: false` until a take of the new words exists, using the existing hash check); scenes for the new beats; display names "The Witness" → "Rook", "The Archivist" → "Archive", Lyra shown as "Voice" until a story flag set in the Cathedral (a small change in `src/core/story.gd`); Taren's lines given their own speaker so they always play the male D take; retire gen1_close_f, sanctuary_return, w_talk_return and the four death greetings from Chapter I; the stale Sentinel comment corrected |
| `tools/gen_bosses.py` → `data/bosses.json` | ashen_sentinel phase subtitle at 22% |
| `tools/gen_equipment.py` → `data/equipment.json`, plus `data/items.json` | the four starter blades **Hearthsteel, Tidewater, Forge-Black, Long Watch** (new ids on the existing four models and roles: balanced, light, heavy, precision; Orren's finishes per `STORY_BIBLE.md` 3.3; a core socket in the pommel); `basic_swords` points at them; w_rusted_sword renamed "The Warden's Blade" and removed from the player's start; the father's round shield ("Taren's Round") as the starting shield; the later rewards Ashbrand, Silver Vow and Veilcutter given their own finish |
| `tools/gen_regions.py` → `data/generations.json` | Generation I relation "Father" for both bodies; kin "-2" "Grandfather" for both; Generation I's sword fixed to the Warden's Blade (`src/cine/prologue.gd inherited_sword()` stops following the profile) |
| `data/quests.json` | "The Relief of the Gate" text; quest givers shown as "the Voice" until the Cathedral flag |
| `tools/gen_secrets.py` → `data/secrets.json` | the Relief Order's found text names Sergeant Hal Brannock and his term of one winter |

## 3. Lines to record, by voice
**The per-line list is the "Lines to record" table at the end of `CHAPTER1_SCRIPT.md`**: one table, generated from the
script against `data/dialogue.json`, so it cannot drift from the text. Nothing is recorded until the owner has listened
to the voice picks (`docs/VOICE_SELECTION.md`), and then in the order of section 7, one voice at a time, never two speech
jobs at once. Every take uses the line's own delivery direction as its tag (`tools/vo_designed.py`).

Totals from that table: **163 spoken lines: 70 NEW, 9 CHANGED, 84 KEEP**, plus the unvoiced letter. **126 takes, 5,234
characters**, of which 1,182 are optional lines.
| Voice | Takes | Characters | Why |
|---|---|---|---|
| Narrator (designed C) | 3 | 236 | three changed lines |
| Monarch (designed B) | 2 | 158 | two new lines |
| Taren (male D) | 5 | 136 | five new lines; his four recorded lines are kept |
| Corran (male E) | 37 | 1,065 | every heir line: Corran moves from D to E, so KEEP lines are recorded again |
| Elin (female D) | 37 | 1,065 | every heir line: the present female takes are the Phone Test 03 placeholder |
| Lyra (designed B, machine edge) | 18 | 993 | new lines; three of them with the heavier Generation I edge |
| Rook (designed C) | 10 | 607 | new and changed lines |
| Archive (Knox) | 2 | 186 | the waystation record |
| Orren (Barrett, brogue) | 12 | 788 | the reunion and the optional talks |

On the owner's ElevenLabs plan (51,710 characters a month, `docs/SPENDING_LOG.md`) this is about 10 percent of one
month. Retakes at a natural pace have run at about 2 percent of a batch.

Recording notes:
- **Taren** stays male voice D, as recorded; his new lines are recorded in D. **Corran** is male voice E: father and son
  must sound like two members of one family, not one man. **Elin** is female voice D. **Ansel and Neve** are
  placeholders; they are not in Chapter I.
- **Lyra**: gen1_engine_01, _03, _04 with a heavier, broken edge (a new preset); all her other lines with the approved
  stronger edge. The letter is not recorded.
- **Orren**: the brogue tag (`text_prefix`) as before; check each take by transcript for doubled readings. orren_intro_01
  may be trimmed from its existing take first (the new words are the old take with the first sentence removed).
- **Archive**: the same voice and settings as sentinel_memory_01/_02.

## 4. Technical limits
### 4.1 Faces, eyes and lip sync
- The knights are helmeted and today have no faces built for close-ups. The script asks for helm-off moments (Taren
  before the Monarch and at his death; the heir lying down in the cradle and meeting Orren). The Godot build has no
  facial animation or lip-sync system. Owner A1: hero faces come from professional, properly rigged human heads
  (licensed or suitable free resources first; MetaHuman for the Unreal prototype), never from generated meshes.
- **Fallback until a convincing head exists (owner A2):** helms stay on; where the script says the
  helm comes off, the visor is raised and the face is kept in shadow by the key light, and the moment is carried by the
  body (the hand to the side, the kneel, the slump, the hand on the pod's glass). The script is written so that every
  helm-off line also works with the helm on.
- **Orren and the Monarch are bare-faced in every scene.** Both need faces in Chapter I: Orren's reunion is the
  representative conversation the direction asks to be made excellent first, and the Monarch speaks to the camera
  throughout Generation I. Until real heads exist: frame Orren mostly in three-quarter and over the shoulder, his face lit from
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
- The Monarch model in Generation I is the old masked design until the concept 02 replacement exists.
- Timing: every scene waits on its lines (`Story.play` and `_until`). Text-only lines run on subtitle timing until
  recorded, so shot lengths change again when takes arrive. Time the shots on the recorded takes, not on the text.
- Old saves: a profile that already chose its knight in the cradle, or found Rook under the plinth, must keep working
  (`witness_discovery` fallback, `Prologue.body()`'s old-save branch). The new flow applies to new journeys only.
- The heirs' voices are picked but not yet heard by the owner, so no playthrough of the revised chapter has its final
  voices until stream H runs.
- Performance: the waystation is a new room and the only new streamed section; it must meet the Courtyard's budget
  (`docs/PERFORMANCE_REPORT.md`). Nothing about iPhone performance can be claimed until it runs on the device.

## 5. Settled, and what is still the owner's
Every story and art decision this plan used to wait for was settled on 2026-11-30 (`OWNER_DECISIONS_2026-11-30.md`):
the canon and the script, the names, the father's voice (D) and the heirs' voices (`VOICE_SELECTION.md`), the father's
body in the pod, Lyra in Generation I, the unvoiced letter, the starter blade names, the Monarch's and Orren's looks
(concepts 02 and 05), the helm-off fallback (A2), the waystation set (built in code, no purchase), silhouettes where no
civilian model exists yet. What remains with the owner:
| # | What | Blocks |
|---|---|---|
| 1 | Listening to the voice picks (Taren D, Corran E, Elin female D) | stream H: no take is recorded before it |
| 2 | Any purchase beyond approved budgets (heads for the faces, A1) | final quality of the helm-off and Orren shots; the work proceeds with the fallbacks |
| 3 | Milestone review: rendered footage of the Orren reunion and of the door, the pod and the cradle | polish of the rest of the chapter |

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
- **Father and son must not share a voice.** Taren keeps male D; Corran is male E. Record every Corran line in E, KEEP
  lines included, so no D take of the heir survives into Phone Test 04.

## 7. Order of work, so streams can run in parallel without touching the same files
Each stream owns its files. A stream that needs a change in another stream's file asks that stream's owner. `src/main.gd`
is owned by stream C only; others give it a function to call.

| Stream | Owns (files) | Work | Can start | Depends on |
|---|---|---|---|---|
| **A1 Dialogue** | `tools/gen_dialogue.py`, `data/dialogue.json`, `docs/DIALOGUE_DATABASE.json`, `src/core/story.gd` (name lookup only), `src/core/companion.gd` | all lines, scenes, names, the "Voice" flag, the new companion hooks (memory, sky, station), retired lines | from now | nothing; everyone else reads its scene ids, so it goes first (one day) |
| **A2 Content data** | `tools/gen_bosses.py`, `tools/gen_equipment.py`, `tools/gen_regions.py`, `tools/gen_secrets.py`, `data/quests.json`, `data/lore.json`, `data/items.json` | phase text, starter blades, the Warden's Blade, the father's shield, relations, quest and secret texts | alongside A1 | nothing |
| **B Generation I** | `src/cine/prologue.gd`, `src/cine/high_road.gd`, `src/world/arena.gd` (the command layout only) | sections 1.1 to 1.5 | after A1 | A1 (scene ids), A2 (the Warden's Blade) |
| **C Flow, choice, arrival, door** | `src/main.gd`, `src/cine/time_jump.gd`, `src/cine/arrival.gd`, new `src/ui/heir_choice.gd`, `src/world/highland.gd` (the door prop) | sections 1.0, 1.6 to 1.9 outside the chamber; the `story_v2` switch; wiring of the waystation and the reunion | after A1 | A1; D for the hand-off into the chamber |
| **D Chamber** | `src/cine/awakening.gd`, `src/world/chamber.gd` | the inside of 1.9 (entry, pod, two blades, lying down, time-lapse) and 1.10 | after A1 | A1, A2 (blades and shield) |
| **E Courtyard** | `src/ui/explore.gd`, `src/world/court_route.gd`, `src/world/route_life.gd`, `src/combat/duel.gd` (the Sentinel's death staging and recorder only), `data/dressing_courtyard.json` | section 1.11 | after A1 | A1 |
| **F Waystation** | new `src/world/waystation.gd`, new `src/cine/waystation.gd` | section 1.12 | after A1 | A1; C wires it into main.gd |
| **G Lamphouse** | `src/ui/sanctuary.gd`, the sanctuary arena entry in `src/world/arena.gd` (coordinate with B: different layout functions in the same file, so one at a time, or B lands first) | section 1.13 | after A1 | A1; C wires the close |
| **H Recording** | `tools/vo_designed.py`, new `tools/vo_designed_lines_ch1.json`, `assets/audio/vo/`, `art/vo_designed/` | section 3, one voice at a time, never two speech jobs at once | after the owner has listened (section 5, item 1) | A1 (final text) |
| **I Tests and checks** | `tests/` | dialogue ids exist for every Story.play; no Sentinel line; no death-greeting line in Chapter I; old-profile migration; the new flow on both bodies | alongside A1 | each stream adds its own test |

Suggested sequence: A1 and A2 first (about a day); then B, C, D, E, F, G in parallel (B and G take turns in
`arena.gd`); H once the owner has listened to the voice picks, voice by voice; then one integration pass by C, `tools/check.sh` and
`tools/test.sh`, then low-resolution clips of each changed scene for review (CLAUDE.md verification workflow), then the
direction's representative pieces first: **the Orren reunion** (one excellent conversation) and **the buried door and
the cradle** (one excellent environmental interaction), reviewed in real footage before the rest is polished.

Renders stay serialised (`flock -o /tmp/hr_render.lock`). No stream runs a full playthrough until the integration pass.
