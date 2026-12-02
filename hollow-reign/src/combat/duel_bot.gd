class_name DuelBot
extends RefCounted
## Scripted players. Used by the tests to prove fairness, and by the
## screenshot/attract mode to drive a duel without a human.

enum Style { SKILLED, SPAM, TURTLE, SLOPPY }

var sim: DuelSim
var style: int = Style.SKILLED
var rng := RandomNumberGenerator.new()
var _plan := {}          # response planned for the current telegraphed attack
var _next_attack := 0.0
var _alt := 0
var _spam_t := 0.0
var _tap_t := 0.0
## Habits the tests set to compare a foe's taught counter with the wrong one (behaviour profiles): `prefer` "dodge"
## steps from every blow that can be stepped from, "guard" holds every blow that can be held (parry, else block);
## `greedy` cuts on past a foe's greed allowance (a bot otherwise stops there, as a player who knows him would);
## `rush` walks in on a foe standing off at its weapon's length.
var prefer := ""
var greedy := false
var rush := false
## Taps per second in a blade struggle, by style: practised hands win them, hesitant ones often do not.
const TAP_RATE := {Style.SKILLED: 9.0, Style.SPAM: 7.0, Style.TURTLE: 4.0, Style.SLOPPY: 5.2}
const CUTS := ["L", "R", "D", "UL", "DR", "U"]

func _init(s: DuelSim, st: int = Style.SKILLED, seed_value: int = 1) -> void:
	sim = s
	style = st
	rng.seed = seed_value
	sim.ev.connect(_on_ev)
	# dev: `-- --struggle` makes every eligible parry lock blades, so a capture can show one
	if OS.get_cmdline_user_args().has("--struggle"):
		sim.force_struggle = true

func _on_ev(n: StringName, d: Dictionary) -> void:
	if n == &"struggle_start":
		_tap_t = 0.3                      # the moment it takes to see what has happened
		if OS.get_cmdline_user_args().has("--struggle"):
			print("struggle_start frame=%d t=%.1f" % [Engine.get_process_frames(), Engine.get_process_frames() / 30.0])      # dev: where to point a capture
		_plan = {}
		return
	if n != &"boss_telegraph" or style == Style.SPAM:
		return
	var a: Dictionary = d.attack
	var impact: float = sim.time + float(d.windup)
	var lead := 0.07
	if style == Style.SLOPPY:
		lead = rng.randf_range(0.02, 0.42)   # human-ish timing error
	if sim.force_struggle and DuelSim.heavy_attack(a):
		lead = 0.2                           # dev: a good parry, not a perfect one, so blades can lock
	if style == Style.TURTLE:
		_plan = {"kind": "block", "at": impact - 0.3}
	elif prefer == "dodge" and a.dodge != "none":
		_plan = {"kind": "dodge", "side": 1 if a.dodge == "R" else -1, "at": impact - lead - 0.05}
	elif prefer == "guard" and not a.parry and not a.unblockable:
		_plan = {"kind": "block", "at": impact - 0.3}
	elif a.parry:
		_plan = {"kind": "parry", "dir": DuelSim.parry_dir_for(a.dir), "at": impact - lead}
	elif a.dodge != "none":
		_plan = {"kind": "dodge", "side": 1 if a.dodge == "R" else -1, "at": impact - lead - 0.05}
	else:
		_plan = {"kind": "block", "at": impact - 0.3}

func tick(dt: float) -> void:
	if sim.over or sim.paused:
		return
	if sim.b_state == DuelSim.B.STRUGGLE:
		_tap_t -= dt
		if _tap_t <= 0.0:
			var gap: float = 1.0 / float(TAP_RATE[style])
			_tap_t = gap * (rng.randf_range(0.7, 1.6) if style == Style.SLOPPY else 1.0)
			sim.input_struggle_tap()
		return
	if style == Style.SPAM:
		_spam_t -= dt
		if _spam_t <= 0.0:
			_spam_t = 0.14
			sim.input_swipe("L")
		return
	if style != Style.TURTLE:
		# spend the meters the way a player would
		if sim.surge >= DuelSim.SURGE_MAX and sim.b_state == DuelSim.B.IDLE and sim.p_state == DuelSim.P.FREE:
			sim.input_surge()
		if sim.relic >= DuelSim.RELIC_MAX and sim.pl.hp < sim.pl.max_hp * 0.55:
			sim.input_relic()
	# the turtle keeps the guard up whenever a blow is coming, and lowers it between strings so the shield can recover
	var want_block := style == Style.TURTLE and sim.b_state == DuelSim.B.WINDUP
	if not _plan.is_empty():
		if _plan.kind == "block":
			want_block = sim.time >= float(_plan.at) and sim.b_state == DuelSim.B.WINDUP
			if sim.b_state != DuelSim.B.WINDUP:
				_plan = {}
		elif sim.time >= float(_plan.at):
			if _plan.kind == "parry":
				sim.input_swipe(_plan.dir)
			else:
				sim.input_dodge(_plan.side)
			_plan = {}
	sim.input_block(want_block)
	# free cutting: any line lands in an opening, as fast as the weapon allows. The next swipe is made while the
	# last cut is still recovering, so it is queued and fires on the cancel frame, as a quick hand's would.
	var can_cut: bool = sim.p_state == DuelSim.P.FREE or (sim.p_state == DuelSim.P.SWING and sim.p_swing.get("landed", false) and sim.p_buffer.is_empty())
	var greed := int(sim.prof("greed", 0))
	if greed > 0 and not greedy and sim.b_state == DuelSim.B.RECOVER and sim.b_open_cuts >= greed:
		can_cut = false                       # his allowance is taken: guard again
	if rush and sim.b_far and sim.b_state == DuelSim.B.IDLE and sim.p_state == DuelSim.P.FREE and sim.time >= _next_attack:
		_next_attack = sim.time + 0.4
		sim.input_swipe("D")                  # (from the foe's length a swipe is a step in)
	if sim.boss_open() and can_cut and sim.time >= _next_attack:
		if sim.pl.stamina > sim.pl.swing_cost:
			_alt = (_alt + 1) % CUTS.size()
			var cut: String = CUTS[_alt]
			if sim.rift_dir != "" and style == Style.SKILLED:
				cut = sim.rift_dir            # the shown line: the counter, the telling blow
			elif cut == sim.p_last_dir:
				cut = CUTS[(_alt + 1) % CUTS.size()]
			sim.input_swipe(cut)
			_next_attack = sim.time + 0.02
	elif style == Style.SLOPPY and sim.b_state == DuelSim.B.IDLE and not sim.b_far and sim.p_state == DuelSim.P.FREE and sim.time >= _next_attack and sim.pl.stamina > sim.pl.max_stamina * 0.6:
		# pressing a foe that is not open: the cut is real, and is turned on its guard
		_next_attack = sim.time + 0.5
		if rng.randf() < 0.2:
			sim.input_swipe(CUTS[rng.randi() % CUTS.size()])
