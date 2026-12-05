#!/usr/bin/env python3
"""Hollow Reign render worker: runs capture jobs that the coordinator (Claude in the cloud) queues, on this machine's
GPU, and sends the results back. Same Godot 4.6 build, Mobile renderer, resolution and fixed 30 fps everywhere, so a
render here matches the cloud's except for speed.

How it talks to the coordinator: through git, on a queue branch of the same GitHub repository (never the development
branch, so nothing here can conflict with development):
    jobs/<id>.json        written by the coordinator: what to render, at which development commit. Optional fields:
                          "priority" (higher runs first, default 0), "timeout" (seconds, replaces the render limit),
                          "timeouts" ({"import": s, "texture_import": s, "render": s, "encode": s})
    claims/<id>           written by the worker that takes the job. Line 1 the machine, line 2 the time (UTC, ending
                          in Z; claims written before 2026-12 hold a local time), then "attempt N", "worker NAME"
                          and, after a restart of the worker under the job, "restarts N".
                          If two workers race for a job, the second one's push is rejected and it moves on.
    workers/<name>.json   this worker's heartbeat: what it is doing (job, stage, frames done / total) and when it last
                          said so (UTC). Pushed about every 2 minutes during a job, every 15 minutes when idle.
    results/<id>/...      the worker's output: video (mp4), screenshots (png), log.txt, meta.json (timings, machine;
                          "frames" as recorded, "res_actual" as rendered; when a job fails: "stage", "reason",
                          "error", "attempts", "failures")

Reliability (2026-11-30, after one job held the queue for four hours):
  - Every stage has its own time limit: checkout, import, texture_import, render, encode, upload. The render limit
    grows with the frame count and the resolution (see limits()); a job's "timeout" replaces it.
  - A stage also fails when its output stops growing (no new frame in the movie, no new byte in the mp4), long before
    the time limit. Godot staying open after its last frame or still is recognised from the finished output: it is
    closed, and the output is kept.
  - A stage that runs over is killed with everything it started (taskkill /T /F on Windows).
  - Output that is complete is a success: a film whose scene ends the run before --quit-after ("Done recording
    movie" in Godot's log; "ended_early" in meta.json), and a run that wrote everything and then ended with an exit
    code (the access violation at exit on Windows; "warning" in meta.json). A crash is a run that did not finish
    its output.
  - The size asked for is set in override.cfg in this worker's checkout for the run and removed afterwards: Godot
    records a movie at the project's 1280x720 otherwise. A result rendered at another size than asked is failed
    (reason "resolution"), its output kept.
  - A failed stage is tried again, up to max_attempts attempts per job; then the job is marked failed with the stage
    and the reason, and the worker takes the next one. The attempt count lives in the claim file, so another
    machine continues the count; a worker restarted or updated under its job runs the same attempt again (up to
    max_restarts times). A failed job is never taken again until the coordinator runs `hr_jobs.py retry <id>`.
  - The worker updates itself only between jobs, never during one.
  - A claim whose worker has not been heard from for STALE_S (15 minutes) can be taken by any worker. A worker that
    starts up takes back its own unfinished claim at once.
  - A finished result that cannot be pushed is kept in <root>/outbox and sent again on the next loop.
  - A new version of this file is tried with --selfcheck before it replaces the running one; a version that fails the
    check is refused and the worker carries on with the one it has.

Setup (once): see hollow-reign/docs/REMOTE_RENDER_SETUP.md. Then leave it running:
    python3 hr_worker.py --name rtx --godot "C:/Godot/Godot_v4.6-stable_win64_console.exe"
    python3 hr_worker.py --name m5 --godot "/Applications/Godot.app/Contents/MacOS/Godot"
Options: --root DIR (default ~/hr-worker), --tags a,b (jobs may ask for a tag), --once (one job, then exit),
--bench (run the standard benchmark now and send the result), --selfcheck (test this file on this machine and exit).
After a restart nothing else is needed: the worker updates itself from the development branch, takes back the job it
was on, and carries on. If a Godot window from before the restart is still open, close it.
Needs: git (signed in to GitHub), python 3.9+, ffmpeg on PATH, Godot 4.6-stable. Standard library only (psutil is used
to end stuck processes when it happens to be installed).
"""
import argparse, hashlib, json, os, platform, re, shutil, subprocess, sys, time, traceback
from datetime import datetime, timezone
from pathlib import Path

REPO = os.environ.get("HR_REPO", "https://github.com/markusbrown123/auto.git")
DEV = os.environ.get("HR_DEV", "claude/hollow-reign-game-dev-srhrwr")
QUEUE = os.environ.get("HR_QUEUE", "hr-render-queue")
BENCH = {"id": "bench", "name": "bench_duel_30s", "kind": "film", "frames": 900, "res": "1280x720",
         "args": ["--demo=hollow_soldier", "--bot=3", "--skip_intro", "--body=m"]}

# Seconds. The measured timings these come from (176 results from the RTX laptop, results/*/meta.json, 2026-11-30):
# import 12-144 (median 78), film render 0.026 s/frame typical and 0.063 worst (1080p supersampled), stills 5-75,
# encode 0.008 s/frame (1.5-48), everything else of a job under 7.
T = {
    "poll": 30,                 # idle: look for a job this often
    "tick": 1.0,                # running a stage: look at it this often
    "heartbeat": 120,           # during a job: push the heartbeat this often
    "idle_heartbeat": 900,      # idle: push the heartbeat this often
    "stale": 900,               # a claim not heard from for this long may be taken by any worker
    "max_attempts": 3,          # per job: the first try and two more
    "max_restarts": 5,          # per job: times its worker may be restarted (or updated) under it before that counts too
    "stall": 120,               # a stage whose output has not grown for this long is stuck
    "stall_start": 300,         # ...before its first output (loading, shader compilation)
    "exit_grace": 45,           # output complete, Godot still open: close it after this long
    "git": 120,                 # one git command on the queue
    "checkout": 900,            # the job's commit (fetches the files it needs)
    "push": 600,                # one push of a result (films are up to ~35 MB)
    "upload_tries": 3,          # refused pushes of one result before it is sent without its large files
    "max_file_mb": 90,          # GitHub refuses a file over 100 MB: a larger film is sent in parts (no re-encoding)
    "import": 600, "import_first": 2400,            # 4x the slowest measured; a new copy imports every asset once
    "texture_import": 900, "texture_import_first": 2400,
    "film_base": 120, "film_per_frame": 0.25, "film_floor": 300, "film_cap": 3600,   # 4x the worst measured s/frame
    "shots_base": 120, "shots_per_s": 2.0, "shots_floor": 240, "shots_cap": 1800,    # stills: per second of game time
    "godot": 1800,              # kind "godot" (any other run): no way to predict it
    "encode_base": 60, "encode_per_frame": 0.05, "encode_floor": 120, "encode_cap": 1800,   # 6x the measured s/frame
    "update_check": 300,        # idle: look for a new version of this file this often
}
if os.environ.get("HR_WORKER_TUNING"):      # tests only: shorter limits
    T.update(json.loads(os.environ["HR_WORKER_TUNING"]))

try:
    import psutil
except Exception:
    psutil = None


