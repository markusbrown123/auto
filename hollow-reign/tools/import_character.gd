extends Node3D
## Test scene for a character normalised by tools/import_character.py: does the game accept it, do our clips play on
## it, and do its face shapes and visemes move the face. Prints one line per check and "import_character: PASS/FAIL".
##
##   headless checks:  godot --headless --path . res://tools/import_character.tscn -- [--skin=res://assets/private/x.glb]
##   with pictures:    xvfb-run -a -s "-screen 0 640x360x24" godot --path . --rendering-method mobile --resolution 640x360 \
##                         --fixed-fps 30 res://tools/import_character.tscn -- --shots=<dir> [--skin=...]
##   options:          --clips=walk,ss_idle (whole-body clips from assets/anim/humanoid.res)
##                     --cues=<Rhubarb TSV: "seconds<TAB>shape" per line> [--audio=<res:// or absolute ogg/wav>]
##
## Checks:
## - skeleton: SkinDriver.attach accepts the model (the bones it needs, by name), and the model's height and facing;
## - clips: each clip moves the skeleton on a FighterRig wearing the model (hands, feet and hips travel), and the lowest
##   skinned point stays near the floor;
## - face: the game's shape set (eyeBlink*, jawOpen, brows, smile/frown, squint, viseme_A..H) is on the head mesh and
##   every shape found moves some vertices; a missing one is listed;
## - lip sync: a Rhubarb cue track (a short built-in one by default) is played onto the visemes with a 60 ms blend,
##   and the mouth is seen to move.
## With --shots: a body strip (front, three-quarter, side) per clip at two times, and a face strip with each viseme.

const DEFAULT_SKIN := "res://assets/private/standin.glb"
const FACE_SET := ["eyeBlinkLeft", "eyeBlinkRight", "jawOpen", "browDownLeft", "browDownRight", "browInnerUp",
	"browOuterUpLeft", "browOuterUpRight", "mouthSmileLeft", "mouthSmileRight", "mouthFrownLeft", "mouthFrownRight",
	"eyeSquintLeft", "eyeSquintRight"]
const VISEMES := ["A", "B", "C", "D", "E", "F", "G", "H"]
## Rhubarb's mouth shapes for "hold the light steady" (hand-written, about 1.5 s): the default lip-sync track
const DEMO_CUES := "0.00\tX\n0.10\tC\n0.22\tE\n0.34\tH\n0.46\tB\n0.58\tX\n0.66\tH\n0.80\tC\n0.92\tB\n1.04\tX\n1.12\tB\n1.22\tD\n1.36\tA\n1.46\tX\n"
const BLEND := 0.06

var _args := {}
var _fail: Array[String] = []
var _cam: Camera3D
var _shots := ""
var _face: MeshInstance3D
var _shape := {}                 # blend shape name -> index on _face

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_shots = str(_args.get("shots", ""))
	if _shots != "":
		DirAccess.make_dir_recursive_absolute(_shots)
	Game.save_dir_override = "user://import_character_tmp"
	Game.profile = Game.default_profile()
	_stage()
	var path := str(_args.get("skin", DEFAULT_SKIN))
	print("import_character: %s" % path)
	await _check_skeleton(path)
	await _check_clips(path)
	await _check_face(path)
	print("import_character: %s" % ("PASS" if _fail.is_empty() else "FAIL (%s)" % ", ".join(_fail)))
	get_tree().quit(0 if _fail.is_empty() else 1)

func _ok(cond: bool, what: String, detail: String) -> void:
	print("  %s %s  %s" % ["ok  " if cond else "FAIL", what, detail])
	if not cond:
		_fail.append(what)

func _stage() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.16, 0.17, 0.19)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5, 0.5, 0.55)
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-40), deg_to_rad(30), 0)
	sun.shadow_enabled = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(deg_to_rad(-15), deg_to_rad(-140), 0)
	fill.light_energy = 0.4
	add_child(fill)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(8, 8)
	floor_mi.mesh = pm
	add_child(floor_mi)
	_cam = Camera3D.new()
	_cam.fov = 40
	add_child(_cam)
	_cam.current = true

