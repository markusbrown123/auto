class_name CamClear
extends Node
## Dev (`--camclear` on a road screen, headless): per frame, the road camera's clearance. Prints one `CLEARANCE` line per
## frame that breaks a limit; tools/cam_clear.py runs a walk and reports counts per stop and the worst frames.
##   wall   the lens inside, or within 0.25 m of, a KitSolid box or a tall mesh (a wall, a jamb, a pier)
##   body   the lens within 0.35 m of the knight's body
##   sight  the line from the knight's head to the lens crosses something drawn
##   cut    the lens moved over 1.0 m in one frame
var _own: Explore
var _prev := Vector3.INF
var _solids: Array = []
var _list_f := -999

func _process(_d: float) -> void:
	var c := _own
	if c == null or c.route == null or c._in_duel or c.backdrop == null or c.backdrop.rig == null or c.backdrop.cam == null:
		_prev = Vector3.INF
		return
	var cam: Camera3D = c.backdrop.cam
	var rig: Node3D = c.backdrop.rig
	var eye := cam.global_position
	var f := Engine.get_process_frames()
	if f - _list_f > 60:
		_list_f = f
		_solids.clear()
		for mi: MeshInstance3D in c.route.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null or not mi.is_visible_in_tree() or rig.is_ancestor_of(mi):
				continue
			var wb: AABB = mi.global_transform * mi.get_aabb()
			if mi.name == "KitSolid":
				_solids.append(mi)
	var worst := 9.0
	var obj := ""
	for mi: MeshInstance3D in _solids:
		if not is_instance_valid(mi):
			continue
		var wb: AABB = mi.global_transform * mi.get_aabb()
		if absf(wb.get_center().x - eye.x) > wb.size.x * 0.5 + 1.0 or absf(wb.get_center().z - eye.z) > wb.size.z * 0.5 + 1.0:
			continue
		var q := mi.global_transform.affine_inverse() * eye
		var bb := mi.get_aabb()
		var d := (q - q.clamp(bb.position, bb.end)).length()     # 0 inside
		if d < worst:
			worst = d
			obj = "%s/%s" % [mi.get_parent().name, mi.name]
	if worst >= 0.25:
		# (any other drawn mesh, exactly on its triangles: six rays and eight corners, 0.25 m, from the lens)
		for dv: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK, Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1), Vector3(1, 1, 1), Vector3(-1, 1, -1), Vector3(1, -1, 1), Vector3(-1, -1, -1)]:
			var h := CamFollow._first_hit(rig, eye, eye + dv.normalized() * 0.25)
			if h >= 0.0 and h * 0.25 < worst:
				worst = h * 0.25
				obj = "mesh"
				for mi: MeshInstance3D in rig.get_tree().root.find_children("*", "MeshInstance3D", true, false):
					var wb: AABB = mi.global_transform * mi.get_aabb()
					if mi.is_visible_in_tree() and wb.size.x < 30.0 and wb.grow(0.25).has_point(eye) and CamFollow._first_hit(rig, eye, eye + dv.normalized() * 0.25) >= 0.0:
						obj = "mesh %s/%s" % [mi.get_parent().name, mi.name]
						break
	if OS.get_cmdline_user_args().has("--camclear-dump") and f == 700:
		for mi: MeshInstance3D in rig.get_tree().root.find_children("*", "MeshInstance3D", true, false):
			var wb: AABB = mi.global_transform * mi.get_aabb()
			if wb.size.x < 30.0 and wb.grow(2.5).has_point(Vector3(4.2, 6.6, -164.0)):
				print("DUMP %s/%s pos %s size %s" % [mi.get_parent().name, mi.name, str(wb.position.snapped(Vector3.ONE * 0.1)), str(wb.size.snapped(Vector3.ONE * 0.1))])
	var feet := rig.global_position
	var top := feet + Vector3(0, 1.7 * rig.scale.y, 0)
	var seg := top - feet
	var body := (eye - (feet + seg * clampf((eye - feet).dot(seg) / seg.length_squared(), 0.0, 1.0))).length()
	var head := feet + Vector3(0, 1.6 * rig.scale.y, 0)
	var blocked := not CamFollow.sight_clear(rig, [head], eye)
	var move := _prev.distance_to(eye) if _prev != Vector3.INF and f > 3 else 0.0
	_prev = eye
	var kinds: Array = []
	if worst < 0.25:
		kinds.append("wall %.2f %s" % [worst, obj])
	if body < 0.35:
		kinds.append("body %.2f" % body)
	if blocked:
		kinds.append("sight 1")
	if move > 1.0:
		kinds.append("cut %.2f" % move)
	for k: String in kinds:
		print("CLEARANCE f=%d stop=%d kind=%s knight=%s cam=%s" % [f, int(Game.run.stage), k, str(feet.snapped(Vector3.ONE * 0.1)), str(eye.snapped(Vector3.ONE * 0.1))])
