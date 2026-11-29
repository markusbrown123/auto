#!/usr/bin/env python3
"""Puts the owner's chosen pack takes (docs/sfx_choices.json; the cuts in art/sfx_pack_cuts/, made by tools/sfx_cut.py)
into assets/audio/sfx/ under the game's names. Each set is matched in loudness to the set it replaces (mean RMS over
the sounding part; peaks kept under -1 dBFS), so the mix stays where it was. Numbered files left over from a larger
old set are removed, since Sfx._n counts every numbered file. guard_break: the owner liked only the last take, so
its three files are that take at pitch 0.95, 1.0 and 1.05. Ambiences and redone sounds are not handled here."""
import glob, json, os, re, wave
import numpy as np
R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CUTS, SFX = R + "/art/sfx_pack_cuts", R + "/assets/audio/sfx"
SINGLE = ["parry_perfect", "loot", "ui_tap", "ui_back"]
REF = {"shield_hit": "block", "body_fall": "hit_armor", "draw": "armor", "sheath": "armor", "rustle": "armor"}

def rd(p):
	w = wave.open(p); a = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0
	assert w.getnchannels() == 1 and w.getframerate() == 44100
	return a
def wr(p, a):
	w = wave.open(p, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100)
	w.writeframes((np.clip(a, -1, 1) * 32767).round().astype("<i2").tobytes()); w.close()
def rms(a):
	s = a[np.abs(a) > np.abs(a).max() * 10 ** (-40 / 20)]
	return np.sqrt(np.mean(s ** 2))
def numbered(d, slot):
	fs = glob.glob("%s/%s_[0-9]*.wav" % (d, slot))
	fs = [f for f in fs if re.fullmatch(r"%s_\d+\.wav" % re.escape(slot), os.path.basename(f))]
	return sorted(fs, key=lambda f: int(re.search(r"_(\d+)\.wav$", f).group(1)))
def current(slot):
	return [SFX + "/%s.wav" % slot] if slot in SINGLE else numbered(SFX, slot)

choices = json.load(open(R + "/docs/sfx_choices.json"))["slots"]
plan = {s: numbered(CUTS, s) for s, c in choices.items() if c == "pack" and not s.startswith("amb_")}
plan["guard_break"] = [CUTS + "/guard_break_4.wav"] * 3
refs = {}
for slot in plan:
	cur = current(REF.get(slot, slot))
	refs[slot] = np.mean([rms(rd(f)) for f in cur]) if cur else None
for slot, takes in plan.items():
	new = [rd(f) for f in takes]
	if slot == "guard_break":
		new = [np.interp(np.arange(0, len(a) - 1, r), np.arange(len(a)), a) for a, r in zip(new, (0.95, 1.0, 1.05))]
	g = refs[slot] / np.mean([rms(a) for a in new]) if refs[slot] else 1.0
	g = min(g, 10 ** (-1 / 20) / max(np.abs(a).max() for a in new))
	for f in (current(slot) if slot not in SINGLE else []):
		os.remove(f)
	for i, a in enumerate(new):
		wr(SFX + ("/%s.wav" % slot if slot in SINGLE else "/%s_%d.wav" % (slot, i + 1)), a * g)
	print("%-14s %d take(s), gain %+.1f dB%s" % (slot, len(new), 20 * np.log10(g), "" if refs[slot] else " (no set to match; peak -1 dBFS cap)"))
# the perfect parry is played as a pool of its own (Sfx.POOLS "parry_perfect": parry_perfect_N.wav), so the owner's
# take is copied under the numbered name; parry_perfect.wav stays for anything that still loads it by that name
if "parry_perfect" in plan:
	wr(SFX + "/parry_perfect_1.wav", rd(SFX + "/parry_perfect.wav"))
# then every impact is put on its first frame (tools/sfx_sync.py: the takes' quiet lead-in before the strike is trimmed)
import runpy
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sfx_sync.py"), run_name="__main__")
