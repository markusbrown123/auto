class_name HeirChoice
extends Node
## "Who returns" (the revised Chapter I, story_v2, unit 1.7 of data/dialogue_v2.json): after the first years the
## player chooses who climbs to the fortress: his son or his daughter, their name (Corran or Elin by default, editable)
## and one of the four blades Orren made, each with its role, finish and Orren's own line. The chosen knight stands
## large on the right, dressed live as the choice changes (the Armory's character preview: the same display stage and
## rig, a finger turns it), with the blade's figures against Hearthsteel's. BEGIN writes the choice through
## Game.choose_heir and Game.choose_blade (which closes `heir_pending`) and emits `finished`.
## A drop-in for CineSequence.make("1.7"): it reaches and marks the unit as that does, and SKIP (or `auto`, for tests
## and captures) answers with the defaults or with `pick`.

signal finished

static var pick := {}                ## tests and dev: what an `auto` run chooses ({"body", "name", "blade"})

const UNIT := "1.7"
const TAP := 81.0                    # 44 points on the smallest phone (as the Armory)
const LEFT_W := 0.5                  # the choices take this part of the width; the knight has the rest
const BODY_LABEL := {"m": "HIS SON", "f": "HIS DAUGHTER"}

var auto := false
var unit: Dictionary = {}
var body := "m"
var heir_name := ""
var blade := ""
var named := false                   # the player typed a name: a change of body no longer replaces it
var backdrop: Backdrop
var stage_view: KnightStage
var done := false

var _layer: CanvasLayer
var _body_btn := {}
var _name: LineEdit
var _cards := {}                     # item id -> Button
var _finish: Label
var _figs: HBoxContainer
var _begin: Button
var _first := true
var _demo: Array = []
var _clock := 0.0

static func make() -> HeirChoice:
	return HeirChoice.new()

## The four blades as the unit gives them: [{name, role, finish, orren, item}].
func blades() -> Array:
	var out: Array = unit.get("blades", [])
	if out.is_empty():
		for id: String in Db.equipment.basic_swords:
			var it: Dictionary = Db.item(id)
			out.append({"name": str(it.get("name", id)), "role": str(it.get("role", "")), "finish": "", "orren": str(it.get("line", "")), "item": id})
	return out

func default_name(b: String) -> String:
	return str(unit.get("names", {"m": "Corran", "f": "Elin"}).get(b, "Corran"))

func _ready() -> void:
	unit = StoryV2.unit(UNIT)
	StoryV2.reach(UNIT)
	body = str(pick.get("body", Game.profile.get("body", "m")))
	if not BODY_LABEL.has(body):
		body = "m"
	heir_name = str(pick.get("name", default_name(body)))
	blade = _blade_item(str(pick.get("blade", "")))
	# the knight: the Armory's rig and display stage
	backdrop = Backdrop.new()
	backdrop.rig_script = ArmoryRig
	backdrop.cam_fov = KnightStage.FOV
	backdrop.cam_speed = 5.0
	backdrop.cam_drift = 0.12
	add_child(backdrop)
	backdrop.build("sanctuary")
	backdrop.knight_yaw = PI + 0.32
	backdrop.turn_knight(0.0)
	stage_view = KnightStage.new(backdrop, "armory")
	stage_view.light_up(true, "armory")
	_build()
	_dress()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--heir_demo="):
			for st: String in a.trim_prefix("--heir_demo=").split(",", false):
				var f := st.split(":")
				if f.size() >= 2:
					_demo.append([float(f[0]), f[1], f[2] if f.size() > 2 else ""])
	if auto:
		get_tree().create_timer(1.2).timeout.connect(func():
			if not done:
				begin())

func _exit_tree() -> void:
	if stage_view:
		stage_view.close()
		stage_view = null

## The blade item for a name or an id ("" or unknown: the first of the four, Hearthsteel).
func _blade_item(name_or_id: String) -> String:
	for bl: Dictionary in blades():
		if str(bl.name) == name_or_id or str(bl.item) == name_or_id:
			return str(bl.item)
	return str(blades()[0].item) if not blades().is_empty() else "w_rusted_sword"

