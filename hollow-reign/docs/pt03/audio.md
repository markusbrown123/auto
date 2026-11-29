# Phone Test 03: audio pass

Launch, title, the new-journey opening (Generation I, the years, the arrival), the Awakening, the Fallen Courtyard,
the Ashen Sentinel, the sanctuary.

**Nobody has listened to anything in this pass.** The agent that did it cannot hear. Everything below is measured:
the files, Godot's own playback captured with its movie writer, and the game's dev audio log set against its own
animation. Nothing here says that a sound, a loop or a cue sounds good. Subjective approval is the owner's.

Measurements and logs: `marketing/pt03/audio/`. Tools (new or extended in this pass):

| Tool | What it does |
|---|---|
| `tools/sfx_sync.py` | Trims each impact take's quiet lead-in so the strike is heard on its first frame. `tools/sfx_install.py` now runs it after installing the owner's picks, so a reinstall keeps the fix. Running it twice changes nothing. The original takes are untouched in `art/sfx_pack_cuts/`. |
| `tools/sfx_loops.py` | Measures an ambience loop's seam and re-cuts ambience loops from the pack loops. |
| `tools/sfx_music.py` | Places the PT03 soundtrack: loop points, crossfades, levels, encoding. |
| `tools/sfx_loopcap.py`, `tools/sfx_loopprobe.gd` | The probe plays one loop alone for Godot's movie writer; the script measures the seam in that capture of what Godot played. |
| `tools/sfx_sync_report.py` | Sound against motion, from `--audiolog --audiolog_motion`. |
| `tools/sfx_mix_report.py` | Dialogue against the bed, from `--audiolog --audiolog_levels`. |
| `src/core/sfx.gd` dev flags | Off unless asked for. `--audiolog_motion` writes one `mot` line per rig per frame, after every node has posed (ankle heights over the ground, blade-tip speed, chest height, tip distance to the nearest other chest). `--audiolog_levels` puts a capture effect on each bus and writes the RMS each bus put out every 100 ms (`lvl` lines, with whether a voice line was playing). |

Runs (the full audio logs, gzipped, and their summaries are in `marketing/pt03/audio/`):
1. **New game, start to the third road stop.** `--screen=newgame --auto --bot`, headless at a fixed 60 fps, 1500 s of
   game time: title, Generation I (prologue), years, arrival, Awakening, the Courtyard walk and three road fights. The
   journey bot stopped at about 640 s on the road (it waited at a stop), so this run did not reach the Sentinel.
   It ran about six times faster than real time, so its retrigger gaps, voice-line lengths and one-shot music
   timing are not phone-like. It is counted for requests, sync in frames, and armour and step counts.
2. **Road to the Sentinel and back, in real time.** `--screen=slice --road=5`, headless at 60 fps, real time: the
   last stops, the Sentinel, its death and memory, the aftermath, the sanctuary. It met the Sentinel at 109 s, the fight ran 128.8 to 176.2 s, then its death and
   memory lines, the aftermath at 205.1 s and the sanctuary at 216.1 s, where the bot's `--road` run ends. Changes
   made after this run and not in it: the sanctuary's cue waiting for the aftermath, the `plate` gate, the duck's
   ramp fix and louder-cue depth, the perfect parry played as one file (sections 1, 5, 6).
3. **Generation I in real time** (`--screen=prologue --auto`, levels only, 220 s): 3a with the louder-cue duck, which
   found the duck bug in section 5; 3b after that fix.

## What changed (summary)

