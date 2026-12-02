class_name KitSection
## The World Builder's first section (docs/WORLD_BUILDER.md): the Courtyard's barbican, winch yard and gate passage
## (stops 2 to 4, sections 2 and 3 of src/world/court_route.gd) built from the kit (src/world/world_kit.gd) instead of
## the flat planes with drawn blocks. Only with `--worldkit`; the default game is untouched.
##
## What is kept exactly: the floors (CourtRoute.FLOORS: what is walked on), every way and stop, the two portcullises by
## name ("inner", "postern"), the winch and the well where their interactions stand (CourtRoute.SPOTS), the banner over
## the barbican's officer, the doorway into the murder hole, the lamps. What changes is the architecture round them:
## Poly Haven's Modular Fort 01 for the curtain walls, wall-walk arcade, postern and towers; our own gatehouse, vaulted
## passage bays, piers, conduits, seams of old machinery, winch and well; a scanned rock face for the cliff the yard is
## cut into; the Ring's standing stones on the skyline.
##
## Placement is on the kit's 1 m grid except where an existing floor edge is not (noted at the piece).

const YARD := 5.5
const COURT := 4.5

static func _solid(n: Node3D, boxes: Array) -> void:
	# What the dressing treats as masonry (CourtDress.Bins.solid): the kit's walls as plain boxes, never drawn.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in boxes:
		Future._box(st, b[1], b[0])
	var mi := MeshInstance3D.new()
	mi.name = "KitSolid"
	mi.mesh = st.commit()
	mi.visible = false
	n.add_child(mi)

## Section 2: the forecourt and the barbican.
static func barbican(route: CourtRoute, n: Node3D) -> void:
	var s := WorldKit.Set.new(n)
	# the gatehouse on the forecourt, and the passage behind it: two vaulted bays (the passage floor is 5.2 m wide and
	# climbs a metre; the bays stand on the forecourt's level, their walls run down a metre below their pivots)
	s.add("hr_fort_gatehouse", Vector3(0, COURT, -126.0))
	s.add("hr_fort_vault_bay", Vector3(0, COURT, -126.4), 90.0)
	s.add("hr_fort_vault_bay", Vector3(0, COURT + 0.5, -132.4), 90.0)
	# the flank walls out to the lane and to the curtain: thin wall, battered face to the forecourt
	s.add("fort_thin_straight_03", Vector3(-10.6, COURT, -127.4))
	s.add("fort_thin_straight_01", Vector3(4.6, COURT, -127.4))
	s.add("hr_fort_pier", Vector3(-9.6, COURT, -127.4))
	s.add("hr_fort_pier", Vector3(10.6, COURT, -127.4))
	# a boundary stone of the Ring's kind in the forecourt (where the kit's pylon stood)
	s.add("hr_ring_standing_stone", Vector3(-9.5, COURT, -116.0), 30.0, 0.42, "citadel")
	for sx: float in [-1.0, 1.0]:
		s.add("hr_tech_lamp", Vector3(sx * 3.95, COURT + 3.3, -125.86))
		route._lamp(n, Vector3(sx * 3.95, COURT + 3.0, -125.2), Color("#ffd9a0"), 1.6, 8.0, true)
	s.commit()
	_solid(n, [[Vector3(-6.4, 9.0, -127.3), Vector3(3.4, 9.0, 2.6)], [Vector3(6.4, 9.0, -127.3), Vector3(3.4, 9.0, 2.6)],
		[Vector3(-3.55, 8.0, -132.4), Vector3(1.1, 7.0, 12.0)], [Vector3(3.55, 8.0, -132.4), Vector3(1.1, 7.0, 12.0)],
		[Vector3(-7.6, 8.0, -128.4), Vector3(6.0, 7.0, 2.0)], [Vector3(10.6, 8.0, -128.4), Vector3(12.0, 7.0, 2.0)]])
	# occluders, inside solid masonry only (never across an opening that is walked or looked through)
	for o: Array in [[Vector3(-4.0, COURT + 4.7, -127.3), Vector3(0.9, 9.0, 2.2)], [Vector3(4.0, COURT + 4.7, -127.3), Vector3(0.9, 9.0, 2.2)],
			[Vector3(0, COURT + 7.9, -127.3), Vector3(8.6, 2.8, 2.2)], [Vector3(-3.55, COURT + 3.2, -132.4), Vector3(0.9, 7.0, 11.5)],
			[Vector3(3.55, COURT + 3.2, -132.4), Vector3(0.9, 7.0, 11.5)], [Vector3(0, COURT + 7.1, -132.4), Vector3(7.8, 0.6, 11.5)],
			[Vector3(-7.6, COURT + 3.0, -129.0), Vector3(5.8, 6.0, 0.7)], [Vector3(10.6, COURT + 3.0, -129.0), Vector3(11.6, 6.0, 0.7)]]:
		route._occluder(n, o[0], o[1])
	route._clutter(n, -12.0, 12.0, -106.0, -127.0, 62)
	# the banner that still flies beside the gate (the barbican's officer stands under it)
	await route._prop(n, "banner", 4.6, Vector3(-4.25, COURT + 2.6, -125.75), 0.0, 0.0, 0)
	route._lamp(n, Vector3(0, COURT + 3.2, -132.0), Color("#ffc890"), 1.0, 6.0)

