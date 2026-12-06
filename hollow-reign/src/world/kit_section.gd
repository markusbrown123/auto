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
	var tall: Array = []
	for b: Array in boxes:
		Future._box(st, b[1], b[0])
		if (b[1] as Vector3).y >= 4.0:
			tall.append(b)
	# (v13: the lower masses after the tall ones (fallen lengths of wall, the winch, the engine), 1.5 m and more: in their
	# shade the pools still mirrored the whole sky)
	for b: Array in boxes:
		if (b[1] as Vector3).y >= 1.5 and (b[1] as Vector3).y < 4.0:
			tall.append(b)
	# (v12: and what throws its shade over the yards' water, `_shade_set`)
	_shade[str(n.name)] = tall
	var mi := MeshInstance3D.new()
	mi.name = "KitSolid"
	mi.mesh = st.commit()
	mi.visible = false
	n.add_child(mi)

## A rubble heap (a `_rubble` piece: it lies beside its wall's pivot, not on it) placed by the middle of the heap.
static func _heap(s: WorldKit.Set, piece: String, mid: Vector3, yaw_deg: float, scale: float) -> void:
	var m := WorldKit.mesh(piece)
	if m == null:
		return
	var c := m.get_aabb().get_center()
	s.add(piece, mid - Basis(Vector3.UP, deg_to_rad(yaw_deg)) * (Vector3(c.x, 0, c.z) * scale), yaw_deg, scale)

## Fallen blocks strewn round where a wall came down (v3): the kit's three loose blocks, turned, tipped and sized by
## chance, merged into one mesh (a draw a material). `centres`: [x, z, how many, spread]; none lands on the road
## (|x| < `road`) or within `clear` of a point of `keep` (the winch, the well: where the knight stands to use them).
static func _blocks(n: Node3D, y: float, centres: Array, seed_: int, road: float, keep: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var tools := {}
	var spots: Array = []
	for c: Array in centres:
		for i in int(c[2]):
			var p := Vector3(float(c[0]) + rng.randfn(0.0, float(c[3])), y, float(c[1]) + rng.randfn(0.0, float(c[3])))
			if y < 0.0:
				p.y = CourtRoute.ground_y(p.x, p.z)
			var ok := absf(p.x) >= road
			for k: Vector3 in keep:
				if Vector2(p.x - k.x, p.z - k.z).length() < 2.3:
					ok = false
			var piece := "fort_block_" + "abc"[rng.randi() % 3]
			var m := WorldKit.mesh(piece)
			var sc := rng.randf_range(0.55, 1.15)
			var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.22, 0.22)) * Basis(Vector3.FORWARD, rng.randf_range(-0.22, 0.22))
			if not ok or m == null:
				continue
			var names: Array = WorldKit.slots(piece)
			for si in names.size():
				if not tools.has(names[si]):
					var st := SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					tools[names[si]] = st
				(tools[names[si]] as SurfaceTool).append_from(m, si, Transform3D(b.scaled(Vector3.ONE * sc), p - Vector3(0, 0.06 * sc, 0)))
			var bb := m.get_aabb()
			var mid := p + b * (bb.get_center() * sc)
			spots.append(Vector3(mid.x, mid.z, 0.5 * sc * maxf(bb.size.x, bb.size.z)))
	_dry_add(seed_, spots)
	if tools.is_empty():
		return
	# (v3 budget: one object, a surface a material; loose blocks lie low and throw no shadow)
	var am := ArrayMesh.new()
	var mi := MeshInstance3D.new()
	mi.name = "KitBlocks"
	for slot: String in tools:
		(tools[slot] as SurfaceTool).commit(am)
	mi.mesh = am
	var si := 0
	for slot: String in tools:
		mi.set_surface_override_material(si, WorldKit.material(slot, "fortress"))
		si += 1
	mi.visibility_range_end = 70.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)

## (v10) Where the yard's standing water (kit_surface.gdshader `dry`) draws back: the fallen blocks that lie in or by
## it. A block in a pool read as dissolved at its foot. The shader takes 24; those by the most water are kept (the
## level reckoned here as the shader reckons it, from the same texture's alpha).
static var _dry_spots := {}
static var _yard_img: Image = null

static func _dry_add(key: int, spots: Array) -> void:
	_dry_spots[key] = spots
	if _yard_img == null:
		var t := WorldKit._tex(WorldKit.DIR + "tex/kit_rock_detail_512.png")
		if t == null:
			return
		_yard_img = t.get_image()
		if _yard_img == null:
			return
		if _yard_img.is_compressed() and _yard_img.decompress() != OK:
			_yard_img = null
			return
	var rows: Array = []
	for k: int in _dry_spots:
		for sp: Vector3 in _dry_spots[k]:
			var wet := _level(sp.x, sp.y)
			for i in 8:
				var a := TAU * i / 8.0
				wet = maxf(wet, _level(sp.x + cos(a) * (sp.z + 0.5), sp.y + sin(a) * (sp.z + 0.5)))
			if wet > 0.0:
				rows.append([wet, sp])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var arr := PackedVector4Array()
	for r: Array in rows.slice(0, 24):
		var sp: Vector3 = r[1]
		arr.append(Vector4(sp.x, sp.y, sp.z, 0.0))
	var pave := WorldKit.material("kit_pave", "fortress", true) as ShaderMaterial
	if pave == null:
		return
	while arr.size() < 24:
		arr.append(Vector4.ZERO)
	pave.set_shader_parameter("dry", arr)
	pave.set_shader_parameter("dry_n", mini(rows.size(), 24))

## The yard shader's water level at (x, z) in the open (kit_surface.gdshader: > 0 is damp, about 0.34 and over stands).
static func _level(x: float, z: float) -> float:
	var a1 := _alpha(x * 0.027, z * 0.027)
	var a2 := _alpha(z * 0.0101 + 0.2, x * 0.0101 + 0.9)
	var worn := 1.0 - smoothstep(1.2, 3.8, absf(x))
	return ((a1 + a2) * 0.5 - worn * 0.011 - 0.5305) / 0.016

static func _alpha(u: float, v: float) -> float:
	var w := _yard_img.get_width()
	var h := _yard_img.get_height()
	var fx := u * w - 0.5
	var fy := v * h - 0.5
	var x0 := int(floor(fx))
	var y0 := int(floor(fy))
	var tx := fx - x0
	var ty := fy - y0
	var c00 := _yard_img.get_pixel(posmod(x0, w), posmod(y0, h)).a
	var c10 := _yard_img.get_pixel(posmod(x0 + 1, w), posmod(y0, h)).a
	var c01 := _yard_img.get_pixel(posmod(x0, w), posmod(y0 + 1, h)).a
	var c11 := _yard_img.get_pixel(posmod(x0 + 1, w), posmod(y0 + 1, h)).a
	return lerpf(lerpf(c00, c10, tx), lerpf(c01, c11, tx), ty)

## A scanned cliff set into the hill at (x, z): its foot `sunk` under the ground there, the turf taken up its base along
## the ground's own slope.
static func cliff(s: WorldKit.Set, piece: String, x: float, z: float, yaw_deg: float, scale: float, sunk: float) -> void:
	var slope := Vector2(CourtRoute.terrain(x + 3.0, z) - CourtRoute.terrain(x - 3.0, z), CourtRoute.terrain(x, z + 3.0) - CourtRoute.terrain(x, z - 3.0)) / 6.0
	s.ground = [Vector3(0, sunk / scale, 0), 1.6, Vector2(clampf(slope.x, -0.6, 0.6), clampf(slope.y, -0.6, 0.6))]
	s.add(piece, Vector3(x, CourtRoute.terrain(x, z) - sunk, z), yaw_deg, scale)
	_foot_of(piece, WorldKit.xf(Vector3(x, CourtRoute.terrain(x, z) - sunk, z), yaw_deg, scale))

## (v11) Where each scanned cliff placed since the last `_feet_flush` meets the ground: [point on the ground, the way
## out of the rock (level)], about one every 2.4 m of its foot. Found from the piece's own vertices that lie at the
## ground's height where it stands (its LOD0), so the scree and turf follow the scan's real outline, not its bounds.
static var _feet: Array = []
static var _verts: Dictionary = {}

static func _foot_of(piece: String, x: Transform3D) -> void:
	var m := WorldKit.mesh(piece)
	if m == null:
		return
	if not _verts.has(piece):
		var vs := PackedVector3Array()
		var ns := PackedVector3Array()
		for i in m.get_surface_count():
			var arr := m.surface_get_arrays(i)
			vs.append_array(arr[Mesh.ARRAY_VERTEX])
			ns.append_array(arr[Mesh.ARRAY_NORMAL])
		_verts[piece] = [vs, ns]
	var vs2: PackedVector3Array = _verts[piece][0]
	var ns2: PackedVector3Array = _verts[piece][1]
	var sc := x.basis.get_scale().x
	var gy := (CourtRoute.terrain(x.origin.x, x.origin.z) - x.origin.y) / sc
	var seen := {}
	for i in vs2.size():
		var lv := vs2[i]
		if absf(lv.y - gy) > 6.0 / sc:
			continue
		var p := x * lv
		if absf(p.y - CourtRoute.terrain(p.x, p.z)) > 0.45 or not CourtRoute.floor_at(p.x, p.z).is_empty():
			continue
		var key := Vector2i(floori(p.x / 2.4), floori(p.z / 2.4))
		if seen.has(key):
			continue
		var out := x.basis * ns2[i]
		out.y = 0.0
		if out.length() < 0.25:
			continue
		seen[key] = true
		_feet.append([p, out.normalized()])

## (v11) What lies at the feet of the cliffs gathered by `_foot_of`: stones fallen from the face (scanned boulders at
## their lowest level, seated on the ground's own slope) and turf grown up round them and against the rock, so a face
## goes into the hill instead of standing on the turf like a card. Two or three draws a section.
static func _feet_flush(route: CourtRoute, n: Node3D, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var stones: Array = []
	var tufts: Array = []
	for f: Array in _feet:
		var p: Vector3 = f[0]
		var out: Vector3 = f[1]
		var side := Vector3(-out.z, 0, out.x)
		if rng.randf() < 0.65:
			var s := rng.randf_range(0.18, 0.5)
			var q := p + out * rng.randf_range(0.2, 1.3) + side * rng.randf_range(-0.8, 0.8)
			stones.append(CourtRoute._rock_at(rng, Vector3(q.x, _seat(q.x, q.z, s) - s * 0.3, q.z), Vector3(s * 1.4, s * 0.75, s)))
		for k in rng.randi_range(2, 4):
			var q2 := p + out * rng.randf_range(-0.1, 1.9) + side * rng.randf_range(-1.2, 1.2)
			_tuft_at(tufts, rng, q2, rng.randf_range(0.6, 1.25))
	_feet.clear()
	route._rocks(n, stones)
	_turf_batch(n, tufts, "KitFootTurf", [0.35, 0.3, 0.2, 0.15])

## (v11) The lowest the built ground goes within `r` of (x, z): a stone seated there is not left standing proud of the
## slope on its downhill side.
static func _seat(x: float, z: float, r: float) -> float:
	var y := CourtRoute.built_y(x, z)
	for a: Vector2 in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]:
		y = minf(y, CourtRoute.built_y(x + a.x, z + a.y))
	return y

## (v11) One tuft of the kit's grass (two crossed cards) at (q.x, q.z) on the built ground, off the floors and the ways.
static func _tuft_at(xf: Array, rng: RandomNumberGenerator, q: Vector3, s: float) -> void:
	if not CourtRoute.floor_at(q.x, q.z).is_empty() or CourtRoute.near_way(q.x, q.z, 1.2):
		return
	var y := CourtRoute.built_y(q.x, q.z) - 0.04
	var yaw := rng.randf() * PI
	for j in 2:
		xf.append(Transform3D(Basis(Vector3.UP, yaw + j * PI * 0.5).scaled(Vector3.ONE * s), Vector3(q.x, y, q.z)))

## (v11) Tufts as one batch of the kit's grass (`turf`): one draw.
static func _turf_batch(n: Node3D, xf: Array, nm: String, mix: Array) -> void:
	if xf.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	turf(mi, mix)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	n.add_child(mi)

## Plain masonry built in code (rooms, rails, frames): boxes gathered by the kit's material and mapped from the world's
## axes. `_bx` adds one, `_boxes_commit` draws them (a draw a material).
static func _bx(tools: Dictionary, slot: String, size: Vector3, at: Vector3, basis: Basis = Basis.IDENTITY) -> void:
	if not tools.has(slot):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[slot] = st
	Future._box(tools[slot], size, at, basis)

## (v13) A door leaf hanging open (the guardhouse's, the guard post's): boards on two ledges, in the roof's timber. It
## was a black slab, the plainest thing on the walk past the guardhouse. `at` its middle, `basis` its turn; its
## thickness is along the basis's x, its width along z.
static func _door_leaf(tools: Dictionary, at: Vector3, basis: Basis, h: float, w: float, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var n := maxi(3, roundi(w / 0.24))
	var bw := w / n
	for i in n:
		var short := rng.randf_range(0.0, 0.12) if i != n - 1 else rng.randf_range(0.25, 0.5)
		var lo := Vector3(0, short * 0.5, -w * 0.5 + bw * (i + 0.5))
		_bx(tools, "kit_timber", Vector3(0.05 + rng.randf_range(0.0, 0.012), h - short - rng.randf_range(0.0, 0.04), bw - 0.018), at + basis * lo, basis * Basis(Vector3.RIGHT, rng.randf_range(-0.012, 0.012)))
	for y: float in [-0.32, 0.3]:
		_bx(tools, "kit_timber", Vector3(0.05, 0.15, w * 0.9), at + basis * Vector3(-0.05, h * y, 0), basis)
	_bx(tools, "kit_bronze", Vector3(0.02, 0.06, w * 0.55), at + basis * Vector3(0.035, h * 0.3, -w * 0.2), basis)

static func _boxes_commit(n: Node3D, tools: Dictionary, nm: String, over: Dictionary = {}) -> void:
	# (v3 budget: two objects, what casts a shadow and what does not (glow, the dark of a doorway); a surface a material)
	for low: bool in [false, true]:
		var am := ArrayMesh.new()
		var mats: Array = []
		for slot: String in tools:
			# (v6: a roof's slates cast nothing either: the boards under them cast the roof's shadow)
			if (slot == "kit_glow" or slot == "kit_dark" or slot == "kit_slate") == low:
				(tools[slot] as SurfaceTool).commit(am)
				mats.append(over[slot] if over.has(slot) else WorldKit.material(slot, "fortress", not low))
		if mats.is_empty():
			continue
		var mi := MeshInstance3D.new()
		mi.name = nm + ("_low" if low else "")
		mi.mesh = am
		for i in mats.size():
			mi.set_surface_override_material(i, mats[i])
		if low:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)

