class_name WorldKit
## The World Builder's library in the game (docs/WORLD_BUILDER.md): the modular pieces under assets/world/kit/meshes/
## (Poly Haven's Modular Fort 01 and rock faces, CC0, and our own Blender pieces), and the material library
## (assets/world/kit/materials.json: one shader, kit_surface.gdshader, a material per surface and region).
##
## Conventions, the same in Blender, here and in the Unreal notes:
##   metres; +Y up; a run of wall starts at its pivot and extends along +X; what stands against a wall has its back on
##   z = 0 and faces +Z; a free-standing piece's pivot is the middle of its foot;
##   GRID 1 m for placement (`snap`), MODULE 6 m for structure (a full fort wall is 12 m, a half 6 m), 0.5 m in height.
## A material is asked for by the slot name a piece carries (kit_wall, kit_ashlar, kit_bronze...) and the REGION it is
## placed in: the region tints and ages the same maps (fortress grey-warm and mossy, citadel white and clean, facility
## dark and dry, underground damp), which is how one library serves the five environment types.
##
## Dev: `--worldkit` builds the Courtyard's barbican, winch yard and gate passage from the kit (src/world/kit_section.gd);
## `--kittex=512|1k|2k` forces a texture tier (default: each material's own `default`). Every placed piece is its own mesh
## instance (its own automatic LODs and culling: measured cheaper, docs/WORLD_BUILDER.md section 5); `--kitmerge` joins
## them into one mesh per material and section instead (no LOD, no culling inside a section).

const DIR := "res://assets/world/kit/"
const GRID := 1.0
const MODULE := 6.0
## What a region does to the library's surfaces: tint by slot ("" = all), mask strengths (leaks, stains, moss).
const REGIONS := {
	"fortress": {"tint": {"": Color(1.12, 1.09, 1.04), "kit_ashlar": Color(0.74, 0.72, 0.69), "kit_marble": Color(0.9, 0.89, 0.86), "kit_pave": Color(0.72, 0.7, 0.68), "kit_bronze": Color(0.85, 0.8, 0.72), "kit_ceramic": Color(0.8, 0.78, 0.73), "kit_core": Color(0.62, 0.58, 0.52), "kit_bark": Color(0.78, 0.76, 0.74), "kit_rocks_a": Color(0.95, 0.93, 0.88), "kit_rocks_b": Color(0.95, 0.93, 0.88)}, "mask": Vector3(0.55, 0.8, 0.6), "rock_moss": 0.85},
	"citadel": {"tint": {"": Color(1.0, 1.0, 1.0), "kit_ashlar": Color(1.16, 1.2, 1.28), "kit_marble": Color(1.2, 1.25, 1.34), "kit_bronze": Color(1.1, 0.95, 0.7)}, "mask": Vector3(0.12, 0.25, 0.05)},
	"tech": {"tint": {"": Color(0.8, 0.82, 0.86), "kit_ashlar": Color(0.5, 0.52, 0.56), "kit_bronze": Color(0.85, 0.75, 0.6), "kit_ceramic": Color(0.92, 0.93, 0.95)}, "mask": Vector3(0.3, 0.9, 0.0)},
	"underground": {"tint": {"": Color(0.62, 0.66, 0.7), "kit_core": Color(0.4, 0.42, 0.45)}, "mask": Vector3(0.9, 1.0, 0.8)},
	"forest": {"tint": {"": Color(0.85, 0.9, 0.8)}, "mask": Vector3(0.6, 0.8, 1.0), "rock_moss": 1.0},
}

static var _lib: Dictionary = {}
static var _mats: Dictionary = {}
static var _meshes: Dictionary = {}
static var _slots: Dictionary = {}
static var _lods: Dictionary = {}

## The dev flag `--worldkit`, or the setting "Rebuilt fortress" (Game.settings.worldkit), read when the Courtyard is
## built (every caller asks at build time).
static func on() -> bool:
	if OS.get_cmdline_user_args().has("--worldkit"):
		return true
	var tree := Engine.get_main_loop() as SceneTree
	var g: Node = tree.root.get_node_or_null("Game") if tree != null else null
	if g != null and g.get("settings") is Dictionary:
		return bool((g.get("settings") as Dictionary).get("worldkit", false))
	return false

static func split() -> bool:
	return not OS.get_cmdline_user_args().has("--kitmerge")

static func available() -> bool:
	return ResourceLoader.exists(DIR + "meshes/fort_thin_straight_01.glb")

static func snap(p: Vector3, step: float = GRID) -> Vector3:
	return Vector3(snappedf(p.x, step), snappedf(p.y, 0.5 * step), snappedf(p.z, step))

