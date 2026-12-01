# Progression design v2 (RPG and economy, Phone Test 04 groundwork)

Workstream 2, 2026-11-30. This puts into rules the owner's direction on equipment, mastery, Orren and the economy, and
roadmap section 4. It sits behind a development switch, so Phone Test 03 is untouched.

- Data: `data/progression.json`, written by `tools/gen_equipment.py` (the "RPG progression v2" section at the end).
- Rules: `src/core/progression.gd` (`Progression`), with the hooks and the screen-facing calls in `src/core/game.gd`.
- Proof: `tests/equipment.gd` (`t_rpg2_*`), `tests/generations.gd` (`t_rpg2_inheritance`), and
  `tools/econ_sim.sh --rpg2 [--keep_blade]`.

## The switch
- **Settings key** `rpg2` (Settings > In testing, next to "Revised combat timing").
- **Command line.** `--rpg2` forces it on and `--oldrpg` forces it off, as `--newtiming` and `--oldtiming` do for the
  timing. The code reads it through `Game.rpg2()`. Tests and tools use `Game.set_rpg2(on)`.
- **Off is Phone Test 03.**
  - `data/progression.json` is not loaded.
  - No item, name or material changes.
  - No save gets the `rpg2` block.
  - The test gate proves it:
    - turning the switch on and then off leaves `Db` byte-for-byte as it was;
    - with the switch off, `tools/econ_sim.sh` prints the same report as before the change;
    - every pre-existing suite still passes.
- **On**, `Db.set_rpg2` lays the overlay over the equipment data:
  - the four starters' story identity;
  - two new items;
  - the merged material.

  `Game` then routes costs, rewards, mastery, crafting, relics and cores through `Progression`.
- **Combat numbers are unchanged.**
  - The duel still reads the eleven `equipped` slots through `Stats.compute`.
  - A test plays the same victories with the switch off and on and gets the same knight.
  - New combat hooks (reach, core abilities, parry traits) are data that WS1 reads; see the requests below.

## The eight categories
The eleven save slots stay as they are, because the duel and every save reads them. Each category is a view over
one or more of them. `Game.categories()`, `Game.category_of(id)` and `Game.items_for_category(cat)` give the
categories to the screens.

| Category | Slots folded in | What it is for | Orren |
|---|---|---|---|
| Swords | weapon, offhand ("paired blade") | damage, speed, reach and abilities; every sword has a core housing in the pommel | upgrade, socket, sell |
| Shields | shield | protection, durability (blows stopped before it is spent), parry character | reinforce, sell |
| Helmets | helm | defence and appearance | reinforce, sell |
| Chest armour | chest, shoulders ("pauldrons") | the main defence; the pauldrons are part of it | reinforce, sell |
| Gauntlets | gauntlets | stamina and combat bonuses | reinforce, sell |
| Leg armour | legs, boots ("boots") | mobility and defence; the boots are part of it | reinforce, sell |
| Relics | relic, ring | special passives, set in the harness's two relic sockets (rings are relics now) | socket, sell |
| Weapon cores | (in the sword) | technological upgrades; a core keeps its records and abilities and is copied to the next heir | socket, upgrade |

How the folds work:
- Pauldrons and boots keep their own items and statistics. They are listed and worn as parts of chest and leg armour,
  so no saved piece and no number is lost.
- The two relic sockets are the old `relic` and `ring` slots:
  - the first is open from the start;
  - Orren opens the second for 400 gold and 4 Old Iron;
  - either socket takes any relic or ring.

## One currency, four materials
- **Gold is the only currency.**
  - A shard in any cost or reward is worth **60 gold**, Orren's old shard price, both ways.
  - Upgrade, mod, recipe and core costs fold their shards into gold (`Progression.fold_cost`).
  - Victories and chests pay the shards as gold (`fold_reward`).
  - Anything else that still pays shards (a secret, a task) is folded at the next save (`fold_purse`).
  - Shards cannot be bought.
  - Sale prices do not change.
- **Materials.** There are four, plus the guardian cores:

  | Material | Where it comes from |
  |---|---|
  | Old Iron | Courtyard, Blackwood |
  | Grave Silver | Cathedral, Crypt |
  | Rimesteel | Roost and Citadel: Wyrm Scale merges into it one for one |
  | Hollow Glass | Deep, Throne |

  A blade can still be tempered with fire (the scale temper) or with frost; both are paid in Rimesteel.
- **Guardian cores.** Each guardian gives one, once in each cycle of the world. They are the scarce input of every
  technological upgrade:
  - a core's tuning;
  - a blank core;
  - the "cored" ore step;
  - the last reinforcement of the top armour.
