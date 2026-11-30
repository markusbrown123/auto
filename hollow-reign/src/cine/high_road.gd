class_name HighRoad
extends Node3D
## The high road as a film set: the place (Highland, in one generation's state), a camera, one walker, and the
## six designed shots of the climb. The prologue, the time jump and the heir's arrival are all filmed on it, so the
## same compositions come back in every generation with what is in them changed.

const WALK := FighterRig.ROAD_SPEED
## How long each shot is worth, in seconds (index = shot); the walking shots were 1.38 m/s lengths, stretched by 1.38 / ROAD_SPEED.
const HOLD := [0.0, 11.0, 11.7, 11.1, 12.9, 9.2, 11.1]

var arena: Arena
var cam: CineCam
var hero: CineActor
var gen := 1
var s := 0.0                      # where the walker is on the road, metres from its foot
var on_road := false
var _walk: Tween                  # the stride in progress: one at a time, or an earlier shot's walk keeps dragging `s` back

func setup(generation: int) -> void:
	gen = generation
	arena = Arena.new()
	add_child(arena)
	arena.build("highland")
	Highland.generation(arena, gen)
	cam = CineCam.new()
	add_child(cam)
	cam.far = 6000.0
	cam.drift = 0.03
	Sfx.ambience("wind")

func walker(look: Dictionary) -> CineActor:
	hero = CineActor.new()
	add_child(hero)
	hero.build(look, false)
	hero.footsteps = true
	hero.ground = Highland.height      # feet on the slope, the stride and lean of a climb
	return hero

## Sets the walker going along the road from `a` to `b`.
func stride(a: float, b: float) -> void:
	s = a
	on_road = true
	hero.walking = true
	_place()
	if _walk:
		_walk.kill()
	_walk = create_tween()
	_walk.tween_property(self, "s", b, absf(b - a) / WALK).from(a)      # (from `a`, whatever else wrote `s` before its first step)
	# (PT03, the road's pace raised to 1.5 m/s: a stride now ends before some shots do. The walker stops at its mark
	# and stands; it marched on the spot until the cut)
	_walk.tween_callback(func():
		if is_instance_valid(hero):
			hero.walking = false)

## A shot's stride, ending at `b`: begun far enough back that the walker is still walking when the shot is cut
## (HOLD seconds at the road's pace), and never later than `a`. The marks the shots are composed on (the rise, the
## dead tree, the gate's foot) are where strides end, so those stay put whatever the pace is.
func _stride_shot(i: int, a: float, b: float) -> void:
	stride(maxf(minf(a, b - float(HOLD[i]) * WALK), 0.0), b)

func stand(at: float) -> void:
	if _walk:
		_walk.kill()
	s = at
	on_road = true
	hero.walking = false
	_place()

func _place() -> void:
	hero.position = Highland.road(s)
	hero.rotation.y = Highland.road_yaw(s)

func _process(_delta: float) -> void:
	if on_road and hero:
		_place()
	Highland.follow(arena, cam.global_position)
	if _fill and hero:
		# from the lens's side of the walker, a little above: it rides with them shot to shot
		var to_cam := cam.global_position - hero.global_position
		to_cam.y = 0.0
		to_cam = to_cam.normalized() if to_cam.length() > 0.1 else Vector3(0, 0, 1)
		_fill.global_position = hero.global_position + to_cam * 1.7 + to_cam.cross(Vector3.UP) * 0.5 + Vector3(0, 2.1, 0)

## PT03: a soft light on the walker from the camera's side. Into the low sun of the dusk road (the second
## generation's Arrival) the knight was a black silhouette against the sky in the climbing shots.
var _fill: OmniLight3D
func walker_fill(energy: float, c: Color) -> void:
	if _fill == null:
		_fill = OmniLight3D.new()
		_fill.omni_range = 4.5
		_fill.omni_attenuation = 1.1
		_fill.light_specular = 0.35
		_fill.shadow_enabled = false
		add_child(_fill)
	_fill.light_color = c
	_fill.light_energy = energy

## The one composition that comes back in every generation: [camera, what it looks at, field of view].
## The walker stands thirty metres up the road (the menu puts the player's knight there too): the camera is behind
## their sword shoulder, close enough that they stand a third of the frame high, and looks a little left of the way
## the road runs, so the figure is in the middle of the frame, the Ring-Gate is over their right shoulder and the
## left of the picture is open sky for the game's name.
const VISTA_S := 30.0
static func vista() -> Array:
	var h := Highland.road(VISTA_S)
	var yaw := Highland.road_yaw(VISTA_S)
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(-fwd.z, 0, fwd.x)
	var eye := h - fwd * 9.0 + right * 2.5 + Vector3(0, 1.55, 0)
	var look := Basis(Vector3.UP, deg_to_rad(18.0)) * fwd
	return [eye, eye + look * 100.0 + Vector3(0, 5.0, 0), 32.0]

## One designed shot. Each puts the walker on his stretch of road and frames it.
func shot(i: int) -> void:
	match i:
		1:  # the vista: the walker in the foreground, the road ahead of them, and the Ring-Gate on the heights
			stand(VISTA_S)
			var v := vista()
			cam.follow = null
			cam.cut(v[0], v[1], v[2])
			cam.move(v[0] + Vector3(0.3, 0.5, -1.6), v[1] + Vector3(0.0, 1.5, 0.0), 14.0)
		2:  # low, through the grass, beside them: the cliff's edge, the sea and the light beyond
			_stride_shot(2, 118.0, 134.0)
			cam.ride(hero, Vector3(-3.3, 0.72, -2.1), Vector3(0.2, 1.2, 0.6))
			cam.fov = 42.0
		3:  # the climb: in profile on a leg of the switchback, the slope folding up behind and the ring over it
			var s3 := Highland.road_at_z(196.0)
			_stride_shot(3, s3 - 20.0, s3 - 6.0)
			cam.ride(hero, Vector3(-5.6, 1.25, -1.6), Vector3(0.6, 1.75, -0.4))
			cam.fov = 44.0
		4:  # over the shoulder, topping the rise: the gate's foot comes up out of the ground
			var s4 := Highland.road_at_z(108.0)
			_stride_shot(4, s4 - 12.0, s4 + 3.0)
			cam.ride(hero, Vector3(0.85, 1.2, 3.1), Vector3(-0.3, 2.5, -8.0))
			cam.fov = 44.0
		5:  # passing the dead tree: from low behind them, the tree going by and the ring filling the sky
			var s5 := Highland.tree_s()
			_stride_shot(5, s5 - 9.0, s5 + 4.0)
			cam.ride(hero, Vector3(2.3, 0.7, 5.6), Vector3(-1.6, 3.6, -8.0))
			cam.fov = 44.0
		6:  # arrival: the court between the ring's feet, and the shut gate
			var s6 := Highland.road_at_z(24.0)
			stride(s6, Highland.road_length())
			cam.follow = null
			cam.cut(Vector3(3.2, 1.45, 31.5), Vector3(-0.6, 6.2, -21.0), 40.0)
			cam.move(Vector3(2.4, 1.8, 17.5), Vector3(-0.4, 6.8, -21.0), 13.0)
