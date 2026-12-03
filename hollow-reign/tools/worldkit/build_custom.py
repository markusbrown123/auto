"""World Builder, step 3 (Blender, headless): first authoring of Hollow Reign's OWN modular pieces.

  blender -b --factory-startup --python tools/worldkit/build_custom.py

Writes art/world_kit/hr_kit_custom.blend: the editable source of every custom piece (one object per piece in the
collection "kit", bevel and weighted-normal modifiers left live, materials from the kit's library with the 1K maps
LINKED from assets/world/kit/tex/, nothing packed). After this first authoring the .blend is the source: edit it in
Blender and run tools/worldkit/export_custom.py; run this script again only to start a piece over from code.

Conventions (docs/WORLD_BUILDER.md): metres, Z up in Blender (Y up after export), 1 m placement grid, 6 m structural
module; a run starts at its pivot and extends along +X; what stands against a wall has its back on y = 0 and faces -Y;
a free-standing piece has its pivot at the middle of its foot. UV0 is box-mapped at the material's `tile_m`.
Custom properties on each object: `env` (which of the five environment types it belongs to), `what` (one line for the
catalogue), `col` ("hull", "none", or "parts" when it has its own `<piece>_colN` box children), `atlas` (cells of the
8 x 8 UV1 atlas it takes: "w,h").
"""
import bpy, bmesh, os, json, math
from mathutils import Vector, Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BLEND = os.path.join(ROOT, "art", "world_kit", "hr_kit_custom.blend")
LIB = json.load(open(os.path.join(ROOT, "assets", "world", "kit", "materials.json")))["materials"]
TEX = os.path.join(ROOT, "assets", "world", "kit", "tex")
MAT_ORDER = ["kit_wall", "kit_ashlar", "kit_trim", "kit_bronze", "kit_ceramic", "kit_marble", "kit_glow", "kit_plaster", "kit_bark", "kit_rock", "kit_pave", "kit_dark", "kit_hrtrim"]
# (v4) our own trim sheet (tools/worldkit/build_trim.py): band -> (v0, v1) up the sheet; one repeat along U is TRIM_U m
TRIM = {"slab": (0.0, 0.30), "cornice": (0.30, 0.62), "string": (0.62, 0.84), "fillet": (0.84, 1.0)}
TRIM_U = 2.4
TAU = math.tau


