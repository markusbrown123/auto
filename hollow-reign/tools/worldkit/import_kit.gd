extends SceneTree
## World Builder: import settings of the kit's textures (assets/world/kit/tex/), set through the editor's importer
## exactly as tools/texture_import.gd does it: the parameter is written into the file's import configuration with
## ConfigFile and EditorFileSystem reimports the file. `.import` files are never edited as text.
##   .tools/Godot_v4.6-stable_linux.x86_64 --headless --editor --path . --script tools/worldkit/import_kit.gd [-- --dry]
## *_normal_*: flagged as normal maps (two-channel block compression, the importer renormalises the mipmaps);
## *_2k: the project's 1024 size limit lifted to 2048; everything: mipmaps, VRAM compression (ASTC/ETC2 on the phone).
## Running it again changes nothing.
const TEX := "res://assets/world/kit/tex/"
var _n := 0

func _process(_dt: float) -> bool:
	_n += 1
	var efs := EditorInterface.get_resource_filesystem()
	if _n < 10 or efs.is_scanning():
		return false
	var dry := OS.get_cmdline_user_args().has("--dry")
	var changed := PackedStringArray()
	var total := 0
	for f: String in DirAccess.get_files_at(TEX):
		if not (f.ends_with(".jpg") or f.ends_with(".png")):
			continue
		total += 1
		var want := {"mipmaps/generate": true, "compress/mode": 2, "process/size_limit": 2048 if f.contains("_2k.") else 1024,
			"compress/normal_map": 1 if f.contains("_normal_") else 0}
		var cf := ConfigFile.new()
		if cf.load(TEX + f + ".import") != OK:
			print("KITIMPORT no import configuration yet (run --import first): ", f)
			continue
		var dirty := false
		for k: String in want:
			if cf.get_value("params", k) != want[k]:
				print("KITIMPORT %s  %s: %s -> %s" % [f, k, cf.get_value("params", k), want[k]])
				cf.set_value("params", k, want[k])
				dirty = true
		if dirty:
			changed.append(TEX + f)
			if not dry:
				cf.save(TEX + f + ".import")
	print("KITIMPORT %d of %d textures to reimport%s" % [changed.size(), total, " (dry run)" if dry else ""])
	if not dry and not changed.is_empty():
		efs.reimport_files(changed)
	return true
