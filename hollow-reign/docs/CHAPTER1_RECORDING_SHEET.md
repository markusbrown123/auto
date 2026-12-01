# Hollow Reign: Chapter I recording sheet (story_v2)

Written by `tools/gen_dialogue.py` from the same data the game plays (`data/dialogue_v2.json`); do not edit by hand. Script: `docs/CHAPTER1_SCRIPT.md` v3 (its "Lines to record" table is checked line by line when this is written). Voices: `docs/VOICE_SELECTION.md`.

**Status: ready for the owner's approval. Nothing on this sheet has been recorded.** Recording spends the owner's plan characters and needs the owner's approval first; the owner has also still to listen to the three voice picks (Taren male D, Corran male E, Elin female D). Nobody has heard any voice on this sheet say these words.

## Totals

| Voice | Who | Takes | Characters | of which optional | Voice (id) | Chain |
|---|---|---|---|---|---|---|
| narrator | Narrator | 3 | 236 | 0 | designed C (narrator) (`wBCAfWwUsOSkOreXF8jI`) | narrator (tools/vo_designed.py) |
| monarch | The Monarch | 2 | 158 | 0 | designed B (monarch) (`F6tGPL5SpuKxRDMmTf3h`) | monarch |
| taren_d | Taren Marrek, the father | 5 | 136 | 0 | designed D (male) (`jxvOuoC4RVD9hCJPClXU`) | knight helmet (forebear_m) |
| lyra_g1 | Lyra in Generation I | 3 | 133 | 0 | designed B (Lyra) (`Y3o5JdaFLXXh61P8GBzw`) | a new, heavier and broken machine edge (a new preset in tools/vo_designed.py) |
| lyra | Lyra, shown as "Voice" | 15 | 860 | 0 | designed B (Lyra) (`Y3o5JdaFLXXh61P8GBzw`) | lyra, the approved stronger machine edge |
| corran_e | Corran, the heir (male) | 37 | 1,065 | 273 | designed E (male) (`zGUUde2VNAdYe3jwvhz4`) | knight helmet (player_m) |
| elin_fd | Elin, the heir (female) | 37 | 1,065 | 273 | designed D (female) (`Cftm1EJEZIbx8fg187B3`) | female knight helmet (HELM_F) |
| rook | Rook | 10 | 607 | 311 | designed C (witness) (`Pz1IXpz14GiDa71kYNKC`) | witness |
| archive | Archive | 2 | 186 | 0 | Knox (ElevenLabs preset) (`Knox`) | as sentinel_memory_01/_02 |
| orren | Orren Calder | 12 | 788 | 325 | Barrett (ElevenLabs preset), brogue tag (`Barrett`) | orren; text_prefix from tools/cast_final.json; check each take by transcript for a doubled reading |
| **All** | | **126** | **5,234** | **1,182** | | |

Characters are the spoken words, counted once per take (what the voice service bills); the direction tag is not counted. Lines in the chapter: 164 spoken ids (70 NEW, 10 CHANGED, 84 KEEP; the arrival line is two ids, Corran's and Elin's) and 2 on screen (the letter and the records panel), which are never recorded. 84 spoken ids play an existing take today: KEEP lines whose Phone Test 03 take was recorded from exactly these words.

## How to record (when approved)

- One voice at a time, never two speech jobs at once; each take uses its line's direction as the delivery tag.
- Files: `assets/audio/vo/ch1/<id>.ogg`; heir lines `assets/audio/vo/ch1/<id>_corran.ogg` and `<id>_elin.ogg`. Never overwrite a Phone Test 03 file in `assets/audio/vo/`: Phone Test 03 still plays them.
- Note each take in `assets/audio/vo/takes.json` as `ch1/<file>` with the first 12 hex digits of the SHA-1 of its exact words, then run `python3 tools/gen_dialogue.py`. The game plays a take only when that hash matches the line's words; until then the line is a subtitle over silence (or its Phone Test 03 take where the words are unchanged).
- Taren is always male voice D; his four kept takes stay, his female takes are retired. Corran is male E, so every heir line is recorded again in E, kept words included: no D take of the heir survives into Phone Test 04.
- Lyra's three Generation I lines take the heavier, broken machine edge (`lyra_g1`, a new chain preset); all her other lines the approved stronger edge. She is subtitled "Voice" until the Cathedral of Ash.
- Orren: the brogue tag goes before the words (not counted); check each take by transcript for a doubled reading. orren_intro_01 may first be trimmed from its existing take (the new words are the old take without its first sentence).
- Archive: the same voice and settings as sentinel_memory_01/_02.

