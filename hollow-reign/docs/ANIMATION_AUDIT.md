# Animation audit: what we own, what we play, and where the quality goes

2026-11-30. The owner's question: why Hollow Reign still sometimes looks like an AI-generated video or an unfinished
prototype rather than a premium game, when professional animation packs were bought to fix exactly that.

Short answer, with the evidence below:

1. **We play a small part of what we own, and a small part of each clip we play.** 1,181 bought files hold 688
   different motions; 128 clips were baked from them, 54 were ever played, and of an attack clip the game shows between
   6% and 64% (two source frames of the actual swing, stretched or squeezed to the time the combat rules allow).
2. **The whole reaction side of a fight came from free libraries or from code.** Hit reactions, deaths, staggers and
   roars did not use the packs at all; a foe struck by the knight's sword did not react unless its poise broke. The 96
   paired victim reactions (`_React`) in the packs are not baked.
3. **The retarget keeps the body and drops the hands.** 22 of the source's 66 bones are baked. No finger is animated
   by a clip; grips are closed by code. Both knights were also standing turned against every clip (12.5 degrees on
   the male body, 7.8 on the female) because "forward" was read off one boot of an asymmetric rest pose. Fixed here.
4. **Clips are a layer under a procedural rig, not the other way round.** Arms on IK, feet placed by code, head on a
   look-at, breathing scaled down, travel removed, the trunk's turn limited. Each of these was added for a reason
   (contact points, a camera behind the knight, the rules' timing) and each one takes something authored away.
5. **Some of what is wanted is not in the packs.** They have no relaxed walk, no turn on the spot, no stagger, no
   roar or taunt, no weight-shifting idle longer than 1.3 seconds, and nothing for a winch, a chest or a shrine.

Tool used for everything measured or filmed here: `src/dev/anim_audit.gd` (reads a source file at run time from the
git-ignored `art/anim_src/`, draws it on its own skeleton as a neutral mannequin, beside the baked clip on our knight
and beside the game's own state machine doing the same move; `--measure` prints numbers with no window). Side-by-side
films and sheets: `marketing/anim_audit/`. No source file, and no per-file conversion of one, is in the repository.

## 1. What we own

| Source | Licence | Files | Different motions | Baked | Played before this pass | Played now |
|---|---|---|---|---|---|---|
| Game Dev Hero: Sword And Shield V3 (`ss_`) | paid commercial, sources may not be passed on ($19.99) | 355 FBX (166 in place, 189 root motion) | 198 | 61 -> 63 | 23 | 28 |
| Game Dev Hero: Two Handed Sword V3 (`th_`) | same ($19.99) | 471 FBX (189 / 282) | 294 | 41 -> 43 | 18 | 23 |
| Game Dev Hero: Dual Sword V1 (`dw_`) | same ($19.99) | 355 FBX (167 / 188) | 196 | 26 -> 28 | 13 | 18 |
| **Bought packs together** | **$59.97** | **1,181** | **688** | **128 -> 134** | **54** | **69** |
| Quaternius Universal Animation Library 1 (Standard) | CC0 | 1 GLB | 42 | 14 | 9 | 9 |
| Quaternius Universal Animation Library 2 (Standard) | CC0 | 1 GLB | 42 | 15 | 6 | 6 |
| Explosive RPG Animations (free unarmed sample) | MIT | 1 GLB | 64 | 16 | 6 | 6 |
| KayKit Character Animations 1.1 | CC0 | 14 GLB | 159 | 0 | 0 | 0 |
| Tripo auto-animation (two sets bought for the first knight) | generated, ours | 2 GLB | 9 | 3 | 1 | 1 |
| Mixamo | - | none downloaded | 0 | 0 | 0 | 0 |
| **Everything** | | | **1,004** | **176 -> 182** | **76** | **91** |

"Different motions": most in-place files also exist with root motion, so 1,181 files are 688 motions (493 exist both
ways, 29 only in place, 166 only with root motion). "Played" means reachable from game code (not a dev screen), counted from the tables
in `src/chars/fighter_rig.gd` (`AU_CUTS`, `AU_COMBOS`, `AU_PARRY`, `AU_BLOCK`, `AU_BLOCK_HIT`, `STANCE`, `DODGE_CLIP`,
`ROLL_CLIP`, `WALK_CLIP`, `JOG_CLIP`, `EASE_CLIP`, `FINISH_CLIP`, `HIT_CLIP`, `DEATH_CLIP`), the Armory and shop
previews, and the story scenes (`CineActor.hold`). There are no Mixamo clips: only the bought packs' skeleton is
Mixamo's.

The library itself: `assets/anim/humanoid.res`, 182 clips, 2.93 MB, about 237 s of motion.

### 1.1 The bought packs by kind

| Kind | Sword and shield | Two-handed | Dual | Baked (all three) | Played before -> now |
|---|---|---|---|---|---|
| Whole attacks (`AttackN`) | 10 | 11 | 10 | 19 | 12 |
| Attack stages (`_StageK`, `_Complete`, `_Start`) | 40 | 53 | 42 | 41 | 22 |
| Returns to guard (`_StageK_Back`) | 13 | 14 | 12 | **0** | 0 |
| **Victim reactions paired to an attack (`_React`)** | 30 | 35 | 31 | **0** | 0 |
| Walk and run loops, 8 directions | 16 | 16 | 16 | 7 | **0** |
| **Walk and run starts and stops, 8 directions** | 32 | 32 | 32 | 0 -> 2 | 0 |
| Walk and run start + loop + stop in one (`_Complete`) | 16 | 16 | 16 | 0 | 0 |
| Idles | 2 | 2 | 2 | 6 | 3 |
| Blocks and guards | 4 | 4 | - | 8 | 3 |
| Block hits | 2 | 4 | - | 6 | 2 |
| Parries, parry attacks | 1 | 5 | - | 3 | 2 |
| **Hits, 4 directions** | 4 | 4 | 4 | 12 | **0 -> 9** |
| **Deaths** | 4 | 8 (4 from guard) | 4 | 8 -> 12 | **0 -> 6** |
| Dodges | 5 | 5 | 5 | 9 | 6 |
| Dashes, rolls, flips (and attacks out of them) | 16 | 60 | 16 | 6 | 2 |
| Jumps, jump attacks | 1 | 23 | 4 | 1 | 0 |
| Draw and sheathe | 2 | 2 | 2 | 2 | 2 |
| **All** | 198 | 294 | 196 | 128 -> 134 | 54 -> 69 |

Played, by name, before this pass (54): `ss_idle ss_block ss_block_idle ss_block_hit ss_parry ss_unsheath ss_sheath
ss_c4_1 ss_c4_2 ss_c7_3 ss_c8_2 ss_c8_3 ss_cut_d ss_cut_dl ss_cut_dr2 ss_cut_l ss_cut_r2 ss_cut_r_high ss_fin_cleave
ss_fin_double ss_thrust2 ss_dodge_l ss_dodge_r` · `th_idle th_guard th_block_hit_f th_parry th_combo_thrust th_cut_d
th_cut_d2 th_cut_dl2 th_cut_dr th_cut_l th_cut_r2 th_cut_u th_overhead th_spin th_dodge_l th_dodge_r th_roll_l
th_roll_r` · `dw_idle dw_a2 dw_cross dw_cut_dl dw_cut_dr dw_cut_l dw_cut_r dw_double dw_flurry dw_lunge dw_x dw_dodge_l
dw_dodge_r`.

Added by this pass (15): `ss_hit_f/l/r th_hit_f/l/r dw_hit_f/l/r` and `ss_death_l ss_death_b th_death_l th_death_r
dw_death_l dw_death_r` (`ss_death_f`, `th_death_b/f`, `dw_death_b/f` are the fall-backs behind them).

Baked and still never played (65): the second idles (`*_idle2`); `ss_block2`, `ss_block2_idle`, `ss_block2_hit`;
`*_hit_b`; `ss_death_r` (looked at: it folds into a heap on its knees) and the fall-back deaths `ss_death_f`,
`th_death_b/f`, `dw_death_b/f`; every walk and run (`ss_walk_f/b/l/r`,
`ss_run_f`, `th_walk_f`, `dw_walk_f`, and now `ss_walk_f_start`, `ss_walk_f_end`); `*_dodge_b`, `ss_dash_*`; the
chain stages `ss_c1_1..3`, `ss_c4_3`, `ss_c4_4`, `ss_c7_1`, `ss_c7_2`, `ss_c8_1`; `ss_cut_r`, `ss_cut_dr`,
`ss_spin_l`, `ss_thrust`, the three shield attacks, `ss_fin_spin`, `ss_fin_lunge`; `th_idle2`, `th_block_in`,
`th_block`, `th_block_out`, `th_block_hit_b/l/r`, `th_cut_dl`, `th_cut_r`, `th_cut_ur`, `th_parry_attack`,
`th_dash_attack`, `th_combo4`, `th_sweep`, `th_jump_attack`; `dw_cut_r2`, `dw_thrust`, `dw_a5`, `dw_spin`. Most of
the attack rejections are recorded with their reason in `ANIMATION_LIBRARY.md` (they start with the back to the
opponent, lift a knee to the hip, or leave the floor).

### 1.2 The free libraries

Played: `walk`, `jog`, `idle` (road walk, hurry, standing at ease; UAL 1), `stunned` (stagger), `hit_chest` and
`death` (now only for claw fighters and wraiths, which have no pack set), `wounded` (Tripo), `getup`, `interact`,
`pickup_table` (story scenes), and behind the authored cuts as fall-backs `sword_idle`, `shield_idle`, `cut_a`,
`cut_b`, `cut_c`, `sword_attack`, `lunge`, `shield_dash`, `step_l/r`, `roll_l/r`.

Owned and useful, not baked:
- **Explosive (MIT): `UnarmedTurnLeft90`, `UnarmedTurnRight90`, `UnarmedTurn180Left/Right`, `UnarmedTurnLeft/RightLoop`.**
  The only turns on the spot we own. Unarmed, so body only under the carried sword.
- UAL 1: `Walk_Formal_Loop`, `Idle_Talking_Loop`, `Idle_Torch_Loop`, `Push_Loop`, `Fixing_Kneeling`, `Sitting_Enter`.
  UAL 2: `Chest_Open` (a chest!), `Idle_FoldArms_Loop`, `Idle_Rail_Loop`, `Walk_Carry_Loop`, `ClimbUp_1m`,
  `Idle_No_Loop`. `Chest_Open` should replace the code-driven reach at a chest; `Fixing_Kneeling` is the nearest
  thing we own to working a mechanism.
- KayKit (CC0, 159 clips, none baked): `Skeletons_Taunt`, `Skeletons_Taunt_Longer` (the only taunt or roar we own),
  `Skeletons_Awaken_Floor/_Standing`, `Sit_Floor_StandUp`, `Sit_Chair_StandUp`, `Cheering`, `Working_A/B/C`, `Lockpick`.
  Its rig has other bone names and toy proportions (short limbs, no spine chain); `bake_anims.gd` has no map for it,
  and the clips are hand-keyed in a bouncy style. Usable for a giant's taunt only after a look.

## 2. Hand-coded motion that a clip should or could replace

| Where | What is procedural | Owned clip that could replace it | State |
|---|---|---|---|
| `FighterRig` `Mode.HURT` | free `hit_chest` at 85%, 0.4 s, one direction | `*_hit_f/l/r`, and the 96 `_React` clips paired to each attack | **replaced** by `*_hit_*` (this pass); `_React` still open |
| A foe struck while on guard or spent | nothing: a flash, sparks, pushed back a pace | `*_hit_*` body only | **added** (`FighterRig.flinch`) |
| `Mode.DEAD` | free `death`, one direction; the giant fell like a man | `*_death_*` | **replaced**; a giant's is played at a third of the pace |
| `Mode.STAGGER` | free `stunned` under the body at 70%, arms and blade by code | the packs have no stagger; `*_hit_*` opens it | **the hit opens it** (this pass), then `stunned` as before |
| `Mode.ROAR` (a foe's announce, the Colossus waking) | all code: hand to (0.55, 1.5), back arched on a sine | none in the bought packs; KayKit `Skeletons_Taunt` | open: needs a KayKit bone map and a look |
| `Mode.RECOVER` (a spent foe) | all code: blade low and wide, chest heaving on a sine | `AttackN_StageK_Back` returns (39, not baked) | open |
| Guard pose arms (`_guard_pose`) | IK targets; the packs' stance only under the body (85%) | `*_idle` whole body | deliberate: the gear's grip points and the camera behind the knight; see 4.6 |
| Road walk start, stop | a damped mass (`_travel`), clip weight faded with speed | `Walk_Fw_Start/End` (baked now), but only into the packs' own guarded walk | open, see 5 |
| Turn on the spot (`explore.gd`, `route_life.gd`) | yaw eased by code, feet re-stepped by `_feet_step` | Explosive `UnarmedTurn*` (free) | open |
| Feet in a fight (`_feet_step`), on the road (`_feet_walk`), in a foe's blow (`_feet_clip`) | every foot placed by code over the clip's legs | - | deliberate (no root motion: the rules move the body) |
| Parry sword arm, `clash`, `bind`, `brace`, `bite`, `halt` pins | IK to a world point | - | right tool: a contact point |
| Winch, chest, shrine (`explore.gd` `_act`, `RouteKit.Reach`, `stoop`, `lean`) | hand IK to the handle, spine leant on a sine | UAL 2 `Chest_Open`; nothing for a crank | chest open; the crank has to follow the handle, IK is right |
| Sitting, kneeling, rising (`CineSeat`) | hips and legs posed by code | UAL 1 `sit_idle`, `sit_exit` (baked, unused), KayKit `Sit_*` | open |
| Head (`look`, `NECK_TURN`) | look-at on the opponent in every body clip | - | deliberate; a hit reaction now keeps the clip's head |
| Fingers (`SkinDriver.curl`) | one curl value a hand | the source's 40 finger bones | open, see 3.2 |
| Claw fighters | everything | no pack set suits them | open |

## 3. Retargeting

How it works (`tools/bake_anims.gd`, `SkinDriver._overlay`): for 22 bones the bake stores the bone's model-space
turn away from the source's rest pose, in a frame where the figure faces -Z, plus the hips' height (as a fraction of
standing height) and travel (in hip heights). The player applies each turn to its own rest pose, after lining its own
rest limb up with the source's (A-pose against T-pose). No bone map is needed for the bought packs.

### 3.1 Measured, source against our knight

`anim_audit --measure`, both figures at the knight's size, per frame at the source's 30 fps. Offsets are of a joint
from its own hips, source minus retarget, mean (worst). "Before" is `--oldmotion`.

| Clip (source -> ours) | Body | Feet | Hands | Hips' turn against the source, before -> now |
|---|---|---|---|---|
| `ss` Idle1 -> `ss_idle` | m | 4 cm (6) | 8 cm (10) | **13 deg -> 0** |
| `ss` Idle1 -> `ss_idle` | f | 6 cm (9) | 8 cm (9) | **8 deg -> 0** |
| UAL Walk_Loop -> `walk` | m | 6 cm (12) | 17 cm (23) | **13 deg -> 0** |
| UAL Walk_Loop -> `walk` | f | 8 cm (16) | 22 cm (34) | **8 deg -> 0** |
| `ss` Walk_Fw_Loopable -> `ss_walk_f` | m | 7 cm (15) | L 13 cm (26), R 8 cm (9) | 15 deg -> 3 |
| `ss` Attack1_Stage3_Complete -> `ss_cut_r_high` | m | 5 cm (11) | L 10 cm (26), R 14 cm (**48**) | 24 deg -> 12 |
| `ss` Attack4_Stage1_Complete -> `ss_cut_d` | m | 7 cm (12) | L 11 cm (19), R 17 cm (**38**) | 24 deg -> 14 |
| `ss` Block1_Idle -> `ss_block_idle` | m | 4 cm (5) | L 23 cm, R 10 cm | 12 deg -> 0 |
| `ss` Block1_Parry -> `ss_parry` | m | 5 cm (5) | L 18 cm (31), R 9 cm (15) | 20 deg -> 8 |
| `ss` Hit_Fw -> `ss_hit_f` | m | 4 cm (5) | 7 cm (12) | 13 deg -> 3 |
| `ss` Death_Fw -> `ss_death_f` | m | 4 cm (5) | L 16 cm (41), R 10 cm (16) | 6 deg |
| `th` Idle1 -> `th_idle` (greatsword in hand) | m | 4 cm (5) | L 22 cm, R 5 cm | 13 deg -> 0 |
| `th` Attack5_Stage2_Complete -> `th_cut_l` (greatsword) | m | 5 cm | L 39 cm (**85**), R 17 cm (**45**) | 19 deg |
| `th` Attack5_Stage3_Complete -> `th_cut_r2` (greatsword) | m | 5 cm | L 31 cm (**79**), R 17 cm (**45**) | 15 deg |
| `dw` Idle1 -> `dw_idle` (pair in hand) | m | 4 cm | 7 cm, 8 cm | 0 deg |

The right-hand column is the figure as the game draws it with its gear in hand (sword and shield unless noted), so
it includes the gear layer: the shield kept off the body, the blade kept out of the knight's own armour, the second
hand brought onto a two-handed grip.

Reading it:
- **Legs and hips come across well**: feet within 4 to 8 cm of the source through whole clips, hip height within
  3 cm. No clip floats or sinks by itself: lowest ankle within 2.5 cm of the source in everything measured; a body lying dead is held 21 cm higher at the hips
  than the source's, by the armour's thickness on the floor (`_ground`). The legs are
  the same proportion as the source's (thigh 0.42 and shin 0.44 of hip height on knight_m, 0.43 and 0.43 on the
  Mixamo skeleton).
- **Both knights stood turned against every clip.** `SkinDriver` took "forward" from the left boot (ankle to toe)
  at rest. The knights' rest poses have the boots turned differently on each side: knight_m_v4 left 12.5 degrees in,
  right 18.4 out; knight_f_v3 7.8 in, 7.1 out; both sources 0 and 0. So the whole figure was drawn turned by the left
  boot's angle against the frame the clips are played in: a walk went 12.5 degrees crabwise to its own path, a cut
  was aimed 12.5 degrees off the opponent, and the right boot stood 31 degrees out. **Fixed** (`_rest_forward`,
  `_square_feet`): forward is now square to the line through the hip joints, and each boot's rest is turned to point
  that way, as the sources' do.
- **Hands are where it is lost.** Turn-for-turn retargeting does not keep hand positions on arms and shoulders of
  other proportions: 7 to 17 cm off the source on average, and in the fast part of a cut the sword hand is up to
  48 cm from where the animator put it (45 cm with a greatsword, the second hand then up to 85 cm, following the
  handle). The shield hand sits 23 cm off in the block. After the facing fix the hips are still 12 to 19 degrees off
  the source at moments inside cuts. The game hides all of it by solving the hands again with IK, which is why the
  arms are on IK so much of the time (4.6), and why a cut's arm does not quite belong to its body.
- Shoulder and arm twist: there are no twist bones on either skeleton and none are baked; the forearm's roll goes
  wholly into the hand joint. On the plate forearms this reads as the gauntlet turning at the wrist.
- Scale: the giant plays the same clips at 1.75 times the size. Nothing is distorted by it, but a clip made for a
  man moves a giant's sword tip 1.75 times as fast; see 4.2.

### 3.2 What the bake leaves behind

- **44 of 66 source bones**: all 40 finger and thumb bones (the packs animate the grip: fingers open on a draw, the
  off hand slides on a greatsword), the two toe ends, the root, the head end. Our knights have the finger bones;
  they get one curl value a hand from code.
- **The first frame's hip offset** and the root bone's turn. In-place files keep a hip sway within the pace, which
  is baked; root-motion files have their travel baked into the hips' track.

## 4. Where quality is lost in integration

### 4.1 Not in the bake's sampling or compression
The sources are 30 fps. The bake samples at 30 fps on the source's own frames: every clip has (frames + 1) keys on
each of its 23 tracks (checked on all 182), nothing is dropped or reduced, and `ResourceSaver.FLAG_COMPRESS` is
lossless file compression, not Godot's animation compression. Rotations are interpolated on the short arc between
keys at play time. Nothing is lost here; 30 keys a second is what was bought.

### 4.2 Most of every attack is never shown, and what is shown is retimed (the largest loss)
"The rules own the time" (`ANIMATION_LIBRARY.md`): a cut must land when `DuelSim` says, so the rig finds the clip's
contact frame and its wound-up pose and maps game time onto the stretch between them. Measured on the rig
(`_au` after `swing()` / `telegraph()`):

| Who | Swipe | Clip | Clip length | Wind-up skipped | The blow itself: clip time -> game time | Follow-through | Share of the clip ever shown |
|---|---|---|---|---|---|---|---|
| Knight | R | `ss_cut_r_high` | 1.57 s | 0 to 0.75 s | 0.06 s -> 0.16 s | to 1.50 | 48% |
| Knight | L | `ss_cut_l` | 2.53 s | 0 to 0.54 s | 0.06 s -> 0.16 s | to 0.93 | 15% |
| Knight | D | `ss_cut_d` | 0.97 s | 0 to 0.31 s | 0.09 s -> 0.16 s | to 0.50 | 20% |
| Knight | DL | `ss_cut_dl` | 2.23 s | 0 to 0.76 s | 0.09 s -> 0.16 s | to 0.88 | **6%** |
| Knight | DR | `ss_cut_dr2` | 1.50 s | 0 to 0.67 s | 0.10 s -> 0.16 s | to 1.50 | 55% |
| Knight | U | `th_cut_u` (borrowed) | 0.80 s | 0 to 0.29 s | 0.09 s -> 0.16 s | to 0.80 | 64% |
| Gate Colossus | L sweep | `th_cut_r2` | 1.03 s | 0 to 0.27 s | warning: 0.13 s of clip over 1.06 s; blow: **0.06 s -> 0.34 s** | to 0.53 | 25% |
| Gate Colossus | R sweep | `th_cut_l` | 0.90 s | 0 to 0.23 s | warning: 0.13 s over 1.06 s; blow: **0.06 s -> 0.34 s** | to 0.49 | 29% |
| Gate Colossus | slam | `th_cut_d` | 0.73 s | 0 to 0.15 s | warning: 0.13 s over 0.36 s; blow: 0.09 s -> 0.24 s | to 0.48 | 45% |

What this does to the picture:
- The animator's anticipation (the step, the coil, the weight going back) is the first half second of each clip and
  is never played for the knight. A cut starts from a pose 0.1 s before the wound-up one, reached by a 0.09 s
  cross-fade from the guard.
- The Colossus's blow is **two frames of authored motion** (at 30 fps a sword swing is two to four frames long)
  played over a third of a second, a fifth of its speed, with the 1.06 s warning before it made of four frames at an
  eighth of theirs. Between two keys every bone turns at an even rate, so the swing has the rules' easing curve
  (`pow(u, 2.1)`) instead of the clip's own acceleration, and the body does nothing the animator made while the blade
  travels. This is the "moving statue" quality of a slow foe's attack.
- Each cut is then turned at the shoulder by up to 57 degrees to lie on the swiped line (`clip_roll`: -21 to +23
  degrees above), one clip serving two or three swipes. The trunk and legs still do the clip's cut; the arm does
  another.

Why it is so: swipe-to-hit in 0.16 s, eight swipe directions, and telegraphs whose lengths are balance data. Those
are design choices, not mistakes, but they are the reason bought attacks do not read as bought attacks.

### 4.3 Root motion is thrown away
Hits, deaths, dodges, dashes, block hits and parries exist only with root motion. The duel owns where the two bodies
are, so `clip_travel` is 0 for everything but a sidestep, a roll and (now, at 45%) a death; a clip's steps then
happen on the spot and `_feet_step` re-plants the feet by code. In-place attack clips drag a planted foot as the
hips shift; `_feet_clip` pins it. The feet you see in a fight are therefore almost never the clip's feet.

### 4.4 Cross-fades are short and are not blends
A change of pose is eased from a snapshot of the last frame (`SkinDriver.crossfade`): 0.09 s into a knight's cut,
0.1 s into a block, parry or dodge, 0.22 s out, 0.2 to 0.6 s for a foe. Only one clip is ever evaluated; there is no
blend of two running clips except in `CineActor`. So a walk cannot blend into a start or stop clip in step, and
every transition is "freeze, then slide to the new clip". Body-only clips (`_pick_clip`) fade by weight at 12 a
second with the weight dropped to 0 on a change, which is a visible dip through the procedural pose.

### 4.5 Idles are damped
The packs' stances breathe 5 to 6 cm at the chest every 1.33 s. `SkinDriver.idle_motion` / `idle_rate` scale that
by how winded the knight is: at rest the hips' travel in `ss_idle` is 0.5 cm against the source's 5.6 cm
(measured). It was done because 45 breaths a minute read as panting; the cost is a stance that hardly moves, and
the 1.33 s loop is all the idle there is. There is no longer idle, no weight shift and no look-around in the packs.

### 4.6 The arms are usually not the clip's arms
`clip_full = false` (walk under a carried sword on some rigs, stance, body clips) leaves both arms on IK targets
set by code; in a whole-body cut the shield arm takes 30% of the clip, the sword arm is rolled, a pinned arm
(`clash`, `brace`, `bind`) takes none. The trunk's turn in a body clip is limited to 34 degrees (`TRUNK_YAW`) and to
75 in a cut (`AU_YAW_MAX`). In the stance the body is the pack's at 85% and the arms are a hand-written guard. This
keeps blades on their contact points and out of the knight's own armour, and it is why the knight's upper body
often looks posed rather than animated.

### 4.7 Update and interpolation
The rig poses its skeleton in `_process` every drawn frame with `set_bone_global_pose`; nothing runs on the physics
tick, so there is no physics interpolation to go wrong, and `time_scale` (hit-stop, slow motion) scales every clock
together. No fault found here.

### 4.8 Camera
The duel camera stands behind and above the knight. It hides the knight's front (the grip, the face of the shield,
the chest's turn) and shows the foe's whole front, so the foe's retiming (4.2) is the most exposed thing on screen
while the knight's best poses face away. The winch shot stands back far enough that the hand on the crank is 20
pixels. Neither is an animation fault; both decide which of the faults above are seen.

## 5. What this pass changed (the Fallen Courtyard, winch yard to the Gate Colossus)

`--oldmotion` plays everything as it was (`SkinDriver.straight`, `FighterRig.owned`), from the same build.

- **Facing and boots** (3.1): every rigged figure, every clip, every scene. On the road the knight now walks along
  the path instead of 12.5 degrees across it, both boots point ahead.
- **Hit reactions**: `FighterRig.hurt(blow)` plays the pack's reaction for the weapon set and the side the blow
  came from (`ss_hit_f/l/r`, `th_`, `dw_`), whole body and head, at the clip's own pace for the clip's own length;
  the rules still free the knight after 0.4 s and whatever they do next takes over. `Duel` passes the blow's
  direction.
- **A struck foe reacts**: `FighterRig.flinch(blow, amount)` on every cut that lands on a foe that is on guard,
  spent or staggered: trunk, hips and legs from the hit clip at 55% (75% for a critical), weapon arms kept on their
  guard, state unchanged. A blow being wound up or thrown is not disturbed.
- **A stagger opens with the hit reaction**, then sways as before.
- **Deaths**: the pack's death for the weapon set, to the side of the killing blow where there is one, else thrown
  onto the back; 45% of the clip's travel; a giant's at a third of the pace (the packs' deaths are 0.4 to 0.9 s).
- Baked for the next step, not yet played: `ss_walk_f_start`, `ss_walk_f_end`.

Not changed, and why:
- **Walk loop, starts, stops, turns.** The packs' walks are guarded combat advances (wide stance, sword up, shield
  out; `marketing/anim_audit/01b_walk_loop_pack_unused.mp4`). Their start and stop clips join only that walk. On
  the road the knight carries the sword low and walks the free library's relaxed walk, which is the better read for
  travelling; the starts and stops stay the damped mass, the turns stay code. Using the bought set would mean a
  second, guarded gait for hostile ground with a two-clip blend the rig does not have (4.4).
- **The winch.** Nothing owned turns a crank, and the hand has to stay on a handle that goes round: IK is right.
- **The Colossus's roar and rise.** No roar or taunt in the bought packs; see 2.
- **Attack timing** (4.2). Changing it means changing the combat rules' numbers.

## 6. What would still be needed, honestly

1. **Clip-led timing for foes** (code and data, no purchase): take each foe attack's warning and swing lengths from
   the clip (play the authored wind-up from its first frame at its own pace, land on the clip's contact frame) and
   feed those times to `DuelSim`, instead of fitting two frames of clip to the data. This is the single change that
   would make the bought attacks look bought. The knight's cuts cannot have it without giving up the 0.16 s response.
2. **The paired `_React` clips** (owned, 96): bake the reactions that belong to the attacks the foes use and play
   them on the knight from the attack's contact frame. One was looked at
   (`th` Attack5_Stage2_Complete_React): it stands ready, takes the blow from the right side at the paired frame and
   recovers; better than a generic hit.
3. **A two-clip blend in the rig** (code): needed for start and stop clips, for turns, and to stop transitions
   passing through a frozen snapshot.
4. **Fingers in the bake** (code, about 0.9 MB more): 40 more tracks from the bought packs.
5. **Hands by position, not by turn** (code): retarget the wrists of a two-handed grip and the shield arm as IK
   goals taken from the source, so the off hand is on the handle because the clip put it there.
6. **Clips we do not own**: a relaxed armed walk with start, stop and turn (sword low, shield down); idles of 8 to
   15 s with weight shifts and looks; a heavy stagger and a guard-break; a giant's roar, rise from sitting, and a
   two-handed set authored at a giant's pace (the bought two-handed attacks are 0.7 to 1.0 s, a man's speed);
   executions and finishers for two bodies; working a crank or lever; kneeling to pray. Mocap or hand-keyed, not a
   bigger pack of the same kind.
7. **An engine limit**: none found. Godot 4.6 plays these clips exactly; an `AnimationTree` with root motion and
   blend spaces would do 3 for free but would replace the canonical-frame retarget this project is built on.

## 7. Side by side (`marketing/anim_audit/`)

Each film has three panels under identical cameras on one floor grid: SOURCE (the clip as authored, on its own
skeleton, drawn as a mannequin: orange is the figure's right, blue its left) | RETARGET (the baked clip on our knight,
whole body, with the gear layer) | IN GAME (the knight or the foe driven through `FighterRig`'s own state machine for
the same move). Every film has a `_sheet.jpg` of frames beside it. Rendered here with software Vulkan: the source
files are not on the render worker and may not be put there through the repository.

| Film | Source clip | What it shows |
|---|---|---|
| `01_walk_loop_ual.mp4` | UAL 1 Walk_Loop | The walk the game uses (a free clip). Retargeted bare, the sword flails with an arm swing made for an empty hand; in game the arms are on a coded carry, so only the legs and trunk are the clip. |
| `01b_walk_loop_pack_unused.mp4` | `ss` Walk_Fw_Loopable | The bought walk, never played: a guarded advance, wide and low, sword up, shield out. |
| `02_walk_start_stop.mp4` | `ss` Walk_Fw_Complete (start, loop, stop) | The bought start and stop beside the game's: a body eased up to speed and down again, feet re-stepped by code. |
| `03_idle_stance.mp4` | `ss` Idle1 | The fighting stance: the source breathes 5.6 cm; in game the breath is scaled to 0.5 cm and the arms are a coded guard. |
| `03b_idle_at_ease.mp4` | UAL 1 Idle_Loop | Standing out of combat (free clip under the body, arms on the carry). |
| `04_attack_single.mp4` | `ss` Attack1_Stage3_Complete | One cut. Source: 1.57 s with a 0.6 s wind-up. In game: the cut is over in 0.16 s from a pose just before the blow. |
| `04b_attack_chain.mp4` | `ss` Attack8 (a three-cut chain, 4.0 s) | The authored chain beside three swipes (L, R, DL) as a player throws them: three separate clips, each entered at its blow. |
| `05_block.mp4`, `05b_parry.mp4` | `ss` Block1, Block1_Parry | The body follows the clip; the sword arm stays on its coded guard, the shield goes to the blow by IK. |
| `06_hit_source_retarget_before_after.mp4` | `ss` Hit_Fw | Four panels. Before: a 0.4 s lean of the trunk. After: the pack's reaction, a step back and a recovery. |
| `07_death_source_retarget_before_after.mp4` | `ss` Death_Bw | Before: the free library's one fall. After: thrown onto the back as the pack has it. |
| `08_colossus_attack.mp4` | `th` Attack5_Stage3_Complete | The Gate Colossus's sweep. The source is done in a second; the giant holds four frames of it for the 1.06 s warning and swings two frames of it over 0.34 s. |
| `08b_colossus_death_source_retarget_before_after.mp4` | `th` Death_L | Before: a man's fall at a man's pace. After: the two-handed set's death at a third of its pace. |

## 8. Before and after, the same sequence

The Fallen Courtyard from the winch yard through the fight with the Gate Colossus, the same build, cameras and run,
`--oldmotion` on the left:

| Film (`marketing/anim_audit/`) | Run | What to look at |
|---|---|---|
| `seq_walk_winch_before_after.mp4` (+ `_sheet.jpg`) | `--screen=routewalk --from=3 --until=4` | Standing at the fork, the walk to the winch-house, the turn to the crank, the crank, the gate. Before, the knight's back is turned to the right of the way they walk and the right boot points out; after, the body is square to the path. Start, stop, turn and the crank itself are the same code in both. |
| `seq_colossus_fight_before_after.mp4` (+ `_sheet.jpg`) | `--screen=routewalk --from=4 --until=5 --fight --bot=3 --want=4:gate_colossus` | The Colossus rising and coming on (unchanged: code), the fight, the death. After: the Colossus's trunk gives to each cut that lands, a stagger opens with a reel, the knight's hurt is the pack's stumble instead of a lean, the giant comes down in the two-handed set's death at a giant's pace. |

The two fights are not blow for blow the same: where a blade meets a body is measured on the posed figures, so a
changed pose changes which cuts bite and when, and the bot's fight runs on from there. Same seed, same rules, same
cameras. Rendered with software Vulkan at 1280x720 (the render worker did not take the two jobs queued for it:
`anim_seq_before`, `anim_seq_after`; they can be fetched later with `tools/hr_jobs.py fetch`, with sound).

## 9. Combat timing pass (2026-11-30): clip-led foes, paired reactions

The fix section 6 called "the single change that would make the bought attacks look bought", with the reactions that
pair with them. `--oldtiming` plays the timing as it was (`FighterRig.led = false`, and `Db` puts back the three
warnings changed in the data); `--oldmotion` is unchanged and independent. Old films use both.

### 9.1 What a foe's attack does now
- **The clip leads.** The authored wind-up is played from its first usable frame at the foe's pace, then the authored
  blow at the same speed, landing on the rules' hit (`FighterRig._au_lead`, `_au_time_led`). The pace is 1.0 for a
  man-sized foe and `1 / sqrt(size)` for a bigger one (Ashen Sentinel 0.83, Gate Colossus 0.76, floor 0.72). One speed
  factor a blow, 0.8 to 1.25 of that pace, fits the clip to the warning. A warning shorter than that joins the wind-up
  part-way; a longer one is spent at the top of the wind-up, settling through its last 0.1 s of clip.
- **The warning starts with the wind-up.** The cue, the unblockable ring and the wind-up all start on `boss_telegraph`
  as before; what changed is that the body now moves through the animator's whole wind-up from that instant instead of
  easing into a pose 0.12 s before the blow. Nothing was added in front of the cue.
- **The clip is chosen by its length** (`AU_FOE`): of the clips owned for a cut, the one whose own wind-up is nearest
  the warning. New from the packs: `th_wind_l` (two-handed Attack5 up to its first cut, 0.95 s of wind-up) for a
  giant's sweep to its left, and `ss_cut_r2` (1.07 s) for a slow one-handed haul. A wind-up may coil the chest up to
  126 degrees from the opponent if it starts facing them (it was cut at 75).
- **The blow is the clip's own**: two to four source frames at the foe's pace (0.06 to 0.15 s), where it was stretched
  over the rules' `swing` (0.15 to 0.34 s) on an easing curve. The whoosh is moved to 0.14 s before the hit.
- **Data** (`tools/gen_bosses.py`, `LED`): three warnings brought nearer their clips: Gate Colossus `fell_l` 1.4 ->
  1.15 and `fell_fell` first cut 1.35 -> 1.15, Rampart Brute `haul_r` 1.2 -> 1.0. The old values stay beside them as
  `windup0`. `DuelSim` is untouched (it never read `swing`); its tests' expected values did not change. New test:
  `t_clip_led_timing`.

### 9.2 Measured (`pose_review --timing`, headless, the rig's own numbers)
Share = part of the clip's length ever shown. Moving = seconds of real time the wind-up moves through authored frames.
Held = seconds at the top of the wind-up. Speed = clip seconds per second (authored = 1.0).

| Foe, attack | Clip old -> new | Share | Warning s | Moving s | Held s | Blow s | Speed |
|---|---|---|---|---|---|---|---|
| Gate Colossus, left sweep `fell_l` | `th_cut_r2` | 25% -> 52% | 1.40 -> 1.15 | 0.53 -> 0.51 | 0.53 -> 0.38 | 0.34 -> 0.10 | 0.60 |
| Gate Colossus, right sweep `fell_r` | `th_cut_l` -> `th_wind_l` | 29% -> 89% | 1.40 | 0.53 -> 1.16 | 0.53 -> 0.00 | 0.34 -> 0.09 | 0.68 |
| Gate Colossus, slam `hammer` | `th_cut_d` | 44% -> 65% | 1.70 | 0.60 -> 0.31 | 0.76 -> 1.07 | 0.34 -> 0.15 | 0.60 |
| Gate Colossus, held slam `hammer_held` | `th_cut_d` | 44% -> 65% | 2.40 | 0.60 -> 0.31 | 1.53 -> 1.77 | 0.27 -> 0.15 | 0.60 |
| Gate Colossus, `stomp` | `th_cut_d` | 44% -> 65% | 1.30 | 0.51 -> 0.31 | 0.51 -> 0.67 | 0.28 -> 0.15 | 0.60 |
| Gate Colossus, `grab` (thrust) | `th_combo_thrust` | 16% -> 16% | 1.30 | 0.51 -> 0.00 | 0.51 -> 0.98 | 0.28 -> 0.32 | 0.60 |
| Gate Colossus, pair `fell_fell` 1 / 2 | `th_cut_r2` / `th_cut_l` -> `th_wind_l` | 25% -> 52% / 29% -> 89% | 1.35 -> 1.15 / 1.15 | 0.50 -> 0.51 / 0.40 -> 0.96 | 0.50 -> 0.38 / 0.40 -> 0.00 | 0.34 -> 0.10 / 0.34 -> 0.07 | 0.60 / 0.82 |
| Rampart Brute, `haul_l` | `ss_cut_r_high` -> `ss_cut_r2` | 14% -> 48% | 1.20 | 0.47 -> 1.02 | 0.54 -> 0.00 | 0.19 -> 0.07 | 0.88 |
| Rampart Brute, `haul_r` | `ss_cut_l` | 19% -> 35% | 1.20 -> 1.00 | 0.47 -> 0.59 | 0.54 -> 0.19 | 0.19 -> 0.08 | 0.72 |
| Rampart Brute, slams (`breaker`, `quake`, `held`) | `ss_cut_d` | 34% -> 52% | 1.25, 1.50, 1.90 | 0.47 -> 0.29 | 0.59-1.26 -> 0.70-1.35 | 0.16-0.19 -> 0.13 | 0.72 |
| Hollow Soldier, `cut_l` | `ss_cut_r_high` | 14% -> 54% | 0.85 | 0.35 -> 0.68 | 0.35 -> 0.00 | 0.15 -> 0.06 | 0.96 |
| Hollow Soldier, `cut_r` | `ss_cut_l` | 19% -> 35% | 0.85 | 0.35 -> 0.53 | 0.35 -> 0.12 | 0.15 -> 0.08 | 0.80 |
| Hollow Soldier, `chop` | `ss_cut_d` | 34% -> 52% | 1.00 | 0.42 -> 0.26 | 0.43 -> 0.50 | 0.15 -> 0.12 | 0.80 |
| Hollow Soldier, `one_two` 1 / 2 | `ss_cut_r_high` / `ss_cut_l` | 14% -> 54% / 19% -> 35% | 0.80 / 0.75 | 0.33 -> 0.64 / 0.30 -> 0.53 | 0.33 -> 0.00 / 0.30 -> 0.02 | 0.15 -> 0.06 / 0.15 -> 0.08 | 1.02 / 0.80 |
| Hollow Soldier, `shove` (thrust) | `ss_thrust2` | 53% -> 53% | 0.90 | 0.38 -> 0.03 | 0.38 -> 0.19 (at the start) | 0.15 -> 0.66 | 0.80 |

Means over every attack of every string and phase:

| Foe (attacks) | Share old -> new | Moving s | Held s | Blow s |
|---|---|---|---|---|
| Gate Colossus (8) | 32% -> 62% | 0.52 -> 0.51 | 0.66 -> 0.66 | 0.32 -> 0.14 |
| Rampart Brute (5) | 27% -> 48% | 0.47 -> 0.50 | 0.75 -> 0.64 | 0.18 -> 0.11 |
| Hollow Soldier (6) | 26% -> 47% | 0.35 -> 0.45 | 0.36 -> 0.14 | 0.15 -> 0.18 |
| Banneret (9) | 24% -> 48% | 0.29 -> 0.43 | 0.29 -> 0.04 | 0.11 -> 0.14 |
| Pike Sergeant (17) | 33% -> 53% | 0.31 -> 0.28 | 0.36 -> 0.31 | 0.15 -> 0.13 |
| Ashen Sentinel (44) | 29% -> 53% | 0.40 -> 0.38 | 0.44 -> 0.42 | 0.22 -> 0.16 |

"Moving" before was an eased change of pose into four frames of clip; now it is the clip's own frames in order. Read
the table honestly:
- **Sweeps and level cuts are clip-led.** The side cuts have wind-ups of 0.5 to 1.1 s in the packs and now show them.
- **Falling cuts and thrusts still wait.** The packs' overhead cuts have 0.26 to 0.38 s of wind-up and their thrusts
  are taken from the middle of chains; a 1.3 to 2.4 s warning is therefore mostly a raised blade held (it settles, it
  is not frozen). Shortening those warnings to the clips would turn a 1.7 s slam into a 0.6 s one on the first boss of
  the phone test, which nobody has played; it is left as data and said here. A thrust whose wind-up is inside its
  drive (`ss_thrust2`) waits at the start instead of at the top.
- **A giant's clips run at 0.60 to 0.82 of authored speed**, below the 0.8 aimed at for man-sized foes (which run 0.72
  to 1.02; the Brute's are slowed by its size too). The packs have no two-handed set at a giant's pace.

### 9.3 The knight's cuts
The swipe lands when it did: `DuelSim` puts contact at `CONTACT_FRAC` of the weapon's swing (0.156 s for the 0.26 s
sword) and the rig is told the same number; neither changed, so swipe-to-contact is 0.16 s before and after, both
bodies. What changed, with `--oldtiming` to compare:
- the 0.16 to 0.20 s of clip before contact is played at one even speed (1.0 to 1.25), where it was on a `pow(u, 1.5)`
  curve; what follows contact plays at 1.0 (was 1.2) and runs on to the end of the clip's usable recovery while the
  knight is free, up to 1.2 s (was 0.3 s); any new swipe, block or dodge still takes over at once;
- a falling cut is the two-handed set's overhead one-handed (`th_cut_d`, `AU_NEAR`): 7 degrees of shoulder roll for 15,
  70% of its clip for 30%.

| Swipe | Clip old -> new | Share | Roll at the shoulder, degrees (male / female) |
|---|---|---|---|
| R | `ss_cut_r_high` | 54% -> 59% | -9 -> -4 / -7 -> 0 |
| L | `ss_cut_l` | 19% -> 19% | -15 -> -9 / -19 -> -14 |
| U | `th_cut_u` | 77% -> 77% | +34 -> +19 / -12 -> -22 |
| D | `ss_cut_d` -> `th_cut_d` | 30% -> 70% | -6 -> +7 / 0 -> +5 |
| UR | `ss_cut_r_high` | 56% -> 61% | +29 -> +38 / +32 -> +38 |
| UL | `th_cut_u` | 77% -> 77% | +44 -> +29 / +33 -> +24 |
| DR | `ss_cut_dr2` | 62% -> 60% | -19 -> -25 / -18 -> -24 |
| DL | `ss_cut_dl` | 10% -> 10% | +23 -> +16 / +15 -> +11 |

Honestly: the knight's cuts changed little. The worst roll went from 44 to 38 degrees; UR and DR got a few degrees
worse (the roll is measured across the last frames before the hit, which the even speed moved). Nearer clips were
tried and rejected on the numbers: `th_cut_ur` for UR needs 47 degrees, `ss_cut_dr` for DR has 0.03 s of usable clip
before contact, `ss_c8_3` and `ss_fin_cleave` for DL are no nearer. The packs have no one-handed rising or diagonal
rising cut; the shares that stayed low (L, DL) are cut off where the clip turns the knight's back to the foe.

### 9.4 Paired reactions, staggers, root motion
- **18 `_React` clips baked** (`<attack clip>_re`, the six cuts in use of each weapon set), from the root-motion files,
  turned 180 degrees in the bake (`"turn": 180`): the packs author the victim facing the attacker, and the first bake
  played them with the back to the blow.
- **Played from the attacker's contact frame**: `hurt`, `flinch` and `stagger` take the attacker's `cut_now()` (its
  clip and clip time) and join `<clip>_re` 0.04 s before that clip's contact, for up to 0.95 s (0.5 s for a flinch),
  never on into the reaction to a chain's next cut. No paired clip (claws, dragons, combo-only clips): the pack's
  directional hit as before. A two-handed victim takes a one-handed set's reaction on the body only.
- **Heavier for big blows**: a blow of 30 damage or more is taken at 0.8 of the reaction's pace; a stagger plays the
  paired reaction whole and further cuts no longer restart it.
- **Root motion**: the struck knight is carried back by the reaction's own steps (`react_frac()`: the clip's travel
  decides when the body moves, the duel's `p_back` still decides how far, so nobody leaves the duel's ground or meets a
  wall that the old even push would not have). The foe's give-way stays the duel's (`f_back`); deaths keep 45% of their
  clip's travel from the audit pass. Feet are placed by the stance stepping as before, not by the clip.
