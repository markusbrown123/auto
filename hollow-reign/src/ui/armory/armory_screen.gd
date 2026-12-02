class_name ArmoryScreen
extends Control
## The armoury (equipment screen). The piece being looked at floats large on the left half of the screen over the
## dark (a column of the collection: the one before and the one after show small and faint above and below; drag up
## and down). The knight stands large on the right, from the crown to the knee, in a hard key and rim light against
## an all but black cove (KnightStage "armory"). Between them one small card says what the piece is: its name, rank,
## mastery, two or three figures that matter, and whether it is worn (the seal with the tick). The equipment slots
## are one row of icons along the bottom. Everything used less often (the long description, every figure, compare,
## inspect, favourite, sort, grid, preview a cut, the whole figure) is in the panel behind More (or a long press on
## the card). Drag turns the knight, pinch / wheel zoom toward the part being looked at; when the blade in hand
## changes the camera eases in on it and back.
## Nothing here writes to the save except Equip, Remove, Favourite and Sort; browsing dresses the backdrop's
## knight from `Game.trial_profile` (a copy).
##
## One function shows an item on the knight: `apply_preview(slot, id)`.
##
## Progression v2 (Game.rpg2(); docs/PROGRESSION_DESIGN.md): the row along the bottom is the owner's eight categories.
## A category's column lists every piece of its parts (Game.items_for_category: a cuirass row then the pauldrons), with
## the parts as tabs above it (each with what is worn in it); relics show the two sockets, and Weapon cores is a panel
## of the house's cores (level, the abilities learned and held ready, where each is set) in place of the column. The
## card shows a blade's role, reach, finish, Orren's line and its core, and offers to have Orren move the core into a
## blade that has none. With the switch off this screen is exactly Phone Test 03's.

## The row of slot tiles, from the head down and then the hands and trinkets; every slot of Db.EQUIP_SLOTS has a tile.
const LEFT_COL := ["helm", "shoulders", "chest", "gauntlets", "legs", "boots"]
const RIGHT_COL := ["weapon", "shield", "offhand", "ring", "relic"]
const RAIL := LEFT_COL + RIGHT_COL
const TITLE := {"weapon": "Weapons", "shield": "Shields", "offhand": "Off Hand", "helm": "Helms", "chest": "Cuirasses", "shoulders": "Pauldrons",
	"gauntlets": "Gauntlets", "legs": "Greaves", "boots": "Boots", "ring": "Rings", "relic": "Relics"}
const GOOD := Color("#8fb37a")
const BAD := Color("#c2574a")
const FOV := 36.0
const UPGRADABLE := ["weapon", "shield", "helm", "chest", "shoulders", "gauntlets", "legs", "boots"]
## For each slot: [the bone a close-up goes to (KnightStage.bone_point), the knight's facing (radians; 0 faces the
## camera, more shows its right side), stance ("rest": arms down; "arms": the weapon's guard), the close-up's zoom
## (small parts closer, a blade or a shield only as near as keeps the whole piece clear of the panels)]. Entering a slot always shows the whole
## knight, turned to show that part; the close-up (Close Up, a double tap, or zooming) goes to the bone.
const FOCUS := {
	"": ["", 0.0, "", 1.0],
	"helm": ["Head", 0.25, "rest", 0.4],
	"chest": ["Spine2", 0.2, "rest", 0.55],
	"shoulders": ["RightArm", 0.45, "rest", 0.5],
	"gauntlets": ["RightForeArm", 0.3, "rest", 0.5],
	"legs": ["RightLeg", 0.25, "rest", 0.6],
	"boots": ["RightFoot", 0.3, "rest", 0.45],
	"weapon": ["@blade", 0.55, "arms", 0.85],
	"shield": ["@shield", -0.8, "arms", 0.75],
	"offhand": ["LeftHand", -0.5, "arms", 0.55],
	"ring": ["RightHand", 0.2, "rest", 0.45],
	"relic": ["", 0.2, "rest", 1.0],
}
const IDLE := {"sword": "ss_idle", "axe": "ss_idle", "greatsword": "th_idle", "dual": "dw_idle"}
const PACK := {"sword": "ss", "axe": "ss", "greatsword": "th", "dual": "dw"}
## Cuts looked at on the knight and found to start and end in the stance; the metadata rule below is the fallback.
const ATTACK_PREFER := {"ss": "ss_cut_r_high", "th": "th_cut_dl2", "dw": "dw_cut_r"}
const TILE_W := 78.0
## 44 points on the smallest phone this is laid out for (720 units tall on a 393 point screen): the least height of
## what is pressed on this screen.
const TAP := 81.0
const CARD_AT := 0.415            # where the card's left edge is, as a part of the screen's width
const CARD_W := 348.0
const LEFT_W := 0.445             # the column of pieces takes this much of the width
## What of the knight is shown for a slot when nothing closer is asked for: [lowest, highest] in metres above the
## floor (a highest of 0 or less is measured from the crown). The portrait is crown to knee; leg and foot pieces
## are looked at from the waist down.
const PORTRAIT := [0.36, 0.0]
const FRAME := {"legs": [-0.05, 1.32], "boots": [-0.05, 1.12]}
## How close the camera comes for a slot's close-up (KnightStage.zoom); the others use FOCUS[slot][3].
const CLOSE := {"weapon": 0.62, "shield": 0.6, "offhand": 0.5}
const PULSE := 1.5                # seconds the camera stays in on the blade after it changes
## Progression v2: each category's mark on the row, and the name of each part (and of each relic socket).
const CAT_GLYPH := {"sword": "weapon", "shield": "shield", "helmet": "helm", "chest": "chest", "gauntlets": "gauntlets", "legs": "legs", "relic": "relic", "core": "core"}
const PART_NAME := {"weapon": "Blade", "offhand": "Paired blade", "chest": "Cuirass", "shoulders": "Pauldrons", "legs": "Greaves", "boots": "Boots", "relic": "Socket I", "ring": "Socket II"}
const PARTS_H := 64.0             # the part tabs above a category's column

var host: Node                    # the Sanctuary (open_forge, refresh_purse, layer)
var backdrop: Backdrop
var slot := "weapon"
var entries: Array = []
var previewing := ""              # the item the knight wears that is not equipped ("" = the equipped look)
var compare_on := false
var last_change := ""            # what the last apply_preview changed on the figure
var focused := false              # the camera is close on the slot's part
var view := "portrait"            # "portrait": the slot's framing (crown to knee); "full": the whole knight
var more_open := false            # the panel behind More is up
var carousel: ItemCarousel
var inspect: ArmoryInspect
var stage_view: KnightStage

var _rail := {}
var _row: HBoxContainer           # the slot tiles, along the bottom
var _case: Control                # the left of the screen: the column of pieces (and the grid and the More panel over it)
var _card: PanelContainer
var _seal: Seal
var _hint: Label                  # the card's one line for a piece not held: how it is come by
var _keys: VBoxContainer          # the card's two or three figures
var _more: Button
var _drawer: PanelContainer
var _full_btn: Button
var _wash: Array = []             # the dark the left half and the bottom row are read against
var _rows: Array = []             # the stat block as last worked out: [label, value, colour, better, delta]
var _pulse := 0.0                 # seconds left of the camera's look at the blade that has just changed
var _hold := -1.0                 # seconds a finger has rested on the card (a long press opens More)
var _title: Label
var _count: Label
var _sort: Button
var _grid_btn: Button
var _grid: Control
var _name: Label
var _meta: HBoxContainer
var _state: Label
var _note: Label
var _extra: Label                 # set progress, an unmet requirement, a keen edge
var _stats: VBoxContainer
var _stats_head: Label
var _mastery: HBoxContainer
var _equip: Button
var _upgrade: Button
var _compare: Button
var _inspect_btn: Button
var _fav: Button
var _fav_star: InvGlyph
var _pad: Control
var _acts: Control
var _tag: Label
var _act: Button
var _focus_btn: Button
var _detail_due := -1.0           # seconds until the stat block is brought up to date
var _preview_due := -1.0          # seconds until the knight is dressed in the middle item
var _preview_want := ""
var _preview_paths: Array = []
var _preview_animate := false
var _applied_id := "?"
var _preview_waiting := false
var _last_settle := -10.0
var _rapid := false
var _clock := 0.0
var _first_frame := true
var _clip_meta := {}
var _demo: Array = []
var _demo_drag := {}
# ---- Progression v2 (rpg2) only
var cat := ""                     # the open category; "" with the switch off (the row is the eleven slots)
var socket := "relic"             # relics: the socket Equip sets the piece in ("relic" is socket I, "ring" socket II)
var core_sel := ""                # cores: the core looked at
var _cat_built := ""
var _parts: HBoxContainer         # the part tabs above a category's column
var _rpg: VBoxContainer           # the card's lines for a blade: role and reach, finish, Orren's line, its core
var _offer: Button                # "Have Orren move the core" (an equipped blade with an empty housing)
var _cores: PanelContainer        # the cores, in place of the column
var _core_list: VBoxContainer

func _init(sanctuary: Node, bd: Backdrop, start_slot: String, start_item: String = "") -> void:
	host = sanctuary
	backdrop = bd
	slot = start_slot if RAIL.has(start_slot) else "weapon"
	if start_item != "" and RAIL.has(str(Db.item(start_item).get("slot", ""))):
		slot = str(Db.item(start_item).slot)
	if Game.rpg2():
		cat = Progression.category_of_slot(slot)
	set_meta("start_item", start_item)

