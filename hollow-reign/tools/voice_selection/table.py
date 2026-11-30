#!/usr/bin/env python3
"""Aggregate files.json per candidate -> summary.json and a markdown table on stdout."""
import json, sys
import numpy as np
inv = json.load(open(sys.argv[1]))
res = json.load(open(sys.argv[2]))
role = sys.argv[3] if len(sys.argv) > 3 else None
rows = []
for c in inv:
    ms = [res[f] for f in c["files"] if f in res and "error" not in res[f]]
    if not ms:
        continue
    med = lambda k: (float(np.median([m[k] for m in ms if m.get(k) is not None])) if any(m.get(k) is not None for m in ms) else None)
    span = sum(m["span_s"] for m in ms)
    voiced = sum(m["voiced_s"] for m in ms)
    allp = [p[1] for m in ms for p in m["pauses"]]
    longp = [lp for m in ms for lp in m["long_pauses"]]
    abrupt = sum(1 for m in ms if m["tail_db"] > m["speech_db"] - 20 or m["head_db"] > m["speech_db"] - 20)
    f0s = [m for m in ms if m.get("f0_med")]
    # spread of median pitch across takes (emotional movement between lines), semitones
    between = float(12 * np.log2(np.percentile([m["f0_med"] for m in f0s], 90) / np.percentile([m["f0_med"] for m in f0s], 10))) if len(f0s) >= 3 else None
    lufs = [m["lufs"] for m in ms]
    rows.append(dict(id=c["id"], role=c["role"], group=c["group"], label=c["label"], n=len(ms), note=c["note"],
        files=c["files"], dur=round(sum(m["dur"] for m in ms), 1),
        f0=med("f0_med"), range_st=med("range_st"), sd_st=med("sd_st"), between_st=between,
        rate=med("rate_sps"), artic=med("artic_sps"),
        pause_frac=round(1 - voiced / span, 2) if span else None,
        pause_med=round(float(np.median(allp)), 2) if allp else 0.0, pause_max=round(max(allp), 2) if allp else 0.0,
        long_per_min=round(len(longp) / (span / 60), 1) if span else None,
        long_mid=sum(1 for lp in longp if not lp["after_punct"]),
        lufs=round(float(np.median(lufs)), 1), lufs_spread=round(max(lufs) - min(lufs), 1),
        lra=med("lra"), tp=round(max(m["true_peak"] for m in ms), 1),
        clipped=sum(m["clipped"] for m in ms), flat_runs=sum(m["flat_runs"] for m in ms),
        floor=med("floor_db"), snr=med("snr_db"), abrupt=abrupt,
        logprob=med("avg_logprob"), lowconf=sum(len(m["low_conf_words"]) for m in ms),
        words=sum(m["words"] for m in ms), text=ms[0]["text"]))
json.dump(rows, open("summary.json", "w"), indent=1)
f = lambda v, d=1: "-" if v is None else ("%.*f" % (d, v))
print("| Candidate | Round | Takes | f0 med Hz | Range st (p10-p90) | Spread st | Between-take st | Syll/s | Artic. syll/s | Pause frac | Max pause s | Long pauses/min (mid-sentence) | LUFS | LRA | Peak dBTP | Clipped | Floor dB | SNR dB | Edge cuts | ASR logprob |")
print("|" + "---|" * 20)
for r in rows:
    if role and r["role"] != role:
        continue
    print("| %s | %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s (%d) | %s | %s | %s | %d | %s | %s | %d | %s |" % (
        r["label"], r["group"], r["n"], f(r["f0"], 0), f(r["range_st"]), f(r["sd_st"]), f(r["between_st"]), f(r["rate"], 2),
        f(r["artic"], 2), f(r["pause_frac"], 2), f(r["pause_max"], 2), f(r["long_per_min"]), r["long_mid"], f(r["lufs"]), f(r["lra"]),
        f(r["tp"]), r["clipped"], f(r["floor"], 0), f(r["snr"], 0), r["abrupt"], f(r["logprob"], 2)))
