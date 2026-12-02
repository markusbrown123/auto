extends Node3D
## Dev (World Builder, docs/WORLD_BUILDER.md): proof of breadth. Two small mood scenes built only from the kit's own
## pieces and material library, with the same grid, pivots and regions as the fortress section: a court of the pale
## citadel under the Ring's standing stones, and a hall of an ancient technological facility underground. Nothing of
## the game is in them. Writes <out>/<view>.png and prints each frame's cost.
##   tools/dev/kit_mood.sh --out=<dir> [--views=citadel,citadel_close,facility,facility_close,catalog]
const VIEWS := {
	"citadel": [Vector3(13.0, 3.2, 17.0), Vector3(-2.0, 6.0, -14.0), 58.0],
	"citadel_close": [Vector3(-7.5, 2.0, 2.0), Vector3(-3.0, 4.2, -12.0), 50.0],
	"facility": [Vector3(300.0, 2.2, 15.5), Vector3(300.0, 2.6, -6.0), 62.0],
	"facility_close": [Vector3(302.2, 1.8, 4.0), Vector3(297.0, 2.2, -2.5), 52.0],
}

func _ready() -> void:
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			args[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1) if a.contains("=") else ""
	var out := str(args.get("out", "user://kit_mood"))
	DirAccess.make_dir_recursive_absolute(out)
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.16, 0.3, 0.62)
	psm.sky_horizon_color = Color(0.62, 0.66, 0.78)
	psm.ground_horizon_color = Color(0.7, 0.66, 0.6)
	psm.ground_bottom_color = Color(0.3, 0.28, 0.26)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.8, 0.78, 0.76)
	env.fog_density = 0.0005
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34.0, -128.0, 0.0)
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)
	_citadel()
	_facility()
	var cam := Camera3D.new()
	cam.far = 1500.0
	add_child(cam)
	cam.make_current()
	for v: String in str(args.get("views", ",".join(VIEWS.keys()))).split(","):
		var spec: Array = VIEWS[v]
		cam.position = spec[0]
		cam.look_at(spec[1])
		cam.fov = spec[2]
		# underground there is no sky: the hall is lit by its own lamps
		var under := v.begins_with("facility")
		sun.visible = not under
		env.ambient_light_energy = 0.12 if under else 0.6
		env.background_mode = Environment.BG_COLOR if under else Environment.BG_SKY
		env.background_color = Color(0.01, 0.012, 0.015)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if under else Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_color = Color(0.3, 0.36, 0.42)
		env.fog_light_color = Color(0.05, 0.07, 0.08) if under else Color(0.8, 0.78, 0.76)
		for i in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, v])
		print("view %s draw_calls=%d primitives=%d video_mem=%.1fMB" % [v, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	get_tree().quit()

func _floor(at: Vector3, size: Vector2, slot: String, region: String) -> void:
	var pm := PlaneMesh.new()
	pm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.position = at
	mi.material_override = WorldKit.material(slot, region, true)
	add_child(mi)

## A court of the pale citadel: an arcade of five 6 m bays on the module, a stair to its middle bay, columns on the
## 6 m grid, spires behind, the Ring's stones beyond.
func _citadel() -> void:
	var n := Node3D.new()
	add_child(n)
	var s := WorldKit.Set.new(n, "citadel")
	_floor(Vector3(0, 0, 0), Vector2(120, 120), "kit_marble", "citadel")
	for i in 5:
		s.add("hr_cit_arch_bay", Vector3(-12.0 + i * 6.0, 2.0, -12.0))
	# the terrace the arcade stands on, as plain blocks of the same stone
	for i in 5:
		if i != 2:
			s.add("hr_cit_stair_6m", Vector3(-12.0 + i * 6.0, 0.0, -12.0), 0.0, 1.0)
	s.add("hr_cit_stair_6m", Vector3(0.0, 0.0, -12.0))
	for i in 6:
		s.add("hr_cit_column", Vector3(-15.0 + i * 6.0, 0.0, -3.0))
	for x: float in [-15.0, 15.0]:
		for z: float in [3.0, 9.0]:
			s.add("hr_cit_column", Vector3(x, 0.0, z))
	s.add("hr_cit_spire", Vector3(-12.0, 2.0, -24.0), 0.0, 1.0)
	s.add("hr_cit_spire", Vector3(12.0, 2.0, -24.0), 0.0, 1.0)
	s.add("hr_cit_spire", Vector3(0.0, 2.0, -36.0), 45.0, 2.0)
	s.add("hr_cit_spire", Vector3(-24.0, 0.0, -30.0), 20.0, 1.4)
	s.add("hr_cit_spire", Vector3(24.0, 0.0, -30.0), 70.0, 1.4)
	for i in 9:
		var a := PI * (0.12 + 0.76 * float(i) / 8.0)
		s.add("hr_ring_standing_stone", Vector3(cos(a) * 150.0, -4.0, -70.0 - sin(a) * 110.0), rad_to_deg(a) + 90.0, 7.5)
	s.add("hr_tech_engine_node", Vector3(0.0, 0.0, 4.0), 0.0, 0.6)
	s.commit()

## A hall of an ancient facility underground: three vaulted bays, the round door at its end, engine nodes down its
## middle, conduits and seams of machinery on a cross wall.
func _facility() -> void:
	var n := Node3D.new()
	n.position = Vector3(300, 0, 0)
	add_child(n)
	var s := WorldKit.Set.new(n, "tech")
	_floor(Vector3(300, 0, 4), Vector2(8.4, 30), "kit_pave", "tech")
	for i in 3:
		s.add("hr_fort_vault_bay", Vector3(0, 0, 12.0 - i * 6.0), 90.0, 1.0, "underground")
	s.add("hr_tech_iris_door", Vector3(0, 0, -6.0), 0.0, 1.5)
	s.add("hr_tech_engine_node", Vector3(-1.4, 0, 0.0), 30.0, 0.7)
	s.add("hr_tech_engine_node", Vector3(1.5, 0, 6.5), 10.0, 0.55)
	for z: float in [9.0, 3.0, -3.0]:
		s.add("hr_tech_seam_panel", Vector3(-2.99, 0.0, z), 90.0, 0.8)
		s.add("hr_tech_junction", Vector3(2.99, 1.8, z), -90.0)
		s.add("hr_tech_conduit_4m", Vector3(2.99, 1.8, z + 0.6), -90.0)
	s.commit()
	for spec: Array in [[Vector3(0, 4.6, 9), Color(1.0, 0.8, 0.55), 1.6], [Vector3(0, 4.6, -1), Color(0.6, 0.95, 0.9), 2.2], [Vector3(-1.4, 3.2, 0.0), Color(0.7, 1.0, 0.92), 1.4], [Vector3(0, 3.2, -4.6), Color(0.7, 1.0, 0.92), 1.8]]:
		var l := OmniLight3D.new()
		l.position = spec[0]
		l.light_color = spec[1]
		l.light_energy = spec[2]
		l.omni_range = 11.0
		l.shadow_enabled = true
		n.add_child(l)
