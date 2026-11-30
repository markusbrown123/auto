#!/usr/bin/env python3
"""Measure every file in inventory.json with local tools only (ffmpeg, numpy, librosa, faster-whisper base.en on CPU).
Writes per-file metrics to files.json (resumable)."""
import json, os, re, subprocess, sys
import numpy as np
import librosa
R = "/home/user/auto/hollow-reign/"
inv = json.load(open(sys.argv[1]))
OUT = sys.argv[2]
res = json.load(open(OUT)) if os.path.exists(OUT) else {}
SR = 16000

from faster_whisper import WhisperModel
wm = WhisperModel("base.en", device="cpu", compute_type="int8", cpu_threads=4)

def decode(path, sr):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()

def ebur(path):
    e = subprocess.run(["ffmpeg", "-nostats", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    s = e[e.rfind("Summary:"):]
    g = lambda k: float(re.search(k + r":\s+(-?[\d.]+|-inf)", s).group(1).replace("-inf", "-120"))
    return g("I"), g("LRA"), g("Peak")

def syllables(word):
    w = re.sub(r"[^a-z]", "", word.lower())
    if not w:
        return 0
    n = len(re.findall(r"[aeiouy]+", w))
    if w.endswith("e") and not w.endswith(("le", "ee")) and n > 1:
        n -= 1
    return max(1, n)

def measure(path):
    full = R + path
    x48 = decode(full, 48000)
    peak = float(np.max(np.abs(x48))) if len(x48) else 0
    clip = int(np.sum(np.abs(x48) >= 0.999))
    # flat-topped runs (3+ consecutive samples at |x|>=0.98)
    hot = np.abs(x48) >= 0.98
    runs = 0
    if hot.any():
        d = np.diff(np.concatenate([[0], hot.astype(int), [0]]))
        st, en = np.where(d == 1)[0], np.where(d == -1)[0]
        runs = int(np.sum((en - st) >= 3))
    I, LRA, TP = ebur(full)
    x = decode(full, SR)
    dur = len(x) / SR
    # frame energy, 20 ms
    fl = int(0.02 * SR)
    nf = len(x) // fl
    fr = x[:nf * fl].reshape(nf, fl)
    rms = np.sqrt(np.mean(fr ** 2, axis=1) + 1e-12)
    db = 20 * np.log10(rms + 1e-12)
    digital = db < -90
    live = db[~digital]
    floor = float(np.percentile(live, 5)) if len(live) else -120.0
    top = float(np.percentile(db, 95))
    thr = max(top - 35, floor + 10)
    sp = db > thr
    idx = np.where(sp)[0]
    first, last = (idx[0], idx[-1]) if len(idx) else (0, nf - 1)
    speech_db = float(np.median(db[sp])) if sp.any() else -120
    # pauses: non-speech runs >= 150 ms between first and last speech frame
    pauses = []
    run = 0
    for i in range(first, last + 1):
        if not sp[i]:
            run += 1
        else:
            if run * 0.02 >= 0.15:
                pauses.append(((i - run) * 0.02, run * 0.02))
            run = 0
    span = (last - first + 1) * 0.02
    voiced_time = float(np.sum(sp[first:last + 1])) * 0.02
    # abrupt edges: energy of the first/last 30 ms of the file and of the speech, relative to speech median
    head_db = float(np.max(db[:2])) if nf >= 2 else -120
    tail_db = float(np.max(db[-2:])) if nf >= 2 else -120
    lead = first * 0.02
    trail = (nf - 1 - last) * 0.02
    # pitch
    f0, vflag, vprob = librosa.pyin(x, fmin=55, fmax=420, sr=SR, frame_length=1024, hop_length=160)
    f = f0[vflag & np.isfinite(f0)]
    if len(f) > 20:
        p10, p50, p90 = np.percentile(f, [10, 50, 90])
        st = 12 * np.log2(f / p50)
        pitch = dict(f0_med=float(p50), f0_p10=float(p10), f0_p90=float(p90),
                     range_st=float(12 * np.log2(p90 / p10)), sd_st=float(1.4826*np.median(np.abs(st))), voiced_frac=float(len(f) / len(f0)))
    else:
        pitch = dict(f0_med=None)
    # transcript with word timings
    segs, info = wm.transcribe(x, language="en", word_timestamps=True, beam_size=5, vad_filter=False)
    words, text, lp = [], [], []
    for s in segs:
        text.append(s.text.strip())
        lp.append(s.avg_logprob)
        for w in (s.words or []):
            words.append((w.start, w.end, w.word.strip(), w.probability))
    syl = sum(syllables(w[2]) for w in words)
    lowp = [w[2] for w in words if w[3] < 0.5]
    # classify long pauses: mid-sentence if the word before it has no end punctuation
    long_mid = []
    for (ps, pl) in pauses:
        if pl < 0.7:
            continue
        before = [w for w in words if w[1] <= ps + 0.15]
        punct = bool(before) and bool(re.search(r"[.?!,;:…-]$", before[-1][2]))
        long_mid.append(dict(at=round(ps, 2), len=round(pl, 2), after_punct=punct))
    return dict(dur=round(dur, 2), lufs=I, lra=LRA, true_peak=TP, sample_peak_db=round(20 * np.log10(peak + 1e-12), 2),
                clipped=clip, flat_runs=runs, floor_db=round(floor, 1), speech_db=round(speech_db, 1),
                snr_db=round(speech_db - floor, 1), digital_silence_frac=round(float(np.mean(digital)), 3),
                lead_s=round(lead, 2), trail_s=round(trail, 2), head_db=round(head_db, 1), tail_db=round(tail_db, 1),
                span_s=round(span, 2), voiced_s=round(voiced_time, 2),
                pauses=[(round(a, 2), round(b, 2)) for a, b in pauses], long_pauses=long_mid,
                words=len(words), syllables=syl,
                rate_sps=round(syl / span, 2) if span > 0 else None,
                artic_sps=round(syl / voiced_time, 2) if voiced_time > 0 else None,
                text=" ".join(text), avg_logprob=round(float(np.mean(lp)), 3) if lp else None, low_conf_words=lowp,
                **{k: (round(v, 2) if isinstance(v, float) else v) for k, v in pitch.items()})

todo = [f for c in inv for f in c["files"] if f not in res]
print(len(todo), "to measure", flush=True)
for n, f in enumerate(todo):
    try:
        res[f] = measure(f)
    except Exception as e:
        res[f] = dict(error=repr(e))
    if n % 10 == 9:
        json.dump(res, open(OUT, "w"), indent=0)
        print(n + 1, flush=True)
json.dump(res, open(OUT, "w"), indent=0)
print("done")
