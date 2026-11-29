class_name HeirReturn
extends CineScene
## Generation III comes down to the Inheritance Engine. Nobody wakes on the floor this time: the heir walks in through
## the door the second generation left by. The cradle is empty. In the block stands the blade the second of the house
## carried to the throne: the Engine keeps what the house earns, and has called it home (the same item, with every
## record it had; Game.take_fallen_weapon() when it is taken up). Lyra: "I kept all of it. I could not keep them."
## One interaction, as in the Awakening: TAKE UP YOUR SWORD. Then out, into the white of the door, and the Approach.
##
## HeirReturn.Naming is the short step before it: who the last heir is. The line follows the lineage the player chose
## (grandson or granddaughter); only a name is asked.
## Dev: hold_at = "enter" | "sword" | "taken".

const WALK := FighterRig.ROAD_SPEED

var arena: Arena
var knight: CineActor
var _rack: Node3D
var _rack_sword: Node3D
var _rack_light: OmniLight3D
var _lyra: OmniLight3D
var _prompt: Button
var _taken := false

func _ready() -> void:
	begin()
	arena = Arena.new()
	add_child(arena)
	arena.build("chamber")
	arena.env.ambient_light_energy = 1.25
	_lyra = arena.get_node("Lyra")
	_rack = arena.get_node("Rack")
	# the door stands open, as it was left, and the cradle is open and empty (src/world/chamber.gd)
	Chamber.door_open_now(arena)
	Chamber.seal_open_now(arena)
	(arena.get_node("Key") as SpotLight3D).light_energy = 2.4
	knight = CineActor.knight(self)
	knight.set_armed(false)
	if knight.shield and not knight.dual:
		knight.shield.visible = true      # (PT03: the heir walks in with their own shield, as the road showed them)
	knight.footsteps = true
	knight.position = Vector3(0, 0, -9.0)
	knight.rotation.y = PI
	_stand_sword()
	Sfx.ambience("chamber")
	Sfx.music("", 1.5)
	_run()

## The blade that was left, point down in the holder: a copy of the heir's own weapon as their hand will carry it.
func _stand_sword() -> void:
	_rack_sword = knight.weapon_r.duplicate()
	add_child(_rack_sword)
	_rack_sword.top_level = true
	_rack_sword.visible = true
	var hi := 0.0
	var wide := Vector2.ZERO          # extent across X and across Z along the blade: the smaller goes through the flat
	for mi: MeshInstance3D in _rack_sword.find_children("*", "MeshInstance3D", true, false):
		var box := (_rack_sword.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		hi = maxf(hi, box.end.y)
		if box.end.y > 0.3:
			wide = Vector2(maxf(wide.x, box.size.x), maxf(wide.y, box.size.z))
	if hi <= 0.05:
		hi = maxf(knight.weapon_len, 0.7)
	var point: Node3D = _rack.get_node("SwordPoint")
	# its flat toward the room, as the Awakening stands it (measured: the kit and the hand-modelled blades differ)
	var b := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW)) * Basis(Vector3.FORWARD, PI) * (Basis(Vector3.UP, PI * 0.5) if wide.x < wide.y else Basis())
	_rack_sword.global_transform = Transform3D(b, point.global_position + Vector3(0, hi - 0.03, 0))
	_rack_light = OmniLight3D.new()
	_rack_light.light_color = Color("#7fe6d8")
	_rack_light.light_energy = 1.6
	_rack_light.omni_range = 3.4
	_rack_light.position = Vector3(-0.5, 1.5, 0.6)
	_rack.add_child(_rack_light)
	(arena.get_node("RackLight") as SpotLight3D).light_energy = 2.6

func _process(delta: float) -> void:
	super(delta)
	if _lyra:
		var speaking: bool = Story.busy and Story._name.text == "LYRA"
		_lyra.light_energy = lerpf(_lyra.light_energy, (2.2 + sin(_clock * 9.0) * 0.5) if speaking else 0.35, 1.0 - exp(-delta * 6.0))
	if _rack_light and not _taken:
		_rack_light.light_energy = 1.6 + 0.5 * sin(_clock * 2.4)
	if _prompt and cam:
		var p: Vector3 = _rack_sword.global_position + Vector3(0, 0.25, 0)
		_prompt.visible = not cam.is_position_behind(p)
		_prompt.position = cam.unproject_position(p) - _prompt.size * 0.5

