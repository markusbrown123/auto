class_name Duel
extends Node3D
## One fight: owns the simulation and presents it (rigs, camera, effects,
## sound, haptics, HUD). Emits `finished` when the duel is decided.

signal finished(won: bool, sim: DuelSim)
## The story took the fight (DuelSim `end_on`, or a scene calling sim._story_end): neither won nor lost.
signal interrupted(how: String, sim: DuelSim)

enum Stage { INTRO, FIGHT, FINISHER, DEATH, DONE }

var sim := DuelSim.new()
var bot: DuelBot
var foe: Dictionary
var arena: Arena
var player_rig: FighterRig
var foe_rig              # FighterRig or DragonRig: same interface
var cam: Camera3D
var hud: DuelHud
var stage: int = Stage.INTRO
var gap := 3.0

var _freeze := 0.0
var _slow := 0.0
var _trauma := 0.0
var _clock := 0.0
var _stage_t := 0.0
var director: CamDirector     # owns the camera pose (src/combat/cam_director.gd, docs/CAMERA_BIBLE.md)
var _whoosh_at := -1.0
var _whoosh_heavy := false
var _blade_base_emission := Color.BLACK
var _blade_had_emission := false
var _intro_card: Control
var _noise := FastNoiseLite.new()
var _sparks: Array = []
var fx: Fx                    # pooled contact effects (src/fx/fx.gd)
var _result_sent := false
## Footwork. The fighters stand on a line through the arena's centre; the line turns as they circle,
## and each has an offset along it for advancing, giving ground and being driven back.
var ring := 0.0
var ring_cam := 0.0
var ring_dir := 1.0
var f_back := 0.6
var f_back_t := 0.6
var p_back := 0.0
var p_back_t := 0.0
var p_side := 0.0             # sideways distance the knight is off the line, mid-sidestep
var p_side_owed := 0.0        # sidestep still to be taken
var training := false
var _glinted := false
## Story hooks (generational scenes). `beat_hook`: awaited at a story beat with the event ({foe, phase, low}), the
## fight held exactly where it is. `story`: options given to setup under "story": {pre_scene (played before the
## foe's own first words), quiet_end (no last words or companion lines after a win), yield (at no health the foe
## lowers its blade instead of being cut down)}.
var beat_hook: Callable
var story := {}
## Onboarding: learn by doing. Each step waits for the thing itself to be done once.
var _lesson := -1
var _lesson_count := 0
## Each lesson: what to do in a few big words, why in one plain line, and the stroke to draw (if any).
## The fourth entry is what completes the step and what is demonstrated on screen:
## "cuts" three cuts · "combo:<id>" that combination (its stroke list comes from combos.json) · "parry" · "dodge" · "roll" · "block" · "stamina".
const LESSONS := [
	["SWIPE TO STRIKE", "Drag a finger across your foe, any direction. Land three cuts.", ["R"], "cuts"],
	["LEFT, THEN RIGHT", "Two cuts in a pattern end in a harder blow. There are more patterns to find.", [], "combo:double_slash"],
	["PARRY", "Swipe INTO the blow as its blade glints.", [], "parry"],
	["DODGE", "Tap the lit arrow as the blow comes.", [], "dodge"],
	["ROLL", "Tap the same arrow twice, quickly, to roll clear.", [], "roll"],
	["BLOCK", "Hold the shield and let the blow land on it.", [], "block"],
	["THREE CUTS", "Longer patterns hit harder. This one cracks its poise.", [], "combo:armor_splitter"],
	["STAMINA", "Every cut, parry and dodge spends the green bar. Cut until it runs low, then let it return.", ["L", "R"], "stamina"],
	# the two rings beside the bars fill and light during the lesson: they are named here, each with one tap
	["SURGE", "The amber ring fills as you fight. It is full now: tap it, and your foe is thrown open.", [], "surge"],
	["RELIC", "The blue ring is your relic. When it is full and you are hurt, tap it to close your wounds.", [], "relic"],
]
const LESSON_PAD_WAIT := 9.0     # seconds a ring's step waits for its tap before the lesson moves on by itself
## What the defence just bought, said the moment it works, so cause and effect are unmistakable.
const LESSON_PAYOFF := {"parry": ["PARRIED", "Each parry wears its poise down. Break it for a long opening."], "dodge": ["IT MISSED", "A clean dodge leaves it off balance for a moment."], "block": ["BLOCKED", "The shield holds, at a cost in stamina. Answer quickly."]}
var _lesson_strike := false      # the defence worked; now the lesson waits for the answering cut
var _lesson_t := 0.0             # time spent in the stamina step
var _lesson_low := false         # stamina has been seen below 40% in the stamina step
var _lesson_watching := false
var _break_from := ""            # what broke the foe's poise last ("parry", "struggle", "dodge", "block", "cut")
var _struggle_pt := Vector3.ZERO # where the locked blades cross

func _lesson_kind(step: int = -2) -> String:
	var i := _lesson if step == -2 else step
	return str(LESSONS[i][3]) if i >= 0 and i < LESSONS.size() else ""

## First step of a given kind ("parry", "dodge", "roll", "block", "stamina"), or -9.
func _lesson_step(kind: String) -> int:
	for i in LESSONS.size():
		if str(LESSONS[i][3]) == kind:
			return i
	return -9

## What a step shows on screen: [stroke directions, pads to light]. Every step has one or the other.
func _lesson_demo(step: int) -> Array:
	var kind := _lesson_kind(step)
	var a: Dictionary = sim.lesson_attack()
	var pad := "right" if str(a.get("dodge", "any")) == "R" else "left"
	match kind:
		"parry":
			return [[DuelSim.parry_dir_for(str(a.get("dir", "L")))], {}]      # the stroke INTO the blow
		"dodge":
			return [[], {pad: "tap"}]
		"roll":
			return [[], {pad: "double"}]
		"block":
			return [[], {"block": "hold"}]
		"stamina":
			return [LESSONS[step][2], {"stamina": "watch"}]
		"surge", "relic":
			return [[], {kind: "tap"}]
	if kind.begins_with("combo:"):
		for c in Db.combos:
			if str(c.id) == kind.trim_prefix("combo:"):
				return [c.seq, {}]
	return [LESSONS[step][2], {}]

## Puts the current step on screen and sets the foe to match: open for cutting steps, attacking for defensive ones.
func _lesson_show() -> void:
	if not _lesson_watching:
		_lesson_watching = true
		# dev: `-- --screen=lesson --step=N` starts at step N (0-based), so each step can be captured directly
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--step="):
				_lesson = clampi(int(arg.trim_prefix("--step=")), 0, LESSONS.size() - 1)
		_lesson_watch()
	_lesson_t = 0.0
	_lesson_low = false
	sim.lesson_hold(not _lesson_kind() in ["parry", "dodge", "roll", "block"])
	sim.lesson_charge(_lesson_kind())      # the ring being named is full for its step (and the knight a little hurt for the relic's)
	var demo := _lesson_demo(_lesson)
	hud.lesson_text(str(LESSONS[_lesson][0]), str(LESSONS[_lesson][1]), demo[0], false, demo[1])

## The per-frame part of the lesson: the stamina step's condition, and slowing the taught blow for the parry.
func _lesson_watch() -> void:
	var dev_press := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--press="):
			dev_press = arg.trim_prefix("--press=")       # dev captures: show a pad as held
	while is_inside_tree() and _lesson >= 0:
		await get_tree().process_frame
		if not is_inside_tree() or _lesson < 0:
			return
		_lesson_stamina_tick(get_process_delta_time())
		_lesson_pad_tick(get_process_delta_time())
		# the taught blow slows as it arrives, so the moment to swipe can be seen (lesson only)
		if _lesson_kind() == "parry" and not _lesson_strike and sim.b_state == DuelSim.B.WINDUP and sim.b_t <= 0.6:
			_slow = maxf(_slow, 0.1)
		if dev_press == "block":
			hud.pad_block.held = true

## Stamina step: done once the bar has been run below 40% and has come back above 70%, or after ten seconds.
func _lesson_stamina_tick(dt: float) -> void:
	if _lesson_kind() != "stamina":
		return
	_lesson_t += dt
	var f: float = float(sim.pl.stamina) / float(sim.pl.max_stamina)
	if f < 0.4:
		_lesson_low = true
	if (_lesson_low and f > 0.7) or _lesson_t >= 10.0:
		_lesson_done(_lesson)

## The surge and relic steps: done by the tap itself (`_on_ev`), or passed over after LESSON_PAD_WAIT.
func _lesson_pad_tick(dt: float) -> void:
	if not _lesson_kind() in ["surge", "relic"]:
		return
	_lesson_t += dt
	if _lesson_t >= LESSON_PAD_WAIT:
		_lesson_done(_lesson)

func _lesson_defended(step: int) -> void:
	if step < 0 or _lesson != step or _lesson_strike:
		return
	_lesson_strike = true
	_slow = 0.0
	Sfx.play("loot", -8.0, 1.4)
	var kind := _lesson_kind()
	if kind == "roll":
		# rolling clear is the whole lesson: nothing to answer
		hud.lesson_demo_clear()
		hud.toast("ROLLED CLEAR", Color("#8fe39a"), 0.9)
		_lesson_done(step)
		return
	# the indicator goes at once; the payoff and the stroke for the answering cut take its place
	hud.lesson_text(str(LESSON_PAYOFF[kind][0]) + "  ·  SWIPE TO STRIKE", str(LESSON_PAYOFF[kind][1]), ["R"], true)

## A cut landed during the lesson.
func _lesson_hit(d: Dictionary) -> void:
	var kind := _lesson_kind()
	if _lesson_strike:
		_lesson_done(_lesson)      # the answering cut landed: lesson learned
	elif kind == "cuts":
		_lesson_count += 1
		if _lesson_count >= 3:
			_lesson_done(_lesson)
	elif kind.begins_with("combo:") and str(d.get("combo_id", "")) == kind.trim_prefix("combo:"):
		_lesson_done(_lesson)

func _lesson_done(step: int) -> void:
	if _lesson != step:
		return
	_lesson += 1
	_lesson_count = 0
	_lesson_strike = false
	Sfx.play("loot", -6.0, 1.2)
	if _lesson >= LESSONS.size():
		_lesson = -1
		hud.lesson_demo_clear()
		hud.lesson_text("", "", [])
		hud.toast("THE OLD LESSONS HOLD", UI.GOLD, 1.4)
		await get_tree().create_timer(1.8).timeout
		_result_sent = true
		stage = Stage.DONE
		finished.emit(true, sim)      # no death, no last words: the real fight follows
		return
	_lesson_show()

## Mid-battle story beat: the scene to play when this foe's second phase begins, or "" for none.
## Only foes who hold a conversation (speech category C), only once per save, only if the scene has been written.
static func beat_scene(foe_id: String) -> String:
	if Companion.speech(foe_id) != "C" or Game.profile.is_empty() or Game.profile.flags.has("beat_" + foe_id):
		return ""
	var id := Companion.voice_key(foe_id) + "_beat"
	return id if Story.has_scene(id) else ""

## Stops the fight exactly where it is, lets them speak, and takes it up again. Skipped on every later attempt.
func _story_beat(d: Dictionary = {}) -> void:
	var id := Duel.beat_scene(str(foe.id)) if int(d.get("phase", 1)) == 1 and not d.get("low", false) else ""
	if id == "" and not beat_hook.is_valid():
		return
	if id != "":
		Game.profile.flags["beat_" + str(foe.id)] = true
	sim.paused = true                 # DuelSim.tick and the bot do nothing while this is set: state is kept exactly
	_on_block(false)
	hud.cue.clear()
	hud.set_combat_visible(false)
	if "director" in self and director:
		director.cue("story_beat", {"on": true})
	Companion.leave_combat()
	if id != "":
		await Story.play(id, true)
	if beat_hook.is_valid() and is_inside_tree():
		await beat_hook.call(d)
	if not is_inside_tree():
		return
	if stage == Stage.FIGHT:
		Companion.enter_combat(self)
	if "director" in self and director:
		director.cue("story_beat", {"on": false})
	if stage == Stage.FIGHT:
		hud.set_combat_visible(true)
	sim.paused = false

## Blade struggle: both hold the crossed blades where they met; re-pinned on every tap to sustain the lock.
## (Against another blade the lock is a bind the two bodies fight over, see `_struggle_tick`; this is what a foe that
## is not a FighterRig still gets.)
func _struggle_lock(hold: float) -> void:
	if foe_rig is FighterRig:
		return
	_struggle_pt = player_rig.chest_point().lerp(foe_rig.chest_point(), 0.45)
	player_rig.clash(_struggle_pt, hold)

var _struggle_u := 0.0        # share of the taps made, eased
var _struggle_shove := 0.0    # the last tap's shove, dying away
var _struggle_since := 9.0    # seconds since the last tap
var _struggle_on := false
var _struggle_fitted := false # the foe's blade has been fitted to the bind at least once

