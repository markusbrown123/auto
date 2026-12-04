class_name FighterRig
extends Node3D
## Procedurally built and procedurally animated armoured fighter.
## The body is a set of segments driven by a few control points (pelvis, chest,
## hands, feet) with analytic two-bone IK, so every attack direction is an
## exact, readable arc and new enemies are just a parameter dictionary.
## Local space: forward is -Z, right is +X.

enum Mode { GUARD, WINDUP, STRIKE, FOLLOW, RECOVER, STAGGER, HURT, DODGE, DEAD, ROAR, THRUST_WINDUP, THRUST }

const UPPER := 0.31
const FORE := 0.30
const THIGH := 0.46
const SHIN := 0.48
const ARC_MAX := 1.75

var cfg: Dictionary = {}
var mirror := 1.0            # +1 player (seen from behind), -1 foe (seen from the front)
var mode: int = Mode.GUARD
var two_handed := false
var _weapon_kind := ""
var has_shield := false
var dual := false
var blocking := false
var weapon_len := 1.0
var time_scale := 1.0

# animation state
var _t := 0.0                 # time in current mode
var _dur := 1.0
var _swing := 0.3
var _arc_dir := Vector3.RIGHT
var _theta := 0.0
var _hand := Vector3(0.22, 1.05, -0.32)
var _blade := Vector3(-0.2, 0.92, -0.33).normalized()
var _hand_l := Vector3(-0.25, 1.1, -0.28)
var _blade_l := Vector3(0.2, 0.92, -0.33).normalized()
var _root := Vector3.ZERO      # rig-local offset (dodges, lunges, knock-back)
var _root_target := Vector3.ZERO
var _lean := 0.0
var _twist := 0.0
var _crouch := 0.0
var _dodge_side := 0.0
var _clock := 0.0
var _flash := 0.0
var _far := 0.0               # extra stand-off distance (foe retreats)
var _far_target := 0.0
var _death_dir := 1.0
var _thrust_from := Vector3.ZERO

# nodes
var body: Node3D
var chest: Node3D
var head: Node3D
var pelvis: Node3D
var _relic: Node3D
var seg := {}                 # name -> Node3D limb segment
var weapon_r: Node3D
var weapon_l: Node3D
var shield: Node3D
var trail: MeshInstance3D
var trail_mesh: ImmediateMesh
var cape: MeshInstance3D
var cape_mesh: ImmediateMesh
var _cape_pts: Array = []
var _trail_pts: Array = []
var mat_metal: StandardMaterial3D
var mat_cloth: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_glow: StandardMaterial3D
var mat_blade: StandardMaterial3D
var eye_light: OmniLight3D
var bulk := 1.0
var _warn_overlay: StandardMaterial3D
var _base_glow = null
var skin: SkinDriver          # optional rigged model replacing the primitive body
var parts: ArmorParts         # the armour worn over the skin, piece by piece (look "parts"); null: the skin's own mesh shows
## Dev: `--oldlook` restores the whole-suit swap and the first generation of weapon models, for comparison.
static var old_look: bool = OS.get_cmdline_user_args().has("--oldlook")
var _ankle := {}
var hunch := 0.0
var arm_scale := 1.0


const RELIC_YAW := -35.0                              # degrees: the old mask's front (+X) turned to face right and a little back
## Dev: `--oldrelic` hangs the first Witness (the mask at the hip) in place of the drone, for comparison.
static var old_relic: bool = OS.get_cmdline_user_args().has("--oldrelic")
var drone: WitnessDrone       # the Witness, when this look has one (look flag "witness")

# ================================================================ construction
var char_model: CharModel        # set when the skin is a Character Builder model (docs/CHARACTER_BUILDER.md)

func build(config: Dictionary, as_foe: bool) -> void:
	cfg = config
	mirror = -1.0 if as_foe else 1.0
	bulk = float(cfg.get("bulk", 1.0))
	hunch = float(cfg.get("hunch", 0.0))
	arm_scale = 1.25 if cfg.get("weapon", "sword") == "claws" else 1.0
	scale = Vector3.ONE * float(cfg.get("scale", 1.0))
	_materials()
	body = Node3D.new()
	add_child(body)
	pelvis = Node3D.new()
	body.add_child(pelvis)
	if cfg.get("witness", false):
		if old_relic:
			# dev comparison only: the first Witness, a mask hung at the right hip (the model's own front is +X)
			_relic = PropModel.scenery(body, "res://assets/models/witness_relic.glb", 0.4, Vector3(0.24, 0.66, 0.06), RELIC_YAW)
		else:
			# the Witness keeps station at the sword-side shoulder: its own node, which follows and looks after itself
			drone = WitnessDrone.new()
			add_child(drone)
			drone.build()
			drone.attach(self)
	_box(pelvis, Vector3(0.36 * bulk, 0.18, 0.24 * bulk), Vector3(0, 0.02, 0), mat_metal)
	_fauld()
	chest = Node3D.new()
	body.add_child(chest)
	_torso()
	head = Node3D.new()
	chest.add_child(head)
	head.position = Vector3(0, 0.47, -0.02 - hunch * 0.12)
	_helm(str(cfg.get("helm", "great")))
	for side in ["r", "l"]:
		seg["upper_" + side] = _limb(UPPER * arm_scale, 0.082 * bulk, 0.066 * bulk, mat_metal)
		seg["fore_" + side] = _limb(FORE * arm_scale, 0.07 * bulk, 0.056 * bulk, mat_metal)
		seg["thigh_" + side] = _limb(THIGH, 0.125 * bulk, 0.09 * bulk, mat_metal)
		seg["shin_" + side] = _limb(SHIN, 0.095 * bulk, 0.068 * bulk, mat_metal)
		var foot := Node3D.new()
		body.add_child(foot)
		_box(foot, Vector3(0.14 * bulk, 0.1, 0.3), Vector3(0, 0.05, -0.06), mat_metal)
		seg["foot_" + side] = foot
		# knee cop and elbow couter read as armour joints
		_sphere(seg["shin_" + side], 0.105 * bulk, Vector3(0, 0, -0.02), mat_metal)
		_sphere(seg["fore_" + side], 0.085 * bulk, Vector3.ZERO, mat_metal)
		# gauntlet cuff
		_cyl(seg["fore_" + side], 0.085 * bulk, 0.07 * bulk, 0.16, Vector3(0, FORE * arm_scale - 0.1, 0), mat_metal)
		_sphere(seg["fore_" + side], 0.07 * bulk, Vector3(0, FORE * arm_scale, 0), mat_dark)
	if cfg.get("wraith", false):
		# soul-eaters do not walk: a ragged shroud hangs where legs would be
		for side in ["r", "l"]:
			for part in ["thigh_", "shin_", "foot_"]:
				seg[part + side].visible = false
		var shroud := _cyl(pelvis, 0.2 * bulk, 0.42 * bulk, 1.0, Vector3(0, -0.45, 0.05), mat_cloth, 9)
		shroud.scale.z = 0.85
		for i in 7:
			var a := TAU * i / 7.0
			var rag := _cyl(pelvis, 0.07, 0.0, 0.5, Vector3(cos(a) * 0.33 * bulk, -1.1, sin(a) * 0.3 * bulk + 0.05), mat_cloth, 4)
			rag.rotation.z = cos(a) * 0.2
	weapon_r = Node3D.new()
	body.add_child(weapon_r)
	weapon_l = Node3D.new()
	body.add_child(weapon_l)
	set_weapon(str(cfg.get("weapon", "sword")), cfg)
	if cfg.has("shield"):
		set_shield(cfg.shield)
	_build_trail()
	if cfg.has("skin"):
		skin = SkinDriver.attach(body, str(cfg.skin))
		if skin and CharModel.id_of(str(cfg.skin)) != "":
			# a Character Builder model (assets/chars/): its own skin, eye and hair materials, and its face
			char_model = CharModel.dress(skin.root, CharModel.id_of(str(cfg.skin)))
		if skin:
			# the model replaces the primitive body; weapons, shield and trail stay
			pelvis.visible = false
			chest.visible = false
			for k in seg:
				seg[k].visible = false
			if cfg.get("parts") is Dictionary and not old_look:
				wear_parts(cfg.parts)
				if parts != null and cfg.has("parts_tint"):
					parts.set_param(&"tint", Color(str(cfg.parts_tint)))
			if cfg.has("skin_tint"):
				skin.tint(Color(str(cfg.skin_tint)))
	if cfg.get("cape", false) and skin == null:
		_build_cape()
	var eye := Color(str(cfg.get("eye", "#000000")))
	if as_foe and eye.v > 0.05:
		eye_light = OmniLight3D.new()
		eye_light.light_color = eye
		eye_light.light_energy = 0.6
		eye_light.omni_range = 1.6
		head.add_child(eye_light)
		eye_light.position = Vector3(0, 0, -0.25)
	_solve(0.0)

## Real armour: dresses the body from a loadout {body, helm, chest, shoulders, arms, legs, boots -> suit id}
## (Duel.player_look builds it from what is equipped). The first call hides the skin's own mesh; later calls swap only
## the pieces that changed (the Armory's previews). The floor contact, the blade's clearances and the volumes an
## opponent's blade meets are measured again from what is worn. False when this skin cannot wear parts.
func wear_parts(loadout: Dictionary) -> bool:
	if skin == null or old_look:
		return false
	var b := str(loadout.get("body", "m"))
	if str(cfg.get("skin", "")) != ArmorParts.host_path(b) or not ArmorParts.has_part(b, ArmorParts.host, "chest"):
		return false          # the parts are bound to the base body's skeleton and to no other
	var wear := ArmorParts.resolve(loadout)
	if parts == null:
		parts = ArmorParts.dress(skin.skel, b, wear)
		for mi: MeshInstance3D in parts.nodes.values():
			mi.lod_bias = 1.0
	else:
		parts.wear_all(wear)
	skin.measure_parts(parts)
	return true

func has_parts() -> bool:
	return parts != null

func _materials() -> void:
	var metal := Color(str(cfg.get("metal", "#6a6a6c")))
	mat_metal = StandardMaterial3D.new()
	mat_metal.albedo_color = metal
	mat_metal.metallic = 0.72
	mat_metal.roughness = 0.36
	mat_metal.roughness_texture = Look.grime()
	mat_metal.uv1_triplanar = true
	mat_metal.uv1_scale = Vector3.ONE * 2.2
	mat_dark = StandardMaterial3D.new()
	mat_dark.albedo_color = metal.darkened(0.45)
	mat_dark.metallic = 0.3
	mat_dark.roughness = 0.8
	mat_cloth = StandardMaterial3D.new()
	mat_cloth.albedo_color = Color(str(cfg.get("cloth", "#2a1a14")))
	mat_cloth.roughness = 0.95
	mat_cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_glow = StandardMaterial3D.new()
	var eye := Color(str(cfg.get("eye", "#ff8040")))
	mat_glow.albedo_color = eye
	mat_glow.emission_enabled = true
	mat_glow.emission = eye
	mat_glow.emission_energy_multiplier = 3.0
	mat_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _mi(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.material_override = mat
	parent.add_child(m)
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mi(parent, b, pos, mat)

func _sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, squash: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 14
	s.rings = 8
	var m := _mi(parent, s, pos, mat)
	m.scale = squash
	return m

func _cyl(parent: Node3D, top: float, bottom: float, h: float, pos: Vector3, mat: Material, sides: int = 12) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = sides
	c.rings = 1
	return _mi(parent, c, pos, mat)

## A limb segment whose local +Y runs from its joint to the next one.
func _limb(length: float, r0: float, r1: float, mat: Material) -> Node3D:
	var n := Node3D.new()
	body.add_child(n)
	_cyl(n, r1, r0, length, Vector3(0, length * 0.5, 0), mat, 10)
	return n

func _fauld() -> void:
	# skirt of plates / cloth below the waist
	var long: bool = cfg.get("skirt", false) or cfg.get("apron", false)
	var h := 0.62 if long else 0.26
	var m := _cyl(pelvis, 0.21 * bulk, (0.34 if long else 0.27) * bulk, h, Vector3(0, -h * 0.5 + 0.06, 0), mat_cloth if long else mat_dark, 10)
	m.scale.z = 0.8

func _torso() -> void:
	var w := 0.245 * bulk
	var cuirass := _cyl(chest, w * 1.12, w * 0.82, 0.46, Vector3(0, 0.1, 0), mat_metal, 12)
	cuirass.scale.z = 0.78
	var belly := _cyl(chest, w * 0.8, w * 0.86, 0.2, Vector3(0, -0.2, 0), mat_dark, 12)
	belly.scale.z = 0.75
	_cyl(chest, 0.085 * bulk, 0.11 * bulk, 0.1, Vector3(0, 0.36, 0), mat_metal, 10)   # gorget
	var ridge := _box(chest, Vector3(0.03, 0.4, 0.05), Vector3(0, 0.12, -w * 0.8), mat_metal)
	ridge.rotation.x = -0.1
	var belt := _cyl(chest, w * 0.88, w * 0.9, 0.06, Vector3(0, -0.29, 0), mat_cloth, 12)
	belt.scale.z = 0.78
	# tabard down the front
	var tab := _box(chest, Vector3(0.2 * bulk, 0.62, 0.012), Vector3(0, -0.12, -w * 0.72 - 0.012), mat_cloth)
	tab.rotation.x = 0.06
	for sx: float in [-1.0, 1.0]:
		var p := _sphere(chest, 0.15 * bulk, Vector3(sx * (w + 0.05), 0.27, 0), mat_metal, Vector3(1.2, 0.62, 1.15))
		p.rotation.z = -sx * 0.35
		var lame := _sphere(chest, 0.13 * bulk, Vector3(sx * (w + 0.1), 0.17, 0), mat_dark, Vector3(1.0, 0.6, 1.05))
		lame.rotation.z = -sx * 0.7
		if cfg.get("regal", false) or cfg.get("horns", false) or bulk > 1.2:
			var spike := _cyl(chest, 0.0, 0.04 * bulk, 0.2, Vector3(sx * (w + 0.14), 0.36, 0), mat_metal, 6)
			spike.rotation.z = -sx * 0.7
	if cfg.get("maw", false):
		# the hollow where it keeps what it has eaten
		_sphere(chest, w * 0.62, Vector3(0, 0.08, -w * 0.5), mat_glow, Vector3(1.0, 1.25, 0.5))
		for i in 8:
			var a := TAU * i / 8.0
			var fang := _cyl(chest, 0.0, 0.028, 0.16, Vector3(cos(a) * w * 0.55, 0.08 + sin(a) * w * 0.7, -w * 0.72), mat_cloth, 4)
			fang.rotation = Vector3(-PI / 2, 0, 0)
			fang.rotation.z = a + PI / 2
	if cfg.get("ember", false) or cfg.get("frost", false):
		# glowing seam in the breastplate
		var seam := _box(chest, Vector3(0.02, 0.3, 0.02), Vector3(0.03, 0.1, -w * 0.78), mat_glow)
		seam.rotation.z = 0.25

func _helm(kind: String) -> void:
	var r := 0.14
	match kind:
		"great":
			_cyl(head, r * 0.95, r * 1.05, 0.3, Vector3(0, 0.02, 0), mat_metal, 12)
			_sphere(head, r * 0.95, Vector3(0, 0.15, 0), mat_metal, Vector3(1, 0.55, 1))
			_box(head, Vector3(0.17, 0.016, 0.03), Vector3(0, 0.05, -r * 0.98), mat_glow)
			_box(head, Vector3(0.016, 0.2, 0.03), Vector3(0, -0.02, -r * 1.0), mat_dark)
		"kettle":
			_sphere(head, r, Vector3(0, 0.03, 0), mat_metal, Vector3(1, 1.05, 1))
			_cyl(head, r * 1.3, r * 1.4, 0.025, Vector3(0, 0.07, 0), mat_metal, 14)
			_box(head, Vector3(0.12, 0.018, 0.03), Vector3(0, 0.0, -r * 0.95), mat_glow)
		"hood":
			_sphere(head, r * 1.12, Vector3(0, 0.03, 0.01), mat_cloth, Vector3(1, 1.12, 1.1))
			var tip := _cyl(head, 0.0, r * 0.8, 0.26, Vector3(0, 0.18, 0.08), mat_cloth, 8)
			tip.rotation.x = -0.9
			_sphere(head, r * 0.8, Vector3(0, 0.0, -0.05), mat_dark)
			for sx: float in [-1.0, 1.0]:
				_sphere(head, 0.016, Vector3(sx * 0.04, 0.02, -r * 0.82), mat_glow)
			_cyl(head, r * 1.3, r * 1.6, 0.14, Vector3(0, -0.14, 0.0), mat_cloth, 10)
		"veil":
			_sphere(head, r, Vector3(0, 0.03, 0), mat_metal, Vector3(0.95, 1.1, 1))
			var veil := _cyl(head, r * 0.9, r * 1.5, 0.42, Vector3(0, -0.1, 0.03), mat_cloth, 10)
			veil.scale.z = 1.1
			for sx: float in [-1.0, 1.0]:
				_sphere(head, 0.014, Vector3(sx * 0.038, 0.04, -r * 0.96), mat_glow)
			var comb := _cyl(head, 0.0, 0.05, 0.22, Vector3(0, 0.22, 0.0), mat_metal, 4)
			comb.scale.x = 0.25
		"beast":
			_sphere(head, r * 1.25, Vector3(0, 0.02, 0), mat_dark, Vector3(1.05, 0.95, 1.2))
			_box(head, Vector3(0.16, 0.12, 0.24), Vector3(0, -0.04, -0.19), mat_dark)      # snout
			_box(head, Vector3(0.2, 0.05, 0.2), Vector3(0, 0.07, -0.1), mat_metal)        # brow plate
			for sx: float in [-1.0, 1.0]:
				_sphere(head, 0.022, Vector3(sx * 0.06, 0.03, -0.2), mat_glow)
				var tusk := _cyl(head, 0.0, 0.018, 0.1, Vector3(sx * 0.06, -0.09, -0.28), mat_cloth, 5)
				tusk.rotation.x = PI
		"crown", _:
			_sphere(head, r, Vector3(0, 0.03, 0), mat_metal, Vector3(0.95, 1.12, 1.0))
			_box(head, Vector3(0.15, 0.016, 0.03), Vector3(0, 0.03, -r * 0.93), mat_glow)
			_cyl(head, r * 1.08, r * 1.02, 0.05, Vector3(0, 0.12, 0), mat_metal, 12)
			for i in 8:
				var a := TAU * i / 8.0
				var sp := _cyl(head, 0.0, 0.02, 0.16 if i % 2 == 0 else 0.1, Vector3(sin(a) * r, 0.2, cos(a) * r), mat_glow if cfg.get("regal", false) else mat_metal, 4)
				sp.rotation = Vector3(cos(a) * 0.25, 0, -sin(a) * 0.25)
	if cfg.get("crest", "") == "plume":
		var plume := _box(head, Vector3(0.03, 0.2, 0.3), Vector3(0, 0.26, 0.04), mat_cloth)
		plume.rotation.x = 0.3
	if cfg.get("horns", false) or cfg.get("antlers", false):
		var horn_mat := mat_cloth if cfg.get("antlers", false) else mat_dark
		for sx: float in [-1.0, 1.0]:
			var base := Vector3(sx * 0.11, 0.1, 0.0)
			var h1 := _cyl(head, 0.022, 0.04, 0.26, base + Vector3(sx * 0.1, 0.08, 0), horn_mat, 6)
			h1.rotation.z = -sx * 1.0
			var h2 := _cyl(head, 0.0, 0.024, 0.3, base + Vector3(sx * 0.24, 0.26, -0.03), horn_mat, 6)
			h2.rotation = Vector3(-0.25, 0, -sx * 0.2)
			if cfg.get("antlers", false):
				var h3 := _cyl(head, 0.0, 0.016, 0.2, base + Vector3(sx * 0.15, 0.22, 0.02), horn_mat, 5)
				h3.rotation.z = sx * 0.5


# ---------------------------------------------------------------- weapons
func _clear(n: Node3D) -> void:
	for c in n.get_children():
		c.queue_free()

func set_weapon(kind: String, look: Dictionary = {}) -> void:
	_clear(weapon_r)
	_clear(weapon_l)
	_weapon_kind = kind
	if _scabbard:
		_scabbard.queue_free()       # (rebuilt to the new blade's length)
		_scabbard = null
	two_handed = kind == "greatsword" or kind == "glaive"
	dual = kind == "dual" or kind == "claws"
	mat_blade = StandardMaterial3D.new()
	var metal := Color(str(look.get("blade", look.get("metal", "#9a9aa0"))))
	if not look.has("blade"):
		metal = metal.lightened(0.25)
	mat_blade.albedo_color = metal
	mat_blade.metallic = 0.95
	mat_blade.roughness = 0.28
	var glow = look.get("weapon_glow", look.get("glow"))
	_base_glow = glow
	if glow != null:
		mat_blade.emission_enabled = true
		mat_blade.emission = Color(str(glow))
		mat_blade.emission_energy_multiplier = 0.9
	_warn_overlay = null
	var model: String = str(look.get("weapon_model", ""))
	_gear = str(look.get("gear", "")) if not old_look and kind != "claws" and GearModel.exists(str(look.get("gear", ""))) else ""
	if kind == "claws" and look.has("skin"):
		weapon_len = 0.45          # the model's own claws are the weapon
	elif _gear != "":
		# hand-modelled gear is already in the rig's conventions and in metres: placed by its manifest, never measured
		var h := GearModel.hold(_gear)
		var ws := float(look.get("weapon_scale", 1.0))      # (a foe's own scaling of what it carries)
		for k: String in ["scale", "len", "pommel", "off_hand", "half"]:
			h[k] = float(h[k]) * ws
		_gear_hold = h
		var low := int(Game.settings.get("quality", 1)) == 0
		for n: Node3D in ([weapon_r, weapon_l] if dual else [weapon_r]):
			var g := GearModel.spawn(_gear, 9.0, low, look.get("gear_mod", {}))
			var left := n == weapon_l
			# a pair is one model and its mirror image; the knuckle side of every hilt is +X here
			g.transform = Transform3D(Basis(Vector3.UP, float(h.turn)).scaled(Vector3(-float(h.scale) if left else float(h.scale), float(h.scale), float(h.scale))), Vector3.ZERO)
			n.add_child(g)
		weapon_len = float(h.len)
		_warn_overlay = StandardMaterial3D.new()
		_warn_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_warn_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_warn_overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_warn_overlay.albedo_color = Color(1.0, 0.1, 0.03, 0.0)
		for n2 in [weapon_r, weapon_l]:
			for mi in n2.find_children("*", "MeshInstance3D", true, false):
				mi.material_overlay = _warn_overlay
	elif PropModel.exists(model):
		var ls: float = float(look.get("weapon_scale", 1.0))
		weapon_len = PropModel.weapon(weapon_r, model, kind, look.get("weapon_tint"), ls)
		if dual:
			PropModel.weapon(weapon_l, model, kind, look.get("weapon_tint"), ls)
		# a red glow laid over the model marks an unblockable blow
		_warn_overlay = StandardMaterial3D.new()
		_warn_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_warn_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_warn_overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_warn_overlay.albedo_color = Color(1.0, 0.1, 0.03, 0.0)
		for n in [weapon_r, weapon_l]:
			for mi in n.find_children("*", "MeshInstance3D", true, false):
				mi.material_overlay = _warn_overlay
	else:
		_weapon_mesh(weapon_r, kind, look)
		if dual:
			_weapon_mesh(weapon_l, kind, look)
	# how far the handle runs below the grip point, and where on it the off hand of a two-handed grip closes
	var g := float(PropModel.GRIP.get(kind, 0.11))
	_pommel = weapon_len * g / (1.0 - g) if PropModel.exists(model) and kind != "claws" else 0.14
	_off_grip = clampf(_pommel * 0.62, 0.1, 0.22)
	_blade_half = 0.11 if kind in ["axe", "cleaver"] else (0.05 if kind in ["greatsword", "glaive"] else 0.025)
	if _gear != "":
		# the manifest's own measurements: where the pommel ends, where the second hand closes, how wide the blade is
		var h2 := _gear_hold
		_pommel = float(h2.pommel)
		_off_grip = float(h2.off_hand) if two_handed else clampf(_pommel * 0.62, 0.08, 0.22)
		_blade_half = float(h2.half)
	_present_stop()
	if dual or two_handed:
		set_shield(null)

var _gear_hold := {}
var _gear := ""                # the hand-modelled piece in the sword hand (GearModel id), "" for a fitted or built weapon
var _pommel := 0.14
var _blade_half := 0.025      # half the width of the blade or axe head: what must also clear the body
var _off_grip := 0.2

func _weapon_mesh(n: Node3D, kind: String, look: Dictionary) -> void:
	match kind:
		"greatsword":
			weapon_len = 1.55
			_box(n, Vector3(0.11, 1.2, 0.022), Vector3(0, 0.82, 0), mat_blade)
			var tip := _cyl(n, 0.0, 0.078, 0.2, Vector3(0, 1.52, 0), mat_blade, 4)
			tip.scale.z = 0.2
			tip.rotation.y = PI / 4
			_box(n, Vector3(0.4, 0.04, 0.05), Vector3(0, 0.2, 0), mat_metal)
			_cyl(n, 0.022, 0.022, 0.42, Vector3(0, -0.02, 0), mat_dark, 6)
			_sphere(n, 0.045, Vector3(0, -0.25, 0), mat_metal)
		"glaive":
			# a blade at each end of a long haft
			weapon_len = 1.15
			_cyl(n, 0.022, 0.022, 1.7, Vector3(0, 0.1, 0), mat_dark, 6)
			for e: float in [1.0, -1.0]:
				_box(n, Vector3(0.09, 0.5, 0.018), Vector3(0, 0.1 + e * 1.05, 0), mat_blade)
				var gt := _cyl(n, 0.0 if e > 0 else 0.062, 0.062 if e > 0 else 0.0, 0.16, Vector3(0, 0.1 + e * 1.38, 0), mat_blade, 4)
				gt.scale.z = 0.22
				gt.rotation.y = PI / 4
				_box(n, Vector3(0.16, 0.03, 0.04), Vector3(0, 0.1 + e * 0.8, 0), mat_metal)
		"cleaver":
			weapon_len = 1.25
			_box(n, Vector3(0.28, 0.72, 0.03), Vector3(0.08, 0.78, 0), mat_blade)
			_box(n, Vector3(0.1, 0.12, 0.03), Vector3(0.17, 1.2, 0), mat_blade)
			_cyl(n, 0.026, 0.03, 0.6, Vector3(0, 0.12, 0), mat_dark, 6)
		"axe":
			weapon_len = 1.05
			_cyl(n, 0.02, 0.024, 1.0, Vector3(0, 0.35, 0), mat_dark, 6)
			_box(n, Vector3(0.26, 0.24, 0.025), Vector3(0.13, 0.74, 0), mat_blade)
			var edge := _cyl(n, 0.17, 0.17, 0.02, Vector3(0.24, 0.74, 0), mat_blade, 12)
			edge.rotation.x = PI / 2
			edge.scale.x = 0.5
		"dual":
			weapon_len = 0.85
			# curved blade: three angled sections
			var p := Vector3(0, 0.1, 0)
			for i in 3:
				var sec := _box(n, Vector3(0.055 - i * 0.01, 0.27, 0.014), p + Vector3(0.02 * i * i, 0.13, 0), mat_blade)
				sec.rotation.z = -0.16 * i
				p += Vector3(0.045 * i, 0.25, 0)
			_box(n, Vector3(0.14, 0.03, 0.04), Vector3(0, 0.09, 0), mat_metal)
			_cyl(n, 0.018, 0.018, 0.2, Vector3(0, -0.02, 0), mat_dark, 6)
		"claws":
			weapon_len = 0.55
			for i in 3:
				var c := _cyl(n, 0.0, 0.03, 0.5, Vector3((i - 1) * 0.07, 0.3, 0), mat_blade, 5)
				c.rotation.z = -(i - 1) * 0.14
				c.rotation.x = -0.25
			_sphere(n, 0.11, Vector3.ZERO, mat_dark)
		_:
			weapon_len = 1.05
			_box(n, Vector3(0.062, 0.8, 0.016), Vector3(0, 0.55, 0), mat_blade)
			var tip2 := _cyl(n, 0.0, 0.044, 0.14, Vector3(0, 1.02, 0), mat_blade, 4)
			tip2.scale.z = 0.25
			tip2.rotation.y = PI / 4
			_box(n, Vector3(0.24, 0.03, 0.04), Vector3(0, 0.13, 0), mat_metal)
			_cyl(n, 0.018, 0.018, 0.2, Vector3(0, 0.02, 0), mat_dark, 6)
			_sphere(n, 0.03, Vector3(0, -0.09, 0), mat_metal)

## Marks the weapon as carrying an unblockable blow (red glow), or clears it.
func set_blade_warning(on: bool) -> void:
	if _warn_overlay:
		_warn_overlay.albedo_color.a = 0.6 if on else 0.0
		return
	mat_blade.emission_enabled = on or _base_glow != null
	mat_blade.emission = Color(1.0, 0.12, 0.05) if on else (Color(str(_base_glow)) if _base_glow != null else Color.BLACK)
	mat_blade.emission_energy_multiplier = 3.0 if on else 0.9

func set_shield(look) -> void:
	if shield:
		shield.queue_free()
		shield = null
	has_shield = look != null and not two_handed and not dual
	if not has_shield:
		return
	shield = Node3D.new()
	body.add_child(shield)
	_sh_gear = ""
	_sh_c = Vector3.ZERO
	_sh_hw = 0.27
	_sh_hh = 0.41
	var sg := str(look.get("gear", ""))
	if not old_look and GearModel.exists(sg):
		# a hand-modelled shield: its origin is the grip bar, its face is -Z, the arm strap is toward -X
		var h := GearModel.hold(sg)
		var g := GearModel.spawn(sg, 9.0, int(Game.settings.get("quality", 1)) == 0)
		g.scale = Vector3.ONE * float(h.scale)
		shield.add_child(g)
		_sh_gear = sg
		_sh_c = h.centre
		_sh_hw = float(h.hw)
		_sh_hh = float(h.hh)
		return
	if PropModel.exists(str(look.get("model", ""))) and PropModel.shield(shield, str(look.model), 0.82, not old_look):
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(str(look.get("color", "#4a3a2a")))
	m.metallic = 0.4
	m.roughness = 0.6
	var face := _cyl(shield, 0.3, 0.3, 0.04, Vector3.ZERO, m, 6)
	face.rotation.x = PI / 2
	face.scale = Vector3(0.85, 1.25, 1.0)
	var rim := _cyl(shield, 0.07, 0.07, 0.07, Vector3(0, 0, -0.03), mat_metal, 10)      # the boss, on the face (-Z)
	rim.rotation.x = PI / 2

func set_armor_color(metal: Color, cloth: Color) -> void:
	mat_metal.albedo_color = metal
	mat_dark.albedo_color = metal.darkened(0.55)
	mat_cloth.albedo_color = cloth


# ---------------------------------------------------------------- trail / cape
func _build_trail() -> void:
	trail_mesh = ImmediateMesh.new()
	trail = MeshInstance3D.new()
	trail.mesh = trail_mesh
	trail.top_level = true
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.extra_cull_margin = 4.0
	trail.material_override = Fx.ribbon_material()
	add_child(trail)

func _build_cape() -> void:
	cape_mesh = ImmediateMesh.new()
	cape = MeshInstance3D.new()
	cape.mesh = cape_mesh
	cape.top_level = true
	cape.material_override = mat_cloth
	add_child(cape)


# ================================================================ actions
func _go(m: int, dur: float = 1.0) -> void:
	mode = m
	_t = 0.0
	_dur = maxf(dur, 0.01)

func guard() -> void:
	if mode != Mode.DEAD:
		if mirror < 0.0 and polish and skin != null and mode in [Mode.RECOVER, Mode.STAGGER] and _au.is_empty():
			_xfade(AU_OUT_FOE * (1.0 + 0.6 * _mass()))      # a spent or reeling foe gathers itself back into guard
		_go(Mode.GUARD)
		_root_target = Vector3.ZERO

## Wind up an attack that will land `windup` seconds from now, travelling in
## screen direction `dir` (x right, y up). `swing` is how long the blow itself takes.
func telegraph(dir: Vector2, windup: float, swing: float, kind: String = "slash") -> void:
	_pin_t = 0.0
	_finish = ""
	_arc_dir = Vector3(dir.x * mirror, dir.y, 0).normalized()
	_swing = swing
	if kind == "thrust" or kind == "lunge":
		_go(Mode.THRUST_WINDUP, windup)
	else:
		_go(Mode.WINDUP, windup)
	_root_target = Vector3(0, 0, 0.18)
	# (a big foe's blow is seen to start earlier and travel longer, with the same instant of landing: the rules' hit time
	# is not moved, only how much of the warning the visible strike takes; `_mass` 0 keeps half the swing as before)
	var drive := swing * 0.5 * (1.0 + 0.9 * _mass())
	_au_begin("thrust" if (kind == "thrust" or kind == "lunge") else _au_label(), maxf(windup - minf(drive, windup * 0.4), 0.0), windup, "")

## How much weight a foe's blows are shown with: 0 for a man-sized foe, 1 for a giant (scale 1.75 and up). The player: 0.
func _mass() -> float:
	return clampf((scale.x - 1.0) / 0.75, 0.0, 1.0) if mirror < 0.0 else 0.0

## Player attack: a short rise then the cut. Contact is at 60% of `time`.
## `finish` names the kind of combo this cut completes ("" for an ordinary cut): each kind has its own body.
var _finish := ""
const FINISH_CLIP := {"Heavy": "sword_attack", "Guard-breaking": "shield_dash", "Counter": "lunge", "Armour-piercing": "lunge",
	"Critical": "cut_c", "Finisher": "cut_c", "Fast": ""}
## The cut just begun has had none of this frame's time yet (see `Duel`, "player_swing").
func cut_late() -> void:
	var d := get_process_delta_time() * time_scale
	_t -= d
	_au_t -= d

func swing(dir: Vector2, time: float, finish: String = "") -> void:
	if _present == "recall":
		_present_stop()        # a cut thrown while the weapon is still forming: it is whole at once
	exert(0.07 if finish == "" else 0.12)
	_finish = finish
	_pin_t = 0.0
	_brace_t = 0.0
	_arc_dir = Vector3(dir.x * mirror, dir.y, 0).normalized()
	_swing = time * 0.5
	_go(Mode.WINDUP, time * 0.6)
	_root_target = Vector3(0, 0, -0.25)
	if mirror > 0.0:
		if _clock - _au_hist_t > 1.6:
			_au_hist.clear()
		_au_hist_t = _clock
		_au_hist.append(_au_label())
		if _au_hist.size() > 6:
			_au_hist.pop_front()
	_au_begin(_au_label(), 0.0, time * 0.6, finish)
	if finish != "":
		_au_hist.clear()

var _parry_t := 0.0
func parry(dir: Vector2) -> void:
	exert(0.04)
	_parry_t = 0.5
	_arc_dir = Vector3(dir.x * mirror, dir.y, 0).normalized()
	_swing = 0.16
	_finish = ""
	_au_stop()
	_go(Mode.STRIKE, 0.16)
	_theta = -0.9

## A foe's guard meeting the knight's cut: the blade is brought across by `clash` alone and goes back to the guard
## from there. (`parry` also throws the short arc of a parry cut, which a foe's long blade carried on through the
## knight who had stepped in to cut once the clash's hold ran out: PT03 Sentinel.)
func ward() -> void:
	exert(0.04)
	_parry_t = 0.5
	_finish = ""
	_au_stop()
	guard()

func recover() -> void:
	if mode != Mode.DEAD:
		_go(Mode.RECOVER)
		_root_target = Vector3(0, 0, -0.1)

func stagger(blow: Vector2 = Vector2.ZERO, by: Dictionary = {}) -> void:
	exert(0.15)
	_pin_t = 0.0
	if mode != Mode.DEAD:
		_go(Mode.STAGGER)
		_root_target = Vector3(0, 0, 0.45)
		_hit_begin(blow if led else Vector2.ZERO, 1.0, by, true)

## `blow`: the way the blow that landed was travelling, as the duel names directions (x to the screen's right, y up);
## zero when it is not known (the reaction to a blow from the front is played).
## `by`: the attacker's `cut_now()` (the clip it struck with and where in it), for the reaction paired to that attack.
## `heavy`: a big blow, taken slower and longer.
func hurt(blow: Vector2 = Vector2.ZERO, by: Dictionary = {}, heavy: bool = false) -> void:
	exert(0.15)
	_pin_t = 0.0
	_brace_t = 0.0
	if mode != Mode.DEAD:
		_go(Mode.HURT, 0.4)
		_root_target = Vector3(0, 0, 0.3)
		_flash = 1.0
		_hit_begin(blow, 1.0, by, heavy)

## Struck, but not put off what it is doing (a foe taking the knight's cuts while spent or on guard): the body gives to
## the blow and comes back, the state does not change. A blow that is being wound up or thrown is not disturbed.
func flinch(blow: Vector2 = Vector2.ZERO, amount: float = 0.6, by: Dictionary = {}) -> void:
	if mode in [Mode.GUARD, Mode.RECOVER, Mode.STAGGER] and _au.is_empty():
		if mode == Mode.STAGGER and led and _hit_n != "" and _hit_heavy:
			return      # (reeling from the blow that broke it: a further cut does not restart the reel)
		_hit_begin(blow, amount, by)

## The authored cut this fighter is throwing: its clip and the clip time now ({} when none), for the struck party's
## paired reaction (`hurt`, `flinch`, `stagger`).
func cut_now() -> Dictionary:
	if _au.is_empty():
		return {}
	var out := {"clip": str(_au.clip), "t": float(_au.freeze) if float(_au.freeze) >= 0.0 else _au_time(_au_t), "tc": float(_au.tc), "next": float(_au.next)}
	if AU_RE.has(out.clip):
		# (a clip made of a longer chain: the reaction is the one paired to the stage its cut belongs to)
		var re: Array = AU_RE[out.clip]
		out = {"clip": str(re[0]), "t": float(re[1]), "tc": float(re[1]), "next": 99.0}
	return out

## How far through its own steps back the reaction being played is (0 struck .. 1 come to rest), or -1 when none is
## playing: the duel moves the struck body back by this instead of by an even push.
func react_frac() -> float:
	if _hit_n == "" or not _hit_pair:
		return -1.0
	var f0 := SkinDriver.clip_travel_frac(_hit_n, _hit_from)
	var f1 := SkinDriver.clip_travel_frac(_hit_n, _hit_end)
	if f1 - f0 < 0.05:
		return -1.0
	return clampf((SkinDriver.clip_travel_frac(_hit_n, _hit_t) - f0) / (f1 - f0), 0.0, 1.0)

func flash(v: float = 1.0) -> void:
	_flash = v

## How far in front of its own centre this fighter's blade reaches at the middle of a cut, in world units.
## (Measured on the rig: the hand is carried forward by the arc, by the step into the cut and by the lean of the body;
## the last fifth of the blade is what should meet the opponent, not its middle.)
func reach() -> float:
	if not _au.is_empty():
		return (float(_au.reach) + (AU_STEP if mirror > 0.0 else AU_STEP_FOE)) * scale.x
	# (a foe winds up leaning back and has stepped in less by the middle of its cut than the player has)
	return (0.05 + 0.5 * arm_scale + REACH_STEP - (0.15 if mirror < 0.0 else 0.0) + weapon_len * 0.8) * scale.x

const REACH_STEP := 0.4       # metres the step and lean of a cut carry the sword hand forward

var _pin_t := 0.0
var _pin_hand := Vector3.ZERO
var _pin_blade := Vector3.UP
var _pin_in := 1.0            # how far a foe's guard has come across to its meeting point (1: there)
var _pin_from_hand := Vector3.ZERO
var _pin_from_blade := Vector3.UP
const CLASH_IN := 0.07        # seconds (unscaled: it shows through the hit-stop) a foe's guard takes to meet a cut
var _brace_t := 0.0
var _brace_at := Vector3.ZERO

## Hold the blade for `hold` seconds so that it crosses `world_point` — where another weapon is.
func clash(world_point: Vector3, hold: float = 0.2) -> void:
	var from_hand: Vector3 = weapon_r.position if weapon_r else _hand
	var from_blade := _last_dir_r
	_pin_in = 1.0
	var local: Vector3 = body.to_local(world_point)
	var shoulder := Vector3(0.25, 1.35, 0.0)
	var dir := Vector3(-0.3 * signf(local.x + 0.001), 0.85, -0.4).normalized()
	if local.y < 1.2:
		# a low blow (at the hip or the thigh) is taken on a hanging blade: the hand stays up at the chest and the point
		# goes down and forward across the blow. (Point up, the hand was sent down to the knee, out of the arm's reach,
		# and the blade stood behind the knight's own body where the camera never saw it meet anything.)
		dir = Vector3(-0.42 * signf(local.x + 0.001), -0.74, -0.52).normalized()
	var hand := local - dir * weapon_len * 0.55
	var max_reach := (UPPER + FORE) * arm_scale - 0.03
	if (hand - shoulder).length() > max_reach:
		hand = shoulder + (hand - shoulder).normalized() * max_reach
		dir = (local - hand).normalized()
	_pin_hand = hand
	_pin_blade = dir
	_pin_t = hold
	_solve(0.0)      # take the pose now, so the contact shows during the hit-stop
	_pin_true(world_point)
	if owned and mirror < 0.0:
		# A foe's long blade, aimed from the end of its arm at a meeting point out in front, ran on through whoever stood
		# beyond it (the Sentinel's greatsword, 2.3 m, through the knight who had stepped in to cut: PT03). Where the
		# blade as pinned is in the opponent, it is stood up out of the line between them until it is clear: the guard
		# is held across the foe's own front, a little short of the exact crossing, and not in the knight.
		var caps := _targets()
		var fwd := _pin_blade.z
		for i in range(1, 6):
			if caps.is_empty() or not _blade_in(_pin_hand, _pin_blade, caps, 0.3, -0.6):
				break
			_pin_blade = Vector3(_pin_blade.x, _pin_blade.y, fwd * (1.0 - i / 5.0)).normalized()
			_solve(0.0)
		_pin_t = hold      # (each pose taken above spent a frame of it: a 0.2 s hold was over in 0.07)
	if owned and mirror < 0.0 and polish and feel:
		# a foe's guard comes across to the meeting point over a few frames (feel pass 3: it was taken in one, a 0.65 m
		# jump of the point, CF14); the hit-stop is spent showing it arrive rather than starting on it
		_pin_from_hand = from_hand
		_pin_from_blade = from_blade
		_pin_in = 0.0

## The pinned blade is laid exactly on `world_point`: the weapon sits in the closed hand, a palm's width from the wrist
## the pin moves, and is kept off the floor and the bearer's own body after that, so the fitted blade passed 5 to 19 cm
## from the steel it was meant to be on. The pin is moved by what is left, and the pose taken again.
func _pin_true(world_point: Vector3) -> void:
	if skin == null or weapon_r == null:
		return
	for i in 3:
		var near: Vector3 = Geometry3D.get_closest_point_to_segment(world_point, weapon_r.global_position, blade_tip())
		var miss: Vector3 = body.global_transform.basis.inverse() * (world_point - near)
		if miss.length() < 0.008:
			return
		if i == 1:
			# (the hand is at the end of the arm's reach, or held off the floor: the blade is turned onto the point instead)
			var to: Vector3 = body.to_local(world_point) - body.to_local(weapon_r.global_position)
			if to.length() > 0.15:
				_pin_blade = to.normalized()
		else:
			_pin_hand += miss.limit_length(0.3)
		_solve(0.0)

# ---------------------------------------------------------------- the bind (blades locked)
var stoop := 0.0              # 0..1: bent to something low (a chest's lid, a crank at the hip): the knees give and the back goes over it
var _bind_t := 0.0            # seconds the bind is still held (the duel renews it every frame of a blade struggle)
var _bind_push := 0.0         # -1 driven back .. +1 driving the other back
var _bind_fix := Vector3.ZERO # what the fitted blade was off the crossing by last frame (body space), taken out of the next

## Blades locked at `world_point`: this fighter's blade is laid across it, point up and over toward the opponent and
## leaning across the body (two fighters face to face lean opposite ways in the world: the blades make a cross),
## with the body's weight behind it. `push` -1..1 is who is winning: the body goes in over the hilt or is bent back
## under it. Called every frame the lock lasts; `release_bind` (or letting `hold` run out) ends it.
func bind(world_point: Vector3, push: float, hold: float = 0.2, snap: bool = false) -> void:
	if mode == Mode.DEAD:
		return
	var first := _bind_t <= 0.0
	if _bind_t <= 0.0:
		_au_stop()
		if skin != null:
			_xfade(0.14)
		_bind_fix = Vector3.ZERO
		_go(Mode.GUARD)
	elif skin != null and weapon_r != null:
		# (the weapon sits in the palm, off the wrist the pin moves: last frame's miss is taken out of this one)
		var near: Vector3 = Geometry3D.get_closest_point_to_segment(_bind_at, weapon_r.global_position, blade_tip())
		# (a leaky sum: what cannot be closed, a crossing out of the blade's reach, does not wind it up)
		_bind_fix = (_bind_fix * 0.9 + body.global_transform.basis.inverse() * (_bind_at - near) * 0.3).limit_length(0.15)
	_bind_at = world_point
	_bind_t = hold
	_bind_push = clampf(push, -1.0, 1.0)
	var local: Vector3 = body.to_local(world_point)
	var shoulder := Vector3(0.25, 1.35, 0.0)
	# winning, the hilt is driven forward and the point over them; losing, the blade is forced upright, close to the face
	var dir := Vector3(-0.46, 0.8, -0.32 - 0.16 * _bind_push).normalized()
	var hand := local - dir * weapon_len * 0.46
	var max_reach := (UPPER + FORE) * arm_scale - 0.04
	# out of the arm's and the blade's reach from where this fighter stands (a giant across its stand-off): the body is
	# carried in until the outer third of the blade is on the crossing. (From the rig's own origin, not from the body
	# as it has moved so far: the step is the same every frame and does not hunt.)
	var from_stand: float = (to_local(world_point) - shoulder).length()
	_root_target = Vector3(0, 0, -clampf(from_stand - (max_reach + weapon_len * 0.7), 0.0, 1.4))
	if (hand - shoulder).length() > max_reach:
		hand = shoulder + (hand - shoulder).normalized() * max_reach
		dir = (local - hand).normalized()
	if owned and polish and feel and mirror < 0.0 and not old_wind:
		# (a foe's long blade laid on the crossing does not go on through it into the knight: a giant's hand is above
		# the crossing and its blade came down through it into his chest and shoulders, 0.1-0.2 m deep for the whole
		# lock, CF42. It is stood up until it is clear of his figure; the knight lays his blade on it where it is)
		var fig := _opp_figure(FIG_ROOM)
		var need := 0.0
		for i: int in 6:
			need = i / 5.0
			if not _blade_in(hand + _bind_fix, dir.slerp(Vector3.UP, need), fig, 0.05, 0.0):
				break
		_bind_stand = need if (first or snap) else move_toward(_bind_stand, need, _pdt * (6.0 if need > _bind_stand else 2.0))
		dir = dir.slerp(Vector3.UP, _bind_stand)
	_pin_hand = hand + _bind_fix
	_pin_blade = dir
	_pin_t = hold
	if snap:
		# the frame the blades lock (it is held under the hit-stop): the pose is taken now and the blade laid true
		_solve(0.0)
		var before := _pin_hand
		_pin_true(world_point)
		_bind_fix += _pin_hand - before
var _bind_at := Vector3.ZERO
var _bind_stand := 0.0        # how far a foe's bound blade is stood up out of the knight's figure

func release_bind() -> void:
	if _bind_t > 0.0:
		_bind_t = 0.0
		_pin_t = 0.0
		_root_target = Vector3.ZERO

## The blow has been stopped: hold the blade at the point of the cut where it reaches furthest forward,
## instead of letting it sweep on through whatever stopped it.
func halt(hold: float = 0.2) -> void:
	if not _au.is_empty():
		# an authored cut is stopped where the rules settled it: at its contact pose, not on its way through
		if float(_au.freeze) < 0.0:
			_au.freeze = minf(_au_time(_au_t), float(_au.tc))
		_solve(0.0)
		return
	var ap := _arc_point(-0.12, 0.0)
	_pin_hand = ap[0]
	_pin_blade = ap[1]
	_pin_t = hold
	_solve(0.0)

## The blow has landed on a body at `world_point` (the duel may call this on a hit; the rig also finds the moment
## itself, see `auto_bite`). The blade is held where it meets the near side of that body, then drawn back.
func bite(world_point: Vector3, hold: float = BITE_HOLD) -> void:
	if _pin_t > 0.0 or mode == Mode.DEAD:
		return
	if not _au.is_empty():
		if float(_au.freeze) < 0.0:
			_au.freeze = _au_time(_au_t)
			_go(Mode.FOLLOW, hold + 0.22)
		return
	var local: Vector3 = body.to_local(world_point)
	# the near side: a little toward this fighter and toward the side the cut comes from
	var target := local + Vector3(0, 0, 0.1) - _arc_dir * 0.12
	var hand := _hand
	var dir := target - hand
	if dir.length() < 0.2:
		return
	_pin_hand = hand
	_pin_blade = dir.normalized()
	_pin_t = hold
	_go(Mode.FOLLOW, hold + 0.22)
	_solve(0.0)

const BITE_HOLD := 0.13
const HAND_ROOM := 0.12      # and its sword hand
const HAND_IN_MAX := 0.4     # metres (per scale) a spent foe's hand is drawn in for it
var _hand_in := 0.0
const FIG_ROOM := 0.06       # metres a foe's blade, out of its blow, is kept from the knight's arms and legs as drawn
static var old_wind: bool = OS.get_cmdline_user_args().has("--oldwind")      # (dev: feel pass 9's stand, out of the wind-up and the bind, to compare)

## A blade stood up out of the opponent's figure by `w`: to upright at 1, and past it, back over the wielder's own
## shoulder, up to 1.6 (the knight right at the hand, an upright blade still in his cutting arm).
func _stood(dir: Vector3, w: float) -> Vector3:
	var up := dir.slerp(Vector3.UP, minf(w, 1.0))
	if w <= 1.0:
		return up
	return up.slerp(Vector3(0.0, 0.8, 0.6), (w - 1.0) / 0.6).normalized()

## The other fighter's figure as drawn (trunk, head, arms, legs), each part `room` wider.
func _opp_figure(room: float) -> Array:
	var out: Array = []
	if not is_inside_tree():
		return out
	for c: Node in get_parent().get_children():
		if c != self and c is FighterRig and (c as FighterRig).skin and (c as FighterRig).skin.ok and (c as FighterRig).visible and (c as FighterRig).mode != Mode.DEAD:
			for part: Array in (c as FighterRig).silhouette():
				out.append([part[0], part[1], float(part[2]) + room])
	return out
const STAND_RISE := 24.0     # 1/s a foe's blade is stood up at
const THRUST_SHORT := 0.05   # metres short of his arm or leg as drawn a foe's thrust stops
var turned := 0.0            # seconds since the knight turned, took or slipped this foe's blow, counted down (set by the duel)
var landed := 0.0            # seconds left of the hold after this foe's blow landed on the knight (set by the duel)
const STAND_OVER := 0.2      # and how far past what is needed it is taken
static var old_rise: bool = OS.get_cmdline_user_args().has("--oldrise")      # (dev: feel pass 10's rise, a steady 12/s from the recovery on, to compare)
const STAND_CLEAR := 0.01    # about radians of picture kept between that blade and the knight's figure
static var stand_wide: bool = not OS.get_cmdline_user_args().has("--oldstand")      # (dev: the trunk-only clearance, to compare)
const STAND_ROOM := 0.35     # metres a foe's blade, out of its blow, is kept from the knight's trunk and head
const BITE_FROM := 0.0
var auto_bite := true         # cuts and thrusts stop in the first body they reach
var _target_cache: Array = []
var _target_frame := -1

## Other fighters standing with this one (the duel's two rigs are siblings), as world-space capsules [a, b, r].
func _targets() -> Array:
	var f := Engine.get_process_frames()
	if f == _target_frame:
		return _target_cache
	_target_frame = f
	_target_cache = []
	var par := get_parent()
	if par == null:
		return _target_cache
	for c in par.get_children():
		if c != self and c is Node3D and c.has_method("hit_caps") and (c as Node3D).visible \
				and (c as Node3D).global_position.distance_to(global_position) < 9.0:
			_target_cache.append_array(c.call("hit_caps"))
	return _target_cache

## This fighter's body for an opponent's blade: trunk and head, in world space.
func hit_caps() -> Array:
	if mode == Mode.DEAD:
		return []
	var g := body.global_transform
	var k := scale.x
	if skin and skin.ok:
		var hb: Array = skin.ball("Head")
		var guard_caps: Array = []
		if shield and (blocking or _brace_t > 0.0):
			var sc := shield.global_transform * _sh_c
			guard_caps.append([sc, sc, maxf(0.3, minf(_sh_hw, _sh_hh) * 1.1) * k])      # a raised shield is met first
		if _parry_t > 0.0:
			# a blade thrown up in a parry is met before the body behind it
			var wt := weapon_r.global_transform
			guard_caps.append([wt * Vector3(0, weapon_len * 0.15, 0), wt * Vector3(0, weapon_len, 0), 0.09 * k])
		return guard_caps + [[g * skin.point("Hips"), g * skin.point("Neck"), minf(float(skin.ball("Hips")[1]), 0.24) * 0.8 * k], [g * (hb[0] as Vector3), g * (hb[0] as Vector3), float(hb[1]) * 0.8 * k]]
	return [[pelvis.global_position, chest.global_transform * Vector3(0, 0.3, 0), 0.19 * bulk * k], [head.global_position, head.global_position, 0.13 * k]]

## The body's horizontal half-width as it stands (shoulder joint to shoulder joint, plus the armour over them), in world
## metres: another body comes no nearer its trunk than this plus its own (feel pass 3: the knight pressed into the
## Sentinel's body during a combo, CF17).
func body_radius() -> float:
	if skin and skin.ok:
		return ((skin.point("LeftArm") - skin.point("RightArm")).length() * 0.5 + BODY_ARMOUR) * scale.x
	return 0.3 * bulk * scale.x

const BODY_ARMOUR := 0.1      # metres of pauldron, plate and cloth outside the shoulder joints

## The figure as the camera sees it, without the forearms and the weapon (a cut crossing the other body is the hit):
## capsules [world a, world b, radius] along the trunk, neck, head, upper arms and legs, each as wide as the outermost
## points of the armour that bone carries (`SkinDriver.outline`), so a bulky foe's thighs and pauldrons count at their
## drawn size. (Balls at the joints with set radii missed the thighs between hip and knee and the Sentinel's armour:
## the knight's body stood against his legs on screen while they measured 0.06-0.16 rad apart, feel pass 5.)
const SIL_PARTS := [["Hips", "Spine2", ["Hips"]], ["Spine2", "Neck", ["Spine2"]], ["Head", "", ["Head"]],
	["LeftArm", "LeftForeArm", ["LeftShoulder", "LeftArm"]], ["RightArm", "RightForeArm", ["RightShoulder", "RightArm"]],
	["LeftUpLeg", "LeftLeg", ["LeftUpLeg"]], ["RightUpLeg", "RightLeg", ["RightUpLeg"]],
	["LeftLeg", "LeftFoot", ["LeftLeg"]], ["RightLeg", "RightFoot", ["RightLeg"]], ["LeftFoot", "", ["LeftFoot"]], ["RightFoot", "", ["RightFoot"]]]
const SIL_JOINTS := {"Hips": 0.15, "Spine2": 0.15, "Neck": 0.12, "Head": 0.13, "LeftArm": BODY_ARMOUR, "RightArm": BODY_ARMOUR,
	"LeftUpLeg": 0.1, "RightUpLeg": 0.1, "LeftLeg": 0.09, "RightLeg": 0.09, "LeftFoot": 0.08, "RightFoot": 0.08}
var _sil: Array = []
var _sil_frame := -1
func silhouette(fresh := false) -> Array:
	var fr := Engine.get_process_frames()
	if fr == _sil_frame and not fresh:
		return _sil
	_sil_frame = fr
	var out: Array = []
	if skin and skin.ok:
		var g := body.global_transform
		for part: Array in SIL_PARTS:
			var pts := PackedVector3Array()
			for n: String in part[2]:
				pts.append_array(skin.outline(n))
			var a := skin.point(part[0])
			var b := skin.point(part[1]) if part[1] != "" else a
			if pts.is_empty():
				out.append([g * a, g * b, float(SIL_JOINTS.get(part[0], 0.1)) * scale.x])
				continue
			if part[1] == "":
				# a part without a bone beyond it (head, foot): a ball round the middle of its armour
				a = Vector3.ZERO
				for p: Vector3 in pts:
					a += p / pts.size()
				b = a
			var r := 0.0
			for p: Vector3 in pts:
				r = maxf(r, p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b)))
			out.append([g * a, g * b, r * scale.x])
	else:
		var l := trunk_line()
		out.append([l[0], l[1], body_radius()])
	_sil = out
	return out

