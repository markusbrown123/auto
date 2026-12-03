class_name FaceDriver
extends Node
## Facial animation for a Character Builder head (CharModel builds one): expressions, blinks, eye darts and gaze,
## and lip sync from a per-line cue file, all played on the head's blend shapes plus the Jaw and eye bones.
##
##   face.express("warm")                 # a named expression (EXPRESSIONS) or a {shape: weight} dictionary
##   face.speak("orren_meet_01")          # res://assets/audio/vo/orren_meet_01.lip.json (tools/charbuilder/lipsync.py)
##   face.look_at_point(world_position)   # the eyes hold it, with small darts; null = straight ahead
##
## The lower teeth and tongue ride the Jaw bone: its angle each frame is the sum of the active shapes' own jaw opening
## (`jaw_deg` in the manifest, measured from the chin's travel in each shape when the character was built).
const VO := "res://assets/audio/vo/"
const EXPRESSIONS := {
	"neutral": {},
	"warm": {"mouthSmileLeft": 0.38, "mouthSmileRight": 0.38, "cheekSquintLeft": 0.3, "cheekSquintRight": 0.3, "eyeSquintLeft": 0.18, "eyeSquintRight": 0.18},
	"laugh": {"mouthSmileLeft": 0.85, "mouthSmileRight": 0.85, "cheekSquintLeft": 0.7, "cheekSquintRight": 0.7, "eyeSquintLeft": 0.45, "eyeSquintRight": 0.45, "jawOpen": 0.16, "browOuterUpLeft": 0.2, "browOuterUpRight": 0.2},
	"stern": {"browDownLeft": 0.55, "browDownRight": 0.55, "mouthPressLeft": 0.4, "mouthPressRight": 0.4, "eyeSquintLeft": 0.2, "eyeSquintRight": 0.2},
	"cold": {"browDownLeft": 0.3, "browDownRight": 0.3, "mouthFrownLeft": 0.2, "mouthFrownRight": 0.2, "mouthPressLeft": 0.3, "mouthPressRight": 0.3, "eyeSquintLeft": 0.12, "eyeSquintRight": 0.12},
	"concern": {"browInnerUp": 0.65, "mouthFrownLeft": 0.25, "mouthFrownRight": 0.25},
	"tired": {"eyeBlinkLeft": 0.2, "eyeBlinkRight": 0.2, "browInnerUp": 0.25, "mouthFrownLeft": 0.15, "mouthFrownRight": 0.15},
	"surprise": {"browInnerUp": 0.6, "browOuterUpLeft": 0.6, "browOuterUpRight": 0.6, "eyeWideLeft": 0.6, "eyeWideRight": 0.6, "jawOpen": 0.12},
	"resolve": {"browDownLeft": 0.35, "browDownRight": 0.35, "eyeSquintLeft": 0.15, "eyeSquintRight": 0.15, "mouthPressLeft": 0.25, "mouthPressRight": 0.25},
}
const VISEME_GAIN := 0.9
const CUE_BLEND := 0.07            # seconds a mouth shape takes to give way to the next
const EYE_YAW := 0.5               # radians the eyes may turn
const EYE_PITCH := 0.32

var blink_on := true
var saccades_on := true
var talk_brows := 0.5              # how much the brows lift with stressed syllables
var speaking := false

var _cm: CharModel
var _skel: Skeleton3D
var _targets: Array = []           # [MeshInstance3D, {shape: index}]
var _jaw_deg := {}
var _bone := {}                    # Jaw, LeftEye, RightEye, Head -> index
var _w := {}                       # shape -> weight shown
var _expr := {}                    # shape -> weight wanted by the expression
var _expr_rate := 4.0
var _blink_t := 0.0
var _blink_next := 2.0
var _blink_len := 0.16
var _blink_twice := false
var _sacc := Vector2.ZERO
var _sacc_to := Vector2.ZERO
var _sacc_next := 0.6
var _gaze := Vector2.ZERO
var _look: Variant = null
var _cues: Array = []              # [[t, shape], ...] sorted; shape "" = closed
var _stress: Array = []            # times of stressed vowels
var _lip_t := 0.0
var _lip_len := 0.0
var _rng := RandomNumberGenerator.new()
var _t := 0.0

