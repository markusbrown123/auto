extends Node3D
## The Terrain3D lab scene: the Highland headland (4 m heightmap exported from our own code) plus mountains and the
## coast, textured and planted with Terrain3D. Heights are Highland's + 76 (sea level at y = 0).
##   godot --path . [-- --bench --out=<dir> [--only=road] | --cam=road --out=<dir>]
const SHIFT := 76.0
var terrain: Terrain3D

func _ready() -> void:
	var t_boot := Time.get_ticks_msec()
	var out := "/tmp/t3d_shots"
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	_environment()
	terrain = Terrain3D.new()
	terrain.name = "Terrain3D"
	terrain.debug_level = Terrain3D.ERROR
	terrain.free_editor_textures = false
	add_child(terrain)
	terrain.region_size = Terrain3D.SIZE_256
	terrain.vertex_spacing = 4.0
	terrain.assets = load("res://data/assets.res")
	terrain.collision.mode = Terrain3DCollision.DISABLED
	terrain.material.world_background = Terrain3DMaterial.NONE
	terrain.material.auto_shader_enabled = true
	terrain.material.max_regions = Terrain3DMaterial.MAX_REGIONS_64
	terrain.material.set_shader_param("auto_base_texture", 0)
	terrain.material.set_shader_param("auto_overlay_texture", 1)
	terrain.material.set_shader_param("auto_slope", 1.2)
	terrain.data_directory = "res://data/terrain"
	# Terrain3D's ocean mesh draws nothing without an ocean material (the stock one is an extra under addons/.../extras);
	# a plain water plane at sea level stands in for it, as Highland's own sea does.
	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(24000, 24000)
	sea.mesh = plane
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color("#3f6178")
	sm.roughness = 0.22
	sm.metallic_specular = 0.8
	sea.material_override = sm
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)
	var cam := Camera3D.new()
	cam.far = 12000.0
	add_child(cam)
	cam.make_current()
	terrain.clipmap_target = cam
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("BENCH_LOAD ", JSON.stringify({"label": "terrain3d", "ms_engine_start_to_first_frame": Time.get_ticks_msec(), "ms_build": Time.get_ticks_msec() - t_boot, "regions": terrain.data.get_region_count()}))
	var cams: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tools/cameras.json"))
	if only != "":
		cams = cams.filter(func(c: Dictionary) -> bool: return c.name == only)
	var m = load("res://tools/measure.gd").new()
	await m.run(self, cam, cams, func(x: float, z: float) -> float: return terrain.data.get_height(Vector3(x, 0, z)) - SHIFT, SHIFT, out, "terrain3d")
	get_tree().quit()

## The look of Highland generation I (src/world/highland.gd SEASONS[0]): low warm sun, blue sky, haze.
func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("#2a5798")
	sky.sky_horizon_color = Color("#f2c58a")
	sky.ground_horizon_color = Color("#f2c58a")
	sky.ground_bottom_color = Color("#cfb596")
	var s := Sky.new()
	s.sky_material = sky
	env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#6c84aa")
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 3.0
	env.tonemap_exposure = 0.92 * 1.25
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.1
	env.adjustment_contrast = 1.12
	env.fog_enabled = true
	env.fog_light_color = Color("#cfb596")
	env.fog_density = 0.00028
	env.fog_aerial_perspective = 0.3
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#ffd49a")
	sun.light_energy = 3.5
	sun.rotation_degrees = Vector3(-15, 80, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
