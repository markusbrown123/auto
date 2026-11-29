#!/usr/bin/env python3
"""Places the Phone Test 03 soundtrack (art/music_pt03/*.mp3, delivered by tools/music_pt03.py, owner approved) in
assets/audio/music/<name>.ogg: levelled, and made loopable where the game loops it. Nobody has listened to any of it.

    python3 tools/sfx_music.py [build] [name ...]     # default: all six; prints the loop and level numbers
    python3 tools/sfx_music.py measure [name ...]      # the seams and levels of what is installed

How a cue loops (Sfx: AudioStreamOggVorbis.loop on; Sfx.MUSIC_LOOP_FROM gives the loop_offset): the file plays from
its start once (the intro is heard once), and at its end goes back to loop_offset A, so the body [A, end] repeats.
The end B is chosen so that the music just after B in the delivered piece is as much like the music just after A as
anywhere in the piece (a search over every pair of 11.6 ms frames: cosine similarity of the chroma, the pitch-class
content, and Pearson correlation of the onset strength, the rhythm, over 1 s before to 3 s after each point; and the loudness
of the 2 s after each point). The pair is then aligned to the sample by cross-correlating the waveforms, and the file's
last XF seconds are crossfaded (equal power) from the music before B into the music before A, so the last sample
leads straight on to sample A. Cues that must not loop hard (they end) are left whole, with their silent tail cut.

Seam check (`measure`, and printed after each build): the join end -> A against every other point of the file, as in
tools/sfx_loops.py (sample step, high band burst, level and colour of 250 ms either side).

Levels: integrated loudness (ffmpeg ebur128, EBU R128) set to TARGET by a plain gain (no compression), true peak kept
under -1.5 dBTP. The set-piece cues (title theme, boss) sit at -16 LUFS, as the old generated cues were meant to;
the cues that play under frequent dialogue (awakening, the walk, the sanctuary, the elegy) 2 dB lower, so that with
the 9 dB duck in Story the words stay at least 10 dB over the music (docs/pt03/audio.md has the arithmetic and the
measured margins). Encoded as Ogg Vorbis q6, 44.1 kHz stereo.
"""
import os, subprocess, sys, wave
import numpy as np
from scipy.signal import fftconvolve

R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = R + "/art/music_pt03"
OUT = R + "/assets/audio/music"
SR = 44100
HOP = 512
# name -> loop: None (plays once) or (A search range s, B search range s, crossfade s, minimum body s); target LUFS
CUES = {
	"theme": ("whole", -16.0),
	"explore_courtyard": (((15, 50), (80, 113), 1.0, 50), -18.0),
	"boss_ashen_sentinel": (((20, 50), (100, 115), 0.35, 55), -16.0),
	"hub": (((5, 30), (55, 78), 1.5, 40), -18.0),
	"awakening": (None, -18.0),
	"aftermath": (None, -18.0),
	# Generation I's throne fights (prologue.gd asks for boss_forgotten_monarch, else the old synthesised `final`)
	"boss_forgotten_monarch": (((8, 40), (78, 100), 0.6, 45), -16.0),
}
SRCNAME = {"boss_forgotten_monarch": "gen1_throne"}
# the three fight stings (owner approved, 2026-11-29): delivered at 10 s, cut to the length asked of each with a 0.6 s
# fade, levelled to -18 LUFS, and put among the effects (assets/audio/sfx/<name>.wav, played by Sfx.sting)
STINGS = {"sting_fight": 4.0, "sting_victory": 8.0, "sting_defeat": 6.0}


def decode(path):
	raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"],
		capture_output=True, check=True).stdout
	return np.frombuffer(raw, dtype="<f4").reshape(-1, 2).astype(np.float64)


def lufs(a):
	tmp = "/tmp/sfx_music_lufs.wav"
	wr(tmp, a)
	out = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", tmp, "-af", "ebur128=peak=true", "-f", "null", "-"],
		capture_output=True, text=True).stderr
	os.remove(tmp)
	tail = out[out.rfind("Summary:"):]
	i = float(tail.split("I:")[1].split("LUFS")[0])
	tp = float(tail.split("Peak:")[1].split("dBFS")[0])
	return i, tp


def wr(p, a):
	w = wave.open(p, "wb")
	w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
	w.writeframes((np.clip(a, -1, 1) * 32767).round().astype("<i2").tobytes())
	w.close()


def features(m):
	n = 4096
	win = np.hanning(n)
	frames = (len(m) - n) // HOP
	idx = np.arange(n)[None, :] + HOP * np.arange(frames)[:, None]
	spec = np.abs(np.fft.rfft(m[idx] * win, axis=1))
	f = np.fft.rfftfreq(n, 1.0 / SR)
	band = (f > 55) & (f < 4200)
	pc = (np.round(12 * np.log2(f[band] / 440.0)).astype(int) + 9) % 12
	chroma = np.zeros((frames, 12))
	for k in range(12):
		chroma[:, k] = spec[:, band][:, pc == k].sum(1)
	chroma /= np.linalg.norm(chroma, axis=1, keepdims=True) + 1e-12
	logs = np.log1p(spec[:, f < 8000] * 10)
	onset = np.maximum(0, np.diff(logs, axis=0, prepend=logs[:1])).sum(1)
	onset = (onset - onset.mean()) / (onset.std() + 1e-12)
	rms = 20 * np.log10(np.sqrt(np.mean(m[idx[:, ::8]] ** 2, axis=1)) + 1e-9)
	return chroma, onset, rms