# ---------------------------------------------------------------- skeleton
func _check_skeleton(path: String) -> void:
	var holder := Node3D.new()
	add_child(holder)
	var sd := SkinDriver.attach(holder, path)
	_ok(sd != null and sd.ok, "skeleton", "SkinDriver.attach %s" % ("accepted it" if sd != null else "rejected it (see the warning above)"))
	if sd == null:
		holder.queue_free()
		return
	var used: Array[String] = []
	for b: String in ["LeftShoulder", "RightShoulder", "LeftToeBase", "RightToeBase", "LeftHandIndex1", "LeftHandMiddle1", "LeftHandPinky1",
			"RightHandIndex1", "RightHandMiddle1", "RightHandPinky1"]:
		if not sd.bone.has(b):
			used.append(b)
	_ok(used.is_empty(), "skeleton extras", "%d bones; %s" % [sd.skel.get_bone_count(), "shoulders, toes and the grip fingers present" if used.is_empty() else "missing " + ", ".join(used)])
	await get_tree().process_frame
	var box := _skinned_box(holder)
	print("       fitted: %.2f m tall (SkinDriver.HEIGHT %.2f), %.2f m wide, %.2f m deep; model turned %.0f deg to face -Z" % [box.size.y, SkinDriver.HEIGHT, box.size.x, box.size.z, rad_to_deg(sd.root.rotation.y)])
	holder.queue_free()
	await get_tree().process_frame

## Bounds of the skinned vertices as posed now (software skinning of the first 4 weights, as the GPU does).
func _skinned_box(n: Node) -> AABB:
	var pts := PackedVector3Array()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null or not mi.visible:
			continue
		var sk: Skeleton3D = mi.get_node_or_null(mi.skeleton)
		if sk == null:
			continue
		var binds := {}
		for i in mi.skin.get_bind_count():
			var bn := mi.skin.get_bind_name(i)
			binds[i] = [sk.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(i), mi.skin.get_bind_pose(i)]
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var nb := bones.size() / maxi(pos.size(), 1)
			var step := maxi(1, pos.size() / 3000)
			for v in range(0, pos.size(), step):
				var p := Vector3.ZERO
				for k in mini(nb, 4):
					var w := wts[v * nb + k]
					if w <= 0.0:
						continue
					var bd: Array = binds[bones[v * nb + k]]
					p += (sk.get_bone_global_pose(int(bd[0])) * (bd[1] as Transform3D) * pos[v]) * w
				pts.append(sk.global_transform * p)
	if pts.is_empty():
		return AABB()
	var box := AABB(pts[0], Vector3.ZERO)
	for p in pts:
		box = box.expand(p)
	return box

# ---------------------------------------------------------------- clips
const SEGMENTS := [["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"],
	["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"], ["Hips", "Neck"], ["Neck", "Head"]]

func _wear(path: String, x: float) -> FighterRig:
	var look := Duel.player_look_old()
	look["skin"] = path
	look.erase("parts")
	look["cape"] = false
	var rig := FighterRig.new()
	add_child(rig)
	rig.build(look, false)
	rig.position.x = x
	return rig