- **Recovery**: a foe's follow-through plays at the clip's pace and slows to rest (0.25 to 1.1 s), then the spent pose
  as before. The `_Back` returns were not baked: the `_Complete` clips in use already contain theirs, and a foe is
  held open by the rules for longer than any of them lasts.

### 9.5 Films (`marketing/anim_pass/combat/`)
All software Vulkan, no sound; the render worker had jobs queued and was not taking them.

| File | What |
|---|---|
| `exchange_colossus_m_old_new.mp4` (+ `_windup_sheet.jpg`, `_hit_sheet.jpg`) | `pose_review --exchange=gate_colossus --combo=fell_r`, male knight. One scripted exchange, **identical in both** (no bot, no rules): the right sweep lands, the knight reacts, three cuts, a stagger, the death. |
| `exchange_colossus_f_old_new.mp4` (+ `_sheet.jpg`) | the same with the female knight and the pair `fell_fell` (left sweep, then right). |
| `exchange_soldier_f_old_new.mp4` | Hollow Soldier `one_two` against the female knight. |
| `duel_soldier_f_old_new.mp4` | `--demo=hollow_soldier --bot=3 --skip_intro --body=f`, the real duel. **The bot's fight is not the same run to run**: the two sides are two different fights under the same camera rules. |
| `courtyard_colossus_m_old_new.mp4` (+ `_sheet.jpg`) | The Gate Colossus where it stands: `--screen=routewalk --from=4 --until=5 --fight --bot=3 --body=m --want=4:gate_colossus`, 34 s from the approach to the death. Right: this pass. Left: the audit pass's own "before" render of the same scene and cameras (`--oldmotion`, the timing as it was; `marketing/anim_audit/seq_colossus_fight_before_after.mp4`), reused because the scene renders at one to two frames a second here and the render queue was shared by six agents. Two different runs of the bot. `--from=4`, not 3: the walk to the winch has no combat in it. The new side was rendered before `th_wind_l`'s follow-through was shortened (its blade rises again after a right sweep) and before a clip's travel was read from the hips again (9.6). |

