#!/usr/bin/env python3
"""Designed voices (owner's ElevenLabs plan, cast 2026-11-29 on the casting page) -> game files.

Masters: art/vo_designed/<file>.mp3, unprocessed as delivered (kept in git for Unreal). Lines: tools/vo_designed_lines.json
(file, role, voice, prompt = "[direction] text"). Paid jobs: tools/vo_designed_jobs.json (file -> session, generation).
This script costs nothing: it only processes masters into assets/audio/vo/<file>.ogg.
  python3 tools/vo_designed.py [--role=lyra] [files...]
Chains are the ones the owner approved on the casting page (scratchpad vcmp.py / vcmp2.py):
  witness  designed C, light machine room;  monarch designed B;  narrator designed C;  lyra designed B, "stronger machine".
Owner's note on the Witness (round 2): "fear is too loud": whispered, frightened and hushed lines sit 3.5 dB under the rest.
"""
import hashlib, json, os, re, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/"
LINES = json.load(open(R + "tools/vo_designed_lines.json"))
KNIGHT_HELM = ("highpass=f=220,lowpass=f=5000,equalizer=f=1600:t=q:w=0.8:g=3.5,acompressor=threshold=0.1:ratio=4:attack=5:"
               "release=60,aecho=1.0:0.85:5|9|14:0.32|0.22|0.13,aecho=0.9:0.3:40:0.1")
FX = {
 "witness": "highpass=f=80:poles=2,equalizer=f=3000:t=q:w=0.9:g=2,aecho=0.85:0.22:5|9:0.07|0.04,treble=g=1:f=7000",
 "monarch": "highpass=f=70:poles=2,equalizer=f=3000:t=q:w=0.9:g=1.5",
 "narrator": "highpass=f=70:poles=2,equalizer=f=3000:t=q:w=0.9:g=1.5",
 # the male knight, designed D (owner 2026-11-30, after "I don't like main knight's voice"), behind the helmet chain the
 # owner kept from Sterling, without Sterling's pitch step; every generation's male knight is this voice. The Kept is
 # the same voice slowed, as before ("a voice the player knows, slowed").
 "player_m": KNIGHT_HELM, "forebear_m": KNIGHT_HELM, "heir_m": KNIGHT_HELM, "kept_m": KNIGHT_HELM + ",atempo=0.93",
 "lyra": "highpass=f=300,lowpass=f=6500,highpass=f=110:poles=2,equalizer=f=3000:t=q:w=0.9:g=2,"
         "aecho=0.8:0.75:3|6|11:0.35|0.25|0.12,aphaser=in_gain=0.7:out_gain=0.9:delay=2.5:decay=0.45:speed=0.4,acrusher=bits=10:mix=0.18:mode=log",
}
TARGET, QUIET = -18.4, -21.9
HUSH = re.compile(r"whisper|hush|under (his|her|its) breath|frightened|afraid|fear|barely|murmur", re.I)

def target(line):
    d = line["prompt"].split("]")[0] if line["prompt"].startswith("[") else ""
    return QUIET if HUSH.search(d) else TARGET

TAKES = R + "assets/audio/vo/takes.json"   # file -> hash of the text it was recorded from (tools/gen_dialogue.py reads it)
DIALOGUE = json.load(open(R + "data/dialogue.json"))["lines"]

def text_of(f):
    lid = re.sub(r"_[mf]$", "", f) if f not in DIALOGUE else f
    return DIALOGUE[lid]["text"]

def build(line):
    src = R + "art/vo_designed/%s.mp3" % line["file"]
    out = R + "assets/audio/vo/%s.ogg" % line["file"]
    if not os.path.exists(src):
        return "no master"
    af = FX[line["role"]] + ",loudnorm=I=%.1f:TP=-1.5:LRA=11" % target(line)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", src, "-af", af, "-ac", "1", "-ar", "44100",
                    "-c:a", "libvorbis", "-q:a", "5", out], check=True)
    return "ok %.1f" % target(line)

def note_takes(files):
    t = json.load(open(TAKES)) if os.path.exists(TAKES) else {}
    for f in files:
        t[f + ".ogg"] = hashlib.sha1(text_of(f).encode()).hexdigest()[:12]
    json.dump(t, open(TAKES, "w"), indent=1, sort_keys=True)

if __name__ == "__main__":
    roles = [a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--role=")]
    files = [a for a in sys.argv[1:] if not a.startswith("--")]
    done = []
    for line in LINES:
        if line.get("skip") or (roles and line["role"] not in roles) or (files and line["file"] not in files):
            continue
        r = build(line)
        print("%-26s %-9s %s" % (line["file"], line["role"], r), flush=True)
        if r.startswith("ok"):
            done.append(line["file"])
    note_takes(done)   # then run tools/gen_dialogue.py: a changed line counts as recorded once its take is noted