## The bind, every frame it lasts: the crossing of the two blades is one point in the world that both fighters hold
## their steel on (FighterRig.bind), in front of the knight at the height of the face. Each tap shoves it toward the
## foe; when the taps stop the foe bears back in and down. So the tapping is seen as it is felt: the knight's weight
## going in behind the blade a shove at a time, the foe bent back as the count fills, both blades grinding at the cross.
func _struggle_tick(dt: float) -> void:
	var on: bool = stage == Stage.FIGHT and sim.b_state == DuelSim.B.STRUGGLE and sim.p_state == DuelSim.P.STRUGGLE and foe_rig is FighterRig
	if not on:
		if _struggle_on:
			_struggle_on = false
			player_rig.release_bind()
			foe_rig.release_bind()
		return
	if not _struggle_on:
		_struggle_on = true
		_struggle_fitted = dt <= 0.0      # (taken on the frame the lock begins, the foe's blade is already laid on it)
		_struggle_u = 0.0
		_struggle_shove = 0.0
		_struggle_since = 0.0
	_struggle_since += dt
	_struggle_u = lerpf(_struggle_u, float(sim.s_taps) / maxf(float(sim.s_need), 1.0), 1.0 - exp(-dt * 9.0))
	_struggle_shove = maxf(0.0, _struggle_shove - dt * 4.5)
	var sag := smoothstep(0.12, 0.7, _struggle_since) * (1.0 - 0.5 * _struggle_u)
	var push := clampf(-0.35 + 1.25 * _struggle_u + 0.45 * _struggle_shove - 0.5 * sag, -0.8, 1.0)
	_struggle_pt = _bind_point(push, sag)
	foe_rig.bind(_struggle_pt, -push, 0.2, dt <= 0.0)
	# the knight's blade is laid on the foe's steel where that really is (a giant's arm does not always bring its
	# blade down to the knight's eye: the crossing is then as high as its blade is)
	var on_foe: Vector3 = _struggle_pt
	if _struggle_fitted:
		on_foe = Geometry3D.get_closest_point_to_segment(_struggle_pt, foe_rig.weapon_r.global_position.lerp(foe_rig.blade_tip(), 0.25), foe_rig.blade_tip())
	_struggle_fitted = true
	player_rig.bind(on_foe, push, 0.2, dt <= 0.0)
	if FighterRig.feel and director != null and director._duel_lens() and cam != null and not cam.is_position_behind(_struggle_pt):
		# (the TAP target over the crossing of the blades, as the duel lens shows it; eased, so the tremor is not in it)
		hud.struggle_at(cam.unproject_position(_struggle_pt), 1.0 - exp(-dt * 12.0))

## The knight's own voice (the owner's pack takes, one pool per body): "effort", "pain" or "breath". Sfx lets one be
## heard at a time and none within 0.45 s of the last, so a flurry is not a grunt on every blow.
func _knight_voice(what: String, vol: float = 0.0) -> void:
	Sfx.play("%s_%s" % [what, "f" if str(Game.profile.get("body", "m")) == "f" else "m"], vol)

## Where the locked blades cross: on the line from the knight to the foe, an arm and half a blade in front of the
## knight, at the knight's eye; carried toward the foe as the knight wins it, back and lower as the foe bears in.
func _bind_point(push: float, sag: float) -> Vector3:
	var k: Vector3 = player_rig.global_position
	var to: Vector3 = foe_rig.global_position - k
	to.y = 0.0
	var gap := to.length()
	to = to.normalized() if gap > 0.1 else -player_rig.global_basis.z
	var ks: float = player_rig.scale.y
	var out := minf((0.64 + 0.26 * push) * ks, gap * 0.62)
	var tremor := Vector3(sin(_clock * 43.0), sin(_clock * 37.0 + 1.0), 0.0) * 0.004 * (1.0 + _struggle_shove)
	return k + to * out + Vector3.UP * (1.54 + 0.1 * push - 0.08 * sag) * ks + tremor

## Where the two blades really touch now (the crossing as fitted, not as asked for): sparks come off this.
func _blades_cross() -> Vector3:
	if not (foe_rig is FighterRig) or foe_rig.weapon_r == null or player_rig.weapon_r == null:
		return _struggle_pt
	var near := Geometry3D.get_closest_points_between_segments(player_rig.weapon_r.global_position, player_rig.blade_tip(), foe_rig.weapon_r.global_position, foe_rig.blade_tip())
	return near[0].lerp(near[1], 0.5)
var foot := {"circle": 0.08, "keep": 0.7}
const SHIELD_OUT := 0.3       # metres in front of the knight's body a raised shield takes a blow
## The knight's step into a cut (feel pass, 2026-12-03): the rules land a sword cut 0.16 s after the swipe, and the knight
## stood 2.6 m off a man-sized foe, a metre beyond what any cut reaches; eased in at 6 a second, the step had covered
## 60% of the way by then, so cuts were scored with the blade 0.2-0.6 m short of the body (`tests/feel.gd`). Now the step
## arrives on the contact frame (no faster than STEP_IN_MAX), and while the foe stands open the knight presses in to
## cutting range, so the cuts of an opening are not each a lunge.
const STEP_IN_MAX := 9.0      # m/s: the fastest the knight closes into a cut (a lunge; 6.5 left a twin cut after a dodge 0.3 m short)
const OPEN_IN := 12.0         # 1/s: how fast the knight closes on an opening (the usual footwork is 6)
var _p_back_drawn := 0.0      # where the knight and the foe stood when the poses now drawn were taken
var _f_back_drawn := 0.0
const BODY_ROOM := 0.06       # metres kept between the two trunks over the ground (FighterRig.body_radius each)
const HEAD_ROOM := 0.65       # metres the knight's trunk stays short of an open foe's head along the line between them
const LEG_ROOM := 0.2         # metres of floor kept between the knight's foremost leg and the foe's legs, along the line between them (0.08 read as toe to toe)
const LEG_EASE := 1.5         # m/s: how fast the room a stride needed is given back
static var leg_floor: bool = not OS.get_cmdline_user_args().has("--nolegfloor")      # (dev: the trunks-only spacing of feel pass 3, to compare)
var _in_tick := false         # the rules are being advanced (what they start now starts at the end of this frame)
const WIND_ROOM := 0.3        # metres of floor between a foe's legs and the knight's as it steps in to strike
const WIND_MAX := 0.3         # metres at most it stands off its own striking distance for that
var _wind_need := -1e9
var _leg_need := -1e9         # p_back + f_back at which the legs last stood LEG_ROOM apart (eased down)
const GUARD_MEET := 0.3       # metres in front of the body a foe's raised guard meets a cut
const CUT_ROOM := 0.18        # metres past the blade's reach (per foe scale) that the step aims for
var _cut_reach := -1.0        # the reach of the knight's recent cuts (an opening is pressed to it)

## p_back that stands the knight `reach` from the foe, never so close that the bodies meet.
func _cut_back(reach: float) -> float:
	var s := float(foe.rig.scale)
	var least := 0.8 + 0.35 * s          # centre to centre
	# (where the foe is going, not where it stands: a foe stepping back out of its own blow carried the first cut of
	# the punish 0.3-0.6 m short, feel pass 3)
	var fb := maxf(f_back, minf(f_back_t, f_back + 0.6))
	return clampf(reach + CUT_ROOM * s - gap - fb, least - gap - fb, 0.3)
var _strike_back := 0.0       # how far back the foe stood to throw its last blow (kept until the blade has stopped)
const KEEP_CLOSE := 0.25      # share of a foe's authored stand-off it actually keeps while prowling: close enough to feel engaged
var _can_step := true
var _voice_key := ""
var _intro_talk := false


## Where the knight and the foe stand from the duel's middle as it opens (the road stands them there before it begins).
static func stand_off(f: Dictionary) -> Array:
	var g := 2.5 + (float(f.rig.scale) - 1.0) * 1.5
	return [g * 0.5, g * 0.5 + float(f.get("footwork", {"keep": 0.7}).get("keep", 0.7))]

## Fought where it was met (Stage 3B): {xf: the duel's frame in the world, arena: the place's Arena, cam: the road
## camera's transform and fov to come from}. Empty: the duel builds its own arena at the origin.
var place := {}
const BLEND := 1.4
var _blend_t := -1.0
var _blend_from := Transform3D.IDENTITY
var _blend_fov := 50.0

func setup(foe_id: String, opts: Dictionary = {}) -> void:
	# the combat feel pass (in testing, `--combat_feel`), read once a fight like the foes' profiles below
	FighterRig.feel = FighterRig.feel_asked()
	foe = FoeProfile.foe(foe_id)      # its behaviour profile when those are on (in testing, `--newfoes`), else as stored
	var region: Dictionary = Db.region_by_id.get(foe.region, Db.regions[0])
	place = opts.get("place", {})
	if not place.is_empty() and place.get("arena") is Arena and is_instance_valid(place.arena):
		transform = place.xf
		arena = place.arena
	else:
		place = {}
		arena = Arena.new()
		add_child(arena)
		arena.build(Arena.theme_for(region.theme, str(foe.get("arena", ""))))
	fx = Fx.new()
	add_child(fx)
	fx.ground = Color(arena.theme.floor)
	gap = 2.5 + (float(foe.rig.scale) - 1.0) * 1.5

	player_rig = FighterRig.new()
	add_child(player_rig)
	player_rig.build(player_look(), false)
	player_rig.position = Vector3(0, 0, gap * 0.5)
	foe_rig = DragonRig.new() if str(foe.rig.get("kind", "")) == "dragon" else FighterRig.new()
	add_child(foe_rig)
	var foe_look: Dictionary = foe.rig.duplicate()
	# a generated model for this foe, or for its class, replaces the primitive body when present
	for candidate in ["res://assets/models/%s.glb" % foe_id, "res://assets/models/cls_%s.glb" % str(foe.get("cls", "")).to_lower().replace("-", "_")]:
		if foe_rig is DragonRig and candidate.contains("/cls_"):
			continue      # a dragon keeps its breed's own model; the class models are humanoid
		if ResourceLoader.exists(candidate):
			foe_look["skin"] = candidate
			if not foe.boss:
				foe_look["skin_tint"] = foe.rig.get("metal", "#888888")
			break
	dress_foe(foe_look)
	var carried: String = BOSS_WEAPON.get(foe_id, FOE_WEAPON.get(str(foe.rig.get("weapon", "")), ""))
	if carried != "":
		foe_look.merge(weapon_model(carried))
	foe_rig.build(foe_look, true)
	foe_rig.position = Vector3(0, 0, -gap * 0.5)
	foe_rig.rotation.y = PI
	foot = foe.get("footwork", foot)
	# dragons ride the same turning line as everyone else: they circle, close and give ground too
	_can_step = true
	player_rig.walking = true
	player_rig.combat_steps = true
	if foe_rig is FighterRig:
		foe_rig.walking = true
		foe_rig.combat_steps = true
	f_back = float(foot.keep)
	f_back_t = f_back

	# the key follows the fight; its colour and strength are the region's (Arena.THEMES key / key_e)
	var key := SpotLight3D.new()
	key.light_color = Color(str(arena.light("key")))
	key.light_energy = float(arena.light("key_e"))
	key.light_specular = 0.6
	key.spot_range = 18.0
	key.spot_angle = 40.0
	key.spot_attenuation = 0.6
	key.shadow_enabled = false
	add_child(key)
	key.position = Vector3(4.5, 6.5, 4.0)
	key.look_at(Vector3(0, 1.2, 0))
	fx.follow_key(key, player_rig, foe_rig)
	# generated bodies: clamp gloss (dragons are not loaded through SkinDriver) and edge them in the region's light
	var rim_c := Color(str(arena.light("rim"))) * (float(arena.light("rim_e")) * 0.4)
	for rig: Node in [player_rig, foe_rig]:
		var sk = rig.get("skin")
		if sk != null and sk.get("root") != null:
			Look.sanitise(sk.root, "character", true)
			Look.set_param(sk.root, &"rim_color", Color(rim_c.r, rim_c.g, rim_c.b))
	cam = Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.1
	cam.far = 120.0 if place.is_empty() else 4000.0
	add_child(cam)
	cam.make_current()
	director = CamDirector.new(self, cam)
	if place.has("cam"):
		_blend_from = place.cam
		_blend_fov = float(place.get("fov", 50.0))
		_blend_t = 0.0
		cam.global_transform = _blend_from
		cam.fov = _blend_fov

	hud = DuelHud.new()
	add_child(hud)
	hud.set_foe(foe)
	hud.swipe.connect(func(d, _v): if stage == Stage.FIGHT: sim.input_swipe(d))
	hud.dodge.connect(func(s): if stage == Stage.FIGHT: sim.input_dodge(s))
	hud.block.connect(_on_block)
	hud.surge_pressed.connect(func(): if stage == Stage.FIGHT: sim.input_surge())
	hud.relic_pressed.connect(func(): if stage == Stage.FIGHT: sim.input_relic())
	hud.root.modulate.a = 0.0

	var o := opts.duplicate()
	story = opts.get("story", {})
	o["assist"] = 1.3 if Game.settings.assist else 1.0
	o["combos"] = Db.combos
	if Game.rpg2() and not o.has("abilities"):
		o["abilities"] = Game.core_abilities()      # the blade's core abilities (RPG v2, in testing): Singing Edge first
	training = bool(opts.get("training", false)) or bool(opts.get("lesson", false))
	_lesson = 0 if opts.get("lesson", false) else -1
	sim.setup(Game.stats(), foe, int(opts.get("seed", 0)), o)
	sim.dodge_buffer = DuelSim.BUFFER_DODGE if FighterRig.feel else DuelSim.BUFFER_TIME
	for ua: String in OS.get_cmdline_user_args():
		if ua.begins_with("--foehp="):
			_dev_hp = float(ua.trim_prefix("--foehp="))      # (dev) a fight that is over in a blow or two: captures of what follows it
	player_rig.combo_book = sim.combos      # the rig gives each known combo its own choreography
	sim.ev.connect(_on_ev)
	if _feel_trace:
		_trace_begin()
	if opts.get("autoplay", false):
		bot = DuelBot.new(sim, int(opts.get("bot_style", DuelBot.Style.SLOPPY)), 5)
	Sfx.ambience(str(region.amb))
	Sfx.fight_music("boss_" + foe_id, str(foe.music), bool(foe.boss))
	_noise.frequency = 2.0
	_begin_intro(bool(opts.get("skip_intro", false)) or training)
	# the weapon comes to the hand inside the intro (Recall or a draw); with no intro to fit in, the quick form
	player_rig.present_weapon("auto", {"key": foe_id, "quick": stage == Stage.FIGHT})
	player_rig.footsteps = true
	if foe_rig is FighterRig:
		foe_rig.footsteps = true
	if _lesson >= 0:
		hud.show_training()
		_lesson_show()
		foe_rig.recover()
	elif training:
		hud.show_training()
		foe_rig.recover()

