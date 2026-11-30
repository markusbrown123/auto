# Hollow Reign: game development roadmap

Version 1, 2026-11-30, written at commit `05c62f8` on `claude/hollow-reign-game-dev-srhrwr`. It is the master plan
from Phone Test 03 to Phone Test 04 and on to the campaign. It sits above `DEVELOPMENT_BACKLOG.md`, which keeps the
item-level status. Chapter I scene work is detailed in `CHAPTER1_IMPLEMENTATION_PLAN.md` v2. Canon is in
`OWNER_DECISIONS_2026-11-30.md`.

How to read the evidence in this document:
- **Tests.** `tools/test.sh` passed every suite on 2026-11-30 between 22:36 and 22:49:
  - rules (`tests/tests.gd`): 4,024 checks;
  - `equipment`: 3,829 checks;
  - `generations`: 584 checks;
  - `secrets`: 1,450 checks;
  - `cine`: 83 checks;
  - `armory`, `shop_forge`, `integration` (which also runs `tests/fix_pass.gd`), `campaign`, `touch` and cine playback:
    PASS.

  So "PASS" below means a suite passed today. It proves rules and wiring, not look, sound or feel.
- **Device.** The only device evidence is one 15-second Instruments sample on the owner's iPhone 17 Pro Max
  (`DEVICE_PERF.md`, 2026-11-29). It recorded:
  - 59.7 fps on average;
  - a memory footprint of 783 to 802 MiB;
  - a Nominal thermal state;
  - an unknown scene.

  In the same session:
  - one memory-pressure event named Hollow Reign as the largest process (about 815 MiB), and it was not killed;
  - the 10-minute trace saved no data;
  - the Godot remote debugger never connected.

  Everything else says **no device evidence**.
- **Owner review.** Section verdicts on the Phone Test 03 review were 0 approved, 9 minor and 8 major
  (`PT03_FEEDBACK.md`).
- **Estimates.** Every effort figure here is an **estimate**, in agent-days. One agent-day is one agent working one
  day in this repository, including its own checks and low-resolution review clips. It is calibrated against this
  project's history: the continuous Courtyard route took about one day for its first pass (Stage 3A, 2026-11-28), and
  final-quality passes have needed three to five review loops. Read every range as plus or minus a third.

## Bottom line

1. **The game is broad, not deep.** It is playable from the title to an ending in all three generations:
   - 8 roads;
   - 52 foe definitions plus 7 generation variants;
   - 96 items;
   - 16 combos;
   - saves that survive migration.

   Rules are well tested. What the owner sees, though, is generated art, hand-coded scenes and a few templated enemy
   behaviours.
2. **66 systems audited:** 4 fully implemented and verified, 33 implemented but unpolished, 20 partially
   implemented, 6 prototype or placeholder, and 3 not yet implemented (section 3.1).
3. **The five gaps that matter most:**
   1. **No device performance evidence.** Phone Test 04 is accepted on a device measurement that cannot yet be made
      (the debugger does not connect and the long trace saved nothing).
   2. **Enemies are not distinct.**
      - The 40 lesser foes come from 9 templates in `tools/gen_bosses.py`.
      - They are recoloured: the Banneret, Husk and Drowned Squire share one move list.
      - Difficulty rises through health, from 440 to 4,196 for lesser foes and from 1,960 to 17,500 for guardians.

      This is the opposite of the owner's direction.
   3. **The world is hand-coded.** About 9,700 lines of coordinates in six `src/world/` files, with art that the
      graphics audit calls "flat planes with a drawn stone pattern". The World Builder has started (22 fort pieces,
      uncommitted, no loader).
   4. **Revised Chapter I is not started in code.**
      - There is no `story_v2` switch.
      - "Rook" and the four starter blades are not in the data.
      - None of the 126 takes is recorded.
      - Orren at 40 and the Monarch of concept 02 do not exist.
      - There is no facial animation.
   5. **The heart of the RPG direction is missing.**
      - There are no weapon cores.
      - There are no earned technological abilities: the surge and the relic are generic meters.
      - There are two currencies (gold and shards) plus six materials.
      - The equipment slots do not match the owner's eight categories.
4. **Effort to Phone Test 04: 139 to 192 agent-days (estimate).** That is about 5 to 7 calendar weeks with nine
   agents (two on the World Builder), if each owner touchpoint is answered within two days and renders keep pace. It
   needs **11 owner touchpoints** (section 10).
5. **Two decisions only the owner can make sit on the critical path:**
   - the consolidated purchase (character pipeline; optional fortress kit);
   - listening to the voice picks.

   A third is a major technical risk: the Unreal prototype comparison (`CLAUDE.md`, engine direction). It must not
   run so late that Phone Test 04 polish is thrown away (risk R3).

---

## 1. Critical path to Phone Test 04 (ordered)

Steps marked ● are on the critical path: the environment chain. Steps marked ◐ are the near-critical character chain:
it becomes critical if the purchase decision slips. The other steps run alongside.

| # | Step | WS | Needs | Exit check | Est. agent-days | Owner |
|---|---|---|---|---|---|---|
| 1 ● | Close Phone Test 03 (details below the table) | 8, 1 | PT03 final verification | trace file with data; decisions recorded in `DEVICE_PERF.md` | 1–2 | **T1** Mac + iPhone session |
| 2 ● | Device measurement harness and budget sheet (details below the table) | 8 | 1 | budgets written into `PERFORMANCE_REPORT.md` and used by WS3 and WS4 | 1.5–2 | – |
| 3 ◐ | One consolidated purchase recommendation (details below the table) | coordinator | research done | owner's yes or no | 0.5 | **T2** |
| 4 | Chapter I content data and the `story_v2` switch (details below the table) | 5, 2 | – | check and test pass; a PT03 save loads and plays the old flow | 3–4 | – |
| 5 ● | World Builder v1: kit library, placement format with generation states, Godot loader (LOD, collision, streamed sections), validation (floating, sunk or through-wall pieces; budgets) | 3 | 2 | one Courtyard section built only from data; QC 0 high / 0 medium; within budget | 8–11 | **T6** footage of the first section |
| 6 ◐ | Character pipeline gate: one test head in Godot (blend shapes, LOD, materials) | 4 | 3 | stills, plus expressions playing in Godot | 1.5–2 | **T5** |
| 7 ● | The fortress (A8) and every Chapter I set from World Builder data (details below the table) | 3 | 5 | every Chapter I location loads from data; budgets hold | 18–25 | – |
| 8 ◐ | Orren at 40 and the Monarch (concept 02); the female body (A3) and refit; the Sentinel rebuild (A4); faces on the rig | 4, 7 | 6 | models in their scenes, animation-compatible, under budget | 12–18 | – |
| 9 | Listen to the voices, then record all 126 takes, one voice at a time | 7 | 4 and **T3** | no Chapter I line plays as subtitles only (the letter is unvoiced by design) | 1.5–2 | **T3**, **T9** |
| 10 | Chapter I scenes built on fallbacks, then swapped to final sets, models and takes; the sequence format | 5 | 4; swaps from 7, 8, 9 | each scene filmed for both bodies | 20–26 | **T7** Orren reunion; door, pod and cradle |
| 11 | Combat depth for the Chapter I roster: behind a switch, then made the default | 1 (+2 cores, +7 clips) | 1 | data check finds no shared move lists; bot thresholds met; the owner plays it on the device | 15–22 | **T4**, **T8** |
| 12 ● | Integration, then full Chapter I films for both bodies | 5, 8 | 7–11 | 0 stuck steps, 0 missed taps, 0 script errors | 3–4 | **T10** |
| 13 ● | Optimisation on final content, then device runs | 8 | 12 | the performance criteria of section 9.2 | 5–8 | – |
| 14 ● | Phone Test 04 sign-off | all | 13 | all of section 9.2 | – | **T11** |

Details for the longer steps:
- **Step 1 (close Phone Test 03).**
  - The owner plays the tagged build.
  - We export with the remote-debug address baked in by the editor (passing it at launch never reached Godot).
  - We record a 10-minute attached `xctrace` (Activity Monitor, Thermal State and Display, without the GPU
    instrument).
  - We decide whether revised timing becomes the default, whether reflection probes go on, and whether Balanced is
    the default preset (owner decision A7).
- **Step 2 (harness and budget sheet).**
  - An in-game logger records frame-time percentiles, memory and the scene id to `user://`.
  - Thermal state comes from `xctrace`.
  - From the baseline of step 1 we set budgets per scene type: frame time, memory, video memory, triangles and draw
    calls.
- **Step 3 (purchase recommendation).**
  - Reallusion CC5 with Headshot 3: $498 at list (`PRODUCTION_LIBRARY_RESEARCH.md`).
  - Optional: the RogiForge fortress kit at $99.99.
  - Optional: a Generation I music cue, about 21 credits.
  - Where licensed sources will be stored: the repository is public.
- **Step 4 (content data and the switch).**
  - Stream A1: 70 new and 9 changed lines; Rook, Archive and Voice.
  - Stream A2: Hearthsteel, Tidewater, Forge-Black, Long Watch, the Warden's Blade and the father's shield.
  - Split `tools/gen_regions.py` in two.
