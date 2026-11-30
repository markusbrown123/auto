#!/usr/bin/env python3
"""Build a listening reel from existing audition files only (no generation).
  reel.py out.m4a gap_s seg1.mp3 [seg2.mp3 | --gap=4 ...]
Each segment is trimmed of leading/trailing digital silence, normalised to -16 LUFS on its own (so no candidate wins
by being louder), joined with silent gaps, and the whole reel is normalised to -16 LUFS, true peak -1.5 dBTP,
mono 48 kHz AAC. Prints each segment's start time."""
import json, os, re, subprocess, sys, tempfile
R = "/home/user/auto/hollow-reign/"
out, gap = sys.argv[1], float(sys.argv[2])
tmp = tempfile.mkdtemp(dir=os.path.dirname(os.path.abspath(__file__)))

def run(*a):
    return subprocess.run(a, capture_output=True, text=True, check=True)

def loudnorm(src, dst, extra=""):
    # two-pass loudnorm, linear where possible
    af1 = extra + "loudnorm=I=-16:TP=-1.5:LRA=20:print_format=json"
    e = subprocess.run(["ffmpeg", "-nostats", "-i", src, "-af", af1, "-f", "null", "-"], capture_output=True, text=True).stderr
    m = json.loads(e[e.rfind("{"):e.rfind("}") + 1])
    af2 = extra + ("loudnorm=I=-16:TP=-1.5:LRA=20:measured_I=%s:measured_TP=%s:measured_LRA=%s:measured_thresh=%s:"
                   "offset=%s:linear=true" % (m["input_i"], m["input_tp"], m["input_lra"], m["input_thresh"], m["target_offset"]))
    run("ffmpeg", "-y", "-v", "error", "-i", src, "-af", af2 + ",aresample=48000", "-ac", "1", "-c:a", "pcm_s16le", dst)

parts, t, log = [], 0.0, []
g = gap
for i, a in enumerate(sys.argv[3:]):
    if a.startswith("--gap="):
        g = float(a.split("=")[1])
        continue
    seg = os.path.join(tmp, "s%03d.wav" % i)
    trim = "silenceremove=start_periods=1:start_threshold=-70dB,areverse,silenceremove=start_periods=1:start_threshold=-70dB,afade=t=in:d=0.015,areverse,afade=t=in:d=0.01,"
    loudnorm(R + a if not a.startswith("/") else a, seg, extra="aformat=channel_layouts=mono," + trim)
    d = float(run("ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", seg).stdout)
    if parts:
        sil = os.path.join(tmp, "g%03d.wav" % i)
        run("ffmpeg", "-y", "-v", "error", "-f", "lavfi", "-i", "anullsrc=r=48000:cl=mono", "-t", str(g), "-c:a", "pcm_s16le", sil)
        parts.append(sil)
        t += g
        g = gap
    log.append((round(t, 1), a, round(d, 1)))
    parts.append(seg)
    t += d
lst = os.path.join(tmp, "list.txt")
open(lst, "w").write("".join("file '%s'\n" % p for p in parts))
cat = os.path.join(tmp, "cat.wav")
run("ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", lst, "-c:a", "pcm_s16le", cat)
fin = os.path.join(tmp, "fin.wav")
loudnorm(cat, fin)
run("ffmpeg", "-y", "-v", "error", "-i", fin, "-af", "alimiter=limit=0.75:attack=1:release=50:level=false", "-ac", "1", "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", out)
for row in log:
    m, s = divmod(row[0], 60)
    print("%d:%04.1f  %5.1fs  %s" % (m, s, row[2], row[1]))
print("total %.1fs" % t)