| Area | Change | Files |
|---|---|---|
| Shuffling noise | The last synthesised movement noises in a fight (`dodge.wav`, a swept noise burst on every sidestep; `roll.wav`, a synthesised "cloth and plate rush" on every roll) no longer play: a sidestep plays the owner's pack armour-movement takes (`armor_1..3`), a roll the owner's pack rustles. Scripted plate movement (`Sfx.play("armor")`) now plays one at a time, never two inside a second (family `plate`), and the walk's armour settle stays quiet for 2.5 s after one. | `src/core/sfx.gd` |
| Impact sync | 19 pack takes had 15 to 83 ms of quiet lead-in before the strike; trimmed so every impact strikes 10 ms into its file (6 ms of the lead kept, faded in). | `tools/sfx_sync.py`, `assets/audio/sfx/*` |
| Perfect parry | The owner's own pick for the perfect parry (`parry_perfect.wav`) was never played: `Sfx.play` turned the name into an ordinary parry. It now plays as itself (one file, pitch jitter +/-2 %). | `src/core/sfx.gd` |
| Swing sync | The player's whoosh started on the swipe, in the gather, about 5 frames before the blade comes forward; it now starts with the cut (0.32 x the swing time later, from the measured strike timing). | `src/combat/duel.gd` (Sfx line), `Sfx.play_after` |
| Body fall | `body_fall` was on a fixed 0.6 s timer; the bodies were measured to land 1.6 to 1.7 s after it. It now waits for the landing itself (`Sfx.when_landed`: the chest has dropped 0.25 m and its fall has slowed to a third of its fastest). | `src/combat/duel.gd` (Sfx line), `src/core/sfx.gd` |
| Fire loop | Re-cut from the pack loop with a 1.0 s equal-power crossfade (was 40 ms). Chamber re-cut the same way (2.0 s equal power). Wind left as it was (measured clean). | `tools/sfx_loops.py`, `assets/audio/amb/fire.ogg`, `chamber.ogg` |
| Soundtrack | The six owner-approved PT03 cues placed: looped where they loop, levelled, encoded; `awakening` under the Awakening (once), `aftermath` after the Sentinel's memory silence, carried into the walk back. | `tools/sfx_music.py`, `assets/audio/music/*`, `src/core/sfx.gd`, Sfx lines in `awakening.gd`, `duel.gd`, `prologue.gd`, `opening.gd` |
| Dialogue ducking | A scene started while another was playing was heard with no duck at all (two ramps on the same bus, the longer one back up won); fixed, one ramp per bus. The music's duck now also follows the cue's loudness (9 dB under a -18 LUFS cue, up to 14 dB under louder ones). | `src/core/story.gd`, `Sfx.music_duck_db` |
| Music use | Boss cue waits for the fight (silence under the meeting); ordinary road fights keep the walk's cue instead of the synthesised `combat_a`; one-shot cues are never cut off by the walk's cue; the journey's opening takes the theme from its first bar; the walk's low-pass opened from 5.2 to 11 kHz. | `src/core/sfx.gd`, Sfx lines in `duel.gd`, `prologue.gd` |

## 1. The original shuffling noise

The owner's word for the opening's footsteps (`marketing/audio_pass/opening_audio_forensics.md`). Every source the code
has, checked:

