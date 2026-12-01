# Hollow Reign render queue

Work queue for the owner's render machines (`hollow-reign/tools/hr_worker.py` on the development branch; the
coordinator's side is `hollow-reign/tools/hr_jobs.py`). Never merged into anything. Old results are pruned from time
to time.

| Path | Written by | What |
|---|---|---|
| `jobs/<id>.json` | coordinator | What to render and at which commit. Optional: `priority` (higher first, default 0), `timeout` (seconds, replaces the render limit), `timeouts` (per stage). |
| `claims/<id>` | worker | Who took the job: machine, time (UTC, ending in `Z`; claims from before 2026-12 hold a local time), `attempt N`, `worker NAME`. |
| `workers/<name>.json` | worker | Heartbeat: job, stage, frames or stills done / total, last update (UTC). About every 2 minutes during a job, every 15 minutes when idle. |
| `results/<id>/` | worker | Video, stills, `log.txt`, `meta.json`. Any `meta.json` here ends the job: no worker takes it again. |

## What changed on 2026-11-30 (after one job held the queue for four hours)

- **Time limits per stage.** checkout 900 s; import 600 s (2400 s for a new copy's first import); texture_import
  900 s; render by formula: films `120 + 0.25 x frames x pixels/1080p` (300 to 3600 s), stills
  `120 + 2 x last still's time x pixels/1080p` (240 to 1800 s); encode `60 + 0.05 x frames x pixels/1080p` (120 to
  1800 s); upload 600 s per push. A job's `timeout` replaces its render limit.
- **Stalls.** A film with no new frame for 120 s (300 s before the first), or an encode with no new byte for 120 s,
  is stuck and is ended. Godot staying open after its last frame or still is closed after 45 s and the output is
  kept (`warning` in `meta.json`).
- **Ending a stage ends everything it started** (`taskkill /T /F` on Windows).
- **Three attempts per job**, counted in the claim file so other machines continue the count. A worker that is
  restarted or updated under its job runs the same attempt again (up to five restarts per job). Then the
  job is failed: `stage`, `reason` (`timeout`, `stall`, `crash`, `exit_code`, `resolution`, `error`, `poisoned`), `error`,
  `attempts` and `failures` in `meta.json`, the end of the failing stage's output in `log.txt`. A failed job is
  never taken again until `hr_jobs.py retry <id>`.
- **Complete output is success.** A film whose scene ends the run before `--quit-after` ("Done recording movie"
  in the log) is complete: `frames` is the number recorded, `frames_asked` the request, `ended_early` with its
  reason. An exit code after the movie was closed or every still was saved (the access violation at exit on
  Windows) is a `warning`, not a failure. A crash is a run that ended without finishing its output.
- **Resolution.** The size asked for is written to `override.cfg` in the worker's own checkout for the run and
  removed afterwards (Godot records a movie at the project's 1280x720 otherwise). `res_actual` in `meta.json` is
  what was really rendered; a job whose `res_actual` differs from `res` is failed with reason `resolution` and its
  output kept. Stills cannot be larger than the machine's screen.
- **Stale claims.** A claim whose worker has not been heard from for 15 minutes can be taken by any worker. A
  restarted worker takes its own unfinished job back at once. `hr_jobs.py status` shows such a claim as `STALE`.
- **Priorities.** Workers take the highest `priority` first, then the oldest.
- **Films over 90 MB** (GitHub refuses a file over 100 MB) are sent as `<name>_partNN.mp4`, cut at keyframes
  without re-encoding and listed as `parts` in `meta.json`. Join them with ffmpeg's concat demuxer and `-c copy`.
- **Results that cannot be pushed** wait in the worker's `outbox` folder and are sent on the next loop.
- **Self-update is checked.** A new `hr_worker.py` must pass `--selfcheck` on the machine before it replaces the
  running one; the previous version is kept beside it as `hr_worker_prev.py`.

## Coordinator commands

```
python3 -B tools/hr_jobs.py status [--open]      every job, then each worker's heartbeat, stage and progress
python3 -B tools/hr_jobs.py next [N]             the next N jobs in the order workers take them
python3 -B tools/hr_jobs.py submit NAME --frames N [--priority P] [--timeout S] -- <game args>
python3 -B tools/hr_jobs.py shots NAME --at 3,4.5 [--priority P] -- <game args>
python3 -B tools/hr_jobs.py prio ID [ID ...] P   re-prioritise queued jobs
python3 -B tools/hr_jobs.py cancel ID [ID ...]   withdraw a job (a worker running it stops at its next heartbeat)
python3 -B tools/hr_jobs.py retry ID [ID ...]    queue a failed, poisoned or cancelled job again
```

## On the render machine

Nothing to install and no new options. The worker replaces itself with the new version after its current job (or
within five minutes when idle) and prints `worker updated from the development branch`. After any restart, start
it with the same command as before; it takes back the job it was on. If a Godot window from before the restart is
still open, close it by hand once (the old version could leave one behind; the new one cannot). If the window ever
prints `A NEW WORKER VERSION ... FAILED ITS SELF-CHECK`, it keeps working on the old version: copy those lines to
Claude.
