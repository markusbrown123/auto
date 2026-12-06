extends Node
## Builds the Terrain3D data for the lab (headless): godot --headless --path . res://tools/build_world.tscn
## Needs data/highland_height.exr etc. from tools/export_highland.gd. Writes data/terrain/*.res and data/assets.res.
const SPACING := 4.0
const ORIGIN := Vector3(-3072, 0, -4096)
const SEA := 0.0                                      # the heights were exported with the sea moved to y = 0
const X0 := -260.0
const X1 := 260.0
const Z0 := -140.0
const Z1 := 580.0
const TURF := 0
const ROCK := 1
const SCREE := 2
const SAND := 3
const ROAD := 4

var _lines: Dictionary
var _noise := FastNoiseLite.new()

func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	_noise.frequency = 0.004
	_noise.seed = 3
	_lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/highland_lines.json"))
	var t := Terrain3D.new()
	t.name = "Terrain3D"
	t.free_editor_textures = false
	t.debug_level = Terrain3D.ERROR
	add_child(t)
	t.region_size = Terrain3D.SIZE_256
	t.vertex_spacing = SPACING
	t.collision.mode = Terrain3DCollision.DISABLED
	t.material.world_background = Terrain3DMaterial.NONE
	t.material.auto_shader_enabled = true
	t.material.max_regions = Terrain3DMaterial.MAX_REGIONS_64
	_assets(t)
	# ---- heights and the maps that go with them
	var hm := Image.load_from_file("res://data/highland_height.exr")
	var w := hm.get_width()
	var h := hm.get_height()
	var hf := hm.get_data().to_float32_array()
	var ctl := PackedByteArray()
	ctl.resize(w * h * 4)
	var col := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for j in h:
		for i in w:
			var x := ORIGIN.x + i * SPACING
			var z := ORIGIN.z + j * SPACING
			var e := hf[j * w + i]
			var hx := hf[j * w + mini(i + 1, w - 1)] - hf[j * w + maxi(i - 1, 0)]
			var hz := hf[mini(j + 1, h - 1) * w + i] - hf[maxi(j - 1, 0) * w + i]
			var slope := sqrt(hx * hx + hz * hz) / (2.0 * SPACING) + _noise.get_noise_2d(x * 3.0, z * 3.0) * 0.1
			var inbox := x >= X0 and x <= X1 and z >= Z0 and z <= Z1
			var c := 0
			var tint := Color(1, 1, 1)
			if not inbox:
				c = Terrain3DUtil.enc_auto(true)           # beyond our box the material's own slope shader does it
			elif _on_road(x, z):
				c = Terrain3DUtil.enc_base(ROAD)
			elif e < 2.5:
				c = Terrain3DUtil.enc_base(SAND)
			elif slope < 0.30:
				c = Terrain3DUtil.enc_base(TURF)
			elif slope < 0.55:
				c = Terrain3DUtil.enc_base(TURF) | Terrain3DUtil.enc_overlay(SCREE) | Terrain3DUtil.enc_blend(int((slope - 0.30) / 0.25 * 255.0))
			else:
				c = Terrain3DUtil.enc_base(SCREE) | Terrain3DUtil.enc_overlay(ROCK) | Terrain3DUtil.enc_blend(int(clampf((slope - 0.55) / 0.35, 0.0, 1.0) * 255.0))
			if inbox and c >> 27 == TURF:
				# heather and dry grass drift over the turf
				var hth := _noise.get_noise_2d(x * 0.9 + 40.0, z * 0.9) * 0.5 + 0.5
				tint = Color(0.95, 1.0, 0.8).lerp(Color(1.15, 0.8, 1.1), smoothstep(0.5, 0.65, hth))
			ctl.encode_u32((j * w + i) * 4, c)
			col.set_pixel(i, j, tint)
	var cm := Image.create_from_data(w, h, false, Image.FORMAT_RF, ctl)
	print("maps ", Time.get_ticks_msec() - t0, " ms")
	t.data.import_images([hm, cm, col], ORIGIN, 0.0, 1.0)
	print("imported ", Time.get_ticks_msec() - t0, " ms, regions: ", t.data.get_region_count())
	_plant(t)
	print("planted ", Time.get_ticks_msec() - t0, " ms")
	DirAccess.make_dir_recursive_absolute("res://data/terrain")
	t.data.save_directory("res://data/terrain")
	ResourceSaver.save(t.assets, "res://data/assets.res")
	print("saved ", Time.get_ticks_msec() - t0, " ms; sample heights: ", t.data.get_height(Vector3(0, 0, 12)), " ", t.data.get_height(Vector3(-8, 0, 330)), " ", t.data.get_height(Vector3(0, 0, -1500)))
	get_tree().quit()

