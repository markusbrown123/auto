class_name QcCheck
extends Node
## Dev (`-- --qccheck`): geometry QC in numbers. Finds the small physical mistakes a viewer spots: chain ends that
## attach to nothing, props that float or are buried, props through walls, weapons and shields off the hand.
##
##   on the road:   -- --screen=explore --stage=N --body=f --qccheck [--qcout=file.tsv] [--qcsecs=6]
##   in a duel:     -- --demo=hollow_soldier --bot=3 --skip_intro --body=f --qccheck [--qcsecs=20]
##   --qcall        (road) build every section of the road before measuring, not only those round the knight
##   --qcdump       (road) print the scene's top levels (what the checker sees)
##
## Runs headless (it reads the meshes themselves, not the renderer). Rows are appended to the TSV as
##   check  severity  value_m  x  y  z  placed_by  detail
## and `tools/qc_geometry.sh` turns the runs into docs/qc_geometry.md.
##
## How it measures. Every mesh in the place is read into one triangle soup with an owner per piece. The Courtyard's
## dressing is batched, so CourtDress records (dev flag `CourtDress.qc`) the vertices and the calling function of
## every request made to its bins: each barrel, crate, chain is one owner again.
##   chains   each end of every CourtDress._chain: distance to the nearest solid triangle that is not the chain
##   ground   pieces that stand on the ground: air under the lowest vertices, or how much of them is under it
##   lone     other small pieces: nearest solid triangle of anything else (touching nothing = hanging in the air)
##   wall     standing pieces: share of the piece on the far side of a wall face from its own middle
##   held     weapon grip to the closed hand, shield grip to the left hand and forearm, every 0.1 s

const ATTACH := 0.12          # m: a chain end farther than this from everything is attached to nothing
const FLOAT := 0.05           # m of air under a standing piece
const HELD := 0.04            # m between a grip and the hand
const CELL := 1.0
const ROI := [-70.0, 70.0, -320.0, 90.0]      # x0, x1, z0, z1: the road
## The dressing's helpers whose pieces stand or lie on the ground (CourtDress), and what is meant to be in it.
const GROUNDED := ["_barrel", "_crate", "_cart", "_rack", "_corpse", "_bones", "_block", "_brazier", "_grave", "_cairn",
	"_candles", "_slab", "_ram", "_chips", "_spear", "_arrows", "_barricade", "_drywall", "_scaffold"]
const DRIVEN := ["_spear", "_arrows", "_block", "_chips", "_slab", "_grave", "_cairn", "_drywall"]      # partly buried by design
const SOFT := ["ivy", "decal", "flame", "cloth", "coal", "weed", "grass", "water"]      # nothing hangs from these
const STRUCT := ["stone", "trim", "pave", "tread", "wall", "roof"]

var args := {}
var out_path := ""
var rows: Array = []
var t := 0.0
var secs := 6.0
var _done := false
var _busy := false
var _next := 0.0
var held := {}                # who -> {n, over, max, sum, maxat, ...} per item

# the soup
var tv := PackedVector3Array()        # three a triangle
var town := PackedInt32Array()        # its owner
var owners: Array = []                # {name, placer, mat, p, soft, struct, lo, hi}
var grid := {}                        # Vector2i -> Array of triangle indices
var big: Array = []

func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	CourtDress.qc = true
	secs = float(args.get("qcsecs", "20" if args.has("demo") else "6"))
	out_path = str(args.get("qcout", "user://qc_check.tsv"))
	process_priority = 1000      # after the rigs have fitted their hands this frame

func _process(dt: float) -> void:
	if _done or _busy:
		return
	t += dt
	_sample_blades()
	if t >= _next:
		_next += 0.1
		_sample_held()
	if t < secs:
		return
	_busy = true
	var ex := _explore()
	if ex != null and ex.route != null:
		await _road(ex)
	_held_rows()
	_write()
	_done = true
	get_tree().quit()

func _explore() -> Explore:
	for n: Node in get_tree().root.find_children("*", "Explore", true, false):
		return n as Explore
	return null

func row(check: String, sev: String, value: float, at: Vector3, by: String, detail: String) -> void:
	rows.append([check, sev, value, at, by, detail])