## The clear angle (about radians) between two silhouettes as seen from `eye`: the nearest any part of one comes to any
## part of the other on the picture, each capsule projected onto the plane one metre out along the view between the two
## figures; negative: they overlap on screen.
static func screen_gap(eye: Vector3, a: Array, b: Array) -> float:
	var mid := Vector3.ZERO
	for c: Array in a + b:
		mid += ((c[0] as Vector3) + (c[1] as Vector3)) * 0.5 / float(a.size() + b.size())
	var fwd := (mid - eye).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var up := right.cross(fwd)
	var fa := _on_picture(eye, fwd, right, up, a)
	var fb := _on_picture(eye, fwd, right, up, b)
	var best := INF
	for x: Array in fa:
		for y: Array in fb:
			var c := Geometry2D.get_closest_points_between_segments(x[0], x[1], y[0], y[1])
			best = minf(best, c[0].distance_to(c[1]) - float(x[2]) - float(y[2]))
	return best

static func _on_picture(eye: Vector3, fwd: Vector3, right: Vector3, up: Vector3, caps: Array) -> Array:
	var out: Array = []
	for c: Array in caps:
		var va: Vector3 = (c[0] as Vector3) - eye
		var vb: Vector3 = (c[1] as Vector3) - eye
		var da := maxf(va.dot(fwd), 0.3)
		var db := maxf(vb.dot(fwd), 0.3)
		out.append([Vector2(va.dot(right), va.dot(up)) / da, Vector2(vb.dot(right), vb.dot(up)) / db, float(c[2]) / minf(da, db)])
	return out

## The trunk as drawn, hips to neck, in world space.
func trunk_line() -> Array:
	if skin and skin.ok:
		var g := body.global_transform
		return [g * skin.point("Hips"), g * skin.point("Neck")]
	return [pelvis.global_position, chest.global_transform * Vector3(0, 0.3, 0)]

## How far two fighters' trunks stand apart over the ground, surface to surface (`body_radius` each); negative: one is
## inside the other.
static func body_gap(a: FighterRig, b: FighterRig) -> float:
	var la: Array = a.trunk_line()
	var lb: Array = b.trunk_line()
	var best := 1e9
	for i: int in 3:
		var pa: Vector3 = (la[0] as Vector3).lerp(la[1], i / 2.0)
		for j: int in 3:
			var pb: Vector3 = (lb[0] as Vector3).lerp(lb[1], j / 2.0)
			best = minf(best, Vector2(pa.x - pb.x, pa.z - pb.z).length())
	return best - a.body_radius() - b.body_radius()

## How far `a`'s trunk stands short of `b`'s head along the line between the two, over the ground: a foe spent in a
## deep thrust is bowed forward over its front leg, head and shoulders far ahead of its hips, and the knight who steps
## in to its trunk stands under its chin.
static func head_gap(a: FighterRig, b: FighterRig) -> float:
	if b.skin == null or not b.skin.ok:
		return 1e9
	var u := a.global_position - b.global_position
	u.y = 0.0
	if u.length() < 0.2:
		return 1e9
	u = u.normalized()
	var near := 1e9
	for p: Vector3 in a.trunk_line():
		near = minf(near, (p - b.global_position).dot(u))
	var hb: Array = b.skin.ball("Head")
	return near - a.body_radius() - ((b.body.global_transform * (hb[0] as Vector3)) - b.global_position).dot(u) - float(hb[1]) * b.scale.x

## How far two fighters' lower bodies stand apart in the world, surface to surface, at their armour's size: the nearest
## any of `a`'s hips, trunk, legs and feet comes to any of `b`'s legs and feet (`leg_shapes`); negative: one is inside
## the other. (The trunks alone, `body_gap`, left a lunge's front foot and knee against a giant's foot and shin: a
## staggered Sentinel leans its trunk away and leaves its legs where they were, CF26.)
static func figure_gap(a: FighterRig, b: FighterRig, fresh := false) -> float:
	var sa: Array = a.leg_shapes(fresh)
	var sb: Array = b.leg_shapes(fresh)
	if sa.is_empty() or sb.is_empty():
		return body_gap(a, b)
	var best := 1e9
	for i: int in sa.size():
		var x: Array = sa[i]
		for j: int in range(2, sb.size()):      # (the foe's trunk is `body_gap`'s: its shoulders are wider than its hips are deep)
			var y: Array = sb[j]
			var c := Geometry3D.get_closest_points_between_segments(x[0], x[1], y[0], y[1])
			var d := c[0].distance_to(c[1]) - float(x[2]) - float(y[2])
			if d < best:
				best = d
				fig_pair = "%s/%s r %.2f/%.2f" % [LEG_NAMES[i], LEG_NAMES[j], float(x[2]), float(y[2])]
	return best
## The floor between two fighters along the line from `a` to `b`: how far `a`'s foremost hip, leg or foot stops short
## of the nearest of `b`'s legs and feet, at their armour's size (negative: a leg stands beside or in the other's, which
## from the duel camera reads as the two pressed together, however clear of each other they are sideways).
static func line_gap(a: FighterRig, b: FighterRig) -> float:
	var u := b.global_position - a.global_position
	u.y = 0.0
	if a.leg_shapes().is_empty() or b.leg_shapes().is_empty() or u.length() < 0.01:
		return body_gap(a, b)
	u = u.normalized()
	return b.leg_back(u) - a.leg_front(u)

## The foremost of the hips, legs and feet along `u` (world, level), as a distance along it from the world's origin.
func leg_front(u: Vector3) -> float:
	var sh := leg_shapes()
	var front := -1e9
	for i: int in [0, 2, 3]:      # hips and thighs, knees included (not the chest: it may bow over the other's feet)
		front = maxf(front, maxf((sh[i][0] as Vector3).dot(u), (sh[i][1] as Vector3).dot(u)) + float(sh[i][2]))
	for k: int in 2:
		var e := -1e9
		for i: int in [4 + k, 6 + k]:      # shin and foot
			e = maxf(e, maxf((sh[i][0] as Vector3).dot(u), (sh[i][1] as Vector3).dot(u)) + float(sh[i][2]))
		front = maxf(front, e)
	return front

## The nearest of the legs and feet to someone standing against `u` (world, level), as a distance along it.
func leg_back(u: Vector3) -> float:
	var sh := leg_shapes()
	var back := 1e9
	for i: int in range(2, sh.size()):
		back = minf(back, minf((sh[i][0] as Vector3).dot(u), (sh[i][1] as Vector3).dot(u)) - float(sh[i][2]))
	return back

static var fig_pair := ""      # (dev, `--leglog`) which parts were nearest in the last `figure_gap`
const LEG_NAMES := ["hips", "chest", "thigh L", "thigh R", "shin L", "shin R", "foot L", "foot R"]

## The trunk, thighs, shins and feet as capsules [world a, world b, radius], in LEG_NAMES' order: `silhouette`'s, but
## each foot a capsule along its sole (heel to toe) and not a ball round all of it, which stood 0.2-0.3 m proud of a
## giant's foot to either side and above.
var _legs: Array = []
var _legs_frame := -1
func leg_shapes(fresh := false) -> Array:
	var fr := Engine.get_process_frames()
	if fr == _legs_frame and not fresh:
		return _legs
	_legs_frame = fr
	_legs = []
	var sil := silhouette(fresh)
	if sil.size() < SIL_PARTS.size():
		return _legs
	for i: int in [0, 1, 5, 6, 7, 8]:
		_legs.append(sil[i])
	var g := body.global_transform
	for side: String in ["LeftFoot", "RightFoot"]:
		var pts := skin.outline(side)
		if pts.size() < 2:
			_legs.append(sil[9 if side == "LeftFoot" else 10])
			continue
		var a := pts[0]
		var b := pts[1]
		for p: Vector3 in pts:
			for q: Vector3 in pts:
				if p.distance_squared_to(q) > a.distance_squared_to(b):
					a = p
					b = q
		var r := 0.0
		for p: Vector3 in pts:
			r = maxf(r, p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b)))
		var cut := minf(r, a.distance_to(b) * 0.5) / maxf(a.distance_to(b), 0.001)
		_legs.append([g * a.lerp(b, cut), g * b.lerp(a, cut), r * scale.x])
	return _legs

## Whether a blade held at `hand` along `dir` (rig body space) is inside one of the capsules (world space).
## `from` and `depth`: the part of the blade tested, and how far inside the capsule's surface counts as a bite.
func _blade_in(hand: Vector3, dir: Vector3, caps: Array, from: float = 0.3, depth: float = 0.3) -> bool:
	var g := body.global_transform
	var a := g * (hand + dir * weapon_len * from)
	var b := g * (hand + dir * weapon_len)
	for c: Array in caps:
		var ca: Vector3 = c[0]
		var cb2: Vector3 = c[1]
		var d: float
		if ca.is_equal_approx(cb2):
			d = Geometry3D.get_closest_point_to_segment(ca, a, b).distance_to(ca)
		else:
			var cp := Geometry3D.get_closest_points_between_segments(a, b, ca, cb2)
			d = cp[0].distance_to(cp[1])
		if d < float(c[2]) * (1.0 - depth):
			return true
	return false

## Put the shield where the blow lands.
func brace(world_point: Vector3, hold: float = 0.3) -> void:
	var local: Vector3 = body.to_local(world_point)
	var shoulder := Vector3(-0.25, 1.35, 0.0)
	var max_reach := (UPPER + FORE) * arm_scale - 0.06
	_brace_at = shoulder + (local - shoulder).limit_length(max_reach)
	_brace_at.z = minf(_brace_at.z, -0.25)
	_brace_t = hold
	_hand_l = _brace_at
	_au_brace = 0.0
	_solve(0.0)

func dodge(side: float) -> void:
	exert(0.09)
	_dodge_side = side
	_rolling = false
	if parts != null:
		parts.vent()      # the suit's vents open for a moment (ArmorParts)
	_dg_begin(false)
	_go(Mode.DODGE, 0.5)

## Turn the sidestep in progress into a roll.
var _rolling := false
func roll(side: float) -> void:
	exert(0.08)
	_dodge_side = side
	_rolling = true
	if parts != null:
		parts.vent()      # the suit's vents open for a moment (ArmorParts)
	_dg_begin(true)
	_go(Mode.DODGE, 0.84)      # ends as the rules free the knight, not before

func roar() -> void:
	_go(Mode.ROAR, 2.0)
	_root_target = Vector3.ZERO

func die(dir: float = 1.0) -> void:
	_pin_t = 0.0
	_brace_t = 0.0
	_death_dir = dir
	_hit_n = ""
	_death_n = ""
	if _owned_on():
		# the packs' own death for the weapon carried, to the side the killing blow sends the body where there is one
		var base := str(DEATH_CLIP.get(au_set(), ""))
		for suf: String in [("_l" if dir * mirror < 0.0 else "_r"), "_b", "_f"]:
			if _death_n == "" and SkinDriver.has_clip(base + suf) and not DEATH_SKIP.has(base + suf):
				_death_n = base + suf
		if _death_n != "":
			_xfade(0.12)
			_death_travel = _death_room(_death_n)
	_go(Mode.DEAD, 1.6)

## How much of a death clip's throw is shown where this figure stands: `DEATH_TRAVEL` on level ground, less (down to
## none) where the throw would carry the body over a step or an edge, which left it lying in the air at the height it
## fell from (the Pike Sergeant on the ward steps).
## Where a root-motion clip ends up from where it began (x to the figure's right, y its +Z), in hip heights.
static func _clip_throw(n: String) -> Vector2:
	if not SkinDriver.has_clip(n):
		return Vector2.ZERO
	var a: Animation = SkinDriver._lib.get_animation(n)
	var ti := a.find_track(NodePath("S:Hips"), Animation.TYPE_POSITION_3D)
	if ti < 0:
		return Vector2.ZERO
	var p0: Vector3 = a.position_track_interpolate(ti, 0.0)
	var p1: Vector3 = a.position_track_interpolate(ti, a.length)
	return Vector2(p1.x - p0.x, p1.z - p0.z)

var _death_travel := DEATH_TRAVEL
func _death_room(n: String) -> float:
	if not ground.is_valid() or not is_inside_tree():
		return DEATH_TRAVEL
	var a: Vector2 = _clip_throw(n) * 0.95 * scale.x
	var line: Vector3 = global_transform.basis.orthonormalized() * Vector3(a.x, 0.0, a.y)
	var here := global_position
	var y0 := float(ground.call(here.x, here.z))
	for share: float in [DEATH_TRAVEL, 0.3, 0.15]:
		var level := true
		for k: float in [-1.0, -0.6, -0.3, 0.3, 0.6, 1.0]:      # (either way along the line: the clip's side is the skeleton's to say)
			var at := here + line * share * k
			level = level and absf(float(ground.call(at.x, at.z)) - y0) < 0.18
		if level:
			return share
	return 0.0

## Seconds the fall takes, from die() until the body lies still.
func death_time() -> float:
	if _death_n != "":
		return SkinDriver.clip_length(_death_n) / _death_rate()
	return maxf(1.6, SkinDriver.clip_length("death"))

func set_far(far: bool) -> void:
	_far_target = 1.5 if far else 0.0

func is_striking() -> bool:
	return mode == Mode.STRIKE or mode == Mode.THRUST

func blade_tip() -> Vector3:
	return weapon_r.global_transform * Vector3(0, weapon_len, 0)

func blade_mid() -> Vector3:
	return weapon_r.global_transform * Vector3(0, weapon_len * 0.6, 0)

func chest_point() -> Vector3:
	return chest.global_position


## Walking: whoever moves the rig just changes its position; the stride follows the distance covered.
var walking := false
var _walk_phase := 0.0
var _walk_amount := 0.0       # 0 standing .. 1 full stride, eased so starts and stops are not abrupt
var _last_world := Vector3.ZERO
var _prev_world := Vector3.ZERO
var _step_dir := Vector3(0, 0, -1)   # which way the feet are travelling, in the rig's own space
var footsteps := false                # play a footfall as each foot lands
var surface_id := ""                 # what is underfoot where this rig does not ask the ground (stone, metal, grass, snow, water); "" = ask `ground`, else stone
static var foot_log: Array = []      # dev: [frame, side] for every footfall, when `log_feet`
static var log_feet := false
var _last_fall := {"Left": -9.0, "Right": -9.0}
var _last_fall_any := -9.0
var _last_armour := -99.0           # when this figure's armour was last heard settling (see `_footfall`)
var _speed_now := 0.0                # ground covered this frame, m/s (what `_travel` measured)
var _step_len := 0.0                 # how far the foot of the last stance step travelled (rig metres)

## One sound for one foot put down: never two for a plant, never two feet inside a tenth of a second, none unless it was
## walking. The surface is what the foot is on; the weight is the armour's (a fighter in the open is heavier than one
## circling in a duel).
func _footfall(side: String) -> void:
	var now := _clock
	if now - float(_last_fall[side]) < 0.3 or now - _last_fall_any < 0.12:
		return
	var prev_any := _last_fall_any
	_last_fall[side] = now
	_last_fall_any = now
	_impact = clampf(_walk_amount, 0.4, 1.0)
	if log_feet:
		foot_log.append([Engine.get_process_frames(), side])
	if not footsteps or now < 0.75:
		return      # (in its first moments a figure's feet only catch up with where it was put down: that is not a step)
	var weight := (0.62 if combat_steps else 0.85 + 0.3 * (bulk - 1.0)) * clampf(_walk_amount + 0.25, 0.4, 1.0)
	var surface := _surface_now()
	# (the step sits under the music and the voices at the level this call always had: -6 dB walking, -9 in a duel)
	var vol := (-9.0 if combat_steps else -6.0) + 3.0 * (bulk - 1.0)
	if Sfx.logging():
		Sfx.log_who = _log_name(side)
	if Sfx.has_method("footstep"):
		Sfx.call("footstep", surface, weight, vol, 1.0, false)      # no armour layer on the step itself: see below
		# the armour is heard settling only when a walk sets off after standing, and then not again for six seconds
		if not combat_steps and prev_any < now - 1.0 and now - _last_armour > 6.0:
			_last_armour = now
			Sfx.call("armour", weight, vol)
	else:
		Sfx.play("footstep", vol, 1.0 / maxf(0.7, scale.x))
	Sfx.log_who = ""