func _road_x(z: float) -> float:
	var a: Array = _lines.road_x
	var i := clampi(int((z - (-30.0)) / 5.0), 0, a.size() - 2)
	return lerpf(a[i][1], a[i + 1][1], clampf((z - a[i][0]) / 5.0, 0.0, 1.0))

func _on_road(x: float, z: float) -> bool:
	if Vector2(x, z + 4.0).length() < 13.0:
		return true
	return z > 5.0 and z < 505.0 and absf(x - _road_x(z)) < 3.0

func _tex(n: String) -> Terrain3DTextureAsset:
	var ta := Terrain3DTextureAsset.new()
	ta.name = n
	for k in ["a", "n"]:
		var img := Image.load_from_file("res://tex/%s_%s.png" % [n, k])
		img.generate_mipmaps()
		if k == "a":
			ta.albedo_texture = ImageTexture.create_from_image(img)
		else:
			ta.normal_texture = ImageTexture.create_from_image(img)
	return ta

func _assets(t: Terrain3D) -> void:
	var uv := {"turf": 0.11, "rock": 0.05, "scree": 0.09, "sand": 0.1, "road": 0.18}
	var tint := {"sand": Color(1, 1, 1)}
	for n in ["turf", "rock", "scree", "sand", "road"]:
		var ta := _tex(n)
		ta.uv_scale = uv[n]
		t.assets.set_texture_asset(["turf", "rock", "scree", "sand", "road"].find(n), ta)
	t.material.set_shader_param("auto_base_texture", TURF)
	t.material.set_shader_param("auto_overlay_texture", ROCK)
	t.material.set_shader_param("auto_slope", 1.2)
	# foliage and rock: the shapes our own terrain draws, plus a dead-tree patch from the world kit
	var card_tex := _white(Image.load_from_file("res://data/blades.png"))
	var heath_tex := _white(Image.load_from_file("res://data/heath.png"))
	t.assets.set_mesh_asset(0, _card("Grass", card_tex, Color(0.2, 0.3, 0.09), 130.0, 0.3))
	t.assets.set_mesh_asset(1, _card("Tussock", card_tex, Color(0.25, 0.32, 0.11), 260.0, 0.3))
	t.assets.set_mesh_asset(2, _card("Heath", heath_tex, Color(0.26, 0.17, 0.27), 220.0, 0.3))
	for k in 3:
		var ma := Terrain3DMeshAsset.new()
		ma.name = "Crag%d" % k
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(_mip(Image.load_from_file("res://tex/rock_a.png")))
		m.albedo_color = Color(0.7, 0.68, 0.7)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.1
		ma.material_override = m
		ma.set_scene_file(_scene_of(load("res://data/crag%d.res" % k)))
		ma.lod0_range = 600.0
		ma.cast_shadows = RenderingServer.SHADOW_CASTING_SETTING_OFF
		t.assets.set_mesh_asset(3 + k, ma)
	for k in 2:
		var ma := Terrain3DMeshAsset.new()
		ma.name = "DeadTree%d" % k
		ma.set_scene_file(load("res://models/veg_dead_tree_%s.glb" % ["a", "b"][k]))
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://tex/bark.jpg")
		m.albedo_color = Color(0.55, 0.5, 0.45)
		m.uv1_triplanar = true
		ma.material_override = m
		ma.lod0_range = 300.0
		t.assets.set_mesh_asset(6 + k, ma)

