#!/usr/bin/env python3 -B
"""Walk the Courtyard road headless and report the road camera's clearance per stop (see src/dev/cam_clear.gd).
Usage: python3 -B tools/cam_clear.py [--body=m|f] [--worldkit] [-- extra game args]"""
import re, subprocess, sys, collections
args = sys.argv[1:]
body = next((a for a in args if a.startswith("--body=")), "--body=m")
kit = ["--worldkit"] if "--worldkit" in args else []
cmd = [".tools/Godot_v4.6-stable_linux.x86_64", "--headless", "--path", ".", "--fixed-fps", "30", "--quit-after", "14000", "--",
       "--screen=routewalk", body, "--nohud", "--camclear", "--skip_intro"] + kit + [a for a in args if a.startswith(("--from", "--until", "--pick", "--want", "--oldroomcam"))]
out = subprocess.run(cmd, capture_output=True, text=True).stdout
rows = []
frames = collections.defaultdict(set)
for ln in out.splitlines():
    m = re.match(r"CLEARANCE f=(\d+) stop=(\d+) kind=(\w+) ?(.*?) knight=(\(.*?\)) cam=(.*)", ln)
    if m:
        rows.append(m.groups())
cnt = collections.Counter((int(r[1]), r[2]) for r in rows)
print("%s %s" % (body, "worldkit" if kit else "default"))
for stop in sorted({k[0] for k in cnt}):
    print("  stop %d: " % stop + ", ".join("%s %d" % (k, cnt[(stop, k)]) for k in ("wall", "body", "sight", "cut")))
print("  total: " + ", ".join("%s %d" % (k, sum(v for (s, kk), v in cnt.items() if kk == k)) for k in ("wall", "body", "sight", "cut")))
def sev(r):
    v = re.search(r"([\d.]+)", r[3])
    x = float(v.group(1)) if v else 0.0
    return {"wall": 0.25 - x, "body": 0.35 - x, "cut": x - 1.0}.get(r[2], 0.0)
objs = collections.Counter(r[3].split(" ", 1)[1] for r in rows if r[2] == "wall" and " " in r[3])
per = {}
for r in rows:
    if r[2] == "wall":
        d, o = r[3].split(" ", 1)
        e = per.setdefault(o, [0, 9.0, r[0], r[1], r[4]])
        e[0] += 1
        if float(d) < e[1]:
            e[1] = float(d); e[2] = r[0]; e[4] = r[4]
print("  wall objects (n, min m, frame, stop, knight):")
for o, e in sorted(per.items(), key=lambda kv: (kv[1][1], -kv[1][0]))[:12]:
    print("    %-45s %5d %.2f f%s stop %s knight %s" % ((o,) + tuple(e)))
print("  wall objects: " + ", ".join("%s %d" % o for o in objs.most_common(6)))
print("  worst frames:")
for r in sorted(rows, key=lambda r: -sev(r))[:10]:
    print("    f%s stop %s %s %s knight %s cam %s" % r)