Not filmed: the Courtyard sequence with the female knight, and a fresh `--oldtiming --oldmotion` render of it (render
time); she is in the exchange and duel films. The exchange films' new sides were rendered before the travel fix in
9.6, so the knight's steps back in them follow a hand's track, not the hips'.

### 9.6 Looked at, and what is still wrong
No independent reviewer could be spawned from this session; the strips were read by the agent that made the change.
- The Colossus's right sweep is now a step, a lift and a full coil that shows most of its back before the blade comes
  round. It is the clip as bought and reads as a heavy blow; it is also showier than the rest of the fight.
- The knight's paired reaction to a giant's sweep folds low and twists away for about half a second. It is a much
  bigger reaction than before; whether it is too big for a blow the rules call ordinary is the owner's call.
- Reactions are joined by a 0.06 s cross-fade from whatever pose the victim was in; a victim mid-cut snaps a little.
- The paired clips stand the victim square to the attacker; our stance is bladed 30 to 50 degrees, so the chest
  turns as the reaction starts.
- **Found on the way**: `SkinDriver.clip_travel_frac` took the last position track of a clip, which since the rig
  pass's bake is a hand's, not the hips'. Dodges and the new reaction travel were paced by it. Fixed (it asks for the
  hips' track by name); not re-filmed.
