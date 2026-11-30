class_name KnightStage
extends RefCounted
## The display stage the armoury and the shop put the knight on: a dark seamless cove behind and under the figure
## (so the gear reads against something plain), a soft pool of light at its feet, and a camera that fits the whole
## knight into one rectangle of the screen and never lets it spill under the panels beside it.
## Drag turns the knight, pinch / wheel / the + and - buttons zoom toward the part being looked at.
## Nothing here touches the save; it only places nodes under the backdrop and moves its camera.

const MOODS := {
	# the armoury: a clean, cool, evenly lit studio
	"studio": {"back_in": Color(0.15, 0.155, 0.17), "back_out": Color(0.018, 0.019, 0.023), "floor_in": Color(0.2, 0.2, 0.215),
		"floor_out": Color(0.012, 0.012, 0.015), "ring": Color(0.72, 0.62, 0.42, 0.55)},
	# the armoury's portrait: all but black, a faint cold bloom behind the shoulders, nothing else to look at
	"armory": {"back_in": Color(0.075, 0.08, 0.095), "back_out": Color(0.008, 0.008, 0.011), "floor_in": Color(0.07, 0.07, 0.08),
		"floor_out": Color(0.006, 0.006, 0.008), "ring": Color(0.72, 0.62, 0.42, 0.0)},
	# the shop: dark and moody, a warm ember glow behind the figure
	"forge": {"back_in": Color(0.17, 0.085, 0.04), "back_out": Color(0.012, 0.008, 0.007), "floor_in": Color(0.16, 0.095, 0.055),
		"floor_out": Color(0.008, 0.006, 0.005), "ring": Color(0.95, 0.55, 0.22, 0.5)},
}
## The air of the stage while it is up (the place's own is given back on leaving). The sanctuary's is a flat warm
## ambient at 1.5 with a near-black sky and warm fog: on the knight's coated plate that read as untextured grey clay
## (docs/pt03/gear.md). Here the ambient is low, so the key and rim give the plate its shape; the reflections come
## from a soft gradient (bright above, dark below), so the metal shows a sheen; and the fog is all but gone.
## `place` scales the place's own lights (its sun, rim and fill, and the backdrop's front-right key): with the display
## key from the front-left they lit the knight evenly from both sides, which is what left no shape on the plate.
const AIR := {
	"studio": {"amb": Color(0.17, 0.18, 0.2), "amb_e": 0.55, "top": Color(0.62, 0.64, 0.68), "hor": Color(0.13, 0.135, 0.15),
		"low": Color(0.015, 0.015, 0.018), "fog": 0.2, "place": 0.2},
	"armory": {"amb": Color(0.15, 0.16, 0.19), "amb_e": 0.34, "top": Color(0.56, 0.58, 0.64), "hor": Color(0.1, 0.105, 0.12),
		"low": Color(0.008, 0.008, 0.011), "fog": 0.1, "place": 0.08},
	"forge": {"amb": Color(0.24, 0.17, 0.12), "amb_e": 0.75, "top": Color(0.5, 0.4, 0.3), "hor": Color(0.2, 0.11, 0.055),
		"low": Color(0.012, 0.008, 0.006), "fog": 0.3, "place": 0.3},
}
const ZOOM_MIN := 0.32            # closest: about a third of the whole-body distance
const ZOOM_MAX := 1.0
const FOV := 36.0

const BACK_SHADER := "shader_type spatial;\nrender_mode unshaded, fog_disabled, shadows_disabled;\nuniform vec4 c_in : source_color;\nuniform vec4 c_out : source_color;\nvarying vec3 wp;\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n\tfloat d = length(vec2(wp.x * 0.55, (wp.y - 1.15) * 0.8));\n\tALBEDO = mix(c_in.rgb, c_out.rgb, smoothstep(0.0, 1.6, d));\n}\n"
const FLOOR_SHADER := "shader_type spatial;\nrender_mode unshaded, fog_disabled, shadows_disabled;\nuniform vec4 c_in : source_color;\nuniform vec4 c_out : source_color;\nuniform vec4 ring : source_color;\nvarying vec3 wp;\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n\tfloat r = length(wp.xz * vec2(1.0, 1.25));\n\tvec3 c = mix(c_in.rgb, c_out.rgb, smoothstep(0.15, 2.4, r));\n\tc *= mix(0.35, 1.0, smoothstep(0.08, 0.42, r));\n\tfloat line = 1.0 - smoothstep(0.0, 0.012, abs(r - 0.78));\n\tc = mix(c, ring.rgb, line * ring.a);\n\t// the far floor fades into the back wall, so there is no horizon line\n\tc = mix(c, c_out.rgb, smoothstep(-0.6, -2.4, wp.z));\n\tALBEDO = c;\n}\n"

