#!/usr/bin/env python3
"""Checks a loop's seam in what Godot actually played: a capture of the mix (Godot's movie writer, 48 kHz, with only
the loop playing, written by the probe in docs/pt03/audio.md) is lined up against the decoded file and every pass of
the seam is measured like tools/sfx_loops.py measures a file (high-band burst, level and colour jump), next to the same
measures at every other point of the capture.
    python3 tools/sfx_loopcap.py <capture.wav|.avi> <loop.ogg>"""
import subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, resample_poly

def dec(path, sr):
	raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-f", "f32le", "-ac", "1", "-ar", str(sr), "-"],
		capture_output=True, check=True).stdout
	return np.frombuffer(raw, dtype="<f4").astype(np.float64)

cap, ref = dec(sys.argv[1], 48000), dec(sys.argv[2], 48000)
L = len(ref)
# where the file's first second sits in the capture
seg = ref[:48000]
best, off = -1, 0
c = np.correlate(cap[:96000], seg, "valid")
off = int(np.argmax(c))
print("loop %.4f s at 48 kHz, starts %.1f ms into the capture" % (L / 48000, off / 48))
sos = butter(4, 4000, "highpass", fs=48000, output="sos")
hf = sosfilt(sos, cap)
w = int(0.003 * 48000)
e = np.array([10 * np.log10(np.mean(hf[i:i + w] ** 2) + 1e-20) for i in range(0, len(cap) - w, w)])
med, p999 = np.median(e[20:]), np.percentile(e[20:], 99.9)
q = 12000
blocks = np.array([20 * np.log10(np.sqrt(np.mean(cap[i:i + q] ** 2)) + 1e-12) for i in range(off, len(cap) - q, q)])
lvl95 = np.percentile(np.abs(np.diff(blocks)), 95)
k = 1
while off + k * L + q < len(cap):
	s = off + k * L
	wi = s // w
	hfs = e[wi - 2:wi + 3].max() - med
	lv = 20 * np.log10(np.sqrt(np.mean(cap[s:s + q] ** 2)) / np.sqrt(np.mean(cap[s - q:s] ** 2)))
	# does the capture match the file across the seam (a gap or a skip in the playback would not)
	err = cap[s - 4800:s + 4800] - np.concatenate([ref[-4800:], ref[:4800]])
	snr = 10 * np.log10(np.mean(cap[s - 4800:s + 4800] ** 2) / (np.mean(err ** 2) + 1e-20))
	print("seam %d at %.3f s: high band %+5.1f dB over median (file p99.9 %+5.1f), level %+5.2f dB (p95 of 250 ms steps %.2f), "
		"capture vs file across the seam %.1f dB SNR" % (k, s / 48000, hfs, p999 - med, lv, lvl95, snr))
	k += 1