- **Step 7 (the fortress and the sets).**
  - The Courtyard in its Generation I and Generation II states.
  - The buried door.
  - The waystation.
  - The Lamphouse.
  - The living court of Generation I.
  - The chamber with the pod.

**Why this order.**
- Budgets come before content (2 before 5, 7 and 8). The one sample already shows the game as the largest process in
  a memory-pressure event, and Phone Test 04 adds heads and a fortress.
- The World Builder comes before sets (5 before 7). Building the fortress again in hand-written coordinates would
  repeat the 9,700-line problem.
- Scenes start on fallbacks at step 4 and never wait on assets. They only wait on the final swap.

**Alongside, off the path:**
- WS6: the "Who Returns" screen, the objective HUD, the Armory and Orren screens, accessibility.
- WS2: weapon cores, the economy, category alignment.
- WS7: locomotion, interactions and story clips.
- WS8: goldens and the slice bot.

---

## 2. How each system is classified

| Class | Meaning in this audit |
|---|---|
| **1 Fully implemented and verified** | Meets the owner's target for its scope. Automated tests pass. Footage shows it with no open defect in `BUG_REGISTER.md` or `PT03_FEEDBACK.md`. Where feel matters (touch, timing, frame rate, haptics), class 1 also needs device evidence. |
| **2 Implemented but unpolished** | The system works end to end and is tested, but it has open review defects, or the owner has not yet heard or seen it at final quality. |
| **3 Partially implemented** | Part of the owner's target exists. Named parts are missing or hard-coded. |
| **4 Prototype or placeholder** | A stand-in proves the idea; the real system is still to be built. |
| **5 Not yet implemented** | No code or data yet. |

"Code" names `file:function` or the constant that holds the rule. Footage paths are under `marketing/`. "Owner
played" means a build was on the owner's iPhone on 2026-11-29; nothing was measured except the sample described
above.

---

## 3. System implementation audit

### 3.1 Counts

| Class | Count | Systems |
|---|---|---|
| 1 | 4 | character progression, save system, checkpoints, automated tests |
| 2 | 33 | (see the tables) |
| 3 | 20 | (see the tables) |
| 4 | 6 | special abilities, enemy roster distinctness, creature animation, regions after the Courtyard, world construction pipeline, device performance verification |
| 5 | 3 | weapon cores, facial animation and lip sync, revised Chapter I content (`story_v2`) |

### 3.2 Combat

| System | Class | Code | Tests (PASS today) | Footage | Device | Gap to the owner's target |
|---|---|---|---|---|---|---|
| Directional swipes | 2 | `swipe_input.gd:_gui_input`; `duel_sim.gd:input_swipe`, `_resolve_player_hit`, `QUEUE_MAX` | touch suite (8 directions, slow drags and jitter rejected); `tests.gd:t_attack`, `t_free_combat` | `demos/05_eight_cuts.mp4`, `combat_freedom_pass/01_flurry_eight_cuts.jpg` | owner played; no input-latency measurement | the quick flurry does not read as sword work (feedback W6); a combo's first cut cannot look different |
| Block, shield durability | 2 | `duel_sim.gd:input_block`, `PERFECT_BLOCK` 0.22, `BLOCK_SHIELD_COST`, `p_shield` charges, `_shield_reset`; `equipment.json` `shield_rules` | `tests.gd:t_block`, `t_block_rules`; `equipment.gd:t_shields` | `demos/08a_blocks.mp4`, `08b_timed_blocks.mp4`, `shop_forge_pass/hud_shield_spent.png` | no device evidence | shields differ only in defence, block share and resistance, with no parry traits; durability is a set of charges that refill after a break |
| Parry, openings | 2 | `PARRY_WINDOW` 0.30, `PARRY_PERFECT` 0.12, `COUNTER_MULT`, `RIPOSTE_TIME`; blade lock `_begin_struggle` | `tests.gd:t_parry`, `t_struggle`; `cine.gd:t_parry` | `demos/07_parries.mp4`, `combat_freedom_pass/04_parry_counter_free_cuts.jpg` | owner played | the parry does not read clearly (W6); one shield parry and one two-handed parry clip; dual blades have none |
| Dodge left and right, roll | 2 | `duel_sim.gd:input_dodge` (i-frames 0.03 to 0.42 s, roll on a second tap); `FighterRig` `DODGE_CLIP`, `ROLL_CLIP` (distinct `_dodge_l` and `_dodge_r` clips per set) | `tests.gd:t_dodge`; `cine.gd:t_dodge` | `demos/09a_sidesteps.mp4`, `09b_rolls.mp4` | no device evidence | dodged blows pass through empty air (`PT03_STATUS.md`); no forward dodge in the packs |
| Stamina | 2 | `_spend`, `STAMINA_DELAY`, `TIRED_MULT`, `DRAIN_STAMINA`, `BARE_GUARD_COST` | `tests.gd:t_drain`, `t_block_rules` | `lesson_pass/step7_stamina_bar_and_stroke.png`; `combat_freedom_pass/balance_after.txt` | no device evidence | feel not judged on the device |
| Combos | 2 | `data/combos.json` (16: 10 general, 6 by class); `_continues_combo`, `_completed_combo`; `Game.use_combo` | `tests.gd:t_meters_combos`; bug 22 regression | `demos/06_combos.mp4`, `demos/au_combos_ss.mp4` | no device evidence | found by performing them or through mastery; finishers share a few clips (`ANIMATION_LIBRARY.md`, gaps) |
| Weapon classes | 3 | `items.json` classes (swing and stamina: sword 0.26 s and 11, greatsword 0.46 and 21, axe 0.38 and 16, dual 0.18 and 8); `stats.gd` swing time and cost; clip sets `ss_`, `th_`, `dw_` | `equipment.gd:t_stats_reach_the_duel`, `t_items_reach_the_duel`, `t_basic_swords` | `demos/armory_swords.mp4`, `weapons_in_game.png` | no device evidence | **reach is not a rule**: `FighterRig.reach` only spaces the bodies (`duel.gd:_footwork`); the four starter blades of decision 27 are not in the data (`basic_swords` is still the Wayfarer set) |
| Vulnerability windows | 2 | seam `rift_dir` and `_next_rift`; `opening_from`, `_end_opening`; poise `_wear_poise`, `_poise_break`; `SHORT_RECOVER` | `tests.gd:t_seams`, `t_poise`, `t_punish` | `combat_freedom_pass/06_guard_break.jpg`, `enemy_defence_pass/after_ashen_sentinel.mp4` | no device evidence | tells are drawn as plain boxes (backlog K5) |
| Special abilities | 4 | `input_surge` (a full meter staggers for 2.6 s); `input_relic` (heals 35%); `src/fx/recall.gd` | `tests.gd` surge and relic block in `t_meters_combos` | none specific | no device evidence | not earned, not tied to a weapon, not technological; no weapon cores |
| Revised timing (attacks led by their clips) | 2 | `FighterRig._au_lead`, `_au_time_led`, `led`; `Game.apply_settings` `revised_timing` (off by default; Settings > In testing) | `tests.gd:t_clip_led_timing` | `anim_pass/combat/duel_soldier_f_old_new.mp4`, `exchange_colossus_m_old_new.mp4` | **no device evidence**; the owner holds it until tested (A7) | the default decision waits on the device test |
| Difficulty model | 3 | `gen_bosses.py` `LATE` multipliers and health per road; `DuelSim.assist` | `tests.gd:t_bots` (a skilled bot beats every foe; spam loses) | `combat_freedom_pass/balance_*.txt` | no device evidence | difficulty grows mostly through health (440 to 4,196 for lesser foes), not through skill |

### 3.3 Enemies and bosses

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Behaviour (AI) | 3 | `duel_sim.gd:_tick_boss`, `_choose_combo`, `combo_weight`, `habits` (adapts to block, dodge and parry), `press`; `gen_bosses.py` `PRESS_BY_CLS`, `FOOT_BY_CLS`, `TRAITS` | `tests.gd:t_adaptive`, `t_punish`, `t_bots` | `enemy_defence_pass/after_hollow_soldier.mp4` | no device evidence | personality is a constant per class; no feints, spacing tactics or temperament; one foe at a time |
| Roster distinctness | 4 | 40 lesser foes from 9 templates (`soldier`, `duelist`, `brute`, `giant`, `twin`, `double`, `beast`, `drake`, `eater`); looks come from recoloured procedural rigs or one class model each (`assets/models/cls_*.glb`) | `t_data` checks that the data is valid, not that foes differ | `region_*_kit.png` | no device evidence | the Banneret, Husk and Drowned Squire share a move list; "the same knight with a different model and more health" |
| Boss phases | 2 | `phases[]` with `at`, `combos`, `speed`, `roar`; Sentinel: 3 phases with 9, 12 and 7 strings; Devourer `revive`; 12 guardians | `tests.gd:t_phases`; `cine.gd:t_phase`; `generations.gd:t_monarch` | `demos/14_full_sentinel_fight.mp4`, `death_swipe_pass/death_ashen_sentinel.mp4` | owner played (Sentinel) | phases add strings and speed but few new mechanics; later guardians not reviewed in recent footage |

### 3.4 Animation