## Dev (audio log): which rig this is and what it is doing, for the line its footfall writes.
func _log_name(side: String) -> String:
	var spd := _speed_now
	return "%s#%d %s walking=%s amt=%.2f spd=%.2f vis=%s mode=%d combat=%s len=%.2f" % [str(get_path()).get_file(), get_instance_id() % 100000, side,
		str(walking), _walk_amount, spd, str(is_visible_in_tree()), int(mode), str(combat_steps), _step_len]

func _surface_now() -> String:
	if ground.is_valid() and ground.get_method() == &"height":
		return Highland.surface_at(global_position)
	return surface_id if surface_id != "" else "stone"
var _step_i := 0
var combat_steps := false            # in a duel: short steps in any direction, guard kept up
const STRIDE := 0.78          # metres per step
const WALK_CYCLES := 1.0      # full left-right cycles in the authored walk clip
var test_clip := ""           # dev: play one clip on the whole body
var use_clips := true         # authored skeletal clips over the procedural pose, where the skeleton suits them

## When filming clips every idle oscillation is snapped to a harmonic of
## `loop_period`, so the pose at the end of a loop equals the pose at its start.
var loop_period := 0.0

func _osc(f: float, cosine: bool = false) -> float:
	if loop_period > 0.0:
		f = TAU / loop_period * maxf(1.0, roundf(f * loop_period / TAU))
	return cos(_clock * f) if cosine else sin(_clock * f)

# ================================================================ per-frame
func _process(delta: float) -> void:
	var dt := delta * time_scale
	_clock += dt
	_t += dt
	_parry_t = maxf(0.0, _parry_t - dt)
	_au_tick(dt)
	_present_tick(dt)
	_breath_tick(dt)
	# stride phase advances with ground actually covered, so feet never slide
	var moved := _travel(dt)
	_speed_now = moved / maxf(dt, 0.0001)
	_join_tick(moved, dt)
	_last_world = global_position
	if (walking or _lag_on) and moved < 1.0:
		_gait_tick()
		_walk_phase += moved / _stride_now() * PI
		if moved > 0.0004:
			var local := global_transform.basis.inverse() * (global_position - _prev_world)
			local.y = 0.0
			if local.length() > 0.00001:
				_step_dir = _step_dir.lerp(local.normalized(), 0.25).normalized()
	_prev_world = global_position
	# a footfall is heard when a foot is put down (`_footfall`, called by the feet passes), never on a timer or a distance;
	# a rig with no skeleton to read the feet from (the boxed figure) keeps the stride's phase for it
	var step_i := int(floor(_walk_phase / PI))
	if step_i != _step_i:
		_step_i = step_i
		if not (polish and skin != null and skin.ok) and _walk_amount > 0.35 and mode != Mode.DODGE and moved < 0.12:
			_footfall("Left" if step_i % 2 == 0 else "Right")
	var ww := _walk_want(moved, dt)
	# (the stride dies with the pace: no steps are taken over ground the body is no longer covering)
	_walk_amount = lerpf(_walk_amount, ww, 1.0 - exp(-dt * (13.0 if (loco and ww < _walk_amount and not combat_steps) else 7.0)))
	_impact = maxf(0.0, _impact - dt * 5.0)
	_impact_s = lerpf(_impact_s, _impact, 1.0 - exp(-dt * 28.0)) if dt > 0.0 else _impact_s
	_solve(dt)

func _out_of_helm(p: Vector3) -> Vector3:
	var helm := Vector3(0, 1.74 - hunch * 0.3, 0.04)
	var off := p - helm
	if off.length() < 0.38:
		off.z = minf(off.z, -0.02)
		return helm + off.normalized() * 0.38
	return p

## The low end of a rising or falling cut stops short of pointing back at the wielder: past this angle from straight
## ahead the hand would be drawn into the belly and the blade into the wielder's own legs and the floor.
const ARC_LOW := 1.12
func _arc_low(angle: float) -> float:
	var steep := clampf((absf(_arc_dir.y) - 0.3) / 0.4, 0.0, 1.0)
	if steep <= 0.0 or _arc_dir.y * sin(angle) >= 0.0 or absf(angle) <= ARC_LOW:
		return angle
	return lerpf(angle, signf(angle) * ARC_LOW, steep)

func _arc_point(theta: float, lag: float) -> Array:
	var f := Vector3(0, 0, -1)
	var d := _arc_dir
	lag = _arc_low(theta + lag) - _arc_low(theta)
	theta = _arc_low(theta)
	# the follow-through ends with the blade out to the side, not wrapped back round the wielder's own shoulder
	# (a two-handed grip cannot follow it there at all)
	lag = minf(theta + lag, 1.4 if two_handed else 1.8) - theta
	var c := Vector3(0.05 * signf(d.x) * -0.0, 1.34 - hunch * 0.25, -0.05)
	var r := 0.5 * arm_scale
	var p := c + (f * cos(theta) + d * sin(theta)) * r
	# horizontal cuts are carried at shoulder height in the wind-up so they read clearly
	p.y += 0.22 * (1.0 - absf(d.y)) * clampf(-theta / ARC_MAX, 0.0, 1.0)
	# keep the arm in front of the body
	p.z = minf(p.z, 0.1)
	# and the hand out of the wielder's own head: an overhead wind-up passes above and in front of the helm, not through it
	p = _out_of_helm(p)
	var b := (f * cos(theta + lag) + d * sin(theta + lag)).normalized()
	return [p, b]

func _solve(dt: float) -> void:
	var k := 1.0 - exp(-dt * 12.0)
	var slow := 1.0 - exp(-dt * 5.0)
	var hand_t := Vector3(0.24, 1.02 - hunch * 0.3, -0.34)
	var blade_t := Vector3(-0.28, 0.88, -0.38).normalized()
	var lean_t := 0.06 + hunch
	var twist_t := -0.25
	var crouch_t := 0.04 + hunch * 0.1
	var direct := false
	var breathe := _breathe_y()
	match mode:
		Mode.GUARD:
			hand_t.y += breathe
			if two_handed:
				# long blades are held at the hip with the point forward and up at the foe, clear of the wielder's own head
				hand_t = Vector3(0.2, 0.9 + breathe, -0.32)
				blade_t = Vector3(-0.18, 0.5, -0.85).normalized()
			if _stance_on():
				var gp := _guard_pose(breathe)
				hand_t = gp[0]
				blade_t = gp[1]
			elif polish and (rest_carry or _at_ease()) and not combat_steps and not two_handed:
				# at ease: the sword low at the side, its point forward and down
				hand_t = Vector3(0.34, 0.9 + breathe, -0.04) if not (loco and _at_ease()) else Vector3(0.3, 0.9 + breathe, -0.1)
				# (at ease the point goes forward, down and out to the sword side: clear of the thigh and greave in front of it)
				blade_t = Vector3(0.1, -0.42, -0.9).normalized() if not (loco and _at_ease()) else EASE_BLADE.normalized()
			elif _at_ease() and two_handed:
				# at ease with a long blade: the hilt low at the right hip, the point down and forward, clear of the feet
				hand_t = Vector3(0.28, 0.86 + breathe, -0.14)
				blade_t = Vector3(-0.05, -0.38, -0.92).normalized()
			if _at_ease():
				# standing at ease: upright, square to the way ahead, knees all but straight (no fighting crouch or coil)
				lean_t = 0.03 + hunch
				twist_t = 0.0
				crouch_t = 0.005 + hunch * 0.1
		Mode.WINDUP:
			var rise := minf(_dur * 0.5, 0.5)
			var sweep_start := _dur - _swing * 0.5
			if _t < sweep_start:
				var u := clampf(_t / rise, 0.0, 1.0)
				u = 1.0 - pow(1.0 - u, 3.0)
				_theta = lerpf(_theta, -ARC_MAX * u - 0.12 * clampf((_t - rise) / maxf(sweep_start - rise, 0.01), 0.0, 1.0), 1.0 - exp(-dt * 14.0))
				var ap := _arc_point(_theta, -0.55)
				hand_t = ap[0]
				blade_t = ap[1]
				# the held blade trembles slightly: the tell before a delayed blow
				if _t > rise:
					hand_t += Vector3(_osc(31.0), _osc(27.0, true), 0) * 0.006
				lean_t = -0.1 + hunch
				twist_t = _arc_dir.x * 0.55
				crouch_t = 0.07
			else:
				_go(Mode.STRIKE, _swing)
				_theta = -ARC_MAX
				_root_target = Vector3(0, 0, -0.35)
		Mode.THRUST_WINDUP:
			var sweep_start2 := _dur - _swing * 0.5
			hand_t = Vector3(0.3, 1.22 - hunch * 0.2, 0.1)
			blade_t = Vector3(-0.1, 0.05, -1).normalized()
			if _t > minf(_dur * 0.5, 0.5):
				hand_t += Vector3(_osc(31.0), _osc(27.0, true), 0) * 0.006
			lean_t = -0.12 + hunch
			twist_t = 0.6
			crouch_t = 0.12
			if _t >= sweep_start2:
				_go(Mode.THRUST, _swing)
				_thrust_from = _hand
				_root_target = Vector3(0, 0, -0.7)
	match mode:
		Mode.STRIKE:
			var u2 := clampf(_t / _dur, 0.0, 1.0)
			var full_cut := _dur > 0.17
			var bitten := false
			if full_cut and auto_bite and _pin_t <= 0.0 and dt > 0.0 and _au.is_empty():
				# The arc is walked in small steps from where it was last frame: the first step at which the blade is in
				# an opponent's body is where the cut stops. It bites there; it does not sail on through to the far side.
				var u_from := clampf((_t - dt) / _dur, 0.0, 1.0)
				var targets := _targets()
				if not targets.is_empty():
					for i in range(1, 7):
						var ui := lerpf(u_from, u2, i / 6.0)
						if ui < BITE_FROM:
							continue      # the rules settle a blow at the middle of the arc: a parry or a block pins the blade first
						var api := _arc_point(lerpf(-ARC_MAX, ARC_MAX * 0.9, ui), lerpf(-0.5, 0.45, ui))
						if _blade_in(api[0], api[1], targets):
							u2 = ui
							bitten = true
							break
			_theta = lerpf(-ARC_MAX if full_cut else -0.9, ARC_MAX * 0.9 if full_cut else 0.35, u2)
			var ap2 := _arc_point(_theta, lerpf(-0.5, 0.45, u2))
			hand_t = ap2[0]
			blade_t = ap2[1]
			direct = true
			lean_t = 0.28 + hunch
			twist_t = -_arc_dir.x * 0.5 * (u2 * 2.0 - 1.0)
			crouch_t = 0.1
			if bitten:
				_pin_hand = ap2[0]
				_pin_blade = ap2[1]
				_pin_t = BITE_HOLD
				_go(Mode.FOLLOW, BITE_HOLD + 0.22)
			elif u2 >= 1.0:
				_go(Mode.FOLLOW, 0.3)
		Mode.THRUST:
			var u3 := clampf(_t / _dur, 0.0, 1.0)
			var thrust_to := Vector3(0.12, 1.2 - hunch * 0.2, -0.78 * arm_scale)
			blade_t = Vector3(-0.05, 0.08, -1).normalized()
			var stuck := false
			if auto_bite and _pin_t <= 0.0 and dt > 0.0 and _au.is_empty():
				# the point goes in a hand's breadth and stops; the rest of the lunge is not driven through the body
				var u_from2 := clampf((_t - dt) / _dur, 0.0, 1.0)
				var targets2 := _targets()
				if not targets2.is_empty():
					for i in range(1, 7):
						var ui2 := lerpf(u_from2, u3, i / 6.0)
						if ui2 >= BITE_FROM and _blade_in(_thrust_from.lerp(thrust_to, ease(ui2, 0.4)), blade_t, targets2, 0.75, 0.35):
							u3 = ui2
							stuck = true
							break
			hand_t = _thrust_from.lerp(thrust_to, ease(u3, 0.4))
			direct = true
			lean_t = 0.35 + hunch
			twist_t = -0.3
			crouch_t = 0.14
			if stuck:
				_pin_hand = hand_t
				_pin_blade = blade_t
				_pin_t = BITE_HOLD
				_go(Mode.FOLLOW, BITE_HOLD + 0.22)
			elif u3 >= 1.0:
				_go(Mode.FOLLOW, 0.3)
		Mode.FOLLOW:
			hand_t = _hand
			blade_t = _blade
			lean_t = 0.22 + hunch
			twist_t = _twist
			crouch_t = 0.1
			if _t >= _dur:
				_go(Mode.GUARD)
				_root_target = Vector3.ZERO
		Mode.RECOVER:
			# spent: weapon low and wide, chest heaving — this is the opening
			hand_t = Vector3(0.42, 0.62, -0.25)
			blade_t = Vector3(0.35, -0.75, -0.55).normalized()
			if two_handed and mirror < 0.0 and polish:
				# (a long blade pointed that steeply was driven into the floor and flipped about as the floor guard and the
				# second hand fought over it: carried out low to whichever side the blow finished on, point off the ground)
				hand_t = Vector3(0.34 if _spent_side > 0.0 else 0.0, 0.8, -0.3)
				blade_t = Vector3(0.78 * _spent_side, -0.3, -0.55).normalized()
			lean_t = 0.42 + hunch + _osc(5.0) * 0.03
			twist_t = 0.1
			crouch_t = 0.16
		Mode.STAGGER:
			hand_t = Vector3(0.5, 0.75 + _osc(3.0) * 0.04, 0.05)
			blade_t = Vector3(0.7, -0.6, 0.2).normalized()
			lean_t = -0.22 + _osc(2.3) * 0.08
			twist_t = 0.35 + _osc(1.7) * 0.15
			crouch_t = 0.22
		Mode.HURT:
			lean_t = -0.25
			twist_t = 0.4
			crouch_t = 0.12
			if _t >= _dur:
				guard()
		Mode.DODGE:
			var u4 := clampf(_t / _dur, 0.0, 1.0)
			var hop := sin(u4 * PI)
			_root_target = Vector3(_dodge_side * 0.95 * hop, 0, 0.12 * hop)
			if _dg_on():
				_root_target = _dg_root(u4)      # the clip's own travel, scaled to the distance the duel carries the knight
				if _rolling and u4 >= ROLL_UP:
					# the tumble is over: the rest of the rules' time is the rise into guard, so the knight stands ready as they are freed
					_root = _root_target
					_xfade(0.3)
					_au_state = ""
					_clip_w = 0.0
					guard()
			lean_t = 0.15
			twist_t = -_dodge_side * 0.35 * hop
			crouch_t = 0.06 + 0.16 * hop
			if u4 >= 1.0:
				guard()
		Mode.ROAR:
			var u5 := clampf(_t / _dur, 0.0, 1.0)
			hand_t = Vector3(0.55, 1.5, 0.0)
			blade_t = Vector3(0.5, 0.85, 0.1).normalized()
			lean_t = -0.35 * sin(u5 * PI) + hunch * 0.5
			twist_t = _osc(20.0) * 0.03
			crouch_t = 0.0
			if u5 >= 1.0:
				guard()
		Mode.DEAD:
			var u6 := clampf(_t / _dur, 0.0, 1.0)
			var fall := ease(u6, 2.2)
			hand_t = Vector3(0.45, 0.5 - 0.4 * fall, 0.0)
			blade_t = Vector3(0.8, -0.3, 0.3).normalized()
			lean_t = lerpf(-0.2, 1.35, fall)
			twist_t = 0.3 * _death_dir
			crouch_t = lerpf(0.2, 0.72, fall)
			_root_target = Vector3(0, 0, 0.3)
	if _walk_amount > 0.01 and combat_steps:
		# fighting footwork: the guard stays up, the body sinks and sways a little into each step
		crouch_t += 0.03 * _walk_amount * absf(cos(_walk_phase))
		twist_t += 0.05 * _walk_amount * sin(_walk_phase)
	elif _walk_amount > 0.01 and mode == Mode.GUARD:
		# sword carried low at the side, shoulders counter-swinging against the legs
		var w := _walk_amount
		var sw := sin(_walk_phase)
		hand_t = hand_t.lerp(Vector3(0.34, 0.92, -0.06 - 0.10 * sw), w)
		blade_t = blade_t.lerp(Vector3(0.12, -0.42, -0.9).normalized(), w).normalized()
		twist_t = lerpf(twist_t, 0.14 * sw, w)
		lean_t = lerpf(lean_t, 0.10 + clampf(_slope_now * 0.55, -0.08, 0.22), w)
		crouch_t = lerpf(crouch_t, 0.03 + 0.035 * absf(cos(_walk_phase)), w)
	if _sheath_w > 0.5 and mode == Mode.GUARD:
		hand_t = Vector3(0.33, 0.9, -0.04)
	if blocking and (mode == Mode.GUARD or mode == Mode.HURT):
		lean_t = 0.14
		crouch_t = 0.12
		twist_t = 0.25
	if stoop > 0.0 and mode == Mode.GUARD:
		crouch_t += 0.5 * stoop
		lean_t += 0.3 * stoop
	if _bind_t > 0.0:
		# blades locked: the weight goes in behind the hilt, knees bent; winning it the body drives forward over the
		# blade, losing it the back is bent and the feet give ground. The strain shows as a tremor through the trunk.
		_bind_t -= dt
		lean_t = 0.18 + 0.3 * _bind_push + hunch + _osc(11.0) * 0.012
		twist_t = -0.3 + _osc(7.3, true) * 0.02
		crouch_t = 0.15 + 0.05 * absf(_bind_push)
		if _bind_t <= 0.0:
			_root_target = Vector3.ZERO
	# --- smooth toward targets
	if direct:
		_hand = hand_t
		_blade = blade_t
	else:
		_hand = _hand.lerp(hand_t, k)
		_blade = _blade.lerp(blade_t, k).normalized()
	_au_update(dt)
	_lean = lerpf(_lean, lean_t, slow * 1.6)
	_twist = lerpf(_twist, twist_t, slow * 1.6)
	_crouch = lerpf(_crouch, crouch_t, slow * 1.4)
	_far = lerpf(_far, _far_target, 1.0 - exp(-dt * 4.0))
	if mirror < 0.0 and polish and not _au.is_empty() and float(_au.from) > 0.05:
		# a foe's authored blow carries its own weight and step: the body is not also lunged back and forth under it
		# (that slid the clip's planted feet up to 1.2 m across the floor)
		_root_target = Vector3.ZERO
	_root = _root.lerp(_root_target + Vector3(0, 0, _far), 1.0 - exp(-dt * (16.0 if mode == Mode.DODGE else 9.0)))
	if mode == Mode.DODGE and _dg_on():
		_root.x = _root_target.x
	_pose()
	_update_trail()
	_update_cape(dt)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 7.0)
		mat_metal.emission_enabled = _flash > 0.0
		mat_metal.emission = Color(1, 0.9, 0.8)
		mat_metal.emission_energy_multiplier = _flash * 0.09
		if skin:
			skin.flash(_flash)

## The frame's time for the pose stages (crossfades, pins, rate limits, clip clocks). An event that takes its pose at once
## (clash, bind, bite, halt) re-poses within the frame; with the polish on, that spends no further time, so three such
## calls no longer run a crossfade three frames on in one drawn frame (CF24).
var _pdt := 0.0
var _pdt_frame := -1
var _drawn_dir_r := Vector3.ZERO
var _drawn_dir_l := Vector3.ZERO
var _drawn_unstood := Vector3.ZERO
var _raw_r := Vector3.ZERO          # the blade before the wielder's own clearances and the stand, as last posed
var _drawn_raw_r := Vector3.ZERO
func _pose() -> void:
	_pdt = get_process_delta_time()
	if owned and polish and feel:
		var fr := Engine.get_process_frames()
		if fr == _pdt_frame:
			_pdt = 0.0
		else:
			# (the blade as last drawn: a change of pose begun later in this frame eases from it, `_xfade`)
			_drawn_dir_r = _last_dir_r
			_drawn_dir_l = _last_dir_l
			_drawn_unstood = _dir_r_unstood
			_drawn_raw_r = _raw_r
		_pdt_frame = fr
		if skin:
			skin.xf_drawn = true
			skin.xf_steady = owned and feel and not old_clear
	body.position = _root + _lag + Vector3(0, _dock_lift - (0.022 * _impact_s if loco else 0.032 * _impact), 0)      # (a footfall has weight: the body gives a little as the foot lands)
	body.rotation.y = _lag_yaw + _face_off
	var pel := Vector3(0, 0.96 - _crouch * 0.6, 0)
	if cfg.get("wraith", false):
		pel.y += 0.22 + sin(_clock * 1.9) * 0.07
	pelvis.position = pel
	pelvis.rotation = Vector3(-_lean * 0.3, _twist * 0.3, 0)
	var cb := Basis.from_euler(Vector3(-_lean, _twist, 0))
	var chest_pos := pel + cb * Vector3(0, 0.42, 0)
	chest.transform = Transform3D(cb, chest_pos)
	head.rotation = Vector3(_lean * 0.75 + _glance.y, -_twist * 0.8 + _head_lead + _glance.x, 0)
	var sw := 0.245 * bulk + 0.05
	var sh_r := chest_pos + cb * Vector3(sw, 0.24, 0)
	var sh_l := chest_pos + cb * Vector3(-sw, 0.24, 0)
	# --- right arm + weapon
	var reach := (UPPER + FORE) * arm_scale - 0.015
	if _pin_t > 0.0:
		# contact: for a moment the blade is held exactly where it met the other weapon
		_pin_t -= _pdt * time_scale
		_hand = _pin_hand
		_blade = _pin_blade
		if _pin_in < 1.0:
			_pin_in = minf(1.0, _pin_in + _pdt / CLASH_IN)
			var u := smoothstep(0.0, 1.0, _pin_in)
			_hand = _pin_from_hand.lerp(_pin_hand, u)
			_blade = _pin_from_blade.slerp(_pin_blade, u).normalized() if _pin_from_blade.dot(_pin_blade) > -0.99 else _pin_blade
		if _pin_t <= 0.0 and owned and mirror < 0.0 and polish and feel:
			# (and let go of as it was taken: the guard came back to its own place in one frame, 0.2 m of hand and
			# 0.26 m of point, at the end of a blade lock, feel pass 5, CF24)
			_pin_out = 0.0
			_pin_out_hand = _hand
			_pin_out_blade = _blade
	elif _pin_out < 1.0:
		_pin_out = minf(1.0, _pin_out + _pdt / CLASH_IN)
		var u2 := smoothstep(0.0, 1.0, _pin_out)
		_hand = _pin_out_hand.lerp(_hand, u2)
		_blade = _pin_out_blade.slerp(_blade, u2).normalized() if _pin_out_blade.dot(_blade) > -0.99 else _blade
	var hr := sh_r + (_hand - sh_r).limit_length(reach)
	_arm("r", sh_r, hr, Vector3(0.7, -0.8, 0.35))
	weapon_r.transform = Transform3D(_basis_y(_blade, Vector3(0, 0, -1) if absf(_blade.z) < 0.9 else Vector3.RIGHT), hr)
	# --- left arm
	var hl: Vector3
	var bl := Vector3(_blade.x * -1.0, _blade.y, _blade.z)
	if two_handed:
		hl = hr - _blade * _off_grip
	elif dual:
		hl = _out_of_helm(Vector3(-_hand.x, _hand.y - 0.04, _hand.z + 0.05))
		if absf(_hand.x) < 0.14:
			# both hands on the centre line (an overhead or rising cut): the off hand keeps to its own side
			hl.x = -0.14 - 0.5 * (0.14 - absf(_hand.x))
		if mode == Mode.STRIKE:
			# the second blade follows a beat behind, crossing the first
			var ap := _arc_point(_theta - 0.55, -0.4)
			hl = ap[0] + Vector3(-0.12 * signf(_arc_dir.x + 0.01), -0.1, 0.04)
			bl = ap[1]
		if _stance_on() and mode == Mode.GUARD and _au.is_empty():
			# an offset pair: the off blade lower and nearer, its point at the opponent's belly
			hl = Vector3(-0.27, 1.0 + _breathe_y(), -0.24)
			bl = Vector3(0.24, 0.36, -0.9).normalized()
	elif has_shield:
		hl = Vector3(-0.05, 1.3, -0.42) if blocking else Vector3(-0.3, 1.08, -0.24)
		if _sh_gear != "" and not blocking:
			# a strapped shield faces where the outside of the forearm faces: the forearm is carried across the body
			hl = Vector3(-0.08, 1.15, -0.37)
			if _stance_on():
				hl = Vector3(-0.17, 1.12 + _breathe_y() * 0.85 + _osc(0.83) * 0.012 * _breath_scale(), -0.4)      # at the ribs, angled across the body
			elif _at_ease() and mode == Mode.GUARD:
				hl = Vector3(-0.28, 0.95 + _breathe_y() * 0.5, -0.08)      # at ease: the arm hangs, the board along the leg
		if _brace_t > 0.0:
			# the shield goes to where the blow lands, then is driven back toward the body by it
			_brace_t -= _pdt * time_scale
			var k := clampf(_brace_t / 0.3, 0.0, 1.0)
			hl = _brace_at + Vector3(0, -0.04, 0.16) * (1.0 - k)
	else:
		hl = Vector3(-0.32, 0.86, -0.05)
	if _bind_t > 0.0 and not two_handed and not dual:
		# blades locked: a shield is brought up behind the crossed steel, at the shoulder; an empty hand goes to the
		# pommel, under the sword hand (both hands on the weapon the moment it has to hold another's weight)
		hl = Vector3(-0.2, 1.3, -0.34) if has_shield else hr - _blade * 0.12
	if _walk_amount > 0.01 and not two_handed and not blocking:
		hl = hl.lerp(Vector3(-0.34, 0.95, -0.08 + 0.12 * sin(_walk_phase)), _walk_amount)
	# a cut wound up across the body: the shield swings open to the side, out of the sword arm's way
	var across := 0.0
	if has_shield and not blocking and _brace_t <= 0.0 and mode in [Mode.WINDUP, Mode.STRIKE, Mode.FOLLOW, Mode.GUARD]:
		across = clampf((0.12 - _hand.x) / 0.45, 0.0, 1.0)
		# low when the sword passes high, high and forward when it passes low: the blade never has to go through the shield arm
		hl = hl.lerp(Vector3(-0.5, 1.46, -0.14) if (_arc_dir.x < -0.3 and _arc_dir.y < -0.3) else (Vector3(-0.52, 1.0, -0.2) if _sh_gear != "" else Vector3(-0.56, 0.92, 0.04)), across)
	_shield_open = lerpf(_shield_open, across, 0.4)
	_hand_l = _out_of_helm(_hand_l.lerp(hl, 0.4)) if not two_handed else hl
	_blade_l = _blade_l.lerp(bl, 0.4).normalized()
	var hl2 := sh_l + (_hand_l - sh_l).limit_length(reach)
	_arm("l", sh_l, hl2, Vector3(-0.7, -0.8, 0.35))
	weapon_l.transform = Transform3D(_basis_y(_blade_l, Vector3(0, 0, -1) if absf(_blade_l.z) < 0.9 else Vector3.RIGHT), hl2)
	if shield:
		shield.transform = Transform3D(Basis.from_euler(Vector3(0.1, lerpf(0.35, 1.25, _shield_open) if not blocking else 0.05, 0)), hl2 + Vector3(-0.02, 0, -0.07))
	# --- legs (feet stay planted in world space while the body shifts)
	var stance := 0.22 + 0.12 * bulk
	var f_r := Vector3(stance, 0, 0.16) - Vector3(_root.x * 0.35, 0, _root.z * 0.3)
	var f_l := Vector3(-stance, 0, -0.2) - Vector3(_root.x * 0.35, 0, _root.z * 0.3)
	if _at_ease():
		# at ease the feet are under the hips, a little apart and a little turned out, one just ahead of the other
		var w0 := 0.1 + 0.02 * bulk
		f_r = Vector3(w0, 0, 0.03)
		f_l = Vector3(-w0, 0, -0.04)
	if mode == Mode.DEAD:
		f_r.z += 0.25
		f_l.z += 0.1
	if _walk_amount > 0.01 and not (combat_steps and _feet_mode() == 1):
		# each foot: planted and sliding back under the body for half the cycle, lifted and swung forward for the other half
		var w2 := _walk_amount
		var half := STRIDE * (0.31 if combat_steps else 0.5)
		var narrow := (stance if combat_steps else 0.13 * bulk)
		var lift := 0.09 if combat_steps else 0.14
		# stride along whichever way the body is travelling: forward, back or sideways
		var along := _step_dir * half
		var wr := Vector3(narrow, maxf(0.0, -sin(_walk_phase)) * lift, 0.16 if combat_steps else 0.0) + along * cos(_walk_phase)
		var wl := Vector3(-narrow, maxf(0.0, sin(_walk_phase)) * lift, -0.2 if combat_steps else 0.0) - along * cos(_walk_phase)
		f_r = f_r.lerp(wr, w2)
		f_l = f_l.lerp(wl, w2)
	_leg("r", pel + Vector3(0.12 * bulk, -0.04, 0), f_r)
	_leg("l", pel + Vector3(-0.12 * bulk, -0.04, 0), f_l)
	if skin:
		# authored motion where it exists: the walk cycle out of combat, and the fall when killed
		_pick_clip()
		_au_apply()
		var pinned := _pin_t > 0.0 or _brace_t > 0.0
		var hands: Dictionary = skin.drive({"pelvis": pel + Vector3(0, 0.06, 0), "pelvis_rot": Basis.from_euler(pelvis.rotation), "chest_rot": cb,
			"head_rot": Basis.from_euler(head.rotation), "hand_r": hr, "hand_l": hl2, "ankle_r": _ankle.r, "ankle_l": _ankle.l,
			"follow_r": 0.0 if _pin_t > 0.0 else smoothstep(0.0, 1.0, _pin_out), "follow_l": 0.0 if pinned else 1.0, "settle": true, "dt": _pdt * time_scale})
		_fit_props(hands)
		if _relic:
			# hung from the belt just outside whatever armour this suit has at the hip; it turns and travels with the hips
			var ht: Basis = skin.turn("Hips")
			var out: float = maxf(skin.extent("Hips", Vector3.RIGHT), skin.extent("RightUpLeg", Vector3.RIGHT) + (skin.point("RightUpLeg") - skin.point("Hips")).dot(ht.x)) + 0.035
			_relic.transform = Transform3D(ht * Basis(Vector3.UP, deg_to_rad(RELIC_YAW)), skin.point("Hips") + ht * Vector3(out, -0.36, 0.05))

