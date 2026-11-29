#!/usr/bin/env python3
"""Ambience loops: measures the seam of each looping ambience as the game plays it, and re-cuts loops from the pack
loops in art/sfx_pack_cuts/ (made by tools/sfx_cut.py on the owner's Mac).

    python3 tools/sfx_loops.py measure [file.ogg|file.wav ...]   # default: every assets/audio/amb/*.ogg
    python3 tools/sfx_loops.py build fire                        # re-cut assets/audio/amb/fire.ogg (see LOOPS)

How the game plays a loop: Sfx._stream sets AudioStreamOggVorbis.loop = true with loop_offset 0, so the last decoded
sample of the file is followed by the first one. `measure` decodes the file with ffmpeg (the same libvorbis decode
Godot uses), joins the end onto the start the same way and compares the join with every other point of the file:
- step: the jump between the last and the first sample, against the 99.9th percentile of sample-to-sample jumps
  inside the file (a value over 1 means the join is a bigger jump than almost anywhere else: a click);
- hf: energy above 4 kHz in 3 ms windows across the join, against the median and the 99.9th percentile of the same
  measure over the whole file (a click is a short burst of high frequencies);
- level: RMS of the 250 ms before the join against the 250 ms after it (a seam the ear hears as a bump or a hole);
- spec: rms difference of the third-octave band levels of those two 250 ms (a change of colour at the join).
Nobody has listened to any of it: these are numbers, not a verdict.

`build`: the loop is cut so that its head is crossfaded into its tail with an equal-power (sine/cosine) curve over
XF seconds (right for uncorrelated noise beds: a linear crossfade dips 3 dB in the middle). Loudness is matched to the
file it replaces (RMS over the whole file). Written as Ogg Vorbis q5 (libvorbis), 44.1 kHz stereo.
"""
import glob, os, subprocess, sys, wave
import numpy as np
from scipy.signal import butter, sosfilt

R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
AMB = R + "/assets/audio/amb"
CUTS = R + "/art/sfx_pack_cuts"
SR = 44100
# name -> source loop in art/sfx_pack_cuts, equal-power crossfade seconds. (A "doubled" loop was tried on paper and
# dropped: the source is only 8.2 s of fire, so a second pass can only repeat it, and a rotated repeat puts the same
# 4 s back to back, which is easier to notice than one smooth seam every 7 s.)
LOOPS = {
	"fire": ("loop_fire_1.wav", 1.0),
	"wind": ("loop_wind_1.wav", 2.0),
	"chamber": ("loop_chamber_1.wav", 2.0),
}


def decode(path):
	raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"],
		capture_output=True, check=True).stdout
	return np.frombuffer(raw, dtype="<f4").reshape(-1, 2).astype(np.float64)


def rd_wav(path):
	w = wave.open(path)
	assert w.getsampwidth() == 2 and w.getframerate() == SR
	a = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0
	return a.reshape(-1, w.getnchannels()) if w.getnchannels() > 1 else np.stack([a, a], 1)


def bands(x):
	f = np.fft.rfftfreq(len(x), 1.0 / SR)
	p = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2
	out = []
	c = 50.0
	while c < 16000:
		m = (f >= c / 2 ** (1 / 6)) & (f < c * 2 ** (1 / 6))
		out.append(10 * np.log10(p[m].sum() + 1e-20))
		c *= 2 ** (1 / 3)
	return np.array(out)


