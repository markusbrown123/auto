# Voice bible — casting profiles

The existing 97 lines are provisional. Nobody has listened to them. Casting below is by written profile and by
*measured* voice properties (`docs/VOICE_CATALOG.json`: median pitch, pitch range, pace of every preset voice,
built by `tools/voice_catalog.py`). Measurement narrows the field; only a person listening can choose.
`tools/voice_reel.py` builds the audition reel: three candidates per role, same line, announced by number.

Pitch guide: low male under 105 Hz · male 105–135 · high male / low female 135–175 · female 175–215 · bright female over 215.
"Range" is p90 minus p10 of pitch on the test line: wide range = animated delivery, narrow = flat.

| Role | Who they are (from `CHARACTER_BIBLE.md`, which is the authority) | Sound | Delivery | Pitch target | Range | Pace | Processing |
|---|---|---|---|---|---|---|---|
| Narrator | Opening only; a woman's voice, possibly Lyra long ago | mature woman | Slow, grave, never portentous | 165–200 | medium | slow | light hall |
| Lyra | Researcher on the Unbound project whose mind is caught in part of the Crown | young adult woman, close | Warm, intelligent, dry; guarded until late | 185–225 | wide | medium | faint machine echo |
| Unbound (m) | A new person assembled from donated memories | adult man, plain | Grounded, economical, never quippy | 100–125 | medium | medium | none |
| Unbound (f) | The same person, female body | adult woman, level | Same lines, same restraint | 180–210 | medium | medium | none |
| Orren | Mortal smith from a line that kept scraps of the old engineering | older man, deep, rugged | Dry humour, teaches by needling | 90–115 | wide | medium-fast | none |
| Archivist | Damaged intelligence keeping the old records | androgynous, ancient | Calm, fragmentary, faintly mechanical | 130–170 | narrow | slow | band-limited, tremolo |
| Ashen Sentinel | Gate sergeant made into a guardian, told it was for one winter | immense man | Flat and helmeted; human at the end | 85–105 | narrow | slow | closed helm |
| Hollow Executioner | Still enforcing the law of a state that is gone | man, toneless | Certain, without malice | 95–120 | narrow | medium | closed helm |
| Pale Huntsman | Mortal hunter of the old engineered creatures; thinks the Unbound is tyranny returning | man, cold | Tired, patient | 95–120 | medium | slow | helm |
| Crimson Widow | Rebel commander kept alive by an experimental system; recognises people inside the Unbound | woman, sharp | Shaken, bitter; can yield | 165–200 | wide | medium | helm |
| Gravewarden | Keeper of the stored minds; knows exactly what he guards | old man | Patient, tender | under 95 | narrow | very slow | helm, low boost |
| Frostbound King | One of the last original Everbound; tried to give up immortality and sealed himself away | ancient man | Weary, dry | 90–110 | medium | slow | helm |
| Forgotten Monarch | Not an emperor: a steward appointed in the collapse to keep the machines running | mature man | Regal, controlled, never shouting | 100–125 | wide | medium | helm |
| Devourer | Centuries of discarded, corrupted memories in one body | many voices: men, women, children | Soft, human, wrong; layered from several takes | 150–200 lead | wide | slow | layered echo |

The audition reel's lines for the Widow, Monarch and Devourer were written before this table was reconciled with the character bible. They are still fair tests of the voices, but they are audition text, not script: do not treat them as canon.

## Owner's direction (2026-11-26): older, deeper, graver
The first reel was too light and modern. The target is the weight of dark-fantasy epics: deep, weathered, unhurried voices that sound as if they have been speaking in stone halls for centuries. This is a direction of tone only; no existing game's actors, lines or characters are imitated.

What that changes:
- **Casting:** the lowest and slowest voices in the measured catalogue for every role. Male roles from under about 105 Hz; female roles from the low end (about 140–175 Hz), never bright.
- **Writing:** plainer, older cadence. Short declaratives, inverted order where it is natural ("The gate has ever been shut"), no contractions for the guardians, no modern idiom, no quips. Lyra keeps warmth but loses the lightness.
- **Delivery:** higher stability than before (0.45–0.75) so lines are held and level rather than lively; pauses written in.
- **Processing:** each take set about a semitone lower, low shelf lifted, top softened, short stone-hall reflection. Guardians keep the closed-helm treatment on top.
- **Second reel:** `marketing/audition/casting_v2/` (`tools/voice_reel.py`). The script itself (`data/dialogue.json`) is to be rewritten in this cadence once a cast is chosen, then recorded.
- **Limit:** voices are chosen by measured pitch and pace, not by ear, and the catalogue gives no gender. A candidate may be the wrong sex for a role; that is for the listener to reject.