## Narrator: designed C (narrator)

3 takes, 236 characters (0 optional). Voice `wBCAfWwUsOSkOreXF8jI`; chain: narrator (tools/vo_designed.py).

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen1_open_01 | `ch1/gen1_open_01.ogg` | A steward was left to keep their machines running. | 50 | CHANGED | slow, grave | 1.1 Generation I: the road (`gen1_open`) |
| 2 | gen1_kneel_01 | `ch1/gen1_kneel_01.ogg` | He could not end the Monarch. So he chose what his death would leave behind. | 76 | CHANGED | grave, plain; no rise | 1.5 Generation I: the fall (`gen1_kneel`) |
| 3 | gen1_years_02 | `ch1/gen1_years_02.ogg` | The machine would give what he left to no one under thirty. Now the child is thirty, and climbs the same road. | 110 | CHANGED | measured; a small weight on 'thirty'; near whisper on 'the same road' | 1.6 The years (`gen1_years_after`) |

## The Monarch: designed B (monarch)

2 takes, 158 characters (0 optional). Voice `F6tGPL5SpuKxRDMmTf3h`; chain: monarch.

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen1_monarch_01 | `ch1/gen1_monarch_01.ogg` | Warden of the low road. Your father stood where you are standing, once, about a bridge. I had it built. | 103 | NEW | courteous, unhurried; he remembers, and wants Taren to know that he remembers | 1.2 Generation I: before the throne (`gen1_monarch`) |
| 2 | gen1_sister_02 | `ch1/gen1_sister_02.ogg` | She was clever. Clever people find the edges of things. | 55 | NEW | almost regret; then nothing | 1.2 Generation I: before the throne (`gen1_sister`) |

## Taren Marrek, the father: designed D (male)

5 takes, 136 characters (0 optional). Voice `jxvOuoC4RVD9hCJPClXU`; chain: knight helmet (forebear_m).

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen1_sister_01 | `ch1/gen1_sister_01.ogg` | And Lyra. One of your engineers. Your record says she died in your lower works. | 79 | NEW | lower; this is why he came; her name costs him something | 1.2 Generation I: before the throne (`gen1_sister`) |
| 2 | gen1_sister_03 | `ch1/gen1_sister_03.ogg` | Where is she? | 13 | NEW | quiet, very hard | 1.2 Generation I: before the throne (`gen1_sister`) |
| 3 | gen1_engine_02 | `ch1/gen1_engine_02.ogg` | Who's there? | 12 | NEW | weak; wary even now | 1.5 Generation I: the fall (`gen1_engine`) |
| 4 | gen1_engine_05 | `ch1/gen1_engine_05.ogg` | Why? | 4 | NEW | barely; the old stubbornness, even now | 1.5 Generation I: the fall (`gen1_engine`) |
| 5 | gen1_last_01 | `ch1/gen1_last_01.ogg` | Tell them I'll be late home. | 28 | NEW | the last breath; gentle, to the voice and to no one | 1.5 Generation I: the fall (`gen1_last`) |

## Lyra in Generation I: designed B (Lyra)

3 takes, 133 characters (0 optional). Voice `Y3o5JdaFLXXh61P8GBzw`; chain: a new, heavier and broken machine edge (a new preset in tools/vo_designed.py).

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen1_engine_01 | `ch1/gen1_engine_01.ogg` | Warden. Here. | 13 | NEW | the machine edge heavy and broken, as if through water; barely a voice; afraid of being overheard | 1.5 Generation I: the fall (`gen1_engine`) |
| 2 | gen1_engine_03 | `ch1/gen1_engine_03.ogg` | Quietly. He's at the door. Put your sword in the block. | 55 | NEW | urgent, low; holding herself together | 1.5 Generation I: the fall (`gen1_engine`) |
| 3 | gen1_engine_04 | `ch1/gen1_engine_04.ogg` | It will keep what you know. Keep your hand on it. For your child. | 65 | NEW | fast, then steady; breaking on 'child' | 1.5 Generation I: the fall (`gen1_engine`) |

## Lyra, shown as "Voice": designed B (Lyra)