func _run() -> void:
	# from inside the room, toward the open door: a figure against the light
	cam.cut(Vector3(1.9, 1.5, 4.9), Vector3(0.0, 1.3, -5.0), 42.0)
	cam.move(Vector3(1.5, 1.45, 4.3), Vector3(0.2, 1.2, -3.0), 9.0)
	cards.fade(0.0, 1.4)
	await walk(knight, Vector3(0, 0, -3.2), WALK).finished
	if _over:
		return
	if _held("enter"):
		return
	# round the head of the cradle (its machine and the opened cage stand between the door and the bed), to its foot
	await walk(knight, Vector3(1.3, 0, -2.2), WALK).finished
	if _over:
		return
	await walk(knight, Vector3(1.2, 0, 1.45), WALK).finished
	if _over:
		return
	face(knight, Vector3(0, 0, 0.0), 0.7)
	# the cradle, with nobody at its foot
	# (PT03: aimed at the cradle alone, the heir stood cut in half at the frame's edge, head out of the top, through
	# the Witness's line; aimed between the two, the heir's head and the empty cradle are both in the picture)
	cam.cut(Vector3(-1.9, 1.35, 3.6), Vector3(0.6, 1.0, 0.72), 40.0)
	cam.move(Vector3(-1.5, 1.4, 3.8), Vector3(0.65, 1.02, 0.6), 8.0)
	if not await _w(1.2):
		return
	if not await _say("gen3_engine"):
		return
	# the block, and what stands in it
	face(knight, _rack.position, 0.8)
	cam.cut(Vector3(-1.25, 1.8, 3.55), Vector3(1.15, 1.0, -0.4), 50.0)
	Sfx.play("levelup", -12.0, 0.7)
	if not await _w(0.9):
		return
	_offer()

func _offer() -> void:
	_prompt = Awakening._Hotspot.new()
	_prompt.label = "TAKE UP YOUR SWORD" if not knight.dual else "TAKE UP YOUR BLADES"
	cards.add_child(_prompt)
	cards.move_child(_prompt, 0)
	_prompt.modulate.a = 0.0
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.5)
	_prompt.pressed.connect(_take)
	if hold_at == "sword":
		cards.veil.color.a = 0.0
		return
	if auto:
		if await _w(1.4):
			_take()

func _take() -> void:
	if _taken or _over:
		return
	_taken = true
	Sfx.play("ui_confirm", -4.0)
	if _prompt:
		_prompt.queue_free()
		_prompt = null
	var front := Basis(Vector3.UP, deg_to_rad(Chamber.HOLDER_YAW)) * Vector3(0, 0, 1)
	var spot: Vector3 = _rack.position + front * 0.75
	cam.move(_rack.position + front * 1.2 + front.cross(Vector3.UP) * -1.3 + Vector3(0, 1.3, 0), _rack.position + Vector3(0, 1.05, 0), 2.6, 44.0)
	await walk(knight, spot, WALK).finished
	if _over:
		return
	face(knight, _rack.position, 0.4)
	if not await _w(0.4):
		return
	# Stage 4: a reach to the hilt at the holder's height, and the blade comes out of it in the hand at the grip
	# (it was swapped into the hand standing still)
	if SkinDriver.has_clip("pickup_table"):
		knight.hold("pickup_table", 0.25)
		if not await _w(0.5):
			return
	# steel in the hand: the very blade, with what was done to it
	take_sword()
	_rack_sword.visible = false
	knight.set_armed(true)
	Chamber.open_clamps(arena, 0.35)
	if SkinDriver.has_clip("pickup_table"):
		get_tree().create_timer(0.35).timeout.connect(func(): if is_instance_valid(knight): knight.release(0.6))
	Sfx.play("swing", -6.0, 0.8)
	Sfx.play("armor", -8.0)
	_rack_light.light_energy = 5.0
	create_tween().tween_property(_rack_light, "light_energy", 0.5, 0.9)
	# (Stage 4: cut, not moved, to the knight's sword side beside the holder: the blade and the face both in the
	# picture; the move from the room side passed close behind the knight's back)
	var side := front.cross(Vector3.UP)
	var three := _rack.position - side * 1.75 + front * 0.2 + Vector3(0, 1.4, 0)
	cam.cut(three, knight.position + Vector3(0, 1.25, 0), 44.0)
	cam.move(three + front * 0.15, knight.position + Vector3(0, 1.3, 0), 2.0)
	if not await _w(1.5):
		return
	if _held("taken"):
		return
	# and out the way they came, the camera behind them
	var out := Vector3(0, 0, -4.6)
	face(knight, Vector3(1.35, 0, -2.4), 0.8)
	if not await _w(0.8):
		return
	# (Stage 4: from the passage, looking back into the room through the open door: the heir comes toward the lens
	# with the daylight of the passage on them and goes past it into the white. Riding behind, the camera sat close
	# on the knight's back in the narrow passage, as it did in the Awakening.)
	cam.cut(Vector3(0.5, 1.6, -6.9), Vector3(0.7, 1.3, -2.4), 42.0)
	var going := (knight.position.distance_to(Vector3(1.35, 0, -2.4)) + 2.2 + 4.8) / WALK
	cam.move(Vector3(0.4, 1.65, -11.6), Vector3(0.1, 1.3, -5.0), going, 46.0)
	await walk(knight, Vector3(1.35, 0, -2.4), WALK).finished
	if _over:
		return
	await walk(knight, out, WALK).finished
	if _over:
		return
	# (PT03: no fade to white here: the scene ends on the passage and the daylight in its doorway; the road picks up
	# from it. See docs/pt03/opening.md for the dissolve asked of main.gd's show_approach.)
	await walk(knight, Vector3(0, 0, -9.4), WALK).finished
	if _over:
		return
	_end()

