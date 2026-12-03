"""World Builder, vegetation (v3; Blender, headless): the card meshes and the dead trees.

  blender -b --factory-startup --python tools/worldkit/build_veg.py

Writes assets/world/kit/meshes/veg_*.glb and art/world_kit/veg_pieces.json, and saves the editable source as
art/world_kit/hr_kit_veg.blend. The cards' pictures are the two atlases of tools/worldkit/build_veg_atlas.py.
  veg_grass_card            one upright card, 0.6 x 0.6 m, two segments high, pivot at its foot. Drawn in batches
                            (MultiMesh); the shader takes the atlas cell from the instance's custom data and bends it
                            in the wind by its height.
  veg_ivy_a / _b / _c       ivy on a wall, 2 x 2 m, pivot at the top middle, back on y = 0, hanging down -Z: a bulged
                            sheet plus loose cards standing off it (parallax); _lod1 is the sheet alone.
                            a dense mat, a ragged one, hanging strands.
  veg_dead_tree_a / _b      a dead tree, 7 m and 5 m: trunk and boughs as tapering tubes (tiling bark, slot kit_bark),
                            twig cards at the ends (slot kit_veg_a, cell 3); _lod1 and _lod2 in the GLB.
Wind: vertex colour red is how far a vertex may move (0 at a wall, a trunk or a foot; 1 at a twig's tip).
"""
import bpy, bmesh, os, json, math, random
from mathutils import Vector, Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "world", "kit", "meshes")
INFO = os.path.join(ROOT, "art", "world_kit", "veg_pieces.json")
TAU = math.tau


