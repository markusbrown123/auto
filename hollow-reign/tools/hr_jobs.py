#!/usr/bin/env python3
"""Coordinator side of the render workers (tools/hr_worker.py): queue capture jobs for the owner's machines and collect
what they send back. Works through the queue branch of the same repository, in its own work tree, so it never touches
the development checkout.

    hr_jobs.py submit NAME --frames 900 [--res 1280x720] [--tag rtx] [--sha COMMIT] [--method forward_plus]
                      [--engine "<engine options>"] [--crf 18] -- <game args...>
    hr_jobs.py shots NAME --at 3,4.5 [--res 1280x720] [--tag m5] -- <game args...>
    hr_jobs.py bench [--tag rtx]              # the standard 30 s benchmark (same as hr_worker.py --bench)
    hr_jobs.py probe [--tag rtx]              # read-only hardware report (tools/local_llm_probe.py) -> probe.json
    hr_jobs.py llm TASK.json [--tag rtx]      # a task for the PC's local model; result.json, answer.md / change.patch
    hr_jobs.py status [--open]               # every job (or only the unfinished ones): queued / CLAIMED / STALE /
                                             # DONE / CANCELLED, then each worker's last heartbeat, stage and progress
    hr_jobs.py next [N]                      # the next N jobs (default 15) in the order the workers take them
    hr_jobs.py prio ID [ID ...] N            # set the priority of queued jobs (higher runs first; default 0)
    hr_jobs.py cancel ID [ID ...]            # withdraw a job (a worker running it stops at its next heartbeat)
    hr_jobs.py retry ID [ID ...]             # queue a failed, poisoned or cancelled job again (attempt count reset)
submit / shots / bench take --priority N. A job a worker gave up on (three attempts) is never taken again without `retry`.
    hr_jobs.py fetch [ID ...] [--to DIR]     # copy results out (default: the scratch dir)
    hr_jobs.py wait ID [ID ...] [--timeout=S] # block (no AI polling) until every job is done, failed or cancelled;
                                             # prints one JSON line per job. Run it as a background shell command.
The job is pinned to the development branch's current commit unless --sha is given (push first)."""
import argparse, json, os, shutil, subprocess, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import hr_worker as W     # the claim and heartbeat formats, and the workers' limits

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
    _push_head()


def _push_head():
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


