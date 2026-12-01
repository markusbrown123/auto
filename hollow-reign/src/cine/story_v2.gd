class_name StoryV2
extends RefCounted
## The revised Chapter I (docs/CHAPTER1_SCRIPT.md v3) behind the `story_v2` switch (CHAPTER1_IMPLEMENTATION_PLAN.md
## section 6). Off, nothing here is consulted and Phone Test 03 plays as it is.
##
## - Asked for by the dev argument `--story_v2` (also through user://dev_args.txt on a phone) or the setting
##   `Game.settings.story_v2` (a key requested from WS2; until it exists the argument is the way in).
## - New Legacy then writes the flag `story_v2` into the new profile, and from there the profile carries it: a save
##   made under the revised chapter stays in it, and every Phone Test 03 save (no flag) stays in Phone Test 03.
## - The lines are data/dialogue_v2.json, laid over data/dialogue.json by Story for a profile with the flag.
## - Progress through the chapter is the flag `ch1_at` (the unit reached, "1.1" to "1.13b", then "end"); the objective
##   shown for it is data/quests.json "chapter1_v2". Sequences that have been played leave `ch1_seen_<unit>`.

const FLAG := "story_v2"
const AT := "ch1_at"

static var _q: Dictionary = {}
static var inserts: Array = []        ## words-on-screen lines shown since launch, in order (tests)

## Whether a new legacy should start the revised chapter.
static func requested(args: Dictionary = {}) -> bool:
	return args.has(FLAG) or OS.get_cmdline_user_args().has("--" + FLAG) or bool(Game.settings.get(FLAG, false))

## Whether the profile in play is on the revised chapter.
static func on() -> bool:
	return not Game.profile.is_empty() and Game.profile.flags.has(FLAG)

## Puts the new profile on the revised chapter (New Legacy only).
static func begin() -> void:
	if Game.profile.is_empty():
		return
	Game.profile.flags[FLAG] = true
	Game.profile.flags[AT] = "1.0"
	Game.save()

# ================================================================ the chapter's units and objectives
static func units() -> Array:
	return Story.v2_raw.get("units", [])

static func unit(id: String) -> Dictionary:
	for u: Dictionary in units():
		if str(u.id) == id:
			return u
	return {}

## The unit the profile has reached is now `id` (never moves backwards past a later one already reached).
static func reach(id: String) -> void:
	if not on():
		return
	var order: Array = units().map(func(u): return str(u.id)) + ["end"]
	if order.find(id) >= order.find(at()):
		Game.profile.flags[AT] = id

static func at() -> String:
	return str(Game.profile.flags.get(AT, "1.0")) if on() else ""

static func seen(id: String) -> bool:
	return on() and Game.profile.flags.has("ch1_seen_" + id)

static func mark_seen(id: String) -> void:
	if on():
		Game.profile.flags["ch1_seen_" + id] = true
		Game.save()

static func _quests() -> Dictionary:
	if _q.is_empty():
		var v = JSON.parse_string(FileAccess.get_file_as_string("res://data/quests.json"))
		_q = v.get("chapter1_v2", {}) if v is Dictionary else {}
	return _q

## The objective for a unit ("" where there is nothing to do); the profile's own unit by default.
static func objective(id: String = "") -> String:
	if id == "":
		id = at()
	for o: Dictionary in _quests().get("objectives", []):
		if str(o.unit) == id:
			return str(o.text)
	return ""

## The chapter's own wording of a journal task (the Voice, not Lyra, until the Cathedral).
static func quest_view(q: Dictionary) -> Dictionary:
	var over: Dictionary = _quests().get("quests", {}).get(str(q.get("id", "")), {})
	var giver := str(q.get("giver", ""))
	var renamed: String = str(_quests().get("givers", {}).get(giver, giver))
	if over.is_empty() and renamed == giver or Game.profile.flags.has("lyra_revealed"):
		return q
	var out := q.duplicate(true)
	out.merge(over, true)
	if not over.has("giver"):
		out.giver = renamed
	return out

## The chapter's own text for what a secret shows when it is found.
static func secret_found(id: String, text: String) -> String:
	return str(_quests().get("secrets", {}).get(id, {}).get("found", text))

# ================================================================ where the story stands (for the flow in main.gd)
## The Sentinel is behind the heir and the waystation has not been seen.
static func station_pending() -> bool:
	return on() and Game.profile.cleared.has("courtyard") and not seen("1.12")

static func reunion_pending() -> bool:
	return on() and seen("1.12") and not seen("1.13")

## The first leaving of the Lamphouse after the reunion: the close at the sea door.
static func close_pending() -> bool:
	return on() and seen("1.13") and not seen("1.13b")

# ================================================================ words on screen
## A line of words on screen (the letter, the records panel): a card held long enough to read twice, then gone.
## Await it. A tap after the first second moves on.
static func insert(host: Node, line_id: String) -> void:
	var line: Dictionary = Story.data.lines.get(line_id, {})
	if line.is_empty() or not host.is_inside_tree():
		return
	inserts.append(line_id)
	var layer := CanvasLayer.new()
	layer.layer = 62
	host.add_child(layer)
	var shade := UI.full(ColorRect.new()) as ColorRect
	shade.color = Color(0, 0, 0, 0.55)
	layer.add_child(shade)
	var paper := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#e6dcc4")
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 44
	sb.content_margin_right = 44
	sb.content_margin_top = 30
	sb.content_margin_bottom = 30
	paper.add_theme_stylebox_override("panel", sb)
	paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	paper.grow_horizontal = Control.GROW_DIRECTION_BOTH
	paper.grow_vertical = Control.GROW_DIRECTION_BOTH
	var words := UI.label(str(line.text), 30, Color("#2a2118"))
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.custom_minimum_size = Vector2(760, 0)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paper.add_child(words)
	layer.add_child(paper)
	layer.set_meta("text", str(line.text))
	var tapped := [false]
	shade.gui_input.connect(func(e):
		if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
			tapped[0] = true)
	paper.modulate.a = 0.0
	host.create_tween().tween_property(paper, "modulate:a", 1.0, 0.5)
	var hold := float(line.get("hold", 3.0))
	var t := 0.0
	while t < hold and not (tapped[0] and t > 1.0) and is_instance_valid(layer) and layer.is_inside_tree():
		await host.get_tree().process_frame
		t += host.get_process_delta_time()
	if is_instance_valid(layer):
		layer.queue_free()

## The objective, as a band across the top of the screen for a few seconds. Returns at once.
static func banner(host: Node, text: String, secs: float = 4.0) -> void:
	if text == "" or host == null or not host.is_inside_tree():
		return
	var layer := CanvasLayer.new()
	layer.layer = 61
	layer.name = "Objective"
	host.add_child(layer)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	box.offset_left = -520
	box.offset_right = 520
	box.offset_top = 60
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := UI.title("OBJECTIVE", 14, UI.DIM)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(head)
	var l := UI.title(text, 26, UI.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(l)
	layer.add_child(box)
	layer.set_meta("text", text)
	box.modulate.a = 0.0
	var tw := layer.create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 0.6)
	tw.tween_interval(secs)
	tw.tween_property(box, "modulate:a", 0.0, 0.8)
	tw.tween_callback(layer.queue_free)