## (v5) A pitched roof on a room built of boxes: gables of the wall's masonry, a wall plate of dressed stone, oak
## rafters and boards, courses of stone slates (each a little out of line; some slipped, some gone, the boards bare
## under them), a ridge of dressed stones and a stack at one gable. `at` is the middle of the room at the walls'
## head; the ridge runs along z. `half` is half the room's width over its walls, `length` its length over them.
static func _roof(tools: Dictionary, at: Vector3, half: float, length: float, pitch_deg: float, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var p := deg_to_rad(pitch_deg)
	var t := tan(p)
	var eave := half + 0.45                  # the slates overhang the wall's face
	var lift := 0.26                         # the plate the rafters sit on
	var hz := length * 0.5
	# the boards' upper face at |x|
	var top := func(ax: float) -> float: return lift + (half - ax) * t
	# (v6) the gables stand a hand above the slates and are coped; what lies between them is `in_z` to each side
	var in_z := hz - 0.5
	for sx: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.BACK, -sx * p)          # local x runs down (east) or up (west) the slope
		_bx(tools, "kit_cope", Vector3(0.62, lift - 0.04, length + 0.3), at + Vector3(sx * (half - 0.2), (lift - 0.04) * 0.5, 0))
		var run := eave / cos(p)
		# boards, and the rafters under them (their feet show under the eave)
		_bx(tools, "kit_timber", Vector3(run, 0.04, in_z * 2.0 + 0.1), at + Vector3(sx * eave * 0.5, float(top.call(eave * 0.5)) - 0.02 / cos(p), 0), turn)
		var nr := int(ceil(in_z * 2.0 / 1.15))
		for i in nr + 1:
			var z := lerpf(-in_z + 0.1, in_z - 0.1, float(i) / nr)
			_bx(tools, "kit_timber", Vector3(run + 0.1, 0.17, 0.13), at + Vector3(sx * eave * 0.5, float(top.call(eave * 0.5)) - 0.13 / cos(p), z), turn)
		# the slates: courses from the eave up, each lapping the one below and bedded on it, broken along their length
		# and out of bond with the course below; each a thick split stone of its own tone, its lower edge ragged
		var expo := 0.36
		var th := 0.07
		var nc := int(floor(run / expo))
		var lay := Basis(Vector3.BACK, -sx * (p - atan(th / expo) * 0.9))
		for c in nc:
			var ax := eave + 0.06 - (c + 0.5) * expo * cos(p)
			var z0 := -in_z - 0.06
			var w := rng.randf_range(0.2, 0.62)
			while z0 < in_z + 0.05:
				w = minf(w, in_z + 0.06 - z0)
				var gone := rng.randf() < 0.03 or (sx > 0.0 and c < 4 and z0 < -in_z + 1.5 and rng.randf() < 0.75) or (sx < 0.0 and c > nc - 5 and z0 > in_z - 2.5 and rng.randf() < 0.6)
				var slip := rng.randf() < 0.05
				if not gone and w > 0.1:
					var d := expo * 1.3 + rng.randf_range(-0.03, 0.035)
					var off := Vector3(sx * (ax + (0.09 if slip else 0.0)), float(top.call(ax)) + 0.075 / cos(p) + rng.randf_range(-0.006, 0.008), z0 + w * 0.5)
					_slate(tools, Vector3(d, th * rng.randf_range(0.8, 1.15), w - 0.014), at + off, lay * Basis(Vector3.UP, sx * (rng.randf_range(-0.014, 0.014) + (0.09 if slip else 0.0))), rng)
				z0 += maxf(w, 0.02)
				w = rng.randf_range(0.4, 0.72)
	# the ridge: dressed stones cut to sit astride it, one or two missing
	var z1 := -in_z
	while z1 < in_z - 0.01:
		var w1 := minf(rng.randf_range(0.6, 0.95), in_z - z1)
		if rng.randf() > 0.1 and w1 > 0.2:
			_bx(tools, "kit_cope", Vector3(0.3, 0.3, w1 - 0.02), at + Vector3(0, float(top.call(0.0)) + 0.08 + rng.randf_range(-0.01, 0.01), z1 + w1 * 0.5), Basis(Vector3.BACK, PI * 0.25))
		z1 += maxf(w1, 0.02)
	_bx(tools, "kit_timber", Vector3(0.16, 0.24, in_z * 2.0 + 0.1), at + Vector3(0, float(top.call(0.0)) - 0.2, 0))
	# the gables, their shoulders upright over the walls' faces, and the coping on their rakes: a kneeler at each foot,
	# stones up the rake (one gone), an apex stone
	var up := lift + 0.28                    # the rake over the boards
	for sz: float in [-1.0, 1.0]:
		var gz := sz * (hz - 0.25)
		_gable(tools, "kit_wall", at + Vector3(0, 0, gz), half, up, up + half * t, 0.5)
		for sx: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.BACK, -sx * p)
			_bx(tools, "kit_cope", Vector3(0.34, 0.26, 0.62), at + Vector3(sx * (half + 0.02), up + 0.0, gz), Basis(Vector3.BACK, -sx * 0.2))
			var x0 := half - 0.12
			while x0 > 0.3:
				var l := minf(rng.randf_range(0.8, 1.25), x0 - 0.16)
				var xm := x0 - l * 0.5
				if rng.randf() > 0.08 or x0 > half - 0.2:
					_bx(tools, "kit_cope", Vector3(l / cos(p) - 0.02, 0.15, 0.64 + rng.randf_range(-0.02, 0.02)), at + Vector3(sx * xm, up + (half - xm) * t + 0.065 / cos(p), gz), turn)
				x0 -= l
		_bx(tools, "kit_cope", Vector3(0.36, 0.36, 0.7), at + Vector3(0, up + half * t + 0.02, gz), Basis(Vector3.BACK, PI * 0.25))
	# the stack on the north gable, off the ridge
	var st := at + Vector3(-half * 0.42, 0, -hz + 0.45)
	var sh := float(top.call(half * 0.42)) + 1.5
	_bx(tools, "kit_wall", Vector3(1.0, sh, 0.9), st + Vector3(0, sh * 0.5, 0))
	_bx(tools, "kit_cope", Vector3(1.2, 0.16, 1.1), st + Vector3(0, sh + 0.08, 0))
	_bx(tools, "kit_dark", Vector3(0.5, 0.02, 0.45), st + Vector3(0, sh + 0.17, 0))

## (v10) Under each end of the gatehouse arch's two bronze ribs (hr_fort_gatehouse, at `at`): they stopped in square
## stubs in the air 2.7 m up the jambs. A dressed corbel of two courses carries each, out from the jamb's face.
## (v10) Code-built rubble standing on a wet yard at `y`: its foot damp (kit_surface.gdshader `damp_*`).
static func _damp_wall(y: float) -> Material:
	var m := WorldKit.material("kit_wall", "fortress", true).duplicate() as ShaderMaterial
	m.set_shader_parameter("damp_y", y)
	m.set_shader_parameter("damp_h", 0.75)
	return m

static func _corbels(tools: Dictionary, at: Vector3) -> void:
	for sx: float in [-1.0, 1.0]:
		for z: float in [0.9, 1.9]:
			_bx(tools, "kit_ashlar", Vector3(0.24, 0.2, 0.4), at + Vector3(sx * 2.78, 2.6, z))
			_bx(tools, "kit_ashlar", Vector3(0.13, 0.15, 0.32), at + Vector3(sx * 2.835, 2.425, z))

## (v10) A soft dark blot on the floor: what stands or sits there shades the stone under it (the vaults keep the sun
## off, so nothing else did). court_decal.gdshader; `size` across x and z.
static func _blot(n: Node3D, nm: String, at: Vector3, size: Vector2, strength: float, tone: Color = Color(0.035, 0.033, 0.03), more: Array = []) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# (more: further [at, size, strength, colour] in the same draw)
	for b: Array in [[at, size, strength, tone]] + more:
		var h: Vector2 = (b[1] as Vector2) * 0.5
		var c: Array = [[Vector3(-h.x, 0, -h.y), Vector2(0, 0)], [Vector3(h.x, 0, -h.y), Vector2(1, 0)], [Vector3(h.x, 0, h.y), Vector2(1, 1)], [Vector3(-h.x, 0, h.y), Vector2(0, 1)]]
		var col: Color = b[3]
		col.a = float(b[2])
		for i: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(col)
			st.set_normal(Vector3.UP)
			st.set_uv(c[i][1])
			st.add_vertex((b[0] as Vector3) + (c[i][0] as Vector3))
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = st.commit()
	mi.material_override = CourtDress.mat("decal")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 45.0
	n.add_child(mi)

