# Production estimate (2026-11-30)

Deliverable 8 of the owner's creative direction (docs/CREATIVE_DIRECTION.md). Times are working time for the agents and
the owner's two machines, not calendar time: the owner's review and approvals come on top, and nothing that needs an
approval starts before it. Everything is a range because none of it has been done before in this project at this scale.

Two constraints govern all of it:
- **Usage.** The subscription's seven-day limit is at its warning level and resets Wed 2 Dec, 10:00 UTC. Running five
  or more agents at once can reach it; work then pauses until the reset (nothing is lost; everything is committed).
- **Renders.** The RTX 5080 worker renders at about real time (a 30 s clip in 27 s; the cloud took 11 minutes). Every
  estimate below assumes the RTX worker is running the current worker code.

---

## A. Phone Test 03: the current story, as a technical-quality milestone

The revised story does NOT go into Phone Test 03 (it needs re-recorded lines, new scenes and restaging). Phone Test 03
finishes the build we have and makes it solid: it is the base the revised Chapter I is built on.

| Work | State | Remaining |
|---|---|---|
| Voices (Witness, Monarch, narrator, Lyra, male knight) | cast and in the game | female knight: owner's decision (voice D or keep) |
| Sounds | pack takes for combat, footsteps, roar, bell, water; new pools wired into combat | the guardians' and Sentinel's voice sounds (need the pack list) |
| Branded startup | done | nothing |
| Animation | grips, carry, shield, pace, jog, struggle, parries, chest/winch/shrine | the animation audit and the representative sequence (agent running) |
| Helmets | starter and Garrison helms reshaped | male Garrison helm; dome shape; the Witness drone too close in the heir's exit |
| Armory | redesigned | glossy plate under its light; blade tip behind the card |
| Courtyard | route, culling and camera fixed | the detail pass (agent running) |
| Clipping (feet, arms) | 19 review films queued | films (after the worker restart), an independent review, a fix pass |
| Graphics | audit running | its quick wins (free settings and materials) |
| Device | first look: about 60 fps, about 800 MiB, thermal Nominal (15 s sample) | a full 10-minute measurement on the Mac (needs disk space) |
| Final verification | not started | both bodies end to end on the RTX, the full test suite incl. touch and playback, build notes |

**Estimate: about 1 to 1.5 working days** from the moment the RTX worker runs the current code, provided the usage
limit holds. The largest unknowns are the clipping fix pass (depends on what the review finds) and the
representative-sequence work from the animation audit.

---

## B. The revised Chapter I (phases C to G), after the owner approves the canon and the script

From docs/CHAPTER1_IMPLEMENTATION_PLAN.md (streams A1 to I) and docs/ART_DIRECTION_PLAN.md.

| Phase | Work | Estimate | Cost |
|---|---|---|---|
| Approvals | the 28 open decisions in STORY_BIBLE.md, the art plan's 8 decisions | the owner's time | none |
| C. Concepts | concept round 1 (Monarch, Orren young and old, heir and father, female body and face, Sentinel, helms, waystation, the one fortress, the Lamphouse) | about half a day of generation and a review page | about 70 credits (about $3) |
| D. Narrative and scenes | dialogue data (A1) and content data (A2) first, then six scene streams in parallel: Generation I restaging (letter, helm off, the restoration, the death), the hero choice and the arrival, the buried door and the cradle entry, the Courtyard changes, the new waystation after the Sentinel, the Lamphouse and Orren's reunion | 4 to 7 working days | none |
| D. Recording | 79 takes, about 3,500 characters (about 7% of a month of the owner's ElevenLabs plan); the female knight's 9 existing lines once she is cast | half a day, voice by voice | inside the plan |
| D. Models | younger Orren, the Monarch redesign, the female knight body (if approved), re-fitting the ten armour suits to a new female body | 2 to 4 days | about $8 to $12 of Tripo, a separate approval |
| E. Quality | animation integration from the audit, graphics quick wins, audio mix on the phone, memory | 2 to 3 days | none |
| F. Render | the revised chapter, both bodies, on the RTX, plus a review page | half a day | none |
| G. Device | iPhone build, 10-minute measurement, the owner's review | half a day plus the owner's play | none |

**Estimate: about 8 to 14 working days of production after approval**, realistically **2 to 3 weeks of calendar
time** with reviews in between. The first visible pieces, as the direction asks, are the Orren reunion (one excellent
conversation) and the buried door and cradle (one excellent environmental interaction), reviewed in real footage
before the rest is polished.

What Godot on the phone will not give the revised chapter: real faces and lip sync. No character has a head mesh today.
The plan keeps helms on, with visors raised and faces in shadow, until a face route is chosen (commissioned heads at an
estimated $400 to $1,200 each; or MetaHuman heads in the Unreal prototype).

---

## C. The later campaign (phase H)

Seven more regions (Blackwood, Cathedral of Ash, Sunken Crypt, Wyrm's Roost, Frozen Citadel, Hollow Deep, Hollow
Throne), their bosses, the rest of Generation II's journey, the second fall, Generation III, the Kept, the three endings
and the post-credits signal. Much of this exists today in a rougher form (regions, bosses, dialogue, endings), but each
region needs the treatment the Courtyard is getting now: its story beats from the new canon, recording, dressing to
the art direction, animation, cinematics and review.

**Rough estimate: 1 to 2 weeks of production per region and generation stage, so about 3 to 6 months**, shaped by two
decisions that are not taken yet:
- **Engine.** The Unreal comparison after Phone Test 03 decides where this work happens. Building seven regions to a
  Godot-only standard and then moving them would cost twice.
- **Faces and characters.** Talking characters with faces (Orren, Lyra in projection, the Monarch, Rook as a man in
  memories) need a face route, chosen once, before the later chapters.

---

## Suggested order from here
1. Finish Phone Test 03 (section A) and put it on the phone.
2. The owner reviews and approves the canon, the Chapter I script and the art decisions; concept round 1 if approved.
3. The revised Chapter I (section B) as Phone Test 04, behind a switch, so the working build stays playable.
4. The Unreal comparison prototype (docs/UNREAL_MIGRATION.md), then the engine decision, then phase H.
