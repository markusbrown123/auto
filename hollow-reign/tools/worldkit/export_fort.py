"""World Builder, step 1 (Blender, headless): Poly Haven "Modular Fort 01" (CC0) -> one GLB per modular piece.

  blender -b art/world_src/polyhaven/modular_fort_01/modular_fort_01_4k.blend --python tools/worldkit/export_fort.py -- \
      [--bake-ao] [--unreal DIR] [--only NAME] [--broken]

The untouched source is opened read-only and never saved. For each of the 22 pieces:
  * modifiers applied (bevels, weighted normals), triangulated;
  * rescaled to the kit's metric grid (docs/WORLD_BUILDER.md): a full straight is exactly 12.000 m, a half 6.000 m;
  * the authors' pivot kept (the start of the piece at ground level, on the snap line), so pieces butt end to end;
  * material slots renamed to the kit's library names (kit_wall, kit_trim, kit_plaster); no textures in the GLB;
  * UV0 = the tiling maps, UV1 = the kit's unique atlas (mask: leaks, stains, moss; alpha: baked occlusion);
  * convex collision proxies `<piece>_colN-convcolonly` (Godot's import suffix; `--unreal` writes them as UCX_);
  * sockets `<piece>_socket_a/_b` (empties) at the two ends of a straight run.
Damage states (`--broken` makes only these): three runs (BREACHES) get a `<piece>_broken` (a boolean cut along broken
courses, the cut faces in the slot kit_core: the wall's rubble core) and a `<piece>_rubble` (what was cut away, split
into blocks and heaped at the wall's foot; placed with the same transform as the wall it lies under the breach, and it
stands alone as fallen masonry).
Writes assets/world/kit/meshes/fort_<piece>.glb and art/world_kit/fort_pieces.json (sizes, triangles, scale, sockets).
`--bake-ao` bakes each piece's ambient occlusion on UV1 into art/world_src/work/fort_ao.png (2048; goes into the mask's
alpha in tools/worldkit/build_textures.py). `--unreal DIR` also writes FBX per piece with LOD0 (bevelled), LOD1 (the
unbevelled base mesh), LOD2 (decimated) and UCX_ collision, for the Unreal prototype (not committed).
"""
import bpy, bmesh, sys, os, json, math
from mathutils import Vector, Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "world", "kit", "meshes")
WORK = os.path.join(ROOT, "art", "world_src", "work")
INFO = os.path.join(ROOT, "art", "world_kit", "fort_pieces.json")
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
BAKE = "--bake-ao" in argv
UNREAL = argv[argv.index("--unreal") + 1] if "--unreal" in argv else ""
ONLY = argv[argv.index("--only") + 1] if "--only" in argv else ""
BROKEN = "--broken" in argv          # only the damage states (below); the 22 whole pieces are left as they are
PREFIX = "modular_fort_01_"
S_THICK = 12.0 / 14.563       # thick walls, walkways, stairs, tower, their corners and ends
S_THIN = 12.0 / 14.820        # thin walls, their corners and the gate
MATS = {"modular_fort_01_wall_1": "kit_wall", "modular_fort_01_trim_1": "kit_trim", "modular_fort_01_plaster_1": "kit_plaster"}


def family_scale(name):
    return S_THIN if ("wall_thin" in name) else S_THICK


def bake_ao(objs):
    os.makedirs(WORK, exist_ok=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 48
    img = bpy.data.images.new("fort_ao", 2048, 2048, alpha=False)
    img.generated_color = (1, 1, 1, 1)
    img.colorspace_settings.name = "Non-Color"      # occlusion is data: stored as baked, no display curve
    for m in bpy.data.materials:
        if m.use_nodes:
            n = m.node_tree.nodes.new("ShaderNodeTexImage")
            n.image = img
            m.node_tree.nodes.active = n
    bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, -0.02))
    sc.render.bake.margin = 12
    sc.render.bake.use_clear = False
    if sc.world is None:
        sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = 2.5
    for o in objs:
        bpy.ops.object.select_all(action="DESELECT")
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        o.data.uv_layers.active = o.data.uv_layers["UVMap_01"]
        o.data.uv_layers["UVMap_01"].active_render = True
        bpy.ops.object.bake(type="AO")
        o.data.uv_layers.active = o.data.uv_layers["UVMap_00"]
        o.data.uv_layers["UVMap_00"].active_render = True
        print("AO baked", o.name)
    img.filepath_raw = os.path.join(WORK, "fort_ao.png")
    img.file_format = "PNG"
    img.save()