## (v8) A raked wall: upright, from `a` to `b` along its foot, `ha` high (world y) over `a` and `hb` over `b`, `deep`
## thick (a vector across it).
static func _raked(tools: Dictionary, slot: String, a: Vector3, b: Vector3, ha: float, hb: float, deep: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p: Array = [a, Vector3(a.x, ha, a.z), Vector3(b.x, hb, b.z), b]
	var q: Array = []
	for v: Vector3 in p:
		q.append(v + deep)
	var mid := (a + b) * 0.5 + deep * 0.5 + Vector3(0, (ha + hb) * 0.25, 0)
	mid.y = (a.y + (ha + hb) * 0.5) * 0.5
	var faces: Array = [p, q, [p[0], p[1], q[1], q[0]], [p[1], p[2], q[2], q[1]], [p[2], p[3], q[3], q[2]], [p[3], p[0], q[0], q[3]]]
	for f: Array in faces:
		var cs: Array = f.duplicate()
		var nrm := ((cs[1] as Vector3) - (cs[0] as Vector3)).cross((cs[2] as Vector3) - (cs[0] as Vector3)).normalized()
		var out := ((cs[0] as Vector3) + (cs[2] as Vector3)) * 0.5 - mid
		if nrm.dot(out) > 0.0:
			cs.reverse()
		else:
			nrm = -nrm
		for i: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(nrm)
			st.set_uv(Vector2((cs[i] as Vector3).x + (cs[i] as Vector3).z, -(cs[i] as Vector3).y) * 0.25)
			st.add_vertex(cs[i])
	_append(tools, slot, st)

## (v10) Custom faces into a slot's tool. A slot's tool is indexed once a box is appended to it (Future._box:
## SurfaceTool.append_from), and vertices added to it one at a time after that were never drawn: the guardhouse's
## gables and the stair's raked flank walls were missing (the sky through the gable, the treads' bare sides). They go
## in as an indexed mesh of their own.
static func _append(tools: Dictionary, slot: String, st: SurfaceTool) -> void:
	if not tools.has(slot):
		var st0 := SurfaceTool.new()
		st0.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[slot] = st0
	st.index()
	st.generate_tangents()
	(tools[slot] as SurfaceTool).append_from(st.commit(), 0, Transform3D.IDENTITY)

## (v11) A dressed block with its arrises chipped: a box `size` at `at` turned by `basis`, every edge bevelled by its own
## few centimetres and now and then a corner knocked off, so its edges catch the light unevenly (a box's corner is a
## line). Faces into `st` (begun, unindexed; `_append` after).
static func _chipped(st: SurfaceTool, size: Vector3, at: Vector3, basis: Basis, rng: RandomNumberGenerator) -> void:
	var h := size * 0.5
	var c0 := minf(0.04, minf(h.x, minf(h.y, h.z)) * 0.3)
	var v := {}
	var knock := rng.randi_range(0, 23)       # (a block in three has a corner chipped deeper: at 2.6 and 1.9 times the
	# chamfer the folded edge faces read on the RTX worker as a black notch)
	for ci in 8:
		var sg := Vector3(1 if ci & 1 else -1, 1 if ci & 2 else -1, 1 if ci & 4 else -1)
		var big := 1.35 if ci == knock else 1.0
		var cs := []
		for ax in 3:
			var c := c0 * rng.randf_range(0.35, 1.6) * big
			cs.append(minf(c, 0.45 * [h.x, h.y, h.z][ax]))
		v[ci] = [Vector3(sg.x * h.x, sg.y * (h.y - cs[1]), sg.z * (h.z - cs[2])), Vector3(sg.x * (h.x - cs[0]), sg.y * h.y, sg.z * (h.z - cs[2])),
			Vector3(sg.x * (h.x - cs[0]), sg.y * (h.y - cs[1]), sg.z * h.z)]
	var faces: Array = []
	for ax in 3:
		for sgn: int in [-1, 1]:
			var quad: Array = []
			for ci in 8:
				var bit := 1 << ax
				if ((ci & bit) != 0) == (sgn > 0):
					quad.append(ci)
			# (corners in order round the face: swap the last two of the four found by bit order)
			faces.append([v[quad[0]][ax], v[quad[1]][ax], v[quad[3]][ax], v[quad[2]][ax]])
	for ci in 8:
		faces.append([v[ci][0], v[ci][1], v[ci][2]])
		for ax in 3:
			var cj: int = ci | (1 << ax)
			if cj == ci:
				continue
			var a1 := (ax + 1) % 3
			var a2 := (ax + 2) % 3
			faces.append([v[ci][a1], v[ci][a2], v[cj][a2], v[cj][a1]])
	for f: Array in faces:
		var mid := Vector3.ZERO
		for p: Vector3 in f:
			mid += p
		mid /= float(f.size())
		var nrm := ((f[1] as Vector3) - (f[0] as Vector3)).cross((f[2] as Vector3) - (f[0] as Vector3))
		if nrm.length() < 1e-8 and f.size() == 4:
			nrm = ((f[2] as Vector3) - (f[0] as Vector3)).cross((f[3] as Vector3) - (f[0] as Vector3))
		nrm = nrm.normalized()
		var cs2: Array = f.duplicate()
		if nrm.dot(mid) > 0.0:
			cs2.reverse()
		else:
			nrm = -nrm
		var wn := (basis * nrm).normalized()
		var tri: Array = [0, 1, 2] if cs2.size() == 3 else [0, 1, 2, 0, 2, 3]
		for i: int in tri:
			var wp: Vector3 = at + basis * (cs2[i] as Vector3)
			st.set_normal(wn)
			st.set_uv(Vector2(wp.x + wp.z, -wp.y) * 0.25)
			st.add_vertex(wp)

## (v11) Quoins up a corner from `base`, `height` high: dressed blocks a course at a time, each `u` long into one face and
## `v` into the other in turn (toothed into the rubble), standing 2 cm proud of both faces. `u` and `v` point along the
## two faces away from the corner; `fixed_v` > 0: the second face is a wall's end, every block that deep (the wall's
## thickness).
static func _quoins(st: SurfaceTool, base: Vector3, height: float, u: Vector3, v: Vector3, rng: RandomNumberGenerator, fixed_v: float = 0.0) -> void:
	var y := 0.0
	var k := 0
	while y < height - 0.12:
		var ch := minf(rng.randf_range(0.3, 0.4), height - y)
		var lu := rng.randf_range(0.62, 0.8) if k % 2 == 0 else rng.randf_range(0.3, 0.4)
		var lv := fixed_v if fixed_v > 0.0 else (rng.randf_range(0.3, 0.4) if k % 2 == 0 else rng.randf_range(0.62, 0.8))
		var bas := Basis(u, Vector3.UP, v)
		var at := base + u * (lu * 0.5 - 0.02) + v * (lv * 0.5 - (0.02 if fixed_v <= 0.0 else 0.0)) + Vector3(0, y + ch * 0.5, 0)
		_chipped(st, Vector3(lu + 0.02, ch - 0.012, lv + (0.02 if fixed_v <= 0.0 else 0.04)), at, bas * Basis(Vector3.UP, rng.randf_range(-0.015, 0.015)), rng)
		y += ch
		k += 1

## (v6) One roof slate: a box without its underside, each its own tone (the vertex colour) and its own piece of the
## stone's maps. Its `size` is down the slope, thick, along the eave.
static func _slate(tools: Dictionary, size: Vector3, at: Vector3, basis: Basis, rng: RandomNumberGenerator, slot: String = "kit_slate") -> void:
	if not tools.has(slot):
		var st0 := SurfaceTool.new()
		st0.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[slot] = st0
	var st: SurfaceTool = tools[slot]
	var h := size * 0.5
	var v := rng.randf_range(0.72, 1.18)
	var col := Color(v * rng.randf_range(0.95, 1.05), v, v * rng.randf_range(0.94, 1.08))
	var uo := Vector2(rng.randf(), rng.randf())
	# [the face's outward direction, its two in-plane axes]
	for f: Array in [[Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.FORWARD, Vector3.UP], [Vector3.BACK, Vector3.LEFT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP]]:
		var o: Vector3 = f[0]
		var u: Vector3 = f[1]
		var w: Vector3 = f[2]
		var cs: Array = [o - u - w, o - u + w, o + u + w, o + u - w]
		if (cs[1] - cs[0]).cross(cs[2] - cs[0]).dot(o) > 0.0:
			cs.reverse()
		for i: int in [0, 1, 2, 0, 2, 3]:
			var q: Vector3 = (cs[i] as Vector3) * h
			st.set_normal(basis * o)
			st.set_color(col)
			st.set_uv(uo + Vector2(q.dot(u), q.dot(w)) / 1.5)
			st.add_vertex(at + basis * q)

## A gable: an upright wall, `half` to each side, upright for `shoulder` at its sides and then raked to its point at
## `rise`; `deep` thick along z.
static func _gable(tools: Dictionary, slot: String, at: Vector3, half: float, shoulder: float, rise: float, deep: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(-half, 0, 0)
	var a1 := Vector3(-half, shoulder, 0)
	var b := Vector3(half, 0, 0)
	var b1 := Vector3(half, shoulder, 0)
	var c := Vector3(0, rise, 0)
	var dz := Vector3(0, 0, deep * 0.5)
	# [three or four corners, wound clockwise seen from outside (as the engine's own boxes are)]
	var faces: Array = [[a + dz, a1 + dz, b1 + dz, b + dz], [a1 + dz, c + dz, b1 + dz], [b - dz, b1 - dz, a1 - dz, a - dz], [b1 - dz, c - dz, a1 - dz],
		[a1 - dz, c - dz, c + dz, a1 + dz], [b1 + dz, c + dz, c - dz, b1 - dz], [a - dz, a1 - dz, a1 + dz, a + dz], [b + dz, b1 + dz, b1 - dz, b - dz]]
	for f: Array in faces:
		var nrm := -((f[1] as Vector3) - (f[0] as Vector3)).cross((f[2] as Vector3) - (f[0] as Vector3)).normalized()
		var idx: Array = [0, 1, 2] if f.size() == 3 else [0, 1, 2, 0, 2, 3]
		for i: int in idx:
			st.set_normal(nrm)
			st.set_uv(Vector2((f[i] as Vector3).x + (f[i] as Vector3).z, -(f[i] as Vector3).y) * 0.25)
			st.add_vertex(at + (f[i] as Vector3))
	_append(tools, slot, st)

## Section 0 (v3): the causeway from the chamber's door to the outer wall. The ground, the ravine, the water, what lies
## by the road and where are the route's own (CourtRoute._hill); what is built is the kit's: the door stands in a
## scanned cliff that runs along the hill's face, its frame is dressed stone, the road is the kit's cobbles, the
## bridge's piers are masonry and its rails bronze. (The loose stones, the grass and the dead trees are the kit's on the
## whole road already: CourtRoute._rocks, _tufts and _prop.)
static func hill(route: CourtRoute, n: Node3D, k: Future.Kit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4101
	var bx := {}
	# the chamber's door in the rock face: one cliff run behind it, a shorter length either side further back
	var rocks := WorldKit.Set.new(n)
	rocks.shadows = false
	cliff(rocks, "cliff_run_a", 0.0, 63.5, 180.0, 1.15, 2.0)
	# (v11: turned to run along the hill's contour and set deeper: across the slope its downhill end stood 4 m clear of
	# the turf, a slab hung in the air beside the door)
	cliff(rocks, "cliff_nama_b", -28.0, 64.0, 100.0, 1.3, 4.0)
	cliff(rocks, "cliff_nama_b", 24.0, 67.0, 160.0, 1.1, 2.5)
	rocks.commit()
	_feet_flush(route, n, 4102)
	_ravine(route, n)
	var at := Vector3(0, 0, 58.6)
	for sx: float in [-1.0, 1.0]:
		_bx(bx, "kit_wall", Vector3(3.4, 7.0, 4.6), at + Vector3(sx * 3.6, 2.6, 2.2))
		_bx(bx, "kit_ashlar", Vector3(1.0, 5.4, 1.2), at + Vector3(sx * 2.3, 2.5, -0.3))
		_bx(bx, "kit_glow", Vector3(0.08, 4.4, 0.06), at + Vector3(sx * 1.75, 2.3, -0.5))
	_bx(bx, "kit_wall", Vector3(10.6, 2.4, 4.6), at + Vector3(0, 6.6, 2.2))
	_bx(bx, "kit_ashlar", Vector3(6.2, 0.9, 1.5), at + Vector3(0, 5.4, -0.2))
	_bx(bx, "kit_dark", Vector3(3.6, 4.8, 0.2), at + Vector3(0, 2.3, 1.2))
	_bx(bx, "kit_glow", Vector3(4.0, 0.08, 0.06), at + Vector3(0, 4.95, -0.82))
	# the road: worn slabs laid along the causeway (the kit's cobbles: KitSection.after), a kerb of light every 12 m
	var lane := Highland._flat_tool()
	var p := CourtRoute.path(CourtRoute.leg_points(-1, "intro"))
	for i in range(0, p.size() - 8, 8):
		var a: Vector3 = p[i]
		var b: Vector3 = p[i + 8]
		if CourtRoute.floor_at(a.x, a.z).size() > 0:
			continue
		var dir := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
		var bas := Basis(Vector3.UP, atan2(-dir.x, -dir.z))
		var mid := (a + b) * 0.5
		Future._box(lane, Vector3(2.6 + rng.randf_range(-0.15, 0.15), 0.1, a.distance_to(b) + 0.06), mid, bas * Basis(Vector3.RIGHT, atan2(a.y - b.y, 2.0)))
		if i % 48 == 0:
			for sx: float in [-1.0, 1.0]:
				var mp := mid + bas * Vector3(sx * 2.1, 0, 0)
				mp.y = CourtRoute.terrain(mp.x, mp.z)
				Future.mast(k, mp, 2.4, true, 0.35)
		await route._tick()
	Highland._commit(n, "Road", lane, route._mat("pave"), false)
	# the ravine: the falls off the west hill, the stream across the gorge floor, over the sea cliff in one fall
	var falls: Array = []
	var x := -46.0
	while x < CourtRoute.cliff_x(CourtRoute.RAVINE_Z) + 7.0:
		var z := CourtRoute.RAVINE_Z + sin(x * 0.11) * 1.2
		falls.append(Vector3(x, CourtRoute.terrain(x, z), z))
		x += 1.0 if x < -26.0 or x > CourtRoute.cliff_x(CourtRoute.RAVINE_Z) - 2.0 else 2.0
	route._water(n, falls, 3.0)
	# (v12) the falls' white water greyer and dimmer: down the gorge's shaded wall it was a glowing white ribbon, the
	# brightest thing in the ravine
	var wmi := n.get_child(n.get_child_count() - 1) as MeshInstance3D
	if wmi != null and wmi.material_override is ShaderMaterial:
		var wm := (wmi.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		wm.set_shader_parameter("foam", Color(0.44, 0.49, 0.52))
		wm.set_shader_parameter("strands", 1.0)
		wmi.material_override = wm
	await route._tick()
	# the bridge's piers (masonry) and rails (bronze); its deck is a floor
	for z2: float in [-36.0, -43.0, -50.0]:
		for px: float in [2.4, 6.6]:
			_bx(bx, "kit_wall", Vector3(1.1, 16.0, 1.1), Vector3(px, -5.0, z2))
			_bx(bx, "kit_ashlar", Vector3(1.3, 0.35, 1.3), Vector3(px, 2.55, z2))
	for sx2: float in [2.3, 6.7]:
		_bx(bx, "kit_bronze", Vector3(0.12, 0.12, 19.0), Vector3(sx2, 3.7, -43.0))
		for z3 in range(-52, -33, 3):
			_bx(bx, "kit_bronze", Vector3(0.12, 0.95, 0.12), Vector3(sx2, 3.2, float(z3)))
		_bx(bx, "kit_glow", Vector3(0.18, 0.18, 0.18), Vector3(sx2, 3.85, -33.8))
		_bx(bx, "kit_glow", Vector3(0.18, 0.18, 0.18), Vector3(sx2, 3.95, -52.2))
	route._lamp(n, Vector3(4.5, 4.4, -34.0), Color("#ffd29a"), 0.8, 6.0)
	_boxes_commit(n, bx, "KitHill")
	# the cliff's broken lip and stacks in the sea; outcrops on the hill; the ravine's walls (as the route places them)
	var stones: Array = []
	var zc := 66.0
	while zc > -62.0:
		var cx := CourtRoute.cliff_x(zc) + rng.randf_range(-1.5, 2.5)
		var sz := rng.randf_range(1.8, 4.2)
		stones.append(CourtRoute._rock_at(rng, Vector3(cx, CourtRoute.terrain(cx, zc) - sz * 0.3, zc), Vector3(sz * 1.4, sz, sz * 1.2)))
		zc -= rng.randf_range(7.0, 13.0)
	for st: Array in [[52.0, 10.0, 8.0, 30.0], [70.0, -30.0, 10.0, 42.0], [44.0, -70.0, 6.0, 22.0], [90.0, 30.0, 9.0, 26.0]]:
		stones.append(CourtRoute._rock_at(rng, Vector3(float(st[0]), CourtRoute.SEA - 4.0, float(st[1])), Vector3(float(st[2]), float(st[3]), float(st[2]) * 0.9)))
	# (v11: each seated toward the lowest of the ground under it, so its downhill side is not left standing proud of the
	# slope (measured to its full width, most sank out of sight on the steep hill); the bigger ones with turf grown up
	# round them)
	var tufts: Array = []
	for i in 26:
		var rx := rng.randf_range(-70.0, -12.0)
		var rz := rng.randf_range(-58.0, 64.0)
		# (v12: a third bigger; the draws from `rng` as they were, so nothing else on the hill moves)
		var rs0 := rng.randf_range(0.8, 3.0)
		var rs := rs0 * 1.35
		stones.append(CourtRoute._rock_at(rng, Vector3(rx, lerpf(_seat(rx, rz, rs * 0.6), CourtRoute.built_y(rx, rz), 0.3) - rs * 0.2, rz), Vector3(rs * 1.3, rs * 0.8, rs)))
		for k2 in int(rs0 * 2.5):
			var ta := rng.randf() * TAU
			_tuft_at(tufts, rng, Vector3(rx + cos(ta) * rs * rng.randf_range(1.0, 1.7), 0, rz + sin(ta) * rs * rng.randf_range(0.9, 1.5)), rng.randf_range(0.7, 1.3))
	for i in 10:
		var wx := rng.randf_range(-36.0, 16.0)
		for side: float in [-1.0, 1.0]:
			var wz := CourtRoute.RAVINE_Z + side * rng.randf_range(5.0, 7.0)
			var ws := rng.randf_range(2.0, 3.5)
			stones.append(CourtRoute._rock_at(rng, Vector3(wx, lerpf(_seat(wx, wz, ws * 1.2), CourtRoute.built_y(wx, wz), 0.5) - ws * 0.5, wz), Vector3(ws * 1.5, ws * 1.3, ws)))
	route._rocks(n, stones)
	_turf_batch(n, tufts, "KitStoneTurf", [0.3, 0.35, 0.2, 0.15])
	_hill_outcrops(route, n)
	await route._tick()
	# what lies by the road: two dead trees, a dead walker against a slab, a wreck in the turf, a boundary stone
	await route._prop(n, "road_dead_tree", 7.5, Vector3(-9.0, CourtRoute.terrain(-9.0, 10.0), 10.0), 120.0, 0.0, 1)
	await route._prop(n, "road_dead_tree", 6.0, Vector3(15.0, CourtRoute.terrain(15.0, -16.0), -16.0), 30.0, 0.0, 0)
	await route._prop(n, "fu_husk", 2.2, Vector3(-5.0, CourtRoute.terrain(-5.0, -24.0), -24.0), 70.0, 0.05, 1)
	await route._prop(n, "fu_wreck", 3.2, Vector3(-18.0, CourtRoute.terrain(-18.0, 24.0), 24.0), 160.0, 0.08, 0)
	var s := WorldKit.Set.new(n)
	s.add("hr_ring_standing_stone", Vector3(-7.0, CourtRoute.terrain(-7.0, -58.0) - 0.3, -58.0), 40.0, 0.4, "relic")
	s.commit()
	route._tufts(n, -60.0, 16.0, -62.0, 66.0, 1500, 77)
	route._lamp(n, Vector3(0.0, 2.6, 53.0), Color("#9ff0e0"), 1.0, 7.0)

## (v12) Outcrops on the hill above the road, scanned faces 4 to 6 m high turned to the road, their feet in the turf:
## from the road the hill's stones (faceted, 1 to 3 m, most of them 30 m off and more) read as a few pebbles.
static func _hill_outcrops(route: CourtRoute, n: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4121
	var s := WorldKit.Set.new(n)
	s.shadows = false
	# (v13: the fifth was rock_face_a, its scan's top a black band in its own map (the cell's top edge): from the road it
	# lay as a flat slab with a dark stripe along its top. rock_face_b there, its map mossed and even)
	var pieces := ["rock_face_a", "cliff_nama_a", "rock_face_b", "cliff_mountain", "rock_face_b", "cliff_nama_a"]
	var spots := [Vector2(-10, 42), Vector2(-15, 30), Vector2(-5, 17), Vector2(-19, 4), Vector2(-11, -12), Vector2(-24, -22)]
	for i in spots.size():
		var sp: Vector2 = spots[i]
		var m := WorldKit.mesh(pieces[i])
		if m == null:
			continue
		var tall := rng.randf_range(4.0, 6.0)
		var sc := tall / m.get_aabb().size.y
		cliff(s, pieces[i], sp.x, sp.y, 90.0 + rng.randf_range(-35.0, 35.0), sc, tall * rng.randf_range(0.36, 0.46))
	s.ground = []
	s.commit()
	_feet_flush(route, n, 4122)

## (v12) The ravine's walls: the land's own gorge is a smooth height field, its beds and joints only painted on
## (court_ground `kit_rock`). Scanned faces now stand along both its sides in rows, each face its own piece, turned
## and sized apart: one on the gorge's floor, its fronts a few metres out from the gorge's line, and over its heads a
## second and, where the wall is tall enough, a third, each set back a little (a ledge where they meet) and tipped out
## over the gorge. (The long cliff runs were tried first: a run's face curves back along its length, and only its middle
## stood clear of the wall.)
const RAVINE_ROW := ["cliff_nama_a", "rock_face_a", "cliff_mountain", "rock_face_b", "cliff_nama_b"]

static func _ravine(route: CourtRoute, n: Node3D) -> void:
	if OS.get_cmdline_user_args().has("--noravine"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 4111
	var s := WorldKit.Set.new(n)
	# (v12 budget: a face drops to its coarser levels at half the usual distance: seen from the bridge, thirty of them
	# at their full detail were a hundred thousand triangles)
	s.lod_k = 0.5
	s.shadows = false
	var c0 := n.get_child_count()
	var k := 0
	var heads := {}       # (v13) "side|row" -> [[x from, x to, the head's height], ...]
	for side: float in [-1.0, 1.0]:
		for row in 3:
			heads["%d|%d" % [side, row]] = []
			var x := -36.0 + rng.randf_range(0.0, 3.0) + row * 2.5
			while x < (-1.0 if row == 0 else -6.0 - row * 4.0):
				var piece: String = RAVINE_ROW[(k * 2 + row + (1 if side > 0.0 else 0)) % RAVINE_ROW.size()]
				var bb := WorldKit.mesh(piece).get_aabb()
				var tall := rng.randf_range(6.5, 8.5) if row == 0 else rng.randf_range(5.5, 7.5)
				var sc := tall / bb.size.y if piece != "cliff_nama_b" else rng.randf_range(0.6, 0.72)
				var w := bb.size.x * sc
				var front: float = [rng.randf_range(2.4, 3.2), rng.randf_range(4.4, 5.0), rng.randf_range(6.2, 6.8)][row]
				var fz := CourtRoute.RAVINE_Z + side * front
				# (the floor row's foot a metre into the floor at its front; the upper row's on the floor row's heads)
				var foot := CourtRoute.terrain(x + w * 0.5, fz) - 1.0
				if row > 0:
					foot += rng.randf_range(5.0, 6.0) * row
					if CourtRoute.terrain(x + w * 0.5, CourtRoute.RAVINE_Z + side * 10.0) < foot + 4.0:
						x += w * 0.8      # (no wall left above the floor row here: leave it)
						continue
				var yaw := (0.0 if side < 0.0 else 180.0) + rng.randf_range(-14.0, 14.0)
				var lean := 0.0 if row == 0 else rng.randf_range(4.0, 9.0)
				var step := w * rng.randf_range(0.72, 0.85)
				if row > 0:
					# (v13) on the heads of the row below, as the comment above says. Each row's foot was taken from the
					# ground at its own front, which on the gorge's steep side lies far under the row below's heads: the
					# second row hung a metre or two over the first, the third two to four metres over the second (seen from
					# the bridge as a slab of scan floating near the top of the north wall). A face with less than half of
					# itself over the row below is left out.
					var cov := 0.0
					var lo := INF
					for e: Array in heads["%d|%d" % [side, row - 1]]:
						var a := maxf(x, float(e[0]))
						var b := minf(x + w, float(e[1]))
						if b > a:
							cov += b - a
							lo = minf(lo, float(e[2]))
					if cov < w * 0.5:
						x += step
						k += 1
						continue
					foot = lo - 0.6
				_ravine_face(s, piece, x + w * 0.5, side, front, foot, sc, yaw, lean)
				(heads["%d|%d" % [side, row]] as Array).append([x, x + w, foot + bb.end.y * sc])
				x += step
				k += 1
	# (v13) stones in the falls' way and along their edges, so the water comes down over rock (it was a sheet laid on the
	# gorge's head, a ribbon): scanned boulders every two metres or so down the steep part, at alternate edges, and a
	# smaller one in the stream every third
	s.lean = 0.0
	s.ground = []
	var frng := RandomNumberGenerator.new()
	frng.seed = 4131
	var fx := -45.0
	var fi := 0
	while fx < -27.0:
		var fzc := CourtRoute.RAVINE_Z + sin(fx * 0.11) * 1.2
		var pc: String = ["boulder_a", "boulder_b", "boulder_c"][fi % 3]
		var fm := WorldKit.mesh(pc)
		if fm != null:
			var mid := fi % 3 == 2
			var size := frng.randf_range(0.5, 0.8) if mid else frng.randf_range(1.0, 1.8)
			var off := frng.randf_range(-0.5, 0.5) if mid else (1.0 if fi % 2 == 0 else -1.0) * frng.randf_range(1.3, 1.9)
			s.add(pc, Vector3(fx, CourtRoute.terrain(fx, fzc + off) - size * 0.35, fzc + off), frng.randf() * 360.0, size / fm.get_aabb().get_longest_axis_size())
		fx += frng.randf_range(1.6, 2.6)
		fi += 1
	s.commit()
	# (the scans in the gorge's own grey: in their colour, in the sun, they stood out as pale cream slabs against it)
	var greyed := {}
	for i in range(c0, n.get_child_count()):
		var mi := n.get_child(i) as MeshInstance3D
		if mi == null:
			continue
		for si in mi.get_surface_override_material_count():
			var sm := mi.get_surface_override_material(si) as ShaderMaterial
			if sm == null:
				continue
			if not greyed.has(sm):
				var g := sm.duplicate() as ShaderMaterial
				var t: Variant = g.get_shader_parameter("tint")
				# (v13: with the tint reaching them (v12's last fix), x 0.62 made them dark brown slabs, darker than the
				# gorge's own walls in the same light; a lighter grey, the scans' colour half taken out, less moss)
				if t is Color:
					g.set_shader_parameter("tint", Color((t as Color).r * 0.84, (t as Color).g * 0.85, (t as Color).b * 0.88))
				g.set_shader_parameter("desat", 0.45)
				g.set_shader_parameter("up_moss", 0.55)
				greyed[sm] = g
			mi.set_surface_override_material(si, greyed[sm])
	_feet_flush(route, n, 4109)

## One of the ravine's faces: `piece` with its front `front` metres out from the gorge's line on `side`, its foot at
## height `foot`.
static func _ravine_face(s: WorldKit.Set, piece: String, x: float, side: float, front: float, foot: float, sc: float, yaw: float, lean: float) -> void:
	var m := WorldKit.mesh(piece)
	if m == null:
		return
	var fz := CourtRoute.RAVINE_Z + side * front
	var at := Vector3(x, foot, fz + side * m.get_aabb().end.z * sc)
	s.lean = lean
	s.ground = [Vector3(0, 1.0 / sc, 0), 1.6, Vector2.ZERO] if lean == 0.0 else []
	s.add(piece, at, yaw, sc)
	if lean == 0.0:
		# (the floor row: scree and stones fallen from it at its foot)
		_foot_of(piece, WorldKit.xf(at, yaw, sc))

## Section 1 (v3): the outer wall and its breach, the rubble yard, the guard post, the guardhouse, the stair and the
## wall-walk's curtain, the lane to the postern. Floors, ways, stops, rooms' insides, lamps and occluders as the route
## has them (CourtRoute._outer); the walls are the kit's: thick runs for the outer wall (the two at the breach in their
## broken states, what fell heaped inside), thin runs for the yard's west wall, the lane and the east curtain, plain
## masonry for the two rooms and the stair's rails.
static func outer(route: CourtRoute, n: Node3D, k: Future.Kit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5202
	var s := WorldKit.Set.new(n)
	# (one mesh a material for the whole section: its walls stand round one yard and are seen together, and as
	# separate pieces they were sixty draws more than the old section's)
	s.merge = true
	# (v4: two bands, the yard and the lane beside the forecourt, cut at z = -105: from the forecourt the yard behind
	# the camera is not drawn. Three bands saved no more and were thirty objects more.)
	# (v12: cut at z = -100 instead. The east wall's length from -101.6 ran to -113.6 in the yard's band, so the yard's
	# mesh reached past the forecourt's cameras and was drawn from them whole, looking away from it.)
	s.cell = 45.0
	s.cell_off = 10.0
	# the outer wall (its body 3.4 m deep behind the line z = -74.8), broken in the middle
	s.add("fort_thick_straight_01", Vector3(-40.6, 3.0, -74.8))
	s.add("fort_thick_straight_01", Vector3(-28.6, 3.0, -74.8))
	s.add("fort_thick_straight_01_broken", Vector3(-16.6, 3.0, -74.8))
	s.add("fort_thick_straight_01_rubble", Vector3(-16.6, 3.0, -74.8))
	s.add("fort_thick_straight_01_broken_b", Vector3(4.6, 3.0, -74.8))
	s.add("fort_thick_straight_01_rubble_b", Vector3(4.6, 3.0, -74.8))
	s.add("fort_thick_end_02", Vector3(16.6, 3.0, -74.8))
	# lengths of it that came down whole, in the yard
	s.add("fort_fallen_c", Vector3(8.6, 3.2, -84.2), 150.0, 0.8)
	s.add("fort_fallen_b", Vector3(-10.4, 3.2, -84.6), 215.0, 0.75)
	# the yard's west wall, the lane's wall up to the postern (stepping up with the lane), the east curtain (sunk so
	# that its merlons stand a man's chest above the wall-walk)
	s.add("fort_thin_straight_04", Vector3(-18.06, 3.2, -84.0), -90.0)
	s.add("fort_thin_straight_01", Vector3(-18.06, 3.2, -96.0), -90.0)
	s.add("fort_thin_straight_02", Vector3(-17.56, 3.2, -108.0), -90.0)
	s.add("fort_thin_straight_01", Vector3(-17.56, 3.3, -120.0), -90.0)
	s.add("fort_thin_straight_01", Vector3(-17.56, 4.2, -132.0), -90.0)
	s.add("hr_fort_pier", Vector3(-17.0, 4.6, -134.0), 90.0)
	for z: float in [-77.6, -89.6, -101.6, -113.6]:
		s.add("fort_thin_straight_01" if z != -101.6 else "fort_thin_straight_02", Vector3(17.6, 2.4, z), 90.0)
	for z: float in [-89.6, -101.6, -113.6]:
		s.add("hr_fort_pier", Vector3(15.6, 3.2, z), -90.0)
	s.add("hr_ring_standing_stone", Vector3(-6.0, 3.2, -104.5), 20.0, 0.38, "relic")
	s.commit()
	_blocks(n, -1.0, [[-6.5, -79.6, 8, 1.7], [6.5, -79.6, 8, 1.7], [-9.0, -85.0, 5, 2.0], [9.5, -84.0, 4, 2.0], [9.5, -103.0, 4, 1.5]], 41, 3.5,
		[CourtRoute.MONUMENT, Vector3(14.1, 0, -91.4)])
	for o: Array in [[Vector3(-22.0, 7.5, -76.5), Vector3(22, 9, 1.2)], [Vector3(14.0, 5.0, -76.5), Vector3(8, 4, 1.2)], [Vector3(16.6, 6.0, -101.0), Vector3(1.2, 6.0, 48.0)]]:
		route._occluder(n, o[0], o[1])
	var bx := {}
	# the stair-foot guard post against the curtain: a sentry's room, its door open on the yard, a light left burning
	var gp := Vector3(14.1, 3.2, -91.4)
	_bx(bx, "kit_wall", Vector3(3.0, 4.0, 0.4), gp + Vector3(0, 2.0, 2.2))
	_bx(bx, "kit_wall", Vector3(3.0, 4.0, 0.4), gp + Vector3(0, 2.0, -2.2))
	_bx(bx, "kit_wall", Vector3(0.4, 4.0, 1.4), gp + Vector3(-1.5, 2.0, 1.5))
	_bx(bx, "kit_wall", Vector3(0.4, 4.0, 1.4), gp + Vector3(-1.5, 2.0, -1.5))
	_bx(bx, "kit_wall", Vector3(0.4, 1.3, 1.6), gp + Vector3(-1.5, 3.35, 0))
	_bx(bx, "kit_ashlar", Vector3(3.5, 0.3, 4.9), gp + Vector3(0, 4.15, 0))
	for sz: float in [-0.86, 0.86]:
		_bx(bx, "kit_ashlar", Vector3(0.5, 2.8, 0.14), gp + Vector3(-1.5, 1.4, sz))
	_bx(bx, "kit_ashlar", Vector3(0.55, 0.16, 1.9), gp + Vector3(-1.5, 2.76, 0))
	_door_leaf(bx, gp + Vector3(-2.15, 1.32, 1.35), Basis(Vector3.UP, -1.25), 2.6, 1.5, 9211)
	# (v13: its back wall the room's rubble, lit by its lamp; in the dark of a doorway (kit_dark) the open door showed a
	# black void from the stair's foot)
	_bx(bx, "kit_wall", Vector3(0.1, 3.6, 3.9), gp + Vector3(1.35, 1.8, 0))
	_bx(bx, "kit_ashlar", Vector3(0.6, 0.9, 1.2), gp + Vector3(0.9, 0.45, 1.3))
	route._lamp(n, gp + Vector3(0.6, 2.6, -0.8), Color("#ffb878"), 0.9, 4.5)
	# the stair's side wall and the wall-walk's inner rail
	_bx(bx, "kit_wall", Vector3(0.4, 1.0, 7.5), Vector3(11.8, 8.3, -113.25))
	_bx(bx, "kit_ashlar", Vector3(0.5, 0.14, 7.6), Vector3(11.8, 8.87, -113.25))
	_bx(bx, "kit_wall", Vector3(0.6, 2.6, 12.0), Vector3(11.6, 4.2, -103.5))
	_bx(bx, "kit_ashlar", Vector3(0.7, 0.14, 12.1), Vector3(11.6, 5.57, -103.5))
	# (v8, the reviewer's second item) the two flights' open flanks were the treads' own blank sides: a raked wall of
	# the yard's masonry up each, standing a parapet's height over the treads, coped; and a nosing of dressed stone on
	# every tread, so the flight is one stone with the coping (the treads themselves are the route's mesh)
	_raked(bx, "kit_wall", Vector3(11.62, 2.9, -95.0), Vector3(11.62, 2.9, -109.5), 3.85, 8.45, Vector3(0.38, 0, 0))
	# (v9: the coping in stones a metre or so long with open joints, each a little out of line; a nosing is a square
	# bar set on its edge, so a tread's edge is a chamfer and not a box's corner)
	var crng := RandomNumberGenerator.new()
	crng.seed = 9107
	var ra := atan(4.6 / 14.5)
	var t0 := 0.0
	while t0 < 0.999:
		var l := minf(crng.randf_range(0.8, 1.3) / 15.21, 1.0 - t0)
		var tm := t0 + l * 0.5
		_slate(bx, Vector3(0.52 + crng.randf_range(-0.02, 0.03), 0.14, l * 15.21 - 0.05), Vector3(11.81, lerpf(3.85, 8.45, tm) + 0.07 + crng.randf_range(-0.008, 0.008), lerpf(-95.0, -109.5, tm)), Basis(Vector3.RIGHT, ra) * Basis(Vector3.UP, crng.randf_range(-0.012, 0.012)), crng, "kit_copev")
		t0 += l
	_raked(bx, "kit_wall", Vector3(5.0, 4.2, -114.5), Vector3(12.0, 4.2, -114.5), 5.15, 8.45, Vector3(0, 0, 0.36))
	var rb := atan(3.3 / 7.0)
	t0 = 0.0
	while t0 < 0.999:
		var l := minf(crng.randf_range(0.8, 1.3) / 7.74, 1.0 - t0)
		var tm := t0 + l * 0.5
		_slate(bx, Vector3(l * 7.74 - 0.05, 0.14, 0.5 + crng.randf_range(-0.02, 0.03)), Vector3(lerpf(5.0, 12.0, tm), lerpf(5.15, 8.45, tm) + 0.07 + crng.randf_range(-0.008, 0.008), -114.32), Basis(Vector3.BACK, rb) * Basis(Vector3.UP, crng.randf_range(-0.012, 0.012)), crng, "kit_copev")
		t0 += l
	# (v11) the flanks' low ends quoined in dressed stone, their arrises chipped (they were the rubble's own box corners)
	var qst := SurfaceTool.new()
	qst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var qrng := RandomNumberGenerator.new()
	qrng.seed = 9311
	_quoins(qst, Vector3(11.62, 2.9, -95.0), 0.95, Vector3(0, 0, -1), Vector3(1, 0, 0), qrng, 0.38)
	_quoins(qst, Vector3(5.0, 4.2, -114.5), 0.95, Vector3(1, 0, 0), Vector3(0, 0, 1), qrng, 0.36)
	for st: int in 23:
		_bx(bx, "kit_cope", Vector3(2.5, 0.06, 0.06), Vector3(13.25, lerpf(3.2, 7.8, float(st) / 22.0) - 0.04, lerpf(-95.0, -109.5, float(st) / 23.0) + 0.0), Basis(Vector3.RIGHT, PI * 0.25))
	for st: int in 16:
		_bx(bx, "kit_cope", Vector3(0.06, 0.06, 2.5), Vector3(lerpf(5.0, 12.0, float(st) / 16.0), lerpf(4.5, 7.8, float(st) / 15.0) - 0.04, -115.75), Basis(Vector3.BACK, PI * 0.25))
	await route._tick()
	# the guardhouse: a room of its own, its door hanging from one hinge (x -16..-8, z -96..-106)
	var gh := Vector3(-12.0, 3.2, -101.0)
	_bx(bx, "kit_wall", Vector3(8.4, 4.2, 0.5), gh + Vector3(0, 2.1, 5.0))
	_bx(bx, "kit_wall", Vector3(8.4, 4.2, 0.5), gh + Vector3(0, 2.1, -5.0))
	_bx(bx, "kit_wall", Vector3(0.5, 4.2, 10.4), gh + Vector3(-4.0, 2.1, 0))
	_bx(bx, "kit_wall", Vector3(0.5, 4.2, 4.0), gh + Vector3(4.0, 2.1, 3.1))
	_bx(bx, "kit_wall", Vector3(0.5, 4.2, 4.0), gh + Vector3(4.0, 2.1, -3.1))
	_bx(bx, "kit_wall", Vector3(0.5, 1.0, 2.2), gh + Vector3(4.0, 3.7, 0))
	# (v11) quoins at its four corners, toothed into the rubble, up to the wall plate
	for cn: Array in [[Vector3(-16.25, 3.2, -95.75), Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(-7.75, 3.2, -95.75), Vector3(-1, 0, 0), Vector3(0, 0, -1)],
			[Vector3(-16.25, 3.2, -106.25), Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(-7.75, 3.2, -106.25), Vector3(-1, 0, 0), Vector3(0, 0, 1)]]:
		_quoins(qst, cn[0], 4.2, cn[1], cn[2], qrng)
	# (the coping's weathered grey: in the cream ashlar's colour they stood out from the rubble as a pasted-on column)
	_append(bx, "kit_cope", qst)
	# (v5: a roof on it. It was a flat slab.)
	_roof(bx, gh + Vector3(0, 4.2, 0), 4.25, 10.5, 32.0, 5203)
	# (v7) the doorway's frame: oak posts and a lintel proud of the wall, so the jamb is not a black strip
	for dz: float in [-1.02, 1.02]:
		_bx(bx, "kit_timber", Vector3(0.2, 3.2, 0.16), gh + Vector3(4.2, 1.6, dz))
	_bx(bx, "kit_timber", Vector3(0.24, 0.2, 2.4), gh + Vector3(4.2, 3.12, 0))
	_door_leaf(bx, gh + Vector3(4.6, 1.5, 1.45), Basis(Vector3.UP, 1.1), 3.0, 1.1, 9212)
	for z3: float in [-3.6, 3.6]:
		Future.console(k, gh + Vector3(-2.6, 0, z3), 90.0, 2.0)
	route._lamp(n, gh + Vector3(-1.0, 3.3, 0), Color("#ffc890"), 1.2, 6.5)
	for z4: float in [-5.0, 5.0]:
		route._occluder(n, gh + Vector3(0, 2.0, z4), Vector3(8.2, 4.0, 0.3))
	route._occluder(n, gh + Vector3(-4.0, 2.0, 0), Vector3(0.3, 4.0, 10.2))
	for z5: float in [-3.1, 3.1]:
		route._occluder(n, gh + Vector3(4.0, 2.0, z5), Vector3(0.3, 4.0, 3.8))
	route._occluder(n, gh + Vector3(4.0, 3.7, 0), Vector3(0.3, 0.8, 2.4))
	route._occluder(n, gh + Vector3(0, 4.4, 0), Vector3(9.0, 0.3, 11.0), Basis(Vector3.RIGHT, 0.04))
	# (v10) earth and wet trodden off the stair onto the flags at the foot of each flight
	var dirt := Color(0.07, 0.058, 0.045)
	_blot(n, "KitStairFoot", Vector3(13.25, CourtRoute.built_y(13.25, -93.9) + 0.015, -93.9), Vector2(3.4, 2.6), 0.75, dirt,
		[[Vector3(3.9, CourtRoute.built_y(3.9, -115.75) + 0.015, -115.75), Vector2(2.8, 3.6), 0.75, dirt]])
	# (v10: the stair's coping stones each their own tone (the vertex colour, as a roof's slates): it read as one pale slab)
	var cope := WorldKit.material("kit_cope", "fortress", true).duplicate() as ShaderMaterial
	cope.set_shader_parameter("vcol", 1.0)
	_boxes_commit(n, bx, "KitOuter", {"kit_wall": _damp_wall(3.2), "kit_copev": cope})
	# the fallen head in the rubble (where the Witness is found), a wreck
	await route._prop(n, "statue_head", 2.4, CourtRoute.MONUMENT + Vector3(0.6, 0, -0.4), -50.0, 0.04, 1)
	await route._prop(n, "fu_wreck", 2.4, Vector3(6.5, 3.2, -82.5), 140.0, 0.05, 1)
	for sx4: float in [-1.0, 1.0]:
		Future.beacon(k, Vector3(sx4 * 5.5, 3.2, -88.0 + sx4 * 2.0), 2.4, sx4 * 15.0)
	route._lamp(n, Vector3(-5.5, 5.3, -90.0), Color(route.arena.theme.fire), 1.6, 8.0, true)
	route._lamp(n, Vector3(5.5, 5.3, -86.0), Color(route.arena.theme.fire), 1.6, 8.0, true)
	# the hill above the yard and the lane, west: one cliff face along it
	var rocks := WorldKit.Set.new(n)
	rocks.shadows = false
	cliff(rocks, "cliff_run_b", -29.0, -104.0, 90.0, 1.12, 2.5)       # (v4: its own run; the hill, this yard and the winch yard had one cliff three times)
	rocks.commit()
	_feet_flush(route, n, 4103)
	_solid(n, [[Vector3(-22.6, 7.0, -76.5), Vector3(36.0, 8.0, 3.4)], [Vector3(12.6, 7.0, -76.5), Vector3(16.0, 8.0, 3.4)],
		[Vector3(-17.0, 7.0, -87.0), Vector3(2.0, 7.0, 18.0)], [Vector3(-16.5, 7.0, -116.0), Vector3(2.0, 7.0, 40.0)],
		[Vector3(16.6, 6.0, -101.0), Vector3(2.0, 7.0, 48.0)], [Vector3(8.6, 4.0, -84.2), Vector3(3.0, 2.0, 4.0)], [Vector3(-10.4, 4.0, -84.6), Vector3(3.0, 2.0, 4.0)]])
	var stones: Array = []
	for i in 14:
		var rx := rng.randf_range(-12.0, 12.0)
		var rz := rng.randf_range(-81.0, -104.0)
		if absf(rx) < 3.5 or (rx > 10.0 and rz < -94.0):
			continue
		var rs := rng.randf_range(0.3, 0.8)
		stones.append(CourtRoute._rock_at(rng, Vector3(rx, 3.2 - rs * 0.2, rz), Vector3(rs * 1.4, rs * 0.7, rs)))
	route._rocks(n, stones)
	route._tufts(n, -60.0, 30.0, -62.0, -110.0, 500, 78)
	route._clutter(n, -16.0, 15.5, -56.0, -106.0, 61)

## Section 2: the forecourt and the barbican.
static func barbican(route: CourtRoute, n: Node3D, k: Future.Kit) -> void:
	var s := WorldKit.Set.new(n)
	# (v3 budget: one mesh for what casts a shadow and one for what does not: the gatehouse, its towers, bays and piers
	# are seen together from the outer yard, and as pieces they were forty objects more than the old barbican)
	s.merge = true
	# (v12 budget: the inner bay its own band, z -130 and beyond. As one mesh its bounds reached to the winch yard's
	# edge, z -138.4, and the whole gatehouse was drawn, and its shadow, from the yard looking away from it.)
	s.cell = 30.0
	s.cell_off = 130.0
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
	# the two round towers the gate stands between (v2: the old barbican's silhouette): the west one roofed in green
	# copper, the east one open to the sky, as it was
	for sx: float in [-1.0, 1.0]:
		s.add("hr_fort_gate_tower", Vector3(sx * 7.0, COURT, -128.8), 90.0 + sx * 20.0, 1.0, "fortress_tower")
	s.add("hr_fort_tower_roof", Vector3(-7.0, COURT + 14.25, -128.8))
	# a boundary stone of the Ring's kind in the forecourt (where the kit's pylon stood)
	s.add("hr_ring_standing_stone", Vector3(-9.5, COURT, -116.0), 30.0, 0.42, "relic")
	for sx: float in [-1.0, 1.0]:
		s.add("hr_tech_lamp", Vector3(sx * 3.95, COURT + 3.3, -125.86))
		route._lamp(n, Vector3(sx * 3.95, COURT + 3.0, -125.2), Color("#ffd9a0"), 1.2, 7.0)
		# the braziers either side of the gate, burning (the old barbican's own, built by the route's kit)
		Future.beacon(k, Vector3(sx * 5.7, COURT, -122.4), 2.5, sx * 20.0)
		# (v14: the stair foot's first step glowed salmon: the fire's own red-orange on a near-grey step. A yellower, weaker light: firelit stone)
		route._lamp(n, Vector3(sx * 5.7, COURT + 2.1, -122.4), Color("#ffbf78"), 1.35, 8.0, true)
	# what fell from the east tower's head lies at its foot
	_heap(s, "fort_thin_straight_04_rubble", Vector3(10.4, COURT, -123.6), 200.0, 0.55)
	s.commit()
	_blocks(n, COURT, [[10.4, -123.0, 7, 1.9], [-9.0, -124.2, 4, 1.6], [6.0, -119.0, 3, 2.2]], 21, 3.6, [Vector3(-9.5, 0, -116.0)])
	_solid(n, [[Vector3(-6.4, 9.0, -127.3), Vector3(3.4, 9.0, 2.6)], [Vector3(6.4, 9.0, -127.3), Vector3(3.4, 9.0, 2.6)],
		[Vector3(-3.55, 8.0, -132.4), Vector3(1.1, 7.0, 12.0)], [Vector3(3.55, 8.0, -132.4), Vector3(1.1, 7.0, 12.0)],
		[Vector3(-7.6, 8.0, -128.4), Vector3(6.0, 7.0, 2.0)], [Vector3(10.6, 8.0, -128.4), Vector3(12.0, 7.0, 2.0)],
		[Vector3(-7.0, 10.0, -128.8), Vector3(6.4, 12.0, 6.4)], [Vector3(7.0, 10.0, -128.8), Vector3(6.4, 12.0, 6.4)],
		[Vector3(10.4, 5.2, -123.6), Vector3(3.4, 1.4, 3.4)]])
	# occluders, inside solid masonry only (never across an opening that is walked or looked through)
	for o: Array in [[Vector3(-4.0, COURT + 4.7, -127.3), Vector3(0.9, 9.0, 2.2)], [Vector3(4.0, COURT + 4.7, -127.3), Vector3(0.9, 9.0, 2.2)],
			[Vector3(0, COURT + 7.9, -127.3), Vector3(8.6, 2.8, 2.2)], [Vector3(-3.55, COURT + 3.2, -132.4), Vector3(0.9, 7.0, 11.5)],
			[Vector3(3.55, COURT + 3.2, -132.4), Vector3(0.9, 7.0, 11.5)], [Vector3(0, COURT + 7.1, -132.4), Vector3(7.8, 0.6, 11.5)],
			[Vector3(-7.6, COURT + 3.0, -129.0), Vector3(5.8, 6.0, 0.7)], [Vector3(10.6, COURT + 3.0, -129.0), Vector3(11.6, 6.0, 0.7)],
			[Vector3(-7.0, COURT + 6.5, -128.8), Vector3(4.2, 13.0, 4.2)], [Vector3(7.0, COURT + 6.5, -128.8), Vector3(4.2, 13.0, 4.2)]]:
		route._occluder(n, o[0], o[1])
	route._clutter(n, -12.0, 12.0, -106.0, -127.0, 62)
	# the banner that still flies beside the gate (the barbican's officer stands under it)
	# (v2: on the west tower's face, clear of the masonry; in v1 it hung inside the gatehouse's wall)
	await route._prop(n, "banner", 4.6, Vector3(-7.0, COURT + 3.4, -125.3), 0.0, 0.0, 0)
	var cb := {}
	_corbels(cb, Vector3(0, COURT, -126.0))
	_boxes_commit(n, cb, "KitCorbels")
	s = WorldKit.Set.new(n)
	s.add("hr_tech_conduit_4m", Vector3(-8.0, COURT + 8.15, -125.36), 0.0, 0.5)
	s.commit()
	route._lamp(n, Vector3(0, COURT + 3.2, -132.0), Color("#ffc890"), 1.0, 6.0)

## Section 3: the winch yard, the inner gate, the gate passage and the murder hole off it.
static func winch(route: CourtRoute, n: Node3D) -> void:
	var open: bool = Game.profile.get("flags", {}).has("courtyard_gate") if not Game.profile.is_empty() else false
	var past: bool = not Game.run.is_empty() and int(Game.run.get("stage", 0)) >= 4
	var s := WorldKit.Set.new(n)
	# (v4) seen from the forecourt and the outer yard (40 m and more from its middle) the yard is one shadowless mesh
	s.far_at = 40.0
	# west: the curtain (battered face to the hill) with the wall-walk arcade inside it, and the postern across the lane
	# (v3: the sun stands in the south-east. The west curtain, the inner wall and the towers throw their shadows out of
	# the yard, on the hill and beyond the wall, where nothing is seen: they are not drawn into the shadow maps. The east
	# curtain, the south wall, the gatehouse, the arcade and the passage are.)
	s.shadows = false
	s.add("fort_thin_straight_02", Vector3(-17.56, YARD, -157.0), -90.0)
	# (v2, the Courtyard is Fallen: this half run is down to its lower courses, what fell lies at its foot)
	s.add("fort_thin_straight_04_broken", Vector3(-17.56, YARD, -145.0), -90.0)
	s.shadows = true
	# (v7: what fell here is a broken length of the wall and its blocks; the kit's rubble heap read as a brown lump)
	s.add("fort_fallen_c", Vector3(-15.3, YARD, -141.6), -65.0, 0.7)
	s.add("fort_walkway_straight_01", Vector3(-15.5, YARD, -157.0), -90.0)
	s.add("fort_thin_gate_01", Vector3(-16.25, YARD, -135.6))
	s.add("fort_thin_straight_04", Vector3(-10.25, YARD, -135.6))
	s.add("fort_thin_straight_01", Vector3(4.1, YARD, -135.6))
	# east: the curtain over the sea cliff, piers at its joints, a seam of the old machinery between them
	# (v2: breached over the sea cliff; most of it went down the cliff, the rest lies inside against the wall's foot)
	s.add("fort_thin_straight_01_broken", Vector3(14.06, YARD, -137.0), 90.0)
	_heap(s, "fort_thin_straight_01_rubble", Vector3(12.4, YARD, -143.9), 90.0, 0.6)
	s.add("fort_thin_straight_03", Vector3(14.06, YARD, -149.0), 90.0)
	for z: float in [-143.0, -149.0, -155.0]:
		s.add("hr_fort_pier", Vector3(12.0, YARD, z), -90.0)
	s.shadows = false
	s.add("hr_tech_seam_panel", Vector3(12.0, YARD, -146.0), -90.0, 1.0, "fortress_engine")
	s.add("hr_tech_junction", Vector3(12.0, YARD + 5.0, -146.0), -90.0, 1.0, "fortress_engine")
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 5.0, -148.3), -90.0, 0.42, "fortress_engine")
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 5.0, -145.4), -90.0, 0.42, "fortress_engine")
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 3.9, -154.2), -90.0, 1.0, "fortress_engine")
	s.add("hr_tech_conduit_4m", Vector3(12.0, YARD + 3.9, -142.2), -90.0, 1.0, "fortress_engine")
	s.shadows = true
	s.add("hr_tech_engine_node", Vector3(8.8, YARD, -152.6), 20.0, 1.0, "fortress_engine")
	# north: the inner wall, its gatehouse, the towers at its ends
	s.add("hr_fort_gatehouse", Vector3(0, YARD, -156.9))
	s.shadows = false
	s.add("fort_thick_straight_01", Vector3(-16.5, YARD, -157.2))
	# (v2: the inner wall's east end fallen into the yard's corner; the rubble piece turned so it lies on this side)
	s.add("fort_thick_straight_01_broken", Vector3(4.5, YARD, -157.2))
	_heap(s, "fort_thick_straight_01_rubble", Vector3(11.6, YARD, -154.6), 180.0, 0.8)
	s.shadows = true
	# fallen masonry in the open yard: merlons and coping off the inner wall, short of the road through
	_heap(s, "fort_thin_straight_04_rubble", Vector3(-8.4, YARD, -153.4), 35.0, 0.5)
	_heap(s, "fort_thin_straight_01_rubble", Vector3(5.6, YARD, -154.8), 160.0, 0.42)
	# (v3) lengths of wall that came down whole: one off the west curtain lying out into the yard, one off the inner
	# wall beside the gate
	s.add("fort_fallen_a", Vector3(-11.2, YARD, -149.4), 75.0)
	s.add("fort_fallen_b", Vector3(-9.5, YARD, -155.7), 90.0, 0.8)
	s.shadows = false
	s.add("fort_tower_round", Vector3(-22.0, YARD - 1.0, -160.5), 0.0, 1.0, "fortress_tower")
	s.add("fort_tower_round", Vector3(20.5, YARD - 1.0, -160.5), 40.0, 1.0, "fortress_tower")
	for sx: float in [-1.0, 1.0]:
		s.add("hr_tech_lamp", Vector3(sx * 4.0, YARD + 3.3, -156.76))
	s.shadows = true
	route._lamp(n, Vector3(-4.0, YARD + 3.0, -156.1), Color("#ffd9a0"), 1.3, 7.0)
	route._lamp(n, Vector3(4.0, YARD + 3.0, -156.1), Color("#ffd9a0"), 1.3, 7.0)
	# the winch (its wheel where the knight turns it) and the well
	# (v13: its stone with little moss, "fortress_dry": the plinth read as a green board)
	s.add("hr_fort_winch", Vector3(-8.8, YARD, -144.5), 0.0, 1.0, "fortress_dry")
	# (v7) the back and sides of its counterweight housing were a blank pale slab: bronze straps as on its face, a
	# band at half height, and a boarded hatch with its own straps
	var wb := {}
	var wo := Vector3(-8.8, YARD, -144.5)
	for x: float in [-0.6, 0.0, 0.6]:
		_bx(wb, "kit_bronze", Vector3(0.1, 2.14, 0.06), wo + Vector3(x, 1.23, -1.53))
	_bx(wb, "kit_bronze", Vector3(2.26, 0.12, 0.07), wo + Vector3(0, 1.3, -1.535))
	_bx(wb, "kit_timber", Vector3(0.5, 0.9, 0.05), wo + Vector3(0.3, 0.68, -1.525))
	for y: float in [0.42, 0.94]:
		_bx(wb, "kit_bronze", Vector3(0.54, 0.05, 0.07), wo + Vector3(0.3, y, -1.535))
	for sx: float in [-1.0, 1.0]:
		_bx(wb, "kit_bronze", Vector3(0.06, 2.14, 0.1), wo + Vector3(sx * 1.13, 1.23, -1.12))
	# (v7, the reviewer's first item) the inner wall west of the gatehouse: the kit's thick wall is 7 m, and the old
	# Courtyard's wall-head (CourtDress: corbels and merlons, kept) stands at 9 m, so from the yard it was a beam of
	# merlons on the skyline with ivy hanging in the air under it. The wall's masonry carried up to it, on a plinth.
	# (east of it the same: the kit's wall there is broken down, and the wall-head ran on over the gap)
	for sx: float in [-1.0, 1.0]:
		# (v8: its face out to the corbels' own, z -156.95, and up into them: seen from below the band was still a beam)
		_bx(wb, "kit_wall", Vector3(12.2, 9.3, 2.5), Vector3(sx * 10.5, YARD + 4.65, -158.2))
		_bx(wb, "kit_cope", Vector3(12.2, 0.5, 2.7), Vector3(sx * 10.5, YARD + 0.25, -158.2))
	_corbels(wb, Vector3(0, YARD, -156.9))
	_boxes_commit(n, wb, "KitWinchStraps", {"kit_wall": _damp_wall(YARD)})
	_winch_chain(n)
	# (v10) the passage floor under the guardian's seat (CourtRoute.ENCOUNTERS, stop 4) and his feet
	_blot(n, "KitSeatShade", Vector3(1.6, CourtRoute.built_y(1.6, -167.3) + 0.015, -167.3), Vector2(2.6, 3.2), 0.8)
	s.add("hr_fort_well", Vector3(8.2, YARD, -144.5))
	# the gate passage: three bays, the first with the doorway into the murder hole (local -Y of the bay is east here)
	s.add("hr_fort_vault_bay_door", Vector3(0, YARD, -159.5), 90.0)
	s.add("hr_fort_vault_bay", Vector3(0, YARD + 0.25, -165.5), 90.0)
	s.add("hr_fort_vault_bay", Vector3(0, YARD + 0.5, -171.5), 90.0)
	s.commit()
	# the cliff the yard is cut into, west and north-west (v2: five different scanned cliffs, not one scaled up)
	var rocks := WorldKit.Set.new(n)
	rocks.shadows = false
	# [piece, x, z, yaw, scale, how far its foot is sunk]
	# (v3: one face that continues along the hill above the west curtain, `cliff_run_a`, in place of three of the five;
	# the other scans stand further back up the hill. Each is taken into the ground at its foot.)
	# (v11: rock_face_b and cliff_nama_a set 3 and 5 m deeper: on the hill's slope their downhill sides stood clear of the
	# turf, a pile of rock hung over the forecourt's wall)
	for r: Array in [["cliff_run_c", -27.5, -150.0, 90.0, 0.8, 2.5], ["rock_face_b", -31.0, -127.0, 110.0, 3.2, 7.0],
			["cliff_mountain", -37.0, -172.0, 200.0, 2.0, 5.0], ["cliff_nama_a", -41.0, -112.0, 140.0, 3.0, 9.0],
			["rock_face_a", -47.0, -142.0, 60.0, 3.0, 4.0]]:
		cliff(rocks, str(r[0]), float(r[1]), float(r[2]), float(r[3]), float(r[4]), float(r[5]))
	rocks.ground = []
	_feet_flush(route, n, 4105)
	# two outcrops the yard was built round, in its corners
	rocks.add("boulder_b", Vector3(-12.9, YARD - 0.35, -139.6), 15.0, 0.95)
	rocks.add("boulder_c", Vector3(10.6, YARD - 0.5, -138.6), 250.0, 0.7)
	rocks.commit()
	# (v13: the strew east of the yard's middle moved from x 4.5 to 8: with the gate fight met 4 m out (CourtRoute
	# `kit_meet`) its blocks stood between the duel's lens and the fighters)
	_blocks(n, YARD, [[-14.6, -143.0, 11, 1.6], [11.6, -141.6, 7, 1.7], [10.8, -155.0, 6, 1.6], [-6.5, -154.5, 6, 1.8], [5.8, -154.6, 5, 1.5],
		[-10.5, -150.0, 5, 2.0], [8.0, -148.5, 3, 2.0]], 33, 3.3, [Vector3(-8.8, 0, -144.5), Vector3(8.2, 0, -144.5), Vector3(8.8, 0, -152.6)])
	_solid(n, [[Vector3(-11.2, 6.0, -149.4), Vector3(2.6, 1.2, 3.0)], [Vector3(-11.4, 6.6, -155.7), Vector3(4.2, 2.4, 2.4)], [Vector3(-16.5, 9.0, -148.0), Vector3(2.0, 7.0, 18.0)], [Vector3(-14.4, 8.5, -151.0), Vector3(2.2, 6.2, 12.0)],
		[Vector3(13.0, 9.0, -147.0), Vector3(2.0, 7.0, 20.0)], [Vector3(-10.5, 9.0, -158.3), Vector3(12.0, 7.0, 2.6)],
		[Vector3(10.5, 9.0, -158.3), Vector3(12.0, 7.0, 2.6)], [Vector3(-3.7, 10.0, -158.2), Vector3(1.7, 10.0, 2.6)],
		[Vector3(3.7, 10.0, -158.2), Vector3(1.7, 10.0, 2.6)], [Vector3(-3.55, 9.0, -168.5), Vector3(1.1, 7.5, 18.0)],
		[Vector3(3.55, 9.0, -171.5), Vector3(1.1, 7.5, 12.0)], [Vector3(-7.25, 9.0, -136.6), Vector3(6.0, 7.0, 2.0)],
		[Vector3(10.1, 9.0, -136.6), Vector3(12.0, 7.0, 2.0)], [Vector3(-8.8, 6.7, -145.3), Vector3(3.6, 2.4, 2.6)],
		[Vector3(8.2, 6.0, -144.5), Vector3(2.4, 1.0, 2.4)], [Vector3(8.8, 7.0, -152.6), Vector3(2.4, 3.2, 2.4)],
		[Vector3(-15.6, 6.0, -142.0), Vector3(3.0, 1.2, 4.0)], [Vector3(12.2, 6.0, -143.6), Vector3(2.6, 1.2, 4.6)],
		[Vector3(12.0, 6.2, -155.0), Vector3(5.0, 1.6, 3.4)], [Vector3(-8.4, 6.0, -153.4), Vector3(2.6, 1.0, 2.6)],
		[Vector3(5.6, 6.0, -154.8), Vector3(2.6, 1.0, 2.2)]])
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
	# (v12: the yard's rubble, damp at its foot, as the passage's own walls: in the underground's dressed stone, seen
	# through its door from the passage, it read as one flat tan panel)
	rm.material_override = _damp_wall(YARD)
	n.add_child(rm)
	# (v13) its door, hung on the room's side of the doorway and pushed open flat against the north jamb: from up the
	# passage the jamb's face (the door piece's dressed stone, 1.5 m deep, lit by the room's lamp) was one flat tan panel
	var rd := {}
	# (the doorway is z -162.64 to -163.96, the jamb seen from the passage the north one's face at z -163.96; the leaf
	# stops under the lintel at 7.93)
	var rb := CourtRoute.built_y(3.38, -163.9)
	_door_leaf(rd, Vector3(3.38, rb + 1.13, -163.93), Basis(Vector3.UP, PI * 0.5), 2.2, 1.28, 9213)
	_boxes_commit(n, rd, "KitRoomDoor")
	route._lamp(n, mh + Vector3(0, 2.2, 0), Color("#ffb070"), 0.7, 4.0)

## After the route has committed its floors: the paving and treads take the kit's cobbles.
static var _dry: Material = null
static var _step: Material = null

static func after(n: Node3D) -> void:
	_shade_set(n)
	for nm: String in ["Pave", "Treads", "Road"]:
		var mi := n.get_node_or_null(nm) as MeshInstance3D
		if mi == null:
			continue
		if nm == "Pave":
			mi.material_override = WorldKit.material("kit_pave", "fortress", true)
		elif nm == "Treads":
			# (v4) steps are dressed stone, not cobbles on edge (the outer yard's stair was the least convincing thing in it)
			if _step == null:
				_step = WorldKit.material("kit_ashlar", "fortress", true).duplicate()
				# (trodden: darker than a pier's face. v6: and greyer: in full sun on the RTX worker the cream marble's own
				# colour made the outer yard's stair a flight of pale sand blocks)
				# (v9: cooler and darker again: flat to the sun they were still cream boxes on the RTX worker)
				(_step as ShaderMaterial).set_shader_parameter("tint", Color(0.25, 0.255, 0.262))
				(_step as ShaderMaterial).set_shader_parameter("desat", 0.95)
				(_step as ShaderMaterial).set_shader_parameter("wear", 1.6)
				(_step as ShaderMaterial).set_shader_parameter("rough_add", 0.15)
			mi.material_override = _step
		else:
			# (the road climbs: the yard's standing water and walked way (kit_surface.gdshader `yard`) are not for it)
			if _dry == null:
				_dry = WorldKit.material("kit_pave", "fortress", true).duplicate()
				(_dry as ShaderMaterial).set_shader_parameter("yard", 0.0)
			mi.material_override = _dry

## (v12) The yards' water told where the walls' shade lies (kit_surface.gdshader `shade_c`): the tall boxes of every
## section built so far, the guardhouse's with them, and the way to the sun.
static var _shade: Dictionary = {}
static func _shade_set(n: Node3D) -> void:
	var route := n.get_parent() as CourtRoute
	var pave := WorldKit.material("kit_pave", "fortress", true) as ShaderMaterial
	if pave == null or route == null or route.arena == null or route.arena.sun == null:
		return
	var boxes: Array = []
	for k: String in _shade:
		boxes.append_array(_shade[k])
	if route.sections.has(1):
		boxes.append([Vector3(-12.0, 6.0, -101.0), Vector3(8.4, 5.6, 10.4)])
		# (v13) the stair to the wall-walk, its two flights in steps (the pools in its shade were the brightest thing
		# in the outer yard from its east side), and the guard post at its foot
		for i in 3:
			var top := lerpf(3.85, 8.45, (float(i) + 0.5) / 3.0)
			boxes.append([Vector3(13.6, (2.9 + top) * 0.5, lerpf(-95.0, -109.5, (float(i) + 0.5) / 3.0)), Vector3(4.0, top - 2.9, 14.5 / 3.0)])
		for i in 2:
			var top2 := lerpf(5.15, 8.45, (float(i) + 0.5) / 2.0)
			boxes.append([Vector3(lerpf(5.0, 12.0, (float(i) + 0.5) / 2.0), (4.2 + top2) * 0.5, -115.6), Vector3(3.5, top2 - 4.2, 2.4)])
		boxes.append([Vector3(14.1, 5.35, -91.4), Vector3(3.5, 4.3, 4.9)])
	var c := PackedVector4Array()
	var h := PackedVector4Array()
	for b: Array in boxes.slice(0, 40):
		var at: Vector3 = b[0]
		var hs: Vector3 = (b[1] as Vector3) * 0.5
		c.append(Vector4(at.x, at.y, at.z, 0.0))
		h.append(Vector4(hs.x, hs.y, hs.z, 0.0))
	var n_ := c.size()
	while c.size() < 40:
		c.append(Vector4.ZERO)
		h.append(Vector4.ZERO)
	var to := route.arena.sun.basis.z.normalized()
	# (the shader divides by each part of the way: none of them quite nought)
	for ax in 3:
		if absf(to[ax]) < 0.001:
			to[ax] = 0.001
	pave.set_shader_parameter("shade_c", c)
	pave.set_shader_parameter("shade_s", h)
	pave.set_shader_parameter("shade_n", n_)
	pave.set_shader_parameter("sun_to", to)

## The far layer's part: the Ring's standing stones on the high ground beyond the keep, forty of them, a hundred
## metres high (docs/STORY_BIBLE.md; the far layer's own keep and sky stay).
static func far(host: Node3D) -> void:
	# (v10) the orbital ring's built arc (Future.sky: plates and gaps) read over the fortress as a dashed white line
	# drawn out of the winch yard's machinery: here it is one soft continuous band, and faint (v10 RTX: at 0.45 of its
	# strength still a thin white line)
	var orbit := host.get_node_or_null("FuOrbit") as MeshInstance3D
	if orbit != null and orbit.mesh is ArrayMesh:
		var am := orbit.mesh as ArrayMesh
		var soft := ArrayMesh.new()
		for si in am.get_surface_count():
			var arr := am.surface_get_arrays(si)
			var uv2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
			var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
			for i in uv2.size():
				if uv2[i].x > 0.5 and uv2[i].x < 1.5:
					uv2[i].x = 0.0
					cols[i].a *= 0.15
			arr[Mesh.ARRAY_TEX_UV2] = uv2
			arr[Mesh.ARRAY_COLOR] = cols
			soft.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		orbit.mesh = soft
	# (v10) the pale citadel's spires behind the gate: toward the air's colour, their shading flattened
	# (court_stone.gdshader `haze`; the material is every court wall's, so a copy)
	# (its spires are of both far tools, the pale and the alloy; at 0.55 on the pale alone no change showed on the RTX
	# worker)
	# (v11: hazed toward any colour they still read near white on the RTX worker: the scene's fog lays the pale sky over
	# them whatever their albedo. kit_far.gdshader draws them in a plain grey under a veil of its own)
	for fu: String in ["Fu_pale_far", "Fu_alloy_far"]:
		var pale := host.get_node_or_null(fu) as MeshInstance3D
		if pale != null:
			var hm := ShaderMaterial.new()
			hm.shader = load("res://src/world/kit_far.gdshader")
			hm.set_shader_parameter("noise_tex", Highland._noise_tex())
			if fu == "Fu_alloy_far":
				hm.set_shader_parameter("stone", Color(0.38, 0.39, 0.41))
			pale.material_override = hm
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
	# (v2: v1's pale citadel tint glowed in the haze; a weathered grey that the fog then lifts, as it does the keep)
	# (v11: 300 to 700 m off, the fog lifted them to the pale columns seen behind the gate towers whatever their tint.
	# The far citadel's material: a grey under a veil of its own, kit_far.gdshader)
	var rm := ShaderMaterial.new()
	rm.shader = load("res://src/world/kit_far.gdshader")
	rm.set_shader_parameter("noise_tex", Highland._noise_tex())
	rm.set_shader_parameter("stone", Color(0.45, 0.47, 0.5))
	mi.material_override = rm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 500.0
	host.add_child(mi)

## The dressing of the kit's sections (called by CourtDress.build in place of its own): what lies in the yards.
static func dress(B: CourtDress.Bins, rng: RandomNumberGenerator, i: int) -> void:
	if i == 1:
		# (v4) the outer yard's growth and litter, over what CourtDress._outer leaves in it: ivy down the guardhouse
		# (its south and east faces, a fringe over its eave), on the guard post, the stair's side and the west wall,
		# and chips of stone over the flags
		for e: Array in [
				# (v12: the hangings by the corners kept off the quoins, sprays and all: hung over them, the ivy showed
				# through the V between two chamfered blocks as a dark wedge)
				[Vector3(-7.75, 7.35, -103.8), Vector3(0, 0, 2.2), Vector3(0, -2.4, 0), Vector3(1, 0, 0)],
				[Vector3(-7.75, 7.35, -97.7), Vector3(0, 0, 1.1), Vector3(0, -3.5, 0), Vector3(1, 0, 0)],
				[Vector3(-7.26, 7.38, -99.2), Vector3(0, 0, 2.6), Vector3(0, -1.3, 0), Vector3(1, 0, 0)],
				[Vector3(-9.3, 8.72, -104.6), Vector3(0, 0, 2.4), Vector3(1.78, -1.11, 0), Vector3(0.53, 0.85, 0)],
				[Vector3(-11.2, 7.35, -95.75), Vector3(4.6, 0, 0), Vector3(0, -3.1, 0), Vector3(0, 0, 1)],
				[Vector3(-14.5, 7.35, -95.75), Vector3(0.9, 0, 0), Vector3(0, -3.8, 0), Vector3(0, 0, 1)],
				[Vector3(14.0, 7.15, -89.0), Vector3(2.4, 0, 0), Vector3(0, -2.6, 0), Vector3(0, 0, 1)],
				[Vector3(11.3, 5.45, -100.6), Vector3(0, 0, 3.2), Vector3(0, -2.1, 0), Vector3(-1, 0, 0)],
				[Vector3(-16.0, 8.7, -88.4), Vector3(0, 0, 4.4), Vector3(0, -3.2, 0), Vector3(1, 0, 0)],
				[Vector3(-16.0, 8.7, -92.6), Vector3(0, 0, 1.3), Vector3(0, -4.4, 0), Vector3(1, 0, 0)],
				[Vector3(-15.5, 8.9, -110.5), Vector3(0, 0, 4.0), Vector3(0, -3.0, 0), Vector3(1, 0, 0)]]:
			ivy_add(e[0], e[1], e[2], e[3], rng.randf())
		CourtDress._chips(B, rng, -15.0, 14.5, -79.0, -105.5, 110)
	elif i == 2:
		# (v4) ivy on the gatehouse's face over the arch and down the west flank wall (its face leans back)
		for e: Array in [
				[Vector3(-2.0, COURT + 9.3, -123.4), Vector3(2.9, 0, 0), Vector3(0, -2.7, 0), Vector3(0, 0, 1)],
				[Vector3(3.0, COURT + 9.3, -123.4), Vector3(1.0, 0, 0), Vector3(0, -3.8, 0), Vector3(0, 0, 1)],
				[Vector3(-12.6, COURT + 5.6, -128.13), Vector3(3.6, 0, 0), Vector3(0, -3.2, 0.42), Vector3(0, 0.13, 1)]]:
			ivy_add(e[0], e[1], e[2], e[3], rng.randf())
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
		# (v10: open links, not CourtDress._chain's plates, which read as a flat black ribbon; and the drum dressed: the
		# chain's turns wound on it and an iron hoop at each end of the winding)
		# (v12: the chain and the drum's turns are built with the winch, KitSection._winch_chain)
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

## (v12) The winch's chain to the gatehouse and its turns on the drum, iron of the dressing's props: open links within
## 30 m, and beyond that a plate a link (a link is then a few pixels long). As section-wide dressing they were eleven
## thousand triangles drawn from the forecourt and the outer yard.
static func _winch_chain(n: Node3D) -> void:
	for far: bool in [false, true]:
		var ib := CourtDress.Batch.new()
		_ring_chain(ib, Vector3(-8.8, 7.6, -144.5), Vector3(-3.6, 12.6, -156.8), 0.5, 0.22, far)
		_drum(ib, Vector3(-8.8, YARD, -144.5), far)
		for i in ib.c.size():
			var col := ib.c[i]
			col.a = float(CourtDress.PROPS["iron"])
			ib.c[i] = col
		var mi := MeshInstance3D.new()
		mi.name = "KitChain_far" if far else "KitChain"
		mi.mesh = ib.mesh()
		mi.material_override = CourtDress.mat("props")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if far:
			mi.visibility_range_begin = 30.0
			mi.visibility_range_begin_margin = 2.0
		else:
			mi.visibility_range_end = 30.0
			mi.visibility_range_end_margin = 2.0
		n.add_child(mi)

## (v10) A hanging chain of open links `link` long from `a` to `b`, sagging `sag` (CourtDress._chain's curve): each
## link a ring of four iron bars, each turned a quarter from the last and through it.
static func _ring_chain(ib: CourtDress.Batch, a: Vector3, b: Vector3, sag: float, link: float, far: bool) -> void:
	var length := a.distance_to(b) + absf(sag) * 1.2
	var count := maxi(2, int(length / (link * 0.76)))
	var prev := a
	for i in count:
		var t := float(i + 1) / count
		var q := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var dir := q - prev
		if dir.length() > 0.001:
			_link(ib, Basis(Quaternion(Vector3.UP, dir.normalized())) * Basis(Vector3.UP, PI * 0.5 * (i % 2)), (prev + q) * 0.5, link, far)
		prev = q

## One link: its length along the basis's y, its width along x (`far`: one plate as long and as wide).
static func _link(ib: CourtDress.Batch, bas: Basis, at: Vector3, link: float, far: bool = false) -> void:
	var w := link * 0.58
	var th := link * 0.14
	var col := Color(0.9, 0.82, 0.74)
	if far:
		ib.box(Vector3(w * 0.8, link, th), Transform3D(bas, at), col)
		return
	for sx: float in [-1.0, 1.0]:
		ib.box(Vector3(th, link, th), Transform3D(bas, at + bas * Vector3(sx * (w - th) * 0.5, 0, 0)), col)
		ib.box(Vector3(w - th * 2.0, th, th), Transform3D(bas, at + bas * Vector3(0, sx * (link - th) * 0.5, 0)), col)

## (v10) The winch's drum (hr_fort_winch: its barrel 0.72 m round the x axis 1.4 m up, between flanges at x = +-1.25):
## five turns of the chain wound on it and a hoop of iron at each end of the winding.
static func _drum(ib: CourtDress.Batch, wo: Vector3, far: bool) -> void:
	var axis := wo + Vector3(0, 1.4, 0)
	var link := 0.22
	var r := 0.72 + link * 0.1
	var per := int(TAU * r / (link * 0.76))
	for turn in 5:
		var x := -0.5 + turn * link * 0.62
		for k in per:
			var a := TAU * (float(k) + 0.5 * (turn % 2)) / per
			var p := axis + Vector3(x + float(k) / per * link * 0.62, r * cos(a), r * sin(a))
			var tang := Vector3(0, -sin(a), cos(a))
			var bas := Basis(Quaternion(Vector3.UP, tang)) * Basis(Vector3.UP, PI * 0.5 * (k % 2))
			_link(ib, bas, p, link, far)
	var hoop := 12 if far else 24
	for x2: float in [-0.68, 0.68]:
		for k2 in hoop:
			var a2 := TAU * k2 / float(hoop)
			var p2 := axis + Vector3(x2, 0.745 * cos(a2), 0.745 * sin(a2))
			ib.box(Vector3(0.09, 0.05, 0.4 if far else 0.2), Transform3D(Basis(Vector3.RIGHT, a2), p2), Color(0.7, 0.66, 0.62))

## The road's loose stones (CourtRoute._rocks, every section) and the dressing's crags as scanned boulders. `xf`: where
## each faceted stone stood, its basis scaled to its half-size. They are batched: three boulders, each at its lowest
## level of detail for stones under 0.6 m and its middle level for the rest (up to six draws for a call). The few crags
## of 3 m and more are their own instances with the three explicit levels.
static func boulders(n: Node3D, xf: Array) -> void:
	var names := ["boulder_a", "boulder_b", "boulder_c"]
	var batch: Array = [[], [], [], [], [], []]       # [piece 0..2] small, [3..5] middling
	var big := 0
	for i in xf.size():
		var t: Transform3D = xf[i]
		var sc := t.basis.get_scale()
		var which := (i * 7 + int(absf(t.origin.x) * 3.0)) % 3
		var m := WorldKit.mesh(names[which])
		if m == null:
			return
		var bb := m.get_aabb()
		# the scan brought to the faceted stone's unit (a ball of about 0.85), its middle on the stone's middle
		var unit := 1.7 / maxf(bb.size.x, bb.size.z)
		var w := t * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * unit), -bb.get_center() * unit)
		var size := maxf(sc.x, sc.z)
		if size >= 3.0 and big < 8:
			big += 1
			var chain: Array = [m] + WorldKit.lods(names[which])
			var d1 := size * 9.0
			var cuts: Array = [0.0, d1, d1 * 2.6, 0.0]
			var lv: Array = []
			for li in chain.size():
				var mi := MeshInstance3D.new()
				mi.name = "KitBoulder%d_%d" % [i, li]
				mi.mesh = chain[li]
				mi.transform = w
				mi.set_surface_override_material(0, WorldKit.grounded(WorldKit.slots(names[which])[0], "fortress", bb.get_center(), 0.5))
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_begin = float(cuts[li])
				mi.visibility_range_begin_margin = 2.0 if li > 0 else 0.0
				n.add_child(mi)
				lv.append(mi)
			# (v12: each level hangs on the next coarser one, its end open: CourtRoute._tune set the ends of the crags'
			# finer levels to 110 m after this, and all three were drawn together out to there)
			for li in lv.size() - 1:
				(lv[li] as MeshInstance3D).visibility_parent = (lv[li] as MeshInstance3D).get_path_to(lv[li + 1])
		else:
			if size < 0.6:
				# (v3: the small stones are all one boulder at its lowest level: one draw, not three)
				var m0 := WorldKit.mesh(names[0])
				var b0 := m0.get_aabb()
				var u0 := 1.7 / maxf(b0.size.x, b0.size.z)
				(batch[0] as Array).append(t * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * u0), -b0.get_center() * u0))
			else:
				# (v3 budget: the middling stones one boulder too, turned and sized apart: a draw a call, not three)
				var m1 := WorldKit.mesh(names[1])
				var b1 := m1.get_aabb()
				var u1 := 1.7 / maxf(b1.size.x, b1.size.z)
				(batch[4] as Array).append(t * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * u1), -b1.get_center() * u1))
	for b in 6:
		if (batch[b] as Array).is_empty():
			continue
		var nm: String = names[b % 3]
		# (v12 budget: a batch a 20 m band along the road. A section's batch was one object as long as the section, drawn
		# whole wherever any of it was in view (and its distances measured to its middle): from the forecourt the winch
		# yard's hillside stones, out of sight, were fifteen thousand triangles)
		var bands := {}
		for t2: Transform3D in batch[b]:
			var bk := int(floor(t2.origin.z / 20.0))
			if not bands.has(bk):
				bands[bk] = []
			(bands[bk] as Array).append(t2)
		for bk: int in bands:
			var list: Array = bands[bk]
			var lods: Array = WorldKit.lods(nm)
			# (v12 budget: the middling stones at their lowest level too beyond 30 m from the band's middle. The near batch
			# hangs on the far one (`visibility_parent`: drawn only while the far one is not); CourtRoute._tune sets the
			# far end of small objects' ranges after this, and two ranges set here could overlap.)
			var near_mmi: MultiMeshInstance3D = null
			for far: bool in ([false, true] if b >= 3 and lods.size() >= 2 else [false]):
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = WorldKit.mesh(nm) if lods.size() < 2 else (lods[1] if b < 3 or far else lods[0])
				mm.instance_count = list.size()
				for i in list.size():
					mm.set_instance_transform(i, list[i])
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "KitRocks%d_%d%s" % [b, bk, "_far" if far else ""]
				mmi.multimesh = mm
				# (v3: each stone's foot taken into the ground; a stone's middle lies at the ground)
				mmi.material_override = WorldKit.grounded(WorldKit.slots(nm)[0], "fortress", WorldKit.mesh(nm).get_aabb().get_center(), 0.16 if b < 3 else 0.3)
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mmi.visibility_range_end = 60.0 if b < 3 else 140.0
				n.add_child(mmi)
				if b >= 3 and lods.size() >= 2:
					if far:
						mmi.visibility_range_begin = 30.0
						mmi.visibility_range_begin_margin = 2.0
						near_mmi.visibility_parent = near_mmi.get_path_to(mmi)
					else:
						near_mmi = mmi

