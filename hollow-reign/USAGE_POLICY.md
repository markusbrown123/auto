# Usage policy (owner, 2026-12-04; permanent)

Goal: continuous development all week on the existing subscription. No purchases, extra usage, paid API calls or
subscriptions. Quality assurance is not weakened to save usage.

## 1. Budget
- Target at most **85 %** of the weekly allowance; **15 %** is an emergency reserve (a broken build, a blocking bug).
- Even pace: by day *d* of the reset cycle (1 to 7), weekly use should be at most about `d × 12 %`. Ahead of pace →
  one workstream, Sonnet only, scripts for everything routine. At 85 % → no optional cloud work until the reset.
- **Where the numbers come from:** Claude Code's `/usage` (weekly %, 5-hour %, reset times, per-model limits where
  shown). An agent inside a cloud session cannot read these meters, so they are **unavailable to Claude** unless the
  owner pastes them. Until then work conservatively (one workstream, Sonnet). Never invent a percentage; local token
  counts (`tools/usage_audit.py`) are for relative comparison only and do not convert to subscription percent.
- Before launching substantial work: check the last `/usage` figure in `USAGE_LOG.jsonl` and the pace rule above.

## 2. Model routing (every Agent call names its model; the repository default for unnamed subagents is Sonnet)
| Work | Model | Effort |
|---|---|---|
| Summaries, log reading, file organisation, repetitive edits, doc updates | Haiku | low |
| Ordinary development: gameplay, UI, GDScript, tools, tests, debugging, render review of a contact sheet | **Sonnet** | default |
| Architecture, risky migrations, significant creative/story work, a bug Sonnet failed twice | Opus | default |
| Hard animation/graphics problems after Sonnet failed twice; independent visual QC before a release | Fable (the `fable-*` agents) | default |
| Coordinator (this role) | Sonnet; Opus only for planning sessions | default |
Raise reasoning effort only for the second attempt at a failed fix.

## 3. Agents
- At most **two** active development workstreams. No agent only to monitor another.
- Each brief: one task, its files, deliverables, acceptance check, and a retry limit (two attempts at one approach,
  then report). One item per agent; it commits, reports in under 20 lines, and ends.
- Separate file ownership; a shared file means one agent at a time.
- Agents do not poll renders: `tools/hr_jobs.py wait ID... ` as a background shell command wakes them once.

## 4. Context
- New focused session per task; carry state in `PROJECT_STATE.md` and `TASK_QUEUE.md`, not in conversation history.
  Before ending or compacting: update those two files (task, changed files, test result, open problems, next action).
- Soft cap ~150k tokens of context per session or agent; past it, write the handoff and start fresh.
- Look things up through `SYSTEM_INDEX.md`; read by `grep -n` and line range. Never read the whole of
  `fighter_rig.gd` (4,951 lines), the story bible or the backlog for a small fix.
- Command output: use `tools/test_brief.sh`, `tools/check_brief.sh`, `| tail`, `| grep`. Nothing over ~200 lines.

## 5. Images
- Numeric checks first (feel suite, budgets, trace diffs). Then **one** contact sheet per check, 640×360 tiles unless
  material detail is the question. Do not re-open an image already judged; write the verdict down instead.

## 6. Reporting
- To the owner: completed work, evidence, blockers, next action. No repeats of what was already said.
- Weekly (on the reset): one `USAGE_LOG.jsonl` "week" line: `/usage` figures if given, `tools/usage_audit.py --since=`
  totals, and outcomes (commits, verified bugs fixed from `docs/BUG_REGISTER.md`, features done, builds delivered,
  hours lost to repeated failures). Adjust this policy from it.

## 7a. One machine: the Mac M5 Pro (owner, 2026-12-07; overrides 7 while the PC is under repair)
- The PC and its worker, queue jobs and local-AI benchmarks are suspended, kept intact for later. Do not wait for it or
  ask the owner to restart it.
- Cloud sessions keep doing code, headless tests and low-resolution renders. The Mac plays, measures and builds for
  iPhone: `docs/MAC_WORKFLOW.md` (`play_mac.command`, `tools/mac_status.sh`, `tools/mac_bench.sh`).
- Local AI on the Mac is optional (36 GB or more only) and never blocks development.

## 7. One machine: the Windows RTX 5080 PC (owner, 2026-12-04; suspended 2026-12-07)
- The PC does Godot development, rendering (`tools/hr_worker.py --name rtx`), Blender processing, automated tests and
  local AI. The Mac is out of the active workflow; Mac and iPhone builds are deferred until asked for. iOS
  compatibility is kept: Mobile renderer, no Windows-only code in the game, `docs/IOS_BUILD.md` left intact.
- GPU priority, enforced by the worker: **render jobs > tests > local AI**. While a job runs the worker writes
  `~/hr-worker/gpu_busy` and unloads any Ollama model from video memory; local AI tools wait for the flag to clear.
- Cloud work stays on Sonnet. Routine work goes to scripts first, then the local model where it has proved reliable
  (`docs/LOCAL_MODEL.md`). Local AI edits only on `local/<task>` branches, through normal review and tests.
- **Delegating to the local model** (Qwen2.5-Coder 14B, Ollama on the PC): write a task file like
  `tools/llm_tasks/*.json` (instruction, the few line ranges it needs, the files it may edit, the checks), push, run
  `tools/llm_run.sh TASK.json`. Suited: Python utilities, log reading, regression tests, docs, contained one-function
  fixes. Not suited: combat architecture, rig/animation, anything spanning several systems. A task that fails its checks
  after its attempts, or twice in a row as a kind, goes back to Sonnet. A change is accepted only after its checks pass
  on the PC **and** `tools/test_brief.sh` here. Results in `LOCAL_AI_LOG.jsonl`.
- **Never a paid API:** `tools/hr_llm.py` talks only to 127.0.0.1:11434 and refuses Ollama cloud models.
- **GPU sharing:** jobs run one at a time on the worker (renders and local AI never overlap); each job starts by
  unloading the model; `play.bat` pauses the worker and unloads the model while the game is played.
