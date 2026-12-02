class_name ObjectiveLine
extends HBoxContainer
## The current objective of the revised Chapter I (story_v2: StoryV2.objective(), data/quests.json "chapter1_v2"),
## one quiet line: a gold diamond, OBJECTIVE, and the words. It follows the profile by itself and is hidden whenever
## there is nothing to do or the profile is not on the revised chapter, so with story_v2 off nothing is ever shown.
## Used by the duel HUD, the Lamphouse (hub) and the journal; any other HUD adds one with ObjectiveLine.new().

var text := ""                     # what is shown now ("" while hidden)
var _label: Label
var _t := 0.0

func _init(size_px: int = 18) -> void:
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(12, 12)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(func(): mark.draw_colored_polygon(PackedVector2Array([Vector2(6, 0), Vector2(12, 6), Vector2(6, 12), Vector2(0, 6)]), UI.GOLD))
	add_child(mark)
	add_child(UI.label("OBJECTIVE", size_px - 2, UI.GOLD, "head"))
	_label = UI.label("", size_px, UI.BONE, "bold")
	_label.clip_text = true
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_label)
	refresh()

## The objective as it stands now ("" when there is none).
static func current() -> String:
	return StoryV2.objective() if StoryV2.on() else ""

func refresh() -> void:
	text = current()
	_label.text = text
	visible = text != ""

func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.5:
		_t = 0.0
		if current() != text:
			refresh()