# ---------------------------------------------------------------- vegetation (v3)
## A batch of the route's grass cards (two crossed quads a tuft) redrawn with the kit's grass: the same places and
## sizes, the card mesh and the foliage shader, one of the atlas's four tufts each (`mix`: the share of tall grass, low
## grass, dry grass with seed heads, weeds). Still one draw.
static func turf(mi: MultiMeshInstance3D, mix: Array) -> void:
	var card := WorldKit.mesh("veg_grass_card")
	var old := mi.multimesh
	if card == null or old == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = old.use_colors
	mm.use_custom_data = true
	mm.mesh = card
	mm.instance_count = old.instance_count
	for i in old.instance_count:
		var t := old.get_instance_transform(i)
		mm.set_instance_transform(i, t)
		if old.use_colors:
			var c := old.get_instance_color(i)
			# (the route's tints were made for a painted card: pulled most of the way back to the scan's own colour)
			mm.set_instance_color(i, Color(lerpf(1.0, c.r, 0.45), lerpf(1.0, c.g, 0.45), lerpf(1.0, c.b, 0.45), 1.0))
		var h := fposmod(sin(floorf(t.origin.x * 4.0) * 12.99 + floorf(t.origin.z * 4.0) * 78.23) * 43758.5, 1.0)
		var cell := 0
		var acc := 0.0
		for k in mix.size():
			acc += float(mix[k])
			if h <= acc:
				cell = k
				break
		mm.set_instance_custom_data(i, Color((cell + 0.5) / 4.0, fposmod(h * 7.0, 1.0), 0, 0))
	mi.multimesh = mm
	mi.material_override = WorldKit.material("kit_veg_b", "fortress", true)
	# (leaves keep the open sky's ambient light and take nothing from a section's reflection probe: LightProbes.keep_foliage)
	mi.layers = LightProbes.FAR

