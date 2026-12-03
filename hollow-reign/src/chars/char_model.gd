class_name CharModel
extends RefCounted
## A Character Builder character (tools/charbuilder, docs/CHARACTER_BUILDER.md) dressed for the game: reads the
## manifest beside the model (res://assets/chars/<id>/<id>.json), gives every mesh its material (skin, eyes, teeth,
## hair cards, cloth, fitted armour) and builds the FaceDriver for its head.
##
##   var skin := SkinDriver.attach(parent, CharModel.path("orren_40"))    # or FighterRig look.skin = CharModel.path(id)
##   var cm := CharModel.dress(skin.root, "orren_40")
##   cm.face.speak("orren_meet_01")
const DIR := "res://assets/chars/"
const SKIN := preload("res://src/fx/char_skin.gdshader")
const EYE := preload("res://src/fx/char_eye.gdshader")
const HAIR := preload("res://src/fx/char_hair.gdshader")

var id := ""
var info := {}
var root: Node3D
var skel: Skeleton3D
var face: FaceDriver
var meshes := {}                   # mesh name -> MeshInstance3D
var mats := {}                     # material name -> Material

static func path(cid: String, lod := 0) -> String:
	return "%s%s/%s%s.glb" % [DIR, cid, cid, "_lod1" if lod == 1 else ""]

static func has(cid: String) -> bool:
	return ResourceLoader.exists(path(cid))

static func manifest(cid: String) -> Dictionary:
	var p := "%s%s/%s.json" % [DIR, cid, cid]
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}

## The id of a model path under assets/chars ("" for any other model), so code that only has a path can dress it.
static func id_of(model_path: String) -> String:
	if not model_path.begins_with(DIR):
		return ""
	return model_path.get_file().get_basename().trim_suffix("_lod1")

static func dress(model_root: Node3D, cid: String, with_face := true) -> CharModel:
	var cm := CharModel.new()
	cm.id = cid
	cm.root = model_root
	cm.info = manifest(cid)
	for s in model_root.find_children("*", "Skeleton3D", true, false):
		cm.skel = s
		break
	var defs: Dictionary = cm.info.get("materials", {})
	for mi: MeshInstance3D in model_root.find_children("*", "MeshInstance3D", true, false):
		cm.meshes[String(mi.name)] = mi
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var src: Material = mi.mesh.surface_get_material(s)
			var mname := String(src.resource_name) if src else ""
			if not defs.has(mname):
				continue
			if not cm.mats.has(mname):
				cm.mats[mname] = cm._material(defs[mname])
			mi.set_surface_override_material(s, cm.mats[mname])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.extra_cull_margin = 0.5
	if with_face and cm.skel:
		cm.face = FaceDriver.new()
		cm.face.setup(cm)
		model_root.add_child(cm.face)
	return cm

func _tex(file: String) -> Texture2D:
	if file == "":
		return null
	var p: String = file if file.begins_with("res://") else "%s%s/%s" % [DIR, id, file]
	return load(p) if ResourceLoader.exists(p) else null

func _color(v: Variant, fallback := Color.WHITE) -> Color:
	if v is Array and v.size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2])).srgb_to_linear() if false else Color(float(v[0]), float(v[1]), float(v[2]))
	return fallback

func _material(d: Dictionary) -> Material:
	match str(d.get("kind", "")):
		"skin":
			var m := ShaderMaterial.new()
			m.shader = SKIN
			m.set_shader_parameter("albedo_tex", _tex(d.get("albedo", "")))
			m.set_shader_parameter("normal_tex", _tex(d.get("normal", "")))
			m.set_shader_parameter("rsa_tex", _tex(d.get("rsa", "")))
			for k: String in ["wrap", "spec", "normal_scale", "rough_scale", "back_light"]:
				if d.has(k):
					m.set_shader_parameter(k, float(d[k]))
			return m
		"eye":
			var m := ShaderMaterial.new()
			m.shader = EYE
			m.set_shader_parameter("albedo_tex", _tex(d.get("albedo", "")))
			m.set_shader_parameter("tint", _color(d.get("tint")))
			return m
		"teeth":
			var m := StandardMaterial3D.new()
			m.albedo_texture = _tex(d.get("albedo", ""))
			m.albedo_color = Color(0.82, 0.78, 0.72)
			m.roughness = 0.35
			m.metallic_specular = 0.4
			return m
		"alpha", "cards":
			var m := ShaderMaterial.new()
			m.shader = HAIR
			m.set_shader_parameter("albedo_tex", _tex(d.get("albedo", "")))
			m.set_shader_parameter("tint", _color(d.get("tint")))
			m.set_shader_parameter("use_tex_color", float(d.get("tex_color", 0.0)))
			for k: String in ["alpha_cut", "rough", "shine", "grey"]:
				if d.has(k):
					m.set_shader_parameter(k, float(d[k]))
			return m
		_:
			# cloth, leather, fitted armour: ordinary PBR from an albedo / normal / ORM set
			var m := StandardMaterial3D.new()
			m.albedo_texture = _tex(d.get("albedo", ""))
			m.albedo_color = _color(d.get("tint"))
			var n := _tex(d.get("normal", ""))
			if n:
				m.normal_enabled = true
				m.normal_texture = n
				m.normal_scale = float(d.get("normal_scale", 1.0))
			var orm := _tex(d.get("orm", ""))
			if orm:
				m.ao_enabled = true
				m.ao_texture = orm
				m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				m.roughness_texture = orm
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				m.metallic_texture = orm
				m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
				m.metallic = float(d.get("metal", 1.0))
			else:
				m.roughness = float(d.get("rough", 0.8))
				m.metallic = float(d.get("metal", 0.0))
			m.metallic_specular = float(d.get("spec", 0.4))
			if d.get("two_sided", false):
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
			return m

## Triangles and the texture memory this character adds on a phone (ASTC 4x4 colour and packed maps, mipmapped).
func cost() -> Dictionary:
	var tris := 0
	var shapes_bytes := 0
	for n: String in meshes:
		var mi: MeshInstance3D = meshes[n]
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			tris += idx.size() / 3 if idx.size() > 0 else verts.size() / 3
			shapes_bytes += verts.size() * mi.mesh.get_blend_shape_count() * 24      # position, normal (and tangent) deltas
	var seen := {}
	var tex_bytes := 0
	for mn: String in mats:
		var m: Material = mats[mn]
		var list: Array = []
		if m is ShaderMaterial:
			for p: String in ["albedo_tex", "normal_tex", "rsa_tex"]:
				list.append(m.get_shader_parameter(p))
		elif m is BaseMaterial3D:
			list = [m.albedo_texture, m.normal_texture, m.roughness_texture]
		for t: Variant in list:
			if t is Texture2D and not seen.has(t.get_rid()):
				seen[t.get_rid()] = true
				tex_bytes += int(t.get_width() * t.get_height() * 1.3333)      # 8 bits a texel in ASTC 4x4 / ETC2, plus mipmaps
	return {"tris": tris, "texture_mb": tex_bytes / 1048576.0, "shape_mb": shapes_bytes / 1048576.0, "textures": seen.size()}
