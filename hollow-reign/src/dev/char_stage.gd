extends Node3D
## Dev stage for Character Builder characters (docs/CHARACTER_BUILDER.md). Not reachable from the game.
##
##   godot --path . res://src/dev/char_stage.tscn -- --char=orren_40 [--mode=studio] [--shots=dir --at=1,2 --views=face,bust]
##
##   --mode=studio      (default) on a grey sweep under a three-point light.  --pose=idle|apose|guard
##          lamphouse   Orren's workshop with the Character Builder Orren in place of merchant_v1; --scene=<story scene>
##          hall        the throne hall (the Monarch's conversation framing);  --say=<line id>
##          combat      the character on the knights' rig: idle, walk, cuts, parry, dodge (the real FighterRig calls)
##          ages        --chars=a,b,c side by side (heads)
##          compare     --char=<id> beside --old=<res:// model>
##   --views=face,bust,full,side,back,q3   one per shot, in order (the last repeats);  --spin  turntable
##   --expr=<FaceDriver expression>   --say=<line id> (plays the take and its lip sync)   --lod=1   --light=studio|warm|hall
##   --shots=<dir> --at=<t1,t2,..>    screenshots;   clips: Godot's own --write-movie <file.avi> --fixed-fps 30 --quit-after N
const VIEWS := {
	# [look-at height as a fraction of the figure, distance in metres, yaw degrees, camera height offset, fov]
	"face": [0.925, 0.62, 12.0, 0.0, 24.0], "face_front": [0.925, 0.62, 0.0, 0.0, 24.0], "face_side": [0.925, 0.66, 82.0, 0.0, 24.0],
	"face_q3": [0.925, 0.62, 38.0, 0.01, 24.0], "bust": [0.86, 1.25, 18.0, 0.02, 26.0], "bust_l": [0.86, 1.25, -24.0, 0.02, 26.0],
	"full": [0.5, 4.3, 14.0, 0.05, 28.0], "side": [0.5, 4.3, 90.0, 0.05, 28.0], "back": [0.5, 4.3, 180.0, 0.05, 28.0], "q3": [0.5, 4.3, 45.0, 0.05, 28.0],
	"q3b": [0.5, 4.3, 135.0, 0.05, 28.0], "hands": [0.47, 0.9, 30.0, 0.0, 30.0], "eyes": [0.94, 0.36, 8.0, 0.0, 20.0],
}
var _args := {}
var _cam: Camera3D
var _t := 0.0
var _shots: Array = []
var _shot_dir := ""
var _views: Array = []
var _shot_n := 0
var _actors: Array = []            # [{node, cm, height, at}]
var _mode := "studio"
var _plan: Array = []              # [time, Callable]
var _spin := false
var _focus := 0

func _ready() -> void:
	process_priority = 100       # after the rigs, so what the stage hides (an empty scabbard on a smith) stays hidden
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Game.save_dir_override = "user://char_stage_tmp"
	Game.profile = Game.default_profile()
	_mode = str(_args.get("mode", "studio"))
	_shot_dir = str(_args.get("shots", ""))
	if _shot_dir != "":
		DirAccess.make_dir_recursive_absolute(_shot_dir)
		for s in str(_args.get("at", "1.0")).split(","):
			_shots.append(float(s))
	_views = Array(str(_args.get("views", "bust")).split(","))
	_spin = _args.has("spin")
	_cam = Camera3D.new()
	_cam.near = 0.05
	add_child(_cam)
	_cam.current = true
	match _mode:
		"lamphouse":
			_lamphouse()
		"hall":
			_hall()
		"combat":
			_combat()
		"ages":
			_light(str(_args.get("light", "studio")))
			var ids := str(_args.get("chars", "orren_18,orren_40,orren_64")).split(",")
			for i in ids.size():
				_add(ids[i], Vector3((i - (ids.size() - 1) * 0.5) * 0.42, 0, 0), "idle")
			_focus = ids.size() / 2
		"compare":
			_light(str(_args.get("light", "studio")))
			_add(str(_args.get("char", "orren_40")), Vector3(-0.55, 0, 0), str(_args.get("pose", "idle")))
			_add_old(str(_args.get("old", "res://assets/models/merchant_v1.glb")), Vector3(0.55, 0, 0))
		_:
			_light(str(_args.get("light", "studio")))
			_add(str(_args.get("char", "orren_40")), Vector3.ZERO, str(_args.get("pose", "idle")))
	if _args.has("exprs"):
		# one expression per shot, in order (--exprs=warm,stern,.. with --at=..): each is set a moment before its shot
		var ex: PackedStringArray = str(_args.exprs).split(",")
		for i in mini(ex.size(), _shots.size()):
			var en: String = ex[i]
			_at(float(_shots[i]) - 0.35, func() -> void:
				for a2: Dictionary in _actors:
					var c2: CharModel = a2.cm
					if c2 and c2.face:
						c2.face.express(en, 0.08))
	for a: Dictionary in _actors:
		var cm: CharModel = a.cm
		if cm and cm.face:
			if _args.has("expr"):
				cm.face.express(str(_args.expr), 0.01)
			if _args.has("noblink"):
				cm.face.blink_on = false
			cm.face.look_at_point(_cam.global_position)
	if _args.has("say") and _mode != "lamphouse":
		_at(float(_args.get("say_at", "0.5")), _say.bind(str(_args.say)))
	_frame(0.0)
	if _args.has("cost"):
		for a: Dictionary in _actors:
			if a.cm:
				print("cost %s %s" % [a.cm.id, JSON.stringify(a.cm.cost())])