func setup(cm: CharModel) -> void:
	_cm = cm
	_skel = cm.skel
	process_priority = 20
	_rng.seed = hash(cm.id)
	_jaw_deg = cm.info.get("jaw_deg", {})
	for n: String in cm.meshes:
		var mi: MeshInstance3D = cm.meshes[n]
		if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
			continue
		var map := {}
		for i in mi.mesh.get_blend_shape_count():
			map[String(mi.mesh.get_blend_shape_name(i))] = i
		_targets.append([mi, map])
	for i in _skel.get_bone_count():
		var bn := _skel.get_bone_name(i)
		for want: String in ["Jaw", "LeftEye", "RightEye", "Head"]:
			if bn.ends_with(want) and (want != "Head" or not bn.contains("Top")):
				_bone[want] = i

func has_shapes() -> bool:
	return not _targets.is_empty()

## A named expression, or {shape: weight}. `blend` seconds to get there.
func express(e: Variant, blend := 0.35) -> void:
	_expr = (EXPRESSIONS.get(e, {}) if e is String else e).duplicate()
	_expr_rate = 1.0 / maxf(blend, 0.01)

func look_at_point(p: Variant) -> void:
	_look = p

## Plays a line's mouth shapes from now. Returns false when the line has no cue file (the mouth then stays shut).
func speak(line_id: String) -> bool:
	var d := load_cues(line_id)
	if d.is_empty():
		return false
	play_cues(d)
	return true

static func load_cues(line_id: String) -> Dictionary:
	var p := VO + line_id + ".lip.json"
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}

func play_cues(d: Dictionary) -> void:
	_cues = d.get("cues", [])
	_stress = d.get("stress", [])
	_lip_len = float(d.get("duration", 0.0))
	_lip_t = 0.0
	speaking = not _cues.is_empty()

func stop_speaking() -> void:
	speaking = false
	_cues = []

func lip_time() -> float:
	return _lip_t

