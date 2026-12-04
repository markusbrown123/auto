extends Node
## Feel suite: the duel as a thumb plays it. Needs a real window (GUI input is not dispatched headless):
##   xvfb-run godot --path . --rendering-method mobile --resolution 1280x720 --fixed-fps 60 res://tests/feel.tscn \
##       -- [--newtiming --newfoes --rigpass] [--foe=<id>] [--gear=<weapon id>] [--body=m|f] [--feel_out=<json>]
## Every stroke is a run of synthetic touches through the viewport into the real `SwipeInput` (one drag a frame, as a
## phone delivers them with input accumulation on), shaped like a thumb's: a minimum-jerk speed profile (slow start, fast
## middle, slow end), optionally bowed into an arc, at an angle a little off the intended line. Pads are pressed by touch
## on the real pads. Nothing calls the rules directly to make a move; the rules are only read (and held still between
## trials, so each trial starts from the same footing).
##
## Measured (printed as `measure` lines, and to --feel_out as JSON):
##  1. recognition: per direction and per stroke shape, the share read as the intended line, and the time from touch-down
##     to the cut being recognised;
##  2. cut latency: frames from recognition to the first frame the blade visibly moves (tip 3 cm in the knight's own
##     space), to the rules' contact, and the blade's distance from the foe's body at contact;
##  3. buffering: what happens to a swipe or a tap made during a cut, a dodge, a hurt reaction and a parry;
##  4. block and dodge: frames from the pad's touch to the shield or the body visibly moving;
##  5. the parry, block and dodge windows as experienced: touch-down at each lead before the blow lands, the outcome;
##  6. contact: where the foe's blade is when the rules land its blow (in the body for a hit, clear of it for a dodge).
var failed := 0
var out := {}
var dt: Duel
const FPS := 60.0

func ok(cond: bool, what: String) -> void:
	print(("  ok    " if cond else "  FAIL  ") + what)
	_log(("  ok    " if cond else "  FAIL  ") + what)
	if not cond:
		failed += 1

func measure(what: String) -> void:
	print("  measure  " + what)
	_log("  measure  " + what)

## (stdout is buffered when it is not a terminal: progress also goes to --feel_log, flushed line by line)
var _logf: FileAccess
func _log(line: String) -> void:
	if _logf == null and _arg("feel_log", "") != "":
		_logf = FileAccess.open(_arg("feel_log", ""), FileAccess.WRITE)
	if _logf != null:
		_logf.store_line(line)
		_logf.flush()

## Waits for `cond` to hold, for at most `limit` frames; true when it held.
func _until(cond: Callable, limit: int = 240) -> bool:
	for i: int in limit:
		if cond.call():
			return true
		await get_tree().process_frame
	_log("  (gave up waiting at frame %d)" % Engine.get_process_frames())
	return false

