# Local coding model: plan and status

Status 2026-12-04: **not started; needs one command on each machine.** Claude cannot reach the RTX laptop or the Mac
directly (the render worker only takes game-capture jobs), so the hardware is unknown and nothing is installed.

## Step 1: hardware (read-only, safe while rendering)
On each machine, in the repository: `python3 tools/local_llm_probe.py` (Windows: `py tools\local_llm_probe.py`).
Paste the JSON into chat. It reports RAM, GPU memory in use, free disk, running Godot/ffmpeg/Blender, and Ollama.

## Step 2: choice (made from the probe, not guessed)
- Runtime: Ollama (free, local endpoint `http://localhost:11434`; no cloud fallback configured).
- Size rule: model file plus about 2 GB must fit in **free** GPU memory (RTX) or in about 60 % of unified memory (Mac)
  **while a render or Xcode build runs**. If it does not fit alongside, the model runs only when the machine is idle.
- Candidates: open-weight coding models in the 7B to 32B range at 4-bit; pick the largest that fits the rule.

## Step 3: benchmark (six real tasks, scored by tests and review)
1. Explain `Explore._interact` / `_using` (src/ui/explore.gd). 2. Fix a contained bug (a re-run of RI1 on a branch
before the fix). 3. Write the RI1 regression test. 4. Summarise a `tools/test.sh` log with one failure.
5. A small UI change in `src/ui/duel_hud.gd`. 6. A Python utility (e.g. a contact-sheet maker).
Record per task: correct (tests pass / reviewer accepts), wall time, and how much Claude had to fix.

## Rules
- Local AI edits only on branches `local/<task>`, merged through normal review and `tools/test_brief.sh`.
- Never run it on the RTX laptop while the render worker has a job; never alter the Mac's Xcode/iPhone build setup.
- If it falls short, keep deterministic scripts and reserve cloud usage for reasoning work.
