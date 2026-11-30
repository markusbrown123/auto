extends SceneTree
## Rounds off a helm part whose shell sweeps back into a fin (owner, 2026-11-30: "why does head look like alien").
## Vertex positions only: indices, UVs, bones, weights, the design UVs and the mesh's metadata are kept, so the part
## still binds to the same skeleton and takes the same material. Every vertex of the rear upper shell that lies outside
## a head-dome ellipsoid is pulled back onto it; the shell's underside is tucked just below, so the rim reads as one
## plate lapping the skull plate. The face guard, brow, ear discs and neck are outside the region and do not move.
##
##   godot --headless --path . --script res://tools/helm_reshape.gd            # every helm in JOBS
##   ... -- --json=/tmp/out                                                    # also <name>.json (positions, indices) for review
##
## Reads the untouched part from art/parts_original/ and writes assets/models/parts/. tools/armor_split.gd rewrites the
## parts from the suit models: after running it for the "crownless" suit, copy the new helm to art/parts_original/ and
## run this again. Space: the suit faces +X and stands 1 tall (as armor_split.gd leaves it).
const SRC := "res://art/parts_original/"
const DST := "res://assets/models/parts/"
## c, r        the dome: centre and radii of the ellipsoid the skull is rounded to
## x0, x1      the change fades in from x0 (none) to x1 (full): behind the crown only
## y0, y1      and from y0 (none) to y1 (full): above the nape only
## margin      how far outside the dome the shell may stay (share of the radius)
## tuck        how far below the shell its underside is put (share of the radius)
## p           the dome's cross-section seen from the front: 2 round (default), lower = keeled like a sallet's comb
const JOBS := {
	"f_crownless_helm": {"c": Vector3(-0.012, 0.945, 0.0), "r": Vector3(0.055, 0.056, 0.047),
		"x0": 0.0, "x1": -0.03, "y0": 0.93, "y1": 0.955, "margin": 0.01, "tuck": 0.06},
	# the Garrison helm's crest ran 5 cm past the skull to a point (what the heir's exit showed); its skull is keeled
	"f_garrison_helm": {"c": Vector3(-0.012, 0.945, 0.0), "r": Vector3(0.056, 0.057, 0.046), "p": 1.3,
		"x0": 0.01, "x1": -0.03, "y0": 0.93, "y1": 0.955, "margin": 0.02, "tuck": 0.06},
}

func _initialize() -> void:
	var json_dir := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--json="):
			json_dir = a.trim_prefix("--json=")
	for id: String in JOBS:
		var src := SRC + id + ".res"
		if not FileAccess.file_exists(src):
			push_error("no original at %s: copy the part there first" % src)
			continue
		var mesh: ArrayMesh = ResourceLoader.load(src, "", ResourceLoader.CACHE_MODE_IGNORE)
		var out := _reshape(mesh, JOBS[id], id)
		var err := ResourceSaver.save(out, DST + id + ".res", ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("could not save %s (%d)" % [id, err])
		if json_dir != "":
			var a := out.surface_get_arrays(0)
			var vv := []
			for p: Vector3 in a[Mesh.ARRAY_VERTEX]:
				vv.append([p.x, p.y, p.z])
			var nn := []
			for p: Vector3 in a[Mesh.ARRAY_NORMAL]:
				nn.append([p.x, p.y, p.z])
			var f := FileAccess.open("%s/%s.json" % [json_dir, id], FileAccess.WRITE)
			f.store_string(JSON.stringify({"v": vv, "n": nn, "i": Array(a[Mesh.ARRAY_INDEX])}))
	quit()

func _reshape(mesh: ArrayMesh, p: Dictionary, id: String) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var tan: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var c: Vector3 = p.c
	var r: Vector3 = p.r
	var old := pos.duplicate()
	var pw: float = p.get("p", 2.0)
	var moved := {}
	var far := 0.0
	for v in pos.size():
		var q := (pos[v] - c) / r
		var rho := sqrt(q.x * q.x + pow(pow(absf(q.y), pw) + pow(absf(q.z), pw), 2.0 / pw))
		var w := smoothstep(p.x0, p.x1, pos[v].x) * smoothstep(p.y0, p.y1, pos[v].y)
		if w <= 0.0 or rho < 1e-6:
			continue
		var outward := nrm[v].dot((q / r).normalized()) > 0.0
		var limit: float = 1.0 + p.margin - (0.0 if outward else p.tuck)
		if rho <= limit:
			continue
		pos[v] = c + q * (lerpf(rho, limit, w) / rho) * r
		moved[v] = true
		far = maxf(far, pos[v].distance_to(old[v]))
	# normals: each vertex keeps the smoothing group it was authored in (same place, same normal = one group), and the
	# group's normal is taken again from the faces as they now lie
	var group := {}
	var gid := PackedInt32Array()
	gid.resize(pos.size())
	for v in pos.size():
		var key := "%s|%s" % [old[v].snappedf(1e-5), nrm[v].snappedf(1e-3)]
		if not group.has(key):
			group[key] = group.size()
		gid[v] = group[key]
	var sum := {}
	var touched := {}
	for v: int in moved:
		touched[gid[v]] = true
	var flipped := 0
	for t in range(0, idx.size(), 3):
		var a := idx[t]; var b := idx[t + 1]; var d := idx[t + 2]
		var fn := (pos[d] - pos[a]).cross(pos[b] - pos[a])       # clockwise front faces
		if moved.has(a) or moved.has(b) or moved.has(d):
			if fn.dot((old[d] - old[a]).cross(old[b] - old[a])) < 0.0:
				flipped += 1
		for v: int in [a, b, d]:
			if touched.has(gid[v]):
				sum[gid[v]] = sum.get(gid[v], Vector3.ZERO) + fn
	for v in pos.size():
		if not touched.has(gid[v]):
			continue
		var n: Vector3 = sum.get(gid[v], Vector3.ZERO)
		if n.length() < 1e-12 or n.normalized().dot(nrm[v]) <= 0.0:
			continue                                            # a face folded under the shell: its old normal stands
		nrm[v] = n.normalized()
		var tg := Vector3(tan[v * 4], tan[v * 4 + 1], tan[v * 4 + 2])
		tg = tg - nrm[v] * tg.dot(nrm[v])
		if tg.length() > 1e-6:
			tg = tg.normalized()
			tan[v * 4] = tg.x; tan[v * 4 + 1] = tg.y; tan[v * 4 + 2] = tg.z
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TANGENT] = tan
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
	im.generate_lods(25.0, 60.0, [])                             # as tools/armor_split.gd saves a part
	var out := im.get_mesh()
	for k: StringName in mesh.get_meta_list():
		out.set_meta(k, mesh.get_meta(k))
	print("%s: %d of %d vertices moved, at most %.4f; %d faces turned over (under the shell); box %s -> %s" % [
		id, moved.size(), pos.size(), far, flipped, mesh.get_aabb(), out.get_aabb()])
	return out
