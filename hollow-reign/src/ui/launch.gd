class_name Launch
extends Node
## What the player sees first: black, the game's mark (the broken crown and the name), the menu.
## The owner (2026-11-30): a clean black start, the approved emblem and wordmark, a subtle original cue, a seamless
## move into the menu, no forced delays, no engine branding. The iPhone's own launch screen and the engine's boot
## screen show the same mark, centred, on the same black (export_presets.cfg storyboard/*, project.godot
## boot_splash/*, image assets/ui/launch_mark@3x.png made by tools/launch_mark.py), so nothing jumps between them.
## The cue is the theme's own opening swell: the menu carries the same track on without a restart. Any tap skips.

signal finished

const SEEN_FILE := "user://launched"
const BLACK := Color(0, 0, 0)

var layer: CanvasLayer
var _done := false
var _mark: Control

static func seen_before() -> bool:
	return FileAccess.file_exists(Game._p(SEEN_FILE))

## Total length in seconds, so the router and the tests can check the promise. The owner: no forced delay; the
## swell must not hold the game up. The music runs on its own; the mark gives way as soon as it has registered.
static func length(_first: bool) -> float:
	return 0.85

func _ready() -> void:
	UI.apply(self)
	layer = CanvasLayer.new()
	add_child(layer)
	var bg: ColorRect = UI.full(ColorRect.new())
	bg.color = BLACK
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.gui_input.connect(func(e: InputEvent):
		if (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventKey) and e.is_pressed():
			_finish())
	layer.add_child(bg)
	# the game's mark as the menu sets it: the broken crown, the name, the rule
	var name_l := UI.label("HOLLOW REIGN", 56, UI.BONE, "title")
	name_l.add_theme_constant_override("outline_size", 0)
	_mark = _center([Emblem.new(210, UI.GOLD, false, true), name_l, UI.ornament(420, UI.GOLD_DIM.lightened(0.15))])
	Sfx.music("theme", 0.0)       # its first bars rise out of silence: the cue, carried on by the menu
	var tw := create_tween()
	# (the launch and boot screens before this already show the mark, in the same place: it is there from the first
	# frame, holds while the cue rises, and gives way to the menu)
	tw.tween_interval(0.5)
	tw.tween_property(_mark, "modulate:a", 0.0, 0.35)
	tw.tween_callback(_finish)
	var f := FileAccess.open(Game._p(SEEN_FILE), FileAccess.WRITE)
	if f:
		f.store_string("1")

func _center(parts: Array) -> Control:
	var c: CenterContainer = UI.full(CenterContainer.new())
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(c)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(v)
	for p: Control in parts:
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if p is Label:
			p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(p)
	return c

func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
