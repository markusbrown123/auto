class_name RouteLife
extends Node
## Who lives on the Courtyard's road (Stage 3B; data: CourtRoute.ENCOUNTERS). Every foe the road will meet is in the
## place from the moment the road is opened, doing what it was left doing: a sentry walking the line of the breach, a
## guard in the stair-foot post's door, the banneret at attention under his banner, the last defender behind the
## barricade in the gate passage (or the gate's guardian sitting dormant there), the Sentinel at his post in the inner
## ward. Each is shown with the section of the place it stands in (built out of sight, like its walls), so nothing
## appears in view. When it is met it enters as itself (`meet`), and the duel is fought where they meet. What falls
## there stays there for the rest of this run (`bodies`), until the road is opened again from a checkpoint.
##
## Cheap: a foe far from the knight, or in a section not yet built, is not processed (its pose is held); bodies are
## held poses with no processing and no physics.

const ACTIVE_M := 62.0            # metres from the knight inside which an inhabitant moves
const PATROL_SPEED := 1.05
const PAUSE := 2.6                # seconds a sentry stands at each end of its line
const FOE_STEPS_M := 11.0         # its footfalls are heard only this near (the game's sounds are not placed in space)

var ex: Explore
var foes := {}                    # stage -> CineActor
var props := {}                   # stage -> Node3D (the barricade)
var seats := {}                   # stage -> Node3D (what the dormant guardian sits on)
var state := {}                   # stage -> "post" | "meeting" | "met"
var _beat := {}                   # stage -> {"i": point index, "wait": seconds}
var _walks := {}                  # stage -> {"pts": Array, "speed": float, "done": Callable}
var laid: Array = []              # bodies lying in this place (nodes)
var notes: Array = []             # anything stood while it could be seen (tests)

## What lies on the road this run: {run, stage, foe, pos, yaw}. Static: it outlives the screen (a walk on after a
## duel keeps the screen; a rebuild of the road in the same run lays them down again).
static var bodies: Array = []

static func run_key() -> String:
	return "%s|%s" % [str(Game.run.get("region", "")), str(Game.run.get("seed", ""))]

## The bodies of this run that still lie: a Retry or Continue from a checkpoint stands everything from it again.
static func bodies_now() -> Array:
	var key := run_key()
	var st := int(Game.run.get("stage", 0))
	bodies = bodies.filter(func(b: Dictionary) -> bool: return str(b.run) == key)
	return bodies.filter(func(b: Dictionary) -> bool: return int(b.stage) < st or bool(b.get("kept", false)))

static func fallen(stage: int) -> bool:
	var key := run_key()
	for b: Dictionary in bodies:
		if str(b.run) == key and int(b.stage) == stage:
			return true
	return false

func _init(e: Explore) -> void:
	ex = e
	name = "RouteLife"

## The fight of a stop, as it is offered (its foe drawn from the stop's pool for this run).
static func fight_of(stage: int) -> Dictionary:
	for o: Dictionary in Explore._options_at(stage):
		if str(o.type) in ["fight", "boss"] and o.has("foe") and Db.foes.has(str(o.foe)):
			return o
	return {}

## Stands everyone from `from_stage` on where they are, and lays down whoever already fell this run.
func setup(from_stage: int) -> void:
	var lying := bodies_now()
	var key := run_key()
	bodies = bodies.filter(func(b: Dictionary) -> bool: return str(b.run) == key and lying.has(b))
	for b: Dictionary in lying:
		_lay_again(b)
	var k := ex.backdrop.rig.position if ex.backdrop and ex.backdrop.rig else CourtRoute.anchor(from_stage)
	for st: int in CourtRoute.ENCOUNTERS:
		if st >= from_stage and not fallen(st):
			var p: Array = CourtRoute.ENCOUNTERS[st].post
			var d := Vector2(k.x, k.z).distance_to(Vector2(float(p[0]), float(p[1])))
			if d > BUILD_M and not _no_lod:
				_later.append(st)          # (read and stood once the knight is nearer: out of sight, like the rest)
				continue
			# (those near enough to be seen from where the road opens are stood at once, behind its opening: from the
			# barbican the gate's guardian sits 51 m off, seen down both passages between the portcullis's bars)
			stand(st, d < 60.0)

