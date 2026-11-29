#!/usr/bin/env python3
"""Checks a loop's seam in what Godot actually played: a capture of the mix (Godot's movie writer, 48 kHz) with only the
loop playing, started at --from seconds into the file, looping back to --off (the stream's loop_offset). The capture
is lined up against the decoded file and each pass of the seam is measured: high-band (over 4 kHz) burst in 3 ms
windows against the capture's median, level of the 250 ms after against the 250 ms before, and how closely the capture
follows the file across the seam (SNR of capture against the expected samples, next to the same figure 1 s earlier:
a gap, a skip or a click in the playback would show as a drop at the seam only).
    python3 tools/sfx_loopcap.py <capture.avi|.wav> <loop.ogg> [--from=S] [--off=S]
The capture is made with tools/sfx_loopprobe.gd (its header has the command)."""
import subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt

FS = 48000


def dec(path):
	raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-f", "f32le", "-ac", "1", "-ar", str(FS), "-"],
		capture_output=True, check=True).stdout
	return np.frombuffer(raw, dtype="<f4").astype(np.float64)


args = [a for a in sys.argv[1:] if not a.startswith("--")]
opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
cap, ref = dec(args[0]), dec(args[1])
f0, off = int(float(opt.get("from", 0)) * FS), int(float(opt.get("off", 0)) * FS)
L = len(ref)
seg = ref[f0:f0 + FS // 2]
c = np.correlate(cap[:FS], seg, "valid")
start = int(np.argmax(c))
print("file %.3f s, capture starts at %.3f s of it, found %.1f ms into the capture; loops to %.4f s" % (L / FS, f0 / FS, start / FS * 1000, off / FS))
sos = butter(4, 4000, "highpass", fs=FS, output="sos")
hf = sosfilt(sos, cap)
w = int(0.003 * FS)
e = np.array([10 * np.log10(np.mean(hf[i:i + w] ** 2) + 1e-20) for i in range(0, len(cap) - w, w)])
med, p999 = np.median(e[20:]), np.percentile(e[20:], 99.9)
q = FS // 4
s = start + (L - f0)
k = 1
while s + q < len(cap):
	wi = s // w
	hfs = e[wi - 2:wi + 3].max() - med
	lv = 20 * np.log10(np.sqrt(np.mean(cap[s:s + q] ** 2)) / max(np.sqrt(np.mean(cap[s - q:s] ** 2)), 1e-9))
	exp = np.concatenate([ref[-4800:], ref[off:off + 4800]])
	got = cap[s - 4800:s + 4800]
	g = np.dot(got, exp) / max(np.dot(exp, exp), 1e-20)
	snr = 10 * np.log10(np.mean(got ** 2) / (np.mean((got - g * exp) ** 2) + 1e-20))
	# the same 200 ms comparison one second before the seam
	pos = L - FS - 4800
	exp2, got2 = ref[pos:pos + 9600], cap[s - FS - 4800:s - FS + 4800]
	g2 = np.dot(got2, exp2) / max(np.dot(exp2, exp2), 1e-20)
	snr2 = 10 * np.log10(np.mean(got2 ** 2) / (np.mean((got2 - g2 * exp2) ** 2) + 1e-20))
	print("seam %d at %.3f s of the capture: high band %+5.1f dB over median (capture p99.9 %+5.1f); level %+5.2f dB; "
		"capture follows the file across the seam at %.1f dB SNR (%.1f dB one second earlier)" % (k, s / FS, hfs, p999 - med, lv, snr, snr2))
	s += L - off
	k += 1