## Owner's direction, refined (later on 2026-11-26)
"Echo, not too much. Deep. Maybe Swedish, Irish, Australian accents, but realistic for an old European world. Not super-AI voices."
- **Accent:** regional and northern-European colour rather than neutral narrator English: Scottish, Irish, northern English, Scandinavian or other continental accents in English. An accent has to sound like a person from somewhere, not a put-on.
- **Depth:** from the voice itself. No pitch shifting.
- **Room:** a short stone-room reflection on every speaking character, kept low (two early echoes, quiet). Guardians' helm effect stays minimal.
- **Naturalness first:** if a take sounds synthetic it is rejected however deep it is.
- **Tooling:** the anonymous preset voices carry no accent information, so the fourth reel uses the Inworld speech model, whose voices are named individuals (several regional by name) and include Dutch, German and Russian voices that are tried reading English. Swedish and Australian voices are not offered by name on either model; the nearest available are used and labelled. `tools/voice_reel_inworld.py`, output `marketing/audition/casting_v4/`.
- **Still true:** nobody in the build environment can hear any of this. Accent labels on the reel are guesses from voice names.

## Direction notes for generation
- Lower `stability` (0.30–0.40) for Lyra, Orren, Widow, Monarch, Devourer: they need movement in the line. Higher (0.60–0.75) for Sentinel, Executioner, Archivist, Gravewarden: flatness is the character.
- Punctuate for breath, not grammar: short sentences, em dashes for held pauses, ellipses only where a thought fails.
- Spell hard names phonetically in the generation text when a take mispronounces them (keep the display text unchanged): Veyrath "VAY-rath", Skeldra "SKEL-druh", Azhurion "ah-ZHOOR-ee-on", Orren "OR-en".
- Combat efforts (grunts, breaths) are separate short takes per knight, never cut from dialogue.

## Status
- Catalogue: in progress (see the JSON for how many of the 115 presets are measured).
- Reel: built after the catalogue; then **blocked on the owner listening** and choosing one candidate per role.
- Until then the game keeps the provisional lines, labelled provisional.

## Owner casting decisions, 2026-11-27 (second message; all refer to round 2, `marketing/audition/final_cast2/`)
| Character | Chosen | Voice and treatment |
|---|---|---|
| Father | option 3 | Gideon (second model) |
| Mother | option 3 | Celine (second model) |
| Lyra | option 4 | Claire (Inworld) lowered 2 semitones — her existing recorded lines need the same lowering applied, not re-recording |
| The Crimson Widow | Lyra's option 3 | Elodie (second model) |
| Orren the smith | option 4 | Callum (Inworld) lowered 3 semitones — SUPERSEDED 2026-11-28: Barrett, Scottish brogue, not lowered (see below) |
| The Forgotten Monarch | option 4 | Hades (Inworld) lowered 3 semitones — apply to existing takes |
| The Frostbound King | option 4 | Josef (Inworld, German voice) lowered 3 semitones |
| The Gravewarden | option 4 | Dominus (Inworld) lowered 4 semitones |
| The Pale Huntsman | option 4 for now, "but I don't like any" | Craig lowered 3 semitones as a placeholder; new options in round 4 |
| Granddaughter | likes the pitch of option 2 (about 250 Hz) but with no accent | new options in rounds 3 and 4 |
| Grandson | none liked | new options in rounds 3 and 4 |
The pattern in the owner's choices: natural English voices lowered in pitch, or the very deep second-model voices; no foreign accent.
Unchanged and approved earlier: Witness Hamish, narrator Graham, son Malcolm, guardian challenges Mortimer, daughter Victoria.

## Owner casting decisions, 2026-11-27
- **Father (first generation): Gideon** (second speech model, very deep). Round 2, option 3. Chosen by the owner.
- **Mother (first generation): Celine** (second speech model, low). Round 2, option 3. Chosen by the owner.
- The owner did not mean a Chinese accent: the wanted style is an English anime-dub voice, deeper and edgier, like the two voices chosen above. The granddaughter must be higher in pitch than the mother.
- Round 3 (`marketing/audition/final_cast3/`) re-does the grandson and every character after him in that style. Not yet applied in `tools/gen_dialogue.py`.