# ================================================================ building
func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 10
	add_child(_layer)
	var wash := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	g.colors = PackedColorArray([Color(0.012, 0.012, 0.016, 0.97), Color(0.012, 0.012, 0.016, 0.85), Color(0.012, 0.012, 0.016, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	wash.texture = gt
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.anchor_right = 0.66
	wash.anchor_bottom = 1.0
	_layer.add_child(wash)
	# the right: a finger on the knight turns it
	var pad := Control.new()
	pad.anchor_left = LEFT_W
	pad.anchor_right = 1.0
	pad.anchor_bottom = 1.0
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	pad.gui_input.connect(func(e: InputEvent):
		if stage_view:
			stage_view.handle(e))
	_layer.add_child(pad)
	var m := UI.margin(get_viewport(), 14)
	m.anchor_right = LEFT_W
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(v)
	var beats: Dictionary = {}
	for b: Dictionary in unit.get("beats", []):
		beats[str(b.get("choose", ""))] = str(b.get("title", ""))
	v.add_child(UI.title(str(beats.get("body", "WHO RETURNS")), 34, UI.GOLD))
	# who, and their name, side by side
	var who := HBoxContainer.new()
	who.add_theme_constant_override("separation", 18)
	v.add_child(who)
	var bcol := VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 4)
	who.add_child(bcol)
	bcol.add_child(UI.label("THE HEIR", 16, UI.DIM, "head"))
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 6)
	bcol.add_child(brow)
	for b: String in ["m", "f"]:
		var btn := _choice(str(BODY_LABEL[b]), 190.0)
		btn.pressed.connect(func(): choose_body(b))
		brow.add_child(btn)
		_body_btn[b] = btn
	var ncol := VBoxContainer.new()
	ncol.add_theme_constant_override("separation", 4)
	ncol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_child(ncol)
	ncol.add_child(UI.label(str(beats.get("name", "THEIR NAME")), 16, UI.DIM, "head"))
	_name = LineEdit.new()
	_name.max_length = 16
	_name.custom_minimum_size = Vector2(200, TAP)
	_name.add_theme_font_override("font", UI.font("head"))
	_name.add_theme_font_size_override("font_size", 26)
	_name.add_theme_color_override("font_color", UI.BONE)
	var nb := UI.box(Color(0.04, 0.04, 0.05, 0.92), Color(0.42, 0.37, 0.27), 1, 2, 14)
	_name.add_theme_stylebox_override("normal", nb)
	var nf := UI.box(Color(0.06, 0.055, 0.05, 0.95), UI.GOLD, 2, 2, 14)
	_name.add_theme_stylebox_override("focus", nf)
	_name.text = heir_name
	_name.text_changed.connect(func(t: String):
		named = t.strip_edges() != ""
		heir_name = t.strip_edges() if named else default_name(body)
		_paint())
	ncol.add_child(_name)
	# the blade
	v.add_child(UI.spacer(2))
	v.add_child(UI.label(str(beats.get("blade", "THE BLADE ORREN MADE YOU")), 16, UI.DIM, "head"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)
	for bl: Dictionary in blades():
		grid.add_child(_blade_card(bl))
	_finish = UI.label("", 17, UI.DIM)
	_finish.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_finish.max_lines_visible = 2
	v.add_child(_finish)
	_figs = HBoxContainer.new()
	_figs.add_theme_constant_override("separation", 18)
	v.add_child(_figs)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	v.add_child(foot)
	var skip := UI.button("Skip", 18, 140)
	skip.custom_minimum_size.y = UI.TAP
	skip.tooltip_text = "Begin with the defaults"
	skip.pressed.connect(func():
		Sfx.play("ui_tap", -6.0)
		skip_choice())
	foot.add_child(skip)
	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fill)
	_begin = UI.button("Begin", 24, 280)
	_begin.custom_minimum_size.y = TAP
	_begin.pressed.connect(begin)
	foot.add_child(_begin)
	_paint()

## A choice button: a thick gold edge when it is the one chosen (not colour alone), a thin one when not.
func _choice(text: String, w: float) -> Button:
	var b := UI.button(text, 20, w)
	b.custom_minimum_size.y = TAP
	b.focus_mode = Control.FOCUS_NONE
	return b

func _style(b: Button, on: bool) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.42, 0.34, 0.18, 0.28) if on else Color(0.035, 0.035, 0.045, 0.9 if state != "hover" else 0.96)
		sb.border_color = UI.GOLD if on else Color(0.3, 0.28, 0.24)
		sb.set_border_width_all(3 if on else 1)
		sb.set_corner_radius_all(3)
		sb.set_content_margin_all(10)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", UI.GOLD if on else UI.BONE)

## A blade's card: its name, its role and Orren's line.
func _blade_card(bl: Dictionary) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 126)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	b.tooltip_text = str(bl.finish)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 14
	v.offset_right = -12
	v.offset_top = 8
	v.offset_bottom = -6
	b.add_child(v)
	var nm := UI.label(str(bl.name).to_upper(), 22, UI.BONE, "head")
	nm.name = "Name"
	v.add_child(nm)
	var role := UI.label(str(bl.role), 17, UI.GOLD_DIM.lightened(0.35))
	role.clip_text = true
	role.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(role)
	var says := UI.label("“%s”" % str(bl.orren), 17, UI.DIM)
	says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	says.max_lines_visible = 2
	says.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(says)
	var id := str(bl.item)
	b.pressed.connect(func(): choose_blade(id))
	_cards[id] = b
	return b

# ================================================================ choosing (nothing is written until Begin)
func choose_body(b: String) -> void:
	if b == body or not BODY_LABEL.has(b):
		return
	Sfx.play("ui_tap", -6.0)
	body = b
	if not named:
		heir_name = default_name(b)
		_name.text = heir_name
	_dress()
	_paint()

func choose_blade(id: String) -> void:
	if id == blade:
		return
	Sfx.play("ui_tap", -6.0)
	blade = id
	_dress()
	_paint()

