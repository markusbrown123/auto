# Mac workflow (owner, 2026-12-07): the Mac M5 Pro is the only machine; the Windows PC is suspended

## Who does what
| Work | Where | How |
|---|---|---|
| Code, headless tests, low-resolution renders and contact sheets | cloud session (unchanged) | `tools/test_brief.sh`, `tools/shoot.sh`, flocked renders |
| Playing the game, real-GPU (Metal) frame rate and look | the Mac | `play_mac.command` |
| Tests on the Mac's own Godot | the Mac | `GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/test.sh` (the `touch` suite needs Linux xvfb and is skipped) |
| Hardware capture-speed check | the Mac | `tools/mac_bench.sh` (existing) |
| iPhone build | the Mac + Xcode | `docs/IPHONE_BUILD_4.md` (build steps in `docs/IOS_BUILD.md` "Quick start" 4-7) |
| Status of the Mac (repo, Godot, import, saves, memory, GPU, storage, Xcode, Ollama) | the Mac | `tools/mac_status.sh`, read-only |

A cloud session cannot run commands on the Mac until the Mac offers the `auto` folder to cloud sessions (Claude desktop
app updated; Settings > Claude Code > Remote Control). Until then the owner runs the Mac scripts, or works in a Claude
Code session started on the Mac in `auto/`, which follows this repository's instructions as usual.

## Saves
Godot keeps them in `~/Library/Application Support/Godot/app_userdata/Hollow Reign`. No script deletes or moves them;
`mac_status.sh` only lists them.

## Local AI on the Mac: optional, never a blocker
- The Windows configuration is not copied. Ollama on Apple silicon runs the model in unified memory shared with
  Godot and Xcode, so it is worth it only with **36 GB or more** (qwen2.5-coder:14b at 4-bit holds about 9-10 GB);
  with 24 GB, skip it.
- If enabled: install Ollama (free), `ollama pull qwen2.5-coder:14b`, quit the game, run `tools/mac_llm_bench.sh`
  once (throwaway worktree, your copy is not edited). Delegate only task kinds that pass (`USAGE_POLICY.md` section 7).
- Nothing waits on it: all development continues on Sonnet whether or not it runs.

## Suspended with the PC (resume when it is repaired)
- Render worker `tools/hr_worker.py --name rtx` on queue branch `hr-render-queue`: no jobs queued, nothing running.
  The 2026-12-05 `llm` jobs ran on the old worker as plain renders (no model output), so the benchmarks have never run.
- To resume: fix the self-check rejection (`rejected.txt` on the PC; reason only on its console), restart the worker,
  then `tools/llm_run.sh` per task. `play.bat` and `add_desktop_shortcut.bat` stay for the PC.
- Benchmark b5 (`b5_ring_clear`) is spent: the ring fix was made by hand (49745eb, `r + 170`). Replace it with another
  one-function task before the benchmarks run.