- No premium currency, no timers, no adverts. The data test fails if such words appear.

## The four starter blades
- The four starters keep the ids, numbers and models of the four basic swords. Every save, scene and test that names
  them keeps working; the switch gives them their story identity (STORY_BIBLE 3.3).
- Each has a blank core in a pommel built as a housing.
- **Reach** is a new rule:
  - it is a multiple of the class's hit band, which WS1 sets;
  - every other weapon reaches as its class does: sword 1.0, greatsword 1.2, axe 0.95, twin blades 0.8.

| Blade (id) | Role | Damage | Swing | Stamina | Other | Reach | Pommel | Finish | Technique (II) | Ability (III) |
|---|---|---|---|---|---|---|---|---|---|---|
| Hearthsteel (`w_rusted_sword`) | balanced | 14 | ×1.0 | ×1.0 | – | 1.0 | round | satin grey, temper colours at the shoulders, oxblood grip | Riposte | Hold the Line |
| Tidewater (`w_dawnline`) | light | 10 | ×0.85 | ×0.8 | – | 0.95 | teardrop | watered tide-line steel, polished; green-brass fittings | Mirror Step | Undertow |
| Forge-Black (`w_censer_sword`) | heavy | 20 | ×1.3 | ×1.35 | guard damage ×1.6 | 1.05 | squared | fire-black, edges ground bright, iron fittings | Armor Splitter | Breaker |
| Long Watch (`w_starfall`) | precision | 11 | ×0.95 | ×0.9 | +8 critical | 1.15 | faceted | matt grey, a watch-tally etched down the fuller | Crossbreaker | Through the Gap |

Each also has:
- Orren's line from the bible;
- its own history;
- a "knowledge" sentence for mastery tier I.

Two story items arrive with the switch (stream A2):
- **The Warden's Blade** (`w_wardens_blade`):
  - Taren's sword, with the house core;
  - the first generation fights with it;
  - it never enters an heir's inventory: it stays in the block (decision 33);
  - it is unsellable.
- **The Warden's Shield** (`s_wardens_shield`):
  - the father's kite shield, a Chapter I gain;
  - granted by a scene through `Game.grant_item`;
  - it carries a parry trait for WS1 (`parry.window_pct` 10).

## Weapon mastery tracks
- Each weapon has its own track (`profile.rpg2.mastery`):
  - one point a win, three a guardian;
  - need for tiers I, II and III: 4/10/18 for common and uncommon, 5/12/22 rare, 6/14/26 epic, 6/16/30 legendary.
- **The three tiers:**
  - **I Knowledge:** its history line, and what it is for.
  - **II Technique:** its own combination, written into the journal. A weapon with none of its own gets the first
    one of its class not yet known.
  - **III Ability:** the weapon's ability is written into the core set in it. With no core set, it waits and is
    written into the next core set in that blade.
- The old mastery count still fills underneath, because `Stats` reads it: the -3% swing cost and the attribute point
  at "mastered" are unchanged. Its weapon marks are replaced by the track; armour marks are as they were.

## Weapon cores
- **Kinds.**
  - Blank: Calder stock, no key.
  - Keyed: the Engine's copy of the house core.
  - Master: the house core, in the Warden's Blade.
- **Record.** Each core records:
  - its level;
  - the abilities learned;
  - the abilities held ready;
  - the grip record (combinations used while it was in hand);
  - its log (fights, wins, guardians);
  - its records (key, family log, Taren's deposit, second heir's log);
  - its generations.
- **The keyed copy.**
  - The Engine writes it into the heir's blade: at `choose_blade` (the blade in the clamps), at a new journey, and at
    each inheritance.
  - It comes with the house ability, **Singing Edge**: three timed parries, then the next cut goes through a raised
    guard and a guardian's ward (+40%). This is Chapter I's earned technological ability.
- **Tuning.** This is the core's upgrade track:

  | Level | Name | Cost | Abilities ready | Charge |
  |---|---|---|---|---|
  | 1 | Tuned | 250 gold, 1 guardian core | 1 | 15% sooner |
  | 2 | Bright | 800 gold, 2 guardian cores, 4 Grave Silver | 2 | 15% sooner |
  | 3 | Singing | 2,200 gold, 3 guardian cores, 4 Hollow Glass | 3 | 35% sooner |

- **Orren's work on cores.**
  - Setting a core in a blade is free the first time.
  - Moving one from one blade to another costs 40 gold.
  - A blank core costs 150 gold and 1 guardian core.
  - A blade that is sold gives its core back first.
- **Abilities.** All are data (charge and effect); the rules are WS1's:
  - Singing Edge (the house core);
  - the four starters' own: Hold the Line, Undertow, Breaker, Through the Gap;
  - one per class: Answer (swords), Cleave (greatswords), Hook (axes), Flurry (twin blades).

