#!/usr/bin/env python3
"""Sound against motion, from an audio log written with `-- --audiolog=<file> --audiolog_motion` (src/core/sfx.gd).

    python3 tools/sfx_sync_report.py <audiolog.tsv> [--fps=60] [--csv=out.tsv] [--sfx=<dir of the WAVs heard>]

Timing is counted in frames and turned into milliseconds at --fps (run the game with --fixed-fps at the same rate):
a frame is what a phone shows, whatever the speed of the headless run. Each sound's own start is moved by where its
file actually becomes loud (the first millisecond within 12 dB of the file's loudest, read from the WAV): that, not
the call, is what is heard. Positive offsets: the sound is late.

- footsteps: each `step_*` start against the frame its foot came to rest on the ground (`mot` ankle height over the
  ground: the first frame of the plant, where the ankle is within 1.5 cm of the lowest it gets before lifting again).
- swings: each whoosh against the swinging blade (the rig whose tip is fastest in the next 0.6 s): when the tip passed
  30 % of that speed (the cut under way) and when it was fastest.
- impacts (clash, block, parry, guard break, armour and flesh hits, shield): against the frame where a blade tip came
  nearest to the other figure's chest within 0.3 s either side.
- body_fall: against the frame the dead figure's chest stopped falling (within 2 cm of where it comes to rest).
"""
import os, re, sys, wave
from collections import defaultdict
import numpy as np

R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SFX = R + "/assets/audio/sfx"
IMPACT = ("clash_", "block_", "parry_", "guard_break_", "hit_armor_", "hit_flesh_", "shield_hit_")
_onset = {}


def onset_ms(name):
	"""Where the file becomes loud, ms from its start (minus the engine's mean preroll skip, 1.8 ms)."""
	if name not in _onset:
		p = SFX + "/%s.wav" % name
		if not os.path.exists(p):
			_onset[name] = 0.0
		else:
			w = wave.open(p)
			a = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64)
			sr = w.getframerate()
			h = sr // 1000
			e = np.array([np.sqrt(np.mean(a[i:i + h] ** 2)) for i in range(0, len(a) - h, h)])
			ed = 20 * np.log10(e + 1e-9)
			_onset[name] = float(np.argmax(ed >= ed.max() - 12.0)) - (1.8 if re.search(r"_\d+$", name) else 0.0)
	return _onset[name]


def kv(s):
	return {k: v for k, v in re.findall(r"(\w+)=(\S+)", s)}


def load(path):
	mot = defaultdict(dict)          # rig -> frame -> fields
	snd = []
	for line in open(path, encoding="utf-8"):
		f = line.rstrip("\n").split("\t")
		if len(f) < 8 or f[0] == "t" or f[2] == "rig":
			continue
		t, fr, kind, name, who = float(f[0]), int(f[1]), f[2], f[3], f[7]
		if kind == "mot":
			rig = who.split(" ")[0]
			d = kv(who)
			mot[rig][fr] = {k: float(v) for k, v in d.items() if re.fullmatch(r"-?[\d.]+", v)}
		elif kind in ("pool", "sfx"):
			snd.append({"t": t, "fr": fr, "name": name, "who": who})
	return mot, snd


def series(m, key, f0, f1):
	return [(f, m[f][key]) for f in range(f0, f1 + 1) if f in m and key in m[f]]