def kit_mat(name):
    m = bpy.data.materials.get(name)
    if m is None:
        m = bpy.data.materials.new(name)
    return m


def make(o, bevel=True, decimate=0.0):
    """A new object at the origin: `o` evaluated, scaled to the grid, with the kit's material names."""
    shown = []
    for md in o.modifiers:
        if md.type == "BEVEL" and not bevel:
            shown.append(md)
            md.show_viewport = False
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    for md in shown:
        md.show_viewport = True
    s = family_scale(o.name)
    m3 = o.matrix_world.to_3x3()
    me.transform(Matrix.Scale(s, 4) @ m3.to_4x4())
    for i, mt in enumerate(me.materials):
        me.materials[i] = kit_mat(MATS.get(mt.name, mt.name) if mt else "kit_wall")
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(me)
    bm.free()
    n = bpy.data.objects.new("tmp", me)
    bpy.context.scene.collection.objects.link(n)
    if decimate > 0.0:
        md = n.modifiers.new("d", "DECIMATE")
        md.ratio = decimate
        dg = bpy.context.evaluated_depsgraph_get()
        me2 = bpy.data.meshes.new_from_object(n.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
        n.modifiers.clear()
        n.data = me2
    return n


def hull(name, pts):
    if len(pts) < 4:
        return None
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
    drop = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=drop, context="VERTS")
    # a proxy, not a copy: collapse the hull to at most ~32 faces
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if len(me.polygons) > 40:
        md = ob.modifiers.new("d", "DECIMATE")
        md.ratio = 40.0 / len(me.polygons)
        dg = bpy.context.evaluated_depsgraph_get()
        ob.data = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
    return ob


