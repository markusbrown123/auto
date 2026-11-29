#!/usr/bin/env python3
"""Sound against motion, from an audio log written with `-- --audiolog=<file> --audiolog_motion` (src/core/sfx.gd).

    python3 tools/sfx_sync_report.py <audiolog.tsv> [--fps=60] [--csv=out.tsv] [--sfx=<dir of the WAVs heard>]

Timing is counted in frames and turned into milliseconds at --fps (run the game with --fixed-fps at the same rate):
a frame is what a phone shows, whatever the speed of the headless run. Each sound's own start is moved by where its
file actually becomes loud (the first millisecond within 12 dB of the file's loudest, read from the WAV): that, not
the call, is what is heard. Positive offsets: the sound is late.

- footsteps: each `step_*` start against the frame its foot met the ground: the strongest deceleration of that ankle
  (`mot` ankle height over the ground) within 12 frames of the call. Walking and duel steps apart.
- swings: each whoosh against the swinging figure (the one in its wind-up or cut at the call): the first frame of its
  cut (rig mode STRIKE or THRUST) and the frame its tip is fastest in that cut (speeds over 60 m/s, pose snaps, clipped).
- impacts (clash, block, parry, guard break, armour and flesh hits, shield): against the frame, in the cut of a figure
  that was cutting within 0.4 s before, where its tip came nearest the other figure's chest.
- body_fall: against the frame the dead figure met the ground (its chest has dropped 0.25 m and its fall has slowed to
  under a third of its fastest: the same rule Sfx.when_landed uses in the game).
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
			ser = series(mot[m.group(1)], m.group(2)[0], s["fr"] - 12, s["fr"] + 12)
			if len(ser) < 20:
				continue
			fr_, h = zip(*ser)
			h = np.array(h)
			# the foot meets the ground where its fall is stopped: the strongest deceleration of the ankle
			k = int(np.argmax(np.diff(np.diff(h)))) + 1
			off = heard - fr_[k] * ms
			kind = "step (duel)" if "combat=true" in s["who"] else "step (walk)"
			out[kind].append(off)
			rows.append((kind, n, s["fr"], fr_[k], off, "ankle %.3f m at the call" % h[list(fr_).index(s["fr"])] if s["fr"] in fr_ else ""))
		elif n.startswith("whoosh_"):
			# the swinging figure: the one that goes into its wind-up or its cut within a frame of the call
			for rig, mm in mot.items():
				if not any(int(mm.get(f, {}).get("mode", -1)) in (1, 2, 10, 11) for f in (s["fr"], s["fr"] + 1)):
					continue
				run = [f for f in range(s["fr"], s["fr"] + 40) if int(mm.get(f, {}).get("mode", -1)) in (2, 11)]
				if not run:
					continue
				cut = [run[0]]
				while cut[-1] + 1 in run:
					cut.append(cut[-1] + 1)
				sp = [min(mm[f]["tip"], 60.0) for f in cut]       # (a pose snapped between frames reads as 100 m/s or more: clipped)
				pk = cut[int(np.argmax(sp))]
				out["swing vs cut begins"].append(heard - cut[0] * ms)
				out["swing vs blade fastest"].append(heard - pk * ms)
				rows.append(("swing", n, s["fr"], cut[0], heard - cut[0] * ms, "%s: cut frames %d-%d, fastest %d" % (rig, cut[0], cut[-1], pk)))
				break
		elif n.startswith(IMPACT):
			# the blow it belongs to: a figure in its cut within 0.4 s before; contact = its tip nearest the other's chest
			best = None
			for rig, mm in mot.items():
				run = [f for f in range(s["fr"] - int(0.4 * fps), s["fr"] + 3) if int(mm.get(f, {}).get("mode", -1)) in (2, 11)]
				if not run:
					continue
				f = min(run, key=lambda q: mm[q]["near"])
				if best is None or mm[f]["near"] < best[1]:
					best = (f, mm[f]["near"], rig)
			if best is None:
				continue
			off = heard - best[0] * ms
			out["impact vs nearest approach"].append(off)
			rows.append(("impact", n, s["fr"], best[0], off, "tip %.2f m from the chest (%s)" % (best[1], best[2])))
		elif n.startswith("body_fall"):
			best = None
			for rig, mm in mot.items():
				dead = [f for f in sorted(mm) if s["fr"] - int(3 * fps) <= f <= s["fr"] + int(3 * fps) and int(mm[f].get("mode", -1)) == 8]
				if not dead:
					continue
				ser = series(mm, "chest", dead[0], dead[0] + int(5 * fps))
				h0, vmax, land = ser[0][1], 0.0, None
				for i in range(1, len(ser)):
					v = ser[i - 1][1] - ser[i][1]
					vmax = max(vmax, v)
					if h0 - ser[i][1] > 0.25 and v < vmax / 3.0:
						land = ser[i][0]
						break
				if land is not None:
					best = (rig, dead[0], land)
			if best is None:
				continue
			off = heard - best[2] * ms
			out["body_fall vs landing"].append(off)
			rows.append(("body_fall", n, s["fr"], best[2], off, "%s fell from frame %d, met the ground at %d" % best))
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
