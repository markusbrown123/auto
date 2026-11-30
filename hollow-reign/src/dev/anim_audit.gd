extends Node
## Dev: animation audit (docs/ANIMATION_AUDIT.md). One clip three ways, under one camera each and on one floor grid:
##   SOURCE     the clip as authored, on its own skeleton, drawn as a neutral mannequin of bone segments (fingers and all);
##   RETARGET   the baked clip on our knight, whole body, nothing else layered on it (FighterRig.test_clip);
##   IN GAME    the knight (or a foe) driven through the game's own state machine for the same move (--act).
## The source file is read at run time from the git-ignored art/anim_src/ (never copied, converted or committed).
##
##   xvfb-run -a -s "-screen 0 1440x480x24" godot --path . --rendering-method mobile --resolution 1440x480 --fixed-fps 30 \
##       --write-movie out.avi res://src/dev/anim_audit.tscn -- --src=ss:Walk_Fw_Loopable --clip=ss_walk_f --act=walk [--secs=6]
##   --src=<pack>:<Clip>[:RM]   a bought-pack file (ss, th, dw), or --src=ual1:<clip> | ual2:<clip> | exp:<clip>
##   --clip=<baked name>        (omit: no RETARGET panel)      --loop  the source and the retarget restart together
##   --act=walk|idle|ease|cut:<dir>|foecut:<dir>|block|parry|hurt|die|roar|stagger|none   [--foe=<foe id>] [--body=f]
##   --gear=<item ids>         what the knight carries (a th_ clip wants a greatsword, a dw_ clip a pair)
##   --measure                  headless: prints source against retarget (feet, hands, hips), no window needed
##   --title=<text>

const GDH := "art/anim_src/gamedevhero/"
const PACKS := {
	"ss": ["SwordShieldV3/SwordShieldV3_Mixamo/", "A_SwordSwordAnimV3_"],
	"th": ["TwoHandedSwordAnimationV3/TwoHandedSwordAnimationV3_Mixamo/", "AS_TwoHandedSwordAnimV3_"],
	"dw": ["DualSwordAnimationV1/DualSwordAnimationV1_Mixamo/", "AS_DualSwordAnimV1_"]}
const GLBS := {
	"ual1": "art/anim_src/quaternius_ual1/extracted/Universal Animation Library[Standard]/Unreal-Godot/UAL1_Standard.glb",
	"ual2": "art/anim_src/quaternius_ual2/extracted/Universal Animation Library 2[Standard]/Unreal-Godot/UAL2_Standard.glb",
	"exp": "art/anim_src/explosive_rpg_free/extracted/Unarmed.glb"}
const DIRS := {"R": Vector2(1, 0), "L": Vector2(-1, 0), "U": Vector2(0, 1), "D": Vector2(0, -1),
	"UR": Vector2(0.7, 0.7), "UL": Vector2(-0.7, 0.7), "DR": Vector2(0.7, -0.7), "DL": Vector2(-0.7, -0.7)}
const GAP := 40.0             # metres between the figures (each has its own camera; nothing of one shows in another's frame)