## The blade is taken up (recorded once: Game.take_fallen_weapon).
func take_sword() -> void:
	if not Game.profile.is_empty() and not Game.fallen_weapon().is_empty():
		Game.take_fallen_weapon()

func _closing() -> void:
	# skipping the scene does not leave the blade in the block: it is the heir's either way
	take_sword()
	if not Game.profile.is_empty():
		Game.profile.flags["gen3_arrived"] = true
		Game.save()
	# (PT03: the veil is no longer turned white here: show_approach dissolves from the frame on screen, and it held a
	# full white frame that cut in hard from the dark passage. CineScene._end blacks the veil just before this; it is
	# cleared again so the dissolve starts from the passage itself, as the Awakening's does, not from black)
	if cards:
		cards.veil.color.a = 0.0


## Who the last heir is: one field, over the family's mark. `named(name)` when it is answered.
class Naming extends Control:
	signal named(heir_name: String)
	var auto := false
	var _field: LineEdit

	func _ready() -> void:
		UI.apply(self)
		UI.full(self)
		var bg: ColorRect = UI.full(ColorRect.new())
		bg.color = Color(0.01, 0.01, 0.012, 1.0)
		add_child(bg)
		var centre: CenterContainer = UI.full(CenterContainer.new())
		add_child(centre)
		var v := VBoxContainer.new()
		v.custom_minimum_size.x = 520
		v.add_theme_constant_override("separation", 8)
		centre.add_child(v)
		var body := str(Game.profile.get("body", "m"))
		var who: Dictionary = Generations.def(3)
		var mark := Emblem.new(120.0, UI.GOLD)
		mark.custom_minimum_size = Vector2(120, 120)
		mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(mark)
		for row: Array in [[str(who.chapter).to_upper(), 30, UI.BONE, "title"],
				["%s of the first of the house. Twenty-four years after the second fell." % str(who.relation[body]), 19, UI.DIM, "body"],
				["Raised on the story of two graves, one of which is empty.", 19, UI.DIM, "body"]]:
			var l := UI.label(str(row[0]), int(row[1]), row[2], str(row[3]))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(l)
		v.add_child(UI.spacer(6))
		var cap := UI.label("A NAME, IF THEY GAVE YOU ONE", 15, UI.GOLD_DIM.lightened(0.3), "head")
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(cap)
		# the same field the first choosing of a knight uses (CharacterSelect): sixteen letters, and it may be left empty
		_field = LineEdit.new()
		_field.placeholder_text = "The Last"
		_field.max_length = 16
		_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_field.custom_minimum_size = Vector2(440, 46)
		_field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(_field)
		v.add_child(UI.spacer(6))
		var go := UI.button("Take up the road", 22, 300)
		go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		go.pressed.connect(answer)
		v.add_child(go)
		_field.text_submitted.connect(func(_t: String): answer())
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.8)
		if auto:
			get_tree().create_timer(1.2).timeout.connect(answer)

	var _answered := false
	func answer() -> void:
		if _answered:
			return
		_answered = true
		named.emit(_field.text.strip_edges())