func _at(t: float, c: Callable) -> void:
	_plan.append([t, c])
	_plan.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])

func _say(line: String) -> void:
	var p := Story.audio_path(line)
	var s: AudioStream = load(p) if p != "" and ResourceLoader.exists(p) else null
	if s:
		var pl := AudioStreamPlayer.new()
		add_child(pl)
		pl.stream = s
		pl.play()
	var a: Dictionary = _actors[_focus]
	if a.cm and a.cm.face:
		if not a.cm.face.speak(line):
			push_warning("no lip sync cues for " + line)

# ------------------------------------------------------------------------------------------------ light and rooms
func _env(ambient: Color, energy: float, bg: Color) -> WorldEnvironment:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = bg
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = ambient
	e.ambient_light_energy = energy
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 4.0
	we.environment = e
	add_child(we)
	return we

func _sun(rot: Vector3, c: Color, energy: float, shadow := true) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = rot
	l.light_color = c
	l.light_energy = energy
	l.shadow_enabled = shadow
	l.directional_shadow_max_distance = 12.0
	l.shadow_bias = 0.02
	l.shadow_normal_bias = 1.0
	l.shadow_blur = 1.5
	add_child(l)
	return l

func _light(kind: String) -> void:
	match kind:
		"warm":
			_env(Color(0.30, 0.24, 0.20), 0.55, Color(0.035, 0.03, 0.028))
			_sun(Vector3(-28, 38, 0), Color(1.0, 0.82, 0.62), 2.0)
			_sun(Vector3(-10, -120, 0), Color(0.45, 0.55, 0.8), 0.5, false)
			_sun(Vector3(-20, 165, 0), Color(1.0, 0.7, 0.45), 0.9, false)
		_:
			_env(Color(0.52, 0.54, 0.58), 0.5, Color(0.29, 0.30, 0.31))
			_sun(Vector3(-32, 36, 0), Color(1.0, 0.96, 0.9), 1.9)
			_sun(Vector3(-8, -70, 0), Color(0.75, 0.82, 1.0), 0.45, false)
			_sun(Vector3(-25, 160, 0), Color(1.0, 0.95, 0.9), 0.9, false)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	fl.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.30, 0.31, 0.32) if kind != "warm" else Color(0.06, 0.055, 0.05)
	m.roughness = 0.95
	fl.material_override = m
	add_child(fl)

