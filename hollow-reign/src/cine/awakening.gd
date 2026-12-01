class_name Awakening
extends Node3D
## The awakening chamber (Stage 1 of docs/AAA_STAGES.md; the room is src/world/chamber.gd).
## The chosen knight lies in the stasis cradle. The seal lets go and the cage swings back; Lyra speaks through the
## grille; the knight comes to (head, a first breath, the hands) and gets up the way a body in armour does after
## years (the get-up clip, slowed: onto a side, a hand on the bed, a knee, up). The sword they chose stands in the
## holder beside the cradle, lit; the one interaction is to take it up: the knight walks to it, reaches, closes the
## hand on the grip and draws it up out of the clamps, and from that moment it is in the hand.
## The door will not open. Beside it, in a maintenance housing, something flickers as the knight passes: the
## Witness, dormant. A tap wakes it; it rises out of its cup, speaks, and the door answers to it. Then out, through
## the passage, with the Witness ahead, to the outer doorway (Chamber.EXIT_END): the hand-off to the world.
##
## Taps: the sword, the housing; a tap otherwise moves a line of dialogue on.
## Hand-off (Stage 3): `reached_exit(knight, witness)` fires at Chamber.EXIT_END. With `handoff` true the scene stops
## there and leaves both standing (the caller takes over and calls skip() when it is done with the scene); otherwise
## it emits `finished` at the doorway, which is what the Approach expects today.

signal finished
signal reached_exit(knight: CineActor, witness: WitnessDrone)

const SEAT := Vector3(0, 0, 2.1)       # the foot of the cradle (Prologue: where the forebear sits down; PT03: clear of
                                       # the cage's hoops, which crossed the seated figure at 1.78)
const WALK := FighterRig.ROAD_SPEED   # metres a second
const GETUP := "getup"                # the get-up clip (Explosive, MIT; tools/bake_anims.gd)
const GETUP_RATE := 0.72              # slowed: a body in armour after years
const GETUP_STOOD := 2.85             # seconds into the clip where the knight has come upright (after it: a guard)

var auto := false                # dev captures: the prompts answer themselves
var start_at := ""               # dev captures: "sword" (standing, the ring up), "door" (sword in hand, before the door)
var handoff := false
var arena: Arena
var cam: CineCam
var knight: CineActor
var drone: WitnessDrone
var ui: CanvasLayer
var _veil: ColorRect
var _key: SpotLight3D
var _lyra: OmniLight3D
var _rack: Node3D
var _rack_sword: Node3D          # the knight's own weapon, a copy of what is in their hand, standing in the holder
var _rack_light: SpotLight3D
var _hilt := Vector3.ZERO        # world: the standing sword's grip point
var _hilt_top := Vector3.ZERO    # world: the top of its hilt (the ring is drawn here)
var _prompt: Control
var _prompt_at := Vector3.ZERO
var _over := false
var _clock := 0.0
var _taken := false
var _woke_it := false
var _wlamp: OmniLight3D
var _wlens: StandardMaterial3D
var _flicker := 0.15             # how hard the housing's lamp is trying (0.15 dormant, 1 woken)
# procedural layers over the rig, applied after it each frame (this node's process_priority puts it after the knight)
var _lay := 0.0                  # 0..1: the lying-knight layer (head, chest, hands) is shown
var _lift := 0.0                 # radians: the head lifted off the bed
var _turn := 0.0                 # radians: the head turned toward the voice
var _breath := 0.0               # radians: the chest's first breath
var _curl_r := 0.12
var _curl_l := 0.12
var _look := Vector3.INF         # standing: a point the head turns to
var _look_w := 0.0
var _reach_w := 0.0              # 0..1: the sword hand is placed by IK on `_reach_at`, closed round `_reach_dir`
var _reach_at := Vector3.ZERO
var _reach_dir := Vector3.DOWN
var _reach_curl := -1.0          # <0: leave the fingers to the rig
var _look_drone := false         # the knight's eyes follow the Witness while it talks and moves (Stage 4)
var _try_w := 0.0                # 0..1: the free (left) hand closed on the door's lock bar at `_try_at` (Stage 4)
var _try_at := Vector3.ZERO
var _held := false               # the standing copy rides the hand
var _held_o := Transform3D.IDENTITY
var _held_k := 0.0               # 0..1: from the grip as taken to the rig's own way of holding it
var _lean := 0.0                 # radians: the chest bowed toward what the hand reaches for
var _blade_key: SpotLight3D      # the light along the standing blade's face, while it waits to be taken
var _blade_rim: OmniLight3D      # and the small one behind it

func _ready() -> void:
	process_priority = 100
	arena = Arena.new()
	add_child(arena)
	arena.build("chamber")
	_lyra = arena.get_node("Lyra")
	_rack = arena.get_node("Rack")
	_key = arena.get_node("Key")
	_rack_light = arena.get_node("RackLight")
	_wlamp = arena.get_node("WitnessLamp")
	var lens := arena.get_node_or_null("Housing/HousingLens") as MeshInstance3D
	if lens:
		_wlens = lens.material_override as StandardMaterial3D
	Chamber.lock_door_now(arena)
	choosing = not Game.profile.is_empty() and Game.profile.flags.has("heir_pending")
	_read_dev()
	_cast_knight()
	_lay = 1.0
	_stand_sword()
	_stand_shield()
	_dormant_witness()
	_scene_lights()
	_build_memory()
	cam = CineCam.new()
	add_child(cam)
	# set shots are framed by hand (nothing is pulled in front of them); the walks ride with the knight and keep clear
	# of the machines (CineCam's avoidance, on only while riding). `subject` keeps CineCam's pull-in safe either way.
	cam.subject = knight
	cam.avoid = false
	ui = CanvasLayer.new()
	ui.layer = 40
	add_child(ui)
	_veil = UI.full(ColorRect.new())
	_veil.color = Color(0.01, 0.01, 0.012, 1.0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_veil)
	_key.light_energy = 0.0
	Sfx.ambience("chamber")
	Sfx.music_for("awakening", "", 1.0)      # PT03: the chamber's own cue, heard once from the dark; it ends into the ambience
	_run()

## The knight in the cradle, as the profile has them now. Called again when the one who wakes is changed (PT03).
func _cast_knight() -> void:
	if knight != null:
		knight.free()
	knight = CineActor.knight(self)
	knight.set_armed(false)
	knight.footsteps = true
	knight.position = Chamber.LIE_AT
	knight.rotation.y = PI
	knight.hold(GETUP, 0.0)
	knight.time_scale = 0.0          # held on the clip's first frame: lying on the bed
	if cam:
		cam.subject = knight

# ================================================================ who wakes, and with which blade (PT03)
## A new legacy begins with the story; the heir is chosen here, where they are first seen. Who wakes and their name
## are asked over the figure in the cradle, once the seal has let go and before Lyra speaks to them; the blade is
## asked when the holder lights, with the blade itself standing there. The words are CharacterSelect's (hosted: it
## draws nothing but the column on the left); the picture is this room.
var choosing := false
var _select: CharacterSelect
var _pick := []                  # dev (--pick=f:w_dawnline): what a capture's bot chooses
var _hold_choice := ""           # dev (--hold_choice=body|blade): stay on that question

func _read_dev() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=")
		if kv[0] == "pick" and kv.size() > 1:
			_pick = Array(kv[1].split(":"))
		elif kv[0] == "hold_choice" and kv.size() > 1:
			_hold_choice = kv[1]

## Asks one of the two questions and waits for the answer: [heraldry, body, name, weapon].
func _choose(which: String) -> Array:
	_select = CharacterSelect.new()
	_select.host = self
	_select.only = which
	_select.body = str(Game.profile.get("body", "m"))
	var basic: Array = Db.equipment.basic_swords
	_select.weapon = str(Game.profile.equipped.weapon) if basic.has(str(Game.profile.equipped.weapon)) else str(basic[0])
	_select._held = _select.weapon
	ui.add_child(_select)
	_select.modulate.a = 0.0
	create_tween().tween_property(_select, "modulate:a", 1.0, 0.7).set_delay(0.5 if which == "body" else 0.2)
	select_frame(which, false)
	if auto:
		_auto_choice(which)
	var got: Array = await _select.confirmed
	var panel := _select
	_select = null
	var out := create_tween()
	out.tween_property(panel, "modulate:a", 0.0, 0.4)
	out.tween_callback(panel.queue_free)
	return [got[0], panel.body, got[2], panel.weapon]

## Dev captures: the bot looks at the other choice, comes to its pick, and answers.
func _auto_choice(which: String) -> void:
	var panel := _select
	await _wait(2.6)
	if not is_instance_valid(panel) or panel != _select:
		return
	if which == "body":
		var want: String = str(_pick[0]) if _pick.size() > 0 and str(_pick[0]) != "" else "m"
		if want != panel.body:
			panel.body = want
			select_body(want)
			panel._fill()
	else:
		var basic: Array = Db.equipment.basic_swords
		var to: int = basic.find(Db.canon(str(_pick[1]))) if _pick.size() > 1 else 1
		panel._go(maxi(to, 0))
	await _wait(3.4)
	if is_instance_valid(panel) and panel == _select and _hold_choice != which:
		panel.confirmed.emit(panel.heraldry, panel.body, "")

## The camera for a question. "body": above the cradle's foot on the open side, the whole figure under the lamp,
## right of the words. "blade": from behind the holder, so that the knight who will take it and the blade are in one
## picture: the knight standing in the middle distance, facing us across it, and the blade tall on the right.
func select_frame(which: String, snap: bool) -> void:
	var f := _select_frames(which)
	if snap:
		cam.cut(f[0], f[1], f[2])
	else:
		cam.move(f[0], f[1], 2.2, f[2])
	if which == "blade" and _select_key == null:
		# a key of its own from the camera's side, on the blade and the knight's shoulder
		_select_key = SpotLight3D.new()
		_select_key.light_color = Color("#fff1dc")
		_select_key.light_energy = 3.5
		_select_key.light_specular = 2.0
		_select_key.spot_range = 5.0
		_select_key.spot_angle = 22.0
		_select_key.spot_attenuation = 0.4
		add_child(_select_key)
		_select_key.look_at_from_position(f[0] + Vector3(0, 0.9, 0), f[6])
