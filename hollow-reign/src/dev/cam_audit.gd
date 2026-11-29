class_name CamAudit
extends Node
## Dev: the road camera, watched every frame (the slice bot's audit; alone with `--camaudit` on a `--screen=explore`
## start, which also runs `--headless`: CamFollow goes through the scene's meshes itself there, a road in seconds).
##   off      the knight's chest is not in the picture
##   blocked  it is, but something drawn stands between the lens and the head or chest
##   partly   head and chest are seen, but something stands over the knight's width or legs (walking, the road's camera)
##   close    something drawn is within a metre of the lens, in the picture (a wall grazed, a prop filling the frame)
##   through  the knight's own body went through something drawn (the path crosses a wall or a prop)
##   front    the road's own follow camera is ahead of the walking knight, looking back at them
##   occluder the lens or the knight is inside an occluder that is on (what it hides is not drawn: the knight, or all)
## Each spell over 0.3 s is reported with where it was and what the camera was doing; `totals()` is the last line.

const KINDS := ["off", "blocked", "partly", "close", "through", "front", "occluder"]
const TEXT := {"off": "lost the knight", "blocked": "behind scenery", "partly": "scenery over part of the knight", "close": "scenery against the lens", "through": "KNIGHT went through scenery", "front": "ahead of the walking knight", "occluder": "lens or knight INSIDE AN OCCLUDER"}
var bad := {}                  # kind -> seconds in all
var runs := {}                 # kind -> spells over 0.3 s
var walk := {}                 # kind -> seconds of it while walking
var _run := {}
var _prev := Vector3.INF
var _own: Explore              # (standing alone under a road screen: it reports with print)

func _init() -> void:
	for k: String in KINDS:
		bad[k] = 0.0
		runs[k] = 0
		walk[k] = 0.0
		_run[k] = 0.0

func _process(delta: float) -> void:
	if _own:
		check(_own, delta, func(s: String): print(s.strip_edges()))

func _exit_tree() -> void:
	if _own:
		print(totals())

func totals() -> String:
	var bits: Array = []
	for k: String in KINDS:
		bits.append("%s %.1f s (%.1f walking) in %d spells" % [k, bad[k], walk[k], runs[k]])
	return "road camera: " + "; ".join(bits)

func check(c: Explore, delta: float, say: Callable, faded: bool = false) -> void:
	if c.route == null or c._in_duel or c.backdrop == null or c.backdrop.rig == null:
		_prev = Vector3.INF
		return
	var cam: Camera3D = c.backdrop.cam
	if cam == null or not cam.is_current() or faded:
		return
	var rig: Node3D = c.backdrop.rig
	var head := rig.global_position + Vector3(0, 1.6 * rig.scale.y, 0)
	var chest := rig.global_position + Vector3(0, 1.15 * rig.scale.y, 0)
	var vp := cam.get_viewport().get_visible_rect().size
	var on := not cam.is_position_behind(chest) and Rect2(Vector2.ZERO, vp).grow(-vp.y * 0.03).has_point(cam.unproject_position(chest))
	var seen := on and CamFollow.sight_clear(rig, [head, chest], cam.global_position)
	var close := false
	var eye := cam.global_position
	for fx: float in [0.15, 0.5, 0.85]:
		for fy: float in [0.15, 0.5, 0.85]:
			if not close and CamFollow._first_hit(rig, eye, eye + cam.project_ray_normal(Vector2(vp.x * fx, vp.y * fy)) * 1.0) >= 0.0:
				close = true
	var through := false
	var waist := rig.global_position + Vector3(0, 0.9 * rig.scale.y, 0)
	if _prev != Vector3.INF and _prev.distance_to(waist) > 0.005 and _prev.distance_to(waist) < 1.0:
		through = CamFollow._first_hit(rig, _prev, waist) >= 0.0
	_prev = waist
	var walking: bool = not c._walk.is_empty()
	var follow: bool = walking and c._room.is_empty() and not c._meet_cam and c._gate_cam.is_empty()
	var front: bool = follow and (rig.global_basis.z * Vector3(1, 0, 1)).dot(eye - rig.global_position) < 0.0
	var occl := false
	for o: OccluderInstance3D in c.route.find_children("*", "OccluderInstance3D", true, false):
		if o.is_visible_in_tree() and o.occluder is BoxOccluder3D:
			var half: Vector3 = (o.occluder as BoxOccluder3D).size * 0.5
			for p: Vector3 in [eye, chest]:
				var q := (o.global_transform.affine_inverse() * p).abs()
				if q.x < half.x and q.y < half.y and q.z < half.z:
					occl = true
	var wide := cam.global_basis.x * 0.4 * rig.scale.y
	var partly: bool = follow and seen and not CamFollow.sight_clear(rig, [chest + wide, chest - wide, rig.global_position + Vector3(0, 0.45 * rig.scale.y, 0)], eye)
	var is_bad := {"occluder": occl, "partly": partly, "off": not on, "blocked": on and not seen, "close": close, "through": through, "front": front}
	for k: String in KINDS:
		if is_bad[k]:
			bad[k] += delta
			_run[k] += delta
			if walking:
				walk[k] += delta
			if k == "through" and _run[k] == delta:
				_run[k] = 0.31      # (a wall is crossed in a frame or two: every crossing is reported)
		elif _run[k] > 0.0:
			if _run[k] > 0.3:
				runs[k] += 1
				var mode: String = "room" if not c._room.is_empty() else ("meeting" if c._meet_cam else ("gate shot" if not c._gate_cam.is_empty() else ("walking" if walking else "standing")))
				say.call("  CAMERA %s %.1f s (%s): knight at %s, lens at %s, %.1f m off, pull %.2f, lens yaw %.0f vs knight %.0f" % [
					TEXT[k], _run[k], mode, str(rig.global_position.snapped(Vector3.ONE * 0.1)),
					str(cam.global_position.snapped(Vector3.ONE * 0.1)), cam.global_position.distance_to(head), float(c._cam_pull),
					rad_to_deg(cam.global_rotation.y), rad_to_deg(rig.rotation.y)])
			_run[k] = 0.0