def main():
	args = [a for a in sys.argv[1:] if not a.startswith("--")]
	opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
	fps = float(opt.get("fps", 60))
	global SFX
	SFX = opt.get("sfx", SFX)          # --sfx=<dir>: read the onsets from another copy of the sound files (a before/after)
	ms = 1000.0 / fps
	mot, snd = load(args[0])
	rows = []
	out = defaultdict(list)
	for s in snd:
		n = s["name"]
		heard = s["fr"] * ms + onset_ms(n)
		if n.startswith("step_"):
			m = re.match(r"(\S+) (Left|Right)", s["who"])
			if not m or m.group(1) not in mot:
				continue
			side = m.group(2)[0]
			ser = series(mot[m.group(1)], side, s["fr"] - 30, s["fr"] + 30)
			if len(ser) < 10:
				continue
			fr_, h = zip(*ser)
			h = np.array(h)
			i0 = list(fr_).index(s["fr"]) if s["fr"] in fr_ else int(np.argmin(np.abs(np.array(fr_) - s["fr"])))
			# the plant this step belongs to: the lowest stretch within 10 frames of the call
			lo, hi = max(0, i0 - 10), min(len(h), i0 + 11)
			floor = h[lo:hi].min()
			plant = next(j for j in range(lo, hi) if h[j] <= floor + 0.015)
			off = heard - fr_[plant] * ms
			out["step"].append(off)
			rows.append(("step", n, s["fr"], fr_[plant], off, "ankle at call %.3f m, plant floor %.3f m" % (h[i0], floor)))
		elif n.startswith("whoosh_"):
			best = None
			for rig, mm in mot.items():
				ser = series(mm, "tip", s["fr"] - 20, s["fr"] + int(0.6 * fps))
				if not ser:
					continue
				fr_, v = zip(*ser)
				later = [(f, x) for f, x in ser if f >= s["fr"]]
				if not later:
					continue
				fpk, vpk = max(later, key=lambda q: q[1])
				if best is None or vpk > best[2]:
					best = (rig, fpk, vpk, ser)
			if best is None or best[2] < 2.0:
				continue
			rig, fpk, vpk, ser = best
			# the cut under way: the last frame before the peak where the tip was under 30 % of its peak speed
			start = fpk
			for f, x in ser:
				if f <= fpk and x < 0.3 * vpk:
					start = f + 1
			out["swing_vs_motion_start"].append(heard - start * ms)
			out["swing_vs_tip_peak"].append(heard - fpk * ms)
			rows.append(("swing", n, s["fr"], start, heard - start * ms, "tip fastest %.1f m/s at frame %d (%+.0f ms after the whoosh is heard)" % (vpk, fpk, fpk * ms - heard)))
		elif n.startswith(IMPACT):
			best = None
			for rig, mm in mot.items():
				for f, x in series(mm, "near", s["fr"] - int(0.3 * fps), s["fr"] + int(0.3 * fps)):
					if best is None or x < best[1]:
						best = (f, x, rig)
			if best is None:
				continue
			off = heard - best[0] * ms
			out["impact"].append(off)
			rows.append(("impact", n, s["fr"], best[0], off, "nearest tip-to-chest %.2f m (%s)" % (best[1], best[2])))
		elif n.startswith("body_fall"):
			best = None
			for rig, mm in mot.items():
				dead = [f for f in sorted(mm) if f <= s["fr"] and int(mm[f].get("mode", -1)) == 8]
				if not dead:
					continue
				f0 = dead[0]
				ser = series(mm, "chest", f0, f0 + int(4 * fps))
				fr_, c = zip(*ser)
				rest = min(c[-int(fps):]) if len(c) > fps else min(c)
				land = next(f for f, x in ser if x <= rest + 0.02)
				best = (rig, f0, land, max(c) - rest)
			if best is None:
				continue
			off = heard - best[2] * ms
			out["body_fall"].append(off)
			rows.append(("body_fall", n, s["fr"], best[2], off, "%s died frame %d, chest dropped %.2f m, at rest frame %d" % (best[0], best[1], best[3], best[2])))
	for k, v in out.items():
		a = np.array(v)
		print("%-22s n=%3d  median %+6.0f ms  p10 %+6.0f  p90 %+6.0f  min %+6.0f  max %+6.0f" % (k, len(a), np.median(a), np.percentile(a, 10), np.percentile(a, 90), a.min(), a.max()))
	if "csv" in opt:
		with open(opt["csv"], "w") as fo:
			fo.write("kind\tsound\tframe\tref_frame\toffset_ms\tnote\n")
			for r in rows:
				fo.write("%s\t%s\t%d\t%d\t%.0f\t%s\n" % r)


if __name__ == "__main__":
	main()