var _select_key: SpotLight3D

## [camera, look, fov] for a question (and, for the blade, [3..5]: the close frame it goes in to when the blade
## changes, [6]: the middle of the blade).
func _select_frames(which: String) -> Array:
	if which == "body":
		return [Vector3(-1.7, 2.6, 1.5), Vector3(0.3, 0.2, -0.2), 42.0]      # (high enough that the machine at the foot of the bed is under the frame)
	var face := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW))
	var front := face * Vector3(0, 0, 1)
	var side := face * Vector3(1, 0, 0)
	var point: Vector3 = (_rack.get_node("SwordPoint") as Node3D).global_position
	var mid := point.lerp(_hilt_top, 0.55)
	# (from the holder's front, where the room is open: behind it stand the holder's own lamp post and the wall's
	# machines, and a lens there looks at them.) The knight has come to stand at the blade's left hand (_blade_stand):
	# seen past their shoulder in the middle of the picture, the blade to the right of them
	var at := mid + front * 2.75 + side * 0.95 + Vector3(0, 0.5, 0)
	var look := _blade_stand() + Vector3(0, 1.05, 0) - side * 0.05
	return [at, look, 44.0, at.lerp(mid, 0.45) + side * 0.15, mid - side * 0.25, 40.0, mid]

## Where the knight stands while the blade is chosen: a step short of it, at its left.
func _blade_stand() -> Vector3:
	var face := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW))
	return Vector3(_hilt.x, 0, _hilt.z) + face * Vector3(-0.55, 0, 0.8)

## Another of the two lies in the cradle: a pulse of the lamp covers the change.
func select_body(b: String) -> void:
	if b == str(Game.profile.get("body", "m")):
		return
	Game.profile.body = b
	Sfx.play("swell", -16.0, 1.3)
	var pulse := create_tween()
	_veil.color = Color(0.8, 0.9, 1.0, 0.0)
	pulse.tween_property(_veil, "color:a", 0.5, 0.12)
	pulse.tween_callback(func():
		_cast_knight()
		_stand_sword()
		_stand_shield())
	pulse.tween_property(_veil, "color:a", 0.0, 0.55)

## Another blade stands in the holder (and is the one the knight will carry): the camera goes in on it and eases back.
func select_weapon(id: String) -> void:
	Game.profile.equipped.weapon = id        # looked at only: Game.choose_blade writes the choice
	var look: Dictionary = Duel.player_look()
	knight.cfg = look
	knight.set_weapon(str(look.weapon), look)
	knight.set_shield(look.get("shield"))
	knight.set_armed(false)
	_stand_sword()
	_stand_shield()
	Sfx.play("swing", -14.0, 1.3)
	var f := _select_frames("blade")
	var flare := create_tween()
	flare.tween_property(_blade_key, "light_energy", 12.0, 0.15)
	flare.tween_property(_blade_key, "light_energy", 7.0, 0.9)
	if _select_key:
		var flare2 := create_tween()
		flare2.tween_property(_select_key, "light_energy", 8.0, 0.15)
		flare2.tween_property(_select_key, "light_energy", 3.5, 0.9)
	if Game.settings.reduce_motion:
		return
	cam.move(f[3], f[4], 0.7, f[5])
	var mine := id
	get_tree().create_timer(1.5).timeout.connect(func():
		if _select != null and _select.weapon == mine and not _taken:
			cam.move(f[0], f[1], 1.8, f[2]))

## The equipped weapon, point down in the holder: a copy of the very model the knight's hand carries (whatever the
## character select chose, and however it is drawn: gear model or kit model), so the one taken up is the one held.
func _stand_sword() -> void:
	var lit := _blade_key != null and _blade_key.light_energy > 0.0
	for old: Node in [_rack_sword, _blade_key, _blade_rim]:
		if old != null:
			old.free()               # (stood again: another knight, or another blade)
	_rack_sword = knight.weapon_r.duplicate()
	add_child(_rack_sword)
	_rack_sword.top_level = true
	_rack_sword.visible = true
	# how far the blade runs below the grip, from the model itself (+Y is along the blade in the weapon's frame)
	var lo := 0.0
	var hi := 0.0
	var wide := Vector2.ZERO          # the blade's extent across X and across Z: the smaller is through its flat
	for mi: MeshInstance3D in _rack_sword.find_children("*", "MeshInstance3D", true, false):
		var into := (_rack_sword.global_transform.affine_inverse() * mi.global_transform) if mi.is_inside_tree() else _rel(mi, _rack_sword)
		var box := into * mi.get_aabb()
		lo = minf(lo, box.position.y)
		hi = maxf(hi, box.end.y)
		if box.end.y > 0.3:
			wide = Vector2(maxf(wide.x, box.size.x), maxf(wide.y, box.size.z))
	if hi <= 0.05:
		hi = maxf(knight.weapon_len, 0.7)
	var point: Node3D = _rack.get_node("SwordPoint")
	var face := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW))
	# blade down, its flat toward the knight's approach (and the camera that waits there). Which local axis goes
	# through the flat differs between the kit models and the hand-modelled ones: it is measured (Stage 4: the
	# fixed turn left the kit sword edge-on, a thin line in the dark)
	var b := face * Basis(Vector3.FORWARD, PI) * (Basis(Vector3.UP, PI * 0.5) if wide.x < wide.y else Basis())
	_hilt = point.global_position + Vector3(0, hi - 0.03, 0)
	_hilt_top = _hilt + Vector3(0, -lo, 0)
	_rack_sword.global_transform = Transform3D(b, _hilt)
	# Stage 4: the blade has to read at once in the dark room: a narrow light along its face from the cradle's side
	# (the steel catches it), and a small cool light behind it in the frame, so its edges stand off the bronze
	var front := face * Vector3(0, 0, 1)
	var mid := (point.global_position + _hilt) * 0.5
	_blade_key = SpotLight3D.new()
	_blade_key.light_color = Color("#fff1dc")
	_blade_key.light_energy = 0.0
	_blade_key.light_specular = 2.2
	_blade_key.spot_range = 4.0
	_blade_key.spot_angle = 13.0
	_blade_key.spot_attenuation = 0.4
	add_child(_blade_key)
	_blade_key.look_at_from_position(mid + front * 1.35 + face * Vector3(-0.55, 0, 0) + Vector3(0, 1.1, 0), mid)
	_blade_rim = OmniLight3D.new()
	_blade_rim.light_color = Color("#bfe6ff")
	_blade_rim.light_energy = 0.0
	_blade_rim.omni_range = 0.9
	_blade_rim.position = mid - front * 0.22 + Vector3(0, 0.25, 0)
	add_child(_blade_rim)
	if lit:
		_light_blade(0.0)

