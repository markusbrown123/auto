# Lessons learned (recurring problems, verified fixes, how they are prevented)

Add a line when a problem has cost time twice. Prefer a script or test that prevents it over a note.

| Problem | Verified fix | Prevention |
|---|---|---|
| `tools/check.sh` exits 0 even when it prints parse errors | read the output | `tools/check_brief.sh` fails on any error line |
| Test output floods the context | — | `tools/test_brief.sh`: failures + one JSON line; full log in `/tmp/hr_test_full.log` |
| Agents and the coordinator poll renders | — | `tools/hr_jobs.py wait ID...` in the background wakes once |
| A "behind a switch" change quietly altered the default game (`_far_h`, combat passes on `owned`/`polish`) | gate on the switch (`7be6493`, `4cff4fc`) | after any combat change, diff `--feeltrace` against `9c68a31` with the switch off; any world change, compare default captures |
| An agent's commit swept in another agent's uncommitted edits (`103d566`) | harmless that time | `git commit -- <own paths>` and check `git diff --cached --stat` before committing a shared file |
| Godot 4.6: a Vector3 on a `source_color` uniform is dropped when the material is duplicated | set tints as `Color` (WB v12) | — |
| A metric-driven pose fix looked worse (pass 7: a 90° trunk fold) | cap total trunk pitch at 32° (pass 8) | a visual check of one strip before accepting any pose change |
| Dev walk took a way twice (36 script errors at the winch) | `_using` guard, driver checks `visible` (`103d566`) | regression test queued (TASK_QUEUE 5) |
| Integration "Retry stands the knight at the checkpoint's anchor" failed while three agents loaded the machine; passes alone at 2ca1b31 | load-sensitive wait, not a code fault | re-run a single failing suite alone before blaming a change |
| A new worker job kind ran on a worker that had not updated: it became a plain game launch left open for 30 min | probe job carries `--quit-after` (`c12eb29`) | any new job kind must carry `godot_args` that end the run on an old worker |
| Worker results go to a public branch: the first probe listed local program paths | stripped; results removed from the branch tip (`4127ce8`) | report counts, never names or paths |
| Reflection probes go dark on lavapipe captures | not a real fault signal | judge probes only on the RTX or a phone |
| Headless runs reach the winch ~600 frames before rendered runs | expected | compare like with like (headless vs headless) |
| `art/` assets cannot be `load()`ed (`.gdignore`) | `GLTFDocument` | — |
| GDScript: functions named `_set`/`_input` break | rename | — |
| Usage: 74 of 111 agents in a week launched without a model and inherited Opus/Fable | — | `.claude/settings.json` sets `CLAUDE_CODE_SUBAGENT_MODEL=sonnet`; every Agent call names a model (`USAGE_POLICY.md`) |
| Usage: sessions and agents ran with 260k-480k tokens of context per call | — | one item per agent, ~150k soft cap, handoff via `PROJECT_STATE.md` |
