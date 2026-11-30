#!/usr/bin/env python3
"""Round 3 of the owner's pack sounds, second half: the takes that REPLACE synthesised sets (crack, thump, roar,
step_water, bell), each matched in loudness to the set it replaces (mean RMS over the sounding part; peaks under
-1 dBFS) so the mix stays where it was. The synthesised files are removed (git keeps them). Owner, 2026-11-30: use
what we own before buying more."""
import glob, os, re
import numpy as np
from sfx_install3 import rd, wr, rms, numbered, CUTS, SFX
PLAN = {"crack": "numbered", "thump": "numbered", "roar": "numbered", "step_water": "numbered", "bell": "single"}
for slot, kind in PLAN.items():
    takes = [rd(f) for f in numbered(CUTS, slot)]
    cur = numbered(SFX, slot) if kind == "numbered" else [SFX + "/%s.wav" % slot]
    ref = np.mean([rms(rd(f)) for f in cur])
    g = ref / np.mean([rms(a) for a in takes])
    g = min(g, 10 ** (-1 / 20) / max(np.abs(a).max() for a in takes))
    for f in cur:
        os.remove(f)
    if kind == "single":
        wr(SFX + "/%s.wav" % slot, takes[0] * g)
    else:
        for i, a in enumerate(takes):
            wr(SFX + "/%s_%d.wav" % (slot, i + 1), a * g)
    print("%-11s %d synthesised -> %d pack take(s), gain %+.1f dB" % (slot, len(cur), 1 if kind == "single" else len(takes), 20 * np.log10(g)))