static var _ivy: Array = []

static func ivy_add(top: Vector3, right: Vector3, down: Vector3, face: Vector3, r: float) -> void:
	# (v4: the route hangs its ivy on its own walls' records; where the kit's gates stand those are openings now, and a
	# sheet hung in the air under the arch: nothing is hung across the gate passage or the inner gate)
	var mid := top + down * 0.5
	if absf(mid.x) < 4.0 and ((mid.z < -124.0 and mid.z > -140.0) or (mid.z < -155.5 and mid.z > -161.0)) and mid.y < COURT + 8.5:
		return
	_ivy.append([top, right, down, face, r])

## The ivy gathered while a section was dressed, as one mesh (one draw).
## (v5) Each place is hung with many small cards, not one panel stretched over it (a leaf was a hand and a half across,
## and a place read as a patch stuck on the wall): along its head a row of sprays that spill a little over the edge,
## and from there strands of their own lengths, the long ones few, so the growth trails out downward. A card is a strip
## of the atlas's hanging cell at its own size (a leaf about a palm), each a little off the wall and off true.
static func ivy_flush(parent: Node3D) -> void:
	if _ivy.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	for e: Array in _ivy:
		var top: Vector3 = e[0]
		var right: Vector3 = e[1]
		var down: Vector3 = e[2]
		var face: Vector3 = (e[3] as Vector3).normalized()
		# (v10) a skirt over a wall's foot (CourtDress: its drop leans out from the face) lies tilted to the sky and took
		# the full sun: a pale lime clump under the dark hangings. Its leaves are drawn darker (the colour's blue).
		var skirt := 1.0 if (e[2] as Vector3).normalized().dot(face) > 0.2 else 0.0
		rng.seed = hash(top) + 17
		var w := right.length()
		var drop := down.length()
		var ru := right / maxf(w, 0.01)
		var du := down / maxf(drop, 0.01)
		var left := top - right * 0.5
		var n := maxi(2, int(ceil(w / 0.5)))
		for k in n:
			var x := (k + rng.randf_range(0.2, 0.8)) / n * w
			# (a spray on the head: the ragged cell's clump, half over the edge)
			if rng.randf() < 0.8:
				var cw := rng.randf_range(0.8, 1.15)
				_ivy_card(st, left + ru * x - du * rng.randf_range(0.12, 0.3), ru * cw, du * cw * 1.05, face * rng.randf_range(0.04, 0.09), Rect2(0.5, 0.0, 0.34, 0.5), rng.randf_range(-0.12, 0.12), 0.25, skirt)
			# (the strands under it, one hung from the last: all the way down for one in three, the rest give out sooner.
			# Each is a card of about a metre, so a leaf is the same size at the foot of a long drop as at an eave.)
			var reach := drop * (rng.randf_range(0.75, 1.0) if rng.randf() < 0.34 else rng.randf_range(0.3, 0.62))
			var y := 0.05
			var xs := x
			while y < reach:
				var len := minf(rng.randf_range(0.9, 1.35), maxf(reach - y, 0.7))
				var thin := y + len >= reach - 0.05 and rng.randf() < 0.5      # (its end: sometimes a thin runner)
				var uv := Rect2(0.85, 0.08, 0.15, 0.4) if thin else Rect2(rng.randf_range(0.0, 0.3), 0.5, 0.2, 0.5)
				_ivy_card(st, left + ru * xs + du * y, ru * len * (0.4 if thin else rng.randf_range(0.4, 0.5)), du * len, face * rng.randf_range(0.02, 0.07), uv, rng.randf_range(-0.07, 0.07), minf(1.0, 0.5 + y * 0.2), skirt)
				y += len * rng.randf_range(0.6, 0.75)
				xs += rng.randf_range(-0.15, 0.15)
	_ivy.clear()
	var mi := MeshInstance3D.new()
	mi.name = "KitIvy"
	mi.mesh = st.commit()
	# (v10: a card's foot ragged, not the atlas cell's straight edge (kit_foliage.gdshader `ragged`, the vertex colour's
	# green: 0 at its head, 1 at its foot), and a leaf flat on a wall leaned less to the sky: in the sun the lower strands
	# read a pale lime against the shaded ones over them)
	var im := WorldKit.material("kit_veg_a", "fortress").duplicate() as ShaderMaterial
	im.set_shader_parameter("ragged", 1.0)
	im.set_shader_parameter("lean", 0.25)
	# (v13: a Color now, so it applies (section 18's lost tint). The old 0.42 / 0.5 / 0.34 had never reached the screen:
	# applied, the ivy read as dark cut-outs on the guardhouse; a touch under the plain leaf, as v12 was judged)
	im.set_shader_parameter("tint", Color(0.82, 0.86, 0.76))
	mi.material_override = im
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	mi.layers = LightProbes.FAR
	parent.add_child(mi)