## A foe whose data names armour pieces (`rig.parts`, tools/gen_bosses.py) is dressed from the modular parts on the
## base body, as the knight is, instead of wearing its class's one-piece model. Left alone when the parts are missing.
static func dress_foe(look: Dictionary) -> void:
	if not (look.get("parts") is Dictionary) or FighterRig.old_look:
		return
	var b := str(look.parts.get("body", "m"))
	if not ArmorParts.has_part(b, ArmorParts.host, "chest"):
		return
	look["skin"] = ArmorParts.host_path(b)
	look.erase("skin_tint")

## Weapons that share another weapon's model, recoloured (their own concept could not be generated).
const MODEL_ALIAS := {"w_censer_sword": ["w_vigil_edge", "#e0b060"], "w_monarch": ["w_starfall", "#f0d080"],
	"w_woodcutter": ["w_headsman", "#b0b4b8"], "w_oath_axe": ["w_headsman", "#c04040"]}
## What each kind of foe carries when it has no item of its own.
const FOE_WEAPON := {"sword": "w_knight_sword", "greatsword": "w_crypt_great", "axe": "w_headsman", "cleaver": "w_headsman", "dual": "w_pilgrim_blades"}
const BOSS_WEAPON := {"ashen_sentinel": "w_ashen_great", "hollow_executioner": "w_headsman", "crimson_widow": "w_twin_fangs", "gravewarden": "w_crypt_great",
	"frostbound_king": "w_frost_great", "forgotten_monarch": "w_monarch", "pale_huntsman": "w_woodcutter"}

static func weapon_model(item_id: String) -> Dictionary:
	# a hand-modelled piece (assets/models/gear/, `gear_id` in the item data) is held by its manifest, not fitted
	var g := str(Db.item(item_id).get("gear_id", ""))
	if g != "" and not FighterRig.old_look and GearModel.exists(g):
		return {"weapon_model": GearModel.DIR + g + ".glb", "gear": g}
	var alias: Array = MODEL_ALIAS.get(item_id, [item_id, null])
	var out := {"weapon_model": "res://assets/models/%s.glb" % alias[0]}
	if alias[1] != null:
		out["weapon_tint"] = alias[1]
	return out

## How the knight looks: the base body, the armour piece worn in each of the six slots (ArmorParts suits), and the
## hand-modelled weapon and shield where the item has one. Built from Game.appearance_loadout(), so a cosmetic
## "look as" is what is drawn; nothing here reaches Stats. `--oldlook` gives the whole-suit swap back.
static func player_look() -> Dictionary:
	var look := player_look_old()
	if FighterRig.old_look:
		return look
	var body := str(Game.profile.get("body", "m"))
	var eq: Dictionary = Game.profile.equipped
	var worn: Dictionary = Game.appearance_loadout()
	if ArmorParts.has_part(body, ArmorParts.host, "chest"):
		var parts := {"body": body}
		for slot: String in ["helm", "chest", "shoulders", "gauntlets", "legs", "boots"]:
			var it: Dictionary = Db.item(str(worn[slot])) if worn.get(slot) != null else {}
			# an empty slot, or a piece with no mesh of its own, shows the base body's piece
			parts["arms" if slot == "gauntlets" else slot] = str(it.get("part", "")) if bool(it.get("part_ready", false)) else ""
		look["parts"] = ArmorParts.resolve(parts)
		look["parts"]["body"] = body
		look["skin"] = ArmorParts.host_path(body)
		look.erase("skin_tint")
	var wid := str(worn.get("weapon")) if worn.get("weapon") != null and str(Db.item(str(worn.get("weapon"))).get("cls", "")) == str(Db.item(eq.weapon).cls) else str(eq.weapon)
	var held := weapon_model(wid)
	if held.has("gear"):
		for k: String in ["weapon_tint", "weapon_scale"]:
			look.erase(k)
		held["gear_mod"] = GearModel.mod_from_visual(str(held.gear), Game.weapon_mods(str(eq.weapon)).visual)
	look.merge(held, true)
	var wit: Dictionary = Db.item(wid)
	look["advanced"] = bool(wit.get("advanced", false)) or Db.tier(wit) in ["legendary", "relic"]
	if look.has("shield") and worn.get("shield") != null:
		var sit: Dictionary = Db.item(str(worn.shield))
		look["shield"] = sit.get("look", {}).duplicate()
		look["shield"]["model"] = "res://assets/models/%s.glb" % str(sit.id)
		look["shield"]["advanced"] = bool(sit.get("advanced", false)) or Db.tier(sit) in ["legendary", "relic"]
		var sg := str(sit.get("gear_id", ""))
		if sg != "" and GearModel.exists(sg):
			look["shield"]["gear"] = sg
	return look

static func player_look_old() -> Dictionary:
	var eq: Dictionary = Game.profile.equipped
	var chest: Dictionary = Db.item(eq.chest) if eq.chest != null else {}
	var helm: Dictionary = Db.item(eq.helm) if eq.helm != null else {}
	var weapon: Dictionary = Db.item(eq.weapon)
	var look := {
		"scale": 1.0, "bulk": 1.0, "cape": true, "eye": "#000000",
		"metal": chest.get("look", {}).get("metal", "#4a4038"),
		"cloth": Game.profile.heraldry,
		"helm": "great",
		"weapon": weapon.cls,
		"skin": "res://assets/models/knight_%s.glb" % str(Game.profile.get("body", "m")),
		"witness": bool(Game.profile.flags.get("witness", false)) or bool(Game.profile.flags.get("witness_found", false)),
		"skin_tint": chest.get("look", {}).get("metal", "#aeb2b8"),
	}
	# real armour: a chest piece that has its own full suit model changes the knight's geometry, not just its colour
	var suit := str(eq.chest).trim_prefix("a_").trim_suffix("_chest") if eq.chest != null else ""
	var suit_path := "res://assets/models/knight_%s_%s.glb" % [str(Game.profile.get("body", "m")), suit]
	if suit != "" and ResourceLoader.exists(suit_path):
		look["skin"] = suit_path
		look.erase("skin_tint")
	var set_id: String = helm.get("look", {}).get("set", "")
	if eq.helm == null:
		look.helm = "hood"
	elif set_id in ["worn", "garrison", "black"]:
		look.helm = "kettle" if set_id != "black" else "great"
	elif set_id in ["regal", "hollow"]:
		look.helm = "crown"
	for k in ["metal", "glow", "curved"]:
		if weapon.get("look", {}).has(k):
			look["blade" if k == "metal" else k] = weapon.look[k]
	look.merge(weapon_model(str(weapon.id)))
	if eq.shield != null:
		look["shield"] = Db.item(eq.shield).get("look", {}).duplicate()
		look["shield"]["model"] = "res://assets/models/%s.glb" % str(eq.shield)
	if set_id in ["ash", "frost"]:
		look["ember" if set_id == "ash" else "frost"] = true
		look["eye"] = "#ff6a2a" if set_id == "ash" else "#7fd4ff"
	return look


