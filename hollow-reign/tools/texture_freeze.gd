extends SceneTree
## Sets explicit, frozen import settings on the ground textures (assets/textures/floor_*) through Godot's own
## ConfigFile, for Godot to reimport: video-memory compressed (S3TC/BPTC on desktop, ETC2/ASTC on phones) with
## mipmaps; `_n` files are normal maps (two-channel compression), the others are not. Nothing is left on "Detect",
## so the editor has no reason to rewrite a .import (commit 6d6b1f8). Run, then let Godot import:
##   .tools/Godot_v4.6-stable_linux.x86_64 --headless --path . --script tools/texture_freeze.gd
##   tools/check.sh          (--import: reimports what changed and rewrites the .import files itself)
const DIR := "res://assets/textures"

func _init() -> void:
	var changed := 0
	for f: String in DirAccess.get_files_at(DIR):
		if not f.begins_with("floor_") or not f.ends_with(".import"):
			continue
		var cf := ConfigFile.new()
		if cf.load(DIR + "/" + f) != OK:
			continue
		var want := {"compress/mode": 2, "compress/high_quality": false, "mipmaps/generate": true, "mipmaps/limit": -1,
			"compress/normal_map": 1 if f.ends_with("_n.png.import") else 2, "roughness/mode": 1, "detect_3d/compress_to": 0,
			"process/size_limit": 1024}
		var diff := false
		for k: String in want:
			if cf.get_value("params", k) != want[k]:
				cf.set_value("params", k, want[k])
				diff = true
		if diff:
			cf.save(DIR + "/" + f)
			changed += 1
			print("set ", f)
	print("texture_freeze: %d changed" % changed)
	quit()
