#!/usr/bin/env python3
"""Coordinator side of the render workers (tools/hr_worker.py): queue capture jobs for the owner's machines and collect
what they send back. Works through the queue branch of the same repository, in its own work tree, so it never touches
the development checkout.

    hr_jobs.py submit NAME --frames 900 [--res 1280x720] [--tag rtx] [--sha COMMIT] [--method forward_plus]
                      [--engine "<engine options>"] [--crf 18] -- <game args...>
    hr_jobs.py shots NAME --at 3,4.5 [--res 1280x720] [--tag m5] -- <game args...>
    hr_jobs.py bench [--tag rtx]              # the standard 30 s benchmark (same as hr_worker.py --bench)
    hr_jobs.py status                        # queued / claimed / done, with timings
    hr_jobs.py fetch [ID ...] [--to DIR]     # copy results out (default: the scratch dir)
The job is pinned to the development branch's current commit unless --sha is given (push first)."""
import argparse, json, os, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]          # the repository
DEV = "claude/hollow-reign-game-dev-srhrwr"
QUEUE = "hr-render-queue"
QT = Path(os.environ.get("HR_QUEUE_TREE", str(ROOT.parent / "hr-queue")))
OUT = Path(os.environ.get("HR_RESULTS", "/tmp/claude-0/-home-user/5115f220-93df-583d-ba87-f4512b27fb27/scratchpad/remote"))


def git(*a, cwd=QT, check=True):
    r = subprocess.run(["git"] + list(a), cwd=cwd, capture_output=True, text=True)
    if check and r.returncode != 0:
        sys.exit("git %s: %s" % (" ".join(a[:3]), (r.stderr or r.stdout)[-500:]))
    return r


def tree():
    if not (QT / ".git").exists():
        git("fetch", "-q", "origin", QUEUE, cwd=ROOT)
        git("worktree", "add", "-f", str(QT), "origin/" + QUEUE, cwd=ROOT)
    git("fetch", "-q", "origin", QUEUE)
    git("reset", "-q", "--hard", "origin/" + QUEUE)


def push(msg, paths):
    git("add", "--", *paths)
    git("commit", "-q", "-m", msg)
    for _ in range(5):
        if git("push", "-q", "origin", "HEAD:" + QUEUE, check=False).returncode == 0:
            return
        git("fetch", "-q", "origin", QUEUE)
        git("rebase", "-q", "FETCH_HEAD")
    sys.exit("could not push to the queue")


def submit(spec):
    tree()
    if not spec.get("sha"):
        git("fetch", "-q", "origin", DEV, cwd=ROOT)
        spec["sha"] = git("rev-parse", "origin/" + DEV, cwd=ROOT).stdout.strip()
    jid = "%s_%s" % (time.strftime("%m%d_%H%M%S"), spec["name"])
    (QT / "jobs").mkdir(exist_ok=True)
    (QT / "jobs" / ("%s.json" % jid)).write_text(json.dumps(spec, indent=1))
    push("job %s" % jid, ["jobs/%s.json" % jid])
    print(jid)


def status():
    tree()
    for j in sorted((QT / "jobs").glob("*.json")) if (QT / "jobs").exists() else []:
        jid = j.stem
        m = QT / "results" / jid / "meta.json"
        if m.exists():
            d = json.loads(m.read_text())
            print("%-44s DONE %-4s %-22s render %6s s  x%s realtime  %s" % (jid, "ok" if d.get("ok") else "FAIL",
                  d.get("machine", "")[:22], d.get("render_s"), d.get("realtime_factor", "-"), d.get("error", "")[:60]))
        elif (QT / "claims" / jid).exists():
            print("%-44s CLAIMED by %s" % (jid, (QT / "claims" / jid).read_text().splitlines()[0]))
        else:
            print("%-44s queued" % jid)
    for m in sorted((QT / "results").glob("bench_*/meta.json")) if (QT / "results").exists() else []:
        d = json.loads(m.read_text())
        print("%-44s BENCH %-22s %s s for %s frames at %s: %s s/frame, x%s realtime" % (m.parent.name, d.get("machine", "")[:22],
              d.get("render_s"), d.get("frames"), d.get("res"), d.get("s_per_frame"), d.get("realtime_factor")))


def fetch(ids, to):
    tree()
    to.mkdir(parents=True, exist_ok=True)
    for d in sorted((QT / "results").glob("*")) if (QT / "results").exists() else []:
        if ids and d.name not in ids:
            continue
        dst = to / d.name
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(d, dst)
        print(dst)


def _lock():
    # several agents queue jobs at once from the one queue work tree: one command at a time
    import fcntl
    f = open(str(QT) + ".lock", "w")
    fcntl.flock(f, fcntl.LOCK_EX)
    return f


def main():
    _held = _lock()
    a = sys.argv[1:]
    game = a[a.index("--") + 1:] if "--" in a else []
    a = a[:a.index("--")] if "--" in a else a
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd")
    ap.add_argument("name", nargs="?")
    ap.add_argument("ids", nargs="*")
    ap.add_argument("--frames", type=int, default=900)
    ap.add_argument("--res", default="1280x720")
    ap.add_argument("--at", default="3")
    ap.add_argument("--tag", default="")
    ap.add_argument("--sha", default="")
    ap.add_argument("--wav", action="store_true")
    ap.add_argument("--to", default=str(OUT))
    ap.add_argument("--method", default="", choices=["", "mobile", "forward_plus"])    # the renderer (default: mobile, as shipped)
    ap.add_argument("--engine", default="")        # extra engine options, space-separated
    ap.add_argument("--crf", type=int, default=0)  # video quality (lower is better; the worker's default is 28)
    o = ap.parse_args(a)
    more = {k: v for k, v in {"method": o.method, "engine_args": o.engine.split(), "crf": o.crf}.items() if v}
    if o.cmd == "submit":
        submit({"name": o.name, "kind": "film", "frames": o.frames, "res": o.res, "fps": 30, "tag": o.tag, "sha": o.sha,
                "wav": o.wav, "args": game, **more})
    elif o.cmd == "shots":
        submit({"name": o.name, "kind": "shots", "at": o.at, "res": o.res, "tag": o.tag, "sha": o.sha, "args": game, **more})
    elif o.cmd == "bench":
        submit({"name": "bench_duel_30s", "kind": "film", "frames": 900, "res": "1280x720", "fps": 30, "tag": o.tag,
                "args": ["--demo=hollow_soldier", "--bot=3", "--skip_intro", "--body=m"]})
    elif o.cmd == "status":
        status()
    elif o.cmd == "fetch":
        fetch(set(([o.name] if o.name else []) + o.ids), Path(o.to))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