| Source | State before this pass | Now |
|---|---|---|
| Synthesised footsteps (`gen_audio_combat.py` steps: heel, toe, scuff and surface texture) | `step_stone`, `step_grass`, `step_metal` replaced by the owner's pack picks. `step_snow`, `step_water` still synthesised. Legacy `footstep_1..4.wav` (synthesised, with a scuff) on disk. | The PT03 route uses only stone, grass and metal: `CourtRoute.surface_at` returns the floor's own surface (stone, metal) or grass; duels and the chamber are stone. The snow and water pools are reached only on `Highland` ground (`Highland.surface_at`: a stream, snow weather), which the PT03 run did not walk. `footstep_N.wav` is played by nothing (`play("footstep")` goes to the pooled steps). |
| `FighterRig._footfall` armour layer | `Sfx.armour`, the `jingle` pool (now the owner's pack armour-movement takes), only on the first step of a walk after 1 s of standing, at most every 6 s per figure, never in a duel, 20 dB under the step; family `armour` one voice, 2.5 s. | Unchanged. Measured: 14 in 650 s of run 1 (one every 46 s), at -24.7 to -28.4 dB. |
| Scripted `Sfx.play("armor")` (explore, road sentries, awakening, prologue) | The pack takes, outside any gate; the prologue asked for two at once (149.65 s in run 1, both at -5 dB). | Family `plate`: one at a time, never two inside 1 s (`armour_gated` in the audio log when swallowed); the walk's settle (`Sfx.armour`) waits 2.5 s after one. (A first version put them in the settle's own `armour` family; in the real-time run a walk settle 1.1 s earlier then swallowed both of the knight's scripted plate sounds as the Sentinel was met, so the scripted ones were given priority.) |
| Sidestep `dodge` | `dodge.wav`, synthesised (`gen_audio.py sfx_dodge`: band-swept noise, a low noise bed), on every sidestep, -3 dB. | The owner's pack `armor_1..3` (pool `armor_mv`, family `foley`), about 3.7 dB quieter (RMS -19.8 against -16.1). `dodge.wav` is played by nothing. |
| Roll | `roll.wav`, synthesised (`gen_audio_extra.py roll`), every roll, -2 dB (pool `roll` had no files). | The owner's pack `rustle_1..3`, about 3.6 dB quieter. `roll.wav` is played by nothing. |
| `assets/audio/sfx_synth_backup/` | `clash_1..3` (the synthesised clashes `sfx_buy.py` kept before overwriting). | Nothing loads that folder (it has a `.gdignore`; no reference in `src/`). |
| Synthesised layers still under pack sounds | `thump` (under clashes and hits), `crack`, `rattle` (the owner chose to keep the recoil rattle), `swell` (under a parry). Also `shield_scrape`, `stagger`, `shield_heavy`, `finisher`, `victory`, `death`, `bell`, creature voices. | Unchanged: impacts and stingers, not movement. Listed so nothing is hidden: these are still synthesised and unheard. |

The audio log of run 1 (every sound start from launch to the third road stop, 650 s with sound): step sounds are only
`step_stone` (387), `step_grass` (91), `step_metal` (26), all pack takes; no `footstep_N`, `step_snow`, `step_water`,
`dodge` or `roll` started. Step requests came only from `FighterRig._footfall` (the feet passes). By `audiolog_report.py`: in the first road
stretch (138 s) 218 requests, 5 from a figure moving under 0.05 m/s and 1 from a figure not visible; in the prologue
210, 12 from a still figure, none hidden (stance squaring as a figure stops; those are single steps, not a stream).
Run 2 (real time, the last stops and the Sentinel): 133 step sounds, all `step_stone` (pack). The bots never
sidestepped or rolled in either run, so the dodge and roll remap is checked by a direct probe instead: the real `Sfx` autoload asked for `dodge`, `roll`,
`parry_perfect`, `armor`, `armor`, `body_fall` 0.2 s apart started `armor_2` (pool), `rustle_2` (pool),
`parry_perfect.wav`, `armor_3`, nothing for the second `armor` (`armour_gated`: inside the 1 s plate gap) and
`body_fall_2`; no `dodge.wav` or `roll.wav`.

## 2. Sync with movement and combat

Method: `--audiolog_motion` logs, every frame after everything has posed, each figure's ankles over the ground, its
blade-tip speed, its mode and its tip distance to the other figure's chest; `tools/sfx_sync_report.py` sets every
sound start (plus where its file actually becomes loud: the first millisecond within 12 dB of its loudest) against
that motion. Frames are 16.7 ms (the runs are at a fixed or capped 60 fps). Positive means the sound is late.

**File onsets** (`marketing/pt03/audio/impact_onsets.txt`). The pack cuts start 3 ms before the take's first sound,
behind the game's 4 ms preroll. For clashes, blocks, shield hits, `hit_armor_1/2` and stone and metal steps that is
the strike itself (4 to 6 ms in). Nineteen takes instead had a quieter lead-in before the strike (a blade's approach, room
noise; 12.6 to 28.8 dB under the strike), so the strike came late:

| Takes | Strike before | After |
|---|---|---|
| parry 1-3 | 40 to 55 ms | 10 ms |
| parry_perfect | 83 ms | 10 ms |
| guard_break 1-3 | 47 to 52 ms | 10 ms |
| hit_armor 3, 4 | 52, 63 ms | 10 ms |
| hit_flesh 1-4 | 37 to 50 ms | 10 ms |
| body_fall 1, 2 | 28, 38 ms | 10 ms |
| step_grass 1, 2, 3, 5 | 15 to 38 ms | 10 ms |

**Footsteps** (run 1, 500 steps). A step is played on the frame the feet pass sets the foot down (`_feet_walk`: the
clip pose brings the ankle within 3.5 cm of its standing height after it had been up; `_feet_step`: a duel step's
tween ends). Against the frame the ankle's fall is stopped (its strongest deceleration): walking, 436 steps, median
-12 ms (heard 12 ms before that frame, under one frame), 10th to 90th percentile -30 to +70 ms, 72 % within one frame,
82 % within two; duel stance steps, 64 steps, median +19 ms. Both bodies use the same feet passes. No change was
needed; the grass takes' lead-in was trimmed (above).

**Swings.** Player cut (0.26 s sword): the swipe's whoosh was called on the swipe; the figure's cut (rig STRIKE)
began 5 frames later (all 54 cuts: 5), its tip was fastest at frame 7 (6 to 9), the sim's contact at frame 10. The
whoosh (`whoosh_med`, loud from 25 to 52 ms in) was therefore heard on the gather and over before the blade came
forward. It now starts 0.32 x the swing time after the swipe (83 ms for the 0.26 s sword), so it begins as the cut
begins and is loudest near the fastest frame. Foe cuts: the whoosh is scheduled by the duel 0.6 x the swing before the
strike; measured, it starts on the first frame of the foe's cut (12 of 12 within a frame) and the blade is fastest 6
frames later: left as it was. Over all swings in run 1 (before the player change), heard against the cut's start:
median -54 ms; against the fastest frame: median -76 ms. Run 2, with the change: heard against the cut's start, median +29 ms (10th to 90th
percentile -9 to +41 ms); against the fastest frame, median -15 ms (76 swings, player and Sentinel).