## With a generated body: the weapons and shield are fitted to the real hands after the skeleton is posed.
## The blade is kept out of the wielder's own head, trunk and thighs and off the floor; the hand closes round the
## handle; the off hand of a two-handed grip is brought onto it; the shield never goes under the floor.
var _shield_open := 0.0
var _shield_local := Transform3D.IDENTITY      # the shield against the forearm, as last held in guard
var _whole_w := 0.0
func _fit_props(hands: Dictionary) -> void:
	var whole := skin.clip_full and skin.clip_w > 0.0
	_whole_w = lerpf(_whole_w, 1.0 if whole else 0.0, 0.35)
	skin.pole_l = Vector3(-1.0, -0.42, 0.3) if (shield and _sh_gear != "") else Vector3(-0.7, -0.8, 0.35)      # (a strapped shield: elbow out)
	var caps := _body_caps()
	if shield:
		var fore := skin.frame("LeftForeArm")
		var held := Transform3D(shield.transform.basis, hands.l + Vector3(-0.02, 0, -0.07))
		var strap := _sh_gear != ""
		var grip_at := Vector3.ZERO
		if strap:
			# A shield with a grip and a strap is worn, not floated: the hand closes on the bar, the forearm lies in the
			# strap, so the board follows the forearm exactly (its own +X runs from the elbow to the hand) and stays as
			# upright as that allows. Its face (-Z) is then the outside of the forearm, away from the bearer.
			var x := (skin.point("LeftHand") - fore.origin).normalized()
			var up := Vector3.UP + Vector3(0, 0, 1) * x.y      # an arm let hang carries the board on its side, face outward
			up = up - x * up.dot(x)
			up = up.normalized() if up.length() > 0.05 else Vector3(0, 0, -1)
			# thrown about by a fall, a roll or a blow (clips made without a shield), the forearm is turned in its strap
			# so that the board faces away from the chest instead of cutting through it
			var body_w := _whole_w if (_au_state == "" or _au_state == "roll" or mode == Mode.DEAD) else 0.0
			if body_w > 0.01:
				var out := fore.origin.lerp(skin.point("LeftHand"), 0.6) - skin.point("Spine2")
				out = out - x * out.dot(x)
				if out.length() > 0.02:
					var up_b := (-out.normalized()).cross(x).normalized()
					up = (up.slerp(up_b, body_w) if up.dot(up_b) > -0.98 else up_b).normalized()
					up = (up - x * up.dot(x)).normalized()
			grip_at = _on_forearm(skin.grip("Left", up), x)
			held = Transform3D(Basis(x, up, x.cross(up)), grip_at)
		elif _whole_w < 0.01:
			_shield_local = fore.affine_inverse() * held
		else:
			# strapped to the forearm: where a whole-body clip takes the arm, the shield goes
			var strapped := fore * _shield_local
			if mode != Mode.DEAD:
				# thrown about by a roll or a blow, the board stays on the outside of the forearm, facing away from the chest
				var hand_at: Vector3 = skin.point("LeftHand")
				var axis := (hand_at - fore.origin).normalized()
				var mid := fore.origin.lerp(hand_at, 0.6)
				var out := mid - skin.point("Spine2")
				out = out - axis * out.dot(axis)
				if out.length() > 0.02:
					out = out.normalized()
					var up := Vector3.UP - out * out.y
					up = up.normalized() if up.length() > 0.2 else axis
					strapped = Transform3D(Basis(up.cross(-out).normalized(), up, -out), mid + out * 0.07)
			held = held.interpolate_with(strapped, _whole_w)
		var docked := _dock(held, caps)
		if _dock_w > 0.5:
			strap = false      # (slung on the back for a roll: the arm is free of it)
		held = docked
		# the board is kept off the head and trunk: moved away from them by however far its nearest point is inside
		var board := Transform3D(held.basis, held * _sh_c)
		var board0 := board.origin
		for c2: Array in _arm_caps("Right") + [caps[2], caps[4], caps[0], caps[1], caps[3], caps[5]]:
			var q2: Vector3 = Geometry3D.get_closest_point_to_segment(board.origin, c2[0], c2[1])
			var l2 := board.affine_inverse() * q2
			var e2 := l2.x * l2.x / (_sh_hw * _sh_hw + 0.005) + l2.y * l2.y / (_sh_hh * _sh_hh + 0.008)
			var on_board := board * (Vector3(l2.x, l2.y, 0) / maxf(1.0, sqrt(e2)))
			var r2: float = float(c2[2]) + 0.02 + (SHIELD_LEG_MARGIN if caps.find(c2) >= 2 else 0.0)      # (the capsules are slimmer than the skinned thigh)
			var v2 := on_board - q2
			if v2.length() < r2:
				var away := v2.normalized() if v2.length() > 0.005 else -board.basis.z.normalized()
				board.origin += away * (r2 - v2.length())
		# no part of the rim under the floor
		var low := 1e9
		for c: Vector3 in SHIELD_RIM:
			low = minf(low, (board * Vector3(c.x * _sh_hw / 0.27, c.y * _sh_hh / 0.41, 0)).y)
		_dock_lift = lerpf(_dock_lift, clampf(0.015 - low + _dock_lift, 0.0, 0.06) if _dock_w > 0.5 else 0.0, 0.5)
		# (slung on the back in a roll, the board is under the knight when the back is down: it is not forced up into the body)
		if low < 0.015 and _dock_w <= 0.5:
			board.origin.y += 0.015 - low
		var shift := board.origin - board0
		if strap and shift.length() > 0.003:
			# the arm goes with the board it is strapped to (the hand never leaves the bar)
			shift = shift.limit_length(0.16 if _whole_w < 0.5 else 0.3)
			shift.y = maxf(shift.y, 0.07 - hands.l.y)      # (the hand is not pushed into the floor)
			skin.reach_hand("Left", hands.l + shift)
			var x2 := (skin.point("LeftHand") - skin.point("LeftForeArm")).normalized()
			var up2 := held.basis.y - x2 * held.basis.y.dot(x2)
			up2 = up2.normalized() if up2.length() > 0.05 else held.basis.y
			held = Transform3D(Basis(x2, up2, x2.cross(up2)), _on_forearm(skin.grip("Left", up2), x2))
		else:
			held.origin += shift
		# the thighs and shins against the board's plane: wherever a leg stands behind the board's footprint the board is
		# moved outward (along its face normal, the board alone: the clip's arm is not moved) until the whole leg, skin included, is on the body side of it
		if _sh_gear != "" and _dock_w < 0.5 and not old_shield:
			held.origin -= held.basis.z * SHIELD_STANDOFF      # the board stands this much farther out from the forearm it is strapped to
		var legb := Transform3D(held.basis, held * _sh_c)
		var out_n := -legb.basis.z.normalized()
		var inv_b := legb.affine_inverse()
		var need := 0.0
		for c3: Array in [caps[2], caps[3], caps[4], caps[5]]:
			var r3: float = float(c3[2]) + SHIELD_LEG_MARGIN
			for k3 in 5:
				var p3: Vector3 = (c3[0] as Vector3).lerp(c3[1], k3 / 4.0)
				var l3 := inv_b * p3
				if l3.x * l3.x / pow(_sh_hw + r3, 2) + l3.y * l3.y / pow(_sh_hh + r3, 2) < 1.0:
					need = maxf(need, (p3 - legb.origin).dot(out_n) + r3)
		if _dock_w < 0.5 and not old_shield:
			held.origin += out_n * minf(need, 0.2)
		if strap and not old_shield:
			# the hand stays closed on the grip bar wherever the board has ended up (kept off the trunk, stood out from
			# the legs): the arm goes out with the board; the board is not left hanging in the air beside the hand
			skin.grip_at("Left", held.origin, held.basis.y.normalized())
		shield.transform = held
	# --- right hand
	var dir: Vector3 = weapon_r.transform.basis.y
	var carried := skin.hand_axis("Right")
	var au_arm := whole and _au_state != "" and skin.arm_r > 0.0
	if au_arm:
		# an authored cut: the blade is where the clip's own hand holds it, from the first frame
		dir = skin.clip_axis.get("Right", carried)
		if _au_state == "walk":
			dir = _carry_dir(dir)
	elif _whole_w > 0.01 and carried != Vector3.ZERO and _pin_t <= 0.0 and _au_state == "":
		# a whole-body clip (a fall, a hit, a roll) throws the arm: the weapon goes with the hand, not with the old aim
		dir = dir.slerp(carried, _whole_w) if dir.dot(carried) > -0.99 else carried
	if skin.xf_u() < 1.0 and _pin_t <= 0.0 and mirror < 0.0 and polish and carried != Vector3.ZERO and au_arm:
		# a foe's change of pose: the blade stays rigid in the hand and turns as the eased wrist turns (two directions
		# slerped apart from the hand swung a long blade through the wielder's own head and flipped it about the hand)
		dir = carried
	elif skin.xf_u() < 1.0 and _pin_t <= 0.0 and owned and polish and feel and mirror > 0.0 and not old_clear:
		# (the knight's blade goes the same way round for the whole change of pose: toward a wound-up pose nearly opposite
		# the one it left, the shortest way round changed sides as the clip moved on, a greatsword's point 0.7 m in a
		# frame at 0.65 of the change: CF15, feel pass 12)
		var ang := _xf_dir_r.angle_to(dir)
		var ax := _xf_dir_r.cross(dir)
		if ax.length() > 0.001:
			ax = ax.normalized()
			if _xf_axis != Vector3.ZERO and ax.dot(_xf_axis) < 0.0 and ang > 1.9:
				ax = -ax
				ang = TAU - ang
			_xf_axis = ax
			dir = _xf_dir_r.rotated(ax, ang * skin.xf_u()).normalized()
	elif skin.xf_u() < 1.0 and _pin_t <= 0.0:
		dir = _xf_dir_r.slerp(dir, skin.xf_u()) if _xf_dir_r.dot(dir) > -0.99 else dir
	var raw := dir
	if _pin_t <= 0.0:
		# (on the broad-shouldered base body a blade brought back over the shoulder also has to clear its own upper arm)
		dir = _clear_blade(hands.r, dir, weapon_len, caps + ([] if two_handed else _arm_caps("Left")) + ([_arm_caps("Right")[0]] if parts != null and not two_handed else []))
	if shield and _pin_t <= 0.0:
		dir = _clear_shield(hands.r, dir, weapon_len)
	if owned and polish and feel and _pin_t <= 0.0 and mode != Mode.DEAD and (mirror < 0.0 or not old_clear):
		# the turn the clearances of the wielder's own body give a foe's blade changes no faster than CLEAR_RATE: two of
		# them pushing a wind-up's blade different ways, one after the other, swung its point 0.45 m in a frame (feel pass
		# 4, CF21: the Hollow Soldier's ss_cut_r2 coming past its own arm)
		var dev := Quaternion(raw.normalized(), dir.normalized()) if raw.dot(dir) > -0.99 else _clear_q
		var step := (_clear_q.inverse() * dev).get_angle()
		# (the knight's too, at CLEAR_OWN: a greatsword raised past his helmet in a chained cut's change of pose was put
		# from one side of it to the other in a frame, its point 0.6-0.7 m: CF15, feel pass 12)
		var most := (CLEAR_RATE if mirror < 0.0 else CLEAR_OWN) * _pdt
		if step > most:
			dev = _clear_q.slerp(dev, most / step)
		_clear_q = dev
		dir = (dev * raw).normalized()
	elif mirror < 0.0:
		_clear_q = Quaternion.IDENTITY
	if owned and mirror < 0.0 and polish and feel and _pin_t <= 0.0:
		# a foe out of its blow (reeling from a cut, spent, going back to guard) does not lay its blade through the knight
		# who has stepped in to cut it: the blade is stood up out of the knight's body, eased in and out (feel pass: the
		# Gate Colossus' hit reactions laid its greatsword through the trunk of a knight cutting at 1.5 m for 15 frames)
		var need := 0.0
		# (a blade being wound up is kept out of the knight's figure too, arms and legs as drawn: a second blow of a
		# chain gathered from where the first ended, low through his shoulder, CF42, feel pass 10. Only out of the
		# figure itself, not a pace wide of it and not by the picture, and laid back on the clip's line before the blow)
		var wind := mode in [Mode.WINDUP, Mode.THRUST_WINDUP] and not old_wind
		# (and one whose blow was turned, taken on the shield or slipped, and is no longer held where it was met, FOLLOW:
		# the stand began a frame or two later, with the recovery, the blade still in his arm. Not one whose blow landed:
		# that blade is in him, as struck, `landed`: feel pass 12)
		landed = maxf(0.0, landed - _pdt)
		turned = maxf(0.0, turned - _pdt)
		var quick := landed <= 0.0 and not old_rise and not old_wind
		var after := mode == Mode.FOLLOW and quick and turned > 0.0
		if wind or after or not (mode in [Mode.WINDUP, Mode.STRIKE, Mode.FOLLOW, Mode.THRUST_WINDUP, Mode.THRUST, Mode.DEAD]):
			# (nor beside it: 0.2-0.5 m to the knight's side, a long blade still crossed his waist or helmet in the picture
			# through a whole flurry, feel pass 8; so it is stood up until it passes STAND_ROOM clear of trunk and head)
			var opp: Array = []
			for c: Array in _targets():
				opp.append([c[0], c[1], float(c[2]) * 1.3 + (STAND_ROOM if stand_wide and not wind else 0.0)])
			# (and not across him in the picture either: a blade a pace to his side, 0.2-0.6 m from him in the world, is
			# drawn through his waist by a lens that looks along it)
			var sil: Array = []
			var eye := Vector3.ZERO
			var lens := get_viewport().get_camera_3d() if is_inside_tree() else null
			var fig: Array = [] if old_wind else _opp_figure(FIG_ROOM)
			if lens != null and stand_wide and not wind:
				eye = lens.global_position
				for c: Node in get_parent().get_children():
					if c != self and c is FighterRig and (c as FighterRig).skin and (c as FighterRig).skin.ok and (c as FighterRig).visible \
							and (c as FighterRig).global_position.distance_to(global_position) < (weapon_len + 1.6) * scale.x:
						sil = (c as FighterRig).silhouette()
			if not opp.is_empty():
				var g := body.global_transform
				for i: int in (6 if old_wind else 9):
					need = i / 5.0
					var cand := _stood(dir, need)
					if _blade_in(hands.r, cand, opp, 0.25, 0.0) or _blade_in(hands.r, cand, fig, 0.05, 0.0):
						continue
					if sil.is_empty() or screen_gap(eye, sil, [[g * (hands.r + cand * weapon_len * 0.25), g * (hands.r + cand * weapon_len), 0.04 * scale.x]]) >= STAND_CLEAR:
						break
		if wind:
			need *= clampf((_dur - _t - 0.04) / 0.2, 0.0, 1.0)
		if not old_wind:
			# (and its hand: a foe spent in a deep lunge holds its hilt out where the knight steps in to cut, an upright
			# blade still in his cutting arm, the Banneret 5-9 frames a cut. The hand is drawn in, toward its own chest)
			var deep := -1.0
			if not (mode in [Mode.WINDUP, Mode.STRIKE, Mode.FOLLOW, Mode.THRUST_WINDUP, Mode.THRUST, Mode.DEAD]):
				var hw: Vector3 = body.global_transform * hands.r
				for c: Array in _opp_figure(HAND_ROOM):
					deep = maxf(deep, float(c[2]) - Geometry3D.get_closest_point_to_segment(hw, c[0], c[1]).distance_to(hw))
			if deep > 0.0:
				_hand_in = move_toward(_hand_in, minf(_hand_in + deep / maxf(scale.x, 0.01), HAND_IN_MAX), _pdt * 3.0)
			elif deep < -0.1 * scale.x:
				_hand_in = move_toward(_hand_in, 0.0, _pdt * (0.8 if deep > -1.0 else 3.0))
			if _hand_in > 0.0:
				hands.r = skin.reach_hand("Right", hands.r + Vector3(0.0, 0.0, _hand_in * (1.0 - _sheath_w)))
		if not quick or need <= _stand_w:
			_stand_w = move_toward(_stand_w, need, _pdt * (7.0 if need > _stand_w else 2.5) if old_wind else _pdt * (12.0 if need > _stand_w else (8.0 if wind or mode in [Mode.STRIKE, Mode.THRUST] else 2.5)))
		else:
			# (up quickly at first and settling, a little past what is needed: at a steady 12/s each step of the need was
			# one frame's jump of the point, 0.45-0.5 m, six times in the Soldier's latency section: feel pass 12)
			var top := minf(need + STAND_OVER, 1.6)
			_stand_w = minf(move_toward(lerpf(_stand_w, top, 1.0 - exp(-_pdt * STAND_RISE)), top, _pdt * 0.5), top)
		_dir_r_unstood = dir
		if _stand_w > 0.0:
			dir = _stood(dir, _stand_w)
	elif owned and mirror < 0.0 and polish and feel and not old_rise and not old_wind:
		# (held where it was met, the blade is not stood: the stand it had before is not put back whole on the frame it
		# is let go, the point 0.4-0.6 m in that frame; it rises again from where the blade is)
		_stand_w = 0.0
	if polish and feel and _pin_t <= 0.0 and mode != Mode.DEAD:
		# a blade turns no faster than its point can travel: where two poses' clearances of the wielder's own body
		# disagreed (a long blade brought round from behind the back, or lifted past the head), it flipped 50-130 deg in
		# one frame (feel pass: 1-2.7 m one-frame jumps of a greatsword's point on the way back to guard; 0.9 m in the
		# Gate Colossus' wind-up)
		var turn := _last_dir_r.angle_to(dir)
		var most := TIP_SPEED_MAX / maxf(weapon_len, 0.5) * _pdt
		if owned and feel and mirror > 0.0 and mode == Mode.GUARD and _au.is_empty():
			# (the knight's blade on its way back to guard, out of a cut's follow-through or a parry: no blow is in it, and
			# at a cut's pace the change of aim half-way through the change of pose was a 0.5-1.0 m jump of the point
			# in one frame: CF15, feel pass 9)
			most = GUARD_TIP_MAX / maxf(weapon_len, 0.5) * _pdt
		elif owned and feel and mirror > 0.0 and mode == Mode.WINDUP and not old_clear:
			# (nor is a blow in the rise before his cut: th_cut_d's own hand turns the greatsword 43 degrees between two
			# frames as it comes over the head, its point 0.7 m in one frame of a chained cut: CF15, feel pass 12)
			most = WIND_TIP_MAX / maxf(weapon_len, 0.5) * _pdt
		if turn > most and turn < PI - 0.01:
			dir = _last_dir_r.slerp(dir, most / turn)
	dir = _off_floor(hands.r, dir, weapon_len, _pommel)
	var pr: Vector3 = skin.grip("Right", dir)
	var dir2 := _off_floor(pr, dir, weapon_len, _pommel)
	if not dir2.is_equal_approx(dir):
		dir = dir2
		pr = skin.grip("Right", dir)
	weapon_r.transform = Transform3D(_held_basis("Right", dir), pr)
	_last_dir_r = dir
	_raw_r = raw
	# --- left hand
	if two_handed:
		weapon_l.position = pr
		if mode != Mode.DEAD and _sheath_w <= 0.0:
			skin.reach_hand("Left", pr - dir * _off_grip)
			if mirror < 0.0:
				# a foe's second hand: closing the hand round the handle turns it about the wrist and carries it off the
				# grip (20-50 cm on the big two-handers), so the wrist is moved until the closed hand is on the handle.
				# Where the clip itself has let go (the packs' one-handed reach at the end of a wide cut, the handle out
				# of the arm's reach), the arm is given back to the clip instead of being stretched straight at the hilt.
				var keep := {}
				for b: String in ["LeftArm", "LeftForeArm", "LeftHand"]:
					keep[b] = skin.skel.get_bone_pose_rotation(skin.bone[b])
				var want_l := pr - dir * _off_grip
				var arm_len: float = (skin.point("LeftForeArm").distance_to(skin.point("LeftArm")) + skin.point("LeftHand").distance_to(skin.point("LeftForeArm")))
				var far_l: float = skin.point("LeftArm").distance_to(want_l)
				_release_l = lerpf(_release_l, smoothstep(0.95, 1.2, far_l / maxf(arm_len, 0.01)) if (whole and _au_state == "cut") else 0.0, 0.35)
				skin.grip_at("Left", want_l, dir)
				if _release_l > 0.01:
					for b: String in keep:
						var bi: int = skin.bone[b]
						skin.skel.set_bone_pose_rotation(bi, skin.skel.get_bone_pose_rotation(bi).slerp(keep[b], _release_l))
			else:
				skin.grip("Left", dir)
	elif dual:
		var dl: Vector3 = weapon_l.transform.basis.y
		var carried_l := skin.hand_axis("Left")
		if whole and _au_state != "" and skin.arm_l > 0.0:
			dl = skin.clip_axis.get("Left", carried_l)
		elif _whole_w > 0.01 and carried_l != Vector3.ZERO and _au_state == "":
			dl = dl.slerp(carried_l, _whole_w) if dl.dot(carried_l) > -0.99 else carried_l
		if skin.xf_u() < 1.0:
			dl = _xf_dir_l.slerp(dl, skin.xf_u()) if _xf_dir_l.dot(dl) > -0.99 else dl
		_last_dir_l = dl
		dl = _clear_blade(hands.l, dl, weapon_len, caps + _arm_caps("Right"))
		dl = _off_floor(hands.l, dl, weapon_len, _pommel)
		var pl: Vector3 = skin.grip("Left", dl)
		var dl2 := _off_floor(pl, dl, weapon_len, _pommel)
		if not dl2.is_equal_approx(dl):
			dl = dl2
			pl = skin.grip("Left", dl)
		weapon_l.transform = Transform3D(_held_basis("Left", dl), pl)
	else:
		weapon_l.position = hands.l
		if _bind_t > 0.0 and not shield and mode != Mode.DEAD:
			skin.grip_at("Left", pr - dir * _off_grip, dir)      # the second hand closed on the pommel in a bind
	_fit_sheath()
	_fit_scabbard()
	_fit_fingers()

## The grip bar of a strapped shield lies on the forearm's own line, in the middle of the fist: the point where the
## hand closes, moved onto that line (the board then stands clear of the forearm by the depth of its grip posts).
func _on_forearm(grip_at: Vector3, x: Vector3) -> Vector3:
	var w: Vector3 = skin.point("LeftHand")
	return w + x * maxf((grip_at - w).dot(x), 0.05)

## The weapon put back in hands that something has moved after the rig's own fit (a held clip, a seat): the right hand
## is closed round the handle where it now is, and a long blade's second hand goes back onto it where it can reach.
## (The weapon sat at the open palm before, 6 cm off the grip, and the second hand was left wherever the pose had it.)
## What is carried is put back where it belongs once something has moved the skeleton after this rig's own frame (a
## seat, a kneel: `CineSeat`): a weapon put away at the hip or on the back and the scabbard go with the hips, a weapon in
## the hand with the hand. (A sheathed sword was put in the hand instead, the hand lying on the thigh of a kneeling
## knight: the blade ran down into the shrine's plinth, and the empty scabbard stayed up where the hips had been.)
func refit_carried() -> void:
	if skin == null or not skin.ok:
		return
	if _sheath_w > 0.0 or _draw_dir != 0:
		_fit_sheath()
	elif weapon_r.visible:
		refit_held()
	_fit_scabbard()

func refit_held() -> void:
	var dir := weapon_r.transform.basis.y.normalized()
	var pr: Vector3 = skin.grip("Right", dir)
	weapon_r.transform = Transform3D(_held_basis("Right", dir), pr)
	if not two_handed:
		return
	weapon_l.position = pr
	if mode != Mode.DEAD and _sheath_w <= 0.0:
		var want := pr - dir * _off_grip
		var arm_len: float = skin.point("LeftForeArm").distance_to(skin.point("LeftArm")) + skin.point("LeftHand").distance_to(skin.point("LeftForeArm"))
		if skin.point("LeftArm").distance_to(want) < arm_len * 1.05:
			skin.grip_at("Left", want, dir)

## How a held weapon is turned about its own length. Hand-modelled gear has a true edge and a knuckle side (+X):
## it lies over the knuckles of the hand that holds it, so a cut leads with the edge and a knuckle bow guards the
## fingers. (A mirrored left-hand blade has its knuckle side on -X.) Fitted and built weapons keep the old rule.
func _held_basis(side: String, dir: Vector3) -> Basis:
	if _gear != "" and skin.grip_fwd.has(side):
		var f: Vector3 = skin.grip_fwd[side]
		var x := f - dir * f.dot(dir)
		if x.length() > 0.1:
			x = x.normalized() * (-1.0 if side == "Left" else 1.0)
			return Basis(x, dir, x.cross(dir))
	return _basis_y(dir, Vector3(0, 0, -1) if absf(dir.z) < 0.9 else Vector3.RIGHT)

## Hands close on what they hold (only on a fighter carrying the new equipment: other models keep their own hands).
var _curl_r := 1.0
var _curl_l := 1.0
var _release_l := 0.0         # 0..1: how far a foe's second hand has let go of a two-handed grip (the clip's own arm instead)
func _fit_fingers() -> void:
	if parts == null and _gear == "" and _sh_gear == "":
		return
	if str(cfg.get("weapon", "")) == "claws":
		return
	var away := _sheath_w >= 1.0 and _draw_dir == 0
	var grab := 1.0
	if _draw_dir != 0:
		var u := clampf(_draw_t / AU_DRAW_TIME, 0.0, 1.0)
		grab = smoothstep(DRAW_GRAB - 0.14, DRAW_GRAB, u if _draw_dir > 0 else 1.0 - u)
	var want_r := (0.22 if away else lerpf(0.22, 1.0, grab)) * (1.0 - 0.85 * _present_open())
	var want_l := want_r if (dual or two_handed or _bind_t > 0.0) else (1.0 if shield else 0.22)
	if two_handed:
		want_l = lerpf(want_l, 0.3, _release_l)      # (a second hand that has let go of the handle opens)
	if shield and _present == "recall" and _present_shield:
		want_l = 1.0 - 0.85 * _present_open()
	_curl_r = lerpf(_curl_r, want_r, 0.4)
	_curl_l = lerpf(_curl_l, want_l, 0.4)
	skin.curl("Right", _curl_r)
	skin.curl("Left", _curl_l)

## The shield's board in its own space: where its centre is from the grip, and half its width and height.
var _sh_gear := ""
var _sh_c := Vector3.ZERO
var _sh_hw := 0.27
var _sh_hh := 0.41

## How much farther than their capsules the board is kept off the thighs and shins (the skin is fuller than the capsule).
## `--oldshield` plays the shield as it was before the clipping pass (for before/after measurements).
static var old_shield := "--oldshield" in OS.get_cmdline_user_args()
## The board's stand-off from the forearm, beyond the grip posts (the skinned forearm is fuller than the posts allow for).
const SHIELD_STANDOFF := 0.02
const SHIELD_LEG_MARGIN := 0.065
const SHIELD_RIM := [Vector3(0.27, 0.41, 0), Vector3(-0.27, 0.41, 0), Vector3(0.27, -0.41, 0), Vector3(-0.27, -0.41, 0), Vector3(0, -0.41, 0), Vector3(0, 0.41, 0)]

## The wielder's own body as a few capsules [a, b, radius] in rig body space: head, trunk, thighs.
func _body_caps() -> Array:
	var head_b: Array = skin.ball("Head")
	var hips: Vector3 = skin.point("Hips")
	var neck: Vector3 = skin.point("Neck")
	var trunk_r: float = minf(float(skin.ball("Hips")[1]), 0.24) * 0.9
	var out: Array = [[head_b[0], head_b[0], float(head_b[1]) * 1.2], [hips, neck, trunk_r]]
	for side: String in ["Left", "Right"]:
		var knee: Vector3 = skin.point(side + "Leg")
		out.append([skin.point(side + "UpLeg"), knee, trunk_r * 0.5])
		out.append([knee, skin.point(side + "Foot"), trunk_r * 0.5])
	return out

## The arm on one side, for the blade held in the other hand.
func _arm_caps(side: String) -> Array:
	var el: Vector3 = skin.point(side + "ForeArm")
	return [[skin.point(side + "Arm"), el, 0.08], [el, skin.point(side + "Hand"), 0.075]]

## Turn a blade about the hand that holds it until it is clear of the body.
func _clear_blade(hand: Vector3, dir: Vector3, length: float, caps: Array) -> Vector3:
	for pass_i in 2:
		for c: Array in caps:
			var from := hand + dir * length * 0.2      # the first part of the blade is at the hand, which may rest on the body
			var tip := hand + dir * length
			var a: Vector3 = c[0]
			var b: Vector3 = c[1]
			var r: float = float(c[2]) + _blade_half + (AU_CLEAR if _au_state != "" else 0.0)
			var p: Vector3
			var q: Vector3
			if a.is_equal_approx(b):
				q = a
				p = Geometry3D.get_closest_point_to_segment(a, from, tip)
			else:
				var cp := Geometry3D.get_closest_points_between_segments(from, tip, a, b)
				p = cp[0]
				q = cp[1]
			var qh: Vector3 = Geometry3D.get_closest_point_to_segment(hand, a, b)
			if hand.distance_to(qh) < r and hand.distance_to(qh) > 0.001:
				# the hand itself rests on this part of the body: the blade at least does not point into it
				var nh := (hand - qh).normalized()
				if dir.dot(nh) < 0.05:
					dir = (dir + nh * (0.05 - dir.dot(nh))).normalized()
				continue
			var d := p.distance_to(q)
			if d < r:
				var n := (p - q) / d if d > 0.001 else Vector3(0, 0, -1)
				var moved := q + n * (r + 0.01)
				if (moved - hand).length() > 0.05:
					dir = (moved - hand).normalized()
	return dir

## A blade does not pass through the wielder's own shield: its point stays on the side of the board the hand is on.
func _clear_shield(hand: Vector3, dir: Vector3, length: float) -> Vector3:
	var st := Transform3D(shield.transform.basis, shield.transform * _sh_c)
	var n := st.basis.z.normalized()
	var tip := hand + dir * length
	var dh := (hand - st.origin).dot(n)
	var dt := (tip - st.origin).dot(n)
	if absf(dh) < 0.02 or dh * dt > 0.0:
		return dir
	var cross := st.affine_inverse() * hand.lerp(tip, dh / (dh - dt))
	if cross.x * cross.x / (_sh_hw * _sh_hw + 0.017) + cross.y * cross.y / (_sh_hh * _sh_hh + 0.032) > 1.0:
		return dir
	return (tip + n * (signf(dh) * 0.03 - dt) - hand).normalized()

## Tilt a blade just enough that neither its point nor its pommel is under the floor.
func _off_floor(hand: Vector3, dir: Vector3, length: float, pommel: float) -> Vector3:
	var floor_y := 0.02
	if SkinDriver.straight and mode == Mode.GUARD and not combat_steps and _au.is_empty() and mirror > 0.0:
		floor_y = 0.13      # (rig pass, RIGMARK: carried low on the road or in a story scene the point trailed along the ground; it is kept a hand above it)
	var lo := clampf((floor_y - hand.y) / maxf(length, 0.01), -1.0, 1.0)
	var hi := clampf((hand.y - floor_y) / maxf(pommel, 0.01), -1.0, 1.0)
	if dir.y >= lo and dir.y <= hi:
		return dir
	var y := clampf(dir.y, lo, maxf(lo, hi))
	var flat := Vector3(dir.x, 0, dir.z)
	if flat.length() < 0.001:
		flat = Vector3(0, 0, -1)
	return flat.normalized() * sqrt(maxf(1.0 - y * y, 0.0)) + Vector3.UP * y

## Chooses the authored clip for the body in the current state. The sword and shield arms stay on IK
## unless the clip is a whole-body one (falls, hit reactions), so cuts keep the direction that was swiped.
var _clip_w := 0.0
func _pick_clip() -> void:
	var n := ""
	var t := 0.0
	var w := 0.0
	var full := false
	var dtt := _pdt * time_scale
	skin.clip_travel = 1.0
	skin.clip2 = ""
	skin.clip2_mix = 0.0
	skin.clip2_for = ""
	skin.clip2_body = false
	skin.clip2_legs = false
	skin.clip2_mirror = false
	skin.clip2_unyaw = false
	if test_clip != "":
		n = test_clip; t = _clock; w = 1.0; full = true
	elif not use_clips:
		pass
	else:
		match mode:
			Mode.DEAD:
				n = "death"; t = _t; w = 1.0; full = true
				if _death_n != "":
					n = _death_n; t = _t * _death_rate()
					skin.clip_travel = _death_travel
			Mode.HURT:
				n = "hit_chest"; t = _t; w = 0.85; full = true
			Mode.STAGGER:
				n = "stunned"; t = _clock; w = 0.7
			Mode.DODGE:
				if _rolling:
					n = "roll_r" if _dodge_side * mirror > 0.0 else "roll_l"
					full = true
				else:
					n = "step_r" if _dodge_side * mirror > 0.0 else "step_l"
				t = clampf(_t / maxf(_dur, 0.01), 0.0, 1.0) * SkinDriver.clip_length(n); w = 0.95 if _rolling else 0.9
				skin.clip_travel = 0.0      # the duel moves the body; the clip only shapes it
			Mode.WINDUP, Mode.STRIKE, Mode.FOLLOW:
				n = "sword_attack" if _arc_dir.y < -0.7 else ("cut_a" if _arc_dir.x < 0.0 else "cut_b")
				if two_handed:
					# long blades are swung from the hips with the whole body behind them
					n = "cut_c" if absf(_arc_dir.x) > 0.5 else "sword_attack"
				var sig: String = FINISH_CLIP.get(_finish, "")
				if sig != "" and SkinDriver.has_clip(sig):
					n = sig          # a combo's last cut is thrown with its own, larger body movement
				var u := clampf(_t / maxf(_dur, 0.01), 0.0, 1.0)
				var p := u * 0.4 if mode == Mode.WINDUP else (0.4 + u * 0.25 if mode == Mode.STRIKE else 0.65 + u * 0.35)
				t = p * SkinDriver.clip_length(n); w = 0.65
			Mode.GUARD:
				if _walk_amount > 0.01 and not combat_steps:
					n = "walk"; t = _walk_phase / TAU * SkinDriver.clip_length("walk") / WALK_CYCLES; w = _walk_amount
				elif _at_ease() and authored and SkinDriver.has_clip(EASE_CLIP):
					# standing at ease: the free library's relaxed idle under the body (legs, hips, trunk, head), its breathing
					# played small and slow (SkinDriver.idle_motion); the arms stay on the carry at rest
					n = EASE_CLIP; t = _clock; w = EASE_W
					if _rig_on():
						w = _ease_blend(dtt)
				elif combat_steps:
					n = "shield_idle" if has_shield else "sword_idle"
					t = _clock; w = 0.55 * (1.0 - _walk_amount)
					if _stance_on() and authored and SkinDriver.has_clip(str(STANCE.get(au_set(), ""))):
						# the packs' own fighting stance under the guard; the feet are planted and stepped by `_feet_pass`
						n = STANCE[au_set()]; w = 0.85
	if n == "" or not SkinDriver.has_clip(n):
		w = 0.0
	elif n != skin.clip:
		if _rig_on() and not full and not skin.clip_full and skin.clip_w > 0.05 and _au_state == "" and SkinDriver.has_clip(skin.clip):
			# (rig pass) one body clip to another: the old one keeps playing and gives way to the new over a third of a
			# second, instead of the weight dropping to nothing and the pose dipping through the procedural one
			_pc_prev = skin.clip
			_pc_prev_t = skin.clip_t
			_pc_mix = 1.0
		else:
			_clip_w = 0.0 if skin.clip_w > 0.3 and not full else _clip_w * 0.5      # change of clip: fade the new one in
	if _pc_mix > 0.0:
		_pc_mix = maxf(0.0, _pc_mix - dtt / 0.33)
		_pc_prev_t += dtt
		if w > 0.0 and not full and skin.clip2 == "" and _pc_prev != n:
			skin.clip2 = _pc_prev
			skin.clip2_t = _pc_prev_t
			skin.clip2_mix = smoothstep(0.0, 1.0, _pc_mix)
			skin.clip2_for = n
	if w > 0.0:
		skin.clip = n
		skin.clip_t = t
		skin.clip_full = full
	_clip_w = lerpf(_clip_w, w, 1.0 - exp(-dtt * (22.0 if full else 12.0))) if dtt > 0.0 else _clip_w
	skin.clip_w = _clip_w if test_clip == "" else 1.0

func _basis_y(y: Vector3, ref: Vector3) -> Basis:
	y = y.normalized()
	var x := y.cross(ref)
	if x.length_squared() < 0.0001:
		x = y.cross(Vector3.RIGHT)
	x = x.normalized()
	return Basis(x, y, x.cross(y))

func _ik(a: Vector3, b: Vector3, la: float, lb: float, pole: Vector3) -> Vector3:
	var d := b - a
	var dist := clampf(d.length(), 0.02, la + lb - 0.001)
	var n := d.normalized()
	var x := (la * la - lb * lb + dist * dist) / (2.0 * dist)
	var h := sqrt(maxf(la * la - x * x, 0.0))
	var perp := (pole - n * pole.dot(n)).normalized()
	return a + n * x + perp * h

func _arm(side: String, shoulder: Vector3, hand: Vector3, pole: Vector3) -> void:
	var elbow := _ik(shoulder, hand, UPPER * arm_scale, FORE * arm_scale, pole)
	seg["upper_" + side].transform = Transform3D(_basis_y(elbow - shoulder, Vector3.FORWARD), shoulder)
	seg["fore_" + side].transform = Transform3D(_basis_y(hand - elbow, Vector3.FORWARD), elbow)

func _leg(side: String, hip: Vector3, foot: Vector3) -> void:
	var ankle := foot + Vector3(0, 0.08, 0)
	var total := THIGH + SHIN - 0.01
	if (ankle - hip).length() > total:
		ankle = hip + (ankle - hip).normalized() * total
	_ankle[side] = ankle
	var knee := _ik(hip, ankle, THIGH, SHIN, Vector3(0.15 if side == "r" else -0.15, 0.1, -1))
	seg["thigh_" + side].transform = Transform3D(_basis_y(knee - hip, Vector3.RIGHT), hip)
	seg["shin_" + side].transform = Transform3D(_basis_y(ankle - knee, Vector3.RIGHT), knee)
	seg["foot_" + side].position = Vector3(ankle.x, foot.y, ankle.z)
	seg["foot_" + side].rotation.y = 0.25 if side == "r" else -0.25

## A thin camera-facing ribbon along the path of the blade's tip (and a fainter one at 70% of its
## length), built from the last TRAIL_LIFE seconds of samples. Only fed while a cut or thrust is live;
## what is left ages out, so nothing remains ~0.12 s after the swing ends.
const TRAIL_LIFE := 0.12
func _update_trail() -> void:
	if trail_mesh == null:
		return
	if is_striking():
		var gt := weapon_r.global_transform
		_trail_pts.push_front([_clock, gt * Vector3(0, weapon_len, 0), gt * Vector3(0, weapon_len * 0.7, 0)])
	while not _trail_pts.is_empty() and (_clock - float(_trail_pts[-1][0]) > TRAIL_LIFE or _trail_pts.size() > 24):
		_trail_pts.pop_back()
	trail_mesh.clear_surfaces()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if _trail_pts.size() < 2 or cam == null:
		return
	var heavy := two_handed or scale.x > 1.3
	var col := Color(0.82, 0.87, 0.94)
	if mat_blade.emission_enabled:
		col = col.lerp(mat_blade.emission, 0.6)
	var width := (0.08 if heavy else 0.055) * scale.x
	var strength := 0.7 if heavy else 0.55
	var near := 0.009
	if owned and feel and mirror > 0.0:
		# (the knight's own cut: twice as broad and brighter. A thin dark sword over pale paving read as a needle, and
		# its stroke as nothing at all: feel pass 8)
		width *= 2.2
		strength = 0.9
		near = 0.02
	var eye := cam.global_position
	var n := _trail_pts.size()
	for lane in 2:      # 0: the tip, 1: the 70% point (thinner and fainter)
		var w0 := width * (1.0 if lane == 0 else 0.5)
		var a0 := strength * (1.0 if lane == 0 else 0.4)
		trail_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var prev: Vector3 = _trail_pts[0][1 + lane]
		var side := Vector3.ZERO
		for i in n - 1:
			var p0: Vector3 = _trail_pts[maxi(i - 1, 0)][1 + lane]
			var p1: Vector3 = _trail_pts[i][1 + lane]
			var p2: Vector3 = _trail_pts[i + 1][1 + lane]
			var p3: Vector3 = _trail_pts[mini(i + 2, n - 1)][1 + lane]
			var t1: float = _trail_pts[i][0]
			var t2: float = _trail_pts[i + 1][0]
			for k in (4 if i == n - 2 else 3):
				var f := k / 3.0
				# Catmull-Rom between samples, so a 30 fps arc is still a curve
				var p := 0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f)
				var u := clampf((_clock - lerpf(t1, t2, f)) / TRAIL_LIFE, 0.0, 1.0)
				var tan := p - prev if (i > 0 or k > 0) else p2 - p1
				var s := tan.cross(eye - p)
				if s.length_squared() > 1e-10:
					side = s.normalized()
				# a few centimetres at most, and never a broad band when the blade passes close to the camera
				var w := minf(w0, eye.distance_to(p) * near) * (1.0 - u) * 0.5
				# the faster the edge travels, the thinner the light is spread
				var a := a0 * (1.0 - u) * (1.0 - u) * clampf(10.0 * maxf(t1 - t2, 0.001) / maxf(p1.distance_to(p2), 0.001), 0.3, 1.0)
				trail_mesh.surface_set_color(Color(col.r, col.g, col.b, a))
				trail_mesh.surface_set_uv(Vector2(0, u))
				trail_mesh.surface_add_vertex(p - side * w)
				trail_mesh.surface_set_uv(Vector2(1, u))
				trail_mesh.surface_add_vertex(p + side * w)
				prev = p
		trail_mesh.surface_end()

