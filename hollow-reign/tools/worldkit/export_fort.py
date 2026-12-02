"""World Builder, step 1 (Blender, headless): Poly Haven "Modular Fort 01" (CC0) -> one GLB per modular piece.

  blender -b art/world_src/polyhaven/modular_fort_01/modular_fort_01_4k.blend --python tools/worldkit/export_fort.py -- \
      [--bake-ao] [--unreal DIR] [--only NAME]

The untouched source is opened read-only and never saved. For each of the 22 pieces:
  * modifiers applied (bevels, weighted normals), triangulated;
  * rescaled to the kit's metric grid (docs/WORLD_BUILDER.md): a full straight is exactly 12.000 m, a half 6.000 m;
  * the authors' pivot kept (the start of the piece at ground level, on the snap line), so pieces butt end to end;
  * material slots renamed to the kit's library names (kit_wall, kit_trim, kit_plaster); no textures in the GLB;
  * UV0 = the tiling maps, UV1 = the kit's unique atlas (mask: leaks, stains, moss; alpha: baked occlusion);
  * convex collision proxies `<piece>_colN-convcolonly` (Godot's import suffix; `--unreal` writes them as UCX_);
  * sockets `<piece>_socket_a/_b` (empties) at the two ends of a straight run.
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


def main():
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
        json.dump(info, open(INFO, "w"), indent=1, sort_keys=True)


main()