var _args := {}
var _t := 0.0
var _secs := 6.0
var _len := 1.0
var _loop := false
var _src_sk: Skeleton3D
var _src_ap: AnimationPlayer
var _src_anim := ""
var _src_root: Node3D
var _src_scale := 1.0
var _segs: Array = []         # [mesh instance, bone, parent bone]
var _mid: FighterRig
var _game: FighterRig
var _foe: FighterRig          # the opponent of the IN GAME panel, when the act needs one
var _cams: Array = []         # [camera, what it follows, base]
var _act := "none"
var _acted := false
var _pos := Vector3.ZERO
var _rects: Array = []        # [sub viewport, the rect it is shown in]
var _laid := Vector2.ZERO
var _game_cam: Camera3D

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Game.save_dir_override = "user://anim_audit_tmp"
	Game.profile = Game.default_profile()
	Game.profile.body = str(_args.get("body", "m"))
	for id: String in str(_args.get("gear", "")).split(",", false):
		if not Game.owns(id):
			Game.profile.inventory.append(id)
		Game.equip(id)
	_act = str(_args.get("act", "none"))
	_loop = _args.has("loop")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.36, 0.38, 0.41)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.environment.ambient_light_energy = 1.0
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.7, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(-0.35, PI - 0.5, 0)
	fill.light_energy = 0.8
	add_child(fill)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	fl.mesh = pm
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nvarying vec3 wp;\nvoid vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment(){ vec2 c = floor(wp.xz * 2.0); float k = mod(c.x + c.y, 2.0); vec2 m = floor(wp.xz / 2.0); float big = mod(m.x + m.y, 2.0); ALBEDO = mix(vec3(0.13, 0.135, 0.145), vec3(0.19, 0.195, 0.205), k) * mix(0.82, 1.0, big); ROUGHNESS = 0.95; }"
	var sm := ShaderMaterial.new()
	sm.shader = sh
	fl.material_override = sm
	add_child(fl)
	var panels: Array = []
	if _args.has("src"):
		_load_source()
		if _src_sk:
			panels.append(["SOURCE  " + str(_args.src), _src_root, func() -> Vector3: return _src_hips()])
	if _args.has("clip") and SkinDriver.has_clip(str(_args.clip)):
		_mid = _knight(Vector3(GAP, 0, 0))
		_mid.test_clip = str(_args.clip)
		_len = maxf(_len, SkinDriver.clip_length(str(_args.clip))) if _src_sk else SkinDriver.clip_length(str(_args.clip))
		panels.append(["RETARGET  " + str(_args.clip) + " (whole body, nothing layered)", _mid, func() -> Vector3: return _hips_of(_mid)])
	if _act != "none":
		_pos = Vector3(GAP * 2.0, 0, 0)
		_game = _knight(_pos) if not _args.has("foe") or not _act.begins_with("foe") else _foe_rig(str(_args.foe), _pos)
		_game.footsteps = false
		panels.append(["IN GAME  " + _act + ("  " + str(_args.foe) if _args.has("foe") else ""), _game, func() -> Vector3: return _hips_of(_game)])
		_setup_act()
	_secs = float(_args.get("secs", str(maxf(_len * (2.0 if _loop else 1.0) + 0.6, 3.0))))
	if _args.has("measure"):
		_measure()
		return
	# one camera a panel, all placed alike
	var view := str(_args.get("view", "34"))
	for p: Array in panels:
		var sv := SubViewport.new()
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		sv.msaa_3d = Viewport.MSAA_4X
		add_child(sv)
		var svc := TextureRect.new()
		svc.texture = sv.get_texture()
		svc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		svc.stretch_mode = TextureRect.STRETCH_SCALE
		add_child(svc)
		_rects.append([sv, svc])
		var cam := Camera3D.new()
		cam.fov = float(_args.get("fov", "36"))
		sv.add_child(cam)
		cam.current = true
		_cams.append([cam, p[2], (p[1] as Node3D).global_position, deg_to_rad(float(view))])
		if p[1] == _game:
			_game_cam = cam
		var lab := Label.new()
		lab.text = str(p[0])
		lab.position = Vector2(10, 6)
		lab.add_theme_font_size_override("font_size", 15)
		lab.add_theme_color_override("font_outline_color", Color.BLACK)
		lab.add_theme_constant_override("outline_size", 5)
		svc.add_child(lab)
	if _args.has("title"):
		var tl := Label.new()
		tl.text = str(_args.title)
		tl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		tl.position = Vector2(10, -30)
		tl.add_theme_font_size_override("font_size", 16)
		tl.add_theme_color_override("font_outline_color", Color.BLACK)
		tl.add_theme_constant_override("outline_size", 5)
		add_child(tl)
	_place_cams(1.0)

func _knight(at: Vector3) -> FighterRig:
	var r := FighterRig.new()
	add_child(r)
	r.build(Duel.player_look(), false)
	r.position = at
	return r

