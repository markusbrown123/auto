# Task queue (the short, active list; history and detail stay in `docs/DEVELOPMENT_BACKLOG.md`)

Rules: at most two in progress. Each entry: owner model, files, acceptance. Take the first open item.

## In progress
1. **Combat leftovers** (item 3 below), Sonnet.
2. **RI1 regression test** (item 5 below), Sonnet.

Suspended with the PC (2026-12-07, `docs/MAC_WORKFLOW.md`): local model benchmarks, the render worker. Not waited on.

Done: World Builder v14 (22fa3b0, 12dca53): stair-foot light, engine bars, tether moved out to sea (kept: story
landmark). RI2 guardhouse door camera (5fd7c67, fa58354): 6.5 m snap to 0.55 m a frame at 30 fps.
Technology evaluation (`docs/TECH_EVALUATION.md`, lab abc21ea): Jolt, navigation, Effekseer and Terrain3D not adopted now
(reasons and revisit conditions there). Terrain3D far-mountain backdrop waits for the iPhone test.

## Next (Sonnet unless noted)
3. Combat leftovers from pass 12's report (CF43: recommended accept; the ring over BLADES LOCKED is local benchmark b5),
   one fault per task (`src/chars/fighter_rig.gd` by function,
   `src/combat/duel.gd`, `tests/feel.gd`). Accept: the fault's own feel-suite number, plus switch-off trace check.
5. Regression test for RI1 (a chest/winch/shrine cannot be begun twice) in `tests/integration.gd`. Haiku/Sonnet.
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
