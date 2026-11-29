# Voice and sound research: how to get to "souls-game" quality

Written 2026-11-29. Research and measurement only: nothing was generated, bought or changed in the game.

**How to read this.** Claims with a link are sourced. Claims marked *(practice)* are standard audio-production practice that I did not find a citable page for in this session. Several sites (elevenlabs.io, audiokinetic.com, gamedeveloper.com, pushsquare.com) could not be opened from this machine, so their content is quoted from search-result summaries, not from a full read; check any number before spending money on it. Nobody has listened to anything here: section 0 is measurement, and measurement cannot say whether a voice is good.

## 0. What the measurements say about our current files

Tools: ffmpeg `ebur128` and `astats`, plus a Welch spectrum (numpy/scipy). "Phone sim" is the same loudness measurement after a 300 Hz, 24 dB/octave high-pass, a rough stand-in for an iPhone speaker (sources in section 5 put phone-speaker roll-off somewhere between 200 and 500 Hz).

| file | LUFS-I | LUFS-I phone sim | true peak | LRA | energy 80-500 Hz | 2-5 kHz vs total | note |
|---|---|---|---|---|---|---|---|
| vo/gen1_open_01 (narrator) | -18.4 | -21.8 | -2.0 | 2.4 | dominant | -18.3 dB | 95 % of energy below 1.5 kHz: dull, little presence |
| vo/witness_discovery_02 | -18.7 | -19.0 | -2.0 | 1.8 | low | -6.2 dB | band-limited: 99 % of energy below 4.3 kHz, almost nothing under 200 Hz |
| vo/gen1_throne_01_f | -18.4 | -22.9 | -2.8 | 1.4 | dominant | -15.8 dB | bottom-heavy; level between words about -49 dBFS |
| vo/gen1_throne_01_m | -18.4 | -22.5 | -4.2 | 0.9 | high | -16.1 dB | 20-80 Hz band only 4.4 dB below total (sub rumble); mids 500-2000 Hz scooped to -15.5 dB |
| vo/orren_intro_01 | -18.6 | -20.3 | -1.6 | 1.4 | high | -8.4 dB | strongest sibilance of the five (5-10 kHz bursts 1.6 dB above the file's RMS); level between words about -48 dBFS |
| sfx/clash_1 | -20.9 | -20.9 | -8.3 | - | none | - | centroid 5.1 kHz, nothing under 300 Hz: all ring, no body |
| sfx/hit_armor_1 | -28.1 | -28.4 | -7.4 | - | low | - | 1.0 s long with a slow tail (about 41 dB/s decay, roughly 1.5 s to fall 60 dB) |
| sfx/whoosh_med_1 | -28.9 | -45.8 | -7.2 | - | all | - | 0.13 s, centroid 103 Hz, 99 % of energy below 300 Hz |

Across all 343 files in `assets/audio/vo`: integrated loudness is tightly matched (median -18.4 LUFS, 10th to 90th percentile -18.8 to -17.9); no file peaks above -1.2 dBFS; no clipped samples in the five checked. That part is healthy and matches the Sony portable target (section 4).

Problems a dialogue mixer would flag, in order:

1. **The loudness match breaks on a phone speaker.** The voices are matched full-band, but several carry much of their energy where a phone speaker makes no sound. After the phone-sim filter the same "matched" files spread from -19.0 to -30.0 LUFS (`facility_02_m` drops 11.4 dB; narrator 3.4; both throne lines about 4). On the phone some lines will sound far quieter and thinner than others. This is the largest technical fault found.
2. **Sub-bass that should not be in a voice.** 17 of 343 files have the 20-80 Hz band within 10 dB of total energy; the worst (`facility_02_m`, `gen3_arrive_02_m`, three `monarch_g3_intro_*_m`) are within 1 to 3 dB. That is rumble (probably from pitch-shifting down), it eats headroom and it makes the loudness normaliser turn the audible part down. Every file needs an 80 Hz high-pass (section 4).
3. **Missing presence.** In 154 of 343 files the 2-5 kHz band (consonants, "bite", authority) is more than 15 dB under total energy. Deep and dark is the brief, but grave voices in shipped games are still clear at 2-5 kHz; ours are closer to muffled.
4. **Flat dynamics.** Loudness range is 0.9 to 2.4 LU in the sample (median 1.3 LU over all files). A performed dramatic line usually moves more than that. This is a number that matches the complaint "sounds AI": every word at the same level.
5. **Reverb is no longer the problem.** Decay after the last word is short in all five (roughly 0.1 to 0.4 s to fall 60 dB). The older "too much echo" fault is not present in these files. Two files do have a raised bed between words (-48 to -49 dBFS) which is either baked-in room or generator noise.
6. **Whooshes are inaudible on a phone.** All nine `whoosh_*` files have 89 to 100 % of their energy under 300 Hz and lose 11 to 17 dB in the phone sim. A sword swing should live at 1-6 kHz. `hit_armor_3` and `_4` have the same fault (94-95 % under 300 Hz), while `hit_armor_1` and `_2` are 12 to 15 dB quieter in RMS than `_3`/`_4` at the same peak, so the four variants will not sound like one family.
7. Minor: clashes have no low-mid body at all (they rely on the separate thump layer); SFX peaks sit at -7 to -8.6 dBFS, which is fine if bus gain makes it up.

## 1. Why AI voices sound "off", and what premium studios do

**What FromSoftware-style VO is.** Reported facts:
- Miyazaki records in English even for the Japanese release, to get a Western-fantasy mood (PC Gamer: https://www.pcgamer.com/its-a-tier-above-how-a-giant-cryptic-rpg-like-elden-ring-gets-translated). The casts are mostly British, per the Demon's Souls translator (https://www.gamegrin.com/articles/translating-dark-souls-a-chat-with-ryan-morris/).
- The actors are often screen and stage actors, not "game voices". Igon's actor had never done voice work; about seven minutes of lines took five hours to record, and he was pushed to go further, never told to tone it down (https://www.pcgamer.com/games/rpg/the-actor-behind-shadow-of-the-erdtrees-best-npc-didnt-think-videogame-voice-acting-was-all-that-until-mysterious-miyazaki-opened-his-eyes ; https://kotaku.com/elden-ring-shadow-erdtree-igon-voice-actor-interview-1851585888).
- Direction is word by word. Millicent's actor said each word and nuance of her audition was referred back to in the session; a specialist voice director (Adam Chapman, founder of Liquid Violet, now Fire Poets) runs the room and relays the director's intent (https://www.pushsquare.com/features/bringing-elden-rings-best-and-worst-boys-to-life ; Edge "Fire Poets" feature via https://gb.readly.com/magazines/edge/2023-12-28/65862c6f284dd262202088fa).

**What that implies** *(practice, inferred from the above)*:
- Ratio of recording to result is huge: five hours for seven minutes is about 40:1. An AI take is 1:1. The quality comes from selection and redirection, not from the first read.
- Delivery is theatrical but restrained: slow, low effort in the throat, meaning carried by pauses and by which single word is leaned on. Menace is quiet. Shouting is rare and saved.
- Lines are short and odd. Souls lines are usually one thought, 5 to 15 words, archaic rhythm, an unfinished idea, then silence. Our script already fits (median 11 words a line, only 2 lines over 25), so the writing is not the obstacle.
- Each character gets one clear vocal idea: tired, amused, devout, hungry. A voice with no attitude is what reads as "AI".
- Efforts (grunts, breaths, pain, death) are recorded as their own block, usually at the end of a session because they wreck the voice. ACTRA's guidance: sessions of two hours at most, the extreme material last, a rest day after vocal combat (https://actratoronto.com/vocal-stress-in-videogame-voiceover-survey/). TTS models are weak at efforts; these are the first thing to get from a human or a licensed library.

**Why AI reads as off** *(practice, consistent with section 0)*: even level and even pace on every word; emotion that does not track the meaning of the line; no audible breath or throat; one "average" take instead of the best of forty; and, in our files, processing that removed presence and dynamics.

**Companion.** A companion is heard hundreds of times, so warmth and wit matter more than gravitas; the memorable ones have a point of view on the player and a consistent verbal habit. For the chosen "clean digital companion": a natural, likeable human read with a light, constant treatment (section 4). The treatment is identity; the performance is the appeal.

**Villain or queen.** "Colder, harder warrior queen" is directed as status, not volume: slower than everyone else, lower pitch at the end of lines, no pleading inflection, consonants crisp, breath controlled. A good direction note is an action ("dismiss him", "pass sentence") rather than an adjective ("be cold").

## 2. Best AI practice if we keep AI for now

**Model.** ElevenLabs now ships Eleven v4; its own docs say v4 improves on v3 in quality, emotion, consistency and audio tags, and that it can sound different from v3 because it follows the source voice more closely (https://elevenlabs.io/docs/overview/capabilities/text-to-speech/eleven-v4 ; https://elevenlabs.io/blog/eleven-v4). Third-party comparisons advise running the same voice and script on both before switching (https://wavespeed.ai/blog/ai-comparisons/eleven-v4-vs-v3/). We have only tried v4 presets through Higgsfield. Worth a direct A/B of `eleven_v3` and `eleven_v4` on the same designed voice, because the voice matters more than the model.

**Audio tags (v3 and v4 only).** From the ElevenLabs guide (https://elevenlabs.io/docs/best-practices/prompting/eleven-v3) and the connector's own model guide:
- Tags are free words in square brackets placed just before the words they colour, and they hold until the next tag. They must describe how the line is spoken (`[softly]`, `[slowly]`, `[deep voice]`, `[raspy]`, `[tired]`, `[exhales]`, `[long pause]`), not stage business (`[grinning]` is ignored).
- Stability is the main control: Creative is most expressive and most error-prone, Natural is the middle, Robust is steady but responds least to tags. Use Natural or Creative for directed lines.
- The voice must suit the tag: a soft voice will not shout because a tag says so.
- Punctuation is direction: commas and full stops pause, an ellipsis gives a long thoughtful pause, a dash a short beat, CAPITALS (sparingly) stress one word. v3/v4 have no speed setting and do not use `<break>`; pace with `[slowly]`, `[pause]` and punctuation.
- Tags are hints, not commands; short one-line prompts are the least consistent, so generate several takes (https://runware.ai/docs/models/elevenlabs-v3/guides/directing-with-audio-tags).

Example for our style: `[slowly] [deep voice] Once... men begged the gods to spare them from death. [long pause] [softly] The gods listened.`

**Voice Design (a new, original voice from a description).** Sources: https://elevenlabs.io/docs/creative-platform/voices/voice-design ; https://elevenlabs.io/blog/voice-design-v3
- Core descriptors are age, gender and tone/timbre; then accent, pacing, and audio quality. Specific beats vague. The docs suggest ending with a 2 to 5 word persona. Stating the quality ("perfect audio quality", "studio recording, close microphone, no reverb") is honoured.
- Guidance scale: about 8 to 12 to follow the prompt closely, 3 to 5 to explore. Very high guidance on a very niche prompt can hurt audio quality.
- The preview text acts as a performance script and should match the description. Use a long, in-character passage (a paragraph of our own narration), not one short line.
- Describe the voice, never a person or a character. "Like the actor X" or "like the character Y" is exactly what we must not do, and niche name-dropping also lowers prompt accuracy.
- Draft prompts (original, no real-person reference):
  - Narrator: "Man in his late sixties, English, low and worn baritone, dry gravel at the ends of phrases, very slow and deliberate, speaks quietly as if in an empty chapel, no warmth, close microphone, perfect audio quality, no reverb. Persona: weary royal chronicler."
  - Queen: "Woman in her forties, low alto, northern English edge, hard consonants, level and unhurried, absolute authority without raising her voice, slight contempt, dry studio recording. Persona: cold warrior queen."
  - Companion: "Young adult, androgynous, clear and precise, light and quick, gently curious, friendly but not cute, neutral accent, pristine dry studio recording. Persona: calm artificial companion." (The digital character is added in post, section 4, not in the prompt.)

**Settings on older models (multilingual v2 and similar).** Lower stability (around 0.3 to 0.45) gives more movement, higher gives monotone; style above 0 adds exaggeration and instability; similarity around 0.75 *(practice; the connector guide confirms the direction: lower stability and higher style for livelier)*. v3/v4 expose mainly stability.

**Takes.** Generate 6 to 10 takes of every line and pick by ear; this is the single cheapest quality gain and mirrors what a studio does. Split anything over about two sentences into separate generations and join with our own silences, so each sentence can be chosen independently; keep a few words of lead-in context if a split line loses its tone.

**Speech-to-speech (voice changer).** A person performs the line; the model replaces the timbre and keeps the timing, emphasis and emotion (model `eleven_multilingual_sts_v2`; vendor listings describe it as keeping emotion and cadence: https://elevenlabs.io/docs/models ; https://picsart.com/api-platform/models/eleven-multilingual-sts-v2). Clean, dry input matters most; a seed makes re-renders repeatable. This is the most promising AI route for us because the missing ingredient is acting, and here the acting is human. It is unproven on our lines: test before relying on it. Two rules: the target must be a designed or properly licensed voice, never a clone of a real performer; and if a hired actor's recording is the input, their contract must say so explicitly (section 3).

**Licensing of library voices.** Paid plans include a commercial licence; the free plan does not, and "beta" services may be excluded (https://elevenlabs.io/docs/help-center/legal/can-i-publish-the-content-i-generate-on-the-platform). Voice Library voices are shared by their owners under the Voice Library Addendum with a notice period, and an owner can withdraw a voice subject to that period (https://elevenlabs.io/vla). For a shipped game that means: finish and export every line (and spare pickups) while the voice is available, keep the generation history, and prefer a voice we designed ourselves, which nobody can withdraw. App Store review does not require an AI-voice label that I could confirm; some stores (Steam) require disclosure. Not legal advice.

## 3. Hiring actors on a small budget

Our script is 309 lines, about 3,540 words; with the player recorded male and female, about 367 lines and 3,900 words, roughly 30 minutes of finished audio. Principal parts: Witness/companion (108 lines), Lyra (67), player M and F (58 each), narrator (24), monarch (17); eleven small roles total 35 lines.

**Where.**
- Casting Call Club (free to post; indie and emerging talent; set a budget per line or per role) and the Voice Acting Club community: best fit for per-line indie budgets.
- Voice123 and Voices.com: professionals with home studios, fast turnaround, higher prices; Voices.com adds a platform fee.
- Fiverr Pro: quick for small roles and efforts; check the commercial-rights and "full buyout" add-ons, which are priced separately.
- Backstage and Spotlight (UK): the place to find the stage and screen actors that the souls sound actually comes from; slower, and they may need a studio.
- A voice-production studio (casting, direction, studio, edit in one fee) is the premium option and the closest to how FromSoftware works.

**Rates (non-union, check before budgeting).**
- GVAA guide as summarised by VoiceCrafters: mobile game apps USD 300-500 per game with a one-hour session, or USD 200-300 per hour with a two-hour minimum, as a full buyout; general games USD 500-750 for a session up to two hours (https://www.voicecrafters.com/ ; guide at https://globalvoiceacademy.com/gvaa-rate-guide-2/).
- Backstage: newer actors USD 100-250 per hour (https://www.backstage.com/magazine/article/video-game-voice-actor-pay-76612/).
- Indie per-line pricing is common (a Game Developer guide points to the Voice Acting Club indie rate guide: https://www.gamedeveloper.com/audio/q-a-an-indie-dev-s-guide-to-hiring-casting-and-directing-voice-actors); examples seen range from USD 2 to 10 a line, usually with a minimum fee per job. Per-line pay discourages retakes, which is the opposite of what we need; hourly directed sessions give better acting.
- Union: SAG-AFTRA's Tiered-Budget Independent Interactive agreement starts at a USD 250K project budget, has discounted session fees plus about 17 % health and retirement, and built-in AI terms (https://www.sagaftra.org/industry-resources/rates-agreements/tiered-budget-independent-interactive-media-agreement). Probably not the route for this project yet.

Rough totals for our script: per-line on Casting Call Club at USD 3-5 a line, about USD 1,100-1,850; professional non-union with directed sessions and buyout (five or six principals at USD 300-500, small roles doubled up), about USD 2,500-4,500; a UK voice studio with stage actors, several times that.

**AI clauses.** Voice actors now expect one. NAVA publishes a free rider (v4.5, April 2026) that forbids using the recordings for synthetic voices or machine training without separate consent and pay (https://navavoices.org/ai-rider). Offer it up front: "recordings will not be used to train, clone or synthesise a voice". If we want speech-to-speech conversion of an actor's read, that must be stated in the casting call, agreed in writing and paid for. Buyout wording to ask for: perpetual, worldwide use in the game, its updates, trailers and marketing.

**Casting brief (one page per role).**
1. Project in two lines, platform, that it is paid, the rate, the buyout and the AI clause.
2. Character: age, status, one-line attitude, what they want from the player.
3. Vocal direction in plain words plus reference styles by description (not "sound like actor X").
4. Three or four audition lines covering quiet, commanding and one effort; ask for two contrasting takes of each.
5. Line count, expected session length, deadline, whether sessions are directed live.
6. Technical: see below. Ask for the audition as dry, unprocessed audio so the room can be judged.

**Remote recording spec** (Dee Bradley Baker's home-studio guide for the format: https://iwanttobeavoiceactor.com/home-studio-set-up-overview/): final files as 48 kHz, 24-bit mono WAV, raw: no EQ, compression, noise reduction or normalising. *(practice)* Peaks around -6 to -3 dBFS, room noise at or below about -60 dBFS, no audible room echo, pop filter, large-diaphragm condenser or good shotgun mic in a treated space, two seconds of room tone, files named to our line IDs. Direct the session live over a video call if at all possible; that is where the quality comes from.

**Turnaround** *(practice)*: auditions 2 to 5 days after posting; recording within a week of casting; one round of pickups included in the fee. Whole process three to four weeks.

## 4. Post-processing and mixing VO for dark fantasy

**Chain, in order** (cleanup, subtractive EQ, compression, de-ess, additive EQ is the usual order: https://handbook.tesrskywind.com/sound/va-mixing/editorial ; https://www.sageaudio.com/articles/mastering-voice-over-dialogue-for-video). Settings below are *(practice)* starting points:
1. Clean: remove clicks, mouth noise, breaths that distract (keep some breaths; they are what sounds human).
2. High-pass at 70-90 Hz for men, 100-120 Hz for women, 12 to 24 dB/octave. This alone fixes fault 2 in section 0.
3. Cut mud at 200-350 Hz by 2-4 dB if boomy; keep 100-180 Hz for weight.
4. Compress gently: 3:1, slow-ish attack (15-30 ms), 3 to 6 dB of gain reduction at most. Do not flatten; our files are already too flat (LRA about 1 LU).
5. De-ess at 5-8 kHz, only on the loud esses (Orren needs it).
6. Presence: +2 to 4 dB wide at 2.5-4 kHz, a little air at 10 kHz. For gravity, do not pitch-shift more than about one semitone; pitching down is the likely source of our rumble and dullness. Cast or design a low voice instead.
7. Subtle saturation (tape or tube, a few percent, parallel) adds harmonics so a deep voice is still heard on a phone speaker, which cannot reproduce the fundamental.
8. Limit to -1 dBTP.

**Space.** Keep files dry and add space in the engine, per location, on a send, so the same line works in every room and reverb can be turned down as a whole (the Skywind handbook also leaves reverb to the engine). *(practice)* Stone hall: 1.5-2.5 s decay, 20-40 ms pre-delay so the words stay in front, high cut on the reverb around 5-6 kHz, low cut at 250 Hz, wet 12 to 18 dB under the voice. Small chamber or crypt: 0.6-1.0 s. Open air: no reverb tail, one or two faint slap echoes at 80-150 ms. Narrator: almost dry, close, slightly wider than the characters; it is "outside the world". The earlier "too much echo" complaint is a wet-level problem; the rule is that if you notice the reverb on a phone, it is too loud.

**Loudness.** Sony's portable target is -18 LUFS integrated, plus or minus 2, true peak -1 dBTP (as reported at https://www.audiokinetic.com/en/blog/loudness-and-frequency-response-on-popular-smart-phones/ ; listed alongside -24 for home consoles in https://doc.flux.audio/mira/Metering_Loudness.html). An AES streaming guideline gives -16 to -20 LUFS for mobile. Our dialogue at -18.4 is on target full-band. Add one step: also measure each line through the phone-sim filter and keep those values within about 2 dB of each other, since that is what the player hears. Dialogue should sit a few dB above SFX and music in perceived level.

**Ducking** *(practice)*: when a voice line plays, pull music down 6-9 dB and ambience 4-6 dB, 100-200 ms attack, 600-1000 ms release; duck combat SFX only 2-3 dB so hits keep their punch. Better than broadband ducking is a small 2-4 kHz dip in the music while speech plays.

**Synthetic companion without losing words.** Keep the dry voice as the main signal and add treatment in parallel:
- Ring modulation at 30-80 Hz, about 20 % mix, is cheap and keeps speech intelligible (https://spectrum.ieee.org/audio-deepfake-fix).
- Vocoder layer: many bands, fast envelope, a noise or saw carrier, and a high-frequency emphasis so consonants pass (https://www.musicradar.com/how-to/how-to-get-the-most-out-of-vocoders-a-complete-guide); blend 10-25 % under the dry voice *(practice)*.
- Formant shift up slightly without changing pitch for a smaller, non-human body; Apple's vocoder notes say formant shifts barely affect intelligibility (https://help.apple.com/logicpro-instruments/mac/10.1/en.lproj/lgsifc368ac6.html).
- A very short stereo doubler or 15-25 ms slap, light bit-reduction only above 6 kHz, and a small "comms on/off" tick at the start and end of each line *(practice)*.
- Leave 1-4 kHz of the dry voice untouched. The current Witness files are band-limited to under about 4.3 kHz with little below 200 Hz, which reads as telephone, not as a clean premium companion; widen it.
- Build one chain and apply it identically to all 108 lines. Do not copy the processing of any existing game character.

## 5. Melee sound effects on mobile

**Layering.** A hit is built from parts: a sharp transient (click or crack, the first 5-20 ms), a body (the metal ring or the thud that says what was hit and how heavy), an optional sub or low thump, and a tail (ring-out or room). A hero impact uses three or four layers (https://morphic.com/resources/how-to/how-to-layer-sound-effects ; https://violetrecording.com/how-to-design-weapon-sounds/ ; https://splice.com/blog/ "How to design a weapon sound for video games"). Our engine already layers and randomises; the weak part is the source material.

**For our set** *(practice, driven by section 0)*:
- Swing: air movement at 1-6 kHz with a rising then falling arc, 150-350 ms, plus a faint blade "shing" for a sword. Our whooshes are sub-300 Hz thumps and need replacing or re-cutting from the recorded candidates.
- Clash: transient + 1-3 kHz body + ring. Add 300-800 Hz body into the file itself so it has weight on a phone, where the separate thump layer (70-100 Hz) is silent.
- Armour hit: metal plate clank + dull padded thud + short rattle; trim tails to 0.4-0.6 s so repeated hits do not smear.
- Flesh hit: wet thud with a 1-2 kHz "smack" on top so it is audible on a phone.
- Foley bed: a cloth and plate movement on every step and swing, very quiet, is what makes a knight feel physical.
- Sweeteners for the big moments only (parry, guard break, kill): a short reversed swell before the hit, a low boom, 60-100 ms of near-silence right after the hit, and ducking everything else. Used on every hit, they stop meaning anything.

**Variation and fatigue.** Never play the same sample twice running; use several variants plus small pitch and level changes, and vary layer combinations (https://www.gamedev.net/tutorials/audio/music-and-sound-fx/making-sound-effects-r2738). *(practice)* 5 to 8 variants for the sounds heard most (swing, clash, step), pitch plus or minus 2-4 % for metal (more sounds like a different sword), level plus or minus 1-2 dB. Fatigue comes mainly from harsh 2-5 kHz energy repeated; our clashes centre at 5 kHz with no body, the profile most likely to tire. Variants in a family must match in loudness: `hit_armor_1/2` versus `_3/4` currently do not.

**Phone speaker versus headphones.** Phone speakers roll off somewhere below 200-500 Hz and are hyped at 3-9 kHz; anything louder than about -12 LUFS is squashed by the phone's own protection; check in mono; test on the device (https://www.audiokinetic.com/en/blog/loudness-and-frequency-response-on-popular-smart-phones/ ; https://www.soundonsound.com/techniques/mixing-mobile ; https://www.sonarworks.com/blog/learn/make-your-mix-sound-great-on-small-speakers). So: every important sound needs content at 400 Hz-4 kHz; weight is implied with harmonics (saturation) rather than sub; keep real low end for headphone players but do not rely on it. A simple engine option is two EQ profiles chosen by output route (speaker or headphones).

**Libraries professionals use** (all sold with game-use licences; read each one): BOOM Library (Medieval Weapons, Close Combat, Cinematic Metal), Soundmorph, Sound Ideas / Hollywood Edge, A Sound Effect and Sonniss marketplaces (Sonniss also gives away a large royalty-free GDC bundle each year), Soundly and Splice subscriptions. A medieval-weapons construction kit is roughly USD 100-200 and would replace most of our combat set. The CC0/CC BY recordings already collected in `docs/AUDIO_SOURCES_RECORDED.md` are the free version of the same step.

## 6. Recommendation

**Phone Test 03 (days, almost free).**
1. Fix the files we have, no new generation: 80 Hz high-pass on all VO, +3 dB presence at 3 kHz where the 2-5 kHz band is low, de-ess Orren, then re-normalise using the phone-sim measurement so lines match on the speaker. Half a day, scripted, no cost.
2. Replace the nine whooshes and `hit_armor_3/4` with mid-band recorded sources; add body to the clashes; match loudness inside each family. Half a day to one day, free with the CC0 candidates.
3. One honest AI retry, the only variant not yet tried: design three original voices (narrator, queen, companion) with the prompts in section 2, guidance near 8-10, long in-character preview text; then for six key lines generate 8 takes each on v3 and v4 with tags, and let the owner pick. About USD 22 for a month of a paid plan (needed for the commercial licence anyway), one day.
4. In the same day, test speech-to-speech: the owner or anyone with a decent voice memo performs those six lines with intent, converted to the designed voices. If the owner hears the difference, that decides the AI route.
5. Put the Witness treatment (section 4) on the dry pick instead of band-limiting it.

**Final game (weeks, real money).**
1. Hire humans for the voices the player hears most and judges hardest: Witness, Lyra, narrator, both player voices, monarch. Directed remote sessions, raw 48 kHz/24-bit WAV, buyout plus AI rider. About USD 2,500-4,500 non-union professional, or about USD 1,100-1,850 per-line through Casting Call Club; three to four weeks from casting call to edited files. Look for stage-trained British or Irish actors; that is the souls sound.
2. Record efforts (attack, pain, death, breath) with the same actors in the last 15 minutes of each session.
3. Small roles (35 lines over 11 characters): double them among the hired cast, or keep the best AI/speech-to-speech results there, where they are heard once.
4. Buy one professional medieval combat library (USD 100-200) and rebuild the combat set on our existing layering engine; two to three days.
5. Mix pass on the device: per-space reverb sends, ducking, speaker and headphone checks; two days. A freelance game-audio mixer for a day or two (roughly USD 300-600) is the best value in the whole list if the owner still dislikes the result.

Total for the quality route: roughly USD 3,000-5,500 and about a month, most of it waiting on casting. The cheap route (steps 1-5 above) costs about USD 22 and three days, and will show whether the complaint is the acting, the processing, or both. The measurements suggest both.
