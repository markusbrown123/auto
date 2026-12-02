extends Node
## Capture harness for screens main.gd has no dev start for (WS6). Run as a scene, as tools/shoot.sh runs the game:
##   godot --path . res://src/ui/dev_ui_shot.tscn -- --what=victory|heir --out=<png> [--at=<seconds>] [--rpg2]
##     victory [--tiers]: the Ashen Sentinel's victory screen over a real duel. --tiers (with rpg2): Long Watch's track
##       is brought to one point short of each tier in turn and the Sentinel beaten three times with Game.on_victory;
##       the three real results' marks and unlocks (knowledge, technique, ability) are shown on one screen.
##     heir [--story_v2] [--heir_demo=...]: "Who returns" (HeirChoice) for a new legacy waiting for its heir.
## The image is the viewport's own screenshot. Writes no real save (a temporary save folder).

var _args := {}

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Game.save_dir_override = OS.get_cache_dir() + "/hollow_reign_dev_ws6_shot"
	DirAccess.make_dir_recursive_absolute(Game.save_dir_override)
	UI.apply(self)
	Game.profile = Game.default_profile()
	Game.profile.body = str(_args.get("body", "m"))
	Game.apply_settings()
	match str(_args.get("what", "victory")):
		"heir":
			Game.profile.flags["heir_pending"] = true
			if _args.has("story_v2"):
				StoryV2.begin()
			add_child(HeirChoice.new())
		_:
			_victory()
	await get_tree().create_timer(float(_args.get("at", "4"))).timeout
	await RenderingServer.frame_post_draw
	var out := str(_args.get("out", "/tmp/ui_shot.png"))
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()

func _victory() -> void:
	Game.start_run("courtyard")
	var r := {}
	if Game.rpg2() and _args.has("tiers"):
		Game.choose_blade("w_starfall")             # the keyed core is written into it
		var need: Array = Game.weapon_mastery("w_starfall").need
		for t: int in 3:
			Game.profile.rpg2.mastery["w_starfall"] = int(need[t]) - 1
			var one := Game.on_victory("ashen_sentinel", 60.0)
			if r.is_empty():
				r = one
			else:
				r.mastery_ups.append_array(one.mastery_ups)
				r.unlocks.append_array(one.unlocks)
	else:
		r = Game.on_victory("ashen_sentinel", 60.0)
	var d := Duel.new()
	add_child(d)
	d.setup("ashen_sentinel", {"skip_intro": true})
	d.set_process(false)
	Overlays.victory(d, Db.foes.ashen_sentinel, r, d.sim, func(): pass)