**Impacts.** They are started by the rules' own contact (`DuelSim` hit events), and the rigs' authored cuts are
time-warped so their contact pose falls on that instant (`FighterRig._au_build`), so the call is on the contact frame
by construction. Measured against the frame where the cutting blade's tip came nearest the other chest (a proxy for
contact; for blocks and parries the blade meets the guard first): 241 impacts, median +42 ms after the files were
trimmed (+78 ms with the lead's install, same calls), 10th percentile +19 ms. Player cuts only: the impact is heard
one frame after the nearest approach in the median (+0 frames against the frame the blade is stopped). Run 2: 214 impacts, median +36 ms, 10th percentile +8 ms.

**Draw and sheath.** `draw` plays once in PT03, as the knight lifts the sword out of the holder (`Awakening._take_sword`,
the same frame the lift tween starts; the lift is eased out, so fastest at its start; the take is loud from 37 to 50 ms
in). `sheath` is not played anywhere in the game (no call), so there is nothing to sync.

**Body fall.** Run 1, four finishers: `body_fall` 59 frames after the finisher (the 0.6 s timer, slowed by the
finisher's slow motion), the body met the ground 159 to 164 frames after it: the fall was heard 1.6 to 1.7 s early. Now
`Sfx.when_landed` follows the dead figure's chest and plays on the frame it meets the ground. Run 2, the Sentinel's fall: heard 8 ms after the frame its body met the ground.

## 3. Breathing and armour

Settings (`Sfx.FAMILIES`): `armour` one voice, 2.5 s between starts; `breath` one voice, 14 s. `FighterRig._footfall`
asks for the armour settle only when a walk sets off after a second of standing, at most every 6 s per figure, never in
a duel, at the step level minus 20 dB plus 4 dB per unit of bulk over 1 (measured -24.7 to -28.4 dB). The knight's own
breathing (`Sfx.breath`) plays nothing: no breath recordings exist. The only breaths heard are creatures':
the Sentinel's `guardian_breath` (a 2.15 s exhale) on its slams, through the 14 s gate. Run 2 (108 s of the Sentinel's duel): two exhales (146.2 s and 172.4 s, 26 s apart, -8 dB), none swallowed
by the gate; besides them 17 pain cries (-5 dB) and 6 efforts (-2 to -8 dB), which are voice, not breath, and not
gated. The walk's armour settle: 3 in the 109 s walk (-24.7 to -27.9 dB); in run 1, 14 in 650 s. Scripted plate:
9 in run 1 (-4 to -12 dB).

Changed: scripted plate movement is gated (family `plate`, section 1) and holds the walk's settle off for 2.5 s; the
sidestep plays pack armour movement about 3.7 dB under the synthesised dodge it replaces.

## 4. Ambience loops

How Godot loops them: `Sfx._stream` sets `loop` on the `AudioStreamOggVorbis` with loop offset 0, so the last
decoded sample is followed by the first. Measured two ways: the file decoded and joined end to start
(`tools/sfx_loops.py measure`), and Godot's own output captured with its movie writer (one player, the loop alone,
48 kHz mix) and lined up against the file (`tools/sfx_loopcap.py`). Seam measures, each against the same measure
everywhere else in the file: the sample step at the join; the high band (over 4 kHz) in 3 ms windows over the join
(a click is a burst there); the level of the 250 ms after the join against the 250 ms before; the colour (third-octave
band levels) of those two 250 ms. Files: `marketing/pt03/audio/ambience_seams.txt`, `godot_loop_captures.txt`.