func _foe_rig(id: String, at: Vector3) -> FighterRig:
	var foe: Dictionary = Db.foes[id]
	var look: Dictionary = foe.rig.duplicate()
	for candidate: String in ["res://assets/models/%s.glb" % id, "res://assets/models/cls_%s.glb" % str(foe.get("cls", "")).to_lower().replace("-", "_")]:
		if ResourceLoader.exists(candidate):
			look["skin"] = candidate
			break
	var carried: String = Duel.BOSS_WEAPON.get(id, Duel.FOE_WEAPON.get(str(foe.rig.get("weapon", "")), ""))
	if carried != "":
		look.merge(Duel.weapon_model(carried))
	var r := FighterRig.new()
	add_child(r)
	r.build(look, true)
	r.position = at
	r.combat_steps = true
	return r

# ---------------------------------------------------------------- the source, as authored
func _load_source() -> void:
	var spec := str(_args.src).split(":")
	var path := ""
	var want := ""
	if PACKS.has(spec[0]):
		var sub := "RM" if spec.size() > 2 and spec[2] == "RM" else "IP"
		path = GDH + str(PACKS[spec[0]][0]) + sub + "/" + str(PACKS[spec[0]][1]) + spec[1] + "_" + sub + ".FBX"
	elif GLBS.has(spec[0]):
		path = GLBS[spec[0]]
		want = spec[1]
	if path == "" or not FileAccess.file_exists(path):
		push_warning("anim_audit: no source file " + path + " (the bought packs are not in the repository)")
		return
	var fbx := path.get_extension().to_lower() == "fbx"
	var doc: GLTFDocument = FBXDocument.new() if fbx else GLTFDocument.new()
	var st: GLTFState = FBXState.new() if fbx else GLTFState.new()
	if doc.append_from_file(path, st) != OK:
		return
	var scene: Node = doc.generate_scene(st)
	_src_root = Node3D.new()
	add_child(_src_root)
	_src_root.add_child(scene)
	_src_sk = scene.find_children("*", "Skeleton3D", true, false)[0]
	_src_ap = scene.find_children("*", "AnimationPlayer", true, false)[0]
	_src_anim = want if want != "" else _src_ap.get_animation_list()[0]
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		mi.visible = false      # (a library's own mannequin: every source is drawn the same way)
	var a := _src_ap.get_animation(_src_anim)
	a.loop_mode = Animation.LOOP_NONE
	_len = a.length
	# as tall as the knight, facing the way the knight faces (-Z)
	var hips := _src_bone("Hips")
	var toe := _src_bone("LeftToeBase")
	var foot := _src_bone("LeftFoot")
	var g := func(i: int) -> Vector3: return (_src_root.global_transform.affine_inverse() * _src_sk.global_transform * _src_sk.get_bone_global_rest(i)).origin
	var hip_h: float = (g.call(hips) as Vector3).y
	var k := FighterRig.new()
	add_child(k)
	k.build(Duel.player_look(), false)
	var kh: float = k.skin.rest["Hips"].origin.y * k.skin.root.scale.y * (k.skin.root.global_transform.affine_inverse() * k.skin.skel.global_transform).basis.get_scale().y
	k.queue_free()
	_src_scale = kh / maxf(hip_h, 0.001)
	var fw: Vector3 = (g.call(toe) as Vector3) - (g.call(foot) as Vector3)
	_src_root.rotation.y = atan2(fw.x, fw.z) * -1.0 + PI
	if (Basis(Vector3.UP, _src_root.rotation.y) * Vector3(fw.x, 0, fw.z).normalized()).z > -0.9:
		_src_root.rotation.y = -_src_root.rotation.y
	_src_root.scale = Vector3.ONE * _src_scale
	_src_ap.play(_src_anim)
	_src_ap.seek(0.0, true)
	# the mannequin: a tapered segment from every bone's parent to it; a head; left cool, right warm
	var mats := {}
	for key: String in ["mid", "left", "right"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = {"mid": Color(0.78, 0.78, 0.8), "left": Color(0.55, 0.7, 0.9), "right": Color(0.92, 0.66, 0.5)}[key]
		m.roughness = 0.6
		mats[key] = m
	for i in _src_sk.get_bone_count():
		var p := _src_sk.get_bone_parent(i)
		var n := _src_sk.get_bone_name(i)
		if p < 0 or n.to_lower().contains("root") or _src_sk.get_bone_name(p).to_lower() == "root":
			continue
		var len0: float = (_src_sk.get_bone_global_rest(i).origin - _src_sk.get_bone_global_rest(p).origin).length() * _src_sk.global_transform.basis.get_scale().y * _src_scale
		if len0 < 0.004:
			continue
		var finger := n.contains("Thumb") or n.contains("Index") or n.contains("Middle") or n.contains("Ring") or n.contains("Pinky") or n.contains("thumb") or n.contains("index") or n.contains("middle") or n.contains("ring") or n.contains("pinky")
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var r := clampf(len0 * 0.24, 0.014, 0.08) if not finger else 0.011
		if n.contains("Spine") or n.contains("spine") or n.contains("Neck") or n.contains("neck"):
			r = 0.085
		cm.top_radius = r * 0.7
		cm.bottom_radius = r
		cm.height = 1.0
		cm.radial_segments = 10
		mi.mesh = cm
		mi.material_override = mats["left"] if (n.contains("Left") or n.ends_with("_l") or n.contains("_L_")) else (mats["right"] if (n.contains("Right") or n.ends_with("_r") or n.contains("_R_")) else mats["mid"])
		add_child(mi)
		_segs.append([mi, i, p])
	# shoulders and hips as bars, so the trunk's turn can be read
	for pair: Array in [["LeftArm", "RightArm", 0.06], ["LeftUpLeg", "RightUpLeg", 0.075]]:
		var ia := _src_bone(pair[0])
		var ib := _src_bone(pair[1])
		if ia >= 0 and ib >= 0:
			var bm := MeshInstance3D.new()
			var bc := CylinderMesh.new()
			bc.top_radius = pair[2]
			bc.bottom_radius = pair[2]
			bc.height = 1.0
			bm.mesh = bc
			bm.material_override = mats["mid"]
			add_child(bm)
			_segs.append([bm, ia, ib])
	var head := _src_bone("Head")
	if head >= 0:
		var hm := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.115
		s.height = 0.25
		hm.mesh = s
		hm.material_override = mats["mid"]
		add_child(hm)
		_segs.append([hm, head, -1])

func _src_bone(short: String) -> int:
	var alias: Dictionary = {"Hips": ["pelvis", "B_Pelvis"], "LeftToeBase": ["ball_l", "B_L_Toe0"], "LeftFoot": ["foot_l", "B_L_Foot"], "RightFoot": ["foot_r", "B_R_Foot"],
		"Head": ["Head", "B_Head"], "LeftHand": ["hand_l", "B_L_Hand"], "RightHand": ["hand_r", "B_R_Hand"], "RightToeBase": ["ball_r", "B_R_Toe0"], "LeftUpLeg": ["thigh_l", "B_L_Thigh"], "RightUpLeg": ["thigh_r", "B_R_Thigh"],
		"LeftArm": ["upperarm_l", "B_L_UpperArm"], "RightArm": ["upperarm_r", "B_R_UpperArm"]}
	for i in _src_sk.get_bone_count():
		var n := _src_sk.get_bone_name(i)
		var bare := n.trim_prefix("mixamorig_").trim_prefix("mixamorig:").trim_prefix("mixamorig")
		if bare == short or (alias.get(short, []) as Array).has(n):
			return i
	return -1

func _src_world(i: int) -> Transform3D:
	return _src_sk.global_transform * _src_sk.get_bone_global_pose(i)

func _src_hips() -> Vector3:
	return _src_world(_src_bone("Hips")).origin

func _hips_of(r: FighterRig) -> Vector3:
	if r == null or r.skin == null or not r.skin.ok:
		return r.global_position + Vector3(0, 1, 0) if r else Vector3.ZERO
	return r.skin.skel.global_transform * r.skin.skel.get_bone_global_pose(r.skin.bone["Hips"]).origin

func _draw_source() -> void:
	for s: Array in _segs:
		var mi: MeshInstance3D = s[0]
		var a := _src_world(int(s[1])).origin
		if int(s[2]) < 0:
			mi.global_position = a + _src_world(int(s[1])).basis.orthonormalized() * Vector3(0, 0.09, 0)
			continue
		var b := _src_world(int(s[2])).origin
		var d := a - b
		var l := d.length()
		if l < 0.0005:
			continue
		var y := d / l
		var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		mi.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), b + d * 0.5)

