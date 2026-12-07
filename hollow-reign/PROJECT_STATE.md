# Project state (keep under 60 lines; update at the end of every task)

Updated 2026-12-04. Branch `claude/hollow-reign-game-dev-srhrwr` of `markusbrown123/auto` (public repository).

## Foundations
- **Stable iPhone build:** `9c68a31`, guide `docs/IPHONE_BUILD_4.md`. Not yet run on a phone; the playtest is deferred
  with the Mac. Nobody has listened to the sound.
- New systems sit behind **Settings > In testing** switches, all off by default; with all off the game plays as
  `9c68a31` (checked by zero-diff `--feeltrace` traces for combat).
- Owner direction: `docs/OWNER_DECISIONS_2026-11-30.md` "Later decisions" (Infinity Blade I model, combat first, no
  purchases) and `USAGE_POLICY.md` (2026-12-04).

## Infrastructure (owner, 2026-12-07)
- **The Mac M5 Pro is the only machine**; the Windows PC is suspended (display fault). `docs/MAC_WORKFLOW.md`: play with
  `play_mac.command`, status with `tools/mac_status.sh`, iPhone with `docs/IPHONE_BUILD_4.md`. Cloud sessions keep
  coding, testing and rendering. Local AI on the Mac optional, not a blocker.

## Infrastructure before the PC fault (owner, 2026-12-04; suspended)
- One machine: the **Windows RTX 5080 PC** (development, renders, Blender, tests, local AI). The Mac is out of the
  workflow; Mac/iPhone builds deferred until needed, iOS compatibility kept. GPU priority: renders > tests > local AI
  (`USAGE_POLICY.md` section 7). Cloud work on Sonnet.

- Local AI: Qwen2.5-Coder 14B on the PC via the queue (`USAGE_POLICY.md` 7); benchmarks queued. Play the game with
  `hollow-reign\play.bat` (pauses the worker, frees the GPU). Queue branch history wiped 2026-12-05 (old logs held
  local paths); uploads now scrub account and computer names.

## Where each line of work stands
| Line | State | Last commits |
|---|---|---|
| Combat feel (switch `combat_feel`) | passes 1-12 accepted (lock shot whole, small TAP ring above the blades; CF42 285→160; CF15 fixed in logs). Open: CF43, ring touches the BLADES LOCKED label, after strips for thrust/scabbard/greatsword | 54e0333, 890c4c3 |
| Fortress / World Builder (switch `worldkit`) | v13 accepted (gate fight out of the piers, ravine, tints, doors); v14 closed brazier-lit step, engine light bars, far column (WB section 20); open: duel camera has no wall test | 0e8c011 |
| Road interactions | RI1 winch double-use fixed | 103d566 |
| Loading | the 30-min "stuck" window was the worker running the probe as a plain launch; loading now logs every stage, caps background loads at 30 s, shows "Still loading" after 15 s; PC launch reaches the title | c12eb29 |
| Progression v2, revised Chapter I | behind switches; untouched since 2026-12-03 | — |
| Technology evaluation | Jolt, navigation, Effekseer, Terrain3D: none adopted now; Terrain3D lab built and measured, far-mountain backdrop waits for an iPhone test (`docs/TECH_EVALUATION.md`) | 20ef474, abc21ea |
| Narrative | frozen until the owner and Connor return revisions (snapshot at b3737fb) | — |
| Character Builder | frozen | — |

## Open problems
- Combat: CF42 residue, CF43 Breaker arm, CF15 greatsword hand jump, CF36 scabbard length (see `docs/BUG_REGISTER.md`).
- Fortress: pale citadel tower, pools' shade test, waterfall ribbon (see WB v13 report when it lands).
- Duel camera makes figures smaller; judge on a phone.

## Next actions
1. Review combat pass 12 and WB v13 results (one contact sheet each), accept or file.
2. Then one workstream at a time per `TASK_QUEUE.md`, Sonnet by default.