## Who is stood only once the knight is this near (their models are not read and held in memory before then: from
## the hillside the Sentinel is 270 m off, and from the breach 144 m, behind three walls).
const BUILD_M := 105.0
var _later: Array = []

func stand(st: int, now: bool = false) -> void:
	if foes.has(st) or state.has(st):
		return
	var o := fight_of(st)
	if o.is_empty():
		return
	var id := str(o.foe)
	if str(Db.foes[id].rig.get("kind", "")) == "dragon":
		return
	var m := ex.get_parent()
	if m != null and m.has_method("story_kind") and str(m.story_kind(id)) != "":
		return                     # a foe of the family's story keeps its own staged meeting
	var e := CourtRoute.encounter(st, id)
	if e.is_empty():
		return
	state[st] = "post"
	var at := _ground(e.post)
	if e.has("barricade"):
		var bpos := _ground(e.barricade)
		props[st] = RouteKit.barricade(ex.backdrop.props, ex.route.arena, bpos, 5.4)
	var build := func():
		if not is_instance_valid(ex) or not ex.is_inside_tree() or ex.backdrop == null:
			return
		var f := CineActor.new()
		f.name = "Foe%d" % st
		ex.backdrop.props.add_child(f)
		f.build(CineActor.foe_look(id), true)
		f.set_meta("foe", id)
		f.position = at
		f.rotation.y = deg_to_rad(float(e.yaw))
		f.time_scale = 0.8
		f.ground = CourtRoute.ground_y
		f.footsteps = false
		if str(e.how) == "wake" or bool(e.get("seated", false)):
			# sat on its seat (CineSeat: the library's sit clip only bends the trunk, and the figure stood up beside
			# its own bench in the captures)
			_seat(st, f, at)
			var sit := CineSeat.make(f, 0.46 * f.scale.y)
			sit.back = 0.2
			sit.spread = 0.2
			sit.slump = 0.25
			f.set_meta("sit", sit)
			f.time_scale = 0.35
		elif bool(e.get("vigil", false)):
			_vigil(st, f)
		f.visible = _built(at)
		if f.visible and not now and ex._seen(at):
			notes.append("stop %d: %s stood in view" % [st + 1, id])
			f.visible = false
		_shown[st] = f.visible
		foes[st] = f
		_beat[st] = {"i": 1, "wait": 0.0}
	if now:
		build.call()
	else:
		ex._read_ahead(CineActor.foe_files(id), build)