# ---------------------------------------------------------------- the same move as the game plays it
var _walk_from := 0.8
var _walk_to := 4.0
func _setup_act() -> void:
	var a := _act.split(":")
	if a[0].begins_with("foe") and a[0] != "foecut":
		a[0] = a[0].trim_prefix("foe")
		_game.combat_steps = true
		return
	match a[0]:
		"walk", "jog":
			_game.walking = false
			_walk_to = float(_args.get("walkto", "4.2"))
		"ease":
			_game.rest_carry = true
		"idle", "cut", "block", "parry", "hurt", "die", "stagger", "foecut", "roar", "flinch":
			_game.combat_steps = true
			if a[0] in ["cut", "hurt", "die", "block", "parry"] and not _args.has("alone"):
				# an opponent stands where a duel would have it (the rig looks at it, aims at it)
				_foe = _foe_rig(str(_args.get("foe", "hollow_soldier")), _pos + Vector3(0, 0, -2.4))
				_foe.rotation.y = PI
				_foe.visible = _args.has("showfoe")

func _run_act(dt: float) -> void:
	var a := _act.split(":")
	if a[0].begins_with("foe") and a[0] != "foecut":
		a[0] = a[0].trim_prefix("foe")      # (foedie, foeflinch, foestagger, foeroar: the same, on the foe's rig)
	var at := float(_args.get("at", "0.5"))
	match a[0]:
		"walk", "jog":
			var sp := FighterRig.ROAD_SPEED if a[0] == "walk" else FighterRig.JOG_SPEED
			var on := _t >= _walk_from and _t < _walk_to
			_game.walking = on
			if on:
				_pos.z -= sp * dt
			_game.position = _pos
	if _acted or _t < at:
		return
	_acted = true
	var d: Vector2 = DIRS.get(a[1] if a.size() > 1 else "R", Vector2(1, 0))
	match a[0]:
		"cut":
			# one swipe, or several in a row as a player throws them (--act=cut:L,R,DL --every=0.55)
			var ds := a[1].split(",") if a.size() > 1 else PackedStringArray(["R"])
			for i in ds.size():
				var dv: Vector2 = DIRS.get(ds[i], Vector2(1, 0))
				get_tree().create_timer(maxf(0.001, i * float(_args.get("every", "0.55")))).timeout.connect(func(): _game.swing(dv, float(_args.get("time", "0.27"))))
		"foecut":
			var wind := float(_args.get("windup", "1.4"))
			var sw := float(_args.get("swing", "0.36"))
			_game.telegraph(d, wind, sw, str(_args.get("kind", "sweep")))
			get_tree().create_timer(wind + sw * 0.5 + 0.3).timeout.connect(func(): _game.recover())
			get_tree().create_timer(wind + sw * 0.5 + 0.3 + float(_args.get("recover", "1.2"))).timeout.connect(func(): _game.guard())
		"block":
			_game.blocking = true
			get_tree().create_timer(0.8).timeout.connect(func(): _game.brace(_game.global_position + Vector3(-0.15, 1.3, -0.6), 0.3))
			get_tree().create_timer(1.8).timeout.connect(func(): _game.blocking = false)
		"parry":
			_game.parry(d)
			get_tree().create_timer(0.1).timeout.connect(func(): _game.clash(_game.global_position + Vector3(0.1, 1.45, -0.75), 0.25))
			get_tree().create_timer(0.5).timeout.connect(func(): _game.guard())
		"hurt":
			_game.hurt(d if a.size() > 1 else Vector2.ZERO)
			get_tree().create_timer(0.4).timeout.connect(func(): _game.guard())
		"flinch":
			if _game.has_method("flinch"):
				_game.call("flinch", d, 0.6)
				get_tree().create_timer(0.5).timeout.connect(func(): _game.call("flinch", -d, 0.6))
		"stagger":
			_game.stagger()
			get_tree().create_timer(1.4).timeout.connect(func(): _game.guard())
		"die":
			_game.die(1.0)
		"roar":
			_game.roar()
			get_tree().create_timer(2.0).timeout.connect(func(): _game.guard())

