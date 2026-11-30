# Voice selection: the heirs and the father (Phone Test 04)

2026-11-30. Owner direction: `OWNER_DECISIONS_2026-11-30.md` A6 (the female knight's voice from the existing auditions)
and decision 17 (voice D for the father if it fits; the strongest existing voice for the younger male heir, chosen
independently; father and son distinct members of one family).

**Read this first.** Nobody, including the agent who wrote this, has listened to any of these voices. Nothing below says
a voice sounds good. The picks rest on three things only: the casting brief each voice was designed or chosen for, what
the owner already said or saved about it, and measurements made with local tools. **The final judgment is the owner's
ears**: the three reels in `marketing/voice_selection/` exist for that.

Nothing was generated, designed, recorded or cloned for this. No ElevenLabs, Higgsfield or other paid call was made;
cost **$0**. Phone Test 03 is unchanged: `data/`, `src/`, `assets/` and `tools/cast_final.json` were not touched.

## The picks

| Role | Pick | Runner-up | Main reasons (numbers below) |
|---|---|---|---|
| **Father, Taren Marrek** | **Designed D (male)**, kept, as recorded | none needed | Brief fits him; his four recorded lines are clean and level, no long pauses, 6.6 semitones of movement between lines |
| **Male heir, Corran** (and Ansel until Generation III is cast) | **Designed E (male)** | Designed F (male) | Same design brief as D, so a family voice; the most different from D of the three on timbre; the owner's own saved pick for the male knight on the casting page |
| **Female heir, Elin** (and Neve until Generation III is cast) | **Designed D (female)** | Designed E (female) | The owner's saved pick; the only female candidate with acted takes, which show the widest emotional movement measured and natural pauses; the lowest, most mature unprocessed female voice in the pool |

## What Phone Test 03 plays (unchanged)
- Male knight, every generation, the Kept and the father's four Generation I lines: designed D (male), voice id
  `jxvOuoC4RVD9hCJPClXU`, behind the knight's helmet chain (`tools/vo_designed.py`, masters in `art/vo_designed/`).
- Female knight: Victoria (Inworld) through the softened space-helmet chain `HELM_F` (`tools/voices.py`); clean masters
  in `art/vo_masters/player_f_pre_helm/` (git-ignored, only in this container).
- Generation III heirs: male D (the `heir_m` lines in `tools/vo_designed_lines.json`) and Olivia (Inworld), placeholders
  per the character bible.

## What exists
Every audition made for the playable knights, found in `marketing/audition/`, `art/vo_designed/` and `art/vo_masters/`:
**96 candidates, 201 files** (the full measured list is in the appendix).

| Role | Candidates | Where |
|---|---|---|
| Female heir | 43: designed A–C (round 1) and D–F (round 2), D's five acted situations; ElevenLabs presets (review rounds 1–2), Qwen/Seed (round 3), ElevenLabs library voices (6); Inworld rounds (`female_knight/`, `casting*/`, 16); the lowered `heroine_round1/` (3); Victoria's 45 game masters | `designed_round1/`, `designed_round2_knight_f/`, `designed_emotions/`, `review_round*/`, `elevenlabs_round/`, `female_knight/`, `heroine_round1/`, `casting*/` |
| Male heir | 52: designed A–C and D–F; D's 55 recorded heir lines; the protagonist rounds 1–3, the hero round, the catalogue reels; 20 Generation III grandson takes | `designed_round1/`, `designed_round2_knight_m/`, `art/vo_designed/`, `protagonist_round*/`, `hero_merchant_round/`, `casting*/`, `final_cast*/` |
| Father | Designed D's four recorded Generation I lines | `art/vo_designed/gen1_*_m.mp3` |

**The letters.** A–C are the first Voice Design round (2026-11-29), D–F the second (female 2026-11-29, male 2026-11-30),
one set per sex. "Voice D" therefore means two different voices: male D (`jxvOuoC4RVD9hCJPClXU`, in the game) and female D
(`Cftm1EJEZIbx8fg187B3`, saved in the owner's ElevenLabs library). Every designed preview, male and female, reads the same
passage: the father's petition at the throne ("Three villages have fallen silent… I did not climb this far to be told the
sum."), which makes them directly comparable.

**What the owner already said** (the casting page `https://claude.ai/artifact/35tK8WKhxLZpA8hLgBNzKD`, its saved picks read
from the page's database, and the commit history):
- Female, round 1 (A–C and today's Victoria, all through the male helmet): verdict "not right"; note "want same effect and
  similar vibe as man but female".
- Female, round 2 (D–F): pick **"D, helmet"** (2026-11-29 23:54 UTC). D's five acted situations: no verdict saved yet.
  `PT03_REMAINING.md`: "D, helmet not bad".
- Male, round 1: kept the then-current voice. Male, round 2 (D–F, after "I don't like main knight's voice"): the page's saved
  pick is **"E, helmet"** (2026-11-30 02:38 UTC, never changed). Sixteen minutes later commit `891eafa` recorded all 59 male
  lines in **D**, its message saying the owner "picked D (helmet)". No record explains the difference (a pick in chat is
  possible). Decision 17 now names D as the father's voice, so D stays the father either way.
- Earlier catalogue and Inworld rounds were passed over ("too light and modern", "all suck"), and the owner's later
  direction moved to the designed voices.

## Method (local tools only)
`tools/voice_selection/`: `inventory.py` (the candidate list), `measure.py`, `edges.py`, `wer.py`, `table.py`,
`mdtables.py`, `timbre.py`, `reel.py`. ffmpeg, numpy, librosa 1.0.1 (pyin pitch tracker, installed with pip) and faster-whisper `base.en`
(already cached, CPU, int8). Raw numbers per file: `marketing/voice_selection/measurements.json`.

| Measure | How |
|---|---|
| Pitch median, range | pyin, 55–420 Hz. Range = p90/p10 of voiced frames in semitones (st); spread = 1.48 × median absolute deviation in st. "Between takes" = p90/p10 of the per-take medians (how far the voice moves from one line or emotion to the next) |
| Speaking rate | Syllables (from the transcript) per second of the whole utterance; articulation rate = per second of sound only |
| Pauses | Energy gate (20 ms frames, above max(p95 − 35 dB, floor + 10 dB)); silences of 150 ms or more inside the utterance. Each pause of 0.7 s or more is checked against the transcript: after a full stop or in mid-sentence |
| Loudness | ffmpeg `ebur128`: integrated LUFS, loudness range, true peak |
| Clipping | Samples at full scale (\|x\| ≥ 0.999) at 48 kHz, and flat-topped runs |
| Noise floor | 5th percentile of 20 ms frame level, digital silence excluded; SNR = median speech level − floor |
| Cut endings | Loudest 10 ms block in the last 30 ms of sound, relative to speech level: within 25 dB means the take stops mid-sound |
| Transcript | faster-whisper `base.en`, word timings; word error rate against the scripted text; mean log-probability (lower = less certain) |
| Timbre distance | 19 MFCCs averaged over speech frames, standardised across the nine designed previews; Euclidean distance. Crude: a proxy for "how different", not a speaker-identity score |

**One trait of every Voice Design preview.** All twelve designed previews (A–F, both sexes) leave 0.8–1.9 s between
sentences, a pause share of 0.29–0.42 and 15–18 pauses of 0.7 s or more a minute, always at a full stop. The
production model behaves differently: designed D (male) went from 0.82–1.10 s gaps in its preview to a longest pause of
0.62 s in the father's lines and 0.80 s over the heir's 55; designed D (female) has a longest pause of 0.46 s in her five
acted takes. So the long gaps are the preview format, not the voice, and are not held against any designed candidate.
Ten of the twelve previews also stop mid-sound (the preview is cut, e.g. D male loses the last word "sum" in the
transcript); production takes do not (0 of 5 for female D, 1 of 59 for male D).

## Female heir (Elin)

| Candidate | Files | f0 median Hz | Range st | Between takes st | Artic. syll/s | Longest pause s | Clipped | Floor dBFS / SNR dB | Words wrong | Owner |
|---|---|---|---|---|---|---|---|---|---|---|
| **Designed D, preview** | `marketing/audition/designed_round2_knight_f/knight_f_d_raw.mp3` | 139 | 4.8 | – | 4.57 | 1.44 (preview gap) | 0 | −85 / 67 | 0 of 38 | **picked "D, helmet"** |
| **Designed D, five acted situations** | `marketing/audition/designed_emotions/knight_f_{1_normal,2_fear,3_exhausted,4_anger,5_serious}.mp3` | 134–240 (per take, below) | 9.9 (median) | **9.0** | 4.46 | **0.46** | 0 | −76 / 50 | 0 of 47 | no verdict yet |
| Designed E, preview | `…/designed_round2_knight_f/knight_f_e_raw.mp3` | 140 | **3.2** | – | 4.61 | 1.38 | 0 | −87 / 68 | 0 | not picked |
| Designed F, preview | `…/designed_round2_knight_f/knight_f_f_raw.mp3` | 140 | 3.6 | – | 4.60 | 1.76 | 0 | −87 / 68 | 0 | not picked |
| Designed A / B / C, previews | `…/designed_round1/knight_f_{a,b,c}_raw.mp3` | 156 / 154 / 160 | 4.3 / 3.8 / 5.0 | – | 4.8–5.0 | 1.24–1.52 | 0 | −88 / 68 | 0 | "not right" |
| Victoria (Phone Test 03), 45 game lines | `art/vo_masters/player_f_pre_helm/*_f.ogg` | 176 | 10.1 | 5.3 | **2.94** | 0.76 | 0 | **−68 / 46** | 3.6 % (one stale master) | "not right" through the helmet |
| Isabella (ElevenLabs preset, "regal, composed, low-middle") | `marketing/audition/review_round2/heroine_4_Isabella_raw.mp3` | 173 | 9.9 | – | 4.17 | 0.68 | 0 | −88 / 66 | – | no pick recorded |
| Karen (preset) | `marketing/audition/review_round/heroine_4_Karen_raw.mp3` | 137 | 9.4 | – | 3.76 | 0.66 | 0 | −86 / 63 | – | round not chosen |

Designed D, the five acted situations (one take each, `eleven_v4`, the model the game lines are recorded with):

| Situation | Line | f0 median Hz | Range st | Artic. syll/s | Speech level dBFS | Floor dBFS |
|---|---|---|---|---|---|---|
| Normal | "Hold the gate. I'll go ahead and see what's left of the ward." | 149 | 9.3 | 4.90 | −22 | −86 |
| Fear | "That thing should be dead. I watched it fall." | 240 | 5.6 | 3.29 | −25 | −63 (breath) |
| Exhaustion | "Give me a moment. Just… one moment." | 229 (breathy; tracker unreliable) | 16.6 | 2.38 | −34 | −64 (breath) |
| Anger | "You speak of people as though they were coin." | 221 | 10.0 | 4.46 | −21 | −87 |
| Serious story | "Then I'll finish what they started. Whatever it costs." | 134 | 14.0 | 4.78 | −26 | −76 |

**Pick: designed D (female).**
- *Brief and look.* Designed as "a female counterpart of the male knight: mature, grounded, low-mid, composed and regal",
  the character bible's candidate for Elin. At 139 Hz in the preview and 134–149 Hz in calm speech she is the lowest
  unprocessed female voice in the pool (only the pitch-lowered `heroine_round1` takes and Karen are lower), which suits
  the corrected concepts 10–12: a weathered, athletic woman who reads older than 30.
- *Emotional range.* The only female candidate with acted takes. She moves 9.0 st between situations (calm 134–149 Hz,
  anger and fear 221–240 Hz, exhaustion drops to −34 dBFS and breath), against 5.3 st across Victoria's 45 game lines.
  Within a line, 9.3–14 st on the calm and serious takes: not monotone.
- *Natural timing.* In the acted takes the longest pause is 0.46 s and pauses are 9 % of the time; no pause of 0.7 s or
  more. Articulation 4.5–4.9 syllables a second when calm, slowing to 2.4 when exhausted, as the directions asked.
- *Clean.* No clipped samples; floor −85 to −87 dBFS on the full-voice takes; every word transcribed as scripted; no cut
  ending in the acted takes.
- *Risks for the owner's ear.* Anger is 6.8 st above her normal take: it may read as a raised voice where the bible wants
  "low, wary, plain; never melodrama". Only 17.7 s of acted material exists. Fear and exhaustion carry audible breath
  (floor −63 dBFS). The A6 test "natural, composed, intelligent and confident" cannot be measured: listen.

**Runner-up: designed E (female).** The same brief and the same depth (140 Hz), clean (−87 dBFS, 0 clipped), but the
narrowest pitch range of the female pool (3.2 st in the preview, against D's 4.8 on the same words), the flattest
delivery measured, and no acted takes. The owner chose D over it on the same page.

**Also in the reel.** F (as E, 3.6 st, its preview is cut hardest at the end). **Victoria**, the no-cost fallback: already
recorded for all 45 lines, natural short pauses, but 2.9–4.7 st higher than D's calm takes (176 Hz), the slowest articulation
of the shortlist (2.94 syllables a second), a noise floor about 20 dB higher than the designed voices (−68 dBFS, SNR 46),
and the owner's "not right" through the helmet. **Isabella**, the best-measured non-designed voice on this brief (9.9 st
range, 0.68 s longest pause, clean), with no owner response recorded.

## Male heir (Corran)

| Candidate | Files | f0 median Hz | Range st | Artic. syll/s | Longest pause s | Clipped | Floor dBFS / SNR dB | Cut ending | Spectral centroid Hz | Timbre distance from D | ASR log-prob | Owner |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Designed D (the father), preview | `marketing/audition/designed_round2_knight_m/knight_m_d_raw.mp3` | 91 | 5.1 | 4.29 | 1.10 | 0 | −88 / 68 | yes, last word lost | 1010 | – | −0.16 | recorded |
| **Designed E, preview** | `…/designed_round2_knight_m/knight_m_e_raw.mp3` | 84 | 4.2 | 4.39 | 1.24 | 0 | −88 / 69 | yes (−17 dB) | **1102** | **4.15** | **−0.44** | **saved pick "E, helmet"** |
| Designed F, preview | `…/designed_round2_knight_m/knight_m_f_raw.mp3` | 85 | **5.8** | 4.24 | 1.54 | 0 | −88 / 68 | no | 923 | 3.48 | −0.23 | – |
| Designed A, preview | `…/designed_round1/knight_m_a_raw.mp3` | 92 | 3.2 | 5.56 | 1.44 | 0 | −88 / 70 | yes | 887 | 4.46 | −0.23 | passed over |
| Designed B / C, previews | `…/designed_round1/knight_m_{b,c}_raw.mp3` | 87 / 87 | **2.3 / 2.6** | 4.9 / 5.4 | 1.92 / 1.62 | 0 | −88 / 69 | B yes | 1009 / 804 | 7.63 / 7.29 | −0.26 / −0.27 | passed over |
| Holden (hero round, light room) | `marketing/audition/hero_merchant_round/hero_2_Holden.mp3` | 108 | 11.6 | 3.93 | 0.76 | 0 | −82 / 65 | no | – | – | −0.30 | Sterling chosen over him |

**Pick: designed E (male).**
- *One family, two people.* E was designed to the same brief as D ("mature, grounded, warm low-mid, not a generic deep
  fantasy voice; a match for female voice D"), so he shares the father's register and plain manner. On the same words
  he is the most different from D of the three round-2 voices: the brightest (spectral centroid 1102 Hz against D's
  1010), and the furthest on the timbre measure (4.15, against F's 3.48). A and B/C are further still but nearly
  monotone in their previews (2.3–3.2 st) and were passed over by the owner.
- *The owner's own pick.* E is the only male voice the owner saved a pick for on the casting page.
- *Clean.* No clipping, floor −88 dBFS, every word transcribed correctly.
- *Risks for the owner's ear.* E is 1.4 st **lower** than D on the same text (84 against 91 Hz), so the difference
  between father and son is timbre, not a younger, higher pitch; if the son should sound plainly younger, that has to be
  heard, not measured. The transcriber was least certain of E among the designed voices (log-prob −0.44; "three" and
  "sum" low confidence): his diction may be softer. Only the 15 s preview exists: E's emotional range is unmeasured.
  The preview format's long gaps apply; D's production takes suggest they disappear in recording (above).

**Runner-up: designed F (male).** The widest pitch range of the round-2 voices (5.8 st), a clean ending and confident
transcription (−0.23), but the closest to D (timbre distance 3.48, the same 85 Hz) and the longest gaps (1.54 s).

**Also in the reel.** A (round 1, 3.2 st, owner passed over) and Holden, the one non-designed contrast: a natural,
higher (108 Hz, 2.9 st above D's preview) and much more animated read (11.6 st), from a round the owner passed over.

## Father (Taren)

**Keep designed D (male), as recorded.** Its brief, "mature, grounded, warm low-mid baritone, plain neutral British", is
Taren's (42, weathered, patient, "level, not afraid; hard when pushed, never loud"). His four recorded lines
(`art/vo_designed/gen1_throne_01_m.mp3`, `gen1_throne_03_m.mp3`, `gen1_records_01_m.mp3`, `gen1_seal_03_m.mp3`): median
133 Hz across lines (98 Hz on the level opening line, 157 Hz on the line directed "hard"), 6.6 st between lines, 8.6 st
within a line, articulation 4.4 syllables a second, longest pause 0.62 s, no clipping, floor −87 dBFS (one line −62),
transcripts word-perfect, no cut endings. Nothing measured argues against keeping him.

## Family
On the same passage: father D 91 Hz, son E 84 Hz, daughter D 139 Hz (8.6 st above the son). Father and son share the
design brief and register and differ in timbre (above). The female D was designed as the male knight's counterpart, so
she belongs to the same family by design. Whether the three sound like one family is for the ear.

## Reels (AAC, mono, 48 kHz, −16 LUFS integrated, true peak below −1.5 dBTP)
Each take is trimmed of digital silence, given a 10–15 ms fade at each end (only to stop clicks on the cut previews),
normalised to −16 LUFS on its own so no candidate wins by being louder, then the reel is normalised again. Dry: no helmet,
no room; the game adds the helmet chain afterwards. 2.5 s of silence between candidates, 1.0 s (0.8 s in the family reel)
between lines of one candidate. No announcements (nothing was recorded); the times below say who is speaking.

`marketing/voice_selection/female_heir_reel.m4a` (1:42)

| Time | Candidate | Source |
|---|---|---|
| 0:00 | **D (pick)**, the petition passage | `designed_round2_knight_f/knight_f_d_raw.mp3` |
| 0:16 | **D**, normal · 0:21 fear · 0:25 exhaustion · 0:30 anger · 0:33 serious | `designed_emotions/knight_f_1…5_*.mp3` |
| 0:39 | E (runner-up), the same passage | `designed_round2_knight_f/knight_f_e_raw.mp3` |
| 0:57 | F, the same passage | `designed_round2_knight_f/knight_f_f_raw.mp3` |
| 1:16 | Victoria (Phone Test 03, before the helmet): "I die, and I wake here…" · 1:22 "I see a kingdom…" · 1:27 "All these years…" | `art/vo_masters/player_f_pre_helm/w_talk_return_01_f, monarch_intro_02_f, gen2_seal_01_f` |
| 1:33 | Isabella | `review_round2/heroine_4_Isabella_raw.mp3` |

`marketing/voice_selection/male_heir_reel.m4a` (1:00)

| Time | Candidate | Source |
|---|---|---|
| 0:00 | **E (pick)**, the petition passage | `designed_round2_knight_m/knight_m_e_raw.mp3` |
| 0:18 | F (runner-up), the same passage | `designed_round2_knight_m/knight_m_f_raw.mp3` |
| 0:37 | A, the same passage (plus "Then another will come, better prepared.") | `designed_round1/knight_m_a_raw.mp3` |
| 0:56 | Holden: "I die, and I wake here. What does that make me?" | `hero_merchant_round/hero_2_Holden.mp3` |

`marketing/voice_selection/family_reel.m4a` (1:00): the same words in three voices, then one line from the same scene.

| Time | Who | Source |
|---|---|---|
| 0:00 | Father, D, his recorded game lines (the same five sentences) | `art/vo_designed/gen1_throne_01_m, gen1_throne_03_m, gen1_records_01_m` |
| 0:16 | Son, E, the same passage | `designed_round2_knight_m/knight_m_e_raw.mp3` |
| 0:34 | Daughter, D, the same passage | `designed_round2_knight_f/knight_f_d_raw.mp3` |
| 0:53 | Father: "You speak of people as though they were coin." (recorded, "hard") | `art/vo_designed/gen1_throne_03_m.mp3` |
| 0:58 | Daughter: the same line (acted, anger) | `designed_emotions/knight_f_4_anger.mp3` |

No take of E speaking that line exists, so the son is missing from the second part.

## What is missing
- **Only one audition for the son's pick and its runner-up.** E and F each have one 15 s preview; neither has acted takes,
  so their emotional range is unknown. The female D has five acted lines (17.7 s); every other female candidate has one take.
- **Neither E nor its runner-up is saved** in the owner's ElevenLabs voice library (E is preview id
  `zGUUde2VNAdYe3jwvhz4`; at least 5 of the 10 library slots are in use per `SPENDING_LOG.md`). Recording Corran's Phone Test 04 lines needs
  that save first; a preview id may expire. Nothing was saved or recorded here.
- **Recording is still to do** (owner's plan characters, not money): Corran's Chapter I lines in E (the heir's 55
  existing male lines are in D, so they would all change voice), and all 28 of Elin's Chapter I lines in female D.
  Owner listening first.
- **The male-knight pick conflict** (casting page E, recording D) should be put to the owner with the male reel.
- **Generation III** (Ansel, Neve): the bible wants younger voices than the second heirs. This selection covers Chapter I;
  the measured grandson pool is in the appendix, and male D / Olivia stay as placeholders.
- **Documents another agent owns** still say "male heir = D, female undecided": `CHARACTER_BIBLE.md`,
  `CHAPTER1_IMPLEMENTATION_PLAN.md` (section 3), `CHAPTER1_SCRIPT.md`, `STORY_BIBLE.md` (open decision 17). Not edited here.
- One clean master is out of date: `art/vo_masters/player_f_pre_helm/awakening_06_f.ogg` reads an older line; the game file
  `assets/audio/vo/awakening_06_f.ogg` reads the current one.

## Appendix: every candidate measured
Multi-file candidates show the median of per-file values (cut endings as takes cut / takes). Pitch of processed or pitch-
lowered takes (`heroine_round1`, `*_low*`) is as processed. Cut endings count takes that stop within 25 dB of speech level.


### Female heir

| Candidate | Round | File(s) | f0 median Hz | Pitch range st | Pitch spread st | Between takes st | Syll/s | Artic. syll/s | Pause share | Longest pause s | Pauses ≥0.7 s per min | LUFS | LRA LU | True peak dBTP | Clipped | Noise floor dBFS | SNR dB | Cut endings | ASR log-prob |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Designed A (f) | designed_round1 | `marketing/audition/designed_round1/knight_f_a_raw.mp3` | 156 | 4.3 | 1.6 | – | 3.23 | 5.04 | 0.36 | 1.52 | 17.0 | -17.8 | 3.2 | -1.2 | 0 | -88 | 68 | 1/1 | -0.17 |
| Designed B (f) | designed_round1 | `marketing/audition/designed_round1/knight_f_b_raw.mp3` | 154 | 3.8 | 1.6 | – | 3.01 | 4.77 | 0.37 | 1.44 | 15.8 | -17.9 | 3.5 | -1.8 | 0 | -87 | 68 | 1/1 | -0.27 |
| Designed C (f) | designed_round1 | `marketing/audition/designed_round1/knight_f_c_raw.mp3` | 160 | 5.0 | 1.9 | – | 3.19 | 4.85 | 0.34 | 1.24 | 16.8 | -17.2 | 3.4 | -2.1 | 0 | -88 | 69 | 1/1 | -0.19 |
| Designed D (f) | designed_round2_knight_f | `marketing/audition/designed_round2_knight_f/knight_f_d_raw.mp3` | 139 | 4.8 | 1.6 | – | 3.03 | 4.57 | 0.34 | 1.44 | 15.8 | -17.1 | 3.9 | -1.4 | 0 | -85 | 67 | 1/1 | -0.21 |
| Designed E (f) | designed_round2_knight_f | `marketing/audition/designed_round2_knight_f/knight_f_e_raw.mp3` | 140 | 3.2 | 1.2 | – | 2.96 | 4.61 | 0.36 | 1.38 | 15.5 | -18.0 | 2.5 | -2.4 | 0 | -87 | 68 | 1/1 | -0.26 |
| Designed F (f) | designed_round2_knight_f | `marketing/audition/designed_round2_knight_f/knight_f_f_raw.mp3` | 140 | 3.6 | 1.2 | – | 2.88 | 4.60 | 0.38 | 1.76 | 15.0 | -17.8 | 3.3 | -2.7 | 0 | -87 | 68 | 1/1 | -0.21 |
| Designed D (f), five situations | designed_emotions | `marketing/audition/designed_emotions/` (5 files, `knight_f_*`) | 221 | 9.9 | 3.1 | 9.0 | 3.99 | 4.46 | 0.09 | 0.46 | 0.0 | -18.1 | 1.4 | -1.5 | 0 | -76 | 50 | 0/5 | -0.37 |
| Karen | review_round | `marketing/audition/review_round/heroine_4_Karen_raw.mp3` | 137 | 9.4 | 3.7 | – | 3.18 | 3.76 | 0.15 | 0.66 | 0.0 | -20.2 | 1.7 | -2.4 | 0 | -86 | 63 | 0/1 | -0.29 |
| Linda | review_round | `marketing/audition/review_round/heroine_5_Linda_raw.mp3` | 151 | 10.0 | 4.3 | – | 3.29 | 4.02 | 0.18 | 0.54 | 0.0 | -16.1 | 2.9 | -0.6 | 0 | -86 | 66 | 0/1 | -0.20 |
| Vesper | review_round | `marketing/audition/review_round/heroine_6_Vesper_raw.mp3` | 180 | 10.1 | 4.8 | – | 3.47 | 4.14 | 0.16 | 0.58 | 0.0 | -20.0 | 2.3 | -3.6 | 0 | -88 | 65 | 0/1 | -0.26 |
| Isabella | review_round2 | `marketing/audition/review_round2/heroine_4_Isabella_raw.mp3` | 173 | 9.9 | 4.2 | – | 3.27 | 4.17 | 0.21 | 0.68 | 0.0 | -17.9 | 3.1 | -3.9 | 0 | -88 | 66 | 0/1 | -0.25 |
| Helena | review_round2 | `marketing/audition/review_round2/heroine_5_Helena_raw.mp3` | 181 | 10.6 | 5.0 | – | 3.45 | 4.15 | 0.17 | 0.56 | 0.0 | -27.7 | 1.6 | -11.3 | 0 | -86 | 53 | 1/1 | -0.22 |
| Livia | review_round2 | `marketing/audition/review_round2/heroine_6_Livia_raw.mp3` | 202 | 10.3 | 4.0 | – | 3.34 | 4.13 | 0.19 | 0.64 | 0.0 | -22.0 | 1.4 | -5.3 | 0 | -87 | 59 | 0/1 | -0.32 |
| Nora i1 | review_round3 | `marketing/audition/review_round3/heroine_Nora_i1_raw.mp3` | 155 | 6.5 | 2.2 | – | 3.57 | 5.32 | 0.33 | 1.06 | 15.3 | -13.8 | 2.5 | -0.1 | 0 | -63 | 50 | 0/1 | -0.33 |
| Nora i2 | review_round3 | `marketing/audition/review_round3/heroine_Nora_i2_raw.mp3` | 148 | 7.4 | 2.7 | – | 2.89 | 3.79 | 0.24 | 0.78 | 6.2 | -14.7 | 2.8 | -0.2 | 0 | -68 | 51 | 0/1 | -0.30 |
| Nora i3 | review_round3 | `marketing/audition/review_round3/heroine_Nora_i3_raw.mp3` | 156 | 8.4 | 3.0 | – | 3.41 | 4.46 | 0.23 | 0.68 | 0.0 | -14.0 | 2.6 | -0.2 | 0 | -67 | 52 | 0/1 | -0.16 |
| described | review_round3 | `marketing/audition/review_round3/heroine_described_raw.mp3` | 162 | 22.7 | 4.1 | – | 2.20 | 4.61 | 0.52 | 4.88 | 9.4 | -27.5 | 8.2 | -13.2 | 0 | -76 | 48 | 1/1 | -0.34 |
| blondie | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_blondie_raw.mp3` | 246 | 10.0 | 4.1 | – | 3.42 | 4.26 | 0.20 | 0.52 | 0.0 | -18.8 | 2.3 | -2.1 | 0 | -86 | 61 | 1/1 | -0.34 |
| cate | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_cate_raw.mp3` | 201 | 8.6 | 3.6 | – | 3.53 | 4.56 | 0.23 | 0.66 | 0.0 | -19.4 | 5.5 | -2.7 | 0 | -87 | 62 | 0/1 | -0.25 |
| haunting | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_haunting_raw.mp3` | 225 | 6.9 | 3.0 | – | 3.26 | 4.11 | 0.21 | 0.54 | 0.0 | -20.4 | 2.8 | -5.9 | 0 | -87 | 61 | 0/1 | -0.31 |
| juliet | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_juliet_raw.mp3` | 180 | 16.1 | 7.3 | – | 3.27 | 3.86 | 0.15 | 0.56 | 0.0 | -26.2 | 3.7 | -7.5 | 0 | -86 | 56 | 0/1 | -0.25 |
| kristen | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_kristen_raw.mp3` | 219 | 9.5 | 4.5 | – | 3.22 | 3.87 | 0.17 | 0.54 | 0.0 | -19.7 | 3.9 | -1.4 | 0 | -73 | 48 | 0/1 | -0.24 |
| maven | elevenlabs_round | `marketing/audition/elevenlabs_round/heroine_maven_raw.mp3` | 170 | 17.6 | 4.9 | – | 3.51 | 4.52 | 0.22 | 0.66 | 0.0 | -24.9 | 2.6 | -7.1 | 0 | -87 | 58 | 0/1 | -0.27 |
| Elizabeth | female_knight | `marketing/audition/female_knight/player_f_1_Elizabeth.mp3` | 189 | 8.9 | 3.7 | – | 2.16 | 2.60 | 0.17 | 0.60 | 0.0 | -18.7 | 3.0 | -1.9 | 0 | -68 | 48 | 0/1 | -0.24 |
| Victoria | female_knight | `marketing/audition/female_knight/player_f_2_Victoria.mp3` | 183 | 15.0 | 5.3 | – | 2.34 | 2.92 | 0.20 | 0.54 | 0.0 | -18.7 | 3.0 | -2.6 | 0 | -68 | 48 | 0/1 | -0.26 |
| Serena | female_knight | `marketing/audition/female_knight/player_f_3_Serena.mp3` | 172 | 7.3 | 2.8 | – | 2.67 | 3.17 | 0.16 | 0.44 | 0.0 | -18.8 | 2.8 | -2.7 | 0 | -66 | 47 | 0/1 | -0.28 |
| Veronica | female_knight | `marketing/audition/female_knight/player_f_4_Veronica.mp3` | 161 | 5.8 | 2.7 | – | 2.61 | 3.19 | 0.18 | 0.50 | 0.0 | -19.3 | 4.1 | -2.0 | 0 | -69 | 46 | 0/1 | -0.22 |
| Elodie low2 helm | heroine_round1 | `marketing/audition/heroine_round1/heroine1__1_Elodie_low2_helm.mp3` | 134 | 13.3 | 6.1 | – | 2.48 | 3.20 | 0.23 | 0.72 | 13.5 | -17.5 | 0.8 | -2.5 | 0 | -73 | 56 | 0/1 | -0.31 |
| Karen low2 helm | heroine_round1 | `marketing/audition/heroine_round1/heroine1__2_Karen_low2_helm.mp3` | 125 | 9.7 | 1.9 | – | 2.40 | 3.22 | 0.25 | 0.72 | 13.1 | -17.9 | 2.3 | -2.4 | 0 | -79 | 58 | 0/1 | -0.34 |
| Soraya low2 helm | heroine_round1 | `marketing/audition/heroine_round1/heroine1__3_Soraya_low2_helm.mp3` | 149 | 12.7 | 5.8 | – | 2.52 | 3.29 | 0.23 | 0.56 | 0.0 | -17.8 | 2.0 | -2.5 | 0 | -82 | 63 | 0/1 | -0.44 |
| Bella | casting | `marketing/audition/casting/player_f_1_Bella.mp3` | 243 | 18.4 | 4.6 | – | 3.70 | 4.08 | 0.09 | 0.26 | 0.0 | -20.7 | 0.8 | -4.8 | 0 | -68 | 45 | 0/1 | -0.32 |
| Vera | casting | `marketing/audition/casting/player_f_2_Vera.mp3` | 235 | 9.6 | 2.7 | – | 3.47 | 3.80 | 0.09 | 0.22 | 0.0 | -24.2 | 1.2 | -10.1 | 0 | -58 | 30 | 0/1 | -0.29 |
| Imogen | casting | `marketing/audition/casting/player_f_3_Imogen.mp3` | 262 | 10.3 | 4.0 | – | 3.68 | 4.29 | 0.14 | 0.28 | 0.0 | -21.7 | 1.0 | -7.8 | 0 | -85 | 61 | 0/1 | -0.30 |
| Onyx | casting_v2 | `marketing/audition/casting_v2/player_f_1_Onyx.mp3` | 159 | 10.0 | 3.4 | – | 2.86 | 3.28 | 0.13 | 0.58 | 0.0 | -36.6 | 2.3 | -21.1 | 0 | -87 | 47 | 0/1 | -0.32 |
| Reid | casting_v2 | `marketing/audition/casting_v2/player_f_2_Reid.mp3` | 142 | 26.8 | 5.9 | – | 2.90 | 3.19 | 0.09 | 0.36 | 0.0 | -33.5 | 1.2 | -13.0 | 0 | -66 | 28 | 0/1 | -0.29 |
| Ginger | casting_v2 | `marketing/audition/casting_v2/player_f_3_Ginger.mp3` | 141 | 11.1 | 4.3 | – | 2.65 | 3.07 | 0.13 | 0.62 | 0.0 | -25.4 | 1.0 | -10.5 | 0 | -87 | 58 | 0/1 | -0.36 |
| Anika | casting_v3 | `marketing/audition/casting_v3/player_f_1_Anika.mp3` | 221 | 9.9 | 3.6 | – | 3.55 | 4.72 | 0.25 | 0.56 | 0.0 | -17.0 | 20.0 | -2.6 | 0 | -86 | 64 | 0/1 | -0.32 |
| Roxie | casting_v3 | `marketing/audition/casting_v3/player_f_2_Roxie.mp3` | 216 | 7.1 | 3.3 | – | 3.50 | 4.55 | 0.23 | 0.50 | 0.0 | -17.1 | 20.0 | -2.0 | 0 | -87 | 65 | 0/1 | -0.32 |
| Opal | casting_v3 | `marketing/audition/casting_v3/player_f_3_Opal.mp3` | 237 | 15.4 | 5.9 | – | 3.52 | 4.50 | 0.22 | 0.56 | 0.0 | -17.5 | 20.2 | -1.9 | 0 | -86 | 66 | 0/1 | -0.32 |
| Abby | casting_v4 | `marketing/audition/casting_v4/player_f_1_Abby.mp3` | 351 | 10.7 | 2.8 | – | 3.36 | 4.13 | 0.19 | 0.46 | 0.0 | -17.6 | 20.1 | -2.1 | 0 | -69 | 48 | 0/1 | -0.29 |
| Julia | casting_v4 | `marketing/audition/casting_v4/player_f_2_Julia.mp3` | 234 | 11.0 | 3.8 | – | 3.57 | 4.31 | 0.17 | 0.44 | 0.0 | -17.3 | 0.6 | -2.0 | 0 | -69 | 50 | 0/1 | -0.31 |
| Olivia | casting_v4 | `marketing/audition/casting_v4/player_f_3_Olivia.mp3` | 237 | 9.1 | 5.6 | – | 4.63 | 5.21 | 0.11 | 0.24 | 0.0 | -19.4 | 0.0 | -2.0 | 0 | -74 | 52 | 0/1 | -0.26 |
| Victoria (Inworld), Phone Test 03 voice, clean masters | in_game_PT03 | `art/vo_masters/player_f_pre_helm/` (45 files) | 176 | 10.1 | 3.7 | 5.3 | 2.67 | 2.94 | 0.13 | 0.76 | 1.2 | -18.3 | 0.0 | -1.2 | 0 | -68 | 46 | 0/45 | -0.41 |

### Male heir

| Candidate | Round | File(s) | f0 median Hz | Pitch range st | Pitch spread st | Between takes st | Syll/s | Artic. syll/s | Pause share | Longest pause s | Pauses ≥0.7 s per min | LUFS | LRA LU | True peak dBTP | Clipped | Noise floor dBFS | SNR dB | Cut endings | ASR log-prob |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Designed A (m) | designed_round1 | `marketing/audition/designed_round1/knight_m_a_raw.mp3` | 92 | 3.2 | 1.3 | – | 3.32 | 5.56 | 0.40 | 1.44 | 17.5 | -16.6 | 3.6 | -0.7 | 0 | -88 | 70 | 1/1 | -0.23 |
| Designed B (m) | designed_round1 | `marketing/audition/designed_round1/knight_m_b_raw.mp3` | 87 | 2.3 | 0.9 | – | 2.86 | 4.90 | 0.42 | 1.92 | 15.0 | -18.1 | 4.2 | -0.7 | 0 | -87 | 68 | 1/1 | -0.26 |
| Designed C (m) | designed_round1 | `marketing/audition/designed_round1/knight_m_c_raw.mp3` | 87 | 2.6 | 1.0 | – | 3.42 | 5.40 | 0.37 | 1.62 | 18.0 | -17.5 | 2.2 | -1.2 | 0 | -88 | 70 | 0/1 | -0.27 |
| Designed D (m) | designed_round2_knight_m | `marketing/audition/designed_round2_knight_m/knight_m_d_raw.mp3` | 91 | 5.1 | 2.2 | – | 3.06 | 4.29 | 0.29 | 1.10 | 16.3 | -17.2 | 3.0 | -1.3 | 0 | -88 | 68 | 1/1 | -0.16 |
| Designed E (m) | designed_round2_knight_m | `marketing/audition/designed_round2_knight_m/knight_m_e_raw.mp3` | 84 | 4.2 | 1.8 | – | 2.99 | 4.39 | 0.32 | 1.24 | 15.6 | -17.7 | 3.1 | -1.4 | 0 | -88 | 69 | 1/1 | -0.44 |
| Designed F (m) | designed_round2_knight_m | `marketing/audition/designed_round2_knight_m/knight_m_f_raw.mp3` | 85 | 5.8 | 2.5 | – | 2.84 | 4.24 | 0.33 | 1.54 | 14.8 | -17.9 | 4.3 | -1.6 | 0 | -88 | 68 | 0/1 | -0.23 |
| Designed D (m), the heir's recorded lines | in_game_PT03 | `art/vo_designed/` (55 files) | 110 | 7.9 | 2.4 | 9.9 | 3.39 | 3.57 | 0.11 | 0.80 | 0.5 | -19.6 | 0.0 | -1.0 | 0 | -88 | 64 | 1/55 | -0.36 |
| Caspian | protagonist_round | `marketing/audition/protagonist_round/protagonist__1_Caspian.mp3` | 91 | 8.4 | 2.8 | – | 3.13 | 4.03 | 0.22 | 0.60 | 0.0 | -18.3 | 3.3 | -3.4 | 0 | -86 | 66 | 0/1 | -0.27 |
| Barrett | protagonist_round | `marketing/audition/protagonist_round/protagonist__2_Barrett.mp3` | 109 | 7.9 | 3.4 | – | 3.34 | 3.91 | 0.15 | 0.38 | 0.0 | -17.9 | 1.8 | -1.9 | 0 | -77 | 58 | 0/1 | -0.25 |
| Holden | protagonist_round | `marketing/audition/protagonist_round/protagonist__3_Holden.mp3` | 102 | 18.4 | 6.1 | – | 3.29 | 3.98 | 0.17 | 0.52 | 0.0 | -17.9 | 1.2 | -1.9 | 0 | -82 | 63 | 0/1 | -0.25 |
| Vlad | protagonist_round2 | `marketing/audition/protagonist_round2/protagonist2__1_Vlad.mp3` | 75 | 11.7 | 5.9 | – | 2.70 | 3.16 | 0.14 | 0.54 | 0.0 | -18.6 | 2.5 | -2.1 | 0 | -80 | 60 | 0/1 | -0.25 |
| Alistair low3 | protagonist_round2 | `marketing/audition/protagonist_round2/protagonist2__2_Alistair_low3.mp3` | 68 | 12.6 | 5.6 | – | 2.94 | 3.37 | 0.13 | 0.44 | 0.0 | -18.1 | 2.7 | -2.1 | 0 | -82 | 63 | 0/1 | -0.28 |
| Caspian low4 | protagonist_round2 | `marketing/audition/protagonist_round2/protagonist2__3_Caspian_low4.mp3` | 73 | 7.7 | 2.7 | – | 2.99 | 3.85 | 0.22 | 0.58 | 0.0 | -18.2 | 3.6 | -2.7 | 0 | -86 | 68 | 0/1 | -0.28 |
| Sterling low4 | protagonist_round2 | `marketing/audition/protagonist_round2/protagonist2__4_Sterling_low4.mp3` | 79 | 10.7 | 4.7 | – | 3.02 | 3.86 | 0.22 | 0.68 | 0.0 | -17.7 | 2.4 | -1.8 | 0 | -82 | 62 | 0/1 | -0.28 |
| Alistair dry | protagonist_round3 | `marketing/audition/protagonist_round3/protagonist3__1_Alistair_dry.mp3` | 90 | 16.0 | 6.7 | – | 3.12 | 3.66 | 0.15 | 0.52 | 0.0 | -17.8 | 1.4 | -2.8 | 0 | -88 | 69 | 0/1 | -0.23 |
| Bob dry | protagonist_round3 | `marketing/audition/protagonist_round3/protagonist3__2_Bob_dry.mp3` | 107 | 9.3 | 3.6 | – | 3.23 | 4.06 | 0.21 | 0.58 | 0.0 | -17.9 | 2.1 | -1.9 | 0 | -85 | 62 | 0/1 | -0.25 |
| Vlad dry | protagonist_round3 | `marketing/audition/protagonist_round3/protagonist3__3_Vlad_dry.mp3` | 76 | 12.1 | 5.8 | – | 2.72 | 3.20 | 0.15 | 0.46 | 0.0 | -18.2 | 1.7 | -2.7 | 0 | -87 | 68 | 0/1 | -0.27 |
| Holden | hero_merchant_round | `marketing/audition/hero_merchant_round/hero_2_Holden.mp3` | 108 | 11.6 | 3.7 | – | 2.88 | 3.93 | 0.27 | 0.76 | 15.7 | -16.2 | 0.4 | -1.9 | 0 | -82 | 65 | 0/1 | -0.30 |
| Desmond | hero_merchant_round | `marketing/audition/hero_merchant_round/hero_3_Desmond.mp3` | 104 | 18.5 | 5.9 | – | 2.82 | 3.87 | 0.27 | 0.70 | 15.4 | -16.3 | 0.6 | -1.9 | 0 | -63 | 47 | 0/1 | -0.30 |
| Sterling low2 | hero_merchant_round | `marketing/audition/hero_merchant_round/hero_1_Sterling_low2.mp3` | 92 | 13.1 | 3.7 | – | 2.86 | 3.99 | 0.28 | 0.74 | 15.6 | -16.7 | 1.3 | -1.8 | 0 | -85 | 66 | 0/1 | -0.32 |
| Brooks | casting | `marketing/audition/casting/player_m_1_Brooks.mp3` | 128 | 15.5 | 6.2 | – | 3.68 | 4.17 | 0.12 | 0.38 | 0.0 | -18.8 | 1.3 | -4.7 | 0 | -74 | 56 | 0/1 | -0.30 |
| Holden | casting | `marketing/audition/casting/player_m_2_Holden.mp3` | 119 | 25.5 | 8.9 | – | 3.75 | 4.29 | 0.13 | 0.34 | 0.0 | -18.2 | 20.2 | -3.0 | 0 | -65 | 46 | 0/1 | -0.31 |
| Desmond | casting | `marketing/audition/casting/player_m_3_Desmond.mp3` | 166 | 14.3 | 5.5 | – | 3.59 | 4.17 | 0.14 | 0.28 | 0.0 | -25.2 | 1.2 | -9.7 | 0 | -68 | 39 | 1/1 | -0.31 |
| Gideon | casting_v2 | `marketing/audition/casting_v2/player_m_1_Gideon.mp3` | 73 | 11.6 | 3.9 | – | 3.14 | 3.57 | 0.12 | 0.48 | 0.0 | -23.6 | 0.5 | -9.1 | 0 | -87 | 66 | 0/1 | -0.32 |
| Caspian | casting_v2 | `marketing/audition/casting_v2/player_m_2_Caspian.mp3` | 89 | 10.4 | 3.0 | – | 2.91 | 3.35 | 0.13 | 0.58 | 0.0 | -21.2 | 0.7 | -6.9 | 0 | -86 | 64 | 0/1 | -0.32 |
| Alistair | casting_v2 | `marketing/audition/casting_v2/player_m_3_Alistair.mp3` | 86 | 21.9 | 8.8 | – | 2.89 | 3.16 | 0.08 | 0.38 | 0.0 | -23.0 | 0.7 | -7.1 | 0 | -82 | 59 | 0/1 | -0.32 |
| Barrett | casting_v3 | `marketing/audition/casting_v3/player_m_1_Barrett.mp3` | 149 | 13.4 | 5.9 | – | 3.70 | 4.67 | 0.21 | 0.54 | 0.0 | -20.5 | 0.0 | -2.0 | 0 | -81 | 57 | 0/1 | -0.31 |
| Sterling | casting_v3 | `marketing/audition/casting_v3/player_m_2_Sterling.mp3` | 110 | 13.3 | 7.3 | – | 3.62 | 4.67 | 0.22 | 0.60 | 0.0 | -17.3 | 20.0 | -1.9 | 0 | -86 | 63 | 0/1 | -0.29 |
| Grady | casting_v3 | `marketing/audition/casting_v3/player_m_3_Grady.mp3` | 199 | 12.3 | 5.2 | – | 3.65 | 4.63 | 0.21 | 0.54 | 0.0 | -16.6 | 20.0 | -2.0 | 0 | -84 | 62 | 0/1 | -0.29 |
| Simon | casting_v4 | `marketing/audition/casting_v4/player_m_1_Simon.mp3` | 168 | 10.0 | 5.5 | – | 2.99 | 4.20 | 0.29 | 0.72 | 18.0 | -16.4 | 0.9 | -1.9 | 0 | -67 | 43 | 0/1 | -0.30 |
| Edward | casting_v4 | `marketing/audition/casting_v4/player_m_2_Edward.mp3` | 152 | 13.5 | 2.5 | – | 3.79 | 4.46 | 0.15 | 0.36 | 0.0 | -17.9 | 20.0 | -1.9 | 0 | -67 | 43 | 0/1 | -0.29 |
| Theodore | casting_v4 | `marketing/audition/casting_v4/player_m_3_Theodore.mp3` | 130 | 15.1 | 7.9 | – | 3.82 | 4.46 | 0.15 | 0.38 | 0.0 | -18.0 | 20.1 | -1.9 | 0 | -69 | 47 | 0/1 | -0.27 |
| grandson 1 Liam | final_cast_gen3 | `marketing/audition/final_cast/03_grandson__1_Liam.mp3` | 121 | 11.4 | 3.1 | – | 3.94 | 4.42 | 0.11 | 0.34 | 0.0 | -18.7 | 2.2 | -2.0 | 0 | -68 | 48 | 0/1 | -0.22 |
| grandson 2 Sebastian | final_cast_gen3 | `marketing/audition/final_cast/03_grandson__2_Sebastian.mp3` | 105 | 15.4 | 7.0 | – | 2.97 | 3.36 | 0.12 | 0.48 | 0.0 | -19.4 | 3.3 | -1.8 | 0 | -67 | 39 | 0/1 | -0.26 |
| grandson 3 Oliver | final_cast_gen3 | `marketing/audition/final_cast/03_grandson__3_Oliver.mp3` | 124 | 13.4 | 4.5 | – | 3.93 | 4.60 | 0.15 | 0.52 | 0.0 | -17.9 | 1.9 | -2.1 | 0 | -69 | 51 | 0/1 | -0.20 |
| grandson 4 James | final_cast_gen3 | `marketing/audition/final_cast/03_grandson__4_James.mp3` | 186 | 16.5 | 5.6 | – | 3.39 | 3.81 | 0.11 | 0.30 | 0.0 | -18.1 | 2.1 | -1.7 | 0 | -66 | 44 | 0/1 | -0.24 |
| grandson 1 Yichen low1 | final_cast2_gen3 | `marketing/audition/final_cast2/03_grandson__1_Yichen_low1.mp3` | 116 | 5.8 | 1.9 | – | 3.27 | 3.94 | 0.17 | 0.38 | 0.0 | -18.2 | 3.8 | -1.9 | 0 | -61 | 41 | 0/1 | -0.27 |
| grandson 2 Seojun | final_cast2_gen3 | `marketing/audition/final_cast2/03_grandson__2_Seojun.mp3` | 107 | 13.5 | 4.5 | – | 3.63 | 4.40 | 0.18 | 0.48 | 0.0 | -18.0 | 1.3 | -1.9 | 0 | -73 | 53 | 0/1 | -0.28 |
| grandson 3 Caspian | final_cast2_gen3 | `marketing/audition/final_cast2/03_grandson__3_Caspian.mp3` | 95 | 7.1 | 3.1 | – | 3.02 | 4.30 | 0.30 | 1.00 | 9.3 | -17.8 | 4.0 | -3.2 | 0 | -86 | 67 | 0/1 | -0.34 |
| grandson 4 Liam low3 | final_cast2_gen3 | `marketing/audition/final_cast2/03_grandson__4_Liam_low3.mp3` | 111 | 10.4 | 3.7 | – | 3.96 | 4.56 | 0.13 | 0.40 | 0.0 | -17.9 | 2.2 | -2.0 | 0 | -65 | 45 | 0/1 | -0.23 |
| grandson 1 Holden | final_cast3_gen3 | `marketing/audition/final_cast3/03_grandson__1_Holden.mp3` | 108 | 17.7 | 6.2 | – | 3.37 | 4.30 | 0.22 | 0.70 | 10.9 | -17.8 | 2.6 | -2.0 | 0 | -84 | 65 | 0/1 | -0.28 |
| grandson 2 Orion | final_cast3_gen3 | `marketing/audition/final_cast3/03_grandson__2_Orion.mp3` | 116 | 11.4 | 4.9 | – | 3.23 | 4.57 | 0.29 | 0.62 | 0.0 | -18.0 | 3.2 | -2.0 | 0 | -83 | 63 | 0/1 | -0.33 |
| grandson 3 Desmond | final_cast3_gen3 | `marketing/audition/final_cast3/03_grandson__3_Desmond.mp3` | 126 | 11.9 | 6.1 | – | 3.52 | 4.30 | 0.18 | 0.54 | 0.0 | -17.9 | 2.9 | -1.9 | 0 | -78 | 59 | 0/1 | -0.27 |
| grandson 4 Jasper | final_cast3_gen3 | `marketing/audition/final_cast3/03_grandson__4_Jasper.mp3` | 127 | 15.3 | 7.9 | – | 3.52 | 4.51 | 0.22 | 0.68 | 0.0 | -17.6 | 5.9 | -2.0 | 0 | -81 | 59 | 0/1 | -0.26 |
| grandson 1 Carter low3 | final_cast4_gen3 | `marketing/audition/final_cast4/grandson__1_Carter_low3.mp3` | 116 | 19.8 | 9.5 | – | 3.03 | 3.46 | 0.12 | 0.30 | 0.0 | -18.1 | 1.4 | -1.9 | 0 | -72 | 54 | 0/1 | -0.25 |
| grandson 2 Blake low3 | final_cast4_gen3 | `marketing/audition/final_cast4/grandson__2_Blake_low3.mp3` | 72 | 11.2 | 4.7 | – | 2.98 | 3.61 | 0.17 | 0.58 | 0.0 | -18.4 | 3.9 | -2.0 | 0 | -76 | 58 | 0/1 | -0.27 |
| grandson 3 Ethan low3 | final_cast4_gen3 | `marketing/audition/final_cast4/grandson__3_Ethan_low3.mp3` | 98 | 13.6 | 3.6 | – | 3.26 | 3.87 | 0.16 | 0.50 | 0.0 | -18.1 | 1.9 | -1.9 | 0 | -70 | 50 | 0/1 | -0.26 |
| grandson 4 Grant low3 | final_cast4_gen3 | `marketing/audition/final_cast4/grandson__4_Grant_low3.mp3` | 117 | 11.7 | 3.9 | – | 3.22 | 3.66 | 0.12 | 0.24 | 0.0 | -18.4 | 1.4 | -2.0 | 0 | -66 | 47 | 0/1 | -0.24 |
| grandson 1 Carter | final_cast5_gen3 | `marketing/audition/final_cast5/1_grandson__1_Carter.mp3` | 116 | 19.8 | 9.5 | – | 3.03 | 3.46 | 0.12 | 0.30 | 0.0 | -18.1 | 1.4 | -1.9 | 0 | -72 | 54 | 0/1 | -0.25 |
| grandson 2 Blake | final_cast5_gen3 | `marketing/audition/final_cast5/1_grandson__2_Blake.mp3` | 72 | 11.2 | 4.7 | – | 2.98 | 3.61 | 0.17 | 0.58 | 0.0 | -18.4 | 3.9 | -2.0 | 0 | -76 | 58 | 0/1 | -0.27 |
| grandson 3 Ethan | final_cast5_gen3 | `marketing/audition/final_cast5/1_grandson__3_Ethan.mp3` | 98 | 13.6 | 3.6 | – | 3.26 | 3.87 | 0.16 | 0.50 | 0.0 | -18.1 | 1.9 | -1.9 | 0 | -70 | 50 | 0/1 | -0.26 |
| grandson 4 Grant | final_cast5_gen3 | `marketing/audition/final_cast5/1_grandson__4_Grant.mp3` | 117 | 11.7 | 3.9 | – | 3.22 | 3.66 | 0.12 | 0.24 | 0.0 | -18.4 | 1.4 | -2.0 | 0 | -66 | 47 | 0/1 | -0.24 |

### Father

| Candidate | Round | File(s) | f0 median Hz | Pitch range st | Pitch spread st | Between takes st | Syll/s | Artic. syll/s | Pause share | Longest pause s | Pauses ≥0.7 s per min | LUFS | LRA LU | True peak dBTP | Clipped | Noise floor dBFS | SNR dB | Cut endings | ASR log-prob |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Designed D (m), Taren's 4 recorded lines | in_game_PT03 | `art/vo_designed/` (4 files, `gen1_*_m`) | 133 | 8.6 | 2.7 | 6.6 | 4.21 | 4.42 | 0.09 | 0.62 | 0.0 | -15.9 | 0.3 | -0.4 | 0 | -87 | 66 | 0/4 | -0.32 |