# ---------------------------------------------------------------- materials (linked 1K maps, for Blender's viewport)
def material(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    if name == "kit_glow":
        bsdf.inputs["Base Color"].default_value = (0.75, 0.95, 0.9, 1)
        bsdf.inputs["Emission Color"].default_value = (0.75, 0.95, 0.9, 1)
        bsdf.inputs["Emission Strength"].default_value = 3.0
        return m
    if name == "kit_dark":
        bsdf.inputs["Base Color"].default_value = (0.02, 0.02, 0.022, 1)
        bsdf.inputs["Roughness"].default_value = 1.0
        return m
    def tex(kind, colour):
        n = nt.nodes.new("ShaderNodeTexImage")
        p = os.path.join(TEX, "%s_%s_1k.jpg" % (name, kind))
        if os.path.exists(p):
            n.image = bpy.data.images.load(p, check_existing=True)
            n.image.filepath = bpy.path.relpath(p, start=os.path.dirname(BLEND))
            if not colour:
                n.image.colorspace_settings.name = "Non-Color"
        return n
    src = name
    name = "kit_ashlar" if name == "kit_marble" else name
    a = tex("albedo", True)
    nt.links.new(a.outputs["Color"], bsdf.inputs["Base Color"])
    o = tex("orm", False)
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(o.outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Green"], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs["Blue"], bsdf.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(tex("normal", False).outputs["Color"], nm.inputs["Color"])
    nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    return m


# ---------------------------------------------------------------- geometry helpers (bmesh; material by name)
class P:
    """One piece being built."""
    def __init__(self, name, env, what, bevel=0.02, col="hull", atlas="1,1"):
        self.name, self.env, self.what, self.bevel, self.col, self.atlas = name, env, what, bevel, col, atlas
        self.bm = bmesh.new()
        self.sockets = {}
        self.cols = []

    def _tag(self, geom, mat):
        mi = MAT_ORDER.index(mat)
        for f in geom:
            if isinstance(f, bmesh.types.BMFace):
                f.material_index = mi

    def box(self, x0, x1, y0, y1, z0, z1, mat, rot=None, about=None):
        r = bmesh.ops.create_cube(self.bm, size=1.0)
        vs = r["verts"]
        bmesh.ops.scale(self.bm, vec=(x1 - x0, y1 - y0, z1 - z0), verts=vs)
        bmesh.ops.translate(self.bm, vec=((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), verts=vs)
        if rot is not None:
            bmesh.ops.rotate(self.bm, cent=about or ((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), matrix=rot, verts=vs)
        self._tag({f for v in vs for f in v.link_faces}, mat)
        return vs

    def cyl(self, a, b, r, mat, segs=12, r2=None, caps=True):
        a, b = Vector(a), Vector(b)
        d = b - a
        res = bmesh.ops.create_cone(self.bm, cap_ends=caps, cap_tris=False, segments=segs, radius1=r, radius2=r if r2 is None else r2, depth=d.length)
        vs = res["verts"]
        q = Vector((0, 0, 1)).rotation_difference(d.normalized())
        bmesh.ops.rotate(self.bm, cent=(0, 0, 0), matrix=q.to_matrix(), verts=vs)
        bmesh.ops.translate(self.bm, vec=(a + b) * 0.5, verts=vs)
        self._tag({f for v in vs for f in v.link_faces}, mat)
        return vs

    def extrude(self, pts, plane, d0, d1, mat):
        """A flat outline `pts` [(a, b)...] pushed from d0 to d1. plane "xz": a = x, b = z, pushed along y.
        "yz": a = y, b = z, along x. "xy": a = x, b = y, along z."""
        def at(p, d):
            return {"xz": (p[0], d, p[1]), "yz": (d, p[0], p[1]), "xy": (p[0], p[1], d)}[plane]
        v0 = [self.bm.verts.new(at(p, d0)) for p in pts]
        v1 = [self.bm.verts.new(at(p, d1)) for p in pts]
        faces = [self.bm.faces.new(v0), self.bm.faces.new(list(reversed(v1)))]
        n = len(pts)
        for i in range(n):
            faces.append(self.bm.faces.new([v0[i], v1[i], v1[(i + 1) % n], v0[(i + 1) % n]]))
        self._tag(faces, mat)
        return faces

    def band(self, cx, cz, r0, r1, a0, a1, plane, d0, d1, mat, segs=16):
        """A flat arc of ring (inner r0, outer r1) from angle a0 to a1 round (cx, cz) in `plane`, pushed d0..d1."""
        out = [(cx + r1 * math.cos(a0 + (a1 - a0) * i / segs), cz + r1 * math.sin(a0 + (a1 - a0) * i / segs)) for i in range(segs + 1)]
        inn = [(cx + r0 * math.cos(a1 - (a1 - a0) * i / segs), cz + r0 * math.sin(a1 - (a1 - a0) * i / segs)) for i in range(segs + 1)]
        # as quads, so the bevel and the triangulation stay regular
        faces = []
        def at(p, d):
            return {"xz": (p[0], d, p[1]), "yz": (d, p[0], p[1]), "xy": (p[0], p[1], d)}[plane]
        ring = []
        for i in range(segs + 1):
            o, n = out[i], inn[segs - i]
            ring.append([self.bm.verts.new(at(o, d0)), self.bm.verts.new(at(o, d1)), self.bm.verts.new(at(n, d1)), self.bm.verts.new(at(n, d0))])
        for i in range(segs):
            a, b = ring[i], ring[i + 1]
            for k in range(4):
                faces.append(self.bm.faces.new([a[k], b[k], b[(k + 1) % 4], a[(k + 1) % 4]]))
        if abs(abs(a1 - a0) - TAU) > 1e-4:
            faces.append(self.bm.faces.new(ring[0]))
            faces.append(self.bm.faces.new(list(reversed(ring[-1]))))
        else:
            bmesh.ops.remove_doubles(self.bm, verts=[v for r in (ring[0], ring[-1]) for v in r], dist=1e-5)
        self._tag([f for f in faces if f.is_valid], mat)

    def torus_arc(self, c, r_major, r_minor, a0, a1, plane, mat, segs=10, sides=10):
        """A pipe bent round `c` in `plane` ("xz" or "xy") from a0 to a1."""
        rings = []
        for i in range(segs + 1):
            a = a0 + (a1 - a0) * i / segs
            ring = []
            for j in range(sides):
                t = TAU * j / sides
                rr = r_major + r_minor * math.cos(t)
                off = r_minor * math.sin(t)
                p = (c[0] + rr * math.cos(a), c[1] + off, c[2] + rr * math.sin(a)) if plane == "xz" else (c[0] + rr * math.cos(a), c[1] + rr * math.sin(a), c[2] + off)
                ring.append(self.bm.verts.new(p))
            rings.append(ring)
        faces = []
        for i in range(segs):
            for j in range(sides):
                faces.append(self.bm.faces.new([rings[i][j], rings[i + 1][j], rings[i + 1][(j + 1) % sides], rings[i][(j + 1) % sides]]))
        self._tag(faces, mat)

    def socket(self, name, at):
        self.sockets[name] = at

    def colbox(self, x0, x1, y0, y1, z0, z1):
        self.cols.append((x0, x1, y0, y1, z0, z1))


def arch_outline(hw, spring, rise, x_out, top, segs=14):
    """The face of a wall with an arched opening that reaches the ground: opening half width hw, springing at `spring`,
    a round (rise = hw) or flatter arch, the wall out to +-x_out and up to `top`. Counter-clockwise in (x, z)."""
    pts = [(-x_out, 0.0), (-hw, 0.0), (-hw, spring)]
    for i in range(1, segs):
        a = math.pi - math.pi * i / segs
        pts.append((hw * math.cos(a), spring + rise * math.sin(a)))
    pts += [(hw, spring), (hw, 0.0), (x_out, 0.0), (x_out, top), (-x_out, top)]
    return list(reversed(pts))


# ---------------------------------------------------------------- the pieces
def conduit_run(p, x0, x1, y, z, r=0.085, collars=2):
    """A Sealwright conduit along x: bronze pipe, ceramic insulator collars with bronze bands, brackets to the wall."""
    p.cyl((x0, y, z), (x1, y, z), r, "kit_bronze", 12)
    n = collars
    for i in range(n):
        cx = x0 + (x1 - x0) * (i + 0.5) / n
        p.cyl((cx - 0.16, y, z), (cx + 0.16, y, z), r + 0.055, "kit_ceramic", 14)
        for s in (-0.2, 0.2):
            p.cyl((cx + s - 0.035, y, z), (cx + s + 0.035, y, z), r + 0.075, "kit_bronze", 14)
        # the bracket: a strap round the pipe, an arm back to the wall, a plate on it
        bx = cx + 0.42
        p.cyl((bx - 0.04, y, z), (bx + 0.04, y, z), r + 0.03, "kit_bronze", 12)
        p.box(bx - 0.035, bx + 0.035, y, 0.0, z - 0.035, z + 0.035, "kit_bronze")
        p.box(bx - 0.11, bx + 0.11, -0.03, 0.0, z - 0.16, z + 0.16, "kit_bronze")


def pieces():
    out = []

    # ---- ancient technology in the masonry (fortress, facility, underground)
    p = P("hr_tech_conduit_4m", "tech", "Sealwright conduit, 4 m run: bronze pipe on wall brackets, two ceramic insulator collars", 0.006)
    conduit_run(p, 0.0, 4.0, -0.2, 0.0)
    p.socket("a", (0, -0.2, 0)); p.socket("b", (4, -0.2, 0))
    out.append(p)

    p = P("hr_tech_conduit_elbow", "tech", "Conduit elbow, 0.5 m radius, quarter turn up from a horizontal run", 0.006)
    p.torus_arc((0.0, -0.2, 0.5), 0.5, 0.085, -math.pi * 0.5, 0.0, "xz", "kit_bronze")
    p.cyl((-0.06, -0.2, 0.0), (0.06, -0.2, 0.0), 0.13, "kit_bronze", 14)
    p.cyl((0.5, -0.2, 0.44), (0.5, -0.2, 0.56), 0.13, "kit_bronze", 14)
    p.socket("a", (0, -0.2, 0)); p.socket("b", (0.5, -0.2, 0.5))
    out.append(p)

    p = P("hr_tech_junction", "tech", "Conduit junction: bronze case, ceramic dial with a dark lens, four stubs", 0.012)
    p.box(-0.42, 0.42, -0.34, 0.0, -0.55, 0.55, "kit_bronze")
    p.box(-0.5, 0.5, -0.06, 0.0, -0.63, 0.63, "kit_bronze")
    p.cyl((0, -0.34, 0.08), (0, -0.4, 0.08), 0.3, "kit_ceramic", 20)
    p.cyl((0, -0.4, 0.08), (0, -0.425, 0.08), 0.2, "kit_bronze", 20)
    p.cyl((0, -0.425, 0.08), (0, -0.44, 0.08), 0.11, "kit_glow", 16)
    for a in range(8):
        t = TAU * a / 8
        p.cyl((0.36 * math.cos(t), -0.34, 0.08 + 0.36 * math.sin(t)), (0.36 * math.cos(t), -0.37, 0.08 + 0.36 * math.sin(t)), 0.025, "kit_bronze", 6)
    for sx in (-1, 1):
        p.cyl((sx * 0.42, -0.2, 0.0), (sx * 0.62, -0.2, 0.0), 0.13, "kit_bronze", 14)
    p.cyl((0, -0.2, 0.55), (0, -0.2, 0.75), 0.13, "kit_bronze", 14)
    p.cyl((0, -0.2, -0.55), (0, -0.2, -0.75), 0.13, "kit_bronze", 14)
    for i in range(3):
        p.box(-0.3 + i * 0.22, -0.3 + i * 0.22 + 0.12, -0.36, -0.34, -0.45, -0.3, "kit_ceramic")
    out.append(p)

    p = P("hr_tech_seam_panel", "tech", "Seam of old machinery in the masonry: dressed-stone frame, bronze ribs, ceramic insulators, one dim lit slit", 0.015, atlas="1,2")
    w, h = 1.4, 4.2
    for sx in (-1, 1):
        p.box(sx * w * 0.5 - 0.14, sx * w * 0.5 + 0.14, -0.2, 0.0, 0.0, h, "kit_ashlar")
    p.box(-w * 0.5 - 0.2, w * 0.5 + 0.2, -0.24, 0.0, h, h + 0.26, "kit_ashlar")
    p.box(-w * 0.5 - 0.2, w * 0.5 + 0.2, -0.26, 0.0, -0.02, 0.22, "kit_ashlar")
    p.box(-w * 0.5 + 0.14, w * 0.5 - 0.14, -0.05, 0.0, 0.22, h, "kit_bronze")
    for i in range(7):
        z = 0.5 + i * 0.56
        p.box(-w * 0.5 + 0.14, w * 0.5 - 0.14, -0.13, -0.05, z - 0.05, z + 0.05, "kit_bronze")
    for sx in (-1, 1):
        p.box(sx * 0.3 - 0.07, sx * 0.3 + 0.07, -0.16, -0.05, 0.3, h - 0.1, "kit_bronze")
        for i in range(3):
            z = 1.06 + i * 1.12
            p.cyl((sx * 0.3, -0.16, z), (sx * 0.3, -0.25, z), 0.12, "kit_ceramic", 14)
            p.cyl((sx * 0.3, -0.25, z), (sx * 0.3, -0.28, z), 0.07, "kit_bronze", 12)
    p.box(-0.025, 0.025, -0.075, -0.05, 0.4, h - 0.2, "kit_glow")
    p.box(-0.1, 0.1, -0.11, -0.05, 0.3, 0.42, "kit_bronze")
    out.append(p)

    p = P("hr_tech_lamp", "tech", "Wall lamp: bronze bracket, ceramic globe (replaces the tripod braziers)", 0.008)
    p.box(-0.09, 0.09, -0.03, 0.0, -0.3, 0.3, "kit_bronze")
    p.cyl((0, 0, 0.12), (0, -0.5, 0.12), 0.03, "kit_bronze", 8)
    p.cyl((0, 0, -0.2), (0, -0.46, 0.08), 0.022, "kit_bronze", 8)
    p.cyl((0, -0.5, 0.16), (0, -0.5, -0.04), 0.045, "kit_bronze", 10)
    p.cyl((0, -0.5, -0.04), (0, -0.5, -0.1), 0.16, "kit_bronze", 14, r2=0.05)
    r = bmesh.ops.create_uvsphere(p.bm, u_segments=14, v_segments=8, radius=0.17)
    bmesh.ops.translate(p.bm, vec=(0, -0.5, -0.24), verts=r["verts"])
    p._tag({f for v in r["verts"] for f in v.link_faces}, "kit_glow")
    p.cyl((0, -0.5, -0.36), (0, -0.5, -0.43), 0.1, "kit_bronze", 12, r2=0.03)
    p.socket("light", (0, -0.5, -0.24))
    out.append(p)

    p = P("hr_tech_engine_node", "tech", "Ancient facility element: a Sealwright engine node, ceramic housing in bronze ribs, lens ring, conduit stubs", 0.015, atlas="2,2")
    p.cyl((0, 0, 0), (0, 0, 0.35), 1.25, "kit_ashlar", 24)
    p.cyl((0, 0, 0.35), (0, 0, 0.55), 1.05, "kit_bronze", 24)
    p.cyl((0, 0, 0.55), (0, 0, 2.6), 0.9, "kit_ceramic", 24)
    p.cyl((0, 0, 2.6), (0, 0, 2.8), 1.02, "kit_bronze", 24)
    p.cyl((0, 0, 2.8), (0, 0, 3.3), 0.92, "kit_ceramic", 24, r2=0.45)
    p.cyl((0, 0, 3.3), (0, 0, 3.42), 0.5, "kit_bronze", 20)
    p.cyl((0, 0, 3.42), (0, 0, 3.46), 0.3, "kit_glow", 16)
    for i in range(8):
        t = TAU * i / 8
        c, s = math.cos(t), math.sin(t)
        rot = Matrix.Rotation(t, 3, "Z")
        p.box(0.86, 1.02, -0.07, 0.07, 0.5, 2.7, "kit_bronze", rot, (0, 0, 0))
    p.band(0, 0, 0.9, 0.97, 0.0, TAU, "xy", 1.45, 1.75, "kit_bronze", 24)
    p.band(0, 0, 0.97, 0.985, 0.0, TAU, "xy", 1.56, 1.64, "kit_glow", 24)
    for t in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
        c, s = math.cos(t + 0.39), math.sin(t + 0.39)
        p.cyl((0.9 * c, 0.9 * s, 0.9), (1.5 * c, 1.5 * s, 0.9), 0.11, "kit_bronze", 12)
        p.cyl((1.25 * c, 1.25 * s, 0.9), (1.42 * c, 1.42 * s, 0.9), 0.17, "kit_ceramic", 14)
    out.append(p)

    p = P("hr_tech_iris_door", "tech", "Ancient facility element: a round bronze door in a ceramic collar, set in dressed stone, 4 m bay", 0.02, col="hull", atlas="2,2")
    # the stone bay with a round hole: left and right halves as outlines
    R = 1.55
    segs = 12
    for sx in (-1, 1):
        pts = [(sx * 2.0, 0.0), (sx * 2.0, 4.4), (0.0, 4.4), (0.0, 2.0 + R)]
        for i in range(1, segs):
            a = math.pi * 0.5 - math.pi * i / segs
            pts.append((sx * R * math.cos(a), 2.0 + R * math.sin(a)))
        pts += [(0.0, 2.0 - R), (0.0, 0.0)]
        p.extrude(pts if sx > 0 else list(reversed(pts)), "xz", -0.5, 0.0, "kit_ashlar")
    p.band(0, 2.0, R - 0.22, R + 0.12, 0.0, TAU, "xz", -0.62, -0.1, "kit_ceramic", 28)
    p.band(0, 2.0, R - 0.3, R - 0.2, 0.0, TAU, "xz", -0.56, -0.16, "kit_bronze", 28)
    # six leaves closed on a small lens
    for i in range(6):
        a0 = TAU * i / 6
        pts = [(0.14 * math.cos(a0 + 0.5), 2.0 + 0.14 * math.sin(a0 + 0.5))]
        for k in range(5):
            a = a0 + TAU / 6 * k / 4
            pts.append(((R - 0.28) * math.cos(a), 2.0 + (R - 0.28) * math.sin(a)))
        p.extrude(list(reversed(pts)), "xz", -0.36 - 0.02 * (i % 2), -0.28, "kit_bronze")
    p.cyl((0, -0.4, 2.0), (0, -0.44, 2.0), 0.16, "kit_glow", 14)
    p.cyl((0, -0.36, 2.0), (0, -0.42, 2.0), 0.24, "kit_bronze", 14)
    p.socket("a", (-2, 0, 0)); p.socket("b", (2, 0, 0))
    out.append(p)

    # ---- the fortress's own pieces
    p = P("hr_fort_pier", "fortress", "Buttress pier, 7 m: dressed stone with a conduit riser in its channel; covers the joint between two wall modules", 0.03, atlas="1,2")
    p.box(-0.8, 0.8, -1.05, 0.0, 0.0, 0.5, "kit_ashlar")
    for sx in (-1, 1):
        p.box(sx * 0.7, sx * 0.24, -0.9, 0.0, 0.5, 6.3, "kit_ashlar")
    p.box(-0.26, 0.26, -0.62, 0.0, 0.5, 6.3, "kit_wall")
    p.extrude([(0.0, 6.3), (-0.95, 6.3), (-0.95, 6.48), (-0.2, 7.0), (0.0, 7.0)], "yz", -0.76, 0.76, "kit_ashlar")
    p.box(-0.74, 0.74, -0.94, 0.0, 3.3, 3.48, "kit_bronze")
    p.cyl((0, -0.74, 0.5), (0, -0.74, 6.3), 0.085, "kit_bronze", 12)
    for z in (1.5, 4.6):
        p.cyl((0, -0.74, z - 0.16), (0, -0.74, z + 0.16), 0.14, "kit_ceramic", 14)
        for s in (-0.2, 0.2):
            p.cyl((0, -0.74, z + s - 0.035), (0, -0.74, z + s + 0.035), 0.16, "kit_bronze", 14)
    p.cyl((0, -0.92, 0.82), (0, -0.96, 0.82), 0.09, "kit_bronze", 12)      # the coin-sized lens at the foot
    p.cyl((0, -0.96, 0.82), (0, -0.975, 0.82), 0.05, "kit_glow", 10)
    out.append(p)

    p = P("hr_fort_gatehouse", "fortress", "Inner gate: 9 m block, 5.8 m round arch behind a bronze ring band, ceramic keystone lens, bronze eye over it, merlons", 0.035, col="parts", atlas="2,2")
    HW, SP = 2.9, 2.7
    D = 2.6
    p.extrude(arch_outline(HW, SP, HW, 4.5, 9.4), "xz", 0.0, -D, "kit_wall")
    # plinth, string course, parapet and merlons in dressed stone
    for sx in (-1, 1):
        p.box(sx * 4.62, sx * 3.25, -D - 0.12, 0.12, 0.0, 0.7, "kit_ashlar")
        p.box(sx * 4.62, sx * 3.95, -D - 0.1, 0.1, 0.7, 9.4, "kit_ashlar")       # quoins: the corner piers
    p.box(-4.7, 4.7, -D - 0.22, 0.22, 7.6, 7.95, "kit_ashlar")
    p.box(-4.7, 4.7, -D - 0.3, 0.3, 9.4, 9.75, "kit_ashlar")
    for i in range(6):
        x = -4.25 + i * 1.7
        for y in (-0.05, -D - 0.3 + 0.45):
            p.box(x - 0.5, x + 0.5, y - 0.4 + 0.3, y + 0.3, 9.75, 10.7, "kit_ashlar")
    # the arch: dressed voussoirs, and proud of them the bronze ring band that gives the Ring-Gate its name
    for y0, y1 in ((0.0, 0.14), (-D - 0.14, -D)):
        p.band(0, SP, HW, HW + 0.62, 0.0, math.pi, "xz", y0, y1, "kit_ashlar", 18)
        for sx in (-1, 1):
            p.box(sx * HW, sx * (HW + 0.62), y0, y1, 0.7, SP, "kit_ashlar")
    p.band(0, SP, HW + 0.62, HW + 0.86, -0.12, math.pi + 0.12, "xz", 0.0, 0.2, "kit_bronze", 22)
    p.band(0, SP, HW + 0.7, HW + 0.78, -0.1, math.pi + 0.1, "xz", 0.2, 0.225, "kit_ceramic", 22)
    p.extrude([(-0.42, SP + HW - 0.1), (0.42, SP + HW - 0.1), (0.6, SP + HW + 1.05), (-0.6, SP + HW + 1.05)], "xz", 0.0, 0.3, "kit_ceramic")
    p.cyl((0, 0.3, SP + HW + 0.5), (0, 0.33, SP + HW + 0.5), 0.2, "kit_bronze", 16)
    p.cyl((0, 0.33, SP + HW + 0.5), (0, 0.345, SP + HW + 0.5), 0.12, "kit_glow", 14)
    # the eye over the gate: a bronze ring round a ceramic disc, a thin second ring canted across it (the world's ring)
    p.cyl((0, 0.0, 8.55), (0, 0.1, 8.55), 0.62, "kit_ceramic", 28)
    p.band(0, 8.55, 0.62, 0.78, 0.0, TAU, "xz", 0.0, 0.16, "kit_bronze", 28)
    # the portcullis's grooves and the passage's soffit ribs
    for sx in (-1, 1):
        p.box(sx * HW - 0.06, sx * HW + 0.06, -0.62, -0.38, 0.0, SP, "kit_bronze")
    for y in (-0.9, -1.9):
        p.band(0, SP, HW - 0.12, HW, 0.0, math.pi, "xz", y - 0.12, y + 0.12, "kit_bronze", 18)
    p.colbox(-4.62, -HW, -D, 0.0, 0.0, 10.7)
    p.colbox(HW, 4.62, -D, 0.0, 0.0, 10.7)
    p.colbox(-HW, HW, -D, 0.0, SP + HW - 0.6, 10.7)
    p.socket("a", (-4.5, 0, 0)); p.socket("b", (4.5, 0, 0)); p.socket("gate", (0, -0.5, 0))
    out.append(p)

    for door in (False, True):
        p = P("hr_fort_vault_bay_door" if door else "hr_fort_vault_bay", "fortress",
              ("Passage bay with a side doorway (1.6 x 2.4 m) through its -Y wall, otherwise as hr_fort_vault_bay" if door else
               "Passage bay, 6 m: barrel vault 6 m clear on a plinth, dressed transverse arch with a bronze rib, conduit at the springing"), 0.03, col="parts", atlas="2,2")
        HW, SP, L = 3.0, 3.4, 6.0
        WO, TOP = 4.1, 7.5
        D0, D1, DH = 3.0, 4.6, 2.4
        # the shell as two halves (so the outline stays simple): wall, haunch and half the vault each
        segs = 10
        for sx in (-1, 1):
            for (x0, x1, foot) in (((0.0, D0, -1.0), (D0, D1, DH), (D1, L, -1.0)) if (door and sx < 0) else ((0.0, L, -1.0),)):
                pts = [(sx * WO, foot), (sx * WO, TOP), (0.0, TOP), (0.0, SP + HW)]
                for i in range(1, segs + 1):
                    a = math.pi * 0.5 - math.pi * 0.5 * i / segs
                    pts.append((sx * HW * math.cos(a), SP + HW * math.sin(a)))
                pts += [(sx * HW, foot)]
                p.extrude(pts if sx < 0 else list(reversed(pts)), "yz", x0, x1, "kit_wall")
                if foot < 0.0:
                    p.box(x0, x1, sx * HW, sx * (HW - 0.4), -1.0, 0.55, "kit_ashlar")
            p.box(0.0, L, sx * HW, sx * (HW - 0.12), SP - 0.3, SP, "kit_ashlar")       # impost course
        if door:
            for x in (D0, D1):
                p.box(x - 0.14, x + 0.14, -WO - 0.04, -HW + 0.44, -1.0, DH + 0.14, "kit_ashlar")
            p.box(D0 - 0.3, D1 + 0.3, -WO - 0.04, -HW + 0.16, DH, DH + 0.32, "kit_ashlar")
            p.box(D0, D1, -WO, -HW + 0.4, -1.0, 0.0, "kit_ashlar")
        # the transverse arch at the start of the bay: pilasters, dressed ring, bronze rib on its soffit
        for sx in (-1, 1):
            p.box(0.0, 0.7, sx * HW, sx * (HW - 0.3), 0.55, SP, "kit_ashlar")
        p.band(0, SP, HW - 0.3, HW, 0.0, math.pi, "yz", 0.0, 0.7, "kit_ashlar", 16)
        p.band(0, SP, HW - 0.38, HW - 0.3, 0.0, math.pi, "yz", 0.22, 0.48, "kit_bronze", 16)
        # conduit along one springing line, a murder hole in the crown
        for (x0, x1) in ((0.7, 3.2), (3.2, 6.0)):
            p.cyl((x0, -HW + 0.26, SP + 0.3), (x1, -HW + 0.26, SP + 0.3), 0.085, "kit_bronze", 10)
        p.cyl((3.04, -HW + 0.26, SP + 0.3), (3.36, -HW + 0.26, SP + 0.3), 0.14, "kit_ceramic", 12)
        p.box(3.3, 3.9, -0.3, 0.3, SP + HW - 0.04, SP + HW + 0.02, "kit_dark")
        p.box(3.24, 3.96, -0.36, 0.36, SP + HW - 0.1, SP + HW - 0.03, "kit_bronze")
        if door:
            p.colbox(0, D0, -WO, -HW + 0.4, -1.0, TOP)
            p.colbox(D1, L, -WO, -HW + 0.4, -1.0, TOP)
        else:
            p.colbox(0, L, -WO, -HW + 0.4, -1.0, TOP)
        p.colbox(0, L, HW - 0.4, WO, -1.0, TOP)
        p.colbox(0, L, -HW, HW, SP + HW - 0.5, TOP)
        p.socket("a", (0, 0, 0)); p.socket("b", (L, 0, 0))
        out.append(p)

    p = P("hr_fort_winch", "fortress", "Gate winch: bronze drum in a dressed-stone cradle, ceramic counterweight housing, capstan wheel", 0.015, atlas="2,2")
    for sx in (-1, 1):
        p.extrude([(-0.55, 0.0), (0.55, 0.0), (0.4, 1.25), (0.16, 1.7), (-0.16, 1.7), (-0.4, 1.25)], "yz", sx * 1.7 - 0.22, sx * 1.7 + 0.22, "kit_ashlar")
        p.cyl((sx * 1.44, 0, 1.4), (sx * 1.96, 0, 1.4), 0.2, "kit_bronze", 14)
    p.cyl((-1.46, 0, 1.4), (1.46, 0, 1.4), 0.62, "kit_bronze", 20)
    for x in (-1.44, -0.5, 0.5, 1.44):
        p.cyl((x - 0.05, 0, 1.4), (x + 0.05, 0, 1.4), 0.72, "kit_bronze", 20)
    # the wheel: rim, hub, six spokes with ceramic grips
    p.band(0, 1.4, 0.82, 0.92, 0.0, TAU, "yz", 2.1, 2.2, "kit_bronze", 20)
    p.cyl((1.96, 0, 1.4), (2.3, 0, 1.4), 0.14, "kit_bronze", 12)
    for i in range(6):
        t = TAU * i / 6
        p.cyl((2.15, 0.14 * math.cos(t), 1.4 + 0.14 * math.sin(t)), (2.15, 0.84 * math.cos(t), 1.4 + 0.84 * math.sin(t)), 0.035, "kit_bronze", 8)
        p.cyl((2.15, 0.92 * math.cos(t), 1.4 + 0.92 * math.sin(t)), (2.15, 1.12 * math.cos(t), 1.4 + 1.12 * math.sin(t)), 0.05, "kit_ceramic", 8)
    # the counterweight housing behind the drum
    p.box(-1.1, 1.1, 0.75, 1.5, 0.0, 2.3, "kit_ceramic")
    p.box(-1.18, 1.18, 0.7, 1.55, 2.3, 2.42, "kit_bronze")
    p.box(-1.18, 1.18, 0.7, 1.55, 0.0, 0.16, "kit_bronze")
    for x in (-0.6, 0.0, 0.6):
        p.box(x - 0.05, x + 0.05, 0.69, 0.75, 0.16, 2.3, "kit_bronze")
    p.box(-0.02, 0.02, 0.735, 0.75, 0.5, 1.9, "kit_glow")
    p.socket("chain", (0, 0, 2.02))
    out.append(p)

    # ---- the barbican's round towers (v2: the towered front the old barbican had)
    p = P("hr_fort_gate_tower", "fortress", "Round gate tower, 6.8 m across, 16 m: battered foot, loops, a bronze ring band, corbelled parapet with merlons; UV0 wraps round it (6 repeats)", 0.03, atlas="2,2")
    p.cyl((0, 0, 0.0), (0, 0, 3.0), 3.95, "kit_wall", 24, r2=3.4, caps=False)
    p.cyl((0, 0, 3.0), (0, 0, 13.6), 3.4, "kit_wall", 24, caps=False)
    p.band(0, 0, 3.3, 3.5, 0.0, TAU, "xy", 8.8, 9.1, "kit_bronze", 24)
    p.band(0, 0, 3.3, 3.62, 0.0, TAU, "xy", 13.3, 13.6, "kit_ashlar", 24)
    p.band(0, 0, 3.2, 3.8, 0.0, TAU, "xy", 13.6, 14.0, "kit_ashlar", 24)
    p.band(0, 0, 3.25, 3.75, 0.0, TAU, "xy", 14.0, 14.9, "kit_wall", 24)
    p.cyl((0, 0, 14.2), (0, 0, 14.25), 3.3, "kit_pave", 24)
    for i in range(8):
        rot = Matrix.Rotation(TAU * (i + 0.5) / 8, 3, "Z")
        p.box(3.22, 3.78, -0.7, 0.7, 14.9, 15.9, "kit_wall", rot, (0, 0, 0))
        p.box(3.2, 3.8, -0.74, 0.74, 15.9, 16.02, "kit_ashlar", rot, (0, 0, 0))
    for i, z in ((0.3, 5.6), (2.3, 6.4), (4.4, 5.6), (1.2, 10.8), (3.4, 11.2), (5.5, 10.8)):
        rot = Matrix.Rotation(i, 3, "Z")
        p.box(3.36, 3.43, -0.09, 0.09, z, z + 1.3, "kit_dark", rot, (0, 0, 0))
        p.box(3.38, 3.5, -0.24, 0.24, z - 0.12, z, "kit_ashlar", rot, (0, 0, 0))
    p.socket("roof", (0, 0, 14.25))
    out.append(p)

    p = P("hr_fort_tower_roof", "fortress", "Conical roof for the gate tower: copper sheet gone green, a ceramic finial; stands on the tower's `roof` socket", 0.02)
    p.cyl((0, 0, 0.9), (0, 0, 6.2), 4.0, "kit_bronze", 24, r2=0.12)
    p.cyl((0, 0, 0.0), (0, 0, 0.9), 3.1, "kit_wall", 24, caps=False)
    p.cyl((0, 0, 0.82), (0, 0, 0.9), 4.0, "kit_bronze", 24)
    p.cyl((0, 0, 6.1), (0, 0, 6.9), 0.14, "kit_ceramic", 10, r2=0.04)
    out.append(p)

    p = P("hr_fort_well", "fortress", "Well head: dressed ring 2.4 m, bronze cover with a ceramic boss", 0.025)
    p.band(0, 0, 0.92, 1.2, 0.0, TAU, "xy", 0.0, 0.85, "kit_ashlar", 20)
    p.band(0, 0, 0.86, 1.28, 0.0, TAU, "xy", 0.85, 1.0, "kit_ashlar", 20)
    p.cyl((0, 0, 0.9), (0, 0, 0.96), 0.9, "kit_bronze", 20)
    p.cyl((0, 0, 0.96), (0, 0, 1.06), 0.3, "kit_ceramic", 16, r2=0.2)
    for i in range(4):
        rot = Matrix.Rotation(TAU * i / 4 + 0.4, 3, "Z")
        p.box(0.2, 0.9, -0.04, 0.04, 0.955, 0.99, "kit_bronze", rot, (0, 0, 0))
    out.append(p)

    # ---- the Ring: one of the forty standing stones (drawn at 10 m here; the far ring scales it)
    p = P("hr_ring_standing_stone", "citadel", "Standing stone of the Ring, 10 m unit: dressed pale monolith, inlaid bronze seam, coin lens at the foot", 0.04, atlas="1,2")
    bm = p.bm
    def taper(z0, z1, w0, d0, w1, d1, mat):
        vs = p.box(-0.5, 0.5, -0.5, 0.5, z0, z1, mat)
        for v in vs:
            top = v.co.z > (z0 + z1) * 0.5
            v.co.x *= (w1 if top else w0)
            v.co.y *= (d1 if top else d0)
    taper(0.0, 0.5, 3.1, 2.1, 3.0, 2.0, "kit_marble")
    taper(0.5, 9.2, 2.8, 1.8, 2.05, 1.25, "kit_marble")
    taper(9.2, 10.0, 2.05, 1.25, 1.5, 0.8, "kit_marble")
    for sy in (-1, 1):
        vs = p.box(-0.035, 0.035, sy * 0.9 - 0.015, sy * 0.9 + 0.015, 0.6, 9.15, "kit_bronze")
        for v in vs:
            if v.co.z > 5.0:
                v.co.y = sy * (0.625 + 0.012 * (1 if abs(v.co.y) > 0.9 else -1))
        p.cyl((0, sy * 1.03, 0.28), (0, sy * 1.07, 0.28), 0.1, "kit_bronze", 12)
    out.append(p)

    # ---- the pale citadel (proof of breadth: the same grid, pivots, materials and export)
    p = P("hr_cit_column", "citadel", "Citadel column, 6 m: white marble shaft with twelve flutes, bronze base ring and collar", 0.012, atlas="1,2")
    p.box(-0.6, 0.6, -0.6, 0.6, 0.0, 0.3, "kit_marble")
    p.cyl((0, 0, 0.3), (0, 0, 0.42), 0.52, "kit_bronze", 24)
    r = bmesh.ops.create_cone(p.bm, cap_ends=True, segments=24, radius1=0.42, radius2=0.36, depth=4.9)
    for v in r["verts"]:
        a = math.atan2(v.co.y, v.co.x)
        k = 1.0 - 0.07 * (0.5 + 0.5 * math.cos(a * 12))
        v.co.x *= k; v.co.y *= k
    bmesh.ops.translate(p.bm, vec=(0, 0, 0.42 + 2.45), verts=r["verts"])
    p._tag({f for v in r["verts"] for f in v.link_faces}, "kit_marble")
    p.cyl((0, 0, 5.32), (0, 0, 5.42), 0.42, "kit_bronze", 24)
    p.cyl((0, 0, 5.42), (0, 0, 5.75), 0.4, "kit_marble", 24, r2=0.62)
    p.box(-0.68, 0.68, -0.68, 0.68, 5.75, 6.0, "kit_marble")
    out.append(p)

    p = P("hr_cit_arch_bay", "citadel", "Citadel arcade bay, 6 m: marble wall with a tall round arch, bronze inlay band, ceramic roundels", 0.02, col="parts", atlas="2,2")
    HW, SP = 1.9, 4.4
    p.extrude(arch_outline(HW, SP, HW, 3.0, 8.0, 16), "xz", 0.0, -0.9, "kit_marble")
    for y0, y1 in ((0.0, 0.1), (-1.0, -0.9)):
        p.band(0, SP, HW, HW + 0.34, 0.0, math.pi, "xz", y0, y1, "kit_marble", 18)
        p.band(0, SP, HW + 0.34, HW + 0.42, 0.0, math.pi, "xz", y0 + 0.0, y1 + (0.03 if y0 == 0.0 else -0.03), "kit_bronze", 18)
        for sx in (-1, 1):
            p.box(sx * HW, sx * (HW + 0.34), y0, y1, 0.0, SP, "kit_marble")
            p.cyl((sx * 2.45, y0 if y0 < 0 else 0.0, 6.9), (sx * 2.45, (y1 if y0 < 0 else 0.07), 6.9), 0.3, "kit_ceramic", 18)
    p.box(-3.0, 3.0, -1.05, 0.15, 0.0, 0.45, "kit_marble")
    p.box(-3.0, 3.0, -1.02, 0.12, 7.55, 7.7, "kit_bronze")
    p.box(-3.0, 3.0, -1.1, 0.2, 7.7, 8.0, "kit_marble")
    p.colbox(-3.0, -HW, -0.9, 0.0, 0.0, 8.0)
    p.colbox(HW, 3.0, -0.9, 0.0, 0.0, 8.0)
    p.colbox(-HW, HW, -0.9, 0.0, SP + HW - 0.5, 8.0)
    p.socket("a", (-3, 0, 0)); p.socket("b", (3, 0, 0))
    out.append(p)

    p = P("hr_cit_spire", "citadel", "Citadel spire, 18 m: stepped marble tiers, bronze collars, a ceramic finial with a lens", 0.03, atlas="1,2")
    z, w = 0.0, 2.2
    for i in range(5):
        h = 4.6 - i * 0.55
        w2 = w * 0.74
        vs = p.box(-0.5, 0.5, -0.5, 0.5, z, z + h, "kit_marble")
        for v in vs:
            k = w2 * 1.08 if v.co.z > z + h * 0.5 else w
            v.co.x *= k; v.co.y *= k
        p.box(-w2 * 0.6, w2 * 0.6, -w2 * 0.6, w2 * 0.6, z + h - 0.16, z + h, "kit_bronze")
        z += h
        w = w2
    p.cyl((0, 0, z), (0, 0, z + 1.6), w * 0.5, "kit_ceramic", 12, r2=0.03)
    p.cyl((0, 0, z + 0.5), (0, 0, z + 0.58), 0.14, "kit_glow", 10)
    out.append(p)

    p = P("hr_cit_stair_6m", "citadel", "Citadel stair, 6 m wide, 2 m rise in twelve treads, marble with bronze nosing strips", 0.01, col="hull", atlas="2,1")
    for i in range(12):
        p.box(-3.0, 3.0, -(i + 1) * 0.36, -i * 0.36 + 0.0, 0.0, 2.0 - i * (2.0 / 12), "kit_marble")
        if i % 3 == 0:
            zt = 2.0 - i * (2.0 / 12)
            p.box(-3.0, 3.0, -(i + 1) * 0.36 - 0.004, -(i + 1) * 0.36 + 0.05, zt - 0.03, zt + 0.004, "kit_bronze")
    for sx in (-1, 1):
        p.extrude([(0.0, 0.0), (0.0, 2.5), (-0.5, 2.5), (-4.32, 0.5), (-4.32, 0.0)], "yz", sx * 3.0 - 0.2, sx * 3.0 + 0.2, "kit_marble")
    p.socket("foot", (0, -4.32, 0)); p.socket("head", (0, 0, 2.0))
    out.append(p)
    return out


# ---------------------------------------------------------------- UVs and the scene
def trim_uv(bm):
    """(v4) The trim sheet: every narrow dressed face (kit_ashlar, up to 0.62 m across, at least half as long again,
    both its long edges real edges of the piece: not a facet of a round shaft, not a strip of a larger flat face) is
    laid on the band of its width, along U in metres, and takes the slot kit_hrtrim. What is left of the ashlar (broad
    faces) stays box-mapped. Returns how many faces were laid."""
    uvl = bm.loops.layers.uv.get("UVMap_00") or bm.loops.layers.uv.new("UVMap_00")
    ash, tr = MAT_ORDER.index("kit_ashlar"), MAT_ORDER.index("kit_hrtrim")
    count = 0
    for f in bm.faces:
        if f.material_index != ash or len(f.verts) != 4:
            continue
        es = sorted(f.edges, key=lambda e: -e.calc_length())
        long_e = es[:2]
        axis = (long_e[0].verts[1].co - long_e[0].verts[0].co)
        if axis.length < 1e-4:
            continue
        axis.normalize()
        # (a canonical way along: up, else along +X, else +Y, so neighbouring bands run the same way)
        k = max(range(3), key=lambda i: abs(axis[i]))
        if axis[k] < 0:
            axis = -axis
        side = f.normal.cross(axis)
        if side.length < 1e-4:
            continue
        side.normalize()
        if abs(side.z) > 0.5 and side.z < 0:
            side = -side
        us = [v.co.dot(axis) for v in f.verts]
        ss = [v.co.dot(side) for v in f.verts]
        L, h = max(us) - min(us), max(ss) - min(ss)
        if h > 0.62 or h < 0.04 or L < h * 1.5 or L < 0.4:
            continue
        if any(len(e.link_faces) == 2 and e.calc_face_angle(0.0) < math.radians(35) for e in long_e):
            continue
        band = "slab" if abs(f.normal.z) > 0.75 else ("fillet" if h <= 0.16 else ("string" if h <= 0.34 else "cornice"))
        v0, v1 = TRIM[band]
        pad = 1.5 / 512.0
        s0 = min(ss)
        for lp in f.loops:
            lp[uvl].uv = (lp.vert.co.dot(axis) / TRIM_U, v0 + pad + (lp.vert.co.dot(side) - s0) / h * (v1 - v0 - 2 * pad))
        f.material_index = tr
        count += 1
    return count


def box_uv(me):
    """UV0: each face mapped flat along its dominant axis, in metres over the material's tile size."""
    uv = me.uv_layers.new(name="UVMap_00") if "UVMap_00" not in me.uv_layers else me.uv_layers["UVMap_00"]
    tiles = [LIB.get(m.name, {}).get("tile_m", 1.5) or 1.5 if m else 1.5 for m in me.materials]
    for poly in me.polygons:
        if me.materials[poly.material_index] and me.materials[poly.material_index].name == "kit_hrtrim":
            continue          # (laid on the trim sheet by trim_uv)
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        t = tiles[poly.material_index] if poly.material_index < len(tiles) else 1.5
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            u, v = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]
            uv.data[li].uv = (u / t, v / t)
    if me.name.startswith("hr_fort_gate_tower") or me.name.startswith("hr_fort_tower_roof"):
        # a round tower: its upright faces wrapped round the axis instead (six repeats: no seam), up it in metres
        for poly in me.polygons:
            if abs(poly.normal.z) > 0.75 or MAT_ORDER.index(me.materials[poly.material_index].name) not in (MAT_ORDER.index("kit_wall"), MAT_ORDER.index("kit_bronze")):
                continue
            c = poly.center
            if math.hypot(c.x, c.y) < 2.0 and me.name.startswith("hr_fort_gate_tower"):
                continue
            a0 = math.atan2(c.y, c.x)
            for li in poly.loop_indices:
                co = me.vertices[me.loops[li].vertex_index].co
                a = math.atan2(co.y, co.x)
                if math.hypot(co.x, co.y) < 0.2:
                    a = a0
                while a - a0 > math.pi: a -= TAU
                while a0 - a > math.pi: a += TAU
                t = 3.3 if me.materials[poly.material_index].name == "kit_wall" else 1.5
                uv.data[li].uv = (a / TAU * (6.0 if t > 2 else 14.0), (co.z if t > 2 else math.hypot(co.x, co.y) + co.z) / t)


def main():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"
    sc.unit_settings.scale_length = 1.0
    sc.tool_settings.use_snap = True
    sc.tool_settings.snap_elements = {"INCREMENT"}
    sc.tool_settings.use_snap_grid_absolute = True
    mats = {n: material(n) for n in MAT_ORDER}
    kit = bpy.data.collections.new("kit")
    sc.collection.children.link(kit)
    x = 0.0
    for p in pieces():
        bm = p.bm
        # (no welding across the piece: every box, pipe and outline stays its own closed solid, so normals are sure)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        # smooth shading, broken at every real edge (over 35 degrees); the bevel then rounds those edges
        for f in bm.faces:
            f.smooth = True
        for e in bm.edges:
            if len(e.link_faces) == 2 and e.calc_face_angle(0.0) > math.radians(35):
                e.smooth = False
        bm.normal_update()
        ntrim = trim_uv(bm)
        me = bpy.data.meshes.new(p.name)
        used = sorted({f.material_index for f in bm.faces})
        remap = {old: new for new, old in enumerate(used)}
        for f in bm.faces:
            f.material_index = remap[f.material_index]
        bm.to_mesh(me)
        bm.free()
        for old in used:
            me.materials.append(mats[MAT_ORDER[old]])
        box_uv(me)
        ob = bpy.data.objects.new(p.name, me)
        kit.objects.link(ob)
        ob["env"], ob["what"], ob["col"], ob["atlas"] = p.env, p.what, p.col, p.atlas
        b = ob.modifiers.new("Bevel", "BEVEL")
        b.width, b.segments, b.limit_method, b.angle_limit, b.harden_normals = p.bevel, 1, "ANGLE", math.radians(40), True
        w = ob.modifiers.new("WeightedNormal", "WEIGHTED_NORMAL")
        w.keep_sharp = True
        for nm, at in p.sockets.items():
            e = bpy.data.objects.new("%s_socket_%s" % (p.name, nm), None)
            e.empty_display_size = 0.3
            e.location = at
            e.parent = ob
            kit.objects.link(e)
        for i, c in enumerate(p.cols):
            cm = bpy.data.meshes.new("%s_col%d" % (p.name, i))
            cb = bmesh.new()
            r = bmesh.ops.create_cube(cb, size=1.0)
            bmesh.ops.scale(cb, vec=(c[1] - c[0], c[3] - c[2], c[5] - c[4]), verts=r["verts"])
            bmesh.ops.translate(cb, vec=((c[0] + c[1]) * 0.5, (c[2] + c[3]) * 0.5, (c[4] + c[5]) * 0.5), verts=r["verts"])
            cb.to_mesh(cm)
            cb.free()
            co = bpy.data.objects.new("%s_col%d" % (p.name, i), cm)
            co.display_type = "WIRE"
            co.parent = ob
            kit.objects.link(co)
        # laid out on the 1 m grid for editing; the exporter ignores where a piece stands
        dims = ob.dimensions
        ob.location = (round(x + dims.x * 0.5 + 1.0), 0, 0)
        x = ob.location.x + dims.x * 0.5 + 1.0
        print("BUILT %-26s %5d faces (%d on the trim sheet)  %.2f x %.2f x %.2f m" % (p.name, len(me.polygons), ntrim, dims.x, dims.y, dims.z))
    os.makedirs(os.path.dirname(BLEND), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True, relative_remap=True)
    print("saved", BLEND, os.path.getsize(BLEND))


main()