func _write() -> void:
	var tag := "duel:" + str(args.demo) if args.has("demo") else "road:stage%s" % str(args.get("stage", "?"))
	var f := FileAccess.open(out_path, FileAccess.READ_WRITE if FileAccess.file_exists(out_path) else FileAccess.WRITE)
	f.seek_end()
	var count := {}
	for r: Array in rows:
		var at: Vector3 = r[3]
		f.store_line("%s\t%s\t%s\t%.3f\t%.2f\t%.2f\t%.2f\t%s\t%s" % [tag, r[0], r[1], float(r[2]), at.x, at.y, at.z, r[4], r[5]])
		if str(r[1]) != "ok" and str(r[1]) != "info":
			count[r[0]] = int(count.get(r[0], 0)) + 1
	f.close()
	print("QC %s: %d rows, findings %s -> %s" % [tag, rows.size(), str(count), ProjectSettings.globalize_path(out_path)])

# ================================================================ held items
func _rigs() -> Array:
	var out: Array = []
	for n: Node in get_tree().root.find_children("*", "FighterRig", true, false):
		var r := n as FighterRig
		if r.skin != null and r.is_visible_in_tree() and r.skin.skel != null:
			out.append(r)
	return out

## Where the closed hand holds a handle, in rig body space: the palm, moved off it by what SkinDriver.grip() allows
## for the handle's thickness. Measured from the bones as they are now, not from what the rig asked for.
func _hand_grip(r: FighterRig, side: String) -> Vector3:
	var sk := r.skin
	var h := sk.skel.get_bone_global_pose(sk.bone[side + "Hand"])
	var palm: Vector3 = sk._palm(side, h.origin)
	var ax: Array = sk._grip_rest(side)
	if ax.is_empty():
		return sk._back * palm
	var rb: Basis = (sk.rest[side + "Hand"] as Transform3D).basis.orthonormalized()
	return sk._back * (palm + (h.basis.orthonormalized() * rb.inverse()) * (ax[2] as Vector3) * (float(ax[3]) * 0.3))

func _who(r: FighterRig) -> String:
	var role := "knight" if r.mirror > 0.0 else "foe"
	return "%s(%s)" % [role, str(r.get("_gear")) if str(r.get("_gear")) != "" else str(r.name)]

func _note(key: String, d: float, at: Vector3, state: String, off: Vector3 = Vector3.ZERO) -> void:
	if not held.has(key):
		held[key] = {"n": 0, "over": 0, "max": 0.0, "sum": 0.0, "at": Vector3.ZERO, "state": "", "t": 0.0, "off": Vector3.ZERO}
	var h: Dictionary = held[key]
	h.n += 1
	h.sum += d
	h.off += off
	if d > HELD:
		h.over += 1
	if d > float(h.max):
		h.max = d
		h.at = at
		h.state = state
		h.t = t

func _sample_held() -> void:
	for r: FighterRig in _rigs():
		if r.weapon_r == null or not r.skin.bone.has("RightHand"):
			continue
		var who := _who(r)
		var state := "%s%s" % [str(FighterRig.Mode.keys()[r.mode]), ("/" + str(r.get("_au_state"))) if str(r.get("_au_state")) != "" else ""]
		var away := float(r.get("_sheath_w")) > 0.0 or r.mode == FighterRig.Mode.DEAD
		var gt := r.body.global_transform
		if r.weapon_r.get_child_count() > 0 and r.weapon_r.is_visible_in_tree():
			var d := r.weapon_r.position.distance_to(_hand_grip(r, "Right"))
			_note("%s weapon_r %s" % [who, "sheathed/dead" if away else "in hand"], d, gt * r.weapon_r.position, state)
		if r.dual and r.weapon_l.get_child_count() > 0 and not away:
			_note("%s weapon_l in hand" % who, r.weapon_l.position.distance_to(_hand_grip(r, "Left")), gt * r.weapon_l.position, state)
		if r.two_handed and not away and r.weapon_r.is_visible_in_tree():      # (a hidden weapon has no handle to hold: the kneeling vigil)
			# the off hand on the handle: its grip point to the handle's line
			var a: Vector3 = r.weapon_r.position - r.weapon_r.transform.basis.y * 0.45
			var b: Vector3 = r.weapon_r.position + r.weapon_r.transform.basis.y * 0.45
			var hl := _hand_grip(r, "Left")
			_note("%s off hand on handle" % who, hl.distance_to(Geometry3D.get_closest_point_to_segment(hl, a, b)), gt * hl, state)
		if r.shield != null and r.shield.is_visible_in_tree():
			var docked := float(r.get("_dock_w")) > 0.5
			var tag := "slung" if docked else "on arm"
			var e: Vector3 = r.skin.point("LeftForeArm")
			var w: Vector3 = r.skin.point("LeftHand")
			var sp := r.shield.position
			var hg := _hand_grip(r, "Left")
			_note("%s shield grip to hand (%s)" % [who, tag], sp.distance_to(hg), gt * sp, state, r.shield.transform.affine_inverse() * hg)
			_note("%s shield grip to forearm line (%s)" % [who, tag], sp.distance_to(Geometry3D.get_closest_point_to_segment(sp, e, w)), gt * sp, state)

