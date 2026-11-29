#!/usr/bin/env python3
"""Voice audition round 3 (owner approved up to 2 credits, 2026-11-29). Directions from the owner: the Witness a clean
digital companion (clear, quick, articulate, a light synthetic edge); the female knight colder and harder, a commanding
warrior queen. Reference performers/characters are NOT imitated: voices are cast for those qualities. Qwen Audio TTS
with delivery instructions (about 0.03 credits a line) over the preset voices, plus two Seed Audio described-voice takes
(about 0.4 each). Skips takes that exist; job results recorded in jobs.json. Output marketing/audition/review_round3/."""
import json, os, subprocess, sys
CAT = json.load(open("docs/VOICE_CATALOG.json"))
OUT = "marketing/audition/review_round3"
os.makedirs(OUT, exist_ok=True)
W_TEXT = "Ah. At last. I had begun to suspect the dead were better company. So this is what became of the outer court. It had a grander name when it stood."
H_TEXT = "Three villages have fallen silent. Their names are struck from your records. You speak of people as though they were coin."
W_INS = ["Calm, clear and articulate, quick and precise; a curious, slightly amused companion; crisp consonants, an even tone.",
         "Warm but precise, measured and intelligent, a dry wit and quiet confidence.",
         "Brisk, alert and observant, clean and slightly clipped, like a machine that has learned to sound human."]
H_INS = ["Cold, commanding and controlled, low and hard; a warrior queen who expects to be obeyed; no warmth.",
         "Grave and steely, measured and quietly menacing; every word deliberate.",
         "Hard and contemptuous, clipped, with unflinching authority."]
W_VOICES = ["Julian", "Xavier", "Kevin", "Archie"]
H_VOICES = ["Karen", "Linda", "Ginger", "Nora"]
W_FX = "highpass=f=90,aecho=0.85:0.3:6|11:0.12|0.08,treble=g=1.5:f=6000,loudnorm=I=-18:TP=-2"
H_FX = "highpass=f=60,bass=g=2:f=150,aecho=0.9:0.25:45:0.05,loudnorm=I=-18:TP=-2"
JOBS = OUT + "/jobs.json"
jobs = json.load(open(JOBS)) if os.path.exists(JOBS) else {}
def run(args):
    r = subprocess.run(["higgsfield", "generate", "create"] + args + ["--wait", "--wait-timeout", "120s"],
                       capture_output=True, text=True, timeout=200, stdin=subprocess.DEVNULL)
    url = r.stdout.strip().splitlines()[-1] if r.stdout.strip() else ""
    return url if url.startswith("http") else None, (r.stderr or r.stdout)[-200:]
takes = []
for v in W_VOICES:
    for k, ins in enumerate(W_INS, 1):
        takes.append(("witness", "%s_i%d" % (v, k), ["qwen_audio_tts", "--prompt", W_TEXT, "--voice-id", CAT[v]["id"], "--voice-type", "preset", "--instruction", ins, "--language", "en"], W_FX))
for v in H_VOICES:
    for k, ins in enumerate(H_INS, 1):
        takes.append(("heroine", "%s_i%d" % (v, k), ["qwen_audio_tts", "--prompt", H_TEXT, "--voice-id", CAT[v]["id"], "--voice-type", "preset", "--instruction", ins, "--language", "en"], H_FX))
takes.append(("witness", "described", ["seed_audio", "--prompt", "A clear, articulate, quick-witted man's voice, the voice of a small floating machine companion with a light digital edge, says calmly: \"" + W_TEXT + "\""], W_FX))
takes.append(("heroine", "described", ["seed_audio", "--prompt", "A cold, commanding woman's voice, low and hard, a warrior queen addressing a tyrant, says: \"" + H_TEXT + "\""], H_FX))
for role, name, args, fx in takes:
    raw = "%s/%s_%s_raw.mp3" % (OUT, role, name)
    if not os.path.exists(raw):
        url, err = run(args)
        if not url:
            print(role, name, "FAILED", err, flush=True); continue
        jobs[raw] = url.split("?")[0]
        json.dump(jobs, open(JOBS, "w"), indent=1)
        subprocess.run(["curl", "-sS", "-m", "120", "-o", raw, url], check=True)
    out = "%s/%s_%s.mp3" % (OUT, role, name)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-af", fx, "-ar", "44100", "-c:a", "libmp3lame", "-q:a", "3", out], check=True)
    print(role, name, "ok", flush=True)
