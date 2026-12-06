# Free open-source technology evaluation (2026-12-06)

Owner's brief: Terrain3D, Effekseer, Jolt Physics, Godot navigation. Audit what exists first, no duplicate systems,
isolated and reversible experiments, adopt only on demonstrated improvement. No engine migration, no Voxel Tools, no
spending.

## What the game already uses (audit)
| Area | Today | Where |
|---|---|---|
| Terrain | Own height field built in code and cached; slope-blended turf/scree/rock shader with a road mask; grass, heath and crags as MultiMeshes; far hill ranges as layered cards; sea cliff | `src/world/highland.gd` (2.0k lines), the Courtyard's `court_route.gd` (`_far_h`) |
| Effects | `Fx`: pooled CPU/GPU particles (sparks as velocity-aligned streaks, dust, stone chips, elemental bursts, energy arcs), a sword-trail ribbon (`FighterRig._update_trail`), all counts scaled by the quality setting; ambient fire, embers and motes in `arena.gd` | `src/fx/fx.gd`, `src/fx/recall.gd`, `docs/VFX_BIBLE.md` |
| Physics | **None.** No RigidBody/CharacterBody/StaticBody, no CollisionShape, no ray queries anywhere in `src/`. Walls are mesh plus `KitSolid` boxes tested in our own code; camera sight lines are our own tests (`CamFollow.sight_clear`) | — |
| Movement / navigation | **None from the engine.** The knight walks authored routes between stops (`explore.gd` `_walk`, `CourtRoute` anchors); foes are met at stops and fought 1-to-1 on a line (`duel_sim.gd`) | `src/ui/explore.gd`, `src/world/court_route.gd` |
| Physics setting | `physics/3d/physics_engine` not set (DEFAULT); this Godot 4.6 build registers only the GodotPhysics servers as classes. Options offered: DEFAULT, Jolt Physics, GodotPhysics3D, Dummy | `project.godot` |

## Jolt Physics: no change
Nothing in the game runs on the physics engine, so there is nothing to benchmark and nothing to gain by switching. A
switch is one line in `project.godot` (`physics/3d/physics_engine="Jolt Physics"`), fully reversible. **Decision: set
Jolt explicitly at the moment a feature first needs engine physics** (Terrain3D collision, ragdolls, thrown debris), and
benchmark that feature on both engines then.

## Godot navigation (NavigationServer3D / Recast): not now
The game is built on the authored-route model (Infinity Blade I): the player taps to walk a designed path between stops,
and every fight is a staged 1-to-1 duel. A navigation mesh would only replace hand-placed routes that already work and
are timed to the camera and the story. **Decision: not adopted.** Revisit if free roaming or several enemies moving
around an arena at once are added; Terrain3D can bake its terrain into a navigation mesh if that happens.

## Effekseer for Godot 4: not adopted now
Checked from the source (`effekseer/EffekseerForGodot4`, MIT, last update 2026-08; `compatibility_minimum = 4.2`, builds
for Windows, Linux, macOS, iOS, Android, Web).
| Question | Finding |
|---|---|
| Authoring | Effects are made in the Effekseer desktop editor (Windows/Mac, a hand-driven graphical tool) and saved as binary `.efkefc`. Our effects are written as code and tuned by measurement, which is how all our development works. Effekseer effects would need a person working in the editor for every effect and every change |
| What it would replace | Our `Fx` already covers sword trails, metal sparks, dust, stone chips, elemental bursts and energy arcs, pooled and with a per-quality budget. It would be a second particle system next to it, not a replacement |
| Binaries | Must be built from source here (GitHub release downloads are blocked from the cloud session). Windows needs Visual Studio; iOS needs Xcode on a Mac, which is out of the workflow until the iPhone builds resume |
| Content | The demo project has about 500 sample files (MIT with the plugin), mostly technique samples (GPU particles, trails), not a style that matches the game |
| Mobile | Supported on iOS in principle; unmeasured |
**Decision: not adopted.** Premium sword trails, parry impacts and boss attacks are better reached by extending `Fx`
(already budgeted for phones). Revisit only for one-off spectacles (a dragon's breath, a boss's signature attack) if an
effects artist is engaged to author them in the Effekseer editor; then prototype one effect in the lab project first.

## Terrain3D: prototype in progress
Isolated lab project `hollow-reign-lab/terrain3d/` (its own `project.godot`; nothing added to `hollow-reign/`). The
existing Highland headland and the fortress are untouched. Results and recommendation: `hollow-reign-lab/terrain3d/REPORT.md`.