## Section 3: the winch yard, the inner gate, the gate passage and the murder hole off it.
static func winch(route: CourtRoute, n: Node3D) -> void:
	var open: bool = Game.profile.get("flags", {}).has("courtyard_gate") if not Game.profile.is_empty() else false
	var past: bool = not Game.run.is_empty() and int(Game.run.get("stage", 0)) >= 4
	var s := WorldKit.Set.new(n)
	# west: the curtain (battered face to the hill) with the wall-walk arcade inside it, and the postern across the lane
	s.add("fort_thin_straight_02", Vector3(-17.56, YARD, -157.0), -90.0)
	s.add("fort_thin_straight_04", Vector3(-17.56, YARD, -145.0), -90.0)
	s.add("fort_walkway_straight_01", Vector3(-15.5, YARD, -157.0), -90.0)
	s.add("fort_thin_gate_01", Vector3(-16.25, YARD, -135.6))
	s.add("fort_thin_straight_04", Vector3(-10.25, YARD, -135.6))
	s.add("fort_thin_straight_01", Vector3(4.1, YARD, -135.6))
	# east: the curtain over the sea cliff, piers at its joints, a seam of the old machinery between them
	s.add("fort_thin_straight_01", Vector3(14.06, YARD, -137.0), 90.0)
	s.add("fort_thin_straight_03", Vector3(14.06, YARD, -149.0), 90.0)
	for z: float in [-143.0, -149.0, -155.0]:
		s.add("hr_fort_pier", Vector3(12.0, YARD, z), -90.0)
	s.add("hr_tech_seam_panel", Vector3(12.0, YARD, -146.0), -90.0)
	s.add("hr_tech_junction", Vector3(12.0, YARD + 5.0, -146.0), -90.0)
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 5.0, -148.3), -90.0, 0.42)
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 5.0, -145.4), -90.0, 0.42)
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 3.9, -154.2), -90.0)
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 3.9, -142.2), -90.0, 1.0)
	s.add("hr_tech_engine_node", Vector3(8.8, YARD, -152.6), 20.0)
	# north: the inner wall, its gatehouse, the towers at its ends
	s.add("hr_fort_gatehouse", Vector3(0, YARD, -156.9))
	s.add("fort_thick_straight_02", Vector3(-16.5, YARD, -157.2))
	s.add("fort_thick_straight_01", Vector3(4.5, YARD, -157.2))
	s.add("fort_tower_round", Vector3(-22.0, YARD - 1.0, -160.5))
	s.add("fort_tower_round", Vector3(20.5, YARD - 1.0, -160.5), 40.0)
	for sx: float in [-1.0, 1.0]:
		s.add("hr_tech_lamp", Vector3(sx * 4.0, YARD + 3.3, -156.76))
	route._lamp(n, Vector3(-4.0, YARD + 3.0, -156.1), Color("#ffd9a0"), 1.3, 7.0)
	route._lamp(n, Vector3(4.0, YARD + 3.0, -156.1), Color("#ffd9a0"), 1.3, 7.0)
	# the winch (its wheel where the knight turns it) and the well
	s.add("hr_fort_winch", Vector3(-8.8, YARD, -144.5))
	s.add("hr_fort_well", Vector3(8.2, YARD, -144.5))
	# the gate passage: three bays, the first with the doorway into the murder hole (local -Y of the bay is east here)
	s.add("hr_fort_vault_bay_door", Vector3(0, YARD, -159.5), 90.0)
	s.add("hr_fort_vault_bay", Vector3(0, YARD + 0.25, -165.5), 90.0)
	s.add("hr_fort_vault_bay", Vector3(0, YARD + 0.5, -171.5), 90.0)
	s.commit()
	# the cliff the yard is cut into, west and north-west: one scanned rock face, turned and scaled
	var rocks := WorldKit.Set.new(n)
	rocks.shadows = false
	# [x, z, yaw, scale, how far its foot is sunk]: three big faces standing out of the hill behind the west curtain,
	# two outcrops in the yard's corners
	for r: Array in [[-27.0, -150.0, 80.0, 3.6, 5.0], [-29.0, -131.0, 110.0, 3.0, 4.0], [-34.0, -170.0, 200.0, 4.4, 6.0], [-41.0, -112.0, 140.0, 3.4, 5.0]]:
		rocks.add("rock_face_a", Vector3(float(r[0]), CourtRoute.terrain(float(r[0]), float(r[1])) - float(r[4]), float(r[1])), float(r[2]), float(r[3]))
	rocks.add("rock_face_a", Vector3(-12.6, YARD - 0.4, -140.2), 15.0, 0.42)
	rocks.add("rock_face_a", Vector3(10.4, YARD - 0.5, -139.0), 250.0, 0.36)
	rocks.commit()
	_solid(n, [[Vector3(-16.5, 9.0, -148.0), Vector3(2.0, 7.0, 18.0)], [Vector3(-14.4, 8.5, -151.0), Vector3(2.2, 6.2, 12.0)],
		[Vector3(13.0, 9.0, -147.0), Vector3(2.0, 7.0, 20.0)], [Vector3(-10.5, 9.0, -158.3), Vector3(12.0, 7.0, 2.6)],
		[Vector3(10.5, 9.0, -158.3), Vector3(12.0, 7.0, 2.6)], [Vector3(-3.7, 10.0, -158.2), Vector3(1.7, 10.0, 2.6)],
		[Vector3(3.7, 10.0, -158.2), Vector3(1.7, 10.0, 2.6)], [Vector3(-3.55, 9.0, -168.5), Vector3(1.1, 7.5, 18.0)],
		[Vector3(3.55, 9.0, -171.5), Vector3(1.1, 7.5, 12.0)], [Vector3(-7.25, 9.0, -136.6), Vector3(6.0, 7.0, 2.0)],
		[Vector3(10.1, 9.0, -136.6), Vector3(12.0, 7.0, 2.0)], [Vector3(-8.8, 6.7, -145.3), Vector3(3.6, 2.4, 2.6)],
		[Vector3(8.2, 6.0, -144.5), Vector3(2.4, 1.0, 2.4)], [Vector3(8.8, 7.0, -152.6), Vector3(2.4, 3.2, 2.4)]])
	for o: Array in [[Vector3(-7.25, YARD + 3.0, -137.2), Vector3(5.8, 6.0, 0.7)], [Vector3(10.1, YARD + 3.0, -137.2), Vector3(11.6, 6.0, 0.7)],
			[Vector3(-16.0, YARD + 3.0, -148.0), Vector3(0.7, 6.0, 17.6)], [Vector3(12.5, YARD + 3.0, -146.0), Vector3(0.7, 6.0, 17.6)],
			[Vector3(-10.5, YARD + 3.0, -159.8), Vector3(11.6, 6.0, 1.0)], [Vector3(10.5, YARD + 3.0, -159.8), Vector3(11.6, 6.0, 1.0)],
			[Vector3(-4.0, YARD + 4.7, -158.2), Vector3(0.9, 9.0, 2.2)], [Vector3(4.0, YARD + 4.7, -158.2), Vector3(0.9, 9.0, 2.2)],
			[Vector3(0, YARD + 7.9, -158.2), Vector3(8.6, 2.8, 2.2)], [Vector3(-3.55, YARD + 3.4, -168.5), Vector3(0.9, 7.0, 17.5)],
			[Vector3(3.55, YARD + 3.4, -171.2), Vector3(0.9, 7.0, 12.0)], [Vector3(0, YARD + 7.3, -168.5), Vector3(7.8, 0.5, 17.5)]]:
		route._occluder(n, o[0], o[1])
	# the portcullises: the inner gate in the gatehouse's grooves, the postern in its arch (the road past the winch
	# yard is only reached through the inner gate: beyond stop 4 it stands open whatever the flags say)
	route._portcullis(n, "inner", Vector3(0, YARD, -157.4), 5.8, 5.6, open or past)
	route._portcullis(n, "postern", Vector3(-13.25, YARD, -136.7), 3.2, 3.8, open)
	route._lamp(n, Vector3(-8.0, YARD + 3.6, -144.5), Color("#ffc890"), 1.0, 6.0)
	route._clutter(n, -15.5, 12.0, -137.0, -157.0, 63)
	await route._tick()
	route._lamp(n, Vector3(0, YARD + 4.5, -162.0), Color("#bfe8e0"), 0.8, 7.0)
	route._lamp(n, Vector3(0, YARD + 4.9, -172.0), Color("#bfe8e0"), 0.8, 7.0)
	# the murder hole: a low room behind the passage's east wall (plain masonry built here, mapped from the world)
	var mh := Vector3(5.95, 5.68, -163.4)
	var room := SurfaceTool.new()
	room.begin(Mesh.PRIMITIVE_TRIANGLES)
	Future._box(room, Vector3(3.9, 3.2, 0.5), mh + Vector3(0, 1.5, 2.85))
	Future._box(room, Vector3(3.9, 3.2, 0.5), mh + Vector3(0, 1.5, -2.85))
	Future._box(room, Vector3(0.5, 3.2, 6.2), mh + Vector3(2.1, 1.5, 0))
	Future._box(room, Vector3(4.4, 0.5, 6.2), mh + Vector3(0, 3.3, 0))
	var rm := MeshInstance3D.new()
	rm.name = "KitMurderRoom"
	rm.mesh = room.commit()
	rm.material_override = WorldKit.material("kit_wall", "underground", true)
	n.add_child(rm)
	route._lamp(n, mh + Vector3(0, 2.2, 0), Color("#ffb070"), 0.7, 4.0)