def find_loop(a, ar, br, minbody):
	m = a.mean(1)
	ch, on, rms = features(m)
	fps = SR / HOP
	fa = np.arange(int(ar[0] * fps), int(ar[1] * fps))
	fb = np.arange(int(br[0] * fps), int(br[1] * fps))
	w1, w2 = int(1.0 * fps), int(3.0 * fps)
	L = w1 + w2
	M = ch[fa[0] - w1:fa[-1] + w2] @ ch[fb[0] - w1:fb[-1] + w2].T
	oa, ob = on[fa[0] - w1:fa[-1] + w2], on[fb[0] - w1:fb[-1] + w2]
	k = np.eye(L)
	Sm = fftconvolve(M, k, mode="valid") / L
	# rhythm: the Pearson correlation of the onset strength over the same windows (normalised in each window, so a
	# loud passage does not score for being loud: what scores is the beats falling at the same places)
	Sxy = fftconvolve(np.outer(oa, ob), k, mode="valid") / L
	box = np.ones(L) / L
	ma, mb = np.convolve(oa, box, "valid"), np.convolve(ob, box, "valid")
	va = np.maximum(np.convolve(oa * oa, box, "valid") - ma ** 2, 1e-9)
	vb = np.maximum(np.convolve(ob * ob, box, "valid") - mb ** 2, 1e-9)
	So = (Sxy - np.outer(ma, mb)) / np.sqrt(np.outer(va, vb))
	S = Sm + 0.5 * So
	S = S[:len(fa), :len(fb)]
	# loudness of the 2 s after each point must match
	l2 = np.convolve(rms, np.ones(int(2 * fps)) / int(2 * fps), "full")[int(2 * fps) - 1:]
	S -= 0.04 * np.abs(l2[fa][:, None] - l2[fb][None, :])
	body = (fb[None, :] - fa[:, None]) / fps
	S[body < minbody] = -9
	i, j = np.unravel_index(np.argmax(S), S.shape)
	A, B = int(fa[i]) * HOP, int(fb[j]) * HOP
	# to the sample: the lag that best lines B's next 300 ms up on A's
	seg = int(0.3 * SR)
	best, lag = -1e9, 0
	ref = m[A:A + seg]
	for d in range(-HOP, HOP + 1):
		c = float(np.dot(ref, m[B + d:B + d + seg]))
		if c > best:
			best, lag = c, d
	B += lag
	return A, B, float(S[i, j]), float(Sm[i, j]), float(So[i, j]), float(np.dot(ref, m[B:B + seg]) / (np.linalg.norm(ref) * np.linalg.norm(m[B:B + seg]) + 1e-12))


def make_loop(a, A, B, xf):
	k = int(xf * SR)
	assert A >= k
	t = (np.arange(k) + 0.5) / k
	fin, fout = np.sin(0.5 * np.pi * t)[:, None], np.cos(0.5 * np.pi * t)[:, None]
	out = a[:B].copy()
	out[B - k:B] = a[B - k:B] * fout + a[A - k:A] * fin
	return out


def trim_silence(a, db=-60.0):
	m = np.abs(a).max(1)
	h = SR // 100
	env = np.array([m[i:i + h].max() for i in range(0, len(m), h)])
	loud = np.where(20 * np.log10(env + 1e-12) > db)[0]
	s, e = loud[0] * h, min(len(a), (loud[-1] + 1) * h)
	out = a[s:e].copy()
	f = int(0.005 * SR)
	out[:f] *= np.linspace(0, 1, f)[:, None]
	out[-int(0.05 * SR):] *= np.linspace(1, 0, int(0.05 * SR))[:, None]
	return out, s / SR, (len(a) - e) / SR


