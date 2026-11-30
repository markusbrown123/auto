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
