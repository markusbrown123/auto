class_name GfxDev
extends Node
## Dev (`--gfx=...`, docs/GRAPHICS_AUDIT.md): renders the game above its shipped image settings, to measure what the
## settings (and the desktop renderer) would buy. Nothing here runs without the flag; nothing is saved.
##   --gfx=scale:1.5,msaa:8,sun:8192,splits:4,sdist:120,atlas:8192,aniso:16,lod:0,soft:5,fxaa,taa,deband,
##         ssao,ssil,ssr,sdfgi,volfog,perf,texdump:90
## scale 3D resolution scale · msaa 0/2/4/8 · sun directional shadow map size · splits 1/2/4 cascades · sdist sun
## shadow distance (m) · atlas spot and omni shadow atlas · aniso 0/2/4/8/16 · lod mesh LOD threshold (px) ·
## soft shadow filter quality 0-5 · the rest are switches (ssao, ssil, ssr, sdfgi, volfog and taa need Forward+:
## the Mobile renderer ignores them). `perf` alone changes nothing and prints real frame times (GFXPERF lines).
## The presets and the scenes set some of these themselves, so they are put back every few frames.

var o := {}
var _n := 0

func _init(spec: String = "") -> void:
	for kv: String in spec.split(",", false):
		var ab := kv.split(":")
		o[ab[0]] = float(ab[1]) if ab.size() > 1 else 1.0
	process_priority = 1000

func _ready() -> void:
	print("GFXDEV %s on %s" % [str(o), RenderingServer.get_current_rendering_method()])
	if o.has("soft"):
		RenderingServer.directional_soft_shadow_filter_set_quality(int(o.soft))
		RenderingServer.positional_soft_shadow_filter_set_quality(int(o.soft))
	_apply()

var _last := 0
var _sum := 0.0
var _worst := 0.0
var _slow := 0
var _frames := 0
func _process(_dt: float) -> void:
	_n += 1
	if o.has("perf"):
		# real frame times (run without --fixed-fps): one line every two seconds, for a device's console
		var now := Time.get_ticks_usec()
		if _last > 0:
			var ms := (now - _last) / 1000.0
			_sum += ms
			_worst = maxf(_worst, ms)
			_slow += int(ms > 20.0)
			_frames += 1
		_last = now
		if _sum >= 2000.0:
			var vp := get_viewport()
			print("GFXPERF t=%.0f fps=%.1f frame_ms avg=%.2f worst=%.1f over20ms=%d/%d res=%dx%d scale=%.2f msaa=%d draws=%d prims=%d vmem=%.0fMB" % [
				Time.get_ticks_msec() / 1000.0, _frames * 1000.0 / _sum, _sum / _frames, _worst, _slow, _frames, vp.size.x, vp.size.y, vp.scaling_3d_scale,
				vp.msaa_3d, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
			_sum = 0.0; _worst = 0.0; _slow = 0; _frames = 0
	if o.has("texdump") and _n == int(o.texdump):
		_texdump()
	if _n % 10 == 0:
		_apply()

## `texdump:<frame>`: video memory at that frame, split into textures (files and render targets) and buffers (meshes).
func _texdump() -> void:
	print("GFXTEX total=%.0fMB textures=%.0fMB buffers=%.0fMB" % [
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0])
	# the texture files in memory (everything under assets/ that the resource cache holds), largest first
	var rows: Array = []
	var sum := 0.0
	var dirs: Array = ["res://assets"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for sub: String in DirAccess.get_directories_at(d):
			dirs.append(d + "/" + sub)
		for f: String in DirAccess.get_files_at(d):
			var path := d + "/" + f.trim_suffix(".import").trim_suffix(".remap")
			if not (path.ends_with(".png") or path.ends_with(".jpg")) or not ResourceLoader.has_cached(path):
				continue
			var t := load(path) as Texture2D
			if t == null:
				continue
			var fmt := RenderingServer.texture_get_format(t.get_rid())
			var bpp := 0.5 if fmt in [Image.FORMAT_DXT1, Image.FORMAT_ETC2_RGB8, Image.FORMAT_RGTC_R, Image.FORMAT_ETC2_R11] else (
				1.0 if fmt >= Image.FORMAT_DXT3 else float(Image.create_empty(1, 1, false, fmt).get_data().size()))
			var mb := t.get_width() * t.get_height() * bpp * 1.3333 / 1048576.0
			sum += mb
			rows.append([mb, "%dx%d fmt=%d %s" % [t.get_width(), t.get_height(), fmt, path.get_file().left(48)]])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	print("GFXTEX %d texture files in memory, about %.0fMB" % [rows.size(), sum])
	for i in mini(int(o.get("texlist", 40)), rows.size()):
		print("GFXTEX %6.2fMB %s" % rows[i])

func _apply() -> void:
	var vp := get_viewport()
	if o.has("scale"):
		vp.scaling_3d_scale = float(o.scale)
	if o.has("msaa"):
		vp.msaa_3d = {0: Viewport.MSAA_DISABLED, 2: Viewport.MSAA_2X, 4: Viewport.MSAA_4X, 8: Viewport.MSAA_8X}.get(int(o.msaa), Viewport.MSAA_4X)
	if o.has("fxaa"):
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	if o.has("taa"):
		vp.use_taa = true
	if o.has("deband"):
		vp.use_debanding = true
	if o.has("aniso"):
		vp.anisotropic_filtering_level = {0: Viewport.ANISOTROPY_DISABLED, 2: Viewport.ANISOTROPY_2X, 4: Viewport.ANISOTROPY_4X,
			8: Viewport.ANISOTROPY_8X, 16: Viewport.ANISOTROPY_16X}.get(int(o.aniso), Viewport.ANISOTROPY_16X)
	if o.has("lod"):
		vp.mesh_lod_threshold = float(o.lod)
	if o.has("atlas"):
		vp.positional_shadow_atlas_size = int(o.atlas)
	if o.has("sun"):
		RenderingServer.directional_shadow_atlas_set_size(int(o.sun), true)
	for l: DirectionalLight3D in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
		if not l.shadow_enabled:
			continue
		if o.has("splits"):
			l.directional_shadow_mode = {1: DirectionalLight3D.SHADOW_ORTHOGONAL, 2: DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS}.get(int(o.splits),
				DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)
			l.directional_shadow_blend_splits = true
		if o.has("sdist"):
			l.directional_shadow_max_distance = float(o.sdist)
	for we: WorldEnvironment in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		var e := we.environment
		if e == null:
			continue
		if o.has("ssao"):
			e.ssao_enabled = true
		if o.has("ssil"):
			e.ssil_enabled = true
		if o.has("ssr"):
			e.ssr_enabled = true
		if o.has("sdfgi"):
			e.sdfgi_enabled = true
			e.sdfgi_use_occlusion = true
		if o.has("volfog") and not e.volumetric_fog_enabled:
			e.volumetric_fog_enabled = true
			e.volumetric_fog_density = e.fog_density * 0.5 if e.fog_enabled else 0.01
			e.volumetric_fog_albedo = e.fog_light_color if e.fog_enabled else Color(0.8, 0.8, 0.8)