Numbers from `ANIMATION_AUDIT.md`:
- 1,004 different motions are owned (688 of them in the three bought packs).
- 182 clips are baked (`assets/anim/humanoid.res`, 2.93 MB).
- **91 are played** (69 of them from the packs).
- 18 of the packs' 96 paired victim reactions are baked.
- 22 of the source skeleton's 66 bones are baked, with no fingers.
- 2 of the 96 walk and run start and stop files are baked.

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Clip library and retarget | 3 | `tools/bake_anims.gd`, `tools/anim_pack_clips.json`, `skin_driver.gd` (`_rest_forward`, `_square_feet`), tables in `fighter_rig.gd` (`AU_CUTS`, `AU_FOE`, `AU_NEAR`) | `tests.gd:t_clip_led_timing`; `integration.gd:_gear_on_rig` | `anim_audit/*.mp4` (source, retarget and state machine side by side) | no device evidence | 9% of owned motions are used; clips sit under procedural IK and lose part of their authorship |
| Locomotion | 3 | `WALK_CLIP`, `JOG_CLIP`, `EASE_CLIP`; `src/dev/loco_probe.gd` | (none specific) | `locomotion_pass/after_m_walk.mp4` | owner played | W1 open: the walk is slow and not purposeful, the feet slide and sink, characters clip through doorways |
| Interactions and story motion | 3 | `awakening.gd` (get-up, `pickup_low`), seated and kneeling entrances; fingers closed by code | `campaign.gd` (flow only) | `pt03/opening/09_reach_before_after.jpg`, `anim_audit/seq_walk_winch_before_after.mp4` | owner played | W7 open: hands and body on the winch, chest and shrine; fingers not animated (bug 57) |
| Facial animation, lip sync | 5 | none (`CHAPTER1_IMPLEMENTATION_PLAN.md` 4.1) | – | – | – | Orren and the Monarch are bare-faced in Chapter I |
| Creature animation | 4 | `dragon_skin.gd` bone driving (neck, claws, jaw, gait, tail, wings) | `integration.gd` duels against the dragons | `dragon_azhurion_in_game.png` | no device evidence | no authored creature clips; not needed in Chapter I |

### 3.5 RPG progression, economy, blacksmith

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Inventory | 2 | `game.gd:grant_item`, `sorted_items`, `toggle_favourite`, `items_for_slot`, `is_new` | `tests.gd:t_inventory_settings`; `equipment.gd:t_equip`, `t_discovery`; armory suite | `armory_v2/m_weapon.png` | no device evidence | follows the equipment categories (below) |
| Equipment | 2 | 11 slots (weapon, offhand, shield, helm, chest, shoulders, gauntlets, legs, boots, ring, relic); 96 items (`gen_equipment.py`); 8 families; 16 suits on modular parts (`armor_parts.gd`); cosmetics (finish, accent, "look as") | `equipment.gd:t_data`, `t_totals`, `t_weight_sets_requirements`, `t_cosmetics`, `t_stats_reach_the_duel` | `demos/armory_suits.mp4`, `pt03/gear/compare_armory_m_q1_before_after.png` | no device evidence | the slots do not match the owner's eight categories; whether weapons are recognisable (not recolours) has not been reviewed |
| Weapon cores | 5 | none. `m_core` "Guardian Core" is only an ore material | – | – | – | the owner's "technological upgrades" and the story's core inheritance |
| Relics | 3 | the `relic` slot (6 items); the relic meter (`input_relic`) | `equipment.gd:t_totals` | – | – | no socketing; the passives are plain stats |
| Weapon mastery | 2 | `game.gd:mastery_tier`, `mastery_unlocks`, `mastery_technique` (tier 1 history; tier 2 a technique and 3% cheaper swings; tier 3 an attribute point) | `equipment.gd:t_mastery` | Armory captures (`armory_v2/`) | no device evidence | the rewards are generic per class; no weapon-specific knowledge or abilities |
| Upgrades and forging | 2 | `game.gd:upgrade` (5 levels), `mod` (blade, grip, ore), `sharpen`; `forge_seq.gd` | `equipment.gd:t_mods`; shop_forge suite | `shop_forge_pass/forge_tracks_after_blade_grip_ore_sharpen.png`, `forge_sequence_strike.png` | no device evidence | the forge's four tracks do not fit one 16:9 screen (bug register, still open) |
| Economy and currencies | 3 | `gold` and `shards` (two currencies), 6 materials, `sell_rate` 0.35, buyback, `shard_price`; `rewards.gd` (pity drops, pouches) | `equipment.gd:t_shop`, `t_rewards`, `t_loop`; `tools/econ_sim.sh` (`EQUIPMENT_PROGRESSION.md`) | `shop_forge_pass/shop_materials.png` | no device evidence | the owner wants one main currency and few meaningful materials |
| Blacksmith (Orren) gameplay | 2 | `sanctuary.gd:forge_work`, `shop_screen.gd`, `forge_screen.gd`, `orren.gd`, `workshop.gd`: buy, sell, upgrade, mods, craft | shop_forge suite | `shop_forge_pass/`, `pt03/orren_check/` | owner played | no socketing; recipe discovery is thin; the story role (the reunion) is not built |
| Crafting recipes | 3 | `game.gd:craft`, `craft_block` (gated by a known region), `craft_stock` | `equipment.gd:t_shop` | – | – | patterns are not discovered in the world or taught by Orren |
| Character progression (XP, levels, 7 attributes) | 1 | `stats.gd`; `game.gd:grant_xp`, `spend_attr` | `tests.gd:t_progression`; econ simulation | sanctuary Character tab (`integration.gd`) | n/a | rules only; none against the target |
| Generational inheritance | 2 | `generations.gd:fall`, `inherit`, `loadout`, `echo_foe`. **Carries over:** the whole profile layer (gear and its records, gold, materials, mastery, combos, level, attributes, lore, secrets, opened ways). **Resets:** cleared regions. **Blade:** left where it fell, then taken up again | `generations.gd:t_falls_and_defeats`, `t_campaign`, `t_echo`; campaign suite | `generations_pass/heir_sword_16.0.png`, `lineage_04.0.png` | no device evidence | canon v3 is not modelled: the father's sword stays in the block, and blank cores receive inherited records (decisions 27, 33) |

### 3.6 Exploration and world construction

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| The continuous Courtyard | 2 | `court_route.gd` (`CourtRoute`), `court_dress.gd`, `route_life.gd`; `explore.gd:continuous`, `_route_cam`. 284 m, 7 stops, a fork, a winch shortcut, a hidden room | `tests.gd:t_court_route`, `t_corridor`; `fix_pass.gd:_slice_continuous`; `secrets.gd:t_road` | `demos/traversal_courtyard_walk.mp4`, `demos/slice_f_1_launch_to_sentinel_first_800s.mp4` | owner played | flat walls with a drawn stone pattern (`GRAPHICS_AUDIT.md`); the camera grazes doors and props; not yet the fortress of A8 |
| The other roads | 4 | `regions.json` (7 stops each: fight, treasure, lever, shrine, boss); `route_kit.gd` with generated kits | `integration.gd` "road: <region>" for all 8 | `region_cathedral_kit.png` and the others | no device evidence | stop to stop, not continuous; generated kits; not needed for Phone Test 04 |
| Route choices, branches, shortcuts | 2 | `game.gd:stage_options`, `pull_lever`, `shortcut_open`; optional roads (Roost, Deep) | `tests.gd:t_runs`; `secrets.gd:t_reachable` | `slice_pass/m_run1_before_fixes_03_road_stops_1_to_5.jpg` | owner played | few optional paths in the Courtyard; no scenic stretches without combat |
| Physical interactions (gates, winch, levers, doors, chests) | 3 | `explore.gd:_route_interact`, `_act`; the door haul in `awakening.gd` | `integration.gd` "a cache gives its contents once" | `anim_audit/seq_walk_winch_before_after.mp4` | owner played | written per object in code, not data; hand animation open (W7) |
| Secrets and hidden treasure | 2 | `secrets.gd`; `secrets.json` (13 secrets), `lore.json` (50 records plus 11 hidden), completion | secrets suite (1,450 checks) | `secrets_pass/candle_26.0.png`, `completion_03.0.png` | no device evidence | few secrets in Chapter I; family memories are text only |
| Areas that change between generations | 3 | `highland.gd` generation states; `Generations` world facts and cleared roads | `generations.gd:t_new_journey`, `t_bodies` | `generations_pass/years24_10.0.png` | no device evidence | the Courtyard does not age between generations (A8: one place, changed by age, ruin, plants and weather) |
| World construction pipeline | 4 | hand-written coordinates: `court_route.gd` 1,490 lines, `court_dress.gd` 2,317, `highland.gd` 1,986, `chamber.gd` 1,264, `arena.gd` 1,346, `future.gd` 1,251. Data covers only the stops and `dressing_courtyard.json`. **World Builder in progress (another agent, uncommitted):** `tools/worldkit/export_fort.py` exports 22 Poly Haven Modular Fort 01 pieces (CC0) to `assets/world/kit/meshes/fort_*.glb`, with sockets, LOD and collision data in `art/world_kit/fort_pieces.json`; `docs/WORLD_BUILDER.md` does not exist yet | none | none | – | no placement format, loader or validation yet; every new place is new code |