# ================================================================ blade on blade
## In a duel: how far apart the two blades are when the rules say they meet. A parry is measured on the frames just
## after it is called (the nearest the blades come in 0.12 s); a blade struggle on every frame it lasts. Zero is the
## two centre lines crossing; a blade is a few centimetres wide, so anything under BLADES reads as steel on steel.
const BLADES := 0.06
var _duel: Duel
var _parry_win := 0.0
var _parry_min := 0.0
var _blade_log: bool = OS.get_cmdline_user_args().has("--qcblades")      # print every sample (dev)

func _sample_blades() -> void:
	if not args.has("demo"):
		return
	if _duel == null:
		for n: Node in get_tree().root.find_children("*", "Duel", true, false):
			_duel = n as Duel
			_duel.sim.ev.connect(func(n2: StringName, d: Dictionary):
				if n2 == &"boss_strike" and str(d.get("result", "")) == "parried":
					_parry_win = 0.12
					_parry_min = 9.0)
		return
	if not is_instance_valid(_duel) or not (_duel.foe_rig is FighterRig) or _duel.foe_rig.weapon_r == null:
		return
	var a: FighterRig = _duel.player_rig
	var b: FighterRig = _duel.foe_rig
	var a0 := a.weapon_r.global_position
	var b0 := b.weapon_r.global_position
	var near := Geometry3D.get_closest_points_between_segments(a0, a.blade_tip(), b0, b.blade_tip())
	var d := near[0].distance_to(near[1])
	var state := "%s vs %s" % [str(FighterRig.Mode.keys()[a.mode]), str(FighterRig.Mode.keys()[b.mode])]
	if _duel.sim.b_state == DuelSim.B.STRUGGLE:
		_note("blades in a struggle", d, near[0], state)
		if _blade_log:
			print("QCB t=%.2f struggle gap %.3f knight at %.2f of its blade, foe at %.2f; lock y %.2f; taps %d" % [t, d, a0.distance_to(near[0]) / maxf(a.weapon_len * a.scale.y, 0.01), b0.distance_to(near[1]) / maxf(b.weapon_len * b.scale.y, 0.01), near[0].y, _duel.sim.s_taps])
	if _parry_win > 0.0:
		_parry_min = minf(_parry_min, d)
		_parry_win -= get_process_delta_time()
		if _parry_win <= 0.0:
			_note("blades at a parry", _parry_min, near[0], state)
			if _blade_log:
				print("QCB t=%.2f parry gap %.3f" % [t, _parry_min])

func _held_rows() -> void:
	for key: String in held:
		var h: Dictionary = held[key]
		var off: bool = key.contains("slung") or key.contains("sheathed")
		var sev := "info" if off else ("ok" if int(h.over) == 0 else ("high" if float(h.max) > 0.1 else "medium"))
		if key.begins_with("blades"):
			sev = "ok" if float(h.max) <= BLADES else ("high" if float(h.max) > 0.2 else "medium")
		var where := ""
		if (h.off as Vector3) != Vector3.ZERO:
			var o: Vector3 = (h.off as Vector3) / maxi(1, int(h.n))
			where = "; the hand is on average at (%.3f, %.3f, %.3f) in the shield's own axes (x elbow to hand, y up the board, -z its face)" % [o.x, o.y, o.z]
		row("held", sev, float(h.max), h.at, key, "mean %.3f, %d of %d samples over %.2f m, worst at t=%.1f in %s%s" % [float(h.sum) / maxi(1, int(h.n)), int(h.over), int(h.n), HELD, float(h.t), str(h.state), where])