## Each clip is played on a FighterRig wearing the model and, beside it, on one wearing the male knight's body (the
## reference every clip was tuned on). The limb directions of the two are compared frame by frame, in rig body space.
func _check_clips(path: String) -> void:
	var clips := Array(str(_args.get("clips", "%s,%s,ss_idle" % [FighterRig.WALK_CLIP, FighterRig.EASE_CLIP])).split(","))
	for cn: String in clips:
		if not SkinDriver.has_clip(cn):
			_ok(false, "clip " + cn, "not in assets/anim/humanoid.res")
			continue
		var rig := _wear(path, 0.0)
		var ref := _wear(ArmorParts.host_path("m"), 2.2)
		if rig.skin == null or not rig.skin.ok:
			_ok(false, "clip " + cn, "FighterRig could not wear the model")
			rig.queue_free()
			ref.queue_free()
			continue
		rig.test_clip = cn
		ref.test_clip = cn
		var has_ref := ref.skin != null and ref.skin.ok
		var first := {}
		var first_ref := {}
		var moved := 0.0
		var ref_moved := 0.0
		var diff_sum := 0.0
		var diff_max := 0.0
		var n := 0
		var low := INF
		var dur := minf(SkinDriver.clip_length(cn), 2.0)
		var t := 0.0
		var shot_at := [dur * 0.25, dur * 0.75]
		var shot_i := 0
		while t < dur:
			await get_tree().process_frame
			t += get_process_delta_time()
			for seg: Array in SEGMENTS:
				var d := (rig.skin.point(seg[1]) - rig.skin.point(seg[0])).normalized()
				var key := "%s>%s" % seg
				if not first.has(key):
					first[key] = d
				moved = maxf(moved, rad_to_deg(d.angle_to(first[key])))
				if has_ref:
					var dr := (ref.skin.point(seg[1]) - ref.skin.point(seg[0])).normalized()
					if not first_ref.has(key):
						first_ref[key] = dr
					ref_moved = maxf(ref_moved, rad_to_deg(dr.angle_to(first_ref[key])))
					var e := rad_to_deg(d.angle_to(dr))
					diff_sum += e
					diff_max = maxf(diff_max, e)
					n += 1
			if int(t * 30.0) % 6 == 0:
				low = minf(low, _skinned_box(rig).position.y)
			if _shots != "" and shot_i < shot_at.size() and t >= float(shot_at[shot_i]):
				await _body_strip(rig, "%s_%d" % [cn, shot_i])
				shot_i += 1
		var mean := diff_sum / maxf(n, 1)
		# an idle hardly moves: the model must move at least half as much as the knight does
		var plays := moved > 2.0 if not has_ref else moved >= ref_moved * 0.5 and moved > 0.2
		_ok(plays and (not has_ref or mean < 12.0), "clip " + cn,
			"%.1f s: limbs turn up to %.1f deg (the knight %.1f); limb directions against the knight's: mean %.1f deg, worst %.0f deg apart; lowest skinned point %.2f m"
			% [dur, moved, ref_moved, mean, diff_max, low])
		if low < -0.08 or low > 0.15:
			_ok(false, "clip %s ground" % cn, "lowest skinned point %.2f m (want about 0)" % low)
		rig.queue_free()
		ref.queue_free()
		await get_tree().process_frame

func _body_strip(rig: Node3D, tag: String) -> void:
	var views := [["front", Vector3(0, 0, -1)], ["three_quarter", Vector3(0.7, 0, -0.7)], ["side", Vector3(1, 0, 0)]]
	for v: Array in views:
		var d: Vector3 = (v[1] as Vector3).normalized()
		_cam.global_position = rig.global_position + Vector3(0, 1.0, 0) + d * 4.6
		_cam.look_at(rig.global_position + Vector3(0, 0.95, 0))
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [_shots, tag, v[0]])

# ---------------------------------------------------------------- face and lip sync
func _check_face(path: String) -> void:
	var holder := Node3D.new()
	add_child(holder)
	var sd := SkinDriver.attach(holder, path)
	if sd == null:
		_ok(false, "face", "no model")
		return
	var best := 0
	for mi: MeshInstance3D in holder.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).get_blend_shape_count() > best:
			best = (mi.mesh as ArrayMesh).get_blend_shape_count()
			_face = mi
	if _face == null:
		_ok(false, "face", "no mesh carries blend shapes")
		return
	var am := _face.mesh as ArrayMesh
	for i in am.get_blend_shape_count():
		_shape[str(am.get_blend_shape_name(i))] = i
	var want: Array = FACE_SET.duplicate()
	for v: String in VISEMES:
		want.append("viseme_" + v)
	var missing: Array[String] = []
	for n: String in want:
		if not _shape.has(n):
			missing.append(n)
	_ok(missing.is_empty(), "face shapes", "%d on mesh '%s'; %s" % [_shape.size(), _face.name, "the game set is complete" if missing.is_empty() else "missing " + ", ".join(missing)])
	var still: Array[String] = []
	var sizes: Array[String] = []
	for n: String in _shape:
		var d := _shape_size(am, int(_shape[n]))
		sizes.append("%s %.1f" % [n, d * 1000.0])
		if d < 0.0005:
			still.append(n)
	_ok(still.is_empty(), "face shapes move", "largest vertex move per shape, mm, before fitting: " + ", ".join(sizes))
	await _lip_sync(sd)
	holder.queue_free()