### 3.7 Quests, dialogue, cinematics

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Quests and objectives | 3 | `quests.json` (8 main, 5 side); `game.gd:quest_ready`, `claim_quest`; the OBJECTIVE card in `world_map.gd` | `tests.gd:t_lore_quests`; `secrets.gd:t_missions`, `t_existing_quests` | `secrets_pass/journal_03.5.png` | no device evidence | no objective in play (Chapter I needs "REACH THE KEEP"); conditions are flag counts, with no triggers |
| Dialogue | 2 | `data/dialogue.json` (302 lines, 158 scenes) written by `tools/gen_dialogue.py`; `story.gd:play` (subtitles, ducking, takes) | `tests.gd:t_story_options`, `t_story_beat`; integration voice check (305 lines) | `pt03/opening/03_witness_dialogue_twoshot_vs_cuts.jpg` | owner played | the canon names (Rook, Archive, "Voice") are not applied; no conversation graph |
| Companion (Rook, still called the Witness in code) | 2 | `companion.gd` (cooldowns, scenes per generation), `witness_drone.gd` | `tests.gd:t_companion`; `generations.gd:t_companion` | `demos/witness_follow.mp4`, `witness_pass/` | owner played | sometimes hidden behind the foe in fights |
| Cinematics | 3 | 27 scripts in `src/cine/` (`awakening.gd` 1,539 lines, `prologue.gd` 830), with shared `cine_cam`, `cine_actor`, `cine_player`; data only in `cine_courtyard.json` and `cine_sentinel.json` | cine suite (83), cine playback, campaign suite | `pt03/opening/awakening_m_part1.mp4`, `demos/opening_gen1.mp4` | owner played | one script per scene in code; 8 sections reviewed as major (`PT03_FEEDBACK.md` W1 to W3); black frames and cropping (`PT03_STATUS.md`) |
| Revised Chapter I (`story_v2`) | 5 | none in `src/` or `tests/` (checked by searching for `story_v2`, "Rook" and the four starter blade names) | – | – | – | the whole of `CHAPTER1_IMPLEMENTATION_PLAN.md` |

### 3.8 Audio

| System | Class | Code and assets | Tests and measurements | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Music | 2 | 12 cues in `assets/audio/music/`; the adaptive filter in `sfx.gd`; six Phone Test 03 cues looped at measured seams | `pt03/audio/music_build.txt`, `ambience_seams.txt` | Phone Test 03 films | owner listened in the review | not approved by ear; no Generation I cue (about 21 credits, not approved) |
| Sound effects | 3 | 191 files in `assets/audio/sfx/`; `sfx.gd` events | `tests.gd:t_sfx`; `pt03/audio/run1_sync.txt`, `impact_onsets.txt` | – | owner listened | stagger, finisher, death, bell, creature sounds and breaths are still synthesised; door mechanism, enemy entrances and a launch sting are missing (W5) |
| Voice | 3 | 350 files in `assets/audio/vo/`; `tools/vo_designed.py` | integration check of every recorded line; `pt03/audio/vo_lufs.tsv` | `voice_selection/` reels | owner listened (Phone Test 03 cast) | **Phone Test 04: 126 takes (5,234 characters) unrecorded; the picks not yet heard** (`VOICE_SELECTION.md`) |
| Mix (buses, limiter, ducking) | 2 | six buses, a master limiter, ducking in `story.gd:_duck` | `pt03/audio/run3b_prologue_mix_after_duckfix.txt` | – | owner listened | the Generation I narration clips (W5) |

### 3.9 Save system and checkpoints

| System | Class | Code | Tests | Footage | Device | Gap |
|---|---|---|---|---|---|---|
| Save system | 1 | `game.gd:save` (atomic write, backup), `_migrate` (version 5), `_pack`/`_unpack`, three slots (`slot_file`, `load_slot`) | `tests.gd:t_save`, `t_save_slots`; `equipment.gd:t_migration`, `t_persistence`; `generations.gd:t_migration`; `campaign.gd:migrated`, `saved_and_loaded` | `slice_pass/f_recording_take2_01_relaunch_sanctuary_to_sentinel_defeat.jpg` | saves survived reinstalling over the app on the iPhone and were copied off it (`DEVICE_PERF.md`) | Phone Test 04 adds fields (cores, `story_v2`, categories): each needs a migration test |
| Checkpoints | 1 | `game.gd:is_checkpoint`, `rewind_to_checkpoint`, `resume_road`; `road.checkpoint` | `generations.gd:t_checkpoints`; `fix_pass.gd:_slice_save` | `slice_pass/` (two deliberate deaths, then Retry) | owner played | new rooms need checkpoints |

### 3.10 Performance

| System | Class | Evidence | Gap |
|---|---|---|---|
| Device performance verification | 4 | `DEVICE_PERF.md`: the 15-second sample (described at the top); the 10-minute trace was empty; the debugger never connected; `--dev` arguments never reached the app | **no device evidence for any scene by name**; no thermal data over time; no on-device logger |
| Budgets and optimisation | 3 | `PERFORMANCE_REPORT.md` (software renderer only); road video memory 200 MB against a 150 MB budget (`PT03_REMAINING.md` section 2); 280k to 550k primitives and fewer than 270 draw calls (`GRAPHICS_AUDIT.md`); ASTC textures; gear LODs | budgets not checked on the device; no budgets per scene type; heads and the fortress will add to them |

### 3.11 UI

| Screen | Class | Code | Tests | Footage | Gap |
|---|---|---|---|---|---|
| Startup, title, main menu | 2 | `launch.gd`, `title_screen.gd`, `loading_screen.gd` | integration: "title screen builds", "first launch: three menu rows" | `slice_pass/menu_first_launch_2532x1170_after_fix.png`, `ui_pass/main_menu.png` | no signature sound on the launch card (W2) |
| Save selection | 2 | `save_slots.gd` | `tests.gd:t_save_slots` | `generations_pass/slots_gen3_03.0.png` | style pass only |
| Character customisation | 2 | `character_select.gd` (hosted by `awakening.gd`); heraldry; cosmetics | integration | `pt03/presentation/02_who_wakes_in_the_cradle.png` | Phone Test 04 moves it to a new "Who Returns" screen after the time jump (decision 26) |
| Equipment and inventory with live preview | 2 | `armory/armory_screen.gd`, `knight_stage.gd`, `item_carousel.gd`, `armory_inspect.gd`; `Game.preview_stats`, `compare` | armory suite; `equipment.gd:t_preview`, `t_compare` | `armory_v2/`, `pt03/gear/compare_armory_f_q0_before_after.png` | the eight categories, a core socket and relic sockets are missing |
| Blacksmith and shop | 2 | `forge_screen.gd`, `shop_screen.gd`, `forge_seq.gd` | shop_forge suite | `shop_forge_pass/shop_1560x720.png` | the forge column scrolls at 16:9 |
| Combat controls (HUD) | 2 | `duel_hud.gd`, `swipe_input.gd`; pads at 20% opacity with a slider | touch suite | `slice_pass/duel_hud_2796x1290_faked_notch.png`, `lesson_pass/` | owner played; haptics have no device evidence |
| Combo library | 2 | `sanctuary.gd:_tab_journal` (found and hinted combos); Orren's training ground (`DuelSim.training`) | integration "sanctuary tab Journal" | `demos/19_journal.mp4` | style pass only |
| Journal and objectives | 3 | `chronicle.gd` (Lineage, Records, Sequences, Guardians, Endings, Stories, Completion); the map's OBJECTIVE card | `secrets.gd:t_completion` | `secrets_pass/journal_03.5.png` | no current objective in play |
| Pause and settings | 2 | `overlays.gd:pause`, `settings_panel.gd`; three graphics presets | integration "pause: two requests, one panel" | – | "In testing" entries to retire after the device test |
| Regional progression (map) | 2 | `world_map.gd` | integration | `ui_pass/world_map.png`, `generations_pass/map_gen3_03.5.png` | Chapter I needs a single-region version |
| Death and checkpoint screens | 2 | `overlays.gd:death` | integration "death screen: Retry calls the retry" | `death_swipe_pass/death_1560_notch/` | the defeat sound and the background (W5) |
| Accessibility | 3 | `Game.settings`: `assist` (wider timing windows), `sub_size`, `sub_bg`, `reduce_motion`, `reduce_flash`, `pad_opacity`, `swipe_sens`, `haptic_strength`, `chatter` | `tests.gd:t_inventory_settings` | – | no left-handed layout, no colour-independent tells, no hold-or-toggle block, no VoiceOver on menus |

### 3.12 Infrastructure