# ---------------------------------------------------------------- frame by frame
func _place_cams(u: float) -> void:
	for c: Array in _cams:
		var cam: Camera3D = c[0]
		var h: Vector3 = (c[1] as Callable).call()
		var base: Vector3 = c[2]
		base = base.lerp(Vector3(h.x, 0, h.z), u)
		c[2] = base
		var ang: float = c[3]
		var dist := float(_args.get("dist", "5.2")) * (float(_args.get("gscale", "1")) if cam == _game_cam else 1.0)
		cam.global_position = base + Vector3(sin(ang) * dist, 1.35 * (float(_args.get("gscale", "1")) if cam == _game_cam else 1.0), -cos(ang) * dist)
		cam.look_at(base + Vector3(0, float(_args.get("aimy", "0.95")) * (float(_args.get("gscale", "1")) if cam == _game_cam else 1.0), 0))

## (the movie writer sets the window's size after _ready: the panels are laid out to the size the frame really has)
func _layout() -> void:
	var win := get_viewport().get_visible_rect().size
	if win == _laid or _rects.is_empty():
		return
	_laid = win
	var px := Vector2(get_tree().root.size)
	var n := _rects.size()
	for i in n:
		(_rects[i][0] as SubViewport).size = Vector2i(int(px.x / n) - 2, int(px.y))
		(_rects[i][1] as TextureRect).position = Vector2(win.x / n * i + 1.5, 0)
		(_rects[i][1] as TextureRect).size = Vector2(win.x / n - 3.0, win.y)