## The profile as it would be with this heir and this blade: what the knight is dressed from.
func preview_profile() -> Dictionary:
	var p: Dictionary = (Game.profile if not Game.profile.is_empty() else Game.default_profile()).duplicate(true)
	p.body = body
	p.equipped.weapon = blade
	return p

## The knight on the right wears the choice now.
func _dress() -> void:
	if backdrop == null:
		return
	var changed := backdrop.dress_knight(preview_profile())
	var r := backdrop.rig as ArmoryRig
	if r:
		r.idle_clip = "ss_idle" if SkinDriver.has_clip("ss_idle") else ""
		if changed == "body":
			r._solve(0.0)
	backdrop.knight_yaw = PI + 0.32 + (stage_view.yaw_user if stage_view else 0.0)
	backdrop.turn_knight(0.0)

func _paint() -> void:
	for b: String in _body_btn:
		_style(_body_btn[b], b == body)
	for id: String in _cards:
		var c: Button = _cards[id]
		_style(c, id == blade)
		(c.find_child("Name", true, false) as Label).add_theme_color_override("font_color", UI.GOLD if id == blade else UI.BONE)
	var bl: Dictionary = {}
	for x: Dictionary in blades():
		if str(x.item) == blade:
			bl = x
	_finish.text = str(bl.get("finish", ""))
	_finish.visible = _finish.text != ""
	GearUI.clear(_figs)
	for f: Array in figures():
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		h.add_child(UI.label(str(f[0]).to_upper(), 16, UI.DIM, "head"))
		var col: Color = UI.BONE if int(f[3]) == 0 else (GearUI.GOOD if int(f[3]) > 0 else GearUI.BAD)
		h.add_child(UI.label(str(f[1]), 20, col, "bold"))
		if int(f[3]) != 0:
			h.add_child(InvGlyph.new("up" if int(f[3]) > 0 else "down", col, 0, 12.0))
		_figs.add_child(h)
	_begin.text = "BEGIN AS %s" % heir_name.to_upper()

## The chosen blade's figures as the duel reads them: [label, value, against Hearthsteel, better (-1, 0, 1)].
func figures() -> Array:
	var base := preview_profile()
	base.equipped.weapon = str(blades()[0].item) if not blades().is_empty() else blade
	var a := Stats.compute(base, Db.items, Db.classes)
	var b := Stats.compute(preview_profile(), Db.items, Db.classes)
	var out: Array = []
	for row: Array in [["Damage", "attack", "%.1f", 1.0], ["Swing", "swing_time", "%.2fs", -1.0], ["Stagger", "crit_mult", "×%.2f", 1.0]]:
		var now := float(b.get(row[1], 0.0))
		var ref := float(a.get(row[1], 0.0))
		out.append([row[0], str(row[2]) % now, ref, 0 if is_equal_approx(now, ref) else (1 if (now - ref) * float(row[3]) > 0.0 else -1)])
	if Game.rpg2():
		var r := Game.weapon_reach(blade)
		var r0 := Game.weapon_reach(str(blades()[0].item)) if not blades().is_empty() else r
		out.append(["Reach", "×%.2f" % r, r0, 0 if is_equal_approx(r, r0) else (1 if r > r0 else -1)])
	return out

## Writes the choice and goes on.
func begin() -> void:
	if done:
		return
	done = true
	Sfx.play("ui_confirm", -4.0)
	var nm := heir_name.strip_edges() if heir_name.strip_edges() != "" else default_name(body)
	Game.choose_heir(body, nm)
	Game.choose_blade(blade)               # (closes heir_pending; with rpg2 the Engine's keyed core goes into it)
	Story.stop()
	StoryV2.mark_seen(UNIT)
	finished.emit()

## SKIP: the defaults (his son, Corran, Hearthsteel), or `pick` where a test or capture gave one.
func skip_choice() -> void:
	if done:
		return
	body = str(pick.get("body", body))
	if not named:
		heir_name = str(pick.get("name", default_name(body)))
	begin()

# ================================================================ per frame
func _process(delta: float) -> void:
	_clock += delta
	if stage_view:
		var vs := get_viewport().get_visible_rect().size
		var x0 := vs.x * LEFT_W
		var cx := x0 + (vs.x - x0) * 0.5
		var h := vs.y - 26.0
		stage_view.aim(Rect2(cx - h * 0.5, 16.0, h, h), vs, "", _first)
		_first = false
	# --heir_demo=<t>:<action>[:<a>],...   body:<m|f>  blade:<id or name>  name:<text>  turn:<radians>  begin
	while not _demo.is_empty() and _clock >= float(_demo[0][0]):
		var st: Array = _demo.pop_front()
		match str(st[1]):
			"body": choose_body(str(st[2]))
			"blade": choose_blade(_blade_item(str(st[2])))
			"name":
				_name.text = str(st[2])
				_name.text_changed.emit(_name.text)
			"turn":
				if stage_view:
					stage_view.turn(float(st[2]))
			"begin": begin()
