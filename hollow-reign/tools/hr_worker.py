#!/usr/bin/env python3
"""Hollow Reign render worker: runs capture jobs that the coordinator (Claude in the cloud) queues, on this machine's
GPU, and sends the results back. Same Godot 4.6 build, Mobile renderer, resolution and fixed 30 fps everywhere, so a
render here matches the cloud's except for speed.

How it talks to the coordinator: through git, on a queue branch of the same GitHub repository (never the development
branch, so nothing here can conflict with development):
    jobs/<id>.json        written by the coordinator: what to render, at which development commit
    claims/<id>           written by the worker that takes the job (one file per job: if two workers race, the second
                          one's push is rejected and it moves on)
    results/<id>/...      the worker's output: video (mp4), screenshots (png), log, meta.json (timings, machine)

Setup (once): see hollow-reign/docs/REMOTE_RENDER_SETUP.md. Then leave it running:
    python3 hr_worker.py --name rtx --godot "C:/Godot/Godot_v4.6-stable_win64_console.exe"
    python3 hr_worker.py --name m5 --godot "/Applications/Godot.app/Contents/MacOS/Godot"
Options: --root DIR (default ~/hr-worker), --tags a,b (jobs may ask for a tag), --once (one job, then exit),
--bench (run the standard benchmark now and send the result).
Needs: git (signed in to GitHub), python 3.9+, ffmpeg on PATH, Godot 4.6-stable. Standard library only.
"""
import argparse, json, os, platform, shutil, subprocess, sys, time
from pathlib import Path

REPO = "https://github.com/markusbrown123/auto.git"
DEV = "claude/hollow-reign-game-dev-srhrwr"
QUEUE = "hr-render-queue"
POLL = 30
BENCH = {"id": "bench", "name": "bench_duel_30s", "kind": "film", "frames": 900, "res": "1280x720",
         "args": ["--demo=hollow_soldier", "--bot=3", "--skip_intro", "--body=m"]}


def run(cmd, cwd=None, check=True, quiet=False, timeout=None):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=timeout)
    if check and r.returncode != 0:
        raise RuntimeError("%s failed (%d): %s" % (" ".join(map(str, cmd[:4])), r.returncode, (r.stderr or r.stdout)[-800:]))
    if not quiet and r.stdout.strip():
        print(r.stdout.strip()[-400:])
    return r


def git(*a, cwd, check=True):
    return run(["git"] + list(a), cwd=cwd, check=check, quiet=True)