# ---------------------------------------------------------------------- shared with tools/hr_jobs.py
def utc_now():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def utc_parse(s):
    """Epoch seconds of a UTC stamp written by utc_now(); None for anything else (old claims hold a local time)."""
    try:
        return datetime.strptime(str(s).strip(), "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc).timestamp()
    except Exception:
        return None


def parse_claim(text):
    """claims/<id> -> host, time (epoch, None for an old claim), attempt (old claims: 1), worker name."""
    lines = [l.strip() for l in text.splitlines() if l.strip()]
    c = {"host": lines[0] if lines else "", "time": utc_parse(lines[1]) if len(lines) > 1 else None, "attempt": 1,
         "restarts": 0}
    c["worker"] = c["host"].split(" (")[0]
    for l in lines[2:]:
        k, _, v = l.partition(" ")
        if k == "attempt" and v.strip().isdigit():
            c["attempt"] = int(v)
        elif k == "worker" and v.strip():
            c["worker"] = v.strip()
        elif k == "restarts" and v.strip().isdigit():
            c["restarts"] = int(v)
    return c


def claim_text(host, worker, attempt, restarts=0):
    return "%s\n%s\nattempt %d\nworker %s\n%s" % (host, utc_now(), attempt, worker, "restarts %d\n" % restarts if restarts else "")


def last_heard(jid, claim, heartbeat, committed):
    """When the worker holding this claim last showed it was working on it (epoch): the claim's own time (`committed`,
    the time of the commit that wrote it, for an old claim) or its heartbeat for this job, whichever is later."""
    t = claim.get("time") or committed or 0
    if heartbeat and heartbeat.get("job") == jid:
        t = max(t, utc_parse(heartbeat.get("updated_utc")) or 0)
    return t


def pixel_factor(res):
    try:
        w, h = str(res).lower().split("x")
        return max(1.0, int(w) * int(h) / (1920.0 * 1080.0))
    except Exception:
        return 1.0


def clamp(v, lo, hi):
    return int(max(lo, min(hi, v)))


def shot_times(spec):
    out = []
    for s in str(spec.get("at", "3")).split(","):
        try:
            out.append(float(s))
        except ValueError:
            pass
    return out or [3.0]


def limits(spec, first_import=False):
    """Seconds allowed per stage for this job."""
    pf = pixel_factor(spec.get("res", "1280x720"))
    kind = spec.get("kind", "film")
    frames = int(spec.get("frames", 900)) if kind == "film" else 0
    if kind == "film":
        render = clamp(T["film_base"] + frames * T["film_per_frame"] * pf, T["film_floor"], T["film_cap"])
    elif kind == "shots":
        render = clamp(T["shots_base"] + max(shot_times(spec)) * T["shots_per_s"] * pf, T["shots_floor"], T["shots_cap"])
    else:
        render = int(T["godot"])
    lim = {"checkout": int(T["checkout"]),
           "import": int(T["import_first"] if first_import else T["import"]),
           "texture_import": int(T["texture_import_first"] if first_import else T["texture_import"]),
           "render": render,
           "encode": clamp(T["encode_base"] + frames * T["encode_per_frame"] * pf, T["encode_floor"], T["encode_cap"]),
           "upload": int(T["push"])}
    try:
        if spec.get("timeout"):
            lim["render"] = int(spec["timeout"])
        for k, v in (spec.get("timeouts") or {}).items():
            if k in lim and v:
                lim[k] = int(v)
    except Exception:
        pass
    return lim


def fsize(path):
    """Bytes written so far to a file another program may still be writing. Asked of the open file, because on
    Windows the folder's record of a file's size can lag until the writer closes it."""
    try:
        with open(str(path), "rb") as f:
            f.seek(0, 2)
            return f.tell()
    except OSError:
        try:
            return os.path.getsize(str(path))
        except OSError:
            return -1


def avi_frames(path, state):
    """Video frames written so far to a movie Godot is recording (walks the chunks from where it last stopped)."""
    try:
        with open(str(path), "rb") as f:
            f.seek(0, 2)
            size = f.tell()
            f.seek(0)
            if "pos" not in state:
                i = f.read(4096).find(b"movi")
                if i < 0:
                    return state.get("n", 0)
                state["pos"], state["n"] = i + 4, 0
            p = state["pos"]
            while p + 8 <= size:
                f.seek(p)
                h = f.read(8)
                n = int.from_bytes(h[4:8], "little")
                if len(h) < 8 or p + 8 + n > size or h[:4] == b"idx1":
                    break
                if h[:4] == b"00db" or h[:4] == b"00dc":
                    state["n"] += 1
                p += 8 + n + (n & 1)
            state["pos"] = p
    except Exception:
        pass
    return state.get("n", 0)


# ---------------------------------------------------------------------- processes
class StageError(Exception):
    """A stage of a job failed: which one, what kind (timeout / stall / crash / exit_code / error), and the detail."""
    def __init__(self, stage, reason, detail, tail="", retry=True):
        Exception.__init__(self, "%s: %s: %s" % (stage, reason, detail))
        self.stage, self.reason, self.detail, self.tail, self.retry = stage, reason, detail, tail, retry


class Abort(Exception):
    """The job is no longer this worker's to run (cancelled, or its claim was taken over)."""


def say(*a):
    s = "%s  %s" % (time.strftime("%H:%M:%S"), " ".join(str(x) for x in a))
    try:
        print(s, flush=True)
    except Exception:       # a console that cannot show a character must not stop the worker
        print(s.encode("ascii", "replace").decode("ascii"), flush=True)


def scrub(s):
    """The queue is a public repository: the user's folder does not belong in a log."""
    home = str(Path.home())
    for h in (home, home.replace("\\", "\\\\"), home.replace("\\", "/")):
        if len(h) > 3:
            s = s.replace(h, "~")
    # nor the account or computer name (2026-12-05: a probe listed local program paths)
    for k in ("USERNAME", "USER", "COMPUTERNAME", "USERDOMAIN"):
        v = os.environ.get(k, "")
        if len(v) > 2:
            s = re.sub(re.escape(v), "<%s>" % k.lower(), s, flags=re.I)
    return s


def _tail_bytes(path, n=4000):
    try:
        with open(str(path), "rb") as f:
            f.seek(0, 2)
            f.seek(max(0, f.tell() - n))
            return f.read()
    except OSError:
        return b""


def tail_of(path, chars=6000):
    try:
        with open(str(path), "rb") as f:
            f.seek(0, 2)
            n = f.tell()
            f.seek(max(0, n - chars * 2))
            return scrub(f.read().decode("utf-8", "replace"))[-chars:]
    except Exception:
        return ""


def kill_tree(p):
    """Ends a process and everything it started. Godot's Windows console build is a small program that starts the
    real one: ending only the first leaves the game running with the output pipes open."""
    if p.poll() is None or platform.system() == "Windows":
        try:
            if psutil is not None:
                try:
                    procs = psutil.Process(p.pid).children(recursive=True) + [psutil.Process(p.pid)]
                except Exception:
                    procs = []
                for q in procs:
                    try:
                        q.kill()
                    except Exception:
                        pass
            if platform.system() == "Windows":
                subprocess.run(["taskkill", "/PID", str(p.pid), "/T", "/F"], stdout=subprocess.DEVNULL,
                               stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL, timeout=30)
            elif hasattr(os, "killpg"):
                import signal
                os.killpg(p.pid, getattr(signal, "SIGKILL", 9))
        except Exception:
            pass
    try:
        p.kill()
    except Exception:
        pass
    try:
        p.wait(timeout=20)
    except Exception:
        pass


def start(cmd, cwd, out, err):
    kw = {}
    if platform.system() == "Windows":
        kw["creationflags"] = getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)
    else:
        kw["start_new_session"] = True      # its own process group, so the whole group can be ended
    return subprocess.Popen([str(c) for c in cmd], cwd=str(cwd) if cwd else None, stdin=subprocess.DEVNULL,
                            stdout=out, stderr=err, **kw)