## Correction from the owner (2026-11-27, later)
Only **Father = Gideon** and **Mother = Celine** are chosen. The table above is NOT locked: the owner said they liked voices *like* those numbers. Round 5 (`marketing/audition/final_cast5/`) gives four options per remaining character with the liked voice as option 1 and three similar new ones (natural English, lowered or deep, no Asian accent); the granddaughter set is all higher than the mother. Awaiting the owner's picks. Do not record new lines for these characters until they are chosen.

## FINAL CAST chosen by the owner (2026-11-27, third message) — see `tools/cast_final.json`
Grandson Blake (lowered 3), granddaughter Olivia, Lyra Claire (lowered 2; the owner also floated the deep male voice Caspian for her), Crimson Widow Elodie (and she must look older to suit the voice), Orren Callum (lowered 3), Monarch Hades (lowered 3), Frostbound King Josef (lowered 3), Pale Huntsman Victor (lowered 3), Gravewarden Dominus (lowered 3: "slightly less deep" than the audition). Father Gideon, Mother Celine. Existing takes for Lyra, Orren and the Monarch were lowered in place (`assets/audio/vo/lowered.json` records which, so it is never applied twice).
- **Crimson Widow: Giselle**, mean and aggressive delivery (owner, 2026-11-27; replaces Elodie). Rewrite her lines harsher, mocking and commanding; record at low stability for emotion. She keeps her current younger look.

## Final cast applied and recorded (2026-11-27) — recorded, unauditioned
`tools/cast_final.json` is now read by `tools/gen_dialogue.py` (tables `voices`, `voice_pitch`, `voice_stability` in `data/dialogue.json`) and `tools/voices.py` records from those tables. Nobody has listened to any of these takes.