var backdrop: Backdrop
var root: Node3D
var zoom := 1.0
var yaw_user := 0.0
var _touches := {}
var _pinch0 := 0.0
var _focus_p := Vector3(0, 0.95, 0)
var _arena_hidden: Array = []
var workshop: Workshop           # the shop's room and Orren (mood "forge"), or null
var _air_keep := {}              # the place's own environment settings, while the stage's are in
var _light_keep: Array = []      # [light, energy] of the place's own lights, dimmed while the stage is up

func _init(bd: Backdrop, mood: String = "studio") -> void:
	backdrop = bd
	var m: Dictionary = MOODS.get(mood, MOODS.studio)
	root = Node3D.new()
	root.name = "KnightStage"
	bd.add_child(root)
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(16, 9)
	back.mesh = q
	back.position = Vector3(0, 3.2, -2.6)
	back.material_override = _mat(BACK_SHADER, m)
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(back)
	if mood == "forge" and not OS.get_cmdline_user_args().has("--noworkshop"):
		# the shop is held in Orren's workshop (src/ui/workshop.gd): the room and the smith stand in place of the cove's
		# back wall; the lit floor under the knight stays
		back.visible = false
		workshop = Workshop.new()
		root.add_child(workshop)
	var fl := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(16, 9)
	fl.mesh = p
	fl.position = Vector3(0, 0.004, 1.9)
	fl.material_override = _mat(FLOOR_SHADER, m)
	fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fl.visible = workshop == null      # (PT03: in the workshop the knight stands on the room's own flags, not on a pool of colour)
	root.add_child(fl)
	# the place's own scenery would stand in front of the cove: it is put away while the stage is up (the light stays)
	if bd.arena:
		for c in bd.arena.get_children():
			if c is GeometryInstance3D and c.visible:
				c.visible = false
				_arena_hidden.append(c)
			elif c is Node3D and not (c is Light3D) and c.visible and not c.find_children("*", "GeometryInstance3D", true, false).is_empty():
				c.visible = false
				_arena_hidden.append(c)
	if bd.props:
		bd.props.visible = false
	_air(AIR.get(mood, AIR.studio))

## The display light (in place of Backdrop.studio, which lit the knight from the front-left with a fill from the
## front-right: the coated plate read as flat grey clay). A key from the side and above, so the plate has a lit side
## and a shadow side; two rims from behind that draw the edges of every plate; a faint cool fill. The rims cast no
## shadow and stay on the lowest preset (they are what keeps the knight from looking untextured there).
##   [position, colour, energy, angle, shadow]; the knight stands at the origin facing the camera (+Z).
const LIGHTS := {
	"studio": [[Vector3(-2.7, 3.3, 1.5), Color("#fff1e0"), 8.0, 32.0, true], [Vector3(2.3, 2.7, -2.5), Color("#cfdcf2"), 13.0, 30.0, false],
		[Vector3(-2.4, 2.3, -2.7), Color("#f2e6d6"), 8.0, 30.0, false], [Vector3(2.2, 1.1, 2.6), Color("#8ea0b8"), 0.35, 0.0, false]],
	# the armoury's portrait: one warm key from the side the piece on show floats on, high; a hard cold rim from behind
	# the far shoulder and a weaker warm one behind the near; almost no fill, so the shadow side stays dark
	"armory": [[Vector3(-3.0, 3.1, 1.9), Color("#ffe9cf"), 11.0, 30.0, true], [Vector3(2.5, 2.9, -2.4), Color("#c4d6f5"), 20.0, 30.0, false],
		[Vector3(-2.3, 2.2, -2.8), Color("#f0dcc0"), 9.0, 30.0, false], [Vector3(2.0, 1.2, 2.6), Color("#8ea0b8"), 0.15, 0.0, false]],
	"forge": [[Vector3(-2.6, 3.2, 1.7), Color("#ffdcae"), 7.5, 32.0, true], [Vector3(-2.2, 2.2, -2.6), Color("#ff9a4a"), 14.0, 32.0, false],
		[Vector3(2.4, 2.6, -2.4), Color("#d8c8b4"), 7.0, 30.0, false], [Vector3(2.2, 1.1, 2.6), Color("#7d8aa0"), 0.3, 0.0, false]],
}
var _lights: Node3D

