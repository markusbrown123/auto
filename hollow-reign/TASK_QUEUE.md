# Task queue (the short, active list; history and detail stay in `docs/DEVELOPMENT_BACKLOG.md`)

Rules: at most two in progress. Each entry: owner model, files, acceptance. Take the first open item.

## In progress
1. **Road camera: Murder Hole passage and winch-swing cut** (RI3 residue; Sonnet tried four approaches, so Fable
   debugger per policy). Measure: `tools/cam_clear.py`.
2. **Premium parry and impact effects** in `Fx`, behind the combat-feel switch, Sonnet.

Suspended with the PC (2026-12-07, `docs/MAC_WORKFLOW.md`): local model benchmarks, the render worker. Not waited on.

Done: road camera audit (d5aaa61, RI3): `tools/cam_clear.py` measure; Murder Hole room eye out of the wall
(wall frames 394 -> 132 with the rebuilt fortress).
Done: combat pass 13 (49745eb): TAP ring clear of BLADES LOCKED (`r + 170`; 112 did not clear), CF36 and CF15
looked at and accepted, CF43 accepted. RI1 regression test `_road_interact_once` (064179d).
Done: World Builder v14 (22fa3b0, 12dca53): stair-foot light, engine bars, tether moved out to sea (kept: story
landmark). RI2 guardhouse door camera (5fd7c67, fa58354): 6.5 m snap to 0.55 m a frame at 30 fps.
Technology evaluation (`docs/TECH_EVALUATION.md`, lab abc21ea): Jolt, navigation, Effekseer and Terrain3D not adopted now
(reasons and revisit conditions there). Terrain3D far-mountain backdrop waits for the iPhone test.

## Next (Sonnet unless noted)
7. When the owner's iPhone report arrives: read the performance reports, decide which switches become defaults
   (Opus, planning only).

## Parked
- Duel-lens wall test (cam_director.gd): Sonnet failed twice with a pull-in (7d85c4b, sheets and patch in
  marketing/combat_feel_pass/duel_wall_*). Next approach: swing the bearing toward the open side as well as pulling
  in. Low priority: the only arena seen blocked (gate fight) is fixed by `kit_meet`; film other arenas first.

## Waiting on the owner
- iPhone playtest of `9c68a31` (`docs/IPHONE_BUILD_4.md`): deferred with the Mac (owner, 2026-12-04). When the Mac
  returns, also build Terrain3D for iOS and test one region with its lightweight shader (`hollow-reign-lab/terrain3d/REPORT.md`).
- Narrative revisions (no narrative changes until then).
- `/usage` figures at the start of a session, for `USAGE_LOG.jsonl`.
