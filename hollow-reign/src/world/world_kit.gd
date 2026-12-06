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
	"fortress": {"tint": {"": Color(1.12, 1.09, 1.04), "kit_ashlar": Color(0.6, 0.59, 0.565), "kit_marble": Color(0.9, 0.89, 0.86), "kit_pave": Color(0.72, 0.7, 0.68), "kit_bronze": Color(0.85, 0.8, 0.72), "kit_ceramic": Color(0.8, 0.78, 0.73), "kit_core": Color(0.62, 0.58, 0.52), "kit_bark": Color(0.78, 0.76, 0.74), "kit_slate": Color(0.11, 0.125, 0.15), "kit_cope": Color(0.3, 0.305, 0.31), "kit_timber": Color(0.5, 0.43, 0.36), "kit_rocks_a": Color(0.95, 0.93, 0.88), "kit_rocks_b": Color(0.95, 0.93, 0.88)}, "mask": Vector3(0.55, 0.8, 0.6), "rock_moss": 0.85},
	"citadel": {"tint": {"": Color(1.0, 1.0, 1.0), "kit_ashlar": Color(1.16, 1.2, 1.28), "kit_marble": Color(1.2, 1.25, 1.34), "kit_bronze": Color(1.1, 0.95, 0.7)}, "mask": Vector3(0.12, 0.25, 0.05)},
	# (v4) the Ring's boundary stones standing in the fortress: its pale stone, weathered and grown over (they stood out chalk-white)
	# (v10: still a clean cream post on the RTX worker: the fortress's weathered grey, streaked and grown over to the full)
	"relic": {"tint": {"": Color(0.62, 0.61, 0.58), "kit_marble": Color(0.46, 0.46, 0.45), "kit_bronze": Color(0.5, 0.44, 0.36)}, "mask": Vector3(1.0, 1.0, 1.0)},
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

## (v4) Merged sets cast their shadows by a coarse proxy (Set.commit); `--kitnoproxy` turns it off, to compare.
static func proxy() -> bool:
	return not OS.get_cmdline_user_args().has("--kitnoproxy")

static var _coarse: Dictionary = {}

