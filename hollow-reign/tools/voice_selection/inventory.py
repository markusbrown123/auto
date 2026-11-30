#!/usr/bin/env python3
"""Inventory of existing knight auditions (no generation). Writes inventory.json: list of
{id, role, group, label, files[], note}. role: f (female heir) or m (male heir) or father."""
import glob, json, os, re, sys
R = "/home/user/auto/hollow-reign/"
A = "marketing/audition/"
out = []
def add(i, role, group, label, files, note=""):
    files = [f for f in files if os.path.exists(R + f)]
    if files:
        out.append(dict(id=i, role=role, group=group, label=label, files=files, note=note))

def one(pattern, role, group, labelfn, note=""):
    for f in sorted(glob.glob(R + A + pattern)):
        rel = f[len(R):]
        b = os.path.basename(f)[:-4]
        add(group + ":" + b, role, group, labelfn(b), [rel], note)

# ---- female heir ----
for x in "abc":
    add("designed1:f_" + x, "f", "designed_round1", "Designed %s (f)" % x.upper(), [A + "designed_round1/knight_f_%s_raw.mp3" % x],
        "Voice Design preview; owner on A-C through the male helm: 'not right' (casting page)")
for x in "def":
    add("designed2:f_" + x, "f", "designed_round2_knight_f", "Designed %s (f)" % x.upper(),
        [A + "designed_round2_knight_f/knight_f_%s_raw.mp3" % x],
        "Voice Design preview, brief 'female counterpart of the male knight'" + ("; owner pick on casting page: 'D, helmet'" if x == "d" else ""))
add("designed2:f_d_acting", "f", "designed_emotions", "Designed D (f), five situations",
    sorted(glob.glob(R + A + "designed_emotions/knight_f_*.mp3")) and [p[len(R):] for p in sorted(glob.glob(R + A + "designed_emotions/knight_f_*.mp3"))],
    "eleven_v4, one take per situation (normal, fear, exhausted, anger, serious); no verdict saved yet")
lab = lambda b: re.sub(r"^(heroine|player_f)_?_?\d?_?", "", b).replace("_raw", "").replace("_", " ")
one("review_round/heroine_*_raw.mp3", "f", "review_round", lab, "ElevenLabs v4 preset; owner: round not chosen")
one("review_round2/heroine_*_raw.mp3", "f", "review_round2", lab, "ElevenLabs v4 preset, brief regal/composed/low-middle")
one("review_round3/heroine_*_raw.mp3", "f", "review_round3", lab, "Qwen Audio / Seed Audio described voice")
one("elevenlabs_round/heroine_*_raw.mp3", "f", "elevenlabs_round", lab, "ElevenLabs library voice")
one("female_knight/player_f_*.mp3", "f", "female_knight", lab, "Inworld, light room")
one("heroine_round1/*.mp3", "f", "heroine_round1", lambda b: b.split("__")[1], "lowered 2 st, tempo 0.95, light helm (processed)")
for r in ["casting", "casting_v2", "casting_v3", "casting_v4"]:
    one(r + "/player_f_*.mp3", "f", r, lab, "early catalogue reel (owner: first reel 'too light and modern')")
vic = sorted(glob.glob(R + "art/vo_masters/player_f_pre_helm/*.ogg"))
add("ingame:victoria", "f", "in_game_PT03", "Victoria (Inworld), Phone Test 03 voice, clean masters", [p[len(R):] for p in vic],
    "45 game lines before the helmet chain; owner on 'today's female voice' through the male helm: 'not right'")
# ---- male heir ----
for x in "abc":
    add("designed1:m_" + x, "m", "designed_round1", "Designed %s (m)" % x.upper(), [A + "designed_round1/knight_m_%s_raw.mp3" % x],
        "Voice Design preview; owner on the male knight in round 1: kept today's voice")
for x in "def":
    add("designed2:m_" + x, "m", "designed_round2_knight_m", "Designed %s (m)" % x.upper(),
        [A + "designed_round2_knight_m/knight_m_%s_raw.mp3" % x],
        "Voice Design preview, brief 'mature, grounded, warm low-mid; a match for female D'" +
        ("; recorded in the game (father and heir)" if x == "d" else "") +
        ("; casting page radio saved 'E, helmet' (02:38)" if x == "e" else ""))
dm = sorted(p for p in glob.glob(R + "art/vo_designed/*_m.mp3") if "take1_slow" not in p)
father = [p for p in dm if os.path.basename(p).startswith("gen1_")]
son = [p for p in dm if not os.path.basename(p).startswith("gen1_")]
add("ingame:D_father", "father", "in_game_PT03", "Designed D (m), Taren's 4 recorded lines", [p[len(R):] for p in father],
    "forebear_m masters (gen1_*)")
add("ingame:D_heir", "m", "in_game_PT03", "Designed D (m), the heir's recorded lines", [p[len(R):] for p in son],
    "player_m/heir_m/kept_m masters; the same voice as the father")
labm = lambda b: re.sub(r"^(protagonist\d?|player_m|hero)_?_?\d?_?", "", b).replace("_", " ")
one("protagonist_round/protagonist__*.mp3", "m", "protagonist_round", labm, "owner: 'all suck, more Kratos like'")
one("protagonist_round2/protagonist2__*.mp3", "m", "protagonist_round2", labm, "slowed 6%, extra low end")
one("protagonist_round3/protagonist3__*.mp3", "m", "protagonist_round3", labm, "dry, stability 0.85")
one("hero_merchant_round/hero_[23]_*.mp3", "m", "hero_merchant_round", labm, "light room")
one("hero_merchant_round/hero_1_Sterling_low2.mp3", "m", "hero_merchant_round", labm, "Sterling -2 st (became the PT02 voice; owner later: 'I don't like main knight's voice')")
for r in ["casting", "casting_v2", "casting_v3", "casting_v4"]:
    one(r + "/player_m_*.mp3", "m", r, labm, "early catalogue reel (owner: first reel 'too light and modern')")
for r, pat in [("final_cast", "03_grandson__*"), ("final_cast2", "03_grandson__*"), ("final_cast3", "03_grandson__*"),
               ("final_cast4", "grandson__*"), ("final_cast5", "1_grandson__*")]:
    one(r + "/" + pat + ".mp3", "m", r + "_gen3", lambda b: "grandson " + b.split("__")[1].replace("_", " "),
        "Generation III grandson brief (younger, 'English anime-dub, deeper and edgier')")
json.dump(out, open(sys.argv[1], "w"), indent=1)
print(len(out), "candidates;", sum(len(c["files"]) for c in out), "files")