static func lib() -> Dictionary:
	if _lib.is_empty():
		_lib = JSON.parse_string(FileAccess.get_file_as_string(DIR + "materials.json"))
	return _lib

static func _tier(m: Dictionary) -> String:
	var want := 0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--kittex="):
			want = 2048 if a.ends_with("2k") else (512 if a.ends_with("512") else 1024)
	var tiers: Array = m.get("tiers", [1024])
	var t := int(m.get("default", 1024)) if want == 0 else want
	if not tiers.has(float(t)) and not tiers.has(t):
		# (the nearest tier that was built)
		var best := int(tiers[0])
		for x: Variant in tiers:
			if absi(int(x) - t) < absi(best - t):
				best = int(x)
		t = best
	return "2k" if t >= 2048 else ("512" if t <= 512 else "1k")

static func _tex(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null

## The material of a slot in a region. `world_uv`: mapped from the world's x and z (floors and other code-built faces).
static func material(slot: String, region: String = "fortress", world_uv: bool = false) -> Material:
	var key := "%s|%s|%s" % [slot, region, world_uv]
	if _mats.has(key):
		return _mats[key]
	var reg: Dictionary = REGIONS.get(region, REGIONS.fortress)
	var m: Material
	if slot == "kit_glow":
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.5, 0.62, 0.58)
		g.emission_enabled = true
		g.emission = Color(0.72, 0.95, 0.88) if region != "citadel" else Color(1.0, 0.9, 0.7)
		g.emission_energy_multiplier = 1.6
		m = g
	elif slot == "kit_dark":
		m = Look.flat(Color(0.015, 0.015, 0.018), 1.0)
	elif slot.begins_with("kit_veg"):
		# vegetation cards (kit_foliage.gdshader); `world_uv` here means a batched card (MultiMesh: cell and phase from
		# the instance)
		var f := ShaderMaterial.new()
		f.shader = load("res://src/world/kit_foliage.gdshader")
		f.set_shader_parameter("albedo_tex", _tex("%stex/%s_albedo_1k.png" % [DIR, slot]))
		# (tuned on the real-GPU frames, marketing/world_builder/rtx: the software renderer's stills read darker, and
		# the first tint, set on them, was a pale lime in sunlight on a GPU)
		var vt: Color = (reg.get("veg", Color(0.62, 0.68, 0.52) if slot == "kit_veg_a" else Color(0.95, 1.0, 0.85)) as Color)
		f.set_shader_parameter("tint", Vector3(vt.r, vt.g, vt.b))
		f.set_shader_parameter("batched", 1.0 if world_uv else 0.0)
		f.set_shader_parameter("sky_fill", 0.0 if region == "underground" else 0.1)
		m = f
	else:
		var src := "kit_ashlar" if slot == "kit_marble" else slot
		if slot == "kit_core":
			# the rubble core a broken wall shows, and the broken faces of its fallen blocks: the wall's maps from the
			# world's axes (those faces have no unwrap), darker
			src = "kit_wall"
			world_uv = true
		var d: Dictionary = lib().materials.get(src, {})
		var s := ShaderMaterial.new()
		s.shader = load("res://src/world/kit_surface.gdshader")
		var t := _tier(d)
		s.set_shader_parameter("albedo_tex", _tex("%stex/%s_albedo_%s.jpg" % [DIR, src, t]))
		s.set_shader_parameter("normal_tex", _tex("%stex/%s_normal_%s.jpg" % [DIR, src, t]))
		s.set_shader_parameter("orm_tex", _tex("%stex/%s_orm_%s.jpg" % [DIR, src, t]))
		var tints: Dictionary = reg.tint
		var tint: Color = tints.get(slot, tints.get("", Color.WHITE))
		s.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
		s.set_shader_parameter("tile_m", maxf(float(d.get("tile_m", 4.0)), 0.5))
		s.set_shader_parameter("world_uv", 1.0 if world_uv else 0.0)
		if d.has("mask") and not world_uv:
			s.set_shader_parameter("mask_tex", _tex("%stex/%s_%s.png" % [DIR, d.mask, _tier(lib().masks.get(d.mask, {}))]))
			s.set_shader_parameter("mask_on", 1.0)
			var mk: Vector3 = reg.mask
			s.set_shader_parameter("leaks", mk.x)
			s.set_shader_parameter("stains", mk.y)
			s.set_shader_parameter("moss", mk.z)
			if slot == "kit_bronze":
				# on bronze the "moss" channel is verdigris and the leaks run green
				s.set_shader_parameter("moss_color", Vector3(0.2, 0.42, 0.36))
				s.set_shader_parameter("leaks_color", Vector3(0.12, 0.22, 0.18))
				s.set_shader_parameter("moss", maxf(mk.z, 0.35))
		if d.has("detail") and not Look.oldmat:
			s.set_shader_parameter("detail_tex", _tex("res://assets/textures/detail/detail_%s.png" % d.detail))
			s.set_shader_parameter("detail", 0.5)
		if slot == "kit_ceramic":
			s.set_shader_parameter("rough_add", 0.12)
		if slot.begins_with("kit_rocks"):
			# scanned rock: turf and moss on what faces up (the hill's own green), the detail layer finer (the scans' own
			# unwraps are one 512 cell each: the detail carries the close view)
			s.set_shader_parameter("up_moss", float(reg.get("rock_moss", 0.0)))
			# (v3) the close view is a tiling rock layer from the world's axes (tools/worldkit/build_rock_detail.py)
			s.set_shader_parameter("detail_tex", _tex(DIR + "tex/kit_rock_detail_512.png"))
			s.set_shader_parameter("detail_tri", 1.0)
			s.set_shader_parameter("detail", 1.0)
		m = s
	_mats[key] = m
	return m

