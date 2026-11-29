#!/usr/bin/env python3
"""Dialogue against the bed, from an audio log written with `-- --audiolog=<file> --audiolog_levels` (src/core/sfx.gd):
every 100 ms the RMS each bus put out (dBFS, after its fader and the master), and whether a voice line was playing.

    python3 tools/sfx_mix_report.py <audiolog.tsv>

Per screen (the `rigs` line names it once a second) and over the whole log: while a line is being spoken, the
dialogue level, the bed (Music + Ambience, summed as power), the margin (dialogue minus bed, per 100 ms window where
both are measurable) and how many windows fall under 10 dB; the same bed when nobody speaks, so the duck shows.
Windows where the voice is in a pause (Dialogue more than 30 dB under its own median) are left out of the margin;
a second margin counts only the windows where the words sound (within 10 dB of the dialogue's median).
"""
import re, sys
from collections import defaultdict
import numpy as np


def psum(*db):
	return 10 * np.log10(sum(10 ** (d / 10) for d in db))


def main(path):
	screen = "-"
	seg = defaultdict(lambda: {"v": [], "bed_v": [], "bed_q": [], "cmb_v": [], "mus_v": [], "amb_v": []})
	for line in open(path, encoding="utf-8"):
		f = line.rstrip("\n").split("\t")
		if len(f) < 8:
			continue
		if f[2] == "rigs":
			m = re.search(r"screen=(\S+)", f[7])
			screen = m.group(1) if m else screen
			continue
		if f[2] != "lvl":
			continue
		d = {k: v for k, v in re.findall(r"(\w+)=(\S+)", f[7])}
		lv = {k: float(v) for k, v in d.items() if k != "voice"}
		if all(v <= -119.9 for v in lv.values()):
			continue      # no audio was mixed in this window (a headless run faster than real time): no measurement
		bed = psum(lv.get("Music", -120), lv.get("Ambience", -120))
		for key in (screen, "ALL"):
			s = seg[key]
			if d.get("voice") == "true":
				s["v"].append(lv.get("Dialogue", -120))
				s["bed_v"].append(bed)
				s["cmb_v"].append(lv.get("Combat", -120))
				s["mus_v"].append(lv.get("Music", -120))
				s["amb_v"].append(lv.get("Ambience", -120))
			else:
				s["bed_q"].append(bed)
	for key, s in seg.items():
		v, b = np.array(s["v"]), np.array(s["bed_v"])
		q = np.array(s["bed_q"])
		if len(v) < 5:
			if len(q):
				print("%-28s no speech; bed median %.1f dBFS (%d windows)" % (key, np.median(q), len(q)))
			continue
		keep = (v > np.median(v) - 30) & (b > -100)
		mg = v[keep] - b[keep]
		talk = (v > np.median(v) - 10) & (b > -100)       # the words themselves (not the gaps between them)
		mt = v[talk] - b[talk]
		print("%-28s speech %4.1f s: dialogue median %.1f dBFS; bed under it median %.1f (music %.1f, ambience %.1f), bed with no speech %.1f;"
			" margin median %.1f dB, p10 %.1f, under 10 dB in %d of %d windows; combat under speech median %.1f" % (
			key, len(v) / 10, np.median(v), np.median(b), np.median(s["mus_v"]), np.median(s["amb_v"]),
			np.median(q) if len(q) else float("nan"), np.median(mg) if len(mg) else float("nan"),
			np.percentile(mg, 10) if len(mg) else float("nan"), int((mg < 10).sum()), len(mg), np.median(s["cmb_v"])))
		if len(mt):
			print("%-28s   while the words sound (dialogue within 10 dB of its median): margin median %.1f dB, p10 %.1f, under 10 dB in %d of %d windows" % (
				"", np.median(mt), np.percentile(mt, 10), int((mt < 10).sum()), len(mt)))


if __name__ == "__main__":
	main(sys.argv[1])