## What a figure on the road costs to draw (Stage 3B's foes are ~32k-triangle models): one that is not in the
## picture is not drawn at all (a margin round the frame, so nothing is drawn late at its edge); one far from the lens
## casts no shadow (the sun's shadows end at 30 m and are a few pixels wide well before that); the meshes' own LODs
## do the rest. `shown` is whether it may be seen at all (built, and stood out of sight). Never while it is met.
const SHADOW_M := 20.0
const CULL_PAD := 2.5
var _shown := {}                  # stage -> whether the foe stood there may be seen (it is drawn only in the frame)
static var _no_lod := OS.get_cmdline_user_args().has("--nolod")      # dev: measure the road without this
func _lod(f: FighterRig, shown: bool, cam: Camera3D) -> void:
	var draw := shown
	if _no_lod:
		if f.visible != draw:
			f.visible = draw
		return
	var d := 0.0
	if draw and cam != null:
		var c := f.global_position + Vector3(0, 1.0 * f.scale.y, 0)
		d = cam.global_position.distance_to(c)
		if d > 4.0:
			var r := 1.4 * f.scale.y + CULL_PAD
			for pl: Plane in cam.get_frustum():
				if pl.distance_to(c) > r:
					draw = false
					break
	if f.visible != draw:
		f.visible = draw
	if not draw:
		return
	var cast := d < SHADOW_M * maxf(f.scale.y, 1.0)
	if f.get_meta("cast", true) != cast or not f.has_meta("geo"):
		var geo: Array = f.get_meta("geo", [])
		if geo.is_empty():
			for g: GeometryInstance3D in f.find_children("*", "GeometryInstance3D", true, false):
				if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					geo.append(g)
			f.set_meta("geo", geo)
		for g in geo:
			if is_instance_valid(g):
				(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.set_meta("cast", cast)

func _ground(p: Array) -> Vector3:
	var x := float(p[0])
	var z := float(p[1])
	return Vector3(x, CourtRoute.ground_y(x, z), z)

func _built(p: Vector3) -> bool:
	return ex.route != null and ex.route._done.has(CourtRoute.section_of(p.z))

## What the dormant guardian sits on: a fallen block of the gate's facing, in the passage.
func _seat(st: int, f: FighterRig, at: Vector3) -> void:
	var n := Node3D.new()
	n.name = "Seat%d" % st
	ex.backdrop.props.add_child(n)
	var back := Basis(Vector3.UP, f.rotation.y) * Vector3(0, 0, -1)
	n.position = at - back * 0.25
	n.rotation.y = f.rotation.y + 0.12
	var k := Future.Kit.new(ex.route.arena, n)
	var h := 0.46 * f.scale.y
	if f.scale.y < 1.3:
		# a man's: the post's bench, a plank on two trestles, pulled into the doorway
		var wood := k.tool("wood")
		Future._box(wood, Vector3(1.1, 0.07, 0.36), Vector3(0, h - 0.035, 0))
		for sx: float in [-0.42, 0.42]:
			Future._box(wood, Vector3(0.07, h - 0.07, 0.3), Vector3(sx, (h - 0.07) * 0.5, 0), Basis(Vector3.FORWARD, sx * 0.08))
	else:
		Future._box(k.pale(false), Vector3(1.5, h, 1.1), Vector3(0, h * 0.5, 0), Basis(Vector3.FORWARD, 0.04))
		Future._box(k.alloy(false), Vector3(1.56, 0.12, 0.2), Vector3(0, h - 0.04, 0.45))
	RouteKit._commit(k)
	seats[st] = n

## The Sentinel keeps his vigil before the keep: down on his knees, head bowed, his sword planted point-down in front
## of him with his hands off it, the light in his helm all but out. He is plainly not dead (his helm's light breathes);
## he is waiting. (`meet` brings him up.)
var _vigils := {}                 # stage -> {seat: CineSeat, blade: Node3D, eye: float}
func _vigil(st: int, f: CineActor) -> void:
	var seat := CineSeat.make(f)
	seat.kneel = true
	seat.slump = 0.55
	f.time_scale = 0.3
	var blade: Node3D = null
	if f.weapon_r != null:
		blade = f.weapon_r.duplicate()
		blade.name = "Planted"
		(f.body if f.body != null else f).add_child(blade)      # (the space the hands' weapons are held in)
		f.set_armed(false)
		blade.visible = true
		# point-down in the paving a forearm's length in front of him, the grip at his chest's height as he kneels
		var sc := f.weapon_r.transform.basis.get_scale()
		var reach := f.weapon_len * sc.y
		blade.transform = Transform3D((Basis(Vector3.RIGHT, PI) * Basis(Vector3.FORWARD, 0.05)).scaled(sc), Vector3(0.12, reach * 0.92, -0.62))
	var eye := 0.6
	if f.eye_light != null:
		eye = f.eye_light.light_energy
		f.eye_light.light_energy = eye * 0.2
		var tw := f.eye_light.create_tween().set_loops()
		tw.tween_property(f.eye_light, "light_energy", eye * 0.32, 2.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(f.eye_light, "light_energy", eye * 0.12, 2.2).set_trans(Tween.TRANS_SINE)
		f.set_meta("eye_tw", tw)
	_vigils[st] = {"seat": seat, "blade": blade, "eye": eye}

## Called every frame with where the knight is.
func tick(dt: float, knight: Vector3) -> void:
	var cam := get_viewport().get_camera_3d()
	for st0: int in _later.duplicate():
		var p0: Array = CourtRoute.ENCOUNTERS[st0].post
		if Vector2(knight.x, knight.z).distance_to(Vector2(float(p0[0]), float(p0[1]))) < BUILD_M - 5.0:
			_later.erase(st0)
			stand(st0, false)
	for b in laid:
		if b is FighterRig and is_instance_valid(b):
			_lod(b, true, cam)
	for st: int in foes.keys():
		var fv = foes[st]
		if not is_instance_valid(fv):
			foes.erase(st)
			continue
		var f: CineActor = fv
		var built := _built(f.global_position)
		if not bool(_shown.get(st, f.visible)) and built and (state.get(st, "") != "post" or not ex._seen(f.global_position)):
			_shown[st] = true
		elif not built:
			_shown[st] = false
		if state.get(st, "") == "post":
			_lod(f, bool(_shown.get(st, f.visible)), cam)
		elif state.get(st, "") == "meeting" and built:
			_shown[st] = true
			f.visible = true
		var near := f.global_position.distance_to(knight) < ACTIVE_M and bool(_shown.get(st, f.visible))
		# (a few frames of its own first, wherever it is: a figure held sitting or kneeling is posed by its frames, and
		# held from the first one it would stand bolt upright until the knight came near)
		var settle: int = f.get_meta("settle", 12)
		if settle > 0:
			f.set_meta("settle", settle - 1)
		f.process_mode = Node.PROCESS_MODE_INHERIT if near or settle > 0 or state.get(st, "") != "post" else Node.PROCESS_MODE_DISABLED
		f.footsteps = f.global_position.distance_to(knight) < FOE_STEPS_M
		if _walks.has(st):
			_walk_tick(st, f, dt)
		elif near and state.get(st, "") == "post":
			_post_tick(st, f, dt)
	for st2: int in props:
		var p: Node3D = props[st2]
		if is_instance_valid(p):
			p.visible = _built(p.global_position)
	for st3: int in seats:
		var s: Node3D = seats[st3]
		if is_instance_valid(s):
			s.visible = _built(s.global_position)

## What each does while nobody has come: the sentry walks its line and stops at each end to look out.
func _post_tick(st: int, f: CineActor, dt: float) -> void:
	var e := CourtRoute.encounter(st, str(f.get_meta("foe")))
	if str(e.how) != "patrol":
		return
	var b: Dictionary = _beat[st]
	if float(b.wait) > 0.0:
		b.wait = float(b.wait) - dt
		f.walking = false
		return
	var pts: Array = e.beat
	var to := _ground(pts[int(b.i)])
	var d := to - f.position
	d.y = 0.0
	if d.length() < 0.05:
		b.i = (int(b.i) + 1) % pts.size()
		b.wait = PAUSE
		f.walking = false
		# at the end of its line it turns to look out over the breach, the way it was set to watch
		create_tween().tween_property(f, "rotation:y", f.rotation.y + wrapf(PI - f.rotation.y, -PI, PI), 1.2).set_trans(Tween.TRANS_SINE)
		return
	f.walking = true
	var step := minf(PATROL_SPEED * dt, d.length())
	f.position += d.normalized() * step
	f.position.y = CourtRoute.ground_y(f.position.x, f.position.z)
	f.rotation.y = lerp_angle(f.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * 4.0))

func _walk_tick(st: int, f: CineActor, dt: float) -> void:
	var w: Dictionary = _walks[st]
	var pts: Array = w.pts
	if pts.is_empty():
		_walks.erase(st)
		f.walking = false
		if (w.done as Callable).is_valid():
			(w.done as Callable).call()
		return
	var to: Vector3 = pts[0]
	var d := to - f.position
	d.y = 0.0
	var step := float(w.speed) * dt
	if d.length() <= step:
		f.position = Vector3(to.x, CourtRoute.ground_y(to.x, to.z), to.z)
		pts.pop_front()
		return
	f.walking = true
	f.position += d.normalized() * step
	f.position.y = CourtRoute.ground_y(f.position.x, f.position.z)
	f.rotation.y = lerp_angle(f.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * 5.0))

