class_name CineSequence
extends Node
## story_v2: a unit of the revised Chapter I played from its shot list in data/dialogue_v2.json ("units", "beats"),
## where the set, the model or the screen it needs does not exist yet (CHAPTER1_IMPLEMENTATION_PLAN.md: the buried
## door, the pod and the cradle; the waystation; the Orren reunion; the close; "Who returns" until WS6's screen).
## A first form of the cinematic sequence format: the lines, the interactions, the words on screen and the objective
## are real and in their order; each shot is a caption over a dark frame, marked PLACEHOLDER, until it is filmed.
##
## Beats: {"shot": caption, "secs", "tint"} · {"say": scene} · {"insert": line} · {"act": label} ·
## {"choose": "body"|"name"|"blade", "title"} · {"objective": text} · {"silence": secs}.

signal finished

static var pick := {}                ## tests and dev: what an `auto` run chooses ({"body", "name", "blade"})

var uid := ""
var auto := false                    ## dev captures and tests: interactions answer themselves
var unit: Dictionary = {}
var cards: CineCards
var beat := -1                       ## the beat on show (tests)
var shown: Array = []                ## every caption, insert, act and objective shown, in order (tests)
var _ui: CanvasLayer
var _bg: ColorRect
var _tag: Label
var _caption: Label
var _panel: VBoxContainer
var _over := false
var _answer := []                    # what the interaction on show was answered with

static func make(unit_id: String) -> CineSequence:
	var s := CineSequence.new()
	s.uid = unit_id
	return s

func _ready() -> void:
	unit = StoryV2.unit(uid)
	_ui = CanvasLayer.new()
	_ui.layer = 30
	add_child(_ui)
	_bg = UI.full(ColorRect.new()) as ColorRect
	_bg.color = Color("#101214")
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_bg)
	_tag = UI.label("PLACEHOLDER  ·  %s  %s" % [uid, str(unit.get("title", ""))], 13, UI.DIM)
	_tag.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_tag.offset_left = 40
	_tag.offset_top = 28
	_ui.add_child(_tag)
	_caption = UI.label("", 22, UI.BONE)
	_caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_caption.offset_left = -560
	_caption.offset_right = 560
	_caption.offset_top = -170
	_caption.offset_bottom = 60
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_caption)
	_panel = VBoxContainer.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panel.offset_left = -420
	_panel.offset_right = 420
	_panel.offset_top = -200
	_panel.offset_bottom = 220
	_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_theme_constant_override("separation", 10)
	_ui.add_child(_panel)
	cards = CineCards.new()
	add_child(cards)
	cards.skip_pressed.connect(skip)
	StoryV2.reach(uid)
	_run()

func _run() -> void:
	await cards.fade(0.0, 0.8)
	var beats: Array = unit.get("beats", [])
	for i: int in beats.size():
		if _over:
			return
		beat = i
		var b: Dictionary = beats[i]
		if b.has("shot"):
			await _shot(str(b.shot), float(b.get("secs", 3.0)), str(b.get("tint", "")))
		elif b.has("say"):
			_caption.modulate.a = 0.35          # the last shot's caption stays behind the words, dimmed
			Story.play(str(b.say), true)
			while Story.busy and not _over:
				await get_tree().process_frame
		elif b.has("insert"):
			shown.append("insert:" + str(b.insert))
			await StoryV2.insert(self, str(b.insert))
		elif b.has("act"):
			await _act(str(b.act))
		elif b.has("choose"):
			await _choose(str(b.choose), str(b.get("title", "")))
		elif b.has("objective"):
			shown.append("objective:" + str(b.objective))
			StoryV2.banner(self, str(b.objective), 3.0)
			await _w(3.4)
		elif b.has("silence"):
			_caption.text = ""
			await _w(float(b.silence))
	if _over:
		return
	await cards.fade(1.0, 0.6)
	_end()

func _shot(text: String, secs: float, tint: String) -> void:
	shown.append("shot:" + text.left(40))
	if tint != "":
		create_tween().tween_property(_bg, "color", Color(tint), 0.6)
	_caption.text = text
	_caption.modulate.a = 0.0
	create_tween().tween_property(_caption, "modulate:a", 1.0, 0.5)
	await _w(secs)