| Role key | Voice | Model | Pitch (semitones) | Treatment |
|---|---|---|---|---|
| `forebear_m` / `forebear_f` (Generation I) | Gideon / Celine | second model | 0 | light room |
| `player_m` / `player_f` (Generation II) | Malcolm / Victoria | Inworld | 0 | light room / clarity |
| `heir_m` / `heir_f` (Generation III) | Blake / Olivia | Inworld | -3 / 0 | light room |
| `kept_m` / `kept_f` (the Kept = the second generation) | Malcolm / Victoria | Inworld | 0 | as the knight, slowed 7% (developer's reading of "a voice the player knows, slowed"; not an owner choice) |
| `lyra` | Claire | Inworld | -2 | light room |
| `widow` | Giselle, stability 0.15 | second model | 0 | bass +2 at 160 Hz, presence +2.5 at 2.8 kHz, light room |
| `orren`, `monarch`, `frostking`, `huntsman`, `gravewarden` | Callum, Hades, Josef, Victor, Dominus | Inworld | -3 each | light room |
| `witness`, `narrator`, `sentinel`/`executioner` | Hamish, Graham, Mortimer | Inworld | 0 | unchanged |
| `archivist` | Knox | second model, stability 0.8, light room | 0 | owner's pick 2026-11-29 (sentinel_memory_01/02; gravewarden_death_01/02 are still older Onyx takes) |
| `devourer` | Luna | second model | 0 | **provisional, not chosen by the owner** |

- **Who speaks with which protagonist voice.** A knight's line carries `"cast"` in the data: `forebear` for Generation I's four lines, `heir` for the knight's lines in Generation III's own scenes (`gen3_arrive`, `kept_*`, `monarch_g3_intro`, `monarch_g3_death`, `facility`); everything else is the second generation. The forebear's lines now have speaker `player` so the game picks `<line>_m` / `<line>_f` by the lineage's body, as it does for the knight.
- **Not solved, needs a code decision:** scenes shared by Generations II and III (road remarks, guardian challenges, sanctuary talks, `devourer_death`) have one take per body, in the second generation's voice. The Last Heir therefore speaks those lines as Malcolm / Victoria. Fixing it needs either `_g3` copies of those scenes (about 35 lines x 2 bodies, about 140 credits) or a per-generation file suffix in `src/core/story.gd`.
- **The Kept** has takes per body (`<line>_m.ogg`, `<line>_f.ogg`, lines marked `"by_body"`), but the game plays `<line>.ogg` for any speaker other than the knight, so `<line>.ogg` is a copy of the male take: a woman's lineage hears the wrong voice until `Story.audio_path` honours `by_body`.
- **Pitch** is applied once, at recording, by `tools/voices.py` (rubberband, tempo and formants kept) and written to `assets/audio/vo/lowered.json`. Never lower a file listed there again.
- **Loudness** is set by measurement to the median of the earlier takes (-18.4 LUFS integrated, peaks held under about -1.8 dBFS).
- **Ledger:** `assets/audio/vo/jobs.json` holds the job id, voice and cost of every take this tool paid for; a run that is interrupted collects the paid job instead of paying again.
- **The Witness is a free-roaming drone.** The sanctuary topic "The Mask" (`w_talk_mask`) was removed and `w_monarch_approach_03` now reads "And here I drift at your shoulder." Still mask-flavoured and left as written, for the owner to rule on: `witness_discovery_07` ("a happier ornament. Lift me down. I weigh very little"), `w_talk_smith_02` ("trusting nobody in a mask"), `w_talk_smith_03` ("looking at my rivets").
- **The Crimson Widow** was rewritten for the mean, commanding delivery (three lines, in `tools/gen_dialogue.py`). She still yields at the end; Lyra's and the Witness's lines about that are unchanged.
- **Text only by design:** the thirteen secret lines (`sx_*`); `tests/secrets.gd` requires that they have no audio.

## Orren restored to the owner's pick (2026-11-29)
The owner chose Barrett with the Scottish-brogue tag (`marketing/audition/hero_merchant_round/merchant_7_Barrett_brogue.mp3`). In the game
he had drifted from it: the old Callum lowering (−3) was still applied, the two rewritten intro lines were re-recorded without the
tag, and two brogue takes said their line twice (found by transcription). Now: `tools/voices.py` sends the role's `text_prefix`,
no lowering, all four lines re-recorded and checked by transcription; idle_01 and intro_03 trimmed to one reading.
Listening set: `marketing/audition/orren_fix/`. Not yet approved by ear.

## Direction, 2026-11-29 (owner, after the Phone Test 03 review)
Voices must be intimidating and grave, in the register of dark-fantasy soulslike games: weight, gravity, menace, grit;
never light, thin or theatrical. Companions (the Witness) too: weary and dry rather than chirpy. The female knight:
cold, commanding authority. The pattern the owner has approved before still holds: natural English voices lowered in
pitch, or very deep voices; no put-on accents. References the owner gives (real performers or game characters) describe
qualities only: never clone or imitate a specific person's or character's voice.

## Phone Test 04 casting: the father and the second heirs (2026-11-30)
Chosen by us from the existing auditions under the owner's decisions A6 and 17; nothing new generated, designed or
recorded. Reasons, measurements and listening reels: `docs/VOICE_SELECTION.md`, `marketing/voice_selection/`.
Not yet heard by anyone: the owner's ears decide.

| Role | Voice | Id | Runner-up | Status |
|---|---|---|---|---|
| Taren Marrek, the father (`forebear_m`) | Designed D (male), helmet chain when helmed | `jxvOuoC4RVD9hCJPClXU` | – | Kept; his four lines are recorded |
| Corran, the male second heir (`player_m`, `kept_m`) | Designed E (male), helmet chain when helmed | preview `zGUUde2VNAdYe3jwvhz4` (not yet saved to the library) | Designed F (male), `jstpPRmunx859p85LmTp` | Not recorded; his lines now play in D |
| Elin, the female second heir (`player_f`, `kept_f`) | Designed D (female), helmet chain when helmed | `Cftm1EJEZIbx8fg187B3` (in the library) | Designed E (female), `ci1QVjhZcRzTikoIDJ3E` | Not recorded; her lines now play in Victoria |

- Phone Test 03 is unchanged: male knight and father in male D, female knight in Victoria (`HELM_F`).
- Generation III (Ansel, Neve, `heir_m` / `heir_f`) is not part of this choice; the bible wants them younger than the
  second heirs. Until they are cast, Ansel's lines stay in male D and Neve's in Olivia.
- The casting page saved "E, helmet" as the owner's male-knight pick (2026-11-30 02:38 UTC) while male D was recorded;
  put that to the owner with the male reel.