| System | Class | Evidence | Gap |
|---|---|---|---|
| Automated tests | 1 | `tools/check.sh`; `tools/test.sh`: nine headless suites plus the touch and cine-playback suites, all PASS today | each new system needs its own suite (section 11) |
| Render and footage pipeline | 3 | `tools/shoot.sh`, `film.sh`, `record*.sh`; renders serialised through `flock`; the render queue `tools/hr_jobs.py` and `hr_worker.py` (being changed by another agent) | renders are the shared bottleneck for nine agents |
| iOS build | 2 | `export_presets.cfg`, `IOS_BUILD.md`; debug builds installed on the owner's iPhone | every build needs the owner's Mac; the debugger never connected; Xcode's handling of the dark and tinted icon variants is unchecked |
| Visual regression and QC | 3 | `tests/golden/` (5 images), `tools/visual_test.sh`, `src/dev/qc_check.gd`, `tools/qc_geometry.sh` | no goldens for Chapter I scenes; QC not part of the test gate |

---

## 4. Targets from the owner's direction, and our decisions

These embed the owner's direction. Touchstones are principles only: no character, plot, UI layout or name is
borrowed. Decisions in the last column are ordinary creative or technical decisions, ours to make under the standing
authority.

| Area | Target | Today | Decision and the change |
|---|---|---|---|
| Attacking | responsive directional swipes | class 2 | keep the input; make the flurry read as sword work (WS1 and WS7) |
| Dodging | left and right, with distinct animations | distinct clips; blows pass through air | blows track the knight and visibly miss; keep sidestep and roll |
| Blocking | shield durability, stamina | charges and stamina | show durability on the shield and the HUD; give each shield its own parry traits (window, perfect window, stamina) |
| Parrying | precise timing creates openings | class 2 | keep the windows; make the read stronger (clip, contact, sound) |
| Combos | discoverable directional combinations | 16 combos, found by doing | hints in records and from Orren; mastery teaches each blade's own technique |
| Weapon classes | different speed, reach and patterns | speed only | **reach becomes a rule** (a hit band per class); each class gets its own patterns; the four starter blades: Hearthsteel balanced, Tidewater light, Forge-Black heavy, Long Watch precision (reach) |
| Enemies | distinct personalities and styles | 9 templates | a **behaviour profile** per foe: temperament, spacing, feint and delay rates, how it reads the player, its signature moves, how it punishes |
| Bosses | new moves as the fight goes on | strings and speed per phase | at least two moves unique to each phase, and a change of behaviour per phase |
| Difficulty | skill, not health | health grows about 10 times | tune with tells, mix-ups and punish speed; Chapter I health no higher than in Phone Test 03 |
| Special abilities | earned technological weapon abilities | generic surge and relic | **weapon cores** carry abilities; Chapter I earns one through the house core |
| Equipment | swords, shields, helmets, chest armour, gauntlets, leg armour, relics, weapon cores | 11 slots | **eight categories**: shoulders fold into chest armour, boots into leg armour, rings into relics, the offhand blade into the weapon; a core socket in every sword. Visual parts stay (cosmetic sub-parts). Saves migrate |
| Recognisable weapons | not recolours | 20 weapons, partly procedural | a silhouette, guard and finish per weapon; reviewed as a lineup (WS4) |
| Mastery | use unlocks knowledge, combinations and abilities | generic tiers | per weapon: history, then its own technique, then a core ability slot |
| Inheritance | story deaths do not erase investment | everything carries | keep it; add core records (decision 27) and the father's sword left in the block (decision 33) |
| Orren and the economy | upgrading, reinforcing, socketing relics, selling, recipes; one currency; few materials; no monetisation | gold plus shards, six materials | **gold is the only currency** (shards retire into gold prices); **at most four materials plus guardian cores** (Rimesteel and Wyrm Scale merge into one late tier); socketing and recipe discovery added. No premium currency, timers or adverts, ever |
| Exploration | guided, with meaningful choices, optional paths, hidden equipment, optional bosses, quiet scenic stretches, physical mechanisms, family memories, places that change across generations; connected, not open | the Courtyard is close; the other roads are stops | the World Builder places routes, interactions and secrets as data, with a state per generation |
| Architecture | data-driven enemies, bosses, weapons, equipment, animation, quests, conversations, layouts, interactions, cinematics; internal tools; originals, game-ready assets, data and engine code kept apart; portable to Unreal | rules and items are data; worlds and scenes are code | section 13 lists what must become data. Folders: `art/` (originals, licensed sources git-ignored), `assets/` (game-ready), `data/` plus `tools/gen_*.py` (source data), `src/` (Godot code). The kit export already writes FBX with UCX collision for Unreal |
| UI | one consistent premium touch interface; character preview with visible equipment and live stat changes | class 2 across the screens | a consistency pass at phone aspect ratios; the eight categories in the Armory; an objective HUD |

---

## 5. Remaining tasks by workstream (Phone Test 04 scope; estimates)

### WS1 Core gameplay and combat: 15–22 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Revised timing: device A/B with the owner, then the default (or not) | T1, T4 | 0.5–1 |
| Reach as a rule; patterns per class; mechanical identity for the four starter blades | WS2 blade data | 3–4 |
| Shields: visible durability, parry traits per shield | WS2 data | 1.5–2 |
| Behaviour-profile schema in `gen_bosses.py`, applied to the Chapter I roster (Hollow Soldier, Banneret, Rampart Brute, Pike Sergeant, Gate Colossus, Royal Gatekeeper and Patrol) | WS7 attack sets | 4–6 |
| Difficulty for Chapter I by skill; health no higher than in Phone Test 03; bot thresholds | profiles | 1.5–2 |
| Ashen Sentinel version 2: two or more moves unique to each phase; the death staging (kneel, plant the blade, fist to chest, visor out) | WS7 clips, WS4 model | 2–3 |
| The house-core ability (first special ability) | WS2 cores | 2–3 |
| Defence readability: dodged blows track the knight; the flurry with WS7 | – | 1–1.5 |

### WS2 RPG progression and economy: 9–12 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Split `tools/gen_regions.py` into regions (to WS3) and generations (WS2) | – | 0.5 |
| Starter blades, the Warden's Blade, the father's shield (stream A2) with migration | – | 1 |
| Eight equipment categories; save migration; tests | – | 2–3 |
| Weapon cores version 1: a socket per sword, the house-core record and authorisation, inherited records, a core upgrade track | categories | 2.5–3.5 |
| Economy: gold only, at most 4 materials plus cores, `econ_sim` run again | cores | 1.5–2 |
| Orren's services: relic socketing, recipe discovery | economy | 1.5–2 |