func _process(delta: float) -> void:
	if _skel == null:
		return
	_t += delta
	var want := {}
	for k: String in _expr:
		want[k] = float(_expr[k])
	# ---- lip sync: each cue holds from its time to the next, cross-faded over CUE_BLEND
	if speaking:
		_lip_t += delta
		if _lip_t > _lip_len + 0.25:
			speaking = false
		for i in _cues.size():
			var t0: float = _cues[i][0]
			var t1: float = _cues[i + 1][0] if i + 1 < _cues.size() else _lip_len
			if _lip_t < t0 - CUE_BLEND or _lip_t > t1 + CUE_BLEND:
				continue
			var shape := str(_cues[i][1])
			if shape == "":
				continue
			var a := smoothstep(t0 - CUE_BLEND, t0 + CUE_BLEND, _lip_t) * (1.0 - smoothstep(t1 - CUE_BLEND, t1 + CUE_BLEND, _lip_t))
			var gain: float = float(_cues[i][2]) if _cues[i].size() > 2 else 1.0
			want[shape] = maxf(float(want.get(shape, 0.0)), a * VISEME_GAIN * gain)
		# a smile narrows while the mouth is busy with a word
		for s: String in ["mouthSmileLeft", "mouthSmileRight", "mouthPressLeft", "mouthPressRight"]:
			if want.has(s):
				want[s] = float(want[s]) * 0.6
		if talk_brows > 0.0:
			for st: Variant in _stress:
				var dt := _lip_t - float(st)
				if dt > -0.08 and dt < 0.3:
					var b := talk_brows * smoothstep(-0.08, 0.04, dt) * (1.0 - smoothstep(0.08, 0.3, dt)) * 0.35
					want["browOuterUpLeft"] = float(want.get("browOuterUpLeft", 0.0)) + b
					want["browOuterUpRight"] = float(want.get("browOuterUpRight", 0.0)) + b
					want["browInnerUp"] = float(want.get("browInnerUp", 0.0)) + b * 0.6
	# ---- blink
	var blink := 0.0
	if blink_on:
		_blink_t += delta
		if _blink_t >= _blink_next:
			var u := (_blink_t - _blink_next) / _blink_len
			blink = sin(clampf(u, 0.0, 1.0) * PI) if u < 1.0 else 0.0
			blink = pow(blink, 0.6)
			if u >= 1.0:
				_blink_t = 0.0
				_blink_twice = not _blink_twice and _rng.randf() < 0.18
				_blink_next = 0.12 if _blink_twice else _rng.randf_range(1.8, 5.5)
				_blink_len = _rng.randf_range(0.13, 0.2)
	want["eyeBlinkLeft"] = clampf(float(want.get("eyeBlinkLeft", 0.0)) + blink, 0.0, 1.0)
	want["eyeBlinkRight"] = clampf(float(want.get("eyeBlinkRight", 0.0)) + blink, 0.0, 1.0)
	# ---- ease and apply
	var jaw := 0.0
	var names := {}
	for k: String in want:
		names[k] = true
	for k: String in _w:
		names[k] = true
	for k: String in names:
		var to: float = float(want.get(k, 0.0))
		var cur: float = float(_w.get(k, 0.0))
		var fast: bool = k.begins_with("viseme") or k.begins_with("eyeBlink")
		cur = to if fast else move_toward(cur, to, delta * _expr_rate)
		_w[k] = cur
		jaw += cur * float(_jaw_deg.get(k, 0.0))
	for tg: Array in _targets:
		var mi: MeshInstance3D = tg[0]
		var map: Dictionary = tg[1]
		for k: String in _w:
			if map.has(k):
				mi.set_blend_shape_value(map[k], _w[k])
	if _bone.has("Jaw"):
		_turn(_bone["Jaw"], Basis(Vector3.RIGHT, deg_to_rad(clampf(jaw, 0.0, 30.0))))
	# ---- eyes
	if saccades_on:
		_sacc_next -= delta
		if _sacc_next <= 0.0:
			_sacc_next = _rng.randf_range(0.35, 2.4) * (0.6 if speaking else 1.0)
			_sacc_to = Vector2(_rng.randf_range(-0.07, 0.07), _rng.randf_range(-0.035, 0.035)) if _rng.randf() < 0.7 else Vector2.ZERO
		_sacc = _sacc.lerp(_sacc_to, minf(1.0, delta * 38.0))          # a dart is over in two or three frames
	var aim := Vector2.ZERO
	if _look is Vector3 and _bone.has("Head") and _bone.has("LeftEye"):
		var hrest := _skel.get_bone_global_rest(_bone["Head"])
		var hcur := _skel.global_transform * _skel.get_bone_global_pose(_bone["Head"])
		var eye_rest := (_skel.get_bone_global_rest(_bone["LeftEye"]).origin + _skel.get_bone_global_rest(_bone["RightEye"]).origin) * 0.5
		var eye_world: Vector3 = hcur * (hrest.affine_inverse() * eye_rest)
		var d: Vector3 = (hcur.basis.orthonormalized() * hrest.basis.orthonormalized().inverse()).inverse() * ((_look as Vector3) - eye_world)
		aim = Vector2(atan2(d.x, d.z), -atan2(d.y, Vector2(d.x, d.z).length()))
	_gaze = _gaze.lerp(aim, minf(1.0, delta * 9.0))
	var g := Vector2(clampf(_gaze.x + _sacc.x, -EYE_YAW, EYE_YAW), clampf(_gaze.y + _sacc.y, -EYE_PITCH, EYE_PITCH))
	for e: String in ["LeftEye", "RightEye"]:
		if _bone.has(e):
			_turn(_bone[e], Basis(Vector3.UP, g.x) * Basis(Vector3.RIGHT, g.y))

## Turns a bone by `r` (skeleton rest space) from its rest, about its own origin.
func _turn(i: int, r: Basis) -> void:
	var g := _skel.get_bone_global_rest(i)
	var parent := _skel.get_bone_parent(i)
	var pg := _skel.get_bone_global_rest(parent) if parent >= 0 else Transform3D.IDENTITY
	var local := pg.affine_inverse() * Transform3D(r * g.basis, g.origin)
	_skel.set_bone_pose_rotation(i, local.basis.get_rotation_quaternion())

func weight(shape: String) -> float:
	return float(_w.get(shape, 0.0))
