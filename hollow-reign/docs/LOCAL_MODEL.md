# Local coding model: plan and status

Status 2026-12-04: Windows RTX 5080 PC only (the Mac is out of the workflow). Probe run on the PC (job
1204_213517): **RTX 5080 Laptop, 16 GB video memory (1.4 GB in use at idle), 32 GB RAM, 24 threads, 211 GB free,
Ollama installed (2026-12-05): qwen2.5-coder:14b, 9.5 GB, 100 % GPU.** Integration: job kind `llm`
(`tools/hr_llm.py`, `tools/llm_run.sh`); benchmark tasks in `tools/llm_tasks/` queued 2026-12-05 (results below when
the PC is back online). The larger model is not needed unless the 14B proves insufficient.

## Choice for this PC
- **Primary: `qwen2.5-coder:14b`** (4-bit, about 9 GB): fits wholly in video memory with room for a long context.
- **Second to benchmark: `qwen3-coder:30b`** (mixture of experts, about 19 GB at 4-bit): does not fit in 16 GB, so
  Ollama keeps part in RAM; slower, possibly stronger. Kept only if it wins the benchmark clearly.
- Owner's steps on the PC (free): `winget install Ollama.Ollama`, then `ollama pull qwen2.5-coder:14b` and
  `ollama pull qwen3-coder:30b`. Check the tags exist on ollama.com first; if a newer coder model of the same size is
  listed, prefer it.

## Step 1: hardware (read-only, no install, safe while rendering)
Done through the worker: `python3 -B tools/hr_jobs.py probe` then `hr_jobs.py fetch <id>`. By hand on the PC:
`py tools\local_llm_probe.py`. Reports RAM, GPU memory total/used, free disk, running Godot/ffmpeg/Blender, Ollama.

## Step 2: choice (from the probe, not guessed)
- Runtime: Ollama (free; local endpoint `http://localhost:11434`; no cloud fallback configured). Installing it is the
  owner's step on the PC (`winget install Ollama.Ollama`, then `ollama pull <model>`).
- Size rule: weights plus about 2 GB of context must fit in the GPU memory left free by the desktop. Renders always win:
  the worker unloads the model before each job (`gpu_busy`), so the model may use most of the GPU between jobs.
- Candidates: open-weight coding models at 4-bit, 7B to 14B class for a 16 GB laptop GPU; larger only if the probe
  shows more memory.

## Step 3: benchmark (six real tasks, scored by tests and review)
1. Explain `Explore._interact` / `_using` (src/ui/explore.gd). 2. Fix a contained bug (RI1 on a branch before its
fix). 3. Write the RI1 regression test. 4. Summarise a `tools/test.sh` log with one failure. 5. A small UI change in
`src/ui/duel_hud.gd` (the TAP ring size). 6. A Python utility (a contact-sheet maker).
Record per task: correct (tests pass / reviewer accepts), wall time, and how much Claude had to fix.

## Rules
- Local AI edits only on branches `local/<task>`, merged through normal review and `tools/test_brief.sh`.
- A local AI tool checks `~/hr-worker/gpu_busy` and waits while it exists.
- If it falls short, keep deterministic scripts and reserve cloud usage for reasoning work.