- **From the independent clipping review of the baseline films** (three findings handed to this stream):
  the Pike Sergeant's corpse in the air beside the ward steps: a death's throw carried the body sideways off the
  level it stood on. `FighterRig._death_room` now shows only as much of the throw as stays on level ground (tested on
  a made-up drop; **not re-filmed on the steps**). The Ashen Sentinel's greatsword through the knight on a block and
  at range (reach against spacing), and the knight walking through corpses on the road: **not addressed**; the first
  needs the duel's spacing checked against each clip's reach at contact, the second belongs to the road walk.
- Slams and thrusts: see 9.2. Dual-weapon foes and the three bosses' later phases were measured (Sentinel) but not
  looked at in motion. Nothing here has been played on a phone or by a person: the feel of the shorter Colossus
  warning (1.15 s) and of 0.06 to 0.15 s blows is untested.

## 10. Rig pass (2026-11-30): two-clip blend, hands by position, fingers, joined starts, stops, turns and idles

**State: asked for with `--rigpass`, not on by default.** The numbers below are measured; the films that would
confirm it by eye could only partly be made (software Vulkan behind a shared render lock, the render worker not taking
jobs), and what was seen is mixed (10.6). `--oldmotion` plays everything as before the audit; `--oldrig` would keep the
audit's fixes and turn this pass off once it is the default. Three faults a clipping review found in the baseline
films are fixed in the default build (10.5): the scabbard, the sword's point on the ground, the reach at the winch.