def seam(a, A):
	"""The join end -> A, against the rest of the file (see tools/sfx_loops.py)."""
	from scipy.signal import butter, sosfilt
	m = a.mean(1)
	j = np.concatenate([m[-SR:], m[A:A + SR]])
	d = np.abs(np.diff(m))
	step = abs(m[A] - m[-1])
	sos = butter(4, 4000, "highpass", fs=SR, output="sos")
	hf = sosfilt(sos, j)
	w = int(0.003 * SR)
	eh = 10 * np.log10(np.array([np.mean(hf[i:i + w] ** 2) for i in range(0, len(j) - w, w)]) + 1e-20)
	hfall = sosfilt(sos, m)
	ea = 10 * np.log10(np.array([np.mean(hfall[i:i + w] ** 2) for i in range(SR, len(m) - w, w)]) + 1e-20)
	q = int(0.25 * SR)
	lv = 20 * np.log10(np.sqrt(np.mean(m[A:A + q] ** 2)) / np.sqrt(np.mean(m[-q:] ** 2)))
	blocks = [20 * np.log10(np.sqrt(np.mean(m[i:i + q] ** 2)) + 1e-12) for i in range(A, len(m) - q, q)]
	return {"step": step, "step_median": float(np.median(d)), "step_p999": float(np.percentile(d, 99.9)),
		"hf_db": float(eh[len(eh) // 2 - 2:len(eh) // 2 + 2].max() - np.median(ea)), "hf_p999": float(np.percentile(ea, 99.9) - np.median(ea)),
		"level_db": float(lv), "level_p95": float(np.percentile(np.abs(np.diff(blocks)), 95))}


def show_seam(name, a, A):
	s = seam(a, A)
	print("  seam %-20s end %.3f s -> %.3f s: step %.4f (median step %.4f, p99.9 %.4f); high band %+.1f dB over median (p99.9 %+.1f);"
		" level %+.2f dB (p95 of 250 ms steps %.2f)" % (name, len(a) / SR, A / SR, s["step"], s["step_median"], s["step_p999"],
		s["hf_db"], s["hf_p999"], s["level_db"], s["level_p95"]))


def build(name):
	loop, target = CUES[name]
	a = decode(SRC + "/%s.mp3" % SRCNAME.get(name, name))
	i0, tp0 = lufs(a)
	note = ""
	A = 0
	if loop is None:
		a, s0, s1 = trim_silence(a)
		note = "plays once (silent head %.2f s and tail %.2f s cut)" % (s0, s1)
	elif loop == "whole":
		a, s0, s1 = trim_silence(a, -54.0)
		note = "loops as a whole piece: its quiet ending goes back to its quiet start (silent head %.2f s, tail %.2f s cut)" % (s0, s1)
	else:
		ar, br, xf, minbody = loop
		h0 = int(np.argmax(20 * np.log10(np.abs(a).max(1) + 1e-12) > -60.0))     # silent head cut (the boss cue opened on 0.44 s of it)
		a = a[h0:].copy()
		a[:int(0.005 * SR)] *= np.linspace(0, 1, int(0.005 * SR))[:, None]
		A, B, S, Sm, So, c = find_loop(a, ar, br, minbody)
		a = make_loop(a, A, B, xf)
		note = "silent head %.2f s cut; intro 0-%.2f s once, then loops %.2f-%.2f s (%.1f s body); match score %.3f (chroma %.3f, rhythm %.3f, waveform corr %.2f), crossfade %.2f s" % (
			h0 / SR, A / SR, A / SR, B / SR, (B - A) / SR, S, Sm, So, c, xf)
	g = target - i0
	a = a * 10 ** (g / 20)
	i1, tp1 = lufs(a)
	if tp1 > -1.5:
		a *= 10 ** ((-1.5 - tp1) / 20)
		i1, tp1 = lufs(a)
	tmp = "/tmp/sfx_music_%s.wav" % name
	wr(tmp, a)
	subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "6", OUT + "/%s.ogg" % name], check=True)
	os.remove(tmp)
	b = decode(OUT + "/%s.ogg" % name)
	i2, tp2 = lufs(b)
	print("%-20s delivered %.1f LUFS (peak %.1f) -> %.1f LUFS, true peak %.1f dBTP; %.2f s; %s; loop_offset %.4f" % (
		name, i0, tp0, i2, tp2, len(b) / SR, note, A / SR))
	if loop is not None:
		show_seam(name, b, A)
	return A / SR


def stings():
	for name, secs in STINGS.items():
		a = decode(SRC + "/%s.mp3" % name)
		a, s0, _ = trim_silence(a)
		n = min(len(a), int(secs * SR))
		a = a[:n].copy()
		f = int(0.6 * SR)
		a[n - f:] *= (0.5 + 0.5 * np.cos(np.linspace(0, np.pi, f)))[:, None]
		i0, _ = lufs(a)
		a *= 10 ** ((-18.0 - i0) / 20)
		i1, tp1 = lufs(a)
		if tp1 > -1.5:
			a *= 10 ** ((-1.5 - tp1) / 20)
			i1, tp1 = lufs(a)
		wr(R + "/assets/audio/sfx/%s.wav" % name, a)
		print("%-14s %.2f s (head %.2f s cut), %.1f LUFS, true peak %.1f dBTP" % (name, n / SR, s0, i1, tp1))


if __name__ == "__main__":
	if sys.argv[1:2] == ["stings"]:
		stings()
		sys.exit(0)
	args = sys.argv[1:]
	mode = "build"
	if args and args[0] in ("build", "measure"):
		mode = args.pop(0)
	offs = {}
	for nm in args or list(CUES):
		if mode == "build":
			offs[nm] = build(nm)
		else:
			b = decode(OUT + "/%s.ogg" % nm)
			print(nm, "%.1f LUFS" % lufs(b)[0])
	if offs:
		print("Sfx.MUSIC_LOOP_FROM:", {k: round(v, 4) for k, v in offs.items() if CUES[k][0] not in (None,)})
