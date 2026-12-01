class_name Progression
extends RefCounted
## RPG progression v2 (docs/PROGRESSION_DESIGN.md), behind the `rpg2` switch (Game.rpg2()). Rules only; the numbers
## are in data/progression.json (tools/gen_equipment.py). Off, nothing here is called and a save never gets the block.
##
## What the switch adds, all in one additive block of the profile, `rpg2`:
##   {version, migrated {from, shards, gold, materials} (what a Phone Test 03 save had converted, kept as a record),
##    mastery {weapon: points}, taught {weapon: combo}, pending {weapon: ability waiting for a core},
##    cores {id: core}, next_core, sockets {ring: open}, recipes [recipe ids known]}
## A core: {id, kind ("blank" | "keyed"), set_in (weapon id or ""), level, abilities [ids], active [ids], grip {combo: uses},
##          log {fights, wins, guardians [foe ids]}, records [ids], generations [ints], copied_from, retired}
## Everything else a Phone Test 03 save holds stays where it was and keeps meaning what it meant: the eleven slots of
## `equipped` are what the duel reads (a category is a view over them), mastery xp still fills, nothing is renamed.

static func on() -> bool:
	return Game.rpg2()

static func data() -> Dictionary:
	return Db.progression

# ================================================================ categories
## The eight categories, in the order a screen offers them.
static func categories() -> Array:
	return data().get("categories", [])

static func category(cat: String) -> Dictionary:
	for c: Dictionary in categories():
		if c.id == cat:
			return c
	return {}

static func category_of_slot(slot_name: String) -> String:
	for c: Dictionary in categories():
		if (c.slots as Array).has(slot_name):
			return str(c.id)
	return ""

static func category_of(id: String) -> String:
	return category_of_slot(str(Db.item(id).get("slot", "")))

# ================================================================ one currency, four materials
static func shard_gold() -> int:
	return int(data().get("currency", {}).get("shard_gold", 60))

static func merged(m: String) -> String:
	return str(data().get("materials", {}).get("merge", {}).get(m, m))

static func fold_materials(mats: Dictionary) -> Dictionary:
	var out := {}
	for m: String in mats:
		out[merged(m)] = int(out.get(merged(m), 0)) + int(mats[m])
	return out

## A cost in the shape {gold, shards, materials} with the shards turned into gold and the merged materials as one.
## Safe to run on its own output.
static func fold_cost(c: Dictionary) -> Dictionary:
	var out: Dictionary = c.duplicate(true)
	out["gold"] = int(c.get("gold", 0)) + int(c.get("shards", 0)) * shard_gold()
	out["shards"] = 0
	out["materials"] = fold_materials(c.get("materials", {}))
	return out

## A reward result (Rewards.roll, Game.open_treasure) in place: shards paid as gold, materials merged.
static func fold_reward(out: Dictionary) -> void:
	out["gold"] = int(out.get("gold", 0)) + int(out.get("shards", 0)) * shard_gold()
	out["shards"] = 0
	if out.get("materials") is Dictionary:
		var m := fold_materials(out.materials)
		out.materials.clear()
		out.materials.merge(m)

## The purse in place: shards held become gold, a merged material becomes the one it merged into.
static func fold_purse(p: Dictionary) -> void:
	if int(p.get("shards", 0)) != 0:
		p.gold = int(p.get("gold", 0)) + int(p.shards) * shard_gold()
		p.shards = 0
	var mats: Dictionary = p.get("materials", {})
	for m: String in mats.keys():
		if merged(m) != m:
			mats[merged(m)] = int(mats.get(merged(m), 0)) + int(mats[m])
			mats.erase(m)

# ================================================================ the profile block
static func blank() -> Dictionary:
	return {"version": 1, "migrated": {}, "mastery": {}, "taught": {}, "pending": {}, "cores": {}, "next_core": 1,
		"sockets": {"ring": false}, "recipes": []}

