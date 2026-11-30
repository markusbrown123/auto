extends SceneTree
## Silhouettes of the game's current characters for the concept review (marketing/concepts_r1/): each figure drawn
## black and unlit on white with an orthographic camera fitted to its bounds, front (+Z) and side (+X). For a
## generated model (glb) the stored facing is sideways, so "_side" is the front view and "_front" the profile.
## Knights are built the way the game builds the player (FighterRig + Duel.player_look() on a fresh default
## profile, so the starter kit). Renders are serialised with the other captures:
##   flock -o /tmp/hr_render.lock xvfb-run -a -s "-screen 0 640x720x24" .tools/Godot_v4.6-stable_linux.x86_64 \
##     --path . --rendering-method mobile --resolution 640x720 --script res://tools/silhouette_capture.gd -- \
##     --out=<dir> --who=monarch:glb:forgotten_monarch,orren:glb:merchant_v1,sentinel:glb:ashen_sentinel,knight_m:rig:m,knight_f:rig:f
## Then tools/silhouettes_r1.py <dir> <concept masters> <out> builds the comparison strips.
## args after --: --out=dir --who=name:spec,...  spec: rig:m | rig:f | glb:<name>
var out := ""
var jobs: Array = []
var root3: Node3D
var cam: Camera3D
var frame := 0
var cur: Node3D
var idx := -1
var view := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
		if a.begins_with("--who="): jobs = Array(a.trim_prefix("--who=").split(","))
	root3 = Node3D.new()
	get_root().add_child(root3)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.WHITE
	root3.add_child(env)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.4
	root3.add_child(cam)
	cam.make_current()

func _blacken(n: Node) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color.BLACK
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for c in n.find_children("*", "GeometryInstance3D", true, false):
		(c as GeometryInstance3D).material_override = m
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).material_override = m

func _next() -> void:
	if cur: cur.queue_free()
	idx += 1
	if idx >= jobs.size():
		quit()
		return
	var spec: Array = str(jobs[idx]).split(":")
	if spec[1] == "rig":
		var g = get_root().get_node_or_null("Game")
		print("Game autoload: ", g)
		if g:
			g.profile = g.default_profile()
			g.profile["body"] = spec[2]
		var rig = load("res://src/chars/fighter_rig.gd").new()
		root3.add_child(rig)
		rig.build(load("res://src/combat/duel.gd").player_look(), false)
		cur = rig
	else:
		var ps: PackedScene = load("res://assets/models/%s.glb" % spec[2])
		cur = ps.instantiate()
		root3.add_child(cur)
	frame = 0

func _process(_d: float) -> bool:
	if idx < 0 and frame == 0:
		_next()
		return false
	frame += 1
	if frame == 20:
		_blacken(cur)
		var ab := AABB()
		var first := true
		for c in cur.find_children("*", "VisualInstance3D", true, false):
			if not (c as Node3D).is_visible_in_tree(): continue
			var b: AABB = (c as VisualInstance3D).get_aabb()
			b = (c as Node3D).global_transform * b
			ab = b if first else ab.merge(b)
			first = false
		var h: float = max(ab.size.y, 0.5)
		var ctr := ab.get_center()
		cam.size = h * 1.08
		cam.position = Vector3(ctr.x, ctr.y, ctr.z) + Vector3(0, 0, 10)
		cam.look_at(ctr)
		print("%s aabb %s" % [jobs[idx], ab])
	if frame == 26:
		get_root().get_texture().get_image().save_png("%s/%s_front.png" % [out, str(jobs[idx]).split(":")[0]])
		var ctr2: Vector3 = cam.position - Vector3(0, 0, 10)
		cam.position = ctr2 + Vector3(10, 0, 0)
		cam.look_at(ctr2)
	if frame == 32:
		get_root().get_texture().get_image().save_png("%s/%s_side.png" % [out, str(jobs[idx]).split(":")[0]])
		_next()
	return false