### 10.1 What was built
- **Two-clip blend** (`SkinDriver.clip2`, `clip2_t`, `clip2_mix`, `clip2_for`): a second clip is sampled with the
  first and each bone's turn is the slerp of the two, both clips playing. It may take the whole body, the body
  without arms and head (`clip2_body`), or the legs and the hips' height only (`clip2_legs`); it may be played left
  for right (`clip2_mirror`) and with its own turn about the vertical taken out (`clip2_unyaw`). Cost: with no second
  clip nothing is added; with one, one more track read per bone (22 at most).
- **Hands by position** (`_place_hands`): the bake keeps each wrist's place from the hips in hip heights (two tracks
  a clip). After a whole-body clip has turned the arm, the arm is solved again so the wrist stands there; the elbow
  keeps the clip's side, the hand keeps the clip's turn, and the collar bone gives up to a third of its length where
  the place is past our (shorter) arm's reach. An arm the rig keeps on its own guard (a shield arm at 30% through a
  cut, a pinned blade) is not placed. `clip_hand` (what the combat code aims cuts with) predicts the same place.
  Story clips held by `CineActor` are left turned, not placed: their scenes were staged round those hands.
- **Fingers in the bake**: three joints a finger, each joint's turn from its own hand in the hand's rest grip frame,
  keyed 10 times a second. Found on baking them: **the packs hold most clips' hands shut on their own props and do
  not move them** (of 134 pack clips, the fingers move in about 20: the draws, the two-handed set's cuts where the
  second hand lets go, its deaths). A static pack fist says nothing about our hands, so only clips that move their
  fingers, and the free library's (unarmed, relaxed hands), are baked with fingers: 63 clips. A hand shut on a
  handle keeps the fitted fist (`curl` at 0.98 or more); a hand that holds nothing shows the clip's fingers.