def run(cmd, cwd=None, check=True, quiet=False, timeout=None):
    """A short command, its output captured. Raises RuntimeError when it fails or runs over (and ends it)."""
    tmp = Path(os.environ.get("HR_WORKER_TMP", "") or (Path.home() / "hr-worker" / "tmp"))
    tmp.mkdir(parents=True, exist_ok=True)
    base = tmp / ("run_%d_%d" % (os.getpid(), int(time.time() * 1000) % 100000000))
    fo, fe = open(str(base) + ".out", "wb"), open(str(base) + ".err", "wb")
    p = None
    try:
        try:
            p = start(cmd, cwd, fo, fe)
        except OSError as e:
            raise RuntimeError("%s could not be started: %s" % (cmd[0], e))
        try:
            rc = p.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            kill_tree(p)
            raise RuntimeError("%s did not finish in %d s" % (" ".join(map(str, cmd[:3])), timeout))
    finally:
        if p is not None and p.poll() is None:
            kill_tree(p)
        fo.close()
        fe.close()
        so = Path(str(base) + ".out").read_bytes().decode("utf-8", "replace")
        se = Path(str(base) + ".err").read_bytes().decode("utf-8", "replace")
        for x in (".out", ".err"):
            try:
                os.remove(str(base) + x)
            except OSError:
                pass
    r = subprocess.CompletedProcess(cmd, rc, so, se)
    if check and rc != 0:
        raise RuntimeError("%s failed (%d): %s" % (" ".join(map(str, cmd[:4])), rc, scrub(se or so)[-800:]))
    if not quiet and so.strip():
        say(so.strip()[-400:])
    return r


def git(*a, cwd, check=True, timeout=None):
    return run(["git"] + list(a), cwd=cwd, check=check, quiet=True, timeout=timeout or T["git"])


