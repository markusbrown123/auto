extends Node3D
## Runs inside the MAIN project (read-only on the game), the way src/dev/sights_view.gd builds the high road:
##   xvfb-run godot --path <hollow-reign> <lab>/tools/highland_bench.tscn -- --out=<dir> [--only=road]
func _ready() -> void:
	var t_boot := Time.get_ticks_msec()
	var out := "/tmp/hl_shots"
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	var arena := Arena.new()
	add_child(arena)
	arena.build("highland")
	Highland.generation(arena, 1)
	var cam := Camera3D.new()
	cam.far = 6000.0
	add_child(cam)
	cam.make_current()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("BENCH_LOAD ", JSON.stringify({"label": "highland", "ms_engine_start_to_first_frame": Time.get_ticks_msec(), "ms_build": Time.get_ticks_msec() - t_boot}))
	var cams: Array = JSON.parse_string(FileAccess.get_file_as_string("/home/user/auto/hollow-reign-lab/terrain3d/tools/cameras.json"))
	if only != "":
		cams = cams.filter(func(c: Dictionary) -> bool: return c.name == only)
	var m = load("/home/user/auto/hollow-reign-lab/terrain3d/tools/measure.gd").new()
	await m.run(self, cam, cams, func(x: float, z: float) -> float: return Highland.height(x, z), 0.0, out, "highland")
	get_tree().quit()