## Orren's services
| Service | Applies to | Calls |
|---|---|---|
| Upgrade | swords (blade, grip, ore, sharpen, as before); cores (tuning) | `Game.mod`, `Game.upgrade`, `Game.core_upgrade` |
| Reinforce | shields, helmets, chest, gauntlets, legs (the five levels of before) | `Game.reinforce`, `Game.reinforce_block` |
| Socket | the second relic socket; setting relics; setting, moving and clearing cores | `Game.open_relic_socket`, `Game.socket_relic`, `Game.set_core`, `Game.make_blank_core` |
| Sell | everything sellable, 35% of value, a one-of-a-kind piece bought back at 3× | `Game.sell` (unchanged) |
| Recipes | patterns Orren knows | `Game.recipes`, `Game.craft`, `Game.learn_recipe` |

**Recipes are discovered.** There are six patterns:
- **The garrison cuirass:** 220 gold and 4 Old Iron. Orren teaches it after the Courtyard: the one Chapter I recipe.
- **The Roost, Citadel, Deep and Throne boots,** and **Cold Resolve:** each taken from its guardian's work when that
  guardian falls.
- **Found patterns:** WS3 and WS5 can place a pattern in the world, picked up with `Game.learn_recipe(id)`.

A migrated save keeps every pattern Orren could already work from.

## Inheritance: what carries to the next heir
| What | Rule | Why |
|---|---|---|
| Gold, materials and guardian cores | carry | the family's purse, kept at the Lamphouse |
| Equipment owned, with levels, mods, sockets and finishes | carry | the family's armoury |
| Each weapon's mastery track | carry | the grip record of the house |
| Techniques and combinations known | carry | written into the heir through the cradle |
| The keyed core: level, abilities, grip record, records | copy | the Engine writes a keyed copy into the heir's blade. The last heir's is a copy of the second heir's core (`copied_from`), with every level and ability, and the second heir's own core is kept and retired |
| The key (authorisation) | copy | opens Marrek seals in a living Marrek hand |
| Level and attributes | carry | the father's skill, translated to the heir's body |
| Recipes Orren knows; relic sockets he opened | carry | Orren outlives each heir |
| Records, lore, secrets and ways opened | carry | what the family found stays found |
| The Warden's Blade and the house core | stays | in the Engine's block through all three generations (decision 33) |
| The blade in hand at a fall | left | left where it fell, kept by the family; the second heir's is handed back later |
| Regions cleared | reset | the road is walked again by someone new |

Nothing the player invested is lost at a story death. The tuning of the keyed core, which is the only investment that
lives on one object, is copied whole.

## Saves and the migration
- There is no new save version.
- The switch adds one block, `profile.rpg2`, and changes nothing else, apart from:
  - shards become gold at 60;
  - Wyrm Scale becomes Rimesteel;
  - new techniques are appended to `combos`.
- `rpg2.migrated` records what was converted: `from`, `shards`, `gold`, `materials`.
- **What a migrated save receives:**
  - every weapon's track, at least at the tier its old mastery had reached;
  - every craftable pattern;
  - the second socket open, if a ring was worn;
  - a keyed core in the heir's blade, holding the journey so far (grip record from `combo_uses`, guardians from
    `defeated`). A last-generation save's core holds both generations.
- **What the migration tests check.** They cover nine saves: the seven fixtures (versions 0 to 5), a version 5 save
  with shards and Wyrm Scale, and a save written just now by Phone Test 03's rules. For each save they check that:
  - every other key is identical to the Phone Test 03 migration;
  - the purse is converted at value and recorded;
  - the duel reads identical numbers;
  - the migration is idempotent and survives a pack and parse;
  - the save loads from disk, saves and loads identically;
  - it still opens with the switch off.

## The economy curve (tools/econ_sim.sh --rpg2, sloppy bot, seed 1)
- **Per win.**
  - Gold a win pays roughly doubles: in the Courtyard 133 becomes 245, because shards are now gold.
  - Every shard in a price became 60 gold, so what a win buys is unchanged.
  - Shop pieces are quicker to reach. Sentinel's Burden takes 1.6 wins where it unlocks, against 2.6 before, because
    the gold that used to be shards can now also buy gear.
  - No flag (dry stretch, everything affordable at once, gold piling up) through the main campaign.