15 takes, 860 characters (0 optional). Voice `Y3o5JdaFLXXh61P8GBzw`; chain: lyra, the approved stronger machine edge.

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | awakening_09 | `ch1/awakening_09.ogg` | He left you what he knew, and how he fought. Pieces of what he saw. Not him. | 76 | NEW | careful, kind; she has thought about how to say this | 1.10 The awakening (`awakening_inherit`) |
| 2 | awakening_11 | `ch1/awakening_11.ogg` | I laid him there. There was no one to bury him, and the cold was all I had. | 75 | NEW | plain; she is not asking to be forgiven | 1.10 The awakening (`awakening_inherit`) |
| 3 | awakening_12 | `ch1/awakening_12.ogg` | He asked me to tell you something. 'Tell them I'll be late home.' | 65 | NEW | she has carried it twenty-two years; she gets through it | 1.10 The awakening (`awakening_inherit`) |
| 4 | awakening_15 | `ch1/awakening_15.ogg` | Because I couldn't help him. | 28 | NEW | the truth; it costs her | 1.10 The awakening (`awakening_inherit`) |
| 5 | awakening_17 | `ch1/awakening_17.ogg` | No. You'll have it from me face to face. Not through a grille. | 62 | NEW | firm; she has decided this long ago | 1.10 The awakening (`awakening_inherit`) |
| 6 | awakening_19 | `ch1/awakening_19.ogg` | What his sword kept, yours carries now. | 39 | NEW | gentle; letting the anger stand | 1.10 The awakening (`awakening_carry`) |
| 7 | awakening_20 | `ch1/awakening_20.ogg` | That was his, too. | 18 | NEW | quiet | 1.10 The awakening (`awakening_shield`) |
| 8 | first_road_04 | `ch1/first_road_04.ogg` | The station under it. That's where he was going. It's the only way out, too. | 76 | NEW | plain | 1.10 The awakening (`first_road`) |
| 9 | courtyard_6_01 | `ch1/courtyard_6_01.ogg` | He is still at his post. Nobody ever told him the war was over. | 63 | CHANGED | sad | 1.11 The Fallen Courtyard (`courtyard_6`) |
| 10 | station_06 | `ch1/station_06.ogg` | Eleven days. They're still doing it. | 36 | NEW | shaken; the steadiness goes out of her | 1.12 The waystation (`station_record`) |
| 11 | station_09 | `ch1/station_09.ogg` | If they are, they're in the Blackwood. | 38 | NEW | recovering; precise again | 1.12 The waystation (`station_record`) |
| 12 | station_12 | `ch1/station_12.ogg` | Every road in this kingdom ends at him. Start with the forest. | 62 | NEW | firm; she means both halves | 1.12 The waystation (`station_record`) |
| 13 | station_13 | `ch1/station_13.ogg` | There's a stair at the back. Someone's been waiting at the bottom of it. | 72 | NEW | warm, a smile in it | 1.12 The waystation (`station_stair`) |
| 14 | orren_meet_08 | `ch1/orren_meet_08.ogg` | Not here. He listens on these old lines for names, and mine is one he knows. | 76 | NEW | low and quick; not an excuse, a fact | 1.13 The Lamphouse: Orren (`orren_lamp`) |
| 15 | orren_meet_09 | `ch1/orren_meet_09.ogg` | There's a room on your road he can't hear. I'll tell you there. All of it. | 74 | NEW | a promise; she means it | 1.13 The Lamphouse: Orren (`orren_lamp`) |

## Corran, the heir (male): designed E (male)