## The largest distance a vertex moves at full weight. Godot returns a shape's arrays as absolute positions for a
## relative-mode mesh imported from glTF; if they look like offsets (all near zero) they are read as offsets.
func _shape_size(am: ArrayMesh, idx: int) -> float:
	var m := 0.0
	for s in am.get_surface_count():
		var base: PackedVector3Array = am.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		var shp: PackedVector3Array = (am.surface_get_blend_shape_arrays(s)[idx] as Array)[Mesh.ARRAY_VERTEX]
		var as_abs := 0.0
		var as_off := 0.0
		for v in range(0, mini(base.size(), shp.size())):
			as_abs = maxf(as_abs, shp[v].distance_to(base[v]))
			as_off = maxf(as_off, shp[v].length())
		m = maxf(m, as_off if as_off < 0.05 else as_abs)
	return m

func _parse_cues(text: String) -> Array:
	var cues: Array = []
	for line: String in text.split("\n", false):
		var p := line.strip_edges().split("\t")
		if p.size() >= 2:
			cues.append([float(p[0]), p[1].strip_edges()])
	return cues

func _lip_sync(sd: SkinDriver) -> void:
	var text := DEMO_CUES
	if _args.has("cues"):
		text = FileAccess.get_file_as_string(str(_args.cues))
	var cues := _parse_cues(text)
	if _args.has("audio"):
		var ap := AudioStreamPlayer.new()
		var ap_path := str(_args.audio)
		ap.stream = load(ap_path) if ap_path.begins_with("res://") else (AudioStreamOggVorbis.load_from_file(ap_path) if ap_path.ends_with(".ogg") else AudioStreamWAV.load_from_file(ap_path))
		add_child(ap)
		ap.play()
	var head: Vector3 = sd.skel.global_transform * sd.skel.get_bone_global_pose(sd.bone["Head"]).origin
	_cam.global_position = head + Vector3(0, 0.05, -0.75)
	_cam.look_at(head + Vector3(0, 0.02, 0))
	var weights := {}
	for v: String in VISEMES:
		weights[v] = 0.0
	var end: float = float(cues[-1][0]) + 0.3 if not cues.is_empty() else 0.0
	var t := 0.0
	var seen := {}
	var frames := 0
	var moving := 0
	var prev := 0.0
	var shot_done := {}
	while t < end:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		var cur := "X"
		for c: Array in cues:
			if float(c[0]) <= t:
				cur = str(c[1])
		var k := clampf(dt / BLEND, 0.0, 1.0)
		var open := 0.0
		for v: String in VISEMES:
			weights[v] = lerpf(float(weights[v]), 1.0 if v == cur else 0.0, k)
			if _shape.has("viseme_" + v):
				_face.set_blend_shape_value(int(_shape["viseme_" + v]), float(weights[v]))
			open += float(weights[v])
		seen[cur] = true
		frames += 1
		if absf(open - prev) > 0.01:
			moving += 1
		prev = open
		if _shots != "" and cur != "X" and not shot_done.has(cur) and float(weights[cur]) > 0.9:
			shot_done[cur] = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/face_viseme_%s.png" % [_shots, cur])
	_ok(moving > frames / 4, "lip sync", "%d cues over %.1f s, shapes %s; the mouth weights changed on %d of %d frames" % [cues.size(), end, ",".join(seen.keys()), moving, frames])
	if _shots != "":
		for v: String in VISEMES:
			for o: String in VISEMES:
				if _shape.has("viseme_" + o):
					_face.set_blend_shape_value(int(_shape["viseme_" + o]), 1.0 if o == v else 0.0)
			if not shot_done.has(v):
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/face_viseme_%s.png" % [_shots, v])