- **Joined in step** (`FighterRig`, "rig pass" section at the end of the file):
  - *Walk start*: from a stand, `ss_walk_f_start` (bought) is played by the ground covered (`clip_ground_curve`,
    0.39 m), its legs and hip height over the walk loop at up to 70%, fading out over its second half; the loop is
    set to the stride the start leaves it in (`clip_match`).
  - *Walk stop*: when whoever moves the rig stops, the body has about half a pace to go; `ss_walk_f_end` (bought) is
    played over that distance, left for right when the stride is on the other foot, at up to 65%.
  - *Turn on the spot*: over 34 degrees, the free library's quarter turn (`turn_l90`, `turn_r90`) over the idle at
    75%, its own turn taken out and used as the pace of the body's turn, at 0.6 of its own speed; an about face is
    the quarter turn made twice (the library's half turn slid a planted foot 19 cm on the woman's body). Feet are
    locked to the ground by the walk's own foot pass while it plays.
  - *Stand at ease*: the relaxed idle at 55% (was 45%) and 65% of its own motion (was 12%), a breath every 4.2 s;
    every 6 to 13 s a second idle (`idle_talk`, body only, at 0.55 of its pace) is taken 25 to 45% of the way and
    given back, in place of the coded hip shift.
  - *Guard*: the packs' stance at 38% of its motion (was 12%), 3.3 s a loop.
  - One body clip to another now gives way over a third of a second with both playing, instead of the weight
    dropping to nothing.
- `src/dev/rig_probe.tscn` (headless): the ground each join clip covers, where it hands over to the loop, the turn
  clips' turns, the idles' own motion, a clip's fingers on our hand.

**No relaxed armed walk is owned.** The bought walks, starts and stops are a guarded advance from a bladed stance
(feet 56 cm apart fore and aft, 37 across; the road walk is 21 across). So the loop stays the free library's walk,
and the bought start and stop give their legs and hip rise only, under the walk's own trunk and arms. The only owned
turns are an unarmoured fighter's (a quarter turn in half a second, from a stance 59 degrees round); they are slowed
and tempered, not right for plate.