## One card: its head's middle at `at`, `right` and `down` its whole width and drop, lifted `off` from the wall, turned
## `roll` in its own plane about its head, showing `uv` of the atlas. The wind takes its foot (`sway`), not its head.
static func _ivy_card(st: SurfaceTool, at: Vector3, right: Vector3, down: Vector3, off: Vector3, uv: Rect2, roll: float, sway: float, shade: float = 0.0) -> void:
	var nrm := off.normalized()
	var q := Basis(nrm, roll)
	var r := q * right * 0.5
	var d := q * down
	var c: Array = [[at - r + off, Vector2(uv.position.x, uv.position.y), 0.0], [at + r + off, Vector2(uv.end.x, uv.position.y), 0.0],
		[at + r + d + off, Vector2(uv.end.x, uv.end.y), sway], [at - r + d + off, Vector2(uv.position.x, uv.end.y), sway]]
	for i: int in [0, 1, 2, 0, 2, 3]:
		st.set_normal(nrm)
		st.set_uv(c[i][1])
		st.set_color(Color(float(c[i][2]), 0.0 if i == 0 or i == 1 else 1.0, shade))
		st.add_vertex(c[i][0])

## (v10) A tree's mesh without its leaf cards' surfaces (kit_veg_*): its trunk and boughs only. Made once a mesh.
static var _bares := {}
static func _bare(m: Mesh, names: Array) -> Mesh:
	if _bares.has(m):
		return _bares[m]
	var out := ArrayMesh.new()
	for i in m.get_surface_count():
		var sm := m.surface_get_material(i)
		var slot: String = sm.resource_name if sm != null and sm.resource_name != "" else str(names[mini(i, names.size() - 1)])
		if slot.begins_with("kit_veg"):
			continue
		out.add_surface_from_arrays(m.surface_get_primitive_type(i), m.surface_get_arrays(i))
		out.surface_set_material(out.get_surface_count() - 1, sm)
	_bares[m] = out
	return out

