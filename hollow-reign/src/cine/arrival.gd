class_name Arrival
extends Node3D
## The second generation arrives. The same view of the fortress, twenty-two years on, and on the road the player's
## own knight in whatever they wear: one line, the game's name, and the walk up to the gate their parent went
## through. It ends at the foot of the ring; under it is the Inheritance Engine (Awakening).

signal finished

var road: HighRoad
var cards: CineCards
var only_shot := 0                # dev: hold on one shot of the walk (1-6)
var gen := 2
var line_scene := ""              # the scene spoken on arriving ("" = the second generation's own line)
var show_name := true             # the game's name over the road (the second generation's arrival only)
var card_text := ""               # a chapter card under the first shot ("" = none)
var unchosen := false             # the heir is still to be chosen (a new legacy): a far figure, no line
var _over := false

var _still: TextureRect          # the last frame of what came before (the time jump), dissolved off (Stage 4)

func _ready() -> void:
	_hold_last_frame()
	cards = CineCards.new()
	add_child(cards)
	cards.skip_pressed.connect(skip)
	road = HighRoad.new()
	add_child(road)
	road.setup(gen)
	# PT03: in a new legacy the heir is chosen when they wake, after this. Until then the figure on the road is seen
	# far off and from behind, in the dusk, with no warm fill to pick it out, and says nothing
	unchosen = gen == 2 and not Game.profile.is_empty() and Game.profile.flags.has("heir_pending")
	road.walker(Duel.player_look())
	if gen == 2 and not unchosen:
		road.walker_fill(1.6, Color("#f0cdb4"))      # (PT03: the dusk road; the knight read as a silhouette)
	if not Game.profile.is_empty():
		Game.profile.flags["generation"] = gen
	Sfx.music_for("theme", "menu", 2.0)
	_run()

## The picture on screen as this scene begins (the time jump's last frame), held over the first shot to dissolve.
## Only for the second generation, which always follows the time jump; nothing is held in a headless run.
func _hold_last_frame() -> void:
	if gen != 2 or only_shot > 0 or DisplayServer.get_name() == "headless":
		return
	var tex := get_viewport().get_texture()
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return
	var layer := CanvasLayer.new()
	layer.layer = 69
	add_child(layer)
	_still = TextureRect.new()
	_still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_still.stretch_mode = TextureRect.STRETCH_SCALE
	_still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_still.texture = ImageTexture.create_from_image(img)
	layer.add_child(_still)

func _run() -> void:
	if only_shot > 0:
		cards.veil.color.a = 0.0
		road.shot(only_shot)
		if only_shot == 1:
			cards.logo.modulate.a = 1.0
		return
	road.shot(1)
	if _still:
		# the years' last picture dissolves into the road with the knight on it (it was a dip through black)
		cards.veil.color.a = 0.0
		var tw := create_tween()
		tw.tween_property(_still, "modulate:a", 0.0, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(_still.queue_free)
	else:
		cards.fade(0.0, 1.6)
	if not await _w(2.4):
		return
	var line := line_scene if line_scene != "" else "gen2_arrive_" + str(Game.profile.get("body", "m"))
	if card_text != "":
		cards.show_card(card_text, 3.4)
	if unchosen:
		# PT03: nobody has been chosen yet, so nobody speaks: the narrator has just said who this is (TimeJump)
		if not await _w(1.6):
			return
	else:
		Story.play(line, true)
	while Story.busy and not _over:
		await get_tree().process_frame
	if _over:
		return
	# they set off, and the game's name comes up over the road
	# (the road's own stride, so the next shot's stride stops it: a tween of our own on `road.s` outlived this walk by a
	# frame, and the next shot's walk then took its start from it and ran the walker 300 m in 12 s at 25 m/s, six
	# footfalls a second)
	road.stride(road.s, 30.0 + 6.5 * HighRoad.WALK)      # (still walking when the shot is cut, 6.4 s on: open road ahead, no mark to overrun)
	if show_name:
		cards.show_item(cards.logo, 3.6)
	if not await _w(6.4):
		return
	for i: int in ([4, 5, 6] if unchosen else [3, 4, 5, 6]):      # (from behind only: not the profile)
		road.shot(i)
		if not await _w(float(HighRoad.HOLD[i]) - (2.0 if i != 6 else 0.5)):
			return
	await cards.fade(1.0, 0.6)
	_end()

func _w(t: float) -> bool:
	await get_tree().create_timer(t).timeout
	return not _over

func skip() -> void:
	_end()

func _end() -> void:
	if _over:
		return
	_over = true
	Story.stop()
	cards.veil.color = Color(0.01, 0.01, 0.012, 1.0)
	finished.emit()