37 takes, 1,065 characters (273 optional). Voice `zGUUde2VNAdYe3jwvhz4`; chain: knight helmet (player_m). A preview id: save the voice to the library before recording (VOICE_SELECTION.md).

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen2_arrive_m_01 | `ch1/gen2_arrive_m_01_corran.ogg` | I know where you died, Father. I would know why. | 48 | KEEP | low, to the gate | 1.8 The arrival (`gen2_arrive_m`) |
| 2 | entry_01 | `ch1/entry_01_corran.ogg` | Orren said it would be cold. | 28 | NEW | to themself; a breath of humour against fear | 1.9 The buried door, the father, the cradle (`entry`) |
| 3 | awakening_02 | `ch1/awakening_02_corran.ogg` | Who are you? | 12 | KEEP | hoarse, just woken | 1.10 The awakening (`awakening`) |
| 4 | awakening_04 | `ch1/awakening_04_corran.ogg` | What happened here? | 19 | KEEP | wary; looking at the block | 1.10 The awakening (`awakening`) |
| 5 | awakening_06 | `ch1/awakening_06_corran.ogg` | I remember dying here. But it wasn't me. | 40 | KEEP | low, unsettled, not dramatic; a pause before 'But' | 1.10 The awakening (`awakening`) |
| 6 | awakening_08 | `ch1/awakening_08_corran.ogg` | What worked? | 12 | NEW | sharp; they do not like being worked on | 1.10 The awakening (`awakening_inherit`) |
| 7 | awakening_10 | `ch1/awakening_10_corran.ogg` | He was here. All this time. | 27 | NEW | quiet | 1.10 The awakening (`awakening_inherit`) |
| 8 | awakening_13 | `ch1/awakening_13_corran.ogg` | He said a fortnight. | 20 | NEW | almost nothing; the child of eight, for one line | 1.10 The awakening (`awakening_inherit`) |
| 9 | awakening_14 | `ch1/awakening_14_corran.ogg` | Why are you helping me? | 23 | NEW | still wary; harder now | 1.10 The awakening (`awakening_inherit`) |
| 10 | awakening_16 | `ch1/awakening_16_corran.ogg` | That isn't a name. | 18 | NEW | flat | 1.10 The awakening (`awakening_inherit`) |
| 11 | awakening_18 | `ch1/awakening_18_corran.ogg` | Twenty-two years of people deciding what I'm ready for. | 55 | NEW | the anger, finally; quiet and bitter | 1.10 The awakening (`awakening_inherit`) |
| 12 | witness_discovery_03 | `ch1/witness_discovery_03_corran.ogg` | What are you? | 13 | KEEP | guarded | 1.10 The awakening (`witness_chamber`) |
| 13 | witness_discovery_06 | `ch1/witness_discovery_06_corran.ogg` | Who did? | 8 | KEEP | direct | 1.10 The awakening (`witness_chamber`) |
| 14 | witness_name_01 | `ch1/witness_name_01_corran.ogg` | Have you a name? | 16 | NEW | a little thrown | 1.10 The awakening (`witness_chamber`) |
| 15 | witness_name_03 | `ch1/witness_name_03_corran.ogg` | At least one of you has one. | 28 | NEW | dry; a glance at the grille | 1.10 The awakening (`witness_chamber`) |
| 16 | first_road_03 | `ch1/first_road_03_corran.ogg` | There's a keep out there. He saw people taken into it. | 54 | NEW | slowly; the memory surfacing as they speak | 1.10 The awakening (`first_road`) |
| 17 | courtyard_3_02 | `ch1/courtyard_3_02_corran.ogg` | He hid here. They walked them past in a line. Nobody fought. | 60 | NEW | quiet, shaken | 1.11 The Fallen Courtyard (`ch1_winch_memory`) |
| 18 | courtyard_6_02 | `ch1/courtyard_6_02_corran.ogg` | The station's behind him. He was standing there then, too. | 58 | NEW | low; the father's memory | 1.11 The Fallen Courtyard (`courtyard_6`) |
| 19 | sentinel_relief_01 (optional) | `ch1/sentinel_relief_01_corran.ogg` | Sergeant. You're relieved. | 26 | NEW | plain; no ceremony in the voice | sentinel_relief (`sentinel_relief`) |
| 20 | station_03 | `ch1/station_03_corran.ogg` | The villages he asked about. | 28 | NEW | barely aloud | 1.12 The waystation (`station_record`) |
| 21 | station_05 | `ch1/station_05_corran.ogg` | Harrowby. I know people in Harrowby. | 36 | NEW | it lands; quiet | 1.12 The waystation (`station_record`) |
| 22 | station_08 | `ch1/station_08_corran.ogg` | Then some of them could still be alive. | 39 | NEW | a decision, not a hope | 1.12 The waystation (`station_record`) |
| 23 | station_11 | `ch1/station_11_corran.ogg` | And whoever sends them? | 23 | NEW | cold | 1.12 The waystation (`station_record`) |
| 24 | station_14 | `ch1/station_14_corran.ogg` | Orren. | 6 | NEW | relief cracking through | 1.12 The waystation (`station_stair`) |
| 25 | orren_meet_02 | `ch1/orren_meet_02_corran.ogg` | Mostly. | 7 | NEW | the first easy word in the chapter | 1.13 The Lamphouse: Orren (`orren_meet`) |
| 26 | orren_meet_05 | `ch1/orren_meet_05_corran.ogg` | Her. The voice. Who is she? | 27 | NEW | sharp | 1.13 The Lamphouse: Orren (`orren_core`) |
| 27 | orren_meet_07 | `ch1/orren_meet_07_corran.ogg` | Then you tell me. | 17 | NEW | hard; to the lamp | 1.13 The Lamphouse: Orren (`orren_lamp`) |
| 28 | orren_meet_11 | `ch1/orren_meet_11_corran.ogg` | Harrowby's people were sent to the Blackwood. | 45 | NEW | flat, already moving on | 1.13 The Lamphouse: Orren (`orren_road`) |
| 29 | chapter1_close_01 | `ch1/chapter1_close_01_corran.ogg` | Harrowby first. Then him. | 25 | NEW | low, certain | 1.13b The close, at the sea door (`chapter1_close`) |
| 30 | orren_talk_warden_01 (optional) | `ch1/orren_talk_warden_01_corran.ogg` | What was he like? Not the stories. | 34 | NEW | quiet | orren_talk_warden (`orren_talk_warden`) |
| 31 | orren_talk_warden_03 (optional) | `ch1/orren_talk_warden_03_corran.ogg` | He left me with your da for a fortnight. | 40 | NEW | not a complaint; a fact they have carried | orren_talk_warden (`orren_talk_warden`) |
| 32 | orren_talk_luck_01 (optional) | `ch1/orren_talk_luck_01_corran.ogg` | His sword. The one in the block. You knew it? | 45 | NEW | curious | orren_talk_luck (`orren_talk_luck`) |
| 33 | orren_talk_luck_03 (optional) | `ch1/orren_talk_luck_03_corran.ogg` | Why did yours keep it? | 22 | NEW | direct | orren_talk_luck (`orren_talk_luck`) |
| 34 | w_talk_sword_01 (optional) | `ch1/w_talk_sword_01_corran.ogg` | This sword. They say it is enchanted. | 37 | KEEP | doubtful | w_talk_sword (`w_talk_sword`) |
| 35 | w_talk_smith_01 (optional) | `ch1/w_talk_smith_01_corran.ogg` | Orren does not trust you. | 25 | KEEP | even | w_talk_smith (`w_talk_smith`) |
| 36 | w_talk_kings_01 (optional) | `ch1/w_talk_kings_01_corran.ogg` | Thirteen kings. Did you know them? | 34 | KEEP | curious | w_talk_kings (`w_talk_kings`) |
| 37 | w_talk_kings_03 (optional) | `ch1/w_talk_kings_03_corran.ogg` | Which one? | 10 | KEEP | direct | w_talk_kings (`w_talk_kings`) |