static func block(p: Dictionary) -> Dictionary:
	if not (p.get("rpg2") is Dictionary):
		p["rpg2"] = blank()
	return p.rpg2

## A new journey with the switch on. The blade the heir starts with carries the Engine's keyed copy from the second
## generation on (the first generation's own blade is the Warden's, in the block).
static func begin(p: Dictionary) -> void:
	p["rpg2"] = blank()
	p.rpg2.migrated = {"new": true}
	if p.equipped.get("weapon") != null and Generations.gen(p) >= 2:
		engine_write(p, str(p.equipped.weapon))
	sync(p)

## Brings a profile into the block (a Phone Test 03 save, or one written with the switch off). Nothing is lost:
## shards become gold at the shard price, Wyrm Scale becomes Rimesteel one for one (both are recorded under
## `migrated`), every weapon's mastery is carried onto its track, at least as far as the tier it had reached, the
## patterns Orren could already work stay known, a ring that was worn keeps its socket open, and the heir's blade
## gets the keyed core with what the journey so far has written into it. Safe on its own output.
static func migrate(v: Dictionary, from_version: int = -1) -> void:
	if v.get("rpg2") is Dictionary and v.rpg2.has("version"):
		_norm(v.rpg2)
		for k: String in blank():
			if not v.rpg2.has(k):
				v.rpg2[k] = blank()[k]
		fold_purse(v)
		return
	var b := blank()
	v["rpg2"] = b
	var scale := {}
	for m: String in v.get("materials", {}):
		if merged(m) != m and int(v.materials[m]) != 0:
			scale[m] = int(v.materials[m])
	b.migrated = {"from": from_version if from_version >= 0 else int(v.get("version", 0)), "shards": int(v.get("shards", 0)),
		"gold": int(v.get("shards", 0)) * shard_gold(), "materials": scale}
	fold_purse(v)
	# mastery: the points it had, and never less than the tier it had reached
	var ids: Array = []
	for id in v.get("inventory", []) + v.get("mastery", {}).keys() + v.get("mastered", []):
		if not ids.has(str(id)) and Db.item(str(id)).get("slot", "") == "weapon":
			ids.append(str(id))
	for id: String in ids:
		var it: Dictionary = Db.item(id)
		var old: int = Stats.mastery_needed(it) if v.get("mastered", []).has(id) else int(v.get("mastery", {}).get(id, 0))
		var mark: int = Stats.mastery_mark(v, it)
		var need := mastery_need(it)
		var pts: int = maxi(old, int(need[mark - 1]) if mark > 0 else 0)
		if pts > 0:
			b.mastery[id] = pts
	# relic sockets: one that holds a ring stays open
	b.sockets.ring = v.get("equipped", {}).get("ring") != null
	# patterns Orren could already work from
	for r: Dictionary in data().get("recipes", []):
		var fam: Dictionary = Db.family(Db.item(str(r.item)))
		if Db.item(str(r.item)).has("craft") and (fam.is_empty() or _region_known(str(fam.region), v)):
			b.recipes.append(str(r.id))
	# the core in the heir's blade, with what the journey so far has written
	var g := Generations.gen(v)
	if v.get("equipped", {}).get("weapon") != null and g >= 2:
		var c := engine_write(v, str(v.equipped.weapon))
		for combo: String in v.get("combo_uses", {}):
			c.grip[combo] = int(v.combo_uses[combo])
		for foe: String in v.get("defeated", {}):
			c.log.wins += int(v.defeated[foe])
			if Db.foes.has(foe) and Db.foes[foe].boss and not c.log.guardians.has(foe):
				c.log.guardians.append(foe)
		c.log.fights = int(c.log.wins) + int(v.get("deaths", 0))
		if g >= 3 and not c.records.has("second_heir_log"):
			c.records.append("second_heir_log")
			c.generations = [2, 3]
	# what the tracks have already reached is given now (techniques known, abilities on the core)
	for id: String in b.mastery:
		for t: int in range(1, mastery_tier(v, id) + 1):
			_unlock(v, id, t, {})
	sync(v)

