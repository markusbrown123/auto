#!/usr/bin/env python3
"""Abrupt-cut check: level of the loudest 10 ms block in the last and first 30 ms of sound (ignoring digital silence padding) relative to the
take's median speech level. A take that ends within 25 dB of its speech level has been cut off mid-sound."""
import json, subprocess, sys
import numpy as np
R = "/home/user/auto/hollow-reign/"
inv = json.load(open(sys.argv[1])); res = json.load(open(sys.argv[2]))
out = {}
for c in inv:
    for f in c["files"]:
        x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", R + f, "-ac", "1", "-ar", "48000", "-f", "f32le", "-"],
                                         capture_output=True).stdout, dtype=np.float32)
        nz = np.where(np.abs(x) > 10 ** (-80 / 20))[0]   # strip digital-silence padding
        if len(nz) == 0:
            continue
        y = x[nz[0]:nz[-1] + 1]
        w = 480
        lv = lambda a: 20 * np.log10(np.sqrt(np.mean(a ** 2)) + 1e-9)
        sp = res.get(f, {}).get("speech_db", -20)
        out[f] = dict(tail_rel=round(float(max(lv(y[-(k+1)*w:len(y)-k*w]) for k in range(3)) - sp), 1), head_rel=round(float(max(lv(y[k*w:(k+1)*w]) for k in range(3)) - sp), 1),
                      pad_end_ms=round((len(x) - 1 - nz[-1]) / 48, 0))
json.dump(out, open(sys.argv[3], "w"), indent=0)
cut = [(f, v) for f, v in out.items() if v["tail_rel"] > -25 or v["head_rel"] > -25]
print(len(out), "files;", len(cut), "with an edge within 25 dB of speech level")
for f, v in cut:
    print(f, v)