func _update_cape(dt: float) -> void:
	if cape_mesh == null:
		return
	var s := scale.x
	var gt := chest.global_transform
	var back := gt.basis.z.normalized()
	var w := (0.2 * bulk) * s
	var top := gt * Vector3(0, 0.3, 0.1)
	var segs := 6
	var seglen := 0.2 * s
	if _cape_pts.size() != segs + 1:
		_cape_pts.clear()
		for i in segs + 1:
			_cape_pts.append(top + Vector3.DOWN * seglen * i)
	_cape_pts[0] = top
	for i in range(1, segs + 1):
		var sway := Vector3(sin(_clock * 1.3 + i * 0.7) * 0.02, 0, cos(_clock * 0.9 + i) * 0.015) * s * i
		var want: Vector3 = _cape_pts[i - 1] + (Vector3.DOWN * 0.93 + back * 0.36).normalized() * seglen + sway
		_cape_pts[i] = _cape_pts[i].lerp(want, 1.0 - exp(-dt * (16.0 - i * 1.6)))
		var d: Vector3 = _cape_pts[i] - _cape_pts[i - 1]
		_cape_pts[i] = _cape_pts[i - 1] + d.normalized() * seglen
		_cape_pts[i].y = maxf(_cape_pts[i].y, global_position.y + 0.03)
	var right := gt.basis.x.normalized()
	cape_mesh.clear_surfaces()
	cape_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in segs + 1:
		var ww := w * (1.0 + 0.1 * i)
		# ragged hem
		var hem := 0.06 * s if i == segs else 0.0
		cape_mesh.surface_set_normal(back)
		cape_mesh.surface_add_vertex(_cape_pts[i] - right * ww + Vector3.DOWN * hem)
		cape_mesh.surface_set_normal(back)
		cape_mesh.surface_add_vertex(_cape_pts[i] + right * ww)
	cape_mesh.surface_end()


# ================================================================ authored attacks
## Cuts, thrusts and foes' blows are played from the bought whole-body clips (`ss_` sword and shield, `th_` two-handed,
## `dw_` dual) instead of the procedural sword arm. The state machine above still runs underneath and owns the timing
## (which is the rule simulation's): the clip is time-warped so that its own contact frame falls on the hit instant,
## its long wind-up is cut away, and a small roll of the sword arm makes the blade travel the way that was swiped.
## `--noauthored` (or `FighterRig.authored = false`) plays the old procedural arm, for comparison.
static var authored: bool = not OS.get_cmdline_user_args().has("--noauthored")
static var _au_meta := {}

## Combat timing pass (docs/ANIMATION_AUDIT.md, section 9). Off (Phone Test 03's default, owner 2026-11-30 A7): the
## timing as it was: a foe's warning held on four frames of clip and its blow stretched over the rules' swing, the
## knight's cut entered at the blow. On (Settings > In testing > Revised combat timing, or `--newtiming`; `--oldtiming`
## forces it off) a foe's attack is led by its clip: the authored wind-up from its start at the clip's pace, the
## authored blow, landing on the rules' hit; the knight's cut enters the clip late in its wind-up at the clip's pace
## and keeps the authored recovery. `Game.apply_settings` sets it, with `Db.set_timing`.
static var led: bool = OS.get_cmdline_user_args().has("--newtiming") and not OS.get_cmdline_user_args().has("--oldtiming")
const LED_FAST := 1.25        # the most a clip is hurried to fit a warning shorter than its own wind-up
const LED_SLOW := 0.8         # and the least a wind-up is slowed to fill a longer one
const LED_COIL := 2.2         # radians a foe's chest may coil away from the opponent inside a wind-up that is played whole
const LED_SETTLE := 0.1       # seconds of clip at the top of a wind-up that a longer warning is spent settling through
const LED_IN := 0.2           # seconds of clip before contact that the knight's cut is entered at (its late wind-up)

const AU_STEP := 0.2          # metres the player's step into a cut has carried the body forward by the hit
const AU_STEP_FOE := 0.05
const AU_ROLL_MAX := 1.0     # radians the sword arm may be rolled to put a clip's cut on the swiped line
const AU_IN := 0.09           # seconds a player's cut takes to come in from the pose before it
const AU_IN_FOE := 0.2
const AU_AIM_Y := 1.3         # metres above the floor a foe's blow is aimed through (the knight's chest)
const AU_PITCH_PIVOT := 1.1   # body-space height a foe bows about (the lower spine)
const AU_PITCH_MAX := 0.6     # radians a fighter may bow into a blow
const AU_PITCH_MIN := -0.2    # and straighten up for a taller opponent
const BOW_TRUNK := 0.75       # radians the knight's trunk, hips to neck, is bowed in a cut at most, the clip's own pitch counted (43 degrees)
const BOW_SHARE := 0.6        # share of a bow about the lower spine that shows in the line from hips to neck
const BOW_STRAIGHT := 0.35    # radians a clip bowed past that is straightened at the spine
var _clear_q := Quaternion.IDENTITY      # the turn a foe's own-body clearances last gave its blade
var _dir_r_unstood := Vector3.ZERO      # a foe's blade this frame before it was stood out of the knight's way
const CLEAR_RATE := 6.0       # rad/s that turn may change by
const CLEAR_OWN := 10.0       # and the knight's own
var _xf_axis := Vector3.ZERO  # the way round the knight's blade is going in this change of pose
static var old_clear: bool = OS.get_cmdline_user_args().has("--oldclear")      # (dev: the knight's clearances unlimited and changes of pose by the shortest way, feel pass 11's, to compare)
var _pin_out := 1.0           # 0..1 over CLASH_IN after a foe's pin is let go
var _pin_out_hand := Vector3.ZERO
var _pin_out_blade := Vector3.UP
const AU_REACH_MAX := 0.4     # metres (per scale) a cut's hands may be carried past the clip toward the body it meets
const AU_REACH_DROP := 0.25   # metres (per scale) of that the hands may be lowered or raised: a giant's forward thigh is below a cut at the knight's shoulder
const AU_REACH_BITE := 0.05   # metres inside the body's surface the reached blade is aimed

## The height (this fighter's own body units) a blow is aimed through: the opponent's chest, or a man's.
func _aim_height() -> float:
	var caps := _targets()
	if caps.size() >= 2:
		var c: Array = caps[caps.size() - 2]      # (the trunk: `hit_caps` ends with trunk and head, after any guard)
		return (lerpf((c[0] as Vector3).y, (c[1] as Vector3).y, 0.6) - global_position.y) / maxf(scale.x, 0.5)
	return AU_AIM_Y / maxf(scale.x, 0.5)
## The part of the time to contact over which the knight's clip-led cut comes in from the pose before it (feel pass: a
## 4-frame change of pose into the clip's fully wound-up pose whipped the blade 1.2-1.6 m in one frame, behind the
## shoulder and back, on every cut; blended over most of the stroke the wind-up is a shallower arc into the same contact)
static var au_in_led := 0.8
const AU_OUT := 0.22

## clip, index into its `hits` (clip_meta.json), options: arm_l 0 keeps the shield arm on its own guard, roll false
## leaves the clip's own line. Swipe names are in the fighter's own frame (a foe facing the camera swaps left and right).
const AU_CUTS := {
	"ss": {
		"R": ["ss_cut_r_high", 0], "L": ["ss_cut_l", 0], "D": ["ss_cut_d", 0], "DL": ["ss_cut_dl", 0], "DR": ["ss_cut_dr2", 0],
		"U": ["th_cut_u", 0, {"arm_l": 0.0}], "UL": ["th_cut_u", 0, {"arm_l": 0.0}], "UR": ["ss_cut_r_high", 0],
		"thrust": ["ss_thrust2", 0]},
	"th": {
		"R": ["th_cut_r2", 0], "L": ["th_cut_l", 0], "D": ["th_cut_d", 0], "DL": ["th_cut_l", 0], "DR": ["th_cut_dr", 0],
		"U": ["th_cut_u", 0], "UL": ["th_cut_u", 0], "UR": [["th_cut_u", 0], ["th_cut_r2", 0]], "thrust": ["th_combo_thrust", 2]},
	"dw": {
		"R": ["dw_cut_r", 0], "L": ["dw_double", 0], "D": ["dw_cut_dr", 0], "DL": ["dw_cut_dl", 0], "DR": ["dw_cross", 2],
		"U": ["th_cut_u", 0], "UL": ["th_cut_u", 0], "UR": ["dw_cut_r", 0], "thrust": ["dw_flurry", 0]},
}

## More clips a foe may throw for a swipe (clip-led timing only): of these and the one in `AU_CUTS`, the one whose own
## wind-up is nearest the warning the rules give is played, so a long warning gets a long wind-up instead of a held pose.
## More clips the knight may cut with for a swipe (clip-led timing only): of these and the one in `AU_CUTS`, the one
## that needs the least roll at the shoulder to lie on the swiped line is played.
const AU_NEAR := {
	# (tried and no nearer, or with no usable entry: `th_cut_ur` for UR, `ss_cut_dr` for DR, `ss_c8_3` and `ss_fin_cleave` for DL)
	"ss": {"D": [["th_cut_d", 0, {"arm_l": 0.0}]]},
}
const AU_RE := {"th_wind_l": ["th_cut_l", 0.44]}      # clip -> [the clip whose `_re` reaction pairs with its cut, that clip's contact time]
const AU_FOE := {
	"ss": {"R": [["ss_cut_r2", 0]]},
	"th": {"L": [["th_wind_l", 0, {"follow": 0.07}]]},
}

static func clip_meta(n: String) -> Dictionary:
	if _au_meta.is_empty():
		var v = JSON.parse_string(FileAccess.get_file_as_string("res://assets/anim/clip_meta.json"))
		_au_meta = v.get("clips", {}) if v is Dictionary else {"_": {}}
	return _au_meta.get(n, {})

## Which of the packs' sets this fighter's weapon is swung with ("" none: claws stay procedural).
func au_set() -> String:
	var w := str(cfg.get("weapon", "sword"))
	if w == "claws":
		return ""
	return "th" if two_handed else ("dw" if dual else "ss")

var _au := {}                 # the authored attack in progress (empty: none)
var _au_t := 0.0              # seconds since it began
var _au_state := ""           # what the authored layer is showing: "", "cut"
var _xf_dir_r := Vector3.UP
var _xf_dir_l := Vector3.UP
var _last_dir_r := Vector3.UP
var _stand_w := 0.0           # how far a foe's blade is stood up out of the knight's body (0: where its pose puts it)
const TIP_SPEED_MAX := 50.0   # m/s (per scale) the point of a blade may move by turning about the hand
const WIND_TIP_MAX := 18.0    # m/s the knight's point in the rise before a cut
const GUARD_TIP_MAX := 18.0   # m/s (per scale): and the knight's on its way back to guard
var _last_dir_l := Vector3.UP

func _au_label() -> String:
	var a := atan2(_arc_dir.y, _arc_dir.x)
	return ["R", "UR", "U", "UL", "L", "DL", "D", "DR"][posmod(int(round(a / (PI / 4.0))), 8)]

## The clip for a swipe: [clip, hit index, options] or [] to stay procedural.
func _au_pick(label: String, finish_kind: String) -> Array:
	var tbl: Dictionary = AU_CUTS.get(au_set(), {})
	var spec: Array = tbl.get(label, [])
	if mirror < 0.0 or combo_book.is_empty() or _au_hist.size() < 2:
		return spec
	# a known combo in progress: from its second cut on, each cut is the one written for that place in that combo
	var rows_for: Dictionary = AU_COMBOS.get(au_set(), {})
	var top := 0
	for c: Dictionary in combo_book:
		var rows: Array = rows_for.get(str(c.id), [])
		var seq: Array = c.seq
		for k in range(mini(seq.size(), _au_hist.size()), 1, -1):
			if _au_hist.slice(_au_hist.size() - k) == seq.slice(0, k):
				# the combo this cut completes (the duel names its kind) outranks a longer one merely begun
				var score := k + (100 if k == seq.size() and finish_kind != "" and str(c.kind) == finish_kind else 0)
				if score > top and k - 1 < rows.size() and rows[k - 1] != null:
					top = score
					spec = rows[k - 1]
				break
	return spec

func _xfade(dur: float) -> void:
	# A change begun after this frame's pose was already taken (a clash pins the guard to the contact, then the foe's
	# counter starts in the same frame) eases from the blade and skeleton as last drawn, not from the pose taken
	# mid-frame that was never shown: that jumped the Colossus' hand 0.6 m at the counter's first frame (CF24).
	var mid := owned and polish and feel and _pdt_frame == Engine.get_process_frames()
	_xf_dir_r = _drawn_dir_r if mid else _last_dir_r
	var unstood := _drawn_unstood if mid else _dir_r_unstood
	if owned and mirror < 0.0 and polish and feel and _stand_w > 0.0 and unstood != Vector3.ZERO:
		# (from the blade as the pose had it before it was stood out of the knight's way: the stand is still applied on
		# top, so starting from the stood blade lifted it twice, 0.29 m in a frame on the way back to guard, CF21)
		_xf_dir_r = unstood
	var raw := _drawn_raw_r if mid else _raw_r
	if owned and mirror < 0.0 and polish and feel and mode != Mode.DEAD and raw != Vector3.ZERO:
		# (and before its own clearances: those are turned on top at no more than CLEAR_RATE, from the turn they gave
		# the frame before, so starting from the cleared blade turned it by them twice, 0.45 m at the Colossus' change
		# from a hit back to guard, CF24)
		_xf_dir_r = raw
	_xf_dir_l = _drawn_dir_l if mid else _last_dir_l
	_xf_axis = Vector3.ZERO
	if owned and polish and feel and mirror > 0.0:
		_clear_q = Quaternion.IDENTITY      # (the knight's change of pose starts from his blade as cleared: nothing is owed on top of it)
	skin.crossfade(dur)

## `strike_from` and `hit_at`: seconds from now at which the blade starts into the blow and at which it lands.
func _au_begin(label: String, strike_from: float, hit_at: float, finish: String) -> void:
	_au_stop()
	if not authored or skin == null or not skin.ok or test_clip != "" or not use_clips:
		return
	var pick := _au_pick(label, finish)
	if pick.is_empty():
		return
	# (several clips may be offered for one swipe: the one whose blade ends nearest the swiped line is played)
	var best := {}
	var cands: Array = pick if pick[0] is Array else [pick]
	var foe_led := led and mirror < 0.0 and strike_from > 0.05 and polish
	# (a combo's own cut, written for its place in the combo, is not second-guessed)
	var near: bool = led and polish and mirror > 0.0 and finish == "" and pick == (AU_CUTS.get(au_set(), {}) as Dictionary).get(label, [])
	if foe_led:
		cands = cands + (AU_FOE.get(au_set(), {}).get(label, []) as Array)
	elif near:
		cands = cands + (AU_NEAR.get(au_set(), {}).get(label, []) as Array)
	for cand: Array in cands:
		_au_build(cand, label, strike_from, hit_at)
		if _au.is_empty():
			continue
		if foe_led:
			# (the warning left over after the clip's own wind-up, or twice what the clip had to be cut short by)
			var spare: float = hit_at - float(_au.full) / led_pace()
			_au.fit = spare if spare >= 0.0 else -2.5 * spare
			if best.is_empty() or float(_au.fit) < float(best.fit) - 0.05:
				best = _au
		elif near:
			_au.fit = float(_au.err) + absf(float(_au.roll))
			if best.is_empty() or float(_au.fit) < float(best.fit) - 0.1:
				best = _au
		elif best.is_empty() or float(_au.err) < float(best.err) - 0.12:
			best = _au
	_au = best
	if _au.is_empty():
		return
	_au_t = 0.0
	_au_state = "cut"
	if _au.get("led", false):
		_xfade(clampf(float(_au.wu) * 0.6, 0.12, 0.3))      # (into a clip that is already moving through its wind-up)
	elif mirror < 0.0 and strike_from > 0.05 and polish:
		_xfade(_au_gather(strike_from))      # (the whole gather is the change of pose: nothing is snapped into)
	elif led and polish and feel and mirror > 0.0 and strike_from <= 0.05:
		_xfade(float(_au.hit) * au_in_led)
	else:
		_xfade(minf(AU_IN, float(_au.hit) * 0.45) if strike_from <= 0.05 else minf(AU_IN_FOE, strike_from * 0.5))

func _au_build(spec: Array, label: String, strike_from: float, hit_at: float) -> void:
	_au = {}
	if not SkinDriver.has_clip(str(spec[0])):
		return
	var m := clip_meta(str(spec[0]))
	var hits: Array = m.get("hits", [])
	if int(spec[1]) >= hits.size():
		return
	var opt: Dictionary = spec[2] if spec.size() > 2 else {}
	skin.roll_chest = two_handed and mirror < 0.0 and polish      # (a foe's two-handed cut is turned with both arms)
	var h: Dictionary = hits[int(spec[1])]
	var tc := float(h.contact)
	var ts := minf(float(h.start), tc - 0.1)
	if opt.has("start"):
		ts = float(opt.start)
	ts = maxf(ts, 0.0)
	var te := maxf(float(h.end), tc + 0.05)
	if not opt.has("contact"):
		tc = au_contact(str(spec[0]), ts, te)
	else:
		tc = float(opt.contact)
	ts = minf(ts, tc - 0.08)
	# what follows the cut: its own recovery, but never the next cut of a chain
	var t_out := float(m.get("length", te))
	if int(spec[1]) + 1 < hits.size():
		t_out = minf(t_out, float(hits[int(spec[1]) + 1].start) - 0.05)
	t_out = clampf(te + (0.9 if (led and polish and mirror > 0.0) else 0.5), te, maxf(t_out, te))
	var n := str(spec[0])
	# the packs are showy: what follows a cut is played only until the fighter would turn side-on to the opponent,
	# and a foe's warning pose reaches back into the clip's own wind-up only as far as the chest still faces forward
	var tq := tc
	while tq < t_out:
		tq += 0.033
		# (nor on to where the hand comes back beside the wielder's own neck with the blade over the shoulder)
		if absf(_au_yaw(n, tq)) > AU_YAW_MAX or (tq > tc + 0.1 and (skin.clip_hand(n, tq).p as Vector3).distance_to(Vector3(0, 1.58, 0.0)) < 0.36):
			t_out = maxf(tc + 0.03, tq - 0.033)
			break
	if mirror < 0.0 and strike_from > 0.05 and polish:
		# a foe's follow-through is held as its spent pose, then eased back to guard: it ends while the blade is still in
		# front of the body and the chest no more than ~55 deg from the opponent (the packs' recoveries swing the blade
		# round behind the back, which then had to come back past the body to the guard in one stroke)
		var tq2 := tc + 0.033
		while tq2 < t_out:
			var hd2: Dictionary = skin.clip_hand(n, tq2)
			var tip2: Vector3 = hd2.p + hd2.axis * weapon_len
			if absf(_au_yaw(n, tq2)) > 0.95 or tip2.z > -0.15:
				t_out = maxf(tc + 0.03, tq2 - 0.033)
				break
			tq2 += 0.033
	if opt.has("follow"):
		t_out = minf(t_out, tc + float(opt.follow))      # (a cut taken out of a chain: not on into the next cut's wind-up)
	te = minf(te, t_out)
	# the wound-up pose: the moment before the cut at which the blade is furthest back along the line it will travel
	# (high for a falling cut, out to the left for a cut to the right). A foe holds it for the whole warning; the
	# player's cut starts just before it.
	var want := Vector3(0, 0, -1) if label == "thrust" else Vector3(_arc_dir.x, _arc_dir.y, 0)
	var apex := ts
	var least := 1e9
	tq = tc - 0.06
	while tq >= maxf(0.0, minf(ts, tc - 0.3) - 0.2):
		var hd: Dictionary = skin.clip_hand(n, tq)
		var c: Vector3 = hd.get("chest", Vector3(0, 0, -1))
		var sc: float = (hd.p + hd.axis * weapon_len * 0.8 - Vector3(0, 1.4, 0)).dot(want)
		if absf(atan2(c.x, -c.z)) < 1.75 and sc < least - 0.03:
			least = sc
			apex = tq
		tq -= 1.0 / 30.0
	var pre := apex
	if strike_from > 0.05:
		ts = apex
		# (a foe comes into its wound-up pose by an eased change of pose from wherever it stood, not by racing through the
		# clip's own wind-up, which on the packs' chain stages whips the blade round behind the head first)
		var foe_led := led and mirror < 0.0 and polish
		while pre > maxf(0.0, apex - (9.0 if foe_led else (AU_PRE_FOE if mirror < 0.0 else 0.3))) and absf(_au_yaw(n, pre - 0.033)) < AU_YAW_MAX:
			pre -= 0.033
		pre = maxf(pre, 0.0)
		if foe_led and pre > 0.0 and absf(_au_yaw(n, 0.0)) < AU_YAW_MAX:
			# a wind-up that coils the chest well away and comes back is the animator's anticipation, and is kept whole
			# when it starts facing the opponent and never shows its back
			var worst := 0.0
			var tq3 := 0.0
			while tq3 < apex:
				worst = maxf(worst, absf(_au_yaw(n, tq3)))
				tq3 += 0.033
			if worst < LED_COIL:
				pre = 0.0
	elif led and polish:
		# the knight's cut: entered late in the clip's own wind-up, and run to contact at one pace (the clip's own, or as
		# near it as the swipe's time allows), instead of two frames of clip slowed to fill the time
		ts = maxf(clampf(tc - LED_IN, apex - 0.1, apex), 0.0)
		while ts < apex and absf(_au_yaw(n, ts)) > AU_YAW_MAX:
			ts += 0.033
		pre = ts
	else:
		ts = clampf(apex - 0.1, minf(ts, apex), apex)
	_au = {"clip": n, "ts": ts, "tc": tc, "te": te, "t_out": t_out, "pre": pre, "led": false, "full": tc - pre,
		"next": float(hits[int(spec[1]) + 1].start) if int(spec[1]) + 1 < hits.size() else 99.0,
		"from": strike_from, "hit": maxf(hit_at, strike_from + 0.02), "roll": 0.0, "freeze": -1.0, "arm_l": float(opt.get("arm_l", 1.0)),
		"reach": 1.0, "travel": 1.0 if float(m.get("hip_travel", 0.0)) < 0.8 else 0.0, "label": label, "linger": float(opt.get("linger", 0.0)), "err": 0.0}
	if led and mirror < 0.0 and strike_from > 0.05 and polish:
		_au_lead(hit_at)
	if label != "thrust" and opt.get("roll", true):
		# the line the blade tip travels across the hit, as it will be seen: over the last frames before the hit instant
		# (the trunk's own turn carries the blade too, so the roll is found in a few steps, not in one)
		var roll := 0.0
		for i in 5:
			var a0: Dictionary = skin.clip_hand(n, _au_time(float(_au.hit) - 0.07), "Right", roll)
			var a1: Dictionary = skin.clip_hand(n, _au_time(float(_au.hit) + 0.035), "Right", roll)
			var v: Vector3 = (a1.p + a1.axis * weapon_len) - (a0.p + a0.axis * weapon_len)
			var v2 := Vector2(v.x, v.y)
			if v2.length() < 0.04:
				break
			_au.err = absf(v2.angle_to(Vector2(_arc_dir.x, _arc_dir.y)))
			if i == 4:
				break
			roll = clampf(roll + v2.angle_to(Vector2(_arc_dir.x, _arc_dir.y)) * 0.85, -AU_ROLL_MAX, AU_ROLL_MAX)
		_au.roll = roll if absf(roll) >= 0.07 else 0.0
	var hc: Dictionary = skin.clip_hand(n, tc, "Right", float(_au.roll))
	_au.reach = -(hc.p.z + hc.axis.z * weapon_len * 0.8)
	_au.pitch = 0.0
	if owned and polish and feel and label != "thrust" and ((mirror < 0.0 and strike_from > 0.05) or (mirror > 0.0 and led)):
		# a clip cuts at its wielder's own shoulder height, which on a big foe is over the knight's head (and a high cut
		# of the knight's over a man's): the fighter bows into the blow until the blade at contact comes through the
		# opponent's chest (feel pass 3, CF13: the rules scored the Sentinel's and the Colossus' sweeps as hits with the
		# point 2.4-2.9 m up, and the knight's high cuts landed with the point 2 m up, over the Hollow Soldier's head)
		var pc: Vector3 = hc.p + hc.axis * weapon_len * 0.8
		var d := maxf(Vector2(pc.x, pc.z).length(), 0.3)
		var aim_y := _aim_height()
		_au.pitch = clampf(atan2(pc.y - AU_PITCH_PIVOT, d) - atan2(aim_y - AU_PITCH_PIVOT, d), AU_PITCH_MIN, AU_PITCH_MAX)
		if mirror > 0.0:
			# (the knight's trunk, hips to neck, is bowed no further than BOW_TRUNK in all, the clip's own pitch counted: a
			# clip that bows 45 degrees by itself is not bowed 25 more at a man-sized foe's chest, and one bowed past it
			# is straightened at the spine; the hands come down to the body instead, `_au_reach`. The greatsword's cuts
			# stood at 56-64 degrees on the Soldier and the Banneret: CF37, feel pass 9)
			var own := 0.0
			for dtc: float in [-0.2, -0.1, 0.0, 0.1]:
				var hd: Dictionary = skin.clip_hand(n, clampf(tc + dtc, ts, te), "Right", float(_au.roll))
				if hd.has("trunk"):
					own = maxf(own, atan2(-(hd.trunk as Vector3).z, (hd.trunk as Vector3).y))
			_au.pitch = maxf(minf(float(_au.pitch), (BOW_TRUNK - own) / BOW_SHARE), minf(float(_au.pitch), -BOW_STRAIGHT))
		if mirror > 0.0:
			# where the blade meets at contact, as drawn (bowed): the hands are carried from there to the body (`_au_reach`)
			var bow := Basis(Vector3.RIGHT, -float(_au.pitch))
			var piv := Vector3(0, AU_PITCH_PIVOT, 0)
			_au.pc = piv + bow * (pc - piv)
			_au.pa = piv + bow * (hc.p - piv)
	elif owned and polish and feel and label != "thrust" and mirror > 0.0:
		# (a cut not led by the duel, such as one buffered through a sidestep, is not bowed, but still reaches)
		_au.pc = hc.p + hc.axis * weapon_len * 0.8
		_au.pa = hc.p

## A foe's warning, in three parts: it gathers into its wind-up (`_au_gather` seconds, an eased change of pose), keeps
## drawing back slowly while it waits, then coils the last of the way (`_au_coil` seconds) before the blow, so the pose
## is never a statue and the release is anticipated. The blow is slow-in, fast at contact (heavier the bigger the foe);
## after the hit the clip follows through and decelerates into the end of its own recovery instead of stopping dead.
var _spent_side := 1.0        # which side a spent foe's long blade is let down to: the side its blow finished on
const AU_PRE_FOE := 0.12      # seconds of a clip's own wind-up a foe plays before its wound-up pose
const AU_OUT_FOE := 0.34      # seconds a foe takes from the end of its follow-through back into guard (more for a giant)

## The pace a foe's clips are played at: a man's for a man, slower for a giant by the square root of its size (the
## time a longer limb takes to swing), never below 0.72.
func led_pace() -> float:
	return clampf(1.0 / sqrt(maxf(scale.x, 1.0)), 0.72, 1.0)

## Clip-led timing of a foe's attack that must land `w` seconds from now. The clip's own wind-up is played from its
## first usable frame (`pre`) at the foe's pace and its blow (`ts` to `tc`) at the same pace, ending on the hit. A
## warning longer than that slows the clip to no less than `LED_SLOW` of the pace and spends the rest at the top of the
## wind-up (the last `LED_SETTLE` of it, slowly); a shorter one hurries the clip by up to `LED_FAST` and, past that,
## joins the wind-up later.
func _au_lead(w: float) -> void:
	var pace := led_pace()
	var pre := float(_au.pre)
	var ts := float(_au.ts)
	var tc := float(_au.tc)
	# one speed for the wind-up and the blow: the foe's pace, eased or hurried a little toward the warning's length
	var rate := clampf((tc - pre) / maxf(w, 0.05), pace * LED_SLOW, pace * LED_FAST)
	if (tc - pre) / rate > w + 0.001:
		pre = tc - w * rate          # (still too long: the wind-up is joined part-way)
		ts = maxf(ts, pre)
	var settle := minf(LED_SETTLE, (ts - pre) * 0.4)
	_au.pre = pre
	_au.ts = ts
	_au.led = true
	_au.rate = rate
	_au.wrate = rate
	_au.settle = settle
	_au.wu = (ts - settle - pre) / rate                    # seconds the wind-up proper takes
	_au.from = maxf(w - (tc - ts) / rate, float(_au.wu))   # when the blow starts
	_au.hit = maxf(w, float(_au.from) + 0.02)

func _au_time_led(tau: float) -> float:
	var rate := float(_au.rate)
	var pre := float(_au.pre)
	var ts := float(_au.ts)
	var tc := float(_au.tc)
	var from := float(_au.from)
	var hit := float(_au.hit)
	var wu := float(_au.wu)
	if tau < wu:
		return pre + tau * float(_au.wrate)
	if tau < from:
		return lerpf(ts - float(_au.settle), ts, smoothstep(0.0, 1.0, (tau - wu) / maxf(from - wu, 0.001)))
	if tau < hit:
		return lerpf(ts, tc, (tau - from) / maxf(hit - from, 0.001))
	# the follow-through leaves contact at the clip's pace and slows to rest at the end of what is played
	var span := maxf(float(_au.t_out) - tc, 0.0)
	var v := clampf((tau - hit) / _au_follow(), 0.0, 1.0)
	return tc + span * (1.0 - (1.0 - v) * (1.0 - v))

func _au_gather(from: float) -> float:
	return clampf(from * 0.5, 0.22, 0.42 + 0.18 * _mass())

func _au_coil(from: float) -> float:
	return clampf(minf(0.2 + 0.16 * _mass(), from - _au_gather(from)), 0.0, 1.0)

func _au_time_foe(tau: float) -> float:
	var from := float(_au.from)
	var hit := float(_au.hit)
	var pre := float(_au.pre)
	var ts := float(_au.ts)
	var tc := float(_au.tc)
	if tau < from:
		var g := _au_gather(from)
		var a := _au_coil(from)
		var mid := lerpf(pre, ts, 0.55)
		var mid2 := lerpf(pre, ts, 0.72)
		if tau < g:
			return lerpf(pre, mid, smoothstep(0.0, 1.0, tau / g))
		if tau < from - a:
			return lerpf(mid, mid2, smoothstep(0.0, 1.0, (tau - g) / maxf(from - a - g, 0.001)))
		return lerpf(mid2, ts, smoothstep(0.0, 1.0, (tau - (from - a)) / maxf(a, 0.001)))
	var k := 1.5 + 0.6 * _mass()
	if tau < hit:
		return lerpf(ts, tc, pow((tau - from) / maxf(hit - from, 0.001), k))
	# the follow-through leaves contact at the blow's own speed and slows to rest at the end of what is played
	var t_out := float(_au.t_out)
	var pace := k * (tc - ts) / maxf(hit - from, 0.001)
	var span := maxf(t_out - tc, 0.0)
	var dur := clampf(2.0 * span / maxf(pace, 0.01), 0.25, 0.45 + 0.25 * _mass())
	var v := clampf((tau - hit) / dur, 0.0, 1.0)
	return tc + span * (1.0 - (1.0 - v) * (1.0 - v))

## Seconds a foe's follow-through takes from the hit to rest (as `_au_time_foe` plays it).
func _au_follow() -> float:
	if _au.get("led", false):
		return clampf(2.0 * maxf(float(_au.t_out) - float(_au.tc), 0.0) / float(_au.rate), 0.25, 1.1)
	var k := 1.5 + 0.6 * _mass()
	var pace := k * (float(_au.tc) - float(_au.ts)) / maxf(float(_au.hit) - float(_au.from), 0.001)
	return clampf(2.0 * maxf(float(_au.t_out) - float(_au.tc), 0.0) / maxf(pace, 0.01), 0.25, 0.45 + 0.25 * _mass())

## Clip time for a moment of the attack. The warning window eases into the wound-up pose and holds there; the blow
## runs from there to the clip's contact frame, arriving at the hit instant; what follows plays at the clip's own pace.
## (A foe's warning and follow-through: `_au_time_foe`.)
func _au_time(tau: float) -> float:
	var from := float(_au.from)
	var hit := float(_au.hit)
	if _au.get("led", false):
		return _au_time_led(tau)
	if mirror < 0.0 and from > 0.05 and polish:
		return _au_time_foe(tau)
	if tau < from:
		var u := clampf(tau / maxf(from, 0.001), 0.0, 1.0)
		return lerpf(float(_au.pre), float(_au.ts), 1.0 - pow(1.0 - u, 3.0))
	if tau < hit:
		var u2 := (tau - from) / (hit - from)
		return lerpf(float(_au.ts), float(_au.tc), u2 if (led and polish) else pow(u2, 1.5))
	return minf(float(_au.tc) + (tau - hit) * (1.0 if (led and polish) else 1.2), float(_au.t_out))

## The moment of a cut at which the blade is where the opponent stands: when the far part of the blade reaches
## furthest ahead of the fighter. (The bake's own `contact` is when the tip is fastest, which for a level cut on
## this rig is after the blade has already swept past the centre.)
static var _au_tc := {}
func au_contact(n: String, ts: float, te: float) -> float:
	var key := "%s|%.2f|%.2f|%.1f|%s" % [n, ts, te, weapon_len, str(cfg.get("skin", ""))]
	if _au_tc.has(key):
		return _au_tc[key]
	var best := ts
	var far := -1e9
	var t := ts
	while t <= te + 0.001:
		var hd: Dictionary = skin.clip_hand(n, t)
		var r: float = -(hd.p.z + hd.axis.z * weapon_len * 0.8)
		if r > far:
			far = r
			best = t
		t += 1.0 / 60.0
	_au_tc[key] = best
	return best

const AU_CLEAR := 0.04        # metres more a blade is kept from the wielder's own armour in authored poses, which bring it close
const AU_YAW_MAX := 1.3       # radians the chest may be turned from the opponent in what is played of a clip

func _au_yaw(n: String, t: float) -> float:
	var c: Vector3 = skin.clip_hand(n, t).get("chest", Vector3(0, 0, -1))
	return atan2(c.x, -c.z)

func _au_stop() -> void:
	if _au.is_empty():
		return
	var calm := mirror < 0.0 and polish and mode == Mode.GUARD
	_au = {}
	_au_state = ""
	_clip_w = 0.0
	if skin:
		# a foe going back to its guard from a spent blow takes its time (the weight of the blade); anything else is quick
		_xfade(AU_OUT_FOE * (1.0 + 0.6 * _mass()) if calm else AU_OUT)

## Set by the duel while the knight steps in on this (spent) foe: its follow-through is not held (feel pass: the clip-led
## follow-through held a greatsword low across the front for up to 1.1 s, and a knight cutting in stood through it, FA12).
var clear_spent := false
const SPENT_CLEAR := 0.22     # seconds after its hit a spent foe's follow-through gives way to one stepping in

