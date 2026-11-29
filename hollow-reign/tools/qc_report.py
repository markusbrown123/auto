#!/usr/bin/env python3
"""Turns the rows of src/dev/qc_check.gd (tools/qc_geometry.sh) into docs/qc_geometry.md."""
import sys, collections, subprocess

src, dst = sys.argv[1], sys.argv[2]
SEV = {"high": 0, "medium": 1, "low": 2, "info": 3, "ok": 4}
rows, seen, runs = [], set(), []
for line in open(src):
    f = line.rstrip("\n").split("\t")
    if len(f) < 9:
        continue
    run, check, sev, val, x, y, z, by, detail = f[:9]
    if run not in runs:
        runs.append(run)
    key = (check, x, y, z, val) if check != "held" else (run, by)
    if key in seen:          # the same piece seen from another stage's run
        continue
    seen.add(key)
    rows.append(dict(run=run, check=check, sev=sev, val=float(val), at="(%s, %s, %s)" % (x, y, z), by=by, detail=detail))

def worst(r):
    return (SEV[r["sev"]], -abs(r["val"]))

out = []
try:
    head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
except Exception:
    head = "?"
out.append("# Geometry QC (automated)\n")
out.append("Made by `tools/qc_geometry.sh` (`src/dev/qc_check.gd`, headless) on the tree at `%s` plus whatever was uncommitted. "
           "Runs: %s. Every number is measured from the built meshes and the posed skeleton; nothing here was judged by eye, "
           "so each finding is a candidate to look at, with the place to look.\n" % (head, ", ".join(runs)))
out.append("Thresholds: a chain end over 0.12 m from any solid geometry is attached to nothing; a standing prop with over 0.05 m of "
           "air under its lowest point floats; a grip over 0.04 m from the hand is off it. Coordinates are world metres (x, y, z).\n")
out.append("## Counts\n")
out.append("| check | measured | high | medium | low | info | ok |")
out.append("|---|---|---|---|---|---|---|")
names = {"chain": "chain ends", "ground": "standing props (float / buried)", "lone": "small hung pieces touching nothing",
         "wall": "props through a wall face", "held": "held items (weapon, shield)"}
for c in ["chain", "ground", "lone", "wall", "held"]:
    n = collections.Counter(r["sev"] for r in rows if r["check"] == c)
    out.append("| %s | %d | %d | %d | %d | %d | %d |" % (names[c], sum(n.values()), n["high"], n["medium"], n["low"], n["info"], n["ok"]))
out.append("\n`wall` lists only pieces that crossed a wall face (the others are not rows).\n")

def table(title, sel, cols_val="value m", note=""):
    rs = sorted([r for r in rows if sel(r)], key=worst)
    if not rs:
        return
    out.append("## %s\n" % title)
    if note:
        out.append(note + "\n")
    out.append("| # | severity | %s | at (x, y, z) | placed by | finding |" % cols_val)
    out.append("|---|---|---|---|---|---|")
    for i, r in enumerate(rs, 1):
        out.append("| %d | %s | %.3f | %s | `%s` | %s |" % (i, r["sev"], r["val"], r["at"], r["by"], r["detail"].replace("|", "/")))
    out.append("")

table("1. Chains: every end", lambda r: r["check"] == "chain", "gap m",
      "Distance from each end of every `CourtDress._chain` to the nearest solid triangle that is not the chain itself "
      "(cloth, ivy, decals, flame do not count). `info` = the lower end of a chain that hangs straight down, free by design.")
table("2. Standing props: floating, buried", lambda r: r["check"] == "ground" and r["sev"] in ("high", "medium"), "gap m (+air, -sunk)",
      "The lowest vertices of each piece against the built floor under them (the masonry or ground surface nearest "
      "`CourtRoute.ground_y`), or another piece it stands on. Blocks, chips, slabs, graves, spears and arrows are meant to be partly in the ground and are "
      "reported only when wholly under it. Headless runs cannot read the scattered rocks (multimesh).")
low = [r for r in rows if r["check"] == "ground" and r["sev"] == "low"]
if low:
    n = collections.Counter(r["detail"].split(" ")[0] for r in low)
    out.append("Low (off the floor but resting on a neighbour: stacked stones, heaps), not listed: %s.\n" % ", ".join("%s %d" % kv for kv in n.most_common()))
table("3. Pieces that touch nothing", lambda r: r["check"] == "lone" and r["sev"] != "ok", "gap m",
      "Small dressing pieces that are not meant to stand on the ground (bars, brackets, hung things): the nearest solid triangle "
      "of anything else to any of their vertices. 0.400 means nothing within 0.4 m.")
table("4. Props through a wall", lambda r: r["check"] == "wall", "share",
      "Share of a piece's sampled vertices that lie across a standing masonry face (a metre tall or more) from the piece's own "
      "middle. A body sat against a wall or a model set into a niche scores here too: look before fixing. `info` = a portcullis in its groove.")
table("5. Held items", lambda r: r["check"] == "held", "max m",
      "Sampled every 0.1 s after the rig has fitted the hands: the weapon's grip origin to the closed hand's grip point, the "
      "shield's grip origin to the left hand's grip point and to the forearm's line (elbow to wrist). One row per fighter per run.")
open(dst, "w").write("\n".join(out) + "\n")
top = sorted([r for r in rows if r["sev"] in ("high", "medium")], key=worst)
print("QC report: %s (%d findings high/medium of %d rows)" % (dst, len(top), len(rows)))
for r in top[:15]:
    print("  %-6s %-6s %7.3f %-26s %s | %s" % (r["check"], r["sev"], r["val"], r["at"], r["by"][:44], r["detail"][:110]))
