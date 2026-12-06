extends Node
## Runs in the MAIN project, read-only on the game, headless:
##   godot --headless --path <hollow-reign> <lab>/tools/export_highland.tscn -- --out=<lab>/terrain3d/data
## Writes: highland_height.exr (4 m cells over x -3072..3072, z -4096..1024, sea level moved to y = 0),
##         meshes (clump + 3 crags) as .res, the two foliage card textures as .png, camera heights to stdout.
const CELL := 4.0
const WX0 := -3072.0
const WZ0 := -4096.0
const NX := 1536
const NZ := 1280

var _mnt: FastNoiseLite
var _warp: FastNoiseLite

func _ready() -> void:
	var out := "res://lab_out"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	_mnt = FastNoiseLite.new()
	_mnt.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mnt.frequency = 1.0 / 900.0
	_mnt.fractal_octaves = 5
	_mnt.fractal_gain = 0.5
	_mnt.seed = 77
	_warp = FastNoiseLite.new()
	_warp.frequency = 1.0 / 1500.0
	_warp.seed = 5
	var t0 := Time.get_ticks_msec()
	var img := Image.create(NX, NZ, false, Image.FORMAT_RF)
	for j in NZ:
		for i in NX:
			img.set_pixel(i, j, Color(_ext(WX0 + i * CELL, WZ0 + j * CELL) - Highland.SEA, 0, 0, 1))
	img.save_exr(out + "/highland_height.exr")
	print("heightmap ", NX, "x", NZ, " in ", Time.get_ticks_msec() - t0, " ms")
	# the foliage and rock shapes our terrain uses, so the lab plants the same things
	ResourceSaver.save(Highland._clump_mesh(), out + "/clump.res")
	for k in 3:
		ResourceSaver.save(Highland._crag_mesh([5, 17, 31][k]), out + "/crag%d.res" % k)
	Highland._blades().get_image().save_png(out + "/blades.png")
	Highland._heath_tex().get_image().save_png(out + "/heath.png")
	var lines := {"road_x": [], "cliff_x": [], "steps": []}
	var z := -30.0
	while z <= 560.0:
		lines.road_x.append([z, Highland._road_x(z)])
		lines.cliff_x.append([z, Highland.cliff_x(z)])
		z += 5.0
	var f := FileAccess.open(out + "/highland_lines.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(lines))
	f.close()
	for p in [[-8, 330], [-12, 322], [0, 200], [-20, 198], [60, 520], [20, 60], [0, 12], [150, 250], [140, -300]]:
		print("h(", p[0], ",", p[1], ") = ", Highland.height(float(p[0]), float(p[1])), "  road_x=", Highland._road_x(float(p[1])))
	get_tree().quit()

## Our own height inside its box, the same height at the box's edge outside it, and, behind the gate (-Z), mountains.
func _ext(x: float, z: float) -> float:
	var cx := clampf(x, Highland.X0, Highland.X1)
	var cz := clampf(z, Highland.Z0, Highland.Z1)
	var h := Highland.height(cx, cz)
	if z >= Highland.Z0 and x >= Highland.X0 and x <= Highland.X1:
		return h
	# mountains: a ridged field, a massif behind the gate that falls to the sea in the east
	var ramp := smoothstep(Highland.Z0, Highland.Z0 - 500.0, z) * (1.0 - smoothstep(-3500.0, -4090.0, z))
	var env := (1.0 - smoothstep(280.0, 620.0, x)) * (1.0 - smoothstep(-2900.0, -1700.0, x))
	var wx := x + _warp.get_noise_2d(x, z) * 500.0
	var wz := z + _warp.get_noise_2d(z, x) * 500.0
	var n := 1.0 - absf(_mnt.get_noise_2d(wx, wz)) * 1.6
	n = clampf(n, 0.0, 1.0)
	var m := (n * n * 0.85 + 0.15 * clampf(_mnt.get_noise_2d(wx * 3.0, wz * 3.0) * 0.5 + 0.5, 0.0, 1.0)) * 1100.0
	m *= ramp * env
	# toward the sea in the east the massif is low land above the water, so the coast is a cliff, not a wall
	return maxf(h + m, Highland.SEA - 7.0 if env < 0.001 else h + m)
