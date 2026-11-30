class_name OldGfx
extends RefCounted
## Dev (`--oldgfx`): the parts of the old image settings that live outside Game.apply_settings.

const FOLIAGE := ["res://src/world/court_ivy.gdshader", "res://src/world/highland_grass.gdshader", "res://src/fx/grass_sway.gdshader"]
static var _held: Array = []

## The foliage shaders without alpha-to-coverage (their old hard cut). The shaders are held so every later load
## gets the same, changed resource.
static func foliage() -> void:
	for path: String in FOLIAGE:
		var sh: Shader = load(path)
		sh.code = sh.code.replace("#define FOLIAGE_A2C", "")
		_held.append(sh)
