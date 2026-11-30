extends SceneTree
## Sets texture import parameters through the editor's importer (docs/GRAPHICS_AUDIT.md, the phone settings pass).
## It does what the editor's Import dock does: writes the parameter into the file's import configuration with
## ConfigFile and has EditorFileSystem reimport the file, which rewrites the whole `.import` and the imported copies.
## `.import` files are never edited as text. Source images are not touched.
##   .tools/Godot_v4.6-stable_linux.x86_64 --headless --editor --path . --script tools/texture_import.gd [-- --dry]
## Running it again changes nothing. Add a model to HERO to give it the large textures.

## Models the camera is close to in Phone Test 03: both knights (the starting suit of each body) and the Courtyard's
## foes. Colour, normal and ORM at 2048; colour and ORM in the high quality format (ASTC 4x4 on the phone).
const HERO := ["knight_m_v4", "knight_f_v3", "ashen_sentinel", "cls_humanoid", "cls_heavy", "cls_giant", "cls_double_weapon"]
## Every figure's ORM map in the high quality format: roughness and metal in one 4-bit ETC2 block came out at 28 dB.
const FIGURES := ["knight_", "cls_", "ashen_sentinel", "cathedral_beast", "crimson_widow", "devourer", "dragon_", "forgotten_monarch",
	"frostbound_king", "gravewarden", "hollow_executioner", "merchant_v1", "pale_huntsman"]
const MODELS := "res://assets/models/"
const GEAR_TEX := "res://assets/models/gear/tex/"
const RELIC := "res://assets/models/witness/tex/relic_bone_n.png"

var _n := 0

func _initialize() -> void:
	_n = 0

func _process(_dt: float) -> bool:
	_n += 1
	var efs := EditorInterface.get_resource_filesystem()
	if _n < 10 or efs.is_scanning():
		return false
	var dry := OS.get_cmdline_user_args().has("--dry")
	var want := {}      # path -> {param: value}
	for f: String in DirAccess.get_files_at(MODELS):
		if not (f.ends_with(".png") or f.ends_with(".jpg")):
			continue
		var p := {}
		if f.contains("_NormalGL_"):
			p["compress/normal_map"] = 1
		for h: String in HERO:
			if f.begins_with(h + "_Color_") or f.begins_with(h + "_NormalGL_") or f.begins_with(h + "_ORM_"):
				p["process/size_limit"] = 2048
				if not f.contains("_NormalGL_"):
					p["compress/high_quality"] = true
		if f.contains("_ORM_"):
			for g: String in FIGURES:
				if f.begins_with(g):
					p["compress/high_quality"] = true
		if not p.is_empty():
			want[MODELS + f] = p
	for f: String in DirAccess.get_files_at(GEAR_TEX):
		if f.ends_with(".png"):
			var p := {"mipmaps/generate": true}
			if f.ends_with("_n.png"):
				p["compress/normal_map"] = 1
			want[GEAR_TEX + f] = p
	want[RELIC] = {"compress/normal_map": 1}
	var changed := PackedStringArray()
	for path: String in want:
		var cf := ConfigFile.new()
		if cf.load(path + ".import") != OK:
			print("TEXIMPORT no import configuration: ", path)
			continue
		var dirty := false
		for k: String in want[path]:
			if cf.get_value("params", k) != want[path][k]:
				print("TEXIMPORT %s  %s: %s -> %s" % [path.get_file(), k, cf.get_value("params", k), want[path][k]])
				cf.set_value("params", k, want[path][k])
				dirty = true
		if dirty:
			changed.append(path)
			if not dry:
				cf.save(path + ".import")
	print("TEXIMPORT %d of %d textures to reimport%s" % [changed.size(), want.size(), " (dry run)" if dry else ""])
	if not dry and not changed.is_empty():
		efs.reimport_files(changed)
	return true
