class_name PerfMeter
extends CanvasLayer
## On-device performance readout for phone tests (Settings > In testing > Performance readout).
## It always keeps a summary per place the game shows (the class of main.gd's `current` scene): frames, average and
## worst frame time, the share of frames over 33 ms, and the peaks of video and static memory. With the setting on, a
## small line in the top-left corner shows the live figures. `report()` is the text Settings copies for the owner to
## paste back; nothing is sent anywhere.

const LIMIT_MS := 33.4                 # one frame at 30 fps
var places := {}                       # name -> {frames, sum_ms, worst_ms, slow, vmem, smem, seconds}
var _label: Label
var _place := ""
var _t := 0.0
static var meter: PerfMeter

func _init() -> void:
	layer = 120
	meter = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.position = Vector2(8, 4)
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.9, 0.95, 0.8))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

## The place now on screen; main.gd calls this when it swaps scenes.
func enter(place: String) -> void:
	_place = place

func _process(delta: float) -> void:
	var ms := delta * 1000.0
	if _place != "" and ms < 1000.0:            # a load hitch over a second is not a frame the player plays
		var p: Dictionary = places.get(_place, {"frames": 0, "sum_ms": 0.0, "worst_ms": 0.0, "slow": 0, "vmem": 0.0, "smem": 0.0})
		p.frames += 1
		p.sum_ms += ms
		p.worst_ms = maxf(p.worst_ms, ms)
		p.slow += 1 if ms > LIMIT_MS else 0
		p.vmem = maxf(p.vmem, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
		p.smem = maxf(p.smem, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
		places[_place] = p
	_label.visible = bool(Game.settings.get("perf_hud", false))
	_t += delta
	if _label.visible and _t >= 0.5:
		_t = 0.0
		_label.text = "%d fps  %.0f MB video  %.0f MB  %d draws  %s" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), _place]

## A plain-text summary: the device, the settings in testing, then one line per place.
func report() -> String:
	var lines: Array[String] = []
	lines.append("Hollow Reign performance report")
	lines.append("%s · %s · %s · %dx%d" % [OS.get_model_name(), OS.get_name(), RenderingServer.get_video_adapter_name(),
		DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y])
	var on: Array[String] = []
	for k: String in ["revised_timing", "new_foes", "combat_feel", "rpg2", "story_v2", "rigpass", "worldkit", "probes"]:
		if bool(Game.settings.get(k, false)):
			on.append(k)
	lines.append("quality %s · fps cap %s · in testing: %s" % [str(Game.settings.get("quality", "")), str(Game.settings.get("fps", "")),
		", ".join(on) if not on.is_empty() else "none"])
	for name: String in places:
		var p: Dictionary = places[name]
		if int(p.frames) < 30:
			continue
		lines.append("%s: %d frames, avg %.1f ms, worst %.0f ms, over 33 ms %.1f%%, video %.0f MB, static %.0f MB" % [name,
			p.frames, p.sum_ms / p.frames, p.worst_ms, 100.0 * p.slow / p.frames, p.vmem, p.smem])
	return "\n".join(lines)