## The game's card textures keep their tint controls in RGB (its shader colours them); here the colour comes from the
## material, so only the alpha shape is kept.
func _white(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			img.set_pixel(x, y, Color(1, 1, 1, img.get_pixel(x, y).a))
	return img

func _mip(img: Image) -> Image:
	img.generate_mipmaps()
	return img

func _scene_of(mesh: Mesh) -> PackedScene:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var ps := PackedScene.new()
	ps.pack(mi)
	return ps

func _card(n: String, img: Image, tint: Color, range_m: float, height_off: float) -> Terrain3DMeshAsset:
	var ma := Terrain3DMeshAsset.new()
	ma.name = n
	ma.set_scene_file(_scene_of(load("res://data/clump.res")))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(_mip(img))
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	ma.material_override = m
	ma.lod0_range = range_m
	ma.cast_shadows = RenderingServer.SHADOW_CASTING_SETTING_OFF
	return ma

func _plant(t: Terrain3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2611
	var density := 0.8                                   # Highland's "Balanced"
	var span := 40.0
	var grass: Array[Transform3D] = []
	var tuss: Array[Transform3D] = []
	var heath: Array[Transform3D] = []
	var z0 := 10.0
	while z0 < 500.0:
		var fine := int(span * 66.0 * density)
		var middle := fine + int(span * 30.0 * density)
		var want := middle + int(span * 9.0 * density)
		var tries := int(span * 26.0 * density)
		for i in want + tries:
			var z := z0 + rng.randf() * span
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var off := 0.0
			var kind := 0
			var sc := rng.randf_range(0.62, 1.15)
			if i < fine:
				off = 1.1 + pow(rng.randf(), 1.5) * 11.0
				sc *= lerpf(0.5, 1.0, smoothstep(1.1, 4.5, off))
			elif i < middle:
				off = rng.randf_range(10.0, 40.0)
				sc *= 1.55
			elif i < want:
				off = rng.randf_range(36.0, 130.0)
				sc *= 2.7
				kind = 1
			else:
				off = 1.6 + pow(rng.randf(), 1.2) * 60.0
				kind = 2
				sc = rng.randf_range(0.9, 1.9)
			var x := _road_x(z) + off * side
			if _on_road(x, z) or x < X0 or x > X1:
				continue
			var p := Vector3(x, t.data.get_height(Vector3(x, 0, z)), z)
			var nn := t.data.get_normal(p)
			if p.y < SEA + 9.0 or nn.y < 0.88:
				continue
			var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.25), sc))
			var xf := Transform3D(b, p - Vector3(0, 0.03, 0))
			match kind:
				0: grass.append(xf)
				1: tuss.append(xf)
				_: heath.append(xf)
		z0 += span
	t.instancer.add_transforms(0, grass)
	t.instancer.add_transforms(1, tuss)
	t.instancer.add_transforms(2, heath)
	# crags: outcrops beside the road and the lip of the cliff
	var crags: Array = [[], [], []]
	var n := 0
	for i in 44 * 3:
		var z := rng.randf_range(20.0, 500.0)
		var x := _road_x(z) + rng.randf_range(6.0, 64.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		if x < X0 or x > X1 or _on_road(x, z):
			continue
		var y := t.data.get_height(Vector3(x, 0, z))
		if y < SEA + 8.0:
			continue
		var sk := rng.randf_range(0.9, 3.4)
		crags[n % 3].append(Transform3D(Basis.from_euler(Vector3(0, rng.randf() * TAU, 0)).scaled(Vector3(sk * 1.3, sk * 0.9, sk)), Vector3(x, y - sk * 0.3, z)))
		n += 1
	var cz := 500.0
	var cl: Array = _lines.cliff_x
	while cz > -30.0:
		var ci := clampi(int((cz + 30.0) / 5.0), 0, cl.size() - 1)
		var x: float = cl[ci][1] - rng.randf_range(0.0, 5.0)
		var sk := rng.randf_range(2.0, 4.6)
		crags[n % 3].append(Transform3D(Basis.from_euler(Vector3(0, rng.randf() * TAU, 0)).scaled(Vector3(sk * 1.5, sk, sk * 1.2)), Vector3(x, t.data.get_height(Vector3(x, 0, cz)) - sk * 0.35, cz)))
		n += 1
		cz -= rng.randf_range(11.0, 26.0)
	for k in 3:
		var arr: Array[Transform3D] = []
		arr.assign(crags[k])
		t.instancer.add_transforms(3 + k, arr)
	# a forest patch of dead trees on the western moor
	var trees: Array = [[], []]
	var made := 0
	while made < 160:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 55.0
		var x := -120.0 + cos(a) * r
		var z := 300.0 + sin(a) * r
		var y := t.data.get_height(Vector3(x, 0, z))
		if y < SEA + 9.0 or t.data.get_normal(Vector3(x, y, z)).y < 0.85:
			made += 1
			continue
		var sc := rng.randf_range(0.8, 1.7)
		trees[made % 2].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), Vector3(x, y - 0.1, z)))
		made += 1
	for k in 2:
		var arr: Array[Transform3D] = []
		arr.assign(trees[k])
		t.instancer.add_transforms(6 + k, arr)
	print("instances: grass ", grass.size(), " tussock ", tuss.size(), " heath ", heath.size(), " crags ", n, " trees ", trees[0].size() + trees[1].size())