## An interaction: one word on a button, answered by a tap.
func _act(label: String) -> void:
	shown.append("act:" + label)
	_caption.modulate.a = 0.35
	var b := UI.button(label, 22, 360)
	_panel.add_child(b)
	_answer = []
	b.pressed.connect(func():
		Sfx.play("ui_confirm", -4.0)
		_answer = [label])
	if auto:
		get_tree().create_timer(1.0).timeout.connect(func():
			if is_instance_valid(b):
				b.pressed.emit())
	while _answer.is_empty() and not _over:
		await get_tree().process_frame
	if is_instance_valid(b):
		b.queue_free()

# ================================================================ who returns (until WS6's screen exists)
var body := ""
var heir_name := ""
var blade := ""

func _clear_panel() -> void:
	for c: Node in _panel.get_children():
		c.queue_free()

func _choose(which: String, title: String) -> void:
	shown.append("choose:" + which)
	_caption.text = ""
	_clear_panel()
	_answer = []
	var head := UI.title(title, 30, UI.GOLD)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panel.add_child(head)
	var names: Dictionary = unit.get("names", {"m": "Corran", "f": "Elin"})
	var auto_answer := ""
	match which:
		"body":
			for b: Array in [["m", "HIS SON"], ["f", "HIS DAUGHTER"]]:
				var btn := UI.button(str(b[1]), 22, 360)
				var v: String = str(b[0])
				btn.pressed.connect(func(): _answer = [v])
				_panel.add_child(btn)
			auto_answer = str(pick.get("body", Game.profile.get("body", "m")))
		"name":
			var field := LineEdit.new()
			field.text = str(names.get(body, "Corran"))
			field.max_length = 16
			field.alignment = HORIZONTAL_ALIGNMENT_CENTER
			field.custom_minimum_size = Vector2(360, 56)
			field.add_theme_font_size_override("font_size", 24)
			_panel.add_child(field)
			var ok := UI.button("CONTINUE", 20, 360)
			ok.pressed.connect(func(): _answer = [field.text.strip_edges() if field.text.strip_edges() != "" else str(names.get(body, "Corran"))])
			_panel.add_child(ok)
			auto_answer = str(pick.get("name", names.get(body, "Corran")))
		"blade":
			for bl: Dictionary in unit.get("blades", []):
				var btn := UI.button("%s  ·  %s" % [str(bl.name).to_upper(), str(bl.role)], 19, 640)
				var id: String = str(bl.item)
				btn.pressed.connect(func(): _answer = [id])
				_panel.add_child(btn)
				var says := UI.label("\"%s\"  %s" % [str(bl.orren), str(bl.finish)], 14, UI.DIM)
				says.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				says.custom_minimum_size = Vector2(640, 0)
				_panel.add_child(says)
			auto_answer = _blade_item(str(pick.get("blade", "Hearthsteel")))
	if auto:
		var a := auto_answer
		get_tree().create_timer(1.2).timeout.connect(func():
			if _answer.is_empty():
				_answer = [a])
	while _answer.is_empty() and not _over:
		await get_tree().process_frame
	if _over:
		return
	_apply(which, str(_answer[0]))
	_clear_panel()

func _blade_item(name_or_id: String) -> String:
	for bl: Dictionary in unit.get("blades", []):
		if str(bl.name) == name_or_id or str(bl.item) == name_or_id:
			return str(bl.item)
	var all: Array = unit.get("blades", [])
	return str(all[0].item) if not all.is_empty() else ""

func _apply(which: String, v: String) -> void:
	match which:
		"body":
			body = v
		"name":
			heir_name = v
			Game.choose_heir(body if body != "" else str(Game.profile.get("body", "m")), heir_name)
		"blade":
			blade = v
			Game.choose_blade(v)          # (closes heir_pending)

## SKIP. A choice not yet made is made with its defaults, so the journey never goes on without an heir.
func skip() -> void:
	if _over:
		return
	if uid == "1.7" and not Game.profile.is_empty() and Game.profile.flags.has("heir_pending"):
		var names: Dictionary = unit.get("names", {"m": "Corran", "f": "Elin"})
		var b := body if body != "" else str(pick.get("body", Game.profile.get("body", "m")))
		Game.choose_heir(b, heir_name if heir_name != "" else str(names.get(b, "Corran")))
		Game.choose_blade(blade if blade != "" else _blade_item(str(pick.get("blade", "Hearthsteel"))))
	_end()

func _w(t: float) -> bool:
	await get_tree().create_timer(t).timeout
	return not _over

func _end() -> void:
	if _over:
		return
	_over = true
	Story.stop()
	StoryV2.mark_seen(uid)
	finished.emit()
