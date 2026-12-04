# Local coding model: plan and status

Status 2026-12-04: Windows RTX 5080 PC only (the Mac is out of the workflow). Hardware probe queued on the PC's render
worker (`hr_jobs.py probe`, result `probe.json`); model not chosen, nothing installed.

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