class Worker:
    def __init__(self, o):
        self.o = o
        self.root = Path(o.root).expanduser().resolve()
        self.repo = self.root / "auto"          # the work tree: checked out at each job's commit (detached)
        self.queue = self.root / "queue"        # a second work tree on the queue branch
        self.outbox = self.root / "outbox"      # finished results, until the queue has them
        self.tags = set(t for t in o.tags.split(",") if t) | {o.name}
        self.host = "%s (%s %s)" % (o.name, platform.system(), platform.machine())
        self.hb = {"state": "starting"}
        self.hb_at = 0.0
        self.update_at = time.time()
        os.environ["HR_WORKER_TMP"] = str(self.root / "tmp")

    # ------------------------------------------------------------------ setup
    def setup(self):
        self.root.mkdir(parents=True, exist_ok=True)
        if not (self.repo / ".git").exists():
            say("Cloning the repository into %s (first run only; this can take a few minutes)..." % self.repo)
            run(["git", "clone", "--filter=blob:none", "--no-checkout", REPO, str(self.repo)], timeout=3600)
        git("fetch", "-q", "origin", DEV, QUEUE, cwd=self.repo, timeout=T["checkout"])
        if not (self.queue / ".git").exists():
            git("worktree", "add", "-f", str(self.queue), "origin/" + QUEUE, cwd=self.repo, timeout=T["checkout"])
        for tool in ("ffmpeg", "git"):
            if shutil.which(tool) is None:
                sys.exit("%s is not on PATH: see docs/REMOTE_RENDER_SETUP.md" % tool)
        if not Path(self.o.godot).exists():
            sys.exit("Godot not found at %s" % self.o.godot)
        v = run([self.o.godot, "--version"], check=False, quiet=True, timeout=120).stdout.strip()
        say("Godot", v)
        if not v.startswith("4.6"):
            sys.exit("This needs Godot 4.6-stable (the game's version); found %s" % v)
        self.godot_version = v
        shutil.rmtree(self.root / "tmp", ignore_errors=True)     # whatever a stopped run left behind

    def sync_queue(self):
        git("rebase", "--abort", cwd=self.queue, check=False)
        git("fetch", "-q", "origin", QUEUE, cwd=self.queue)
        git("reset", "-q", "--hard", "origin/" + QUEUE, cwd=self.queue)

    def push_queue(self, msg, paths, timeout=None):
        """Commits `paths` in the queue tree and pushes; False when someone else's push changed the same paths first
        (or the push could not be made)."""
        try:
            git("add", "--", *paths, cwd=self.queue)
            git("commit", "-q", "-m", msg, "--", *paths, cwd=self.queue)
            for _ in range(5):
                r = git("push", "-q", "origin", "HEAD:" + QUEUE, cwd=self.queue, check=False, timeout=timeout)
                if r.returncode == 0:
                    return True
                self.push_error = scrub((r.stderr or r.stdout).strip())[-600:]
                # only a push that lost a race (the queue moved on) is worth repeating: one the server refuses
                # (a file over its size limit) would be uploaded in full and refused again every time
                if any(x in self.push_error for x in ("remote rejected", "hook declined", "exceeds", "File size limit", "too large")):
                    break
                if git("pull", "-q", "--rebase", "origin", QUEUE, cwd=self.queue, check=False).returncode != 0:
                    break
        except RuntimeError as e:
            self.push_error = str(e)[-600:]
            say("queue push:", str(e)[-300:])
        try:
            self.sync_queue()
        except RuntimeError:
            pass
        return False

    # ------------------------------------------------------------------ heartbeat
    def beat(self, force=False, **fields):
        """Records what the worker is doing and, when the last push is old enough, pushes it to workers/<name>.json.
        During a job it also notices that the job was cancelled or its claim taken over (raises Abort)."""
        self.hb.update(fields)
        every = T["heartbeat"] if self.hb.get("job") else T["idle_heartbeat"]
        if not force and time.time() - self.hb_at < every:
            return
        self.hb_at = time.time()
        jid = self.hb.get("job")
        try:
            self.sync_queue()
            d = {"worker": self.o.name, "host": self.host, "version": SELF_HASH[:10], "updated_utc": utc_now()}
            if getattr(self, "rejected", None):
                d["rejected_update"] = self.rejected
            d.update({k: v for k, v in self.hb.items() if v is not None})
            (self.queue / "workers").mkdir(exist_ok=True)
            (self.queue / "workers" / (self.o.name + ".json")).write_text(json.dumps(d, indent=1), encoding="utf-8")
            self.push_queue("heartbeat %s: %s %s" % (self.o.name, d.get("state", ""), jid or ""),
                            ["workers/%s.json" % self.o.name])
        except Exception as e:      # the heartbeat never fails a job
            say("heartbeat not sent:", str(e)[-200:])
            return
        if jid and self.hb.get("claimed"):
            if (self.queue / "results" / jid / "meta.json").exists():
                raise Abort("the job has a result in the queue already (cancelled, or finished elsewhere)")
            c = self.queue / "claims" / jid
            if not c.exists() or parse_claim(c.read_text(encoding="utf-8", errors="replace"))["worker"] != self.o.name:
                raise Abort("the claim is no longer this worker's")

    # ------------------------------------------------------------------ jobs
    def heartbeat_of(self, worker):
        try:
            return json.loads((self.queue / "workers" / (worker + ".json")).read_text(encoding="utf-8"))
        except Exception:
            return None

    def next_job(self):
        self.sync_queue()
        # someone is playing the game on this machine (play.bat): no job takes the GPU until they stop
        p = self.root / "pause"
        if p.exists() and time.time() - p.stat().st_mtime < 6 * 3600:
            self.hb = {"state": "paused", "why": "the game is being played here"}
            return None
        jobs = []
        for j in (self.queue / "jobs").glob("*.json") if (self.queue / "jobs").exists() else []:
            try:
                spec = json.loads(j.read_text(encoding="utf-8"))
                jobs.append((-int(spec.get("priority") or 0), j.stem, spec))
            except Exception:
                continue        # an unreadable job file is not this worker's problem
        for _, jid, spec in sorted(jobs, key=lambda x: (x[0], x[1])):
            if (self.queue / "results" / jid / "meta.json").exists() or (self.outbox / jid / "meta.json").exists():
                continue
            want = spec.get("tag", "")
            if want and want not in self.tags:
                continue
            attempt, restarts = 1, 0
            cf = self.queue / "claims" / jid
            if cf.exists():
                c = parse_claim(cf.read_text(encoding="utf-8", errors="replace"))
                own = c["worker"] == self.o.name    # this worker's own claim: it is not running it, or it would not be here
                if not own:
                    r = git("log", "-1", "--format=%ct", "--", "claims/" + jid, cwd=self.queue, check=False)
                    committed = int(r.stdout.strip()) if r.stdout.strip().isdigit() else 0
                    if time.time() - last_heard(jid, c, self.heartbeat_of(c["worker"]), committed) < T["stale"]:
                        continue
                # A worker that was stopped, restarted or updated under its job did not fail it: the attempt is run
                # again under the same number (a job that takes its worker down every time still ends, after
                # max_restarts). A claim another worker went silent on is a failed attempt.
                attempt, restarts = c["attempt"], c["restarts"]
                if own and restarts < T["max_restarts"]:
                    restarts += 1
                    say("%s: taking this worker's own job back after a restart (attempt %d, restart %d)" % (jid, attempt, restarts))
                elif attempt >= T["max_attempts"]:
                    self.poison(jid, spec, c)
                    continue
                else:
                    attempt += 1
                    say("%s: taking over the claim of %s (attempt %d of %d)" % (jid, c["worker"], attempt, T["max_attempts"]))
            (self.queue / "claims").mkdir(exist_ok=True)
            cf.write_text(claim_text(self.host, self.o.name, attempt, restarts), encoding="utf-8")
            if self.push_queue("claim %s on %s (attempt %d%s)" % (jid, self.o.name, attempt, ", restart %d" % restarts if restarts else ""),
                               ["claims/" + jid]):
                spec["id"] = jid
                spec["_attempt"] = attempt
                spec["_restarts"] = restarts
                spec["_claimed"] = True
                return spec
        return None

    def poison(self, jid, spec, c):
        """A job claimed max_attempts times without a result: record it as failed so that nobody takes it again."""
        out = self.queue / "results" / jid
        out.mkdir(parents=True, exist_ok=True)
        why = "%d attempts%s, last by %s, and never finished" % (c["attempt"], " and %d restarts" % c["restarts"] if c["restarts"] else "", c["worker"])
        meta = {"id": jid, "name": spec.get("name", jid), "machine": self.host, "ok": False, "stage": "claim",
                "reason": "poisoned", "error": "claim: poisoned: " + why, "attempts": c["attempt"],
                "finished_utc": utc_now()}
        (out / "meta.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
        (out / "log.txt").write_text("---worker---\n%s  %s: %s. Run `hr_jobs.py retry %s` to queue it again.\n"
                                     % (utc_now(), jid, why, jid), encoding="utf-8")
        say("%s: FAILED (%s); not taken again without `hr_jobs.py retry`" % (jid, why))
        self.push_queue("result %s from %s (poisoned)" % (jid, self.o.name), ["results/" + jid])

    def bump_claim(self, jid, attempt, restarts=0):
        """Records the attempt number in the claim, so that a restart or another machine continues the count."""
        try:
            self.sync_queue()
            (self.queue / "claims" / jid).write_text(claim_text(self.host, self.o.name, attempt, restarts), encoding="utf-8")
            self.push_queue("claim %s on %s (attempt %d)" % (jid, self.o.name, attempt), ["claims/" + jid])
        except Exception as e:
            say("attempt count not recorded:", str(e)[-200:])

    def checkout(self, sha, timeout):
        git("fetch", "-q", "origin", DEV, cwd=self.repo, timeout=timeout)
        git("-c", "advice.detachedHead=false", "checkout", "-q", "--force", sha or ("origin/" + DEV), cwd=self.repo, timeout=timeout)
        git("clean", "-q", "-fd", "hollow-reign/src", "hollow-reign/assets", "hollow-reign/data", cwd=self.repo, timeout=timeout)
        # only code already on the development branch runs here (pushing there needs write access to the repository):
        # a job naming any other commit is refused
        if git("merge-base", "--is-ancestor", "HEAD", "origin/" + DEV, cwd=self.repo, check=False).returncode != 0:
            raise RuntimeError("refused: %s is not on the development branch" % (sha or "HEAD"))
        return git("rev-parse", "HEAD", cwd=self.repo).stdout.strip()

    def godot_cmd(self, spec, extra):
        game = str(self.repo / "hollow-reign")
        # the game ships on the Mobile renderer, so that is what a job gets unless it asks otherwise: "method" may be
        # "forward_plus" (Godot's desktop renderer) for the graphics comparisons, and "engine_args" adds engine options
        method = spec.get("method") or "mobile"
        cmd = [self.o.godot, "--path", game, "--rendering-method", method, "--resolution", spec.get("res", "1280x720"),
               "--fixed-fps", str(spec.get("fps", 30))]
        if platform.system() == "Windows":
            cmd += ["--rendering-driver", "vulkan"]        # the iPhone runs Metal; on Windows Vulkan is the nearest path
        return cmd + list(spec.get("engine_args", [])) + extra

    def stage(self, name, cmd, timeout, logs, progress=None, total=0, stall=False, unit="frames"):
        """Runs one stage's program to its end, watching it. `progress()` returns (units done, a value that changes
        whenever the output grows). Returns (exit code or None when it was closed after finishing its output, the
        output file, the error file). Raises StageError on a time limit or a stall."""
        self.run_no = getattr(self, "run_no", 0) + 1
        base = self.tmp / ("%s_%d" % (name, self.run_no))
        fo, fe = open(str(base) + ".out", "wb"), open(str(base) + ".err", "wb")
        t0 = time.time()
        changed, sig, done = t0, None, 0
        p = None
        say("%s: %s (limit %d s)" % (self.hb.get("job", ""), name, timeout))
        try:
            p = start(cmd, None, fo, fe)
            # "phase" tells a window that is black because the scene is still loading from one that is capturing
            phase = "scene_init" if name == "render" and total else None
            self.hb.update({"done": None, "total": total or None, "unit": unit if total else None, "phase": phase})
            self.beat(force=(name == "render"), stage=name, stage_started_utc=utc_now())
            while True:
                rc = p.poll()
                now = time.time()
                if progress is not None:
                    done, s = progress(Path(str(base) + ".out"))
                    if s != sig:
                        sig, changed = s, now
                    if phase == "scene_init" and done > 0:
                        phase = self.hb["phase"] = "capture"
                        say("%s: render: scene ready, first of %d %s after %.1f s; capturing" % (self.hb.get("job", ""), total, unit, now - t0))
                if rc is not None:
                    logs.append((name, self.attempt, "exit code %d after %.1f s" % (rc, now - t0), base))
                    return rc, Path(str(base) + ".out"), Path(str(base) + ".err")
                what = None
                if total and done >= total and now - changed <= T["exit_grace"]:
                    pass        # finishing: the time limit does not cut off a run that has written everything
                elif total and done >= total:
                    kill_tree(p)
                    logs.append((name, self.attempt, "all %d %s written, then no exit for %d s: closed by the worker after %.1f s"
                                 % (total, unit, T["exit_grace"], now - t0), base))
                    return None, Path(str(base) + ".out"), Path(str(base) + ".err")
                elif now - t0 > timeout:
                    what = ("timeout", "still running after %d s (the limit for this job's %s)%s%s" % (
                        timeout, name, ", %d of %d %s done" % (done, total, unit) if total else "",
                        ", still in scene init (nothing captured yet)" if phase == "scene_init" else ""))
                elif stall and now - changed > (T["stall_start"] if done == 0 else T["stall"]):
                    what = ("stall", "no new output for %d s (%s)" % (now - changed, "scene init: nothing captured yet" if phase == "scene_init"
                                                                      else "%d of %d %s done" % (done, total, unit) if total else "nothing written yet" if done == 0 else "output stopped growing"))
                if what:
                    kill_tree(p)
                    logs.append((name, self.attempt, "%s: %s" % what, base))
                    raise StageError(name, what[0], what[1], tail_of(str(base) + ".out") + "\n" + tail_of(str(base) + ".err", 2000))
                self.beat(done=done if total else None)
                time.sleep(T["tick"])
        finally:
            if p is not None and p.poll() is None:      # Ctrl+C, a cancelled job, anything unexpected: nothing is left running
                kill_tree(p)
            fo.close()
            fe.close()

    def do_job(self, spec):
        """Renders come first on this machine's GPU: while a job runs, <root>/gpu_busy exists (local AI tools wait
        for it to go) and any local AI model Ollama holds in video memory is unloaded. Without Ollama nothing happens."""
        flag = self.root / "gpu_busy"
        try:
            flag.write_text(str(spec.get("id", "")), encoding="utf-8")
            if spec.get("kind") != "probe" and shutil.which("ollama"):
                ps = subprocess.run(["ollama", "ps"], capture_output=True, text=True, timeout=20).stdout.splitlines()[1:]
                for line in ps:
                    if line.split():
                        subprocess.run(["ollama", "stop", line.split()[0]], capture_output=True, timeout=60)
        except Exception as e:      # never let this stop a render
            say("gpu gate:", str(e)[-200:])
        try:
            self._do_job(spec)
        finally:
            try:
                flag.unlink()
            except OSError:
                pass

    def _do_job(self, spec):
        jid = spec["id"]
        out = self.outbox / jid
        shutil.rmtree(out, ignore_errors=True)
        out.mkdir(parents=True)
        self.tmp = tmp = self.root / "tmp" / jid
        shutil.rmtree(tmp, ignore_errors=True)
        tmp.mkdir(parents=True)
        kind = spec.get("kind", "film")
        meta = {"id": jid, "name": spec.get("name", jid), "machine": self.host, "godot": getattr(self, "godot_version", ""),
                "res": spec.get("res", "1280x720"), "fps": spec.get("fps", 30), "kind": kind,
                "method": spec.get("method") or "mobile", "priority": int(spec.get("priority") or 0),
                "started_utc": utc_now()}
        game = self.repo / "hollow-reign"
        first = not (game / ".godot" / "imported").exists()
        lim = meta["limits_s"] = limits(spec, first)
        frames = int(spec.get("frames", 900))
        avi, shots, mp4 = tmp / "movie.avi", tmp / "shots", out / ("%s.mp4" % meta["name"])
        want_shots = len(set(shot_times(spec)))
        args = ["--", "--savedir=_w%s" % jid] + list(spec.get("args", []))
        logs, failures, render_log = [], [], [None, None]
        self.attempt = int(spec.get("_attempt", 1))
        self.hb = {"state": "working", "job": jid, "attempt": self.attempt, "claimed": bool(spec.get("_claimed")),
                   "priority": meta["priority"]}
        t0 = time.time()

        def s_checkout():
            say("%s: checkout (limit %d s)" % (jid, lim["checkout"]))
            self.beat(stage="checkout", stage_started_utc=utc_now())
            try:
                meta["commit"] = self.checkout(spec.get("sha", ""), lim["checkout"])
            except RuntimeError as e:
                raise StageError("checkout", "timeout" if "did not finish" in str(e) else "error", str(e)[-600:])

        def s_import():
            if override.exists():       # left by a run that was stopped
                override.unlink()
            ti = time.time()
            self.stage("import", [self.o.godot, "--headless", "--path", str(game), "--import"], lim["import"], logs)
            meta["import_s"] = round(meta.get("import_s", 0) + time.time() - ti, 1)

        def s_texture_import():
            # import settings of the textures Godot extracts from the models (not in the repository): set through the
            # editor's importer by tools/texture_import.gd, once per version of that script on this machine
            tex = game / "tools" / "texture_import.gd"
            stamp = game / ".godot" / "texture_import.stamp"
            if not tex.exists():
                return
            want = hashlib.sha1(tex.read_bytes()).hexdigest()
            if stamp.exists() and stamp.read_text() == want:
                return
            ti = time.time()
            self.stage("texture_import", [self.o.godot, "--headless", "--editor", "--path", str(game), "--script",
                                          "tools/texture_import.gd"], lim["texture_import"], logs)
            if stamp.parent.exists():
                stamp.write_text(want)
            meta["import_s"] = round(meta.get("import_s", 0) + time.time() - ti, 1)

        def s_render():
            tr = time.time()
            st = {}
            # Godot records a movie at the project's base size (1280x720) whatever --resolution says: the size
            # asked for is set as a window override for this run only (removed when the job ends)
            try:
                w, h = str(spec.get("res", "1280x720")).lower().split("x")
                override.write_text("[display]\n\nwindow/size/window_width_override=%d\nwindow/size/window_height_override=%d\n"
                                    % (int(w), int(h)), encoding="utf-8")
            except ValueError:
                pass
            if kind == "film":
                if avi.exists():
                    avi.unlink()
                cmd = self.godot_cmd(spec, ["--quit-after", str(frames), "--write-movie", str(avi)] + args)

                def prog(log):
                    # a scene may end the run itself before --quit-after (a route walked to its end): the movie
                    # is complete once Godot says it has closed it, whatever the frame count
                    n = avi_frames(avi, st)
                    if not st.get("closed") and n and b"Done recording movie" in _tail_bytes(log):
                        st["closed"] = True
                    return (max(n, frames) if st.get("closed") else n), fsize(avi)
                # (Godot ends a recording one frame short of --quit-after on some runs)
                rc, so, se = self.stage("render", cmd, lim["render"], logs, prog, max(1, frames - 1), stall=True)
                prog(so)
                n = avi_frames(avi, st)
            elif kind == "shots":
                shutil.rmtree(shots, ignore_errors=True)
                cmd = self.godot_cmd(spec, args + ["--shots=%s" % shots, "--at=%s" % spec.get("at", "3"),
                                                   "--name=%s" % spec.get("name", "shot")])

                def prog(log=None):
                    ps = sorted(shots.glob("*.png")) if shots.exists() else []
                    sizes = [fsize(p) for p in ps]
                    return len([s for s in sizes if s > 0]), tuple(sizes)
                rc, so, se = self.stage("render", cmd, lim["render"], logs, prog, want_shots, unit="stills")
                n = prog()[0]
            else:   # "godot": any other run, its log returned
                cmd = self.godot_cmd(spec, list(spec.get("godot_args", [])) + args)
                rc, so, se = self.stage("render", cmd, lim["render"], logs)
                n = 0
            render_log[0], render_log[1] = so, se
            meta["render_s"] = round(time.time() - tr, 1)
            meta["godot_rc"] = rc
            closed = bool(st.get("closed"))
            complete = (kind == "film" and (closed or n >= frames - 1)) or (kind == "shots" and n >= want_shots) or kind not in ("film", "shots")
            if rc is None:
                meta["warning"] = "Godot did not exit after its last %s: closed by the worker, the output kept" % (
                    "frame" if kind == "film" else "still")
                meta["render_s"] = round(meta["render_s"] - T["exit_grace"], 1)
            elif rc != 0 and not complete:
                raise StageError("render", "crash", "Godot ended with exit code %d after %s of %s %s" % (
                    rc, n, frames if kind == "film" else want_shots, "frames" if kind == "film" else "stills"),
                    tail_of(so) + "\n" + tail_of(se, 2000))
            elif kind == "film" and n == 0:
                raise StageError("render", "crash", "Godot ended (exit code 0) without a frame in the movie",
                                 tail_of(so) + "\n" + tail_of(se, 2000))
            elif rc != 0 and (closed or kind == "shots"):
                # everything was written (the movie closed, every still saved), then Godot fell over on its way out
                # (an access violation at exit, 3221225477, is a known one on Windows): the output is whole
                meta["warning"] = "Godot ended with exit code %d after it had written all its output; the output is complete" % rc
            text = so.read_bytes().decode("utf-8", "replace")
            if kind == "film" and n < frames - 1:
                meta["ended_early"] = True
                meta["ended_early_reason"] = "scene finished" if re.search(r"ROUTEWALK stop \d+ reached|scene finished|SCENE END", text) \
                    else "Godot closed the movie before --quit-after"
            # the size that was really rendered: Godot's Movie Maker and a window too large for the screen both
            # can differ from what was asked
            got = None
            if kind == "film":
                m = re.search(r"recording movie in (\d+)\D{1,6}?(\d+)", text)
                got = "%sx%s" % (m.group(1), m.group(2)) if m else None
            elif kind == "shots":
                for q in sorted(shots.glob("*.png")) if shots.exists() else []:
                    b = q.read_bytes()[:24]
                    if len(b) == 24 and b[12:16] == b"IHDR":
                        got = "%dx%d" % (int.from_bytes(b[16:20], "big"), int.from_bytes(b[20:24], "big"))
                        break
            if got:
                meta["res_actual"] = got
            if kind == "film":
                meta["frames"] = n      # (a scene may end the run before --quit-after)
                meta["frames_asked"] = frames
                meta["s_per_frame"] = round(meta["render_s"] / max(1, n), 4)
                meta["realtime_factor"] = round(meta["render_s"] / (max(1, n) / float(spec.get("fps", 30))), 3)

        def s_encode():
            if kind != "film":
                return
            te = time.time()
            enc = ["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi), "-c:v", "libx264", "-crf", str(spec.get("crf", 28)),
                   "-preset", "medium", "-pix_fmt", "yuv420p"]

            def prog(log=None):
                n = fsize(mp4)
                return (1 if n > 0 else 0), n
            rc, so, se = self.stage("encode", enc + ["-strict", "-2", "-c:a", "aac", "-b:a", "96k", str(mp4)], lim["encode"],
                                    logs, prog, stall=True)
            if rc != 0:
                # some FFmpeg builds refuse to encode AAC: the picture is what a render is for, so it is kept
                # without sound and the result says so (ask for "wav" to get the sound as a separate file)
                meta["audio"] = "none (%s)" % tail_of(se, 160).strip()
                rc, so, se = self.stage("encode", enc + ["-an", str(mp4)], lim["encode"], logs, prog, stall=True)
                if rc != 0:
                    raise StageError("encode", "exit_code", "ffmpeg ended with exit code %d" % rc, tail_of(se, 3000))
            if spec.get("wav"):
                flac = out / ("%s.flac" % meta["name"])
                rc, so, se = self.stage("encode", ["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi), "-vn", "-c:a",
                                                   "flac", str(flac)], lim["encode"], logs)
                if rc != 0:
                    raise StageError("encode", "exit_code", "ffmpeg (sound) ended with exit code %d" % rc, tail_of(se, 3000))
            # GitHub refuses any file over 100 MB: a larger film is cut into parts at keyframes, without re-encoding
            # (join them again with ffmpeg's concat, or play them in order)
            size = fsize(mp4)
            if size > T["max_file_mb"] * 1048576:
                secs = max(1.0, meta.get("frames", frames) / float(spec.get("fps", 30)))
                want = int(size // (T["max_file_mb"] * 1048576 * 0.8)) + 1
                for _ in range(3):
                    for q in out.glob("%s_part*.mp4" % meta["name"]):
                        q.unlink()
                    rc, so, se = self.stage("encode", ["ffmpeg", "-y", "-loglevel", "error", "-i", str(mp4), "-c", "copy", "-f", "segment",
                                                       "-segment_time", "%.2f" % (secs / want), "-reset_timestamps", "1",
                                                       str(out / ("%s_part%%02d.mp4" % meta["name"]))], lim["encode"], logs)
                    parts = sorted(out.glob("%s_part*.mp4" % meta["name"]))
                    if rc != 0 or not parts:
                        raise StageError("encode", "exit_code", "ffmpeg could not cut the %.0f MB film into parts (exit code %d)" % (
                            size / 1048576.0, rc), tail_of(se, 3000))
                    if max(fsize(q) for q in parts) <= 99 * 1048576:
                        break
                    want *= 2
                else:
                    raise StageError("encode", "error", "the film (%.0f MB) could not be cut into parts under 100 MB" % (size / 1048576.0), retry=False)
                mp4.unlink()
                meta["parts"] = [q.name for q in parts]
                meta["note"] = "the film is %.0f MB, over GitHub's file limit: sent as %d parts cut at keyframes, not re-encoded" % (
                    size / 1048576.0, len(parts))
            meta["encode_s"] = round(time.time() - te, 1)

        override = game / "override.cfg"
        def s_probe():
            # kind "probe": a read-only hardware report (tools/local_llm_probe.py); kind "llm": a task for the local
            # model (tools/hr_llm.py, Ollama on this machine only), with its compile and test checks
            if kind == "probe":
                cmd, name, lim_s = [sys.executable, str(game / "tools" / "local_llm_probe.py")], "probe.json", 180
            else:
                # the task is read from the development branch (tools/llm_tasks/<id>.json), never from the queue, and
                # run in its own working copy with a bare environment: no home folder, app data or credentials
                tid = re.sub(r"[^a-z0-9_]", "", str(spec.get("task", {}).get("id", "")).lower())
                ws = self.root / "llm_ws"
                if not (ws / ".git").exists():
                    git("worktree", "add", "-f", "--detach", str(ws), "HEAD", cwd=self.repo)
                git("-c", "advice.detachedHead=false", "checkout", "-q", "--force", meta["commit"], cwd=ws)
                git("clean", "-q", "-fd", "--", "hollow-reign/tools", "hollow-reign/tests", "hollow-reign/src", cwd=ws, check=False)
                wgame = ws / "hollow-reign"
                task = wgame / "tools" / "llm_tasks" / (tid + ".json")
                if not tid or not task.exists():
                    raise StageError("render", "error", "refused: no task file tools/llm_tasks/%s.json on the branch" % tid, retry=False)
                box = self.root / "llm_box"
                for d in ("home", "tmp", "appdata", "local"):
                    (box / d).mkdir(parents=True, exist_ok=True)
                env = {k: os.environ[k] for k in ("PATH", "SYSTEMROOT", "COMSPEC", "PATHEXT", "NUMBER_OF_PROCESSORS",
                                                  "PROCESSOR_ARCHITECTURE", "OS", "WINDIR") if k in os.environ}
                env.update({"HOME": str(box / "home"), "USERPROFILE": str(box / "home"), "TEMP": str(box / "tmp"),
                            "TMP": str(box / "tmp"), "APPDATA": str(box / "appdata"), "LOCALAPPDATA": str(box / "local"),
                            "GIT_CONFIG_NOSYSTEM": "1", "GIT_TERMINAL_PROMPT": "0", "PYTHONNOUSERSITE": "1"})
                cmd = [sys.executable, "-I", str(game / "tools" / "hr_llm.py"), str(task), str(out), self.o.godot]
                name, lim_s, game_cwd = "", int(spec.get("timeout") or 2400), wgame
            r = subprocess.run(cmd, cwd=str(game_cwd if kind == "llm" else game), capture_output=True, text=True,
                               timeout=lim_s, env=env if kind == "llm" else None)
            if name:
                (out / name).write_text(scrub(r.stdout or "{}"), encoding="utf-8")
            for f in out.glob("*.*"):
                if f.suffix in (".json", ".txt", ".md", ".patch", ".py", ".gd"):
                    f.write_text(scrub(f.read_text(encoding="utf-8", errors="replace")), encoding="utf-8")
            if kind == "llm":           # the model's edits never stay
                git("checkout", "-q", "--force", "--", ".", cwd=self.root / "llm_ws", check=False)
                git("clean", "-q", "-fd", "--", "hollow-reign/tools", "hollow-reign/tests", "hollow-reign/src", cwd=self.root / "llm_ws", check=False)
            if r.returncode != 0:
                raise StageError("render", "exit_code", scrub(r.stderr or "")[-600:], retry=False)

        stages = [("checkout", s_checkout), ("import", s_import), ("texture_import", s_texture_import),
                  ("render", s_render), ("encode", s_encode)]
        if kind == "probe":
            stages = [("checkout", s_checkout), ("render", s_probe)]
        elif kind == "llm":
            stages = [("checkout", s_checkout), ("import", s_import), ("render", s_probe)]
        i = 0
        try:
            while i < len(stages):
                try:
                    stages[i][1]()
                    i += 1
                except StageError as e:
                    failures.append({"stage": e.stage, "reason": e.reason, "detail": e.detail, "attempt": self.attempt,
                                     "utc": utc_now(), "tail": e.tail})
                    say("%s: %s FAILED on attempt %d of %d (%s: %s)" % (jid, e.stage, self.attempt, T["max_attempts"],
                                                                         e.reason, e.detail))
                    if not e.retry or self.attempt >= T["max_attempts"]:
                        meta.update({"ok": False, "stage": e.stage, "reason": e.reason,
                                     "error": scrub("%s: %s: %s" % (e.stage, e.reason, e.detail))[-1500:]})
                        break
                    self.attempt += 1
                    self.hb["attempt"] = self.attempt
                    if spec.get("_claimed"):
                        self.bump_claim(jid, self.attempt, int(spec.get("_restarts", 0)))
            if "ok" not in meta:
                meta["ok"] = meta.get("godot_rc") in (0, None) or "after it had written all its output" in meta.get("warning", "")
                if meta["ok"] and meta.get("res_actual") and meta["res_actual"] != str(meta["res"]).lower():
                    meta.update({"ok": False, "stage": "render", "reason": "resolution",
                                 "error": "render: resolution: rendered at %s, not the %s asked for (the output is kept%s)" % (
                                     meta["res_actual"], meta["res"], "; a window cannot be larger than this machine's screen" if kind == "shots" else "")})
                if not meta["ok"] and "error" not in meta:
                    meta.update({"stage": "render", "reason": "exit_code",
                                 "error": "render: exit_code: Godot wrote its output and ended with exit code %s" % meta["godot_rc"]})
        except Abort as e:
            say("%s: stopped (%s)" % (jid, e))
            try:
                if override.exists():
                    override.unlink()
            except OSError:
                pass
            shutil.rmtree(out, ignore_errors=True)
            shutil.rmtree(tmp, ignore_errors=True)
            self.hb = {"state": "idle", "last_job": jid, "last_result": "stopped: %s" % e}
            return
        except Exception as e:      # the job fails, the worker keeps running
            meta.update({"ok": False, "stage": stages[min(i, len(stages) - 1)][0], "reason": "error",
                         "error": scrub("%s: error: %s" % (stages[min(i, len(stages) - 1)][0], str(e)))[-1500:]})
            logs.append(("worker", self.attempt, scrub(traceback.format_exc())[-3000:], None))
        try:
            if override.exists():
                override.unlink()
        except OSError:
            pass
        if shots.exists():
            for p in sorted(shots.glob("*.png")):
                shutil.copy(str(p), str(out / p.name))
        meta["attempts"] = self.attempt
        if failures:
            meta["failures"] = [{k: v for k, v in f.items() if k != "tail"} for f in failures]
        meta["total_s"] = round(time.time() - t0, 1)
        meta["finished_utc"] = utc_now()
        # the log: Godot's own output of the last render first (the coordinator reads its numbers), then what the
        # worker did stage by stage, then the end of the output of every stage that failed
        txt = ""
        if render_log[0] is not None:
            txt = (render_log[0].read_bytes().decode("utf-8", "replace")[-400000:] + "\n---stderr---\n"
                   + render_log[1].read_bytes().decode("utf-8", "replace")[-100000:])
        txt += "\n---worker---\n%s on %s, %s\n" % (jid, self.host, "ok" if meta["ok"] else "FAILED at " + str(meta.get("error")))
        txt += "limits (s): %s\n" % json.dumps(lim, sort_keys=True)
        for name, att, what, _ in logs:
            txt += "[attempt %d] %s: %s\n" % (att, name, what)
        for f in failures:
            txt += "\n=== %s failed on attempt %d at %s: %s: %s ===\n--- the end of its output ---\n%s\n" % (
                f["stage"], f["attempt"], f["utc"], f["reason"], f["detail"], f["tail"])
        if not meta["ok"] and not failures:
            for name, att, what, base in logs[-1:]:
                if base is not None:
                    txt += "\n=== the end of the output of %s ===\n%s\n%s\n" % (name, tail_of(str(base) + ".out"), tail_of(str(base) + ".err", 2000))
        (out / "log.txt").write_text(scrub(txt), encoding="utf-8")
        (out / "meta.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
        shutil.rmtree(tmp, ignore_errors=True)
        say("%s: %s, %s s render, %s s total%s" % (jid, "ok" if meta["ok"] else "FAILED (%s)" % meta.get("error"),
                                                   meta.get("render_s"), meta.get("total_s"),
                                                   " (%s)" % meta["warning"] if meta.get("warning") else ""))
        self.hb = {"state": "working", "job": jid, "attempt": self.attempt, "claimed": False, "stage": "upload",
                   "stage_started_utc": utc_now()}
        say("%s: upload (limit %d s a push)" % (jid, lim["upload"]))
        self.flush_outbox()
        self.hb = {"state": "idle", "last_job": jid, "last_result": "ok" if meta["ok"] else meta.get("error", "failed")[:200]}

    def flush_outbox(self):
        """Sends every finished result the queue does not have yet. A result whose push keeps being refused while
        the queue itself is reachable (too large, most likely) is sent without its large files, marked as failed at
        the upload stage."""
        for d in sorted(self.outbox.glob("*")) if self.outbox.exists() else []:
            if not (d / "meta.json").exists():
                continue
            jid = d.name
            try:
                self.sync_queue()
            except RuntimeError as e:
                say("%s: result kept in the outbox, the queue cannot be reached (%s)" % (jid, str(e)[-200:]))
                return
            dst = self.queue / "results" / jid
            if (dst / "meta.json").exists():      # cancelled meanwhile, or finished by a worker that took the claim over
                say("%s: the queue already has a result for it; this one is dropped" % jid)
                shutil.rmtree(d, ignore_errors=True)
                continue
            meta = json.loads((d / "meta.json").read_text(encoding="utf-8"))
            try:
                self.beat(force=bool(self.hb.get("job")), stage="upload" if self.hb.get("job") else None)
            except Abort:
                pass
            shutil.rmtree(dst, ignore_errors=True)
            shutil.copytree(str(d), str(dst), ignore=shutil.ignore_patterns(".tries"))
            t = time.time()
            if self.push_queue("result %s from %s (%s)" % (jid, self.o.name, "ok" if meta.get("ok") else "failed"),
                               ["results/" + jid], timeout=T["push"]):
                shutil.rmtree(d, ignore_errors=True)
                say("%s: result sent (%.1f s)" % (jid, time.time() - t))
                continue
            tries = d / ".tries"
            n = (int(tries.read_text()) if tries.exists() else 0) + 1
            if any(fsize(p) > 100 * 1048576 for p in d.glob("*")):
                n = T["upload_tries"]       # a file over GitHub's limit will never be accepted
            tries.write_text(str(n))
            why_not = getattr(self, "push_error", "")
            say("%s: the result could not be pushed (try %d); it stays in the outbox. git said: %s" % (jid, n, why_not[-300:]))
            if n == T["upload_tries"]:
                big = [p for p in d.glob("*") if p.suffix in (".mp4", ".flac", ".png")]
                size = sum(p.stat().st_size for p in big)
                for p in big:
                    p.unlink()
                why = "upload: error: the result (%.1f MB) was refused %d times; sent without its files. git said: %s" % (
                    size / 1048576.0, n, why_not[-400:])
                meta.update({"ok": False, "stage": "upload", "reason": "error", "error": why})
                (d / "meta.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
                with open(str(d / "log.txt"), "a", encoding="utf-8") as f:
                    f.write("\n=== upload failed at %s: %s ===\n" % (utc_now(), why))

    def bench(self):
        spec = dict(BENCH)
        spec["id"] = "bench_%s_%s" % (self.o.name, time.strftime("%Y%m%d_%H%M%S"))
        spec["name"] = "bench_duel_30s_%s" % self.o.name
        self.sync_queue()
        self.do_job(spec)

    def reload_if_changed(self):
        # The worker runs from its own copy (root/bin, see main) and takes a new version only from the development
        # branch's tip: a job's checkout of an older commit must never swap an older worker in (that is how the AAC
        # fix was lost for a few films). The new version must pass its own --selfcheck on this machine first.
        self.update_at = time.time()
        try:
            git("fetch", "-q", "origin", DEV, cwd=self.repo, timeout=T["checkout"])
            r = subprocess.run(["git", "show", "origin/%s:hollow-reign/tools/hr_worker.py" % DEV], cwd=str(self.repo),
                               capture_output=True, stdin=subprocess.DEVNULL, timeout=T["git"])
        except Exception as e:
            say("update check failed:", str(e)[-200:])
            return
        if r.returncode != 0 or not r.stdout or r.stdout == open(__file__, "rb").read():
            return
        h = hashlib.sha1(r.stdout).hexdigest()
        here = Path(__file__).resolve()
        bad = here.parent / "rejected.txt"     # a version rejected once is never retried: a one-off failure needs a new version
        if bad.exists() and h in bad.read_text():
            return
        new = here.parent / "hr_worker_new.py"
        new.write_bytes(r.stdout)
        try:
            c = subprocess.run([sys.executable, "-B", str(new), "--selfcheck"], capture_output=True, stdin=subprocess.DEVNULL, timeout=180)
            ok, why = c.returncode == 0 and b"selfcheck ok" in c.stdout, (c.stdout + c.stderr)[-600:].decode("utf-8", "replace")
        except Exception as e:
            ok, why = False, str(e)
        if not ok:
            with open(str(bad), "a") as f:
                f.write(h + "\n")
            say("A NEW WORKER VERSION (%s) FAILED ITS SELF-CHECK AND WAS NOT INSTALLED. Still running the old one. "
                "Tell Claude:\n%s" % (h[:10], scrub(why)))
            self.hb["rejected_update"] = h[:10]
            self.rejected = {"version": h[:10], "why": scrub(why)[-400:]}      # kept in every heartbeat from now on
            return
        shutil.copy(str(here), str(here.parent / "hr_worker_prev.py"))
        here.write_bytes(r.stdout)
        say("worker updated from the development branch (%s): restarting as the new version" % h[:10])
        os.execv(sys.executable, [sys.executable, str(here)] + sys.argv[1:])

    def loop(self):
        say("Worker '%s' ready (tags: %s). Waiting for jobs on %s. Ctrl+C to stop." % (self.o.name, ",".join(sorted(self.tags)), QUEUE))
        self.hb = {"state": "idle"}
        while True:
            spec = None
            try:
                self.flush_outbox()
                spec = self.next_job()
            except Exception as e:
                say("queue error:", str(e)[-300:])
            if spec:
                try:
                    self.do_job(spec)
                except Exception:       # nothing a job does may stop the worker
                    say("job %s: unexpected error\n%s" % (spec.get("id"), scrub(traceback.format_exc())[-2000:]))
                    self.hb = {"state": "idle", "last_job": spec.get("id"), "last_result": "worker error"}
                if self.o.once:
                    return
                self.reload_if_changed()
                continue
            try:
                self.beat()
            except Abort:
                pass
            if time.time() - self.update_at > T["update_check"]:
                self.reload_if_changed()
            time.sleep(T["poll"])


SELF_HASH = hashlib.sha1(open(__file__, "rb").read()).hexdigest()


def selfcheck():
    """Run by the running worker on a new version of this file before it installs it: the parts that differ between
    machines (starting, watching and ending a process tree; file and time handling) must work here."""
    import tempfile
    d = Path(tempfile.mkdtemp(prefix="hr_selfcheck_"))
    os.environ["HR_WORKER_TMP"] = str(d)
    try:
        c = parse_claim(claim_text("x (Windows AMD64)", "x", 2))
        assert c["attempt"] == 2 and c["worker"] == "x" and abs(c["time"] - time.time()) < 100, c
        assert parse_claim("rtx (Windows AMD64)\n2026-11-30 12:47:56\n") == {"host": "rtx (Windows AMD64)", "time": None, "attempt": 1, "worker": "rtx", "restarts": 0}
        assert parse_claim(claim_text("x", "x", 1, 2))["restarts"] == 2
        lim = limits({"kind": "film", "frames": 900, "res": "1280x720"})
        assert 0 < lim["render"] <= T["film_cap"] and limits({"kind": "shots", "at": "30,62,70", "res": "2868x1320", "timeout": 77})["render"] == 77
        assert run([sys.executable, "-c", "print('hello')"], quiet=True, timeout=60).stdout.strip() == "hello"
        # a program that starts a child and then hangs: both must be gone after the time limit
        mark = d / "child_alive"
        child = "import time,sys\nwhile True:\n open(sys.argv[1],'w').write(str(time.time())); time.sleep(0.2)\n"
        parent = "import subprocess,sys,time\nsubprocess.Popen([sys.executable,'-c',%r,sys.argv[1]])\ntime.sleep(600)\n" % child
        t = time.time()
        try:
            run([sys.executable, "-c", parent, str(mark)], quiet=True, timeout=4)
            raise AssertionError("the time limit did not apply")
        except RuntimeError as e:
            assert "did not finish" in str(e), e
        assert time.time() - t < 40, "ending the process took too long"
        time.sleep(1.5)
        assert mark.exists(), "the test child never started"
        assert time.time() - float(mark.read_text() or 0) > 1.0, "the child process survived its parent being ended"
        assert shutil.which("git"), "git is not on PATH"
    finally:
        shutil.rmtree(str(d), ignore_errors=True)
    print("selfcheck ok")


def main():
    if "--selfcheck" in sys.argv:
        selfcheck()
        return
    # run from a stable copy outside the work tree that jobs check out
    root = Path(next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--root=")), "~/hr-worker")).expanduser().resolve()
    stable = root / "bin" / "hr_worker.py"
    if Path(__file__).resolve() != stable.resolve():
        stable.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(__file__, stable)
        os.execv(sys.executable, [sys.executable, str(stable)] + sys.argv[1:])
    ap = argparse.ArgumentParser()
    ap.add_argument("--name", required=True)
    ap.add_argument("--godot", required=True)
    ap.add_argument("--root", default="~/hr-worker")
    ap.add_argument("--tags", default="")
    ap.add_argument("--once", action="store_true")
    ap.add_argument("--bench", action="store_true")
    o = ap.parse_args()
    w = Worker(o)
    w.setup()
    if o.bench:
        w.bench()
        return
    w.loop()


if __name__ == "__main__":
    main()