## After the route has committed its floors: the paving and treads take the kit's cobbles.
static func after(n: Node3D) -> void:
	for nm: String in ["Pave", "Treads"]:
		var mi := n.get_node_or_null(nm) as MeshInstance3D
		if mi != null:
			mi.material_override = WorldKit.material("kit_pave", "fortress", true)

## The far layer's part: the Ring's standing stones on the high ground beyond the keep, forty of them, a hundred
## metres high (docs/STORY_BIBLE.md; the far layer's own keep and sky stay).
static func far(host: Node3D) -> void:
	var m := WorldKit.mesh("hr_ring_standing_stone")
	if m == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = 40
	var c := Vector3(-60.0, 24.0, -640.0)
	for i in 40:
		var a := TAU * float(i) / 40.0
		var p := c + Vector3(cos(a) * 260.0, 6.0 * sin(a * 3.0), sin(a) * 260.0)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a + PI * 0.5).scaled(Vector3(7.0, 10.0, 7.0)), p))
	var mi := MultiMeshInstance3D.new()
	mi.name = "KitRing"
	mi.multimesh = mm
	var names: Array = WorldKit.slots("hr_ring_standing_stone")
	# (a MultiMesh draws one material per surface of its mesh: the slots' own, in the citadel's pale tint)
	var dm := m.duplicate() as Mesh
	for i in names.size():
		dm.surface_set_material(i, WorldKit.material(names[i], "citadel"))
	mm.mesh = dm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 500.0
	host.add_child(mi)