# ================================================================ the road
func _road(ex: Explore) -> void:
	var route := ex.route
	while route._building >= 0 or not route._queue.is_empty():
		await get_tree().process_frame
	if args.has("qcall"):
		for i in CourtRoute.SECTIONS.size():
			if not route.sections.has(i):
				await route._build(i)
		while route._building >= 0 or not route._queue.is_empty():
			await get_tree().process_frame
	for i2: int in route.sections:
		while is_instance_valid(route.sections[i2]) and not (route.sections[i2] as Node3D).has_node("Dress"):
			await get_tree().process_frame
	for k in 30:
		await get_tree().process_frame
	if args.has("qcdump"):
		_dump(ex, 0, 3)
	var t0 := Time.get_ticks_msec()
	_collect(ex)
	_index()
	print("QC soup: %d triangles, %d owners, %d dress pieces, %d chains, sections %s (%d ms)" % [town.size(), owners.size(), CourtDress.qc_objs.size(), CourtDress.qc_chains.size(), str(route.sections.keys()), Time.get_ticks_msec() - t0])
	_chains()
	_pieces()
	print("QC measured in %d ms" % (Time.get_ticks_msec() - t0))

func _dump(n: Node, depth: int, deep: int) -> void:
	var extra := ""
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var ab := (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
		extra = " mesh %s size %s" % [str(ab.get_center().snappedf(0.1)), str(ab.size.snappedf(0.1))]
	elif n is MultiMeshInstance3D:
		extra = " multimesh x%d" % (n as MultiMeshInstance3D).multimesh.instance_count
	print("QCTREE %s%s [%s]%s" % ["  ".repeat(depth), n.name, n.get_class(), extra])
	if depth < deep or n is CourtRoute or String(n.name).begins_with("Section"):
		for c: Node in n.get_children():
			if depth < deep + 2:
				_dump(c, depth + 1, deep)

func _owner(nm: String, placer: String, mat: String, p: Vector3, soft: bool, st: bool) -> int:
	owners.append({"name": nm, "placer": placer, "mat": mat, "p": p, "soft": soft, "struct": st, "first": town.size(), "count": 0})
	return owners.size() - 1

func _add_tris(o: int, v: PackedVector3Array) -> void:
	tv.append_array(v)
	for i in v.size() / 3:
		town.append(o)
	owners[o].count = int(owners[o].count) + v.size() / 3

## The placing function of a recorded request: the dressing helper that asked (and who called it).
static func placer(stack: Array) -> Array:
	# [0] Bins.at, [1] the helper, [2] its caller ...
	var fn := ""
	var chain := ""
	var callers := ""
	for i in range(1, stack.size()):
		var f: Dictionary = stack[i]
		if not str(f.source).ends_with("court_dress.gd"):
			break
		if fn == "":
			fn = str(f.function)
		chain += ("" if chain == "" else " < ") + "%s:%d" % [str(f.function), int(f.line)]
		if i > 1:
			callers += "%s:%d " % [str(f.function), int(f.line)]
		if i >= 3:
			break
	return [fn, chain, callers]

var _props: Node
func _collect(ex: Explore) -> void:
	_props = ex.backdrop.props
	# the dressing, piece by piece: consecutive requests by one helper at one point are one piece (a barrel's wood and iron)
	var chain_of := {}
	for c: Array in CourtDress.qc_chains:
		chain_of[int(c[3])] = c
	var objs: Array = CourtDress.qc_objs.duplicate()
	objs.sort_custom(func(a: Array, b: Array): return int(a[0]) < int(b[0]))
	var last_key := ""
	var last_o := -1
	for ob: Array in objs:
		var pl := placer(ob[3])
		var m := str(ob[1])
		var verts: PackedVector3Array = ob[4]
		if chain_of.has(int(ob[0])):
			# the chain's own links, then whatever was put into the batch after it without asking again
			var c2: Array = chain_of[int(ob[0])]
			var o := _owner("chain", str(pl[1]), m, ob[2], false, false)
			c2.append(o)
			_add_tris(o, verts)
			last_key = ""
			continue
		var p: Vector3 = ob[2]
		var key := "%s|%s|%s|%s" % [str(pl[0]), str(pl[2]), str(p.snappedf(0.001)), "soft" if SOFT.has(m) else ""]
		if key != last_key or last_o < 0:
			var is_struct := STRUCT.has(m) and not GROUNDED.has(str(pl[0]))
			last_o = _owner(str(pl[0]), str(pl[1]), m, p, SOFT.has(m), is_struct)
			owners[last_o]["sec"] = str(ob[5])
			last_key = key
		_add_tris(last_o, verts)
	# everything else that is drawn: each thing standing directly in a section (or among the road's props) is one owner
	_walk(ex, "")

func _walk(n: Node, top: String) -> void:
	if n is FighterRig or n is Skeleton3D or n is Camera3D or n is CanvasItem or n is CanvasLayer:
		return
	if n is Node3D and not (n as Node3D).visible:
		return
	if String(n.name) == "Dress":
		return        # (the dressing is already in, piece by piece)
	var mine := top
	var par := n.get_parent()
	if top == "" and par != null and (String(par.name).begins_with("Section") or String(par.name) == "Far" or par == _props):
		var nm0 := String(n.name)
		if nm0.begins_with("@"):
			# an unnamed stand-in: called by its first mesh
			var ms := n.find_children("*", "MeshInstance3D", true, false)
			nm0 = "%s(%s)" % [n.get_class(), String(ms[0].name) if not ms.is_empty() else "-"]
		mine = "%s/%s" % ["Props" if par == _props else String(par.name), nm0]
		if n is Node3D and (n as Node3D).global_position.length() > 0.01:
			mine += "@" + str((n as Node3D).global_position.snappedf(0.1))
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and mine != "":
		var mi := n as MeshInstance3D
		var nm := String(mi.name).to_lower()
		var faces := mi.mesh.get_faces()
		if not faces.is_empty():
			var o := _owner_for(mine, nm, mi)
			var g := mi.global_transform
			var w := PackedVector3Array()
			w.resize(faces.size())
			for i in faces.size():
				w[i] = g * faces[i]
			_add_tris(o, w)
	elif n is MultiMeshInstance3D and mine != "":
		var mm := (n as MultiMeshInstance3D).multimesh
		var nm2 := String(n.name)
		if mm != null and mm.mesh != null and nm2 == "Rocks" and DisplayServer.get_name() != "headless":      # (headless keeps no instance transforms)
			var f2 := mm.mesh.get_faces()
			var g2 := (n as Node3D).global_transform
			for i2 in mm.instance_count:
				var x := g2 * mm.get_instance_transform(i2)
				var o2 := _owner("rock", "CourtRoute._clutter/_rocks", "rock", x.origin, false, false)
				owners[o2]["sec"] = mine
				var w2 := PackedVector3Array()
				w2.resize(f2.size())
				for j in f2.size():
					w2[j] = x * f2[j]
				_add_tris(o2, w2)
	for c: Node in n.get_children():
		_walk(c, mine)

var _node_owner := {}
func _owner_for(top: String, nm: String, mi: MeshInstance3D) -> int:
	if _node_owner.has(top):
		return _node_owner[top]
	var leaf := top.get_slice("/", 1).get_slice("@", 0).to_lower()
	var soft := false
	for s: String in ["turf", "tuft", "weed", "grass", "water", "ivy", "fog", "mist", "smoke", "glow", "sky", "coal", "flame", "cloth", "fu_lit", "fu_dim", "marker", "ring"]:
		if leaf.contains(s):
			soft = true
	var is_struct := mi.get_parent() != null and (String(mi.get_parent().name).begins_with("Section") or top.begins_with("Far/"))      # a mesh straight in a section: masonry, ground
	var o := _owner("node", top, "", mi.global_position, soft, is_struct)
	_node_owner[top] = o
	return o

func _index() -> void:
	for i in town.size():
		var a := tv[i * 3]
		var b := tv[i * 3 + 1]
		var c := tv[i * 3 + 2]
		var x0 := minf(a.x, minf(b.x, c.x))
		var x1 := maxf(a.x, maxf(b.x, c.x))
		var z0 := minf(a.z, minf(b.z, c.z))
		var z1 := maxf(a.z, maxf(b.z, c.z))
		if x1 < ROI[0] or x0 > ROI[1] or z1 < ROI[2] or z0 > ROI[3]:
			continue
		var cx0 := floori(x0 / CELL)
		var cx1 := floori(x1 / CELL)
		var cz0 := floori(z0 / CELL)
		var cz1 := floori(z1 / CELL)
		if (cx1 - cx0 + 1) * (cz1 - cz0 + 1) > 400:
			big.append(i)
			continue
		for cx in range(cx0, cx1 + 1):
			for cz in range(cz0, cz1 + 1):
				var k := Vector2i(cx, cz)
				if not grid.has(k):
					grid[k] = []
				(grid[k] as Array).append(i)

func _cells(x0: float, x1: float, z0: float, z1: float) -> Array:
	var seen := {}
	var out: Array = big.duplicate()
	for cx in range(floori(x0 / CELL), floori(x1 / CELL) + 1):
		for cz in range(floori(z0 / CELL), floori(z1 / CELL) + 1):
			for i: int in grid.get(Vector2i(cx, cz), []):
				if not seen.has(i):
					seen[i] = true
					out.append(i)
	return out

static func _closest(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var den := 1.0 / (va + vb + vc)
	return a + ab * (vb * den) + ac * (vc * den)

## The nearest solid triangle to `p` that `skip` does not own, within `r`: [distance, owner, point] (owner -1: none).
func nearest(p: Vector3, r: float, skip: int, cand: Array = []) -> Array:
	var best := r
	var bo := -1
	var bp := p
	for i: int in (cand if not cand.is_empty() else _cells(p.x - r, p.x + r, p.z - r, p.z + r)):
		var o := town[i]
		if o == skip or bool(owners[o].soft):
			continue
		var a := tv[i * 3]
		var b := tv[i * 3 + 1]
		var c := tv[i * 3 + 2]
		if minf(a.y, minf(b.y, c.y)) > p.y + best or maxf(a.y, maxf(b.y, c.y)) < p.y - best:
			continue
		var q := _closest(p, a, b, c)
		var d := q.distance_to(p)
		if d < best:
			best = d
			bo = o
			bp = q
	return [best, bo, bp]

## What is under (x, z): the height of every solid triangle of another owner there, [[y, owner], ...].
func under(x: float, z: float, skip: int, cand: Array = []) -> Array:
	var out: Array = []
	var p := Vector2(x, z)
	for i: int in (cand if not cand.is_empty() else _cells(x, x, z, z)):
		var o := town[i]
		if o == skip or bool(owners[o].soft):
			continue
		var a := tv[i * 3]
		var b := tv[i * 3 + 1]
		var c := tv[i * 3 + 2]
		var a2 := Vector2(a.x, a.z)
		var b2 := Vector2(b.x, b.z)
		var c2 := Vector2(c.x, c.z)
		if not Geometry2D.point_is_inside_triangle(p, a2, b2, c2):
			continue
		var den := (b2.y - c2.y) * (a2.x - c2.x) + (c2.x - b2.x) * (a2.y - c2.y)
		if absf(den) < 1e-9:
			continue
		var w0 := ((b2.y - c2.y) * (p.x - c2.x) + (c2.x - b2.x) * (p.y - c2.y)) / den
		var w1 := ((c2.y - a2.y) * (p.x - c2.x) + (a2.x - c2.x) * (p.y - c2.y)) / den
		var nrm := (b - a).cross(c - a)
		if nrm.length() < 1e-9 or absf(nrm.normalized().y) < 0.5:
			continue      # (a wall's face is not something to stand on)
		out.append([a.y * w0 + b.y * w1 + c.y * (1.0 - w0 - w1), o])
	return out

func _oname(o: int) -> String:
	if o < 0:
		return "nothing"
	var d: Dictionary = owners[o]
	return str(d.placer) if str(d.name) == "node" else "%s[%s]" % [str(d.name), str(d.placer).get_slice(" < ", 1) if str(d.placer).contains(" < ") else str(d.placer)]

# ---------------------------------------------------------------- 1. chains
func _chains() -> void:
	for c: Array in CourtDress.qc_chains:
		if c.size() < 6:
			continue
		var o: int = c[5]
		var a: Vector3 = c[0]
		var b: Vector3 = c[1]
		var hang := absf((b - a).normalized().y) > 0.9 and absf(float(c[2])) < 0.01
		for e in 2:
			var p: Vector3 = a if e == 0 else b
			var n := nearest(p, 3.0, o)
			var d: float = n[0]
			var free_by_design := hang and p.y < (b if e == 0 else a).y
			var sev := "ok"
			if d > ATTACH:
				sev = "info" if free_by_design else ("high" if d > 0.4 else "medium")
			var what := "nearest %s at %.2f m" % [_oname(int(n[1])), d] if int(n[1]) >= 0 else "nothing within 3 m"
			row("chain", sev, d, p, str(owners[o].placer), "end %s of chain %s -> %s (%.1f m, sag %.2f)%s; %s" % ["a" if e == 0 else "b", _v(a), _v(b), a.distance_to(b), float(c[2]), " hanging end, free by design" if free_by_design else "", what])

static func _v(p: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [p.x, p.y, p.z]

# ---------------------------------------------------------------- 2. standing pieces, lone pieces, walls
func _pieces() -> void:
	for o in owners.size():
		var d: Dictionary = owners[o]
		if bool(d.soft) or int(d.count) == 0 or str(d.name) == "chain" or str(d.get("sec", "")) == "Far":
			continue
		var first: int = int(d.first) * 3
		var n: int = int(d.count) * 3
		var lo := Vector3(1e9, 1e9, 1e9)
		var hi := -lo
		var uniq := {}
		for i in range(first, first + n):
			var v := tv[i]
			lo = lo.min(v)
			hi = hi.max(v)
			uniq[v.snappedf(0.002)] = v
		var size := hi - lo
		var node := str(d.name) == "node"
		var grounded := GROUNDED.has(str(d.name)) or str(d.name) == "rock" or (node and not bool(d.struct))
		if bool(d.struct) or size.x > 30.0 or size.z > 30.0:
			continue
		if not grounded and maxf(size.x, maxf(size.y, size.z)) > 6.0:
			continue      # (a wall's worth of trim asked for at one point: architecture)
		var vs: Array = uniq.values()
		vs.sort_custom(func(p: Vector3, q: Vector3): return p.y < q.y)
		var cand := _cells(lo.x - 0.4, hi.x + 0.4, lo.z - 0.4, hi.z + 0.4)
		var by := "%s  [%s]" % [str(d.placer), str(d.get("sec", ""))] if not node else str(d.placer)
		var mid := (lo + hi) * 0.5
		# contact: the nearest solid triangle of anything else to any of its vertices (a sample of them)
		var step := maxi(1, vs.size() / 48)
		var touch := 0.4
		var touch_at: Vector3 = vs[0]
		var touch_o := -1
		for i2 in range(0, vs.size(), step):
			var nn := nearest(vs[i2], touch, o, cand)
			if float(nn[0]) < touch:
				touch = nn[0]
				touch_o = nn[1]
				touch_at = vs[i2]
			if touch < 0.01:
				break
		if touch > FLOAT:
			# no vertex of it is near anything, but it may still be set into something (a post planted in the turf, a
			# stone bedded in the one under it, a bar through its staple): then it touches it
			var met := _meets(o, lo, hi, cand)
			if met >= 0:
				touch = 0.0
				touch_o = met
		if grounded:
			# the floor under each of its lowest vertices: the masonry or ground surface nearest the road's own floor
			# table there; failing that the nearest one under the vertex, then the nearest over it. A piece may also
			# stand on another piece.
			var gap := 1e9
			var gap_at: Vector3 = vs[0]
			var on := -1
			var logical := 1e9
			var mixed := size.y > 3.0 and not node and not ["_scaffold", "_rack", "_spear", "_ram"].has(str(d.name))
			for i3 in mini(8, vs.size()):
				var v3: Vector3 = vs[i3]
				var gy := CourtRoute.ground_y(v3.x, v3.z)
				logical = minf(logical, v3.y - gy)
				var fl := 1e9          # the floor's height
				var fo := -1
				var prop_top := -1e9   # the highest other piece under the vertex
				var po := -1
				var hits := under(v3.x, v3.z, o, cand)
				for h: Array in hits:
					if bool(owners[int(h[1])].struct):
						if absf(float(h[0]) - gy) < absf(fl - gy):
							fl = h[0]
							fo = h[1]
					elif float(h[0]) <= v3.y + 0.02 and float(h[0]) > prop_top:
						prop_top = h[0]
						po = h[1]
				if fo >= 0 and absf(fl - gy) > 0.5:
					# the floor table and the built ground disagree here: the surface nearest the vertex, within reach of the piece
					fo = -1
					fl = 1e9
					for h2: Array in hits:
						if bool(owners[int(h2[1])].struct) and absf(float(h2[0]) - v3.y) < minf(absf(fl - v3.y), maxf(1.0, size.y + 0.3)):
							fl = h2[0]
							fo = h2[1]
				if fo < 0:
					continue
				var g3 := v3.y - fl
				if g3 < -(size.y + 0.3) and i3 > 0 and gap < 1e8:
					continue      # (this vertex is under an overhang or past the wall's line: the others say where it stands)
				if g3 > FLOAT and po >= 0 and v3.y - prop_top < g3:
					g3 = v3.y - prop_top
					fo = po
				if g3 < gap:
					gap = g3
					gap_at = v3
					on = fo
			var h_all := maxf(size.y, 0.01)
			var deep := 0.6 if not DRIVEN.has(str(d.name)) and str(d.name) != "rock" else 0.9
			if mixed:
				row("ground", "info", size.y, mid, by, "%s: not judged, the record holds more than the piece (%.1f m tall)" % [str(d.name), size.y])
			elif gap > 1e8:
				row("ground", "medium", logical, vs[0], by, "%s: no ground or masonry under it at all (over a gap or off the built ground); %.2f m above the floor table; size %s" % [str(d.name), logical, _v(size)])
			elif gap > FLOAT and touch > FLOAT:
				row("ground", "high" if gap > 0.2 else "medium", gap, gap_at, by, "%s floats: %.2f m of air under its lowest point (over %s), touches nothing within %.2f m; %.2f m above the floor table; size %s" % [str(d.name), gap, _oname(on), touch, logical, _v(size)])
			elif gap > FLOAT:
				row("ground", "low", gap, gap_at, by, "%s is %.2f m off the ground at its lowest point (over %s) but touches %s; size %s" % [str(d.name), gap, _oname(on), _oname(touch_o), _v(size)])
			elif -gap >= h_all - 0.005:
				row("ground", "high", gap, mid, by, "%s is wholly under the surface (%s): its top is %.2f m below it; size %s" % [str(d.name), _oname(on), -gap - h_all, _v(size)])
			elif -gap > deep * h_all and -gap > 0.08:
				row("ground", "medium", gap, gap_at, by, "%s is sunk %.2f m of its %.2f m height into %s; size %s" % [str(d.name), -gap, h_all, _oname(on), _v(size)])
			else:
				row("ground", "ok", gap, gap_at, by, str(d.name))
			if not DRIVEN.has(str(d.name)) and not ["_bones", "_scaffold", "rock"].has(str(d.name)):
				_wall(o, d, vs, mid, by, cand)
		else:
			if touch > FLOAT:
				row("lone", "high" if touch >= 0.4 else "medium", touch, mid, by, "%s (%s) touches nothing: nearest solid thing %s; size %s" % [str(d.name), str(d.mat), ("%.2f m away (%s)" % [touch, _oname(touch_o)]) if touch_o >= 0 else "over 0.4 m away", _v(size)])
			else:
				row("lone", "ok", touch, mid, by, str(d.name))

## The owner of a solid triangle that crosses one of piece `o`'s (an edge of either through a face of the other),
## -1 if none does.
func _meets(o: int, lo: Vector3, hi: Vector3, cand: Array) -> int:
	var first: int = int(owners[o].first) * 3
	var n: int = int(owners[o].count) * 3
	var box := AABB(lo, hi - lo).grow(0.005)
	for ti: int in cand:
		var ow := town[ti]
		if ow == o or bool(owners[ow].soft):
			continue
		var a := tv[ti * 3]
		var b := tv[ti * 3 + 1]
		var c := tv[ti * 3 + 2]
		if not box.intersects(AABB(a, Vector3.ZERO).expand(b).expand(c).grow(0.005)):
			continue
		for i in range(first, first + n, 3):
			var p := tv[i]
			var q := tv[i + 1]
			var r := tv[i + 2]
			for e: Array in [[p, q], [q, r], [r, p]]:
				if Geometry3D.segment_intersects_triangle(e[0], e[1], a, b, c) != null:
					return ow
			for e2: Array in [[a, b], [b, c], [c, a]]:
				if Geometry3D.segment_intersects_triangle(e2[0], e2[1], p, q, r) != null:
					return ow
	return -1

## How much of a standing piece is on the far side of a wall face from its own middle (a prop pushed through a wall).
func _wall(o: int, d: Dictionary, vs: Array, mid: Vector3, by: String, cand: Array) -> void:
	var step := maxi(1, vs.size() / 32)
	var through := 0
	var n := 0
	var at := mid
	var into := -1
	for i in range(0, vs.size(), step):
		var v: Vector3 = vs[i]
		n += 1
		if v.distance_to(mid) < 0.08:
			continue
		for ti: int in cand:
			var ow := town[ti]
			if ow == o or not bool(owners[ow].struct):
				continue
			var a := tv[ti * 3]
			var b := tv[ti * 3 + 1]
			var c := tv[ti * 3 + 2]
			var nrm := (b - a).cross(c - a)
			if nrm.length() < 1e-6 or absf(nrm.normalized().y) > 0.3 or maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y)) < 1.0:
				continue      # (a face that stands, a metre tall at least: not a kerb or a step)
			if ["Ground", "Pave", "Treads"].has(str(owners[ow].placer).get_slice("/", 1).get_slice("@", 0)):
				continue
			if Geometry3D.segment_intersects_triangle(mid, v, a, b, c) != null:
				through += 1
				at = v
				into = ow
				break
	if n > 0 and through * 4 >= n and through >= 2:
		row("wall", "info" if str(d.placer).contains("/Gate_") else ("high" if through * 2 >= n else "medium"), float(through) / n, at, by, "%s: %d of %d sampled points are on the far side of a wall face (%s) from its middle" % [str(d.name), through, n, _oname(into)])