func _ready() -> void:
	UI.full(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v = JSON.parse_string(FileAccess.get_file_as_string("res://assets/anim/clip_meta.json"))
	if v is Dictionary:
		_clip_meta = v.get("clips", {})
	_build()
	# the knight: the armoury's own rig, studio light, a longer lens, on the display stage
	backdrop.rig_script = ArmoryRig
	backdrop.cam_speed = 5.0
	backdrop.cam_drift = 0.12
	backdrop.cam_fov = FOV
	stage_view = KnightStage.new(backdrop, "armory")
	stage_view.light_up(true, "armory")
	backdrop.refresh_knight()
	_rig_ready()
	if cat != "":
		_enter_cat(cat, str(get_meta("start_item")))
	else:
		_enter_slot(slot, str(get_meta("start_item")))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--armory_demo="):
			for step: String in a.trim_prefix("--armory_demo=").split(",", false):
				var f := step.split(":")
				if f.size() >= 2:
					_demo.append([float(f[0]), f[1], f[2] if f.size() > 2 else "", f[3] if f.size() > 3 else ""])

## Puts the backdrop back as the other tabs expect it: the equipped look, the ordinary rig, no studio light.
func leave() -> void:
	if inspect and is_instance_valid(inspect):
		inspect.queue_free()
	previewing = ""
	ItemModel.clear()
	if stage_view:
		stage_view.close()
		stage_view = null
	backdrop.rig_script = null
	backdrop.studio(false)
	backdrop.cam_speed = 1.6
	backdrop.cam_drift = 1.0
	backdrop.cam_fov = 50.0
	backdrop.refresh_knight()

# ================================================================ building
func _btn(text: String, w: float, size: int = 20) -> Button:
	var b := UI.button(text, size, w)
	b.focus_mode = Control.FOCUS_NONE
	return b

func _clipped(text: String, size: int, color: Color, kind: String = "body") -> Label:
	var l := UI.label(text, size, color, kind)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _wrapped(text: String, size: int, color: Color, lines: int) -> Label:
	var l := UI.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible = lines
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

## The mark of how the piece stands, drawn (never a font's glyph): a gold lozenge with a tick when it is worn, an
## empty one when it is held and could be, a lock when it is not held.
class Seal extends Control:
	var state := "owned"
	var color := UI.GOLD
	func _init() -> void:
		custom_minimum_size = Vector2(54, 54)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 2.0
		var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		var edge := PackedVector2Array(pts)
		edge.append(pts[0])
		if state == "equipped":
			draw_colored_polygon(pts, Color(UI.GOLD, 0.95))
			draw_polyline(edge, Color("#f2dfa8"), 1.5, true)
			draw_polyline(PackedVector2Array([c + Vector2(-r * 0.36, r * 0.02), c + Vector2(-r * 0.08, r * 0.3), c + Vector2(r * 0.4, -r * 0.28)]), UI.INK, maxf(3.0, r * 0.16), true)
		else:
			draw_colored_polygon(pts, Color(0.04, 0.04, 0.05, 0.9))
			draw_polyline(edge, Color(color, 0.8), 1.5, true)
			if state == "locked":
				InvGlyph.paint(self, "lock", c - Vector2(r * 0.36, r * 0.42), r * 0.72, Color(color, 0.95))

func _shade(horizontal: bool, stops: Array) -> TextureRect:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for st: Array in stops:
		offs.append(float(st[0]))
		cols.append(Color(0.012, 0.012, 0.016, float(st[1])))
	g.offsets = offs
	g.colors = cols
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256 if horizontal else 4
	gt.height = 4 if horizontal else 128
	gt.fill_to = Vector2(1, 0) if horizontal else Vector2(0, 1)
	var t := TextureRect.new()
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.top_level = true           # laid out in screen pixels, under everything else the hub draws
	t.z_index = -1
	add_child(t)
	_wash.append(t)
	return t

func _build() -> void:
	# ---------------- the dark the left half is read against, and a little under the row of slots
	_shade(true, [[0.0, 0.97], [0.55, 0.9], [0.82, 0.45], [1.0, 0.0]])
	_shade(false, [[0.0, 0.0], [1.0, 0.8]])
	# ---------------- the right: the knight; a finger on it turns it
	_pad = Control.new()
	_pad.anchor_left = 0.5
	_pad.anchor_right = 1.0
	_pad.anchor_bottom = 1.0
	_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_pad.gui_input.connect(_pad_input)
	add_child(_pad)
	# ---------------- the left: the column of pieces, floating
	_case = Control.new()
	_case.anchor_right = LEFT_W
	_case.anchor_bottom = 1.0
	_case.offset_bottom = -(TAP + 6.0)
	_case.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_case)
	carousel = ItemCarousel.new()
	carousel.vertical = true
	carousel.body = str(Game.profile.get("body", "m"))
	UI.full(carousel)
	_case.add_child(carousel)
	carousel.centred.connect(_on_centred)
	carousel.settled.connect(_on_settled)
	carousel.tapped.connect(func(_i: int): _open_inspect())
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.position = Vector2(4, 0)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title = UI.title("", 22)
	head.add_child(_title)
	_count = UI.label("", 18, UI.DIM)
	head.add_child(_count)
	_case.add_child(head)
	if Game.rpg2():
		_parts = HBoxContainer.new()
		_parts.add_theme_constant_override("separation", 6)
		_parts.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		_parts.anchor_right = CARD_AT / LEFT_W     # (ends short of the card)
		_parts.offset_top = 38.0
		_parts.offset_left = 4.0
		_parts.offset_right = -14.0
		_parts.offset_bottom = 38.0 + PARTS_H
		_case.add_child(_parts)
		_build_cores()
	_build_drawer()
	# ---------------- along the bottom: one row of slots
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 2)
	_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	for s: String in rail_keys():
		_row.add_child(_tile(s))
	resized.connect(_size_tiles)
	# ---------------- between the piece and the knight: the card
	_card = UI.panel(Color(0.028, 0.028, 0.034, 0.9), Color(0.3, 0.27, 0.2))
	_card.get_theme_stylebox("panel").set_content_margin_all(14)
	_card.anchor_left = CARD_AT
	_card.anchor_right = CARD_AT
	_card.anchor_top = 0.43
	_card.anchor_bottom = 0.43
	_card.offset_right = CARD_W
	_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_card.custom_minimum_size.x = CARD_W
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.gui_input.connect(_card_input)
	UI.corners(_card, UI.GOLD_DIM, 10.0)
	add_child(_card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(cv)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(top)
	_seal = Seal.new()
	top.add_child(_seal)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(names)
	_state = _clipped("", 18, UI.GOLD, "head")
	names.add_child(_state)
	_name = UI.label("", 24, UI.BONE, "head")
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.max_lines_visible = 2
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(_name)
	_meta = HBoxContainer.new()
	_meta.add_theme_constant_override("separation", 8)
	_meta.custom_minimum_size.y = 24
	cv.add_child(_meta)
	_mastery = HBoxContainer.new()
	_mastery.add_theme_constant_override("separation", 10)
	_mastery.custom_minimum_size.y = 24
	cv.add_child(_mastery)
	_rpg = VBoxContainer.new()
	_rpg.add_theme_constant_override("separation", 0)
	_rpg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rpg.visible = false
	cv.add_child(_rpg)
	cv.add_child(UI.rule(Color(0.3, 0.27, 0.2, 0.7)))
	_keys = VBoxContainer.new()
	_keys.add_theme_constant_override("separation", -2)
	cv.add_child(_keys)
	_hint = _wrapped("", 18, UI.GOLD_DIM.lightened(0.25), 2)
	cv.add_child(_hint)
	_offer = _btn("", 0, 18)
	_offer.custom_minimum_size.y = UI.TAP
	_offer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_offer.visible = false
	_offer.tooltip_text = "Orren unseats the core and sets it in this blade's housing"
	_offer.pressed.connect(_move_core)
	cv.add_child(_offer)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 6)
	cv.add_child(acts)
	_acts = acts
	_equip = _btn("Equip", 0, 22)
	_equip.custom_minimum_size.y = TAP
	_equip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_equip.pressed.connect(_do_equip)
	acts.add_child(_equip)
	_upgrade = _btn("Upgrade", 104, 18)
	_upgrade.custom_minimum_size.y = TAP
	_upgrade.tooltip_text = "Take it to Orren's forge"
	_upgrade.pressed.connect(func():
		if cat == "core":
			host.call("open_forge_service", "core", core_sel)
			return
		var id := _centre_id()
		if not Game.owns(id) and Game.buy_price(id) > 0:
			host.call("open_shop", id)
		else:
			host.call("open_forge", id))
	acts.add_child(_upgrade)
	_more = _btn("More", 82, 18)
	_more.custom_minimum_size.y = TAP
	_more.tooltip_text = "Its story, every figure, compare, inspect, sort and the rest"
	_more.pressed.connect(func(): _show_more(not more_open))
	acts.add_child(_more)

## The panel behind More, laid over the column of pieces: the piece's own line, every figure against what is worn,
## and the things done now and then.
func _build_drawer() -> void:
	_drawer = UI.panel(Color(0.024, 0.024, 0.03, 0.96), Color(0.26, 0.24, 0.19))
	_drawer.get_theme_stylebox("panel").set_content_margin_all(12)
	UI.full(_drawer)
	_drawer.offset_top = 34.0
	_drawer.offset_right = -30.0
	_drawer.visible = false
	UI.corners(_drawer, UI.GOLD_DIM, 10.0)
	_case.add_child(_drawer)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_drawer.add_child(v)
	_note = _wrapped("", 20, UI.DIM, 3)
	v.add_child(_note)
	_extra = _wrapped("", 20, UI.GOLD_DIM.lightened(0.25), 2)
	v.add_child(_extra)
	_tag = _clipped("", 18, UI.GOLD, "head")
	v.add_child(_tag)
	v.add_child(UI.rule(Color(0.3, 0.27, 0.2)))
	_stats_head = _clipped("", 18, UI.DIM, "head")
	v.add_child(_stats_head)
	var psc := ScrollContainer.new()
	psc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	psc.custom_minimum_size.y = 56
	psc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(psc)
	_stats = VBoxContainer.new()
	_stats.add_theme_constant_override("separation", -4)
	_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	psc.add_child(_stats)
	var rows: Array = []
	for i in 3:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		v.add_child(h)
		rows.append(h)
	_compare = _wide("Compare", rows[0])
	_compare.tooltip_text = "Equipped figures beside these"
	_compare.pressed.connect(func():
		compare_on = not compare_on
		_fill_detail())
	_inspect_btn = _wide("Inspect", rows[0])
	_inspect_btn.tooltip_text = "The piece alone, close, to turn"
	_inspect_btn.pressed.connect(_open_inspect)
	_fav = _btn("", TAP)
	_fav.custom_minimum_size.y = TAP
	_fav.tooltip_text = "Favourite: cannot be sold"
	_fav_star = InvGlyph.new("star", UI.DIM, 0, 28.0)
	_fav_star.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_fav_star.offset_left = -14
	_fav_star.offset_right = 14
	_fav_star.offset_top = -14
	_fav_star.offset_bottom = 14
	_fav.add_child(_fav_star)
	_fav.pressed.connect(func():
		Game.toggle_favourite(_centre_id())
		_sync_flags()
		_fill_detail())
	rows[0].add_child(_fav)
	_act = _wide("Attack", rows[1])
	_act.pressed.connect(func():
		_show_more(false)
		if slot == "shield":
			preview_block()
		else:
			preview_attack())
	_full_btn = _wide("Full Body", rows[1])
	_full_btn.tooltip_text = "The whole knight, or the portrait"
	_full_btn.pressed.connect(func():
		_show_more(false)
		_set_view("portrait" if view == "full" else "full"))
	_focus_btn = _wide("Close Up", rows[1])
	_focus_btn.pressed.connect(func():
		_show_more(false)
		_set_focus(not focused))
	_sort = _wide("", rows[2])
	_sort.size_flags_stretch_ratio = 2.0
	_sort.pressed.connect(func():
		var mode := str(Game.profile.get("inv_sort", "equipped"))
		Game.set_sort(Game.SORTS[(Game.SORTS.find(mode) + 1) % Game.SORTS.size()])
		_enter_slot(slot, _centre_id())
		_show_more(true))
	_grid_btn = _wide("Grid", rows[2])
	_grid_btn.tooltip_text = "The whole collection at once"
	_grid_btn.pressed.connect(func(): _show_grid(_grid == null))

func _wide(text: String, into: Control) -> Button:
	var b := _btn(text, 0, 18)
	b.custom_minimum_size.y = TAP
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	into.add_child(b)
	return b

## Puts the panel behind More up or away (the column of pieces is under it).
func _show_more(on: bool) -> void:
	more_open = on
	if on:
		_show_grid(false)
	_drawer.visible = on
	_more.text = "CLOSE" if on else "MORE"
	_more.add_theme_color_override("font_color", UI.GOLD if on else UI.BONE)

## A long press on the card opens More (a tap does nothing: its buttons are its own).
func _card_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		_hold = 0.0 if e.pressed else -1.0

## The keys of the row along the bottom: the eleven slots, or with Progression v2 the eight categories.
static func rail_keys() -> Array:
	if not Game.rpg2():
		return RAIL
	var out: Array = []
	for c: Dictionary in Game.categories():
		out.append(str(c.id))
	return out