## A dead tree of the kit where the route stood its own model: `h` high at `pos`.
static func tree(n: Node3D, h: float, pos: Vector3, yaw_deg: float) -> Node3D:
	var piece := "veg_dead_tree_a" if fposmod(pos.x * 3.7 + pos.z, 2.0) < 1.2 else "veg_dead_tree_b"
	var m := WorldKit.mesh(piece)
	var host := Node3D.new()
	host.name = "KitTree"
	n.add_child(host)
	if m == null:
		return host
	var sc := h / m.get_aabb().size.y
	host.transform = WorldKit.xf(pos, yaw_deg, sc)
	# (v4: two levels, not three. The third (a few strips of bough, 16 to 28 triangles) drew, beyond 70 m, as dark flecks
	# in the air over the hill's ridge: boughs without a tree. The second (about 250 triangles) is kept to the horizon.)
	var chain: Array = ([m] + WorldKit.lods(piece)).slice(0, 2)
	var names: Array = WorldKit.slots(piece)
	var cuts: Array = [0.0, 34.0, 0.0]
	for li in chain.size():
		# (v10: bare. The twig cards at the boughs' ends read as a few dark clumps hung in the air, not a crown)
		chain[li] = _bare(chain[li], names)
		var mi := MeshInstance3D.new()
		mi.mesh = chain[li]
		for i in (chain[li] as Mesh).get_surface_count():
			# (v4: by the level's own slot, not by its place in the list. A far level without the trunk's surface drew its
			# twig cards in bark, opaque: the dark flecks in the air over the hill's ridge.)
			var sm := (chain[li] as Mesh).surface_get_material(i)
			var slot: String = sm.resource_name if sm != null and sm.resource_name != "" else str(names[mini(i, names.size() - 1)])
			mi.set_surface_override_material(i, WorldKit.material(slot, "fortress"))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if li == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_begin = float(cuts[li])
		mi.visibility_range_end = float(cuts[li + 1]) if li < chain.size() - 1 else 0.0
		mi.layers = LightProbes.FAR
		host.add_child(mi)
	return host