# ================================================================ stages
func _begin_intro(skip: bool) -> void:
	stage = Stage.INTRO
	_stage_t = 0.0
	if skip or not foe.boss:
		_begin_fight()
		return
	Sfx.play("bell", -4.0)
	# who may speak is data (dialogue.json "speech"): creatures have no voice key, and the companions set the scene instead
	_voice_key = Companion.voice_key(str(foe.id))
	if Story.pending(_voice_key + "_intro") or Story.pending(str(story.get("pre_scene", ""))) or not Companion.pick_boss_approach(str(foe.id)).is_empty():
		# first meeting: they speak before steel is drawn, and the fight waits for them
		_intro_talk = true
		foe_rig.guard()
		_speak_then_fight()
		return
	if Story.has_scene(_voice_key + "_retry"):
		Story.play(_voice_key + "_retry", false, true)
	_intro_card = UI.full(Control.new())
	_intro_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro_card.gui_input.connect(func(e):
		if e is InputEventScreenTouch and e.pressed and _stage_t > 0.6:
			_begin_fight())
	hud.add_child(_intro_card)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	v.offset_top = -230
	v.offset_bottom = -70
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_card.add_child(v)
	var n := UI.title(foe.name, 46, UI.BONE)
	n.add_theme_font_override("font", UI.font("title"))
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t := UI.title(foe.title, 18, UI.GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var q := UI.label(foe.get("intro", ""), 22, UI.DIM)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for c in [t, n, q]:
		c.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		c.add_theme_constant_override("shadow_offset_y", 2)
		v.add_child(c)
	_intro_card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(_intro_card, "modulate:a", 1.0, 0.9)
	foe_rig.roar()
	get_tree().create_timer(0.9).timeout.connect(func(): _creature("roar", -2.0))

func _speak_then_fight() -> void:
	await get_tree().create_timer(1.2).timeout
	await Companion.on_boss_approach(str(foe.id))
	await Story.play(str(story.get("pre_scene", "")))
	await Story.play(_voice_key + "_intro")
	if not is_inside_tree():
		return
	director.cue("reveal", {"t": 1.7})
	foe_rig.roar()
	_creature("roar", -2.0)
	hud.toast(str(foe.name).to_upper(), UI.BONE, 1.6)
	await get_tree().create_timer(1.7).timeout
	_intro_talk = false
	_begin_fight()

func _begin_fight() -> void:
	if stage == Stage.FIGHT:
		return
	stage = Stage.FIGHT
	_stage_t = 0.0
	Companion.enter_combat(self)
	if _intro_card:
		var card := _intro_card
		_intro_card = null
		var tw := create_tween()
		tw.tween_property(card, "modulate:a", 0.0, 0.3)
		tw.tween_callback(card.queue_free)
	foe_rig.guard()
	hud.set_combat_visible(true)
	Sfx.sting("sting_fight", -6.0)       # (under the fight's own music where one starts with it)

func _on_block(down: bool) -> void:
	sim.input_block(down and stage == Stage.FIGHT)
	player_rig.blocking = down and stage == Stage.FIGHT

func _unhandled_key_input(e: InputEvent) -> void:
	# desktop testing: arrows cut, A/D dodge, space blocks
	if stage != Stage.FIGHT or not e is InputEventKey or e.echo:
		return
	var k: int = e.keycode
	if k == KEY_SPACE:
		_on_block(e.pressed)
	if not e.pressed:
		return
	match k:
		KEY_LEFT: sim.input_swipe("L")
		KEY_RIGHT: sim.input_swipe("R")
		KEY_UP: sim.input_swipe("U")
		KEY_DOWN: sim.input_swipe("D")
		KEY_Q: sim.input_surge()
		KEY_E: sim.input_relic()
		KEY_A: sim.input_dodge(-1)
		KEY_D: sim.input_dodge(1)


# ================================================================ frame
func _process(delta: float) -> void:
	_clock += delta
	_stage_t += delta
	var dt := minf(delta, 0.05)
	var ts := 1.0
	if _freeze > 0.0:
		_freeze -= delta
		ts = 0.03
	elif _slow > 0.0:
		_slow -= delta
		ts = 0.35
	player_rig.time_scale = ts
	foe_rig.time_scale = ts
	# the tell is on the blade itself: a glint as the blow commits, so timing can be read without any prompt
	if stage == Stage.FIGHT and sim.b_state == DuelSim.B.WINDUP and foe_rig is FighterRig:
		if sim.b_t <= 0.32 and not _glinted:
			_glinted = true
			var g := OmniLight3D.new()
			g.light_color = Color(1.0, 0.95, 0.8) if not sim.b_attack.get("unblockable", false) else Color(1.0, 0.3, 0.2)
			g.light_energy = 5.0
			g.omni_range = 1.6
			add_child(g)
			g.global_position = foe_rig.blade_mid()
			sparks(foe_rig.blade_tip(), Vector3.UP, 3, g.light_color, 1.2)
			var tw := create_tween()
			tw.tween_property(g, "light_energy", 0.0, 0.28)
			tw.tween_callback(g.queue_free)
	else:
		_glinted = false
	if stage == Stage.FIGHT:
		Sfx.set_intensity("danger" if sim.pl.hp < sim.pl.max_hp * 0.3 else "combat")
	elif stage == Stage.DONE:
		Sfx.set_intensity("explore", 1.5)
	match stage:
		Stage.INTRO:
			if _stage_t > 4.6 and not _intro_talk:
				_begin_fight()
		Stage.FIGHT:
			if bot:
				bot.tick(dt * ts)
			_in_tick = true
			sim.tick(dt * ts)
			_in_tick = false
			if _warn_ring_at >= 0.0 and sim.time >= _warn_ring_at and sim.b_state == DuelSim.B.WINDUP:
				_warn_ring_at = -1.0
				_ring(foe_rig.blade_mid(), Color(1.0, 0.16, 0.08), 1.2 * float(foe.rig.scale), 0.4)
			if _whoosh_at >= 0.0 and sim.time >= _whoosh_at:
				_whoosh_at = -1.0
				Sfx.play("swing_heavy" if _whoosh_heavy else "swing", -2.0, 0.85 if _whoosh_heavy else 0.9)
			hud.update_bars(sim, delta)
			if hud.prompt != null:
				# (the seam to cut along stands back while a cut is in the air and comes up again for the next choice)
				hud.prompt.quiet = FighterRig.owned and FighterRig.feel and sim.p_state == DuelSim.P.SWING and sim.rift_dir != "" and sim.boss_open()
			if sim.rift_dir != "":
				hud.rift.position = cam.unproject_position(foe_rig.chest_point()) - hud.rift.size * 0.5
		Stage.FINISHER:
			if _stage_t > FINISH_HOLD:
				_finish(true)
		Stage.DEATH:
			# the fall plays out in full, then the picture goes to black over DEATH_FADE; only then is the defeat reported
			if _death_fade != null:
				_death_fade.color.a = clampf((_stage_t - _death_fall) / DEATH_FADE, 0.0, 1.0)
			if _stage_t > _death_fall + DEATH_FADE:
				_finish(false)
	_struggle_tick(delta)
	_footwork(delta * ts)
	if _dev_hp > 0.0 and stage == Stage.FIGHT:
		sim.b_hp = minf(sim.b_hp, _dev_hp)
	if _blade_log and stage == Stage.FIGHT and foe_rig is FighterRig:
		_blade_log_tick()
	_camera(delta)
	_trauma = maxf(0.0, _trauma - delta * 1.8)

## Moves the pair: circling while the foe looks for an opening, stepping in to strike, giving ground when hurt.
func _footwork(dt: float) -> void:
	if not _can_step:
		return
	if stage == Stage.FIGHT:
		var late := 1.5 if sim.b_phase >= 1 else 1.0
		match sim.b_state:
			DuelSim.B.IDLE:
				# prowling: turn about the player, holding its preferred distance
				ring += ring_dir * float(foot.circle) * late * dt
				f_back_t = (1.7 if sim.b_far else float(foot.keep) * KEEP_CLOSE / late)
				if FighterRig.owned and FighterRig.feel and not FighterRig.old_wind and not sim.b_far and sim.p_state == DuelSim.P.SWING and not sim.p_swing.get("landed", true):
					# (its opening just over, a cut already on its way: it does not walk out from under the blade. The Pike
					# Sergeant went back to pike range, 1.3 m, while twin blades the rules landed cut the air 0.34 m short: CF41)
					f_back_t = minf(f_back_t, f_back)
			DuelSim.B.WINDUP:
				# step to exactly striking distance, so the blade arrives where the knight is
				f_back_t = clampf(foe_rig.reach() + 0.22 - gap - p_back, (0.8 + 0.35 * float(foe.rig.scale) - gap - p_back) if FighterRig.feel else -1.0, 1.4) if foe_rig is FighterRig else 0.05
				# (was held at -1.0: a man-sized foe then stood 1.5 m off to a blow that reaches 1.33, and its blade stopped
				# 0.25-0.35 m in front of a knight the rules had just hit: `tests/feel.gd`)
				if FighterRig.owned and foe_rig is FighterRig and ((player_rig.blocking and (FighterRig.feel or player_rig.shield != null)) or (FighterRig.feel and sim.p_state == DuelSim.P.PARRY)):
					# (the board, the guarding blade or the parry is met, not the body behind it: since the foe steps to its
					# true striking distance, a parried blade otherwise stopped at the knight's neck)
					f_back_t = minf(f_back_t + SHIELD_OUT * player_rig.scale.y, 1.4)
				_strike_back = f_back_t
			DuelSim.B.RECOVER:
				f_back_t = 1.7 if sim.b_far else 0.1
				if FighterRig.owned and FighterRig.feel and not sim.b_far:
					# a spent foe recovers where its blow left it: walking back to its distance meanwhile put a knight who had
					# dodged 1.8 m out of the first cut, which then landed 0.8 m short (feel pass 3)
					f_back_t = minf(f_back_t, f_back)
			DuelSim.B.SHIFT:
				f_back_t = 1.2
		if FighterRig.owned and foe_rig is FighterRig and sim.b_state in [DuelSim.B.IDLE, DuelSim.B.RECOVER] \
				and (foe_rig as FighterRig).mode in [FighterRig.Mode.STRIKE, FighterRig.Mode.FOLLOW, FighterRig.Mode.THRUST]:
			# the blow is still travelling: the foe does not walk in behind it (the rules are done with the blow at its
			# middle; closing to its prowling distance then carried the rest of the arc through the knight: PT03 Sentinel)
			f_back_t = maxf(f_back_t, _strike_back)
		p_back_t = lerpf(p_back_t, 0.0, 1.0 - exp(-dt * 1.6))
		f_back_t = minf(f_back_t, 2.2)
		if FighterRig.feel and sim.boss_open() and not sim.b_far and sim.p_state in [DuelSim.P.FREE, DuelSim.P.SWING]:
			# an opening: pressed to cutting range (the reach of the knight's recent cuts, or the weapon's own before any)
			p_back_t = minf(p_back_t, _cut_back(_cut_reach if _cut_reach > 0.0 else player_rig.reach()))
		elif FighterRig.feel and sim.b_state in [DuelSim.B.IDLE, DuelSim.B.WINDUP] and sim.p_state != DuelSim.P.SWING:
			p_back_t = maxf(p_back_t, 0.0)      # the opening is over: the knight gives back the ground (a wind-up swung through one left standing close)
		if FighterRig.owned and FighterRig.feel and not FighterRig.old_wind and sim.p_state == DuelSim.P.ADVANCE and foe_rig is FighterRig:
			# (the knight going after a foe that has backed off: the ground is covered in the advance, and the foe has done
			# backing. It was still going back, to 1.2 m and more, and the knight still stood where they were when the
			# first cut was thrown: a pace a frame could not close it, and twin blades the rules landed on the Pike
			# Sergeant cut the air 0.34 m short, the trunks a metre apart: CF41, feel pass 10)
			p_back_t = minf(p_back_t, _cut_back(_cut_reach if _cut_reach > 0.0 else player_rig.reach()))
			f_back_t = minf(f_back_t, f_back)
		if FighterRig.feel and foe_rig is FighterRig:
			(foe_rig as FighterRig).clear_spent = sim.boss_open() and (p_back < -0.25 or sim.p_state == DuelSim.P.SWING)
	# (a knight who steps in to cut during the wind-up closes at 6 a second: the foe makes its room as fast, or its
	# blade, measured for the distance it wanted, came down a pace beyond them)
	var away := 7.0 if (FighterRig.owned and stage == Stage.FIGHT and sim.b_state == DuelSim.B.WINDUP) else 3.0
	if FighterRig.owned and FighterRig.feel and leg_floor and not FighterRig.old_wind and stage == Stage.FIGHT and foe_rig is FighterRig and player_rig is FighterRig:
		# (a foe stepping in to strike stops with floor to be seen between its legs and the knight's, as the knight does
		# stepping in to cut: the Rampart Breaker, short in the arm and broad, wound up toe to toe, 0.06 m of floor
		# between their feet, and the two read as one mass from behind the knight: CF43, feel pass 10. No more than
		# WIND_MAX past its striking distance: the arm reaches the rest, `FighterRig._au_reach`)
		var wneed := _p_back_drawn + _f_back_drawn + WIND_ROOM - FighterRig.line_gap(player_rig, foe_rig)
		_wind_need = maxf(wneed, _wind_need - LEG_EASE * dt) if sim.b_state == DuelSim.B.WINDUP and not sim.b_far else -1e9
		if _wind_need > -1e8:
			f_back_t = maxf(f_back_t, minf(_wind_need - p_back, _strike_back + WIND_MAX))
	f_back = lerpf(f_back, f_back_t, 1.0 - exp(-dt * (5.0 if f_back_t < f_back else away)))
	var stumble: float = player_rig.react_frac() if not _p_react.is_empty() else -1.0
	if stumble >= 0.0:
		# struck: the knight is carried back by the reaction's own steps (its root motion decides when, the duel how far)
		p_back = maxf(p_back, lerpf(float(_p_react[0]), float(_p_react[1]), stumble))
	else:
		_p_react = []
		var rem: float = float(sim.p_swing.get("contact", 0.0)) - sim.p_elapsed
		if FighterRig.feel and stage == Stage.FIGHT and sim.p_state == DuelSim.P.SWING and not sim.p_swing.get("landed", true) and rem > 0.0 and p_back_t < p_back:
			# the step into a cut arrives with the blade
			p_back += maxf((p_back_t - p_back) * minf(1.0, dt / maxf(rem, dt)), -STEP_IN_MAX * dt)
		else:
			# (into an opening the knight closes at once: the first cut of a punish otherwise landed from 0.5-1.4 m out)
			p_back = lerpf(p_back, p_back_t, 1.0 - exp(-dt * (OPEN_IN if (FighterRig.owned and FighterRig.feel and sim.boss_open() and p_back_t < p_back) else 6.0)))
	if FighterRig.owned and FighterRig.feel and stage == Stage.FIGHT and foe_rig is FighterRig and player_rig is FighterRig:
		# the two bodies never stand in each other: the knight stops (or is put back) where the trunks, a shoulder's width
		# each, are BODY_ROOM apart over the ground, whatever the cut, the lean or the foe's step (feel pass 3, CF17: the
		# knight pressed into the Sentinel during combos, up to 0.14 m inside the foe with twin blades)
		var floor_back := _p_back_drawn + BODY_ROOM - FighterRig.body_gap(player_rig, foe_rig) - (f_back - _f_back_drawn)
		if sim.boss_open() and not FighterRig.old_wind:
			# (nor under its chin: a giant spent in a deep thrust is bowed over its front leg, head and shoulders a pace
			# ahead of its hips, and the knight who stepped in to its trunk stood against its front in the picture, his
			# cutting arm in its shoulder, with the trunks' and the legs' floors both kept: CF39, feel pass 10)
			# (a giant's: a man-sized foe leaning into its lunge does not stand over him)
			floor_back = maxf(floor_back, _p_back_drawn + HEAD_ROOM * minf((foe_rig as FighterRig)._mass() / 0.6, 1.0) - FighterRig.head_gap(player_rig, foe_rig) - (f_back - _f_back_drawn))
		p_back = maxf(p_back, floor_back)
		p_back_t = maxf(p_back_t, floor_back)
		# and the knight's step in stops with floor to be seen between its foremost foot, knee or hip and the foe's legs,
		# along the line between them (CF26: a lunge's front leg stood beside a staggered Sentinel's, whose trunk leaned
		# away from the floor above, 0.4-0.66 m past its toes; reach does the rest, `_au_reach`). What a stride needed
		# is given back at LEG_EASE, so a combo is not a step out and in again for every cut.
		# (a lean into an opening is let go when the opening is over: the foe is walking off)
		player_rig.cut_open = player_rig.cut_open and sim.boss_open()
		if leg_floor:
			# (every blade: a short one's stride is kept behind its own cut and its wielder leans in, `FighterRig._feet_short`,
			# where it used to be let in between a giant's feet, CF27)
			var need := _p_back_drawn + _f_back_drawn + LEG_ROOM - FighterRig.line_gap(player_rig, foe_rig)
			_leg_need = maxf(need, _leg_need - LEG_EASE * dt)
			# (outside an opening only the step in is held: a foe that comes to the knight to strike is met by the floor above)
			var leg_back := _leg_need - f_back if sim.boss_open() else minf(_leg_need - f_back, 0.0)
			p_back = maxf(p_back, leg_back)
			p_back_t = maxf(p_back_t, leg_back)
	# sidestep: the knight leaves the line quickly, then the line swings round to where they now stand,
	# so the foe has to turn to find them and the camera follows the new angle
	var step := p_side_owed * (1.0 - exp(-dt * 14.0))
	if not CamDirector.old_roll:
		step = player_rig.carry_step(p_side_owed, step)      # at the pace of the sidestep or roll being played
	p_side_owed -= step
	p_side += step
	# a blow already on its way does not follow a knight who steps out from under it: the line (and the foe's facing) are
	# held until it has landed, so a dodged blade goes through the place the knight left (it used to swing round with them
	# and pass through the body: `tests/feel.gd`)
	_strike_hold = maxf(0.0, _strike_hold - dt)
	var committed := _blow_committed()
	var turn := 0.0 if committed else p_side * (1.0 - exp(-dt * 3.2))
	p_side -= turn
	ring += turn / maxf(gap * 0.5 + p_back, 0.6)      # exact for where the knight stands, so nothing slides back
	p_side_owed = clampf(p_side_owed, -2.8, 2.8)
	if CamDirector.old_roll or director == null:
		ring_cam = lerp_angle(ring_cam, ring, 1.0 - exp(-dt * 2.2))
	else:
		# the camera turns to where the line will be when the sidestep in hand is over (docs/CAMERA_BIBLE.md "The move shot")
		ring_cam = director.axis(dt, ring + (p_side + p_side_owed) / maxf(gap * 0.5 + p_back, 0.6))
	var axis := Vector3(sin(ring), 0, cos(ring))
	var perp := Vector3(cos(ring), 0, -sin(ring))
	player_rig.position = axis * (gap * 0.5 + p_back) + perp * p_side
	if not CamDirector.old_roll:
		# (round the circle the knight stands on, not out along its tangent: a roll's 2.55 m is then 2.55 m of ground,
		# with no curl back in toward the line afterwards)
		var arc := p_side / maxf(gap * 0.5 + p_back, 0.6)
		player_rig.position = (axis * cos(arc) + perp * sin(arc)) * (gap * 0.5 + p_back)
	foe_rig.position = -axis * (gap * 0.5 + f_back)
	_p_back_drawn = p_back
	_f_back_drawn = f_back
	var to_foe: Vector3 = foe_rig.position - player_rig.position
	player_rig.rotation.y = atan2(-to_foe.x, -to_foe.z)
	# the foe turns to face at its own pace: heavy things are slow to come about
	if not committed:
		foe_rig.rotation.y = lerp_angle(foe_rig.rotation.y, atan2(to_foe.x, to_foe.z), 1.0 - exp(-dt * 7.0))

const DODGE_BACK := 0.3       # metres a sidestep also gives ground (a sweep's tip reached a knight 1.25 m to the side)
const COMMIT := 0.45          # seconds before its blow lands from which a foe no longer turns after the knight

## The foe's blow is on its way (its last COMMIT of warning, until the blade has stopped).
func _blow_committed() -> bool:
	if stage != Stage.FIGHT or not FighterRig.feel:
		return false
	if sim.b_state == DuelSim.B.WINDUP and sim.b_t <= COMMIT:
		return sim.p_state != DuelSim.P.DODGE or sim.dodge_will_clear()      # (a dodge the rules will not count is followed: the blow finds the knight)
	return _strike_hold > 0.0

var _strike_hold := 0.0       # seconds the line is still held after a blow has landed (its follow-through)

const MEMORY_SILENCE := 2.6   # seconds of silence after a guardian's memory record, before anyone remarks on it
const FINISH_HOLD := 2.8      # seconds from the killing blow to the first of the last words (was 3.4)
func _finish(won: bool) -> void:
	if _result_sent:
		return
	_result_sent = true
	stage = Stage.DONE
	Companion.leave_combat()
	if won:
		# last words, what the dead leave behind, and then what the companions make of it
		if _voice_key != "" and not story.get("quiet_end", false):
			await Story.play(_voice_key + "_death")
			if not is_inside_tree():
				return
			await _die_now()
			if not is_inside_tree():
				return
			var remembered := Story.pending(_voice_key + "_memory")
			await Story.play(_voice_key + "_memory")
			if remembered and is_inside_tree():
				await get_tree().create_timer(MEMORY_SILENCE).timeout     # nobody speaks: the record is left to sit
		Sfx.after_boss(str(foe.id))      # its elegy (PT03: the Sentinel's "aftermath"), carried on into the walk back
		if not story.get("quiet_end", false):
			await Companion.on_victory(str(foe.id))
		if not is_inside_tree():
			return
	finished.emit(won, sim)

func _camera(delta: float) -> void:
	if place.is_empty():
		director.update(delta, _trauma, _clock)
		return
	# fought where they met: the director works in the duel's own frame (it was written for a duel at the world's
	# origin), so for the moment it takes the frame is put there; the camera is a child and comes back with it
	var xf := transform
	transform = Transform3D.IDENTITY
	director.update(delta, _trauma, _clock)
	transform = xf
	if _blend_t >= 0.0:
		# from the road's own camera into the fight's, without a cut
		_blend_t += delta
		var w := smoothstep(0.0, 1.0, clampf(_blend_t / BLEND, 0.0, 1.0))
		cam.global_transform = _blend_from.interpolate_with(cam.global_transform, w)
		cam.fov = lerpf(_blend_fov, cam.fov, w)
		if _blend_t >= BLEND:
			_blend_t = -1.0

## How heavy the knight's weapon is to swing: 0 for twin blades (0.18 s), 1 for a greatsword (0.46 s), from the swing
## the rules use. Scales what a landed cut is felt with (hold, shake, haptic, pitch, the foe's flinch): each class of
## weapon then lands with its own weight, not only its own speed.
func weapon_weight() -> float:
	return clampf((float(sim.pl.get("swing_time", 0.26)) - 0.18) / 0.28, 0.0, 1.0)

func shake(amount: float) -> void:
	_trauma = minf(1.0, _trauma + amount)

func hitstop(t: float) -> void:
	_freeze = maxf(_freeze, t)


# ================================================================ effects
## Kept as the duel's entry point; the work is done by the pooled emitters in Fx.
func sparks(at: Vector3, dir: Vector3, amount: int = 18, color: Color = Color(1.0, 0.75, 0.4), speed: float = 5.0) -> void:
	fx.sparks(at, dir, amount, color, speed)

## Where on the ground a body stands.
func _feet(rig: Node3D) -> Vector3:
	var c: Vector3 = rig.chest_point()
	return Vector3(c.x, global_position.y, c.z)

## The way sparks leave a deflected blow: back against its travel across the screen, upward, and a little away from the camera.
func _deflect_dir(a: Dictionary) -> Vector3:
	var v := DuelSim.dir_vec(str(a.get("dir", "")))
	return cam.global_basis.x * (-v.x * 0.9) + Vector3.UP * (0.55 + 0.3 * absf(v.y)) - cam.global_basis.z * 0.25

## The point on the player's blade nearest the foe's body: where a landed cut actually touches.
func _cut_point() -> Vector3:
	var a0: Vector3 = player_rig.weapon_r.global_position
	var a1: Vector3 = player_rig.blade_tip()
	var c: Vector3 = foe_rig.chest_point()
	var ab := a1 - a0
	if FighterRig.owned and FighterRig.feel and foe_rig is FighterRig and (foe_rig as FighterRig).skin != null and (foe_rig as FighterRig).skin.ok:
		# where the blade meets the body: on the surface of whichever part of the figure (trunk, arm, thigh, as wide as
		# its armour is drawn) the blade is in or nearest, at the place along the blade nearest that part's middle line.
		# (It was always within a hand of the chest, whatever the blade's height: a cut at the hip sparked a metre above
		# the blade, feel pass 8.)
		var best := 1e9
		var at := c
		for part: Array in (foe_rig as FighterRig).silhouette():
			var cp := Geometry3D.get_closest_points_between_segments(a0 + ab * 0.25, a1, part[0], part[1])
			var off: Vector3 = cp[0] - cp[1]
			var gap := off.length() - float(part[2])
			if gap < best:
				best = gap
				var out := off
				if gap < 0.0 and cam != null:
					# (the blade is in the part: the effect is on its skin toward the lens, not inside the armour)
					out = cam.global_position - (cp[1] as Vector3)
					var axis: Vector3 = part[1] - part[0]
					if axis.length() > 0.001:
						out -= axis.normalized() * out.dot(axis.normalized())
				at = (cp[1] as Vector3) + (out.normalized() * float(part[2]) if out.length() > 0.001 else Vector3.ZERO)
		return at
	var t := clampf((c - a0).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.35, 1.0)
	# on the body's surface, on the side the blade comes from: the rig's blade may be a frame short of the
	# torso when the sim calls the hit, and sparks must not hang in the air beside it
	return c + (a0 + ab * t - c).limit_length(0.3 * float(foe.rig.scale))

func _screen_to_world_dir(d: String) -> Vector3:
	var v := DuelSim.dir_vec(d)
	return Vector3(v.x, v.y, 0)

func _set_foe_blade_warning(on: bool) -> void:
	foe_rig.set_blade_warning(on)
	if not on:
		_warn_ring_at = -1.0

var _last_cut := Vector2.ZERO  # the way the knight's last cut that landed was travelling
var _p_react: Array = []       # [p_back when struck, where the blow shoves the knight to] while a paired reaction carries them
var _warn_ring_at := -1.0     # sim time of the second red ring of an unblockable's warning

## Where the knight's guard takes a blow: the shield if one is carried, else the blade.
func _shield_point() -> Vector3:
	if player_rig.shield != null and is_instance_valid(player_rig.shield):
		return (player_rig.shield as Node3D).global_position
	return player_rig.blade_mid()

## A ring that opens out and fades, facing the camera: the mark of a perfect block (bright), a counter (gold), a broken
## guard or an unblockable blow being wound up (red).
func _ring(at: Vector3, color: Color, size: float = 1.2, time: float = 0.4) -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.44
	t.outer_radius = 0.5
	t.rings = 32
	t.ring_segments = 6
	m.mesh = t
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mat.no_depth_test = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.global_position = at
	if cam:
		m.global_basis = Basis(cam.global_basis.x, -cam.global_basis.z, cam.global_basis.y)      # the torus's axis toward the camera
	m.scale = Vector3.ONE * size * 0.25
	var tw := create_tween().set_parallel(true)
	tw.tween_property(m, "scale", Vector3.ONE * size, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, time).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(m.queue_free)


# ================================================================ sim events
static var _ev_log := OS.get_cmdline_user_args().has("--evlog")      # (dev) every rules event with its frame, for captures
func _on_ev(n: StringName, d: Dictionary) -> void:
	if _ev_log and n not in [&"poise", &"shield_charges"]:
		print("EV f%d t%.2f %s %s" % [Engine.get_process_frames(), sim.time, n, str(d.get("result", d.get("dir", ""))) + (" perfect" if d.get("perfect", false) else "")])
	match n:
		&"boss_telegraph":
			var a: Dictionary = d.attack
			foe_rig.telegraph(DuelSim.dir_vec(a.dir), d.windup, a.swing, a.kind)
			hud.show_cue(a, d.windup)
			_whoosh_at = sim.time + float(d.windup) - float(a.swing) * 0.6
			if FighterRig.led and foe_rig is FighterRig and not (foe_rig as FighterRig).cut_now().is_empty():
				_whoosh_at = sim.time + float(d.windup) - 0.14      # (a clip-led blow travels in its own time, a few frames)
			_whoosh_heavy = float(foe.rig.scale) > 1.3 or a.kind == "slam"
			_set_foe_blade_warning(a.unblockable)
			if a.unblockable:
				Sfx.play("telegraph_unblockable", -3.0)
				Game.haptic(30, 0.4)
			elif a.kind == "breath":
				Sfx.play("dragon_frost" if str(a.get("element", "")) == "frost" else "dragon_fire", -1.0)      # the gout itself
			elif d.index == 0:
				_creature("effort" if a.kind != "slam" else "growl", -8.0, 1.2)      # it commits with its voice as well as its body
		&"boss_strike":
			_on_strike(d)
		&"shield_charges": hud.shield_charges(d)
		&"unblockable_warning":
			# said before the blow, three ways: the word, the red ring on its weapon (twice), and the weapon's own red glow
			hud.toast("UNBLOCKABLE", Color("#ff4a32"), minf(1.1, float(d.windup) * 0.7))
			_ring(foe_rig.blade_mid(), Color(1.0, 0.16, 0.08), 1.5 * float(foe.rig.scale), 0.45)
			_warn_ring_at = sim.time + float(d.windup) * 0.5
		&"block":
			# the board held: sparks off it (in `_on_strike`), a warm flash on the shield, the word
			fx._flash(_shield_point(), Color(1.0, 0.86, 0.6), 3.5, 2.2, 0.18)
			if _lesson < 0 and not (sim.p_shield_max > 0 and int(d.get("left", 1)) <= 0):      # (the last charge gone is said by the HUD: SHIELD SPENT, the next block will break)
				hud.toast("BLOCKED", UI.BONE, 0.45)
		&"perfect_block":
			# turned for nothing: the bright ring, the chime, a breath of slow time
			_ring(_shield_point(), Color(1.0, 0.95, 0.7), 1.3, 0.4)
			fx._flash(_shield_point(), Color(1.0, 0.95, 0.75), 6.0, 3.0, 0.25)
			sparks(_shield_point(), Vector3(0, 0.7, -0.5), Fx.BUDGET.perfect, Color(1.0, 0.9, 0.6), 6.5)
			Sfx.play("parry_perfect", -2.0, 1.1)
			hud.toast("PERFECT BLOCK", UI.GOLD, 0.8)
			_slow = maxf(_slow, 0.22)
			Game.haptic(35, 0.9)
		&"guard_break":
			# the guard is beaten down: red, the crack of the board, splinters
			_ring(_shield_point(), Color(1.0, 0.2, 0.1), 1.6, 0.5)
			fx.chips(_shield_point(), 8)
			Sfx.play("shield_heavy", -1.0, 0.8)
			hud.toast("SHIELD BEATEN DOWN" if str(d.get("why", "")) == "shield" else "GUARD BROKEN", Color("#d23a2a"), 1.0)
			hud.hurt_flash(0.5)
		&"block_failed":
			hud.toast({"unblockable": "CANNOT BE BLOCKED", "busy": "GUARD TOO SLOW", "late": "TOO LATE"}.get(str(d.get("why", "")), "TOO LATE"), Color("#d23a2a"), 0.8)
		&"parry_failed":
			hud.toast({"dir": "WRONG LINE", "late": "TOO EARLY", "unparryable": "CANNOT BE PARRIED"}.get(str(d.get("why", "")), "MISSED"), Color("#d23a2a"), 0.7)
		&"boss_combo":
			if _randf() < 0.5:
				ring_dir = -ring_dir       # comes at you from the other side
		&"player_swing":
			# step in until the blade will reach the body
			player_rig.cut_open = bool(d.get("open", false))
			player_rig.swing(DuelSim.dir_vec(d.dir), d.time, str(d.get("finish", "")))
			if _in_tick and FighterRig.owned and FighterRig.feel:
				# (a cut buffered through a dodge or another cut starts at the end of the rules' own tick and has had none
				# of this frame's time: its clip, a frame ahead, was through the body the frame before the cut landed)
				player_rig.cut_late()
			# (after the swing: the reach is that of the cut chosen; into a raised guard the blade is met in front of the body)
			if FighterRig.feel:
				p_back_t = _cut_back(player_rig.reach() + (0.0 if d.get("open", false) else GUARD_MEET * float(foe.rig.scale)))
			else:
				p_back_t = clampf(player_rig.reach() + 0.18 * float(foe.rig.scale) - gap - f_back, -1.1, 0.3)
			_cut_reach = player_rig.reach() if _cut_reach < 0.0 else lerpf(_cut_reach, player_rig.reach(), 0.5)
			Sfx.play_after(float(d.time) * 0.32, "swing", -4.0 if not d.get("tired", false) else -8.0, 1.25 - float(d.time) * 0.8)      # with the cut, not the gather
			if str(d.get("finish", "")) != "" or float(d.time) >= 0.4:
				_knight_voice("effort", -3.0)      # a combination's last cut, or a slow heavy weapon's: not every light tap
		&"player_parry_swing":
			player_rig.parry(DuelSim.dir_vec(d.dir))
			Sfx.play("swing", -9.0, 1.3)
		&"player_dodge":
			director.cue("reposition", {"t": 0.7, "amt": 0.9})
			p_side_owed += float(d.side) * 1.25     # a real step across the ground, not a lean
			if FighterRig.feel and (sim.b_state != DuelSim.B.WINDUP or sim.dodge_will_clear()):
				p_back_t = maxf(p_back_t, DODGE_BACK)   # and a little back off the line, out from under a sweep
			player_rig.dodge(float(d.side))
			fx.dust(_feet(player_rig), 5, null, 0.8)
			Sfx.play("dodge", -3.0)
		&"player_roll":
			director.cue("reposition", {"t": 1.0})
			p_side_owed += float(d.side) * 1.3      # the roll carries on past where the sidestep would have stopped
			player_rig.roll(float(d.side))
			fx.dust(_feet(player_rig), 8)
			Sfx.play("roll", -2.0)
			_knight_voice("effort", -5.0)
			if _randf() < 0.4:
				# now and then the breath is heard as they come up out of it
				get_tree().create_timer(0.85).timeout.connect(func(): _knight_voice("breath", -4.0))
			_lesson_defended(_lesson_step("roll") if _lesson >= 0 and _lesson_kind() == "roll" else -9)
		&"poise_break":
			_break_from = str(d.get("from", ""))
			Sfx.play("guard_break", -6.0, 1.15)
		&"ability_ready":
			hud.toast(str(d.get("name", "")).to_upper(), Color("#9fe8ff"), 1.0)      # the core rings: the next cut carries it
			Sfx.play("parry_perfect", -6.0, 1.4)
		&"ability":
			hud.toast(str(d.get("name", "")).to_upper(), Color("#9fe8ff"), 0.9)
			_ring(foe_rig.chest_point(), Color(0.62, 0.9, 1.0), 1.4, 0.4)
			shake(0.35)
		&"boss_feint":
			_creature("effort", -10.0, 1.1)      # the blow is pulled back: a breath, not a word (the deception is the point)
		&"boss_greed":
			hud.toast("TOO GREEDY", Color("#d23a2a"), 0.8)      # the cut past his allowance is turned on the board, and answered
		&"boss_winded":
			hud.toast("WINDED", UI.GOLD, 0.9)
			_creature("effort", -6.0, 0.8)
		&"boss_press":
			pass      # camera: the foe is chaining straight into another string (no cue defined for it yet)
		&"struggle_start":
			# blades locked: both rigs hold the cross, the HUD shows the one TAP target
			_struggle_lock(float(d.time) + 0.2)
			_struggle_tick(0.0)      # both take the bind on this frame, under the hit-stop of the parry that locked them
			hud.struggle_begin(int(d.need), float(d.time), sim.input_struggle_tap)
			hud.toast("BLADES LOCKED", UI.BONE, 0.8)
			_set_foe_blade_warning(false)
			p_back_t = -0.3
			Sfx.play("clash", -2.0, 0.7)
			Sfx.play("shield_scrape", -6.0, 0.8)
			Game.haptic(40, 0.8)
			if "director" in self and director:
				director.cue("struggle", {"on": true, "at": to_local(_struggle_pt)})
		&"struggle_tap":
			var u: float = float(d.n) / maxf(float(d.need), 1.0)
			_struggle_lock(maxf(0.3, sim.b_t + 0.2))
			_struggle_shove = 1.0
			_struggle_since = 0.0
			sparks(_blades_cross(), cam.global_basis.x * (1.0 if int(d.n) % 2 == 0 else -1.0) + Vector3.UP * 0.7, 6, Color(1.0, 0.85, 0.55), 3.0 + 2.5 * u)      # the grind, off the steel where it crosses
			if int(d.n) % 3 == 0:
				Sfx.play("shield_scrape", -11.0, 1.2 + 0.3 * u)      # steel dragged along steel under the knocks
			Sfx.play("clash", -9.0 + 4.0 * u, 1.1 + 0.5 * u)
			shake(0.06 + 0.08 * u)
			Game.haptic(8, 0.4 + 0.5 * u)
			hud.struggle_progress(int(d.n))
		&"struggle_end":
			hud.struggle_end()
			if "director" in self and director:
				director.cue("struggle", {"on": false})
			var cross := _blades_cross()
			# (the rules are leaving the lock: both let go of it now, not a frame later)
			_struggle_on = false
			player_rig.release_bind()
			if foe_rig is FighterRig:
				foe_rig.release_bind()
			if d.won:
				# thrown off: the knight's blade sweeps theirs up and aside; the poise break and stagger that follow do the rest
				player_rig.parry(Vector2(-0.8, 0.6))
				sparks(cross, Vector3(0, 0.8, 0.4), Fx.BUDGET.perfect, Color(1.0, 0.82, 0.5), 7.0)
				Sfx.play("parry_perfect", -1.0, 0.9)
				hitstop(0.1)
				shake(0.4)
				Game.haptic(60, 1.0)
			else:
				# overpowered: shoved back across the stones
				p_back_t = 1.1
				player_rig.hurt()
				foe_rig.guard()
				fx.dust(_feet(player_rig), 8)
				Sfx.play("stagger", -3.0)
				_knight_voice("pain", -2.0)
				hud.toast("OVERPOWERED", Color("#d23a2a"), 0.9)
				hud.hurt_flash(0.4)
				Sfx.play("guard_break", 0.0)
				shake(0.6)
				Game.haptic(70, 1.0)
		&"story_beat":
			_story_beat(d)
		&"story_end":
			# the story has taken the fight: nothing is cut down, nobody falls; whoever asked for it carries on
			stage = Stage.DONE
			_stage_t = 0.0
			_result_sent = true
			_on_block(false)
			hud.cue.clear()
			hud.set_combat_visible(false, 0.25)
			Companion.leave_combat()
			interrupted.emit(str(d.get("how", "")), sim)
		&"seal":
			hud.seal(int(d.left), int(d.need), str(d.get("from", "")))
		&"seal_broken":
			hud.toast("THE ENGINES FALL SILENT", Color("#7fe6d8"), 1.8)
			Sfx.play("guard_break", -2.0, 0.7)
			arena.tint(Color("#7fe6d8"), 0.25)
			shake(0.5)
			Game.haptic(120, 0.9)
		&"restored":
			director.cue("phase")
			foe_rig.roar()
			hud.cue.clear()
			_set_foe_blade_warning(false)
			hud.toast("IT RISES", Color("#c08aff"), 1.4)
			hud.subtitle("He falls. The engines stand him up again. Break what feeds him: turn his blows, cut along the seam.", 4.2)
			Sfx.play("bell", -6.0, 0.8)
			sparks(foe_rig.chest_point(), Vector3.UP, 40, Color("#c08aff"), 7.0)
			shake(0.6)
		&"marks":
			if int(d.n) >= int(d.of):
				hud.toast("SENTENCED", Color("#d23a2a"), 1.2)
				Sfx.play("bell", -4.0, 0.7)
			elif int(d.n) > 0:
				hud.toast("MARKED  %d / %d" % [int(d.n), int(d.of)], Color("#c98a6a"), 0.8)
		&"combo_reset":
			hud.training_cuts([], "")
		&"player_advance":
			Sfx.play("footstep", -4.0)
		&"exhausted":
			hud.flash_stamina()
			_knight_voice("breath", -2.0)      # out of wind
		&"rift":
			hud.rift.show_dir(d.dir if _lesson < 0 else "")      # the lesson draws its own strokes; a seam beside them would only confuse
		&"surge_ready":
			Sfx.play("loot", -4.0, 0.8)
			Game.haptic(20, 0.5)
		&"relic_ready":
			Sfx.play("loot", -8.0, 1.3)
		&"surge":
			if _lesson_kind() == "surge":
				_lesson_done(_lesson)
			hud.toast("SURGE", Color("#ffb347"), 0.9)
			Sfx.play("ember_burst", -1.0)
			Sfx.play("parry_perfect", -4.0, 0.8)
			sparks(foe_rig.chest_point(), Vector3(0, 0.6, 1), 50, Color(1.0, 0.7, 0.3), 8.0)
			hud.cue.clear()
			_set_foe_blade_warning(false)
			shake(0.6)
			_slow = 0.4
			Game.haptic(80, 1.0)
		&"relic":
			if _lesson_kind() == "relic":
				_lesson_done(_lesson)
			hud.toast("MENDED", Color("#7fd4ff"), 0.8)
			Sfx.play("levelup", -6.0, 1.2)
			sparks(player_rig.chest_point(), Vector3.UP, 30, Color(0.5, 0.85, 1.0), 3.0)
			player_rig.flash(0.6)
		&"boss_hit":
			director.cue("exchange")
			f_back_t = minf(f_back_t + 0.16, 1.5)      # each blow drives it back a pace
			if d.get("crit", false) or str(d.get("named", "")) != "":
				_creature("pain", -5.0, 0.9)
			f_back += 0.05
			var at: Vector3 = _cut_point()
			var crit: bool = d.get("crit", false) or d.get("rift", false)
			if d.get("rift", false):
				Sfx.play("clash", -5.0, 1.5)
				hud.rift.burst()
			var cut: Vector2 = DuelSim.dir_vec(str(d.dir))
			_last_cut = cut
			sparks(at, cam.global_basis.x * cut.x - cam.global_basis.y * cut.y * 0.6 + Vector3(0, 0.35, 0) + cam.global_basis.z * 0.3, Fx.BUDGET.hit if crit else 10, Color(1.0, 0.8, 0.5) if not d.get("weak", false) else Color(0.6, 0.85, 1.0), 5.0)
			if d.get("rift", false):
				fx.element("rift", at)
			var p_elem = sim.pl.get("element") if sim.get("pl") is Dictionary else null
			if p_elem != null:
				fx.element(str(p_elem), at, Vector3.UP)
			foe_rig.flash(1.0 if crit else 0.6)
			var wt := weapon_weight()
			var fw := FighterRig.feel      # (the weight is the combat feel pass's; without it every weapon lands alike)
			if fw and (crit or wt >= 0.6):
				fx.flare(at, 0.3 + 0.4 * wt)      # (a heavy blow: a flash at the cut)
			if foe_rig is FighterRig:
				(foe_rig as FighterRig).flinch(cut, (0.75 if crit else 0.55) * (lerpf(0.85, 1.25, wt) if fw else 1.0), player_rig.cut_now())      # the body gives to the cut (the packs' hit reactions)
			Sfx.play("hit_armor", (-2.0 if crit else -5.0) + (2.0 * wt if fw else 0.0), (1.0 + 0.04 * int(d.get("combo", 1))) * (lerpf(1.12, 0.86, wt) if fw else 1.0))
			if crit:
				Sfx.play("hit_flesh", -6.0)
			# short: a flurry must not be held up by its own hits; a heavy blade's hit is held longer and shakes more
			hitstop((0.03 if crit else 0.016) * (lerpf(0.75, 2.6, wt) if fw else 1.0))
			shake((0.22 if crit else 0.12) * (lerpf(0.7, 1.9, wt) if fw else 1.0))
			if d.get("counter", false):
				hud.toast("COUNTER  ×%.1f" % DuelSim.COUNTER_MULT, UI.GOLD, 0.8)
				Sfx.play("parry_perfect", -6.0, 1.25)
				_ring(at, Color(1.0, 0.85, 0.5), 1.0, 0.3)
				hitstop(0.09)
			Game.haptic(roundi((18 if crit else 10) * (lerpf(0.8, 2.2, wt) if fw else 1.0)), lerpf(0.45, 0.85, wt) if fw else 0.5)
			hud.combo(int(d.get("combo", 1)))
			if _lesson >= 0:
				_lesson_hit(d)
			if training:
				hud.training_cuts(sim.p_hist.slice(maxi(0, sim.p_hist.size() - 5)), str(d.get("named", "")))
			if str(d.get("named", "")) != "":
				if Game.use_combo(str(d.get("combo_id", ""))):
					hud.toast("DISCOVERED  ·  " + str(d.named).to_upper(), UI.GOLD, 1.6)
					Sfx.play("parry_perfect", -4.0, 0.8)
				else:
					hud.toast(str(d.named).to_upper(), UI.BONE, 0.7)
				Sfx.play("clash", -3.0, 0.8)
				shake(0.25)
				hitstop(0.09)
		&"deflected":
			# a cut into a raised guard: the foe's own weapon comes across to meet it on the cut's side and the
			# knight's blade is stopped there and thrown back (a cut that lands bites the body; the knight's own block is
			# the shield taking a blow). A parry cut ringing off a foe already winding up leaves the wind-up alone.
			var met: Vector3 = foe_rig.blade_mid()
			if foe_rig is FighterRig and sim.b_state == DuelSim.B.IDLE and not d.get("whiff", false):
				met = _cut_point().lerp(player_rig.chest_point(), 0.3)
				if FighterRig.owned:
					(foe_rig as FighterRig).ward()
				else:
					foe_rig.parry(DuelSim.dir_vec(DuelSim.parry_dir_for(str(d.dir))))
				foe_rig.clash(met, 0.2)
				player_rig.halt(0.14)
			sparks(met, Vector3(0, 0.6, 1), 14, Color(1, 0.9, 0.7), 4.5)
			Sfx.play("deflect", -4.0, 1.3)
			foe_rig.flash(0.25)
			shake(0.1)
		&"boss_stagger":
			f_back_t = 1.0                 # reels away; the player follows in
			p_back_t = -0.55
			if foe_rig is FighterRig:
				(foe_rig as FighterRig).stagger(_last_cut, player_rig.cut_now())      # (the reaction paired to the cut that broke it)
			else:
				foe_rig.stagger()
			fx.dust(_feet(foe_rig), 7)
			hud.cue.clear()
			_set_foe_blade_warning(false)
			Sfx.play("stagger", -2.0)
			if d.get("break", false):
				hud.toast("PARRY BREAK" if _break_from in ["parry", "struggle"] else "GUARD BREAK", UI.GOLD, 1.0)
				shake(0.5)
				_slow = 0.35
		&"boss_recover":
			foe_rig.recover()
			if not _can_step:
				foe_rig.set_far(d.far)
			_set_foe_blade_warning(false)
		&"boss_idle":
			foe_rig.guard()
			if not _can_step:
				foe_rig.set_far(d.far)
		&"boss_retreat":
			if not _can_step:
				foe_rig.set_far(true)
			Sfx.play("dodge", -6.0, 0.8)
		&"boss_close":
			if not _can_step:
				foe_rig.set_far(false)
		&"phase_change":
			if d.get("quiet", false):
				# a lesser foe's change of temper: said, not staged (no camera, bell, music or roar)
				hud.toast(str(d.get("name", "")).to_upper(), Color("#d8a070"), 1.0)
				return
			director.cue("phase")
			foe_rig.roar()
			hud.cue.clear()
			_set_foe_blade_warning(false)
			_creature("roar", 0.0)
			Sfx.play("bell", -6.0)
			if Sfx.current_music() == "combat_a":
				Sfx.set_layer("combat_b")      # the layer was written against this cue only
			var eye := Color(str(foe.rig.get("eye", "#ff6a2a")))
			arena.tint(eye, 0.3 * int(d.phase))
			sparks(foe_rig.chest_point(), Vector3.UP, 40, eye, 7.0)
			shake(0.7)
			Game.haptic(120, 0.8)
			if str(d.roar) != "":
				hud.subtitle(d.roar, 4.2 if d.get("revive", false) else 3.2)
			if d.get("revive", false):
				hud.toast("IT RISES", Color("#c08aff"), 1.4)
			hud.set_phase_name(str(sim.phase().get("name", "")))
		&"status":
			if d.status == "drain":
				hud.toast("DRAINED", Color("#c08aff"), 0.8)
				hud.flash_stamina()
				Sfx.play("frost", -4.0, 0.6)
				fx.element("drain", player_rig.chest_point())
			elif d.status == "frostbite":
				hud.toast("FROSTBITTEN", UI.FROST, 1.0)
				Sfx.play("frost", -3.0)
			else:
				Sfx.play("ember_burst", -8.0)
		&"boss_dead":
			if story.get("yield", false):
				_begin_yield()
				return
			_creature("death", 0.0)
			_begin_finisher(d)
		&"player_dead":
			_begin_death()

## What this foe sounds like when it is not a person: "dragon", "beast", "guardian" or "" (plain roar set).
func _voice_kind() -> String:
	if str(foe.rig.get("kind", "")) == "dragon":
		return "dragon"
	if str(foe.id) == "cathedral_beast" or str(foe.get("cls", "")) in ["Monstrosity", "Soul-Eater"]:
		return "beast"
	if str(foe.id) in ["ashen_sentinel", "hollow_executioner", "gravewarden"] or str(foe.get("cls", "")) in ["Heavy", "Giant", "Guardian"]:
		return "guardian"
	return ""

## A creature sound, pitched to the creature's size. `what`: roar, growl, pain, death, effort, breath.
var _voice_quiet_until := 0.0
func _creature(what: String, vol: float = 0.0, gap: float = 0.0) -> void:
	if _clock < _voice_quiet_until:
		return
	_voice_quiet_until = _clock + gap
	var kind := _voice_kind()
	var pitch := 0.95 / maxf(float(foe.rig.scale) * 0.6, 0.8)
	var table := {
		"dragon": {"roar": ["dragon_roar_1", "dragon_roar_2"], "growl": ["dragon_growl_1", "dragon_growl_2"], "pain": ["dragon_pain_1", "dragon_pain_2"], "death": ["dragon_death"], "effort": ["dragon_growl_1"], "breath": ["dragon_breath"]},
		"beast": {"roar": ["beast_threat"], "growl": ["beast_growl_1", "beast_growl_2"], "pain": ["beast_pain"], "death": ["beast_death"], "effort": ["beast_lunge"], "breath": ["beast_breath"]},
		"guardian": {"roar": ["guardian_effort_2"], "growl": ["guardian_breath"], "pain": ["guardian_pain"], "death": ["guardian_death"], "effort": ["guardian_effort_1", "guardian_effort_2"], "breath": ["guardian_breath"]},
	}
	if table.has(kind) and table[kind].has(what):
		var set: Array = table[kind][what]
		Sfx.play(str(set[randi() % set.size()]), vol, pitch if kind != "guardian" else 1.0)
	elif what in ["roar", "death"]:
		Sfx.play("roar", vol, 0.9 / maxf(float(foe.rig.scale) * 0.75, 0.8))

func _on_strike(d: Dictionary) -> void:
	var a: Dictionary = d.attack
	_strike_hold = 0.2 if str(d.result) == "dodged" else 0.0      # (a dodged blade is seen through to the end of its sweep)
	_last_result = "%s %s %s" % [str(d.result), str(a.dir), str(a.kind)]
	var heavy := float(a.dmg) >= 30.0
	hud.cue.clear()
	_set_foe_blade_warning(false)
	var meet := player_rig.chest_point().lerp(foe_rig.blade_mid(), 0.45) + Vector3(0, 0.1, 0)
	if FighterRig.feel and foe_rig is FighterRig and str(d.result) != "hit":
		(foe_rig as FighterRig).turned = 0.6      # (turned, taken on the shield or slipped: its blade is stood out of him as soon as it is let go)
	if foe_rig is FighterRig and str(d.result) in ["parried", "blocked", "guard_break"] and str(a.get("kind", "")) not in ["thrust", "lunge"]:
		foe_rig.halt(0.3 if d.result == "parried" else 0.2)
	if foe_rig is FighterRig:
		# the real point on the foe's blade nearest the knight, so contact is where it looks like it is
		var a0: Vector3 = foe_rig.weapon_r.global_position
		var a1: Vector3 = foe_rig.blade_tip()
		meet = a0.lerp(a1, 0.72)
		if str(d.result) == "parried":
			# a parry takes the blow on the part of its blade that has come nearest the knight's own guard (72% along a
			# giant's sword, stopped early in its fall, was 2.6 m up: the knight's blade stood on end to touch it)
			var to_foe: Vector3 = foe_rig.global_position - player_rig.global_position
			to_foe.y = 0.0
			var front: Vector3 = player_rig.chest_point() + to_foe.normalized() * 0.4 * player_rig.scale.y + Vector3(0, 0.12, 0)
			meet = Geometry3D.get_closest_point_to_segment(front, a0.lerp(a1, 0.3), a1)
	if _lesson >= 0:
		_lesson_defended(_lesson_step({"parried": "parry", "dodged": "dodge", "blocked": "block"}.get(str(d.result), "")))
	# effects that belong to the blow itself, whatever came of it
	if str(a.get("kind", "")) == "slam":
		# where the blow comes down: beside the knight if it was dodged, otherwise just in front of the feet
		fx.chips(foe_rig.blade_tip() if str(d.result) == "dodged" else _feet(player_rig).lerp(_feet(foe_rig), 0.3))
	if a.get("element") != null and str(d.result) != "dodged":
		fx.element(str(a.element), meet if str(d.result) != "hit" else player_rig.chest_point(), _deflect_dir(a))
	match d.result:
		"parried":
			director.cue("clash", {"at": to_local(meet), "perfect": d.perfect})
			player_rig.guard()
			player_rig.clash(meet, 0.3 if d.perfect else 0.22)
			sparks(meet, _deflect_dir(a), Fx.BUDGET.perfect if d.perfect else Fx.BUDGET.parry, Color(1.0, 0.82, 0.5), 6.5 if d.perfect else 5.0)
			if FighterRig.feel:
				fx.flare(meet, 1.0 if d.perfect else 0.35)      # (the combat feel pass: a star at the contact, and a ring on a perfect parry)
				if d.perfect:
					fx.shock_ring(meet)
			Sfx.play("clash", 0.0)
			shake(0.35 if d.perfect else 0.2)
			hitstop(0.13 if d.perfect else 0.085)      # (long enough for the crossed blades to be seen)
			Game.haptic(35 if d.perfect else 18, 0.9 if d.perfect else 0.6)
			if d.perfect:
				Sfx.play("parry_perfect", -1.0)
				hud.toast("PERFECT PARRY")
		"dodged":
			if d.perfect:
				hud.toast("PERFECT DODGE", UI.BONE)
				_slow = 0.28
				Game.haptic(15, 0.4)
		"blocked":
			director.cue("exchange")
			player_rig.brace(meet, 0.34 if heavy else 0.26)
			sparks(meet, _deflect_dir(a), 10 if heavy else 7, Color(1, 0.8, 0.55), 3.5)
			fx.dust(_feet(player_rig), 7 if heavy else 4, null, 1.0 if heavy else 0.7)
			p_back_t = 0.75 if heavy else 0.4          # the blow shoves the player back across the stones
			Sfx.play("shield_heavy" if heavy else "block", 0.0)
			if player_rig.shield != null and is_instance_valid(player_rig.shield):
				Sfx.play("shield_hit", -4.0)      # the wood of the shield under the blade
			get_tree().create_timer(0.09).timeout.connect(func(): Sfx.play("shield_scrape", -9.0))      # the blade sliding off
			shake(0.3 if heavy else 0.18)
			hitstop(0.04)
			Game.haptic(22, 0.6)
		"guard_break":
			sparks(meet, _deflect_dir(a), Fx.BUDGET.hit, Color(1, 0.72, 0.4), 5.0)
			fx.dust(_feet(player_rig), 8)
			p_back_t = 1.1
			Sfx.play("guard_break", 0.0)
			Sfx.play("stagger", -5.0)      # driven back off the broken guard
			player_rig.hurt()
			player_rig.blocking = false
			shake(0.7)
			hitstop(0.09)
			Game.haptic(70, 1.0)
		"hit":
			if FighterRig.feel and foe_rig is FighterRig:
				(foe_rig as FighterRig).landed = 0.3      # (its blade is in him, as struck: not stood out of him at once)
			director.cue("exchange")
			sparks(player_rig.chest_point(), _deflect_dir(a), 12, Color(0.8, 0.12, 0.08), 3.5)
			fx.dust(_feet(player_rig), 7 if heavy else 4)
			p_back_t = 0.95 if heavy else 0.55
			Sfx.play("hit_armor", 0.0, 0.9)
			Sfx.play("hit_flesh", -2.0)
			if heavy:
				Sfx.play("stagger", -4.0)      # knocked back by it
			_knight_voice("pain")
			player_rig.hurt(DuelSim.dir_vec(str(a.get("dir", "D"))), (foe_rig as FighterRig).cut_now() if foe_rig is FighterRig else {}, heavy)
			_p_react = [p_back, p_back_t]
			hud.hurt_flash(0.55 if heavy else 0.4)
			shake(0.75 if heavy else 0.5)
			hitstop(0.07)
			Game.haptic(60 if heavy else 40, 1.0)
			if a.get("element") == "frost":
				Sfx.play("frost", -8.0)

func _begin_finisher(d: Dictionary) -> void:
	stage = Stage.FINISHER
	_stage_t = 0.0
	hud.set_combat_visible(false, 0.25)
	hud.cue.clear()
	hud.rift.show_dir("")
	_on_block(false)
	_slow = 1.2
	foe_rig.stagger()
	# the killing blow, then the fall
	get_tree().create_timer(0.35).timeout.connect(func():
		player_rig.swing(Vector2(-0.7, -0.7), 0.5)
		Sfx.play("finisher", 0.0))
	get_tree().create_timer(0.75).timeout.connect(func():
		var eye := Color(str(foe.rig.get("eye", "#ffb060")))
		sparks(foe_rig.chest_point(), Vector3(0, 1, 0.5), 60, eye, 8.0)
		foe_rig.flash(1.0)
		if "forgotten_monarch" in [str(foe.get("id", "")), str(foe.get("base", ""))] and foe_rig is FighterRig:
			# the long rigid cloak cannot lie on the floor: he goes down on his knees, bowed (as the Aftermath finds him)
			var down := CineSeat.make(foe_rig)
			down.kneel = true
			down.amount = 0.0
			create_tween().tween_property(down, "amount", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
			create_tween().tween_property(down, "slump", 1.0, 1.4).set_delay(0.3)
		elif _last_words() and foe_rig is FighterRig:
			# one with last words to say is not yet dead when they are said (PT03: "why is he talking to someone dead on
			# the floor"): beaten to his knees, the head still up and the light in the helm low; he goes down when he
			# has spoken (_finish)
			_dying = CineSeat.make(foe_rig)
			_dying.kneel = true
			_dying.amount = 0.0
			create_tween().tween_property(_dying, "amount", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
			create_tween().tween_property(_dying, "slump", 0.3, 1.2).set_delay(0.4)
			_dying_dir = -1.0 if str(d.get("dir", "L")).contains("L") else 1.0
		else:
			foe_rig.die(-1.0 if str(d.get("dir", "L")).contains("L") else 1.0)
			Sfx.play("death", -3.0)      # the armoured body going down; body_fall is the plate meeting the stones
		Sfx.when_landed(foe_rig, "body_fall", -2.0)      # plate meeting the stones, on the frame the body reaches them
		if foe_rig.eye_light:
			create_tween().tween_property(foe_rig.eye_light, "light_energy", foe_rig.eye_light.light_energy * 0.35 if _dying != null else 0.0, 1.5)
		shake(0.8)
		hitstop(0.16)
		Game.haptic(150, 1.0)
		Sfx.fight_over(2.5)
		if foe.boss:
			Sfx.play("bell", -3.0, 0.8))
	get_tree().create_timer(1.6).timeout.connect(func(): Sfx.sting("sting_victory", -2.0, "victory"))

## (dev, `--feeltrace`) one line a frame (TR) of where both fighters, their blades, their clips and the lens are, and one
## per rules event (TE) with where a landed cut's effect is put. The duel's own chances (`_randf`) and the rigs' idle
## easing are seeded, so the same bot fight on two builds can be diffed line by line (the combat feel switch, `FighterRig.feel`).
static var _feel_trace := OS.get_cmdline_user_args().has("--feeltrace")
var _tr0 := 0
var _tr_rng := RandomNumberGenerator.new()
## The duel's own chances (which way the foe circles, a breath after a roll): seeded with `--feeltrace` (the global
## numbers are also drawn by the effects and the sound, not always in the same order).
func _randf() -> float:
	return _tr_rng.randf() if _feel_trace else randf()
func _trace_begin() -> void:
	_tr_rng.seed = 7
	_tr0 = Engine.get_process_frames()
	var i := 0
	for r in [player_rig, foe_rig]:
		if r is FighterRig:
			i += 1
			r._rng_ease = RandomNumberGenerator.new()
			r._rng_ease.seed = i
	get_tree().process_frame.connect(_trace_tick)      # (before this frame's nodes: the state the last frame left)
	sim.ev.connect(func(n: StringName, d: Dictionary):
		if n in [&"poise", &"shield_charges"]:
			return
		var at := ("at " + _trace_v(_cut_point())) if n == &"boss_hit" else ""
		print("TE f%d t%.3f %s %s %s" % [Engine.get_process_frames() - _tr0, sim.time, n, str(d.get("result", d.get("dir", ""))), at]))

func _trace_v(v: Vector3) -> String:
	return "%.4f,%.4f,%.4f" % [v.x, v.y, v.z]

func _trace_tick() -> void:
	if not is_inside_tree() or not (player_rig is FighterRig) or not (foe_rig is FighterRig):
		return
	var k: FighterRig = player_rig
	var f: FighterRig = foe_rig
	print("TR f%d %s t%.3f b%s p%s | k %s y%.4f tip %s %s@%.3f | f %s y%.4f tip %s %s@%.3f | cam %s fov %.3f | stop %.3f trauma %.3f" % [
		Engine.get_process_frames() - _tr0, Stage.keys()[stage], sim.time, DuelSim.B.keys()[sim.b_state], DuelSim.P.keys()[sim.p_state],
		_trace_v(k.global_position), k.rotation.y, _trace_v(k.blade_tip()), k.skin.clip if k.skin else "-", k.skin.clip_t if k.skin else 0.0,
		_trace_v(f.global_position), f.rotation.y, _trace_v(f.blade_tip()), f.skin.clip if f.skin else "-", f.skin.clip_t if f.skin else 0.0,
		_trace_v(cam.global_position) if cam else "-", cam.fov if cam else 0.0, _freeze, _trauma])

var _dev_hp := 0.0
## (dev, `--bladelog`) every frame the foe's blade is inside the knight: how near the blade passes the line of the
## knight's spine, how much of it is beyond that line, and what both are doing; and every frame the two bodies stand
## within 2 cm of each other (`BODYLOG`, the CF17 spacing floor); with `--leglog`, the legs every frame (`LEGLOG`)
static var _blade_log := OS.get_cmdline_user_args().has("--bladelog")
var _last_result := ""
func _blade_log_tick() -> void:
	var f: FighterRig = foe_rig
	var k: float = player_rig.scale.y
	var a0: Vector3 = f.weapon_r.global_position
	var a1: Vector3 = f.blade_tip()
	if FighterRig.owned and player_rig is FighterRig:
		var bg := FighterRig.body_gap(player_rig, f)
		if cam != null:
			# (and as the player sees them: the clear angle between the two figures, legs and hips included, from the lens)
			var sep := FighterRig.screen_gap(cam.global_position, player_rig.silhouette(), f.silhouette())
			if OS.get_cmdline_user_args().has("--sidelog"):
				# (which parts stand over each other seen square from the side: along the line between the two, and in height)
				var u3: Vector3 = (f.global_position - player_rig.global_position).normalized()
				var sp: Array = player_rig.silhouette()
				var sq: Array = f.silhouette()
				var bestg := 1e9
				var bi := 0
				var bj := 0
				for i2: int in sp.size():
					for j2: int in sq.size():
						var a2: Array = sp[i2]
						var b2: Array = sq[j2]
						var cq := Geometry2D.get_closest_points_between_segments(Vector2((a2[0] as Vector3).dot(u3), (a2[0] as Vector3).y), Vector2((a2[1] as Vector3).dot(u3), (a2[1] as Vector3).y) + Vector2(0.001, 0), Vector2((b2[0] as Vector3).dot(u3), (b2[0] as Vector3).y), Vector2((b2[1] as Vector3).dot(u3), (b2[1] as Vector3).y) + Vector2(0.001, 0))
						var gq: float = cq[0].distance_to(cq[1]) - float(a2[2]) - float(b2[2])
						if gq < bestg:
							bestg = gq
							bi = i2
							bj = j2
				print("SIDELOG f%d: from the side %.2f m between the knight's %s and the foe's %s" % [Engine.get_process_frames(), bestg, FighterRig.SIL_PARTS[bi][0], FighterRig.SIL_PARTS[bj][0]])
			if sep < 0.0 or OS.get_cmdline_user_args().has("--screenall"):
				print("SCREENLOG f%d t %.2f %s shot %s: bodies overlap on screen by %.3f rad" % [Engine.get_process_frames(), sim.time, DuelSim.B.keys()[sim.b_state], director.shot if director != null else "-", -sep])
		if OS.get_cmdline_user_args().has("--leglog"):
			# (and the legs: the floor between the knight's foremost leg and the foe's along the line between them, CF26)
			print("LEGLOG f%d t %.2f %s p %s: floor between the legs %.2f m, nearest parts %.2f m (%s), trunks %.2f, centres %.2f, p_back %.2f f_back %.2f head %.2f" % [Engine.get_process_frames(), sim.time, DuelSim.B.keys()[sim.b_state], DuelSim.P.keys()[sim.p_state], FighterRig.line_gap(player_rig, f), FighterRig.figure_gap(player_rig, f), FighterRig.fig_pair, bg, foe_rig.position.distance_to(player_rig.position), p_back, f_back, FighterRig.head_gap(player_rig, f)])
		if OS.get_cmdline_user_args().has("--poselog"):
			# (and the knight's posture: how far the trunk is pitched forward, where the blade and its point are)
			var pr := player_rig as FighterRig
			var cn: Dictionary = pr.cut_now()
			print("POSELOG f%d t %.2f %s p %s clip %s@%.2f: trunk %.0f deg, hips %.2f head %.2f hand %.2f tip %.2f m up, lean %.2f drive %.2f" % [Engine.get_process_frames(), sim.time, DuelSim.B.keys()[sim.b_state], DuelSim.P.keys()[sim.p_state], str(cn.get("clip", "-")), float(cn.get("t", 0.0)), rad_to_deg(pr.trunk_pitch()), pr.skin.point("Hips").y, pr.skin.point("Head").y, pr.weapon_r.global_position.y - pr.global_position.y, pr.blade_tip().y - pr.global_position.y, pr._cut_lean, pr._cut_drive])
			var fbl := 1e9
			var fpart := -1
			var fwhere := 0.0
			var sil_p: Array = pr.silhouette()
			for ci: int in sil_p.size():
				var c: Array = sil_p[ci]
				var cp := Geometry3D.get_closest_points_between_segments(a0, a1, c[0], c[1])
				if (cp[0] as Vector3).distance_to(cp[1]) - float(c[2]) < fbl:
					fbl = (cp[0] as Vector3).distance_to(cp[1]) - float(c[2])
					fpart = ci
					fwhere = (cp[0] as Vector3).distance_to(a0) / maxf(a0.distance_to(a1), 0.01)
			var fsc: float = FighterRig.screen_gap(cam.global_position, pr.silhouette(), [[a0.lerp(a1, 0.25), a1, 0.04 * f.scale.x]]) if cam != null else 1.0
			if fbl < 0.05 or fsc < 0.0:
				print("FOEBLADE f%d %s foe %s: its blade %.2f m from the knight's figure, %.3f rad clear of it on screen, stood %.2f in %.2f, clip %s@%.2f p %s part %s at %.2f of the blade" % [Engine.get_process_frames(), DuelSim.B.keys()[sim.b_state], FighterRig.Mode.keys()[f.mode], fbl, fsc, f._stand_w, f._hand_in, f.skin.clip, f.skin.clip_t, DuelSim.P.keys()[sim.p_state], str(FighterRig.SIL_PARTS[fpart][0]) if fpart >= 0 and fpart < FighterRig.SIL_PARTS.size() else "-", fwhere])
		if bg < 0.02:
			print("BODYLOG t %.2f %s: trunks %.2f m apart over the ground, centres %.2f m, p_back %.2f f_back %.2f" % [sim.time, DuelSim.B.keys()[sim.b_state], bg, foe_rig.position.distance_to(player_rig.position), p_back, f_back])
	var near := Geometry3D.get_closest_points_between_segments(a0, a1, player_rig.global_position + Vector3(0, 0.95 * k, 0), player_rig.global_position + Vector3(0, 1.6 * k, 0))
	var d: float = (near[0] as Vector3).distance_to(near[1])
	if d < 0.26:
		var au: Dictionary = f.cut_now()
		print("BLADELOG t %.2f %s foe %s clip %s@%.2f(tc %.2f) last %s blocking %s: %.2f m from the spine at %.2f, %.2f m of blade beyond; apart %.2f reach %.2f f_back %.2f p_back %.2f" % [sim.time, DuelSim.B.keys()[sim.b_state],
			FighterRig.Mode.keys()[f.mode], str(au.get("clip", "-")), float(au.get("t", 0.0)), float(au.get("tc", 0.0)), _last_result, str(player_rig.blocking), d, (near[1] as Vector3).y - player_rig.global_position.y,
			(near[0] as Vector3).distance_to(a1), foe_rig.position.distance_to(player_rig.position), f.reach(), f_back, p_back])
var _dying: CineSeat             # the beaten foe is on his knees with his last words still to say
var _dying_dir := 1.0
## Whether the one just beaten speaks before he dies (his own line in his death scene, not yet heard).
func _last_words() -> bool:
	return _voice_key != "" and not story.get("quiet_end", false) and Story.pending(_voice_key + "_death")

## He has said it: the light in the helm goes out, the head drops, and he falls from his knees.
func _die_now() -> void:
	if _dying == null or not is_instance_valid(_dying) or not is_instance_valid(foe_rig):
		return
	if foe_rig.eye_light:
		create_tween().tween_property(foe_rig.eye_light, "light_energy", 0.0, 0.9)
	await create_tween().tween_property(_dying, "slump", 1.0, 0.9).set_trans(Tween.TRANS_SINE).finished
	if not is_inside_tree() or not is_instance_valid(_dying):
		return
	_dying.queue_free()
	_dying = null
	foe_rig.die(_dying_dir)
	Sfx.play("death", -3.0)
	Sfx.when_landed(foe_rig, "body_fall", -4.0)
	await get_tree().create_timer(1.5).timeout

## It is beaten, and is not cut down: it gives ground, and the blade comes down of its own accord. No killing blow,
## no fall; the scene that follows is the story's.
func _begin_yield() -> void:
	stage = Stage.FINISHER
	_stage_t = 1.3                     # past the blow's own shots: the camera goes to the beaten figure, then the victor
	hud.set_combat_visible(false, 0.25)
	hud.cue.clear()
	hud.rift.show_dir("")
	_on_block(false)
	_slow = 0.9
	foe_rig.stagger()
	f_back_t = 1.4
	Sfx.fight_over(2.5)
	if foe_rig.eye_light:
		create_tween().tween_property(foe_rig.eye_light, "light_energy", 0.0, 2.0)

const DEATH_FADE := 1.5          # seconds to black after the fall has played (the death screen follows)
var _death_fade: ColorRect
var _death_fall := 2.0           # seconds of the fall itself before the fade begins

func _begin_death() -> void:
	stage = Stage.DEATH
	_stage_t = 0.0
	_death_fall = maxf(1.6, SkinDriver.clip_length("death")) + 0.4      # the whole of the fall clip, and a moment lying still
	var fl := CanvasLayer.new()
	fl.layer = 15                    # over the fight's bars (5), under the screens that follow (20)
	add_child(fl)
	_death_fade = UI.full(ColorRect.new())
	_death_fade.color = Color(0.0, 0.0, 0.0, 0.0)
	_death_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fl.add_child(_death_fade)
	hud.set_combat_visible(false, 0.3)
	hud.cue.clear()
	player_rig.blocking = false
	player_rig.die(1.0)
	foe_rig.guard()
	Sfx.play("death", 0.0)
	Sfx.music("", 2.0)
	get_tree().create_timer(0.5).timeout.connect(func(): Sfx.sting("sting_defeat", -2.0))
	Game.haptic(200, 1.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(arena.env, "adjustment_saturation", 0.08, 2.2)
	tw.tween_property(arena.env, "tonemap_exposure", 0.55, 2.6)
