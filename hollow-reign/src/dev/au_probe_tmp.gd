extends Node
func _ready() -> void:
	Game.save_dir_override = "user://anim_audit_tmp"
	Game.profile = Game.default_profile()
	var r := FighterRig.new()
	add_child(r)
	r.build(Duel.player_look(), false)
	r.combat_steps = true
	var foe: Dictionary = Db.foes["gate_colossus"]
	var look: Dictionary = foe.rig.duplicate()
	look["skin"] = "res://assets/models/cls_giant.glb" if ResourceLoader.exists("res://assets/models/cls_giant.glb") else look.get("skin", "")
	look.merge(Duel.weapon_model(Duel.FOE_WEAPON["greatsword"]))
	var f := FighterRig.new()
	add_child(f)
	f.build(look, true)
	f.position = Vector3(0, 0, -3)
	f.rotation.y = PI
	f.combat_steps = true
	for i in 5:
		await get_tree().process_frame
	var D := {"R": Vector2(1, 0), "L": Vector2(-1, 0), "U": Vector2(0, 1), "D": Vector2(0, -1), "DL": Vector2(-0.7, -0.7), "DR": Vector2(0.7, -0.7)}
	for k: String in D:
		r.guard()
		await get_tree().process_frame
		r.swing(D[k], 0.27)
		var a: Dictionary = r._au
		if a.is_empty():
			print("PLAYER ", k, " no authored"); continue
		var L := SkinDriver.clip_length(str(a.clip))
		print("PLAYER %-2s %-14s len %.2f  skipped wind-up 0..%.2f  played %.2f>%.2f in %.2f s (x%.1f)  then to %.2f at x1.2  shown %.0f%% of the clip  roll %.0f deg" % [k, a.clip, L, a.pre, a.pre, a.tc, a.hit, (float(a.tc) - float(a.pre)) / maxf(float(a.hit), 0.001), a.t_out, 100.0 * (float(a.t_out) - float(a.pre)) / L, rad_to_deg(float(a.roll))])
		for j in 40:
			await get_tree().process_frame
	for at: Dictionary in [{"dir": "L", "windup": 1.4, "swing": 0.36, "kind": "sweep"}, {"dir": "R", "windup": 1.4, "swing": 0.36, "kind": "sweep"}, {"dir": "D", "windup": 0.6, "swing": 0.28, "kind": "slam"}]:
		f.guard()
		await get_tree().process_frame
		f.telegraph(DuelSim.dir_vec(at.dir), at.windup, at.swing, at.kind)
		var a: Dictionary = f._au
		if a.is_empty():
			print("FOE ", at.dir, " no authored"); continue
		var L := SkinDriver.clip_length(str(a.clip))
		print("FOE %-2s %-14s len %.2f  warning %.2f s shows clip %.2f>%.2f (its own %.2f s, x%.2f)  blow %.2f>%.2f in %.2f s (x%.1f)  out to %.2f  roll %.0f deg" % [at.dir, a.clip, L, a.from, a.pre, a.ts, float(a.ts) - float(a.pre), (float(a.ts) - float(a.pre)) / maxf(float(a.from), 0.001), a.ts, a.tc, float(a.hit) - float(a.from), (float(a.tc) - float(a.ts)) / maxf(float(a.hit) - float(a.from), 0.001), a.t_out, rad_to_deg(float(a.roll))])
		for j in 150:
			await get_tree().process_frame
	get_tree().quit()