func _au_update(dt: float) -> void:
	if _au.is_empty():
		return
	var foe_spent := mirror < 0.0 and polish and mode == Mode.RECOVER and float(_au.from) > 0.05
	if foe_spent:
		# a foe's spent blow is not dropped the moment the rules call the recovery: the clip follows through and settles
		# (or, stopped by a guard or a body, rebounds a little off it) and is held there until the foe returns to guard
		if float(_au.freeze) >= 0.0 and not _au.has("freeze_t"):
			_au.freeze_t = _au_t
		# once followed through (or rebounded) and settled, the spent foe lets the blade go out wide and low, clear of
		# whoever steps in to punish it, over a slow change of pose (the held clip pose had the point at the opponent)
		var done_at := float(_au.get("freeze_t", float(_au.hit))) + (0.38 if float(_au.freeze) >= 0.0 else _au_follow() + 0.05)
		if clear_spent:
			done_at = minf(done_at, float(_au.hit) + SPENT_CLEAR)      # (someone is stepping in: the blade is taken out of their way)
		if _au_t >= done_at:
			_spent_side = 1.0 if (body.global_transform.affine_inverse() * blade_tip()).x >= -0.2 else -1.0
			_au = {}
			_au_state = ""
			_clip_w = 0.0
			_xfade((0.3 if clear_spent else 0.5) + 0.25 * _mass())
			return
	elif not (mode in [Mode.WINDUP, Mode.STRIKE, Mode.FOLLOW, Mode.THRUST_WINDUP, Mode.THRUST]):
		# a combo's last cut that met nothing is followed through to its own recovery before the guard comes back
		if mode != Mode.GUARD or blocking or float(_au.freeze) >= 0.0 or _au_t > float(_au.hit) + _swing * 0.5 + (1.2 if (led and polish and mirror > 0.0) else 0.3) + float(_au.linger) \
				or _au_time(_au_t) >= float(_au.t_out) - 0.001:
			_au_stop()
			return
	var prev := _au_t
	_au_t += dt
	if mirror < 0.0:
		# a blow bowed toward the knight's chest straightens as the knight sidesteps out from under it: aimed where they
		# stood, it grazed a last-instant dodge 3 cm deep (feel pass 5, CF25; the bow is CF13's)
		# (only until the blow is past: held on through the recovery, the trunk stood back upright where the knight's
		# first cut after the dodge was aimed, 0.24 m off the Sentinel)
		_bow_k = move_toward(_bow_k, 0.0 if _opponent_dodging() and _au_t < float(_au.hit) + 0.1 else 1.0, dt * 10.0)
	if float(_au.freeze) >= 0.0 or dt <= 0.0 or not auto_bite or _pin_t > 0.0 or _au_t <= float(_au.from):
		return
	# the blade stops in the first body it meets, as the procedural cut does: the clip is walked in small steps
	var targets := _targets()
	if targets.is_empty():
		return
	var thrust: bool = str(_au.label) == "thrust"
	for i in range(1, 7):
		var tau := lerpf(maxf(prev, float(_au.from)), _au_t, i / 6.0)
		var ct := _au_time(tau)
		if ct > float(_au.te) + 0.1:
			break
		var hd: Dictionary = skin.clip_hand(str(_au.clip), ct, "Right", float(_au.roll), float(_au.travel))
		var hp: Vector3 = hd.p
		var ha: Vector3 = hd.axis
		if _pitch_now() != 0.0:
			# (as drawn: bowed into the blow about the lower spine)
			var bow := Basis(Vector3.RIGHT, -_pitch_now())
			var piv := Vector3(0, AU_PITCH_PIVOT, 0)
			hp = piv + bow * (hp - piv)
			ha = bow * ha
		if _au.has("pc"):
			hp += _au_reach()      # (and carried toward the body, as drawn)
		# (a foe's thrust stops in his arm or shoulder too, the figure as drawn: aimed past the narrow trunk it went on
		# through his shoulder, the point out behind his back for five frames before he turned it, the Hollow Soldier's
		# ss_thrust2 and the Pike Sergeant's th_combo_thrust: CF42, feel pass 12)
		var in_fig := thrust and owned and feel and mirror < 0.0 and not old_rise and _blade_in(hp, ha, _opp_figure(THRUST_SHORT), 0.75, 0.0)
		if in_fig or _blade_in(hp, ha, targets, 0.75 if thrust else 0.3, 0.35 if thrust else 0.3):
			_au.freeze = ct
			if foe_spent:
				_au.freeze_t = _au_t      # (the follow-through met the body after the rules' hit: it stops there)
			else:
				_go(Mode.FOLLOW, BITE_HOLD + 0.22 + float(_au.linger) * 0.4)      # a finishing blow stays in a moment longer
			break

## How far (rig body space) the cutting hands are carried past the clip's own place toward the body the blade meets: a
## short blade or a short clip on a giant, whom the body spacing keeps a shoulder's width off, otherwise cut the air in
## front of him (feel pass 4, CF20: twin blades 0.16-0.49 m short of the Sentinel and Colossus). The arm straightens and
## the collar gives toward the body over the stroke, holds through the contact and comes back after it.
var _bow_k := 1.0              # share of its bow a foe's blow keeps (eased out while the knight dodges)
func _pitch_now() -> float:
	return float(_au.get("pitch", 0.0)) * (_bow_k if mirror < 0.0 else 1.0)

func _opponent_dodging() -> bool:
	for c: Node in get_parent().get_children():
		if c != self and c is FighterRig and (c as FighterRig).mode == Mode.DODGE:
			return true
	return false

func _au_reach() -> Vector3:
	if not _au.has("pc"):
		return Vector3.ZERO
	var hit := float(_au.hit)
	var w := smoothstep(float(_au.from), hit, _au_t) if _au_t < hit else 1.0 - smoothstep(hit + 0.12 + float(_au.linger) * 0.4, hit + 0.4 + float(_au.linger) * 0.4, _au_t)
	if w <= 0.0:
		return Vector3.ZERO
	if _au_t >= hit and _au.has("reach_v"):
		return (_au.reach_v as Vector3) * w      # (taken at the contact: held, then let go)
	var caps := _targets()
	if caps.size() < 2:
		return Vector3.ZERO
	var parts: Array = [caps[caps.size() - 2]]      # (the trunk: `hit_caps` ends with trunk and head)
	for c: Node in get_parent().get_children():
		if c != self and c is FighterRig and (c as FighterRig).skin and (c as FighterRig).skin.ok and (c as FighterRig).visible:
			# a giant is cut where the blade comes to him: at the thigh or the arm as well as the trunk
			var o := c as FighterRig
			var og := o.body.global_transform
			for side: String in ["Left", "Right"]:
				parts.append([og * o.skin.point(side + "UpLeg"), og * o.skin.point(side + "Leg"), 0.07 * o.scale.x])
				parts.append([og * o.skin.point(side + "Arm"), og * o.skin.point(side + "ForeArm"), (0.07 + BODY_ARMOUR) * o.scale.x])
	var g := body.global_transform
	var pw: Vector3 = g * (_au.pc as Vector3)
	var aw: Vector3 = g * (_au.pa as Vector3)
	var d := Vector3.ZERO
	var drop := 0.0
	var gap := 1e9
	for p: Array in parts:
		# (the blade, hand to the point it meets with, against each part: one already through a part needs no reach)
		var cp := Geometry3D.get_closest_points_between_segments(aw, pw, p[0], p[1])
		var dd: Vector3 = cp[1] - cp[0]
		if dd.length() - float(p[2]) < gap:
			gap = dd.length() - float(p[2])
			d = Vector3(dd.x, 0.0, dd.z)
			drop = dd.y / maxf(dd.length(), 0.001)
	# over the ground first; a part under or over the blade (a giant's forward thigh below a cut at the knight's
	# shoulder: the sword's fourth cut passed 0.15 m over the Colossus' knee) is come down or up to as well
	var want := gap + AU_REACH_BITE * scale.x
	var move := clampf(minf(want, d.length()), 0.0, AU_REACH_MAX * scale.x)
	var up := clampf(want * drop, -AU_REACH_DROP * scale.x, AU_REACH_DROP * scale.x) if (want > d.length() and want > 0.0) else 0.0
	_au.reach_miss = maxf(want - Vector2(move, up).length(), 0.0) / maxf(scale.x, 0.01)      # (what the arm is not asked for: the body's, `_feet_short`)
	if (move <= 0.0 or d.length() < 0.001) and absf(up) < 0.001:
		_au.reach_v = Vector3.ZERO
		return Vector3.ZERO
	var v: Vector3 = g.basis.inverse() * ((d.normalized() * move if d.length() >= 0.001 else Vector3.ZERO) + Vector3(0, up, 0))
	# (never drawn back in: an arm already out is not folded tighter than its elbow allows, so a part nearer than the
	# blade's point is reached by carrying the hands across, over the ground, by as much as the whole move)
	if v.z > 0.0:
		v = Vector3(signf(v.x) * minf(Vector2(v.x, v.z).length(), AU_REACH_MAX), v.y, 0.0)
	_au.reach_v = v
	return v * w

func _au_apply() -> void:
	skin.arm_r = 1.0
	skin.arm_l = 1.0
	skin.clip_look = false
	skin.clip_roll = 0.0
	skin.clip_pitch = 0.0
	skin.clip_reach = Vector3.ZERO
	if polish and not skin.foot_fix.is_valid():
		skin.foot_fix = _feet_pass
	if _au.is_empty():
		_au_other()
		return
	skin.clip = str(_au.clip)
	skin.clip_t = float(_au.freeze) if float(_au.freeze) >= 0.0 else _au_time(_au_t)
	if float(_au.freeze) >= 0.0 and _au.has("freeze_t"):
		# stopped by a guard or a body, then spent: held a beat, then the blade rebounds back a little along its own line
		var since := _au_t - float(_au.freeze_t)
		var back := minf(0.12, maxf(float(_au.freeze) - float(_au.ts), 0.0) * 0.5)
		skin.clip_t = float(_au.freeze) - back * smoothstep(0.08, 0.38, since)
	skin.clip_full = true
	skin.clip_w = 1.0
	skin.clip_travel = float(_au.travel)
	skin.clip_look = true
	skin.clip_roll = float(_au.roll)
	skin.clip_pitch = _pitch_now()
	skin.clip_reach = _au_reach()
	skin.arm_r = 0.0 if _pin_t > 0.0 else 1.0
	skin.arm_l = 0.0 if _brace_t > 0.0 else float(_au.arm_l)
	if polish and shield != null and _sh_gear != "" and _brace_t <= 0.0:
		# a strapped board shows its face to the camera behind the knight when the clip throws that arm back:
		# the shield arm keeps most of its own guard through a cut
		skin.arm_l = minf(skin.arm_l, 0.3)


# ---------------------------------------------------------------- authored parry, block, draw and sheath
## Parry and block take the body (and the shield arm) from the packs' clips; the arm that makes the contact stays on
## its pin, so the blade still meets the foe's blade at the world point the duel gives (`clash`) and the shield still
## goes to the blow (`brace`). Dual blades have no such clips and stay procedural.
const AU_PARRY := {"ss": "ss_parry", "th": "th_parry"}
const AU_BLOCK := {"ss": "ss_block_idle", "th": "th_guard"}
const AU_BLOCK_HIT := {"ss": "ss_block_hit", "th": "th_block_hit_f"}
const AU_DRAW_TIME := 0.8     # seconds a draw or a sheathing takes
var _au_brace := 9.0          # seconds since the shield last took a blow
var _au_clock := 0.0          # time in the present authored state

func _au_tick(dt: float) -> void:
	_au_brace += dt
	_au_clock += dt
	if _draw_dir != 0:
		_draw_t += dt
		if _draw_t >= AU_DRAW_TIME:
			_sheath_w = 1.0 if _draw_dir < 0 else 0.0
			_draw_dir = 0
	if _preview_block > 0.0:
		_preview_block -= dt
		if _preview_block <= 0.0:
			blocking = false

func _au_other() -> void:
	var st := ""
	var n := ""
	var t := 0.0
	var k := au_set()
	var dtt := _pdt * time_scale
	skin.clip_head = false
	if authored and use_clips and test_clip == "" and skin.ok and mode != Mode.DEAD:
		if mode == Mode.DODGE and _dg_on():
			st = "roll" if _rolling else "dodge"
			n = str(_dg.clip)
			t = float(_dg.get("T", 0.0))
		elif _walk_clip_on():
			st = "walk"
			n = _gait
			t = _walk_phase / TAU * SkinDriver.clip_length(n)
		elif _draw_dir != 0 and mode == Mode.GUARD:
			st = "draw"
			n = "ss_unsheath" if _draw_dir > 0 else "ss_sheath"
			t = _draw_t / AU_DRAW_TIME * SkinDriver.clip_length(n)
		elif _parry_t > 0.0 and mode in [Mode.STRIKE, Mode.GUARD] and AU_PARRY.has(k):
			st = "parry"
			n = AU_PARRY[k]
			t = (0.5 - _parry_t) * (1.6 if k == "ss" else 0.66)
		elif _hit_n != "" and mode in [Mode.HURT, Mode.STAGGER, Mode.GUARD, Mode.RECOVER] and not (blocking and mode == Mode.GUARD) and (combat_steps or _walk_amount < 0.3):
			st = "hit"
			n = _hit_n
			t = _hit_t
		elif blocking and mode == Mode.GUARD and AU_BLOCK.has(k) and (has_shield or two_handed):
			if _au_brace < 0.5:
				st = "bhit"
				n = AU_BLOCK_HIT[k]
				t = _au_brace
			else:
				st = "block"
				n = AU_BLOCK[k]
				t = _clock
	if st != "" and not SkinDriver.has_clip(n):
		st = ""
	if st != "hit" and _hit_n != "":
		_hit_n = ""          # (whatever came next has taken the body: the reaction is over)
	if st != _au_state or (st == "hit" and _hit_new):
		# a pinned arm is not eased: the contact pose is taken on the frame the duel asks for it
		_xfade((HIT_IN if st == "hit" else 0.1) if st != "" else (HIT_OUT * (1.0 + 0.6 * _mass()) if _au_state == "hit" else AU_OUT))
		_hit_new = false
		_au_state = st
		_au_clock = 0.0
		_clip_w = 0.0
	if st == "":
		return
	skin.clip = n
	skin.clip_t = t
	skin.clip_full = true
	skin.clip_w = 1.0
	skin.clip_travel = 0.0
	skin.clip_look = true
	match st:
		"parry":
			skin.arm_r = 0.0
		"bhit":
			skin.arm_l = 0.0 if _brace_t > 0.0 else 1.0
			skin.arm_r = 0.0 if (_pin_t > 0.0 or _block_guard()) else 1.0
		"block":
			skin.arm_r = 0.0 if (_pin_t > 0.0 or _block_guard()) else 1.0
		"dodge":
			skin.arm_r = 0.0            # the sword stays in its guard through a sidestep; the clip has it trailing level
		"roll":
			skin.clip_look = false      # a tumble is grounded by whatever part of the body is lowest, not by the feet
		"hit":
			# the blow takes the whole figure, head and all; the reaction's own steps back are the duel's to give (the
			# body is carried by `p_back` / `f_back`), so the feet stay planted and step as the stance does
			skin.clip_look = true
			skin.clip_head = true
			skin.clip_w = _hit_w
			if _hit_w < 1.0:
				# struck but not put off: the trunk, hips and legs give; the weapon and shield arms keep their guard (on IK)
				skin.clip_full = false
			if _hit_body:
				skin.clip_full = false      # (a reaction made for another weapon set: the body's, not its arms)
			_hit_t += dtt * HIT_RATE / (1.0 + 0.5 * _mass()) * (HIT_HEAVY if (_hit_heavy and led) else 1.0)
			if _hit_t >= _hit_end:
				_hit_n = ""
		"walk":
			skin.clip_w = _walk_amount
			_join_apply(n)
			if two_handed:
				skin.arm_r = 0.0
				skin.arm_l = 0.0

# ---------------------------------------------------------------- hit reactions and deaths from the bought packs
## Animation audit (docs/ANIMATION_AUDIT.md). The packs' hit reactions (`Hit_Fw/Bw/L/R`) and deaths (`Death_*`) were
## baked and never played: a hurt knight had the free library's one `hit_chest`, a dying one its one `death`, and a foe
## struck by the knight's cut did not react at all unless its poise broke. `--oldmotion` (or `FighterRig.owned = false`)
## plays what was there before.
static var owned: bool = not OS.get_cmdline_user_args().has("--oldmotion")
const HIT_CLIP := {"ss": "ss_hit", "th": "th_hit", "dw": "dw_hit"}
const DEATH_CLIP := {"ss": "ss_death", "th": "th_death", "dw": "dw_death"}
const DEATH_SKIP: Array = ["ss_death_r"]      # (looked at and not used: it folds onto its knees in a heap, the shield on top)
const DEATH_TRAVEL := 0.45    # share of a death clip's own travel that is shown (they are thrown two to four metres)
const HIT_IN := 0.06          # seconds from the pose before into the reaction
const HIT_OUT := 0.3          # and from the reaction back to the guard
const HIT_RATE := 1.0
var _hit_n := ""              # the reaction being played ("" none)
var _hit_t := 0.0
var _hit_end := 0.0
var _hit_w := 1.0
var _hit_new := false
var _hit_pair := false        # the reaction is the one paired to the attacker's clip (`<clip>_re`)
var _hit_body := false        # play it on the body only (the arms keep their own hold)
var _hit_heavy := false
var _hit_from := 0.0
const HIT_HEAVY := 0.8        # pace of the reaction to a big blow
const REACT_LEAD := 0.04      # seconds before the attacker's contact that the paired reaction is joined
const REACT_LEN := 0.95       # and the most of it that is played after
var _death_n := ""

func _owned_on() -> bool:
	return owned and authored and use_clips and skin != null and skin.ok and test_clip == "" and au_set() != "" and not cfg.get("wraith", false)

## (the packs' deaths are over in 0.4 to 0.9 s: a giant's is given three times as long to come down)
func _death_rate() -> float:
	return 1.0 / (1.0 + 2.0 * _mass())

## The reaction to a blow travelling `blow` (screen: x right, y up): struck from the fighter's own left, the body goes
## to its right (`_l`), and so on; a falling cut or a thrust drives it straight back (`_f`).
func _hit_begin(blow: Vector2, amount: float, by: Dictionary = {}, heavy: bool = false) -> void:
	_hit_n = ""
	_hit_pair = false
	_hit_body = false
	_hit_heavy = heavy
	_hit_from = 0.0
	if not _owned_on():
		return
	var re := str(by.get("clip", "")) + "_re"
	if led and not by.is_empty() and SkinDriver.has_clip(re):
		# the victim's reaction authored against this very attack, joined at the attack's own contact frame
		_hit_n = re
		_hit_pair = true
		_hit_from = clampf(maxf(float(by.get("t", 0.0)), float(by.get("tc", 0.0))) - REACT_LEAD, 0.0, SkinDriver.clip_length(re) - 0.2)
		_hit_t = _hit_from
		_hit_w = clampf(amount, 0.0, 1.0)
		_hit_end = minf(SkinDriver.clip_length(re), _hit_from + (REACT_LEN if amount >= 1.0 else 0.5))
		_hit_end = maxf(minf(_hit_end, float(by.get("next", 99.0)) - 0.05), _hit_from + 0.25)      # (not on into the reaction to a chain's next cut)
		_hit_body = two_handed and not re.begins_with("th_")
		_hit_new = true
		# (a reaction that ends on the floor is played only while the body is still on its feet, and not at all when
		# that is under a quarter of a second of it: the rules give the struck party its blade back in 0.42 s, and the
		# knight thrown flat by the Sentinel's thrust cut from the paving, on his feet again in four frames: feel pass 9)
		var down := SkinDriver.clip_down_at(re, _hit_from) if feel else -1.0
		if down < 0.0 or down - _hit_from >= 0.25:
			if down >= 0.0:
				_hit_end = minf(_hit_end, down)
			return
		_hit_n = ""
		_hit_pair = false
		_hit_body = false
		_hit_new = false
	var x := blow.x * mirror      # toward the fighter's own right
	var side := "f"
	if absf(x) > 0.5 and absf(x) >= absf(blow.y):
		side = "l" if x > 0.0 else "r"
	var n := str(HIT_CLIP.get(au_set(), "")) + "_" + side
	if not SkinDriver.has_clip(n):
		return
	_hit_n = n
	_hit_t = 0.0
	_hit_w = clampf(amount, 0.0, 1.0)
	_hit_end = SkinDriver.clip_length(n) * (1.0 if amount >= 1.0 else 0.6)
	_hit_new = true

# --- draw / sheath
var _sheath_w := 0.0          # 1: the weapon hangs in its place on the body; 0: in the hand
var _draw_dir := 0            # +1 drawing, -1 sheathing, 0 neither
var _draw_t := 0.0
var _preview_block := 0.0
const DRAW_GRAB := 0.42       # share of the time at which the hand closes on the grip (draw) or lets it go (sheath)
const DRAW_FREE := 0.72       # share at which the blade has come round to the hand's own aim

func is_sheathed() -> bool:
	return _sheath_w >= 1.0 and _draw_dir == 0

## Put the weapon away: at the left hip for one-handed swords, across the back for long blades. The hand carries it
## there and only then lets go. Returns the seconds it takes. `instant` for setting a scene.
func sheath(instant: bool = false) -> float:
	if _recalls() and not instant and _sheath_w < 1.0 and _dismiss_t <= 0.0 and is_inside_tree():
		# a Recall weapon is not carried: it is taken apart in the hand
		_present_stop()
		for n: Node3D in _held_nodes(false):
			_dismiss_t = maxf(_dismiss_t, Recall.dismiss(n, {"short": true}).length())
		return _dismiss_t
	if skin == null or not skin.ok or instant or not authored:
		_sheath_w = 1.0
		_draw_dir = 0
		return 0.0
	if _sheath_w >= 1.0 or _draw_dir < 0:
		return 0.0
	_draw_dir = -1
	_draw_t = 0.0
	return AU_DRAW_TIME

## Take the weapon in hand: the hand goes to the grip first; the weapon does not move until the hand is on it.
func draw(instant: bool = false) -> float:
	if _recalls() and not instant and (_sheath_w > 0.0 or _dismiss_t > 0.0) and is_inside_tree():
		return present_weapon("recall_short")
	if _dismiss_t > 0.0 or not weapon_r.visible:
		_dismiss_t = 0.0
		for n: Node3D in _held_nodes(false):
			Recall.cancel(n)
			n.visible = true
	if skin == null or not skin.ok or instant or not authored:
		_sheath_w = 0.0
		_draw_dir = 0
		return 0.0
	if _sheath_w <= 0.0 or _draw_dir > 0:
		return 0.0
	_draw_dir = 1
	_draw_t = 0.0
	return AU_DRAW_TIME

# --- presenting the weapon: Recall for the advanced pieces, a draw from the hip or back for the rest
var _present := ""            # "recall" while a weapon or shield is materialising in the hand
var _present_t := 0.0
var _present_dur := 0.0
var _present_shield := false
var _dismiss_t := 0.0         # seconds left of a Recall weapon being taken apart in the hand
static var _presented := {}   # opts.key -> true once shown in this session (a foe met again gets the short form)
const PRESENT_OPEN := 0.3     # share of a Recall during which the receiving hand is open; it closes as the hilt forms
const PRESENT_CLOSE := 0.48

func _recalls() -> bool:
	return bool(cfg.get("advanced", false)) and not old_look

func _held_nodes(with_shield: bool) -> Array:
	var out: Array = [weapon_r]
	if dual:
		out.append(weapon_l)
	if with_shield and shield:
		out.append(shield)
	return out

## 0..1: how far the receiving hand is open at this moment of a Recall.
func _present_open() -> float:
	if _present != "recall" or _present_dur <= 0.0 or bool(Game.settings.get("reduce_motion", false)):
		return 0.0
	return 1.0 - smoothstep(PRESENT_OPEN, PRESENT_CLOSE, _present_t / _present_dur)

func _present_stop() -> void:
	if _present == "recall":
		for n: Node3D in _held_nodes(true):
			Recall.cancel(n)
			_awaken(n)
	_present = ""

func _awaken(n: Node3D) -> void:
	if _recalls() and n != shield:
		for c in n.get_children():
			if c is Node3D and not (c is Recall):
				GearModel.awaken(c, true)

## Brings the weapon to the hand the right way for what it is and returns the seconds it takes (never blocks: a cut
## thrown meanwhile simply finishes it).
##   "auto"          Recall for an advanced weapon, a draw for an ordinary one. opts.key (a foe id): the full Recall the
##                   first time that key is seen in a session, the short one after. opts.quick (no intro to fit in):
##                   the short Recall, and nothing at all for an ordinary weapon, which is simply in the hand.
##   "recall" / "recall_short"   the piece is rebuilt in the open hand, hilt first; the hand closes as the hilt forms
##   "draw"          from the hip or the back (FighterRig.draw)        "none"   in the hand at once
## opts.slot "shield": present the shield instead (the Armory). An advanced shield is summoned along with the weapon.
## Recall itself takes its shorter, plainer form on the Performance preset and with reduce_motion (Recall.reduced).
func present_weapon(style: String = "auto", opts: Dictionary = {}) -> float:
	_present_stop()
	var only_shield := str(opts.get("slot", "weapon")) == "shield"
	var sh_adv: bool = shield != null and cfg.get("shield") is Dictionary and bool(cfg.shield.get("advanced", false)) and not old_look
	if style == "auto":
		var key := str(opts.get("key", ""))
		var seen := key != "" and _presented.has(key)
		if key != "":
			_presented[key] = true
		var quick := bool(opts.get("quick", false))
		if _recalls() or (only_shield and sh_adv):
			style = "recall_short" if (seen or quick) else "recall"
		elif sh_adv:
			style = "draw_recall_shield" if not quick else "recall_shield"
		else:
			style = "none" if quick else "draw"
	if not is_inside_tree() or skin == null or not skin.ok:
		style = "none"
	_dismiss_t = 0.0
	var nodes: Array = []
	var dur := 0.0
	match style:
		"draw", "draw_recall_shield":
			for n: Node3D in _held_nodes(false):
				Recall.cancel(n)
				n.visible = true
			_sheath_w = 1.0
			_draw_dir = 0
			dur = draw()
			if style == "draw_recall_shield":
				nodes = [shield]
		"recall_shield":
			draw(true)
			nodes = [shield]
		"recall", "recall_short":
			draw(true)
			nodes = [shield] if only_shield else _held_nodes(sh_adv)
		_:
			draw(true)
			return 0.0
	for n: Node3D in nodes:
		if n == null:
			continue
		var r := Recall.summon(n, {"short": style != "recall"})
		_present = "recall"
		_present_t = 0.0
		_present_dur = maxf(_present_dur if n != nodes[0] else 0.0, r.length())
		_present_shield = nodes.has(shield)
	return maxf(dur, _present_dur if _present == "recall" else 0.0)

func _present_tick(dt: float) -> void:
	if _present == "recall":
		_present_t += dt
		if _present_t >= _present_dur + 0.05:
			for n: Node3D in _held_nodes(true):
				_awaken(n)
			_present = ""
	if _dismiss_t > 0.0:
		_dismiss_t -= dt
		if _dismiss_t <= 0.0:
			_sheath_w = 1.0
			_draw_dir = 0

## One cut for a screen that shows the fighter off (the Armory): `dir` a swipe name. Returns the seconds until the
## fighter is back in guard.
func preview_attack(dir: String = "R", time: float = 0.5) -> float:
	var lead := 0.0
	if _sheath_w > 0.0:
		draw(true)
	var v: Vector2 = {"R": Vector2(1, 0), "L": Vector2(-1, 0), "U": Vector2(0, 1), "D": Vector2(0, -1), "UR": Vector2(0.7, 0.7),
		"UL": Vector2(-0.7, 0.7), "DR": Vector2(0.7, -0.7), "DL": Vector2(-0.7, -0.7)}.get(dir, Vector2(1, 0))
	swing(v, time)
	return lead + time * 0.85 + 0.3 + AU_OUT

## Raise the guard for `hold` seconds, then lower it. Returns the seconds until the fighter is back in guard.
func preview_block(hold: float = 1.0) -> float:
	if _sheath_w > 0.0:
		draw(true)
	guard()
	blocking = true
	_preview_block = hold
	return hold + AU_OUT

const HIP_OUT_MAX := 0.32     # metres from the spine to the outside of the hip at most, for a figure of scale 1 (the knights: 0.27, the soldiers 0.29)
var _hip_buried := false      # the hips are under a robe or skirts: nothing is seen to hang at them
## Where the weapon in the given hand hangs when it is put away, in rig body space: [grip point, the way the blade points].
func _holster(side: String) -> Array:
	if two_handed:
		var ct: Basis = skin.turn("Spine2")
		return [skin.point("Spine2") + ct * Vector3(0.2, 0.3, 0.17 + skin.extent("Spine2", Vector3(0, 0, 1)) * 0.5), (ct * Vector3(-0.42, -0.9, 0.08)).normalized()]
	var ht: Basis = skin.turn("Hips")
	var sx := -1.0 if side == "Right" else 1.0      # the right hand's sword hangs at the left hip
	var bone_n := "LeftUpLeg" if side == "Right" else "RightUpLeg"
	var out: float = maxf(skin.extent("Hips", Vector3(sx, 0, 0)), skin.extent(bone_n, Vector3(sx, 0, 0)) + absf((skin.point(bone_n) - skin.point("Hips")).dot(ht.x))) + 0.04
	# (a robe skinned to the hips is not the hip: the Monarch's skirts measured 0.75 m to the side, and the scabbard
	# hung in the air a metre from the body, a pole standing beside the throne. The belt is where a body's hip is; under
	# that much cloth the scabbard is worn out of sight: `_fit_scabbard`)
	_hip_buried = out > HIP_OUT_MAX + 0.15
	out = minf(out, HIP_OUT_MAX)
	var hang := (ht * Vector3(sx * 0.1, -0.86, 0.5)).normalized()
	var hip_at: Vector3 = skin.point("Hips") + ht * Vector3(sx * out, 0.04, -0.06)
	if SkinDriver.straight:
		# (rig pass, RIGMARK) It hung all but straight down: a blade's length from the hip is the floor, so the scabbard stood
		# on the ground like a pole and dragged at the heel. It is slung at a slant, the chape behind the calf, and the
		# slant is flattened further whenever the hips come down (a stance, a stoop) so the point stays a shin above the floor.
		hang = (ht * Vector3(sx * 0.12, -0.6, 0.79)).normalized()
		if owned and feel and combat_steps:
			# (in a fight it hangs from the belt, it is not bolted to the pelvis: turned with the hips' facing only, and
			# swung no faster than SCAB_RATE. Pitched with the pelvis it stood out level behind a lunging knight, a pole
			# longer than his trunk, and snapped between level and slanted from cut to cut: feel pass 8)
			var yaw := Basis(Vector3.UP, atan2(ht.z.x, ht.z.z))
			hang = (yaw * Vector3(sx * 0.12, -0.72, 0.68)).normalized()
		var reach_dn := weapon_len + 0.1
		var least := clampf((0.3 - hip_at.y) / maxf(reach_dn, 0.01), -1.0, 0.2)
		if hang.y < least:
			var flat := Vector3(hang.x, 0, hang.z).normalized()
			hang = (flat * sqrt(maxf(1.0 - least * least, 0.0)) + Vector3.UP * least).normalized()
		if owned and feel and combat_steps:
			if _scab_dir != Vector3.ZERO and _scab_frame != Engine.get_process_frames():
				var turn := _scab_dir.angle_to(hang)
				if turn > SCAB_RATE * _pdt and turn < 1.2:
					hang = _scab_dir.slerp(hang, SCAB_RATE * _pdt / turn).normalized()
			elif _scab_frame == Engine.get_process_frames() and _scab_dir != Vector3.ZERO:
				hang = _scab_dir
			_scab_dir = hang
			_scab_frame = Engine.get_process_frames()
	return [hip_at, hang]
const SCAB_RATE := 2.5        # rad/s a scabbard swings at the belt in a fight
var _scab_dir := Vector3.ZERO
var _scab_frame := -1

## The scabbard at the hip for a one-handed sword: the blade put away goes into it, and it hangs there empty while the
## sword is in the hand (PT03: a sheathed sword hung bare at the hip, its point near the ground).
var _scabbard: Node3D
const SCAB_EMPTY := 0.72      # share of the blade's length an empty scabbard is drawn at (combat feel pass)
var _scab_len := 1.0
func _fit_scabbard() -> void:
	var want := skin != null and skin.ok and _weapon_kind == "sword" and not dual and not two_handed and not _recalls()
	if not want:
		if _scabbard:
			_scabbard.visible = false
		return
	var hs := _holster("Right")
	if _hip_buried:
		if _scabbard:
			_scabbard.visible = false
		return
	var hpos: Vector3 = hs[0]
	var d := _off_floor(hpos, hs[1], weapon_len, _pommel)
	if _scabbard == null:
		_scabbard = Node3D.new()
		_scabbard.name = "Scabbard"
		body.add_child(_scabbard)
		var leather := StandardMaterial3D.new()
		leather.albedo_color = Color("#2a1d16")
		leather.roughness = 0.62
		var fit := StandardMaterial3D.new()
		fit.albedo_color = Color("#6a645c")
		fit.metallic = 0.85
		fit.roughness = 0.35
		var ln := maxf(weapon_len - 0.08, 0.4)
		# the body: a flattened taper from the throat to the chape, the blade's length (local +Y runs down the blade)
		var tube := CylinderMesh.new()
		tube.top_radius = 0.026
		tube.bottom_radius = 0.034
		tube.height = ln
		tube.radial_segments = 10
		tube.rings = 1
		var b := MeshInstance3D.new()
		b.mesh = tube
		b.material_override = leather
		b.position = Vector3(0, 0.1 + ln * 0.5, 0)
		b.rotation.z = PI          # (the wide end at the throat)
		b.scale = Vector3(1.0, 1.0, 0.55)
		_scabbard.add_child(b)
		# the throat's iron collar and the chape on the point
		for f: Array in [[0.1, 0.05, 0.038], [0.1 + ln - 0.06, 0.07, 0.03]]:
			var c := CylinderMesh.new()
			c.top_radius = f[2]
			c.bottom_radius = f[2]
			c.height = f[1]
			c.radial_segments = 10
			var m := MeshInstance3D.new()
			m.mesh = c
			m.material_override = fit
			m.position = Vector3(0, f[0] + f[1] * 0.5, 0)
			m.scale = Vector3(1.0, 1.0, 0.6)
			_scabbard.add_child(m)
	_scabbard.visible = true
	_scabbard.transform = Transform3D(_basis_y(d, Vector3(0, 0, -1) if absf(d.z) < 0.9 else Vector3.RIGHT), hpos)
	if owned and feel:
		# (empty, it is drawn SCAB_EMPTY of the blade's length: as long as the blade, a metre and more, it trailed along
		# the back leg in a lunge and reached the calf: CF36. It is the blade's length again before the blade goes back in)
		_scab_len = move_toward(_scab_len, 1.0 if (_sheath_w > 0.0 or _draw_dir != 0) else SCAB_EMPTY, _pdt * 3.0)
		_scabbard.transform = _scabbard.transform.scaled_local(Vector3(1.0, _scab_len, 1.0))

func _fit_sheath() -> void:
	if _sheath_w <= 0.0 and _draw_dir == 0:
		return
	var u := clampf(_draw_t / AU_DRAW_TIME, 0.0, 1.0) if _draw_dir != 0 else 0.0
	if _draw_dir < 0:
		u = 1.0 - u      # sheathing is the draw run backward
	# u: 0 the weapon hangs and the hand is away; DRAW_GRAB the hand is on the grip; DRAW_FREE the weapon is carried freely
	var on_grip := 0.0
	if _draw_dir != 0:
		on_grip = smoothstep(0.05, DRAW_GRAB, u) if u < DRAW_GRAB else 1.0 - smoothstep(DRAW_GRAB, DRAW_FREE, u)
	var freed := smoothstep(DRAW_GRAB, DRAW_FREE, u)
	for side: String in (["Right", "Left"] if dual else ["Right"]):
		var w: Node3D = weapon_r if side == "Right" else weapon_l
		var hs := _holster(side)
		var hpos: Vector3 = hs[0]
		var hdir := _off_floor(hpos, hs[1], weapon_len, _pommel)
		var in_hand := w.transform
		if on_grip > 0.0:
			# the hand goes to where the weapon is (or carries it back there); the weapon is not fetched to the hand
			var palm: Vector3 = skin.reach_hand(side, in_hand.origin.lerp(hpos, on_grip))
			in_hand.origin = palm
		var d := hdir.slerp(in_hand.basis.y.normalized(), freed) if hdir.dot(in_hand.basis.y) > -0.99 else hdir
		var pos := hpos.lerp(in_hand.origin, smoothstep(DRAW_GRAB, DRAW_GRAB + 0.06, u))
		if u >= DRAW_GRAB and u < 1.0:
			skin.grip(side, d)
		w.transform = Transform3D(_basis_y(d, Vector3(0, 0, -1) if absf(d.z) < 0.9 else Vector3.RIGHT), pos)
		if two_handed:
			weapon_l.position = pos