func _lamphouse() -> void:
	_env(Color(0.26, 0.2, 0.16), 0.5, Color(0.012, 0.01, 0.01))
	Orren.model_override = CharModel.path(str(_args.get("char", "orren_40")))
	var w := Workshop.new()
	add_child(w)
	var o: Orren = w.orren
	_actors.append({"node": o, "cm": o.char_model, "height": Orren.HEIGHT, "at": Workshop.ORREN_AT, "yaw": PI})
	if _args.has("key"):
		# a soft key from the camera side, as a conversation shot would be lit
		var k := OmniLight3D.new()
		k.position = Workshop.ORREN_AT + Vector3(0.9, 1.9, 1.6)
		k.light_color = Color(1.0, 0.82, 0.62)
		k.light_energy = float(_args.key)
		k.omni_range = 5.0
		k.shadow_enabled = true
		add_child(k)
	var scene := str(_args.get("scene", "orren_meet"))
	_at(float(_args.get("say_at", "1.0")), func() -> void:
		if _args.has("say"):
			# one line by id: through the Story signal the workshop's Orren listens to, with the take itself
			var line := str(_args.say)
			Story.speaker = "orren"
			Story.busy = true
			Story.line_started.emit("orren", line)
			var p := Story.audio_path(line)
			if p != "" and ResourceLoader.exists(p):
				var pl := AudioStreamPlayer.new()
				add_child(pl)
				pl.stream = load(p)
				pl.play()
				pl.finished.connect(func() -> void: Story.busy = false)
		else:
			Story.play(scene, true))

func _hall() -> void:
	var ar := Arena.new()
	add_child(ar)
	ar.build("throne")
	_add(str(_args.get("char", "monarch")), Vector3(0, 0, 0), str(_args.get("pose", "idle")))
	var k := OmniLight3D.new()
	k.position = Vector3(0.9, 2.3, 1.7)
	k.light_color = Color(1.0, 0.86, 0.7)
	k.light_energy = float(_args.get("key", "1.3"))
	k.omni_range = 6.0
	k.shadow_enabled = true
	add_child(k)
	var r := OmniLight3D.new()
	r.position = Vector3(-1.2, 2.2, -1.4)
	r.light_color = Color(0.55, 0.65, 1.0)
	r.light_energy = 1.4
	r.omni_range = 5.0
	add_child(r)

func _combat() -> void:
	_light(str(_args.get("light", "studio")))
	var a := _add(str(_args.get("char", "elin")), Vector3.ZERO, "guard")
	var rig: CineActor = a.node
	# idle (guard) .. walk forward and back .. four cuts .. parries .. a dodge and a roll .. hurt .. guard
	_at(2.0, func() -> void: a["walk"] = Vector3(0, 0, 1.1))
	_at(4.2, func() -> void: a["walk"] = Vector3(0, 0, -1.1))
	_at(6.4, func() -> void: a["walk"] = Vector3.ZERO)
	var t := 7.0
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(-1, -1)]:
		_at(t, func() -> void: rig.swing(d, 0.42))
		_at(t + 0.75, func() -> void: rig.recover())
		t += 1.25
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, -1), Vector2(0, -1)]:
		_at(t, func() -> void: rig.parry(d))
		_at(t + 0.7, func() -> void: rig.recover())
		t += 1.1
	_at(t, func() -> void: rig.dodge(1.0))
	_at(t + 1.0, func() -> void: rig.roll(-1.0))
	_at(t + 2.3, func() -> void: rig.hurt(Vector2(1, 0)))
	_at(t + 3.2, func() -> void: rig.guard())

# ------------------------------------------------------------------------------------------------------ actors
func _add(cid: String, at: Vector3, pose: String) -> Dictionary:
	var info := CharModel.manifest(cid)
	var h := float(info.get("height", 1.8))
	var path := CharModel.path(cid, int(_args.get("lod", "0")))
	var rec := {"cm": null, "height": h, "at": at, "yaw": 0.0, "walk": Vector3.ZERO}
	if pose == "apose":
		var holder := Node3D.new()
		add_child(holder)
		holder.position = at
		var sd := SkinDriver.attach(holder, path)
		holder.scale = Vector3.ONE * (h / SkinDriver.HEIGHT)
		rec["node"] = holder
		rec["cm"] = CharModel.dress(sd.root, cid)
	else:
		var look := {"scale": h / SkinDriver.HEIGHT, "bulk": 1.0, "cape": false, "eye": "#000000", "metal": "#4a4038", "cloth": "#3d0f0f", "helm": "great",
			"weapon": "sword", "skin": path}
		if pose == "guard":
			look.merge(Duel.weapon_model(str(Game.profile.equipped.weapon)))
		var rig := CineActor.new()
		add_child(rig)
		rig.build(look, false)
		rig.position = at
		rig.rotation.y = PI          # the rigs face -Z; the stage's cameras look from +Z
		if pose != "guard":
			rig.set_armed(false)
			if rig.get("_scabbard"):
				(rig.get("_scabbard") as Node3D).visible = false
			rig.hold(pose if SkinDriver.has_clip(pose) else "idle", 0.0)
		rec["node"] = rig
		rec["armed"] = pose == "guard"
		rec["cm"] = rig.char_model
		rec["yaw"] = PI
	_actors.append(rec)
	return rec

