extends Node
## Dev: numbers behind the rig pass's joined clips (docs/ANIMATION_AUDIT.md, section 10), headless.
##   godot --headless --path . res://src/dev/rig_probe.tscn -- [--body=f]
## Prints, on the real knight: the ground the walk start and stop clips cover, where each hands over to the walk loop,
## how far each turn clip turns, and the lengths of the standing idles.

func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Game.save_dir_override = "user://rig_probe_tmp"
	Game.profile = Game.default_profile()
	Game.profile.body = str(args.get("body", "m"))
	var rig := FighterRig.new()
	add_child(rig)
	rig.build(Duel.player_look(), false)
	await get_tree().process_frame
	await get_tree().process_frame
	var sk := rig.skin
	var wl := SkinDriver.clip_length(FighterRig.WALK_CLIP)
	print("== rig probe body=%s" % Game.profile.body)
	print("  walk loop %.2f s, %.2f m a cycle on the ground" % [wl, sk.clip_ground_stride(FighterRig.WALK_CLIP)])
	for cn: String in [FighterRig.START_CLIP, FighterRig.STOP_CLIP]:
		var c := sk.clip_ground_curve(cn)
		var l := SkinDriver.clip_length(cn)
		var at := sk.clip_match(FighterRig.WALK_CLIP, cn, l if cn == FighterRig.START_CLIP else 0.0)
		var a0 := sk._clip_ankles(cn, 0.0)
		var a1 := sk._clip_ankles(cn, l)
		print("  %s  %.2f s  covers %.2f m (quarter points %.2f %.2f %.2f)  joins the walk loop at %.2f s (phase %.2f of a cycle)" % [cn, l, c[32], c[8], c[16], c[24], at, at / wl])
		print("      feet apart along the way (left ahead +): first frame %+.2f m, last %+.2f m; across: %.2f m, %.2f m" % [(a0.Right as Vector3).z - (a0.Left as Vector3).z, (a1.Right as Vector3).z - (a1.Left as Vector3).z, absf((a0.Right as Vector3).x - (a0.Left as Vector3).x), absf((a1.Right as Vector3).x - (a1.Left as Vector3).x)])
	var w0 := sk._clip_ankles(FighterRig.WALK_CLIP, 0.0)
	print("  walk loop feet across: %.2f m" % absf((w0.Right as Vector3).x - (w0.Left as Vector3).x))
	for cn: String in ["turn_l90", "turn_r90"]:
		var l := SkinDriver.clip_length(cn)
		print("  %s  %.2f s  turns the hips %+.0f deg (quarter points %+.0f %+.0f %+.0f)" % [cn, l, rad_to_deg(SkinDriver.clip_yaw(cn, l)), rad_to_deg(SkinDriver.clip_yaw(cn, l * 0.25)), rad_to_deg(SkinDriver.clip_yaw(cn, l * 0.5)), rad_to_deg(SkinDriver.clip_yaw(cn, l * 0.75))])
	for cn: String in [FighterRig.EASE_CLIP, FighterRig.EASE_CLIP_B, "ss_idle", "ss_idle2"]:
		var a := sk._clip_ankles(cn, 0.0)
		# what the loop itself moves: hip height, and the chest's turn (the breath)
		var an: Animation = SkinDriver._lib.get_animation(cn)
		var map := sk._track_map(cn)
		var lo := 1e9
		var hi := -1e9
		var turn := 0.0
		var q0: Quaternion = an.rotation_track_interpolate(map["Spine2"], 0.0)
		for i in 40:
			var tt := an.length * i / 40.0
			var hy: float = an.position_track_interpolate(map["_pos"], tt).y * sk.rest["Hips"].origin.y * sk.root.scale.y * (sk.root.global_transform.affine_inverse() * sk.skel.global_transform).basis.get_scale().y
			lo = minf(lo, hy)
			hi = maxf(hi, hy)
			turn = maxf(turn, q0.angle_to(an.rotation_track_interpolate(map["Spine2"], tt)))
		print("  %s  %.2f s  feet across %.2f m, along %+.2f m   hips rise and fall %.1f cm, chest turns %.1f deg" % [cn, SkinDriver.clip_length(cn), absf((a.Right as Vector3).x - (a.Left as Vector3).x), (a.Right as Vector3).z - (a.Left as Vector3).z, (hi - lo) * 100.0, rad_to_deg(turn)])
	# a clip's own fingers on this skeleton: how far each finger's first joint is bent from the open hand, and whether
	# the finger goes toward the palm (+) or over the back of the hand (-)
	if SkinDriver.rigpass:
		for cn: String in ["walk", "ss_idle", "th_idle", "ss_death_b"]:
			rig.test_clip = cn
			await get_tree().process_frame
			await get_tree().process_frame
			for side: String in ["Left", "Right"]:
				sk.curl(side, 0.0)
				var ax := sk._grip_rest(side)
				if ax.is_empty() or not sk._finger_q.has(side):
					print("  fingers %s %s: none in the clip" % [cn, side])
					continue
				var hb: Basis = sk.skel.get_bone_global_pose(sk.bone[side + "Hand"]).basis.orthonormalized() * (sk.rest[side + "Hand"] as Transform3D).basis.orthonormalized().inverse()
				var palm: Vector3 = hb * (ax[2] as Vector3)
				var line := ""
				for f: String in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
					var b1 := "%sHand%s1" % [side, f]
					var b3 := "%sHand%s3" % [side, f]
					var q: Quaternion = sk.skel.get_bone_pose_rotation(sk.bone[b1])
					var ang := rad_to_deg(q.angle_to(sk.skel.get_bone_rest(sk.bone[b1]).basis.get_rotation_quaternion()))
					var dirn: Vector3 = (sk.skel.get_bone_global_pose(sk.bone[b3]).origin - sk.skel.get_bone_global_pose(sk.bone[b1]).origin).normalized()
					line += "%s %.0f deg (%+.2f)  " % [f, ang, dirn.dot(palm)]
				print("  fingers %s %s: %s" % [cn, side, line])
	get_tree().quit()