## Called on every save while the switch is on: the purse folded, patterns learned that are now due.
static func sync(p: Dictionary) -> void:
	var b := block(p)
	fold_purse(p)
	for r: Dictionary in data().get("recipes", []):
		if b.recipes.has(str(r.id)):
			continue
		var l: Dictionary = r.get("learn", {})
		if (l.has("orren") and Generations.ever_cleared(str(l.orren), p)) or (l.has("guardian") and p.get("defeated", {}).has(str(l.guardian))):
			b.recipes.append(str(r.id))
	_norm(b)

static func _region_known(region: String, p: Dictionary) -> bool:
	var req = Db.region_by_id[region].requires if Db.region_by_id.has(region) else null
	return req == null or Generations.ever_cleared(str(req), p) or Generations.ever_cleared(region, p)

## Whole numbers as integers all through the block, so a save read back is the save that was written.
static func _norm(d: Variant) -> Variant:
	if d is Dictionary:
		for k in d.keys():
			d[k] = _norm(d[k])
	elif d is Array:
		for i: int in d.size():
			d[i] = _norm(d[i])
	elif d is float and is_equal_approx(d, roundf(d)):
		return int(d)
	return d

# ================================================================ weapon mastery tracks
## Points needed for tiers I, II and III of this weapon.
static func mastery_need(it: Dictionary) -> Array:
	var need: Dictionary = data().get("mastery", {}).get("need", {})
	return need.get(str(it.get("rarity", "common")), [4, 10, 18])

static func mastery_points(p: Dictionary, id: String) -> int:
	return int(p.get("rpg2", {}).get("mastery", {}).get(id, 0))

static func mastery_tier(p: Dictionary, id: String) -> int:
	var need := mastery_need(Db.item(id))
	var have := mastery_points(p, id)
	var t := 0
	for i: int in need.size():
		if have >= int(need[i]):
			t = i + 1
	return t

## What this weapon's track teaches: {knowledge, technique, ability}, its own where the data names them, else its class's.
static func weapon_def(id: String) -> Dictionary:
	var m: Dictionary = data().get("mastery", {})
	var it: Dictionary = Db.item(id)
	var own: Dictionary = m.get("weapons", {}).get(id, {})
	var cls: Dictionary = m.get("class", {}).get(str(it.get("cls", "sword")), {})
	return {"knowledge": str(own.get("knowledge", "")), "technique": str(own.get("technique", "")),
		"ability": str(own.get("ability", cls.get("ability", "")))}

## {points, tier, need [I, II, III], next (points to the next tier, 0 when complete), taught, ability} for a screen.
static func mastery(p: Dictionary, id: String) -> Dictionary:
	var need := mastery_need(Db.item(id))
	var t := mastery_tier(p, id)
	return {"points": mastery_points(p, id), "tier": t, "need": need, "next": int(need[t]) - mastery_points(p, id) if t < need.size() else 0,
		"taught": str(p.get("rpg2", {}).get("taught", {}).get(id, "")), "ability": weapon_def(id).ability, "tiers": data().get("mastery", {}).get("tiers", [])}

static func tier_text(id: String, tier: int) -> String:
	var d := weapon_def(id)
	match tier:
		1:
			return "Knowledge: %s" % d.knowledge if d.knowledge != "" else "Knowledge: more of its history"
		2:
			return "Technique: its own, written into the journal"
		3:
			return "Ability: %s, written into its core" % str(ability(d.ability).get("name", d.ability))
	return ""

