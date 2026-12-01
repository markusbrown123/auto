class_name TimeJump
extends Node3D
## Years pass on the high road. The one view of the fortress, as one generation left it; the count of years;
## the weather closes over it and opens again on the same view as the next generation finds it.
## Reusable: TimeJump.make(22, 1, 2) after the first death, TimeJump.make(24, 2, 3) after the second.

signal finished

const WORDS := {22: "TWENTY-TWO YEARS", 24: "TWENTY-FOUR YEARS"}

var years := 22
var from_gen := 1
var to_gen := 2
var road: HighRoad
var cards: CineCards
var still: TextureRect            # the last generation's frame, dissolved over the next one's
var shown_gen := 0                # which generation's state the road is in
var veil_max := 0.0               # the thickest the weather got (tests)
var told := false                # the narrator explains the years (after the first fall)
var _over := false

const TOLD := "gen1_years"
const MUSIC := "theme"
const VEIL_PEAK := 0.34           # the most the weather ever covers: the fortress is always readable through it
const DISSOLVE := 3.4

static func make(n_years: int, from_generation: int, to_generation: int) -> TimeJump:
	var t := TimeJump.new()
	t.years = n_years
	t.from_gen = from_generation
	t.to_gen = to_generation
	return t

func _ready() -> void:
	cards = CineCards.new()
	add_child(cards)
	cards.skip_pressed.connect(skip)
	# the picture as the last generation left it, held under the cards while the live view changes beneath it
	var layer := CanvasLayer.new()
	layer.layer = 69
	add_child(layer)
	still = TextureRect.new()
	still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	still.stretch_mode = TextureRect.STRETCH_SCALE
	still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	still.visible = false
	layer.add_child(still)
	road = HighRoad.new()
	add_child(road)
	road.setup(from_gen)
	shown_gen = from_gen
	var v := HighRoad.vista()
	road.cam.cut(v[0], v[1], v[2])
	# the family's theme carries the years (the arrival that follows asks for the same cue, so it runs on unbroken)
	Sfx.music_for(MUSIC, "menu", 2.0)
	_run()

## The years pass over a picture, never over a blank frame: the fortress as it was, the count of years laid over
## it, and the same view dissolving into what the years have made of it while a little weather crosses.
## PT03 (owner: "why is it 20 years in future, for no reason"): after the first fall the narrator says what the years
## were: a child hidden, trained and told the truth, grown now and on the same road (scene `gen1_years`). The first
## line is heard over the fortress as it was left and through the change; the second over what the years made of it.
func _run() -> void:
	cards.fade(0.0, 1.2)
	told = from_gen == 1 and Story.has_scene(TOLD)
	var v2 := from_gen == 1 and StoryV2.on()      # story_v2: the family shots inside the years, the rule after them
	if v2:
		StoryV2.reach("1.6")
	if not await _w(1.4 if told else 2.2):
		return
	if told:
		Story.play(TOLD, true)
		if not await _w(1.2):
			return
	cards.show_card(str(WORDS.get(years, "%d YEARS" % years)), 7.4 if told else 6.2)
	if not await _w(3.0 if told else 1.8):
		return
	if v2:
		await _family_shots()
		if _over:
			return
	_freeze()
	Highland.generation(road.arena, to_gen)
	shown_gen = to_gen
	_weather(VEIL_PEAK, 1.3, from_gen)
	var tw := create_tween()
	tw.tween_property(still, "modulate:a", 0.0, DISSOLVE).set_trans(Tween.TRANS_SINE)
	if not await _w(1.3):
		return
	await _weather(0.0, DISSOLVE - 1.3, to_gen)
	if _over:
		return
	still.visible = false
	# the aged view, and a slow push toward the gate the next of the house will walk to
	var v := HighRoad.vista()
	road.cam.move(v[0] + Vector3(0.3, 0.5, -1.6), v[1] + Vector3(0.0, 1.5, 0.0), 12.0 if told else 9.0)
	if v2:
		# "The machine would give what he left to no one under thirty. Now the child is thirty..." over the aged view
		while Story.busy and not _over:
			await get_tree().process_frame
		Story.play("gen1_years_after", true)
	if not await _w(3.6):
		return
	# the telling is heard out (it is not cut off by the road that follows), within reason
	var waited := 0.0
	while told and Story.busy and waited < 12.0 and not _over:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if _over:
		return
	if to_gen != 2:
		await cards.fade(1.0, 0.5)
	# (Stage 4: into the second generation's Arrival there is no dip to black: it dissolves from this last frame)
	_end()

## story_v2: the three wordless family shots (TIMELINE.md 10.4). No child, youth or partner model exists yet, so
## each is a caption over the held view, marked PLACEHOLDER (data/dialogue_v2.json, unit 1.6).
var family_shown := 0             # (tests)
func _family_shots() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 71
	add_child(layer)
	var l := UI.label("", 20, UI.BONE)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	l.offset_left = -540
	l.offset_right = 540
	l.offset_top = -120
	l.offset_bottom = 120
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(l)
	var tag := UI.label("PLACEHOLDER  ·  1.6  the family shots", 13, UI.DIM)
	tag.position = Vector2(40, 28)
	layer.add_child(tag)
	for b: Dictionary in StoryV2.unit("1.6").get("beats", []):
		l.text = str(b.get("shot", ""))
		l.modulate.a = 0.0
		create_tween().tween_property(l, "modulate:a", 1.0, 0.5)
		family_shown += 1
		if not await _w(float(b.get("secs", 3.0))):
			break
	layer.queue_free()

## Keeps the frame on screen as a still, so the place can change under it and show through as the still fades.
func _freeze() -> void:
	var tex := get_viewport().get_texture()
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return                    # no picture to hold (a headless run): the weather alone covers the change
	still.texture = ImageTexture.create_from_image(img)
	still.modulate.a = 1.0
	still.visible = true

## The colour of a generation's weather: its haze, a little toward its sky.
func _air(g: int) -> Color:
	var s: Dictionary = Highland.SEASONS[clampi(g, 1, Highland.SEASONS.size()) - 1]
	return Color(str(s.fog)).lerp(Color(str(s.horizon)), 0.35).darkened(0.12)

func _weather(to: float, time: float, g: int) -> void:
	veil_max = maxf(veil_max, to)
	cards.veil.color = Color(_air(g), cards.veil.color.a)
	var tw := create_tween()
	tw.tween_property(cards.veil, "color:a", to, time).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _w(t: float) -> bool:
	await get_tree().create_timer(t).timeout
	return not _over

func skip() -> void:
	_end()

func _end() -> void:
	if _over:
		return
	_over = true
	if told:
		Story.stop()
	if to_gen != 2:
		cards.veil.color = Color(0.01, 0.01, 0.012, 1.0)
	finished.emit()
