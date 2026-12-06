extends RefCounted
## Shared by the lab scene and the Highland harness so both are measured identically.
## `await run(host, camera, cams, y_of, shift, out_dir, label)`: for each camera in cameras.json, warm up 60 frames,
## average 120 frames (wall time), read RenderingServer info and Performance monitors, save a PNG, print BENCH lines.
func run(host: Node, cam: Camera3D, cams: Array, ground: Callable, shift: float, out: String, label: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var tree := host.get_tree()
	for c: Dictionary in cams:
		var y: float
		if c.has("eye"):
			y = float(ground.call(float(c.x), float(c.z))) + float(c.eye) + shift
		else:
			y = float(c.y) + shift
		cam.fov = float(c.fov)
		cam.global_position = Vector3(float(c.x), y, float(c.z))
		var lk: Array = c.look
		cam.look_at(Vector3(float(lk[0]), float(lk[1]) + shift, float(lk[2])), Vector3.UP)
		for i in 60:
			await tree.process_frame
		var t0 := Time.get_ticks_usec()
		var worst := 0
		var last := t0
		for i in 120:
			await tree.process_frame
			var n := Time.get_ticks_usec()
			worst = maxi(worst, n - last)
			last = n
		var ms := float(last - t0) / 120000.0
		await RenderingServer.frame_post_draw
		var ri := RenderingServer
		var r := {
			"label": label, "cam": c.name, "frame_ms": snappedf(ms, 0.01), "fps": snappedf(1000.0 / ms, 0.1), "worst_ms": snappedf(worst / 1000.0, 0.1),
			"draw_calls": ri.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			"primitives": ri.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			"objects": ri.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			"vram_mb": snappedf(ri.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0, 0.1),
			"tex_mb": snappedf(ri.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, 0.1),
			"buf_mb": snappedf(ri.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0, 0.1),
			"static_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
			"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
		}
		print("BENCH ", JSON.stringify(r))
		host.get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [out, label, c.name])