### 10.2 Hands: source against our knight (`anim_audit --measure`; mean (worst), cm from the hips)

| Clip | Body | Sword hand before -> with the pass | Other hand before -> with the pass |
|---|---|---|---|
| `ss_idle` | m | 8.7 (9.6) -> 3.7 (6.2) | 7.6 (9.8) -> 6.5 (8.5) |
| `ss_idle` | f | 8.5 (9.0) -> 5.3 (7.8) | 7.2 (8.8) -> 7.4 (8.9) |
| `walk` (UAL) | m | 15.7 (20.8) -> 1.2 (2.2) | 18.1 (21.7) -> 5.8 (7.0) |
| `walk` (UAL) | f | 18.6 (23.3) -> 1.3 (2.5) | 25.3 (32.2) -> 6.0 (7.7) |
| `ss_walk_f` | m | 7.3 (8.5) -> 2.8 (4.4) | 12.4 (27.3) -> 8.3 (18.6) |
| `ss_block_idle` | m | 10.1 (10.7) -> 3.2 (3.4) | 22.5 -> 21.2 (the board is stood off the body) |
| `ss_cut_r_high` | m | 9.5 (26.2) -> 6.9 (25.4) | 7.6 (15.9) -> 6.7 (15.8) |
| `th_idle` (greatsword) | m | 5 -> 0.3 (0.7) | 22 -> 15.8 (on our shorter handle) |
| `th_cut_l` (greatsword) | m | 10.1 (26.3) -> 8.5 (22.9) | 33.4 (82.7) -> 34.9 (84.3) |

