class_name LightProbes
extends RefCounted
## Reflection probes: one box per arena and per Courtyard section, rendered once when it is placed. Inside its box,
## metal mirrors the place (walls, ground, fire, sky) instead of the sky's gradient alone, and the shade takes its
## light from what was captured (sky above, lit ground below) instead of one flat colour from every side.
## docs/GRAPHICS_AUDIT.md section 16. `--oldmat` (Look.oldmat) places none; see `enabled` for the memory gate.
##
## Layers: figures (everything under a FighterRig) are moved to render layer 2, which the probes do not draw, so no
## knight is frozen into a reflection; they still receive the probe. The far scenery can be put on layer 3
## (`far_only`), which is drawn into probes but does not receive them (a probe is one more lookup a pixel on
## everything whose bounds it touches, and the far layer's bounds touch them all).
const FIGURES := 2            # layer bit value (layer 2)
const FAR := 4                # layer bit value (layer 3)
## Memory: the first probe makes the engine allocate its whole probe atlas at once, `reflection_count` cube maps of
## `reflection_size` (project settings under rendering/reflections/reflection_atlas; 16-bit colour, 8 bytes a pixel,
## with mip levels). At the defaults (64 x 256) that is about 270 MB for the six probes this game ever has alive, so
## probes are only placed when the atlas would be under ATLAS_MAX_MB (reflection_count = 8: about 33 MB at 256, 8 MB at
## 128). Dev: `--probes` places them whatever the atlas costs (captures on a desktop).
const ATLAS_MAX_MB := 64.0

static func atlas_mb() -> float:
	var n := float(ProjectSettings.get_setting_with_override("rendering/reflections/reflection_atlas/reflection_count"))
	var sz := float(ProjectSettings.get_setting_with_override("rendering/reflections/reflection_atlas/reflection_size"))
	return n * 6.0 * sz * sz * 8.0 * 1.333 / 1048576.0

static func enabled() -> bool:
	return not Look.oldmat and (atlas_mb() <= ATLAS_MAX_MB or OS.get_cmdline_user_args().has("--probes"))

## A probe whose box is `size`, centred at `centre`; the picture is taken from `eye` (all in `parent`'s space).
## opts: ambient (bool, default true) the box's ambient light is the captured surroundings; intensity; blend (m).
static func add(parent: Node3D, centre: Vector3, size: Vector3, eye: Vector3, opts: Dictionary = {}) -> ReflectionProbe:
	if not enabled():
		return null
	var p := ReflectionProbe.new()
	p.name = "Probe"
	p.size = size
	p.position = centre
	p.origin_offset = eye - centre
	p.update_mode = ReflectionProbe.UPDATE_ONCE
	p.box_projection = false
	p.enable_shadows = true
	p.max_distance = float(opts.get("far", 400.0))
	p.blend_distance = float(opts.get("blend", 4.0))
	p.intensity = Look.dev("probe_i", float(opts.get("intensity", 1.0)))
	p.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT if Look.dev("probe_amb", 1.0 if bool(opts.get("ambient", true)) else 0.0) > 0.5 else ReflectionProbe.AMBIENT_DISABLED
	p.cull_mask = 0xFFFFF & ~FIGURES
	p.reflection_mask = 0xFFFFF & ~FAR
	hide_figures(parent)
	parent.add_child(p)
	return p

## Every mesh of every fighter in the tree goes to the figures' layer (cameras and lights use all layers).
static func hide_figures(from: Node) -> void:
	var tree := from.get_tree() if from.is_inside_tree() else null
	if tree == null:
		return
	_walk(tree.root, false)

static func _walk(n: Node, inside: bool) -> void:
	var fig := inside or n is FighterRig
	if fig and n is GeometryInstance3D:
		(n as GeometryInstance3D).layers = FIGURES
	for c: Node in n.get_children():
		_walk(c, fig)

## Meshes under `root` are drawn into probes but take nothing from them.
static func far_only(root: Node) -> void:
	if not enabled():
		return
	for mi: Node in root.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).layers = FAR