## A victory with the switch on: the worn blade's track, and the log of the core in it. `out` is the reward result.
static func on_victory(p: Dictionary, foe_id: String, out: Dictionary) -> void:
	var w = p.get("equipped", {}).get("weapon")
	if w == null or Db.item(str(w)).is_empty():
		return
	var id := str(w)
	var b := block(p)
	var pts: Dictionary = data().get("mastery", {}).get("points", {"win": 1, "guardian": 3})
	var before := mastery_tier(p, id)
	b.mastery[id] = mastery_points(p, id) + int(pts.guardian if Db.foes[foe_id].boss else pts.win)
	for t: int in range(before + 1, mastery_tier(p, id) + 1):
		_unlock(p, id, t, out)
	var c := core_in(p, id)
	if not c.is_empty():
		c.log.fights = int(c.log.fights) + 1
		c.log.wins = int(c.log.wins) + 1
		if Db.foes[foe_id].boss and not c.log.guardians.has(foe_id):
			c.log.guardians.append(foe_id)

## Gives what tier `t` of a weapon's track opens. `out` (a reward result) is told, when given.
static func _unlock(p: Dictionary, id: String, t: int, out: Dictionary) -> void:
	var b := block(p)
	var d := weapon_def(id)
	var unlock := {}
	match t:
		1:
			unlock = {"type": "knowledge", "id": id, "item": id}
		2:
			if b.taught.has(id):
				return
			var combo: String = str(d.technique)
			if combo == "" or not Db.combo_by_id.has(combo) or p.get("combos", []).has(combo):
				combo = _class_technique(p, Db.item(id))
			if combo == "":
				return
			b.taught[id] = combo
			if not p.combos.has(combo):
				p.combos.append(combo)          # known, but not counted as used
			unlock = {"type": "technique", "id": combo, "item": id}
			if out.has("unlocks"):
				if not out.has("taught"):
					out["taught"] = []
				out.taught.append(combo)
		3:
			var ab: String = str(d.ability)
			if ab == "":
				return
			var c := core_in(p, id)
			if c.is_empty():
				b.pending[id] = ab
			else:
				_learn_ability(c, ab)
			unlock = {"type": "ability", "id": ab, "item": id}
	if out.has("unlocks"):
		out.mastery_ups.append({"id": id, "slot": "weapon", "tier": t, "text": tier_text(id, t)})
		out.unlocks.append(unlock)

## The first technique not yet known: one of the weapon's class, then one for any class.
static func _class_technique(p: Dictionary, it: Dictionary) -> String:
	for own_class: bool in [true, false]:
		for c: Dictionary in Db.combos:
			if p.get("combos", []).has(c.id):
				continue
			if (own_class and c.cls.has(it.get("cls", ""))) or (not own_class and c.cls.is_empty()):
				return str(c.id)
	return ""

# ================================================================ weapon cores
static func ability(id: String) -> Dictionary:
	return data().get("abilities", {}).get(id, {})

static func _new_core(p: Dictionary, kind: String) -> Dictionary:
	var b := block(p)
	var id := "core_%d" % int(b.next_core)
	b.next_core = int(b.next_core) + 1
	var c := {"id": id, "kind": kind, "set_in": "", "level": 0, "abilities": [], "active": [], "grip": {},
		"log": {"fights": 0, "wins": 0, "guardians": []}, "records": [], "generations": [], "copied_from": "", "retired": false}
	b.cores[id] = c
	return c

## The core set in a weapon, or {}.
static func core_in(p: Dictionary, weapon: String) -> Dictionary:
	for c: Dictionary in p.get("rpg2", {}).get("cores", {}).values():
		if str(c.set_in) == weapon and weapon != "":
			return c
	return {}

## The present heir's keyed core (the Engine's copy for this generation), or {}.
static func keyed_core(p: Dictionary) -> Dictionary:
	var g := Generations.gen(p)
	for c: Dictionary in p.get("rpg2", {}).get("cores", {}).values():
		if str(c.kind) == "keyed" and not bool(c.retired) and (c.generations as Array).has(g):
			return c
	return {}