signal _arrived(st: int)

func _walk_to(st: int, pts: Array, speed: float) -> void:
	var f: CineActor = foes[st]
	f.process_mode = Node.PROCESS_MODE_INHERIT
	_walks[st] = {"pts": pts, "speed": speed, "done": func(): _arrived.emit(st)}
	while _walks.has(st) and is_instance_valid(f):
		await get_tree().process_frame

func _face(f: Node3D, p: Vector3, secs: float) -> void:
	var d := p - f.global_position
	var to := atan2(-d.x, -d.z)
	var tw := create_tween()
	tw.tween_property(f, "rotation:y", f.rotation.y + wrapf(to - f.rotation.y, -PI, PI), secs).set_trans(Tween.TRANS_SINE)
	await tw.finished

## Up off what it sat on: the head comes up, then it stands, and into its own stance.
func _rise(f: CineActor) -> void:
	f.time_scale = 1.0
	var sit = f.get_meta("sit", null)
	if sit is CineSeat and is_instance_valid(sit):
		var cs: CineSeat = sit
		await cs.create_tween().tween_property(cs, "slump", 0.0, 0.5).set_trans(Tween.TRANS_SINE).finished
		await cs.create_tween().tween_property(cs, "amount", 0.0, 1.1 * maxf(f.scale.y, 1.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).finished
		cs.queue_free()
		f.remove_meta("sit")
	await get_tree().create_timer(0.4).timeout

## The foe of stop `st` comes to fight as itself, from where it is to `at` (the duel's opening place), facing `knight`
## (a Node3D: the knight, still walking up). Returns when it is there, in guard.
func meet(st: int, at: Vector3, knight: Node3D) -> void:
	var f: CineActor = foes.get(st)
	if f == null or not is_instance_valid(f):
		return
	state[st] = "meeting"
	f.visible = true
	f.process_mode = Node.PROCESS_MODE_INHERIT
	f.time_scale = 1.0
	var e := CourtRoute.encounter(st, str(f.get_meta("foe")))
	var outs: Array = []
	for p: Array in e.get("out", []):
		outs.append(_ground(p))
	outs.append(at)
	match str(e.how):
		"patrol":
			# it has seen them: it stops, turns, and comes off its line toward them
			_beat[st].wait = 99.0
			f.walking = false
			Sfx.play("armor", -9.0, 0.85)
			await _face(f, knight.global_position, 0.7)
			await get_tree().create_timer(0.35).timeout
		"door":
			# the guard sat in the post's door gets up off the bench, and comes out of the door into the yard
			if bool(e.get("seated", false)):
				await _rise(f)
			await _face(f, outs[0], 0.4)
			Sfx.play("armor", -9.0, 0.9)
		"banner":
			# it salutes first: the sword hand to the brow, held, and down; then it steps off from under the banner
			await _face(f, knight.global_position, 0.5)
			var r := RouteKit.Reach.new(f)
			f.add_child(r)
			r.curl = 0.2
			r.dir = Vector3.UP
			r.at = func() -> Vector3: return f.global_transform * Vector3(0.12, 1.66 * f.scale.y, -0.16)
			var tw := create_tween()
			tw.tween_property(r, "w", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
			tw.tween_interval(1.1)
			tw.tween_property(r, "w", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
			Sfx.play("armor", -10.0, 1.0)
			await tw.finished
			r.queue_free()
		"barricade":
			# up to the barricade from behind it, and through it
			var bar: Node3D = props.get(st)
			if bar != null and is_instance_valid(bar):
				var before := bar.global_position + Vector3(0.3, 0, -0.9)
				before.y = CourtRoute.ground_y(before.x, before.z)
				await _walk_to(st, [before], 1.3)
				await _face(f, bar.global_position + Vector3(0, 0, 3.0), 0.3)
				f.swing(Vector2(1.0, -0.3), 0.32)
				Sfx.play("swing_heavy", -4.0, 0.8)
				await get_tree().create_timer(0.3).timeout
				RouteKit.smash(bar)
				ex.shake_cam(0.35)
				await get_tree().create_timer(0.55).timeout
				f.recover()
		"wake":
			# the guardian left sitting in the passage stirs, gets up, and comes out of the gate
			Sfx.play("roar", -12.0, 0.55)
			await _rise(f)
			f.roar()
			Sfx.play("thump", -6.0, 0.6)
			ex.shake_cam(0.25)
			await get_tree().create_timer(1.2).timeout
		"post" when not _vigils.has(st):
			await _face(f, knight.global_position, 0.8)
		"post":
			# the light in his helm comes up first; then the head; then he takes the sword out of the stone, gets up off
			# his knees under its weight, and stands to his full height before he comes down from his post
			var v: Dictionary = _vigils.get(st, {})
			var seat: CineSeat = v.get("seat")
			f.time_scale = 0.8
			if f.has_meta("eye_tw"):
				(f.get_meta("eye_tw") as Tween).kill()
			if f.eye_light != null:
				var te := f.eye_light.create_tween()
				te.tween_property(f.eye_light, "light_energy", float(v.get("eye", 0.6)) * 2.4, 0.5).set_trans(Tween.TRANS_EXPO)
				te.tween_property(f.eye_light, "light_energy", float(v.get("eye", 0.6)), 1.6)
			Sfx.play("bell", -14.0, 0.5)
			await get_tree().create_timer(0.7).timeout
			if seat != null and is_instance_valid(seat):
				await seat.create_tween().tween_property(seat, "slump", 0.0, 1.1).set_trans(Tween.TRANS_SINE).finished
			await get_tree().create_timer(0.4).timeout
			var blade: Node3D = v.get("blade")
			if blade != null and is_instance_valid(blade):
				Sfx.play("armor", -6.0, 0.7)
				blade.queue_free()
				f.set_armed(true)
			if seat != null and is_instance_valid(seat):
				Sfx.play("armor", -8.0, 0.6)
				await seat.create_tween().tween_property(seat, "amount", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).finished
				seat.queue_free()
			_vigils.erase(st)
			f.time_scale = 1.0
			await get_tree().create_timer(0.35).timeout
			f.roar()
			Sfx.play("roar", -8.0, 0.7)
			ex.shake_cam(0.3)
			await get_tree().create_timer(1.4).timeout
	f.rest_carry = false
	var speed := 1.25 if f.scale.y < 1.2 else 1.05
	# it announces itself before steel is crossed (PT03: every foe, a voice and a beat of the body): it stops a pace
	# short, the blade comes up and it gives voice, and it takes the last step into the fight. (The guardian that wakes
	# and the one at his post have roared already, getting up.)
	var cry: bool = not str(e.how) in ["wake", "post"] or outs.size() > 1
	var from: Vector3 = outs[-2] if outs.size() > 1 else f.global_position
	var last := Vector3(at.x - from.x, 0, at.z - from.z)
	if cry and last.length() > 1.2:
		outs[-1] = at - last.normalized() * 0.55
	else:
		cry = cry and outs.size() == 1 and false
	await _walk_to(st, outs, speed)
	if not is_instance_valid(f):
		return
	await _face(f, knight.global_position, 0.35)
	if cry:
		var big: bool = f.scale.y >= 1.2
		f.roar()
		# (existing takes until the pack's roar / effort cuts are in: docs/sfx_picks_3.tsv)
		Sfx.play("roar" if big else "guardian_effort_%d" % (1 + st % 2), -7.0 if big else -5.0, 0.7 if big else 1.12)
		Sfx.play("armor", -9.0, 0.9)
		if big:
			ex.shake_cam(0.2)
		await get_tree().create_timer(0.55).timeout
		if not is_instance_valid(f):
			return
		var step := create_tween()
		step.tween_property(f, "global_position", Vector3(at.x, f.global_position.y, at.z), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		Sfx.play("step_stone", -4.0, 0.85)
		await step.finished
		await get_tree().create_timer(0.45).timeout
		if not is_instance_valid(f):
			return
	f.guard()
	state[st] = "met"

## The foe stood at a stop, if it is standing.
func foe_at(st: int) -> CineActor:
	var f = foes.get(st)
	return f if is_instance_valid(f) else null

## The rig that fought at stop `st` lies where it fell: it is moved into the place as it is, held after it has
## settled, and recorded for this run. The one that stood there before the duel is let go.
func lay_down(st: int, rig: Node3D, foe_id: String) -> void:
	var stood = foes.get(st)
	if stood != null and is_instance_valid(stood) and stood != rig:
		stood.queue_free()
	foes.erase(st)
	state.erase(st)
	if rig == null or not is_instance_valid(rig):
		return
	rig.reparent(ex.backdrop.props, true)
	rig.set_meta("body", st)
	laid.append(rig)
	var r := rig as FighterRig
	if r != null:
		r.footsteps = false
	bodies.append({"run": run_key(), "stage": st, "foe": foe_id, "pos": rig.global_position, "yaw": rig.global_rotation.y,
		"xf": rig.global_transform})
	# (it has fallen: once it has come to rest it is a held pose, no longer worked on)
	get_tree().create_timer(2.5).timeout.connect(func():
		if is_instance_valid(rig):
			rig.process_mode = Node.PROCESS_MODE_DISABLED
			_ember(rig))

## What Lyra points at after the first fight ("There's still light"): under the plate of the fallen, the light that
## worked it has not quite gone out. It breathes, slowly. Only the latest body has a lamp (one small light, no shadow);
## the others keep the glow alone, so a road of bodies costs one light.
var _ember_lamp: OmniLight3D
## Where a fallen body's chest is now: the skinned skeleton's upper spine (the procedural rig's chest node does not
## follow the skin into the fallen pose).
func chest_of(r: FighterRig) -> Vector3:
	var sk = r.skin
	if sk != null and sk.skel != null and sk.bone.has("Spine2"):
		return sk.skel.global_transform * sk.skel.get_bone_global_pose(int(sk.bone["Spine2"])).origin
	return r.chest_point()

func _ember(rig: Node3D) -> void:
	var r := rig as FighterRig
	if r == null or not is_instance_valid(r) or r.chest == null or r.get_node_or_null("Ember") != null:
		return
	var c: Color = r.mat_glow.albedo_color if r.mat_glow != null else Color(1.0, 0.5, 0.25)
	var g := MeshInstance3D.new()
	g.name = "Ember"
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.08
	sm.radial_segments = 8
	sm.rings = 4
	g.mesh = sm
	var m := Look.glow(c, 2.2)
	g.material_override = m
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.process_mode = Node.PROCESS_MODE_PAUSABLE      # the body itself is held still; its light is not
	r.add_child(g)
	g.global_position = chest_of(r)      # inside the plate: what shows is its light, under and between the pieces
	if _ember_lamp != null and is_instance_valid(_ember_lamp):
		_ember_lamp.visible = false      # (kept, hidden: its breathing tween still holds it)
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 2.0
	l.omni_range = 1.5
	l.shadow_enabled = false
	l.position = Vector3(0, -0.12, 0)      # low: it lights the stone under the body
	g.add_child(l)
	_ember_lamp = l
	var tw := g.create_tween().set_loops()
	tw.tween_property(m, "emission_energy_multiplier", 0.7, 2.4).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(l, "light_energy", 0.7, 2.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(m, "emission_energy_multiplier", 2.2, 1.8).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(l, "light_energy", 2.0, 1.8).set_trans(Tween.TRANS_SINE)

## A body of this run laid again in a road opened anew (it fell before the checkpoint the road is opened at).
func _lay_again(b: Dictionary) -> void:
	var id := str(b.foe)
	if not Db.foes.has(id):
		return
	# (laid at once, behind the road's opening, so that it is lying there from the first frame)
	if ex.backdrop != null:
		var f := CineActor.new()
		f.name = "Body%d" % int(b.stage)
		ex.backdrop.props.add_child(f)
		f.build(CineActor.foe_look(id), true)
		f.global_transform = b.xf
		f.footsteps = false
		f.set_meta("body", int(b.stage))
		f.die(1.0)
		# the fall is played through at speed, out of sight behind the road's opening, then held
		f.time_scale = 12.0
		laid.append(f)
		ex.get_tree().create_timer(0.5).timeout.connect(func():
			if is_instance_valid(f):
				f.process_mode = Node.PROCESS_MODE_DISABLED
				_ember(f))
	var e := CourtRoute.encounter(int(b.stage), id)
	if e.has("barricade") and not props.has(int(b.stage)):
		var bar := RouteKit.barricade(ex.backdrop.props, ex.route.arena, _ground(e.barricade), 5.4)
		RouteKit.broken(bar)
		props[int(b.stage)] = bar

## Whether a foe still stands on the way on from stop `st` (its way runs past it).
func blocks(st: int) -> bool:
	var f := foe_at(st)
	return f != null and bool(CourtRoute.encounter(st, str(f.get_meta("foe"))).get("blocks", false))