def collision(piece, n):
    """Convex proxies. A run of wall is one hull; a corner or stair is two (split across its long side); the gate is
    two jambs and a lintel, so the opening stays open; the tower is one."""
    vs = [v.co.copy() for v in n.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    groups = []
    if "gate" in piece:
        w = mx.x - mn.x
        groups = [[v for v in vs if v.x < mn.x + 0.26 * w], [v for v in vs if v.x > mx.x - 0.26 * w], [v for v in vs if v.z > mn.z + 0.62 * (mx.z - mn.z)]]
    elif "corner" in piece:
        mid = (mn.x + mx.x) * 0.5
        groups = [[v for v in vs if v.x <= mid + 0.05], [v for v in vs if v.x >= mid - 0.05]]
    else:
        groups = [vs]
    out = []
    for i, g in enumerate(groups):
        h = hull("%s_col%d-convcolonly" % (piece, i), g)
        if h:
            out.append(h)
    return out, mn, mx


def tris(ob):
    return len(ob.data.polygons)


# ---------------------------------------------------------------- damage states
# piece -> the breach along the wall (`a`..`b` as fractions of its length, `depth` as a fraction of its height):
# everything above the profile is cut away along broken courses; what was cut away lies at the wall's foot as rubble.
BREACHES = {"fort_thin_straight_01": {"a": 0.3, "b": 0.85, "depth": 0.72, "seed": 3, "kind": "breach"},     # a breach in the middle of a run
            "fort_thick_straight_01": {"a": 0.5, "b": 1.1, "depth": 0.62, "seed": 11, "kind": "end"},      # the run's end fallen
            "fort_thick_straight_01@b": {"a": -0.1, "b": 0.45, "depth": 0.7, "seed": 5, "kind": "start"},    # the run's start fallen (v3: the outer wall's breach, east side; written as `..._broken_b`, `..._rubble_b`)
            "fort_thin_straight_04": {"a": -0.1, "b": 1.1, "depth": 0.45, "seed": 7, "kind": "flat"}}     # a half run down to its lower courses


def cut(me, co, no, core):
    """Splits a mesh by a plane; both halves capped (the caps in material `core`). Returns (behind, in front) of `no`.
    The fort's walls are open underneath: a cut that ends on the open edge is closed along it first."""
    out = []
    for side in (False, True):
        bm = bmesh.new(); bm.from_mesh(me)
        r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, clear_inner=side, clear_outer=not side)
        edges = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        if edges:
            deg = {}
            for e in edges:
                for v in e.verts:
                    deg[v] = deg.get(v, 0) + 1
            ends = sorted([v for v, d in deg.items() if d == 1], key=lambda v: (round(v.co.z, 2), v.co.y, v.co.x))
            for i in range(0, len(ends) - 1, 2):
                if bm.edges.get((ends[i], ends[i + 1])) is None:
                    edges.append(bm.edges.new((ends[i], ends[i + 1])))
            f = bmesh.ops.triangle_fill(bm, edges=edges, use_beauty=True)
            for g in f["geom"]:
                if isinstance(g, bmesh.types.BMFace):
                    g.material_index = core
                    # (a cap looks out of its half: along the plane's normal on the half behind it)
                    if g.normal.dot(no) * (1.0 if not side else -1.0) < 0.0:
                        g.normal_flip()
        m2 = bpy.data.meshes.new("part")
        for mt in me.materials:
            m2.materials.append(mt)
        bm.to_mesh(m2); bm.free()
        out.append(m2)
    # clear_outer keeps what is behind the plane, clear_inner what is in front
    return out[0], out[1]


COURSE = 0.38      # the height of a course of the fort's masonry, to which a break is stepped


def roughen(bm, core, rng, amount=0.09, passes=2, least=0.3):
    """A broken face is not a plane: the cut faces (material `core`) are divided twice and what lies inside them is
    pushed in and out, the more the further from the face's edge (the edge itself stays, so the wall's faces still meet
    it)."""
    for _ in range(passes):
        es = [e for e in bm.edges if len(e.link_faces) == 2 and all(f.material_index == core for f in e.link_faces) and e.calc_length() > least]
        if not es:
            break
        bmesh.ops.subdivide_edges(bm, edges=es, cuts=1)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    for v in bm.verts:
        if v.link_faces and all(f.material_index == core for f in v.link_faces) and not v.is_boundary:
            n = Vector()
            for f in v.link_faces:
                n += f.normal
            if n.length > 1e-5:
                n.normalize()
                v.co += n * rng.uniform(-amount, amount * 0.45) + Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))) * amount * 0.3


