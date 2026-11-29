#!/usr/bin/env python3
"""Technical repair of the recorded voice lines (docs/VOICE_AND_SOUND_RESEARCH.md, section 0 and 4), no new recording:
an 80 Hz (men) / 110 Hz (women) 24 dB/octave high-pass for the pitch-shift rumble, a presence lift at 3 kHz (more on
lines that measure dull), a light de-esser on Orren, then the loudness level again (-18.4 LUFS, true peak under -1.5).
Measures each line full-band and through a 300 Hz high-pass ("phone sim") before and after, prints the spread.
Usage: tools/vo_repair.py [--dry] [file ...]   (files in assets/audio/vo; default all .ogg)"""
import glob, json, os, re, subprocess, sys
VO = "assets/audio/vo"
DRY = "--dry" in sys.argv
D = json.load(open("data/dialogue.json"))["lines"]
FEMALE_SPK = {"lyra", "widow", "kept_f", "heir_f", "forebear_f"}
def speaker(f):
    b = os.path.basename(f)[:-4]
    lid = re.sub(r"_(m|f)$", "", b)
    return D.get(lid, {}).get("speaker", ""), b
def lufs(path, pre=""):
    af = (pre + "," if pre else "") + "ebur128=peak=true"
    out = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", af, "-f", "null", "-"], capture_output=True, text=True).stderr
    t = out[out.rfind("Summary:"):]
    try:
        return float(t.split("I:")[1].split("LUFS")[0]), float(t.split("Peak:")[1].split("dBFS")[0])
    except Exception:
        return -70.0, -70.0
def band(path, lo, hi):
    o = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", "highpass=f=%d,lowpass=f=%d,volumedetect" % (lo, hi), "-f", "null", "-"], capture_output=True, text=True).stderr
    m = re.search(r"mean_volume: (-?[\d.]+)", o)
    return float(m.group(1)) if m else -90.0
def mean(path):
    o = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", "volumedetect", "-f", "null", "-"], capture_output=True, text=True).stderr
    m = re.search(r"mean_volume: (-?[\d.]+)", o)
    return float(m.group(1)) if m else -90.0
PHONE = "highpass=f=300:poles=2,highpass=f=300:poles=2"
files = [a for a in sys.argv[1:] if not a.startswith("--")] or sorted(glob.glob(VO + "/*.ogg"))
before, after = [], []
for f in files:
    f = f if f.startswith(VO) else os.path.join(VO, f)
    spk, b = speaker(f)
    fem = b.endswith("_f") or spk in FEMALE_SPK
    i0, _ = lufs(f); p0, _ = lufs(f, PHONE)
    if i0 < -60:
        continue
    before.append(p0)
    dull = band(f, 2000, 5000) - mean(f)          # dB of the 2-5 kHz band against the whole
    lift = 4.0 if dull < -15 else 2.5
    chain = ["highpass=f=%d:poles=2,highpass=f=%d:poles=2" % ((110, 110) if fem else (80, 80)),
             "equalizer=f=3000:t=q:w=0.9:g=%.1f" % lift, "treble=g=1.0:f=10000"]
    if spk == "orren":
        chain.append("deesser=i=0.35:m=0.5:f=0.5")
    tmp = f + ".tmp.wav"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f, "-af", ",".join(chain), "-ar", "44100", tmp], check=True)
    i1, pk = lufs(tmp)
    g = -18.4 - i1
    out = tmp if DRY else f
    if not DRY:
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-af", "volume=%.2fdB,alimiter=limit=%.4f:level=false:attack=3:release=60" % (g, 10 ** (-1.5 / 20)),
                        "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "5", f], check=True)
        os.remove(tmp)
        p1, _ = lufs(f, PHONE)
    else:
        p1 = lufs(tmp, PHONE)[0] + g
        os.remove(tmp)
    after.append(p1)
    print("%-34s %-9s dull %5.1f lift %.1f  phone %6.1f -> %6.1f" % (b, spk or "?", dull, lift, p0, p1), flush=True)
if before:
    print("phone-sim LUFS spread: before %.1f..%.1f (%.1f dB), after %.1f..%.1f (%.1f dB), %d files" % (
        min(before), max(before), max(before) - min(before), min(after), max(after), max(after) - min(after), len(after)))