var _measuring := false
var _rows := {"src": [], "rt": []}
func _sample() -> void:
	var sk := _mid.skin
	var w := func(b: String) -> Vector3: return sk.skel.global_transform * sk.skel.get_bone_global_pose(sk.bone[b]).origin - _mid.global_position
	var s := func(b: String) -> Vector3: return _src_world(_src_bone(b)).origin - _src_root.global_position
	_rows.src.append({"lf": s.call("LeftFoot"), "rf": s.call("RightFoot"), "lh": s.call("LeftHand"), "rh": s.call("RightHand"), "hip": s.call("Hips"), "lr": (s.call("RightUpLeg") as Vector3) - (s.call("LeftUpLeg") as Vector3)})
	_rows.rt.append({"lf": w.call("LeftFoot"), "rf": w.call("RightFoot"), "lh": w.call("LeftHand"), "rh": w.call("RightHand"), "hip": w.call("Hips"), "lr": (w.call("RightUpLeg") as Vector3) - (w.call("LeftUpLeg") as Vector3)})

func _process(delta: float) -> void:
	_layout()
	# (what stands now is last frame's pose of both figures, for the same instant of the clip)
	if _measuring and _t - delta >= float(_args.get("lead", "0.3")) and _t - delta <= _len + float(_args.get("lead", "0.3")):
		_sample()
	_t += delta
	var tt := _t - float(_args.get("lead", "0.3"))      # (a moment of the first pose before anything moves)
	var ct := fposmod(maxf(tt, 0.0), _len + 0.5) if _loop else maxf(tt, 0.0)
	if _src_ap:
		_src_ap.seek(minf(ct, _src_ap.get_animation(_src_anim).length), true)
		_draw_source()
	if _mid:
		_mid._clock = ct - delta
	if _game:
		_run_act(delta)
	if not _cams.is_empty():
		_place_cams(1.0 - exp(-delta * (6.0 if not _args.has("still") else 0.0)))
	if _t >= _secs and not _args.has("measure"):
		get_tree().quit()