## A scanned rock's material with its foot taken into the ground (kit_surface.gdshader, `ground_*`): `at` is where the
## ground meets the piece, in the piece's own space; `slope` how the ground rises a metre along the world's x and z;
## `blend` how far up the turf creeps. One material a distinct setting (rounded), shared by all that have it.
static func grounded(slot: String, region: String, at: Vector3, blend: float, slope: Vector2 = Vector2.ZERO) -> Material:
	var key := "%s|%s|g%.1f,%.1f,%.1f|%.1f|%.2f,%.2f" % [slot, region, at.x, at.y, at.z, blend, slope.x, slope.y]
	if _mats.has(key):
		return _mats[key]
	var m := material(slot, region).duplicate() as ShaderMaterial
	m.set_shader_parameter("ground_at", at)
	m.set_shader_parameter("ground_slope", slope)
	m.set_shader_parameter("ground_blend", blend)
	_mats[key] = m
	return m

## A piece's mesh (as imported, with its automatic LODs) and the slot name of each of its surfaces.
static func mesh(piece: String) -> Mesh:
	if _meshes.has(piece):
		return _meshes[piece]
	var ps := load("%smeshes/%s.glb" % [DIR, piece]) as PackedScene
	var out: Mesh = null
	if ps:
		var inst := ps.instantiate()
		for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name) == piece or (out == null and not String(mi.name).contains("_lod")):
				out = mi.mesh
		inst.free()
	if out:
		var names: Array = []
		for i in out.get_surface_count():
			var sm := out.surface_get_material(i)
			names.append(sm.resource_name if sm else "kit_wall")
		_slots[piece] = names
	_meshes[piece] = out
	return out

## A scanned rock's explicit lower levels of detail (tools/worldkit/export_rocks.py): [LOD1, LOD2], or [] for a piece
## that has none (the engine's automatic LODs serve those).
static func lods(piece: String) -> Array:
	if _lods.has(piece):
		return _lods[piece]
	var out: Array = []
	var ps := load("%smeshes/%s.glb" % [DIR, piece]) as PackedScene
	if ps:
		var inst := ps.instantiate()
		for nm: String in [piece + "_lod1", piece + "_lod2"]:
			var mi := inst.find_child(nm, true, false) as MeshInstance3D
			if mi:
				out.append(mi.mesh)
		inst.free()
	_lods[piece] = out
	return out

static func slots(piece: String) -> Array:
	mesh(piece)
	return _slots.get(piece, [])

## Where a piece's named socket is, in the piece's own space (art/world_kit/*.json has the same numbers).
static func socket(piece: String, nm: String) -> Vector3:
	var ps := load("%smeshes/%s.glb" % [DIR, piece]) as PackedScene
	var at := Vector3.ZERO
	if ps:
		var inst := ps.instantiate()
		var n := inst.find_child("%s_socket_%s" % [piece, nm], true, false) as Node3D
		if n:
			at = n.position
		inst.free()
	return at

static func xf(at: Vector3, yaw_deg: float = 0.0, scale: float = 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)).scaled(Vector3.ONE * scale), at)

