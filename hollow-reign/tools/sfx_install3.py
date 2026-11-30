#!/usr/bin/env python3
"""Round 3 of the owner's pack sounds (docs/sfx_picks_3.tsv; cuts in art/sfx_pack_cuts/ by tools/sfx_cut.py on the Mac)
into assets/audio/sfx/ as NEW pools: sounds the game had no file for. Each set is levelled against a set already in the
mix (mean RMS over the sounding part) plus an offset, peaks under -1 dBFS. The knight's breaths and efforts sit well
under the blows ("subtle breathing and efforts", owner 2026-11-29). Replacing existing sets (crack, thump, roar,
step_water, bell) is left for after the owner has heard these in game."""
import glob, os, re, wave
import numpy as np
R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CUTS, SFX = R + "/art/sfx_pack_cuts", R + "/assets/audio/sfx"
# new slot -> (reference set in the mix, offset in dB)
PLAN = {"stagger": ("hit_armor", 1.0), "finisher": ("hit_armor", 2.0), "death": ("body_fall", 0.0),
        "shield_heavy": ("shield_hit", 1.0), "shield_scrape": ("block", -5.0),
        "effort_m": ("hit_armor", -8.0), "effort_f": ("hit_armor", -8.0),
        "pain_m": ("hit_armor", -6.0), "pain_f": ("hit_armor", -6.0),
        "breath_m": ("hit_armor", -15.0), "breath_f": ("hit_armor", -15.0)}

def rd(p):
    w = wave.open(p); a = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0
    assert w.getnchannels() == 1 and w.getframerate() == 44100, p
    return a
def wr(p, a):
    w = wave.open(p, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100)
    w.writeframes((np.clip(a, -1, 1) * 32767).round().astype("<i2").tobytes()); w.close()
def rms(a):
    s = a[np.abs(a) > np.abs(a).max() * 10 ** (-40 / 20)]
    return np.sqrt(np.mean(s ** 2))
def numbered(d, slot):
    fs = [f for f in glob.glob("%s/%s_[0-9]*.wav" % (d, slot)) if re.fullmatch(r"%s_\d+\.wav" % re.escape(slot), os.path.basename(f))]
    return sorted(fs, key=lambda f: int(re.search(r"_(\d+)\.wav$", f).group(1)))

for slot, (ref, off) in PLAN.items():
    takes = [rd(f) for f in numbered(CUTS, slot)]
    target = np.mean([rms(rd(f)) for f in numbered(SFX, ref)]) * 10 ** (off / 20)
    g = target / np.mean([rms(a) for a in takes])
    g = min(g, 10 ** (-1 / 20) / max(np.abs(a).max() for a in takes))
    for f in numbered(SFX, slot):
        os.remove(f)
    for i, a in enumerate(takes):
        wr(SFX + "/%s_%d.wav" % (slot, i + 1), a * g)
    print("%-14s %d take(s) vs %-10s %+5.1f dB -> gain %+.1f dB" % (slot, len(takes), ref, off, 20 * np.log10(g)))