# ---------------------------------------------------------------- combos
var combo_book: Array = []    # the combos this fighter knows (`DuelSim.combos`: {id, seq, kind}); set by the duel
var _au_hist: Array = []      # swipes of the cuts thrown lately, oldest first
var _au_hist_t := -9.0

## Each combo's own choreography: per weapon set, per combo, the cut to throw at each place in its sequence
## (null: the ordinary cut for that swipe; the first cut is always the ordinary one, since nothing is yet known).
## `linger`: seconds the last cut is followed through (or held in the body) beyond an ordinary cut.
const AU_COMBOS := {
	"ss": {
		"double_slash": [null, ["ss_c8_2", 0, {"linger": 0.2}]],
		"riposte": [null, ["ss_fin_double", 0, {"linger": 0.35}]],
		"rising_fang": [null, null, ["ss_c4_2", 0, {"linger": 0.2}]],
		"armor_splitter": [null, null, ["ss_fin_cleave", 0, {"linger": 0.45}]],
		"crossbreaker": [null, null, ["ss_c8_3", 0, {"linger": 0.3}]],
		"mirror_step": [null, null, ["ss_c8_2", 0, {"linger": 0.2}]],
		"falling_crown": [null, ["ss_c4_1", 0], ["th_cut_d2", 0, {"arm_l": 0.0, "linger": 0.5}]],
		"reversal": [null, null, ["ss_cut_r2", 0], ["th_cut_u", 0, {"arm_l": 0.0, "linger": 0.35}]],
		"serpents_path": [null, null, null, ["ss_c7_3", 0, {"linger": 0.4}]],
		"eternal_edge": [null, ["ss_c8_2", 0], null, null, ["th_cut_d", 0, {"arm_l": 0.0, "linger": 0.55}]],
		"headsmans_due": [null, ["th_cut_d2", 0, {"arm_l": 0.0, "linger": 0.5}]],
		"timberfall": [null, ["ss_c8_2", 0], ["ss_fin_cleave", 0, {"linger": 0.5}]]},
	"th": {
		"double_slash": [null, ["th_cut_l", 1, {"linger": 0.2}]],
		"riposte": [null, ["th_cut_l", 1, {"linger": 0.3}]],
		"rising_fang": [null, null, ["th_cut_l", 1, {"linger": 0.2}]],
		"armor_splitter": [null, null, ["th_cut_d2", 0, {"linger": 0.45}]],
		"crossbreaker": [null, null, ["th_cut_dl2", 0, {"linger": 0.3}]],
		"mirror_step": [null, null, ["th_spin", 2, {"linger": 0.2}]],
		"falling_crown": [null, null, ["th_cut_d2", 0, {"linger": 0.5}]],
		"reversal": [null, null, ["th_cut_l", 1], ["th_cut_u", 0, {"linger": 0.35}]],
		"serpents_path": [null, null, null, ["th_overhead", 0, {"linger": 0.4}]],
		"eternal_edge": [null, null, null, null, ["th_cut_d2", 0, {"linger": 0.55}]],
		"colossus": [null, ["th_cut_d2", 0, {"linger": 0.5}]],
		"tidebreaker": [null, ["th_cut_l", 1], ["th_cut_d2", 0], ["th_cut_u", 0, {"linger": 0.45}]]},
	"dw": {
		"double_slash": [null, ["dw_a2", 1, {"linger": 0.2}]],
		"rising_fang": [null, null, ["dw_a2", 1, {"linger": 0.2}]],
		"armor_splitter": [null, null, ["dw_lunge", 0, {"linger": 0.4}]],
		"crossbreaker": [null, null, ["dw_x", 0, {"linger": 0.3}]],
		"mirror_step": [null, null, ["dw_x", 2, {"linger": 0.2}]],
		"falling_crown": [null, null, ["dw_lunge", 0, {"linger": 0.45}]],
		"reversal": [null, null, ["dw_a2", 1], null],
		"serpents_path": [null, null, null, ["dw_lunge", 0, {"linger": 0.4}]],
		"eternal_edge": [null, null, null, null, ["dw_lunge", 0, {"linger": 0.5}]],
		"twin_fang": [null, ["dw_a2", 1], ["dw_cut_l", 0], ["dw_cut_r", 0, {"linger": 0.3}]],
		"whirlwind": [null, ["dw_x", 2], null, ["dw_x", 0, {"linger": 0.35}]]},
}


# ================================================================ motion polish: stance, planted feet, dodge, roll, road walk
## `--oldanim` (or `FighterRig.polish = false`) keeps what was there before this pass, for comparison.
static var polish: bool = not OS.get_cmdline_user_args().has("--oldanim")
## The combat feel pass (docs/BUG_REGISTER.md CF1-CF37, feel passes 1-8): cuts landing on the body, the body and leg
## spacing, foes' blades kept clear of the knight, the lens keeping the two apart, sparks where the blade meets, the
## broader trail. In testing: Settings > In testing > Combat feel pass (`Game.settings.combat_feel`) or `--combat_feel`,
## read once at the start of each fight (`Duel.setup`). Off, the duel is Phone Test 03's (9c68a31).
static var feel: bool = OS.get_cmdline_user_args().has("--combat_feel")
static func feel_asked() -> bool:
	return OS.get_cmdline_user_args().has("--combat_feel") or bool(Game.settings.get("combat_feel", false))
var ground := Callable()      # (world x, world z) -> world height of the ground there; unset: the flat floor the rig stands on
const STANCE := {"ss": "ss_idle", "th": "th_idle", "dw": "dw_idle"}
const DODGE_CLIP := {"ss": "ss_dodge", "th": "th_dodge", "dw": "dw_dodge"}
const ROLL_CLIP := "th_roll"
const DODGE_DIST := 1.25      # metres the duel carries the knight in a sidestep (`Duel`: `p_side_owed`)
const ROLL_DIST := 2.55       # and in a sidestep turned into a roll
const WALK_CLIP := "walk"
const ROLL_UP := 0.66         # share of the roll's time the tumble itself takes; the rest is the rise into guard
const DODGE_SKIP := 0.15      # share of a sidestep clip passed over at its start (the wind-up; the change of pose is blended)
const DODGE_WARP := 2.2       # how far the rest is front-loaded: clip time = 1 - (1 - u)^this

func _stance_on() -> bool:
	return polish and combat_steps and skin != null and skin.ok and str(cfg.get("weapon", "")) != "claws" and not cfg.get("wraith", false)

## Where the sword hand and the blade rest in a fight: sword up and angled at the opponent's face, not held upright.
func _guard_pose(breathe: float) -> Array:
	var drift := _osc(0.83) * 0.03 * _breath_scale()
	if two_handed:
		# middle guard: hilt at the belt, both hands on it, the point at the opponent's throat
		return [Vector3(0.15, 1.0 + breathe - hunch * 0.3, -0.36), Vector3(-0.17 + drift, 0.74, -0.64).normalized()]
	if dual:
		return [Vector3(0.26, 1.14 + breathe - hunch * 0.3, -0.42), Vector3(-0.3 + drift, 0.66, -0.69).normalized()]
	return [Vector3(0.28, 1.1 + breathe - hunch * 0.3, -0.38), Vector3(-0.2 + drift, 0.74, -0.64).normalized()]

# ---------------------------------------------------------------- the road walk: eased starts and stops, arcs, the slope
var _lag := Vector3.ZERO      # where the body is from the rig's own origin (rig space): it follows the origin smoothly
var _lag_on := false
var _lag_yaw := 0.0
var _vis := Vector3.ZERO      # the body's place in the world
var _vis_v := Vector3.ZERO
var _vis_ok := false
var _speed := 0.0             # metres a second over the ground (rig units)
var _slope_now := 0.0         # rise per metre along the way the body faces
var _vis_gy := 0.0            # the ground height the body rides at (smoothed over the feet's reach)
var _vis_gy_ok := false

## Distance covered this frame (rig units). Out of combat the body follows whoever moves the rig as a damped mass
## does: it gathers way over the first half second, turns through an arc, and comes to rest half a pace later.
func _travel(dt: float) -> float:
	var s := maxf(scale.x, 0.01)
	var raw := global_position.distance_to(_last_world) / s
	if dt <= 0.0 and _vis_ok:
		return 0.0      # (time stopped: a hit-stop, a still being taken)
	if not (polish and skin != null and skin.ok and not combat_steps and mode == Mode.GUARD and dt > 0.0 and test_clip == "") or raw > 1.0 or not _vis_ok:
		_vis = global_position
		_vis_v = Vector3.ZERO
		_vis_ok = true
		_vis_gy_ok = false
		_lag = Vector3.ZERO
		_lag_on = false
		_lag_yaw = 0.0
		_head_lead = 0.0
		_slope_now = 0.0
		_speed = raw / maxf(dt, 0.001)
		_turn_tick(dt, false)
		return raw
	_turn_tick(dt, true)
	const W := 6.5      # (a damped mass: it takes about 0.7 s to gather way and as long to come to rest)
	var prev := _vis
	_vis_v += ((global_position - _vis) * W * W - _vis_v * 2.0 * W) * dt
	_vis += _vis_v * dt
	if ground.is_valid() and loco:
		# (the body rides the ground as the feet find it: over steps the hips go up a smooth ramp, not a stair at a time)
		var gf: Vector3 = global_transform.basis.z.normalized() * -0.2 * s
		var g_mid := 0.0
		for k: float in [-2.0, -1.0, 0.0, 1.0, 2.0]:
			g_mid += float(ground.call(_vis.x + gf.x * k, _vis.z + gf.z * k)) / 5.0
		_vis_gy = g_mid if not _vis_gy_ok else lerpf(_vis_gy, g_mid, 1.0 - exp(-dt * 6.0))
		_vis_gy_ok = true
		_vis.y = _vis_gy
	else:
		_vis.y = float(ground.call(_vis.x, _vis.z)) if ground.is_valid() else global_position.y
	var d := Vector2(_vis.x - prev.x, _vis.z - prev.z).length() / s
	_speed = d / dt
	_lag = global_transform.affine_inverse() * _vis
	_lag_on = Vector2(_lag.x, _lag.z).length() > 0.01 or _speed > 0.05
	if not _lag_on:
		_lag = Vector3(0, _lag.y, 0)
	var hv: Vector3 = global_transform.basis.inverse() * Vector3(_vis_v.x, 0, _vis_v.z)
	var want_yaw := clampf(atan2(-hv.x, -hv.z), -1.0, 1.0) if _speed > 0.3 and hv.z < 0.0 else 0.0
	_lag_yaw = lerp_angle(_lag_yaw, want_yaw, 1.0 - exp(-dt * 4.0))
	# the head goes first: into a bend the eyes are on the way before the shoulders are (never further than the neck turns)
	_head_lead = lerpf(_head_lead, clampf((want_yaw - _lag_yaw) * 0.9, -0.5, 0.5), 1.0 - exp(-dt * 8.0))
	var slope := 0.0
	if ground.is_valid():
		var f: Vector3 = (global_transform.basis * Basis(Vector3.UP, _lag_yaw) * Vector3(0, 0, -1)).normalized() * 0.4 * s
		slope = (float(ground.call(_vis.x + f.x, _vis.z + f.z)) - float(ground.call(_vis.x - f.x, _vis.z - f.z))) / (0.8 * s)
	_slope_now = lerpf(_slope_now, slope, 1.0 - exp(-dt * 4.0))
	return d

## Metres of ground to one step.
func _stride_now() -> float:
	if _walk_clip_ok():
		# the clip's own stride on this skeleton, shortened on a climb
		return (skin.clip_stride(_gait) * 0.5 * (STRIDE_FIT if _gait == WALK_CLIP else jog_fit) if (_gait == WALK_CLIP or jog_fit > 0.0) else JOG_CYCLE * 0.5) * (1.0 - 0.5 * clampf(_slope_now, 0.0, 0.5) - (0.35 * clampf(-_slope_now, 0.0, 0.5) if loco else 0.0))
	return STRIDE * (0.62 if combat_steps else 1.0)
const STRIDE_FIT := 1.0       # share of a foot's whole sweep that is made on the ground (1: the clip's own stride, so a foot the clip plants is planted on the ground too)
## How fast the knight walks a road, metres a second: a brisk march. The walk clip's stride on this skeleton is 0.77 m
## a step (loco_probe), so this is 117 steps a minute (the clip played 1.3 times its own rate; the feet stay planted,
## the stride is paced by the ground covered). PT03: at 1.12 it was 89 steps a minute, a stroll, "way too slow, not
## purposeful".
const ROAD_SPEED := 1.5
## Held to hurry on the road: the library's jog at its own pace. The clip's cycle is 0.93 s; the planted foot slides
## least when it is played at its own rate (loco_probe --probe=walk --speed=4.2: at 3.8 m/s it played at 0.86-0.90x and
## one plant in three slid 3-12 cm; at 4.2 over JOG_CYCLE no steady plant slides 3 cm on either body).
const JOG_SPEED := 4.2
const JOG_CLIP := "jog"
## Metres of ground to one cycle (two steps) of the jog, the same for both bodies: both feet are off the ground between
## steps, so it is more than the feet sweep under the body (1.45x on the man, 1.39x on the woman, whose legs sweep
## further). JOG_SPEED / JOG_CYCLE is one cycle in the clip's own 0.93 s.
const JOG_CYCLE := 3.95
static var jog_fit := 0.0       # dev (`loco_probe --jogfit=`): over 0, a jog step is this share of the clip's foot sweep instead
var _gait := WALK_CLIP        # the clip the stride is taken from: the walk, or the jog above a walking pace
func _gait_tick() -> void:
	var want := _gait
	if _gait == WALK_CLIP and _speed > 2.2 and not combat_steps and SkinDriver.has_clip(JOG_CLIP):
		want = JOG_CLIP
	elif _gait != WALK_CLIP and _speed < 1.85:
		want = WALK_CLIP
	if want != _gait:
		_gait = want
		if _au_state == "walk":
			_xfade(0.3)
static func road_time(metres: float) -> float:
	return metres / ROAD_SPEED
var _impact := 0.0            # the weight of the last footfall: 1 as a foot comes down, gone in a fifth of a second
var _impact_s := 0.0          # the same, eased in over two or three frames (the body gives; it does not jolt)
var _head_lead := 0.0         # how far the head has turned ahead of the body, into a bend

func _walk_clip_ok() -> bool:
	return polish and authored and use_clips and skin != null and skin.ok and not combat_steps and SkinDriver.has_clip(WALK_CLIP)

## The walk clip takes the whole body (arms swinging, the sword and shield carried at rest in them).
func _walk_clip_on() -> bool:
	return _walk_clip_ok() and mode == Mode.GUARD and _walk_amount > 0.01 and _sheath_w <= 0.0 and _draw_dir == 0 and get("armed") != false

func _walk_want(moved: float, dt: float) -> float:
	if _walk_clip_ok() and dt > 0.0:
		return clampf(_speed / 0.8, 0.0, 1.0) if moved > 0.0005 else 0.0      # the stride grows and dies with the pace
	return 1.0 if (walking and moved > 0.0005) else 0.0

# ---------------------------------------------------------------- dodge and roll: the clip's own travel, the duel's distance
var _dg := {}                 # the sidestep or roll in progress: {clip, start, from, dist, s, T, want}

func _dg_on() -> bool:
	return polish and str(_dg.get("clip", "")) != "" and authored and use_clips and skin != null and skin.ok and test_clip == ""

func _dg_begin(rolling: bool) -> void:
	var n := ""
	var k := au_set()
	if polish and skin != null and skin.ok and k != "":
		n = (ROLL_CLIP if rolling else str(DODGE_CLIP[k])) + ("_r" if _dodge_side * mirror > 0.0 else "_l")
		if not SkinDriver.has_clip(n):
			n = ""
	var from := 0.0
	var start := global_position
	var seen := 0.0
	var at := global_position
	if rolling and mode == Mode.DODGE and not _dg.is_empty():
		from = float(_dg.get("want", 0.0))      # what the sidestep has already covered
		start = _dg.start
		seen = float(_dg.get("seen", 0.0))
		at = _dg.get("at", at)
	var dist := (ROLL_DIST if rolling else DODGE_DIST) if combat_steps else 0.0
	var hh: float = 1.0
	if n != "":
		hh = float(clip_meta(n).get("hip_travel", 2.0)) * skin.point("Hips").y
	_dg = {"clip": n, "start": start, "from": from, "dist": dist, "want": from, "T": 0.0, "s": clampf((dist - from) / maxf(hh, 0.1), 0.0, 1.0),
		"seen": seen, "at": at, "fed": from}

## Metres the duel should carry the knight sideways this frame (signed like `owed`, what it still has to carry them):
## the travel the sidestep or roll being played has made since this was last asked, so the knight crosses the ground at
## the clip's own pace and the body needs no offset from the rig. `otherwise` when no such clip is playing.
func carry_step(owed: float, otherwise: float) -> float:
	if mode != Mode.DODGE or not _dg_on() or float(_dg.dist) <= 0.0:
		return otherwise
	var d := (float(_dg.want) - float(_dg.fed)) * signf(_dodge_side)
	_dg.fed = _dg.want
	return clampf(d, minf(owed, 0.0), maxf(owed, 0.0))

## Where the body is across the ground at this moment of the clip (rig space), less what the duel has already moved the rig.
func _dg_root(u: float) -> Vector3:
	var n := str(_dg.clip)
	# (a sidestep leaves the line at once and takes its time coming to rest: the first of the clip is played faster)
	# (the pack's wind-up before the push-off is skipped but for its last frames, and the push-off itself is played at
	# about twice its speed: the body is 40 cm off the line of a blow sooner, see docs/BUG_REGISTER.md row 85)
	var cl := SkinDriver.clip_length(n)
	var t0 := 0.0 if _rolling else DODGE_SKIP * cl
	var t := lerpf(t0, cl, minf(u / ROLL_UP, 1.0) if _rolling else 1.0 - pow(1.0 - u, DODGE_WARP))
	_dg.T = t
	var f0 := SkinDriver.clip_travel_frac(n, t0)
	var want: float = lerpf(float(_dg.from), float(_dg.dist), (SkinDriver.clip_travel_frac(n, t) - f0) / maxf(1.0 - f0, 0.01))
	_dg.want = want
	var seen := (global_position - (_dg.start as Vector3)).dot(global_transform.basis.x.normalized()) / maxf(scale.x, 0.01) * signf(_dodge_side)
	if not CamDirector.old_roll:
		# (measured along the way the knight is carried, a frame at a time: the duel takes them round an arc)
		_dg.seen = float(_dg.seen) + (global_position - (_dg.at as Vector3)).dot(global_transform.basis.x.normalized()) / maxf(scale.x, 0.01) * signf(_dodge_side)
		_dg.at = global_position
		seen = float(_dg.seen)
	if float(_dg.dist) <= 0.0:
		return Vector3.ZERO
	# (before the camera followed the body itself, a roll kept half-way to where the duel has the knight: a body left a
	# metre behind the rig tumbled across the lens. `--oldrollcam` films that)
	return Vector3((want - seen) * signf(_dodge_side) * (0.5 if _rolling and CamDirector.old_roll else 1.0), 0, 0)

# ---------------------------------------------------------------- feet
## Called by the skin when the pose is solved. In a fight each foot is planted in the world and steps when the body
## has moved off it; in a sidestep the clip's own footwork is scaled to the distance covered; on the road a foot that
## is down stays where it came down, at the height of the ground under it.
var _ft := {}                 # fight: side -> {at, yaw, step, t, dur, from, fyaw, lift}
var _fw := {}                 # road: side -> {lock, at, off}
var _ft_prev := Vector3.ZERO
var _ft_drop := 0.0
var _ft_still := 0.0
var _since_walk := 9.0

func _feet_mode() -> int:
	if not polish or skin == null or not skin.ok or cfg.get("wraith", false) or test_clip != "" or mode == Mode.DEAD or mode == Mode.ROAR:
		return 0
	if combat_steps:
		if mode == Mode.DODGE:
			if _rolling:
				return 2 if _au_state == "roll" and _t / _dur > 0.66 * ROLL_UP else 0      # (coming up out of it: the feet that land stay put)
			return 2 if _au_state == "dodge" else 1
		if _au.is_empty():
			return 1
		return 4 if (mirror < 0.0 and float(_au.from) > 0.05) else 0
	if mode != Mode.GUARD or not _walk_clip_ok() or get("armed") == false or not (_au_state in ["walk", ""]):
		return 0
	if _walk_amount > 0.05 or _tn != "":
		return 3
	# come to a stand: the feet are where the last strides left them and step in under the body; then they are let be
	# (a figure turned on the spot in a menu is not held by its feet)
	return 1 if (_since_walk < 1.6 or walking or _lag_on or ground.is_valid() or _at_ease()) else 0

func _feet_pass() -> void:
	var m := _feet_mode()
	var dt := get_process_delta_time() * time_scale
	_since_walk = 0.0 if _walk_amount > 0.05 else _since_walk + dt
	if loco and ((m == 1 and _ft.is_empty() and not _fw.is_empty()) or (m == 3 and _fw.is_empty() and not _ft.is_empty())):
		_ft_drop = -_ft_drop      # (the walk keeps the hips' drop as a negative offset, the stance as a positive one)
	if m == 1 and _ft.is_empty() and not _fw.is_empty():
		for side: String in _fw:      # from the walk: each foot is where it last stood
			_ft[side] = {"at": _fw[side].at, "yaw": global_rotation.y + body.rotation.y + skin.foot_yaw(side), "step": false, "t": 0.0, "dur": 0.2, "from": _fw[side].at, "fyaw": 0.0, "lift": 0.06}
	elif m == 3 and _fw.is_empty() and not _ft.is_empty():
		for side: String in _ft:
			_fw[side] = {"lock": not _ft[side].step, "at": _ft[side].at, "off": Vector3.ZERO}
	if m == 4 and _fl.is_empty():
		for side: String in _ft:      # into a blow: each foot starts where it stands in the guard
			_fl[side] = {"lock": true, "at": _ft[side].at, "w": 1.0, "from": _ft[side].at, "t": 9.0}
	elif m == 1 and _ft.is_empty() and not _fl.is_empty():
		for side: String in _fl:      # out of a blow: the guard's feet start where the blow left them
			var at_w: Vector3 = _fl[side].at if _fl[side].lock else (body.global_transform * skin.point(side + "Foot"))
			_ft[side] = {"at": Vector3(at_w.x, global_position.y, at_w.z), "yaw": global_rotation.y + body.rotation.y + skin.foot_yaw(side), "step": false, "t": 0.0, "dur": 0.2, "from": at_w, "fyaw": 0.0, "lift": 0.06}
	if m != 1:
		_ft.clear()
		_ft_prev = body.global_transform.origin
	if m != 3:
		_fw.clear()
	if m != 4:
		_fl.clear()
	match m:
		0: _ft_drop = 0.0
		1: _feet_step(dt)
		2: _feet_dodge()
		3: _feet_walk(dt)
		4: _feet_clip(dt)
	_feet_short()
	_feet_clear(dt)

## A lunge's leading foot stays behind the place its blade meets the body (CF27): the packs' twin-blade cuts stride
## 0.9 m out from the hips with the hands 0.4 m behind the toes, so a knight who keeps his legs out of a giant's (the
## duel's leg floor) cut the air in front of him, and one who did not stood beside its shins. The ankle is held
## STRIDE_BEHIND short of the blade's contact point over the ground, the hips ride higher by what keeps that knee as
## bent as the clip has it, and the other foot is drawn in under them if its leg would no longer reach. Any blade:
## a long one meets the body far beyond its wielder's foot and is not touched. And where the cutting arm, at full
## stretch, still stops short of the place the reach asked for (`_au_reach`), the knight leans in from the hips.
const STRIDE_BEHIND := 0.3    # metres (body space) the leading ankle stays behind the blade's contact point
const STRIDE_MIN := 0.12      # ... but no nearer its own hip joint than this, over the ground
const LEAN_MAX := 0.26        # radians a cut may lean in from the hips (0.55 folded the knight in half: feel pass 8)
const TRUNK_MAX := 0.56       # radians the trunk, hips to neck, may be pitched forward in all by that lean (32 degrees)
const DRIVE_MAX := 0.28       # metres the hips may be driven forward over the planted feet before any lean
const DRIVE_ROOM := 0.1       # metres of floor the driven trunk keeps from the other's (the duel's own floor is 0.06)
const DRIVE_RATE := 3.5       # m/s into it
const DRIVE_BACK := 0.9       # m/s out of it
const LEAN_RATE := 6.0        # rad/s into it
const LEAN_BACK := 1.5        # rad/s out of it (held through a flurry, not a bow per cut)
const LEAN_REACH := 0.7       # metres: a body further off than what the arm and this could not give is not leaned at (eased out over 0.3 m more)
var cut_open := false         # the cut in hand is into an opening (`Duel`): only those lean in
var _cut_lean := 0.0
var _cut_drive := 0.0
## How far the trunk is pitched toward the opponent, hips to neck (radians; 0 upright).
func trunk_pitch() -> float:
	var d := skin.point("Neck") - skin.point("Hips")
	return atan2(-d.z, d.y)
func _feet_short() -> void:
	var want := 0.0
	var drive := 0.0
	if owned and feel and mirror > 0.0 and _au.has("pc"):
		var w := smoothstep(float(_au.from), float(_au.hit), _au_t)
		var lim := -(_au.pc as Vector3).z - STRIDE_BEHIND
		var rise := 0.0
		var put := {}
		for side: String in ["Left", "Right"]:
			var hip := skin.point(side + "UpLeg")
			var an := skin.point(side + "Foot")
			var allow := maxf(lim, -hip.z + STRIDE_MIN)
			if w <= 0.0 or -an.z <= allow:
				continue
			var z2 := -lerpf(-an.z, allow, w)
			var dy := hip.y - an.y
			rise = maxf(rise, sqrt(maxf(dy * dy + (an.z - hip.z) * (an.z - hip.z) - (z2 - hip.z) * (z2 - hip.z), dy * dy)) - dy)
			put[side] = Vector3(an.x, an.y, z2)
		if not put.is_empty():
			skin.shift_hips(Vector3(0, rise, 0))
			for side: String in ["Left", "Right"]:
				var an2: Vector3 = put.get(side, skin.point(side + "Foot"))
				if not put.has(side):
					var hip2 := skin.point(side + "UpLeg")
					var far := skin.leg_len(side) * 0.98
					var room := far * far - (an2.x - hip2.x) * (an2.x - hip2.x) - (an2.y - hip2.y) * (an2.y - hip2.y)
					if (an2.z - hip2.z) * (an2.z - hip2.z) <= room:
						continue
					an2.z = hip2.z + signf(an2.z - hip2.z) * sqrt(maxf(room, 0.0))
				skin.move_foot(side, an2)
		if cut_open:
			# (what the arm was not asked for, or could not give, is the body's: held like the reach through the contact
			# and let go after it. First the hips are driven forward over the planted feet, as far as the rear leg
			# reaches: a deeper lunge, the trunk as upright as the clip has it. Then a lean from the hips, but never to
			# a trunk pitched more than TRUNK_MAX in all: pass 7's 0.55 rad on top of a lunge's own 35 degrees folded
			# the knight to 65-87 degrees, helmet at the floor and the blade's point on the paving)
			var hit := float(_au.hit)
			var held := 1.0 if _au_t < hit else 1.0 - smoothstep(hit + 0.12 + float(_au.linger) * 0.4, hit + 0.4 + float(_au.linger) * 0.4, _au_t)
			var need := (maxf(-skin.reach_short.z, 0.0) + float(_au.get("reach_miss", 0.0))) * held
			if need > 0.0 and need < LEAN_REACH + 0.3:
				need *= clampf(1.0 - (need - LEAN_REACH) / 0.3, 0.0, 1.0)
				drive = minf(need, DRIVE_MAX)
				var h := (_au.pc as Vector3).y - skin.point("Hips").y
				if h > 0.2:
					want = clampf((need - drive) / maxf(h, 0.35), 0.0, LEAN_MAX)
	var m := _feet_mode()
	if m > 1:
		_cut_lean = 0.0      # (a sidestep, a roll or a foe's blow has its own feet and its own change of pose)
		_cut_drive = 0.0
		return
	var dt := get_process_delta_time() * time_scale
	_cut_drive = move_toward(_cut_drive, drive, (DRIVE_RATE if drive > _cut_drive else DRIVE_BACK) * dt)
	_cut_lean = move_toward(_cut_lean, want, (LEAN_RATE if want > _cut_lean else LEAN_BACK) * dt)
	if _cut_drive > 0.001 or _cut_lean > 0.001:
		# (the clip's own pitch counts: a clip already bowed past TRUNK_MAX is leaned no further, at once)
		var d := minf(_cut_drive, skin.drive_room())
		for c: Node in get_parent().get_children():
			if c != self and c is FighterRig and (c as FighterRig).skin and (c as FighterRig).skin.ok and (c as FighterRig).visible:
				d = minf(d, maxf(body_gap(self, c as FighterRig) - DRIVE_ROOM, 0.0))      # (never into the other's trunk)
		skin.lean_hips(minf(_cut_lean, maxf(TRUNK_MAX - trunk_pitch(), 0.0)), d)

## A foe's feet stay out of the knight's legs (feel pass 9, CF39): a foe steps to its striking distance by its trunk,
## and a broad one's wind-up stance then stood its leading foot 0.2-0.3 m past the knight's and in it (the Rampart
## Brute for a third of its wind-ups, the Hollow Soldier). Its foot, as the clip has it, is drawn back along the line
## between the two until TOE_ROOM of floor is left before the knight's nearest leg; the hips ride higher by what keeps
## that knee as bent as the clip has it, and the other foot comes in under them if its leg would no longer reach. The
## trunk and the blow are where they were.
const TOE_ROOM := 0.05        # metres (per scale) of floor left between a foe's foot and the knight's legs
const LUNGE_KEEP := 0.1       # metres (per scale) a spent foe's front foot may stand ahead of its own trunk's front
const TOE_MAX := 0.4          # metres (body space) a foot may be drawn back for it
const TOE_RATE := 2.5         # m/s (body space) into and out of it
var _toe := {"Left": 0.0, "Right": 0.0}
func _feet_clear(dt: float) -> void:
	if not (owned and feel and mirror < 0.0 and combat_steps) or skin == null or not skin.ok or cfg.get("wraith", false):
		return
	var want := {"Left": 0.0, "Right": 0.0}
	var u := Vector3.ZERO
	var g := body.global_transform
	if mode != Mode.DEAD and mode != Mode.ROAR and get_parent() != null:
		for c: Node in get_parent().get_children():
			var k := c as FighterRig
			if k == null or k == self or k.mirror < 0.0 or k.skin == null or not k.skin.ok or not k.visible or k.mode == Mode.DEAD:
				continue
			u = k.global_position - global_position
			u.y = 0.0
			var sh := leg_shapes(true)      # (this pose's own shins and feet, at their armour's size)
			_sil_frame = -1
			_legs_frame = -1
			if u.length() < 0.01 or k.leg_shapes().size() < 8 or sh.size() < 8:
				continue
			u = u.normalized()
			var lim := k.leg_back(u) - TOE_ROOM * scale.x
			for i: int in 2:
				var e := -1e9
				for j: int in [4 + i, 6 + i]:
					e = maxf(e, maxf((sh[j][0] as Vector3).dot(u), (sh[j][1] as Vector3).dot(u)) + float(sh[j][2]))
				# (and its knee: a foot drawn back brings the knee back by about half as much)
				var th := maxf((sh[2 + i][0] as Vector3).dot(u), (sh[2 + i][1] as Vector3).dot(u)) + float(sh[2 + i][2])
				var over := maxf(e - lim, 2.0 * (th - lim))
				if clear_spent and not old_wind and _mass() <= 0.0:
					# (a foe spent in a deep lunge, the knight coming in to cut it: its front foot stood 0.66 m nearer than
					# its trunk and the leg floor held the knight that far off, twin blades landing 0.16-0.25 m short of the
					# Banneret: CF41, feel pass 10. The foot is drawn in to LUNGE_KEEP ahead of its own trunk. A man-sized foe's
					# only: a giant is cut at the thigh, and with its foot drawn in the knight stood in against its bulk)
					var front := -1e9
					for tp: Vector3 in trunk_line():
						front = maxf(front, tp.dot(u))
					over = maxf(over, e - (front + body_radius() + LUNGE_KEEP * scale.x))
				want["Left" if i == 0 else "Right"] = clampf(over / maxf(scale.x, 0.01), 0.0, TOE_MAX)
	var any := false
	for side: String in ["Left", "Right"]:
		_toe[side] = move_toward(float(_toe[side]), float(want[side]), TOE_RATE * dt)
		any = any or float(_toe[side]) > 0.001
	if not any or u == Vector3.ZERO:
		return
	var back := (g.basis.inverse() * -u)
	back.y = 0.0
	back = back.normalized()
	var rise := 0.0
	var put := {}
	for side: String in ["Left", "Right"]:
		if float(_toe[side]) <= 0.001:
			continue
		var hip := skin.point(side + "UpLeg")
		var an := skin.point(side + "Foot")
		var an2 := an + back * float(_toe[side])
		var dy := hip.y - an.y
		var h0 := Vector2(an.x - hip.x, an.z - hip.z).length_squared()
		var h1 := Vector2(an2.x - hip.x, an2.z - hip.z).length_squared()
		rise = maxf(rise, sqrt(maxf(dy * dy + h0 - h1, dy * dy)) - dy)
		put[side] = an2
	skin.shift_hips(Vector3(0, rise, 0))
	for side: String in ["Left", "Right"]:
		var an3: Vector3 = put.get(side, skin.point(side + "Foot"))
		var hip2 := skin.point(side + "UpLeg")
		var far := skin.leg_len(side) * 0.98
		var flat := Vector2(an3.x - hip2.x, an3.z - hip2.z)
		var room := far * far - (an3.y - hip2.y) * (an3.y - hip2.y)
		if flat.length_squared() > room:
			# (a leg that would no longer reach: its foot comes in under the hips)
			flat = flat.normalized() * sqrt(maxf(room, 0.0))
			an3 = Vector3(hip2.x + flat.x, an3.y, hip2.z + flat.y)
		elif not put.has(side):
			continue
		skin.move_foot(side, an3)
	_sil_frame = -1      # (the figure as now drawn is measured afresh)
	_legs_frame = -1