| Loop | Length | Seam high band (file's own 99.9th pct) | Seam level jump (95th pct of 250 ms steps) | Colour jump (95th pct) |
|---|---|---|---|---|
| fire, as installed (40 ms crossfade) | 8.12 s | +4.6 dB (+16.2) | **+2.18 dB (1.76)** | **4.34 dB (4.08)** |
| fire, as Godot played it | | +3.5 / +3.8 dB (+16.1) | **+2.19 dB** both passes | |
| fire, re-cut (1.0 s equal power) | 7.16 s | -0.8 dB (+15.4) | -1.16 dB (1.64) | 2.94 dB (3.87) |
| fire re-cut, as Godot played it | | -0.5 / -1.2 dB (+15.3) | -1.16 dB | |
| chamber, as installed | 20.64 s | **+8.6 dB (= its 99.9th pct)** | -0.48 dB (4.70) | 3.33 dB (10.09) |
| chamber, re-cut (2.0 s equal power) | 20.64 s | -3.1 dB (+8.3) | -0.69 dB (4.70) | 2.43 dB (5.95) |
| chamber re-cut, as Godot played it | | +2.4 / +1.5 dB (+25.8) | -0.69 dB | |
| wind (the pack loop as delivered) | 16.80 s | +2.5 dB (+4.9) | -0.92 dB (4.15) | 2.05 dB (4.84) |
| wind, as Godot played it | | +1.8 / +2.0 dB (+16.7) | -0.92 dB | |

What the numbers say: no ambience showed a click-like burst at its seam (the high band at the seam stayed within the
file's own crackle and rustle). The fire's seam was a level and colour step bigger than 95 % of the fire's own
250 ms-to-250 ms changes, once every 8.1 s, in the file and in Godot's output alike; after the re-cut it is inside the
fire's own variation. The chamber's seam had the file's loudest 3 ms of high band (at -63 dBFS, very quiet: probably
the Vorbis encoder's edge); after the re-cut it does not. The captures follow the file across each seam as closely as
one second earlier (no gap, no skip in Godot's looping). A doubled-length fire loop was considered and not made: the
pack loop is 8.2 s of fire, so a second pass could only repeat it, and a rotated repeat puts the same 4 s back to back.
Loudness kept: fire -20.8 LUFS (was -20.6), chamber -18.5 (was -18.5).

## 5. Dialogue over the bed

Mix path (`Sfx.BUS_TRIM`, `Game.settings` defaults, `Story._duck`): voice lines at -18.4 LUFS median (336 takes,
-21.3 to -16.6; `marketing/pt03/audio/vo_lufs.tsv`) on the Dialogue bus at 0 dB. Music: file, player -5 dB, bus -3 dB,
music setting 0.8 (-1.9 dB): file minus 9.9 dB. Ambience: file, player -8 dB, bus -7 dB: file minus 15 dB. During a
scene `Story` ducks Music and Ambience by 9 dB (0.18 s down, 0.6 s back). With the PT03 cues at -16 to -18 LUFS and the
beds at -18.5 to -20.8 LUFS, integrated levels give the words 17 to 18 dB over music plus ambience while ducked
(8.7 to 9.5 dB with no duck).

Measured (`--audiolog_levels`: each bus's RMS every 100 ms, after its fader; unweighted RMS, so bass-heavy music
counts for more than it would in LUFS): run 1, while a line was being spoken and the voice within 10 dB of its median,
216 windows: dialogue over the bed median 18.8 dB, 10th percentile 8.8 dB, 29 windows under 10 dB (most in the
prologue, under the title theme's loud passages). Run 1 ran six times faster than real time (its windows hold little
audio each); the real-time run: run 2, 554 windows while the words sounded (Witness's discovery lines
over the walk's cue, the Sentinel's meeting, death and memory lines in silence and wind, the sanctuary's greeting):
margin median **21.3 dB**, 10th percentile 11.2 dB, 35 windows (6 %) under 10 dB, all at word edges (the dialogue 5 to
10 dB under its own median), most under swells of the walk's cue. By place: walk 20.0 dB median (p10 10.7), duel 23.1
(p10 13.3), sanctuary 24.4 (p10 14.0). Run 1's prologue was the weak place: margin median 17.8 dB, p10 3.5 dB, 18 of
59 windows under 10 dB, the narration over the title theme and Generation I's lines over the synthesised `final` and
`combat_a`, which are 2 to 4 dB louder than the new cues (-14 LUFS).

Run 3a, Generation I in real time with the louder-cue duck: no better (while the words sounded: median 16.3 dB, p10
4.7 dB, 155 of 589 windows under 10 dB). Line by line, `gen1_open_01..03`, `gen1_guard_01` and `gen1_records_01..02`
had the music at -28 to -26 dBFS under them, the same as just before each line: **not ducked at all**. Each of those
scenes starts while the scene before it is still playing; `Story.play` then calls `stop()`, whose 0.6 s ramp back up
ran beside the new scene's 0.18 s ramp down on the same bus, and the longer ramp won. Fixed in `Story._duck` (one ramp
per bus: a new one ends the old). Run 3b, after the fix, same run: while the words sounded, margin median **20.4 dB**,
10th percentile 11.4 dB, 40 of 588 windows (6.8 %) under 10 dB (from 26 %).

Changed: the ramp fix above, and the music's duck now follows the cue's loudness (`Sfx.music_duck_db`, used by `Story._duck`): 9 dB under a
-18 LUFS cue, 1 dB more for each dB the cue is louder, at most 14 dB (theme and boss 11, the old synthesised cues 13);
the ambience stays at 9. Not changed: ducking for the whole scene (not line by line), the ramps, the dialogue level.

## 6. Music

### Placement and loops (`tools/sfx_music.py`, `marketing/pt03/audio/music_build.txt`)

The six owner-approved cues (art/music_pt03, ElevenLabs Music v2.5 via Higgsfield, `tools/music_pt03.py`) replace
`theme`, `explore_courtyard`, `boss_ashen_sentinel`, `hub`, and add `awakening` and `aftermath`, all under their old
names in `assets/audio/music/`. The old files' own seams, for the record: every one of the four old generated cues
began with 35 to 40 ms of near-silence (the loudness pass faded the head in), so each pass of their loops had a 35 to
40 ms hole, and the old `explore_courtyard` seam was a sample step twice the file's 99.9th percentile with a +16.6 dB
high-band burst (`music_seams_old_files.txt`). All replaced.

How a cue is made to loop: the intro is heard once; the body from loop point A repeats; the end B is the point whose
following music best matches what follows A (chroma, onset correlation and loudness over 1 s before to 3 s after, at
every pair of 11.6 ms frames), aligned to the sample by waveform cross-correlation, and the file's last XF seconds are
crossfaded (equal power) into the music just before A. `Sfx.MUSIC_LOOP_FROM` holds A for each (Godot's loop offset).

| Cue | Delivered | Placed | Loop | Seam (file) | Seam as Godot played it |
|---|---|---|---|---|---|
| theme | 110.0 s, -13.9 LUFS | 108.7 s, -16.0 LUFS, -2.8 dBTP | whole piece: its quiet cello ending goes back to its quiet start (head and tail silence cut) | quiet to quiet: last 250 ms at about -55 dBFS, the start 15.5 dB louder; no step, no high band | level +15.5 dB (the piece beginning again), high band -4.8 dB; 33.4 dB SNR (32.2 one second earlier) |
| explore_courtyard | 120.0 s, -14.6 | 102.3 s, -17.9, -4.0 dBTP | intro 0-24.4 s once, body 24.4-102.3 s (77.8 s), 1.0 s crossfade | step 0.0052 (median step 0.0038), high band -15.6 dB, level -2.2 dB (p95 4.1); chroma 0.935, rhythm corr 0.90 | high band -5.5 dB, level -2.2 dB; follows the file across the seam at 23.6 dB SNR (28.9 one second earlier) |
| boss_ashen_sentinel | 120.0 s, -13.0 | 113.7 s, -16.1, -3.4 dBTP | intro 0-49.9 s once, body 49.9-113.7 s (63.8 s, includes the full-power last section), 0.35 s crossfade | step 0.0053 (median 0.0050), high band -7.2 dB, level -1.7 dB (p95 3.4); chroma 0.878, rhythm corr 0.74; beat regularity across the seam 0.70 against 0.43 in the body | high band -9.8 dB, level -1.7 dB; 22.1 dB SNR (18.8 one second earlier) |
| hub | 90.0 s, -17.1 | 74.3 s, -17.9, -2.6 dBTP | intro 0-27.6 s once, body 27.6-74.3 s (46.7 s), 1.5 s crossfade | step 0.0107 (median 0.0027), high band -0.7 dB, level +0.1 dB (p95 4.9); chroma 0.900 | high band -4.9 dB, level +0.1 dB; 25.6 dB SNR (24.3 one second earlier) |
| awakening | 80.0 s, -16.6 | 78.7 s, -18.0, -2.1 dBTP | once, never looped (it ends, into the chamber's ambience) | | |
| aftermath | 60.0 s, -18.4 | 57.1 s, -18.0, -4.0 dBTP | once, never looped | | |

A first search scored rhythm by raw onset products; on the boss it chose a pair whose beats were half a beat apart
(onset correlation after the two points -0.2 at every lag). The rhythm term is now a windowed Pearson correlation and
the boss seam above is the second search's. The boss is about 95 bpm (folded onset envelope; the prompt asked 95).
The seams are measured, not heard; a musical join can measure clean and still sound like an edit.

Levels: set-piece cues (title theme, boss) at -16 LUFS integrated, the cues under frequent dialogue (awakening, walk,
sanctuary, elegy) at -18, by plain gain (no compression), true peak under -1.5 dBTP. All are 2 to 4 dB under the
delivered files and under the old cues (-13.3 to -15.8 LUFS).

### How the cues are used (Sfx, and Sfx lines only elsewhere)

| Moment | Cue | Behaviour |
|---|---|---|
| Title, character select | theme | loops whole (as before) |
| New journey, Generation I's road (`Prologue._beat_road`) | theme | **from its first bar** (`music_for(..., restart)`): the title's pass fades out (2 s), then the theme starts again. (The same is set for the dev-only `Opening` film.) |
| Generation I's throne and fights | `final`, `combat_a` | unchanged: synthesised placeholders (no `boss_forgotten_monarch` cue exists) |
| Years, arrival | theme | unchanged (starts from silence, so from the top) |
| Awakening | **awakening** | from the scene's first dark frame, once; it ends into the chamber's ambience. The old switch to `hub` at "Then it worked" now asks for `awakening` (a no-op while it plays or after it ends; `hub` only if the file were missing). |
| The walk (continuous Courtyard) | explore_courtyard | at the hand-off from the chamber; if the awakening cue is still sounding the walk's cue waits for it to end (`Sfx.ONE_SHOT`) |
| Ordinary road fights | explore_courtyard (kept) | the walk's cue plays on, filter opened (`set_intensity("combat")`), instead of cutting to the synthesised `combat_a`; after the fight it carries on (`Sfx.fight_over`). Where no region cue plays, the foe's track plays as before. |
| The Sentinel's meeting | silence (wind, the bell, the words) | `Sfx.fight_music`: the walk's cue fades to silence over 2 s as the duel is set up |
| The Sentinel's fight | boss_ashen_sentinel | comes in (0.4 s) on the fight's first frame; its intro once, then the 63.8 s body loops |
| The fall, death and memory lines | silence | `fight_over`: 2.5 s fade, the bell, the victory sting, the lines, 2.6 s of silence after the memory record |
| After the memory silence | **aftermath** | once (`Sfx.after_boss`, `duel.gd _finish`), under the companions' remarks and on into the walk back; the walk's cue waits for it to end |
| Sanctuary | hub | intro once, then the 46.7 s body loops; fire ambience |
| Walk low-pass | | `explore` intensity 11 kHz (was 5.2 kHz) |

What the logs show (music starts, game clock). Run 2: the walk's cue from the first frame at stop 6; the walk's
music faded out at 108.8 s as the Sentinel's duel was set up; the meeting (the Witness's two remarks, the Sentinel's
three lines) in wind only; `boss_ashen_sentinel` at 128.8 s, the fight's first frame; silence from the finisher at
176.2 s; `aftermath` at 205.1 s, after the memory record and its silence, under the Witness's remark; then the
sanctuary's `hub` at 216.1 s cut the aftermath after 11 s (the victory screen had been tapped through by the bot). That
is why the sanctuary's cue now waits for a one-shot cue too: there is no walk back after the Sentinel in this build
(victory screen, then the sanctuary), so the elegy now carries over the victory screen into the sanctuary and the hub
begins when it ends. Run 1: `awakening` from the chamber's first dark frame (241.8 s); with the bot taking the sword
at once, the sword is drawn 29.8 s into the cue, and the cue's loudest stretch (its "warm swell", 50-57 s in) falls on
the Witness's discovery lines (ducked under them). A player who waits before taking the sword moves that: the cue is
not synchronised to the take, which waits on the player. (In run 1 the walk's cue started late, at 733.9 s, because
that run went six times faster than real time while the awakening cue played at real speed; on a phone the cue ends
78.7 s in and the walk's cue starts at the hand-off.)

### Cue sheet for Phone Test 03 (for pricing; nothing generated or bought)

Shared motif in every cue: the PT03 theme in D minor, D, F, A rising to C, settling back to A (`tools/music_pt03.py`).
Durations are game time from the runs (run 1 with the bots answering at once; a player is slower).

| # | Scene | Time in PT03 | Cue now | Length now | Mood | Status / what is missing |
|---|---|---|---|---|---|---|
| 1 | Launch, title, character select | 10-60 s | theme | 108.7 s, loops whole | grand, ancient, sorrowful | done (PT03 cue) |
| 2 | Generation I: the road | about 60 s | theme from bar 1 | | the theme's first statement | done (PT03 cue) |
| 3 | Generation I: the hall, the duels, the throne, the fall | about 115 s | `final`, `combat_a` (synthesised placeholders, not on the motif) | 40 s, 33.6 s loops | dread, the Monarch's dignity, defeat | **missing**: a Generation I throne/duel cue on the motif, about 90-120 s, loopable (or two: 60 s duel, 60 s throne) |
| 4 | The years (time jump), the arrival | about 60 s | theme | | memory, the road again | done (reuses theme) |
| 5 | The Awakening | about 130 s (78.7 s of music, then about 50 s of chamber ambience) | awakening | 78.7 s, once | hushed, uncanny, the sword taken up | done; optional **extension**: 50-60 s more (a second half for the Witness's discovery and the door), so the scene is not silent for its last third |
| 6 | The Courtyard walk (scenic) | several minutes (run 1: 270 s for three stops; the whole road is longer) | explore_courtyard | 102.3 s (77.8 s body loops) | open, adventurous, melancholy | done; the body repeats every 78 s on a long walk: optional **second walk cue** 120 s in the same key for variety |
| 7 | Ordinary road fights | 10-60 s each | explore_courtyard (kept) | | | optional **combat_courtyard** 60-90 s, same key and tempo as #6, so a fight can lift the walk's music without changing piece |
| 8 | The Sentinel's meeting | 5-15 s | silence | | | by choice |
| 9 | The Sentinel's fight | 1.5-3 min | boss_ashen_sentinel | 113.7 s (63.8 s body loops) | powerful, tragic, disciplined | done; optional **phase-2 layer** (`boss_ashen_sentinel_p2`, same length, key and tempo) |
| 10 | Fight start / victory / defeat stings | 3-8 s each | none (`victory.wav`, `death.wav` synthesised effects) | | | **missing**: 3 stings on the motif: fight entrance 4 s, victory 8 s, defeat 6 s |
| 11 | After the Sentinel | 60 s | aftermath | 57.1 s, once | grief, release | done (PT03 cue) |
| 12 | Sanctuary | minutes | hub | 74.3 s (46.7 s body loops) | warm, safe, melancholy | done; optional longer body (120 s) |

Total still missing for PT03: about 1.5 to 2 min for #3 and about 0.3 min of stings (#10): **about 2.3 minutes**.
With every optional item (#5 extension 1 min, #6 second walk cue 2 min, #7 1.5 min, #9 layer 2 min, #12 longer hub
2 min): about **10.8 minutes**. At the rate in `tools/music_pt03.py` (about 9 credits a minute), about 21 credits for
the missing items and about 97 credits for everything; the lead prices it.

## What remains (not done in this pass)

- **Listening.** Every judgement above is a measurement. The owner (or someone with ears) should listen to: the
  trimmed impact takes (does a parry or a hit lose something the owner liked in its lead-in? the untrimmed takes are
  in `art/sfx_pack_cuts/`; `tools/sfx_install.py` reinstalls from them, and its last step, `sfx_sync.py`, trims again), the sidestep and roll on
  pack sounds, the fire and chamber seams, the four music loop joins (the explore join is a 1 s crossfade between two
  passages 78 s apart, the boss join 0.35 s), and the theme's whole-piece loop on the title.
- **Still synthesised and unheard:** `step_snow`, `step_water` (not on the PT03 route), the layers `thump`, `crack`,
  `rattle` (kept by the owner), `swell`, and `shield_scrape`, `stagger`, `shield_heavy`, `finisher`, `victory`, `death`,
  `bell`, the creature voices (the Sentinel's exhale, pain, efforts), and the music `final`, `combat_a`, `combat_b`,
  `menu`, `sanctuary` (Generation I's throne and fights still use `final` and `combat_a`).
- **No breath recordings** for the knight (`breath_<m|f>_low/heavy.wav`): `Sfx.breath` plays nothing.
- **Sync not changed:** foe whooshes (measured on the cut's first frame); impacts (on the rules' contact; heard a
  frame or two after the nearest approach of the blade, which for blocks and parries is not the contact itself);
  draw (on the lift). `sheath` is never called.
- **The awakening cue is not tied to the sword:** its swell falls about 25 s after an immediate take; the take waits
  on the player.
- **Device:** nothing here has run on an iPhone. The levels are measured on Godot's mix with the dummy driver; the
  phone's speaker and its loudness are untested.
- **Runs:** run 1 did not reach the Sentinel (the journey bot waited at a stop); run 2 started at stop 6. The whole
  chain from the launch to the sanctuary in one real-time run has not been logged.