## The dressing of the kit's sections (called by CourtDress.build in place of its own): what lies in the yards.
static func dress(B: CourtDress.Bins, rng: RandomNumberGenerator, i: int) -> void:
	if i == 2:
		if not CourtDress.blocked(8.4, -122.3, 1.6):
			CourtDress._barricade(B, rng, CourtDress._on(6.2, -121.4), CourtDress._on(10.6, -123.2))
		for bp: Array in [[11.4, -126.2], [12.1, -125.8], [11.8, -125.1]]:
			CourtDress._barrel(B, rng, CourtDress._on(float(bp[0]), float(bp[1])))
		CourtDress._crate(B, rng, CourtDress._on(10.3, -126.0), 0.7, 0.2)
		if not CourtDress.blocked(-10.6, -121.6, 1.6):
			CourtDress._cart(B, rng, CourtDress._on(-10.6, -121.6), -0.6, true)
		for c: Array in [[7.4, -124.6, "prone"], [-8.4, -124.5, "back"], [9.8, -119.2, "back"]]:
			if not CourtDress.blocked(float(c[0]), float(c[1]), 0.6):
				CourtDress._corpse(B, rng, CourtDress._on(float(c[0]), float(c[1])), rng.randf() * TAU, str(c[2]))
		CourtDress._chips(B, rng, -12.0, 12.0, -106.0, -127.0, 90)
	elif i == 3:
		# the winch's chain to the gatehouse, the firewood and stores under the arcade, a cart, the dead
		CourtDress._chain(B, Vector3(-8.8, 7.6, -144.5), Vector3(-3.6, 12.6, -156.8), 0.5, 0.14, false)
		for bp: Array in [[-12.6, -152.3], [-12.0, -153.0], [-12.7, -153.8]]:
			CourtDress._barrel(B, rng, CourtDress._on(float(bp[0]), float(bp[1])))
		CourtDress._crate(B, rng, CourtDress._on(-12.4, -150.6), 0.7, 0.4)
		if not CourtDress.blocked(9.0, -141.0, 1.6):
			CourtDress._cart(B, rng, CourtDress._on(9.0, -141.0), 0.0, false)
		for c: Array in [[-12.4, -147.6, "sit", PI * 0.5], [10.9, -150.9, "sit", -PI * 0.5], [5.5, -139.2, "back", 0.0]]:
			if not CourtDress.blocked(float(c[0]), float(c[1]), 0.6):
				CourtDress._corpse(B, rng, CourtDress._on(float(c[0]), float(c[1])), float(c[3]) if str(c[2]) == "sit" else rng.randf() * TAU, str(c[2]))
		CourtDress._chips(B, rng, -15.5, 12.0, -137.0, -157.0, 90)
		CourtDress._bones(B, rng, Vector3(-2.2, 0, -160.2), 4)
		CourtDress._bones(B, rng, Vector3(2.2, 0, -175.0), 3)