## Elin, the heir (female): designed D (female)

37 takes, 1,065 characters (273 optional). Voice `Cftm1EJEZIbx8fg187B3`; chain: female knight helmet (HELM_F).

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | gen2_arrive_f_01 | `ch1/gen2_arrive_f_01_elin.ogg` | I know where you died, Father. I would know why. | 48 | CHANGED | low, to the gate | 1.8 The arrival (`gen2_arrive_f`) |
| 2 | entry_01 | `ch1/entry_01_elin.ogg` | Orren said it would be cold. | 28 | NEW | to themself; a breath of humour against fear | 1.9 The buried door, the father, the cradle (`entry`) |
| 3 | awakening_02 | `ch1/awakening_02_elin.ogg` | Who are you? | 12 | KEEP | hoarse, just woken | 1.10 The awakening (`awakening`) |
| 4 | awakening_04 | `ch1/awakening_04_elin.ogg` | What happened here? | 19 | KEEP | wary; looking at the block | 1.10 The awakening (`awakening`) |
| 5 | awakening_06 | `ch1/awakening_06_elin.ogg` | I remember dying here. But it wasn't me. | 40 | KEEP | low, unsettled, not dramatic; a pause before 'But' | 1.10 The awakening (`awakening`) |
| 6 | awakening_08 | `ch1/awakening_08_elin.ogg` | What worked? | 12 | NEW | sharp; they do not like being worked on | 1.10 The awakening (`awakening_inherit`) |
| 7 | awakening_10 | `ch1/awakening_10_elin.ogg` | He was here. All this time. | 27 | NEW | quiet | 1.10 The awakening (`awakening_inherit`) |
| 8 | awakening_13 | `ch1/awakening_13_elin.ogg` | He said a fortnight. | 20 | NEW | almost nothing; the child of eight, for one line | 1.10 The awakening (`awakening_inherit`) |
| 9 | awakening_14 | `ch1/awakening_14_elin.ogg` | Why are you helping me? | 23 | NEW | still wary; harder now | 1.10 The awakening (`awakening_inherit`) |
| 10 | awakening_16 | `ch1/awakening_16_elin.ogg` | That isn't a name. | 18 | NEW | flat | 1.10 The awakening (`awakening_inherit`) |
| 11 | awakening_18 | `ch1/awakening_18_elin.ogg` | Twenty-two years of people deciding what I'm ready for. | 55 | NEW | the anger, finally; quiet and bitter | 1.10 The awakening (`awakening_inherit`) |
| 12 | witness_discovery_03 | `ch1/witness_discovery_03_elin.ogg` | What are you? | 13 | KEEP | guarded | 1.10 The awakening (`witness_chamber`) |
| 13 | witness_discovery_06 | `ch1/witness_discovery_06_elin.ogg` | Who did? | 8 | KEEP | direct | 1.10 The awakening (`witness_chamber`) |
| 14 | witness_name_01 | `ch1/witness_name_01_elin.ogg` | Have you a name? | 16 | NEW | a little thrown | 1.10 The awakening (`witness_chamber`) |
| 15 | witness_name_03 | `ch1/witness_name_03_elin.ogg` | At least one of you has one. | 28 | NEW | dry; a glance at the grille | 1.10 The awakening (`witness_chamber`) |
| 16 | first_road_03 | `ch1/first_road_03_elin.ogg` | There's a keep out there. He saw people taken into it. | 54 | NEW | slowly; the memory surfacing as they speak | 1.10 The awakening (`first_road`) |
| 17 | courtyard_3_02 | `ch1/courtyard_3_02_elin.ogg` | He hid here. They walked them past in a line. Nobody fought. | 60 | NEW | quiet, shaken | 1.11 The Fallen Courtyard (`ch1_winch_memory`) |
| 18 | courtyard_6_02 | `ch1/courtyard_6_02_elin.ogg` | The station's behind him. He was standing there then, too. | 58 | NEW | low; the father's memory | 1.11 The Fallen Courtyard (`courtyard_6`) |
| 19 | sentinel_relief_01 (optional) | `ch1/sentinel_relief_01_elin.ogg` | Sergeant. You're relieved. | 26 | NEW | plain; no ceremony in the voice | sentinel_relief (`sentinel_relief`) |
| 20 | station_03 | `ch1/station_03_elin.ogg` | The villages he asked about. | 28 | NEW | barely aloud | 1.12 The waystation (`station_record`) |
| 21 | station_05 | `ch1/station_05_elin.ogg` | Harrowby. I know people in Harrowby. | 36 | NEW | it lands; quiet | 1.12 The waystation (`station_record`) |
| 22 | station_08 | `ch1/station_08_elin.ogg` | Then some of them could still be alive. | 39 | NEW | a decision, not a hope | 1.12 The waystation (`station_record`) |
| 23 | station_11 | `ch1/station_11_elin.ogg` | And whoever sends them? | 23 | NEW | cold | 1.12 The waystation (`station_record`) |
| 24 | station_14 | `ch1/station_14_elin.ogg` | Orren. | 6 | NEW | relief cracking through | 1.12 The waystation (`station_stair`) |
| 25 | orren_meet_02 | `ch1/orren_meet_02_elin.ogg` | Mostly. | 7 | NEW | the first easy word in the chapter | 1.13 The Lamphouse: Orren (`orren_meet`) |
| 26 | orren_meet_05 | `ch1/orren_meet_05_elin.ogg` | Her. The voice. Who is she? | 27 | NEW | sharp | 1.13 The Lamphouse: Orren (`orren_core`) |
| 27 | orren_meet_07 | `ch1/orren_meet_07_elin.ogg` | Then you tell me. | 17 | NEW | hard; to the lamp | 1.13 The Lamphouse: Orren (`orren_lamp`) |
| 28 | orren_meet_11 | `ch1/orren_meet_11_elin.ogg` | Harrowby's people were sent to the Blackwood. | 45 | NEW | flat, already moving on | 1.13 The Lamphouse: Orren (`orren_road`) |
| 29 | chapter1_close_01 | `ch1/chapter1_close_01_elin.ogg` | Harrowby first. Then him. | 25 | NEW | low, certain | 1.13b The close, at the sea door (`chapter1_close`) |
| 30 | orren_talk_warden_01 (optional) | `ch1/orren_talk_warden_01_elin.ogg` | What was he like? Not the stories. | 34 | NEW | quiet | orren_talk_warden (`orren_talk_warden`) |
| 31 | orren_talk_warden_03 (optional) | `ch1/orren_talk_warden_03_elin.ogg` | He left me with your da for a fortnight. | 40 | NEW | not a complaint; a fact they have carried | orren_talk_warden (`orren_talk_warden`) |
| 32 | orren_talk_luck_01 (optional) | `ch1/orren_talk_luck_01_elin.ogg` | His sword. The one in the block. You knew it? | 45 | NEW | curious | orren_talk_luck (`orren_talk_luck`) |
| 33 | orren_talk_luck_03 (optional) | `ch1/orren_talk_luck_03_elin.ogg` | Why did yours keep it? | 22 | NEW | direct | orren_talk_luck (`orren_talk_luck`) |
| 34 | w_talk_sword_01 (optional) | `ch1/w_talk_sword_01_elin.ogg` | This sword. They say it is enchanted. | 37 | KEEP | doubtful | w_talk_sword (`w_talk_sword`) |
| 35 | w_talk_smith_01 (optional) | `ch1/w_talk_smith_01_elin.ogg` | Orren does not trust you. | 25 | KEEP | even | w_talk_smith (`w_talk_smith`) |
| 36 | w_talk_kings_01 (optional) | `ch1/w_talk_kings_01_elin.ogg` | Thirteen kings. Did you know them? | 34 | KEEP | curious | w_talk_kings (`w_talk_kings`) |
| 37 | w_talk_kings_03 (optional) | `ch1/w_talk_kings_03_elin.ogg` | Which one? | 10 | KEEP | direct | w_talk_kings (`w_talk_kings`) |

