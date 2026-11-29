#!/usr/bin/env python3
"""Reads a HR_WITNESS_TRACE file (src/chars/witness_drone.gd _trace) and reports where the Witness was not with the
knight: hidden, off screen, far from the knight, a jump between samples (a pop), behind a wall from the knight's head,
and which drone instances took over from which (duels in and out). Usage: witness_trace.py <trace> [fps=30]"""
import sys, math
rows = []
for line in open(sys.argv[1]):
    p = line.split()
    if len(p) < 20:
        continue
    fr, iid, st, mood, shown = int(p[0]), p[1], int(p[2]), p[3], int(p[4])
    d = tuple(map(float, p[5:8]))
    k = None if p[8] == '-' else tuple(map(float, p[8:11]))
    c = tuple(map(float, p[11:14]))
    sx, sy, vw, vh = map(float, p[14:18])
    wall, who = int(p[18]), p[19]
    rows.append(dict(fr=fr, iid=iid, st=st, mood=mood, shown=shown, d=d, k=k, c=c, sx=sx, sy=sy, vw=vw, vh=vh, wall=wall, who=who))
fps = float(sys.argv[2]) if len(sys.argv) > 2 else 30.0
if not rows:
    print("no samples"); sys.exit()
t0 = rows[0]['fr']
def T(r): return (r['fr'] - t0) / fps
# one timeline: at each frame the drone that is shown (the road's is hidden under a duel)
by_fr = {}
for r in rows:
    by_fr.setdefault(r['fr'] // 3, []).append(r)
n = len(rows)
hidden = [r for r in rows if not r['shown']]
off = [r for r in rows if r['shown'] and not (0 <= r['sx'] <= r['vw'] and 0 <= r['sy'] <= r['vh'])]
far = [r for r in rows if r['shown'] and r['k'] and math.dist(r['d'][::2], r['k'][::2]) > 6.0]
walls = [r for r in rows if r['shown'] and r['wall']]
inst = {}
for r in rows:
    i = inst.setdefault(r['iid'], [r['iid'], T(r), T(r), 0, 0])
    i[2] = T(r)
    i[3 if r['shown'] else 4] += 1
inst = list(inst.values())
# pops: per instance, consecutive samples
pops = []
last = {}
for r in rows:
    q = last.get(r['iid'])
    if q and r['shown'] and q['shown']:
        dt = (r['fr'] - q['fr']) / fps
        v = math.dist(r['d'], q['d']) / max(dt, 1e-3)
        if v > 9.0 and dt < 0.5:
            pops.append((T(r), v, r['iid'], r['mood']))
    last[r['iid']] = r
# hand-overs: when one instance stops being shown and another starts, how far apart they were
hand = []
shown_rows = [r for r in rows if r['shown']]
for a, b in zip(shown_rows, shown_rows[1:]):
    if a['iid'] != b['iid'] and (b['fr'] - a['fr']) < 30:
        hand.append((T(b), math.dist(a['d'], b['d']), a['iid'], b['iid']))
def spans(lst, gap=0.6):
    out = []
    for r in lst:
        t = T(r)
        if out and t - out[-1][1] <= gap:
            out[-1][1] = t
        else:
            out.append([t, t, r['mood']])
    return out
print(f"samples {n}, {T(rows[-1]):.0f} s, instances {len(inst)}")
for i in inst:
    print(f"  drone {i[0]}: {i[1]:.1f}-{i[2]:.1f} s, {i[3]} samples shown, {i[4]} hidden")
# per shown drone, its height over the knight's feet (a duel fought on the road is not at the world's floor)
lows = [r for r in rows if r['shown'] and r['k'] and r['d'][1] < r['k'][1] + 0.4]
print(f"shown below the knight's knees: {len(lows)}")
print(f"hidden samples {len(hidden)}; shown but off screen {len(off)} ({100*len(off)/max(1,n-len(hidden)):.1f}%); >6 m from knight {len(far)}; behind a wall from the knight's head {len(walls)}")
for name, lst in (("off screen", off), ("far", far), ("wall", walls)):
    for s in spans(lst)[:25]:
        print(f"  {name}: {s[0]:.1f}-{s[1]:.1f} s ({s[2]})")
print(f"pops (>9 m/s between samples): {len(pops)}")
for p in pops[:20]:
    print(f"  t={p[0]:.1f} {p[1]:.1f} m/s drone {p[2]} {p[3]}")
print(f"hand-overs between drones: {len(hand)}")
for h in hand:
    print(f"  t={h[0]:.1f} jump {h[1]:.2f} m  {h[2]} -> {h[3]}")
# speech: who spoke and whether the drone faced/was shown
moods = {}
for r in rows:
    if r['shown']:
        moods[r['mood']] = moods.get(r['mood'], 0) + 1
print("moods:", dict(sorted(moods.items(), key=lambda x: -x[1])))