# ---------------------------------------------------------------- numbers: what the retarget keeps and what it loses
## Source against retarget, sampled at the source's 30 fps, both scaled to the knight's hip height: lowest foot over the
## clip (floating / sinking), how far a planted foot slides, the two hands' distance apart (a two-handed grip), hip
## height, and the feet's greatest distance apart (stride / stance width).
func _measure() -> void:
	if _src_sk == null or _mid == null:
		print("MEASURE needs --src and --clip")
		get_tree().quit()
		return
	_secs = _len + 0.5
	_measuring = true
	while _t < _len + float(_args.get("lead", "0.3")) + 0.1:
		await get_tree().process_frame
	set_process(false)
	var rows: Dictionary = _rows
	var out := {}
	for k: String in rows:
		var r: Array = rows[k]
		var a0: float = minf((r[0].lf as Vector3).y, (r[0].rf as Vector3).y)
		var lo := 1e9
		var slide := 0.0
		var hands_min := 1e9
		var hands_max := 0.0
		var hip_lo := 1e9
		var hip_hi := -1e9
		var feet := 0.0
		for i in r.size():
			for side: String in ["lf", "rf"]:
				var p: Vector3 = r[i][side]
				lo = minf(lo, p.y - a0)
				if i > 0:
					var q: Vector3 = r[i - 1][side]
					if p.y - a0 < 0.03 and q.y - a0 < 0.03:
						slide += Vector2(p.x - q.x, p.z - q.z).length()
			var hd: float = ((r[i].lh as Vector3) - (r[i].rh as Vector3)).length()
			hands_min = minf(hands_min, hd)
			hands_max = maxf(hands_max, hd)
			hip_lo = minf(hip_lo, (r[i].hip as Vector3).y)
			hip_hi = maxf(hip_hi, (r[i].hip as Vector3).y)
			feet = maxf(feet, ((r[i].lf as Vector3) - (r[i].rf as Vector3)).length())
		out[k] = [lo, slide, hands_min, hands_max, hip_lo, hip_hi, feet, a0]
	# how far apart the same joints are, source against retarget, about the hips (the pose itself)
	var worst := {"lf": 0.0, "rf": 0.0, "lh": 0.0, "rh": 0.0}
	var mean := {"lf": 0.0, "rf": 0.0, "lh": 0.0, "rh": 0.0}
	for i in rows.src.size():
		for j: String in worst:
			var e: float = (((rows.src[i][j] as Vector3) - (rows.src[i].hip as Vector3)) - ((rows.rt[i][j] as Vector3) - (rows.rt[i].hip as Vector3))).length()
			worst[j] = maxf(float(worst[j]), e)
			mean[j] = float(mean[j]) + e / rows.src.size()
	var yaw := 0.0
	for i in rows.src.size():
		var u: Vector3 = rows.src[i].lr
		var v: Vector3 = rows.rt[i].lr
		yaw = maxf(yaw, absf(rad_to_deg(wrapf(atan2(u.z, u.x) - atan2(v.z, v.x), -PI, PI))))
	print("MEASURE %s -> %s  len %.2f s  (metres at the knight's size; src | retarget)" % [str(_args.src), str(_args.clip), _len])
	print("  planted-foot slide over the clip  %.3f | %.3f      lowest ankle against frame 0  %+.3f | %+.3f" % [out.src[1], out.rt[1], out.src[0], out.rt[0]])
	print("  hands apart min..max  %.3f..%.3f | %.3f..%.3f      hips y  %.3f..%.3f | %.3f..%.3f      feet apart max %.3f | %.3f" % [out.src[2], out.src[3], out.rt[2], out.rt[3], out.src[4], out.src[5], out.rt[4], out.rt[5], out.src[6], out.rt[6]])
	print("  joint offset from the hips, source against retarget: mean (worst)  feet L %.3f (%.3f) R %.3f (%.3f)   hands L %.3f (%.3f) R %.3f (%.3f)   hips' turn apart, worst %.0f deg   (%d frames)" % [mean.lf, worst.lf, mean.rf, worst.rf, mean.lh, worst.lh, mean.rh, worst.rh, yaw, rows.src.size()])
	get_tree().quit()