func _tile(s: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(TILE_W, TAP)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = str(TITLE.get(s, Progression.category(s).get("name", s)))
	var g := InvGlyph.new(str(CAT_GLYPH.get(s, s)) if Game.rpg2() else s, UI.DIM, 0, 32.0)
	g.name = "Glyph"
	g.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	g.offset_left = -16
	g.offset_right = 16
	g.offset_top = -24
	g.offset_bottom = 8
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(g)
	# the worn piece's forge level, small, under the icon
	var lv := UI.label("", 14, UI.DIM, "bold")
	lv.name = "Level"
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	lv.offset_top = -28
	lv.offset_bottom = -8
	lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(lv)
	b.pressed.connect(func():
		Sfx.play("ui_tap", -6.0)
		if s == (cat if cat != "" else slot):
			_set_focus(not focused)
		elif cat != "":
			_enter_cat(s)
		else:
			_enter_slot(s))
	_rail[s] = b
	return b

## The tiles share the row: as wide as a finger wants where there is room, never narrower than the hub's own least.
func _size_tiles() -> void:
	var n := _rail.size()
	var w := clampf((size.x * 0.74 - 2.0 * (n - 1)) / n, UI.TAP, TAP)
	for t: Control in _rail.values():
		t.custom_minimum_size.x = floorf(w)

# ================================================================ the collection
func _entry(id: String) -> Dictionary:
	var it: Dictionary = Db.item(id)
	var own := Game.owns(id)
	# never come across: a silhouette, no name, and the line that says where such a thing might be had
	var unknown: bool = Game.item_state(id) == "undiscovered"
	var kind: String = str(Db.classes[it.cls].name) if it.slot == "weapon" else str(Db.SLOT_NAME[it.slot])
	var st := state_of(id)
	return {"id": id, "slot": str(it.slot), "name": ("Unknown " + kind) if unknown else str(it.name),
		"color": Db.rarity_color(it) if own else Db.rarity_color(it).lerp(Color(0.35, 0.35, 0.37), 0.55),
		"metal": str(it.get("look", {}).get("metal", it.get("look", {}).get("color", "#b8b4aa"))),
		"locked": not own, "dark": unknown, "equipped": Game.is_equipped(id), "fav": Game.is_favourite(id),
		"badge": str(st[0]) if str(st[3]) != "equipped" else "", "badge_col": st[1]}

## How an item stands for this knight, one of five plain states, as [short tag, colour, glyph, state id]:
## equipped, owned, for sale and affordable, for sale and too dear, locked (with no price, or not yet found).
static func state_of(id: String) -> Array:
	if Game.is_equipped(id):
		return ["EQUIPPED", UI.GOLD, "", "equipped"]
	if Game.owns(id):
		return ["OWNED", UI.BONE, "", "owned"]
	if Game.item_state(id) == "undiscovered":
		return ["UNKNOWN", UI.DIM, "lock", "locked"]
	var price := Game.buy_price(id)
	if price > 0:
		var gold := int(Game.profile.get("gold", 0))
		if gold >= price:
			return ["FOR SALE · %d GOLD" % price, GOOD, "", "affordable"]
		return ["%d GOLD · %d SHORT" % [price, price - gold], BAD, "", "dear"]
	return ["LOCKED", UI.GOLD_DIM.lightened(0.3), "lock", "locked"]

## What is held, in the chosen order, then what this journey has still to offer: the pieces already come across
## (in Orren's stock, seen, heard of) by rank, then the ones never met, as silhouettes.
func _build_entries() -> Array:
	var out: Array = []
	if cat == "core":
		return out
	if cat != "":
		# Progression v2: every part of the category, each part's held pieces first, then the rest of what it offers
		for row: Dictionary in Game.items_for_category(cat, true):
			out.append(_entry(str(row.id)))
		return out
	for id: String in Game.sorted_items([slot]):
		out.append(_entry(id))
	var rest: Array = []
	for it in Db.item_list:
		if it.slot == slot and not Game.owns(it.id) and (int(it.get("ng_min", 0)) <= int(Game.profile.get("ng", 0)) or Game.is_discovered(str(it.id))):
			rest.append(it)
	rest.sort_custom(func(a, b):
		var da := Game.is_discovered(str(a.id))
		var db := Game.is_discovered(str(b.id))
		return da and not db if da != db else Db.rarity_rank(a) < Db.rarity_rank(b))
	for it in rest:
		out.append(_entry(str(it.id)))
	return out

func _sync_flags() -> void:
	for i in entries.size():
		var e: Dictionary = entries[i]
		var fresh := _entry(str(e.id))
		if fresh.locked != e.locked:
			# bought or found while the screen was open: the list is rebuilt around it
			_enter_slot(slot, _centre_id())
			return
		e.equipped = fresh.equipped
		e.fav = fresh.fav
	carousel.refresh()
	_paint_rail()

func _centre_id() -> String:
	return str(entries[carousel.index].id) if carousel and carousel.index < entries.size() else ""

func _centre_item() -> Dictionary:
	return Db.item(_centre_id())

## Progression v2: opens a category on the part `want_item` belongs to (else the part last looked at, else its first).
func _enter_cat(c: String, want_item: String = "") -> void:
	cat = c
	if c == "relic":
		# Equip fills the second socket while it is open and empty and the first is taken
		socket = "ring" if Game.relic_socket_open("ring") and Game.profile.equipped.get("ring") == null and Game.profile.equipped.get("relic") != null else "relic"
	var slots: Array = Progression.category(c).get("slots", [])
	var s := slot
	if c == "core":
		s = "weapon"
	elif want_item != "" and slots.has(str(Db.item(want_item).get("slot", ""))):
		s = str(Db.item(want_item).slot)
	elif not slots.has(s):
		s = str(slots[0])
	_enter_slot(s, want_item)

func _enter_slot(s: String, want_item: String = "") -> void:
	var changed := s != slot or cat != _cat_built
	_cat_built = cat
	slot = s
	_show_grid(false)
	if changed:
		_show_more(false)
		view = "portrait"
	entries = _build_entries()
	carousel.keep = 7
	# the middle piece is shown large: a blade is laid over to lie across the whole of the left half; the others
	# stand upright with their neighbours further off
	carousel.zoom = 1.12 if slot == "weapon" else 0.95
	carousel.side_scale = 0.46 if slot == "weapon" else 0.4
	carousel.step = 0.37 if slot == "weapon" else 0.44
	carousel.lay = PI * 0.385
	carousel.drop = 0.0
	ItemModel.keep = 10
	var at := 0
	var equipped = Game.profile.equipped.get(slot)
	for i in entries.size():
		if str(entries[i].id) == want_item or (want_item == "" and equipped != null and str(entries[i].id) == str(equipped)):
			at = i
	carousel.set_entries(entries, at)
	_title.text = str(TITLE[slot]).to_upper() if cat == "" else str(Progression.category(cat).get("name", cat)).to_upper()
	if cat != "":
		carousel.visible = cat != "core"
		carousel.offset_top = PARTS_H + 44.0 if Progression.category(cat).get("slots", []).size() > 1 else 0.0
		_cores.visible = cat == "core"
		if cat == "core":
			_show_more(false)
			if not Game.cores().has(core_sel):
				core_sel = _core_in_hand()
				if core_sel == "" and not _core_ids().is_empty():
					core_sel = str(_core_ids()[0])
		_fill_parts()
	var held := 0
	for e: Dictionary in entries:
		if not e.locked:
			held += 1
	_count.text = "%d of %d held" % [held, entries.size()] if not entries.is_empty() else ""
	if cat == "core":
		_count.text = "%d held" % _core_ids().size()
	_sort.text = "SORT: " + str(Game.SORT_NAME[str(Game.profile.get("inv_sort", "equipped"))]).to_upper()
	_act.disabled = slot not in ["weapon", "shield"]
	_act.text = "BLOCK" if slot == "shield" else "ATTACK"
	_act.tooltip_text = "Preview a block" if slot == "shield" else "Preview a cut"
	_paint_rail()
	_fill_light()
	_fill_detail()
	if stage_view:
		stage_view.yaw_user = 0.0
	if changed or _first_frame:
		focused = cat == "core"          # a core is looked at in its blade's pommel: the camera goes in on the blade
		_pulse = 0.0
	_preview_now(_centre_id(), false)
	_apply_stance()
	_set_focus(focused)

func _paint_rail() -> void:
	for s: String in _rail:
		var b: Button = _rail[s]
		var id = Game.profile.equipped.get(s) if cat == "" else _worn_in(s)
		# no boxes: the open slot is gold over a gold line; under the others a thin line in the worn piece's rank
		var edge: Color = Color(Db.rarity_color(Db.item(str(id))), 0.55) if id != null else Color(0.24, 0.23, 0.21, 0.5)
		for state in ["normal", "hover", "pressed", "disabled"]:
			var sb := StyleBoxFlat.new()
			var open_now: bool = s == (slot if cat == "" else cat)
			sb.bg_color = Color(0.5, 0.42, 0.26, 0.1) if open_now else (Color(1, 1, 1, 0.04) if state == "pressed" else Color(0, 0, 0, 0))
			sb.border_color = UI.GOLD if open_now else edge
			sb.border_width_bottom = 3 if open_now else 1
			sb.set_content_margin_all(2)
			b.add_theme_stylebox_override(state, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var g: InvGlyph = b.get_node("Glyph")
		var lit: bool = s == (slot if cat == "" else cat)
		g.color = UI.GOLD if lit else (Color(UI.BONE, 0.8) if id != null else Color(0.4, 0.38, 0.35))
		g.queue_redraw()
		var lv: Label = b.get_node("Level")
		var n := Game.upgrade_level(str(id)) if id != null and s != "core" else 0
		lv.text = ("+%d" % n) if n > 0 else ""
		lv.add_theme_color_override("font_color", UI.GOLD if lit else UI.DIM)
		if cat != "":
			if s == "core":
				var c := Game.core_in()
				lv.text = UI.roman(int(c.level)) if not c.is_empty() and int(c.level) > 0 else ""
				g.color = UI.GOLD if lit else (Color(UI.BONE, 0.8) if not c.is_empty() else Color(0.4, 0.38, 0.35))
				b.tooltip_text = "Weapon cores: " + (_core_name(c) + " in the blade in hand" if not c.is_empty() else "none in the blade in hand")
			else:
				b.tooltip_text = str(Progression.category(s).get("name", s)) + (": " + str(Db.item(str(id)).name) if id != null else ": nothing worn")
			continue
		b.tooltip_text = str(TITLE[s]) + (": " + str(Db.item(str(id)).name) if id != null else ": nothing worn")

# ---------------------------------------------------------------- grid
func _show_grid(on: bool) -> void:
	if _grid:
		_grid.queue_free()
		_grid = null
	if _grid_btn:
		_grid_btn.add_theme_color_override("font_color", UI.GOLD if on else UI.BONE)
	if not on:
		return
	var p := UI.panel(Color(0.03, 0.03, 0.036, 0.97), UI.GOLD_DIM)
	p.get_theme_stylebox("panel").set_content_margin_all(8)
	UI.full(p)
	p.offset_top = 34.0
	p.offset_right = -30.0
	_show_more(false)
	_case.add_child(p)
	_grid = p
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(sc)
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	sc.add_child(flow)
	for i in entries.size():
		var e: Dictionary = entries[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(maxf(140.0, (carousel.size.x - 58.0) / 2.0 - 6.0), TAP)
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.focus_mode = Control.FOCUS_NONE
		b.text = str(e.name)
		b.clip_text = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", UI.font("bold"))
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_color_override("font_color", e.color)
		for state in ["normal", "hover", "pressed"]:
			var sb := UI.box(Color(0.06, 0.06, 0.07, 0.9), UI.GOLD if i == carousel.index else Color(0.2, 0.19, 0.17), 1, 2, 8)
			sb.border_width_left = 4
			sb.content_margin_left = 44
			if i != carousel.index:
				sb.border_color = e.color
			b.add_theme_stylebox_override(state, sb)
		var g := InvGlyph.new("lock" if e.locked else str(e.slot), Color(e.color, 0.9), 0, 26.0)
		g.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		g.offset_left = 12
		g.offset_right = 38
		g.offset_top = -13
		g.offset_bottom = 13
		b.add_child(g)
		b.pressed.connect(func():
			Sfx.play("ui_tap", -6.0)
			_show_grid(false)
			carousel.jump(i)
			_on_centred(i)
			_on_settled(i))
		flow.add_child(b)

# ================================================================ what is in the middle
func _on_centred(_i: int) -> void:
	_follow_part()
	_fill_light()
	_detail_due = 0.12
	# a finger resting on an item for a moment is as good as letting go of it
	_preview_due = 0.4
	_preview_want = _centre_id()

func _on_settled(_i: int) -> void:
	_rapid = _clock - _last_settle < 0.7
	_last_settle = _clock
	_follow_part()
	_fill_light()
	_fill_detail()
	_detail_due = -1.0
	_preview_want = _centre_id()
	_preview_due = 0.06

## Name, rank and marks: cheap, done every time the middle item changes.
func _fill_light() -> void:
	for c in _meta.get_children():
		_meta.remove_child(c)
		c.queue_free()
	if cat == "core":
		_fill_core_card()
		return
	if _rpg:
		GearUI.clear(_rpg)
		_rpg.visible = false
	if entries.is_empty():
		_name.text = str(TITLE[slot]).to_upper()
		_name.add_theme_color_override("font_color", UI.DIM)
		_note.text = empty_note(slot)
		_hint.text = _note.text
		_hint.add_theme_color_override("font_color", UI.DIM)
		_hint.visible = true
		_extra.text = ""
		_extra.visible = false
		_state.text = "NOTHING HERE"
		_state.add_theme_color_override("font_color", UI.DIM)
		_seal.state = "owned"
		_seal.color = Color(0.3, 0.3, 0.32)
		_seal.queue_redraw()
		_meta.visible = false
		GearUI.clear(_mastery)
		_mastery.visible = false
		return
	var e: Dictionary = entries[carousel.index]
	var it: Dictionary = Db.item(str(e.id))
	var lvl := Game.upgrade_level(str(e.id))
	_name.text = str(e.name).to_upper()
	_name.add_theme_color_override("font_color", e.color)
	_meta.visible = true
	_meta.add_child(InvGlyph.new("pips", e.color, Game.rarity_pips(it), 15.0))
	var kind: String = "%s · %s" % [Game.rarity_name(it), Db.classes[it.cls].name if it.slot == "weapon" else Db.SLOT_NAME[it.slot]]
	if lvl > 0:
		kind += " · +%d" % lvl
	elif it.has("weight") and Db.equipment.weights.has(it.weight) and not e.dark:
		kind += " · " + str(Db.equipment.weights[it.weight].name)
	var kl := _clipped(kind if not e.dark else "Not yet found", 20, e.color)
	_meta.add_child(kl)
	_fill_mastery(e, it, lvl)
	if cat != "":
		_fill_rpg(e, it)
	var st := state_of(str(e.id))
	_state.text = str(st[0])
	_state.add_theme_color_override("font_color", st[1])
	_seal.state = "equipped" if str(st[3]) == "equipped" else ("owned" if str(st[3]) == "owned" else "locked")
	_seal.color = st[1] if _seal.state == "locked" else UI.GOLD_DIM.lightened(0.2)
	_seal.queue_redraw()
	_note.text = note_for(it)
	_note.add_theme_color_override("font_color", UI.GOLD_DIM.lightened(0.2) if e.locked else UI.DIM)
	var ex := extra_for(it)
	_extra.text = str(ex[0])
	_extra.visible = _extra.text != ""
	_extra.add_theme_color_override("font_color", ex[1])
	# the card's one line: how a piece not held is come by; for one that is, only a requirement it asks and is not given
	var ask: bool = not e.locked and ex[1] == BAD
	_hint.text = _note.text.trim_prefix("Locked · ").trim_prefix("Unknown · ") if e.locked else (_extra.text if ask else "")
	_hint.add_theme_color_override("font_color", BAD if ask else UI.GOLD_DIM.lightened(0.25))
	_hint.visible = _hint.text != ""

## One honest line about the item: how to come by it when it is not held, otherwise what putting it on really changes.
const PART_WORD := {"helm": "helm", "chest": "cuirass", "shoulders": "pauldrons", "arms": "gauntlets", "legs": "leg armour", "boots": "boots"}

## What an armour piece really changes on the knight. Each piece with a mesh (`part_ready`) is its own geometry on
## the figure (ArmorParts), whatever else is worn; two suits have pieces that only go together (ArmorParts.LINKED).
static func part_note(it: Dictionary) -> String:
	if not bool(it.get("part_ready", false)) or FighterRig.old_look:
		return "No piece of its own yet: changes statistics, not the knight's appearance"
	var part_slot := str(it.get("part_slot", it.slot))
	var with: Array = ArmorParts.needs(str(it.get("part", "")), part_slot)
	if with.is_empty():
		return "Worn as its own piece: changes the knight's %s" % str(PART_WORD.get(part_slot, part_slot))
	if str(ArmorParts.LINK_POLICY.get(str(it.part), "bring")) == "bring":
		return "Worn with its %s: the two are one piece" % str(PART_WORD.get(str(with[0]), str(with[0])))
	return "Shown over its own %s only: over another, that suit's %s are worn" % [str(PART_WORD.get(str(with[0]), str(with[0]))), str(PART_WORD.get(part_slot, part_slot))]

func note_for(it: Dictionary) -> String:
	if it.is_empty():
		return ""
	var id := str(it.id)
	if not Game.owns(id):
		match Game.item_state(id):
			"undiscovered":
				return "Unknown · " + (Game.item_hint(id) if Game.item_hint(id) != "" else "Not yet found")
		var price := Game.buy_price(id)
		if price > 0:
			return "Locked · Orren sells this for %d gold" % price
		if int(it.get("price", 0)) > 0 and str(it.get("unlock_text", "")) != "":
			return "Locked · %d gold · %s" % [int(it.price), str(it.unlock_text)]
		return "Locked · " + (Game.item_hint(id) if Game.item_hint(id) != "" else "Not yet found")
	match str(it.slot):
		"chest", "helm", "gauntlets", "legs", "shoulders", "boots":
			return part_note(it)
		"ring", "relic":
			return "Worn unseen: changes statistics only"
		"weapon", "shield":
			if Duel.MODEL_ALIAS.has(id) and (ItemModel.gear_id(it) == "" or FighterRig.old_look):
				return "Shown with a borrowed blade until its own is forged"
	return str(it.get("desc", ""))

## A second line, when there is something to say: a requirement not met, a keen edge, how far a set has come.
## Returns [text, colour].
func extra_for(it: Dictionary) -> Array:
	if it.is_empty() or Game.item_state(str(it.id)) == "undiscovered":
		return ["", UI.DIM]
	var id := str(it.id)
	if Game.requirement_text(id) != "" and not Game.meets_requirements(id):
		return ["Asks for %s · usable without, at a cost" % Game.requirement_text(id), BAD]
	if it.slot == "weapon" and Game.owns(id):
		var w := Game.weapon_mods(id)
		var bits: Array = []
		if int(w.edge) > 0:
			bits.append("Keen edge: %d fight%s left" % [int(w.edge), "" if int(w.edge) == 1 else "s"])
		if int(w.grip) > 0 or int(w.ore) > 0:
			bits.append("Grip %s · %s" % [UI.roman(int(w.grip)) if int(w.grip) > 0 else "0", ["Iron", "Steel", str(Db.equipment.mods.ores.get(str(w.ore_id), {}).get("name", "Ore")), "Cored"][clampi(int(w.ore), 0, 3)]])
		return [" · ".join(bits), GOOD if int(w.edge) > 0 else UI.DIM]
	if Db.ARMOUR_SLOTS.has(str(it.slot)) and it.has("family") and it.get("set_piece", true):
		# the set as it would stand with this piece on
		for st: Dictionary in Game.set_status(Game.preview_profile(str(it.slot), id)):
			if str(st.family) != str(it.family):
				continue
			var marks: Array = []
			var next := ""
			for t: Dictionary in st.tiers:
				marks.append("%d %s" % [int(t.pieces), "✓" if t.active else "–"])
				if not t.active and next == "":
					next = "at %d: %s" % [int(t.pieces), str(t.text)]
			return ["%s set %d of 6 with this  ·  %s%s" % [st.name, int(st.pieces), "  ".join(marks), ("  ·  " + next) if next != "" else ""], UI.GOLD_DIM.lightened(0.3)]
	return ["", UI.DIM]

func _stat_row(k: String, v: String, col: Color = UI.BONE, better: int = 0, delta: String = "") -> void:
	_rows.append([k, v, col, better, delta])

func _put_row(into: Control, r: Array, size: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kl := UI.label(str(r[0]), size, UI.DIM)
	kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kl.clip_text = true
	kl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(kl)
	row.add_child(UI.label(str(r[1]), size, r[2], "bold"))
	if int(r[3]) != 0:
		row.add_child(InvGlyph.new("up" if int(r[3]) > 0 else "down", r[2], 0, 13.0))
	if str(r[4]) != "":
		var dl := UI.label(str(r[4]), size - 2, r[2], "bold")
		dl.custom_minimum_size.x = 58
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(dl)
	into.add_child(row)

func _delta_text(r: Dictionary) -> String:
	var mag := absf(float(r.delta))
	if mag < 0.5 and str(r.key) not in ["swing_time", "crit_mult", "attack"]:
		return ("+" if float(r.delta) > 0.0 else "−") + "%.1f" % mag      # (a real change too small for whole numbers)
	var sg := "+" if float(r.delta) > 0.0 else "−"
	match str(r.key):
		"swing_time": return sg + "%.2fs" % mag
		"crit_mult": return sg + "%.2f" % mag
		"attack": return sg + "%.1f" % mag
		"block_eff", "mitigation": return sg + "%.0f%%" % mag
		"shield_regen": return sg + "%.1fs" % mag
	return sg + "%.0f" % mag

## The stat block: always against what is equipped. A green up-arrow is better and a red down-arrow worse
## whichever way the figure itself moved (a quicker swing is an up-arrow with a minus).
func _fill_detail() -> void:
	if cat == "core":
		_fill_core_card()
		return
	for holder: Control in [_stats, _keys]:
		for c in holder.get_children():
			holder.remove_child(c)
			c.queue_free()
	_rows = []
	if _offer:
		_offer.visible = false
	_more.disabled = false
	_compare.add_theme_color_override("font_color", UI.GOLD if compare_on else UI.BONE)
	if entries.is_empty():
		_stats_head.text = ""
		_tag.text = ""
		for b: Button in [_equip, _upgrade, _compare, _inspect_btn, _fav]:
			b.disabled = true
		_equip.text = "EQUIP"
		_upgrade.text = "UPGRADE"
		return
	var e: Dictionary = entries[carousel.index]
	var id := str(e.id)
	var it: Dictionary = Db.item(id)
	var own: bool = not e.locked
	var worn := Game.is_equipped(id)
	if worn:
		_stats_head.text = "EQUIPPED · ITS OWN FIGURES"
		for line in Stats.item_lines(it, Game.upgrade_level(id), Db.classes):
			_stat_row(str(line[0]) if not (it.slot == "weapon" and str(line[0]) == "Stamina") else "Stamina a swing", str(line[1]))
	else:
		var worn_id = Game.profile.equipped.get(slot)
		_stats_head.text = ("AGAINST %s" % str(Db.item(str(worn_id)).name).to_upper()) if worn_id != null else "AGAINST AN EMPTY SLOT"
		if compare_on:
			_stats_head.text += " · EQUIPPED → THIS"
		var any := false
		for r in Game.compare(id):
			var changed: bool = int(r.better) != 0 or r.now_text != r.then_text
			if not changed and not (compare_on and float(r.now) != 0.0):
				continue
			any = any or changed
			var col: Color = GOOD if int(r.better) > 0 else (BAD if int(r.better) < 0 else UI.BONE)
			if compare_on:
				_stat_row(str(r.label), "%s → %s" % [r.now_text, r.then_text], col if changed else UI.DIM, int(r.better))
			else:
				_stat_row(str(r.label), str(r.then_text), col, int(r.better), _delta_text(r) if int(r.better) != 0 else "")
		if not any and not compare_on:
			_stat_row("No change to your numbers", "")
	if cat != "" and it.slot == "weapon":
		# Progression v2: reach, a multiple of the class's hit band, against the blade in hand
		var reach := Game.weapon_reach(id)
		var held := Game.weapon_reach()
		var d := reach - held
		if worn or is_equal_approx(reach, held):
			_stat_row("Reach", "×%.2f" % reach)
		else:
			_stat_row("Reach", ("×%.2f → ×%.2f" % [held, reach]) if compare_on else "×%.2f" % reach, GOOD if d > 0.0 else BAD, 1 if d > 0.0 else -1, "" if compare_on else ("+" if d > 0.0 else "−") + "%.2f" % absf(d))
	# every figure in the panel behind More; the first three on the card (never the equipped → this pairs: too wide)
	for r: Array in _rows:
		_put_row(_stats, r, 22)
	if compare_on and not worn:
		for r2 in Game.compare(id):
			if _keys.get_child_count() < 3 and int(r2.better) != 0:
				_put_row(_keys, [str(r2.label), str(r2.then_text), GOOD if int(r2.better) > 0 else BAD, int(r2.better), _delta_text(r2)], 20)
	else:
		for r: Array in _rows.slice(0, 3):
			_put_row(_keys, r, 20)
	# --- what can be done with it
	_equip.disabled = not own or (worn and slot == "weapon")
	_equip.text = "LOCKED" if not own else (("EQUIPPED" if slot == "weapon" else "REMOVE") if worn else "EQUIP")
	if cat == "relic" and own and not worn:
		_equip.text = "SET IN " + str(PART_NAME[_socket_target()]).to_upper()
	if cat != "" and slot == "weapon" and own and worn:
		_fill_offer(id)
	_upgrade.disabled = not own or slot not in UPGRADABLE or (slot != "weapon" and Game.upgrade_level(id) >= Stats.MAX_UPGRADE)
	_upgrade.text = "PERFECTED" if own and slot in UPGRADABLE and slot != "weapon" and Game.upgrade_level(id) >= Stats.MAX_UPGRADE else "UPGRADE"
	_upgrade.tooltip_text = "Take it to Orren's forge"
	if not own and Game.buy_price(id) > 0:
		# a piece Orren sells: the way to it is his counter
		_upgrade.disabled = false
		_upgrade.text = "TO THE SHOP"
		_upgrade.tooltip_text = "Orren sells this for %d gold" % Game.buy_price(id)
	_compare.disabled = worn
	_inspect_btn.disabled = false
	_fav.disabled = not own
	var fav := Game.is_favourite(id)
	_fav_star.color = UI.GOLD if fav else UI.DIM
	_fav_star.count = 1 if fav else 0
	_fav_star.queue_redraw()

func _do_equip() -> void:
	if cat == "core":
		# Progression v2: the core looked at goes into the blade in hand (Orren's fee when it is moved)
		var w = Game.profile.equipped.get("weapon")
		if w != null and core_sel != "" and Game.set_core(core_sel, str(w)):
			Sfx.play("ui_confirm", -4.0)
		return
	var id := _centre_id()
	if id == "" or not Game.owns(id):
		return
	Sfx.play("ui_confirm", -4.0)
	if cat == "relic":
		# Progression v2: the two sockets hold relics and rings alike
		if Game.is_equipped(id):
			for s: String in ["relic", "ring"]:
				if Game.profile.equipped.get(s) == id:
					Game.unequip(s)
		else:
			Game.socket_relic(id, _socket_target())
		return
	if Game.is_equipped(id):
		Game.unequip(slot)
	else:
		Game.equip(id)

## The profile changed (equip, remove, purchase, upgrade): flags and the knight follow; the row keeps its place.
func on_profile() -> void:
	_sync_flags()
	_fill_light()
	_fill_detail()
	_preview_now(_centre_id(), false)

# ================================================================ the knight
func _rig() -> ArmoryRig:
	return backdrop.rig as ArmoryRig

func _rig_ready() -> void:
	var r := _rig()
	if r == null:
		return
	r.motion = 0.0 if Game.settings.reduce_motion else 1.0
	_apply_stance()
	r._solve(0.0)

func _weapon_class() -> String:
	return str(backdrop.look_now.get("weapon", "sword"))

## The breathing idle: the weapon class's own stance when the hands are what is being looked at,
## and a plain stand, arms down and shield by the side, when the armour is.
func _apply_stance() -> void:
	var r := _rig()
	if r == null:
		return
	var stance: String = FOCUS[slot][2]
	var clip: String = str(IDLE.get(_weapon_class(), "ss_idle"))
	if stance == "rest" and SkinDriver.has_clip("idle"):
		clip = "idle"
	r.idle_clip = clip if SkinDriver.has_clip(clip) else ""

## THE one place an item is put on the knight for looking at. `id` "" (or the equipped piece) shows what is equipped.
## Returns what changed on the figure: "" nothing visible, "weapon", "shield", "hands" or "body".
func apply_preview(preview_slot: String, id: String) -> String:
	var it: Dictionary = Db.item(id)
	var trial := {}
	if id != "" and not it.is_empty() and str(it.slot) == preview_slot and not Game.is_equipped(id):
		trial = Game.trial_profile(id)
		previewing = id
	else:
		previewing = ""
	var changed := backdrop.dress_knight(trial)
	if id != _applied_id or changed != "":
		last_change = changed      # (dressing in the same piece twice changes nothing the second time)
	_applied_id = id
	if changed == "body":
		_rig_ready()
	else:
		_apply_stance()
	_tag.text = ("ON THE KNIGHT: PREVIEW" if previewing != "" else "ON THE KNIGHT: EQUIPPED") if not entries.is_empty() else ""
	_tag.add_theme_color_override("font_color", UI.GOLD if previewing != "" else UI.DIM)
	return changed

## Dresses the knight in `id` once its models are in memory (loaded in the background; the row never waits for it).
func _preview_now(id: String, animate: bool) -> void:
	_preview_want = id
	_preview_animate = animate
	_preview_due = -1.0
	_preview_paths = _paths_for(id)
	_preview_waiting = true
	if ItemModel.ready(_preview_paths):
		_finish_preview()

func _paths_for(id: String) -> Array:
	return preview_paths(id)

## The model files the knight needs in memory before it can be dressed in `id` (loaded in the background).
static func preview_paths(id: String) -> Array:
	var it: Dictionary = Db.item(id)
	if it.is_empty():
		return []
	var out: Array = []
	var body := str(Game.profile.get("body", "m"))
	# (what the knight is dressed from: the rig still draws the older hand-held models)
	if Db.ARMOUR_SLOTS.has(str(it.slot)):
		out.append_array(ItemModel.paths(it, body))
	elif it.slot == "weapon":
		out.append(str(Duel.weapon_model(str(it.id)).weapon_model))
	elif it.slot == "shield":
		out.append("res://assets/models/%s.glb" % str(it.id))
	return out.filter(func(p): return ResourceLoader.exists(p))

func _finish_preview() -> void:
	var id := _preview_want
	_preview_waiting = false
	_preview_paths = []
	var before_cls := _weapon_class()
	var changed := apply_preview(slot, id)
	if _preview_animate and changed in ["weapon", "shield", "hands"] and slot in ["weapon", "shield"] and not Game.settings.reduce_motion:
		# what is in the hand has changed: the camera goes in on it for a moment (and stays in while more are tried)
		_pulse = PULSE
		_zoom_now()
	if not _preview_animate or changed == "" or changed == "body" or Game.settings.reduce_motion or _rapid:
		return
	# a deliberate change of what is in the hands: Recall for the advanced pieces, otherwise a short lower-and-raise
	var it: Dictionary = Db.item(id)
	if is_advanced(it) and play_recall(id):
		return
	var r := _rig()
	if r:
		if changed != "shield" and before_cls == _weapon_class() and PACK.get(before_cls, "") == "ss" and SkinDriver.has_clip("ss_unsheath"):
			var n := SkinDriver.clip_length("ss_unsheath")
			r.play_once("ss_unsheath", maxf(0.0, n - 0.45), n)
		else:
			r.dip()

static func is_advanced(it: Dictionary) -> bool:
	return bool(it.get("advanced", false)) or bool(it.get("recall", false)) or str(it.get("rarity", "")) == "legendary"

## The Recall presentation for advanced pieces, when that effect exists (`src/fx/recall.gd`, static
## `play(rig, item_id, short)`). Returns false when it does not, and the caller falls back to the short swap.
func play_recall(item_id: String) -> bool:
	var path := "res://src/fx/recall.gd"
	if not ResourceLoader.exists(path) or _rig() == null:
		return false
	var script = load(path)
	if not (script is Script):
		return false
	for m in (script as Script).get_script_method_list():
		if str(m.name) == "play" and (int(m.flags) & METHOD_FLAG_STATIC) != 0 and (m.args as Array).size() >= 2:
			script.callv("play", [_rig(), item_id, true].slice(0, (m.args as Array).size()))
			return true
	return false

## A cut for the weapon in hand: the preferred clip for its pack, else the shortest attack in the metadata
## that winds up from the stance and recovers to it without travelling.
func attack_clip(cls: String) -> String:
	var pack: String = str(PACK.get(cls, "ss"))
	var pref: String = str(ATTACK_PREFER.get(pack, ""))
	if SkinDriver.has_clip(pref) and str(_clip_meta.get(pref, {}).get("kind", "attack")) == "attack":
		return pref
	var best := ""
	var best_len := 1e9
	for n: String in _clip_meta:
		var m: Dictionary = _clip_meta[n]
		if str(m.get("pack", "")) != pack or str(m.get("kind", "")) != "attack" or bool(m.get("root_motion", false)):
			continue
		if float(m.get("hip_travel", 0.0)) > 0.5 or m.get("windup") == null or float(m.windup) < 0.25 or float(m.get("recovery", 0.0)) < 0.3:
			continue
		if float(m.length) < best_len and SkinDriver.has_clip(n):
			best = n
			best_len = float(m.length)
	return best if best != "" else ("sword_attack" if SkinDriver.has_clip("sword_attack") else "")

func preview_attack() -> bool:
	var r := _rig()
	var clip := attack_clip(_weapon_class())
	if r == null or clip == "":
		return false
	r.idle_clip = str(IDLE.get(_weapon_class(), "ss_idle"))
	var ok := r.play_once(clip)
	var wind: float = float(_clip_meta.get(clip, {}).get("windup", 0.3)) if _clip_meta.get(clip, {}).get("windup") != null else 0.3
	get_tree().create_timer(wind).timeout.connect(func(): Sfx.play("swing", -8.0))
	_after_act()
	return ok

func preview_block() -> bool:
	var r := _rig()
	if r == null or not r.has_shield:
		return false
	r.idle_clip = "ss_idle"
	var ok := r.play_once("ss_block", 0.0, -1.0, "ss_block_idle", 1.3)
	Sfx.play("armor", -10.0)
	_after_act()
	return ok

func _after_act() -> void:
	var r := _rig()
	if r and not r.act_finished.is_connected(_apply_stance):
		r.act_finished.connect(_apply_stance)

## Mastery of the piece in the middle, in the right-hand panel: the marks, how far, and its forge level.
func _fill_mastery(e: Dictionary, it: Dictionary, _lvl: int) -> void:
	GearUI.clear(_mastery)
	_mastery.visible = not (e.locked or it.is_empty())
	if not _mastery.visible:
		return
	if cat != "" and it.slot == "weapon":
		# Progression v2: the blade's own track, three tiers (knowledge, technique, ability); the bar runs to the next
		var wm := Game.weapon_mastery(str(e.id))
		var t := int(wm.tier)
		var top: bool = t >= 3
		_mastery.add_child(UI.label(["MASTERY", "KNOWLEDGE", "TECHNIQUE", "ABILITY"][clampi(t, 0, 3)], 18, UI.GOLD if t > 0 else UI.DIM, "head"))
		var marks := InvGlyph.new("marks", UI.GOLD, t, 16.0)
		marks.total = 3
		_mastery.add_child(marks)
		var tbar := UI.bar(UI.GOLD if top else UI.GOLD_DIM.lightened(0.25), 8.0)
		tbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var goal := int(wm.need[mini(t, wm.need.size() - 1)])
		tbar.max_value = maxi(goal, 1)
		tbar.value = mini(int(wm.points), goal)
		_mastery.add_child(tbar)
		_mastery.add_child(UI.label("%d/%d" % [int(wm.points), goal], 18, UI.GOLD if top else UI.BONE, "bold"))
		return
	var tier := Game.mastery_tier(str(e.id))
	var need := maxi(Stats.mastery_needed(it), 1)
	var have := Game.mastery_points(str(e.id))
	var done: bool = tier == 3 or have >= need
	_mastery.add_child(UI.label("MASTERED" if done else "MASTERY", 18, UI.GOLD if done else UI.DIM, "head"))
	var bar := UI.bar(UI.GOLD if done else UI.GOLD_DIM.lightened(0.25), 8.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = need
	bar.value = mini(have, need)
	_mastery.add_child(bar)
	_mastery.add_child(UI.label("%d/%d" % [have, need], 18, UI.GOLD if done else UI.BONE, "bold"))

## What an empty slot says (only the off hand is empty for every knight: nothing is made for it yet).
static func empty_note(s: String) -> String:
	if s == "offhand":
		var w = Game.profile.get("equipped", {}).get("weapon")
		if w != null and str(Db.item(str(w)).get("cls", "")) == "dual":
			return "Your paired blades fill both hands"
		return "Nothing is made for the off hand yet"
	return "Nothing of this kind yet. The road provides."

# ================================================================ Progression v2 (rpg2): parts, sockets, cores
## What is worn in a category: its first part with something in it (a blade, a cuirass, a relic), else null.
func _worn_in(c: String) -> Variant:
	for s: String in Progression.category(c).get("slots", []):
		var id = Game.profile.equipped.get(s)
		if id != null:
			return id
	return null

## The column has moved onto another part of the category (from the cuirasses to the pauldrons): the camera, the
## stance and the part tabs follow it; the column itself is not rebuilt.
func _follow_part() -> void:
	if cat == "" or cat == "core" or entries.is_empty() or carousel.index >= entries.size():
		return
	var s := str(entries[carousel.index].slot)
	if s == slot:
		return
	slot = s
	_act.disabled = slot not in ["weapon", "shield"]
	_apply_stance()
	_set_focus(focused)
	_fill_parts()

## The socket Equip sets a relic in: the one chosen above the column, while it is open.
func _socket_target() -> String:
	return socket if socket == "relic" or Game.relic_socket_open(socket) else "relic"

## The part tabs above a category's column: each part's name and what is worn in it (a relic socket Orren has not
## opened says so, and takes you to his bench).
func _fill_parts() -> void:
	if _parts == null:
		return
	GearUI.clear(_parts)
	var slots: Array = Progression.category(cat).get("slots", []) if cat != "" else []
	_parts.visible = slots.size() > 1
	if not _parts.visible:
		return
	for s: String in slots:
		var on: bool = (_socket_target() == s) if cat == "relic" else (s == slot)
		var locked: bool = cat == "relic" and not Game.relic_socket_open(s)
		var worn = Game.profile.equipped.get(s)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = PARTS_H
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_contents = true
		b.tooltip_text = str(PART_NAME[s]) + (": opened by Orren" if locked else "")
		for state: String in ["normal", "hover", "pressed"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.5, 0.42, 0.26, 0.14) if on else Color(0.03, 0.03, 0.036, 0.82 if state != "pressed" else 0.95)
			sb.border_color = UI.GOLD if on else Color(0.3, 0.27, 0.2, 0.8)
			sb.border_width_bottom = 3 if on else 1
			sb.border_width_top = 1
			sb.border_width_left = 1
			sb.border_width_right = 1
			b.add_theme_stylebox_override(state, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 12
		v.offset_right = -10
		v.offset_top = 6
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 6)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if locked:
			head.add_child(InvGlyph.new("lock", UI.DIM, 0, 15.0))
		head.add_child(_clipped(str(PART_NAME[s]).to_upper(), 16, UI.GOLD if on else UI.DIM, "head"))
		v.add_child(head)
		var sub := "Orren opens it" if locked else (str(Db.item(str(worn)).name) if worn != null else "Nothing worn")
		v.add_child(_clipped(sub, 19, UI.BONE if worn != null else UI.DIM, "bold" if worn != null else "body"))
		b.add_child(v)
		b.pressed.connect(func(): _part_pressed(s))
		_parts.add_child(b)

## A part tab: the column goes to what is worn in that part (else its first piece). A relic socket is chosen as the
## one Equip sets a relic in; a closed one takes you to Orren, who opens it.
func _part_pressed(s: String) -> void:
	Sfx.play("ui_tap", -6.0)
	if cat == "relic":
		if not Game.relic_socket_open(s):
			host.call("open_forge_service", "socket", "")
			return
		socket = s
	var worn = Game.profile.equipped.get(s)
	var at := -1
	for i in entries.size():
		if worn != null and str(entries[i].id) == str(worn):
			at = i
			break
		if at < 0 and str(entries[i].slot) == s:
			at = i
	if at >= 0 and at != carousel.index:
		carousel.jump(at)
		_on_centred(at)
		_on_settled(at)
	else:
		_fill_parts()
		_fill_detail()

## The card's lines for a blade: its role and reach (against the blade in hand), its finish, Orren's line and the core
## in its pommel. For a part of a category, which part it is; for a relic, the socket it is set in.
func _fill_rpg(e: Dictionary, it: Dictionary) -> void:
	GearUI.clear(_rpg)
	_rpg.visible = false
	if bool(e.dark) or it.is_empty():
		return
	var id := str(e.id)
	if it.slot == "weapon":
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var role := str(it.get("role", ""))
		h.add_child(UI.label((role if role != "" else str(Db.classes[it.cls].name)).to_upper(), 17, UI.GOLD_DIM.lightened(0.35), "head"))
		var reach := Game.weapon_reach(id)
		var held := Game.weapon_reach()
		var same: bool = Game.is_equipped(id) or is_equal_approx(reach, held)
		var col: Color = UI.BONE if same else (GOOD if reach > held else BAD)
		h.add_child(UI.label("·  REACH ×%.2f" % reach, 17, col, "head"))
		if not same:
			h.add_child(InvGlyph.new("up" if reach > held else "down", col, 0, 12.0))
		_rpg.add_child(h)
		var fin = it.get("finish")
		if fin is Dictionary and str(fin.get("text", "")) != "":
			_rpg.add_child(_wrapped(str(fin.text), 17, UI.DIM, 2))
		if str(it.get("line", "")) != "":
			_rpg.add_child(_wrapped("Orren: \u201c%s\u201d" % str(it.line), 18, UI.GOLD_DIM.lightened(0.35), 2))
		if Game.owns(id):
			var c := Game.core_in(id)
			_rpg.add_child(_clipped(("Core: " + _core_summary(c)) if not c.is_empty() else "Core housing empty", 18, UI.BONE if not c.is_empty() else UI.DIM))
	elif Progression.category(cat).get("parts", {}).has(str(it.slot)):
		_rpg.add_child(_clipped("%s  ·  part of the %s" % [str(PART_NAME.get(it.slot, it.slot)), str(Progression.category(cat).name).to_lower()], 17, UI.DIM))
	elif cat == "relic":
		for s: String in ["relic", "ring"]:
			if Game.profile.equipped.get(s) == id:
				_rpg.add_child(_clipped("Set in " + str(PART_NAME[s]).to_lower(), 17, UI.GOLD_DIM.lightened(0.35)))
	_rpg.visible = _rpg.get_child_count() > 0

## The blade in hand has an empty housing and the house holds a core: Orren offers to move it there.
func _fill_offer(id: String) -> void:
	if not Game.core_in(id).is_empty():
		return
	var mv := _movable_core(id)
	if mv == "":
		return
	var c: Dictionary = Game.cores()[mv]
	var cost := Game.set_core_cost(mv)
	var block := Game.set_core_block(mv, id)
	var price := "FREE" if int(cost.get("gold", 0)) <= 0 else "%d GOLD" % int(cost.gold)
	_offer.text = ("HAVE ORREN MOVE THE CORE" if str(c.set_in) != "" else "HAVE ORREN SET THE CORE") + "  ·  " + price
	_offer.disabled = block != ""
	_offer.tooltip_text = block if block != "" else "Orren unseats the core and sets it in this blade's housing"
	_offer.set_meta("core", mv)
	_offer.visible = true
	var ready: Array = []
	for a: String in c.active:
		ready.append(str(Progression.ability(a).get("name", a)))
	_hint.text = "The %s%s brings %s." % [_core_name(c).to_lower(), (" in " + str(Db.item(str(c.set_in)).name)) if str(c.set_in) != "" else "",
		", ".join(ready) if not ready.is_empty() else "no ability yet"] + ("  " + block if block != "" else "")
	_hint.add_theme_color_override("font_color", BAD if block != "" else UI.GOLD_DIM.lightened(0.25))
	_hint.visible = true

## The core Orren would move into `weapon`: the heir's keyed core first, else any other the house holds.
func _movable_core(weapon: String) -> String:
	var best := ""
	for cid: String in _core_ids():
		var c: Dictionary = Game.cores()[cid]
		if bool(c.retired) or str(c.set_in) == weapon or str(c.kind) == "master":
			continue
		if best == "" or (str(c.kind) == "keyed" and str(Game.cores()[best].kind) != "keyed"):
			best = cid
	return best

func _move_core() -> void:
	var w = Game.profile.equipped.get("weapon")
	var mv := str(_offer.get_meta("core", ""))
	if w == null or mv == "":
		return
	if Game.set_core(mv, str(w)):
		Sfx.play("loot", -6.0)

# ---------------------------------------------------------------- cores
func _core_name(c: Dictionary) -> String:
	return str(Db.progression.get("cores", {}).get("kinds", {}).get(str(c.get("kind", "")), {}).get("name", "Core"))

func _level_name(c: Dictionary) -> String:
	var lvl := int(c.get("level", 0))
	for l: Dictionary in Db.progression.get("cores", {}).get("levels", []):
		if int(l.level) == lvl:
			return str(l.name)
	return "Untuned"

## "Keyed core · Tuned · Singing Edge ready"
func _core_summary(c: Dictionary) -> String:
	var ready: Array = []
	for a: String in c.get("active", []):
		ready.append(str(Progression.ability(a).get("name", a)))
	return "%s · %s · %s" % [_core_name(c), _level_name(c), (", ".join(ready) + " ready") if not ready.is_empty() else "no ability ready"]

func _core_in_hand() -> String:
	return str(Game.core_in().get("id", ""))

## The house's cores: the one in the blade in hand, then those set in other blades, then the unset, then the retired.
func _core_ids() -> Array:
	var hand := _core_in_hand()
	var rank := func(cid: String) -> int:
		var c: Dictionary = Game.cores()[cid]
		return 3 if bool(c.retired) else (0 if cid == hand else (1 if str(c.set_in) != "" else 2))
	var ids: Array = Game.cores().keys()
	ids.sort_custom(func(a, b): return rank.call(a) < rank.call(b) if rank.call(a) != rank.call(b) else str(a) < str(b))
	return ids

## How an ability charges, in words: "3 perfect parries".
const CHARGE_WORDS := {"perfect_parry": ["perfect parry", "perfect parries"], "perfect_block": ["timed block", "timed blocks"],
	"dodge": ["dodge", "dodges"], "hit": ["cut that lands", "cuts that land"], "stagger": ["stagger", "staggers"]}
static func charge_text(ab: String) -> String:
	var ch: Dictionary = Progression.ability(ab).get("charge", {})
	var n := int(ch.get("need", 1))
	var w: Array = CHARGE_WORDS.get(str(ch.get("on", "")), [str(ch.get("on", "")), str(ch.get("on", ""))])
	return "%d %s" % [n, w[0] if n == 1 else w[1]]

func _build_cores() -> void:
	_cores = UI.panel(Color(0.024, 0.024, 0.03, 0.9), Color(0.26, 0.24, 0.19))
	_cores.get_theme_stylebox("panel").set_content_margin_all(10)
	UI.full(_cores)
	_cores.anchor_right = CARD_AT / LEFT_W     # (ends short of the card)
	_cores.offset_top = 38.0
	_cores.offset_right = -14.0
	_cores.visible = false
	_case.add_child(_cores)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cores.add_child(sc)
	_core_list = VBoxContainer.new()
	_core_list.add_theme_constant_override("separation", 8)
	_core_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_core_list)

## The list of cores: each with its level, where it is set, and its abilities as chips (a thick gold edge: held ready;
## a tap holds one ready or lets it go; when every place is taken the oldest gives way).
func _fill_cores() -> void:
	GearUI.clear(_core_list)
	var ids := _core_ids()
	if ids.is_empty():
		_core_list.add_child(UI.wrapped("No weapon core is held yet. The house core stays in the Warden's Blade; the Engine writes a keyed copy into an heir's blade, and Orren can clear a guardian core into a blank one.", 20, UI.DIM, 0))
		var to := _wide("TO ORREN'S BENCH", _core_list)
		to.pressed.connect(func(): host.call("open_forge_service", "core", ""))
		return
	var hand := _core_in_hand()
	for cid: String in ids:
		var c: Dictionary = Game.cores()[cid]
		var sel: bool = cid == core_sel
		var p := UI.panel(Color(0.1, 0.09, 0.07, 0.95) if sel else Color(0.05, 0.05, 0.06, 0.9), UI.GOLD if sel else Color(0.24, 0.22, 0.18))
		p.get_theme_stylebox("panel").set_content_margin_all(8)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		p.add_child(v)
		var hb := Button.new()
		hb.flat = true
		hb.focus_mode = Control.FOCUS_NONE
		hb.custom_minimum_size.y = UI.TAP
		hb.tooltip_text = "Look at this core"
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hb.add_child(h)
		h.add_child(InvGlyph.new("core", UI.GOLD if sel else UI.BONE, 0, 30.0))
		var nv := VBoxContainer.new()
		nv.add_theme_constant_override("separation", -4)
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nv.alignment = BoxContainer.ALIGNMENT_CENTER
		nv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(nv)
		nv.add_child(_clipped(_core_name(c).to_upper(), 20, UI.GOLD if sel else UI.BONE, "head"))
		var where := "Retired: its bearer is gone" if bool(c.retired) else ("In the blade in hand, " + str(Db.item(str(c.set_in)).name) if cid == hand
			else ("Set in " + str(Db.item(str(c.set_in)).name) if str(c.set_in) != "" else "Not set in a blade"))
		nv.add_child(_clipped(where, 17, UI.DIM))
		var marks := InvGlyph.new("marks", UI.GOLD, int(c.level), 16.0)
		marks.total = 3
		h.add_child(marks)
		h.add_child(UI.label(_level_name(c), 18, UI.GOLD if int(c.level) > 0 else UI.DIM, "bold"))
		hb.pressed.connect(func():
			Sfx.play("ui_tap", -6.0)
			core_sel = cid
			_fill_core_card())
		v.add_child(hb)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		v.add_child(flow)
		for ab: String in c.abilities:
			flow.add_child(_ability_chip(cid, c, ab))
		if (c.abilities as Array).is_empty():
			flow.add_child(UI.label("No ability learned yet", 18, UI.DIM))
		v.add_child(UI.label("%d of %d held ready" % [(c.active as Array).size(), Progression.slots(c)], 17, UI.DIM))
		_core_list.add_child(p)

func _ability_chip(cid: String, c: Dictionary, ab: String) -> Button:
	var on: bool = (c.active as Array).has(ab)
	var b := _btn(str(Progression.ability(ab).get("name", ab)), 0, 18)
	b.custom_minimum_size.y = UI.TAP
	b.disabled = bool(c.retired)
	b.tooltip_text = "%s Charges on %s." % [str(Progression.ability(ab).get("text", "")), charge_text(ab)]
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.42, 0.34, 0.18, 0.32) if on else Color(0.04, 0.04, 0.05, 0.9)
		sb.border_color = UI.GOLD if on else Color(0.3, 0.28, 0.24)
		sb.set_border_width_all(3 if on else 1)
		sb.set_corner_radius_all(3)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", UI.GOLD if on else UI.BONE)
	b.pressed.connect(func(): _toggle_ready(cid, ab))
	return b

## Holds an ability ready in a core, or lets it go; with every place taken, the one held longest gives way.
func _toggle_ready(cid: String, ab: String) -> void:
	var c: Dictionary = Game.cores().get(cid, {})
	if c.is_empty() or bool(c.retired) or not (c.abilities as Array).has(ab):
		return
	var act: Array = (c.active as Array).duplicate()
	if act.has(ab):
		act.erase(ab)
	else:
		if act.size() >= Progression.slots(c):
			act.pop_front()
		act.append(ab)
	core_sel = cid
	if Game.set_core_abilities(cid, act):
		Sfx.play("ui_confirm", -6.0)
	_fill_core_card()

## The card for the core looked at, its figures against the core in the blade in hand (they change as abilities are
## held ready or let go, and as cores are moved).
func _fill_core_card() -> void:
	_fill_cores()
	GearUI.clear(_mastery)
	_mastery.visible = false
	GearUI.clear(_rpg)
	for holder: Control in [_stats, _keys]:
		GearUI.clear(holder)
	for c2 in _meta.get_children():
		_meta.remove_child(c2)
		c2.queue_free()
	_offer.visible = false
	_more.disabled = true
	_extra.visible = false
	_tag.text = ""
	var c: Dictionary = Game.cores().get(core_sel, {})
	var hand_id := _core_in_hand()
	var w = Game.profile.equipped.get("weapon")
	var blade := str(Db.item(str(w)).get("name", "the blade")) if w != null else "the blade"
	_upgrade.disabled = false
	_upgrade.text = "TUNE"
	_upgrade.tooltip_text = "Orren tunes cores at his bench"
	if c.is_empty():
		_name.text = "WEAPON CORES"
		_name.add_theme_color_override("font_color", UI.DIM)
		_state.text = "NONE HELD"
		_state.add_theme_color_override("font_color", UI.DIM)
		_seal.state = "owned"
		_seal.color = Color(0.3, 0.3, 0.32)
		_seal.queue_redraw()
		_meta.visible = false
		_rpg.visible = false
		var bc: Dictionary = Db.progression.get("cores", {}).get("blank", {})
		_hint.text = "Orren clears a guardian core into a blank one for %d gold." % int(bc.get("gold", 0))
		_hint.add_theme_color_override("font_color", UI.GOLD_DIM.lightened(0.25))
		_hint.visible = true
		_equip.text = "SET IN BLADE"
		_equip.disabled = true
		_upgrade.text = "TO ORREN"
		return
	var in_hand: bool = core_sel == hand_id
	var retired := bool(c.retired)
	_name.text = _core_name(c).to_upper()
	_name.add_theme_color_override("font_color", UI.BONE if not retired else UI.DIM)
	_state.text = "RETIRED" if retired else ("IN THE BLADE IN HAND" if in_hand else ("SET IN " + str(Db.item(str(c.set_in)).name).to_upper() if str(c.set_in) != "" else "NOT SET IN A BLADE"))
	_state.add_theme_color_override("font_color", UI.GOLD if in_hand else UI.DIM)
	_seal.state = "equipped" if in_hand else "owned"
	_seal.color = UI.GOLD_DIM.lightened(0.2)
	_seal.queue_redraw()
	_meta.visible = true
	var marks := InvGlyph.new("marks", UI.GOLD, int(c.level), 15.0)
	marks.total = 3
	_meta.add_child(marks)
	_meta.add_child(_clipped("%s · level %d of 3" % [_level_name(c), int(c.level)], 20, UI.GOLD if int(c.level) > 0 else UI.BONE))
	# the record it keeps
	var lg: Dictionary = c.get("log", {})
	var gn := (lg.get("guardians", []) as Array).size()
	_rpg.add_child(_clipped("%d win%s · %d guardian%s" % [int(lg.get("wins", 0)), "" if int(lg.get("wins", 0)) == 1 else "s", gn, "" if gn == 1 else "s"], 17, UI.DIM))
	var rec_names := {"key": "the key", "family_log": "the family's log", "taren_deposit": "Taren's deposit", "second_heir_log": "the second heir's log"}
	var recs: Array = []
	for r: String in c.get("records", []):
		recs.append(str(rec_names.get(r, r)))
	if not recs.is_empty():
		_rpg.add_child(_wrapped("Holds " + ", ".join(recs), 17, UI.DIM, 2))
	_rpg.visible = true
	# its figures, against the core in hand
	var h: Dictionary = Game.cores().get(hand_id, {})
	var same: bool = in_hand or h.is_empty()
	var figs := [["Held ready", (c.active as Array).size(), (h.get("active", []) as Array).size(), "%d of %d" % [(c.active as Array).size(), Progression.slots(c)]],
		["Charges sooner", int(Progression.charge_pct(c)), int(Progression.charge_pct(h)) if not h.is_empty() else 0, "%d%%" % int(Progression.charge_pct(c))],
		["Abilities learned", (c.abilities as Array).size(), (h.get("abilities", []) as Array).size(), str((c.abilities as Array).size())]]
	for f: Array in figs:
		var d := int(f[1]) - int(f[2])
		var col: Color = UI.BONE if same or d == 0 else (GOOD if d > 0 else BAD)
		_put_row(_keys, [str(f[0]), str(f[3]), col, 0 if same else signi(d), "" if same or d == 0 else ("+" if d > 0 else "−") + str(absi(d))], 20)
	var ready: Array = []
	for a: String in c.active:
		ready.append("%s (%s)" % [str(Progression.ability(a).get("name", a)), charge_text(a)])
	_hint.text = ("Ready: " + ", ".join(ready)) if not ready.is_empty() else "No ability held ready: tap one in the list"
	_hint.add_theme_color_override("font_color", UI.GOLD_DIM.lightened(0.25))
	_hint.visible = true
	# what can be done with it
	if retired:
		_equip.text = "RETIRED"
		_equip.disabled = true
		_upgrade.disabled = true
	elif in_hand:
		_equip.text = "IN HAND"
		_equip.disabled = true
	else:
		var cost := Game.set_core_cost(core_sel)
		var block := Game.set_core_block(core_sel, str(w))
		_equip.text = "SET IN BLADE"
		_equip.disabled = block != ""
		_hint.text += ".  Orren sets it in %s %s." % [blade, "for nothing" if int(cost.get("gold", 0)) <= 0 else "for %d gold" % int(cost.gold)]
	if not retired and Game.core_upgrade_next(core_sel).is_empty():
		_upgrade.text = "PERFECTED"
		_upgrade.disabled = true

# ---------------------------------------------------------------- camera
## Close up on the slot's part (true) or back to the portrait / the whole knight (false). The knight is turned to
## show the part either way.
func _set_focus(on: bool) -> void:
	focused = on and str(FOCUS[slot][0]) != ""
	_zoom_now()
	_focus_btn.text = "STEP BACK" if focused else "CLOSE UP"
	_focus_btn.disabled = str(FOCUS[slot][0]) == ""
	_full_btn.text = "PORTRAIT" if view == "full" else "FULL BODY"
	backdrop.knight_yaw = wrapf(PI + float(FOCUS[slot][1]) + (stage_view.yaw_user if stage_view else 0.0), -PI, PI)
	backdrop.turn_knight(0.0)

## "portrait" (the slot's own framing: crown to knee, or the legs) or "full" (the whole knight).
func _set_view(v: String) -> void:
	view = v
	_set_focus(false)

func _close_zoom() -> float:
	return float(CLOSE.get(slot, FOCUS[slot][3]))

func _zoom_now() -> void:
	if stage_view:
		stage_view.zoom = _close_zoom() if (focused or _pulse > 0.0) and str(FOCUS[slot][0]) != "" else 1.0

## The window the knight is seen in: the right of the screen, beside the card, from the top edge to the bottom.
func stage_rect() -> Rect2:
	var vs := get_viewport().get_visible_rect().size
	var x0: float = _card.get_global_rect().end.x if _card else vs.x * 0.7
	return Rect2(x0, 0.0, maxf(vs.x - x0, 16.0), vs.y)

func _aim(snap: bool) -> void:
	if stage_view == null:
		return
	var vs := get_viewport().get_visible_rect().size
	var win := stage_rect()
	var cx := win.get_center().x - 12.0
	var head_y := 58.0                       # the crown comes no higher than the foot of the hub's top row
	var r: Rect2
	if view == "full" or focused or _pulse > 0.0:
		# the whole knight, standing between the top row and the bottom edge (a close-up closes in from there)
		var h := vs.y - head_y - 10.0
		r = Rect2(cx - h * 0.5, head_y, h, h)
		if _pulse > 0.0 and not focused:
			# the look at a blade that has just changed: the middle of the blade is brought level with the middle of the window and half way toward it (the arm that holds it stays in the picture)
			# (KnightStage only draws the part toward the rectangle's middle, so the rectangle is moved the rest of the way)
			var z := stage_view.zoom
			var u := clampf((KnightStage.ZOOM_MAX - z) / (KnightStage.ZOOM_MAX - KnightStage.ZOOM_MIN), 0.0, 1.0)
			var off: Vector3 = (stage_view.bone_point(str(FOCUS[slot][0])) - Vector3(0, (stage_view.knight_top() + 0.04) * 0.5, 0)) * (1.0 - u)
			var ppm_z := h / (stage_view.knight_top() + 0.16) / maxf(z, 0.1)
			r.position += Vector2(-off.x * 0.45, off.y) * ppm_z + Vector2(0, vs.y * 0.5 - r.get_center().y)
	else:
		# the portrait: KnightStage fits the whole figure into the rectangle it is given, so it is given one that runs
		# off the bottom of the screen by as much as is not to be seen
		var top := stage_view.knight_top()
		var span: Array = FRAME.get(slot, PORTRAIT)
		var lo := float(span[0])
		var hi := float(span[1]) if float(span[1]) > 0.0 else top + 0.08 + float(span[1])
		var ppm := (vs.y - head_y) / maxf(hi - lo, 0.2)
		var h2 := ppm * (top + 0.16)
		var floor_y := vs.y + ppm * (lo + 0.06)
		r = Rect2(cx - h2 * 0.5, floor_y - h2, h2, h2)
	stage_view.aim(r, vs, str(FOCUS[slot][0]), snap)

func _pad_input(e: InputEvent) -> void:
	if stage_view == null:
		return
	if stage_view.handle(e) == "double":
		_set_focus(not focused)
		return
	if _pulse <= 0.0:
		focused = stage_view.zoom < 0.99
		_focus_btn.text = "STEP BACK" if focused else "CLOSE UP"

# ---------------------------------------------------------------- inspect
func _open_inspect() -> void:
	if entries.is_empty() or (inspect and is_instance_valid(inspect)):
		return
	var e: Dictionary = entries[carousel.index]
	inspect = ArmoryInspect.new(e, str(Game.profile.get("body", "m")), note_for(Db.item(str(e.id))))
	(host.get("layer") as Node).add_child(inspect)

# ================================================================ per frame
func _process(delta: float) -> void:
	_clock += delta
	if _detail_due >= 0.0:
		_detail_due -= delta
		if _detail_due < 0.0:
			_fill_detail()
	if _preview_due >= 0.0:
		_preview_due -= delta
		if _preview_due < 0.0:
			_preview_now(_preview_want, true)
	if _preview_waiting and ItemModel.ready(_preview_paths):
		_finish_preview()
	if _pulse > 0.0:
		_pulse -= delta
		if _pulse <= 0.0:
			_zoom_now()
	if _hold >= 0.0:
		_hold += delta
		if _hold > 0.5:
			_hold = -1.0
			Sfx.play("ui_tap", -6.0)
			_show_more(true)
	var vs := get_viewport().get_visible_rect().size
	if not _wash.is_empty() and (_wash[0] as Control).size != Vector2(vs.x * 0.66, vs.y):
		(_wash[0] as Control).position = Vector2.ZERO
		(_wash[0] as Control).size = Vector2(vs.x * 0.66, vs.y)
		(_wash[1] as Control).position = Vector2(0, vs.y - 170.0)
		(_wash[1] as Control).size = Vector2(vs.x, 170.0)
		_size_tiles()
	_aim(_first_frame)
	_first_frame = false
	_run_demo(delta)

# ================================================================ scripted input for captures
## --armory_demo=<t>:<action>[:<a>[:<b>]],...   e.g. 2:slot:chest,4:drag:-320:0.5,7:attack
##   slot:<slot>  item:<id>  goto:<index>  drag:<pixels>:<seconds> (a whole swipe)  hold:<pixels>:<seconds> (finger stays down)
##   release  compare  inspect  close  attack  block  grid  equip  fav  sort  focus  full  portrait  more  less
##   zoom:<factor>  turn:<radians>  upgrade        (drags run down the column: negative pixels bring the next piece up)
func _run_demo(delta: float) -> void:
	if not _demo_drag.is_empty():
		var g: Dictionary = _demo_drag
		g.t += delta
		var u := clampf(float(g.t) / maxf(float(g.dur), 0.01), 0.0, 1.0)
		carousel.drag_move(float(g.x0) + float(g.px) * u)
		if u >= 1.0:
			if bool(g.release):
				carousel.drag_end(float(g.x0) + float(g.px))
			_demo_drag = {}
	while not _demo.is_empty() and _clock >= float(_demo[0][0]):
		var st: Array = _demo.pop_front()
		var a := str(st[2])
		match str(st[1]):
			"slot": _enter_slot(a)
			"item":
				for i in entries.size():
					if str(entries[i].id) == a:
						carousel.go_to(i)
			"goto": carousel.go_to(int(a))
			"drag", "hold":
				var x0 := carousel.size.y * 0.5
				carousel.drag_begin(x0)
				_demo_drag = {"x0": x0, "px": float(a), "dur": float(st[3]) if str(st[3]) != "" else 0.4, "t": 0.0, "release": str(st[1]) == "drag"}
			"release": carousel.drag_end(carousel._last_x)
			"compare": _compare.pressed.emit()
			"inspect": _open_inspect()
			"close":
				if inspect and is_instance_valid(inspect):
					inspect.queue_free()
			"attack": preview_attack()
			"block": preview_block()
			"grid": _show_grid(_grid == null)
			"equip": _do_equip()
			"fav": _fav.pressed.emit()
			"sort": _sort.pressed.emit()
			"focus": _set_focus(true)
			"full": _set_view("full")
			"portrait": _set_view("portrait")
			"more": _show_more(true)
			"less": _show_more(false)
			"zoom":
				stage_view.zoom = clampf(float(a), KnightStage.ZOOM_MIN, KnightStage.ZOOM_MAX)
				focused = stage_view.zoom < 0.99
			"turn": stage_view.turn(float(a))
			"upgrade": _upgrade.pressed.emit()
			# Progression v2:  cat:<id>  part:<slot> (a part tab, or a relic socket)  core:<index>  ready:<ability>  offer
			"cat": _enter_cat(a)
			"part": _part_pressed(a)
			"core":
				var ids := _core_ids()
				if int(a) < ids.size():
					core_sel = str(ids[int(a)])
					_fill_core_card()
			"ready": _toggle_ready(core_sel, a)
			"offer": _move_core()