def cell_uv(cell, u, v):
    """(u, v) in 0..1 of a 512 cell -> the atlas (cells left to right, top row first; v up)."""
    return ((cell % 2 + u) * 0.5, (1 - cell // 2 - 1 + v) * 0.5 + 0.0) if False else ((cell % 2 + u) * 0.5, (1.0 - (cell // 2 + 1) * 0.5) + v * 0.5)


class Mesh:
    def __init__(self):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap_00")
        self.col = self.bm.loops.layers.color.new("Col")
        self.mats = []

    def mat(self, name):
        if name not in self.mats:
            self.mats.append(name)
        return self.mats.index(name)

    def quad(self, pts, uvs, wind, mat):
        vs = [self.bm.verts.new(p) for p in pts]
        f = self.bm.faces.new(vs)
        f.material_index = self.mat(mat)
        for l, uv, w in zip(f.loops, uvs, wind):
            l[self.uv].uv = uv
            l[self.col] = (w, w, w, 1.0)
        return f

    def grid(self, origin, right, up, nx, ny, cell, mat, bulge=None, wind=lambda u, v: 0.0, uv_box=(0, 0, 1, 1)):
        """A sheet of nx x ny quads from `origin` (its lower left); `bulge(u, v)` pushes a point along the normal."""
        n = right.cross(up).normalized()
        def at(i, j):
            u, v = i / nx, j / ny
            p = origin + right * u + up * v
            if bulge:
                p = p + n * bulge(u, v)
            uu = uv_box[0] + (uv_box[2] - uv_box[0]) * u
            vv = uv_box[1] + (uv_box[3] - uv_box[1]) * v
            return p, (cell_uv(cell, uu, vv) if cell >= 0 else (uu, vv)), wind(u, v)
        for i in range(nx):
            for j in range(ny):
                c = [at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1)]
                self.quad([x[0] for x in c], [x[1] for x in c], [x[2] for x in c], mat)

    def tube(self, pts, radii, segs, mat, tile=1.6):
        """A tapering tube along `pts`; UV round it (two repeats) and along it in metres over `tile`."""
        rings, along = [], 0.0
        prev_x = None
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            x = d.cross(Vector((0, 0, 1)))
            if x.length < 0.2:
                x = d.cross(Vector((1, 0, 0)))
            x.normalize()
            if prev_x is not None and x.dot(prev_x) < 0:
                x = -x
            prev_x = x
            y = d.cross(x).normalized()
            if i > 0:
                along += (p - pts[i - 1]).length
            ring = []
            for s in range(segs + 1):
                a = TAU * s / segs
                ring.append((p + (x * math.cos(a) + y * math.sin(a)) * radii[i], (2.0 * s / segs, along / tile)))
            rings.append(ring)
        for i in range(len(rings) - 1):
            for s in range(segs):
                c = [rings[i][s], rings[i][s + 1], rings[i + 1][s + 1], rings[i + 1][s]]
                self.quad([x[0] for x in c], [x[1] for x in c], [0.0] * 4, mat)

    def finish(self, name):
        bmesh.ops.triangulate(self.bm, faces=self.bm.faces[:])
        me = bpy.data.meshes.new(name)
        self.bm.to_mesh(me); self.bm.free()
        for m in self.mats:
            me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        for p in me.polygons:
            p.use_smooth = True
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def grass_card():
    m = Mesh()
    m.grid(Vector((-0.3, 0, 0)), Vector((0.6, 0, 0)), Vector((0, 0, 0.6)), 1, 3, -1, "kit_veg_b", wind=lambda u, v: 1.0)
    return [m.finish("veg_grass_card")]


def ivy(name, cell, seed):
    out = []
    for lod in (0, 1):
        rng = random.Random(seed)
        m = Mesh()
        ph = [rng.uniform(0, TAU) for _ in range(4)]
        bulge = lambda u, v: -(0.04 + 0.05 * (math.sin(u * 7 + ph[0]) * math.sin(v * 6 + ph[1]) + 1.0) + 0.05 * (1.0 - v))
        n = 5 if lod == 0 else 2
        # back on y = 0, looking along -y: right is -x seen from the front, so the picture is not mirrored
        m.grid(Vector((1.0, 0, -2.0)), Vector((-2.0, 0, 0)), Vector((0, 0, 2.0)), n, n, cell, "kit_veg_a", bulge=bulge, wind=lambda u, v: 0.12 + 0.2 * (1.0 - v))
        if lod == 0:
            for k in range(6):
                u0, v0 = rng.uniform(0.05, 0.6), rng.uniform(0.05, 0.6)
                s = rng.uniform(0.3, 0.4)
                o = Vector((1.0 - 2.0 * u0, -rng.uniform(0.1, 0.16), -2.0 + 2.0 * v0))
                tilt = Matrix.Rotation(rng.uniform(-0.35, 0.35), 3, "Z") @ Matrix.Rotation(rng.uniform(-0.4, 0.1), 3, "X")
                m.grid(o, tilt @ Vector((-2.0 * s, 0, 0)), tilt @ Vector((0, 0, 2.0 * s)), 1, 2, cell, "kit_veg_a",
                       wind=lambda u, v: 0.35 + 0.4 * (1.0 - v), uv_box=(u0, v0, u0 + s, v0 + s))
        out.append(m.finish(name + ("" if lod == 0 else "_lod1")))
    return out


def tree(name, seed, height):
    out = []
    for lod in (0, 1, 2):
        rng = random.Random(seed)
        m = Mesh()
        segs = (8, 6, 4)[lod]
        tips = []
        def bough(p, d, length, r, depth):
            n = max(2, int(length / 0.55)) if lod < 2 else 2
            pts, radii = [p.copy()], [r]
            for i in range(n):
                # gnarled: each step turns, and is pulled a little back to the vertical
                d = (d + Vector((rng.uniform(-0.45, 0.45), rng.uniform(-0.45, 0.45), rng.uniform(-0.2, 0.3))) * (0.5 if depth else 0.28)).normalized()
                p = p + d * (length / n)
                pts.append(p.copy()); radii.append(r * (1.0 - 0.72 * (i + 1) / n))
            forks = []
            for i in range(1, n + 1):
                if depth < 3 and rng.random() < (0.75 if depth == 0 and i > n // 2 else 0.5):
                    side = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(0.1, 0.8))).normalized()
                    forks.append((pts[i].copy(), (d * 0.4 + side).normalized(), length * rng.uniform(0.45, 0.65), radii[i] * 0.62, depth + 1))
            if not (lod == 2 and depth >= 2) and not (lod == 1 and depth >= 3):
                m.tube(pts, radii, max(3, segs - depth), "kit_bark")
            for f in forks:
                bough(*f)
            if depth >= 1:
                tips.append((pts[-1], d))
        bough(Vector((0, 0, -0.3)), Vector((rng.uniform(-0.08, 0.08), rng.uniform(-0.08, 0.08), 1)).normalized(), height * 0.62, height * 0.055, 0)
        keep = tips if lod == 0 else tips[::2] if lod == 1 else tips[::5]
        for (p, d) in keep:
            s = rng.uniform(1.1, 1.9) * (1.0 if lod < 2 else 1.6)
            up = (d + Vector((0, 0, 0.5))).normalized()
            for k in range(2 if lod == 0 else 1):
                side = up.cross(Vector((math.cos(k * 1.57 + p.x), math.sin(k * 1.57 + p.x), 0.05))).normalized()
                m.grid(p - side * s * 0.5 - up * 0.1, side * s, up * s, 1, 2, 3, "kit_veg_a", wind=lambda u, v: v)
        out.append(m.finish(name + ("" if lod == 0 else "_lod%d" % lod)))
    return out