static func _rel(n: Node3D, up_to: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != up_to:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t

## PT03: three lights the scene brings up where the room's own leave the knight dark (each motivated by something in
## the frame): the walk to the door is lit from the door's lamp side, and at the housing a warm key comes from the
## housing (its lamp, then the woken Witness) onto the face, with a low cool fill off the plating behind.
var _walk_key: SpotLight3D
var _talk_key: SpotLight3D
var _talk_fill: OmniLight3D
var _glow := 0.0                 # 0..1: the woken housing's steady light (its lamp stops failing once the Witness is up)
func _scene_lights() -> void:
	_walk_key = SpotLight3D.new()
	_walk_key.light_color = Color("#ffd6a8")
	_walk_key.light_energy = 0.0
	_walk_key.spot_range = 7.5
	_walk_key.spot_angle = 40.0
	_walk_key.spot_attenuation = 0.8
	_walk_key.light_specular = 0.6
	add_child(_walk_key)
	_walk_key.look_at_from_position(Vector3(1.1, 3.1, Chamber.DOOR_Z + 0.75), Vector3(0.0, 1.1, -3.3))
	var cup := Chamber.housing_cup()
	var inward := -Chamber.bay_dir(Chamber.HOUSING_BAY)
	var side := inward.cross(Vector3.UP)
	var stand := Vector3(cup.x, 0, cup.z) + inward * 0.62 + side * 0.1
	_talk_key = SpotLight3D.new()
	_talk_key.light_color = Color("#ffdcc4")      # (PT03: deeper amber turned the steel to brass in the close shots)
	_talk_key.light_energy = 0.0
	_talk_key.spot_range = 3.4
	_talk_key.spot_angle = 42.0
	_talk_key.spot_attenuation = 0.9
	_talk_key.light_specular = 0.3      # (a broad warm sheen over the coated plate read as clay)
	add_child(_talk_key)
	_talk_key.look_at_from_position(cup + inward * 0.35 + side * 0.65 + Vector3(0, 0.45, 0), stand + Vector3(0, 1.45, 0))
	_talk_fill = OmniLight3D.new()
	_talk_fill.light_color = Color("#9fb4b8")
	_talk_fill.light_energy = 0.0
	_talk_fill.omni_range = 4.5
	_talk_fill.omni_attenuation = 1.3
	_talk_fill.light_specular = 0.1
	_talk_fill.position = stand + inward * 1.6 - side * 0.9 + Vector3(0, 2.2, 0)
	add_child(_talk_fill)

## The Witness lies dark in its cup in the housing, behind the closed lid.
func _dormant_witness() -> void:
	drone = WitnessDrone.new()
	add_child(drone)
	drone.build()
	_small_halo()
	drone.dormant(Chamber.housing_cup() + Vector3(0, -0.05, 0), deg_to_rad(30.0))

# ================================================================ the scene
func _run() -> void:
	if start_at == "getup":
		# dev: the seal already open, straight into the get-up and on to the sword
		Chamber.seal_open_now(arena)
		_veil.color.a = 0.0
		_key.light_energy = 5.0
		Story.stop()
		_lift = 0.28
		_turn = -0.45
		_curl_r = 0.35
		_curl_l = 0.6
		await _wait(0.6)
		_getup_shot()
		await _get_up()
		_rack_light.light_energy = 3.0
		_light_blade(0.0)
		_frame_sword()
		_face_to(_rack.position, 0.9)
		_offer_sword()
		return
	if start_at == "witness":
		# dev: sword in hand, at the housing: the tap that wakes it, and its whole scene
		_stand_now()
		_veil.color.a = 0.0
		_key.light_energy = 3.2
		Story.stop()
		_rack_sword.visible = false
		knight.set_armed(true)
		_hide_shield()
		var cup0 := Chamber.housing_cup()
		var in0 := -Chamber.bay_dir(Chamber.HOUSING_BAY)
		knight.position = Vector3(cup0.x, 0, cup0.z) + in0 * 1.4
		_face_to(cup0, 0.0)
		knight.rotation.y = atan2(-(cup0 - knight.position).x, -(cup0 - knight.position).z)
		_flicker = 1.0
		var ots0 := _over_shoulder(knight.position + Vector3(0, 1.7, 0), cup0, 1.85, -0.8)
		cam.cut(ots0[0], ots0[1], 42.0)
		_offer_witness()
		return
	if start_at == "sword" or start_at == "door":
		_stand_now()
		_rack_light.light_energy = 3.0
		_light_blade(0.0)
		_key.light_energy = 3.2
		_veil.color.a = 0.0
		Story.stop()
		if start_at == "sword":
			_frame_sword()
			_face_to(_rack.position, 0.9)
			_offer_sword()
		else:
			_rack_sword.visible = false
			knight.set_armed(true)
			_hide_shield()
			knight.position = Vector3(0.4, 0, -2.6)
			knight.rotation.y = 0.0
			_to_door()
		return
	# 1. dark; the clamp lamps of the seal, then the oculus lamp comes up on a figure lying in the cradle
	cam.cut(Vector3(-1.35, 0.7, 0.45), Vector3(0.05, 0.22, -0.45), 38.0)
	cam.move(Vector3(-1.25, 0.74, 0.6), Vector3(0.05, 0.24, -0.45), 8.0)
	create_tween().tween_property(_veil, "color:a", 0.0, 2.4)
	create_tween().tween_property(_key, "light_energy", 5.0, 3.2).set_trans(Tween.TRANS_SINE)
	await _wait(2.6)
	if _over:
		return
	# 2. the seal lets go: a thud through the deck, the clamp lamps die, the cage swings back off the bed
	Sfx.play("thump", -4.0, 0.5)
	Sfx.play("rattle", -12.0, 0.55)
	Chamber.release_seal(arena, 2.6)
	_puff(Chamber.CRADLE_AT + Vector3(0, 0.1, 0), 1.2)
	cam.cut(Vector3(1.85, 1.35, 1.9), Vector3(0.0, 0.35, -0.2), 44.0)
	cam.move(Vector3(1.6, 1.15, 1.55), Vector3(0.0, 0.32, -0.25), 4.0)
	await _wait(0.6)
	Sfx.play("swell", -10.0, 0.5)
	await _wait(2.2)
	if _over:
		return
	# PT03: who is it, in the cradle? Asked here, of a new legacy: the figure under the lamp, the seal just gone
	if choosing:
		var who: Array = await _choose("body")
		if _over:
			return
		Game.choose_heir(str(who[1]), str(who[2]))
		await _wait(0.5)
	# 3. "Can you hear me?": a first breath, the fingers, the head comes off the bed toward the voice
	# (from the bed's side at its middle: the opened cage stands up at the head end and would cross a lens there)
	cam.cut(Vector3(-1.3, 0.78, 0.3), Vector3(0.1, 0.25, -0.5), 36.0)
	cam.move(Vector3(-1.2, 0.8, 0.15), Vector3(0.1, 0.28, -0.5), 6.0)
	Story.play("awakening", true)
	knight.breath_hold = 0.6           # the first breaths after years: heard and seen, until the knight is up (Stage 2 API)
	var w := create_tween()
	w.tween_property(self, "_breath", 0.16, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	w.parallel().tween_property(self, "_curl_r", 0.75, 0.5).set_delay(0.5)
	w.tween_property(self, "_breath", 0.05, 1.6).set_trans(Tween.TRANS_SINE)
	w.parallel().tween_property(self, "_curl_l", 0.6, 0.6)
	w.parallel().tween_property(self, "_lift", 0.28, 1.6).set_trans(Tween.TRANS_SINE)
	w.tween_property(self, "_turn", -0.45, 1.4).set_trans(Tween.TRANS_SINE)
	w.parallel().tween_property(self, "_curl_r", 0.35, 1.0)
	await _line(1)
	if _over:
		return
	# 4. "Who are you?" ... "Someone who has been waiting a very long time": the knight gets up
	await _line(2)
	if _over:
		return
	_getup_shot()
	await _get_up()
	if _over:
		return
	await _line(3)
	if _over:
		return
	# 5. "What happened here?": the knight looks for the voice; over the shoulder to the grille
	var grille := Chamber.grille_at()
	_face_to(grille, 1.6)
	_look = grille
	create_tween().tween_property(self, "_look_w", 1.0, 1.2)
	await _line(4)
	if _over:
		return
	var ots := _over_shoulder(knight.position + Vector3(0, 1.7, 0), grille, 1.5, 0.5)
	cam.cut(ots[0], ots[1], 40.0)
	cam.move(ots[0] + (ots[1] - ots[0]).normalized() * 0.3, ots[1], 4.5)
	await _line(5)
	if _over:
		return
	# and the reverse: the face, the grille's light on it
	var face := knight.position + Vector3(0, 1.62, 0)
	var rev := face + (grille - face).normalized() * 1.25 + Vector3(0, -0.05, 0)
	rev += (grille - face).normalized().cross(Vector3.UP) * 0.25
	cam.cut(rev, face, 34.0)
	cam.move(rev + (face - rev).normalized() * 0.15, face, 4.0)
	# "I remember dying here.": the pause before "But" is the forebear's death at the foot of this cradle, for a moment
	if await _wait_line(1.0, 5):
		await _memory_flash(rev, face)
	await _line(6)
	if _over:
		return
	if StoryV2.on():
		await _inherit_v2(grille)
		return
	# 6. "Then it worked": the holder lights; the whole room, the sword in its cradle beside the machine
	Sfx.music_for("awakening", "hub", 2.5)      # (the chamber's cue carries this moment; the hub only where it is missing)
	create_tween().tween_property(_rack_light, "light_energy", 3.0, 1.8).set_trans(Tween.TRANS_SINE)
	_light_blade(1.8)
	Sfx.play("swell", -14.0, 0.7)
	_sword_insert()
	_look = _hilt
	await _story_end()
	if _over:
		return
	_face_to(_rack.position, 1.0)
	_offer_sword()

## story_v2 (CHAPTER1_SCRIPT.md section 10): "Then it worked" is answered. What was inherited and what was not; the
## father in the pod; his last words, delivered; the heir's anger. Only then does the holder light, on "What his sword
## kept, yours carries now." The lines play over this room's existing staging (no pod is in the room yet, no glowing
## core in the pommel, the silences after awakening_12 and _18 are only the lines' own gaps): placeholders for stream D.
func _inherit_v2(grille: Vector3) -> void:
	await _story_end()
	if _over:
		return
	Story.play("awakening_inherit", true)
	await _line_in("awakening_inherit", 2)          # "He was here. All this time.": a look across the room (the pod's bay)
	if _over:
		return
	_look = Chamber.CRADLE_AT + Vector3(2.2, 1.2, -1.2)
	create_tween().tween_property(self, "_look_w", 1.0, 1.0)
	await _line_in("awakening_inherit", 5)          # "He said a fortnight."
	if _over:
		return
	_look = grille
	await _story_end()
	if _over:
		return
	Sfx.music_for("awakening", "hub", 2.5)
	create_tween().tween_property(_rack_light, "light_energy", 3.0, 1.8).set_trans(Tween.TRANS_SINE)
	_light_blade(1.8)
	Sfx.play("swell", -14.0, 0.7)
	_sword_insert()
	_look = _hilt
	Story.play("awakening_carry", true)
	await _story_end()
	if _over:
		return
	_face_to(_rack.position, 1.0)
	_offer_sword()

## Waits until line `i` of scene `id` is on screen (or the scene is over).
func _line_in(id: String, i: int) -> void:
	while not _over and Story.busy:
		var lines: Array = Story.data.scenes[id].lines
		var k := -1
		for n in lines.size():
			if str(Story.data.lines[lines[n]].text) == Story._text.text:
				k = n
		if k >= i:
			return
		await get_tree().process_frame

## The inherited memory (Stage 4, the owner's direction on awakening_06): the first of the house, weathered, sat
## down at the foot of the cradle in the alarm's red light, as the Prologue leaves them. Built hidden with the room
## (the same look Prologue.forebear_look() dresses), seen only in the flash.
var _memory: CineActor
var _memory_red: OmniLight3D
## Where the first of the house knelt: before the block (Prologue._beat_fall's `at_block`).
func _kneel_at() -> Vector3:
	return _rack.position + Vector3(-0.75, 0, 0.6)

func _build_memory() -> void:
	_memory = CineActor.new()
	add_child(_memory)
	_memory.build(Prologue.forebear_look(), false)
	Prologue.weather(_memory)
	# PT03: as the Prologue now leaves them: on one knee at the block, facing the sword they drove into it
	_memory.position = _kneel_at()
	var to_rack := _rack.position - _memory.position
	_memory.rotation.y = atan2(-to_rack.x, -to_rack.z)
	Prologue.kneel(_memory, 0.0)
	_memory.visible = false
	_memory_red = OmniLight3D.new()
	_memory_red.light_color = Color("#ff4a22")
	# (PT03: from in front and above on the sword side, the camera's side, so the figure reads; from behind it was a
	# dark red shape)
	_memory_red.light_energy = 2.6
	_memory_red.omni_range = 6.0
	_memory_red.position = _kneel_at().lerp(_rack.position, 0.5) + Vector3(0.85, 0, 0.53) * 1.4 + Vector3(0, 2.0, 0)
	_memory_red.visible = false
	add_child(_memory_red)

## Waits `t` seconds while line `i` of the scene is still the one showing (false if the scene moved on).
func _wait_line(t: float, i: int) -> bool:
	await _wait(t)
	return not _over and _line_now() == i

## A white flash, under a second of the forebear low and close at the cradle's foot, a flash back to the face.
func _memory_flash(back_at: Vector3, back_to: Vector3) -> void:
	var white: ColorRect = UI.full(ColorRect.new())
	white.color = Color(1.0, 0.95, 0.88, 0.0)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(white)
	Sfx.play("swell", -12.0, 0.45)
	var t := create_tween()
	t.tween_property(white, "color:a", 0.85, 0.09)
	await t.finished
	if _over:
		white.queue_free()
		return
	knight.visible = false
	_memory.visible = true
	_memory_red.visible = true
	# (PT03: from the forebear's sword side; from the other side the shield filled the foreground)
	# (PT03: low, from the side, as the Prologue shows the kneel: the figure in profile, the standing blade before it)
	var pair := _kneel_at().lerp(_rack.position, 0.5)
	var open := Vector3(0.85, 0, 0.53)
	cam.cut(pair + open * 2.6 + Vector3(0, 0.65, 0), pair + Vector3(0, 0.75, 0), 40.0)
	cam.move(pair + open * 2.45 + Vector3(0, 0.63, 0), pair + Vector3(0, 0.73, 0), 1.2)
	Sfx.play("thump", -14.0, 0.45)
	t = create_tween()
	t.tween_property(white, "color:a", 0.12, 0.2)       # (a haze stays over it: it is remembered, not seen)
	t.tween_interval(0.75)
	t.tween_property(white, "color:a", 0.85, 0.09)
	await t.finished
	_memory.visible = false
	_memory_red.visible = false
	knight.visible = true
	cam.cut(back_at, back_to, 34.0)
	cam.move(back_at + (back_to - back_at).normalized() * 0.15, back_to, 3.0)
	t = create_tween()
	t.tween_property(white, "color:a", 0.0, 0.35)
	t.tween_callback(white.queue_free)

## The blade's own lights come up (with the holder's lamp) for the offer, and go down once it is in the hand.
func _light_blade(time: float) -> void:
	if _blade_key == null:
		return
	if time <= 0.0:
		_blade_key.light_energy = 7.0
		_blade_rim.light_energy = 1.4
		return
	create_tween().tween_property(_blade_key, "light_energy", 7.0, time).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(_blade_rim, "light_energy", 1.4, time).set_trans(Tween.TRANS_SINE)

## The shot the sword is offered in: over the knight's shoulder to the holder, close enough that the blade is the
## brightest line in the picture (Stage 4: from further back it read as a thin dark line in the dark room).
## PT03: first, close on the sword itself as its light comes up (the blade the full height of the frame, the
## steel catching the key), then a slow pull back to the shot it is offered in.
func _sword_insert() -> void:
	var f := _sword_frames()
	cam.cut(f[0], f[1], 36.0)
	cam.move(f[0] + (f[1] - f[0]).normalized() * 0.18 + Vector3(0, 0.05, 0), f[1] + Vector3(0, 0.04, 0), 3.2)
	await _wait(3.0)
	if not _over and not _taken and _select == null:
		cam.move(f[2], f[3], 3.0, 50.0)

## The sword offered: from in front of the holder, a little to the cradle's side, the whole blade and its hilt in the
## middle of the picture with the room behind (PT03: over the knight's shoulder the back filled a third of the frame
## and the sword was a small line 5 m off).
func _frame_sword() -> void:
	var f := _sword_frames()
	cam.cut(f[2], f[3], 50.0)
	cam.move(f[2] + (f[3] - f[2]).normalized() * 0.15, f[3], 6.0)

## [insert camera, insert look, offer camera, offer look]
func _sword_frames() -> Array:
	var face := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW))
	var front := face * Vector3(0, 0, 1)
	var side := face * Vector3(1, 0, 0)
	var point: Vector3 = (_rack.get_node("SwordPoint") as Node3D).global_position
	var mid := point.lerp(_hilt_top, 0.6)
	return [mid + front * 1.35 - side * 0.3 + Vector3(0, 0.12, 0), mid,
		mid + front * 1.7 + side * 0.5 + Vector3(0, 0.22, 0), mid + Vector3(0, 0.12, 0)]      # (the knight stands off to its left;
		# far enough that the point and the ring over the hilt are both in the frame: tests/touch.gd)