def join(name, meshes, mats, rough=None, core=-1, passes=2):
    bm = bmesh.new()
    for me in meshes:
        bm.from_mesh(me)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    if rough is not None:
        roughen(bm, core, rough, passes=passes, least=0.42 if passes > 1 else 0.45)
    res = bpy.data.meshes.new(name)
    bm.to_mesh(res); bm.free()
    for mt in mats:
        res.materials.append(mt)
    for p in res.polygons:
        p.use_smooth = False
    ob = bpy.data.objects.new(name, res)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def rubble(name, fallen, spec, y_face, x0, x1, core, mats):
    """The fallen parts broken into blocks by random planes (each cut capped with the wall's core) and heaped at the
    wall's foot under the breach, on the side `y_face` looks to."""
    import random
    rng = random.Random(spec["seed"] * 7 + 1)
    parts = list(fallen)
    for _ in range(4):
        nxt = []
        for me in parts:
            vs = [v.co for v in me.vertices]
            if len(vs) < 8:
                continue
            ext = Vector((max(v.x for v in vs) - min(v.x for v in vs), max(v.y for v in vs) - min(v.y for v in vs), max(v.z for v in vs) - min(v.z for v in vs)))
            if max(ext) < 1.0:
                nxt.append(me); continue
            c = sum(vs, Vector()) / len(vs)
            ax = max(range(3), key=lambda i: ext[i])
            no = Vector((rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3))); no[ax] = 1.0
            nxt += [m for m in cut(me, c, no.normalized(), core) if len(m.polygons) >= 4]
        parts = nxt
    def vol(m):
        vs = [v.co for v in m.vertices]
        return (max(v.x for v in vs) - min(v.x for v in vs)) * (max(v.y for v in vs) - min(v.y for v in vs)) * (max(v.z for v in vs) - min(v.z for v in vs))
    parts.sort(key=lambda m: -vol(m))
    xm, half = (x0 + x1) * 0.5, (x1 - x0) * 0.5
    placed = []
    # the loose blocks (`fort_block_a` ..): three middling parts kept as they are, each lying on a face at the origin
    loose = []
    for me in [m for m in parts if 0.12 < vol(m) < 0.9][:3]:
        c2 = me.copy()
        vs = [v.co for v in c2.vertices]
        c = sum(vs, Vector()) / len(vs)
        c2.transform(Matrix.Rotation(rng.choice((0.0, 1.5708, 3.1416)), 4, "X") @ Matrix.Translation(-c))
        c2.transform(Matrix.Translation((0, 0, -min(v.co.z for v in c2.vertices))))
        loose.append(c2)
    for i, me in enumerate(parts[:22]):
        vs = [v.co for v in me.vertices]
        c = sum(vs, Vector()) / len(vs)
        rot = Matrix.Rotation(rng.uniform(0, 6.283), 4, "Z") @ Matrix.Rotation(rng.choice((0.0, 1.5708, 3.1416)) + rng.uniform(-0.35, 0.35), 4, "X") @ Matrix.Rotation(rng.uniform(-0.3, 0.3), 4, "Y")
        me.transform(rot @ Matrix.Translation(-c))
        zmin = min(v.co.z for v in me.vertices)
        # the heap: highest against the wall under the breach, thinning outward; the big blocks lie on the ground
        u = max(-1.1, min(1.1, rng.gauss(0.0, 0.45))); w = abs(rng.gauss(0.0, 1.0))
        px = xm + u * half
        py = y_face * (0.7 + w * 2.0)
        pz = (max(0.0, 0.8 - 0.4 * w - 0.4 * abs(u)) if i >= 8 else 0.0) - zmin - 0.05
        me.transform(Matrix.Translation((px, py, pz)))
        placed.append(me)
    return join(name, placed, mats, rng, core, 1), len(placed), loose


