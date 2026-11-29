extends SceneTree
## Dev: all helm parts of one body in a row (front row, side row) for choosing by eye. Rest pose, plain steel material.
## xvfb-run godot --path . --rendering-method mobile --resolution 1600x700 --script res://src/dev/helm_lineup.gd -- out.png
var frames := 0
var out := ""
func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	var root3 := Node3D.new(); root.add_child(root3)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.16, 0.17, 0.19)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.5, 0.5, 0.55)
	root3.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-35, 30, 0); sun.light_energy = 1.4; root3.add_child(sun)
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.62, 0.63, 0.66); mat.metallic = 0.4; mat.roughness = 0.45
	var names := ["crownless", "base", "garrison", "ash", "black", "vigil", "frost", "regal", "wyrm", "hollow"]
	var list := []
	for n in names: list.append("res://assets/models/parts/f_%s_helm.res" % n)
	list.append("res://assets/models/parts/m_crownless_helm.res")
	var i := 0
	for p: String in list:
		var m = load(p) if ResourceLoader.exists(p) else null
		if m == null: print("missing ", p); i += 1; continue
		var aabb: AABB = m.get_aabb()
		print("%s  size %s  centre %s" % [p.get_file(), aabb.size, aabb.get_center()])
		for row in 2:
			var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat
			var c := aabb.get_center()
			mi.position = Vector3(i * 0.42 - (list.size() - 1) * 0.21, -row * 0.5, 0) - Vector3(c.x, c.y, c.z).rotated(Vector3.UP, row * PI / 2.0)
			mi.rotation.y = row * PI / 2.0
			root3.add_child(mi)
		var l := Label3D.new(); l.text = p.get_file().replace("_helm.res", ""); l.font_size = 40; l.pixel_size = 0.0015
		l.position = Vector3(i * 0.42 - (list.size() - 1) * 0.21, 0.27, 0); root3.add_child(l)
		i += 1
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 1.45
	cam.position = Vector3(0, -0.2, 4); root3.add_child(cam); cam.make_current()
func _process(_d: float) -> bool:
	frames += 1
	if frames == 8:
		root.get_texture().get_image().save_png(out)
		return true
	return false