## The shot the knight gets up in.
func _getup_shot() -> void:
	cam.cut(Vector3(2.2, 1.25, 2.45), Vector3(0.0, 0.75, -0.1), 44.0)
	cam.move(Vector3(2.3, 1.55, 2.9), Vector3(0.0, 1.15, 0.0), 6.0)

## Gets up out of the cradle on the get-up clip, slowed; the lying layer hands over to it as it starts.
func _get_up() -> void:
	var tw := create_tween()
	tw.tween_property(self, "_lay", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
	knight.time_scale = GETUP_RATE
	knight._ta = 0.0
	Sfx.play("rustle", -6.0, 0.8)
	Sfx.play("armor", -10.0, 0.8)
	var t := 0.0
	var rattled := false
	while not _over and knight._ta < GETUP_STOOD:
		await get_tree().process_frame
		t += get_process_delta_time()
		if not rattled and knight._ta > 2.0:
			rattled = true
			Sfx.play("armor", -9.0, 0.9)
	if _over:
		return
	# standing. PT03: the clip's last second is a fighter's guard (arms up as if holding sword and shield) and the
	# hand-over to the rig's stance was a quick snap from it; now the clip is held where the body has just come
	# upright and eased into the relaxed standing loop, which settles before the rig's own stance takes over
	knight.time_scale = 1.0
	knight.hold("idle", 1.2)
	var e := 0.0
	while not _over and e < 1.2:
		knight._ta = GETUP_STOOD
		await get_tree().process_frame
		e += get_process_delta_time()
	create_tween().tween_property(knight, "breath_hold", 0.25, 2.0)
	await _wait(0.4)
	knight.release(1.4)
	get_tree().create_timer(2.5).timeout.connect(func(): knight.breath_hold = -1.0)

## Straight to standing at the foot of the bed (dev starts).
func _stand_now() -> void:
	knight.release(0.0)
	knight._w = 0.0
	knight.time_scale = 1.0
	knight.position = Chamber.LIE_AT * Vector3(1, 0, 1)
	_lay = 0.0
	Chamber.seal_open_now(arena)

# ---------------------------------------------------------------- the sword
func _offer_sword() -> void:
	if choosing:
		# PT03: which blade was left in the holder for them. The knight goes to it and stands at its left hand; the
		# answer is the taking of it
		await _walk_to(_blade_stand())
		knight.walking = false
		if _over:
			return
		_face_to(Vector3(_hilt.x, 0, _hilt.z), 0.6)
		var blade: Array = await _choose("blade")
		if _over:
			return
		Game.choose_blade(str(blade[3]))
		choosing = false
		if _select_key:
			_select_key.queue_free()
			_select_key = null
		_take_sword()
		return
	_prompt = _Hotspot.new()
	_prompt.label = "TAKE UP YOUR SWORD" if not knight.dual else "TAKE UP YOUR BLADES"
	_prompt_at = _hilt_top + Vector3(0, 0.06, 0)
	ui.add_child(_prompt)
	ui.move_child(_prompt, 0)
	_prompt.modulate.a = 0.0
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.5)
	_prompt.pressed.connect(_take_sword)
	if auto:
		await _wait(1.6)
		_take_sword()

func _drop_prompt() -> void:
	if _prompt:
		var p := _prompt
		_prompt = null
		var tw := create_tween()
		tw.tween_property(p, "modulate:a", 0.0, 0.25)
		tw.tween_callback(p.queue_free)