## Puts the display light for `mood` up (`on`) or takes it down; it goes with the stage on `close`.
func light_up(on: bool, mood: String = "studio") -> void:
	if _lights and is_instance_valid(_lights):
		_lights.queue_free()
	_lights = null
	if not on or root == null:
		return
	_lights = Node3D.new()
	_lights.name = "DisplayLight"
	root.add_child(_lights)
	for d: Array in LIGHTS.get(mood, LIGHTS.studio):
		var l: Light3D
		if float(d[3]) > 0.0:
			var sp := SpotLight3D.new()
			sp.spot_range = 6.5 if bool(d[4]) else 5.5      # reaches the knight, not the workshop's far walls
			sp.spot_angle = float(d[3])
			sp.spot_attenuation = 0.6
			l = sp
		else:
			var om := OmniLight3D.new()
			om.omni_range = 5.0
			l = om
		l.light_color = d[1]
		l.light_energy = float(d[2])
		l.shadow_enabled = bool(d[4])
		_lights.add_child(l)
		l.position = d[0]
		if l is SpotLight3D:
			l.look_at(Vector3(0, 1.05, 0))

## Puts the stage's air in (see AIR), keeping what was there for `close`.
func _air(a: Dictionary) -> void:
	var env: Environment = backdrop.arena.env if backdrop.arena else null
	if env == null:
		return
	for k: String in ["ambient_light_color", "ambient_light_energy", "ambient_light_source", "reflected_light_source", "sky", "fog_density",
			"background_mode", "background_color"]:
		_air_keep[k] = env.get(k)
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = a.top
	sm.sky_horizon_color = a.hor
	sm.sky_curve = 0.3
	sm.ground_horizon_color = (a.hor as Color).darkened(0.5)
	sm.ground_bottom_color = a.low
	sm.ground_curve = 0.06
	sm.sun_angle_max = 0.0
	sm.sun_curve = 0.0
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky = sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	# the gradient is for reflections only: where the room has no wall the screen shows the dark, not the gradient
	env.background_mode = Environment.BG_COLOR
	env.background_color = a.low
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = a.amb
	env.ambient_light_energy = float(a.amb_e)
	env.fog_density = float(_air_keep.fog_density) * float(a.fog)
	var lights: Array = [backdrop.key] if backdrop.key else []
	for c in backdrop.arena.get_children():
		if c is Light3D:
			lights.append(c)
	for l: Light3D in lights:
		_light_keep.append([l, l.light_energy])
		l.light_energy *= float(a.place)

func _air_back() -> void:
	var env: Environment = backdrop.arena.env if backdrop and is_instance_valid(backdrop) and backdrop.arena else null
	if env == null or _air_keep.is_empty():
		return
	for k: String in _air_keep:
		env.set(k, _air_keep[k])
	_air_keep.clear()
	for lk: Array in _light_keep:
		if is_instance_valid(lk[0]):
			(lk[0] as Light3D).light_energy = float(lk[1])
	_light_keep.clear()