Feet are unchanged (3.5 to 7 cm). What is left on the shield hand is the gear layer (board off the body and legs).
What is left in a cut is reach (a fully extended arm that is 8% shorter than the source's) and one frame of timing in
the measure at 30 fps. **The greatsword's second hand is not fixed**: the source lets go of the handle at the end of
a wide cut (hands 1.16 m apart) and our knight keeps both hands on it. The clip now says where the free hand should
be; letting the knight release as the foes do (`_release_l`) was not done.

`pose_review` on the knight's cuts with the pass on: unchanged within noise except the block's shield elbow (73 ->
49 degrees, the clip's own fold), and three thigh vertices within 3.5 cm of the blade at the very end of `cut_D`.

### 10.3 Road walk (`loco_probe --probe=walk`, the same course; before -> with the pass)

| | m | f |
|---|---|---|
| Planted-foot slide: worst of about 50 plants | 0.4 cm -> 1.0 cm | 1.0 cm -> 0.7 cm |
| Plants sliding over 3 cm | 0 -> 0 | 0 -> 0 |
| Walking in place (stride on, hips under 0.2 m/s) | 0.39 s -> 0.10 s | 0.10 s -> 0.10 s |
| Hips' height, worst jump in one frame | 7.7 cm -> 1.6 cm | 2.2 cm -> 1.6 cm |
| Hips' turn, worst in one frame | 3.6 deg -> 7.6 deg | 3.6 deg -> 7.6 deg |

The male body's 7.7 cm hip pop on coming to a stand is gone. The turn is faster in its fastest frame than the old
eased turn: it is the clip's own snap.

### 10.4 Idle (`loco_probe --probe=idle | guard`, 20 s, male; female within 0.1 cm)

| | Before | With the pass |
|---|---|---|
| At ease: chest, rise and fall in the breathing band | 0.27 cm | 0.31 cm |
| At ease: head, fore and aft | 0.5 cm | 2.6 cm |
| At ease: hips, side to side (the coded shift) | 2.2 cm | 0 (the second idle instead) |
| Guard: hips' rise and fall | 1.5 cm | 3.0 cm (source 5.6 cm) |
| Guard: chest in the breathing band | 0.51 cm | 1.13 cm |

### 10.5 Fixed in the default build (clipping review of the baseline films)
- **Scabbard**: it hung all but straight down, and a blade's length from the hip is the floor: a pole standing on the
  ground. It is slung at a slant now, and flattened further when the hips come down, so the chape stays 30 cm above
  the floor (`_holster`). It is still a blade's length (1.05 to 1.15 m on a 1 m hip) and trails behind the leg; a
  thinner, shaped scabbard is a modelling job. Not looked at on the foes or the seated Monarch.
- **Sword point on the ground** in the low carry: out of a fight the knight's point is kept 13 cm above the floor
  (`_off_floor`). Not filmed in the story scenes it was reported in.
- **Winch**: the knight stopped beside the wheel, where the handle's 82 cm circle is out of an arm's reach for most
  of a turn. They now step in front of the handle, square to the wheel, after sheathing, and the back and knees
  give by the handle's height. `marketing/anim_pass/rig/winch_m_before_sheet.jpg`, `winch_m_new_sheet.jpg`: the hand
  is on the handle over the top and forward; at the bottom of the turn it is still short. One hand only: the other
  carries the strapped shield. The sheathing is the pack's 0.8 s clip and is there, but the camera is still arriving.

### 10.6 Looked at (`marketing/anim_pass/rig/`), and what is not solid
No independent reviewer could be spawned from this session. Software Vulkan, 640x360 unless noted, no sound.

| File | What |
|---|---|
| `course_m_old_new.mp4` | `loco_probe --probe=walk --body=m`: stand, walk, stop, quarter turn, walk, about face, bends. `--oldmotion` left, `--rigpass` right. |
| `course_m_start_old_above_new.jpg`, `_turn_`, `_stop_` | strips at 10 a second from it |
| `idle_m_new.mp4`, `idle_m_new_still.jpg` | at ease, 1280x720, with the pass (at the idle's earlier 70% weight) |
| `winch_m_new.mp4`, `winch_m_new_sheet.jpg`, `winch_m_before_sheet.jpg` | `--screen=routewalk --from=3 --until=4 --body=m --rigpass` |

- **Start**: reads as a step off into the walk; no fault seen at this size.
- **Arms on the walk**: with hands placed where the source has them the arms swing wider of the body than before
  (the source's hands are 72 to 82 cm apart, ours were 58 to 67). With a sword and a shield in them this looks
  broader than the old carry. Whether it is better is a matter of taste; it is the clip.
- **Turn**: a real step round with the weight going over, but wide-legged (the library's fighting stance) where the
  old turn kept the feet close. Not clearly better.
- **Stop**: not judged. The course's camera cuts in close as the knight stops, in both films; the feet are out of frame.
- **Stand at ease**: at 70% the idle's stance read broad; it was brought back to 55% and not filmed again.
- **Not filmed at all**: the female knight with the pass, the Courtyard road beyond the winch yard, grips in
  close-up, the two-handed set, any story scene, sitting and kneeling.

### 10.7 Owned clips now played
With the pass: `ss_walk_f_start`, `ss_walk_f_end` (bought; baked by the audit, unplayed until now), `turn_l90`,
`turn_r90` (Explosive, MIT), `idle_talk` (UAL 1, CC0). Bought-pack clips reachable from game code: 71 of 688 motions
before the combat pass's additions; all sources: 96.

## 10. Rig pass (2026-11-30): two-clip blend, hands by position, fingers, joined starts, stops, turns and idles

**State: asked for with `--rigpass`, not on by default.** The numbers below are measured; the films that would
confirm it by eye could only partly be made (software Vulkan behind a shared render lock, the render worker not taking
jobs), and what was seen is mixed (10.6). `--oldmotion` plays everything as before the audit; `--oldrig` would keep the
audit's fixes and turn this pass off once it is the default. Three faults a clipping review found in the baseline
films are fixed in the default build (10.5): the scabbard, the sword's point on the ground, the reach at the winch.

### 10.1 What was built
- **Two-clip blend** (`SkinDriver.clip2`, `clip2_t`, `clip2_mix`, `clip2_for`): a second clip is sampled with the
  first and each bone's turn is the slerp of the two, both clips playing. It may take the whole body, the body
  without arms and head (`clip2_body`), or the legs and the hips' height only (`clip2_legs`); it may be played left
  for right (`clip2_mirror`) and with its own turn about the vertical taken out (`clip2_unyaw`). Cost: with no second
  clip nothing is added; with one, one more track read per bone (22 at most).
- **Hands by position** (`_place_hands`): the bake keeps each wrist's place from the hips in hip heights (two tracks
  a clip). After a whole-body clip has turned the arm, the arm is solved again so the wrist stands there; the elbow
  keeps the clip's side, the hand keeps the clip's turn, and the collar bone gives up to a third of its length where
  the place is past our (shorter) arm's reach. An arm the rig keeps on its own guard (a shield arm at 30% through a
  cut, a pinned blade) is not placed. `clip_hand` (what the combat code aims cuts with) predicts the same place.
  Story clips held by `CineActor` are left turned, not placed: their scenes were staged round those hands.
- **Fingers in the bake**: three joints a finger, each joint's turn from its own hand in the hand's rest grip frame,
  keyed 10 times a second. Found on baking them: **the packs hold most clips' hands shut on their own props and do
  not move them** (of 134 pack clips, the fingers move in about 20: the draws, the two-handed set's cuts where the
  second hand lets go, its deaths). A static pack fist says nothing about our hands, so only clips that move their
  fingers, and the free library's (unarmed, relaxed hands), are baked with fingers: 63 clips. A hand shut on a
  handle keeps the fitted fist (`curl` at 0.98 or more); a hand that holds nothing shows the clip's fingers.
- **Joined in step** (`FighterRig`, "rig pass" section at the end of the file):
  - *Walk start*: from a stand, `ss_walk_f_start` (bought) is played by the ground covered (`clip_ground_curve`,
    0.39 m), its legs and hip height over the walk loop at up to 70%, fading out over its second half; the loop is
    set to the stride the start leaves it in (`clip_match`).
  - *Walk stop*: when whoever moves the rig stops, the body has about half a pace to go; `ss_walk_f_end` (bought) is
    played over that distance, left for right when the stride is on the other foot, at up to 65%.
  - *Turn on the spot*: over 34 degrees, the free library's quarter turn (`turn_l90`, `turn_r90`) over the idle at
    75%, its own turn taken out and used as the pace of the body's turn, at 0.6 of its own speed; an about face is
    the quarter turn made twice (the library's half turn slid a planted foot 19 cm on the woman's body). Feet are
    locked to the ground by the walk's own foot pass while it plays.
  - *Stand at ease*: the relaxed idle at 55% (was 45%) and 65% of its own motion (was 12%), a breath every 4.2 s;
    every 6 to 13 s a second idle (`idle_talk`, body only, at 0.55 of its pace) is taken 25 to 45% of the way and
    given back, in place of the coded hip shift.
  - *Guard*: the packs' stance at 38% of its motion (was 12%), 3.3 s a loop.
  - One body clip to another now gives way over a third of a second with both playing, instead of the weight
    dropping to nothing.
- `src/dev/rig_probe.tscn` (headless): the ground each join clip covers, where it hands over to the loop, the turn
  clips' turns, the idles' own motion, a clip's fingers on our hand.

**No relaxed armed walk is owned.** The bought walks, starts and stops are a guarded advance from a bladed stance
(feet 56 cm apart fore and aft, 37 across; the road walk is 21 across). So the loop stays the free library's walk,
and the bought start and stop give their legs and hip rise only, under the walk's own trunk and arms. The only owned
turns are an unarmoured fighter's (a quarter turn in half a second, from a stance 59 degrees round); they are slowed
and tempered, not right for plate.

### 10.2 Hands: source against our knight (`anim_audit --measure`; mean (worst), cm from the hips)

| Clip | Body | Sword hand before -> with the pass | Other hand before -> with the pass |
|---|---|---|---|
| `ss_idle` | m | 8.7 (9.6) -> 3.7 (6.2) | 7.6 (9.8) -> 6.5 (8.5) |
| `ss_idle` | f | 8.5 (9.0) -> 5.3 (7.8) | 7.2 (8.8) -> 7.4 (8.9) |
| `walk` (UAL) | m | 15.7 (20.8) -> 1.2 (2.2) | 18.1 (21.7) -> 5.8 (7.0) |
| `walk` (UAL) | f | 18.6 (23.3) -> 1.3 (2.5) | 25.3 (32.2) -> 6.0 (7.7) |
| `ss_walk_f` | m | 7.3 (8.5) -> 2.8 (4.4) | 12.4 (27.3) -> 8.3 (18.6) |
| `ss_block_idle` | m | 10.1 (10.7) -> 3.2 (3.4) | 22.5 -> 21.2 (the board is stood off the body) |
| `ss_cut_r_high` | m | 9.5 (26.2) -> 6.9 (25.4) | 7.6 (15.9) -> 6.7 (15.8) |
| `th_idle` (greatsword) | m | 5 -> 0.3 (0.7) | 22 -> 15.8 (on our shorter handle) |
| `th_cut_l` (greatsword) | m | 10.1 (26.3) -> 8.5 (22.9) | 33.4 (82.7) -> 34.9 (84.3) |

Feet are unchanged (3.5 to 7 cm). What is left on the shield hand is the gear layer (board off the body and legs).
What is left in a cut is reach (a fully extended arm that is 8% shorter than the source's) and one frame of timing in
the measure at 30 fps. **The greatsword's second hand is not fixed**: the source lets go of the handle at the end of
a wide cut (hands 1.16 m apart) and our knight keeps both hands on it. The clip now says where the free hand should
be; letting the knight release as the foes do (`_release_l`) was not done.

`pose_review` on the knight's cuts with the pass on: unchanged within noise except the block's shield elbow (73 ->
49 degrees, the clip's own fold), and three thigh vertices within 3.5 cm of the blade at the very end of `cut_D`.

### 10.3 Road walk (`loco_probe --probe=walk`, the same course; before -> with the pass)

| | m | f |
|---|---|---|
| Planted-foot slide: worst of about 50 plants | 0.4 cm -> 1.0 cm | 1.0 cm -> 0.7 cm |
| Plants sliding over 3 cm | 0 -> 0 | 0 -> 0 |
| Walking in place (stride on, hips under 0.2 m/s) | 0.39 s -> 0.10 s | 0.10 s -> 0.10 s |
| Hips' height, worst jump in one frame | 7.7 cm -> 1.6 cm | 2.2 cm -> 1.6 cm |
| Hips' turn, worst in one frame | 3.6 deg -> 7.6 deg | 3.6 deg -> 7.6 deg |

The male body's 7.7 cm hip pop on coming to a stand is gone. The turn is faster in its fastest frame than the old
eased turn: it is the clip's own snap.

### 10.4 Idle (`loco_probe --probe=idle | guard`, 20 s, male; female within 0.1 cm)

| | Before | With the pass |
|---|---|---|
| At ease: chest, rise and fall in the breathing band | 0.27 cm | 0.31 cm |
| At ease: head, fore and aft | 0.5 cm | 2.6 cm |
| At ease: hips, side to side (the coded shift) | 2.2 cm | 0 (the second idle instead) |
| Guard: hips' rise and fall | 1.5 cm | 3.0 cm (source 5.6 cm) |
| Guard: chest in the breathing band | 0.51 cm | 1.13 cm |

### 10.5 Fixed in the default build (clipping review of the baseline films)
- **Scabbard**: it hung all but straight down, and a blade's length from the hip is the floor: a pole standing on the
  ground. It is slung at a slant now, and flattened further when the hips come down, so the chape stays 30 cm above
  the floor (`_holster`). It is still a blade's length (1.05 to 1.15 m on a 1 m hip) and trails behind the leg; a
  thinner, shaped scabbard is a modelling job. Not looked at on the foes or the seated Monarch.
- **Sword point on the ground** in the low carry: out of a fight the knight's point is kept 13 cm above the floor
  (`_off_floor`). Not filmed in the story scenes it was reported in.
- **Winch**: the knight stopped beside the wheel, where the handle's 82 cm circle is out of an arm's reach for most
  of a turn. They now step in front of the handle, square to the wheel, after sheathing, and the back and knees
  give by the handle's height. `marketing/anim_pass/rig/winch_m_before_sheet.jpg`, `winch_m_new_sheet.jpg`: the hand
  is on the handle over the top and forward; at the bottom of the turn it is still short. One hand only: the other
  carries the strapped shield. The sheathing is the pack's 0.8 s clip and is there, but the camera is still arriving.

### 10.6 Looked at (`marketing/anim_pass/rig/`), and what is not solid
No independent reviewer could be spawned from this session. Software Vulkan, 640x360 unless noted, no sound.

| File | What |
|---|---|
| `course_m_old_new.mp4` | `loco_probe --probe=walk --body=m`: stand, walk, stop, quarter turn, walk, about face, bends. `--oldmotion` left, `--rigpass` right. |
| `course_m_start_old_above_new.jpg`, `_turn_`, `_stop_` | strips at 10 a second from it |
| `idle_m_new.mp4`, `idle_m_new_still.jpg` | at ease, 1280x720, with the pass (at the idle's earlier 70% weight) |
| `winch_m_new.mp4`, `winch_m_new_sheet.jpg`, `winch_m_before_sheet.jpg` | `--screen=routewalk --from=3 --until=4 --body=m --rigpass` |

- **Start**: reads as a step off into the walk; no fault seen at this size.
- **Arms on the walk**: with hands placed where the source has them the arms swing wider of the body than before
  (the source's hands are 72 to 82 cm apart, ours were 58 to 67). With a sword and a shield in them this looks
  broader than the old carry. Whether it is better is a matter of taste; it is the clip.
- **Turn**: a real step round with the weight going over, but wide-legged (the library's fighting stance) where the
  old turn kept the feet close. Not clearly better.
- **Stop**: not judged. The course's camera cuts in close as the knight stops, in both films; the feet are out of frame.
- **Stand at ease**: at 70% the idle's stance read broad; it was brought back to 55% and not filmed again.
- **Not filmed at all**: the female knight with the pass, the Courtyard road beyond the winch yard, grips in
  close-up, the two-handed set, any story scene, sitting and kneeling.

### 10.7 Owned clips now played
With the pass: `ss_walk_f_start`, `ss_walk_f_end` (bought; baked by the audit, unplayed until now), `turn_l90`,
`turn_r90` (Explosive, MIT), `idle_talk` (UAL 1, CC0). Bought-pack clips reachable from game code: 71 of 688 motions
before the combat pass's additions; all sources: 96.