func _arg(k: String, def: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.trim_prefix("--" + k + "=")
	return def

func _ready() -> void:
	Game.save_dir_override = OS.get_cache_dir() + "/hollow_reign_feel"
	DirAccess.make_dir_recursive_absolute(Game.save_dir_override)
	Game.new_game()
	Game.profile.tutorial_done = true
	Game.profile.body = _arg("body", "m")
	for id: String in _arg("gear", "").split(",", false):
		if not Game.owns(id):
			Game.profile.inventory.append(id)
		Game.equip(id)
	Game.settings.quality = 0
	# the suite measures the combat feel pass, a switch in testing (off by default: Phone Test 03's duel): on for every
	# fight here (`Duel.setup` reads the setting), and at once for the strokes read before the first fight
	Game.settings.combat_feel = true
	FighterRig.feel = true
	FighterRig.au_in_led = float(_arg("feel_auin", str(FighterRig.au_in_led)))
	Game.apply_settings()
	# the 3D picture is not looked at: what is measured is the rigs' own poses, every frame, as they would be drawn (the
	# software renderer at 1280x720 managed about two frames a second; `--feel_draw` draws them anyway)
	get_viewport().disable_3d = not OS.get_cmdline_user_args().has("--feel_draw")
	out["switches"] = {"led": FighterRig.led, "rigpass": SkinDriver.rigpass, "newfoes": FoeProfile.enabled(), "combat_feel": FighterRig.feel}
	out["weapon"] = str(Game.profile.equipped.get("weapon", ""))
	print("feel: timing %s, foes %s, rig %s, combat feel %s, weapon %s, body %s" % [FighterRig.led, FoeProfile.enabled(), SkinDriver.rigpass, FighterRig.feel, out.weapon, Game.profile.body])
	var only := _arg("feel_only", "recog,latency,buffer,pads,windows,punish")
	if only.contains("recog"):
		await _recognition()
	var foe_id := _arg("foe", "hollow_soldier")
	dt = Duel.new()
	add_child(dt)
	dt.setup(foe_id, {"skip_intro": true, "seed": 5})
	RenderingServer.frame_pre_draw.connect(_sample)
	await _secs(0.8)
	dt.hud.swipe.connect(func(dir, _v): _recog.append([dir, Engine.get_process_frames()]))
	dt.sim.ev.connect(_on_sim)
	if only.contains("latency"):
		await _latency()
	if only.contains("buffer"):
		await _buffering()
	if only.contains("pads"):
		await _pads()
	if only.contains("windows"):
		await _windows()
	if only.contains("punish"):
		await _punish()
	_lens_report()
	out["pops"] = _pops
	measure("pops (a one-frame jump of a blade tip, in its owner's space, of 20 cm and 2.5 times the frames either side): %d %s; fastest tip knight %.0f m/s, foe %.0f m/s (per scale)" % [_pops.size(), str(_pops.slice(0, 8)), _tip_peak.knight, _tip_peak.foe])
	var path := _arg("feel_out", "")
	if path != "":
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(JSON.stringify(out, "  "))
	print("\nfeel:%s" % ("PASS" if failed == 0 else "%d FAILED" % failed))
	get_tree().quit(1 if failed > 0 else 0)

# ------------------------------------------------------------------ strokes
func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	get_viewport().push_input(e)

func _drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	get_viewport().push_input(e)

func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame

func _secs(s: float) -> void:
	await _frames(int(ceil(s * FPS)))

## A thumb's stroke: `chord` in screen pixels (y down) over `dur` seconds, bowed sideways by `bow` of its length.
var _down_frame := 0
func stroke(index: int, from: Vector2, chord: Vector2, dur: float, bow: float = 0.0) -> void:
	var n := maxi(2, int(round(dur * FPS)))
	var nrm := Vector2(-chord.y, chord.x).normalized() * chord.length() * bow * 4.0
	_touch(index, from, true)
	_down_frame = Engine.get_process_frames()
	for k: int in range(1, n + 1):
		await get_tree().process_frame
		var u := float(k) / n
		var s := u * u * u * (10.0 - 15.0 * u + 6.0 * u * u)
		_drag(index, from + chord * s + nrm * s * (1.0 - s))
	await get_tree().process_frame
	_touch(index, from + chord, false)

## Screen vector (y down) for a named line.
static func screen_vec(dir: String) -> Vector2:
	var v := DuelSim.dir_vec(dir)
	return Vector2(v.x, -v.y).normalized()

const SHAPES := {
	"flick": [100.0, 0.07],      # px, seconds: a short snap of the thumb
	"short": [160.0, 0.11],
	"medium": [280.0, 0.18],
	"long_slow": [420.0, 0.42],
	"lazy": [300.0, 0.6],         # a deliberate, unhurried draw
}
## [degrees off the line, bow]: straight, a little off either way, an arc either way, an arc and off together
const VARIANTS := [[0.0, 0.0], [14.0, 0.0], [-14.0, 0.0], [0.0, 0.1], [0.0, -0.1], [10.0, 0.1], [-10.0, -0.1]]

var _recog: Array = []
func _recognition() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var si := SwipeInput.new()
	layer.add_child(si)
	si.swiped.connect(func(d, _v): _recog.append([d, Engine.get_process_frames()]))
	await _frames(3)
	var size := get_viewport().get_visible_rect().size
	var res := {}
	var all_ok := 0
	var all_n := 0
	var straight_ok := 0
	var straight_n := 0
	for shape: String in SHAPES:
		var r := {"ok": 0, "n": 0, "none": 0, "ms": [], "wrong": []}
		for dir: String in DuelSim.DIRS:
			for v: Array in VARIANTS:
				var chord := screen_vec(dir).rotated(deg_to_rad(v[0])) * float(SHAPES[shape][0])
				var from := size * 0.5 - chord * 0.5 + Vector2(0, 60)
				_recog.clear()
				await stroke(0, from, chord, float(SHAPES[shape][1]), float(v[1]))
				await _frames(4)
				r.n += 1
				var got := "" if _recog.is_empty() else str(_recog[0][0])
				if got == "":
					r.none += 1
				else:
					r.ms.append((int(_recog[0][1]) - _down_frame) * 1000.0 / FPS)
				if got == dir:
					r.ok += 1
					if v[1] == 0.0 and v[0] == 0.0:
						straight_ok += 1
				else:
					r.wrong.append("%s%+d/%.2f->%s" % [dir, int(v[0]), float(v[1]), got if got != "" else "none"])
				if v[1] == 0.0 and v[0] == 0.0:
					straight_n += 1
		all_ok += r.ok
		all_n += r.n
		var ms: Array = r.ms
		ms.sort()
		var med: float = ms[ms.size() / 2] if not ms.is_empty() else -1.0
		res[shape] = {"accuracy": float(r.ok) / r.n, "unrecognised": r.none, "median_ms_from_down": med, "max_ms": ms.back() if not ms.is_empty() else -1.0, "wrong": r.wrong}
		measure("recognition %-9s %3d%% (%d/%d), none %d, touch-down to cut median %.0f ms, max %.0f ms; wrong: %s" % [shape, roundi(100.0 * r.ok / r.n), r.ok, r.n, r.none, med, res[shape].max_ms, str(r.wrong.slice(0, 8))])
	out["recognition"] = res
	ok(straight_ok == straight_n, "every straight stroke of every shape reads as its own line (%d/%d)" % [straight_ok, straight_n])
	ok(float(all_ok) / all_n >= 0.95, "strokes a little off the line or bowed read as the intended line at least 95%% of the time (%d%%)" % roundi(100.0 * all_ok / all_n))
	# a zig-zag without lifting still chains, and a slow drag or jitter still does not cut
	_recog.clear()
	var mid := size * 0.5
	_touch(0, mid, true)
	await get_tree().process_frame
	_drag(0, mid + Vector2(-90, 0))
	await get_tree().process_frame
	_drag(0, mid + Vector2(-200, 0))
	await get_tree().process_frame
	_drag(0, mid + Vector2(-110, 0))
	await get_tree().process_frame
	_drag(0, mid + Vector2(0, 0))
	await get_tree().process_frame
	_touch(0, mid, false)
	await _frames(3)
	var zz: Array = _recog.map(func(e): return e[0])
	ok(zz == ["L", "R"], "a zig-zag chains two cuts without lifting: %s" % str(zz))
	_recog.clear()
	_touch(0, mid, true)
	for i: int in 24:
		await get_tree().process_frame
		_drag(0, mid + Vector2(i * 6.0, 0))
	_touch(0, mid, false)
	_touch(0, mid, true)
	await get_tree().process_frame
	_drag(0, mid + Vector2(14, 5))
	await get_tree().process_frame
	_touch(0, mid, false)
	await _frames(3)
	ok(_recog.is_empty(), "a slow drag and a jitter are not cuts (%s)" % str(_recog))
	layer.queue_free()
	await _frames(2)

# ------------------------------------------------------------------ sampling every drawn frame
var _tip_p := []        # [frame, local tip, world tip] per drawn frame, player
var _tip_f := []        # foe
var _pops: Array = []
var _last_p := Vector3.INF
var _last_f := Vector3.INF
var _trace: Array[String] = []
var _trace_f: Array[String] = []
var _debug := OS.get_cmdline_user_args().has("--feel_debug")
func _sample() -> void:
	if dt == null or not is_instance_valid(dt) or dt.player_rig == null:
		return
	var f := Engine.get_process_frames()
	var lp: Vector3 = dt.player_rig.to_local(dt.player_rig.blade_tip())
	_tip_p.append([f, lp, dt.player_rig.blade_tip()])
	if _debug:
		var rg: FighterRig = dt.player_rig
		var hl: Vector3 = rg.to_local(rg.weapon_r.global_position)
		_trace.append("f%d %s au=%s xf=%.2f pin=%.2f whole=%.2f hand=(%.2f,%.2f,%.2f) dir=(%.2f,%.2f,%.2f) tip=(%.2f,%.2f,%.2f) sim=%s" % [
			f, FighterRig.Mode.keys()[rg.mode], rg._au_state, rg.skin.xf_u() if rg.skin else -1.0, rg._pin_t, rg._whole_w,
			hl.x, hl.y, hl.z, rg._last_dir_r.x, rg._last_dir_r.y, rg._last_dir_r.z, lp.x, lp.y, lp.z,
			DuelSim.P.keys()[dt.sim.p_state]])
		if _trace.size() > 8:
			_trace.pop_front()
	if _tip_p.size() > 600:
		_tip_p.pop_front()
	if _last_p != Vector3.INF:
		_pop_check(_dp, lp.distance_to(_last_p), "knight", f, dt.player_rig)
	_last_p = lp
	if dt.foe_rig is FighterRig:
		_lens_sample()
		# (here, after every node has posed for the frame: what is drawn)
		_gap_frames[f] = _body_gap(dt.player_rig, dt.foe_rig, true)      # (legs included: a giant is cut at the thigh)
		_foe_gap[f] = _blade_gap(dt.foe_rig, dt.player_rig)
		if _gap_frames.size() > 2000:
			_gap_frames.clear()
			_foe_gap.clear()
		var lf: Vector3 = dt.foe_rig.to_local(dt.foe_rig.blade_tip())
		_tip_f.append([f, lf, dt.foe_rig.blade_tip()])
		if _debug:
			var fg: FighterRig = dt.foe_rig
			var hf: Vector3 = fg.to_local(fg.weapon_r.global_position)
			_trace_f.append("f%d %s au=%s xf=%.2f pin=%.2f whole=%.2f stand=%.2f hand=(%.2f,%.2f,%.2f) dir=(%.2f,%.2f,%.2f) b=%s clip=%s@%.3f roll=%.2f pitch=%.2f" % [
				f, FighterRig.Mode.keys()[fg.mode], fg._au_state, fg.skin.xf_u() if fg.skin else -1.0, fg._pin_t, fg._whole_w, fg._stand_w,
				hf.x, hf.y, hf.z, fg._last_dir_r.x, fg._last_dir_r.y, fg._last_dir_r.z, DuelSim.B.keys()[dt.sim.b_state],
				fg.skin.clip if fg.skin else "-", fg.skin.clip_t if fg.skin else 0.0, fg.skin.clip_roll if fg.skin else 0.0, fg.skin.clip_pitch if fg.skin else 0.0] + " cax=" + str((fg.skin.clip_axis.get("Right", Vector3.ZERO) as Vector3).snapped(Vector3.ONE * 0.01)))
			if _trace_f.size() > 8:
				_trace_f.pop_front()
		if _tip_f.size() > 600:
			_tip_f.pop_front()
		if _last_f != Vector3.INF:
			_pop_check(_df, lf.distance_to(_last_f) / dt.foe_rig.scale.x, "foe", f, dt.foe_rig)
		_last_f = lf

## The duel lens (feel pass 11): every frame of the fight, what the player sees of the two (`CamDirector.lens_seen`).
var _lens := {"n": 0, "over": 0, "core": 0, "tall": 0, "feet": 0, "head": 0, "turn": 0.0, "wind": 0, "read": 0, "lost": 0}
func _lens_sample() -> void:
	if dt.director == null or dt.stage != Duel.Stage.FIGHT or dt.director.shot == "struggle":
		return
	var s: Dictionary = dt.director.lens_seen()
	if s.is_empty():
		return
	_lens.n += 1
	_lens.over += 1 if float(s.gap) < 0.0 else 0
	_lens.core += 1 if float(s.core) < 0.0 else 0
	_lens.tall += 1 if float(s.kh) > 1.0 else 0
	_lens.feet += 0 if bool(s.kfeet) else 1
	_lens.head += 0 if bool(s.fhead) else 1
	_lens.turn = maxf(float(_lens.turn), dt.director.turn_now)
	if OS.has_environment("HR_LENS_DBG") and (float(s.kh) > 1.0 or not bool(s.kfeet) or int(s.read) == 0):
		print("LDBG f%d %s %s shot %s kh %.2f klo %.2f kd %.2f bear %.0f why %s fov %.0f wide %.2f gap %.2f pside %.2f" % [Engine.get_process_frames(), DuelSim.B.keys()[dt.sim.b_state], DuelSim.P.keys()[dt.sim.p_state], dt.director.shot, s.kh, s.klo, s.kd, s.bear, s.why, dt.cam.fov, dt.director._wide, dt.gap, dt.p_side])
	if int(s.read) >= 0:
		_lens.wind += 1
		_lens.read += int(s.read)
		_lens.lost += 1 if str(s.why) in ["round", "side", "top", "under"] else 0

func _lens_report() -> void:
	var n := maxi(int(_lens.n), 1)
	out["lens"] = _lens
	measure("lens: %d frames of the fight; the two figures over each other on the picture %d (without the upper arms %d); the knight taller than the frame %d, feet out of it %d; the foe's head out of it %d; the view's fastest turn %.0f deg/s; wind-up frames readable %d of %d (the blade out of the frame or the lens too far round on %d; on the rest it is over the knight's figure)" % [
		_lens.n, _lens.over, _lens.core, _lens.tall, _lens.feet, _lens.head, _lens.turn, _lens.read, _lens.wind, _lens.lost])
	if dt.director._duel_lens():
		ok(float(_lens.turn) <= CamDirector.TURN_MAX + 1.0, "the view never turns faster than %.0f degrees a second (%.0f)" % [CamDirector.TURN_MAX, _lens.turn])
		ok(int(_lens.tall) == 0, "the knight is never taller than the frame (%d frames)" % _lens.tall)
		ok(float(_lens.feet) <= 0.02 * n, "the knight's feet are in the frame (out of it on %d of %d frames)" % [_lens.feet, n])
		ok(float(_lens.head) <= 0.02 * n, "the foe's head is in the frame (out of it on %d of %d frames)" % [_lens.head, n])
		ok(float(_lens.core) <= 0.03 * n, "the two bodies stand apart on the picture (over each other, the upper arms aside, on %d of %d frames)" % [_lens.core, n])
		if int(_lens.wind) >= 30:
			ok(float(_lens.lost) <= 0.2 * float(_lens.wind), "the foe's drawn-back blade is in the frame and seen from no further round than %.0f degrees (not so on %d of %d frames)" % [CamDirector.READ_BEAR, _lens.lost, _lens.wind])

## A pop: one frame's travel of the tip (own space) over 20 cm and over 2.5 times the frames either side of it (a fast cut
## is fast over several frames; a pop is a jump between two smooth ones).
var _dp: Array = [0.0, 0.0]
var _df: Array = [0.0, 0.0]
var _tip_peak := {"knight": 0.0, "foe": 0.0}
func _pop_check(hist: Array, d: float, who: String, f: int, rig) -> void:
	if dt._freeze > 0.0:
		hist[0] = 0.0
		hist[1] = 0.0
		return
	var mid: float = hist[1]
	if mid > 0.2 and mid > 2.5 * maxf(hist[0], d):
		_pops.append("%s %.2f m f%d %s" % [who, mid, f - 1, FighterRig.Mode.keys()[rig.mode]])
		if _debug:
			_log("POP %s %.2f m f%d\n  %s" % [who, mid, f - 1, "\n  ".join(PackedStringArray(_trace if who == "knight" else _trace_f))])
	_tip_peak[who] = maxf(_tip_peak[who], d * FPS)
	hist[0] = hist[1]
	hist[1] = d

func _tip_at(arr: Array, frame: int) -> Variant:
	for e: Array in arr:
		if int(e[0]) == frame:
			return e
	return null

## Holds the fight still between trials: the foe waits (open or on guard), the knight is free and fresh.
func _hold(open: bool) -> void:
	var s := dt.sim
	s.b_hp_max = 1.0e9
	s.b_hp = 1.0e9
	s.b_far = false
	s.p_buffer = {}
	s.p_queue.clear()
	s.p_parry = {}
	s.p_block = false
	dt.player_rig.blocking = false
	s._set_p(DuelSim.P.FREE, 0.0)
	s.pl.stamina = s.pl.max_stamina
	s.pl.hp = s.pl.max_hp
	s.p_shield = s.p_shield_max
	s.b_poise = s.b_poise_max
	if open:
		s.b_state = DuelSim.B.RECOVER
		s.b_t = 1.0e9
		s._emit(&"boss_recover", {"time": 1.0e9, "far": false})
	else:
		s._go_idle(1.0e9)

var _events: Array = []
func _on_sim(n: StringName, d: Dictionary) -> void:
	_events.append([n, Engine.get_process_frames(), d])
	if OS.get_cmdline_user_args().has("--feel_debug") and n == &"boss_strike":
		var fr = dt.foe_rig
		_log("    strike %s f%d: apart %.2f (p_back %.2f -> %.2f, f_back %.2f -> %.2f), foe reach %.2f, ring %.2f p_side %.2f; foe blade in knight space grip %s tip %s; clip %s" % [d.result, Engine.get_process_frames(), dt.player_rig.global_position.distance_to(fr.global_position), dt.p_back, dt.p_back_t, dt.f_back, dt.f_back_t, fr.reach(), dt.ring, dt.p_side, str(dt.player_rig.to_local(fr.weapon_r.global_position).snapped(Vector3.ONE * 0.01)), str(dt.player_rig.to_local(fr.blade_tip()).snapped(Vector3.ONE * 0.01)), str(fr.cut_now().get("clip", ""))])
		if fr is FighterRig and not (fr as FighterRig)._au.is_empty():
			var au: Dictionary = (fr as FighterRig)._au
			_log("      foe clip time: au_t %.3f hit %.3f from %.3f led %s pre %.2f ts %.2f tc %.2f mode %s state %s; sim b_t %.3f windup %.3f" % [(fr as FighterRig)._au_t, float(au.hit), float(au.from), str(au.get("led", false)), float(au.pre), float(au.ts), float(au.tc), FighterRig.Mode.keys()[fr.mode], (fr as FighterRig)._au_state, dt.sim.b_t, dt.sim.b_windup_total])
	if OS.get_cmdline_user_args().has("--feel_debug") and n in [&"boss_hit", &"deflected", &"player_swing"]:
		_log("    %s f%d: apart %.2f (gap %.2f p_back %.2f -> %.2f, f_back %.2f -> %.2f), reach %.2f" % [n, Engine.get_process_frames(), dt.player_rig.global_position.distance_to(dt.foe_rig.global_position), dt.gap, dt.p_back, dt.p_back_t, dt.f_back, dt.f_back_t, dt.player_rig.reach()])
		var pr = dt.player_rig
		_log("      blade in foe space: grip %s tip %s; clip %s" % [str(dt.foe_rig.to_local(pr.weapon_r.global_position).snapped(Vector3.ONE * 0.01)), str(dt.foe_rig.to_local(pr.blade_tip()).snapped(Vector3.ONE * 0.01)), str(pr.cut_now().get("clip", "")) + " reach " + str((pr._au.get("reach_v", Vector3.ZERO) as Vector3).snapped(Vector3.ONE * 0.01)) + " pitch " + str(snappedf(float(pr._au.get("pitch", 0.0)), 0.01))])

func _first_event(names: Array, since: int) -> Array:
	for e: Array in _events:
		if int(e[1]) >= since and names.has(e[0]):
			return e
	return []

func _count(n: StringName, since: int) -> int:
	var c := 0
	for e: Array in _events:
		if int(e[1]) >= since and e[0] == n:
			c += 1
	return c

## Shortest distance from a fighter's blade (grip to tip) to a rig's body capsules, less their radius (negative: inside).
func _blade_gap(attacker, target) -> float:
	var a: Vector3 = attacker.weapon_r.global_position
	var b: Vector3 = attacker.blade_tip()
	var caps: Array = target.hit_caps()
	var best := 99.0
	for c: Array in caps.slice(maxi(0, caps.size() - 2)):
		var ca: Vector3 = c[0]
		var cb: Vector3 = c[1]
		var d: float
		if ca.is_equal_approx(cb):
			d = Geometry3D.get_closest_point_to_segment(ca, a, b).distance_to(ca)
		else:
			var cp := Geometry3D.get_closest_points_between_segments(a, b, ca, cb)
			d = cp[0].distance_to(cp[1])
		best = minf(best, d - float(c[2]))
	return best

## The nearest an attacker's blade comes to the target's whole body, legs included (hit_caps are trunk and head).
func _body_gap(attacker, target, arms := false) -> float:
	var best := _blade_gap(attacker, target)
	if not (target is FighterRig) or target.skin == null or not target.skin.ok:
		return best
	var a: Vector3 = attacker.weapon_r.global_position
	var b: Vector3 = attacker.blade_tip()
	var g: Transform3D = target.body.global_transform
	var r: float = 0.07 * target.scale.x
	# the hips and legs as drawn: each part as wide as the armour that bone carries (the Colossus' tassets and thigh
	# plates, where an axe cut under the hips met steel the bare 7 cm legs left 0.1-0.4 m off, CF23)
	var sil: Array = target.silhouette(true)
	for i: int in FighterRig.SIL_PARTS.size():
		if i < sil.size() and str(FighterRig.SIL_PARTS[i][0]) in ["Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
			var cs := Geometry3D.get_closest_points_between_segments(a, b, sil[i][0], sil[i][1])
			best = minf(best, cs[0].distance_to(cs[1]) - float(sil[i][2]))
	for side: String in ["Left", "Right"]:
		if not arms:
			continue
		# (and the shoulder and upper arm, pauldron included: a wide foe is cut there)
		var cq := Geometry3D.get_closest_points_between_segments(a, b, g * target.skin.point(side + "Arm"), g * target.skin.point(side + "ForeArm"))
		best = minf(best, cq[0].distance_to(cq[1]) - r - FighterRig.BODY_ARMOUR * target.scale.x)
	return best

# ------------------------------------------------------------------ 6. the punish: a defended blow, then the opening cut into
## The commonest exchange of the fight, played as a thumb plays it: the foe's blow is parried, blocked or dodged, then
## the knight cuts into the opening (a swipe every 0.22 s until the foe is back on guard). Measured over the whole of
## it: the nearest the foe's spent blade comes to the knight's body and legs (a spent blade lying through the knight
## stepping in, FA12), how close the two trunks come, and how many cuts landed.
const PUNISH_REACT := 0.15     # seconds from the defended blow to the first swipe into the opening (a quick player)
func _punish() -> void:
	_log("section punish at frame %d" % Engine.get_process_frames())
	var size := get_viewport().get_visible_rect().size
	var mid := size * 0.5 + Vector2(0, 60)
	var s := dt.sim
	var combo := _plain_combo("slash")
	if combo.is_empty():
		combo = _plain_combo("")
	if combo.is_empty():
		measure("no plain blow on this foe: punish skipped")
		return
	var a: Dictionary = combo.attacks[0]
	var res := {}
	var cuts := ["R", "L", "DR", "UL", "D", "U"]
	for how: String in ["parry", "block", "dodge"]:
		if how == "dodge" and str(a.dodge) == "none":
			continue
		_hold(false)
		s.b_hp_max = 1.0e9
		await _secs(0.7)
		_events.clear()
		s._start_combo(combo, false)
		var impact: float = s.time + float(s.b_windup_total)
		await _until(func(): return not (s.time < impact - 0.14 and s.b_state == DuelSim.B.WINDUP), 400)
		match how:
			"parry":
				var chord := screen_vec(DuelSim.parry_dir_for(str(a.dir))) * 180.0
				stroke(0, mid - chord * 0.5, chord, 0.09)
			"block":
				_touch(1, dt.hud.pad_block.get_global_rect().get_center(), true)
			"dodge":
				var pad: Control = dt.hud.pad_l if str(a.dodge) == "L" else dt.hud.pad_r
				_touch(1, pad.get_global_rect().get_center(), true)
				await get_tree().process_frame
				_touch(1, pad.get_global_rect().get_center(), false)
		var f0 := Engine.get_process_frames()
		await _until(func(): return not _first_event([&"boss_strike"], f0 - 2).is_empty(), 120)
		var st := _first_event([&"boss_strike"], f0 - 2)
		if how == "block":
			await _frames(4)
			_touch(1, dt.hud.pad_block.get_global_rect().get_center(), false)
		var blade := 99.0
		var inside := 0
		var trunk := 99.0
		var apart := 99.0
		var legs := 99.0      # the least floor between the knight's foremost leg and the foe's legs, along the line between them (CF26)
		var legs_in := 0      # frames of a cut with the knight's leg more than 0.1 m past the foe's nearest
		var pitch := 0.0      # the most the knight's trunk, hips to neck, is pitched forward in a cut (degrees; feel pass 8)
		var bowed := 0        # frames of a cut with it past 60 degrees (the packs' greatsword cuts bow 46-56 by themselves)
		var low := 99.0       # the lowest the knight's head comes in a cut (metres)
		var n := 0
		var k := 0
		var t_cut := s.time + PUNISH_REACT      # (a thumb's reaction to the opening: no one swipes on the frame of the parry)
		var f1 := Engine.get_process_frames()
		while Engine.get_process_frames() - f1 < 150:
			await get_tree().process_frame
			if not dt.foe_rig is FighterRig:
				break
			var bg := _body_gap(dt.foe_rig, dt.player_rig)
			blade = minf(blade, bg)
			if bg < -0.03:
				inside += 1
				if _debug:
					var fr: FighterRig = dt.foe_rig
					_log("      inside f%d: %.2f m (trunk/head %.2f) foe %s au=%s b=%s p=%s p_back %.2f f_back %.2f clear_spent %s tip in knight space %s" % [Engine.get_process_frames(), bg, _blade_gap(fr, dt.player_rig), FighterRig.Mode.keys()[fr.mode], fr._au_state, DuelSim.B.keys()[s.b_state], DuelSim.P.keys()[s.p_state], dt.p_back, dt.f_back, fr.clear_spent, str(dt.player_rig.to_local(fr.blade_tip()).snapped(Vector3.ONE * 0.01))])
			trunk = minf(trunk, FighterRig.body_gap(dt.player_rig, dt.foe_rig))
			if s.p_state == DuelSim.P.SWING:
				legs = minf(legs, FighterRig.line_gap(dt.player_rig, dt.foe_rig))
				legs_in += int(FighterRig.line_gap(dt.player_rig, dt.foe_rig) < -0.1)
				if dt.player_rig is FighterRig and (dt.player_rig as FighterRig).skin != null and (dt.player_rig as FighterRig).skin.ok:
					var tp := rad_to_deg((dt.player_rig as FighterRig).trunk_pitch())
					pitch = maxf(pitch, tp)
					bowed += int(tp > 60.0)
					low = minf(low, (dt.player_rig as FighterRig).skin.point("Head").y)
			if _debug and dt.foe_rig is FighterRig and (dt.foe_rig as FighterRig).skin != null and (dt.foe_rig as FighterRig).skin.ok:
				# (the foe's feet over the floor, from the knight along the line between them: CF23)
				var fr2: FighterRig = dt.foe_rig
				var u2: Vector3 = (fr2.global_position - dt.player_rig.global_position)
				u2.y = 0.0
				u2 = u2.normalized()
				var gl: Vector3 = fr2.body.global_transform * fr2.skin.point("LeftFoot") - dt.player_rig.global_position
				var gr: Vector3 = fr2.body.global_transform * fr2.skin.point("RightFoot") - dt.player_rig.global_position
				_log("      feet f%d: foe %s hit %s L %.2f R %.2f m from the knight (lifted %.2f %.2f), centre %.2f, f_back %.2f p_back %.2f, b=%s p=%s" % [Engine.get_process_frames(), FighterRig.Mode.keys()[fr2.mode], fr2._hit_n, gl.dot(u2), gr.dot(u2), gl.y, gr.y, (fr2.global_position - dt.player_rig.global_position).dot(u2), dt.f_back, dt.p_back, DuelSim.B.keys()[s.b_state], DuelSim.P.keys()[s.p_state]])
			if _debug and s.p_state == DuelSim.P.SWING:
				_log("      swing f%d: blade-body %.2f p_back %.2f->%.2f p_side %.2f owed %.2f f_back %.2f->%.2f elapsed %.2f contact %.2f landed %s" % [Engine.get_process_frames(), float(_gap_frames.get(Engine.get_process_frames(), 99.0)), dt.p_back, dt.p_back_t, dt.p_side, dt.p_side_owed, dt.f_back, dt.f_back_t, s.p_elapsed, float(s.p_swing.get("contact", 0.0)), str(s.p_swing.get("landed", false))])
			var pp: Vector3 = dt.player_rig.global_position - dt.foe_rig.global_position
			apart = minf(apart, Vector2(pp.x, pp.z).length())
			if s.boss_open() and s.time >= t_cut:
				var chord2 := screen_vec(str(cuts[k % cuts.size()])) * 240.0
				stroke(0, mid - chord2 * 0.5, chord2, 0.1)
				k += 1
				t_cut = s.time + 0.22
			if not s.boss_open() and k > 0 and s.b_state != DuelSim.B.STAGGER:
				break
		var lands: Array = []
		for e: Array in _events:
			if e[0] == &"boss_hit" and int(e[1]) >= f1:
				n += 1
				var g := 99.0
				for q: int in 3:
					g = minf(g, float(_gap_frames.get(int(e[1]) + q, 99.0)))
				lands.append(snappedf(g, 0.01))
		var row := [("?" if st.is_empty() else str(st[2].result)), k, n, snappedf(blade, 0.01), inside, snappedf(trunk, 0.01), snappedf(apart, 0.01), lands]
		res[how] = row
		measure("punish after %s on %s: [outcome, swipes, cuts landed, spent blade nearest the knight's body+legs m, frames it is inside, nearest body to body (shoulder width) m, nearest centre to centre m, knight's blade to body at each landed cut m] %s" % [how, combo.id, str(row)])
		ok(trunk >= -0.03, "punishing after %s, the knight's body stays out of the foe's (%.2f m)" % [how, trunk])
		measure("punish after %s: least floor between the knight's foremost leg and the foe's legs while cutting %.2f m, frames more than 0.1 m past them %d" % [how, legs, legs_in])
		if Duel.leg_floor:
			# (a frame or two of a new clip's stride may pass before the spacing answers it)
			ok(legs_in <= 3, "punishing after %s, the knight's front leg stops short of the foe's legs (%d frames past them, least %.2f m)" % [how, legs_in, legs])
		measure("punish after %s: the knight's trunk pitched forward at most %.0f deg while cutting, frames past 60 deg %d, head lowest %.2f m" % [how, pitch, bowed, low])
		if FighterRig.owned:
			# (a cut is a strike, not a bow: pass 7's lean folded the knight to 65-87 degrees, helmet at the floor)
			ok(bowed <= 3, "punishing after %s, the knight cuts upright or driving forward, not bowed (%d frames past 60 deg, most %.0f)" % [how, bowed, pitch])
		for g2: float in lands:
			if g2 > 0.15:
				ok(false, "punishing after %s, every landed cut has the blade at the body (%s m)" % [how, str(lands)])
				break
		await _secs(0.8)
	out["punish"] = res

# ------------------------------------------------------------------ 2. cut latency
func _latency() -> void:
	_log("section latency at frame %d" % Engine.get_process_frames())
	var size := get_viewport().get_visible_rect().size
	var res := {}
	for open: bool in [true, false]:
		var firsts: Array = []
		var contacts: Array = []
		var gaps: Array = []
		var nears: Array = []
		var tips: Array = []
		var rows: Array = []
		for dir: String in DuelSim.DIRS:
			_hold(open)
			await _secs(0.7)
			_recog.clear()
			var chord := screen_vec(dir) * 220.0
			var t0 := _events.size()
			await stroke(0, size * 0.5 - chord * 0.5 + Vector2(0, 60), chord, 0.12)
			await _secs(0.6)
			if _recog.is_empty():
				rows.append("%s none" % dir)
				continue
			var rf := int(_recog[0][1])
			var base = _tip_at(_tip_p, rf - 1)
			var first := -1
			for e: Array in _tip_p:
				if int(e[0]) >= rf and base != null and (e[1] as Vector3).distance_to(base[1]) > 0.03:
					first = int(e[0]) - rf
					break
			var land := _first_event([&"boss_hit", &"deflected"], rf)
			var cf := int(land[1]) - rf if not land.is_empty() else -1
			var gap := 99.0
			if not land.is_empty():
				gap = _gap_at(int(land[1]))
			# the nearest the blade comes to the body over the cut, and when (frames from recognition)
			var near := 99.0
			var near_f := -1
			var fastest := 0.0
			for k: int in range(0, 30):
				var g := _gap_at(rf + k)
				if g < near:
					near = g
					near_f = k
				var a = _tip_at(_tip_p, rf + k)
				var b = _tip_at(_tip_p, rf + k - 1)
				if a != null and b != null:
					fastest = maxf(fastest, (a[1] as Vector3).distance_to(b[1]) * FPS)
			firsts.append(first)
			contacts.append(cf)
			gaps.append(gap)
			nears.append([snappedf(near, 0.01), near_f])
			tips.append(roundi(fastest))
			rows.append("%s first %d contact %d gap %.2f nearest %.2f at %d, tip %.0f m/s" % [dir, first, cf, gap, near, near_f, fastest])
		firsts.sort()
		contacts.sort()
		var key := "open" if open else "guarded"
		res[key] = {"first_move_frames": firsts, "contact_frames": contacts, "blade_gap_at_contact_m": gaps, "nearest": nears, "tip_peak_ms": tips, "rows": rows}
		measure("  %s: nearest the blade comes to the body over the cut [m, frame] %s; tip peak speed m/s %s" % [key, str(nears), str(tips)])
		measure("cut latency (%s foe) at %d fps: first visible blade movement %s frames after recognition; rules' contact %s frames; blade-to-body at contact %s m" % [key, int(FPS), str(firsts), str(contacts), str(gaps.map(func(g): return snappedf(g, 0.01)))])
		ok(not firsts.is_empty() and firsts.back() >= 0 and firsts.back() <= 2, "a recognised cut moves the blade within 2 frames at 60 fps (%s foe, worst %d)" % [key, firsts.back() if not firsts.is_empty() else -1])
	out["latency"] = res

var _gap_frames := {}
func _gap_at(frame: int) -> float:
	return float(_gap_frames.get(frame, 99.0))


var _foe_gap := {}

# ------------------------------------------------------------------ 3. buffering
func _buffering() -> void:
	_log("section buffering at frame %d" % Engine.get_process_frames())
	var size := get_viewport().get_visible_rect().size
	var mid := size * 0.5 + Vector2(0, 60)
	var s := dt.sim
	var res := {}
	var swing: float = float(s.pl.swing_time)
	# a: a second swipe made 40% into a cut on an open foe
	_hold(true)
	await _secs(0.6)
	var since := Engine.get_process_frames()
	await stroke(0, mid - Vector2(110, 0), Vector2(220, 0), 0.1)
	await _until(func(): return s.p_state == DuelSim.P.SWING)
	await _until(func(): return s.p_elapsed >= swing * 0.4 - 0.1)
	await stroke(0, mid + Vector2(110, 0), Vector2(-220, 0), 0.1)
	await _secs(1.2)
	res["swipe_during_cut"] = _count(&"player_swing", since)
	ok(res.swipe_during_cut == 2, "a swipe made during a cut is thrown after it (%d cuts)" % res.swipe_during_cut)
	# b: a swipe made late in a sidestep (the counter-cut after a dodge)
	for at: float in [0.5, 0.7, 0.85]:
		_hold(true)
		await _secs(0.6)
		since = Engine.get_process_frames()
		_touch(1, dt.hud.pad_r.get_global_rect().get_center(), true)
		await get_tree().process_frame
		_touch(1, dt.hud.pad_r.get_global_rect().get_center(), false)
		await _until(func(): return not (s.p_state == DuelSim.P.DODGE and s.p_elapsed < DuelSim.DODGE_TIME * at - 0.06))
		var was_dodging := s.p_state == DuelSim.P.DODGE
		await stroke(0, mid - Vector2(110, 0), Vector2(220, 0), 0.1)
		await _secs(1.0)
		var k := "swipe_at_%d%%_of_dodge" % roundi(at * 100.0)
		res[k] = _count(&"player_swing", since)
		ok(res[k] == 1 and was_dodging, "a swipe made %d%% into a sidestep is thrown when it ends (%d cuts)" % [roundi(at * 100.0), res[k]])
	# c: a dodge tapped during a cut
	_hold(true)
	await _secs(0.6)
	since = Engine.get_process_frames()
	await stroke(0, mid - Vector2(110, 0), Vector2(220, 0), 0.1)
	await _until(func(): return s.p_state == DuelSim.P.SWING)
	_touch(1, dt.hud.pad_l.get_global_rect().get_center(), true)
	await get_tree().process_frame
	_touch(1, dt.hud.pad_l.get_global_rect().get_center(), false)
	var df := Engine.get_process_frames()
	while s.p_state != DuelSim.P.DODGE and Engine.get_process_frames() - df < 60:
		await get_tree().process_frame
	res["dodge_during_cut_frames"] = Engine.get_process_frames() - df if s.p_state == DuelSim.P.DODGE else -1
	ok(res.dodge_during_cut_frames >= 0, "a dodge tapped during a cut is taken at its cancel frame (%d frames later)" % res.dodge_during_cut_frames)
	await _secs(0.8)
	# d: a swipe made while reeling from a blow (a hurt reaction), at its start and its end
	for at: float in [0.2, 0.6]:
		_hold(false)
		await _secs(0.5)
		since = Engine.get_process_frames()
		s._set_p(DuelSim.P.HURT, DuelSim.HURT_TIME)
		dt.player_rig.hurt()
		await _until(func(): return s.p_elapsed >= DuelSim.HURT_TIME * at)
		await stroke(0, mid - Vector2(110, 0), Vector2(220, 0), 0.1)
		await _secs(0.9)
		var k2 := "swipe_at_%d%%_of_hurt" % roundi(at * 100.0)
		res[k2] = _count(&"player_swing", since) + _count(&"player_parry_swing", since)
		measure("a swipe made %d%% into a hurt reaction (%.2f s): %s" % [roundi(at * 100.0), DuelSim.HURT_TIME, "thrown after it" if res[k2] > 0 else "EATEN"])
	# e: a block raised during a cut: how long until the guard holds
	_hold(true)
	await _secs(0.6)
	await stroke(0, mid - Vector2(110, 0), Vector2(220, 0), 0.1)
	await _until(func(): return s.p_state == DuelSim.P.SWING)
	var bf := Engine.get_process_frames()
	_touch(1, dt.hud.pad_block.get_global_rect().get_center(), true)
	while not (s.p_block and s.p_state == DuelSim.P.FREE) and Engine.get_process_frames() - bf < 90:
		await get_tree().process_frame
	res["block_during_cut_ms"] = (Engine.get_process_frames() - bf) * 1000.0 / FPS
	measure("shield raised during a %.2f s cut: the guard holds %.0f ms later" % [swing, res.block_during_cut_ms])
	_touch(1, dt.hud.pad_block.get_global_rect().get_center(), false)
	await _secs(0.5)
	out["buffering"] = res

# ------------------------------------------------------------------ 4. pads
func _pads() -> void:
	_log("section pads at frame %d" % Engine.get_process_frames())
	var s := dt.sim
	var res := {}
	# block: the shield (or, two-handed, the blade) visibly comes up
	_hold(false)
	await _secs(0.8)
	var guard_node: Node3D = dt.player_rig.shield if dt.player_rig.shield != null else dt.player_rig.weapon_r
	var p0: Vector3 = dt.player_rig.to_local(guard_node.global_position)
	var bf := Engine.get_process_frames()
	_touch(1, dt.hud.pad_block.get_global_rect().get_center(), true)
	var rule_f := -1
	var vis_f := -1
	for i: int in 40:
		await get_tree().process_frame
		if rule_f < 0 and s.p_block:
			rule_f = Engine.get_process_frames() - bf
		if vis_f < 0 and dt.player_rig.to_local(guard_node.global_position).distance_to(p0) > 0.03:
			vis_f = Engine.get_process_frames() - bf
	_touch(1, dt.hud.pad_block.get_global_rect().get_center(), false)
	res["block"] = {"rules_frames": rule_f, "visible_frames": vis_f}
	measure("block pad: guard up in the rules after %d frames, %s visibly moving after %d frames (%d fps)" % [rule_f, "shield" if dt.player_rig.shield != null else "blade", vis_f, int(FPS)])
	ok(vis_f >= 0 and vis_f <= 3, "the guard visibly answers the block pad within 3 frames (%d)" % vis_f)
	await _secs(0.6)
	# dodge: the body leaves the line
	for side: int in [-1, 1]:
		_hold(false)
		await _secs(0.8)
		var pad: Control = dt.hud.pad_l if side < 0 else dt.hud.pad_r
		var x0: Vector3 = dt.player_rig.global_position
		var c0: Vector3 = dt.player_rig.chest_point()
		var f0 := Engine.get_process_frames()
		_touch(1, pad.get_global_rect().get_center(), true)
		await get_tree().process_frame
		_touch(1, pad.get_global_rect().get_center(), false)
		var mv := -1
		var mv_c := -1
		for i: int in 40:
			if mv < 0 and dt.player_rig.global_position.distance_to(x0) > 0.05:
				mv = Engine.get_process_frames() - f0
			if mv_c < 0 and dt.player_rig.chest_point().distance_to(c0) > 0.05:
				mv_c = Engine.get_process_frames() - f0
			await get_tree().process_frame
		res["dodge_%d" % side] = {"root_frames": mv, "chest_frames": mv_c, "state": s.p_state}
		measure("dodge pad %s: body (chest) 5 cm off its place after %d frames, the root after %d" % ["left" if side < 0 else "right", mv_c, mv])
		ok(mv_c >= 0 and mv_c <= 4, "a dodge visibly moves the body within 4 frames (%d)" % mv_c)
		await _secs(0.6)
	out["pads"] = res

# ------------------------------------------------------------------ 5/6. windows and contact
## A plain, parryable blow from the foe's present phase (one attack, near, blockable).
func _plain_combo(kind: String) -> Dictionary:
	for c: Dictionary in dt.sim.phase().combos:
		var a: Dictionary = c.attacks[0]
		if c.attacks.size() == 1 and c.get("range", "near") != "far" and not a.unblockable and bool(a.parry) and (kind == "" or str(a.kind) == kind):
			return c
	return {}

func _windows() -> void:
	_log("section windows at frame %d" % Engine.get_process_frames())
	var size := get_viewport().get_visible_rect().size
	var mid := size * 0.5 + Vector2(0, 60)
	var s := dt.sim
	var res := {}
	var leads := [0.02, 0.06, 0.1, 0.14, 0.18, 0.22, 0.26, 0.3, 0.34, 0.4, 0.5]
	var combo := _plain_combo("slash")
	if combo.is_empty():
		combo = _plain_combo("")
	if combo.is_empty():
		measure("no plain parryable blow on this foe: windows skipped")
		return
	var a: Dictionary = combo.attacks[0]
	res["attack"] = "%s %s windup %.2f" % [combo.id, a.dir, float(a.windup)]
	for how: String in _arg("feel_how", "parry,block,dodge,none").split(","):
		if how == "dodge" and str(a.dodge) == "none":
			continue
		var rows: Array = []
		var gaps: Array = []
		for lead: float in (leads if how != "none" else [0.0, 0.0]):
			_hold(false)
			await _secs(0.7)
			_events.clear()
			s._start_combo(combo, false)
			var impact: float = s.time + float(s.b_windup_total)
			var tele_f := Engine.get_process_frames()
			await _until(func(): return not (s.time < impact - lead - 0.5 / FPS and s.b_state == DuelSim.B.WINDUP), 400)
			var down_t: float = impact - s.time
			match how:
				"parry":
					var chord := screen_vec(DuelSim.parry_dir_for(str(a.dir))) * 180.0
					stroke(0, mid - chord * 0.5, chord, 0.09)
				"block":
					_touch(1, dt.hud.pad_block.get_global_rect().get_center(), true)
				"dodge":
					var pad: Control = dt.hud.pad_l if str(a.dodge) == "L" else dt.hud.pad_r
					_touch(1, pad.get_global_rect().get_center(), true)
					await get_tree().process_frame
					_touch(1, pad.get_global_rect().get_center(), false)
			var f0 := Engine.get_process_frames()
			while _first_event([&"boss_strike"], f0 - 2).is_empty() and Engine.get_process_frames() - f0 < 120:
				await get_tree().process_frame
			var st := _first_event([&"boss_strike"], f0 - 2)
			await _frames(4)
			if how == "block":
				_touch(1, dt.hud.pad_block.get_global_rect().get_center(), false)
			var result := "?" if st.is_empty() else "%s%s" % [st[2].result, " perfect" if st[2].perfect else ""]
			var gap := 99.0
			if not st.is_empty():
				for k: int in 3:
					gap = minf(gap, float(_foe_gap.get(int(st[1]) + k, 99.0)))
				gaps.append(snappedf(gap, 0.01))
				if OS.get_cmdline_user_args().has("--feel_debug"):
					var line := []
					for k: int in range(-12, 16, 2):
						line.append(snappedf(float(_foe_gap.get(int(st[1]) + k, 99.0)), 0.01))
					_log("      foe blade gap from -12 to +14 frames: %s" % str(line))
			rows.append([snappedf(down_t, 0.01), result, snappedf(gap, 0.01)])
			await _secs(0.6)
		res[how] = rows
		measure("%s window on %s: [touch-down before impact s, outcome, foe blade to knight's body m] %s" % [how, res.attack, str(rows)])
	# derived: the leads that worked
	for how: String in ["parry", "block", "dodge"]:
		if not res.has(how):
			continue
		var good: Array = []
		var perfect: Array = []
		for r: Array in res[how]:
			if str(r[1]).begins_with("parried") or str(r[1]).begins_with("blocked") or str(r[1]).begins_with("dodged"):
				good.append(r[0])
			if str(r[1]).ends_with("perfect"):
				perfect.append(r[0])
		res[how + "_works"] = good
		res[how + "_perfect"] = perfect
		measure("%s: works with touch-down %s s before impact; perfect at %s" % [how, str(good), str(perfect)])
	ok(res.has("parry_works") and (res.parry_works as Array).size() >= 4, "the parry works over a window a thumb can hit (%s)" % str(res.get("parry_works", [])))
	# contact: a blow that lands is in the body, one that is dodged is not
	if res.has("none"):
		var hit_gap: float = (res.none as Array)[0][2]
		ok(hit_gap < 0.12, "a blow the rules land has the foe's blade at the knight's body (%.2f m)" % hit_gap)
	if res.has("dodge"):
		for r: Array in res.dodge:
			if str(r[1]).begins_with("dodged") and float(r[2]) < -0.02:
				ok(false, "a dodged blow passes clear of the body, a last-instant one may graze it (%.2f m at %.2f s)" % [r[2], r[0]])
	out["windows"] = res