func _mat(code: String, m: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = code
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("c_in", m.back_in if code == BACK_SHADER else m.floor_in)
	sm.set_shader_parameter("c_out", m.back_out if code == BACK_SHADER else m.floor_out)
	sm.set_shader_parameter("ring", m.ring)
	return sm

## Takes the stage down and gives the place its scenery back.
func close() -> void:
	_air_back()
	for c in _arena_hidden:
		if is_instance_valid(c):
			c.visible = true
	_arena_hidden.clear()
	if backdrop and is_instance_valid(backdrop) and backdrop.props:
		backdrop.props.visible = true
	if root and is_instance_valid(root):
		root.queue_free()
	root = null

## Height of the top of the knight's head above the floor (world metres).
func knight_top() -> float:
	var r := backdrop.rig
	if r and r.skin and r.skin.bone.has("Head"):
		return (r.body.global_transform * r.skin.point("Head")).y + 0.2
	return 1.95

## World position of a bone of the knight ("" = the middle of the figure; "@blade" the middle of the blade in hand,
## "@shield" the middle of the shield's board).
func bone_point(bone: String) -> Vector3:
	var r := backdrop.rig
	if bone == "@blade" and r and r.weapon_r and r.weapon_r.get_child_count() > 0:
		return r.weapon_r.global_transform * Vector3(0, r.weapon_len * 0.4 / maxf(r.weapon_r.global_transform.basis.get_scale().y, 0.001), 0)
	if bone == "@shield" and r and r.shield and r.shield.get_child_count() > 0:
		return r.shield.global_transform * r._sh_c
	if bone.begins_with("@"):
		bone = "RightHand" if bone == "@blade" else "LeftForeArm"
	if bone != "" and r and r.skin and r.skin.bone.has(bone):
		return r.body.global_transform * r.skin.point(bone)
	return Vector3(0, knight_top() * 0.5, 0)

## Points the camera so the whole knight (feet to crown, with a little air) fills `rect` (canvas pixels of a
## `vs`-sized screen). As the zoom closes in, `bone` is drawn toward the middle of the rect.
func aim(rect: Rect2, vs: Vector2, bone: String, snap: bool) -> void:
	if rect.size.y < 16.0 or rect.size.x < 16.0:
		return
	var top := knight_top()
	var y0 := -0.06
	var y1 := top + 0.1
	# fit the height, and the width too (a blade held out to one side reaches about half the height from the middle)
	var ppm := minf(rect.size.y / (y1 - y0), rect.size.x / ((y1 - y0) * 0.95))
	var t := tan(deg_to_rad(FOV * 0.5))
	var hh_full := vs.y * 0.5 / ppm                     # half the screen's height in metres at the knight
	var d_full := hh_full / t
	var full_mid := Vector3(0, (y0 + y1) * 0.5, 0)
	# where the whole figure's middle sits on screen when fitted: the rect's centre
	var p := bone_point(bone) if bone != "" else full_mid
	var u := clampf((ZOOM_MAX - zoom) / (ZOOM_MAX - ZOOM_MIN), 0.0, 1.0)
	var aim_p := full_mid.lerp(p, u)
	_focus_p = aim_p if snap else _focus_p.lerp(aim_p, 0.5)
	var hh := hh_full * zoom
	var hw := hh * vs.x / vs.y
	var c := rect.get_center()
	var cx := _focus_p.x - (c.x - vs.x * 0.5) * 2.0 * hw / vs.x
	var cy := _focus_p.y + (c.y - vs.y * 0.5) * 2.0 * hh / vs.y
	var d := d_full * zoom
	backdrop.cam_fov = FOV
	backdrop.move_camera(Vector3(cx, cy, _focus_p.z + d), Vector3(cx, cy, _focus_p.z), snap or bool(Game.settings.reduce_motion))

func zoom_by(f: float) -> void:
	zoom = clampf(zoom * f, ZOOM_MIN, ZOOM_MAX)

## Drag turns, two fingers pinch, the wheel and a trackpad pinch zoom. Returns "double" for a double tap, "" otherwise.
func handle(e: InputEvent) -> String:
	if e is InputEventScreenTouch:
		if e.pressed:
			_touches[e.index] = e.position
			if e.double_tap:
				return "double"
		else:
			_touches.erase(e.index)
		_pinch0 = 0.0
	elif e is InputEventScreenDrag:
		_touches[e.index] = e.position
		if _touches.size() >= 2:
			var k: Array = _touches.keys()
			var dist: float = (_touches[k[0]] as Vector2).distance_to(_touches[k[1]])
			if _pinch0 > 0.0 and dist > 1.0:
				zoom_by(_pinch0 / dist)
			_pinch0 = dist
		else:
			turn(e.relative.x * 0.012)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		zoom_by(0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1)
	elif e is InputEventMagnifyGesture:
		zoom_by(1.0 / e.factor)
	return ""

func turn(by: float) -> void:
	yaw_user = wrapf(yaw_user + by, -PI, PI)
	backdrop.turn_knight(by)