def hull(ob, name, zmax=None):
    bm = bmesh.new()
    for v in ob.data.vertices:
        if zmax is None or v.co.z < zmax:
            bm.verts.new(v.co)
    bmesh.ops.convex_hull(bm, input=bm.verts[:])
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    h = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(h)
    return h


def main():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    info = {}
    sets = [("veg_grass_card", grass_card(), "Grass card (batched; the shader picks one of four tufts per instance)", False),
            ("veg_ivy_a", ivy("veg_ivy_a", 0, 1), "Ivy on a wall, dense mat, 2 x 2 m", False),
            ("veg_ivy_b", ivy("veg_ivy_b", 1, 2), "Ivy on a wall, ragged, 2 x 2 m", False),
            ("veg_ivy_c", ivy("veg_ivy_c", 2, 3), "Ivy hanging in strands from a wall head, 2 x 2 m", False),
            ("veg_dead_tree_a", tree("veg_dead_tree_a", 11, 7.5), "Dead tree, 7.5 m: tubes with tiling bark, twig cards", True),
            ("veg_dead_tree_b", tree("veg_dead_tree_b", 5, 5.5), "Dead tree, 5.5 m", True)]
    for name, objs, what, solid in sets:
        cols = [hull(objs[0], name + "_col0-convcolonly", 2.2)] if solid else []
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs + cols:
            o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", use_selection=True, export_image_format="NONE",
                                  export_yup=True, export_apply=False, export_tangents=False, export_animations=False, export_vertex_color="ACTIVE",
                                  export_all_vertex_colors=True, export_active_vertex_color_when_no_material=True)
        vs = [v.co for v in objs[0].data.vertices]
        t = [len(o.data.polygons) for o in objs]
        info[name] = {"what": what, "env": "fortress, forest", "tris": t[0], "lod1": t[min(1, len(t) - 1)], "lod2": t[-1], "collision": len(cols), "sockets": {},
                      "min": [round(min(v[i] for v in vs), 3) for i in range(3)], "max": [round(max(v[i] for v in vs), 3) for i in range(3)],
                      "materials": [m.name for m in objs[0].data.materials]}
        print("VEG %-18s tris %s" % (name, t))
        for c in cols:
            bpy.data.objects.remove(c)
    json.dump(info, open(INFO, "w"), indent=1, sort_keys=True)
    x = 0.0
    for o in bpy.data.objects:
        if "_lod" not in o.name:
            o.location.x = x; x += 4.0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, "art", "world_kit", "hr_kit_veg.blend"), compress=True)


main()