def measure(path):
	a = decode(path) if not path.endswith(".wav") else rd_wav(path)
	n = len(a)
	mono = a.mean(1)
	# sample-to-sample jumps, circular (the last jump is the seam)
	d = np.abs(np.diff(np.concatenate([a, a[:1]]), axis=0)).max(1)
	seam_step = d[-1]
	p999 = np.percentile(d[:-1], 99.9)
	# high band energy in 3 ms windows, on the circular signal so the seam sits inside one window
	sos = butter(4, 4000, "highpass", fs=SR, output="sos")
	rot = np.roll(mono, n // 2)                    # the seam now sits at the middle, away from the filter's start-up
	hf = sosfilt(sos, np.concatenate([rot[-SR // 10:], rot]))[SR // 10:]
	w = int(0.003 * SR)
	e = np.array([np.mean(hf[i:i + w] ** 2) for i in range(0, n - w, w // 2)])
	edb = 10 * np.log10(e + 1e-20)
	ci = int((n - n // 2) / (w // 2))              # windows covering the seam (it is at sample n - n//2 of `rot`)
	seam_hf = edb[max(0, ci - 2):ci + 2].max()
	med, hi = np.median(edb), np.percentile(edb, 99.9)
	q = int(0.25 * SR)
	before, after = mono[-q:], mono[:q]
	lv = 20 * np.log10(np.sqrt(np.mean(after ** 2)) / np.sqrt(np.mean(before ** 2)))
	# what level difference between neighbouring 250 ms is normal in this file
	blocks = [20 * np.log10(np.sqrt(np.mean(mono[i:i + q] ** 2)) + 1e-12) for i in range(0, n - q, q)]
	lv_norm = np.percentile(np.abs(np.diff(blocks)), 95) if len(blocks) > 2 else 0.0
	sp = np.sqrt(np.mean((bands(after) - bands(before)) ** 2))
	sps = [np.sqrt(np.mean((bands(mono[i + q:i + 2 * q]) - bands(mono[i:i + q])) ** 2)) for i in range(0, n - 2 * q, q)]
	sp_norm = np.percentile(sps, 95) if sps else 0.0
	return {"file": os.path.relpath(path, R), "len_s": n / SR, "seam_step": seam_step, "step_p999": p999,
		"step_ratio": seam_step / max(p999, 1e-9), "hf_seam_db": seam_hf - med, "hf_p999_db": hi - med,
		"level_jump_db": lv, "level_p95_db": lv_norm, "spec_jump_db": sp, "spec_p95_db": sp_norm}


def fmt(m):
	return ("%-34s %6.2f s  step %.4f (x%.2f of p99.9)  hf at seam %+5.1f dB over median (p99.9 %+5.1f)  "
		"level %+5.2f dB (p95 %.2f)  colour %.2f dB (p95 %.2f)") % (m["file"], m["len_s"], m["seam_step"], m["step_ratio"],
		m["hf_seam_db"], m["hf_p999_db"], m["level_jump_db"], m["level_p95_db"], m["spec_jump_db"], m["spec_p95_db"])


def eqp_loop(src, xf):
	"""The source with its first `xf` seconds crossfaded (equal power) into its last `xf` seconds: the result loops."""
	k = int(xf * SR)
	t = (np.arange(k) + 0.5) / k
	fin, fout = np.sin(0.5 * np.pi * t)[:, None], np.cos(0.5 * np.pi * t)[:, None]
	body = src[k:].copy()
	body[-k:] = body[-k:] * fout + src[:k] * fin
	return body


def build(name):
	srcname, xf = LOOPS[name]
	src = rd_wav(CUTS + "/" + srcname)
	one = eqp_loop(src, xf)
	old = AMB + "/%s.ogg" % name
	ref = decode(old) if os.path.exists(old) else None
	if ref is not None:
		one *= np.sqrt(np.mean(ref ** 2)) / np.sqrt(np.mean(one ** 2))
	one *= min(1.0, 10 ** (-1.0 / 20) / np.abs(one).max())
	tmp = "/tmp/sfx_loops_%s.wav" % name
	w = wave.open(tmp, "wb")
	w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
	w.writeframes((np.clip(one, -1, 1) * 32767).round().astype("<i2").tobytes())
	w.close()
	subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "5", old], check=True)
	os.remove(tmp)
	print("built %s: %.2f s from %s (equal-power crossfade %.1f s)" % (old, len(one) / SR, srcname, xf))


if __name__ == "__main__":
	if len(sys.argv) > 1 and sys.argv[1] == "build":
		for nm in sys.argv[2:]:
			build(nm)
	else:
		files = sys.argv[2:] if len(sys.argv) > 2 else sorted(glob.glob(AMB + "/*.ogg"))
		for f in files:
			print(fmt(measure(f)))