def collapse(cms, core, seed, zb):
    """(v4) A length of wall that came down is not a box on its side: the strips are broken across (two or three
    lengths each), every length settles on its own (tilted, sunk a little, pushed apart so the breaks open), and the
    corner lengths and some of the edge ones go to pieces: blocks strewn round the fall. `zb`: the ground the fall lies
    on. Returns the meshes."""
    import random
    rg = random.Random(seed)
    allv = [v.co for m in cms for v in m.vertices]
    cx, cy = sum(v.x for v in allv) / len(allv), sum(v.y for v in allv) / len(allv)
    slabs, bits = [], []
    for j, m in enumerate(cms):
        ys = [v.co.y for v in m.vertices]
        y0, y1 = min(ys), max(ys)
        n = rg.choice((2, 3, 3))
        rest, segs = m, []
        for i in range(1, n):
            yc = y0 + (y1 - y0) * (i / n + rg.uniform(-0.1, 0.1))
            a, rest = cut(rest, Vector((0, yc, 0)), Vector((rg.uniform(-0.25, 0.25), 1.0, rg.uniform(-0.2, 0.2))).normalized(), core)
            segs.append(a)
        segs.append(rest)
        for i, sg in enumerate(segs):
            if len(sg.polygons) < 4:
                continue
            vs = [v.co for v in sg.vertices]
            c = sum(vs, Vector()) / len(vs)
            edge = int(j in (0, len(cms) - 1)) + int(i in (0, len(segs) - 1))
            if edge == 2 or (edge == 1 and rg.random() < 0.3):
                bits.append(sg)
                continue
            t = 0.07 + 0.08 * edge
            rot = Matrix.Rotation(rg.uniform(-t, t), 4, "X") @ Matrix.Rotation(rg.uniform(-t, t), 4, "Y") @ Matrix.Rotation(rg.uniform(-0.07, 0.07), 4, "Z")
            sg.transform(Matrix.Translation(c) @ rot @ Matrix.Translation(-c))
            zmin = min(v.co.z for v in sg.vertices)
            sg.transform(Matrix.Translation(((c.x - cx) * 0.12 + rg.uniform(-0.04, 0.04), (c.y - cy) * 0.1 + rg.uniform(-0.05, 0.05), zb - rg.uniform(0.0, 0.2) - zmin)))
            slabs.append(sg)
    # the lengths that went to pieces: blocks (random planes, the cuts capped with the core), each on a face, strewn
    # outward from where its length lay
    for _ in range(2):
        nxt = []
        for me in bits:
            vs = [v.co for v in me.vertices]
            ext = Vector((max(v.x for v in vs) - min(v.x for v in vs), max(v.y for v in vs) - min(v.y for v in vs), max(v.z for v in vs) - min(v.z for v in vs)))
            if max(ext) < 0.8 or len(vs) < 8:
                nxt.append(me)
                continue
            c = sum(vs, Vector()) / len(vs)
            ax = max(range(3), key=lambda k: ext[k])
            no = Vector((rg.uniform(-0.35, 0.35), rg.uniform(-0.35, 0.35), rg.uniform(-0.35, 0.35)))
            no[ax] = 1.0
            nxt += [x for x in cut(me, c, no.normalized(), core) if len(x.polygons) >= 4]
        bits = nxt
    for me in bits[:26]:
        vs = [v.co for v in me.vertices]
        c = sum(vs, Vector()) / len(vs)
        rot = Matrix.Rotation(rg.uniform(0, 6.283), 4, "Z") @ Matrix.Rotation(rg.choice((0.0, 1.5708, 3.1416)) + rg.uniform(-0.3, 0.3), 4, "X") @ Matrix.Rotation(rg.uniform(-0.25, 0.25), 4, "Y")
        me.transform(rot @ Matrix.Translation(-c))
        out = Vector((c.x - cx, c.y - cy, 0))
        out = out.normalized() * rg.uniform(0.2, 1.5) if out.length > 1e-3 else Vector()
        me.transform(Matrix.Translation((c.x + out.x, c.y + out.y, zb + 0.06 - min(v.co.z for v in me.vertices))))
        slabs.append(me)
    return slabs


