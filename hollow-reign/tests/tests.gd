extends Node
## Headless test suite:  godot --headless --path . res://tests/tests.tscn
var passed := 0
var failed := 0

func ok(cond: bool, what: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("  FAIL: ", what)

func mk(foe: String, seed_value: int = 7, profile: Dictionary = {}, opts: Dictionary = {}) -> DuelSim:
	var p: Dictionary = profile if not profile.is_empty() else Game.default_profile()
	var s := DuelSim.new()
	var o := opts.duplicate()
	if not o.has("combos"):
		o["combos"] = Db.combos
	s.setup(Stats.compute(p, Db.items, Db.classes), Db.foes[foe], seed_value, o)
	return s

func run_for(s: DuelSim, t: float, bot: DuelBot = null) -> void:
	var n := int(t * 60.0)
	for i in n:
		if bot:
			bot.tick(1.0 / 60.0)
		s.tick(1.0 / 60.0)
		if s.over:
			return

func until_windup(s: DuelSim) -> void:
	for i in 2000:
		if s.b_state == DuelSim.B.WINDUP:
			return
		s.tick(1.0 / 60.0)

func to_impact(s: DuelSim, before: float) -> void:
	while s.b_state == DuelSim.B.WINDUP and s.b_t > before:
		s.tick(1.0 / 120.0)

func geared(tier: int) -> Dictionary:
	# a profile roughly as strong as a player arriving at boss `tier` would be
	var p := Game.default_profile()
	var weapons := ["w_rusted_sword", "w_knight_sword", "w_ashen_great", "w_headsman", "w_rime_sword", "w_crypt_great", "w_frost_great"]
	var sets := ["worn", "garrison", "black", "vigil", "vigil", "frost", "regal"]
	p.equipped.weapon = weapons[tier]
	p.inventory.append(weapons[tier])
	for part in ["helm", "chest", "gauntlets", "legs"]:
		p.equipped[part] = "a_%s_%s" % [sets[tier], part]
	for k in ["health", "strength", "dex", "endurance"]:
		p.attrs[k] += tier * 3
	if Db.classes[Db.item(weapons[tier]).cls].two_handed:
		p.equipped.shield = null
	return p

func _ready() -> void:
	Game.save_dir_override = OS.get_cache_dir() + "/hollow_reign_test"
	DirAccess.make_dir_recursive_absolute(Game.save_dir_override)
	for f in ["save.json", "save.bak", "save.tmp"]:
		DirAccess.remove_absolute(Game.save_dir_override + "/" + f)
	for t in ["t_data", "t_parry", "t_dodge", "t_block", "t_attack", "t_punish", "t_phases", "t_adaptive", "t_elements", "t_meters_combos", "t_seams", "t_drain", "t_revive", "t_bots", "t_progression", "t_endings", "t_save", "t_runs", "t_lore_quests", "t_companion", "t_inventory_settings", "t_save_slots", "t_poise", "t_struggle", "t_story_beat", "t_story_options", "t_lesson", "t_corridor", "t_court_route", "t_sfx", "t_free_combat", "t_block_rules", "t_clip_led_timing", "t_profile_data", "t_profile_rules", "t_profile_bots", "t_profile_clips", "t_core_abilities"]:
		print("• ", t)
		call(t)
	print("\n%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

# ------------------------------------------------------------------ data
func t_data() -> void:
	ok(Db.items.size() >= 50, "item count")
	ok(Db.regions.size() == 8, "eight regions")
	for r in Db.regions:
		ok(r.stages.size() == 7, "%s has seven stops" % r.id)
		var kinds := {}
		for s in r.stages:
			for o in s.options:
				if o.type == "fight":
					kinds[o.foe] = true
		ok(kinds.size() >= 2, "%s road has varied foes" % r.id)
	var bosses := 0
	for id in Db.foes:
		var f: Dictionary = Db.foes[id]
		if f.boss:
			bosses += 1
		for e in f.get("loot", []):
			ok(Db.items.has(e[0]), "%s loot %s exists" % [id, e[0]])
		var prev_at := 2.0
		for ph in f.phases:
			ok(float(ph.at) < prev_at, "%s phases descend" % id)
			prev_at = float(ph.at)
			var near := false
			for c in ph.combos:
				if c.get("range", "near") != "far":
					near = true
				for i in c.attacks.size():
					var a: Dictionary = c.attacks[i]
					ok(DuelSim.DIRS.has(a.dir), "%s dir" % c.id)
					# fairness: every attack must have at least one answer
					ok(a.parry or a.dodge != "none" or not a.unblockable, "%s/%s has a defence" % [id, c.id])
					# readable: no blow lands faster than a person can react
					ok(float(a.windup) / float(ph.speed) + (float(c.gap) if i > 0 else 0.0) >= 0.45, "%s/%s windup readable" % [id, c.id])
			ok(near, "%s has near combos" % id)
	ok(bosses >= 11, "at least 11 bosses")
	var classes := {}
	for id in Db.foes:
		classes[Db.foes[id].cls] = int(classes.get(Db.foes[id].cls, 0)) + 1
	for c in ["Humanoid", "Heavy", "Giant", "Twin-Bladed", "Double-Weapon", "Monstrosity", "Soul-Eater", "Wyrm", "Guardian"]:
		ok(int(classes.get(c, 0)) >= 2, "class %s has foes (%d)" % [c, classes.get(c, 0)])
	# every foe is reachable from some road
	var placed := {}
	for r in Db.regions:
		for s in r.stages:
			for o in s.options:
				if o.has("foe"):
					placed[o.foe] = true
				for pf in o.get("foes", []):
					placed[pf] = true
	for id in Db.foes:
		ok(placed.has(id), "%s appears on a road" % id)
	for r in Db.regions:
		for s in r.stages:
			for o in s.options:
				if o.has("foe"):
					ok(Db.foes.has(o.foe), "region foe %s" % o.foe)
				for pf in o.get("foes", []):
					ok(Db.foes.has(pf) and Db.foes[pf].region == r.id, "pool foe %s belongs to %s" % [pf, r.id])
				for it in o.get("items", []):
					ok(Db.items.has(it), "region item %s" % it)
	for slot in Db.SLOTS:
		var n := 0
		for it in Db.item_list:
			if it.slot == slot:
				n += 1
		ok(n >= 3, "slot %s has items" % slot)

# ------------------------------------------------------------------ parry
func t_parry() -> void:
	ok(DuelSim.parry_quality("R", "L") == 2, "opposite swipe is square")
	ok(DuelSim.parry_quality("UR", "L") == 1, "adjacent swipe glances")
	ok(DuelSim.parry_quality("L", "L") == 0, "same direction fails")
	ok(DuelSim.parry_quality("U", "L") == 0, "perpendicular fails")
	# perfect parry
	var s := mk("ashen_sentinel")
	until_windup(s)
	var dir: String = s.b_attack.dir
	to_impact(s, 0.06)
	s.input_swipe(DuelSim.parry_dir_for(dir))
	var hp: float = s.pl.hp
	run_for(s, 0.2)
	ok(s.pl.hp == hp, "perfect parry: no damage")
	# a perfect parry no longer breaks the foe by itself: it cuts the string short and wears the most poise
	ok(s.b_state == DuelSim.B.RECOVER and not s.b_opening_crit and is_equal_approx(s.b_poise, s.b_poise_max - DuelSim.POISE_PARRY_PERFECT), "perfect parry: a riposte window and a deep cut in its poise, not a stagger")
	ok(s.stats.perfect_parries == 1, "perfect parry counted")
	# normal parry (inside window, outside perfect)
	s = mk("ashen_sentinel")
	until_windup(s)
	to_impact(s, 0.22)
	s.input_swipe(DuelSim.parry_dir_for(s.b_attack.dir))
	hp = s.pl.hp
	run_for(s, 0.3)
	ok(s.pl.hp == hp and s.stats.parries == 1 and s.stats.perfect_parries == 0, "normal parry")
	ok(is_equal_approx(s.b_poise, s.b_poise_max - DuelSim.POISE_PARRY), "normal parry wears poise")
	# too early → whiff, then hit
	s = mk("ashen_sentinel")
	until_windup(s)
	to_impact(s, 0.6)
	s.input_swipe(DuelSim.parry_dir_for(s.b_attack.dir))
	hp = s.pl.hp
	run_for(s, 0.7)
	ok(s.pl.hp < hp, "early parry is punished")
	# wrong direction
	s = mk("ashen_sentinel")
	until_windup(s)
	to_impact(s, 0.06)
	s.input_swipe(s.b_attack.dir)
	hp = s.pl.hp
	run_for(s, 0.2)
	ok(s.pl.hp < hp, "wrong-direction parry fails")

# ------------------------------------------------------------------ dodge
func _find(foe: String, pred: Callable) -> DuelSim:
	for sd in range(1, 400):
		var s := mk(foe, sd)
		# skip to phase with most variety by leaving as is; search first telegraphs
		for k in 6:
			until_windup(s)
			if pred.call(s.b_attack):
				return s
			run_for(s, 4.0)
			if s.over:
				break
	return null

func t_dodge() -> void:
	var s := _find("ashen_sentinel", func(a): return a.dodge == "L")
	ok(s != null, "found a dodge-left attack")
	to_impact(s, 0.12)
	s.input_dodge(-1)
	var hp: float = s.pl.hp
	run_for(s, 0.2)
	ok(s.pl.hp == hp and s.stats.perfect_dodges == 1, "perfect dodge")
	ok(s.p_counter, "perfect dodge grants a counter")
	s = _find("ashen_sentinel", func(a): return a.dodge == "L")
	to_impact(s, 0.12)
	s.input_dodge(1)
	hp = s.pl.hp
	run_for(s, 0.2)
	ok(s.pl.hp < hp, "dodging into the blow is hit")
	s = _find("ashen_sentinel", func(a): return a.dodge == "L")
	to_impact(s, 0.36)
	s.input_dodge(-1)
	hp = s.pl.hp
	run_for(s, 0.4)
	ok(s.pl.hp == hp and s.stats.dodges == 1 and s.stats.perfect_dodges == 0, "early dodge is safe but not perfect")

# ------------------------------------------------------------------ block
func t_block() -> void:
	var s := _find("ashen_sentinel", func(a): return not a.unblockable)
	s.input_block(true)
	var hp: float = s.pl.hp
	var st: float = s.pl.stamina
	to_impact(s, 0.0)
	s.tick(1.0 / 60.0)
	ok(s.stats.blocks == 1, "block registered")
	ok(s.pl.hp > hp - 5.0, "block absorbs nearly all damage")
	ok(s.pl.stamina < st, "block costs stamina")
	# guard break
	s = _find("ashen_sentinel", func(a): return not a.unblockable)
	s.input_block(true)
	s.pl.stamina = 5.0
	hp = s.pl.hp
	to_impact(s, 0.0)
	s.tick(1.0 / 60.0)
	ok(s.p_state == DuelSim.P.STUN, "guard break stuns")
	ok(s.pl.hp < hp - 5.0, "guard break hurts")
	# unblockable
	s = null
	for sd in range(1, 300):
		var c := mk("cathedral_beast", sd)
		for k in 8:
			until_windup(c)
			if c.b_attack.unblockable:
				s = c
				break
			run_for(c, 3.0)
		if s:
			break
	ok(s != null, "found an unblockable")
	if s:
		s.input_block(true)
		hp = s.pl.hp
		to_impact(s, 0.0)
		s.tick(1.0 / 60.0)
		ok(s.pl.hp < hp - 10.0 and s.stats.blocks == 0, "unblockable goes through a block")

# ------------------------------------------------------------------ attacking
func t_attack() -> void:
	var s := mk("ashen_sentinel")
	until_windup(s)
	s._stagger(3.0, true)          # a broken foe (a perfect parry alone no longer staggers)
	var hp := s.b_hp
	var hits: Array = []
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	s.input_swipe("L"); run_for(s, 0.3)
	s.input_swipe("R"); run_for(s, 0.3)
	s.input_swipe("R"); run_for(s, 0.3)
	ok(hits.size() == 3, "three hits land in the opening")
	if hits.size() == 3:
		ok(hits[0].crit, "stagger hits are critical")
		ok(hits[1].dmg > hits[0].dmg * 1.05, "alternating directions builds a combo")
		ok(hits[2].dmg >= hits[0].dmg * 0.95, "a line repeated once still lands a full cut")
	ok(s.b_hp < hp, "boss took damage")
	# stamina gate
	s = mk("ashen_sentinel")
	s.pl.stamina = 0.0
	s.input_swipe("L")
	ok(s.p_state == DuelSim.P.SWING and s.p_swing.tired, "with no stamina a cut is still thrown, as a tired one")
	# input buffer
	s = mk("ashen_sentinel")
	s.b_state = DuelSim.B.RECOVER; s.b_t = 3.0
	s.input_swipe("L")
	run_for(s, 0.15)
	s.input_swipe("R")
	run_for(s, 0.6)
	ok(s.p_combo == 2, "buffered swipe executes")

func t_punish() -> void:
	var s := mk("ashen_sentinel")
	s.b_t = 30.0   # hold the boss idle
	var punished := [false]
	var chips := [0]
	s.ev.connect(func(n, d):
		if n == &"boss_combo" and d.punish: punished[0] = true
		if n == &"deflected": chips[0] += 1)
	var hp := s.b_hp
	for i in 12:
		s.input_swipe("L")
		run_for(s, 0.3)
		if punished[0]:
			break
	ok(chips[0] >= 2, "attacks on a guarding boss are deflected")
	ok(punished[0], "reckless attacking triggers a punish")
	ok(s.b_hp > hp * 0.9, "deflected attacks only chip")

func t_phases() -> void:
	var s := mk("frostbound_king")
	var phases: Array = []
	s.ev.connect(func(n, d): if n == &"phase_change": phases.append(d.phase))
	s.b_state = DuelSim.B.RECOVER; s.b_t = 99.0
	s.pl.attack = s.b_hp_max * 0.7       # one blow worth more than two of its phases, whatever its health is tuned to
	s.input_swipe("L"); run_for(s, 0.4)
	ok(phases == [1], "one big hit cannot skip a phase")
	ok(is_equal_approx(s.b_hp, s.b_hp_max * 0.66), "hp clamps at the phase threshold")
	ok(s.b_state == DuelSim.B.SHIFT, "phase shift state")
	var hp := s.b_hp
	s.input_swipe("R"); run_for(s, 0.4)
	ok(s.b_hp == hp, "invulnerable during the phase shift")
	run_for(s, 3.0)
	ok(s.b_state != DuelSim.B.SHIFT, "phase shift ends")

func t_adaptive() -> void:
	var s := mk("hollow_executioner")
	var anti: Dictionary = {}
	var plain: Dictionary = {}
	for c in s.phase().combos:
		if c.tags.has("anti_block"):
			anti = c
		elif c.tags.has("basic"):
			plain = c
	var w0 := s.combo_weight(anti)
	s.habits.block = 5.0
	ok(s.combo_weight(anti) > w0 * 2.0, "a blocking habit raises guard-breaker weight")
	ok(is_equal_approx(s.combo_weight(plain), float(plain.w)), "plain attacks are unaffected")
	# statistically: a turtle sees more anti-block combos than a parrier
	var counts := {"turtle": 0, "skilled": 0}
	for mode in counts:
		for sd in range(1, 9):
			var d := mk("hollow_executioner", sd)
			d.pl.max_hp = 99999.0; d.pl.hp = 99999.0
			var bot := DuelBot.new(d, DuelBot.Style.TURTLE if mode == "turtle" else DuelBot.Style.SKILLED, sd)
			bot.sim.pl.attack = 0.01
			d.ev.connect(func(n, e):
				if n == &"boss_combo" and not e.punish:
					for c in d.phase().combos:
						if c.id == e.id and c.tags.has("anti_block"):
							counts[mode] += 1)
			run_for(d, 60.0, bot)
	ok(counts.turtle > counts.skilled * 1.4, "boss adapts to turtling (%d vs %d)" % [counts.turtle, counts.skilled])

func t_elements() -> void:
	var s := mk("frostbound_king")
	var got := [false]
	s.ev.connect(func(n, d): if n == &"status" and d.status == "frostbite": got[0] = true)
	s.pl.max_hp = 99999.0; s.pl.hp = 99999.0
	run_for(s, 40.0)
	ok(got[0], "frost builds into frostbite")
	var p := Game.default_profile()
	p.attrs.resist = 28
	var r := mk("frostbound_king", 7, p)
	ok(r.pl.resist > 80.0, "resist stat applies")
	var w := mk("ashen_sentinel", 3, geared(6))
	ok(w.pl.element == "frost" and w.bd.weak == "frost", "weapon element matches weakness")

# ------------------------------------------------------------------ surge, relic, named combos
func t_meters_combos() -> void:
	var s := mk("ashen_sentinel")
	ok(not s.input_surge(), "no surge without a full meter")
	until_windup(s)
	to_impact(s, 0.06)
	s.input_swipe(DuelSim.parry_dir_for(s.b_attack.dir))
	run_for(s, 0.1)
	ok(s.surge >= 18.0, "a perfect parry feeds the surge meter")
	s.surge = DuelSim.SURGE_MAX
	run_for(s, 3.5)
	until_windup(s)
	ok(s.input_surge() and s.b_state == DuelSim.B.STAGGER and s.surge == 0.0, "surge breaks a foe mid-attack and empties the meter")
	var hp: float = s.pl.hp
	run_for(s, 1.0)
	ok(s.pl.hp == hp, "the interrupted attack never lands")
	# relic
	s = mk("ashen_sentinel")
	ok(not s.input_relic(), "relic is not ready at the start")
	s.b_t = 99.0
	run_for(s, 31.0)
	ok(s.relic >= DuelSim.RELIC_MAX, "relic charges in about half a minute")
	ok(not s.input_relic(), "relic is not wasted at full health")
	s.pl.hp = 20.0
	ok(s.input_relic() and is_equal_approx(s.pl.hp, 20.0 + s.pl.max_hp * 0.35) and s.relic == 0.0, "relic heals 35% and empties")
	# the combo library
	s = mk("ashen_sentinel")
	s.b_state = DuelSim.B.RECOVER; s.b_t = 30.0
	var hits: Array = []
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	for d in ["L", "R"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 2 and hits[1].named == "Double Slash" and hits[1].combo_id == "double_slash" and hits[0].named == "", "left-right is a Double Slash")
	ok(hits[1].dmg > hits[0].dmg * 1.15, "the finishing cut lands harder")
	s = mk("ashen_sentinel"); hits.clear()
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	s.b_state = DuelSim.B.RECOVER; s.b_t = 30.0
	var post: float = s.b_poise
	for d in ["R", "L", "D"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 3 and hits[2].named == "Armor Splitter", "right-left-down is an Armor Splitter")
	ok(post - s.b_poise >= 30.0 or s.b_state == DuelSim.B.STAGGER, "Armor Splitter cracks poise")
	s = mk("ashen_sentinel"); hits.clear()
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	s.b_state = DuelSim.B.RECOVER; s.b_t = 30.0
	for d in ["U", "D", "D"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 3 and hits[2].named == "Falling Crown" and hits[2].dmg > hits[1].dmg * 1.5, "a combo may repeat a cut without the glancing penalty")
	s = mk("ashen_sentinel"); hits.clear()
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	s.b_state = DuelSim.B.RECOVER; s.b_t = 30.0
	for d in ["D", "D"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 2 and hits[1].named == "" and hits[1].dmg > hits[0].dmg * 0.85, "the same cut twice lands whole (free cutting): no combo is needed for it")
	ok(s.stats.named == 0, "unnamed cuts are not counted as combos")
	var ids: Array = s.combos.map(func(c): return c.id)
	ok(ids.has("riposte") and not ids.has("twin_fang") and not ids.has("colossus"), "a sword knows sword combos only")
	for c in Db.combos:
		ok(c.seq.size() >= 2 and c.seq.all(func(x): return DuelSim.DIRS.has(x)), "%s is a valid sequence" % c.id)
		for other in Db.combos:
			ok(other.id == c.id or other.seq != c.seq, "%s and %s differ" % [c.id, other.id])
	ok(Db.combos.size() >= 12 and Db.combos.size() <= 20, "twelve to twenty combos")
	# discovery
	Game.new_game("#123456")
	var before: int = Game.profile.combos.size()
	ok(Game.profile.combos.has("double_slash"), "Double Slash is known from the start")
	ok(Game.use_combo("armor_splitter") and not Game.use_combo("armor_splitter"), "a combo is discovered once")
	ok(Game.profile.combos.size() == before + 1 and int(Game.profile.combo_uses.armor_splitter) == 2, "uses are counted")
	# timed block
	s = _find("ashen_sentinel", func(a): return not a.unblockable)
	to_impact(s, 0.1)
	var stam: float = s.pl.stamina
	var hp2: float = s.pl.hp
	s.input_block(true)
	run_for(s, 0.2)
	ok(int(s.stats.get("perfect_blocks", 0)) == 1 and s.pl.stamina >= stam and s.pl.hp == hp2, "a block raised at the last instant costs nothing")
	# roll: a second tap on the same side
	s = mk("ashen_sentinel")
	var st0: float = s.pl.stamina
	s.input_dodge(1); run_for(s, 0.1); s.input_dodge(1)
	ok(s.p_roll and int(s.stats.get("rolls", 0)) == 1 and is_equal_approx(st0 - s.pl.stamina, DuelSim.DODGE_COST + DuelSim.ROLL_EXTRA_COST) or s.pl.stamina > st0 - 23.0 and s.p_roll, "a second tap turns the sidestep into a roll")
	run_for(s, 0.6)
	ok(s.p_state == DuelSim.P.DODGE, "a roll lasts longer than a sidestep")
	run_for(s, 0.4)
	ok(s.p_state == DuelSim.P.FREE, "and ends")
	s = mk("ashen_sentinel")
	s.input_dodge(1); run_for(s, 0.1); s.input_dodge(-1)
	ok(not s.p_roll, "the other side does not roll")
	# the first lesson: open until told to fight, then one plain cut, and nobody is hurt
	s = mk("ashen_sentinel", 7, {}, {"lesson": true})
	run_for(s, 5.0)
	ok(s.b_state == DuelSim.B.RECOVER, "the lesson foe starts open")
	s.lesson_fights = true
	s.b_t = 0.5
	var seen := {}
	s.ev.connect(func(n, d): if n == &"boss_combo": seen[d.id] = true)
	run_for(s, 25.0)
	ok(seen.size() == 1 and s.pl.hp == s.pl.max_hp and not s.over, "then it throws one plain cut and nobody is hurt")
	# guardian traits
	s = mk("hollow_executioner")
	ok(s.trait_v("marks") == 3.0 and mk("ashen_sentinel").trait_v("marks") == 0.0, "traits come from data")
	var dealt: Array = []
	s.ev.connect(func(n, d): if n == &"player_hurt": dealt.append(d.dmg))
	s.pl.max_hp = 1.0e6; s.pl.hp = 1.0e6
	for i in 400:
		run_for(s, 0.5)
		if dealt.size() >= 4:
			break
	ok(dealt.size() >= 4 and s.marks <= 3, "the Executioner marks each wound")
	s = mk("cathedral_beast")
	var sp0: float = s.speed()
	s.b_hp = s.b_hp_max * 0.4
	ok(s.speed() > sp0 * 1.1, "the Beast quickens as it bleeds")
	# exploits found in review
	s = mk("ashen_sentinel"); hits.clear()
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	s.b_state = DuelSim.B.RECOVER; s.b_t = 30.0
	for d in ["L", "R", "L", "R"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 4 and hits[1].named == "Double Slash" and hits[2].named == "" and hits[3].named == "Double Slash", "a finished combo cannot be cashed in again from the same cuts")
	ok(hits[3].dmg / hits[2].dmg < (hits[1].dmg / hits[0].dmg) * 0.95, "the same combo twice running loses most of its weight")
	s = _find("ashen_sentinel", func(a): return not a.unblockable)
	to_impact(s, 0.3)
	s.input_block(true); run_for(s, 0.05); s.input_block(false); run_for(s, 0.1)
	s.input_block(true)
	run_for(s, 0.3)
	ok(int(s.stats.get("perfect_blocks", 0)) == 0 and s.stats.blocks == 1, "fluttering the shield does not earn a timed block")
	s = mk("ashen_sentinel")
	s.input_dodge(1); run_for(s, 0.05); s.input_dodge(1)
	var st_roll: float = s.pl.stamina
	s.input_dodge(1); s.input_dodge(-1)
	run_for(s, 0.84)
	ok(s.pl.stamina >= st_roll and s.p_state == DuelSim.P.DODGE, "nothing chains or buffers out of a roll")
	run_for(s, 0.3)
	ok(s.p_state == DuelSim.P.FREE, "the roll ends with the knight free and exposed")
	# training ground
	s = mk("ashen_sentinel", 7, {}, {"training": true})
	hits.clear()
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	run_for(s, 20.0)
	ok(s.b_state == DuelSim.B.RECOVER and s.pl.hp == s.pl.max_hp and not s.over, "the training foe only stands open")
	for d in ["L", "R"]:
		s.input_swipe(d); run_for(s, 0.4)
	ok(hits.size() == 2 and hits[1].named == "Double Slash" and not s.over, "combos land in training and nothing dies")
	run_for(s, 2.0)
	ok(s.p_hist.is_empty(), "a pause in training starts the sequence over")

# ------------------------------------------------------------------ seams, drain, revival
func t_seams() -> void:
	var s := mk("ashen_sentinel")
	s.b_state = DuelSim.B.RECOVER; s.b_t = 9.0
	s._next_rift()
	ok(s.rift_dir != "", "an opening shows a seam")
	var hits: Array = []
	s.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	var first: String = s.rift_dir
	var off := "L" if first != "L" else "R"
	s.input_swipe(off); run_for(s, 0.3)
	ok(s.rift_dir == first, "an off-seam cut leaves the seam where it is")
	s.input_swipe(first); run_for(s, 0.3)
	ok(hits.size() == 2 and hits[1].rift and not hits[0].rift, "cutting along the seam is recognised")
	ok(hits[1].dmg > hits[0].dmg * 1.5, "a seam cut hits much harder")
	ok(s.rift_dir != first and s.rift_dir != "", "the seam moves after it is cut")
	run_for(s, 9.5)
	ok(s.rift_dir == "", "the seam closes with the opening")
	# reading seams beats mashing: same fight, with and without following them
	var a := mk("ashen_sentinel", 5); var ba := DuelBot.new(a, DuelBot.Style.SKILLED, 5); run_for(a, 600.0, ba)
	var b := mk("ashen_sentinel", 5); var bb := DuelBot.new(b, DuelBot.Style.SLOPPY, 5); bb.rng.seed = 5; run_for(b, 600.0, bb)
	ok(a.stats.rifts > 5, "the skilled bot follows seams (%d)" % a.stats.rifts)

func t_drain() -> void:
	var s := _find("soul_eater", func(a): return a.get("drain", false))
	ok(s != null, "found a draining attack")
	s.b_hp = s.b_hp_max * 0.5
	var hp := s.b_hp
	s.pl.stamina = s.pl.max_stamina      # the search may already have let earlier grasps land
	var st: float = s.pl.stamina
	to_impact(s, 0.0); s.tick(1.0 / 60.0)
	ok(s.b_hp > hp, "a landed grasp feeds the eater")
	ok(s.pl.stamina < st - 20.0, "and empties your stamina")
	s = _find("soul_eater", func(a): return a.get("drain", false))
	s.b_hp = s.b_hp_max * 0.5
	hp = s.b_hp
	to_impact(s, 0.06)
	s.input_swipe(DuelSim.parry_dir_for(s.b_attack.dir))
	run_for(s, 0.1)
	ok(s.b_hp == hp, "a parried grasp feeds nothing")

func t_revive() -> void:
	var s := mk("devourer")
	var seen: Array = []
	s.ev.connect(func(n, d): if n == &"phase_change": seen.append(d))
	s.pl.attack = 999999.0
	for i in 3:
		s.b_state = DuelSim.B.RECOVER; s.b_t = 9.0
		s.input_swipe(["L", "R", "U"][i]); run_for(s, 0.4)
		if i == 1:
			ok(not s.over and s.b_state == DuelSim.B.SHIFT, "at zero it does not die")
			ok(is_equal_approx(s.b_hp, s.b_hp_max * 0.45), "it rises with health restored")
			ok(seen.size() == 2 and seen[1].revive, "the revival is announced")
		run_for(s, 3.0)
	ok(s.b_state == DuelSim.B.DEAD, "the second death is final")

# ------------------------------------------------------------------ whole fights
func fight(foe: String, style: int, profile: Dictionary, seed_value: int, opts: Dictionary = {}) -> DuelSim:
	var s := mk(foe, seed_value, profile, opts)
	var bot := DuelBot.new(s, style, seed_value)
	run_for(s, 600.0, bot)
	return s

func t_bots() -> void:
	var tiers := {"hollow_soldier": 0, "ashen_sentinel": 0, "pale_huntsman": 1, "hollow_executioner": 1, "crimson_widow": 2,
		"cathedral_beast": 3, "gravewarden": 4, "cinder_whelp": 4, "cinder_wyrm": 5, "rimewyrm": 5, "frostbound_king": 5,
		"soul_eater": 6, "devourer": 6, "forgotten_monarch": 6,
		"gate_colossus": 0, "pike_sergeant": 0, "veil_dancer": 1, "maulbeast": 1, "bell_ringer": 2, "tomb_mummer": 3, "frost_drake": 5, "the_unburied": 6, "herald": 6}
	for foe in tiers:
		var s := fight(foe, DuelBot.Style.SKILLED, geared(tiers[foe]), 11)
		ok(s.b_state == DuelSim.B.DEAD, "skilled play beats %s" % foe)
		print("    %-20s skilled: %5.1fs  taken %3d  parries %d/%d  dodges %d" % [foe, s.time, int(s.stats.taken), s.stats.perfect_parries, s.stats.parries, s.stats.dodges])
		ok(s.time > 25.0 or not Db.foes[foe].boss, "%s is not trivially short (%.0fs)" % [foe, s.time])
		ok(s.time < 300.0, "%s is not a slog (%.0fs)" % [foe, s.time])
		var sp := fight(foe, DuelBot.Style.SPAM, geared(tiers[foe]), 11)
		ok(sp.p_state == DuelSim.P.DEAD, "swipe-spam loses to %s" % foe)
		if Db.foes[foe].boss:
			var wins := 0
			for sd in 6:
				if fight(foe, DuelBot.Style.SLOPPY, geared(tiers[foe]), 20 + sd).b_state == DuelSim.B.DEAD:
					wins += 1
			print("    %-20s sloppy-timing win rate: %d/6" % [foe, wins])
			var tw := 0
			for sd in 4:
				if fight(foe, DuelBot.Style.TURTLE, geared(tiers[foe]), 40 + sd).b_state == DuelSim.B.DEAD:
					tw += 1
			print("    %-20s turtle win rate: %d/4" % [foe, tw])
	# NG+ is harder but still beatable by skilled play
	var ng := fight("ashen_sentinel", DuelBot.Style.SKILLED, geared(6), 5, {"ng": 2})
	ok(ng.b_state == DuelSim.B.DEAD and ng.b_hp_max > float(Db.foes.ashen_sentinel.hp) * 2.0, "NG+ scales and stays winnable")
	# determinism
	var a := fight("crimson_widow", DuelBot.Style.SLOPPY, geared(2), 99)
	var b := fight("crimson_widow", DuelBot.Style.SLOPPY, geared(2), 99)
	ok(is_equal_approx(a.time, b.time) and is_equal_approx(a.pl.hp, b.pl.hp), "simulation is deterministic per seed")

# ------------------------------------------------------------------ progression
func t_progression() -> void:
	Game.new_game()
	var base := Game.stats()
	ok(Game.grant_xp(Stats.xp_for_level(1)) == 1 and Game.profile.level == 2, "level up")
	ok(Game.profile.attr_points == 2, "attribute points granted")
	ok(Game.spend_attr("health") and Game.stats().max_hp > base.max_hp, "spend attribute")
	Game.profile.gold = 5000; Game.profile.shards = 50
	ok(Game.buy("w_knight_sword") and Game.owns("w_knight_sword"), "buy item")
	ok(not Game.buy("w_knight_sword"), "cannot buy twice")
	ok(not Game.buy("w_monarch"), "boss loot is not for sale")
	Game.equip("w_knight_sword")
	var s1 := Game.stats()
	ok(s1.attack > base.attack, "better weapon raises attack")
	ok(Game.upgrade("w_knight_sword") and Game.stats().attack > s1.attack, "blacksmith upgrade")
	Game.add_material("m_iron", 4)       # the ore steps on the way to the cap ask for the weapon's material and a guardian core
	Game.add_material("m_core", 1)
	for i in 10:
		Game.upgrade("w_knight_sword")
	ok(Game.upgrade_level("w_knight_sword") == Stats.MAX_UPGRADE, "upgrade cap")
	Game.grant_item("w_ashen_great")
	Game.equip("w_ashen_great")
	ok(Game.profile.equipped.shield == null, "two-handed weapon removes shield")
	ok(Game.stats().swing_time > s1.swing_time, "greatsword swings slower")
	Game.equip("s_plank")
	ok(not Db.classes[Db.item(Game.profile.equipped.weapon).cls].two_handed, "shield forces a one-handed weapon")
	# mastery
	Game.start_run("courtyard")
	var pts: int = Game.profile.attr_points
	for i in 4:
		Game.on_victory("hollow_soldier", 50.0)
	ok(Game.profile.mastered.size() > 0 and Game.profile.attr_points > pts, "equipment mastery grants a point")
	var res := Game.on_victory("ashen_sentinel", 50.0)
	ok(Game.owns("w_ashen_great") and res.gold > 0, "boss first-kill loot")

func t_endings() -> void:
	Game.new_game("#123456")
	var by := {}
	for r in Db.regions:
		by[r.id] = r
	ok(by.throne.requires == "citadel" and by.citadel.requires == "crypt" and by.roost.get("optional", false) and by.deep.get("optional", false), "the Roost and the Deep are side roads")
	Game.profile.cleared = ["courtyard", "blackwood", "cathedral", "crypt", "citadel", "throne"]
	ok(Game.road_complete() and not Game.can_divide_crown(), "the main road alone finishes the game but cannot divide the Crown")
	Game.profile.cleared.append("roost")
	Game.profile.defeated["devourer"] = 1
	ok(not Game.can_divide_crown(), "the side roads alone are not enough without the records")
	for i in Game.LORE_FOR_DIVIDE:
		Game.profile.lore.append(Db.lore[i].id)
	ok(Game.can_divide_crown(), "the side roads and thirty records earn the third ending")
	Game.choose_ending("cities"); Game.choose_ending("cities")
	ok(Game.profile.endings == ["cities"] and Game.profile.flags.last_ending == "cities", "the ending is recorded once")

func t_save() -> void:
	Game.new_game("#123456")
	Game.profile.gold = 777
	Game.grant_item("w_monarch")
	Game.profile.upgrades["w_monarch"] = 3
	ok(Game.save(), "save writes")
	Game.profile = {}
	ok(Game.load_game(), "load reads")
	ok(Game.profile.gold == 777 and Game.owns("w_monarch") and Game.profile.heraldry == "#123456", "round trip")
	ok(typeof(Game.profile.gold) == TYPE_INT and typeof(Game.profile.upgrades["w_monarch"]) == TYPE_INT, "integers survive JSON")
	# corrupt main save → falls back to backup
	Game.profile.gold = 778
	Game.save()
	var f := FileAccess.open(Game.save_dir_override + "/save.json", FileAccess.WRITE)
	f.store_string("{ this is not json")
	f.close()
	Game.profile = {}
	ok(Game.load_game() and Game.profile.gold == 777, "corrupt save recovers from backup")
	# old save missing fields migrates
	f = FileAccess.open(Game.save_dir_override + "/save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"attrs": {"health": 9}, "equipped": {"weapon": "w_rusted_sword"}, "level": 4}))
	f.close()
	ok(Game.load_game() and Game.profile.level == 4 and Game.profile.attrs.strength == 5 and Game.profile.has("flags"), "old saves migrate")
	ok(Game.stats().max_hp > 0.0, "migrated profile computes stats")

func t_runs() -> void:
	Game.new_game()
	ok(Game.region_unlocked("courtyard") and not Game.region_unlocked("blackwood"), "region gating")
	Game.start_run("courtyard")
	var steps := 0
	var levered := false
	while true:
		var opts := Game.stage_options()
		ok(opts.size() >= 1, "stage has an option")
		var o: Dictionary = opts[0]
		match o.type:
			"treasure":
				var got := Game.open_treasure(o)
				ok(got.gold > 0, "treasure pays")
			"lever":
				Game.pull_lever(o); levered = true
			"shrine":
				Game.run.hp = 10.0
				Game.rest_at_shrine()
				ok(Game.run.hp > 10.0, "shrine heals")
			"fight", "boss":
				Game.on_victory(o.foe, 80.0)
		steps += 1
		if not Game.advance_stage():
			break
	ok(steps == 7 and levered, "walked the courtyard")
	ok(Game.complete_region() and Game.region_unlocked("blackwood"), "clearing unlocks the next region")
	ok(Game.shortcut_open("courtyard"), "shortcut stays open")
	# pooled stops: stable within a run, varied across runs
	var seen := {}
	for i in 40:
		Game.start_run("courtyard")
		Game.run.stage = 4
		var first: String = Game.stage_options()[0].foe
		ok(Game.stage_options()[0].foe == first, "pooled foe is stable within a run") if i == 0 else null
		seen[first] = true
	ok(seen.size() == 2, "pooled stops vary between runs (%s)" % str(seen.keys()))
	Game.start_run("courtyard", true)
	ok(Game.run.stage == 4, "shortcut skips ahead")
	var gold: int = Game.profile.gold
	var xp_level: int = Game.profile.level
	Game.on_death()
	ok(Game.run.is_empty() and Game.profile.gold == gold and Game.profile.level == xp_level and Game.profile.deaths == 1, "death keeps progression, resets the route")
	for r in Db.regions:
		if not Game.profile.cleared.has(r.id):
			Game.profile.cleared.append(r.id)
	ok(Game.road_complete(), "all regions cleared")
	var inv: int = Game.profile.inventory.size()
	Game.start_ng_plus(true)
	ok(Game.profile.ng == 1 and Game.profile.cleared.is_empty() and Game.profile.inventory.size() == inv, "NG+ keeps gear, resets the world")

# ------------------------------------------------------------------ records and tasks
func t_lore_quests() -> void:
	Game.new_game("#123456")
	var ids := {}
	var places := true
	for l in Db.lore:
		ids[l.id] = true
		var st: int = int(l.stage)
		places = places and Db.region_by_id.has(l.region) and st >= 0 and st < Db.region_by_id.get(l.region, {"stages": []}).stages.size()
		places = places and str(l.title) != "" and str(l.text) != ""
	ok(Db.lore.size() == 50 and ids.size() == 50 and Db.lore_by_id.size() == 50, "fifty records with unique ids")
	ok(places, "every record sits at a real stage of a real region")
	var first: Dictionary = Db.lore[0]
	var got := Game.find_lore(first.region, int(first.stage))
	ok(got.size() >= 1 and got.has(first) and Game.profile.lore.has(first.id), "arriving at a stage finds its record")
	var held: int = Game.profile.lore.size()
	ok(Game.find_lore(first.region, int(first.stage)).is_empty() and Game.profile.lore.size() == held, "a record is found only once")
	Game.profile = {}
	ok(Game.load_game() and Game.profile.lore.has(first.id), "found records are saved")
	var old := Game.default_profile()
	old.erase("lore"); old.erase("quests_done")
	old = Game._migrate(old)
	ok(old.lore == [] and old.quests_done == [], "older saves gain the record and task lists")
	# tasks
	ok(Db.quests.size() == 8 and Db.quest_by_id.size() == 8, "eight tasks with unique ids")
	var refs := true
	for q in Db.quests:
		for k in q.need:
			refs = refs and k in ["defeated", "cleared", "lore", "combos"]
		for f in q.need.get("defeated", []):
			refs = refs and Db.foes.has(f)
		for r in q.need.get("cleared", []):
			refs = refs and Db.region_by_id.has(r)
		refs = refs and int(q.need.get("lore", 0)) <= Db.lore.size() and int(q.need.get("combos", 0)) <= Db.combos.size()
		refs = refs and not q.need.is_empty() and not q.reward.is_empty()
		for k in q.reward:
			refs = refs and k in ["gold", "shards", "item"]
		if q.reward.has("item"):
			refs = refs and Db.items.has(q.reward.item)
	ok(refs, "task needs and rewards point at real foes, regions and items")
	for q in Db.quests:
		Game.new_game("#123456")
		ok(not Game.quest_ready(q.id) and not Game.claim_quest(q.id), "%s is not ready on a new profile" % q.id)
		ok(Game.quest_progress(q.id).begins_with("0 / "), "%s reports progress (%s)" % [q.id, Game.quest_progress(q.id)])
		for f in q.need.get("defeated", []):
			Game.profile.defeated[f] = 1
		for r in q.need.get("cleared", []):
			Game.profile.cleared.append(r)
		for i in int(q.need.get("lore", 0)):
			Game.profile.lore.append(Db.lore[i].id)
		for c in Db.combos:
			if Game.profile.combos.size() < int(q.need.get("combos", 0)) and not Game.profile.combos.has(c.id):
				Game.profile.combos.append(c.id)
		ok(Game.quest_ready(q.id), "%s becomes ready when its need is met" % q.id)
		var gold: int = Game.profile.gold
		var shards: int = Game.profile.shards
		ok(Game.claim_quest(q.id), "%s can be claimed" % q.id)
		var paid: bool = Game.profile.gold == gold + int(q.reward.get("gold", 0)) and Game.profile.shards == shards + int(q.reward.get("shards", 0))
		if q.reward.has("item"):
			paid = paid and Game.owns(q.reward.item)
		ok(paid and Game.profile.quests_done == [q.id] and Game.quest_progress(q.id) == "Done", "%s pays its reward" % q.id)
		ok(not Game.claim_quest(q.id) and Game.profile.gold == gold + int(q.reward.get("gold", 0)) and Game.profile.quests_done.size() == 1, "%s pays only once" % q.id)
	# the third ending needs the record
	Game.new_game("#123456")
	Game.profile.cleared.append("roost")
	Game.profile.defeated["devourer"] = 1
	for i in 29:
		Game.profile.lore.append(Db.lore[i].id)
	ok(not Game.can_divide_crown(), "twenty-nine records cannot divide the Crown")
	Game.profile.lore.append(Db.lore[29].id)
	ok(Game.can_divide_crown(), "thirty records can")

# ------------------------------------------------------------------ companions and who may speak
func t_companion() -> void:
	var saved_profile: Dictionary = Game.profile
	var had_chatter: bool = Game.settings.has("chatter")
	var old_chatter = Game.settings.get("chatter", true)
	Game.settings["chatter"] = true
	Game.profile = Game.default_profile()
	Companion.leave_combat()
	Companion.reset_cooldown()
	var d: Dictionary = Story.data
	var c: Dictionary = d.companion
	# every id the Companion can ask for exists, is text only, and belongs to a real place or foe
	var ids: Array = [Companion.discovery_id()]
	var placed := true
	for r: String in c.stage:
		placed = placed and Db.region_by_id.has(r)
		for st: String in c.stage[r]:
			placed = placed and int(st) >= 0 and int(st) < 7
			ids.append_array(c.stage[r][st])
	for f: String in c.boss:
		placed = placed and Db.foes.has(f) and bool(Db.foes[f].boss)
		for k: String in ["approach", "fallback", "victory"]:
			ids.append_array(c.boss[f][k])
	for t: Dictionary in c.topics:
		ids.append(t.id)
	var exist := true
	var unrecorded := true
	var witness_lines := 0
	for id: String in ids:
		exist = exist and Story.has_scene(id)
		for lid: String in d.scenes.get(id, {}).get("lines", []):
			exist = exist and d.lines.has(lid)
			if str(d.lines[lid].speaker) == "witness":
				witness_lines += 1
				# a Witness line is either marked text-only or has a take on disk: never a claimed take that is missing
				unrecorded = unrecorded and (d.lines[lid].get("recorded", true) == false or FileAccess.file_exists("res://assets/audio/vo/%s.ogg" % lid))
	ok(exist, "every scene and line the Companion refers to exists")
	ok(placed, "companion scenes sit at real stages and real guardians")
	ok(unrecorded and witness_lines >= 60, "every Witness line is either recorded on disk or marked text-only (%d)" % witness_lines)
	# and the other way: a take on disk is never hidden behind a text-only mark (PT03: the Archivist's two Knox lines were
	# recorded but the dialogue data was not generated again, so the Sentinel's memory played as subtitles alone)
	var hidden: Array = []
	for lid: String in d.lines:
		if d.lines[lid].get("recorded", true) == false:
			for suf: String in ["", "_m", "_f"]:
				if FileAccess.file_exists("res://assets/audio/vo/%s%s.ogg" % [lid, suf]):
					hidden.append(lid + suf)
	ok(hidden.is_empty(), "no recorded take is marked text-only %s" % str(hidden))
	for r in Db.regions:
		var b: Dictionary = c.boss.get(str(r.stages[6].options[0].foe), {})
		ok(c.stage.has(r.id) and c.stage[r.id].size() >= 3 and not b.get("approach", []).is_empty() and not b.get("victory", []).is_empty(), "%s has Witness remarks, a boss approach and a victory line" % r.id)
	ok(c.topics.size() >= 10, "at least ten sanctuary conversations")
	# who may speak
	var silent := true
	var few := true
	for f: String in Db.foes:
		var cat := Companion.speech(f)
		var key := str(d.foe_voice.get(f, f))
		var n := 0
		for lid: String in d.lines:
			if str(d.lines[lid].speaker) in [f, key]:
				n += 1
		if cat == "A":
			silent = silent and n == 0 and Companion.voice_key(f) == "" and not d.foe_voice.has(f)
		elif cat == "B":
			few = few and n <= 4
	ok(silent, "no creature (speech category A) has a line or a voice key")
	ok(few, "category B guardians have at most four lines")
	ok(Companion.speech("cathedral_beast") == "A" and Companion.speech("cinder_wyrm") == "A" and Companion.speech("hollow_soldier") == "A", "beasts, dragons and lesser foes are creatures")
	ok(Companion.speech("ashen_sentinel") == "B" and Companion.speech("forgotten_monarch") == "C" and Companion.speech("devourer") == "D", "guardian categories")
	var chest_id := str(Story.data.get("companion", {}).get("chest", {}).get("courtyard", ""))
	ok(Story.has_scene(chest_id) and Companion.speakers(chest_id) == ["witness"] and not bool(Story.data.scenes[chest_id].get("once", true)), "the Courtyard's first chest has the Witness's remark (heard once, through profile.heard)")
	# a later meeting has a retry line, but it is the Witness's: the Sentinel itself says nothing more than before
	var retry_ok := not Story.has_scene("sentinel_retry") or Companion.speakers("sentinel_retry") == ["witness"]
	ok(retry_ok and not Story.has_scene("sentinel_intro") and not Story.has_scene("sentinel_death"), "the Sentinel says nothing (owner, 2026-11-30); its retry line is the Witness's")
	# silent until found
	var quiet := true
	for id: String in Companion.pick_stage("courtyard", 0) + Companion.pick_boss_approach("ashen_sentinel") + Companion.pick_victory("ashen_sentinel") + Companion.pick_boss_approach("cathedral_beast"):
		quiet = quiet and not Companion.speakers(id).has("witness")
	ok(quiet and not Companion.witness_found(), "the Witness says nothing before it is found")
	ok(Companion.pick_stage("courtyard", 0) == ["courtyard_0"], "Lyra still speaks at the first stop")
	ok(Companion.pick_boss_approach("cathedral_beast") == ["beast_intro"], "without the Witness, Lyra sets the scene for a silent foe")
	ok(Companion.sanctuary_topics().is_empty(), "no Witness conversations before it is found")
	ok(Companion.pick_stage("courtyard", 1) == [Companion.discovery_id()], "the Witness is found at the second Courtyard stop")
	ok(Companion.pick_stage("crypt", 3) == [Companion.discovery_id()], "an older save finds it at the next stop")
	Companion.mark_heard(Companion.discovery_id())
	ok(Companion.witness_found() and not Companion.pick_stage("courtyard", 1).has("courtyard_1") and not Companion.pick_stage("courtyard", 1).has(Companion.discovery_id()),
		"found once; Lyra's remark on the fallen plate is not made at the stop, where the body is out of sight")
	ok(Companion.fallen_scene("courtyard") == "courtyard_1" and Companion.fallen_scene("crypt") == "", "she says it over the first body the Courtyard leaves lying")
	# nothing repeats
	var first := Companion.pick_stage("blackwood", 0)
	ok(first == ["w_blackwood_approach"], "the Witness remarks on the Blackwood")
	for id: String in first:
		Companion.mark_heard(id)
	Game.profile.deaths += 1
	ok(Companion.pick_stage("blackwood", 0).is_empty(), "a heard remark is not replayed, death or no death")
	var before := Companion.pick_boss_approach("cathedral_beast")
	ok(before == ["w_beast_approach"], "the Witness sets the scene before the Beast")
	Companion.mark_heard(before[0])
	ok(Companion.pick_boss_approach("cathedral_beast").is_empty(), "the boss approach is heard once, with no fallback after it")
	ok(Companion.pick_victory("cathedral_beast") == ["beast_death", "w_beast_victory"], "after the Beast: Lyra's discovery, then the Witness")
	# cooldown: unprompted remarks wait, prompted and essential ones do not
	Companion.note_spoken()
	ok(Companion.pick_stage("blackwood", 2).is_empty() and not Companion.pick_victory("ashen_sentinel").is_empty(), "the cooldown holds unprompted remarks only")
	Companion.reset_cooldown()
	ok(Companion.pick_stage("blackwood", 2) == ["w_blackwood_briars"], "after the cooldown the landmark remark is offered")
	# chatter off: only essential lines remain
	Game.settings["chatter"] = false
	ok(Companion.pick_stage("blackwood", 2).is_empty() and Companion.pick_victory("ashen_sentinel").is_empty() and Companion.pick_boss_approach("ashen_sentinel").is_empty(), "chatter off silences remarks, approaches and victory lines")
	ok(Companion.pick_boss_approach("cinder_wyrm") == ["w_wyrm_approach"] and Companion.pick_victory("cathedral_beast") == ["beast_death"], "chatter off keeps essential scenes")
	Game.profile.flags.erase(Companion.FOUND_FLAG)
	Game.profile.heard.erase(Companion.discovery_id())
	ok(Companion.pick_stage("courtyard", 1) == [Companion.discovery_id()], "chatter off does not hide the discovery")
	Companion.mark_heard(Companion.discovery_id())
	Game.settings["chatter"] = true
	# never during a fight
	Companion.enter_combat(self)
	ok(Companion.pick_stage("blackwood", 2).is_empty() and Companion.pick_boss_approach("cinder_wyrm").is_empty() and Companion.pick_victory("ashen_sentinel").is_empty(), "nothing is said during combat")
	Companion.leave_combat()
	# sanctuary topics and the archive
	var topics := Companion.sanctuary_topics()
	ok(topics.size() >= 4 and topics.size() < c.topics.size() and not topics[0].heard, "early topics are open; later ones wait for their region")
	Companion.mark_heard(str(topics[0].id))
	var again := Companion.sanctuary_topics()
	ok(again.size() == topics.size() and again[-1].id == topics[0].id and again[-1].heard, "a heard topic stays available, after the unheard ones")
	Game.profile.cleared = ["courtyard", "blackwood", "cathedral", "crypt", "roost", "citadel", "deep"]
	ok(Companion.sanctuary_topics().size() == c.topics.size(), "every topic opens by the end")
	var arc := Companion.archive()
	var titled := true
	for e: Dictionary in arc:
		titled = titled and str(e.title) != "" and not e.lines.is_empty()
	ok(arc.size() == Game.profile.heard.size() and arc.size() >= 4 and titled and arc[0].id == "w_blackwood_approach", "the archive lists everything heard, titled, in order")
	ok(Game.default_profile().has("heard"), "new profiles track what has been heard")
	Game.profile = saved_profile
	if had_chatter:
		Game.settings["chatter"] = old_chatter
	else:
		Game.settings.erase("chatter")

# ------------------------------------------------------------------ inventory, mastery, settings
func t_inventory_settings() -> void:
	var saved_profile: Dictionary = Game.profile
	var saved_settings: Dictionary = Game.settings.duplicate(true)
	Game.new_game("#123456")
	for id in ["w_knight_sword", "w_ashen_great", "w_headsman", "w_twin_fangs", "s_tower", "a_ash_chest", "a_black_helm", "r_ember"]:
		Game.grant_item(id)
	# --- rarity: every item maps onto one of the five shown ranks, in order
	var names := {}
	for it in Db.item_list:
		ok(Game.RARITY_TIERS.has(it.rarity), "%s has a known rarity" % it.id)
		names[Game.rarity_name(it)] = Game.rarity_pips(it)
		ok(Game.rarity_pips(it) == Db.rarity_rank(it) + 1, "%s pips follow its rank" % it.id)
	ok(names == {"Common": 1, "Uncommon": 2, "Rare": 3, "Legendary": 4, "Relic": 5}, "five named ranks cover the data (%s)" % str(names))
	# --- comparison: every delta is exactly Stats.compute on a copy with the item on
	var before := JSON.stringify(Game.profile)
	for id: String in Game.profile.inventory:
		var it: Dictionary = Db.item(id)
		var trial: Dictionary = Game.profile.duplicate(true)
		trial.equipped[it.slot] = id
		if it.slot == "weapon" and Db.classes[it.cls].two_handed:
			trial.equipped.shield = null
		var now := Game.stats()
		var then := Stats.compute(trial, Db.items, Db.classes)
		var good := true
		for r in Game.compare(id):
			if r.key == "element":
				good = good and r.then_text == (str(then.element).capitalize() if then.element != null else "None")
				continue
			var k: float = 100.0 if r.key in ["block_eff", "mitigation"] else 1.0
			var d: float = (float(then[r.key]) - float(now[r.key])) * k
			var lower_better: bool = r.key in ["swing_time", "swing_cost", "shield_regen"]
			var want := 0 if is_zero_approx(d) else (1 if (d > 0.0) != lower_better else -1)
			good = good and is_equal_approx(float(r.delta), d) and int(r.better) == want
		ok(good, "comparison for %s matches Stats.compute" % id)
	ok(JSON.stringify(Game.profile) == before, "comparing changes nothing")
	var rows := Game.compare("w_ashen_great")
	ok(rows[0].key == "attack" and int(rows[0].better) == 1 and float(rows[0].delta) > 0.0, "a stronger blade shows damage up")
	var swing: Dictionary = rows.filter(func(r): return r.key == "swing_time")[0]
	ok(int(swing.better) == -1 and float(swing.delta) > 0.0, "a slower swing is marked worse though the number rises")
	ok(rows[-1].then_text == "Fire" and rows[-1].now_text == "None", "element is shown")
	# --- favourites and selling
	ok(Game.sell_block("w_rusted_sword") == "Equipped" and not Game.sell("w_rusted_sword"), "equipped items cannot be sold")
	ok(Game.toggle_favourite("w_headsman") and Game.is_favourite("w_headsman"), "favourite set")
	var gold: int = Game.profile.gold
	ok(Game.sell_block("w_headsman") == "Favourite" and not Game.sell("w_headsman") and Game.owns("w_headsman") and Game.profile.gold == gold, "a favourite cannot be sold")
	ok(not Game.toggle_favourite("w_headsman") and Game.sell_block("w_headsman") == "", "unmarking frees it")
	Game.profile.upgrades["w_headsman"] = 2
	ok(Game.sell("w_headsman") and not Game.owns("w_headsman") and Game.profile.gold == gold + Game.sell_price("w_headsman") and not Game.profile.upgrades.has("w_headsman"), "selling pays and removes")
	ok(Game.sell_price("w_knight_sword") > 0 and Game.sell_price("w_knight_sword") < int(Db.item("w_knight_sword").price), "sells for less than it costs")
	ok(not Game.sell("w_nothing"), "cannot sell what is not held")
	Game.equip("w_ashen_great")
	Game.sell("w_knight_sword")
	ok(Game.sell_block("w_rusted_sword") != "" and not Game.sell("w_rusted_sword"), "the last one-handed blade is kept")
	Game.equip("w_rusted_sword")
	Game.save()
	Game.toggle_favourite("s_tower")
	Game.set_sort("rarity")
	Game.profile = {}
	ok(Game.load_game() and Game.is_favourite("s_tower") and Game.profile.inv_sort == "rarity", "favourites and sort order are kept in the profile")
	# --- sorting
	Game.grant_item("w_knight_sword")
	Game.grant_item("w_dawnline")           # same rarity as the longsword: ties keep acquisition order
	Game.profile.mastery["w_twin_fangs"] = 5
	var weapons := ["weapon"]
	ok(Game.sorted_items(weapons, "damage")[0] == "w_ashen_great" and Game.sorted_items(weapons, "damage")[-1] == "w_dawnline", "damage order")
	var by_r: Array = Game.sorted_items(weapons, "rarity")
	ok(by_r[0] == "w_twin_fangs" and by_r.find("w_knight_sword") < by_r.find("w_dawnline") and by_r[-1] == "w_rusted_sword", "rarity order, ties stable (%s)" % str(by_r))
	ok(Game.sorted_items(weapons, "recent")[0] == "w_dawnline" and Game.sorted_items(weapons, "recent")[-1] == "w_rusted_sword", "newest first")
	ok(Game.sorted_items(weapons, "mastery")[0] == "w_twin_fangs", "mastery order")
	ok(Game.sorted_items(weapons, "equipped")[0] == "w_rusted_sword", "equipped first")
	ok(Game.sorted_items(["chest"], "defence")[0] == "a_ash_chest", "defence order")
	for mode: String in Game.SORTS:
		var a: Array = Game.sorted_items([], mode)
		var sorted_copy: Array = a.duplicate()
		sorted_copy.sort()
		var inv: Array = Game.profile.inventory.duplicate()
		inv.sort()
		ok(a == Game.sorted_items([], mode) and sorted_copy == inv, "%s sort is repeatable and loses nothing" % mode)
	ok(Game.sorted_items() == Game.sorted_items([], "rarity"), "the stored sort is the default")
	# --- mastery marks
	Game.new_game("#123456")
	var sword: Dictionary = Db.item("w_rusted_sword")
	ok(Game.mastery_threshold(sword, 1) < Game.mastery_threshold(sword, 2) and Game.mastery_threshold(sword, 2) < Game.mastery_threshold(sword, 3) and Game.mastery_threshold(sword, 3) == Stats.mastery_needed(sword), "three rising marks ending at mastery")
	for it in Db.item_list:
		ok(Game.mastery_threshold(it, 1) >= 1 and Game.mastery_threshold(it, 3) <= 11, "%s mastery stays modest" % it.id)
	ok(Game.mastery_tier("w_rusted_sword") == 0 and Game.item_history("w_rusted_sword").size() == 1, "no marks at first")
	var uses: int = Game.profile.combo_uses.size()
	Game.on_victory("ashen_sentinel", 50.0)        # a guardian counts double: two of three
	ok(Game.mastery_tier("w_rusted_sword") == 2 and Game.item_history("w_rusted_sword").size() == 2, "mark I reveals more history")
	var taught: String = Game.profile.mastery_taught.get("w_rusted_sword", "")
	ok(taught == "riposte" and Game.profile.combos.has("riposte") and Game.profile.combo_uses.size() == uses and Game.technique_source("riposte") == "w_rusted_sword", "mark II teaches a sword technique without counting a use (%s)" % taught)
	var known: int = Game.profile.combos.size()
	Game.on_victory("ashen_sentinel", 50.0)
	ok(Game.mastery_tier("w_rusted_sword") == 3 and Game.profile.mastered.has("w_rusted_sword") and Game.profile.combos.size() == known, "mark III is mastery; nothing is taught twice")
	Game.new_game("#123456")
	for w in Db.item_list:
		if w.slot == "weapon":
			ok(Game.item_history(w.id).size() == 1, "%s keeps its further history back" % w.id)
			Game.profile.mastered.append(w.id)
			ok(Game.item_history(w.id).size() == 2 and str(Game.item_history(w.id)[1]).length() > 20, "%s has further history" % w.id)
	# --- settings: defaults, round trip, migration
	for k in ["master", "music", "dialogue", "combat", "ambience", "swipe_sens", "haptic_strength", "sub_size", "sub_bg", "reduce_motion", "chatter", "pad_opacity", "hints", "shake", "reduce_flash", "assist", "quality", "fps"]:
		ok(Game.settings.has(k), "setting %s exists" % k)
	for b: String in Sfx.BUSES:
		ok(Game.settings.has(Sfx.BUS_SETTING[b]), "bus %s follows a setting" % b)
	var custom := {"quality": 0, "fps": 30, "master": 0.6, "music": 0.25, "dialogue": 0.9, "combat": 0.35, "ambience": 0.15, "swipe_sens": 1.4,
		"haptic_strength": 0.5, "sub_size": 2, "sub_bg": false, "reduce_motion": true, "chatter": false, "pad_opacity": 0.55, "hints": false, "shake": 0.3, "reduce_flash": true, "assist": true}
	for k in custom:
		Game.settings[k] = custom[k]
	Game.save_settings()
	Game.settings = saved_settings.duplicate(true)
	Game.load_settings()
	var same := true
	for k in custom:
		same = same and typeof(Game.settings[k]) == typeof(custom[k]) and (is_equal_approx(float(Game.settings[k]), float(custom[k])) if custom[k] is float else Game.settings[k] == custom[k])
	ok(same, "every setting survives save and load")
	Game.apply_settings()
	var bus := AudioServer.get_bus_index("Interface")
	ok(is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(0.6)), "master slider sets the Master bus")
	ok(is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.35) + float(Sfx.BUS_TRIM["Interface"])), "interface follows combat effects")
	ok(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Cinematics")), float(Sfx.BUS_TRIM["Cinematics"])), "cinematics follow the master only")
	ok(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")), linear_to_db(0.15) + float(Sfx.BUS_TRIM["Ambience"])), "ambience has its own slider")
	ok(is_equal_approx(Game.haptic_amount(0.8), 0.4) and Game.subtitle_size() == Game.SUB_SIZES[2] and Engine.max_fps == 30, "haptic strength scales; subtitle size and frame cap apply")
	Game.settings.haptic_strength = 0.0
	ok(Game.haptic_amount(1.0) == 0.0, "zero haptic strength is off")
	# the old three-slider file
	Game.settings = saved_settings.duplicate(true)
	var f := FileAccess.open(Game.save_dir_override + "/settings.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"quality": 2, "fps": 120, "music": 0.4, "sfx": 0.7, "voice": 0.2, "haptics": false, "shake": 0.5, "assist": true, "hints": false, "reduce_flash": true, "cine": false, "cine_road": false, "pad_opacity": 0.35}))
	f.close()
	Game.load_settings()
	var st: Dictionary = Game.settings
	ok(is_equal_approx(st.music, 0.4) and is_equal_approx(st.combat, 0.7) and is_equal_approx(st.ambience, 0.7) and is_equal_approx(st.dialogue, 0.2), "old sound and voice sliders carry over")
	ok(is_equal_approx(st.haptic_strength, 0.0) and Game.haptic_amount(1.0) == 0.0, "old haptics-off carries over")
	ok(st.quality == 2 and st.fps == 120 and st.assist and not st.hints and st.reduce_flash and is_equal_approx(st.shake, 0.5) and is_equal_approx(st.pad_opacity, 0.35), "the rest of an old file still loads")
	ok(is_equal_approx(st.master, 1.0) and st.sub_size == 1 and st.sub_bg and st.chatter and not st.reduce_motion and is_equal_approx(st.swipe_sens, 1.0), "new settings take their defaults")
	# --- graphics presets do what they say
	var seen := {"scale": {}, "particles": {}, "lod": {}, "shadow": {}}
	var sun := DirectionalLight3D.new()
	sun.directional_shadow_max_distance = 60.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL      # as Arena's suns are
	add_child(sun)
	for q in 4:
		Game.settings.quality = q
		Game.apply_settings()
		var g: Dictionary = Game.GRAPHICS[q]
		var vp := get_viewport()
		ok(is_equal_approx(vp.scaling_3d_scale, g.scale) and vp.msaa_3d == g.msaa and vp.positional_shadow_atlas_size == g.shadow_atlas and is_equal_approx(vp.mesh_lod_threshold, g.lod) and is_equal_approx(Game.particle_scale(), g.particles), "%s preset is applied" % g.name)
		ok(is_equal_approx(sun.directional_shadow_max_distance, minf(maxf(60.0, g.sun_reach), g.shadow_dist)), "%s preset sets sun shadow distance" % g.name)
		ok(sun.directional_shadow_mode == [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,
			DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][q], "%s preset sets the sun's cascades" % g.name)
		seen.scale[vp.scaling_3d_scale] = true
		seen.particles[Game.particle_scale()] = true
		seen.lod[vp.mesh_lod_threshold] = true
		seen.shadow[vp.positional_shadow_atlas_size] = true
	ok(seen.scale.size() == 2 and seen.particles.size() == 3 and seen.lod.size() == 4 and seen.shadow.size() == 3, "the presets differ: two resolutions, three particle and shadow atlas levels, four model detail levels")
	ok(Game.GRAPHICS.size() == 4 and Game.GRAPHICS[0].name == "Performance" and Game.GRAPHICS[1].name == "Balanced" and Game.GRAPHICS[2].name == "High" and Game.GRAPHICS[3].name == "Ultra",
		"stored quality values keep their meaning; Ultra is added after them")
	# a settings file from before the Balanced default: the quality it holds is kept, whatever it is; no file or no value means Balanced
	for q in 4:
		Game.settings = saved_settings.duplicate(true)
		var qf := FileAccess.open(Game.save_dir_override + "/settings.json", FileAccess.WRITE)
		qf.store_string(JSON.stringify({"quality": q, "fps": 60}))
		qf.close()
		Game.load_settings()
		ok(Game.settings.quality == q, "a saved quality of %d is kept" % q)
	var nf := FileAccess.open(Game.save_dir_override + "/settings.json", FileAccess.WRITE)
	nf.store_string(JSON.stringify({"fps": 60}))
	nf.close()
	Game.settings.quality = 0
	Game.load_settings()
	ok(Game.settings.quality == 1, "a settings file with no quality starts on Balanced")
	ok(Game.GRAPHICS[0].shadow_atlas == 0, "performance turns spot and point shadows off")
	sun.queue_free()
	# every row in the settings screen edits a real setting of the right kind
	for r in SettingsPanel.ROWS:
		if str(r[0]) != "#":
			ok(Game.settings.has(r[0]), "settings row %s is real" % r[0])
	ok(SettingsPanel.legal("privacy").length() > 200 and SettingsPanel.legal("credits").length() > 200, "legal text is present")
	Game.settings = saved_settings
	Game.apply_settings()
	DirAccess.remove_absolute(Game.save_dir_override + "/settings.json")
	Game.profile = saved_profile

func t_save_slots() -> void:
	for n in range(1, Game.SLOT_COUNT + 1):
		Game.delete_slot(n)
	ok(not Game.has_save() and Game.latest_slot() == 0 and Game.free_slot() == 1, "no journeys: nothing to continue, first place free")
	# an old single save, written the way the game wrote it before there were slots, is slot 1
	var f := FileAccess.open(Game.save_dir_override + "/save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"attrs": {"health": 9}, "equipped": {"weapon": "w_rusted_sword"}, "level": 6, "cleared": ["courtyard"], "body": "f"}))
	f.close()
	var old := Game.slot_summary(1)
	ok(Game.has_save() and old.get("level", 0) == 6 and old.get("body", "") == "f" and old.get("chapter_id", "") == "blackwood" and Game.slot_summary(2).is_empty(), "an old single save is read as slot 1")
	ok(Game.load_slot(1) and Game.slot == 1 and Game.profile.level == 6 and Game.profile.attrs.strength == 5 and Game.save() and Game.slot_summary(1).level == 6, "the old save loads, migrates and saves back in place")
	# three slots, independent
	for n in range(1, Game.SLOT_COUNT + 1):
		Game.slot = n
		Game.new_game("#123456", "m" if n != 2 else "f")
		Game.profile.gold = 100 * n
		Game.profile.level = n + 1
		Game.profile.last_played = 0.0
		Game.save()
	var golds: Array = []
	for n in range(1, Game.SLOT_COUNT + 1):
		Game.profile = {}
		golds.append(Game.profile.gold if Game.load_slot(n) else -1)
	ok(golds == [100, 200, 300] and Game.slot_summary(2).body == "f" and Game.slot_summary(3).level == 4 and Game.free_slot() == 0, "three slots keep separate journeys")
	Game.load_slot(2)
	Game.profile.gold = 999
	Game.save()
	ok(Game.latest_slot() == 2 or Game.slot_summary(2).last_played >= Game.slot_summary(3).last_played, "the slot saved last is the one Continue resumes")
	ok(Game.load_slot(1) and Game.profile.gold == 100 and Game.load_slot(3) and Game.profile.gold == 300, "saving one slot leaves the others alone")
	# delete
	Game.load_slot(2)
	Game.delete_slot(2)
	ok(not Game.slot_exists(2) and Game.slot_summary(2).is_empty() and Game.profile.is_empty() and Game.free_slot() == 2, "delete empties the slot and the profile in memory")
	ok(Game.slot_exists(1) and Game.slot_exists(3) and not Game.load_slot(2) and Game.load_slot(3) and Game.profile.gold == 300, "delete leaves the other slots, and an empty slot does not load")
	for n in range(1, Game.SLOT_COUNT + 1):
		Game.delete_slot(n)
	Game.slot = 1
	Game.new_game()

# ------------------------------------------------------------------ poise, pressure, struggle, story beat, lesson
## A fresh fight with the foe already winding up exactly this attack (or string), so a rule can be tested on its own.
func _with_attack(foe: String, attacks: Array, seed_value: int = 7, opts: Dictionary = {}, recover: float = 1.5) -> DuelSim:
	var s := mk(foe, seed_value, {}, opts)
	s._start_combo({"id": "test", "attacks": attacks, "recover": recover, "tags": [], "gap": 0.15}, true)
	return s

## Runs until the blow being wound up has landed (or been answered), and no further.
func _strike(s: DuelSim) -> void:
	var idx := s.b_idx
	var combo: Dictionary = s.b_combo
	for i in 2000:
		if s.b_state != DuelSim.B.WINDUP or s.b_idx != idx or not is_same(s.b_combo, combo):
			return
		s.tick(1.0 / 120.0)

func t_poise() -> void:
	var cut := {"dir": "L", "windup": 1.0, "dmg": 20, "swing": 0.3, "guard": 26, "parry": true, "unblockable": false, "element": null, "kind": "slash", "dodge": "L"}
	var mx: float = mk("ashen_sentinel").b_poise_max
	ok(mx == float(Db.foes.ashen_sentinel.poise) and float(Db.foes.gravewarden.poise) > mx and float(Db.foes.banneret.poise) < mx, "poise comes from data and heavy guardians carry more")
	# each defence wears a stated amount
	var want := {"parry": DuelSim.POISE_PARRY, "perfect parry": DuelSim.POISE_PARRY_PERFECT, "dodge": DuelSim.POISE_DODGE, "perfect dodge": DuelSim.POISE_DODGE_PERFECT,
		"timed block": DuelSim.POISE_BLOCK_TIMED, "block": DuelSim.POISE_BLOCK}
	ok(want["perfect parry"] > want["parry"] and want["parry"] > want["perfect dodge"] and want["perfect dodge"] > want["dodge"] and want["timed block"] > want["block"] and want["dodge"] > want["block"], "parries wear most, plain blocks least")
	for how: String in want:
		var s := _with_attack("ashen_sentinel", [cut])
		var recs: Array = []
		var breaks: Array = []
		s.ev.connect(func(n, d):
			if n == &"boss_recover": recs.append(d.time)
			if n == &"poise_break": breaks.append(d.from))
		match how:
			"parry": to_impact(s, 0.22); s.input_swipe("R")
			"perfect parry": to_impact(s, 0.06); s.input_swipe("R")
			"dodge": to_impact(s, 0.36); s.input_dodge(-1)
			"perfect dodge": to_impact(s, 0.12); s.input_dodge(-1)
			"timed block": to_impact(s, 0.1); s.input_block(true)
			"block": s.input_block(true)
		var hp: float = s.pl.hp
		_strike(s)
		ok(is_equal_approx(s.b_poise, mx - float(want[how])), "%s wears %d poise (left %.0f of %.0f)" % [how, int(want[how]), s.b_poise, mx])
		ok(s.b_state == DuelSim.B.RECOVER and not s.b_opening_crit and breaks.is_empty() and recs.size() == 1, "%s alone does not break it open" % how)
		# only a short recovery: a share of the string's own, or the riposte after a perfect parry
		var short: float = maxf(DuelSim.SHORT_RECOVER_MIN, 1.5 * DuelSim.SHORT_RECOVER)
		var expect: float = DuelSim.RIPOSTE_TIME if how == "perfect parry" else short + (0.35 if how in ["perfect dodge", "timed block"] else 0.0)
		ok(recs.size() == 1 and is_equal_approx(float(recs[0]), expect) and expect < 1.5, "%s buys a short recovery (%.2fs, not the old 1.5s)" % [how, expect])
		ok(s.pl.hp > hp - 3.0, "%s keeps the knight whole" % how)
	# a blow that lands wears nothing
	var h := _with_attack("ashen_sentinel", [cut])
	_strike(h)
	ok(h.b_poise == mx and h.stats.hits_taken == 1, "being hit wears no poise")
	# the short recovery scales with the string's own recover, within its floor
	var r2: Array = []
	h = _with_attack("ashen_sentinel", [cut], 7, {}, 2.4)
	h.ev.connect(func(n, d): if n == &"boss_recover": r2.append(d.time))
	h.input_block(true); _strike(h)
	ok(r2.size() == 1 and is_equal_approx(float(r2[0]), 2.4 * DuelSim.SHORT_RECOVER) and float(r2[0]) > DuelSim.SHORT_RECOVER_MIN, "a heavier string leaves a longer (still short) recovery")
	# repeated defences break it: the long, critical opening, and then it gathers itself
	var s2 := mk("ashen_sentinel")
	var ev2: Array = []
	s2.ev.connect(func(n, d):
		if n == &"poise_break": ev2.append("break:" + str(d.from))
		if n == &"boss_stagger": ev2.append("stagger:%.1f:%s" % [d.time, str(d["break"])]))
	var parries := 0
	for i in 8:
		s2._start_combo({"id": "test", "attacks": [cut], "recover": 1.5, "tags": [], "gap": 0.15}, true)
		to_impact(s2, 0.22); s2.input_swipe("R"); _strike(s2)
		parries += 1
		if s2.b_state == DuelSim.B.STAGGER:
			break
	ok(parries == int(ceil(mx / DuelSim.POISE_PARRY)) and parries >= 3, "it takes %d parries, not one, to break the Sentinel" % parries)
	ok(ev2 == ["break:parry", "stagger:%.1f:true" % DuelSim.STAGGER_BREAK] and s2.b_state == DuelSim.B.STAGGER and s2.b_opening_crit and s2.b_poise == 0.0 and is_equal_approx(s2.b_t, DuelSim.STAGGER_BREAK), "parry break: a %.1fs critical opening" % DuelSim.STAGGER_BREAK)
	ok(s2.poise_frac() == 0.0 and DuelSim.STAGGER_BREAK > 3.0 * maxf(DuelSim.SHORT_RECOVER_MIN, 1.5 * DuelSim.SHORT_RECOVER), "the break opening is several times the short recovery")
	var hits: Array = []
	s2.ev.connect(func(n, d): if n == &"boss_hit": hits.append(d))
	for d in ["R", "L", "D", "U", "R", "L"]:
		s2.input_swipe(d); run_for(s2, 0.4)
	ok(hits.size() >= 5 and hits[0].crit, "there is time in it for a chosen combination (%d cuts)" % hits.size())
	run_for(s2, 1.5)
	ok(s2.b_state != DuelSim.B.STAGGER and s2.b_poise == s2.b_poise_max, "after the opening its poise is whole again")
	# a parry break interrupts the rest of the string
	var s3 := _with_attack("ashen_sentinel", [cut, cut.duplicate(), cut.duplicate()])
	s3.b_poise = 10.0
	to_impact(s3, 0.22); s3.input_swipe("R"); _strike(s3)
	ok(s3.b_state == DuelSim.B.STAGGER and s3.b_idx == 0, "a parry break stops the string where it is")
	# a dodge cannot stop a string: poise worn out by dodging breaks only when the string ends
	s3 = _with_attack("ashen_sentinel", [cut, cut.duplicate()])
	s3.b_poise = 5.0
	to_impact(s3, 0.36); s3.input_dodge(-1); _strike(s3)
	ok(s3.b_state == DuelSim.B.WINDUP and s3.b_idx == 1 and s3.b_poise == 0.0, "dodged to nothing mid-string: the string carries on")
	run_for(s3, 0.4)
	to_impact(s3, 0.36); s3.input_dodge(-1); _strike(s3)
	ok(s3.b_state == DuelSim.B.STAGGER, "and it breaks when the string is over")
	# pressure: after an unbroken string it often comes straight back
	var counts := {"press": 0, "recover": 0, "gap_short": 0}
	var last_strike := [0.0]
	var p := mk("ashen_sentinel", 3, geared(0))
	p.pl.max_hp = 1.0e6; p.pl.hp = 1.0e6; p.pl.attack = 0.01
	var bot := DuelBot.new(p, DuelBot.Style.SLOPPY, 3)
	p.ev.connect(func(n, d):
		if n == &"boss_press": counts.press += 1
		if n == &"boss_recover": counts.recover += 1
		if n == &"boss_strike": last_strike[0] = p.time
		if n == &"boss_combo" and p.time - last_strike[0] < 1.6 and last_strike[0] > 0.0: counts.gap_short += 1)
	run_for(p, 120.0, bot)
	ok(counts.press >= 8 and counts.press < counts.recover, "the foe presses on after some strings, not all (%d of %d)" % [counts.press, counts.recover])
	ok(counts.gap_short >= 6, "strings follow one another without a long idle (%d inside 1.6s)" % counts.gap_short)
	ok(is_equal_approx(mk("crimson_widow").press(), float(Db.foes.crimson_widow.press)) and float(Db.foes.crimson_widow.press) > float(Db.foes.gravewarden.press), "how hard a foe presses is its own")
	# the Sentinel's mixed strings: no single defence answers every blow
	var mixed := 0
	for ph in Db.foes.ashen_sentinel.phases:
		for c in ph.combos:
			var only := {}
			for a in c.attacks:
				if a.unblockable and not a.parry and a.dodge != "none":
					only["dodge"] = true
				elif not a.parry and not a.unblockable and a.dodge == "none":
					only["block"] = true
				elif a.parry:
					only["parry"] = true
			if c.attacks.size() >= 2 and c.attacks.size() <= 3 and only.size() >= 2:
				mixed += 1
	ok(mixed >= 3, "the Sentinel has mixed-answer strings (%d)" % mixed)
	# the practice dummy has no poise to lose
	var t := mk("ashen_sentinel", 7, {}, {"training": true})
	for d in ["R", "L", "D"]:
		t.input_swipe(d); run_for(t, 0.4)
	ok(t.b_poise == t.b_poise_max and t.b_state == DuelSim.B.RECOVER, "training cuts wear nothing")

func t_struggle() -> void:
	var slam := {"dir": "D", "windup": 1.45, "dmg": 28, "swing": 0.34, "guard": 36, "parry": true, "unblockable": false, "element": null, "kind": "slam", "dodge": "any"}
	var light := slam.duplicate(); light.kind = "slash"; light.windup = 0.9
	ok(DuelSim.heavy_attack(slam) and not DuelSim.heavy_attack(light), "slams and long-wound cuts are heavy; quick cuts are not")
	var lock := func(foe: String, a: Dictionary, before: float, force: bool, opts: Dictionary = {}, sd: int = 7) -> DuelSim:
		var s := _with_attack(foe, [a], sd, opts)
		s.force_struggle = force
		to_impact(s, before); s.input_swipe("U"); _strike(s)
		return s
	# start conditions
	var s: DuelSim = lock.call("ashen_sentinel", slam, 0.22, true)
	ok(s.stats.parries == 1 and s.b_state == DuelSim.B.STRUGGLE and s.p_state == DuelSim.P.STRUGGLE and is_equal_approx(s.b_t, DuelSim.STRUGGLE_TIME), "a parried slam can lock blades for %.1fs" % DuelSim.STRUGGLE_TIME)
	ok(s.s_need == s.struggle_need() and s.s_need == 9, "the Sentinel needs nine taps (%d)" % s.s_need)
	ok(lock.call("ashen_sentinel", slam, 0.06, true).b_state != DuelSim.B.STRUGGLE, "a perfect parry never locks: it is already won")
	ok(lock.call("ashen_sentinel", light, 0.22, true).b_state != DuelSim.B.STRUGGLE, "a light cut never locks")
	ok(lock.call("cathedral_beast", slam, 0.22, true).b_state != DuelSim.B.STRUGGLE and lock.call("cinder_wyrm", slam, 0.22, true).b_state != DuelSim.B.STRUGGLE, "claws and dragons never lock blades")
	ok(not mk("cathedral_beast").struggle_capable() and mk("hollow_soldier").struggle_capable(), "only blade-bearers struggle")
	var les: DuelSim = lock.call("ashen_sentinel", slam, 0.22, true, {"lesson": true})
	ok(les.b_state != DuelSim.B.STRUGGLE, "never during the lesson")
	# need scales with the foe and the assist setting
	ok(mk("hollow_soldier").struggle_need() == 6 and mk("frostbound_king").struggle_need() == 10 and mk("ashen_sentinel", 7, {}, {"assist": 1.3}).struggle_need() == 7 and mk("ashen_sentinel", 7, {}, {"ng": 2}).struggle_need() == 11, "taps needed scale with the foe, the journey and assist")
	# winning
	var evs: Array = []
	s.ev.connect(func(n, d):
		if n in [&"struggle_tap", &"struggle_end", &"poise_break", &"boss_stagger"]: evs.append([n, d]))
	var hp: float = s.pl.hp
	s.input_swipe("L"); s.input_dodge(1)
	ok(s.p_state == DuelSim.P.STRUGGLE and s.p_buffer.is_empty() and not s.input_surge(), "nothing but tapping does anything in a struggle")
	for i in s.s_need - 1:
		run_for(s, 0.1)
		s.input_struggle_tap()
	ok(s.b_state == DuelSim.B.STRUGGLE and evs.size() == s.s_need - 1 and int(evs[-1][1].n) == s.s_need - 1, "taps are counted")
	s.input_struggle_tap()
	ok(evs.size() == s.s_need + 3 and evs[-3][0] == &"struggle_end" and evs[-3][1].won and evs[-2][0] == &"poise_break" and evs[-2][1].from == "struggle", "enough taps win it and break its poise")
	ok(s.b_state == DuelSim.B.STAGGER and is_equal_approx(s.b_t, DuelSim.STAGGER_BREAK) and s.b_opening_crit and s.p_state == DuelSim.P.FREE and s.pl.hp == hp, "winning: the foe staggers into the long opening, the knight is free and unhurt")
	s.input_struggle_tap()
	ok(evs.size() == s.s_need + 3, "taps after it is over are ignored")
	# losing
	s = lock.call("ashen_sentinel", slam, 0.22, true)
	var ended: Array = []
	s.ev.connect(func(n, d): if n == &"struggle_end": ended.append(d.won))
	hp = s.pl.hp
	for i in 4:
		s.input_struggle_tap()
	run_for(s, DuelSim.STRUGGLE_TIME + 0.05)
	ok(ended == [false] and s.p_state == DuelSim.P.STUN and s.b_state == DuelSim.B.IDLE, "too few taps: overpowered and stunned")
	ok(s.pl.hp < hp and s.pl.hp > hp - float(slam.dmg) * 0.6 and not s.over, "losing costs modest damage (%.0f)" % (hp - s.pl.hp))
	var stun_left: float = s.p_t
	ok(stun_left <= DuelSim.STRUGGLE_STUN and stun_left < s.b_t + 0.45, "the stun is short and over before the next blow can land")
	run_for(s, 0.8)
	ok(s.p_state == DuelSim.P.FREE, "control comes back")
	# cannot repeat inside its cooldown
	var locks := func(sim: DuelSim) -> bool:
		sim.pl.hp = sim.pl.max_hp
		sim.b_poise = sim.b_poise_max      # (a parry that breaks its poise outright never needs a struggle)
		sim._start_combo({"id": "test", "attacks": [slam], "recover": 1.5, "tags": [], "gap": 0.15}, true)
		to_impact(sim, 0.22); sim.input_swipe("U"); _strike(sim)
		return sim.b_state == DuelSim.B.STRUGGLE
	ok(not locks.call(s), "a second lock cannot follow at once")
	run_for(s, 0.6)
	s.time += DuelSim.STRUGGLE_COOLDOWN - 10.0
	ok(not locks.call(s), "nor anywhere inside %ds" % int(DuelSim.STRUGGLE_COOLDOWN))
	run_for(s, 0.6)
	s.time += 8.0
	ok(locks.call(s), "after the cooldown it can happen again")
	# the roll is seeded, modest, and made when the parry lands
	var n := 0
	var first: Array = []
	var second: Array = []
	for sd in range(1, 201):
		var a: DuelSim = lock.call("ashen_sentinel", slam, 0.22, false, {}, sd)
		first.append(a.b_state == DuelSim.B.STRUGGLE)
		if first[-1]:
			n += 1
	for sd in range(1, 201):
		var b: DuelSim = lock.call("ashen_sentinel", slam, 0.22, false, {}, sd)
		second.append(b.b_state == DuelSim.B.STRUGGLE)
	ok(first == second, "whether blades lock is decided by the seed alone")
	ok(n >= 40 and n <= 80, "about three eligible parries in ten lock (%d of 200)" % n)
	# whole fights: bots tap; the practised win their struggles, and results repeat
	var f1 := mk("ashen_sentinel", 11, geared(0)); f1.force_struggle = true
	run_for(f1, 600.0, DuelBot.new(f1, DuelBot.Style.SKILLED, 11))
	ok(f1.b_state == DuelSim.B.DEAD and int(f1.stats.get("struggles", 0)) >= 1 and int(f1.stats.get("struggles_won", 0)) == int(f1.stats.struggles), "the skilled bot wins its struggles (%d) and the fight" % int(f1.stats.get("struggles", 0)))
	var f2 := mk("ashen_sentinel", 21, geared(0)); f2.force_struggle = true
	run_for(f2, 600.0, DuelBot.new(f2, DuelBot.Style.SLOPPY, 21))
	var f3 := mk("ashen_sentinel", 21, geared(0)); f3.force_struggle = true
	run_for(f3, 600.0, DuelBot.new(f3, DuelBot.Style.SLOPPY, 21))
	ok(int(f2.stats.get("struggles", 0)) >= 1 and f2.stats.get("struggles") == f3.stats.get("struggles") and f2.stats.get("struggles_won", 0) == f3.stats.get("struggles_won", 0) and is_equal_approx(f2.time, f3.time), "fights with struggles are deterministic per seed (%d locked, %d won)" % [int(f2.stats.get("struggles", 0)), int(f2.stats.get("struggles_won", 0))])
	var tt := mk("ashen_sentinel", 5, geared(0)); tt.force_struggle = true
	tt.pl.max_hp = 1.0e6; tt.pl.hp = 1.0e6
	var tb := DuelBot.new(tt, DuelBot.Style.TURTLE, 5)
	tt._start_combo({"id": "test", "attacks": [slam], "recover": 1.5, "tags": [], "gap": 0.15}, true)
	to_impact(tt, 0.22); tt.input_swipe("U"); _strike(tt)
	run_for(tt, 2.5, tb)
	ok(int(tt.stats.get("struggles", 0)) == 1 and int(tt.stats.get("struggles_won", 0)) == 0, "a slow hand (4 taps a second) loses to the Sentinel")

	# the HUD's TAP target: a touch on it is a tap, only while a struggle is on
	var hud := DuelHud.new()
	add_child(hud)
	var taps := [0]
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = Vector2(300, 300)
	hud.struggle._gui_input(press)
	ok(not hud.struggle.visible and hud.struggle.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the TAP target is absent outside a struggle")
	hud.struggle_begin(9, DuelSim.STRUGGLE_TIME, func(): taps[0] += 1)
	ok(hud.struggle.visible and hud.struggle.mouse_filter == Control.MOUSE_FILTER_STOP and hud.struggle.size.x >= hud.root.size.x * 0.9, "it appears, large, when blades lock")
	for i in 3:
		hud.struggle._gui_input(press)
	var lift := InputEventScreenTouch.new()
	lift.pressed = false
	hud.struggle._gui_input(lift)
	ok(taps[0] == 3, "each touch on it is one tap (%d)" % taps[0])
	hud.struggle_end()
	hud.struggle._gui_input(press)
	ok(taps[0] == 3 and not hud.struggle.visible and hud.struggle.mouse_filter == Control.MOUSE_FILTER_IGNORE, "and it is gone, and deaf, when the struggle ends")
	hud.queue_free()

# ------------------------------------------------------------------ story options: end_on, beat_at, the seal, phase traits
func t_story_options() -> void:
	# (a) a story-ended fight: taken on a landed cut once the time has come, never lost, a third result
	var s := mk("forgotten_monarch", 9, geared(6), {"end_on": {"cuts": 4, "not_before": 9.0, "release": 32.0, "floor": 0.25}})
	var ends: Array = []
	s.ev.connect(func(n, d): if n == &"story_end": ends.append(d))
	for i in 5:
		s.b_state = DuelSim.B.RECOVER; s.b_t = 9.0; s.p_state = DuelSim.P.FREE
		s.input_swipe(["L", "R", "U", "D", "L"][i]); run_for(s, 0.5)
	ok(s.cuts_landed == 5 and not s.over and ends.is_empty(), "end_on: cuts landed before `not_before` do not end it (%d cuts at %.1f s)" % [s.cuts_landed, s.time])
	s.time = 9.5
	s.b_state = DuelSim.B.RECOVER; s.b_t = 9.0; s.p_state = DuelSim.P.FREE
	s.input_swipe("R"); run_for(s, 0.5)
	ok(s.over and s.interrupted == "ahead" and ends.size() == 1 and str(ends[0].how) == "ahead", "end_on: the next cut that lands after it is the one the story answers")
	ok(s.b_state != DuelSim.B.DEAD and s.p_state != DuelSim.P.DEAD, "end_on: neither side is dead: it is not a win and not a loss")
	var t0 := s.time
	run_for(s, 1.0)
	ok(s.time == t0 and ends.size() == 1, "end_on: an ended fight stays ended and says so once")
	# release: a player who lands nothing is let go, and is told how it stood
	var idle := mk("forgotten_monarch", 9, geared(6), {"end_on": {"cuts": 4, "not_before": 9.0, "release": 12.0, "floor": 0.25}})
	idle.pl.mitigation = 1.0
	run_for(idle, 20.0)
	ok(idle.over and idle.interrupted == "behind" and idle.time >= 12.0 and idle.time < 12.1, "end_on: released at `release` with no cut landed: behind (%.1f s)" % idle.time)
	var some := mk("forgotten_monarch", 9, geared(6), {"end_on": {"cuts": 4, "not_before": 9.0, "release": 12.0}})
	some.pl.mitigation = 1.0
	some.b_state = DuelSim.B.RECOVER; some.b_t = 1.0
	some.input_swipe("L"); run_for(some, 20.0)
	ok(some.interrupted == "even", "end_on: released with a cut landed: even")
	# floor: an ordinary blow never loses it
	var weak := mk("forgotten_monarch", 9, {}, {"end_on": {"cuts": 99, "not_before": 0.0, "release": 600.0, "floor": 0.25}})
	run_for(weak, 120.0)
	ok(weak.over and weak.interrupted != "" and weak.p_state != DuelSim.P.DEAD and weak.pl.hp >= 1.0 and weak.pl.hp <= weak.pl.max_hp * 0.25 + 0.01,
		"end_on: with `floor` nobody dies to an ordinary blow (ended %s at %.0f of %.0f hp)" % [weak.interrupted, weak.pl.hp, weak.pl.max_hp])
	var plain := mk("forgotten_monarch", 9)
	run_for(plain, 120.0)
	ok(plain.over and plain.interrupted == "" and plain.p_state == DuelSim.P.DEAD, "without the option the same fight is lost as it always was")
	# seeded: the same seed and the same hands give the same story-ended fight
	var runs: Array = []
	for k in 2:
		var r := mk("forgotten_monarch", 9, geared(6), {"end_on": {"cuts": 4, "not_before": 9.0, "release": 32.0, "floor": 0.25}})
		var rb := DuelBot.new(r, DuelBot.Style.SKILLED, 4)
		run_for(r, 60.0, rb)
		runs.append([r.interrupted, snappedf(r.time, 0.001), r.cuts_landed, snappedf(r.b_hp, 0.01)])
	ok(runs[0] == runs[1] and str(runs[0][0]) == "ahead" and float(runs[0][1]) >= 9.0, "end_on: a skilled hand is taken while ahead, the same way every time %s" % str(runs[0]))

	# (b) a beat at any listed phase, and one when the player is near falling
	var b := mk("forgotten_monarch", 7, {}, {"beat_at": [2]})
	var beats: Array = []
	b.ev.connect(func(n, d): if n == &"story_beat": beats.append(d))
	b.pl.attack = 4000.0
	b.pl.mitigation = 1.0
	for i in 40:
		if b.b_phase >= 1:
			break
		b.b_state = DuelSim.B.RECOVER; b.b_t = 9.0; b.p_state = DuelSim.P.FREE
		b.input_swipe(["L", "R"][i % 2]); run_for(b, 0.5)
	run_for(b, 3.5)
	ok(b.b_phase == 1 and beats.is_empty(), "beat_at [2]: the second phase begins and nothing is said")
	for i in 40:
		if b.b_phase >= 2:
			break
		b.b_state = DuelSim.B.RECOVER; b.b_t = 9.0; b.p_state = DuelSim.P.FREE
		b.input_swipe(["L", "R"][i % 2]); run_for(b, 0.5)
	run_for(b, 3.5)
	ok(b.b_phase == 2 and beats.size() == 1 and int(beats[0].phase) == 2 and not beats[0].get("low", false), "beat_at [2]: the beat is sent as the third phase begins, with its index")
	var both := mk("frostbound_king", 7, {}, {"beat_at": [1, 2]})
	var n2: Array = [0]
	both.ev.connect(func(n, _d): if n == &"story_beat": n2[0] += 1)
	both.pl.attack = 50000.0
	for d: String in ["L", "R"]:
		both.b_state = DuelSim.B.RECOVER; both.b_t = 99.0; both.p_state = DuelSim.P.FREE
		both.input_swipe(d); run_for(both, 3.5)
	ok(n2[0] == 2, "beat_at [1, 2]: one at each listed phase, each once")
	var low := mk("forgotten_monarch", 7, {}, {"beat_at": [2], "beat_hp": 0.3})
	var lows: Array = []
	low.ev.connect(func(n, d): if n == &"story_beat": lows.append(d))
	run_for(low, 200.0)
	ok(lows.size() == 1 and lows[0].get("low", false) and low.p_state == DuelSim.P.DEAD, "beat_hp: one beat when the player is near falling, and the fight is still theirs to lose")
	low = mk("forgotten_monarch", 7, {}, {"beat_at": [2], "beat_hp": 0.3})
	low.ev.connect(func(n, _d): if n == &"story_beat": low.paused = true)
	run_for(low, 200.0)
	ok(low.paused and not low.over and low.pl.hp > 0.0 and low.pl.hp <= low.pl.max_hp * 0.3, "beat_hp: a scene that pauses on it holds a living player (%.0f hp)" % low.pl.hp)

	# (c) the seal: restoration undone by what the player does
	var foe: Dictionary = Encounters.foe("monarch_iii", Game.default_profile())
	var kit := geared(6)
	var m := mk("monarch_iii", 5, kit, {"seal": {"phase": 2, "need": 5}})
	var log: Array = []
	m.ev.connect(func(n, d): if n in [&"seal", &"seal_broken", &"restored", &"boss_dead"]: log.append([str(n), d.duplicate()]))
	m.pl.attack = 1.0e7
	m.pl.mitigation = 1.0
	ok(m.seal_need == 0 and not m.seal_active(), "seal: nothing to break before its phase")
	for i in 2:
		m.b_state = DuelSim.B.RECOVER; m.b_t = 9.0; m.p_state = DuelSim.P.FREE; m.rift_dir = ""
		m.input_swipe(["L", "R"][i]); run_for(m, 3.6)
	ok(m.b_phase == 2 and m.seal_need == 5 and m.seal_left == 5 and str(log[0][0]) == "seal" and str(log[0][1].from) == "start", "seal: armed when the Last Defense begins (%d of %d)" % [m.seal_left, m.seal_need])
	var stood: float = float(foe.phases[2].revive)
	ok(is_equal_approx(m.b_hp, m.b_hp_max * stood), "he is stood up at the data's own share (%.0f%%)" % (stood * 100.0))
	# felled with the seal whole: stood up again, and the seal is two the poorer
	m.b_state = DuelSim.B.RECOVER; m.b_t = 9.0; m.p_state = DuelSim.P.FREE; m.rift_dir = ""
	m.input_swipe("U"); run_for(m, 0.5)
	ok(not m.over and m.b_state == DuelSim.B.SHIFT and m.seal_left == 3 and is_equal_approx(m.b_hp, m.b_hp_max * stood) and int(m.stats.get("restored", 0)) == 1,
		"seal: felled while it holds, he is restored, and felling him cost the machinery two")
	run_for(m, 3.0)
	# a parry wears it by one, a perfect parry by two
	m.pl.attack = 1.0
	until_windup(m)
	for i in 6:
		if m.b_attack.parry:
			break
		run_for(m, 1.5); until_windup(m)
	to_impact(m, 0.2)
	m.input_swipe(DuelSim.parry_dir_for(m.b_attack.dir))
	run_for(m, 0.3)
	ok(m.seal_left == 2 and m.stats.parries >= 1, "seal: a parry in this phase wears it by one (%d left)" % m.seal_left)
	ok(m.trait_v("lifesteal") == float(foe.traits.lifesteal) and m.trait_v("lifesteal") > 0.0, "while it holds he still feeds")
	m.b_state = DuelSim.B.RECOVER; m.b_t = 9.0; m.p_state = DuelSim.P.FREE; m.rift_dir = "L"; m.p_last_dir = ""
	m.input_swipe("L"); run_for(m, 0.5)
	ok(m.seal_left == 1, "seal: a cut along the seam wears it by one")
	m.b_state = DuelSim.B.IDLE; m.b_t = 0.0; m.p_state = DuelSim.P.FREE
	until_windup(m)
	for i in 6:
		if m.b_attack.parry:
			break
		run_for(m, 1.5); until_windup(m)
	to_impact(m, 0.05)
	m.input_swipe(DuelSim.parry_dir_for(m.b_attack.dir))
	run_for(m, 0.2)
	ok(m.seal_left == 0 and not m.seal_active() and log.any(func(e): return str(e[0]) == "seal_broken"), "seal: the last of it goes, and it is announced")
	ok(m.trait_v("lifesteal") == 0.0 and m.trait_v("parry_open") > 0.0, "broken: he no longer feeds; his other rules stand")
	m.pl.attack = 1.0e7
	m.b_state = DuelSim.B.RECOVER; m.b_t = 9.0; m.p_state = DuelSim.P.FREE
	m.input_swipe("D"); run_for(m, 0.5)
	ok(m.over and m.b_state == DuelSim.B.DEAD and str(log[-1][0]) == "boss_dead", "broken: felled now, he stays down")
	# it cannot go on for ever: a player who never parries still ends it by cutting him down
	var brute := mk("monarch_iii", 5, kit, {"seal": {"phase": 2, "need": 5}})
	brute.pl.attack = 1.0e7
	brute.pl.mitigation = 1.0
	var falls := 0
	for i in 12:
		if brute.over:
			break
		brute.b_state = DuelSim.B.RECOVER; brute.b_t = 9.0; brute.p_state = DuelSim.P.FREE; brute.rift_dir = ""
		brute.input_swipe(["L", "R"][i % 2]); run_for(brute, 3.6)
		falls += 1
	ok(brute.over and brute.b_state == DuelSim.B.DEAD and falls == 5 and int(brute.stats.restored) == 2, "seal 5, no parries: felled three times in the last phase and it is over (%d blows, %d restorations)" % [falls, int(brute.stats.get("restored", 0))])
	# without the option the foe is exactly as it was
	var old := mk("monarch_iii", 5, kit)
	old.pl.attack = 1.0e7
	for i in 3:
		old.b_state = DuelSim.B.RECOVER; old.b_t = 9.0; old.p_state = DuelSim.P.FREE
		old.input_swipe(["L", "R", "U"][i]); run_for(old, 3.6)
	ok(old.over and old.seal_need == 0, "no seal asked for: one restoration from the data, then dead, as before")
	# a whole fight, by bots: the skilled hand breaks the seal by defending; fewer needed is a shorter fight
	var times: Array = []
	for need: int in [9, 2]:
		var f := mk("monarch_iii", 11, kit, {"seal": {"phase": 2, "need": need}})
		f.pl.max_hp = 1.0e6; f.pl.hp = 1.0e6
		var fb := DuelBot.new(f, DuelBot.Style.SKILLED, 11)
		run_for(f, 900.0, fb)
		ok(f.over and f.b_state == DuelSim.B.DEAD and f.seal_left == 0, "seal %d: a skilled bot ends the last fight in %.0f s (%d parries, %d restorations)" % [need, f.time, f.stats.parries, int(f.stats.get("restored", 0))])
		times.append(f.time)
	ok(times[1] <= times[0], "what the house learned shortens it (%.0f s with nine to break, %.0f s with two)" % [times[0], times[1]])

	# (d) a phase may carry its own traits
	var base: Dictionary = Db.foes["frostbound_king"].duplicate(true)
	base.id = "t_phase_traits"
	base["traits"] = {"parry_open": 1.2, "frenzy": 0.1}
	base.phases[1]["traits"] = {"parry_open": 1.6, "lifesteal": 0.2}
	Db.foes[base.id] = base
	var pt := mk("t_phase_traits")
	ok(pt.trait_v("parry_open") == 1.2 and pt.trait_v("lifesteal") == 0.0 and is_equal_approx(pt.trait_v("frenzy"), 0.1), "phase traits: the first phase has the foe's own")
	pt.b_phase = 1
	ok(pt.trait_v("parry_open") == 1.6 and is_equal_approx(pt.trait_v("lifesteal"), 0.2) and is_equal_approx(pt.trait_v("frenzy"), 0.1), "phase traits: a phase's own replace them key by key; the rest stand")
	Db.foes.erase(base.id)

func t_story_beat() -> void:
	var s := mk("frostbound_king")
	var beats: Array = []
	s.ev.connect(func(n, d): if n == &"story_beat": beats.append(d.foe))
	s.pl.attack = 50000.0
	s.b_state = DuelSim.B.RECOVER; s.b_t = 99.0
	s.input_swipe("L"); run_for(s, 0.4)
	ok(beats.is_empty() and s.b_state == DuelSim.B.SHIFT, "nothing is said while it is still turning")
	run_for(s, 2.5)
	ok(beats == ["frostbound_king"] and s.b_phase == 1, "the beat fires when the second phase begins")
	# the presentation pauses the fight: nothing moves, nothing is lost
	s.paused = true
	var snap := [s.time, s.b_hp, s.pl.hp, s.b_phase, s.b_state, s.b_t, s.pl.stamina, s.b_poise, s.relic, s.surge]
	var bot := DuelBot.new(s, DuelBot.Style.SKILLED, 3)
	s.input_struggle_tap()
	run_for(s, 8.0, bot)
	ok(snap == [s.time, s.b_hp, s.pl.hp, s.b_phase, s.b_state, s.b_t, s.pl.stamina, s.b_poise, s.relic, s.surge], "a paused fight keeps its exact state (hp, phase, timers)")
	s.paused = false
	run_for(s, 1.0)
	ok(s.time > float(snap[0]) + 0.9, "and carries on when released")
	s.b_state = DuelSim.B.RECOVER; s.b_t = 99.0; s.p_state = DuelSim.P.FREE
	s.input_swipe("R"); run_for(s, 3.5)
	ok(s.b_phase == 2 and beats.size() == 1, "it fires once in a fight, not at every phase")
	var lesser := mk("hollow_soldier")
	lesser.ev.connect(func(n, d): if n == &"story_beat": beats.append(d.foe))
	run_for(lesser, 20.0)
	ok(beats.size() == 1, "lesser foes have no beat")
	# who gets one, and only once per save
	var saved: Dictionary = Game.profile
	Game.new_game("#123456")
	var cs: Array = []
	var missing: Array = []
	for f: String in Db.foes:
		if Companion.speech(f) == "C":
			cs.append(f)
			var id: String = Companion.voice_key(f) + "_beat"
			if not Story.has_scene(id):
				missing.append(id)
			ok(Duel.beat_scene(f) == (id if Story.has_scene(id) else ""), "%s: the beat plays only if its scene is written" % f)
		else:
			ok(Duel.beat_scene(f) == "", "%s holds no conversation mid-fight" % f)
	ok(cs.size() == 4 and cs.has("forgotten_monarch") and cs.has("crimson_widow"), "four foes may speak mid-battle")
	if not missing.is_empty():
		print("    story-beat scenes not yet written (the pause is skipped for these): ", ", ".join(missing))
	var had: bool = Story.data.scenes.has("monarch_beat")
	if not had:
		Story.data.scenes["monarch_beat"] = {"lines": []}
	ok(Duel.beat_scene("forgotten_monarch") == "monarch_beat", "with its scene written, the Monarch's beat is offered")
	Game.profile.flags["beat_forgotten_monarch"] = true
	ok(Duel.beat_scene("forgotten_monarch") == "", "and never again on that save")
	if not had:
		Story.data.scenes.erase("monarch_beat")
	Game.profile = saved

func t_lesson() -> void:
	var saved: Dictionary = Game.profile
	Game.new_game("#123456")
	var d := Duel.new()
	add_child(d)
	d.setup("ashen_sentinel", {"lesson": true, "skip_intro": true, "seed": 7})
	var s: DuelSim = d.sim
	var cut := func(dir: String) -> void:
		s.input_swipe(dir); run_for(s, 0.45)
	var kinds: Array = Duel.LESSONS.map(func(l): return str(l[3]))
	ok(kinds == ["cuts", "combo:double_slash", "parry", "dodge", "roll", "block", "combo:armor_splitter", "stamina", "surge", "relic"], "the lesson teaches cuts, a pair, parry, dodge, roll, block, three cuts, stamina, and names the surge and the relic")
	var three: Dictionary = {}
	for c in Db.combos:
		if c.id == "armor_splitter":
			three = c
	ok(three.seq.size() == 3 and (three.cls.is_empty() or three.cls.has("sword")), "the three-cut step uses a real sword combination")
	var a: Dictionary = s.lesson_attack()
	for step in Duel.LESSONS.size():
		var kind: String = kinds[step]
		ok(d._lesson == step, "lesson reaches step %d (%s)" % [step, kind])
		if d._lesson != step:
			break
		var demo: Dictionary = d.hud.lesson_demo()
		ok(not demo.stroke.is_empty() or not demo.pads.is_empty(), "%s has a demonstration on screen (%s)" % [kind, str(demo)])
		ok(s.b_state != DuelSim.B.STRUGGLE and (s.pl.hp == s.pl.max_hp or kind == "relic"), "%s: nobody is hurt" % kind)
		match kind:
			"cuts":
				ok(demo.stroke == ["R"], "cuts: a stroke is drawn")
				for dir in ["R", "U", "L"]:
					cut.call(dir)
			"combo:double_slash":
				ok(demo.stroke == ["L", "R"], "pair: both strokes are drawn")
				cut.call("L"); cut.call("R")
			"parry":
				ok(demo.stroke == [DuelSim.parry_dir_for(a.dir)] and DuelSim.parry_quality(demo.stroke[0], a.dir) == 2, "parry: the stroke points into the blow")
				until_windup(s); to_impact(s, 0.2); s.input_swipe(demo.stroke[0]); run_for(s, 0.3)
			"dodge":
				ok(demo.pads == {("right" if a.dodge == "R" else "left"): "tap"} and d.hud.pad_l.teach == "tap", "dodge: the pad on the safe side is lit")
				until_windup(s); to_impact(s, 0.3); s.input_dodge(1 if a.dodge == "R" else -1); run_for(s, 0.4)
			"roll":
				ok(demo.pads.values() == ["double"] and d.hud.pad_l.teach == "double", "roll: the pad shows a double tap")
				run_for(s, 0.3)
				s.input_dodge(-1); run_for(s, 0.1); s.input_dodge(-1)
				ok(d.hud.pad_l.teach != "double", "roll: the double-tap mark goes the moment the roll is made")
				run_for(s, 1.0)
			"block":
				ok(demo.pads == {"block": "hold"} and d.hud.pad_block.teach == "hold", "block: the shield pad is lit with a hold ring")
				until_windup(s); s.input_block(true); _strike(s); s.input_block(false)
			"combo:armor_splitter":
				ok(demo.stroke == three.seq, "three cuts: the combination's own strokes are drawn")
				run_for(s, 0.3)
				for dir in three.seq:
					cut.call(dir)
			"stamina":
				ok(demo.pads.has("stamina") and not demo.stroke.is_empty(), "stamina: the bar is marked and a stroke invites cutting")
				d._lesson_stamina_tick(1.0)
				ok(d._lesson == step, "stamina: not done while the bar is full")
				d._lesson_t = 9.95
				d._lesson_stamina_tick(0.1)
				ok(d._lesson == step + 1, "stamina: ten seconds is enough")
				d._lesson = step; d._lesson_show()
				s.pl.stamina = s.pl.max_stamina * 0.3
				d._lesson_stamina_tick(0.1)
				s.pl.stamina = s.pl.max_stamina * 0.6
				d._lesson_stamina_tick(0.1)
				ok(d._lesson == step, "stamina: low, but not yet recovered")
				s.pl.stamina = s.pl.max_stamina * 0.75
				d._lesson_stamina_tick(0.1)
				ok(d._lesson == step + 1, "stamina: done once it has run low and come back")
			"surge":
				# O8: the ring is named, lit and full; the tap itself completes the step, and waiting passes it too
				ok(demo.pads == {"surge": "tap"} and d.hud.pad_surge.teach == "tap" and s.surge >= DuelSim.SURGE_MAX and d.hud._train_head.text == "SURGE", "surge: the amber ring is named, full, and marked for a tap")
				d._lesson_pad_tick(Duel.LESSON_PAD_WAIT + 0.1)
				ok(d._lesson == step + 1, "surge: the step does not wait for ever")
				d._lesson = step; d._lesson_show()
				ok(s.input_surge() and d._lesson == step + 1, "surge: tapping it is the step")
			"relic":
				ok(demo.pads == {"relic": "tap"} and d.hud.pad_relic.teach == "tap" and s.relic >= DuelSim.RELIC_MAX and s.pl.hp < s.pl.max_hp and s.pl.hp > 0.0, "relic: the blue ring is named, full, and there is a wound to close")
				var hurt: float = s.pl.hp
				ok(s.input_relic() and s.pl.hp > hurt and d._lesson == -1, "relic: tapping it mends, and the lesson is over")
		if kind in ["parry", "dodge", "block"]:
			# the defence worked: its indicator is gone at once, the payoff is up, and the stroke invites the answering cut
			var after: Dictionary = d.hud.lesson_demo()
			ok(d._lesson == step and d._lesson_strike and after.pads.is_empty() and after.stroke == ["R"], "%s: indicator cleared, answering stroke shown" % kind)
			ok(d.hud.pad_l.teach == "" and d.hud.pad_block.teach == "" and d.hud._train_head.text.ends_with("SWIPE TO STRIKE"), "%s: payoff line shown" % kind)
			ok(s.boss_open(), "%s: the foe waits for the answering cut" % kind)
			run_for(s, 3.0)
			ok(s.boss_open(), "%s: however long it takes" % kind)
			cut.call("R")
		var now: Dictionary = d.hud.lesson_demo()
		ok(d._lesson != step and (d._lesson == -1 or now != demo), "%s: completing the step clears its demonstration" % kind)
	var last: Dictionary = d.hud.lesson_demo()
	ok(d._lesson == -1 and last.stroke.is_empty() and last.pads.is_empty() and d.hud.pad_l.teach == "" and d.hud.pad_block.teach == "" and d.hud.pad_surge.teach == "" and d.hud.pad_relic.teach == "", "when the lesson ends nothing is left on screen")
	var plain := DuelSim.new()
	plain.setup(Game.stats(), Db.foes["hollow_soldier"], 3, {})
	plain.lesson_charge("surge")
	plain.lesson_charge("relic")
	ok(plain.surge == 0.0 and plain.relic == 0.0 and plain.pl.hp == plain.pl.max_hp, "outside the lesson nothing fills a ring or hurts the knight")
	d.queue_free()
	Game.profile = saved

# ------------------------------------------------------------------ the walking corridor (traversal pass)
func t_corridor() -> void:
	Corridor.reset()
	Corridor.add(Vector3(0, 0, 10), Vector3.ZERO)
	var clear := Corridor.clear(Vector3(5, 0, 5), 0.5, "far")
	ok(clear == Vector3(5, 0, 5), "corridor: a piece well outside the lane is left alone")
	var pushed := Corridor.clear(Vector3(0.3, 0, 5), 0.5, "near")
	ok(pushed != Vector3(0.3, 0, 5) and absf(pushed.x) >= Corridor.HALF + 0.5, "corridor: a piece in the lane is pushed out of it")
	ok(Corridor.intrusion(pushed, 0.5) <= 0.0, "corridor: and no longer intrudes")
	var gone := Corridor.clear(Vector3(0.0, 0, 5), 6.0, "huge")
	ok(gone == Vector3.INF, "corridor: a piece that would have to move far is taken out")
	ok(Corridor.moves.size() == 2, "corridor: what was moved is logged")
	ok(absf(Corridor.side(0.4, 0.2)) >= Corridor.HALF + 0.2, "corridor: a roadside offset is pushed out")
	Corridor.reset()
	ok(FighterRig.ROAD_SPEED >= 1.4 and FighterRig.ROAD_SPEED <= 1.7, "road pace is a brisk march, 1.4 to 1.7 m/s (PT03: 1.12 was a stroll)")
	ok(FighterRig.JOG_SPEED >= 2.0 * FighterRig.ROAD_SPEED, "held to hurry: the jog is at least twice the march")

# ------------------------------------------------------------------ the continuous Courtyard: one place, walkable
func t_court_route() -> void:
	var stages: Array = Db.region_by_id["courtyard"].stages
	var n := stages.size()
	for i in n:
		var a := CourtRoute.anchor(i)
		var row: Array = stages[i].get("anchor", [])
		ok(row.size() == 4 and Vector3(float(row[0]), float(row[1]), float(row[2])).is_equal_approx(a) and Vector3(float(row[0]), float(row[1]), float(row[2])).is_equal_approx(Vector3(CourtRoute.ANCHORS[i][0], CourtRoute.ANCHORS[i][1], CourtRoute.ANCHORS[i][2])),
			"route: stop %d's anchor is in the region data and agrees with the route (%s)" % [i + 1, str(a)])
		ok(absf(CourtRoute.ground_y(a.x, a.z) - a.y) < 0.02, "route: stop %d stands on its floor (%.2f vs %.2f)" % [i + 1, CourtRoute.ground_y(a.x, a.z), a.y])
		# the stop's own frame (markers 4.6 m ahead, the foe 1.6 m beyond, pouches to 3.8 m, the camera behind) is flat
		var worst := 0.0
		for v: Vector3 in [Vector3(-2.4, 0, -6.2), Vector3(2.0, 0, -6.2), Vector3(-4.2, 0, -2.0), Vector3(4.2, 0, -2.0), Vector3(1.3, 0, 4.2), Vector3(0, 0, -6.2)]:
			var p := Explore._frame_at(i, v)
			worst = maxf(worst, absf(CourtRoute.ground_y(p.x, p.z) - a.y))
		ok(worst < 0.3, "route: stop %d is a flat place where its ways and foes stand (worst %.2f m)" % [i + 1, worst])
	# every way on is walkable: no step of the ground taller than a stair's tread, and it ends at the next stop
	var total := 0.0
	var keys: Array = CourtRoute.LEGS.keys()
	for key: String in keys:
		var pts: Array = []
		for p2: Array in CourtRoute.LEGS[key]:
			pts.append(Vector3(float(p2[0]), 0, float(p2[1])))
		var path := CourtRoute.path(pts)
		var jump := 0.0
		for j in path.size() - 1:
			jump = maxf(jump, absf(path[j + 1].y - path[j].y))
		ok(jump <= 0.36, "route: the way %s has no step taller than a tread (%.2f m)" % [key, jump])
		var last: Vector3 = path[path.size() - 1]
		var to := -1
		if key == "intro":
			to = 0
		elif key == "shortcut":
			to = 4
		else:
			to = int(key.split("|")[0]) + 1
		ok(Vector2(last.x, last.z).distance_to(Vector2(CourtRoute.anchor(to).x, CourtRoute.anchor(to).z)) < 0.05, "route: the way %s ends at stop %d" % [key, to + 1])
		if key == "intro" or key.ends_with("|"):
			total += CourtRoute.path_length(path)
	ok(total >= 230.0, "route: the main road is %.0f m long (230 or more)" % total)
	var rise := CourtRoute.anchor(n - 1).y - CourtRoute.ENTRY.y
	ok(rise >= 6.0, "route: it rises %.1f m from the hillside door to the ward" % rise)
	# the bridge carries the road over the ravine, well above its floor
	var mid := Vector3(4.4, 0, CourtRoute.RAVINE_Z)
	ok(CourtRoute.ground_y(mid.x, mid.z) - CourtRoute.terrain(mid.x, mid.z) > 8.0 and CourtRoute.surface_at(mid) == "metal", "route: the bridge stands high over the ravine")
	# the wall-walk is a way up and back down (a branch that rejoins at the barbican)
	ok(CourtRoute.ground_y(13.6, -113.5) > 7.5 and CourtRoute.leg_points(1, "The Rampart Stair").size() > 4 and CourtRoute.leg_points(1, "The Guardhouse")[0].x < -10.0,
		"route: at the fork one way climbs to the wall-walk and one goes through the guardhouse, and both reach the barbican")
	# interactions stand on the floor of their place, off the knight's way
	for k2: String in CourtRoute.SPOTS:
		var sp := CourtRoute.spot(int(k2.split("|")[0]), k2.split("|")[1])
		ok(not CourtRoute.floor_at(sp.prop.x, sp.prop.z).is_empty() and not CourtRoute.floor_at(sp.stand.x, sp.stand.z).is_empty(), "route: %s stands on a floor" % k2)
	# every fight's foe stands on the paving of its stop, not in a wall or under the floor
	for i2 in n:
		var opts: Array = stages[i2].options
		for j in opts.size():
			if str(opts[j].type) != "fight":
				continue
			var fx: float = float(CourtRoute.FOE_X.get(i2, Explore._marker_x(opts, j))) if j == 0 else Explore._marker_x(opts, j)
			var fp := Explore._frame_at(i2, Vector3(fx, 0, -4.6 - Explore.FOE_BEYOND))
			ok(not CourtRoute.floor_at(fp.x, fp.z).is_empty() and absf(CourtRoute.ground_y(fp.x, fp.z) - CourtRoute.anchor(i2).y) < 0.4,
				"route: stop %d's foe (%s) stands on its paving (%s)" % [i2 + 1, str(opts[j].label), str(fp)])
	ok(CourtRoute.section_of(CourtRoute.ENTRY.z) == 0 and CourtRoute.section_of(CourtRoute.anchor(n - 1).z) == CourtRoute.SECTIONS.size() - 1, "route: the sections cover the road from the door to the ward")
	# Stage 3B: everyone met on the road is somewhere in it before they are met, has a reason to be there, and the fight
	# is fought on a floor where both stand at the duel's own distances
	for st: int in CourtRoute.ENCOUNTERS:
		var opts2: Array = stages[st].options
		var ids: Array = []
		for o2: Dictionary in opts2:
			if str(o2.type) in ["fight", "boss"]:
				ids.append_array(o2.get("foes", [o2.foe]))
		ok(not ids.is_empty(), "encounters: stop %d has a fight to meet" % (st + 1))
		for id: String in ids:
			var e := CourtRoute.encounter(st, id)
			ok(str(e.get("why", "")).length() > 20 and str(e.how) in ["patrol", "door", "banner", "barricade", "wake", "post"], "encounters: stop %d's %s is there for a reason (%s)" % [st + 1, id, str(e.how)])
			ok(not CourtRoute.floor_at(float(e.post[0]), float(e.post[1])).is_empty(), "encounters: %s waits on a floor before it is met" % id)
			for q: Array in e.get("out", []) + e.get("beat", []):
				ok(not CourtRoute.floor_at(float(q[0]), float(q[1])).is_empty(), "encounters: %s's way out is on a floor (%s)" % [id, str(q)])
			var so: Array = Duel.stand_off(Db.foes[id])
			var fr := CourtRoute.duel_frame(e, float(so[0]), float(so[1]))
			var k: Vector3 = fr.knight
			var f: Vector3 = fr.foe
			ok(not CourtRoute.floor_at(k.x, k.z).is_empty() and not CourtRoute.floor_at(f.x, f.z).is_empty() and absf(k.y - f.y) < 0.15,
				"encounters: %s is fought on level paving where it is met (knight %s, foe %s)" % [id, str(k.snapped(Vector3.ONE * 0.1)), str(f.snapped(Vector3.ONE * 0.1))])
			ok(absf(k.distance_to(f) - float(so[0]) - float(so[1])) < 0.05 and (fr.xf as Transform3D).origin.distance_to(k.lerp(f, float(so[0]) / (float(so[0]) + float(so[1])))) < 0.05,
				"encounters: %s's duel opens exactly where the two stand (Duel.stand_off)" % id)
	ok(CourtRoute.encounter(4, "gate_colossus").how == "wake" and not CourtRoute.encounter(4, "gate_colossus").has("barricade") and CourtRoute.encounter(4, "rampart_brute").has("barricade"),
		"encounters: at the gate passage the Breaker comes through a barricade and the Colossus wakes")
	# the barricade's pieces come to rest off the middle of the passage, where the road runs
	var root := Node3D.new()
	add_child(root)
	var ar := Arena.new()
	ar.set_meta("future_look", "courtyard")
	ar.theme = Arena.THEMES["courtyard"]
	root.add_child(ar)
	var bar := RouteKit.barricade(root, ar, Vector3.ZERO, 5.4)
	RouteKit.broken(bar)
	var clear := true
	for c: Node in bar.get_children():
		if c is Node3D and c.has_meta("to"):
			for mi: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
				var bb: AABB = (c as Node3D).transform * mi.get_aabb()
				clear = clear and (bb.position.x > 0.55 or bb.end.x < -0.55)
	ok(clear and bar.get_child_count() > 6, "encounters: the broken barricade leaves the way through the passage clear")
	# a chest is a modelled thing with a lid on a hinge, the winch has a crank, a ratchet and a chain
	var ch := RouteKit.chest(root, ar, Vector3.ZERO)
	var w := RouteKit.winch(root, ar, Vector3(0, 0, 3), Vector3(-3, 2, 3))
	ok(ch.get_node_or_null("Lid") != null and ch.find_children("*", "MeshInstance3D", true, false).size() >= 5, "props: the chest is modelled, its lid a part of its own")
	ok(w.get_node_or_null("Crank") != null and w.get_node_or_null("Chain") != null and w.get_node_or_null("Pawl") != null, "props: the winch has its crank, pawl and chain")
	var h0 := RouteKit.handle_at(w)
	w.get_node("Crank").rotation.x = PI * 0.5
	ok(RouteKit.handle_at(w).distance_to(h0) > 0.4, "props: the crank's handle goes round with it")
	root.queue_free()

# ------------------------------------------------------------------ sound engine: variation, polyphony, footsteps
func t_sfx() -> void:
	for pool: String in Sfx.POOLS:
		var n: int = Sfx._n(pool)
		if n == 0:
			continue
		var seen := {}
		var prev := 0
		var repeated := false
		for i in 300:
			var k: int = Sfx._pick(pool, n)
			repeated = repeated or k == prev
			prev = k
			seen[k] = true
		ok(not repeated and seen.size() == n, "sfx %s: never the same variant twice in a row, all %d used" % [pool, n])
		for i in range(1, n + 1):
			if not ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % (str(Sfx.POOLS[pool][0]) % i)):
				ok(false, "sfx %s variant %d has a file" % [pool, i])
	# polyphony: 60 whooshes 5 ms apart never leave more than the family limit sounding; the pool is never exceeded
	Sfx._voices.clear()
	var cap: int = Sfx.FAMILIES["whoosh"][0]
	var worst := 0
	var total := 0
	for k in 60:
		Sfx._voice("whoosh" if k % 3 else "layer", 1000 + k * 5, 900)
		worst = maxi(worst, Sfx._active("whoosh", 1000 + k * 5))
		total = maxi(total, Sfx._voices.size())
	ok(worst <= cap, "sfx polyphony: whoosh voices capped at %d (peak %d)" % [cap, worst])
	ok(total <= Sfx._pool.size(), "sfx polyphony: never more voices than players")
	# retrigger gap
	Sfx._gate_at.clear()
	ok(Sfx._gate("whoosh", 5000) and not Sfx._gate("whoosh", 5030) and Sfx._gate("whoosh", 5100), "sfx: the retrigger gap swallows a too-quick second start")
	# one footstep call is one step, on every surface; the old entry point routes to it
	for surf in ["stone", "metal deck", "grass", "snow", "water"]:
		Sfx._voices.clear()
		Sfx._gate_at.clear()
		var first := Sfx.footstep(surf, 1.6)
		var second := Sfx.footstep(surf, 1.6)
		ok(first and not second and Sfx._active("step", Sfx._now()) == 1, "sfx footstep %s: one call, one step" % surf)
	Sfx._voices.clear()
	Sfx._gate_at.clear()
	Sfx.play("footstep", -6.0)
	ok(Sfx._active("step", Sfx._now()) == 1, "sfx: the old footstep call plays one step")
	# the armour settling is occasional: one layer, and never again inside its gap whoever asks
	Sfx._gate_at.clear()
	ok(Sfx.armour(1.0) and not Sfx.armour(1.2), "sfx armour: one settle, then nothing inside 2.5 s")
	for name in ["clash", "block", "parry_perfect", "guard_break", "hit_armor", "hit_flesh", "swing", "swing_heavy"]:
		Sfx._gate_at.clear()
		Sfx.play(name)
	ok(Sfx._voices.size() >= 8, "sfx: every old combat name still plays")
	for p: AudioStreamPlayer in Sfx._pool:
		p.stop()
	Sfx._voices.clear()
	Sfx._gate_at.clear()


# ------------------------------------------------------------------ free cutting (combat freedom pass)
## A foe held open (or held on guard) with no combo book, so that only the plain rules are measured.
func _held(open: bool, seed_value: int = 7) -> DuelSim:
	var s := mk("hollow_soldier", seed_value, {}, {"combos": []})
	s.b_state = DuelSim.B.RECOVER if open else DuelSim.B.IDLE
	s.b_t = 1.0e6
	return s

func _hits_of(s: DuelSim) -> Array:
	var hits: Array = []
	s.ev.connect(func(n, d):
		if n == &"boss_hit":
			var e: Dictionary = d.duplicate()
			e["t"] = s.time
			hits.append(e))
	return hits

func t_free_combat() -> void:
	# any of the eight lines is a real cut for plain damage in an opening
	var base := 0.0
	for dir: String in DuelSim.DIRS:
		var s := _held(true)
		var hits := _hits_of(s)
		s.input_swipe(dir)
		run_for(s, 0.4)
		base = float(s.pl.attack) * (1.0 - float(s.bd.get("armor", 0.0)))
		ok(hits.size() == 1 and float(hits[0].dmg) >= base * 0.94 and float(hits[0].dmg) <= base * 1.06, "a %s cut lands plain damage in an opening (%.1f of %.1f)" % [dir, float(hits[0].dmg) if hits.size() == 1 else -1.0, base])
	# buffered rapid swipes: each made while the last cut is still recovering; one lands every swing_time * CANCEL_FRAC
	var f := _held(true)
	f.pl.max_stamina = 1000.0; f.pl.stamina = 1000.0
	var fh := _hits_of(f)
	var swings: Array = []
	f.ev.connect(func(n, d): if n == &"player_swing": swings.append([f.time, d.dir]))
	var order := ["L", "UR", "D", "R", "UL", "DR", "U", "DL"]
	var sent := 0
	for i: int in 600:
		if sent < order.size() and (f.p_state == DuelSim.P.FREE or (f.p_state == DuelSim.P.SWING and f.p_elapsed >= 0.03 and f.p_buffer.is_empty())):
			f.input_swipe(order[sent])        # (the second and later ones 0.03 s into the cut before: far too early to act, so it is queued)
			sent += 1
		f.tick(1.0 / 240.0)
	var step: float = float(f.pl.swing_time) * DuelSim.CANCEL_FRAC
	ok(fh.size() == 8, "eight rapid swipes in mixed directions land eight cuts (%d)" % fh.size())
	if fh.size() == 8:
		var worst := 0.0
		for i: int in range(1, 8):
			worst = maxf(worst, absf(float(fh[i].t) - float(fh[i - 1].t) - step))
		ok(worst < 0.012, "queued cuts fire on the cancel frame: one every %.3fs (worst error %.3fs)" % [step, worst])
		ok(float(fh[7].t) - float(fh[0].t) < 7.0 * float(f.pl.swing_time) - 0.1, "a queued flurry is quicker than waiting each cut out")
		ok(swings.map(func(e): return e[1]) == order, "each cut follows its own swipe, in order")
		ok(step >= 0.2 and step <= 0.30, "a light blade cuts every 0.22-0.30s (%.3fs)" % step)
	var gs := Stats.compute(geared(2), Db.items, Db.classes)
	ok(float(gs.swing_time) * DuelSim.CANCEL_FRAC > step * 1.3, "and the rate scales with the weapon's swing stat (greatsword %.2fs)" % (float(gs.swing_time) * DuelSim.CANCEL_FRAC))
	# up to three swipes are queued in order; beyond that the newest replaces the last
	var q := _held(true)
	q.pl.max_stamina = 1000.0; q.pl.stamina = 1000.0
	var qs: Array = []
	q.ev.connect(func(n, d): if n == &"player_swing": qs.append(d.dir))
	q.input_swipe("L"); run_for(q, 0.03)
	q.input_swipe("U"); run_for(q, 0.03)
	q.input_swipe("D"); run_for(q, 0.03)
	q.input_swipe("R"); run_for(q, 0.03)
	q.input_swipe("DL"); run_for(q, 0.03)
	q.input_swipe("UL")
	run_for(q, 2.0)
	ok(qs == ["L", "U", "D", "R", "UL"], "four swipes queue in order into an open foe, the newest replaces the last beyond that (%s)" % str(qs))
	# swipes at about 7 a second all become cuts
	var rq := _held(true)
	rq.pl.max_stamina = 1000.0; rq.pl.stamina = 1000.0
	var rqs: Array = []
	rq.ev.connect(func(n, d): if n == &"player_swing": rqs.append(d.dir))
	var rqord := ["D", "UL", "U", "R", "L", "DR", "UR", "DL"]
	for dd: String in rqord:
		rq.input_swipe(dd); run_for(rq, 0.133)
	run_for(rq, 2.0)
	ok(rqs == rqord, "eight swipes 0.133 s apart land eight cuts in order (%s)" % str(rqs))
	# variety builds the count; the same line holds it once, then is read; a pause starts it over
	var v := _held(true)
	v.pl.max_stamina = 1000.0; v.pl.stamina = 1000.0
	var vh := _hits_of(v)
	for dir: String in ["L", "R", "U", "D"]:
		v.input_swipe(dir); run_for(v, 0.3)
	ok(vh.size() == 4 and vh.map(func(e): return int(e.combo)) == [1, 2, 3, 4], "four different lines count 1, 2, 3, 4")
	ok(vh.size() == 4 and float(vh[3].dmg) > float(vh[0].dmg) * (1.0 + DuelSim.COMBO_STEP * 3.0) * 0.9, "and each is worth a little more (%.1f to %.1f)" % [float(vh[0].dmg), float(vh[3].dmg)])
	var p0: float = v.b_poise
	v.input_swipe("L"); run_for(v, 0.3)
	ok(p0 - v.b_poise > DuelSim.POISE_CUT * 1.4, "and wears more poise (%.1f)" % (p0 - v.b_poise))
	v.input_swipe("L"); run_for(v, 0.3)
	v.input_swipe("L"); run_for(v, 0.3)
	ok(vh.size() == 7 and int(vh[5].combo) == int(vh[4].combo) and not vh[5].read and float(vh[5].dmg) > base, "the same line a second time holds the count and still cuts whole")
	ok(vh.size() == 7 and vh[6].read and int(vh[6].combo) == 1 and float(vh[6].dmg) < base * 0.7 and float(vh[6].dmg) > base * 0.5, "a third time running it is read: the count starts over and the cut glances (%.1f)" % float(vh[6].dmg))
	v.input_swipe("R"); run_for(v, 0.3)
	v.input_swipe("U"); run_for(v, 0.3)
	run_for(v, DuelSim.COMBO_PAUSE + 0.3)
	v.input_swipe("D"); run_for(v, 0.3)
	ok(vh.size() == 10 and int(vh[8].combo) == 3 and int(vh[9].combo) == 1, "a pause starts the count over")
	# the shown line is a bonus, not a requirement
	var r := _held(true)
	r.pl.max_stamina = 1000.0; r.pl.stamina = 1000.0
	var rh := _hits_of(r)
	r._next_rift()
	var seam := r.rift_dir
	var other := "L" if seam != "L" else "R"
	r.input_swipe(other); run_for(r, 0.3)
	ok(rh.size() == 1 and not rh[0].rift and float(rh[0].dmg) >= base * 0.94, "a cut off the shown line is still a whole cut")
	r.p_combo = 0; r.p_last_dir = ""; r.p_same = 0
	r.input_swipe(seam); run_for(r, 0.3)
	ok(rh.size() == 2 and rh[1].rift and not rh[1].counter and absf(float(rh[1].dmg) / base - DuelSim.RIFT_MULT) < 0.12, "a cut along it is the telling blow (x%.2f)" % (float(rh[1].dmg) / base if rh.size() == 2 else 0.0))
	# the counter: the first cut along the shown line after a parry
	var cut := {"dir": "L", "windup": 1.0, "dmg": 20, "swing": 0.3, "guard": 26, "parry": true, "unblockable": false, "element": null, "kind": "slash", "dodge": "L"}
	var c := _with_attack("hollow_soldier", [cut], 7, {"combos": []})
	var ch := _hits_of(c)
	to_impact(c, 0.2); c.input_swipe("R"); _strike(c)
	ok(c.boss_open() and c.opening_from == "parry" and c.rift_dir != "", "a parry opens the foe and shows a line")
	var line := c.rift_dir
	c.input_swipe(line); run_for(c, 0.24)
	ok(ch.size() == 1 and ch[0].counter and absf(float(ch[0].dmg) / base - DuelSim.COUNTER_MULT) < 0.15 and int(c.stats.get("counters", 0)) == 1, "the first cut along it is the counter (x%.2f)" % (float(ch[0].dmg) / base if ch.size() == 1 else 0.0))
	var c2 := _with_attack("hollow_soldier", [cut], 7, {"combos": []})
	var ch2 := _hits_of(c2)
	to_impact(c2, 0.2); c2.input_swipe("R"); _strike(c2)
	c2.input_swipe("D" if c2.rift_dir != "D" else "U"); run_for(c2, 0.24)
	ok(ch2.size() == 1 and not ch2[0].counter and float(ch2[0].dmg) >= base * 0.94, "any other line in the same moment is an ordinary cut, not a refusal")
	# against an incoming blow the wrong line is not a parry, and the blow lands
	var w := _with_attack("hollow_soldier", [cut], 7, {"combos": []})
	var why: Array = []
	w.ev.connect(func(n, d): if n == &"parry_failed": why.append(d.why))
	var hp: float = w.pl.hp
	to_impact(w, 0.2); w.input_swipe("L"); _strike(w)
	ok(w.stats.parries == 0 and w.pl.hp < hp and why == ["dir"], "a swipe along the wrong line is a cut, not a parry: the blow lands and says why")
	# a foe on guard turns the cut: chip damage, never nothing
	var g := _held(false)
	var gh := _hits_of(g)
	var defl: Array = []
	var thrown := [0]
	g.ev.connect(func(n, d):
		if n == &"deflected": defl.append(d)
		if n == &"player_swing": thrown[0] += 1)
	var bhp: float = g.b_hp
	g.input_swipe("R"); run_for(g, 0.3)
	ok(thrown[0] == 1 and defl.size() == 1 and gh.is_empty(), "a cut at a guarding foe is thrown and deflected")
	ok(float(defl[0].dmg) > 0.0 and float(defl[0].dmg) < base * 0.2 and is_equal_approx(bhp - g.b_hp, float(defl[0].dmg)), "for chip damage (%.2f)" % float(defl[0].dmg))
	# a cut begun in an opening that lands as the guard closes is the tail of a flurry, not recklessness
	var t := _held(true)
	t.input_swipe("L"); run_for(t, 0.05)
	t.input_swipe("R")
	t._go_idle(30.0)
	run_for(t, 0.6)
	ok(t.b_reckless == 0, "the tail of a flurry is not counted as reckless")
	t.input_swipe("U"); run_for(t, 0.3)
	ok(t.b_reckless == 1, "a cut begun at a raised guard is")
	# a spent arm still cuts
	var e := _held(true)
	var eh := _hits_of(e)
	e.pl.stamina = 0.0
	e.input_swipe("L"); run_for(e, 0.6)
	ok(eh.size() == 1 and eh[0].tired and absf(float(eh[0].dmg) / base - DuelSim.TIRED_MULT) < 0.05, "with no stamina the cut still lands, tired (x%.2f)" % (float(eh[0].dmg) / base if eh.size() == 1 else 0.0))
	# determinism: the same seed and the same hands give the same fight
	var runs: Array = []
	for k: int in 2:
		var d := mk("ashen_sentinel", 31)
		var log: Array = []
		d.ev.connect(func(n, _d): log.append(n))
		run_for(d, 600.0, DuelBot.new(d, DuelBot.Style.SLOPPY, 9))
		runs.append([d.time, d.pl.hp, d.b_hp, d.cuts_landed, log.size(), log.hash()])
	ok(runs[0] == runs[1], "the free-cutting rules are deterministic per seed")

func t_block_rules() -> void:
	var cut := {"dir": "L", "windup": 1.0, "dmg": 20, "swing": 0.3, "guard": 26, "parry": true, "unblockable": false, "element": null, "kind": "slash", "dodge": "L"}
	# a normal block of a blockable blow costs no health: a charge and some stamina
	var s := _with_attack("ashen_sentinel", [cut])
	var evs: Array = []
	s.ev.connect(func(n, d): evs.append([n, d]))
	var names := func() -> Array: return evs.map(func(e): return e[0])
	s.input_block(true)
	var hp: float = s.pl.hp
	var st: float = s.pl.stamina
	var ch: int = s.p_shield
	_strike(s)
	ok(s.pl.hp == hp, "a blocked blow costs no health at all (%.2f lost)" % (hp - s.pl.hp))
	ok(s.pl.stamina < st and s.p_shield == ch - 1 and ch > 0, "it costs stamina and one of the shield's charges")
	ok(names.call().has(&"block") and not names.call().has(&"perfect_block") and not names.call().has(&"guard_break"), "and is announced as a block")
	# fire does not catch through a held guard
	var fire := cut.duplicate(); fire["element"] = "fire"
	var fs := _with_attack("ashen_sentinel", [fire])
	fs.input_block(true); hp = fs.pl.hp; _strike(fs); run_for(fs, 1.0)
	ok(fs.pl.hp == hp and fs.p_burn <= 0.0, "nor does fire catch through a held guard")
	# a perfect block: nothing spent, more poise worn, a longer opening
	var p := _with_attack("ashen_sentinel", [cut])
	var pe: Array = []
	var rec: Array = []
	p.ev.connect(func(n, d):
		pe.append(n)
		if n == &"boss_recover": rec.append(d.time))
	to_impact(p, 0.1)
	hp = p.pl.hp; st = p.pl.stamina; ch = p.p_shield
	var poise: float = p.b_poise
	p.input_block(true); _strike(p)
	ok(p.pl.hp == hp and p.pl.stamina >= st and p.p_shield == ch, "a perfect block costs nothing")
	ok(pe.has(&"perfect_block") and not pe.has(&"block") and int(p.stats.get("perfect_blocks", 0)) == 1, "and is announced as one")
	ok(is_equal_approx(poise - p.b_poise, DuelSim.POISE_BLOCK_TIMED) and DuelSim.POISE_BLOCK_TIMED > DuelSim.POISE_BLOCK * 3.0, "it wears four times the poise of a plain block")
	ok(rec.size() == 1 and is_equal_approx(float(rec[0]), maxf(DuelSim.SHORT_RECOVER_MIN, 1.5 * DuelSim.SHORT_RECOVER) + 0.35), "and leaves the foe open longer")
	# no charge left: the guard still holds while the stamina can pay, at a heavier price (owner, 2026-11-27)
	var b := _with_attack("ashen_sentinel", [cut])
	var be: Array = []
	b.ev.connect(func(n, d): be.append([n, d]))
	b.p_shield = 0
	b.input_block(true); hp = b.pl.hp
	var bst: float = b.pl.stamina
	_strike(b)
	var bc := _with_attack("ashen_sentinel", [cut])
	bc.input_block(true)
	var cst: float = bc.pl.stamina
	_strike(bc)
	ok(be.filter(func(e): return e[0] == &"guard_break").is_empty() and int(b.stats.get("guard_breaks", 0)) == 0 and b.pl.hp == hp, "with no charge left the guard still holds and costs no health")
	ok(bst - b.pl.stamina > (cst - bc.pl.stamina) * 2.0, "but the bare arm pays far more stamina than the board (%.1f against %.1f)" % [bst - b.pl.stamina, cst - bc.pl.stamina])
	# guard break: no stamina to hold the blow
	var b2 := _with_attack("ashen_sentinel", [cut])
	var be2: Array = []
	b2.ev.connect(func(n, d): if n == &"guard_break": be2.append(d.why))
	b2.pl.stamina = 3.0
	b2.input_block(true); hp = b2.pl.hp
	_strike(b2)
	ok(be2 == ["stamina"] and b2.pl.hp < hp and b2.p_state == DuelSim.P.STUN, "with no stamina to hold it the guard breaks too")
	# an unblockable blow is announced when it is wound up, and must be dodged or parried
	var ub := cut.duplicate(); ub["unblockable"] = true
	var u := mk("ashen_sentinel")
	var ue: Array = []
	u.ev.connect(func(n, d): ue.append(n))
	u._start_combo({"id": "test", "attacks": [ub], "recover": 1.5, "tags": [], "gap": 0.15}, true)
	ok(ue.has(&"unblockable_warning") and u.b_state == DuelSim.B.WINDUP and u.b_t > 0.9, "an unblockable blow is announced a full wind-up before it lands")
	u.input_block(true); hp = u.pl.hp
	_strike(u)
	ok(u.pl.hp < hp - 10.0 and ue.has(&"block_failed") and u.stats.blocks == 0, "a guard does not stop it, and the failure is said")
	var u2 := _with_attack("ashen_sentinel", [ub])
	to_impact(u2, 0.3); u2.input_dodge(-1); hp = u2.pl.hp; _strike(u2)
	ok(u2.pl.hp == hp and u2.stats.dodges == 1, "it can be dodged")
	var u3 := _with_attack("ashen_sentinel", [ub])
	to_impact(u3, 0.2); u3.input_swipe("R"); hp = u3.pl.hp; _strike(u3)
	ok(u3.pl.hp == hp and u3.stats.parries == 1, "or parried")
	var plain := _with_attack("ashen_sentinel", [cut])
	var pl_e: Array = []
	plain.ev.connect(func(n, d): pl_e.append(n))
	ok(not pl_e.has(&"unblockable_warning"), "a blockable blow carries no such warning")
	# a guard that is not up in time
	var l := _with_attack("ashen_sentinel", [cut])
	var le: Array = []
	l.ev.connect(func(n, d): if n == &"block_failed": le.append(d.why))
	l.b_state = DuelSim.B.RECOVER      # (a cut is in the air when the blow comes)
	l.input_swipe("L")
	l.b_state = DuelSim.B.WINDUP; l.b_t = 0.03
	l.input_block(true)
	hp = l.pl.hp
	run_for(l, 0.06)
	ok(l.pl.hp < hp and le == ["busy"], "a shield held while the blade is still committed does not serve, and says so")
	var l2 := _with_attack("ashen_sentinel", [cut])
	var le2: Array = []
	l2.ev.connect(func(n, d): if n == &"block_failed": le2.append(d.why))
	_strike(l2); run_for(l2, 0.1)
	l2.input_block(true)
	ok(le2 == ["late"], "a shield raised just after the blow is told it was late")
	# the shield cuts a cut's recovery short
	var k := _held(true)
	k.input_swipe("L")
	run_for(k, float(k.pl.swing_time) * DuelSim.CONTACT_FRAC + 0.02)
	k.input_block(true)
	run_for(k, 0.07)
	ok(k.p_state == DuelSim.P.FREE and k.time < float(k.pl.swing_time) and k.cuts_landed == 1, "raising the shield cuts a cut's recovery short once it has landed")

## Combat timing pass (docs/ANIMATION_AUDIT.md, section 9): a foe's attack is led by its clip.
func t_clip_led_timing() -> void:
	# the data: a warning brought nearer its clip keeps the old value beside it, is never longer, and stays readable
	var was := FighterRig.led
	Db.set_timing(true)
	var changed := 0
	for id: String in Db.foes:
		for ph: Dictionary in Db.foes[id].get("phases", []):
			for c: Dictionary in ph.combos:
				for a: Dictionary in c.attacks:
					if a.has("windup0"):
						changed += 1
						ok(float(a.windup) < float(a.windup0) and float(a.windup) >= 0.75 * float(a.windup0) and float(a.windup) / float(ph.get("speed", 1.0)) >= 0.8,
							"%s %s: a clip-led warning is shorter than it was, by no more than a quarter, and not under 0.8 s" % [id, c.id])
	ok(changed == 3 and float(Db.foes.gate_colossus.phases[0].combos[0].attacks[0].windup) == 1.15, "three warnings were brought nearer their clips (the Colossus's left sweep: 1.15 s for 1.4)")
	Db.set_timing(false)
	ok(float(Db.foes.gate_colossus.phases[0].combos[0].attacks[0].windup) == 1.4, "with the revised timing off (Phone Test 03's default) the warnings are as they were")
	Db.set_timing(was)
	# the rules: the blow lands when the warning says, whatever the clip
	var s := mk("gate_colossus", 11)
	until_windup(s)
	var w := s.b_windup_total
	var t0 := s.time
	var hit_at := [-1.0]
	s.ev.connect(func(n: StringName, _d: Dictionary) -> void:
		if n == &"boss_strike" and float(hit_at[0]) < 0.0:
			hit_at[0] = s.time)
	run_for(s, w + 0.2)
	ok(absf(float(hit_at[0]) - t0 - w) < 0.03, "the blow lands at the end of the warning the telegraph gave (%.2f s)" % w)
	# the rig's mapping of game time onto the clip
	var r := FighterRig.new()
	for sc: float in [1.0, 1.75]:
		r.scale = Vector3.ONE * sc
		var pace := r.led_pace()
		ok(pace <= 1.0 and pace >= 0.72 and (sc == 1.0) == (pace == 1.0), "a man's clips at their own pace, a giant's slower (%.2f)" % pace)
		for warn: float in [0.45, 0.8, 1.2, 2.4]:
			r.set("_au", {"pre": 0.0, "ts": 0.55, "tc": 0.65, "t_out": 0.9})
			r.call("_au_lead", warn)
			var au: Dictionary = r.get("_au")
			var rate := float(au.rate)
			ok(rate >= pace * FighterRig.LED_SLOW - 0.001 and rate <= pace * FighterRig.LED_FAST + 0.001, "the clip is played within 0.8 to 1.25 of the pace (warning %.2f: %.2f)" % [warn, rate])
			ok(absf(float(au.hit) - warn) < 0.001 and absf(float(r.call("_au_time_led", warn)) - 0.65) < 0.001, "and its contact frame is on the hit")
			ok(absf((0.65 - float(au.ts)) / rate - (float(au.hit) - float(au.from))) < 0.001, "the blow takes the clip's own time at that speed")
			var prev := -1.0
			var mono := true
			for i in 60:
				var ct: float = r.call("_au_time_led", warn * i / 59.0)
				mono = mono and ct >= prev - 0.0001
				prev = ct
			ok(mono and float(r.call("_au_time_led", 0.0)) >= 0.0, "the clip never runs backward through a warning")
	r.free()
	# a death's throw is not carried over a step or an edge (the body lay in the air at the height it fell from)
	var d := FighterRig.new()
	add_child(d)
	d.ground = func(_x: float, _z: float) -> float: return 0.0
	ok(float(d.call("_death_room", "th_death_r")) == FighterRig.DEATH_TRAVEL, "on level ground a death keeps its share of the clip's throw")
	d.ground = func(x: float, _z: float) -> float: return 0.0 if absf(x) < 0.6 else -1.0
	var room: float = d.call("_death_room", "th_death_r")
	ok(room < FighterRig.DEATH_TRAVEL and room * absf(FighterRig._clip_throw("th_death_r").x) * 0.95 < 0.6, "beside a drop it is thrown only as far as the level ground goes (%.2f)" % room)
	d.free()

# ------------------------------------------------------------------ behaviour profiles (in testing: `--newfoes`)
## Phone Test 03's health for the Chapter I roster (the ceiling the profiles are held under).
const PT03_HP := {"hollow_soldier": 440, "banneret": 392, "pike_sergeant": 506, "rampart_brute": 720, "gate_colossus": 966, "ashen_sentinel": 1960}

## A duel against a foe with its behaviour profile laid over it, whatever the switch says.
func mkp(foe: String, seed_value: int = 7, profile: Dictionary = {}, opts: Dictionary = {}) -> DuelSim:
	var p: Dictionary = profile if not profile.is_empty() else Game.default_profile()
	var s := DuelSim.new()
	var o := opts.duplicate()
	if not o.has("combos"):
		o["combos"] = Db.combos
	s.setup(Stats.compute(p, Db.items, Db.classes), FoeProfile.apply(Db.foes[foe]), seed_value, o)
	return s

## A whole profiled fight with a bot (`habits` sets the bot's DuelBot.prefer / greedy / rush).
func fightp(foe: String, style: int, seed_value: int, habits: Dictionary = {}) -> DuelSim:
	var s := mkp(foe, seed_value, geared(0))
	var bot := DuelBot.new(s, style, seed_value)
	for k: String in habits:
		bot.set(k, habits[k])
	run_for(s, 600.0, bot)
	return s

func _combo_of(f: Dictionary, id: String) -> Dictionary:
	for ph: Dictionary in f.phases:
		for c: Dictionary in ph.combos:
			if c.id == id:
				return c
	return {}

## A string as the player meets it: each blow's line, kind, warning and answers (not its damage).
static func _sig(c: Dictionary) -> String:
	var parts: PackedStringArray = []
	for a: Dictionary in c.attacks:
		parts.append("%s/%s/%.2f/%s/%s/%s/%s" % [a.dir, a.kind, float(a.windup), a.unblockable, a.parry, a.dodge, a.has("feint")])
	return " ".join(parts)

func _ev_log(s: DuelSim) -> Array:
	var log: Array = []
	s.ev.connect(func(n: StringName, d: Dictionary) -> void: log.append([n, d, s.time]))
	return log

func _evs(log: Array, n: StringName) -> Array:
	var out: Array = []
	for e: Array in log:
		if e[0] == n:
			out.append(e[1])
	return out

func _until_strike(s: DuelSim, log: Array) -> String:
	var had := _evs(log, &"boss_strike").size()
	for i in 1200:
		s.tick(1.0 / 120.0)
		var st := _evs(log, &"boss_strike")
		if st.size() > had:
			return str(st[-1].result)
	return ""

func t_profile_data() -> void:
	# Phone Test 03 is untouched: off by default, and the stored foes are the ones it plays
	ok(not FoeProfile.enabled(), "behaviour profiles are off unless asked for (--newfoes)")
	for id: String in FoeProfile.CHAPTER_I:
		var f: Dictionary = Db.foes[id]
		ok(int(f.hp) == int(PT03_HP[id]), "%s keeps its Phone Test 03 health while profiles are off (%d)" % [id, int(f.hp)])
		ok(FoeProfile.foe(id) == f, "%s: with profiles off the duel fights the stored foe" % id)
		ok(f.get("profile") is Dictionary, "%s has a behaviour profile" % id)
		if not f.get("profile") is Dictionary:
			continue
		var p: Dictionary = FoeProfile.apply(f)
		ok(p.get("profiled", false) and not f.has("profiled"), "%s: the profile is laid over a copy" % id)
		var pr: Dictionary = f.profile
		ok(str(pr.get("temper", "")) != "" and str(pr.get("teaches", "")) != "" and str(pr.get("counter", "")) != "", "%s: a temper, a counter and what it teaches" % id)
		ok(int(p.hp) <= int(PT03_HP[id]), "%s: health %d is not above Phone Test 03's %d" % [id, int(p.hp), int(PT03_HP[id])])
		ok(float(p.hp) / (1.0 - float(p.armor)) <= float(PT03_HP[id]) / (1.0 - float(f.armor)) + 0.5, "%s: nor is it behind armour" % id)
		# the fairness and readability the stored roster is held to (t_data), feints included
		var near := false
		for ph: Dictionary in p.phases:
			for c: Dictionary in ph.combos:
				near = near or c.get("range", "near") != "far"
				for i in c.attacks.size():
					var a: Dictionary = c.attacks[i]
					ok(DuelSim.DIRS.has(a.dir), "%s/%s dir" % [id, c.id])
					ok(a.parry or a.dodge != "none" or not a.unblockable, "%s/%s has a defence" % [id, c.id])
					var w := float(a.windup) / float(ph.speed) + (float(c.gap) if i > 0 else 0.0)
					ok(w - float(a.get("feint", 0.0)) >= 0.45, "%s/%s[%d] readable (%.2f s)" % [id, c.id, i, w])
					ok(not a.has("feint") or i + 1 < c.attacks.size(), "%s/%s: a feint is never a string's last blow" % [id, c.id])
		ok(near, "%s has near strings" % id)
		ok(float(p.punish.windup) >= 0.45 and (not p.has("greed_punish") or float(p.greed_punish.windup) >= 0.45), "%s: its punishes are readable" % id)
	# no two Chapter I foes share a move list: no string id and no string (blows, timing, answers) in common
	var ids := {}
	var sigs := {}
	var counters := {}
	for id: String in FoeProfile.CHAPTER_I:
		var p: Dictionary = FoeProfile.apply(Db.foes[id])
		counters[str(p.profile.counter)] = true
		for ph: Dictionary in p.phases:
			for c: Dictionary in ph.combos:
				ok(not ids.has(c.id) or ids[c.id] == id, "string %s belongs to one foe (%s, %s)" % [c.id, id, ids.get(c.id, "")])
				ids[c.id] = id
				var sg := _sig(c)
				ok(not sigs.has(sg) or sigs[sg] == id, "%s/%s is no other foe's string (%s)" % [id, c.id, sigs.get(sg, "")])
				sigs[sg] = id
	ok(counters.size() == FoeProfile.CHAPTER_I.size(), "each Chapter I foe teaches its own counter (%d)" % counters.size())
	ok(_sig(_combo_of(Db.foes.banneret, "cross")) == _sig(_combo_of(Db.foes.drowned_squire, "cross")), "(the stored Banneret is the duelist template, as the audit found)")
	# the Sentinel: three phases, each with moves of its own and a change of behaviour
	var sp: Dictionary = FoeProfile.apply(Db.foes.ashen_sentinel)
	ok(sp.phases.size() == 3, "the Sentinel keeps three phases")
	var prev_press := 0.0
	var feints := []
	for i in sp.phases.size():
		var ph: Dictionary = sp.phases[i]
		var own := 0
		var nf := 0
		for c: Dictionary in ph.combos:
			var elsewhere := false
			for j in sp.phases.size():
				if j != i:
					for c2: Dictionary in sp.phases[j].combos:
						elsewhere = elsewhere or c2.id == c.id or _sig(c2) == _sig(c)
			own += 0 if elsewhere else 1
			for a: Dictionary in c.attacks:
				nf += 1 if a.has("feint") else 0
		feints.append(nf)
		ok(own >= 2, "the Sentinel's phase %d has moves of its own (%d)" % [i + 1, own])
		ok(float(ph.get("press", 0.0)) > prev_press, "the Sentinel presses harder in phase %d" % [i + 1])
		prev_press = float(ph.get("press", 0.0))
	ok(float(sp.phases[0].get("reach", 0.0)) > 0.0 and not sp.phases[1].has("reach") and not sp.phases[2].has("reach") and not sp.has("reach"), "only the Drill keeps the greatsword's length")
	var gives := false
	for c: Dictionary in sp.phases[2].combos:
		gives = gives or c.get("retreat", false)
	ok(not gives and int(sp.phases[2].get("greed", 0)) > 0, "the Last Order gives no ground and will not be fed on")
	ok(feints[0] == 0 and feints[1] > 0 and feints[2] > 0, "feints begin with the Embers")

func t_profile_rules() -> void:
	# --- feints (the Banneret's bait): an early parry is spent on the pulled blow and the real one lands; a late one is not fooled
	for early: bool in [true, false]:
		var s := mkp("banneret", 5)
		var log := _ev_log(s)
		s.call("_start_combo", _combo_of(s.bd, "bait"), false)
		var nominal := s.time + s.b_windup_total
		ok(absf(s.b_t - (s.b_windup_total - 0.22)) < 0.001, "the feint is broken off 0.22 s before the blow it shows")
		if early:
			while s.time < nominal - 0.26:
				s.tick(1.0 / 120.0)
			s.input_swipe(DuelSim.parry_dir_for(str(s.b_attack.dir)))
		while s.b_idx == 0 and s.b_state == DuelSim.B.WINDUP:
			s.tick(1.0 / 120.0)
		ok(s.b_idx == 1 and s.b_state == DuelSim.B.WINDUP and _evs(log, &"boss_strike").is_empty(), "the bait never lands: the next blow is already coming")
		ok(bool(_evs(log, &"boss_feint")[0].caught) == early, "a parry thrown early is caught by it (%s)" % early)
		if not early:
			to_impact(s, 0.07)
			s.input_swipe(DuelSim.parry_dir_for(str(s.b_attack.dir)))
		var r := _until_strike(s, log)
		ok(r == ("hit" if early else "parried"), "early: the real blow lands; late: it is parried (%s)" % r)
		ok((not _evs(log, &"parry_whiff").is_empty()) == early, "the early parry whiffs on the pulled blow")
	var m := mkp("banneret", 5)
	var mlog := _ev_log(m)
	m.call("_start_combo", _combo_of(m.bd, "measured"), false)
	to_impact(m, 0.26)
	m.input_swipe(DuelSim.parry_dir_for(str(m.b_attack.dir)))
	ok(_until_strike(m, mlog) == "parried", "the same early parry turns an honest blow: only the feint punishes it")
	# --- greed (the Banneret): two cuts in an ordinary opening; the third is turned on the shield and answered
	var g := mkp("banneret", 5)
	g.call("_recover", 3.0, "parry")
	var hp0 := g.b_hp
	for k in 2:
		g.input_swipe("L" if k == 0 else "R")
		run_for(g, 0.3)
	ok(g.b_state == DuelSim.B.RECOVER and g.b_hp < hp0 and g.b_open_cuts == 2, "two cuts land in an ordinary opening")
	var hp2 := g.b_hp
	g.input_swipe("D")
	run_for(g, 0.2)
	ok(g.b_state == DuelSim.B.WINDUP and str(g.b_combo.id) == "greed" and not g.b_attack.parry, "the third is turned and answered with the rim (it cannot be parried)")
	ok(hp2 - g.b_hp < float(g.pl.attack) * 0.2 and g.p_state == DuelSim.P.HURT and int(g.stats.greed) == 1, "it lands as a chip and knocks the blade aside")
	var g2 := mkp("banneret", 5)
	g2.call("_poise_break", "parry")
	for k in 4:
		g2.input_swipe(["L", "R", "D", "U"][k])
		run_for(g2, 0.3)
	ok(g2.b_state == DuelSim.B.STAGGER and int(g2.stats.get("greed", 0)) == 0, "a broken guard is the earned long opening: no allowance there")
	var g3 := mk("banneret", 5)
	g3.call("_recover", 3.0, "parry")
	for k in 3:
		g3.input_swipe(["L", "R", "D"][k])
		run_for(g3, 0.3)
	ok(g3.b_state == DuelSim.B.RECOVER and int(g3.stats.get("greed", 0)) == 0, "the stored Banneret (Phone Test 03) has no allowance")
	# --- wind (the Hollow Soldier): after two strings held off on the guard he stops for breath, open
	var w := mkp("hollow_soldier", 9)
	var wlog := _ev_log(w)
	var turtle := DuelBot.new(w, DuelBot.Style.TURTLE, 9)
	for i in 60 * 90:
		turtle.tick(1.0 / 60.0)
		w.tick(1.0 / 60.0)
		if int(w.stats.get("winded", 0)) > 0 or w.over:
			break
	var strings := 0
	for e: Array in wlog:
		if e[0] == &"poise_break":
			strings = 0
		elif e[0] == &"boss_recover":
			strings += 1
		elif e[0] == &"boss_winded":
			break
	ok(int(w.stats.get("winded", 0)) == 1 and strings == 2 and w.b_state == DuelSim.B.RECOVER and absf(w.b_t - 1.8) < 0.02, "after two strings he stops for 1.8 s, open (%d strings)" % strings)
	# below a third: desperate. No pause for it; longer strings before he breathes
	var d := mkp("hollow_soldier", 9)
	var dlog := _ev_log(d)
	d.b_hp = d.b_hp_max * 0.36
	d.call("_recover", 3.0, "")
	d.input_swipe("L")
	run_for(d, 0.3)
	var pc := _evs(dlog, &"phase_change")
	ok(d.b_phase == 1 and pc.size() == 1 and pc[0].quiet and d.b_state == DuelSim.B.RECOVER and int(d.prof("wind").strings) == 3, "the Soldier turns desperate without a pause (%s)" % str(pc))
	# --- reach (the Pike Sergeant): walk onto the set pike and it meets you; step from a thrust and you are inside
	for answer: bool in [true, false]:
		var k := mkp("pike_sergeant", 4)
		var klog := _ev_log(k)
		k.b_far = true
		k.call("_go_idle", 5.0)
		k.input_swipe("D")
		ok(k.p_state == DuelSim.P.ADVANCE and k.b_state == DuelSim.B.WINDUP and str(k.b_combo.id) == "stop_thrust" and not k.b_attack.parry, "walking onto the pike is met with the point")
		while k.p_state == DuelSim.P.ADVANCE:
			k.tick(1.0 / 120.0)
		if answer:
			k.input_dodge(1)
		var r := _until_strike(k, klog)
		ok(r == ("dodged" if answer else "hit") and k.b_far == (not answer), "stepped from: inside his reach; taken: held off at its length (%s)" % r)
		if answer:
			ok(k.boss_open() and not k.b_far, "and he stands open to the cut")
	var t := mkp("pike_sergeant", 4)
	var tlog := _ev_log(t)
	t.b_far = true
	t.call("_start_combo", _combo_of(t.bd, "long_thrust"), false)
	to_impact(t, 0.15)
	t.input_dodge(-1)
	ok(_until_strike(t, tlog) == "dodged" and not t.b_far and t.boss_open(), "a thrust from full length, stepped from, leaves the knight inside it")
	var stood_off := 0
	var rs := mkp("pike_sergeant", 12)
	var rlog := _ev_log(rs)
	var rb := DuelBot.new(rs, DuelBot.Style.TURTLE, 12)
	run_for(rs, 60.0, rb)
	var last := ""
	for e: Array in rlog:
		if e[0] == &"boss_combo":
			last = str(e[1].id)
		elif e[0] == &"boss_retreat" and last != "haft_shove":
			stood_off += 1
	ok(stood_off >= 2, "he steps back out to the pike's length on his own (%d times in a minute)" % stood_off)
	var plain := mk("pike_sergeant", 4)
	plain.b_far = true
	plain.call("_go_idle", 5.0)
	plain.input_swipe("D")
	ok(plain.b_state == DuelSim.B.IDLE, "the stored Pike Sergeant (Phone Test 03) does not stop-thrust")
	# --- the Rampart Brute: a block does not move him, a dodge buries the axe, armour turns a share of each cut
	var b := mkp("rampart_brute", 6)
	var blog := _ev_log(b)
	b.call("_start_combo", _combo_of(b.bd, "haul_left"), false)
	b.input_block(true)
	ok(_until_strike(b, blog) == "blocked" and is_equal_approx(b.b_poise, b.b_poise_max), "a held haul does not move his poise")
	var b2 := mkp("rampart_brute", 6)
	var b2log := _ev_log(b2)
	b2.call("_start_combo", _combo_of(b2.bd, "haul_left"), false)
	to_impact(b2, 0.12)
	b2.input_dodge(-1 if str(b2.b_attack.dodge) == "L" else 1)
	var p0 := b2.b_poise
	ok(_until_strike(b2, b2log) == "dodged" and is_equal_approx(p0 - b2.b_poise, DuelSim.POISE_DODGE_PERFECT * 1.8), "a dodged haul wears him 1.8 times as hard (%.1f)" % (p0 - b2.b_poise))
	var cut := []
	for s2: DuelSim in [mk("rampart_brute", 3), mkp("rampart_brute", 3)]:
		s2.call("_recover", 3.0, "")
		var h := s2.b_hp
		s2.input_swipe("L")
		run_for(s2, 0.3)
		cut.append(h - s2.b_hp)
	ok(absf(float(cut[1]) / float(cut[0]) - 0.85) < 0.01, "his plate turns 15%% of a cut (%.1f of %.1f)" % [cut[1], cut[0]])
	var sb := mkp("rampart_brute", 6)
	sb.b_hp = sb.b_hp_max * 0.41
	sb.call("_recover", 3.0, "")
	sb.input_swipe("L")
	run_for(sb, 0.3)
	ok(sb.b_phase == 1 and sb.b_state == DuelSim.B.RECOVER and float(sb.prof("armor")) == 0.0 and float(sb.prof("poise_from").parried) == 1.0, "below two fifths the plate splits: no armour, and a parry rocks him")
	# --- the Gate Colossus: a sweep crosses the whole front (no sidestep clears it); the slam cannot be held
	for answer: String in ["dodge", "parry", "block"]:
		for which: String in ["reap_left", "ground_hammer"]:
			var c := mkp("gate_colossus", 2)
			var clog := _ev_log(c)
			c.call("_start_combo", _combo_of(c.bd, which), false)
			if answer == "block":
				c.input_block(true)
			to_impact(c, 0.1)
			if answer == "dodge":
				c.input_dodge(1)
			elif answer == "parry":
				c.input_swipe(DuelSim.parry_dir_for(str(c.b_attack.dir)))
			var r := _until_strike(c, clog)
			var want: String = {"reap_left": {"dodge": "hit", "parry": "parried", "block": "blocked"}, "ground_hammer": {"dodge": "dodged", "parry": "hit", "block": "hit"}}[which][answer]
			ok(r == want, "the Colossus's %s answered by %s: %s (%s)" % [which, answer, want, r])
	# --- the Sentinel's phases change how he fights, not only what he throws
	var sn := mkp("ashen_sentinel", 3)
	var pr0 := sn.press()
	var reach0 := float(sn.prof("reach", 0.0))
	sn.b_phase = 2
	ok(sn.press() > pr0 and float(sn.prof("reach", 0.0)) == 0.0 and reach0 > 0.0 and int(sn.prof("greed", 0)) == 3, "the Last Order presses harder, gives no ground, and allows three cuts")

func t_profile_bots() -> void:
	# the skilled bot wins every Chapter I fight, swipe-spam loses every one (C4 c), with the profiles on
	for id: String in FoeProfile.CHAPTER_I:
		var s := fightp(id, DuelBot.Style.SKILLED, 11)
		ok(s.b_state == DuelSim.B.DEAD, "skilled play beats the profiled %s" % id)
		print("    %-16s profiled skilled: %5.1fs  taken %3d  parries %d/%d  dodges %d  feints %d  greed %d  winded %d  breaks %d" % [id, s.time, int(s.stats.taken),
			s.stats.perfect_parries, s.stats.parries, s.stats.dodges, int(s.stats.get("feints", 0)), int(s.stats.get("greed", 0)), int(s.stats.get("winded", 0)), int(s.stats.get("breaks", 0))])
		ok(s.time < 300.0, "%s is not a slog (%.0fs)" % [id, s.time])
		ok(s.time > 25.0 or not Db.foes[id].boss, "%s is not trivially short (%.0fs)" % [id, s.time])
		var sp := fightp(id, DuelBot.Style.SPAM, 11)
		ok(sp.p_state == DuelSim.P.DEAD, "swipe-spam loses to the profiled %s" % id)
		var wins := 0
		var taken := 0.0
		for sd in 6:
			var sl := fightp(id, DuelBot.Style.SLOPPY, 20 + sd)
			wins += 1 if sl.b_state == DuelSim.B.DEAD else 0
			taken += float(sl.stats.taken)
		print("    %-16s profiled sloppy-timing win rate: %d/6  (taken %d)" % [id, wins, int(taken)])
	var a := fightp("banneret", DuelBot.Style.SLOPPY, 99)
	var b := fightp("banneret", DuelBot.Style.SLOPPY, 99)
	ok(is_equal_approx(a.time, b.time) and is_equal_approx(a.pl.hp, b.pl.hp), "a profiled fight is deterministic per seed")
	# the counter each foe teaches does better than the wrong answer (same seeds)
	var sums := {}
	for case: Array in [["rampart_brute", "dodge", DuelBot.Style.SKILLED, {"prefer": "dodge"}], ["rampart_brute", "parry", DuelBot.Style.SKILLED, {}],
			["banneret", "disciplined", DuelBot.Style.SLOPPY, {}], ["banneret", "greedy", DuelBot.Style.SLOPPY, {"greedy": true}],
			["pike_sergeant", "patient", DuelBot.Style.SLOPPY, {}], ["pike_sergeant", "rush", DuelBot.Style.SLOPPY, {"rush": true}]]:
		var tsum := 0.0
		var hsum := 0.0
		for sd in 6:
			var f := fightp(str(case[0]), int(case[2]), 50 + sd, case[3])
			tsum += f.time
			hsum += float(f.stats.taken)
		sums[str(case[0]) + "/" + str(case[1])] = [tsum / 6.0, hsum / 6.0]
		print("    %-28s mean %5.1fs  taken %5.1f" % [str(case[0]) + " " + str(case[1]), tsum / 6.0, hsum / 6.0])
	ok(float(sums["rampart_brute/dodge"][0]) < float(sums["rampart_brute/parry"][0]), "the Brute falls faster to sidesteps than to parries")
	ok(float(sums["banneret/greedy"][1]) > float(sums["banneret/disciplined"][1]), "greed against the Banneret costs health")
	ok(float(sums["pike_sergeant/rush"][0]) > float(sums["pike_sergeant/patient"][0]), "walking onto the pike makes the fight longer")
	# the Soldier's breath is earned on the guard: held strings tire him, and his breath is where the fight is won
	var dealt := 0.0
	var in_wind := 0.0
	var times := 0
	for sd in 6:
		var ws := mkp("hollow_soldier", 70 + sd, geared(0))
		var wlog := _ev_log(ws)
		run_for(ws, 600.0, DuelBot.new(ws, DuelBot.Style.SKILLED, 70 + sd))
		times += int(ws.stats.get("winded", 0))
		var winded := false
		for e: Array in wlog:
			match e[0]:
				&"boss_winded": winded = true
				&"boss_idle", &"boss_combo", &"boss_stagger": winded = false
				&"boss_hit":
					dealt += float(e[1].dmg)
					in_wind += float(e[1].dmg) if winded else 0.0
	print("    hollow_soldier winded %d times in 6 skilled fights; %d%% of the damage dealt while he breathed" % [times, int(100.0 * in_wind / maxf(dealt, 1.0))])
	ok(times >= 3 and in_wind >= dealt * 0.12, "cuts while the Soldier stops for breath do a real share of the work")

func t_profile_clips() -> void:
	# every attack of every profile is telegraphed by its own clip at the foe's pace (revised timing): the wind-up is
	# shown whole, it moves for at least a quarter second, it is not held longer than a delayed blow should be, and a
	# feint is pulled back before its blade starts down
	var was := FighterRig.led
	FighterRig.led = true
	for id: String in FoeProfile.CHAPTER_I:
		var f: Dictionary = FoeProfile.apply(Db.foes[id])
		var look: Dictionary = f.rig.duplicate()
		for candidate: String in ["res://assets/models/%s.glb" % id, "res://assets/models/cls_%s.glb" % str(f.get("cls", "")).to_lower().replace("-", "_")]:
			if ResourceLoader.exists(candidate):
				look["skin"] = candidate
				break
		var carried: String = Duel.BOSS_WEAPON.get(id, Duel.FOE_WEAPON.get(str(f.rig.get("weapon", "")), ""))
		if carried != "":
			look.merge(Duel.weapon_model(carried))
		var r := FighterRig.new()
		add_child(r)
		r.build(look, true)
		if r.skin == null or not r.skin.ok:
			ok(false, "%s: the rig has its skeleton and clips" % id)
			r.free()
			continue
		var worst_hold := 0.0
		var least_move := 9.0
		var n := 0
		for ph: Dictionary in f.phases:
			for c: Dictionary in ph.combos:
				for i in c.attacks.size():
					var a: Dictionary = c.attacks[i]
					var w := float(a.windup) / float(ph.speed) + (float(c.gap) if i > 0 else 0.0)
					r.guard()
					r.telegraph(DuelSim.dir_vec(str(a.dir)), w, float(a.swing), str(a.kind))
					var au: Dictionary = r.get("_au")
					var tag := "%s/%s[%d] %s %s" % [id, c.id, i, a.dir, a.kind]
					ok(not au.is_empty() and au.get("led", false), "%s is led by an owned clip" % tag)
					if au.is_empty():
						continue
					n += 1
					var moving := float(au.wu)
					var blow := float(au.hit) - float(au.from)
					var held := maxf(float(au.from) - moving - float(au.settle) / float(au.rate), 0.0)
					var delayed: bool = c.tags.has("anti_parry") and not a.has("feint") and i == 0
					ok(float(au.full) <= w * r.led_pace() * FighterRig.LED_FAST + 0.01, "%s: the clip's wind-up (%.2f) is shown whole in %.2f s" % [tag, float(au.full), w])
					# (a thrust's draw-back is inside its drive in the owned two-handed clip: 0.24 s of motion; cuts are held to 0.25)
					ok(moving + blow >= (0.22 if str(a.kind) in ["thrust", "lunge"] else 0.25), "%s: in motion for %.2f s" % [tag, moving + blow])
					ok(held <= (1.8 if delayed else 1.1), "%s: held %.2f s at the top" % [tag, held])
					if a.has("feint"):
						ok(float(au.from) >= w - float(a.feint) - 0.001, "%s: the feint is pulled back before the blade starts down" % tag)
					worst_hold = maxf(worst_hold, 0.0 if delayed else held)
					least_move = minf(least_move, moving + blow)
		print("    %-16s %2d blows clip-led; least motion %.2f s, longest hold (not a delayed blow) %.2f s, pace %.2f" % [id, n, least_move, worst_hold, r.led_pace()])
		r.free()
	FighterRig.led = was

# ------------------------------------------------------------------ weapon-core abilities (RPG v2, `rpg2`)
func t_core_abilities() -> void:
	var se := {"id": "singing_edge", "name": "Singing Edge", "charge": {"on": "perfect_parry", "need": 3}, "effect": {"ignore_guard": true, "ward_cut": true, "damage_pct": 40}}
	var was := Game.rpg2()
	Game.set_rpg2(true)
	var data: Dictionary = Db.progression.abilities.singing_edge
	ok(str(data.charge.on) == "perfect_parry" and int(data.charge.need) == 3 and bool(data.effect.ignore_guard) and bool(data.effect.ward_cut) and int(data.effect.damage_pct) == 40, "Singing Edge here is the RPG data's (three perfect parries; through guard and ward, +40%)")
	# Generation I with the Warden's Blade (21) against the Chapter I roster, stored and profiled
	var fp := Game.fighter_profile(1)
	var st := Stats.compute(fp, Db.items, Db.classes)
	var ab: Array = Progression.ready_abilities(fp)
	if ab.is_empty():
		ab = [se]       # (the house core's abilities are not active on the forebear's blade yet: WS2; the rule is tested with it)
	print("    Warden's Blade: attack %.1f, abilities %s" % [float(st.attack), str(ab.map(func(x: Dictionary) -> String: return str(x.id)))])
	for id: String in FoeProfile.CHAPTER_I:
		for profiled: bool in [false, true]:
			var res := []
			for style: int in [DuelBot.Style.SKILLED, DuelBot.Style.SPAM]:
				var s := DuelSim.new()
				s.setup(st, FoeProfile.apply(Db.foes[id]) if profiled else Db.foes[id], 11, {"combos": Db.combos, "abilities": ab})
				run_for(s, 600.0, DuelBot.new(s, style, 11))
				res.append(s)
			ok(res[0].b_state == DuelSim.B.DEAD and res[1].p_state == DuelSim.P.DEAD, "Warden's Blade: skilled play beats the %s %s, spam loses" % ["profiled" if profiled else "stored", id])
			ok(res[0].time < 300.0, "and it is not a slog")
			print("    %-16s %-8s Warden's Blade skilled %5.1fs (taken %d, abilities %d)" % [id, "profiled" if profiled else "stored", res[0].time, int(res[0].stats.taken), int(res[0].stats.get("abilities", 0))])
	Game.set_rpg2(was)
	# charging: three perfect parries, and only perfect ones
	var s := mkp("ashen_sentinel", 4, {}, {"abilities": [se]})
	var log := _ev_log(s)
	var sweep := _combo_of(s.bd, "drill_sweep_l")
	for k in 4:
		s.call("_start_combo", sweep, false)
		to_impact(s, 0.2 if k == 0 else 0.07)       # the first a parry that is good, not perfect
		s.input_swipe(DuelSim.parry_dir_for(str(sweep.attacks[0].dir)))
		_until_strike(s, log)
		ok(s.ability_armed.is_empty() == (k < 3), "after %d parries (%d perfect) Singing Edge is %s" % [k + 1, k, "ready" if k == 3 else "not yet ready"])
	ok(_evs(log, &"ability_ready").size() == 1 and _evs(log, &"ability_charge").size() == 3, "three charges, one ready")
	# the ready cut: through a raised guard, at its whole weight and 40% more, through armour; then it is spent
	s.call("_end_opening")
	s.call("_go_idle", 5.0)
	var hp := s.b_hp
	s.input_swipe("L")
	run_for(s, 0.3)
	var dealt := hp - s.b_hp
	var full := float(s.pl.attack) * 1.4
	ok(dealt >= full * 0.95 - 0.01 and dealt <= full * 1.05 + 0.01 and s.b_reckless == 0, "Singing Edge goes through his raised guard and his armour at +40%% (%.1f of %.1f)" % [dealt, full])
	ok(s.ability_armed.is_empty() and int(s.stats.abilities) == 1, "and is spent")
	hp = s.b_hp
	s.input_swipe("R")
	run_for(s, 0.3)
	ok(hp - s.b_hp < float(s.pl.attack) * 0.2, "the next cut into the guard is a chip again")
	# without the switch the duel passes none: nothing charges
	var off := mkp("ashen_sentinel", 4)
	ok(off.abilities.is_empty(), "no abilities unless the duel is given them (rpg2 off)")