def _age(t):
    s = max(0, int(time.time() - t))
    return "%d s" % s if s < 120 else "%d min" % (s // 60) if s < 7200 else "%.1f h" % (s / 3600.0)


def _jobs():
    out = []
    for j in sorted((QT / "jobs").glob("*.json")) if (QT / "jobs").exists() else []:
        try:
            out.append((j.stem, json.loads(j.read_text())))
        except ValueError:
            out.append((j.stem, {}))
    return out


def _state(jid):
    """(state, detail): state is queued / claimed / stale / ok / fail / cancelled."""
    m = QT / "results" / jid / "meta.json"
    if m.exists():
        d = json.loads(m.read_text())
        if d.get("cancelled") or str(d.get("error", "")).lower().startswith("cancelled"):     # (also one written by hand)
            return "cancelled", d
        return ("ok" if d.get("ok") else "fail"), d
    c = QT / "claims" / jid
    if not c.exists():
        return "queued", {}
    d = W.parse_claim(c.read_text())
    try:
        hb = json.loads((QT / "workers" / (d["worker"] + ".json")).read_text())
    except (OSError, ValueError):
        hb = None
    r = git("log", "-1", "--format=%ct", "--", "claims/" + jid, check=False).stdout.strip()
    d["heard"] = W.last_heard(jid, d, hb, int(r) if r.isdigit() else 0)
    d["hb"] = hb if hb and hb.get("job") == jid else None
    return ("stale" if time.time() - d["heard"] > W.T["stale"] else "claimed"), d


def _progress(hb):
    s = hb.get("stage", "")
    if hb.get("phase") == "scene_init":
        return s + ": scene init, nothing captured yet (since %s)" % hb.get("stage_started_utc", "?")
    if hb.get("phase") == "capture":
        s += ": capture"
    if hb.get("total"):
        s += " %s/%s %s" % (hb.get("done", 0), hb["total"], hb.get("unit", ""))
    return s


def status(only_open=False):
    tree()
    for jid, spec in _jobs():
        st, d = _state(jid)
        pr = int(spec.get("priority") or 0)
        head = "%-44s " % jid + ("p%-3d" % pr if pr else "    ")
        if st in ("ok", "fail"):
            if only_open:
                continue
            print("%s DONE %-4s %-22s render %6s s  x%s realtime  %s" % (head, "ok" if st == "ok" else "FAIL",
                  d.get("machine", "")[:22], d.get("render_s"), d.get("realtime_factor", "-"),
                  (d.get("error") or d.get("warning") or "")[:90]))
        elif st == "cancelled":
            if not only_open:
                print("%s CANCELLED %s" % (head, d.get("error", "")[:90]))
        elif st in ("claimed", "stale"):
            print("%s %s by %s, attempt %d, last heard %s ago%s%s" % (
                head, "CLAIMED" if st == "claimed" else "STALE (any worker may take it): claimed", d["host"], d["attempt"],
                _age(d["heard"]), ": " + _progress(d["hb"]) if d.get("hb") else "",
                "" if st == "claimed" or d["attempt"] < W.T["max_attempts"] else "; out of attempts, will be marked failed"))
        else:
            print("%s queued" % head)
    if not only_open:
        for m in sorted((QT / "results").glob("bench_*/meta.json")) if (QT / "results").exists() else []:
            d = json.loads(m.read_text())
            print("%-44s BENCH %-22s %s s for %s frames at %s: %s s/frame, x%s realtime" % (m.parent.name, d.get("machine", "")[:22],
                  d.get("render_s"), d.get("frames"), d.get("res"), d.get("s_per_frame"), d.get("realtime_factor")))
    hbs = sorted((QT / "workers").glob("*.json")) if (QT / "workers").exists() else []
    print("workers:" if hbs else "workers: no heartbeat yet (a worker from before 2026-12 does not send one)")
    for f in hbs:
        try:
            hb = json.loads(f.read_text())
        except ValueError:
            continue
        t = W.utc_parse(hb.get("updated_utc")) or 0
        job = hb.get("job")
        if job and (QT / "results" / job / "meta.json").exists():
            what = "idle (finished %s)" % job
        elif job:
            what = "%s, attempt %s: %s" % (job, hb.get("attempt", 1), _progress(hb))
        else:
            what = "idle" + (" (last: %s, %s)" % (hb["last_job"], hb.get("last_result", "")[:60]) if hb.get("last_job") else "")
        late = time.time() - t > (W.T["stale"] if job else 2 * W.T["idle_heartbeat"])
        print("  %-10s %-24s last heartbeat %s (%s ago)%s  %s" % (hb.get("worker", f.stem), hb.get("host", ""), hb.get("updated_utc"),
              _age(t), "  NOT HEARD FROM: stopped or offline?" if late else "", what))


def order(n):
    """The queue in the order the workers take it: priority (higher first), then age."""
    tree()
    rows = []
    for jid, spec in _jobs():
        st, d = _state(jid)
        if st in ("queued", "stale"):
            rows.append((-int(spec.get("priority") or 0), jid, st, spec))
    rows.sort(key=lambda r: (r[0], r[1]))
    print("%d jobs waiting" % len(rows))
    for i, (p, jid, st, spec) in enumerate(rows[:n]):
        print("%3d. p%-3d %-40s %-6s %-9s %s%s" % (i + 1, -p, jid, spec.get("kind", "film"), spec.get("res", ""),
              "tag " + spec["tag"] if spec.get("tag") else "", "  (stale claim)" if st == "stale" else ""))


def _known(ids):
    have = set(j for j, _ in _jobs())
    bad = [i for i in ids if i not in have]
    if bad or not ids:
        sys.exit("no such job: %s" % ", ".join(bad) if bad else "which job? (ids as `status` prints them)")


def prio(ids, n):
    tree()
    _known(ids)
    paths = []
    for jid in ids:
        f = QT / "jobs" / (jid + ".json")
        spec = json.loads(f.read_text())
        if int(spec.get("priority") or 0) != n:
            spec["priority"] = n
            f.write_text(json.dumps(spec, indent=1))
            paths.append("jobs/%s.json" % jid)
    if paths:
        push("priority %d: %s" % (n, " ".join(ids))[:200], paths)
    print("priority %d: %d jobs (%d changed)" % (n, len(ids), len(paths)))


def cancel(ids, why):
    """A cancelled job is a job with a result that says so: every worker, old or new, leaves it alone."""
    tree()
    _known(ids)
    paths = []
    for jid in ids:
        st, d = _state(jid)
        if st in ("ok", "fail", "cancelled"):
            print("%s: already %s, left as it is" % (jid, st))
            continue
        out = QT / "results" / jid
        out.mkdir(parents=True, exist_ok=True)
        (out / "meta.json").write_text(json.dumps({"id": jid, "ok": False, "cancelled": True, "stage": "queue",
                                                   "reason": "cancelled", "error": "cancelled by the coordinator" + (": " + why if why else ""),
                                                   "was": st, "finished_utc": W.utc_now()}, indent=1))
        paths.append("results/%s/meta.json" % jid)
        print("%s: cancelled (was %s)" % (jid, st))
    if paths:
        push("cancel %s" % " ".join(ids)[:200], paths)


def retry(ids):
    """Back in the queue as new: the result and the claim (with its attempt count) are removed."""
    tree()
    _known(ids)
    for jid in ids:
        git("rm", "-r", "-q", "--ignore-unmatch", "--", "results/" + jid, "claims/" + jid)
    if git("diff", "--cached", "--quiet", check=False).returncode == 0:
        print("nothing to do: no result or claim for %s" % " ".join(ids))
        return
    git("commit", "-q", "-m", ("retry %s" % " ".join(ids))[:200])
    _push_head()
    print("queued again: %s" % " ".join(ids))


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


def wait(ids, limit):
    """Sleep-polls the queue locally (taking the lock only to read it) and prints one JSON line per job when all are
    finished, so a coordinator is woken once instead of checking a render again and again."""
    end = time.time() + (limit or 6 * 3600)
    while True:
        held = _lock()
        tree()
        st = {j: _state(j) for j in ids}
        held.close()
        if all(s[0] in ("ok", "fail", "cancelled") for s in st.values()) or time.time() > end:
            for j, (s, d) in st.items():
                print(json.dumps({"job": j, "state": s, "error": str(d.get("error", ""))[:300] if s != "ok" else ""}))
            sys.exit(0 if all(s[0] == "ok" for s in st.values()) else 1)
        time.sleep(60)


def main():
    if sys.argv[1:2] == ["wait"]:
        lim = [int(x.split("=", 1)[1]) for x in sys.argv if x.startswith("--timeout=")]
        return wait([x for x in sys.argv[2:] if not x.startswith("--")], lim[0] if lim else 0)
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
    ap.add_argument("--priority", type=int, default=0)     # higher runs first
    ap.add_argument("--timeout", type=int, default=0)      # seconds: replaces the worker's render limit for this job
    ap.add_argument("--open", action="store_true")         # status: only the unfinished jobs
    ap.add_argument("--why", default="")                   # cancel: the reason, kept in the result
    o = ap.parse_args(a)
    more = {k: v for k, v in {"method": o.method, "engine_args": o.engine.split(), "crf": o.crf, "priority": o.priority,
                              "timeout": o.timeout}.items() if v}
    every = ([o.name] if o.name else []) + o.ids
    if o.cmd == "submit":
        submit({"name": o.name, "kind": "film", "frames": o.frames, "res": o.res, "fps": 30, "tag": o.tag, "sha": o.sha,
                "wav": o.wav, "args": game, **more})
    elif o.cmd == "shots":
        submit({"name": o.name, "kind": "shots", "at": o.at, "res": o.res, "tag": o.tag, "sha": o.sha, "args": game, **more})
    elif o.cmd == "bench":
        submit({"name": "bench_duel_30s", "kind": "film", "frames": 900, "res": "1280x720", "fps": 30, "tag": o.tag,
                "args": ["--demo=hollow_soldier", "--bot=3", "--skip_intro", "--body=m"], **more})
    elif o.cmd == "probe":
        # (godot_args: a worker too old to know "probe" runs it as a plain launch; this makes that launch end at once
        # instead of leaving the game's window open for the 30-minute limit, which happened on 2026-12-04)
        submit({"name": "hw_probe", "kind": "probe", "tag": o.tag, "sha": o.sha, "priority": 5,
                "godot_args": ["--quit-after", "30"]})
    elif o.cmd == "llm":
        # a task for the PC's local model (tools/hr_llm.py): NAME is a task file, e.g. tools/llm_tasks/b6_contact_sheet.json
        t = json.loads(Path(o.name).read_text(encoding="utf-8"))
        submit({"name": "llm_" + t["id"], "kind": "llm", "task": t, "tag": o.tag, "sha": o.sha, "priority": o.priority or 3,
                "timeout": int(t.get("timeout", 2400)), "godot_args": ["--quit-after", "30"]})
    elif o.cmd == "status":
        status(o.open)
    elif o.cmd == "next":
        order(int(o.name or 15))
    elif o.cmd == "prio":
        if len(every) < 2 or not every[-1].lstrip("-").isdigit():
            sys.exit("prio ID [ID ...] N")
        prio(every[:-1], int(every[-1]))
    elif o.cmd == "cancel":
        cancel(every, o.why)
    elif o.cmd == "retry":
        retry(every)
    elif o.cmd == "fetch":
        fetch(set(([o.name] if o.name else []) + o.ids), Path(o.to))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