## Places pieces under a node: each its own instance, or, with `--kitmerge`, merged into one mesh per material when
## the set is committed.
class Set:
	var into: Node3D
	var region: String
	var tools := {}        # slot -> SurfaceTool
	var count := 0
	var tris := 0
	var shadows := true    # false: what is added while it is false is not drawn into the sun's shadow maps (distant
	                       # cliffs; walls whose shadow falls outside the yard; small fittings)

	func _init(parent: Node3D, reg: String = "fortress") -> void:
		into = parent
		region = reg

	var merge := false       # true: one mesh a material for the whole set (a draw a material; no per-piece culling or LOD)
	var ground: Array = []   # [local ground point, blend (m), slope] for the next pieces added (scanned rocks; `grounded`)

	func add(piece: String, at: Vector3, yaw_deg: float = 0.0, scale: float = 1.0, reg: String = "") -> void:
		var m := WorldKit.mesh(piece)
		if m == null:
			push_warning("WorldKit: no piece " + piece)
			return
		var x := WorldKit.xf(at, yaw_deg, scale)
		var names: Array = WorldKit.slots(piece)
		count += 1
		var r := region if reg == "" else reg
		# (fallen masonry lies low: nothing of it is drawn into the sun's shadow maps)
		var low := not shadows or piece.ends_with("_rubble") or piece.contains("_rubble_")
		# (v3 budget: an object of its own is what has its own levels of detail in its file (the scanned rocks, the
		# rubble heaps) and what casts a shadow: a lamp's shadow pass then draws the pieces in its reach, not the yard.
		# What casts none (added with `shadows` off) goes into one mesh; with `merge`, everything does.)
		if WorldKit.split() and not merge and (not low or not WorldKit.lods(piece).is_empty()):
			# (a scanned rock: its three explicit levels swapped by distance, the distances growing with its size)
			var chain: Array = [m] + WorldKit.lods(piece)
			# (a cliff run is long, not big: its distances go by its height)
			var bb := m.get_aabb()
			var d1 := maxf(16.0, (bb.size.y * 3.0 if bb.size.x > bb.size.y * 2.5 else bb.get_longest_axis_size() * 4.0) * scale)
			var cuts: Array = [0.0, d1, d1 * 2.6, 0.0]
			for li in chain.size():
				var mi := MeshInstance3D.new()
				mi.name = "%s_%d%s" % [piece, count, "" if li == 0 else "_lod%d" % li]
				mi.mesh = chain[li]
				mi.transform = x
				for i in names.size():
					mi.set_surface_override_material(i, WorldKit.material(names[i], r) if ground.is_empty() else WorldKit.grounded(names[i], r, ground[0], ground[1], ground[2]))
				if low:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if chain.size() == 1:
					# (v3 budget: masonry drops to its imported lower levels sooner; it is drawn again in every shadow pass
					# that reaches it, so this is the cheapest hundred thousand primitives in the yard)
					mi.lod_bias = 0.6
				if chain.size() > 1:
					mi.visibility_range_begin = float(cuts[li])
					mi.visibility_range_end = float(cuts[li + 1]) if li < chain.size() - 1 else 0.0
					mi.visibility_range_begin_margin = 2.0 if li > 0 else 0.0
					mi.visibility_range_end_margin = 2.0 if li < chain.size() - 1 else 0.0
				into.add_child(mi)
			return
		for i in names.size():
			var key := "%s|%s%s" % [names[i], r, "|low" if low else ""]
			if not tools.has(key):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				tools[key] = st
			(tools[key] as SurfaceTool).append_from(m, i, x)

	func commit() -> void:
		# (v3 budget: what is merged is two objects, not one a material: what casts a shadow, and what does not (lamps'
		# glow, the walls' broken core, rubble, fittings, what was added with `shadows` off); a surface a material)
		var groups := {}
		for key: String in tools:
			var parts := key.split("|")
			var low: bool = parts[0] == "kit_glow" or parts.size() > 2 or parts[0] == "kit_core" or (merge and (parts[0] == "kit_bronze" or parts[0] == "kit_ceramic"))
			if not groups.has(low):
				groups[low] = [ArrayMesh.new(), []]
			(tools[key] as SurfaceTool).commit(groups[low][0] as ArrayMesh)
			(groups[low][1] as Array).append(WorldKit.material(parts[0], parts[1]))
		for low: bool in groups:
			var mi := MeshInstance3D.new()
			mi.name = "Kit_low" if low else "Kit_cast"
			mi.mesh = groups[low][0]
			var mats: Array = groups[low][1]
			for i in mats.size():
				mi.set_surface_override_material(i, mats[i])
			if low:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			into.add_child(mi)
			tris += mi.mesh.get_faces().size() / 3
		tools.clear()