def broken(objs, info):
    import random
    for o in objs:
        piece = "fort_" + o.name[len(PREFIX):].replace("wall_", "")
        for key in sorted(BREACHES):
            if key.split("@")[0] != piece:
                continue
            spec = BREACHES[key]
            tag = ("_" + key.split("@")[1]) if "@" in key else ""
            rng = random.Random(spec["seed"])
            n = make(o)
            me = n.data
            if kit_mat("kit_core") not in list(me.materials):
                me.materials.append(kit_mat("kit_core"))
            core = list(me.materials).index(kit_mat("kit_core"))
            mats = list(me.materials)
            vs = [v.co.copy() for v in me.vertices]
            mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
            mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
            L, H = mx.x - mn.x, mx.z
            x0, x1 = mn.x + spec["a"] * L, mn.x + spec["b"] * L
            low = H * (1.0 - spec["depth"])
            # the wall in upright strips across the breach, each strip broken off at its own height
            xs = []
            x = x0
            while x < min(x1, mx.x - 0.15):
                if x > mn.x + 0.15:
                    xs.append(x)
                x += rng.uniform(0.34, 0.85)
            if x1 < mx.x - 0.15:
                xs.append(x1)
            # the standing wall either side of the breach is cracked through: a section of it leans (cut free below)
            lean = [x for x in (x0 - 1.5, x1 + 1.2) if mn.x + 0.6 < x < mx.x - 0.6 and spec["kind"] != "flat"]
            xs = sorted(xs + lean)
            strips, rest = [], me
            for x in xs:
                a, rest = cut(rest, Vector((x, 0, 0)), Vector((1.0, rng.uniform(-0.12, 0.12), rng.uniform(-0.1, 0.1))).normalized(), core)
                strips.append(a)
            strips.append(rest)
            stand, fallen = [], []
            for i, st in enumerate(strips):
                sv = [v.co for v in st.vertices]
                if not sv:
                    continue
                cx = (min(v.x for v in sv) + max(v.x for v in sv)) * 0.5
                if cx < x0 or cx > x1:
                    near = min(abs(cx - x0), abs(cx - x1))
                    if lean and near < 1.6 and (max(v.x for v in sv) - min(v.x for v in sv)) < 2.0:
                        # the cracked section beside the breach: leaning out of the wall's line and toward the gap
                        side = 1.0 if cx < x0 else -1.0
                        piv = Matrix.Translation((cx, (mn.y + mx.y) * 0.5, 0.0))
                        st.transform(piv @ Matrix.Rotation(math.radians(rng.uniform(2.6, 4.2)) * rng.choice((-1.0, 1.0)), 4, "X")
                                     @ Matrix.Rotation(math.radians(rng.uniform(1.2, 2.4)) * side, 4, "Y") @ piv.inverted())
                    elif (max(v.x for v in sv) - min(v.x for v in sv)) > 2.5:
                        # a crack through what stands: the upper part slipped a hand's breadth along a slanting break
                        a, b = cut(st, Vector((cx, 0, H * rng.uniform(0.42, 0.6))), Vector((rng.choice((-0.55, 0.55)), rng.uniform(-0.1, 0.1), 1.0)).normalized(), core)
                        b.transform(Matrix.Translation((rng.uniform(-0.05, 0.05), rng.choice((-0.07, 0.07)), -0.035)))
                        stand.append(a); st = b
                    stand.append(st); continue
                t = (cx - x0) / max(x1 - x0, 0.01)
                if spec["kind"] == "flat":
                    z = low + rng.uniform(-0.5, 0.8)
                elif spec["kind"] in ("end", "start"):
                    z = H - (H - low) * min(1.0, (t if spec["kind"] == "end" else 1.0 - t) * 1.8) + rng.uniform(-0.35, 0.35)
                else:
                    z = low + (H - low) * abs(2.0 * t - 1.0) ** 1.5 + rng.uniform(-0.35, 0.35)
                if z > H - 0.25:
                    stand.append(st); continue
                # (broken along the courses: the height stepped to the masonry's joints, the break itself near level)
                z = round(z / COURSE) * COURSE + rng.uniform(-0.04, 0.04)
                a, b = cut(st, Vector((cx, 0, max(0.6, z))), Vector((rng.uniform(-0.07, 0.07), rng.uniform(-0.1, 0.1), 1.0)).normalized(), core)
                stand.append(a); fallen.append(b)
            fallen = [m for m in fallen if len(m.polygons) >= 4]
            bname, rname = piece + "_broken" + tag, piece + "_rubble" + tag
            b = join(bname, stand, mats, rng, core, 2 if "thin" in piece else 1)
            # the battered outer face looks along -Y in Blender (+Z in the engine): the heap lies on the yard side, +Y
            # a length of the wall that came down whole (`fort_fallen_*`): the largest neighbouring fallen strips, lying on
            # their face at the origin
            chunk = None
            if spec["kind"] != "flat" and len(fallen) >= 5:
                def hgt(m):
                    return max(v.co.z for v in m.vertices) - min(v.co.z for v in m.vertices)
                k = max(range(len(fallen) - 4), key=lambda j: sum(hgt(fallen[j + i]) for i in range(5)))
                cms = [fallen[k + j].copy() for j in range(5)]
                allv = [v.co for m in cms for v in m.vertices]
                # (v4: what lies there is the wall's face and the stone behind it, not its whole depth: as a slab 3.4 m
                # thick it was a box of wall on its side. The depth is drawn in towards the outer face first.)
                thin = min(1.0, 1.25 / (mx.y - mn.y))
                for m in cms:
                    m.transform(Matrix.Translation((0, mn.y, 0)) @ Matrix.Diagonal((1.0, thin, 1.0, 1.0)) @ Matrix.Translation((0, -mn.y, 0)))
                c = Vector((sum(v.x for v in allv) / len(allv), mn.y + (mx.y - mn.y) * 0.5 * thin, min(v.z for v in allv)))
                lay = Matrix.Rotation(math.radians(-82.0), 4, "X") @ Matrix.Translation(-c)
                for j, m in enumerate(cms):
                    m.transform(lay)
                zl = min(v.co.z for m in cms for v in m.vertices)
                cms = collapse(cms, core, spec["seed"] * 13 + 5, zl)
                for m in cms:
                    m.transform(Matrix.Translation((0, 0, -zl - 0.12)))
                chunk = join("fort_fallen_" + {"breach": "a", "end": "b", "start": "c"}[spec["kind"]], cms, mats, rng, core, 1)
            r, blocks, loose = rubble(rname, fallen, spec, 1.0, max(x0, mn.x), min(x1, mx.x), core, mats)
            extra_pieces = [(chunk, [])] if chunk else []
            if spec["kind"] == "breach":
                extra_pieces += [(join("fort_block_" + "abc"[j], [m], mats, rng, core, 1), []) for j, m in enumerate(loose)]
            # collision: what still stands either side of the breach and under it
            sv = [v.co.copy() for v in b.data.vertices]
            groups = [[v for v in sv if v.x <= x0 + 0.05], [v for v in sv if v.x >= x1 - 0.05], [v for v in sv if v.z <= max(low, 0.8) + 0.05]]
            cols = [h for h in (hull("%s_col%d-convcolonly" % (bname, i), g) for i, g in enumerate(groups)) if h]
            rcol = hull("%s_col0-convcolonly" % rname, [v.co.copy() for v in r.data.vertices if v.co.z < 0.7])
            # the heap's far level: what is seen across a yard (the nearer one is used within about 16 m)
            md = r.modifiers.new("d", "DECIMATE"); md.ratio = 0.3
            dg = bpy.context.evaluated_depsgraph_get()
            r1 = bpy.data.objects.new(rname + "_lod1", bpy.data.meshes.new_from_object(r.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg))
            r.modifiers.clear()
            bpy.context.scene.collection.objects.link(r1)
            for ob, extra in [(b, cols), (r, ([rcol] if rcol else []) + [r1])] + extra_pieces:
                bpy.ops.object.select_all(action="DESELECT")
                for x in [ob] + extra:
                    x.select_set(True)
                bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, ob.name + ".glb"), export_format="GLB", use_selection=True,
                                          export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False,
                                          export_normals=True, export_texcoords=True, export_animations=False, export_extras=False)
                vv = [v.co for v in ob.data.vertices]
                info[ob.name] = {"source": o.name, "scale": round(family_scale(o.name), 5), "tris": tris(ob), "lod1": tris(ob), "lod2": tris(ob),
                                 "min": [round(min(v[i] for v in vv), 3) for i in range(3)], "max": [round(max(v[i] for v in vv), 3) for i in range(3)],
                                 "collision": len([c for c in extra if "_col" in c.name]), "collision_tris": sum(tris(c) for c in extra if "_col" in c.name), "sockets": {},
                                 "materials": [m.name for m in ob.data.materials], "damage_of": piece}
                print("DAMAGE %-36s tris %5d  col %d%s  x %.2f..%.2f" % (ob.name, tris(ob), len(extra), "  blocks %d" % blocks if ob is r else "", mn.x, mx.x))