class Worker:
    def __init__(self, o):
        self.o = o
        self.root = Path(o.root).expanduser().resolve()
        self.repo = self.root / "auto"          # the work tree: checked out at each job's commit (detached)
        self.queue = self.root / "queue"        # a second work tree on the queue branch
        self.tags = set(t for t in o.tags.split(",") if t) | {o.name}
        self.host = "%s (%s %s)" % (o.name, platform.system(), platform.machine())

    # ------------------------------------------------------------------ setup
    def setup(self):
        self.root.mkdir(parents=True, exist_ok=True)
        if not (self.repo / ".git").exists():
            print("Cloning the repository into %s (first run only; this can take a few minutes)..." % self.repo)
            run(["git", "clone", "--filter=blob:none", "--no-checkout", REPO, str(self.repo)])
        git("fetch", "-q", "origin", DEV, QUEUE, cwd=self.repo)
        if not (self.queue / ".git").exists():
            git("worktree", "add", "-f", str(self.queue), "origin/" + QUEUE, cwd=self.repo)
        for tool in ("ffmpeg", "git"):
            if shutil.which(tool) is None:
                sys.exit("%s is not on PATH: see docs/REMOTE_RENDER_SETUP.md" % tool)
        if not Path(self.o.godot).exists():
            sys.exit("Godot not found at %s" % self.o.godot)
        v = run([self.o.godot, "--version"], check=False, quiet=True).stdout.strip()
        print("Godot", v)
        if not v.startswith("4.6"):
            sys.exit("This needs Godot 4.6-stable (the game's version); found %s" % v)
        self.godot_version = v

    def sync_queue(self):
        git("fetch", "-q", "origin", QUEUE, cwd=self.queue)
        git("reset", "-q", "--hard", "origin/" + QUEUE, cwd=self.queue)

    def push_queue(self, msg, paths):
        """Commits `paths` in the queue tree and pushes; False when someone else's push changed the same paths first."""
        git("add", "--", *paths, cwd=self.queue)
        git("commit", "-q", "-m", msg, cwd=self.queue)
        for _ in range(5):
            if git("push", "-q", "origin", "HEAD:" + QUEUE, cwd=self.queue, check=False).returncode == 0:
                return True
            if git("pull", "-q", "--rebase", "origin", QUEUE, cwd=self.queue, check=False).returncode != 0:
                git("rebase", "--abort", cwd=self.queue, check=False)
                self.sync_queue()
                return False
        return False

    # ------------------------------------------------------------------ jobs
    def next_job(self):
        self.sync_queue()
        jobs = sorted((self.queue / "jobs").glob("*.json")) if (self.queue / "jobs").exists() else []
        for j in jobs:
            jid = j.stem
            if (self.queue / "claims" / jid).exists() or (self.queue / "results" / jid / "meta.json").exists():
                continue
            spec = json.loads(j.read_text())
            want = spec.get("tag", "")
            if want and want not in self.tags:
                continue
            (self.queue / "claims").mkdir(exist_ok=True)
            (self.queue / "claims" / jid).write_text(self.host + "\n" + time.strftime("%Y-%m-%d %H:%M:%S") + "\n")
            if self.push_queue("claim %s on %s" % (jid, self.o.name), ["claims/" + jid]):
                spec["id"] = jid
                return spec
        return None

    def checkout(self, sha):
        git("fetch", "-q", "origin", DEV, cwd=self.repo)
        git("-c", "advice.detachedHead=false", "checkout", "-q", "--force", sha or ("origin/" + DEV), cwd=self.repo)
        git("clean", "-q", "-fd", "hollow-reign/src", "hollow-reign/assets", "hollow-reign/data", cwd=self.repo)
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

    def do_job(self, spec):
        jid = spec["id"]
        out = self.queue / "results" / jid
        if out.exists():
            shutil.rmtree(out)
        out.mkdir(parents=True)
        tmp = self.root / "tmp" / jid
        shutil.rmtree(tmp, ignore_errors=True)
        tmp.mkdir(parents=True)
        meta = {"id": jid, "name": spec.get("name", jid), "machine": self.host, "godot": getattr(self, "godot_version", ""),
                "res": spec.get("res", "1280x720"), "fps": spec.get("fps", 30), "kind": spec.get("kind", "film"),
                "method": spec.get("method") or "mobile"}
        t0 = time.time()
        try:
            meta["commit"] = self.checkout(spec.get("sha", ""))
            ti = time.time()
            run([self.o.godot, "--headless", "--path", str(self.repo / "hollow-reign"), "--import"], check=False, quiet=True,
                timeout=3600)
            # import settings of the textures Godot extracts from the models (not in the repository): set through the
            # editor's importer by tools/texture_import.gd, once per version of that script on this machine
            tex = self.repo / "hollow-reign" / "tools" / "texture_import.gd"
            stamp = self.repo / "hollow-reign" / ".godot" / "texture_import.stamp"
            if tex.exists():
                want = _h.sha1(tex.read_bytes()).hexdigest()
                if not stamp.exists() or stamp.read_text() != want:
                    run([self.o.godot, "--headless", "--editor", "--path", str(self.repo / "hollow-reign"), "--script",
                         "tools/texture_import.gd"], check=False, quiet=True, timeout=3600)
                    stamp.write_text(want)
            meta["import_s"] = round(time.time() - ti, 1)
            args = ["--", "--savedir=_w%s" % jid] + list(spec.get("args", []))
            log = out / "log.txt"
            tr = time.time()
            if spec.get("kind", "film") == "film":
                avi = tmp / "movie.avi"
                cmd = self.godot_cmd(spec, ["--quit-after", str(spec.get("frames", 900)), "--write-movie", str(avi)] + args)
            elif spec["kind"] == "shots":
                cmd = self.godot_cmd(spec, args + ["--shots=%s" % (tmp / "shots"), "--at=%s" % spec.get("at", "3"),
                                                   "--name=%s" % spec.get("name", "shot")])
            else:   # "godot": any other run, its log returned
                cmd = self.godot_cmd(spec, list(spec.get("godot_args", [])) + args)
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=int(spec.get("timeout", 7200)))
            meta["render_s"] = round(time.time() - tr, 1)
            meta["godot_rc"] = r.returncode
            log.write_text((r.stdout or "")[-400000:] + "\n---stderr---\n" + (r.stderr or "")[-100000:])
            if spec.get("kind", "film") == "film":
                frames = int(spec.get("frames", 900))
                meta["frames"] = frames
                meta["s_per_frame"] = round(meta["render_s"] / frames, 4)
                meta["realtime_factor"] = round(meta["render_s"] / (frames / float(spec.get("fps", 30))), 3)
                te = time.time()
                enc = ["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi), "-c:v", "libx264", "-crf", str(spec.get("crf", 28)),
                       "-preset", "medium", "-pix_fmt", "yuv420p"]
                mp4 = str(out / ("%s.mp4" % meta["name"]))
                try:
                    run(enc + ["-strict", "-2", "-c:a", "aac", "-b:a", "96k", mp4])
                except RuntimeError as e:
                    # some FFmpeg builds refuse to encode AAC: the picture is what a render is for, so it is kept
                    # without sound and the result says so (ask for "wav" to get the sound as a separate file)
                    meta["audio"] = "none (%s)" % str(e)[-160:].strip()
                    run(enc + ["-an", mp4])
                meta["encode_s"] = round(time.time() - te, 1)
                if spec.get("wav"):
                    run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi), "-vn", "-c:a", "flac", str(out / ("%s.flac" % meta["name"]))])
            if (tmp / "shots").exists():
                for p in sorted((tmp / "shots").glob("*.png")):
                    shutil.copy(p, out / p.name)
            meta["ok"] = r.returncode == 0
        except Exception as e:      # the job fails, the worker keeps running
            meta["ok"] = False
            meta["error"] = str(e)[-1500:]
        meta["total_s"] = round(time.time() - t0, 1)
        (out / "meta.json").write_text(json.dumps(meta, indent=1))
        shutil.rmtree(tmp, ignore_errors=True)
        ok = self.push_queue("result %s from %s (%s)" % (jid, self.o.name, "ok" if meta.get("ok") else "failed"),
                             ["results/" + jid])
        print("%s  %s: %s, %s s render, %s s total%s" % (time.strftime("%H:%M:%S"), jid, "ok" if meta.get("ok") else "FAILED",
              meta.get("render_s"), meta.get("total_s"), "" if ok else " (result push failed: will retry next loop)"))

    def bench(self):
        spec = dict(BENCH)
        spec["id"] = "bench_%s_%s" % (self.o.name, time.strftime("%Y%m%d_%H%M%S"))
        spec["name"] = "bench_duel_30s_%s" % self.o.name
        self.sync_queue()
        self.do_job(spec)

    def reload_if_changed(self):
        # The worker runs from its own copy (root/bin, see main) and takes a new version only from the development
        # branch's tip: a job's checkout of an older commit must never swap an older worker in (that is how the AAC
        # fix was lost for a few films).
        git("fetch", "-q", "origin", DEV, cwd=self.repo)
        r = subprocess.run(["git", "show", "origin/%s:hollow-reign/tools/hr_worker.py" % DEV], cwd=self.repo, capture_output=True)
        if r.returncode == 0 and r.stdout and r.stdout != open(__file__, "rb").read():
            Path(__file__).write_bytes(r.stdout)
            print("worker updated from the development branch: restarting as the new version")
            os.execv(sys.executable, [sys.executable, __file__] + sys.argv[1:])

    def loop(self):
        print("Worker '%s' ready (tags: %s). Waiting for jobs on %s. Ctrl+C to stop." % (self.o.name, ",".join(sorted(self.tags)), QUEUE))
        while True:
            try:
                spec = self.next_job()
            except Exception as e:
                print("queue error:", str(e)[-300:])
                spec = None
            if spec:
                self.do_job(spec)
                if self.o.once:
                    return
                self.reload_if_changed()
                continue
            time.sleep(POLL)


import hashlib as _h
SELF_HASH = _h.sha1(open(__file__, "rb").read()).hexdigest()


def main():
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