### WS3 World Builder and environments: 32–44 agent-days (two agents)
| Task | Depends on | Est. |
|---|---|---|
| World Builder version 1 (step 5) and `docs/WORLD_BUILDER.md` | budgets (WS8) | 8–11 |
| The fortress (A8: B's walls and climb, A's orbital ring, C's citadel, the standing stones) in its Generation I and II states | v1 | 10–14 |
| Buried door and the high road's state 1.5–2; waystation and tunnel 3–4; Lamphouse 2.5–3; living court 1.5–2; chamber final pass and pod 1.5–2 | v1 | 10–13 |
| Interactions as data (doors, gates, winch, levers, chests, machinery) | v1 | 2–3 |
| Lighting and materials within the Mobile renderer: baked occlusion; probes per the device result; lightmaps where static | T1 | 2–3 |
| Route camera on the new geometry (`explore.gd`, `cam_follow.gd`) | sets | 1–1.5 |

### WS4 Characters and equipment: 17–24 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Test head in Godot (pipeline gate) | T2 | 1.5–2 |
| Orren at 40: head and body | T5 | 3–4 |
| The Monarch, concept 02: head; ivory and gold armour; the restoration seam mask | T5 | 4–5 |
| Taren's head under the visor (a variant) | T5 | 1–1.5 |
| Female body (A3) and refit of 10 suits, keeping animation compatibility | T5 | 4–6 |
| Ashen Sentinel rebuild (A4: concept 14 made bulkier) | Tripo wallet | 1.5–2 |
| Four distinct starter blades with a core socket; the Warden's Blade with the house core; the father's round shield | WS2 ids | 1.5–2 |
| Silhouette figures (child, youth, partner, the column in the memory) | – | 0.5–1 |

### WS5 Narrative and cinematics: 25–32 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Stream A1 dialogue (70 new and 9 changed lines; Rook, Archive, Voice); the `story_v2` switch and flow | – | 2–2.5 |
| Cinematic sequence format version 1 (data shot lists: cameras, actors, clips, lines, waits), used first by the waystation and the reunion | – | 3–4 |
| Generation I beats 4–5; Who Returns, the arrival and the door 2.5–3; chamber, pod, cradle and time-lapse 3–4; Courtyard story and the winch memory 2–2.5; waystation 2–2.5; Lamphouse reunion and close 3–4 | A1 | 17–21 |
| Chapter I objectives and quest data ("REACH THE KEEP", "THE BLACKWOOD · FIND THE HOLDING") | A1 | 0.5–1 |
| Integration, re-timing on the takes, both-body films, fix loops | all | 3–4 |

### WS6 UI and accessibility: 10–14 agent-days
| Task | Depends on | Est. |
|---|---|---|
| "Who Returns" screen (`heir_choice.gd`) | A1, A2 | 1.5–2 |
| Objective HUD; objectives tab in the journal | WS5 data | 1.5–2 |
| Armory: eight categories, core socket, relic sockets, live deltas | WS2 | 2–3 |
| Orren's screens: forge fits 16:9; recipes; socketing; one currency | WS2 | 1.5–2 |
| Accessibility: left-handed pads, colour-independent tells, hold or toggle block, a text-size floor | – | 2–2.5 |
| Consistency pass at 19.5:9 with the notch and Dynamic Island on every Phone Test 04 screen | – | 1.5–2.5 |

### WS7 Audio and animation integration: 18–25 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Locomotion (W1): a brisk walk; the packs' starts and stops; feet; doorways | – | 3–4 |
| Interactions (W7): winch, chest, shrine, door haul, pickup, hand on the plate, wiping the pod's frost | – | 3–4 |
| Story clips: helm off and on (visor raised, A2), lying down, wounded walk, slump, kneel-plant-fist, the letter | – | 2.5–3.5 |
| Remaining paired reactions for the Chapter I foes; finger grip poses | – | 2–3 |
| Faces: a blend-shape driver and offline lip sync (Rhubarb) for Orren and the Monarch; look-at | WS4 heads | 2–3 |
| Record the 126 takes, one voice at a time | T3 | 1.5–2 |
| Effects and mix: pack cuts (needs a command run on the owner's Mac), chime, door mechanism, enemy entrances, launch sting, Generation I clipping | owner's Mac | 2.5–3.5 |
| Music: the Generation I cue if approved; seams; a loudness check | T2 | 1–1.5 |

### WS8 Optimisation, QA and infrastructure: 13–19 agent-days
| Task | Depends on | Est. |
|---|---|---|
| Close Phone Test 03 (step 1) | T1 | 1–1.5 |
| On-device logger and budget sheet (step 2) | 1 | 1.5–2 |
| Render queue finished; render throughput measured (in progress with another agent) | – | 1–2 |
| Goldens for every Chapter I scene; `slice_bot.gd` on the version 3 flow for both bodies; QC geometry in the gate | WS5 flow | 3–4 |
| Optimisation on final content: video memory within budget, LODs, occlusion, streaming | WS3, WS4 | 4–6 |
| Phone Test 04 device runs, report and build tag | all | 2–3 |

---

## 6. System dependencies

| System | Depends on | Blocks |
|---|---|---|
| Device harness and budgets | the Phone Test 03 session on the owner's Mac | every budget; World Builder validation; acceptance |
| World Builder | budgets; the kit (Poly Haven, Megascans; RogiForge if approved) | the fortress, every Chapter I set, interactions as data, exploration growth, region production |
| Character pipeline | the purchase decision (T2) | faces, lip sync, the Orren reunion, the Monarch's scenes, the female body, Generation III Orren |
| Revised timing | the device test (T4) | behaviour profiles (their timing assumptions), the readability of attacks |
| Behaviour profiles | the attack sets per style (WS7), revised timing | the Chapter I roster, Sentinel version 2, the difficulty model, every campaign foe |
| Equipment categories | – | weapon cores, the Armory, the economy, migration |
| Weapon cores | categories, `generations.gd` | special abilities, Orren's socketing, the inheritance story, the core UI |
| `story_v2` content data | – | every Chapter I scene, the voice recording, objectives |
| Voice recording | final text (A1), the owner's listening (T3) | shot timing, the final mix, lip sync |
| Sequence format | dialogue data, rigs | the reuse of scenes in later chapters |
| Objectives | quest data, the HUD | the journal; onboarding |

---

## 7. Parallel development and file ownership

### 7.1 Ownership (one owner per file; others ask for changes in the backlog)

This replaces the file split in section 7 of `CHAPTER1_IMPLEMENTATION_PLAN.md`. That plan's streams map onto the
workstreams like this:

| Plan stream | Workstream(s) |
|---|---|
| A1 | WS5 |
| A2 | WS2 |
| B | WS5 (scenes), WS3 (sets) |
| C | WS5, with `heir_choice.gd` in WS6 |
| D | WS5 (`awakening.gd`), WS3 (`chamber.gd`) |
| E | WS3 (route), WS1 (the Sentinel), WS5 (story hooks) |
| F | WS3 (set), WS5 (cine) |
| G | WS6 (`sanctuary.gd`), WS3 (set), WS5 (reunion) |
| H | WS7 |
| I | WS8, and each workstream's own suite |

| WS | Owns (files) | Systems |
|---|---|---|
| **1 Combat** | `src/combat/*`; `src/cine/cine_fight.gd`, `cine_duel.gd`; `data/cine_sentinel.json`; `src/fx/*`; `src/core/encounters.gd`; `tools/gen_bosses.py` → `data/bosses.json`; `data/combos.json`; `tests/tests.gd`, `cine.gd`, `touch.gd`, `cine_playback.gd`; `src/dev/combat_demo.gd`, `prompt_demo.gd` | rules, enemy behaviour, boss phases, difficulty, combos, ability rules, the lesson |
| **2 RPG and economy** | `src/core/game.gd` (also the save format and `Game.settings`), `stats.gd`, `rewards.gd`, `db.gd`, `generations.gd`; `data/items.json`, `weapon_history.json`; `tools/gen_equipment.py` → `equipment.json`; `tools/gen_regions.py` → `generations.json` (and `regions.json` until the split); `tools/econ_sim.*`; `tests/equipment.gd`, `generations.gd` | inventory, equipment, cores, mastery, upgrades, economy, crafting, progression, inheritance, saves |
| **3 World Builder and environments** | `src/world/*`; `src/ui/explore.gd`; `src/cine/cam_follow.gd`; `data/dressing_courtyard.json`; `data/regions.json` (after the split); `assets/world/`, `assets/textures/`; `art/world_kit/`, `art/world_src/`, `art/floors/`; `tools/worldkit/`, `fetch_polyhaven.py`, `polyhaven_sources.json`, `floors.py`, `kit_props.py`, `future_kit.py`, `make_detail.py`, `bake_ao.py`; `src/dev/sights_view.gd`, `chamber_view.gd`, `gfx_dev.gd`; `docs/WORLD_BUILDER.md`, `TRAVERSAL_PLAN.md` | the World Builder, sets, routes, interactions, placement of secrets, lighting and materials |
| **4 Characters and equipment** | `src/chars/armor_parts.gd`, `gear_model.gd`, `prop_model.gd`, `dragon_rig.gd`, `dragon_skin.gd`, `witness_drone.gd`; `assets/models/`; `art/models/`, `art/concept/`, `art/gear_hilts_src/`; `tools/tripo.py`, `concepts*.py`, `gear_gen.py`, `hilts.py`, `armor_sets.py`, `armor_split.gd`, `helm_reshape.gd`, `fix_rigged_glb.py`, `glb_io.py`, `asset_manifest.py`; `src/dev/gear_bench.gd`, `parts_bench.gd`, `helm_lineup.gd`, `rig_probe.gd` | heads, bodies, armour parts, weapon and shield models, creatures |
| **5 Narrative and cinematics** | `src/main.gd` (the flow; others hand it a function); `src/cine/*` except the three files listed above; `src/core/story.gd`, `companion.gd`, `secrets.gd`; `tools/gen_dialogue.py` → `dialogue.json` and `docs/DIALOGUE_DATABASE.json`; `tools/gen_secrets.py` → `secrets.json` (and its blocks in quests and lore); `data/quests.json`, `lore.json`, `cine_courtyard.json`, `loading_tips.json`; `tests/secrets.gd`, `campaign.gd`; the story documents | flow, dialogue, quests and objectives data, cinematics and their format, lore and secret texts |
| **6 UI and accessibility** | `src/ui/*` except `explore.gd`; `src/ui/armory/*`; `assets/ui/`, `fonts/`, `icons/`; `data/credits.json`, `legal.json`; `tools/launch_mark.py`; `tests/armory.gd`, `shop_forge.gd` | every screen and HUD; accessibility (new settings keys are requested from WS2) |
| **7 Audio and animation** | `src/chars/fighter_rig.gd`, `skin_driver.gd`; `src/core/sfx.gd`; `assets/anim/`, `assets/audio/`; `art/anim*/`, `art/vo_*/`, `art/music*/`, `art/sfx_*/`; `tools/bake_anims.gd`, `anim_pack_clips.json`, `cut_clips.py`, `vo_designed*`, `voices.py`, `voice_*.py`, `music*.py`, `sfx_*.py`, `gen_audio*.py`; `src/dev/anim_audit.gd`, `pose_review.gd`, `loco_probe.gd` | clip library, retarget, locomotion, interactions and story clips, the face runtime, music, effects, voice, the mix |
| **8 Optimisation, QA, infrastructure** | `tools/check.sh`, `test.sh`, `shoot.sh`, `film.sh`, `record*.sh`, `render_clips.sh`, `visual_test.sh`, `qc_*`, `texture_*.gd`, `mac_*.sh`, `hr_jobs.py`, `hr_worker.py`; `project.godot`, `export_presets.cfg`; `tests/integration.gd`, `fix_pass.gd`, `golden/`, `fixtures/`; `src/dev/slice_bot.gd`, `qc_check.gd`, `cam_audit.gd`; `docs/DEVICE_PERF.md`, `PERFORMANCE_REPORT.md`, `IOS_BUILD.md` | the test gate, renders, device builds and measurement, budgets, optimisation |

Rules for files that several workstreams touch:
- `game.gd`, `main.gd` and `fighter_rig.gd` have one owner each; others send a short request.
- `BUG_REGISTER.md` and `DEVELOPMENT_BACKLOG.md` are append-only, one section per workstream.
- Renders go through the render queue, one at a time.
- Before parallel work begins on the files over 1,500 lines (`fighter_rig.gd` 4,080, `explore.gd` 2,607,
  `court_dress.gd` 2,317, `game.gd` 2,083), split them only where a task needs it.

### 7.2 Lanes by week (estimate)

| Week | WS1 | WS2 | WS3 (×2) | WS4 | WS5 | WS6 | WS7 | WS8 | Owner |
|---|---|---|---|---|---|---|---|---|---|
| 1 | profile schema; reach rule | split; A2; categories | WB v1 loader and format · greybox sets | starter blades; Sentinel | A1; `story_v2`; flow | Who Returns | locomotion | close PT03; harness | T1, T2, T3 |
| 2 | Chapter I roster | cores | first Courtyard section · waystation | test head | Gen I; chamber (fallbacks) | objective HUD | interactions; recording | goldens; bot | T5, T6 |
| 3 | Sentinel v2; core ability | economy; Orren | fortress Gen I · Lamphouse | Orren; Monarch | sequence format; door; Courtyard | Armory; forge | story clips; faces | render throughput | T4 |
| 4 | difficulty; defence read | socketing; tests | fortress Gen II · door; chamber | female body | waystation; reunion | accessibility | effects and mix | optimisation | T7, T8 |
| 5 | fixes | fixes | interactions as data; lighting | refit | integration; films | consistency | music | optimisation | T9, T10 |
| 6 | – | – | camera; fixes | – | fixes | fixes | fixes | device runs; report | T11 |

### 7.3 Recommended assignment for the next round of agents

| Agent | Workstream | First task |
|---|---|---|
| 1 | WS8 | Close Phone Test 03 and build the device harness. Needs the owner's Mac: prepare the steps and logger first. |
| 2 | WS5 | Stream A1 dialogue and the `story_v2` switch. Everyone reads its scene ids. |
| 3 | WS2 | Split `gen_regions.py`; stream A2 data; the eight categories with migration. |
| 4 | WS3a | World Builder v1: placement format, loader, validation, `docs/WORLD_BUILDER.md`. Continue the in-progress agent's kit, not a fresh start. |
| 5 | WS3b | Greybox the waystation, Lamphouse and buried door in the placement format as soon as it is frozen. |
| 6 | WS1 | Behaviour-profile schema and the Chapter I roster, behind a dev switch. |
| 7 | WS7 | Locomotion (W1), then the interaction clips. Audio waits for T3. |
| 8 | WS4 | Starter blades and the Sentinel now; the test head the moment T2 is answered. |
| 9 | WS6 | "Who Returns" screen; the forge at 16:9. |

---

## 8. Required assets for Phone Test 04

| Asset | Used in | Route | Cost | State |
|---|---|---|---|---|
| Fortress kit: walls, stairs, towers, walkways | the Courtyard in both generations | Poly Haven Modular Fort 01 (CC0), Megascans and ambientCG (free); RogiForge optional | $0; RogiForge $99.99 at list | 22 pieces exported, uncommitted (WS3) |
| Cliffs, the ring, citadel pieces, standing stones | the fortress (A8) | built from the free libraries as our own trim-sheet kit | $0 | not started |
| Waystation props: benches, couches with needles, cart on a rail, terminal, collars, a child's shoe, luggage, footprint decals | waystation | existing props, plus Tripo for the new ones | Tripo wallet ($58.30, $5 kept back) | props reused; new ones not started |
| Buried door, lock plate, recorder, family-mark decal | high road, Courtyard | Tripo or code-built | Tripo wallet | not started |
| Orren at 40, the Monarch (concept 02), Taren's head | Gen I hall, Lamphouse | CC5 with Headshot (recommended) or MetaHuman; body by Tripo | $498 at list (**owner**) | not started |
| Female body (A3) | every Elin scene | the same base, or Tripo as the fallback | in the above, or $1.35 | not started |
| Ashen Sentinel rebuild (A4) | Courtyard | Tripo from concept 14 | about $1.35 | not started |
| Four starter blades, the Warden's Blade, the father's shield | choice, chamber, combat | `gear_gen.py` with generated hilts | $0 to small | old models stand in |
| Civilian silhouettes | memory, time-jump shots | existing bodies in a plain material | $0 | not started |
| Animation: starts and stops, reactions | locomotion, combat | owned packs (unbaked) | $0 | owned |
| Animation: interaction clips, helm off and on, lying down | interactions, story | free libraries; authored keys; existing clips adapted | $0 | partly owned |
| 126 voice takes | all of Chapter I | the owner's ElevenLabs plan (about 10% of a month) | in the plan | waits on T3 |
| Effects: chime, door mechanism, enemy entrances, launch sting, pack cuts | Chapter I | owned packs (on the owner's Mac), synthesis | $0 | partly |
| Generation I music cue | Gen I throne and duel | Higgsfield music | about 21 credits (**owner**) | not approved |
| Text inserts: the letter, the records panel | Gen I | images made in house | $0 | not started |

---

## 9. Milestones and acceptance criteria

### 9.1 Phone Test 03: closing (the stable technical milestone)
- The owner plays the tagged build on the iPhone. The commit is recorded in `IPHONE_BUILD_3.md`.
- A 10-minute attached trace with data is saved, and its numbers are written into `DEVICE_PERF.md`.
- Three decisions are recorded: revised timing, reflection probes, and Balanced as the default (A7).
- `tools/check.sh` and `tools/test.sh` are clean on that commit.

### 9.2 Phone Test 04: the revised Chapter I vertical slice

All figures are measured on the owner's iPhone 17 Pro Max, on the Balanced preset, using the protocol in section 11.

| # | Area | Criterion (pass or fail) |
|---|---|---|
| P1 | Frame rate | A 10-minute continuous session (Courtyard road and the Sentinel) on Balanced holds 60 fps: mean at least 59 fps, p95 frame time 16.7 ms or less, at most 1% of frames over 25 ms, and no frame over 100 ms outside loading screens |
| P2 | Heat | The thermal state stays Nominal or Fair for the whole 10 minutes (xctrace Thermal State) |
| P3 | Memory | Peak footprint at most 900 MiB; no jetsam kill; Hollow Reign not the trigger of a memory-pressure event in a full Chapter I playthrough |
| P4 | Stability | Zero crashes in two full Chapter I playthroughs on the device (one per body) |
| P5 | Loading | Cold launch to the menu in 8 s or less; every scene change in 5 s or less (proposed targets, measured with the logger) |
| C1 | Scenes | Every Chapter I scene unit of the implementation plan (1.0 to 1.14, 15 units) is filmed for both bodies at normal speed and reviewed by the owner: no "major" verdict; each unit "approved" or "minor" |
| C2 | Voice | All 163 spoken lines play recorded takes in the approved voices; 0 lines are subtitle-only (the letter is unvoiced by design); dialogue loudness within ±1 LU of the target in `vo_lufs.tsv` |
| C3 | Systems | Every system Chapter I uses is at class 2 or better. That lifts these to class 2: weapon classes, special abilities, roster distinctness (for the Chapter I roster), animation library, locomotion, interactions, facial animation (or the recorded A2 fallback if T2 is declined), weapon cores, relics, economy, crafting, physical interactions, areas that change between generations, world construction pipeline, quests and objectives, cinematics, effects, voice, journal and objectives, accessibility, revised Chapter I content. Performance verification reaches class 1 |
| C4 | Combat | (a) No two Chapter I foe types share a move list (a data check in the test gate). (b) Chapter I foe health is at most the Phone Test 03 value. (c) The skilled bot wins every Chapter I fight; the spam bot loses every one. (d) The Sentinel's three phases each have at least two moves of their own. (e) The owner plays the build on the device (T8) |
| C5 | Progression | The four starter blades differ in speed, reach and pattern. The house core shows in the pommel and grants its ability. Orren upgrades, reinforces, sockets, sells and teaches one recipe. Gold is the only currency |
| C6 | World | The Courtyard, the buried door, the waystation and the Lamphouse load from World Builder data, with no new hand-written coordinates. QC geometry: 0 high / 0 medium |
| C7 | Quality gate | `tools/check.sh` shows 0 errors. `tools/test.sh` passes every suite, including new suites for cores, categories, objectives and `story_v2`. The slice bot completes Chapter I on both bodies with 0 stuck steps, 0 missed taps and 0 script errors |
| C8 | Saves | A Phone Test 03 save loads into Phone Test 04 (a migration test); Continue works from every Chapter I checkpoint |
| C9 | Text | The letter and the records panel are legible on the device for at least 2.5 s (checked by the owner on the phone) |

### 9.3 Campaign foundation (after Phone Test 04 is approved)
- The Blackwood and the Holding are produced as the second slice with **no change** to:
  - the combat rules (`duel_sim.gd`);
  - the rules in `src/core/`;
  - the World Builder loader;
  - the sequence player.

  Only data, assets and sequence files are added.
- The time this takes is recorded as the cost of one region.
- The full roster runs on behaviour profiles; the 9 templates are retired.

---

## 10. Effort summary (estimates)

| Workstream | Phone Test 04 (agent-days) | Campaign foundation (agent-days) |
|---|---|---|
| WS1 Combat | 15–22 | 12–18 (full-roster profiles, retire templates) |
| WS2 RPG and economy | 9–12 | 6–9 (mastery per weapon, a core ability set) |
| WS3 World Builder and environments | 32–44 | 10–15 (kit types: white citadel, facility, the Ring, vaults) |
| WS4 Characters and equipment | 17–24 | 10–14 (recognisable weapon lineup, Lyra, Rook's projection, Orren at 64) |
| WS5 Narrative and cinematics | 25–32 | 8–12 (old scenes converted to the sequence format; conversation graph) |
| WS6 UI and accessibility | 10–14 | 3–5 |
| WS7 Audio and animation | 18–25 | 8–12 (creature clips, remaining reactions) |
| WS8 Optimisation, QA, infrastructure | 13–19 | 3–5 (private asset store, CI gate) |
| **Total** | **139–192** | **60–90** |

Per region after the foundation: **25–40 agent-days** (estimate, to be replaced by the measured figure from 9.3).

**Owner touchpoints for Phone Test 04: 11.** Each is a review of footage, a build or a decision; none is a
questionnaire.

| # | Touchpoint | Needs |
|---|---|---|
| T1 | Phone Test 03 sign-off and the 10-minute trace session | Mac and iPhone |
| T2 | One consolidated purchase decision | – |
| T3 | Listening to the voice picks | – |
| T4 | Revised timing on the device | – |
| T5 | The test head | – |
| T6 | First fortress section, on film | – |
| T7 | Orren reunion; door, pod and cradle, on film | – |
| T8 | Combat build on the device | – |
| T9 | Recorded takes and the mix | – |
| T10 | Full Chapter I films | – |
| T11 | Phone Test 04 device session and sign-off | – |

Every device step also needs the owner's Mac.

---

## 11. Testing and verification requirements

| Level | Requirement | Tool | When |
|---|---|---|---|
| Commit | 0 script errors; the affected suite passes | `tools/check.sh`; the workstream's suite | every commit |
| Task done | Every suite passes. Each new rule has tests in its owner's suite. Each new profile field has a migration test with a fixture save from before the change | `tools/test.sh`; `tests/fixtures/` | before marking done |
| Look | Low-resolution clips (640×360) of the affected scene; numbered contact sheets; full-resolution stills for materials | `tools/shoot.sh`, `film.sh` (through the queue) | every visual change |
| Regression | A golden image for each Chapter I scene, updated only on purpose | `tools/visual_test.sh` | every merge |
| Geometry | 0 high / 0 medium (floating, sunk, through walls, chains) | `qc_check.gd`, `tools/qc_geometry.sh` | every set change |
| Combat | Per-foe bot balance (skilled, sloppy and spam bots); the move-list distinctness check; the health cap | `tools/dev/duel_balance`, a new data check in `tests.gd` | every roster change |
| Flow | Slice bot through Chapter I on both bodies: 0 stuck steps, 0 missed taps, 0 script errors; Continue from every checkpoint | `src/dev/slice_bot.gd` | weekly and at the milestone |
| Audio | Loudness and sync reports; the transcript of every take checked against the script | `vo_lufs.tsv`, `run*_sync.txt` | after each recording batch |
| Device | Build exported from the editor with the debugger address baked in. 10-minute `xctrace record --attach` (Activity Monitor, Thermal State, Display; no GPU instrument; at least 5 GB free on the Mac). The in-game logger runs as well. Balanced preset, the owner's iPhone 17 Pro Max. Report in `DEVICE_PERF.md` | Mac and iPhone | T1, T8, T11 |
| Owner | A footage package per milestone (rendered films, voice comparisons, before and after) | review artifact | T6, T7, T9, T10 |

Agents never claim device performance, how anything sounds, or that an asset was generated, without the evidence above
(`CLAUDE.md`).

---

## 12. Significant technical risks

| # | Risk | Evidence | Mitigation | Bring to the owner? |
|---|---|---|---|---|
| R1 | Memory on the device: heads, a fortress and new rooms push past what iOS tolerates | about 800 MiB in one sample; the largest process in a memory-pressure event | budgets from step 2; streaming by section; ASTC and LODs; measure at T8 before final art lands | only if the budget forces cuts in scope |
| R2 | No device profiling | the debugger never connected; the 10-minute trace was empty; every build needs the owner's Mac | step 1 protocol; on-device logger; a fixed weekly device session | schedule (Mac time) |
| R3 | The Unreal comparison moves Chapter I after Godot polish is done | `CLAUDE.md` engine direction; `UNREAL_MIGRATION.md` | keep the work in data, layout, timing and assets; the kit already exports FBX and UCX; run the Unreal prototype as a separate time-boxed track and decide before week 3 | **yes: major technical risk and schedule** |
| R4 | Licensed sources in a public repository | the Game Dev Hero sources, CC5 exports and RogiForge may not be redistributed (`ARCHITECTURE_ASSET_OPTIONS.md` section 7) | a private store before any purchase; `.gitignore` checked in the test gate | with T2 |
| R5 | The spending cap | the original $100 cap stands at about $86.35; the character pipeline costs $498 | one consolidated recommendation (T2); the A2 fallback (visor raised, face in shadow) is ready if declined | yes (T2) |
| R6 | Godot's Mobile renderer against "final quality": no TAA, SSAO, SSR or GI | `GRAPHICS_AUDIT.md` short answer, point 4 | authored detail, baked occlusion, probes and lightmaps; asset quality is the bigger lever (point 1) | no |
| R7 | Contention between parallel agents in very large files | `fighter_rig.gd` 4,080 lines; `explore.gd` 2,607; `court_dress.gd` 2,317; `game.gd` 2,083 | one owner per file (7.1); splits only where a task needs them | no |
| R8 | Renders as the bottleneck | renders are serialised; software rendering is slow; nine agents film | measure the queue's throughput; offload to the owner's RTX or Mac (`REMOTE_RENDER_SETUP.md`); low-resolution clips by default | if throughput caps progress |
| R9 | Faces with no facial system | no blend-shape or lip-sync runtime today | the test head gate (T5) before any full character; the A2 fallback framing | via T5 |
| R10 | The owner's ears as the bottleneck | nobody in the build environment can listen | batch listening at T3 and T9; record nothing before T3 | already scheduled |
| R11 | Save compatibility across `story_v2`, categories and cores | three changes to the profile at once | a migration test each; Phone Test 03 fixture saves | no |

---

## 13. What must exist before the rest of the campaign can be produced efficiently

In order of how much later work each one saves:

1. **The World Builder.** Kit pieces with sockets, LOD and collision; placement as data with a state per generation;
   interactions, secrets and encounters placed as data; validation and budgets; FBX export for Unreal. Without it,
   each region repeats about 1,500 to 2,500 lines of coordinates.
2. **Enemy behaviour profiles and attack sets by style.** One schema for temperament, spacing, feints, reads,
   signature moves and phase changes, with clip sets per style (including creatures), so that a new foe is data plus
   a model.
3. **The sequence and conversation formats.** Cameras, actors, clips, lines, waits and conditions as data, played by
   one player, so that a new scene is a file and not a new 800-line script.
4. **The character pipeline.** One human base for heads and bodies, an ageing route (Orren at 18, 40 and 64), armour
   refit, faces and lip sync, decided at T2 and T5.
5. **Equipment, cores and mastery as data.** The eight categories, a core socket and abilities, mastery per weapon,
   and recipes, so that new gear is a data entry plus a model.
6. **Quest and objective triggers.** Conditions on world facts and flags, shown in the HUD and the journal.
7. **The device harness and budgets per scene type.** Every region is built to a measured budget.
8. **A private store for licensed sources**, with the existing separation kept: `art/` originals, `assets/` game-ready,
   `data/` plus generators as the source data, `src/` engine code.

## Sources

`CLAUDE.md`, `OWNER_DECISIONS_2026-11-30.md`, `DEVELOPMENT_BACKLOG.md`, `DEVELOPMENT_STATUS.md` (root and `docs/`),
`PT03_STATUS.md`, `PT03_REMAINING.md`, `PT03_FEEDBACK.md`, `BUG_REGISTER.md`, `ANIMATION_AUDIT.md`,
`ANIMATION_LIBRARY.md`, `GRAPHICS_AUDIT.md`, `PERFORMANCE_REPORT.md`, `DEVICE_PERF.md`, `IPHONE_BUILD_3.md`,
`CHAPTER1_IMPLEMENTATION_PLAN.md`, `CHARACTER_DEVELOPMENT_PLAN.md`, `UNREAL_MIGRATION.md`, `VOICE_SELECTION.md`,
`ARCHITECTURE_ASSET_OPTIONS.md`, `PRODUCTION_LIBRARY_RESEARCH.md`, `SPENDING_LOG.md`, `EQUIPMENT_PROGRESSION.md`;
the code and data paths cited in each row; the test logs of 2026-11-30 (`/tmp/hr_*.log`).