## Rook: designed C (witness)

10 takes, 607 characters (311 optional). Voice `Pz1IXpz14GiDa71kYNKC`; chain: witness.

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | witness_name_02 | `ch1/witness_name_02.ogg` | Rook. That much they left me. | 29 | NEW | light, with something under it | 1.10 The awakening (`witness_chamber`) |
| 2 | witness_name_04 | `ch1/witness_name_04.ogg` | Coy, is she? I had her down as rude. | 36 | NEW | delighted | 1.10 The awakening (`witness_chamber`) |
| 3 | w_courtyard_sky_01 (optional) | `ch1/w_courtyard_sky_01.ogg` | Still the same sky. I'd hoped someone would have done something about that. | 75 | NEW | dry; then he looks up a moment too long | w_courtyard_sky (`w_courtyard_sky`) |
| 4 | station_01 | `ch1/station_01.ogg` | A waystation. People came in at that end, and went on by cart. | 62 | NEW | quiet; for once nothing clever | 1.12 The waystation (`station_arrive`) |
| 5 | station_07 | `ch1/station_07.ogg` | I know how this ledger is ruled. I'd rather not know why. | 57 | NEW | low; the wit gone | 1.12 The waystation (`station_record`) |
| 6 | station_10 | `ch1/station_10.ogg` | The old royal forest. I know the road, and I've never liked it. | 63 | NEW | dry, low; himself again, nearly | 1.12 The waystation (`station_record`) |
| 7 | chapter1_close_02 | `ch1/chapter1_close_02.ogg` | She's right, I'm afraid. I find that very trying. | 49 | NEW | dry; on the heir's side and hers | 1.13b The close, at the sea door (`chapter1_close`) |
| 8 | w_talk_lyra_01 (optional) | `ch1/w_talk_lyra_01.ogg` | Our voice in the walls says she has waited a very long time. Ask her how she knows how long. | 92 | CHANGED | needling | w_talk_lyra (`w_talk_lyra`) |
| 9 | w_talk_smith_02 (optional) | `ch1/w_talk_smith_02.ogg` | Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart. | 89 | CHANGED | approving | w_talk_smith (`w_talk_smith`) |
| 10 | w_talk_smith_03 (optional) | `ch1/w_talk_smith_03.ogg` | I should like him, if he would stop looking at my seam. | 55 | CHANGED | dry | w_talk_smith (`w_talk_smith`) |