const REEL_STANCE := 0.3      # metres (rig) from the hips, over the ground, a struck knight's feet are kept within
const REEL_STEP := 0.1        # metres (rig) a struck knight's foot may be from its place before it steps
const HIT_HOLD := 0.5         # metres (rig) a reeling foe's planted foot may be from the reaction's own before it steps
func _feet_step(dt: float) -> void:
	var xf := body.global_transform
	var inv := xf.affine_inverse()
	var s := maxf(scale.x, 0.01)
	var yaw_w := global_rotation.y + body.rotation.y
	var vel := (xf.origin - _ft_prev) / dt if dt > 0.0 else Vector3.ZERO
	_ft_prev = xf.origin
	if vel.length() > 30.0 * s:
		vel = Vector3.ZERO
		_ft.clear()
	var speed := Vector2(vel.x, vel.z).length() / s
	_ft_still = (_ft_still + dt) if speed < 0.05 else 0.0
	var worst := ""
	var worst_e := 0.0
	var busy := false
	var home := {}
	# (the knight rocked back by a blow keeps both feet under him: the reactions throw the front leg out straight and
	# sit the body back over the other, and with the feet planted where they stood that read as a one-legged pose held
	# for a quarter of a second, not a man taking a heavy blow: CF39, feel pass 10. Each foot's place is kept within
	# REEL_STANCE of the hips over the ground, and the foot left out in front steps back under him at once)
	var reel := owned and feel and combat_steps and mirror > 0.0 and _hit_n != "" and _au.is_empty() and not old_wind
	for side: String in ["Left", "Right"]:
		var h: Vector3 = skin.point(side + "Foot")
		h.y = 0.0
		var hw: Vector3 = xf * h
		if reel:
			var hp: Vector3 = xf * skin.point("Hips")
			var off := Vector2(hw.x - hp.x, hw.z - hp.z).limit_length(REEL_STANCE * s)
			hw = Vector3(hp.x + off.x, hw.y, hp.z + off.y)
		home[side] = hw
		if not _ft.has(side):
			_ft[side] = {"at": hw, "yaw": yaw_w + skin.foot_yaw(side), "step": false, "t": 0.0, "dur": 0.2, "from": hw, "fyaw": 0.0, "lift": 0.06}
		var f: Dictionary = _ft[side]
		if f.step:
			busy = true
		else:
			var e := Vector2(hw.x - (f.at as Vector3).x, hw.z - (f.at as Vector3).z).length() / s
			if e > worst_e:
				worst_e = e
				worst = side
	# (a foe reeling from a cut keeps its feet where they stand: the paired reactions change the leading leg from one
	# cut to the next, 0.4-0.7 m of floor each way, and the leg that came forward put the knight back half a metre
	# through the leg floor in the middle of a flurry, the next cut landing 0.11 m off: CF23, feel pass 9. A foot
	# left more than HIT_HOLD behind still steps)
	var hold := owned and feel and combat_steps and mirror < 0.0 and _hit_n != "" and _au.is_empty()
	if worst != "" and dt > 0.0 and worst_e > (HIT_HOLD if hold else (REEL_STEP if reel else ((0.05 if combat_steps else 0.025) if _ft_still > 0.3 else 0.17))) and (not busy or worst_e > 0.42):
		var f2: Dictionary = _ft[worst]
		f2.step = true
		f2.t = 0.0
		f2.dur = clampf(0.24 - speed * 0.05, 0.12, 0.24) if not reel else 0.13
		f2.from = f2.at
		f2.fyaw = f2.yaw
		f2.lift = clampf(0.04 + worst_e * 0.2, 0.05, 0.12)
	var need := 0.0
	var put := {}
	for side: String in ["Left", "Right"]:
		var f: Dictionary = _ft[side]
		var lift := 0.0
		if f.step:
			f.t = float(f.t) + dt
			var u := clampf(float(f.t) / float(f.dur), 0.0, 1.0)
			var to: Vector3 = (home[side] as Vector3) + Vector3(vel.x, 0, vel.z) * 0.09      # it lands a little ahead of the body's travel
			if loco and not combat_steps:
				# (out of a fight the place it lands is chosen by the middle of the step: a body still turning over it does
				# not drag the last of the way along the floor)
				if u < 0.55 or not f.has("to"):
					f["to"] = to
				to = f.to
			f.at = (f.from as Vector3).lerp(to, smoothstep(0.18, 0.82, u))      # it travels while it is off the floor
			f.yaw = lerp_angle(float(f.fyaw), yaw_w + skin.foot_yaw(side), u)
			lift = pow(sin(PI * u), 0.6) * float(f.lift)
			if u >= 1.0:
				f.step = false
				_step_len = Vector2((f.at as Vector3).x - (f.from as Vector3).x, (f.at as Vector3).z - (f.from as Vector3).z).length() / s
				if _ft_still < 0.3:
					_footfall(side)      # (a foot set down to square the stance of a figure that is standing is not a step)
		var at_b: Vector3 = inv * (f.at as Vector3)
		at_b.y = (inv * Vector3((f.at as Vector3).x, (float(_foot_ground(f.at, xf.basis)[0]) if loco else float(ground.call((f.at as Vector3).x, (f.at as Vector3).z))), (f.at as Vector3).z)).y if ground.is_valid() else 0.0
		need = maxf(need, -at_b.y)
		put[side] = [at_b, lift, clampf(wrapf(float(f.yaw) - (yaw_w + skin.foot_yaw(side)), -PI, PI), -0.7, 0.7)]
		need = maxf(need, skin.point(side + "UpLeg").distance_to(at_b + Vector3(0, skin.ankle_height(side) + lift, 0)) - skin.leg_len(side) * 0.97)
	# (out of a fight the hips settle onto a lower step over a quarter of a second, not in two frames)
	_ft_drop = lerpf(_ft_drop, clampf(need, 0.0, 0.16), (1.0 - exp(-dt * 9.0)) if (loco and not combat_steps and dt > 0.0) else 0.5)
	if _ft_drop > 0.002 or absf(_shift_x) > 0.0005:
		# (at ease the weight goes over one leg: the hips move over that foot, the feet stay where they stand)
		skin.shift_hips(Vector3(_shift_x, -_ft_drop - absf(_shift_x) * 0.25, 0))
	for side: String in ["Left", "Right"]:
		skin.step_foot(side, put[side][0], put[side][1], put[side][2])

## A foe's authored blow: a foot the clip has on the floor stays where it came down in the world, whatever the clip's
## in-place body does over it (the packs' `_IP` attacks drag a planted foot across the floor as the hips travel); a foot
## the clip lifts goes with the clip, eased from where it stood. A planted foot the clip has left far behind steps
## (lifted) to the clip's place. The hips drop if a leg cannot reach.
var _fl := {}                 # side -> {lock, at (world), w (0..1 how much the foot keeps its place), from, t (step time)}
const FL_LIFT := 0.045        # metres above its standing height at which the clip's foot counts as lifted
const FL_STEP := 0.3          # metres (rig) a planted foot may lag the clip's before it steps

func _feet_clip(dt: float) -> void:
	var xf := body.global_transform
	var inv := xf.affine_inverse()
	var s := maxf(scale.x, 0.01)
	var need := 0.0
	var put := {}
	for side: String in ["Left", "Right"]:
		var c: Vector3 = skin.point(side + "Foot")      # where the clip has the ankle (rig body space)
		var cw: Vector3 = xf * c
		var lifted := c.y > skin.ankle_height(side) + FL_LIFT
		if not _fl.has(side):
			_fl[side] = {"lock": not lifted, "at": Vector3(cw.x, global_position.y, cw.z), "w": 0.0 if lifted else 1.0, "from": cw, "t": 9.0}
		var f: Dictionary = _fl[side]
		var at_b: Vector3 = inv * (f.at as Vector3)
		var lag := Vector2(at_b.x - c.x, at_b.z - c.z).length()
		var cv: float = Vector2(c.x - (f.get("pc", c) as Vector3).x, c.z - (f.get("pc", c) as Vector3).z).length() / maxf(dt, 0.001)
		f.pc = c
		if f.lock and (lifted or lag > FL_STEP):
			f.lock = false       # the clip lifts it, or has left it too far behind: it steps to the clip's foot
			f.from = f.at
			f.t = 0.0
			f.land = 0.0
		f.t = float(f.t) + dt
		var p := c
		if f.lock:
			var lb: Vector3 = inv * (f.at as Vector3)
			p = Vector3(lb.x, c.y, lb.z)
		else:
			# a step: off the floor at once, carried to wherever the clip's foot is going, set down once that has stopped
			if float(f.t) >= 0.18 and cv < 0.5 and not lifted:
				f.land = minf(1.0, float(f.land) + dt / 0.1)
			var u := smoothstep(0.0, 1.0, float(f.t) / 0.18)
			var fb: Vector3 = inv * (f.from as Vector3)
			var up := 0.075 * smoothstep(0.0, 0.07, float(f.t)) * (1.0 - float(f.land))
			p = Vector3(lerpf(fb.x, c.x, u), maxf(c.y, skin.ankle_height(side) + up), lerpf(fb.z, c.z, u))
			if float(f.land) >= 1.0:
				f.lock = true    # down again: it stays here
				f.at = Vector3(cw.x, global_position.y, cw.z)
		put[side] = p
		need = maxf(need, skin.point(side + "UpLeg").distance_to(p) - skin.leg_len(side) * 0.98)
	_ft_drop = lerpf(_ft_drop, clampf(need, 0.0, 0.14), 0.5)
	if _ft_drop > 0.002:
		skin.shift_hips(Vector3(0, -_ft_drop, 0))
	for side: String in ["Left", "Right"]:
		skin.move_foot(side, put[side])

## A planted foot in the clip is planted in the world: what each foot does along the line of travel is scaled as the
## travel itself is (the clip covers about two metres, the duel's sidestep 1.25).
func _feet_dodge() -> void:
	var along := Vector3(signf(_dodge_side), 0, 0)
	for side: String in ["Left", "Right"]:
		var l: Vector3 = skin.point(side + "Foot")
		if not _dg.has(side):
			_dg[side] = l
		skin.move_foot(side, l - along * (l - (_dg[side] as Vector3)).dot(along) * (1.0 - float(_dg.get("s", 1.0))))

func _feet_walk(dt: float) -> void:
	var xf := body.global_transform
	var inv := xf.affine_inverse()
	var s := maxf(scale.x, 0.01)
	var put := {}
	var floor_lo := 1e9
	var pitch := atan(_slope_now)
	for side: String in ["Left", "Right"]:
		var a: Vector3 = skin.point(side + "Foot")
		var up: float = a.y - skin.ankle_height(side)      # how far the pose has this ankle above where it stands
		var w: Vector3 = xf * Vector3(a.x, 0, a.z)
		if not _fw.has(side):
			_fw[side] = {"lock": false, "at": w, "off": Vector3.ZERO}
		var f: Dictionary = _fw[side]
		# (a figure turned on the spot, as in a menu, is not held by its feet: they lock only while it travels or stands on terrain)
		# (while the stride is only beginning or dying away the pose is part stance, part walk: both feet count as down)
		var wa := 1.0 if _tn != "" else _walk_amount      # (a turn on the spot from a clip lifts its feet as a full stride does)
		var down := up < 0.035 + 0.1 * (1.0 - smoothstep(0.3, 0.8, wa))
		if loco and f.lock and up < 0.06 + 0.1 * (1.0 - smoothstep(0.3, 0.8, wa)):
			down = true      # (a planted foot is let go only once the stride has really lifted it: one that the clip barely raises, as at a stop, is not skimmed along the floor)
		if not down:
			f["air"] = maxf(float(f.get("air", 0.0)), up)
		if down and not f.lock and not f.has("hop"):
			# the foot has come down after being up: that is the step, and the one place it is heard
			if float(f.get("air", 0.0)) > 0.025 and _walk_amount > 0.3:
				_footfall(side)
			f["air"] = 0.0
			f.lock = true
			f.at = w + (f.off as Vector3)
			f.off = Vector3.ZERO
		elif f.lock and (not down or (Vector2(w.x - (f.at as Vector3).x, w.z - (f.at as Vector3).z).length() > (0.45 if _gait == WALK_CLIP else 1.1) * s and (_walk_amount > 0.5 or not loco))):      # (a jog's planted foot is passed by twice as far)
			# (coming to a stand, a foot left behind is not dragged in along the floor: the stance steps it in, lifted)
			f.lock = false
			f.off = (f.at as Vector3) - w
			if loco and down:
				# (left behind by the stride while still on the floor, as at a start from a stand: it is picked up and
				# carried to the stride's place in a quick step, not drawn across the ground)
				f["hop"] = 0.0
				f["off0"] = f.off
		if not f.lock:
			if f.has("hop"):
				f.hop = minf(1.0, float(f.hop) + dt / 0.26)
				f.off = (f.off0 as Vector3) * (1.0 - smoothstep(0.15, 0.85, float(f.hop)))
				if float(f.hop) >= 1.0:
					f.erase("hop")
			else:
				f.off = (f.off as Vector3) * exp(-dt * 12.0)
			f.at = w + (f.off as Vector3)
		var at: Vector3 = f.at
		var gy: float = float(ground.call(at.x, at.z)) if ground.is_valid() else xf.origin.y
		var fp := pitch
		if ground.is_valid() and loco:
			# the whole foot stands on the ground: heel and ball, so a foot over a step's edge is on the step, not in it;
			# a foot in the air rises ahead of a step it is coming to (and never drops into the gap at once)
			var fg := _foot_ground(at, xf.basis)
			if f.lock:
				if not f.has("gy"):
					f["gy"] = fg[0]
				# (set down from wherever the swing had it: the last of the way onto a lower step is eased, not dropped)
				var c0: float = float(f.get("sy", f.gy))
				f["sy"] = move_toward(c0, float(f.gy), dt * 1.6) if dt > 0.0 else float(f.gy)
				gy = float(f.sy)
			else:
				f.erase("gy")
				var fwd: Vector3 = -xf.basis.z.normalized()
				var ahead := float(ground.call(at.x + fwd.x * 0.28 * s, at.z + fwd.z * 0.28 * s))
				var want := maxf(float(fg[0]), ahead)
				var cur: float = float(f.get("sy", want))
				f["sy"] = move_toward(cur, want, dt * (2.4 if want > cur else 1.2)) if dt > 0.0 else want
				gy = maxf(float(f.sy), float(fg[0]))
			fp = float(fg[1])
		else:
			f.erase("gy")
		var b: Vector3 = inv * Vector3(at.x, gy, at.z)
		if f.lock or not loco:
			floor_lo = minf(floor_lo, b.y)      # (a foot in the air does not pull the hips down to where it is going)
		var hop_up := sin(PI * float(f.hop)) * 0.075 if f.has("hop") else 0.0
		put[side] = [Vector3(b.x, b.y + a.y + hop_up, b.z), fp * clampf(1.0 - up / 0.08, 0.0, 1.0)]
	# the hips come down to the lower foot (the higher knee bends more), never up past where the pose has them
	var drop := clampf(floor_lo, -0.3, 0.0) if floor_lo < 1e8 else 0.0
	for side: String in ["Left", "Right"]:
		drop = minf(drop, -(skin.point(side + "UpLeg").distance_to(put[side][0]) - skin.leg_len(side) * 0.985))
	if loco and dt > 0.0:
		# (down onto a lower step at no more than a metre a second: the hips sink with the stride, they do not drop)
		var want_d := clampf(drop, -0.35, 0.0)
		var nd := lerpf(_ft_drop, want_d, 1.0 - exp(-dt * (8.0 if want_d < _ft_drop else 14.0)))
		_ft_drop = maxf(nd, _ft_drop - 1.0 * dt) if want_d < _ft_drop else nd
	else:
		_ft_drop = lerpf(_ft_drop, clampf(drop, -0.35, 0.0), 1.0 - exp(-dt * 12.0)) if dt > 0.0 else _ft_drop
	if absf(_ft_drop) > 0.002:
		skin.shift_hips(Vector3(0, _ft_drop, 0))
	for side: String in ["Left", "Right"]:
		skin.move_foot(side, put[side][0], put[side][1])

# ---------------------------------------------------------------- carried at rest; the shield slung for a roll
var rest_carry := false       # standing out of combat: sword low at the side instead of the upright guard (story scenes)
var _dock_w := 0.0            # 1: the shield is on the back (a roll), 0: on the arm
var _dock_lift := 0.0         # metres the body is raised so that it rolls over the slung board, not through it

## The blade of a sword carried on the walk: the point down beside the leg and a little forward, swinging a little with
## the arm that holds it. (PT03: it was carried all but level, point ahead like a lance; seen from the side or behind it
## read as a tail.)
func _carry_dir(clip_dir: Vector3) -> Vector3:
	var d := (Vector3(0.16, -0.3, -0.94) if not loco else CARRY_BLADE).normalized()      # (clear of the thigh that swings past the hand, and of the bulkiest greaves)
	return d.slerp(clip_dir, 0.12).normalized() if d.dot(clip_dir) > -0.9 else d

## For a roll a strapped shield is slung onto the back (between the shoulders, face outward) so that nothing of it
## passes through the tumbling body; it comes back onto the arm as the knight rises.
func _dock(held: Transform3D, caps: Array) -> Transform3D:
	# (kept on the back until the roll clip has let go of the body: the legs are still tucked for the first frames after it)
	var slung: bool = polish and (_au_state == "roll" or (not old_shield and _dock_w > 0.5 and _whole_w > 0.12))
	_dock_w = lerpf(_dock_w, 1.0 if slung else 0.0, 0.55 if CamDirector.old_roll else 0.8)      # (two frames, not four: it passes through the arm on the way)
	if _dock_w < 0.01:
		_dock_w = 0.0
		return held
	var t: Basis = skin.turn("Spine1")
	var fwd := (t * Vector3(0, 0, -1)).normalized()
	var up := (t * Vector3.UP).normalized()
	var b := Basis(up.cross(fwd).normalized(), up, fwd)
	var c: Vector3 = skin.point("Spine1") - fwd * (float(caps[1][2]) + 0.15) + up * 0.02
	return held.interpolate_with(Transform3D(b, c - b * _sh_c), smoothstep(0.0, 1.0, _dock_w))

## Behind a raised shield the sword keeps its own guard (the pack's block holds it low and level across the body).
func _block_guard() -> bool:
	return _stance_on() and has_shield

# ================================================================ locomotion pass: breathing, at ease, turning on the spot (2026-11-28)
## How winded the figure is, 0 (calm) to 1 (spent). Blows, sidesteps, rolls and wounds raise it (`exert`); it falls back
## over about ten seconds of rest. It decides how much breathing shows: calm, the chest and head barely move (a breath
## every four to five seconds, under a centimetre); spent, the packs' stances heave as they were authored.
## `injury` (0..1, a screen may set it from lost health) and `breath_hold` (0..1, a scene's own call for heavy
## breathing; < 0 none) keep it up. Only the knight (mirror > 0) is calmed: foes keep their authored idles.
## `--oldloco` (or `FighterRig.loco = false`) plays what was there before this pass, for before/after recordings.
static var loco: bool = not OS.get_cmdline_user_args().has("--oldloco")
var exertion := 0.0
var injury := 0.0
var breath_hold := -1.0
const EASE_CLIP := "idle"      # the free library's relaxed standing idle (UAL1 Idle_Loop), body only
const EASE_W := 0.45
const CARRY_BLADE := Vector3(0.14, -0.8, -0.58)   # the sword on the walk: point down and a little forward, out from the thigh (normalised where used)
const EASE_BLADE := Vector3(0.36, -0.82, -0.44)     # the at-ease sword: down, a little out to the sword side and forward (PT03: it stood 40 degrees out to the side), the point by the foot, clear of thigh and greave (normalised where used)
const CALM_MOTION := 0.12      # share of an idle loop's own motion played when calm (SkinDriver.idle_motion)
const CALM_RATE := 0.32        # and of its pace (the packs' 1.33 s loop becomes about 4.2 s)
const EXERT_FALL := 10.0       # seconds for exertion to fall to a third
var _breath_ph := 0.0
var _breath_amt := 0.0         # the need for breath as shown, eased
var _breath_ask := 0.0         # seconds until the next audible breath may be asked for
var _glance := Vector2.ZERO    # the head's slow look about, at ease (yaw, pitch)
var _glance_to := Vector2.ZERO
var _glance_t := 4.0
var _shift_x := 0.0            # weight carried over one leg, at ease (metres of hip shift)
var _shift_to := 0.0
var _shift_t := 6.0
var _face_off := 0.0           # the body's yaw behind the rig's own, while it turns on the spot
var _yaw_prev := 0.0
var _yaw_ok := false
var _rng_ease: RandomNumberGenerator

func exert(amount: float) -> void:
	exertion = clampf(exertion + amount, 0.0, 1.0)

## 0..1: how much breath this figure needs at the moment.
func breath_need() -> float:
	var need := maxf(exertion, injury * 0.7)
	if breath_hold >= 0.0:
		need = maxf(need, breath_hold)
	if combat_steps:
		need = maxf(need, 0.18)      # (in a fight the guard is held with some effort, never at rest)
	return clampf(need, 0.0, 1.0)

## 1 for a foe (its authored idles untouched); for the knight, how much of the old breathing to keep.
func _breath_scale() -> float:
	if mirror < 0.0 or not polish or not loco:
		return 1.0
	return lerpf(0.25, 1.0, _breath_amt)

## The procedural breath: how far the hands rise with it this frame (metres).
func _breathe_y() -> float:
	if mirror < 0.0 or not polish or loop_period > 0.0 or not loco:
		return _osc(1.7) * 0.012
	return sin(_breath_ph) * lerpf(0.003, 0.012, _breath_amt)

## Standing out of combat as the knight: the relaxed stance (not in a menu that poses the figure itself).
func _at_ease() -> bool:
	return polish and loco and mirror > 0.0 and not combat_steps and skin != null and skin.ok and get("idle_clip") == null \
		and mode == Mode.GUARD and test_clip == "" and not cfg.get("wraith", false)

func _breath_tick(dt: float) -> void:
	if dt <= 0.0:
		return
	exertion *= exp(-dt / EXERT_FALL)
	var need := breath_need()
	_breath_amt = lerpf(_breath_amt, need, 1.0 - exp(-dt * (3.0 if need > _breath_amt else 0.6)))
	_breath_ph += dt * lerpf(1.4, 2.6, _breath_amt)      # (4.5 s a breath calm, 2.4 s spent)
	if skin != null and skin.ok and mirror > 0.0 and polish and loco:
		skin.idle_motion = lerpf(CALM_MOTION_RIG if _rig_on() else CALM_MOTION, 1.0, _breath_amt)
		skin.idle_rate = lerpf(CALM_RATE_RIG if _rig_on() else CALM_RATE, 1.0, _breath_amt)
		if _rig_on() and _at_ease():
			# (the relaxed idle is a calm stand as it was made: most of it is played, a breath every four seconds)
			skin.idle_motion = lerpf(EASE_MOTION, 1.0, _breath_amt)      # RIGMARK
			skin.idle_rate = lerpf(EASE_RATE, 1.0, _breath_amt)
	# heard only when it is needed, and seldom (Sfx.breath has its own 14 s gate)
	_breath_ask -= dt
	if _breath_ask <= 0.0:
		_breath_ask = 2.0
		if loco and mirror > 0.0 and need >= 0.55 and visible and (combat_steps or footsteps) and mode != Mode.DEAD:
			Sfx.breath(str(Game.profile.get("body", "m")), need)
	_ease_tick(dt)

## At ease the knight is never a statue and never a loop: now and then the weight goes over onto the other leg, and the
## eyes move off and back (each after 6 to 13 s, at random); between them nothing but the slow breath moves.
func _ease_tick(dt: float) -> void:
	if _rng_ease == null:
		_rng_ease = RandomNumberGenerator.new()
		_rng_ease.seed = get_instance_id()
		_shift_t = _rng_ease.randf_range(3.0, 7.0)
	var on: bool = _at_ease() and _walk_amount < 0.05 and not Game.settings.reduce_motion
	if on:
		_shift_t -= dt
		if _shift_t <= 0.0:
			_shift_t = _rng_ease.randf_range(6.0, 13.0)
			_shift_to = (0.016 if _shift_to <= 0.0 else -0.016) * _rng_ease.randf_range(0.6, 1.0)
			if _rig_on() and SkinDriver.has_clip(EASE_CLIP_B):
				# (rig pass) the weight goes over by giving way to the second standing idle and back, not by a coded shift
				_shift_to = 0.0
				_ease_mix_to = 0.0 if _ease_mix_to > 0.0 else _rng_ease.randf_range(0.25, 0.45)
		_glance_t -= dt
		if _glance_t <= 0.0:
			_glance_t = _rng_ease.randf_range(5.0, 11.0)
			_glance_to = Vector2(_rng_ease.randf_range(-0.22, 0.22), _rng_ease.randf_range(-0.04, 0.06)) if _glance_to == Vector2.ZERO else Vector2.ZERO
	else:
		_shift_to = 0.0
		_glance_to = Vector2.ZERO
	_shift_x = lerpf(_shift_x, _shift_to, 1.0 - exp(-dt * 1.6))
	_glance = _glance.lerp(_glance_to, 1.0 - exp(-dt * 1.8))

## Turning on the spot: the rig's facing may be set at once by whoever moves it; the body follows at a person's pace
## (up to about 190 degrees a second, easing in and out) and the feet step round under it (`_feet_step`). A change of
## more than 115 degrees in one frame is a cut and is taken at once.
func _turn_tick(dt: float, on: bool) -> void:
	var yaw := global_rotation.y
	if not _yaw_ok or not on or not loco:
		_yaw_prev = yaw
		_yaw_ok = true
		_face_off = 0.0
		_tn = ""
		return
	var d := wrapf(yaw - _yaw_prev, -PI, PI)
	_yaw_prev = yaw
	if absf(d) > 2.0:
		_face_off = 0.0
		return
	_face_off = clampf(_face_off - d, -2.6, 2.6)
	if _turn_clip_tick(d, dt):
		return
	var rate := clampf(absf(_face_off) * 5.0, 0.4, 3.3)
	_face_off = move_toward(_face_off, 0.0, rate * dt)

## The ground under a whole foot whose ankle is at `at` (world): [height it stands at, toe-up pitch]. Heel and ball are
## both asked; over a step's edge the foot stands on the higher (flat), on a slope it lies along it.
func _foot_ground(at: Vector3, basis: Basis) -> Array:
	var s := maxf(scale.x, 0.01)
	var fwd := (-basis.z).normalized()
	var heel := at - fwd * 0.06 * s
	var ball := at + fwd * 0.16 * s
	var gh := float(ground.call(heel.x, heel.z))
	var gb := float(ground.call(ball.x, ball.z))
	var ga := float(ground.call(at.x, at.z))
	var tip := at + fwd * 0.24 * s
	var gt := float(ground.call(tip.x, tip.z))
	var top := maxf(maxf(ga, gt), maxf(gh, gb))
	var rise := gb - gh
	var pitch := 0.0
	if absf(rise) < 0.22 * s * 0.45 and gt < maxf(gh, gb) + 0.06 * s:
		# (a slope under 24 degrees, and no step's edge under the toes: the foot lies along it; otherwise it stands flat
		# on the highest part of the ground under it)
		pitch = atan(rise / (0.22 * s))
		top = maxf(ga, (gh + gb) * 0.5)
	return [top, pitch]

# ================================================================ rig pass: clips joined in step (2026-11-30)
## docs/ANIMATION_AUDIT.md, section 10. With SkinDriver's two-clip blend the road walk is joined by the bought pack's
## walk start and stop (hips, trunk and legs; the arms stay the relaxed walk's, carrying the sword low), a turn on the
## spot is played from the free library's turns, and the stand at ease gives way between two standing idles.
## `--oldmotion` (SkinDriver.straight false) plays everything as before; `--oldjoin` only the starts, stops and turns.
static var joined: bool = not OS.get_cmdline_user_args().has("--oldjoin")
const START_CLIP := "ss_walk_f_start"
const STOP_CLIP := "ss_walk_f_end"
const START_W := 0.7          # most of the pose the start clip takes (the pack's is a guarded, wide advance; the walk's own stride tempers it)
const STOP_W := 0.65
const TURN_W := 0.9
const TURN_MIN := 0.6         # radians: a smaller turn is the body's own (no clip)
const TURN_PACE := 0.6        # share of the turn clips' own pace (they are an unarmoured figure's)
const EASE_CLIP_B := "idle_talk" # the second standing idle (UAL1 Idle_Talking_Loop, body only: it stands as the first does), for the weight going over
const EASE_W_RIG := 0.55
const CALM_MOTION_RIG := 0.38 # share of a fighting stance's own motion when calm (was 0.12: the stance all but stood still; the packs' heave 5.6 cm)
const CALM_RATE_RIG := 0.4    # and of its pace (the packs' 1.33 s loop becomes 3.3 s)
const EASE_MOTION := 0.65     # share of the relaxed idle's own motion at ease (whole, the head swayed 4 cm; at the old 0.12 it stood still)
const EASE_RATE := 0.6        # pace of the relaxed idle at ease (its 2.5 s loop becomes 4.2 s)
var _pc_prev := ""            # the body clip that is giving way to another, its time and its share
var _pc_prev_t := 0.0
var _pc_mix := 0.0
var _ease_mix := 0.0          # share of the second idle in the stand at ease
var _ease_mix_to := 0.0
var _jn := ""                 # "start" / "stop" while one joins the walk
var _jn_d := 0.0              # start: metres covered since it began; stop: metres left when it began
var _jn_u := 0.0              # how far through it is, 0..1
var _jn_t := 0.0              # seconds since it began
var _jn_mirror := false
var _jn_rest := 9.0           # seconds stood still
var _tn := ""                 # the turn clip in play
var _tn_t := 0.0
var _tn_from := 0.0           # the turn still owed when it began (radians)
var _tn_len := 1.0            # seconds it takes
var _tn_reps := 1             # times the quarter turn is made (twice for an about face)
var _tn_done := 0.0           # share of the turn made

func _rig_on() -> bool:
	return SkinDriver.rigpass and polish and loco and skin != null and skin.ok

## The stand at ease: the relaxed idle, and now and then the second idle taken part of the way and given back (the
## weight goes over onto the other leg as a person's does). Returns the weight of the pair over the procedural stand.
func _ease_blend(dtt: float) -> float:
	if _tn != "" and SkinDriver.has_clip(_tn):
		# a turn on the spot: the turn clip's hips and legs over the idle, its own turn taken out (the rig turns the body)
		var p := clampf(_tn_t / maxf(_tn_len, 0.01), 0.0, 1.0)
		skin.clip2 = _tn
		skin.clip2_t = _turn_time()
		skin.clip2_mix = TURN_W * smoothstep(0.0, 0.18, p) * (1.0 - smoothstep(0.8, 1.0, p))
		skin.clip2_for = EASE_CLIP
		skin.clip2_body = true
		skin.clip2_unyaw = true
		return lerpf(EASE_W_RIG, 1.0, skin.clip2_mix)
	_ease_mix = lerpf(_ease_mix, _ease_mix_to if _walk_amount < 0.05 else 0.0, 1.0 - exp(-dtt * 0.9))
	if _ease_mix > 0.01 and SkinDriver.has_clip(EASE_CLIP_B):
		skin.clip2 = EASE_CLIP_B
		skin.clip2_t = _clock * 0.55      # (it is a figure talking: at half its pace and under half its weight it is a stand that shifts)
		skin.clip2_mix = _ease_mix
		skin.clip2_for = EASE_CLIP
	return EASE_W_RIG

func _join_ok() -> bool:
	return joined and _rig_on() and mirror > 0.0 and _walk_clip_ok() and mode == Mode.GUARD and test_clip == "" \
		and SkinDriver.has_clip(START_CLIP) and SkinDriver.has_clip(STOP_CLIP)

## Called every frame with the ground the body covered: begins a start when the body gathers way from a stand, a stop
## when whoever moves the rig has stopped and the body is coming to rest behind it.
func _join_tick(moved: float, dt: float) -> void:
	if dt <= 0.0:
		return
	if not _join_ok() or not _lag_on and _jn == "stop":
		_jn = ""
	if not _join_ok():
		return
	var s := maxf(scale.x, 0.01)
	var pushed := global_position.distance_to(_last_world) / s > 0.0004      # whoever moves the rig moved it this frame
	_jn_rest = 0.0 if (_speed > 0.08 or pushed) else _jn_rest + dt
	match _jn:
		"":
			if pushed and _walk_amount < 0.12 and _speed < 0.5 and _gait == WALK_CLIP and _since_walk > 0.25:
				# from a stand: the start clip from its first step, then the loop at the stride the start leaves it in
				_jn = "start"
				_jn_t = 0.0
				_jn_d = 0.0
				_jn_u = 0.0
				var total: float = skin.clip_ground_curve(START_CLIP)[32]
				var at := skin.clip_match(WALK_CLIP, START_CLIP, SkinDriver.clip_length(START_CLIP))
				_walk_phase = at / SkinDriver.clip_length(WALK_CLIP) * TAU - total / _stride_now() * PI
			elif not pushed and _walk_amount > 0.8 and _gait == WALK_CLIP and Vector2(_lag.x, _lag.z).length() > 0.2:
				# the rig has stopped: the body has about half a pace still to go. The stop clip is made for one foot;
				# played left for right when the stride is nearer the other
				_jn = "stop"
				_jn_t = 0.0
				_jn_d = Vector2(_lag.x, _lag.z).length()
				_jn_u = 0.0
				var ph := skin.clip_match(WALK_CLIP, STOP_CLIP, 0.0) / SkinDriver.clip_length(WALK_CLIP) * TAU
				_jn_mirror = absf(wrapf(_walk_phase - ph, -PI, PI)) > PI * 0.5
		"start":
			_jn_d += moved
			var total2: float = skin.clip_ground_curve(START_CLIP)[32]
			_jn_u = clampf(_jn_d / maxf(total2, 0.05), 0.0, 1.0)
			if _jn_u >= 1.0 or (not pushed and _speed < 0.15):
				_jn = ""
		"stop":
			_jn_u = maxf(_jn_u, 1.0 - Vector2(_lag.x, _lag.z).length() / maxf(_jn_d, 0.05))
			if pushed or _jn_u > 0.985:
				_jn = ""      # (set off again before coming to rest: the walk takes it straight back)

## The start or stop clip over the walk loop `n` (whole-body walk state): hips, trunk and legs.
func _join_apply(n: String) -> void:
	if _jn == "" or n != WALK_CLIP or not _join_ok():
		return
	skin.clip2_for = n
	skin.clip2_legs = true      # (the pack's start and stop stand bladed, on guard: their legs and the hips' rise and fall are taken, the trunk stays the walk's)
	_jn_t += _pdt * time_scale
	if _jn == "start":
		skin.clip2 = START_CLIP
		skin.clip2_t = skin.clip_time_at(START_CLIP, _jn_d)
		skin.clip2_mix = START_W * (1.0 - smoothstep(0.55, 1.0, _jn_u)) * smoothstep(0.0, 0.12, _jn_t)
	else:
		skin.clip2 = STOP_CLIP
		skin.clip2_mirror = _jn_mirror
		skin.clip2_t = _jn_u * SkinDriver.clip_length(STOP_CLIP)
		skin.clip2_mix = STOP_W * minf(smoothstep(0.0, 0.35, _jn_u), smoothstep(0.0, 0.2, _jn_t))
		# (the stop is seen through: the walk's own weight would die with the pace before the last step is set down)
		skin.clip_w = maxf(skin.clip_w, 1.0 - smoothstep(0.6, 1.0, _jn_u))

## A turn on the spot from a clip. `d`: how far the rig's facing changed this frame. Returns true while the clip leads
## the body round (`_face_off` then follows the clip's own turn, eased as it was authored).
func _turn_clip_tick(d: float, dt: float) -> bool:
	if not (joined and _rig_on() and _at_ease()) or _walk_amount > 0.05 or _speed > 0.25 or _sheath_w > 0.0 or _draw_dir != 0:
		_tn = ""
		return false
	if _tn == "":
		if absf(_face_off) < TURN_MIN:
			return false
		var name := "turn_l90" if _face_off < 0.0 else "turn_r90"
		if not SkinDriver.has_clip(name):
			return false
		# (about face is the quarter turn made twice: the library's half turn spins on its feet in under a second, an
		# unarmoured figure's, and its planted foot slid 19 cm on the woman's body)
		_tn = name
		_tn_reps = 2 if absf(_face_off) > 2.2 else 1
		_tn_t = 0.0
		_tn_done = 0.0
		_tn_from = _face_off
		_tn_len = SkinDriver.clip_length(name) / TURN_PACE * clampf(absf(_face_off) / (PI * 0.5), 0.75, 2.2)
	else:
		_tn_from -= d      # (turned further while turning: the same clip takes the body the rest of the way)
	_tn_t += dt
	var p := clampf(_tn_t / _tn_len, 0.0, 1.0)
	# (the free library's turns begin in its own bladed stance, 59 degrees round: the turn is what the hips do from there)
	var lt := _turn_time()
	var rel := wrapf(SkinDriver.clip_yaw(_tn, lt) - SkinDriver.clip_yaw(_tn, 0.0), -PI, PI) * (1.0 if _tn == "turn_l90" else -1.0)
	var k := minf(floorf(p * _tn_reps), _tn_reps - 1.0)
	_tn_done = maxf(_tn_done, (k + clampf(rel / (PI * 0.5), 0.0, 1.0)) / _tn_reps)
	_face_off = _tn_from * (1.0 - _tn_done)
	if p >= 1.0:
		_tn = ""
		_face_off = 0.0
	return true

## The time in the turn clip now (the quarter turn is played once, or twice for an about face).
func _turn_time() -> float:
	var p := clampf(_tn_t / maxf(_tn_len, 0.01), 0.0, 1.0) * _tn_reps
	return (p - minf(floorf(p), _tn_reps - 1.0)) * SkinDriver.clip_length(_tn)