static func slots(c: Dictionary) -> int:
	var n := int(data().get("cores", {}).get("base_slots", 1))
	for l: Dictionary in data().get("cores", {}).get("levels", []):
		if int(c.get("level", 0)) >= int(l.level):
			n = int(l.slots)
	return n

static func charge_pct(c: Dictionary) -> float:
	var pct := 0.0
	for l: Dictionary in data().get("cores", {}).get("levels", []):
		if int(c.get("level", 0)) >= int(l.level):
			pct = float(l.charge_pct)
	return pct

static func _learn_ability(c: Dictionary, ab: String) -> void:
	if not c.abilities.has(ab):
		c.abilities.append(ab)
	if not c.active.has(ab) and c.active.size() < slots(c):
		c.active.append(ab)

## The Engine writes the keyed copy into a blade (the blade in the clamps). A blank core already in it is the one
## written into; a keyed copy of this generation that is set elsewhere moves to it. Returns the core.
static func engine_write(p: Dictionary, weapon: String) -> Dictionary:
	var c := keyed_core(p)
	var here := core_in(p, weapon)
	if c.is_empty():
		if not here.is_empty() and str(here.kind) == "blank":
			c = here
		else:
			c = _new_core(p, "keyed")
		c.kind = "keyed"
		c.generations = [Generations.gen(p)]
		for r: String in ["key", "family_log", "taren_deposit"]:
			if not c.records.has(r):
				c.records.append(r)
		_learn_ability(c, str(data().get("cores", {}).get("house_ability", "singing_edge")))
	if not here.is_empty() and here != c:
		here.set_in = ""                      # the blank one comes out of the housing, and is kept
	_seat(p, c, weapon)
	return c

static func _seat(p: Dictionary, c: Dictionary, weapon: String) -> void:
	c.set_in = weapon
	var b := block(p)
	if b.pending.has(weapon):
		_learn_ability(c, str(b.pending[weapon]))
		b.pending.erase(weapon)
	# what the blade's own track has already taught a core is written into this one too
	if mastery_tier(p, weapon) >= 3 and weapon_def(weapon).ability != "":
		_learn_ability(c, weapon_def(weapon).ability)

## Why a core cannot be set in a weapon now, or "".
static func set_block(p: Dictionary, core_id: String, weapon: String) -> String:
	var c: Dictionary = p.get("rpg2", {}).get("cores", {}).get(core_id, {})
	if c.is_empty():
		return "No such core"
	if bool(c.retired):
		return "Its bearer is gone"
	if not p.get("inventory", []).has(weapon) or Db.item(weapon).get("slot", "") != "weapon":
		return "Not a blade of yours"
	if str(c.set_in) == weapon:
		return "Already set"
	return ""

## Sets a core in a weapon's housing; whatever core was there comes out and is kept.
static func set_core(p: Dictionary, core_id: String, weapon: String) -> bool:
	if set_block(p, core_id, weapon) != "":
		return false
	var here := core_in(p, weapon)
	if not here.is_empty():
		here.set_in = ""
	_seat(p, p.rpg2.cores[core_id], weapon)
	return true

## Chooses which of a core's abilities are held ready (at most slots(core)).
static func set_active(p: Dictionary, core_id: String, abilities: Array) -> bool:
	var c: Dictionary = p.get("rpg2", {}).get("cores", {}).get(core_id, {})
	if c.is_empty() or abilities.size() > slots(c):
		return false
	for a in abilities:
		if not c.abilities.has(a):
			return false
	c.active = abilities.duplicate()
	return true

## The next level of a core: its row in the data ({} when it is at the top).
static func next_level(c: Dictionary) -> Dictionary:
	for l: Dictionary in data().get("cores", {}).get("levels", []):
		if int(l.level) == int(c.get("level", 0)) + 1:
			return l
	return {}