func _take_sword() -> void:
	if _taken or _over:
		return
	_taken = true
	Sfx.play("ui_confirm", -4.0)
	_drop_prompt()
	# the knight walks to it; the camera waits low beside the holder, looking across the hilt
	var face := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW))
	var front := face * Vector3(0, 0, 1)
	var side := face * Vector3(1, 0, 0)
	var spot: Vector3 = Vector3(_hilt.x, 0, _hilt.z) + front * 0.5 + side * 0.12
	# (PT03: the walk from well off to the side, so the knight never passes the lens; it waited beside the holder
	# before and the knight's back and hip filled the frame through the reach)
	var wide: Vector3 = Vector3(_hilt.x, 1.5, _hilt.z) + side * 2.2 + front * 1.4
	cam.cut(wide, knight.position.lerp(spot, 0.4) + Vector3(0, 1.1, 0), 44.0)
	cam.move(wide - side * 0.25, spot.lerp(_hilt, 0.3) + Vector3(0, 1.05, 0), 3.0)
	_look_w = 0.0
	await _walk_to(spot)
	if _over:
		return
	knight.walking = false
	_face_to(_rack.position, 0.5)
	_look = _hilt
	_look_w = 0.8
	# the reach: from the knight's free side, a little ahead, the face and the reaching arm across the body to the hilt
	var reach_cam: Vector3 = Vector3(_hilt.x, 1.55, _hilt.z) - side * 1.55 + front * 0.05
	var reach_look: Vector3 = _hilt.lerp(spot + Vector3(0, 1.5, 0), 0.62)
	cam.cut(reach_cam, reach_look, 42.0)
	cam.move(reach_cam + (reach_look - reach_cam).normalized() * 0.15, reach_look, 3.0)
	await _wait(0.45)
	if _over:
		return
	# PT03: the reach is a real motion under the hand (the pick-up clip, slowed: the weight goes onto the near foot,
	# the shoulder drops, the body turns to it), with the hand drawn onto the grip by IK as it comes down; before, the
	# arm alone was swung there on IK over a still body and it read as stiff
	knight.hold(PICK, 0.45)
	knight.time_scale = PICK_RATE
	_reach_at = _hilt
	_reach_dir = _rack_sword.global_transform.basis.y.normalized()
	_reach_curl = 0.15
	var r := create_tween()
	r.tween_property(self, "_reach_w", 1.0, PICK_REACH).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.2)
	r.parallel().tween_property(self, "_lean", 0.07, PICK_REACH).set_trans(Tween.TRANS_SINE).set_delay(0.2)
	r.tween_property(self, "_reach_curl", 1.0, 0.25)
	await r.finished
	if _over:
		return
	# the grip: from here the blade is in the hand
	_held = true
	_held_o = _hand_xf().affine_inverse() * _rack_sword.global_transform
	create_tween().tween_property(_blade_key, "light_energy", 1.5, 1.2)
	create_tween().tween_property(_blade_rim, "light_energy", 0.0, 1.2)
	knight.set_armed(true)
	knight.weapon_r.visible = false
	_hide_shield()
	Sfx.play("rattle", -9.0, 0.8)
	Chamber.open_clamps(arena, 0.4)
	Sfx.play("thump", -12.0, 0.9)
	await _wait(0.3)
	if _over:
		return
	# drawn up out of the holder: the camera low and in front, the light on the blade; the body comes up out of the clip
	knight.time_scale = 1.0
	knight.release(1.1)
	Sfx.play("draw", -4.0, 0.9)
	var up := create_tween()
	up.tween_property(self, "_reach_at", _hilt + Vector3(0, 0.26, 0) + front * 0.16, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(self, "_lean", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	# (from beside the holder, low, looking up past the blade at the knight's face: the holder's frame behind it)
	# (the reach's camera comes down and in as the blade rises: no cut between two near-identical angles)
	var low := Vector3(_hilt.x, 0, _hilt.z) - front * 0.15 - side * 1.0 + Vector3(0, 0.85, 0)
	cam.move(low, knight.position + Vector3(0, 1.45, 0), 1.3, 38.0)
	get_tree().create_timer(1.3).timeout.connect(func(): if not _over and not _held_k > 0.0: cam.move(low + front * 0.2 + Vector3(0, 0.08, 0), knight.position + Vector3(0, 1.5, 0), 2.0))
	var flare := create_tween()
	flare.tween_property(_rack_light, "light_energy", 6.0, 0.5)
	flare.tween_property(_rack_light, "light_energy", 1.2, 1.6)
	await up.finished
	if _over:
		return
	await _wait(0.4)
	# the hand comes back to the knight's own carry, the blade with it, and settles into the rig's hold
	var back := create_tween()
	back.tween_property(self, "_reach_w", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.parallel().tween_property(self, "_held_k", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await back.finished
	if _over:
		return
	_held = false
	_reach_curl = -1.0
	_rack_sword.visible = false
	knight.weapon_r.visible = true
	_look_w = 0.0
	_to_door()

# ---------------------------------------------------------------- the shield (PT03)
## The knight's own shield (a copy of the one the rig carries, as the sword is) hangs on the stand right of the door
## (Chamber "ShieldHook"). It is taken up once the door is open, on the way out (the free hand is needed on the lock
## bar before that), so it never appears or disappears on the arm: the courtyard outside picks the knight up
## carrying it. (Dual blades: the second blade is not on the stand; it is simply in the hand when the
## first is taken, as before.)
var _shield_copy: Node3D
var _shield_held := false
var _shield_o := Transform3D.IDENTITY
var _shield_k := 0.0
var _try_dir := Vector3.RIGHT
const PICK := "pickup_table"     # the reach for the sword (UAL 1 PickUp_Table)
const PICK_RATE := 0.5
const PICK_REACH := 0.85         # seconds until the hand is on the grip
const TAKE := "interact"         # the reach for the shield (UAL 1 Interact: the free arm out at chest height)

func _stand_shield() -> void:
	if _shield_copy != null:
		_shield_copy.free()
		_shield_copy = null
	if knight.shield == null or knight.dual:
		return
	var hook := arena.get_node_or_null("ShieldHook") as Node3D
	if hook == null:
		return
	_shield_copy = knight.shield.duplicate()
	add_child(_shield_copy)
	_shield_copy.top_level = true
	_shield_copy.visible = true
	var h := hook.global_transform
	var sc := knight.shield.global_transform.basis.get_scale()
	var b := h.basis.orthonormalized() * Basis(Vector3.UP, PI)
	# (hung from its top on the hook: the foot of the board stands a little off the post)
	b = Basis(b.x, -0.12) * b
	var sh_c: Vector3 = knight.get("_sh_c")
	_shield_copy.global_transform = Transform3D(b * Basis.from_scale(sc), h.origin - b * (sh_c * sc))

## Where the knight stands to take the shield, and the stand's face (world).
func _shield_place() -> Array:
	var hook := arena.get_node("ShieldHook") as Node3D
	var f := hook.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var at := hook.global_position
	return [Vector3(at.x, 0, at.z) + f * 0.62 + f.cross(Vector3.UP) * 0.08, at, f]

func _take_shield() -> void:
	if _shield_copy == null or not _shield_copy.visible:
		return
	var pl := _shield_place()
	var stand_at: Vector3 = pl[0]
	var hook_at: Vector3 = pl[1]
	var f: Vector3 = pl[2]
	# from beside the stand, a little in front of where the knight stops: the face, the shield on its hook beside it
	var g := f.cross(Vector3.UP)
	# (f runs out of the shield's face toward where the knight will stand; less of it than the knight's 0.62 is in
	# front of them. The door's jamb stands on the other side.)
	# (PT03 QC: from 1.85 m to the side the board hung edge-on and read as a copper rail; the knight's reach went to
	# nothing anyone could see. Round to the front quarter: the shield's face, and the knight in three-quarter)
	var cam_at := hook_at - g * 1.35 + f * 1.35 + Vector3(0, 0.3, 0)
	var cam_look := hook_at.lerp(stand_at + Vector3(0, 1.5, 0), 0.45)
	# (the room's light is behind the knight here: the fill comes round to the lens's side for this)
	_talk_fill.position = stand_at - g * 1.0 + f * 0.3 + Vector3(0, 2.1, 0)
	create_tween().tween_property(_talk_fill, "light_energy", 1.1, 0.8)
	cam.cut(cam_at, cam_look, 42.0)
	cam.move(cam_at + (cam_look - cam_at).normalized() * 0.25, cam_look, 5.0)
	_look_drone = false
	_look = hook_at
	_look_w = 0.7
	await _walk_to(stand_at, 0.5)
	if _over:
		return
	knight.walking = false
	_face_to(hook_at, 0.45)
	await _wait(0.35)
	if _over:
		return
	# the free hand goes out to the shield's near rim; the body follows the reach (the interact clip, slowed)
	var sb := _shield_copy.global_transform.basis.orthonormalized()
	var sh_c: Vector3 = knight.get("_sh_c")
	var centre := _shield_copy.global_transform * sh_c
	var hw: float = knight.get("_sh_hw")
	var left_sh: Vector3 = knight.global_position + knight.global_basis.x * -0.2 + Vector3(0, 1.45, 0)
	var rim := centre + sb.x * (hw - 0.04)
	if (centre - sb.x * (hw - 0.04)).distance_to(left_sh) < rim.distance_to(left_sh):
		rim = centre - sb.x * (hw - 0.04)
	_try_at = rim
	_try_dir = sb.y
	knight.hold(TAKE, 0.4)
	knight._ta = 0.25
	knight.time_scale = 0.8
	var r := create_tween()
	r.tween_property(self, "_try_w", 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.2)
	await r.finished
	if _over:
		return
	knight.time_scale = 1.0
	_shield_held = true
	_shield_o = _hand_xf("Left").affine_inverse() * _shield_copy.global_transform
	Sfx.play("shield_scrape", -10.0, 0.9)
	# lifted off the hook and in toward the body, then onto the arm the way the knight carries it
	var lift := create_tween()
	lift.tween_property(self, "_try_at", _try_at + Vector3(0, 0.1, 0) - f * 0.05, 0.35).set_trans(Tween.TRANS_SINE)
	lift.tween_property(self, "_try_at", _try_at + Vector3(0, 0.02, 0) + f * 0.22, 0.4).set_trans(Tween.TRANS_SINE)
	await lift.finished
	if _over:
		return
	knight.release(0.9)
	var on := create_tween()
	on.tween_property(self, "_try_w", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	on.parallel().tween_property(self, "_shield_k", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	_shield_held = false
	_shield_copy.visible = false
	knight.shield.visible = true
	Sfx.play("armor", -12.0, 1.0)
	_look_w = 0.0

## The hand's frame (world): the sword rides it once it is taken.
func _hand_xf(side: String = "Right") -> Transform3D:
	var s := knight.skin
	if s == null:
		return (knight.weapon_r if side == "Right" else knight.weapon_l).global_transform
	return s.skel.global_transform * s.skel.get_bone_global_pose(s.bone[side + "Hand"])

func _hide_shield() -> void:
	# (the knight's own shield shows only once it has been taken off its stand: `_take_shield`)
	if knight.shield:
		knight.shield.visible = false

# ---------------------------------------------------------------- the door, and what is beside it
## To the door, past the housing (its lamp catches as the knight goes by); the door will not open.
func _to_door() -> void:
	var by_housing := Vector3(-0.9, 0, -3.5)
	var at_door := Vector3(0.15, 0, -5.12)     # (Stage 4: close enough to put a hand on the bars)
	# (Stage 4: from beside the door, looking back into the room: the knight comes round the cradle's head toward
	# the lens with the room's light on them; riding behind, the camera went into the machinery by the holder and a
	# third of the picture was black)
	cam.cut(Vector3(1.7, 1.75, -5.0), Vector3(-0.3, 1.2, -2.6), 46.0)
	cam.move(Vector3(1.55, 1.7, -4.8), Vector3(-0.4, 1.3, -3.6), 7.0)
	# round the head of the cradle (its machine and the opened cage), then along the wall toward the door
	create_tween().tween_property(_walk_key, "light_energy", 2.6, 1.5).set_trans(Tween.TRANS_SINE)
	if knight.position.x > 0.8:
		await _walk_to(Vector3(1.45, 0, -2.5))
		if _over:
			return
	await _walk_to(by_housing)
	if _over:
		return
	# it notices: the housing's lamp catches as the knight passes
	create_tween().tween_property(self, "_flicker", 0.55, 0.4)
	Sfx.play("crack", -18.0, 1.6)
	# (the same camera turns with the knight onto the door: from front right, the hand on the bars and the lamp over
	# them in the picture; the old view from behind on the right had the wall racks across the knight)
	cam.move(Vector3(1.65, 1.5, -4.35), Vector3(-0.1, 1.35, Chamber.DOOR_Z + 0.4), 2.2, 44.0)
	await _walk_to(at_door, 0.5)
	if _over:
		return
	knight.walking = false
	cam.let_go()
	cam.avoid = false
	# the door does not answer: the lamp over it stays red, the bars knock in their brackets
	_face_to(Vector3(0.1, 0, Chamber.DOOR_Z), 0.4)
	await _wait(0.5)
	if _over:
		return
	# Stage 4: the knight tries it: the free hand closes on the lower lock bar and hauls at it, twice; it does not give
	_try_at = Vector3(-0.12, 1.02, Chamber.DOOR_Z + 0.47)
	_try_dir = Vector3.RIGHT
	# (PT03: closer, from the knight's free side: the hand on the bar and the bar's bracket fill the lower frame)
	# (from inside the door's left jamb, in front of the knight: the face, the hand on the bar, the bar's run; the lamp
	# over the door lights them. From behind, the back filled the frame and the hand was lost in the dark.)
	var haul := Vector3(-1.12, 1.38, Chamber.DOOR_Z + 0.63)
	var haul_at: Vector3 = _try_at.lerp(knight.position + Vector3(0, 1.55, 0), 0.55)
	cam.cut(haul, haul_at, 50.0)
	cam.move(haul + Vector3(0.05, 0.02, 0.02), haul_at, 3.0)
	var dl := arena.get_node_or_null("DoorLamp") as OmniLight3D
	if dl:
		dl.light_energy = 1.2
		dl.omni_range = 4.0
	var push := create_tween()
	push.tween_property(self, "_try_w", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	push.parallel().tween_property(self, "_lean", 0.1, 0.55).set_trans(Tween.TRANS_SINE)
	push.tween_callback(func():
		Sfx.play("thump", -6.0, 0.7)
		Sfx.play("rattle", -8.0, 0.65)
		_knock_bars()
		_blink_door_lamp())
	push.tween_property(self, "_lean", 0.2, 0.18)
	push.tween_property(self, "_lean", 0.08, 0.35).set_trans(Tween.TRANS_SINE)
	push.tween_callback(func(): Sfx.play("thump", -10.0, 0.75))
	push.tween_property(self, "_lean", 0.2, 0.18)
	push.tween_property(self, "_lean", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	push.parallel().tween_property(self, "_try_w", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	await push.finished
	if _over:
		return
	await _wait(0.3)
	if _over:
		return
	# and in the housing beside it, the light comes and goes, harder
	create_tween().tween_property(self, "_flicker", 1.0, 0.6)
	create_tween().tween_property(_talk_key, "light_energy", 1.2, 1.0)
	create_tween().tween_property(_talk_fill, "light_energy", 0.6, 1.0)
	create_tween().tween_property(_walk_key, "light_energy", 0.8, 1.5)
	var cup := Chamber.housing_cup()
	_face_to(cup, 1.0)
	_look = cup
	_look_w = 1.0
	# (further back and wider than the knight's shoulder: close in, the back filled half the picture)
	var ots := _over_shoulder(knight.position + Vector3(0, 1.7, 0), cup, 1.85, -0.8)
	cam.cut(ots[0], ots[1], 42.0)
	cam.move(ots[0] + (cup - ots[0]).normalized() * 0.35, cup, 4.0)
	Story.play("witness_call", true)
	await _story_end()
	if _over:
		return
	_offer_witness()

func _knock_bars() -> void:
	var bars := arena.get_node_or_null("DoorBars") as Node3D
	if bars:
		var tw := create_tween()
		for i in 3:
			tw.tween_property(bars, "position:z", bars.position.z + 0.025, 0.05)
			tw.tween_property(bars, "position:z", bars.position.z, 0.09)

func _blink_door_lamp() -> void:
	var lamp := arena.get_node_or_null("DoorLampLens") as MeshInstance3D
	var dl := arena.get_node_or_null("DoorLamp") as OmniLight3D
	if lamp == null or dl == null:
		return
	var m := lamp.material_override as StandardMaterial3D
	var tw := create_tween()
	for i in 3:
		tw.tween_property(m, "emission_energy_multiplier", 4.0, 0.08)
		tw.parallel().tween_property(dl, "light_energy", 2.2, 0.08)
		tw.tween_property(m, "emission_energy_multiplier", 1.8, 0.3)
		tw.parallel().tween_property(dl, "light_energy", 1.0, 0.3)

func _offer_witness() -> void:
	_prompt = _Hotspot.new()
	_prompt.label = "WAKE IT"
	_prompt_at = Chamber.housing_cup() + Vector3(0, 0.05, 0)
	ui.add_child(_prompt)
	ui.move_child(_prompt, 0)
	_prompt.modulate.a = 0.0
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.5)
	_prompt.pressed.connect(_wake_witness)
	if auto:
		await _wait(1.6)
		_wake_witness()

func _wake_witness() -> void:
	if _woke_it or _over:
		return
	_woke_it = true
	Sfx.play("ui_confirm", -4.0)
	_drop_prompt()
	_mark_found()
	var cup := Chamber.housing_cup()
	var inward := -Chamber.bay_dir(Chamber.HOUSING_BAY)
	var spot := Vector3(cup.x, 0, cup.z) + inward * 0.62 + inward.cross(Vector3.UP) * 0.1
	await _walk_to(spot)
	if _over:
		return
	knight.walking = false
	_face_to(cup, 0.5)
	# close on the housing, the knight's hand coming into frame
	var side := inward.cross(Vector3.UP)
	# (PT03: from the knight's left, the lit side, with the face in the frame; from the right the knight's back filled
	# the left of the picture as a black mass and the rest was the dark wall)
	# (PT03 playthrough: from cup height a metre off, the knight's chest filled half the picture with the head cut off;
	# now over the lit shoulder at head height: helmet and shoulder in the near third, the housing beyond)
	var kh := knight.position + Vector3(0, 1.62, 0)
	var away := Vector3(kh.x - cup.x, 0, kh.z - cup.z).normalized()
	var close := kh + away * 0.75 + side * 0.62 + Vector3(0, 0.1, 0)
	var close_to := cup.lerp(kh, 0.12) + Vector3(0, 0.1, 0)      # (aimed at the cup itself, the helmet's top was out of the frame)
	cam.cut(close, close_to, 46.0)
	cam.move(close + (close_to - close) * 0.12, close_to, 5.0)
	create_tween().tween_property(_talk_key, "light_energy", 0.7, 0.8)   # (2.6, then 1.3, still washed the plate to cream clay at this range in the PT03 playthroughs)
	# the hand on the lid; it gives, and slides up into the body
	_reach_at = cup + inward * 0.12 + Vector3(0, 0.02, 0)
	_reach_dir = side
	_reach_curl = 0.25
	var r := create_tween()
	r.tween_property(self, "_reach_w", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	r.parallel().tween_property(self, "_lean", 0.08, 0.7)
	await r.finished
	if _over:
		return
	var lid := arena.get_node_or_null("Housing/HousingCover") as Node3D
	if lid:
		create_tween().tween_property(lid, "position:y", lid.position.y + 0.36, 0.9).set_trans(Tween.TRANS_SINE).set_delay(0.15)
	Sfx.play("rattle", -12.0, 1.3)
	Sfx.play("swell", -12.0, 1.2)
	_puff(cup + inward * 0.1, 0.4)
	var back := create_tween()
	back.tween_property(self, "_reach_w", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_delay(0.3)
	back.parallel().tween_property(self, "_lean", 0.0, 0.8).set_delay(0.3)
	await _wait(1.3)
	if _over:
		return
	# it speaks from its cup, lit, before it moves
	var on_line := func(who: String, lid_id: String): _witness_line(who, lid_id)
	Story.line_started.connect(on_line)
	Story.play("witness_chamber", true)
	await _story_end()
	if Story.line_started.is_connected(on_line):
		Story.line_started.disconnect(on_line)
	if _over:
		return
	_open_door()

## What the Witness does on each line of its scene.
func _witness_line(who: String, line_id: String) -> void:
	if _over:
		return
	var cup := Chamber.housing_cup()
	var inward := -Chamber.bay_dir(Chamber.HOUSING_BAY)
	var side := inward.cross(Vector3.UP)
	var head := knight.position + Vector3(0, 1.66, 0)
	match line_id:
		"witness_discovery_02":
			# "Ah. At last.": the seam catches, it lifts a finger's breadth in its cup, its ring turns to the knight
			drone.wake(0.035)
			drone.look_at_point(head)
			_look_drone = true
			create_tween().tween_property(self, "_look_w", 0.9, 0.5)
			_flicker = 0.0
			create_tween().tween_property(self, "_glow", 1.0, 0.6)
			Sfx.play("swell", -12.0, 1.6)
		"witness_discovery_03", "witness_discovery_06":
			# the knight's questions: in profile from the knight's left, a little ahead, the housing's light on the face
			# (from the housing itself the face was against the light and read as black)
			var p := head + side * 1.3 - inward * 0.3 + Vector3(0, -0.05, 0)
			cam.cut(p, head.lerp(cup, 0.25), 36.0)
		"witness_discovery_04", "witness_discovery_05":
			# (from the side away from the knight, who stands a little to the other side of the housing)
			# (PT03: from -0.8 the female knight's hip filled half the picture)
			# (PT03 second pass: aimed at the Witness alone it left the knight's head cut off at the frame's edge; it
			# is aimed between the two, a little back, so the helm and the Witness both sit in the picture)
			var aim := drone.global_position.lerp(head, 0.4) + Vector3(0, 0.05, 0)
			var c2 := cup + inward * 1.0 - side * 1.25 + Vector3(0, 0.3, 0)
			c2 += (c2 - aim).normalized() * 0.35
			cam.cut(c2, aim, 44.0)
			cam.move(c2 + (aim - c2) * 0.08, aim, 5.0)
		"witness_discovery_07":
			# "Lift me down": the knight's hand to the prongs; they open; it comes up and out of the cup
			_reach_at = cup + inward * 0.06
			_reach_dir = side
			_reach_curl = 0.4
			var r := create_tween()
			r.tween_property(self, "_reach_w", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
			r.tween_callback(func():
				_open_prongs()
				Sfx.play("rattle", -12.0, 1.5)
				drone.fly_to(cup + inward * 0.36 + side * 0.4 + Vector3(0, 0.42, 0)))      # out of the cup, up, to the knight's left (the camera's side)
			r.tween_property(self, "_reach_w", 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_delay(0.3)
			var two := cup.lerp(knight.position, 0.5) + side * 1.9 + inward * 0.6 + Vector3(0, 1.45, 0)
			cam.cut(two, cup.lerp(head, 0.5) + Vector3(0, -0.1, 0), 44.0)
			cam.move(two - side * 0.25, cup.lerp(head, 0.5) + Vector3(0, -0.1, 0), 6.0)
		"witness_discovery_08":
			# Lyra: it turns its ring to the grille; the knight's face, past the Witness (PT03: the one two-shot held for
			# half a minute; now the lines that follow it are cut on)
			drone.look_at_point(Chamber.grille_at(), 3.0)
			var dr := drone.global_position
			var to_k := head - dr
			to_k.y = 0.0
			to_k = to_k.normalized()
			var q := dr - to_k * 0.95 + to_k.cross(Vector3.UP) * -0.38 + Vector3(0, 0.02, 0)
			cam.cut(q, head + Vector3(0, -0.04, 0), 34.0)
			cam.move(q + to_k * 0.12, head + Vector3(0, -0.04, 0), 5.0)
		"witness_discovery_09":
			# the Witness, over the knight's shoulder
			drone.look_at_point(head)
			var dr2 := drone.global_position
			var to_d := dr2 - head
			to_d.y = 0.0
			to_d = to_d.normalized()
			# (from just beside the knight's head: the Witness alone in the frame, as the knight sees it)
			var q2 := head + to_d.cross(Vector3.UP) * 0.72 - to_d * 0.2 + Vector3(0, 0.04, 0)
			cam.cut(q2, dr2, 44.0)
			cam.move(q2 + to_d * 0.08, dr2, 4.0)
		"witness_chamber_01":
			# the cradle, and the knight it kept: seen from the cradle's side of the room
			drone.look_at_point(Chamber.CRADLE_AT + Vector3(0, 0.4, 0), 2.2)
			var crad := Chamber.CRADLE_AT + Vector3(0, 0.7, 0)
			# (from out by the cradle, on a long lens: the two of them small at the wall, the thing it watched over)
			var p3 := crad.lerp(head, 0.45) + Vector3(0, 0.55, 0)
			var at3: Vector3 = head.lerp(drone.global_position, 0.5) + Vector3(0, -0.15, 0)
			cam.cut(p3, at3, 30.0)
			cam.move(p3 + (at3 - p3).normalized() * 0.4, at3, 6.0)
		"witness_chamber_02":
			# "This door answers to the old seals": it goes to the lock
			drone.idle()
			drone.fly_to(Vector3(0.0, 1.75, Chamber.DOOR_Z + 0.85))
			# (PT03: the knight kept in the frame, at its edge, watching it go to the lock)
			cam.move(knight.position + Vector3(1.6, 1.5, 1.7), Vector3(-0.1, 1.6, Chamber.DOOR_Z).lerp(head, 0.6), 2.5, 54.0)

func _open_prongs() -> void:
	var pr := arena.get_node_or_null("Housing/HousingClamps") as Node3D
	if pr == null:
		return
	for p: Node3D in pr.get_children():
		var s := -1.0 if p.name.ends_with("L") else 1.0
		create_tween().tween_property(p, "rotation_degrees:y", s * -55.0, 0.35).set_trans(Tween.TRANS_BACK)

## The Witness at the lock: it scans, the bars draw back, the slab rises, the daylight comes in. Then it comes to the
## knight's shoulder, and they go.
func _open_door() -> void:
	drone.look_at_point(Vector3(0, 1.4, Chamber.DOOR_Z + 0.45), 1.4)
	drone.speaking(true)
	await _wait(0.9)
	drone.speaking(false)
	if _over:
		return
	Sfx.play("thump", -5.0, 0.6)
	Sfx.play("rattle", -9.0, 0.7)
	var t := Chamber.open_door(arena, 3.4)
	create_tween().tween_callback(func(): Sfx.play("shield_scrape", -8.0, 0.45)).set_delay(0.9)
	create_tween().tween_callback(func(): Sfx.play("guard_break", -12.0, 0.5)).set_delay(t)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(arena.env, "fog_light_color", Color("#5a5e56"), t)
	tw.tween_property(arena.env, "ambient_light_energy", 1.6, t)
	_face_to(Vector3(0, 0, Chamber.DOOR_Z), 0.9)
	cam.move(knight.position + Vector3(-1.2, 1.25, 2.3), Vector3(0.1, 2.0, Chamber.DOOR_Z), t, 50.0)
	await _wait(t * 0.6)
	if _over:
		return
	# it comes back to the knight, and stays: from here it follows (roams, leads, looks)
	drone.idle()
	drone.attach(knight)
	drone.roam(true)
	drone.tuck(false)
	await _wait(t * 0.4 + 0.3)
	if _over:
		return
	# PT03: the rest of the kit, on the stand by the door, on the way out
	if StoryV2.on():
		Story.play("awakening_shield", true)           # story_v2: "That was his, too."
	await _take_shield()
	if _over:
		return
	_leave()

## The Witness's light is drawn for a figure seen at a distance; in this room's close shots its halo (the manifest's
## 30 cm) covered the knight's shoulder. Here it is drawn at half that: far off, WitnessDrone still keeps it a
## readable size on screen. (A setting of WitnessDrone's own would be better: see docs/AAA_STAGES.md, Stage 4.)
const HALO := 0.15
func _small_halo() -> void:
	var f = drone.get("_flare")
	if f is MeshInstance3D and (f as MeshInstance3D).mesh is QuadMesh:
		((f as MeshInstance3D).mesh as QuadMesh).size = Vector2(HALO, HALO)
		drone.set("_flare_d", HALO)

## Out through the door and down the passage, the Witness ahead; to the outer doorway.
## Stage 4: the passage is shot first from ahead (the knight and the Witness coming toward the lens out of the dark
## room, the daylight on them), then from behind for the last stretch, the framing the Courtyard picks up at the door.
## (Riding behind the whole way the camera sat close on the knight's back in the narrow passage.)
func _leave() -> void:
	_look_drone = false
	_look_w = 0.0
	create_tween().tween_property(_talk_key, "light_energy", 0.0, 1.5)
	create_tween().tween_property(_walk_key, "light_energy", 0.0, 1.5)
	create_tween().tween_property(_talk_fill, "light_energy", 0.0, 1.5)
	Story.play("first_road", true)
	cam.let_go()
	cam.avoid = false
	cam.cut(Vector3(0.5, 1.55, -8.4), Vector3(0.0, 1.45, -4.6), 44.0)
	cam.move(Vector3(0.45, 1.6, -9.6), Vector3(0.0, 1.45, -6.4), maxf(knight.position.distance_to(Vector3(0, 0, -7.2)) / WALK, 1.0))
	for i in Chamber.EXIT_PATH.size():
		var p: Vector3 = Chamber.EXIT_PATH[i]
		var last := i == Chamber.EXIT_PATH.size() - 1
		if last:
			# the last stretch from behind, high enough to clear the frames' sills, far enough to see the doorway
			cam.ride(knight, Vector3(0.35, 2.0, 3.3), Vector3(0.0, 1.4, -3.0))
			cam.avoid = true
			cam.fov = 50.0
		# (PT03: no white veil any more at the doorway when the road does not take over here: the scene ends on the
		# passage's own picture and the caller changes it; see docs/pt03/opening.md for the dissolve asked of main.gd)
		await _walk_to(p, 0.5)
		if _over:
			return
	knight.walking = false
	reached_exit.emit(knight, drone)
	if handoff:
		return
	_end()

## The scene's Witness is the one the profile now carries (a save made after this has found it).
func _mark_found() -> void:
	if Game.profile.is_empty():
		return
	Companion.mark_heard(Companion.discovery_id())          # (sets the profile's witness_found flag)

# ================================================================ helpers
func _face_to(point: Vector3, time: float) -> void:
	var d := point - knight.position
	var yaw := atan2(-d.x, -d.z)
	var from := knight.rotation.y
	create_tween().tween_property(knight, "rotation:y", from + wrapf(yaw - from, -PI, PI), time).set_trans(Tween.TRANS_SINE)

func _walk_to(point: Vector3, turn: float = 0.45) -> void:
	_face_to(point, turn)
	knight.walking = true
	var d := knight.position.distance_to(point)
	var tw := create_tween()
	tw.tween_property(knight, "position", point, d / WALK)
	await tw.finished

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

## [camera, look]: behind and beside `from` (a head), looking at `to`; `side` + is to the right of the line.
func _over_shoulder(from: Vector3, to: Vector3, back: float, side: float) -> Array:
	var d := to - from
	d.y = 0.0
	d = d.normalized()
	var right := d.cross(Vector3.UP)
	return [from - d * back + right * side + Vector3(0, 0.08, 0), to]

## A small cloud of dust off a surface that has just moved.
func _puff(at: Vector3, size: float) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = int(24 * size) + 6
	p.lifetime = 2.2
	p.explosiveness = 0.75
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.6 * size
	p.direction = Vector3(0, 1, 0)
	p.spread = 70.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.35
	p.gravity = Vector3(0, -0.06, 0)
	p.damping_min = 0.4
	p.damping_max = 0.8
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2
	var q := QuadMesh.new()
	q.size = Vector2(0.14, 0.14)
	q.material = Look.particle(Color(0.6, 0.57, 0.5, 0.22), false)
	p.mesh = q
	p.position = at
	add_child(p)
	p.emitting = true
	get_tree().create_timer(3.0).timeout.connect(p.queue_free)

## Which line of the scene being spoken is on screen (-1: none).
func _line_now() -> int:
	if not Story.busy:
		return -1
	var shown: String = Story._text.text
	for id: String in ["awakening", "first_road"]:
		var lines: Array = Story.data.scenes[id].lines
		for i in lines.size():
			if str(Story.data.lines[lines[i]].text) == shown:
				return i
	return -1

func _line(i: int) -> void:
	while not _over and Story.busy and _line_now() < i:
		await get_tree().process_frame

func _story_end() -> void:
	while not _over and Story.busy:
		await get_tree().process_frame

# ================================================================ per frame
func _process(delta: float) -> void:
	_clock += delta
	# the grille brightens while she is speaking
	var speaking: bool = Story.busy and Story.speaker == "lyra"
	_lyra.light_energy = lerpf(_lyra.light_energy, (1.4 + sin(_clock * 9.0) * 0.35) if speaking else 0.12, 1.0 - exp(-delta * 6.0))
	# the housing's failing lamp: it stutters, more when the knight is near or it has been noticed
	if _wlamp:
		var near := clampf(1.0 - knight.global_position.distance_to(Chamber.housing_cup()) / 3.5, 0.0, 1.0)
		var k := maxf(_flicker, near * 0.6) if _flicker > 0.0 else 0.0
		var stutter := 1.0 if fmod(_clock * (3.0 + k * 9.0), 1.0) < 0.35 + 0.3 * sin(_clock * 13.0) else 0.15
		_wlamp.light_energy = k * stutter * 0.6 + _glow * 0.45   # (half a metre from the plate: 0.9 washed it)
		if _wlens:
			_wlens.emission_energy_multiplier = 0.2 + k * stutter * 2.4 + _glow * 1.6
	if _prompt:
		_prompt.visible = not cam.is_position_behind(_prompt_at)
		# kept whole on the screen (PT03: in the sword's close-up the hilt is at the top edge and the ring was half above it)
		var room := _prompt.get_viewport_rect().size - _prompt.size - Vector2(8, 8)
		_prompt.position = (cam.unproject_position(_prompt_at) - _prompt.size * 0.5).clamp(Vector2(8, 8), room.max(Vector2(8, 8)))
	if _look_drone and drone:
		_look = drone.global_position
	_drive_body()

## The layers over the rig's pose: the waking body on the bed, the head turned to what it looks at, the bow and the
## hand placed on what it reaches for, the sword riding the hand.
func _drive_body() -> void:
	var s := knight.skin if knight else null
	if s == null or not s.ok:
		return
	var sk := s.skel
	var xs := sk.global_transform
	if _lay > 0.001:
		var lat := ((xs * _bone_at(s, "RightArm")) - (xs * _bone_at(s, "LeftArm"))).normalized()
		var spine := ((xs * _bone_at(s, "Head")) - (xs * _bone_at(s, "Neck"))).normalized()
		_turn_bone(s, "Spine2", lat, -_breath * _lay)
		_turn_bone(s, "Neck", lat, -_lift * 0.5 * _lay)
		_turn_bone(s, "Head", lat, -_lift * 0.5 * _lay)
		_turn_bone(s, "Head", spine, _turn * _lay)
		s.curl("Right", lerpf(0.12, _curl_r, _lay))
		s.curl("Left", lerpf(0.12, _curl_l, _lay))
	if _look_w > 0.001 and _look != Vector3.INF and _lay <= 0.001:
		var head := xs * _bone_at(s, "Head")
		var fwd := -knight.global_transform.basis.z
		var d := (_look - head)
		var yaw := clampf(wrapf(atan2(-d.x, -d.z) - atan2(-fwd.x, -fwd.z), -PI, PI), -1.0, 1.0) * _look_w
		var pitch := clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.6, 0.45) * _look_w
		var right := fwd.cross(Vector3.UP).normalized()
		_turn_bone(s, "Neck", Vector3.UP, yaw * 0.4)
		_turn_bone(s, "Head", Vector3.UP, yaw * 0.6)
		_turn_bone(s, "Head", right, pitch * 0.7)
	if _lean > 0.001:
		var right2 := (-knight.global_transform.basis.z).cross(Vector3.UP).normalized()
		_turn_bone(s, "Spine1", right2, -_lean * 0.5)
		_turn_bone(s, "Spine2", right2, -_lean * 0.5)
	if _reach_w > 0.001:
		var body := knight.body.global_transform
		var inv := body.affine_inverse()
		var wrist: Vector3 = sk.get_bone_global_pose(s.bone["RightHand"]).origin
		var palm0: Vector3 = s._back * s._palm("Right", wrist)
		var axis0 := s.hand_axis("Right")
		var dir_b := (body.basis.inverse() * _reach_dir).normalized()
		var w := smoothstep(0.0, 1.0, _reach_w)
		var dir := dir_b if axis0 == Vector3.ZERO or axis0.dot(dir_b) < -0.95 else axis0.slerp(dir_b, w).normalized()
		s.grip_at("Right", palm0.lerp(inv * _reach_at, w), dir)
	if _reach_curl >= 0.0:
		s.curl("Right", _reach_curl)
	if _try_w > 0.001:
		var body_l := knight.body.global_transform
		var wrist_l: Vector3 = sk.get_bone_global_pose(s.bone["LeftHand"]).origin
		var palm_l: Vector3 = s._back * s._palm("Left", wrist_l)
		var axis_l := s.hand_axis("Left")
		var bar := (body_l.basis.inverse() * _try_dir).normalized()
		var wl := smoothstep(0.0, 1.0, _try_w)
		s.grip_at("Left", palm_l.lerp(body_l.affine_inverse() * _try_at, wl), bar if axis_l == Vector3.ZERO or axis_l.dot(bar) < -0.95 else axis_l.slerp(bar, wl).normalized())
		s.curl("Left", lerpf(0.12, 0.85, wl))
	if _held:
		var h := _hand_xf()
		var o := _held_o
		if _held_k > 0.0:
			o = _held_o.interpolate_with(h.affine_inverse() * knight.weapon_r.global_transform, smoothstep(0.0, 1.0, _held_k))
		_rack_sword.global_transform = h * o
	if _shield_held and _shield_copy:
		var hl := _hand_xf("Left")
		var ol := _shield_o
		if _shield_k > 0.0:
			ol = _shield_o.interpolate_with(hl.affine_inverse() * knight.shield.global_transform, smoothstep(0.0, 1.0, _shield_k))
		_shield_copy.global_transform = hl * ol

func _bone_at(s: SkinDriver, b: String) -> Vector3:
	return s.skel.get_bone_global_pose(s.bone[b]).origin

## Turns a bone (and so everything it carries) about a world axis.
func _turn_bone(s: SkinDriver, b: String, axis_world: Vector3, ang: float) -> void:
	if absf(ang) < 0.0001 or not s.bone.has(b):
		return
	var i: int = s.bone[b]
	var ax := (s.skel.global_transform.basis.inverse() * axis_world).normalized()
	var g := s.skel.get_bone_global_pose(i)
	s.skel.set_bone_global_pose(i, Transform3D(Basis(ax, ang) * g.basis, g.origin))

## Ends the scene now (tests, dev captures, or the caller after a hand-off).
func skip() -> void:
	if _over:
		return
	Story.stop()
	_mark_found()
	_end()

func _end() -> void:
	if _over:
		return
	_over = true
	finished.emit()

## The one thing to tap: a ring that breathes, and what it does.
class _Hotspot extends Button:
	var label := ""
	var _t := 0.0
	func _init() -> void:
		flat = true
		custom_minimum_size = Vector2(190, 190)
		size = Vector2(190, 190)
		for s: String in ["focus", "hover", "pressed", "normal"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var k := 0.5 + 0.5 * sin(_t * 3.2)
		draw_arc(c, 44.0 + k * 7.0, 0.0, TAU, 48, Color(UI.GOLD, 0.95), 2.5, true)
		draw_arc(c, 60.0 + k * 12.0, 0.0, TAU, 48, Color(UI.GOLD, 0.35 * (1.0 - k)), 1.5, true)
		var f := UI.font("title")
		var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		draw_string_outline(f, Vector2(c.x - w * 0.5, size.y - 6.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, Color(0, 0, 0, 0.9))
		draw_string(f, Vector2(c.x - w * 0.5, size.y - 6.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.BONE)
