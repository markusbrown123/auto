# Task queue (the short, active list; history and detail stay in `docs/DEVELOPMENT_BACKLOG.md`)

Rules: at most two in progress. Each entry: owner model, files, acceptance. Take the first open item.

## In progress
1. **Fortress v13 leftovers** (Sonnet agent): salmon stair-foot step, engine light bars, far column (`docs/WORLD_BUILDER.md`
   §19.2). Accept: one before/after sheet each, `tools/test_brief.sh` rc 0, budgets unchanged.
2. **Local model benchmarks**: waiting on the PC worker to install 738ac58 (it rejected 564f777dc0 once and never
   retries a rejected version). Then b0-b6, grade, `docs/LOCAL_MODEL.md`, routing.

Done 2026-12-05: RI2 guardhouse door camera (5fd7c67, fa58354): 6.5 m snap to 0.55 m a frame at 30 fps.

## Next (Sonnet unless noted)
3. Combat leftovers from pass 12's report (CF43: recommended accept; the ring over BLADES LOCKED is local benchmark b5),
   one fault per task (`src/chars/fighter_rig.gd` by function,
   `src/combat/duel.gd`, `tests/feel.gd`). Accept: the fault's own feel-suite number, plus switch-off trace check.
5. Regression test for RI1 (a chest/winch/shrine cannot be begun twice) in `tests/integration.gd`. Haiku/Sonnet.
6. Local model benchmarks (queued on the PC): grade, record in `docs/LOCAL_MODEL.md`, then route suitable tasks.
   Next local tasks if reliable: the RI1 regression test, contact-sheet tool, log summaries.
7. When the owner's iPhone report arrives: read the performance reports, decide which switches become defaults
   (Opus, planning only).

## Parked
- Duel-lens wall test (cam_director.gd): Sonnet failed twice with a pull-in (7d85c4b, sheets and patch in
  marketing/combat_feel_pass/duel_wall_*). Next approach: swing the bearing toward the open side as well as pulling
  in. Low priority: the only arena seen blocked (gate fight) is fixed by `kit_meet`; film other arenas first.

## Waiting on the owner
- iPhone playtest of `9c68a31` (`docs/IPHONE_BUILD_4.md`): deferred with the Mac (owner, 2026-12-04).
- Narrative revisions (no narrative changes until then).
- `/usage` figures at the start of a session, for `USAGE_LOG.jsonl`.