## What the equipped blade's core holds ready, for the duel (WS1): [{id, name, charge {on, need}, effect, charge_pct}].
static func ready_abilities(p: Dictionary) -> Array:
	var w = p.get("equipped", {}).get("weapon")
	var c := core_in(p, str(w)) if w != null else {}
	var out: Array = []
	if c.is_empty():
		return out
	for a: String in c.active:
		var d := ability(a)
		if not d.is_empty():
			out.append({"id": a, "name": str(d.name), "charge": d.charge.duplicate(), "effect": d.effect.duplicate(), "charge_pct": charge_pct(c), "core": str(c.id)})
	return out

## A combination performed: the grip record of the core in hand.
static func note_combo(p: Dictionary, combo: String) -> void:
	var w = p.get("equipped", {}).get("weapon")
	var c := core_in(p, str(w)) if w != null else {}
	if not c.is_empty():
		c.grip[combo] = int(c.grip.get(combo, 0)) + 1

## A blade sold: its core comes out first and is kept.
static func on_sold(p: Dictionary, weapon: String) -> void:
	var c := core_in(p, weapon)
	if not c.is_empty():
		c.set_in = ""

## The next of the house has taken up the road (after Generations.inherit). The Engine writes their keyed copy:
## for the second heir the house copy; for the last heir a copy of the second heir's core (its level, abilities, grip
## record and records) with the house's, the second heir's own core kept as it was and set aside.
static func on_inherit(p: Dictionary, to: int) -> void:
	var b := block(p)
	var w = p.equipped.get("weapon")
	var weapon := str(w) if w != null else ""
	if to == 3:
		var prev: Dictionary = {}
		for c: Dictionary in b.cores.values():
			if str(c.kind) == "keyed" and (c.generations as Array).has(2) and not bool(c.retired):
				prev = c
		if not prev.is_empty():
			var c := _new_core(p, "keyed")
			for k: String in ["level", "abilities", "active", "grip", "log", "records"]:
				c[k] = prev[k].duplicate(true) if prev[k] is Dictionary or prev[k] is Array else prev[k]
			c.generations = [3]
			c.copied_from = str(prev.id)
			if not c.records.has("second_heir_log"):
				c.records.append("second_heir_log")
			prev.retired = true
			prev.set_in = ""
			if weapon != "":
				var here := core_in(p, weapon)
				if not here.is_empty():
					here.set_in = ""
				_seat(p, c, weapon)
			return
	if weapon != "":
		engine_write(p, weapon)

# ================================================================ relic sockets
static func socket_open(p: Dictionary, slot_name: String) -> bool:
	if slot_name == "relic":
		return true
	return slot_name == "ring" and bool(p.get("rpg2", {}).get("sockets", {}).get("ring", false))

static func socket_cost() -> Dictionary:
	for s: Dictionary in data().get("relic_sockets", []):
		if str(s.slot) == "ring":
			return s.get("cost", {})
	return {}

# ================================================================ recipes
static func recipe(id: String) -> Dictionary:
	for r: Dictionary in data().get("recipes", []):
		if str(r.id) == id:
			return r
	return {}

static func recipe_for_item(item_id: String) -> Dictionary:
	for r: Dictionary in data().get("recipes", []):
		if str(r.item) == item_id:
			return r
	return {}

static func recipe_known(p: Dictionary, id: String) -> bool:
	return p.get("rpg2", {}).get("recipes", []).has(id)

static func learn(p: Dictionary, id: String) -> bool:
	if recipe(id).is_empty() or recipe_known(p, id):
		return false
	block(p).recipes.append(id)
	return true

# ================================================================ weapons
## A weapon's reach, as a multiple of its class's hit band: its own where the data gives one, else its class's.
static func reach(id: String) -> float:
	var it: Dictionary = Db.item(id)
	if it.has("reach"):
		return float(it.reach)
	return float(data().get("class_reach", {}).get(str(it.get("cls", "sword")), 1.0))