## Archive: Knox (ElevenLabs preset)

2 takes, 186 characters (0 optional). Voice `Knox`; chain: as sentinel_memory_01/_02.

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | station_02 | `ch1/station_02.ogg` | Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding. | 108 | NEW | the same clerk; no weight on anything | 1.12 The waystation (`station_record`) |
| 2 | station_04 | `ch1/station_04.ogg` | Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago. | 78 | NEW | the same | 1.12 The waystation (`station_record`) |

## Orren Calder: Barrett (ElevenLabs preset), brogue tag

12 takes, 788 characters (325 optional). Voice `Barrett`; chain: orren; text_prefix from tools/cast_final.json; check each take by transcript for a doubled reading.

| # | Id | File | Words | Chars | Status | Direction | Where |
|---|---|---|---|---|---|---|---|
| 1 | orren_meet_01 | `ch1/orren_meet_01.ogg` | Look at you. Still in one piece. | 32 | NEW | gruff; the relief gets out anyway, half a laugh | 1.13 The Lamphouse: Orren (`orren_meet`) |
| 2 | orren_intro_01 | `ch1/orren_intro_01.ogg` | Come here. Let's see what you've brought me. | 44 | CHANGED | a craftsman sizing up a job, to hide everything else | 1.13 The Lamphouse: Orren (`orren_meet`) |
| 3 | orren_meet_03 | `ch1/orren_meet_03.ogg` | I set that core in blank. Look at it now. | 41 | NEW | quiet; the joke gone | 1.13 The Lamphouse: Orren (`orren_core`) |
| 4 | orren_intro_02 | `ch1/orren_intro_02.ogg` | That core's older than my whole line. Mind you don't drop it. | 61 | CHANGED | dry; 'Mind you' a plain warning, not a joke | 1.13 The Lamphouse: Orren (`orren_core`) |
| 5 | orren_meet_04 | `ch1/orren_meet_04.ogg` | Twenty-two years mending that thing for her. You'd better have come out right. | 78 | NEW | back to gruff; 'for her' slips out | 1.13 The Lamphouse: Orren (`orren_core`) |
| 6 | orren_meet_06 | `ch1/orren_meet_06.ogg` | Someone who asked to tell you herself. I gave my word. | 54 | NEW | steady, not unkind; he does not like it | 1.13 The Lamphouse: Orren (`orren_core`) |
| 7 | orren_meet_10 | `ch1/orren_meet_10.ogg` | Aye. And don't you leave it too long. | 37 | NEW | to the lamp, gruff; an old argument | 1.13 The Lamphouse: Orren (`orren_lamp`) |
| 8 | orren_meet_12 | `ch1/orren_meet_12.ogg` | Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair. | 116 | NEW | practical, worried, hiding it | 1.13 The Lamphouse: Orren (`orren_road`) |
| 9 | orren_talk_warden_02 (optional) | `ch1/orren_talk_warden_02.ogg` | Late for everything but a fight. He'd bring me broken things and say they'd do better with me. | 94 | NEW | fond | orren_talk_warden (`orren_talk_warden`) |
| 10 | orren_talk_warden_04 (optional) | `ch1/orren_talk_warden_04.ogg` | Aye. My ma kept your place at the table for a year. | 51 | NEW | gently; then back to the work | orren_talk_warden (`orren_talk_warden`) |
| 11 | orren_talk_luck_02 (optional) | `ch1/orren_talk_luck_02.ogg` | Knew it? My da sharpened it every spring, and his da before him. Your folk called it the luck of the house. | 107 | NEW | warm; a story he likes | orren_talk_luck (`orren_talk_luck`) |
| 12 | orren_talk_luck_04 (optional) | `ch1/orren_talk_luck_04.ogg` | Nobody remembered. Calders keep Marrek steel. That's all I was ever told. | 73 | NEW | a shrug in it; he has wondered too | orren_talk_luck (`orren_talk_luck`) |

## Not recorded

- `gen1_letter_01` (on screen, 108 characters): "Taren. / They aren't moving the villages. They're taking them. / Don't come here. Kiss the little one for me. / L.". A woman's quick, slanted hand; unvoiced (owner decision 29).
- `gen1_panel_01` (on screen, 78 characters): "WENMERE · CALLOW · STAYNE — CONSIGNED / LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED". The records panel, cracked open; legible for three seconds.
- Every KEEP line of the narrator, the Monarch, Lyra, Rook, Archive and Orren, and Taren's four kept lines: their Phone Test 03 takes say these words and play as they are.