func _add_old(path: String, at: Vector3) -> void:
	var look := {"scale": 1.8 / SkinDriver.HEIGHT, "bulk": 1.0, "cape": false, "eye": "#000000", "metal": "#4a4038", "cloth": "#3d0f0f", "helm": "great", "weapon": "sword", "skin": path}
	var rig := CineActor.new()
	add_child(rig)
	rig.build(look, false)
	rig.position = at
	rig.rotation.y = PI
	rig.set_armed(false)
	rig.hold("idle", 0.0)
	_actors.append({"node": rig, "cm": null, "height": 1.8, "at": at, "yaw": PI, "walk": Vector3.ZERO})

# ------------------------------------------------------------------------------------------------------ camera
func _frame(spin: float) -> void:
	if _actors.is_empty():
		return
	var a: Dictionary = _actors[_focus]
	var vname: String = _views[mini(_shot_n, _views.size() - 1)]
	var v: Array = VIEWS.get(vname, VIEWS.bust)
	var node: Node3D = a.node
	var h: float = a.height
	var base: Vector3 = node.global_position
	if _mode in ["ages", "compare"]:
		base = Vector3.ZERO
	var target := base + Vector3(0, h * float(v[0]), 0)
	var cmv: CharModel = a.get("cm")
	if not (_mode in ["ages", "compare"]) and cmv and cmv.skel and (vname.begins_with("face") or vname.begins_with("bust") or vname == "eyes"):
		# close views follow the head itself (a smith stooped over his anvil is not where his standing height says)
		for hn: String in ["mixamorig_Head", "mixamorig:Head", "Head"]:
			var hb := cmv.skel.find_bone(hn)
			if hb >= 0:
				var hp: Vector3 = (cmv.skel.global_transform * cmv.skel.get_bone_global_pose(hb)).origin
				var sc: float = h / 1.8
				var hbas: Basis = (cmv.skel.global_transform * cmv.skel.get_bone_global_pose(hb)).basis.orthonormalized()
				# (the head bone sits at the top of the neck: the face is up and forward of it, along the head's own axes)
				target = hp + (hbas.y * 0.075 + hbas.z * 0.05) * sc if not vname.begins_with("bust") else hp + hbas.y * -0.02 * sc
				break
	var dist: float = float(v[1]) * (1.0 + 0.45 * (_actors.size() - 1) if _mode in ["ages", "compare"] else 1.0)
	if _mode == "ages" and vname.begins_with("face"):
		dist = 2.0
	var yaw: float = deg_to_rad(float(v[2])) + spin + (float(a.yaw) - PI)
	if _mode == "lamphouse":
		yaw = deg_to_rad(float(v[2])) + spin          # Orren faces +Z in the workshop
	var dir := Vector3(sin(yaw), 0, cos(yaw))
	_cam.fov = float(v[4])
	_cam.global_position = target + dir * dist + Vector3(0, float(v[3]) * dist, 0)
	_cam.look_at(target, Vector3.UP)

func _process(delta: float) -> void:
	_t += delta
	while not _plan.is_empty() and _t >= float(_plan[0][0]):
		var c: Callable = _plan.pop_front()[1]
		c.call()
	for a: Dictionary in _actors:
		if not a.get("armed", false) and a.node.get("_scabbard"):
			(a.node.get("_scabbard") as Node3D).visible = false
		var wv: Vector3 = a.get("walk", Vector3.ZERO)
		if wv != Vector3.ZERO:
			(a.node as Node3D).position += wv * delta
	_frame(_t * TAU / float(_args.get("spin_time", "8")) if _spin else 0.0)
	for a: Dictionary in _actors:
		if a.cm and a.cm.face and not _args.has("nolook"):
			a.cm.face.look_at_point(_cam.global_position)
	if not _shots.is_empty() and _t >= float(_shots[0]):
		_shots.pop_front()
		_capture()

func _capture() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var vname: String = _views[mini(_shot_n, _views.size() - 1)]
	img.save_png("%s/%02d_%s.png" % [_shot_dir, _shot_n, vname])
	_shot_n += 1
	if _shots.is_empty():
		get_tree().quit()
