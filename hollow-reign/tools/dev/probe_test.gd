extends Node3D
## Dev: what a ReflectionProbe does to a plain upward-facing surface on this renderer (ambient mode, reflection mask).
## Prints the centre pixel for each case.   godot --path . res://tools/dev/probe_test.tscn
var probe: ReflectionProbe
var quad: MeshInstance3D

func _ready() -> void:
	var env := Environment.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#2f5f9e")
	sm.sky_horizon_color = Color("#c4d6e6")
	sm.ground_bottom_color = Color("#8c8474").darkened(0.45)
	sm.ground_horizon_color = Color("#c4d6e6")
	var sky := Sky.new()
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#7e8ea6")
	env.ambient_light_energy = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 3, 0.01)
	add_child(cam)
	cam.look_at(Vector3.ZERO)
	quad = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	quad.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.3, 0.6, 0.2)
	m.roughness = 1.0
	m.metallic_specular = 0.0
	quad.material_override = m
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(quad)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#fff2dc")
	sun.light_energy = 2.1
	sun.rotation_degrees = Vector3(-42, 145, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 0.2, 1.0)
	box.mesh = bm
	box.position = Vector3(-0.9, 1.0, 0.0)      # its shadow falls on the plane away from the centre
	add_child(box)
	_run()

func _px() -> Color:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var out := ""
	for y in 5:
		for x in 9:
			var c := img.get_pixel(int((x + 0.5) * img.get_width() / 9.0), int((y + 0.5) * img.get_height() / 5.0))
			out += "%d" % int(clampf(c.g * 9.99, 0, 9))
		out += " "
	print("   green in a 9x5 grid: ", out)
	return img.get_pixel(img.get_width() / 2, img.get_height() / 2)

func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _run() -> void:
	await _wait(40)
	print("no probe                 ", await _px())
	for mode: int in [ReflectionProbe.AMBIENT_ENVIRONMENT, ReflectionProbe.AMBIENT_DISABLED]:
		for mask: int in [0xFFFFF, 0xFFFFF & ~4]:
			for layer: int in [1, 4]:
				if probe != null:
					probe.queue_free()
				quad.layers = layer
				probe = ReflectionProbe.new()
				probe.size = Vector3(30, 20, 30)
				probe.position = Vector3(0, 5, 0)
				probe.origin_offset = Vector3(0, -3.3, 0)
				probe.update_mode = ReflectionProbe.UPDATE_ONCE
				probe.ambient_mode = mode
				probe.reflection_mask = mask
				probe.enable_shadows = true
				probe.max_distance = 400.0
				add_child(probe)
				await _wait(40)
				print("ambient_mode %d mask %05x layer %d  " % [mode, mask, layer], await _px())
	probe.queue_free()
	quad.layers = 1
	await _wait(40)
	print("probe freed, layer 1     ", await _px())
	get_tree().quit()
