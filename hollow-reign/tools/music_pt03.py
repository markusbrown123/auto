#!/usr/bin/env python3
"""The Phone Test 03 soundtrack (owner approved ~80-90 credits on 2026-11-29, after approving all three audition
directions: menu theme, cliffside journey, boss battle). Six instrumental cues on ElevenLabs Music v2.5 via
Higgsfield (about 9 credits a minute), all on the audition's shared theme. Delivered files go to art/music_pt03/
as they arrive (no processing); the lead loops, levels and places them afterwards. One job at a time; a cue whose
file exists is skipped, so a rerun never pays twice. Nobody has listened to these.
Usage: tools/music_pt03.py [name ...]"""
import os, subprocess, sys
THEME = ("Built on one recurring original theme in D minor: D, F, A, rising to C, then settling back to A, stated clearly "
         "at least once. Original composition, cinematic, instrumental, no vocals with words.")
CUES = {
 "theme": (110, "Main title and opening theme for a dark sci-fantasy epic about immortal kings who fell. A lone cello over a low drone "
           "states the theme, then a French horn answers; distant wordless choir and slow frame drums build to a full orchestral "
           "statement, with a faint glassy synth shimmer of ancient machines underneath; it ends quietly on the solo cello. "
           "Mysterious, grand, ancient, memorable. " + THEME),
 "awakening": (80, "Underscore for waking alone in a dark ancient machine chamber. Very sparse: a deep sustained drone, a slow muted "
               "heartbeat pulse in the low strings, glassy synth tones like old machines breathing, and the solo cello playing only "
               "fragments of the theme, never finishing it; a single warm string swell near the end as a sword is taken up. "
               "Intimate, uncanny, hushed. " + THEME),
 "explore_courtyard": (120, "Scenic walking music through a ruined mountain fortress in clear morning light, a vast view beyond the walls. "
                       "Piano and harp, a wooden flute carrying the theme, warm strings swelling and receding, light hand percussion; "
                       "beautiful, open and adventurous with an undercurrent of melancholy for what was lost; space to breathe between "
                       "phrases. " + THEME),
 "boss_ashen_sentinel": (120, "Boss battle music for a towering ancient guardian knight who was once a man. War drums and anvil strikes, "
                         "a relentless low brass and cello ostinato, wordless chanting choir, violins driving above; the theme in the horns "
                         "at full power; tragic and disciplined rather than frantic; 95 beats per minute, steady for the whole cue. "
                         "Powerful, intimidating, memorable. " + THEME),
 "aftermath": (60, "Elegy after a long-dead guardian finally falls. A solo cello plays the theme slowly and completely for the first "
               "time, joined by soft high strings and a distant choir hum, then fading to a single sustained note. Grief, release, "
               "quiet respect. " + THEME),
 # owner approved 21 credits (2026-11-29) for these four: about 135 s at ~0.145 credits a second, about 19.6 credits
 "gen1_throne": (105, "Throne-room battle music for the first knight of a dynasty facing an immortal crowned king in a vast dark hall "
                 "of machines. Slow, heavy and regal rather than frantic: low brass and cellos carry the theme in a minor-mode march, "
                 "timpani and deep frame drums, a solemn wordless male choir, sharp string stabs when blades meet; a hollow, "
                 "dignified dread, the sense of a fight that cannot be won; 80 beats per minute, steady for the whole cue so it "
                 "loops. " + THEME),
 "sting_fight": (10, "A short orchestral sting for the moment a sword fight begins: a single taiko and timpani hit with a rising "
                 "low brass stab stating the first three notes of the theme, then a sharp cut to silence after about four seconds. "
                 + THEME),
 "sting_victory": (10, "A short orchestral victory sting after a hard-won sword fight: horns state the theme once, broad and "
                   "resolute but tired, over a sustained string chord, ending cleanly within about eight seconds. " + THEME),
 "sting_defeat": (10, "A short orchestral defeat sting when a knight falls: a low cello and contrabass descend through the theme "
                  "in slow notes over a dark drone, a distant muffled drum, fading out within about six seconds. " + THEME),
 "hub": (90, "Sanctuary music: a safe stone refuge with a warm forge fire. Felt piano and solo cello, gentle harp, a soft string "
         "bed, a distant bell; the theme played tenderly; warm, calm, a little melancholy; no percussion. " + THEME),
}
OUT = "art/music_pt03"
os.makedirs(OUT, exist_ok=True)
for name in (sys.argv[1:] or list(CUES)):
    out = "%s/%s.mp3" % (OUT, name)
    if os.path.exists(out):
        continue
    dur, prompt = CUES[name]
    try:
        r = subprocess.run(["higgsfield", "generate", "create", "elevenlabs_music_v2_5", "--prompt", prompt, "--duration", str(dur),
                            "--force_instrumental", "true", "--wait", "--wait-timeout", "9m"],
                           capture_output=True, text=True, timeout=660, stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        print(name, "TIMEOUT (look in `higgsfield generate list` before running again)", flush=True); continue
    url = r.stdout.strip().splitlines()[-1] if r.stdout.strip() else ""
    if not url.startswith("http"):
        print(name, "FAILED", (r.stderr or r.stdout)[-300:], flush=True); continue
    subprocess.run(["curl", "-sS", "-m", "300", "-o", out, url], check=True)
    print(name, "ok", dur, "s", url.split("?")[0][-60:], flush=True)