def main():
    if BROKEN:
        info = json.load(open(INFO))
        broken(sorted([o for o in bpy.data.objects if o.type == "MESH" and o.name.startswith(PREFIX)], key=lambda o: o.name), info)
        json.dump(info, open(INFO, "w"), indent=1, sort_keys=True)
        return
    objs = sorted([o for o in bpy.data.objects if o.type == "MESH" and o.name.startswith(PREFIX)], key=lambda o: o.name)
    if BAKE:
        bake_ao(objs)
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.dirname(INFO), exist_ok=True)
    info = {}
    for o in objs:
        piece = "fort_" + o.name[len(PREFIX):].replace("wall_", "")
        if ONLY and ONLY not in piece:
            continue
        n = make(o)
        n.name = piece
        n.data.name = piece
        cols, mn, mx = collision(piece, n)
        socks = []
        if "straight" in piece or "gate" in piece or "stairs" in piece:
            length = round(mx.x - mn.x, 3)
            for nm, x in (("a", 0.0), ("b", length)):
                e = bpy.data.objects.new("%s_socket_%s" % (piece, nm), None)
                e.empty_display_size = 0.3
                e.location = (x, 0, 0)
                bpy.context.scene.collection.objects.link(e)
                socks.append(e)
        bpy.ops.object.select_all(action="DESELECT")
        for x in [n] + cols + socks:
            x.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, piece + ".glb"), export_format="GLB", use_selection=True,
                                  export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False,
                                  export_normals=True, export_texcoords=True, export_animations=False, export_extras=False)
        l1 = make(o, bevel=False)
        l2 = make(o, bevel=False, decimate=0.45)
        info[piece] = {"source": o.name, "scale": round(family_scale(o.name), 5), "tris": tris(n), "lod1": tris(l1), "lod2": tris(l2),
                       "min": [round(c, 3) for c in mn], "max": [round(c, 3) for c in mx],
                       "collision": len(cols), "collision_tris": sum(tris(c) for c in cols),
                       "sockets": {s.name.rsplit("_", 1)[1]: [round(c, 3) for c in s.location] for s in socks},
                       "materials": [m.name for m in n.data.materials]}
        if UNREAL:
            os.makedirs(UNREAL, exist_ok=True)
            grp = bpy.data.objects.new(piece, None)
            grp["fbx_type"] = "LodGroup"
            bpy.context.scene.collection.objects.link(grp)
            n.name, l1.name, l2.name = piece + "_LOD0", piece + "_LOD1", piece + "_LOD2"
            for x in (n, l1, l2):
                x.parent = grp
            for i, c in enumerate(cols):
                c.name = "UCX_%s_%02d" % (piece, i)
            bpy.ops.object.select_all(action="DESELECT")
            for x in [grp, n, l1, l2] + cols:
                x.select_set(True)
            bpy.ops.export_scene.fbx(filepath=os.path.join(UNREAL, "SM_" + piece + ".fbx"), use_selection=True, axis_forward="-Y", axis_up="Z",
                                     global_scale=1.0, apply_unit_scale=True, mesh_smooth_type="FACE", use_custom_props=True, bake_anim=False)
            bpy.data.objects.remove(grp)
        for x in [n, l1, l2] + cols + socks:
            bpy.data.objects.remove(x)
        print("PIECE %-32s tris %5d / %5d / %5d  size %.2f %.2f %.2f  col %d" % (piece, info[piece]["tris"], info[piece]["lod1"], info[piece]["lod2"], mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, len(cols)))
    if not ONLY:
        broken(objs, info)
        json.dump(info, open(INFO, "w"), indent=1, sort_keys=True)


main()