- **By region (fights; gold earned; gold spent; materials gained):**

  | Region | Fights | Earned | Spent | Materials gained |
  |---|---|---|---|---|
  | Courtyard (Chapter I) | 8 | 1,962 | 1,922 | Old Iron 14, 1 guardian core |
  | Blackwood | 4 | 2,215 | 2,215 | Old Iron 11, 2 guardian cores |
  | Cathedral | 4 | 3,130 | 3,165 | Grave Silver 9, 2 guardian cores |
  | Crypt | 3 | 3,880 | 3,760 | – |
  | Roost | 7 | 4,951 | 4,845 | – |
  | Citadel | 4 | 6,830 | 6,665 | – |

- **A player who stays with Hearthsteel** (`--keep_blade`), fight by fight:
  - fight 3 (the Sentinel): knowledge, at 950 gold held;
  - fight 8 (the end of Chapter I): its technique (Riposte);
  - fight 12 (the Blackwood's guardian): its ability (Hold the Line), on the core;
  - fight 13 (the Cathedral): the core tuned to level 1;
  - by the end of the road: level 3, two abilities ready.
- **The greedy bot** changes blades often. It reaches tier I to II on each blade and moves the keyed core with it.
- **Generations.**
  - `--generations` runs under the switch, but the third generation's Kept fight came out harder (6 defeats) after
    the bot's Generation II bought differently.
  - The third generation's income is large: its foes pay double shards (`data/generations.json` tuning
    `shards` 2.0), now gold.
  - Both are for the generations tuning pass, not Phone Test 04.
- **Tuning levers:**
  - `SHARD_GOLD` and `CORES` in `tools/gen_equipment.py`;
  - `REWARDS` shard counts;
  - Generation III's `shards` in `tools/gen_generations.py`.

## Requests to other workstreams
**WS6 (UI):**
1. A toggle for `rpg2` under Settings > In testing.
2. The Armory, built on the eight categories (`Game.categories()`, `Game.items_for_category`):
   - pauldrons shown as a part of chest armour, and boots as a part of leg armour;
   - two relic sockets;
   - a core panel: level, abilities learned and ready (`Game.core_in`, `Game.set_core_abilities`).
3. When a sword without a core is equipped, offer "Have Orren move the core" (`Game.set_core`, its cost from
   `Game.set_core_cost`).
4. Orren's screen with the five services (`Db.progression.services`):
   - reinforce;
   - relic sockets: `Game.open_relic_socket` / `socket_relic`;
   - core tuning: `Game.core_upgrade_next` / `core_upgrade`;
   - recipes: `Game.recipes()`, showing known and unknown with the way each is learned.
5. With the switch on, hide shards everywhere:
   - the purse line in `sanctuary.gd`;
   - `gear_ui.gd` cost parts;
   - `forge_screen.gd`'s shards row.

   `Game.materials_list()` already returns the four materials and the guardian cores.
6. The victory screen reads three new unlock types: `knowledge`, `technique` and `ability`.
7. Weapon cards show reach (`Game.weapon_reach`), the finish text, the role and Orren's line.

**WS1 (combat hooks):**
1. Read reach as a hit band: `Game.weapon_reach()`, a multiple of the class band.
2. Core abilities: `Game.core_abilities()` gives `{id, charge {on, need}, effect, charge_pct}` for the equipped
   blade's core.
   - Charge events: `perfect_parry`, `perfect_block`, `dodge`, `hit`, `stagger`.
   - Effects to implement: `ignore_guard`, `ward_cut`, `damage_pct`, `stamina_refund`, `free_cut_window_s`,
     `guard_break`, `crit_mult_add`, `riposte_damage_pct`, `poise_damage_pct`, `shield_pull`, `extra_cut`.
   - Singing Edge is the Chapter I ability.
3. Shield parry character: `parry.window_pct` on the Warden's Shield (more shields to follow in data).
4. With the switch on, Generation I fights with the Warden's Blade (21 damage) instead of the heir's starter.

**WS5 (narrative):**
- `Game.choose_blade` already writes the keyed copy.
- Grant the Warden's Shield in Chapter I: `Game.grant_item("s_wardens_shield")`.
- Call `Game.learn_recipe` for any pattern found in a scene.

**WS4 (models):**
- Finishes for the four starters: `finish` (`id`, `text`, `metal`, `grip`, `accent`) and the pommel housings.
- The Silver Vow, Ashbrand and Veilcutter rewards need their own ids and finishes when they are brought back as
  later rewards.

## Open items (WS2, next pass)
- Gauntlets have no stamina or combat bonuses yet; their purpose is set but their statistics are as before.
- The later rewards on the starters' models (Silver Vow, Ashbrand, Veilcutter) are not yet separate items. With the
  switch on, those names are now the starters'.
- The generational economy under the switch needs its own tuning pass.
- Nothing here has been played on a device or seen on screen. These are rules and simulated numbers only.
