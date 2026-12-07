# Task queue (the short, active list; history and detail stay in `docs/DEVELOPMENT_BACKLOG.md`)

Rules: at most two in progress. Each entry: owner model, files, acceptance. Take the first open item.

## In progress
1. **Road camera, default (non-worldkit) road**: the winch swing is still a 6.2 m snap (a glide needs a waypoint through the
   yard) and its passage has wall 98 / sight 64 frames. Worldkit road is clean at stops 3-4 (RI3, e256c24, 38c48d0); stops 0-2
   keep 7 wall / 7-9 sight frames. Measure: `tools/cam_clear.py`. Low priority: the rebuilt fortress is the road going forward.
2. **Equipment and progression** (next candidate; read `docs/EQUIPMENT_DESIGN_BIBLE.md` and the Progression v2 switch), Sonnet.

Suspended with the PC (2026-12-07, `docs/MAC_WORKFLOW.md`): local model benchmarks, the render worker. Not waited on.

Done: premium parry effects (b202163): contact flare on every parry and heavy cut, shock ring on perfect parries, behind
`combat_feel`; +1 / +2 draw calls, no particles (software render, not a device). Ground dust ring cut: invisible at the duel
camera (`docs/VFX_BIBLE.md`). Sheets in `marketing/combat_feel_pass/fx_premium/`.
Done: road camera RI3 (d5aaa61, e256c24, 38c48d0): `tools/cam_clear.py` measure; with the rebuilt fortress the Murder Hole
passage is led from ahead and the winch swing glides (wall/body/sight/cut 132/0/62/2 -> 7/0/7/0 male, 113/1/59/2 -> 7/0/9/0 female).
Asset pipeline handoff for Jarvis (d64ab73, `docs/ASSET_PIPELINE_HANDOFF.md`).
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