## (v4) A piece at the coarsest level of detail its import made that still has a fifth of its triangles (its own mesh
## if the import made none): for a shadow proxy. One mesh a piece, kept. (v12) `part` 10: a tenth, for a far stand-in
## (Set.far_at), seen from 40 m and more.
static func coarse(piece: String, part: int = 5) -> Mesh:
	var ck := "%s|%d" % [piece, part]
	if _coarse.has(ck):
		return _coarse[ck]
	var m := mesh(piece)
	var out: Mesh = m
	if m is ArrayMesh:
		var am := ArrayMesh.new()
		for i in m.get_surface_count():
			var arr := m.surface_get_arrays(i)
			var full: int = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
			# (the import's levels are only on the rendering server: index bytes, 16 bits a vertex up to 65535 vertices)
			var sd: Dictionary = RenderingServer.mesh_get_surface(m.get_rid(), i)
			var wide: bool = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 65535
			var best := PackedInt32Array()
			for l: Dictionary in sd.get("lods", []):
				var raw: PackedByteArray = l.index_data
				var n := raw.size() / (4 if wide else 2)
				if n * part >= full and (best.is_empty() or n < best.size()):
					best = raw.to_int32_array() if wide else PackedInt32Array()
					if not wide:
						best.resize(n)
						for j in n:
							best[j] = raw.decode_u16(j * 2)
			var st := SurfaceTool.new()
			if not best.is_empty():
				arr[Mesh.ARRAY_INDEX] = best
			st.create_from_arrays(arr)
			if not best.is_empty():
				# (drop the vertices the coarse level leaves out)
				st.deindex()
				st.index()
			st.set_material(m.surface_get_material(i))
			st.commit(am)
		out = am
	_coarse[ck] = out
	return out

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
	if region == "fortress_tower":
		# (v10) a tower: the fortress's surfaces, its rubble graded from a darker foot (4.5 m, the yards' level under the
		# towers) to a weathered head (kit_surface.gdshader `tgrime`); in v9 they were one flat tone from foot to merlons
		if slot != "kit_wall":
			return material(slot, "fortress", world_uv)
		var tw := (material(slot, "fortress", world_uv) as ShaderMaterial).duplicate() as ShaderMaterial
		tw.set_shader_parameter("tgrime", 0.4)
		tw.set_shader_parameter("tgrime_lo", 4.5)
		tw.set_shader_parameter("tgrime_hi", 18.0)
		_mats[key] = tw
		return tw
	if region == "fortress_dry":
		# (v13) machinery under cover of its own (the winch): the fortress's surfaces with little moss. The winch's plinth
		# took the dressed stone's moss over its whole top and read from the yard as a green board under it.
		var dm := material(slot, "fortress", world_uv)
		if dm is ShaderMaterial and slot != "kit_glow":
			var mv: Variant = (dm as ShaderMaterial).get_shader_parameter("moss")
			if mv != null:
				dm = (dm as ShaderMaterial).duplicate()
				(dm as ShaderMaterial).set_shader_parameter("moss", float(mv) * 0.2)
		_mats[key] = dm
		return dm
	if region == "fortress_engine":
		# (v14) the engine in the winch yard: its housing was darkened in v13 and its light bars left at full glow (white
		# strips on a weathered barrel). Same teal, a third of the light, a darker lens beneath it.
		if slot != "kit_glow":
			return material(slot, "fortress", world_uv)
		var eg := StandardMaterial3D.new()
		eg.albedo_color = Color(0.2, 0.26, 0.24)
		eg.emission_enabled = true
		eg.emission = Color(0.5, 0.82, 0.72)
		eg.emission_energy_multiplier = 0.55
		_mats[key] = eg
		return eg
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
		var vt: Color = (reg.get("veg", Color(0.52, 0.6, 0.42) if slot == "kit_veg_a" else Color(0.95, 1.0, 0.85)) as Color)
		f.set_shader_parameter("tint", Color(vt.r, vt.g, vt.b))
		f.set_shader_parameter("batched", 1.0 if world_uv else 0.0)
		# (v5: the ivy's leaves drawn closer to one another in tone, and greyer: on a wall they were dark green cut-outs)
		f.set_shader_parameter("soften", 0.4 if slot == "kit_veg_a" else 0.0)
		f.set_shader_parameter("sky_fill", 0.0 if region == "underground" else 0.1)
		if slot == "kit_veg_b" and world_uv:
			f.set_shader_parameter("foot_shade", 1.0)
		m = f
	else:
		# (slots that are another's maps under their own tint: the pale citadel's marble and (v5) a roof's stone slates
		# are the ashlar's, a roof's timber the dead trees' bark)
		var src: String = {"kit_marble": "kit_ashlar", "kit_slate": "kit_ashlar", "kit_cope": "kit_ashlar", "kit_timber": "kit_bark"}.get(slot, slot)
		if slot == "kit_core":
			# the rubble core a broken wall shows, and the broken faces of its fallen blocks: the wall's maps from the
			# world's axes (those faces have no unwrap), darker
			src = "kit_wall"
			world_uv = true
		var d: Dictionary = lib().materials.get(src, {})
		# (v4) a surface drawn with another's map set (`maps`: the plaster with the wall's, limewashed by its tint)
		src = str(d.get("maps", src))
		var s := ShaderMaterial.new()
		s.shader = load("res://src/world/kit_surface.gdshader")
		var t := _tier(d)
		s.set_shader_parameter("albedo_tex", _tex("%stex/%s_albedo_%s.jpg" % [DIR, src, t]))
		s.set_shader_parameter("normal_tex", _tex("%stex/%s_normal_%s.jpg" % [DIR, src, t]))
		s.set_shader_parameter("orm_tex", _tex("%stex/%s_orm_%s.jpg" % [DIR, src, t]))
		var tints: Dictionary = reg.tint
		var tint: Color = tints.get("kit_ashlar" if slot == "kit_hrtrim" else slot, tints.get("", Color.WHITE))
		if slot == "kit_plaster":
			tint = tint * Color(1.22, 1.2, 1.14)
			s.set_shader_parameter("normal_scale", 0.55)
		# (v12: a Color, not a Vector3: Godot 4.6 drops a Vector3 set on a `source_color` uniform from the material and
		# from its copy when the material is duplicated, and every shared surface something duplicated (the yards'
		# paving, the rubble and dressed stone built in code, their coping) was drawn at white, the region's tint lost)
		s.set_shader_parameter("tint", Color(tint.r, tint.g, tint.b))
		s.set_shader_parameter("tile_m", maxf(float(d.get("tile_m", 4.0)), 0.5))
		s.set_shader_parameter("world_uv", 1.0 if world_uv else 0.0)
		if src == "kit_pave":
			# (v5: the paving's metalness channel carries each stone's number, tools/worldkit/build_pave_ids.py)
			s.set_shader_parameter("metal_mul", 0.0)
		if slot == "kit_slate":
			# (v6: its own unwrap and tone, a slate at a time: KitSection._slate)
			s.set_shader_parameter("rough_add", 0.25)
			s.set_shader_parameter("spec_level", 0.12)
			s.set_shader_parameter("vcol", 1.0)
			# (the maps are a cream marble: under any tint a roof of it read as tan boards in full sun. Measured on the RTX
			# worker with a plain 50% grey on the same slates: that read near white and neutral, so the light is the sun's,
			# strong on a slope that faces it, and the tan was the marble's own colour)
			s.set_shader_parameter("desat", 1.0)
		if (slot == "kit_ashlar" or slot == "kit_hrtrim") and region == "fortress":
			# (v7) all the fortress's dressed stone one family of grey: piers, frames, bands and steps were the cream
			# marble's own colour in full sun (as the roof's slates were, section 12)
			s.set_shader_parameter("desat", 0.7)
			# (v8: and weathered; flat grey it read as concrete)
			s.set_shader_parameter("wear", 1.0)
			# (v13) and grained close up: the duel lens stands at the gatehouse's piers, and there their faces read as
			# smooth grey boards (the marble's 512 map over 3 m is soft at 2 m; the stone detail carries it, below)
			s.set_shader_parameter("normal_scale", 1.35)
		if slot == "kit_wall" and world_uv and region == "fortress":
			# (v10) rubble built in code (the guardhouse, the guard post, the stair's flanks, the inner wall's head) has no
			# piece's mask to dirty it, and read as yellow sand beside the curtain's grey: the same grey, its mortar deeper
			s.set_shader_parameter("desat", 0.6)
			s.set_shader_parameter("tint", Color(0.68, 0.67, 0.66))
			s.set_shader_parameter("normal_scale", 1.5)
			s.set_shader_parameter("ao_light", 0.7)
		if slot == "kit_marble" and region == "relic":
			s.set_shader_parameter("desat", 0.85)
			s.set_shader_parameter("wear", 1.2)
			s.set_shader_parameter("normal_scale", 1.6)
		if slot == "kit_bronze" and region == "fortress":
			# (v9, the reviewer's item 8: the gate's ribs and bands shone like new copper beside weathered stone)
			s.set_shader_parameter("rough_add", 0.22)
			s.set_shader_parameter("spec_level", 0.35)
		if slot == "kit_ceramic" and region == "fortress":
			# (v12) the makers' housings in the yards (the winch's, the engine's) weathered as the stone round them, and a
			# little darker: clean, they were plain white panels, the cheapest-looking thing in the winch yard
			# (v13: with the tint reaching it, the winch's housing still read as pale grey boards in the yard's shade at
			# walking height: darker again and more worn)
			s.set_shader_parameter("wear", 1.1)
			s.set_shader_parameter("tint", Color(tint.r * 0.66, tint.g * 0.65, tint.b * 0.63))
		if slot == "kit_cope":
			# (v12: the region's 0.3 never reached it (the tint note above), and the quoins and the stair's coping read as
			# white blocks; at 0.3 they were near black. A little lighter than the rubble round them)
			s.set_shader_parameter("tint", Color(tint.r * 1.5, tint.g * 1.5, tint.b * 1.5))
			s.set_shader_parameter("desat", 0.8)
			s.set_shader_parameter("wear", 1.0)
			s.set_shader_parameter("rough_add", 0.2)
			s.set_shader_parameter("spec_level", 0.2)
		if d.has("mask") and not world_uv and slot != "kit_slate":
			s.set_shader_parameter("mask_tex", _tex("%stex/%s_%s.png" % [DIR, d.mask, _tier(lib().masks.get(d.mask, {}))]))
			s.set_shader_parameter("mask_on", 1.0)
			var mk: Vector3 = reg.mask
			s.set_shader_parameter("leaks", mk.x)
			s.set_shader_parameter("stains", mk.y)
			s.set_shader_parameter("moss", mk.z)
			if slot == "kit_bronze":
				# on bronze the "moss" channel is verdigris and the leaks run green
				# (v13: as Color, the tint note above: a copy of this material lost its verdigris for the default moss)
				s.set_shader_parameter("moss_color", Color(0.2, 0.42, 0.36))
				s.set_shader_parameter("leaks_color", Color(0.12, 0.22, 0.18))
				s.set_shader_parameter("moss", maxf(mk.z, 0.35))
		if d.has("detail") and not Look.oldmat:
			s.set_shader_parameter("detail_tex", _tex("res://assets/textures/detail/detail_%s.png" % d.detail))
			s.set_shader_parameter("detail", 0.9 if (slot == "kit_ashlar" or slot == "kit_hrtrim") and region == "fortress" else 0.5)
		if slot == "kit_pave" and world_uv and region == "fortress":
			# (v4) a yard's paving: grime, the walked way, moss, damp and standing water (kit_surface.gdshader `yard`)
			s.set_shader_parameter("yard", 1.0)
			# (v7: the barbican's passage and the gate passage are vaulted over: stone with water in its joints)
			s.set_shader_parameter("roofed_a", Vector2(-140.0, -124.0))
			s.set_shader_parameter("roofed_b", Vector2(-176.0, -156.0))
			# (v13) the guardhouse's and the guard post's floors (KitSection.outer)
			s.set_shader_parameter("rooms", PackedVector4Array([Vector4(-15.75, -105.75, -8.25, -96.25), Vector4(12.8, -93.4, 15.4, -89.4)]))
			# (v5: laid a half larger than the road's, so a yard's stones are setts a foot and more across)
			s.set_shader_parameter("tile_m", 6.0)
			s.set_shader_parameter("yard_tex", _tex(DIR + "tex/kit_rock_detail_512.png"))
		if slot == "kit_ceramic":
			s.set_shader_parameter("rough_add", 0.12)
		if slot.begins_with("kit_rocks"):
			# scanned rock: turf and moss on what faces up (the hill's own green), the detail layer finer (the scans' own
			# unwraps are one 512 cell each: the detail carries the close view)
			s.set_shader_parameter("up_moss", float(reg.get("rock_moss", 0.0)))
			# (v3) the close view is a tiling rock layer from the world's axes (tools/worldkit/build_rock_detail.py)
			s.set_shader_parameter("detail_tex", _tex(DIR + "tex/kit_rock_detail_512.png"))
			s.set_shader_parameter("detail_tri", 1.0)
			s.set_shader_parameter("detail_m", 1.1)
			s.set_shader_parameter("detail", 1.0)
			# (v11) beds and joints on what stands steep, earth and scree at the foot (kit_surface.gdshader `strata`, `soil`)
			s.set_shader_parameter("strata", 1.0)
			s.set_shader_parameter("soil", 1.0)
			s.set_shader_parameter("noise_tex", Highland._noise_tex())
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
	var far_at := 0.0        # (v4) over 0: beyond this many metres from the set's middle its own pieces are not drawn;
	                         # one mesh stands in for them all, shadowless, at their coarse levels (`_far`, commit)
	var _far: Array = []     # [mesh, transform, slots, region, [the piece's instances]]
	var _cast: Array = []    # (v4) [piece, transform, cell] of what is merged and casts a shadow (commit: its shadow proxy)
	var cell_off := 0.0      # (where a band's edge lies: band = floor((z + cell_off) / cell))
	var cell := 0.0          # (v4) over 0, with `merge`: the merged meshes are cut in bands this deep along z, so that
	                         # the part of a long yard behind the camera is not drawn (a merged mesh is culled whole)
	var ground: Array = []   # [local ground point, blend (m), slope] for the next pieces added (scanned rocks; `grounded`)
	var lean := 0.0          # (v12) degrees the next pieces are tipped forward, toward their own +Z (a rock face over a gorge)
	var lod_k := 1.0         # (v12) the distances at which the next pieces with levels of their own drop to coarser ones, as a share

	func add(piece: String, at: Vector3, yaw_deg: float = 0.0, scale: float = 1.0, reg: String = "") -> void:
		var m := WorldKit.mesh(piece)
		if m == null:
			push_warning("WorldKit: no piece " + piece)
			return
		var x := WorldKit.xf(at, yaw_deg, scale)
		if lean != 0.0:
			x.basis = (Basis(Vector3.UP, deg_to_rad(yaw_deg)) * Basis(Vector3.RIGHT, deg_to_rad(lean))).scaled(Vector3.ONE * scale)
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
			var d1 := maxf(16.0, (bb.size.y * 3.0 if bb.size.x > bb.size.y * 2.5 else bb.get_longest_axis_size() * 4.0) * scale * lod_k)
			var cuts: Array = [0.0, d1, d1 * 2.6, 0.0]
			var mine: Array = []
			if far_at > 0.0 and not OS.get_cmdline_user_args().has("--kitnofar"):
				_far.append([chain[chain.size() - 1] if chain.size() > 1 else WorldKit.coarse(piece, 10), x, names, r, mine])
			for li in chain.size():
				var mi := MeshInstance3D.new()
				mine.append(mi)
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
					if not low and WorldKit.proxy():
						# (v12 budget) its shadow by a twin drawn only into the shadow maps, at coarser levels (a pass
						# picks levels by the camera's distance, so the sun's cascade drew the masonry near the camera
						# at full detail a second time)
						mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						var sh := MeshInstance3D.new()
						mine.append(sh)
						sh.name = "%s_%d_sh" % [piece, count]
						sh.mesh = m
						sh.transform = x
						sh.material_override = WorldKit.material("kit_dark", "fortress")
						sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
						sh.lod_bias = 0.15
						into.add_child(sh)
				if chain.size() > 1:
					mi.visibility_range_begin = float(cuts[li])
					mi.visibility_range_begin_margin = 2.0 if li > 0 else 0.0
					if far_at <= 0.0:
						# (v12) each level hangs on the next coarser one (`visibility_parent`: drawn only while that one is
						# not), its end left open. CourtRoute._tune then sets the end of every small object's range (48 m,
						# 110 m) after the set is built, and a small rock's finer levels were drawn with its coarser ones
						# out to there. (With a far stand-in the pieces hang on it instead: their ends are set here.)
						pass
					else:
						mi.visibility_range_end = float(cuts[li + 1]) if li < chain.size() - 1 else 0.0
						mi.visibility_range_end_margin = 2.0 if li < chain.size() - 1 else 0.0
				into.add_child(mi)
			if chain.size() > 1 and far_at <= 0.0:
				for li in chain.size() - 1:
					var fine := mine[li] as MeshInstance3D
					fine.visibility_parent = fine.get_path_to(mine[li + 1] as MeshInstance3D)
			return
		var band := int(floor((at.z + cell_off) / cell)) if cell > 0.0 else 0
		if not low and WorldKit.proxy():
			_cast.append([piece, x, band])
		if low and far_at > 0.0 and not merge and not OS.get_cmdline_user_args().has("--kitnofar"):
			_far.append([WorldKit.coarse(piece, 10), x, names, r, []])
		for i in names.size():
			var key := "%s|%s|%d%s" % [names[i], r, band, "|low" if low else ""]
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
			var is_low: bool = parts[0] == "kit_glow" or parts.size() > 3 or parts[0] == "kit_core" or (merge and (parts[0] == "kit_bronze" or parts[0] == "kit_ceramic"))
			var gk := "%s%s" % ["L" if is_low else "C", parts[2]]
			if not groups.has(gk):
				groups[gk] = [ArrayMesh.new(), []]
			(tools[key] as SurfaceTool).commit(groups[gk][0] as ArrayMesh)
			(groups[gk][1] as Array).append(WorldKit.material(parts[0], parts[1]))
		var lows: Array = []
		for gk: String in groups:
			var low: bool = gk.begins_with("L")
			var mi := MeshInstance3D.new()
			mi.name = "Kit_low" if low else "Kit_cast"
			if low:
				lows.append(mi)
			mi.mesh = groups[gk][0]
			var mats: Array = groups[gk][1]
			for i in mats.size():
				mi.set_surface_override_material(i, mats[i])
			if low or not _cast.is_empty():
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			into.add_child(mi)
			tris += mi.mesh.get_faces().size() / 3
		tools.clear()
		if not _cast.is_empty():
			# (v4 budget) a merged mesh has no levels of detail, and every shadow pass that reaches it (the sun's
			# cascades, each brazier's) drew all of it: the forecourt's 780 thousand primitives. Its shadow is cast by a
			# proxy instead: the same pieces at the coarse level their import made (WorldKit.coarse), one surface, drawn
			# only into shadow maps.
			var sts2 := {}
			for e: Array in _cast:
				if not sts2.has(e[2]):
					var st := SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					sts2[e[2]] = st
				var cm := WorldKit.coarse(e[0])
				for i in cm.get_surface_count():
					var sm := cm.surface_get_material(i)
					var slot: String = sm.resource_name if sm != null else ""
					if slot == "kit_glow" or slot == "kit_core" or slot == "kit_bronze" or slot == "kit_ceramic":
						continue
					(sts2[e[2]] as SurfaceTool).append_from(cm, i, e[1])
			for b: int in sts2:
				var sh := MeshInstance3D.new()
				sh.name = "Kit_shadow"
				sh.mesh = (sts2[b] as SurfaceTool).commit()
				sh.material_override = WorldKit.material("kit_dark", "fortress")
				sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				into.add_child(sh)
			_cast.clear()
		if not _far.is_empty():
			# (v4) the far stand-in: seen from another yard, the set is one object and no shadow pass. Its pieces hang on
			# it (`visibility_parent`): they are drawn only while it is not.
			var sts := {}
			var order: Array = []
			for e: Array in _far:
				var fm: Mesh = e[0]
				for i in fm.get_surface_count():
					var sm := fm.surface_get_material(i)
					var slot: String = sm.resource_name if sm != null and sm.resource_name != "" else str((e[2] as Array)[mini(i, (e[2] as Array).size() - 1)])
					var key := "%s|%s" % [slot, e[3]]
					if not sts.has(key):
						var st := SurfaceTool.new()
						st.begin(Mesh.PRIMITIVE_TRIANGLES)
						sts[key] = st
						order.append(key)
					(sts[key] as SurfaceTool).append_from(fm, i, e[1])
			var am := ArrayMesh.new()
			var far := MeshInstance3D.new()
			far.name = "Kit_far"
			for key: String in order:
				(sts[key] as SurfaceTool).commit(am)
			far.mesh = am
			for i in order.size():
				var parts := (order[i] as String).split("|")
				far.set_surface_override_material(i, WorldKit.material(parts[0], parts[1]))
			far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# (the range is measured to the mesh's middle; the pieces' own ranges to theirs)
			far.visibility_range_begin = far_at
			far.visibility_range_begin_margin = 2.0
			into.add_child(far)
			for e: Array in _far:
				for mi: MeshInstance3D in e[4]:
					mi.visibility_parent = mi.get_path_to(far)
			for mi: MeshInstance3D in lows:
				mi.visibility_parent = mi.get_path_to(far)
			_far.clear()
