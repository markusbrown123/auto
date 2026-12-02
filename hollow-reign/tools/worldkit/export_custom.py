"""World Builder, step 4 (Blender, headless): our own pieces, from their editable source to Godot-ready GLBs.

  blender -b art/world_kit/hr_kit_custom.blend --python tools/worldkit/export_custom.py -- [--no-bake] [--thumbs] [--unreal DIR]

Every mesh object in the collection "kit" that is not a `<piece>_colN` proxy is a piece. The .blend is not saved. For each:
  * modifiers applied, triangulated, placed at the origin (where it stands in the .blend does not matter);
  * UV0 as authored (box-mapped tiling); UV1 "UVMap_01" unwrapped here into the piece's cells of the shared 8 x 8 atlas;
  * the atlas baked (1024): R rain leaks down upright faces, G dirt in recesses and at the foot,
    B moss or verdigris on what faces up, and the ambient occlusion: art/world_src/work/custom_mask.png and custom_ao.png,
    merged into assets/world/kit/tex/kit_custom_mask_1k.png by tools/worldkit/build_textures.py;
  * collision: `col` = "hull" (one convex hull), "parts" (its `<piece>_colN` box children), "none";
    written as `<piece>_colN-convcolonly` (Godot's import suffix); `--unreal` writes UCX_ names and LOD0..2 in FBX;
  * sockets: its empty children, kept as nodes.
Writes assets/world/kit/meshes/<piece>.glb, art/world_kit/custom_pieces.json, and with --thumbs art/world_kit/thumbs/.
"""
import bpy, bmesh, sys, os, json, math, re
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "world", "kit", "meshes")
WORK = os.path.join(ROOT, "art", "world_src", "work")
INFO = os.path.join(ROOT, "art", "world_kit", "custom_pieces.json")
THUMBS = os.path.join(ROOT, "art", "world_kit", "thumbs")
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
UNREAL = argv[argv.index("--unreal") + 1] if "--unreal" in argv else ""
CELLS = 8


def evaluated(o, bevel=True, decimate=0.0):
    hidden = []
    for md in o.modifiers:
        if md.type == "BEVEL" and not bevel:
            md.show_viewport = False
            hidden.append(md)
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    for md in hidden:
        md.show_viewport = True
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
        n.data = bpy.data.meshes.new_from_object(n.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
        n.modifiers.clear()
    return n


def unwrap(n, cell):
    """UV1: an automatic unwrap of the whole piece, fitted into its cells (x, y, w, h) of the atlas."""
    me = n.data
    uv = me.uv_layers.new(name="UVMap_01")
    me.uv_layers.active = uv
    bpy.ops.object.select_all(action="DESELECT")
    n.select_set(True)
    bpy.context.view_layer.objects.active = n
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.012, area_weight=0.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    x, y, w, h = cell
    pad = 0.006
    uv = me.uv_layers["UVMap_01"]      # (the layer's data moved when edit mode was left)
    for d in uv.data:
        d.uv = ((x + pad + d.uv[0] * (w - 2 * pad)) / CELLS, (y + pad + d.uv[1] * (h - 2 * pad)) / CELLS)
    me.uv_layers.active = me.uv_layers["UVMap_00"]
    me.uv_layers["UVMap_00"].active_render = True


def pack(pieces):
    """Shelf packing of each piece's `atlas` cells ("w,h") into the 8 x 8 grid, in name order."""
    grid = [[False] * CELLS for _ in range(CELLS)]
    out = {}
    for o in pieces:
        w, h = [int(v) for v in str(o.get("atlas", "1,1")).split(",")]
        done = False
        for y in range(CELLS - h + 1):
            for x in range(CELLS - w + 1):
                if all(not grid[y + j][x + i] for j in range(h) for i in range(w)):
                    for j in range(h):
                        for i in range(w):
                            grid[y + j][x + i] = True
                    out[o.name] = (x, y, w, h)
                    done = True
                    break
            if done:
                break
        if not done:
            raise RuntimeError("the UV1 atlas is full: " + o.name)
    return out


def bake_material(img):
    m = bpy.data.materials.new("wk_bake")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(em.outputs[0], out.inputs[0])
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    sepn = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(geo.outputs["Normal"], sepn.inputs[0])
    sepp = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(geo.outputs["Position"], sepp.inputs[0])
    def math_(op, a, b=None, clamp=True):
        n = nt.nodes.new("ShaderNodeMath")
        n.operation = op
        n.use_clamp = clamp
        for i, v in enumerate((a, b)):
            if v is None:
                continue
            if isinstance(v, (int, float)):
                n.inputs[i].default_value = v
            else:
                nt.links.new(v, n.inputs[i])
        return n.outputs[0]
    def noise(scale, stretch, detail=3.0):
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (scale, scale, scale * stretch)
        nt.links.new(geo.outputs["Position"], mp.inputs[0])
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = 1.0
        n.inputs["Detail"].default_value = detail
        nt.links.new(mp.outputs[0], n.inputs["Vector"])
        return n.outputs["Fac"]
    upright = math_("SUBTRACT", 1.0, math_("ABSOLUTE", sepn.outputs["Z"]))
    up = math_("MAXIMUM", sepn.outputs["Z"], 0.0)
    # R: rain leaks, thin streaks down upright faces
    streak = math_("MULTIPLY", math_("SUBTRACT", noise(7.0, 0.06), 0.47), 9.0)
    r = math_("MULTIPLY", math_("MULTIPLY", streak, upright), math_("MULTIPLY", math_("SUBTRACT", noise(1.3, 1.0), 0.3), 2.2))
    # G: dirt where the occlusion is, and a band at the foot
    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.inputs["Distance"].default_value = 0.45
    ao.samples = 4
    foot = math_("MULTIPLY", math_("SUBTRACT", 0.55, sepp.outputs["Z"]), 1.1)
    g = math_("ADD", math_("MULTIPLY", math_("SUBTRACT", 1.0, ao.outputs["AO"]), 1.6), math_("MULTIPLY", foot, noise(2.5, 1.0)))
    # B: moss or verdigris on what faces up, broken up
    b = math_("MULTIPLY", math_("MULTIPLY", up, up), math_("MULTIPLY", math_("SUBTRACT", noise(2.2, 1.0, 5.0), 0.42), 5.0))
    comb = nt.nodes.new("ShaderNodeCombineColor")
    nt.links.new(r, comb.inputs[0]); nt.links.new(g, comb.inputs[1]); nt.links.new(b, comb.inputs[2])
    nt.links.new(comb.outputs[0], em.inputs[0])
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = img
    nt.nodes.active = t
    return m, t


def bake(exports):
    os.makedirs(WORK, exist_ok=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 12
    sc.render.bake.margin = 4
    sc.render.bake.use_clear = False
    if sc.world is None:
        sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = 1.6
    imgs = {}
    for nm in ("custom_mask", "custom_ao"):
        im = bpy.data.images.new(nm, 1024, 1024, alpha=False)
        im.generated_color = (0, 0, 0, 1) if nm == "custom_mask" else (1, 1, 1, 1)
        im.colorspace_settings.name = "Non-Color"
        imgs[nm] = im
    mat, node = bake_material(imgs["custom_mask"])
    bpy.ops.mesh.primitive_plane_add(size=3000, location=(600, 0, -0.01))
    plane = bpy.context.active_object
    dups = []
    for i, n in enumerate(exports):
        d = n.copy()
        d.data = n.data.copy()
        d.data.materials.clear()
        d.data.materials.append(mat)
        for poly in d.data.polygons:
            poly.material_index = 0
        d.location = (i * 60.0, 0, 0)
        bpy.context.scene.collection.objects.link(d)
        d.data.uv_layers.active = d.data.uv_layers["UVMap_01"]
        d.data.uv_layers["UVMap_01"].active_render = True
        dups.append(d)
        n.hide_render = True
    for kind, nm in (("EMIT", "custom_mask"), ("AO", "custom_ao")):
        node.image = imgs[nm]
        for d in dups:
            bpy.ops.object.select_all(action="DESELECT")
            d.select_set(True)
            bpy.context.view_layer.objects.active = d
            bpy.ops.object.bake(type=kind)
            print("BAKE", kind, d.name, flush=True)
        imgs[nm].filepath_raw = os.path.join(WORK, nm + ".png")
        imgs[nm].file_format = "PNG"
        imgs[nm].save()
        print("BAKED", nm)
    for d in dups:
        bpy.data.objects.remove(d)
    bpy.data.objects.remove(plane)
    for n in exports:
        n.hide_render = False


def hull(name, me):
    bm = bmesh.new()
    for v in me.vertices:
        bm.verts.new(v.co)
    bmesh.ops.convex_hull(bm, input=bm.verts[:])
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    m = bpy.data.meshes.new(name)
    bm.to_mesh(m)
    bm.free()
    ob = bpy.data.objects.new(name, m)
    bpy.context.scene.collection.objects.link(ob)
    if len(m.polygons) > 48:
        md = ob.modifiers.new("d", "DECIMATE")
        md.ratio = 48.0 / len(m.polygons)
        dg = bpy.context.evaluated_depsgraph_get()
        ob.data = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
    return ob


def thumbs(exports):
    os.makedirs(THUMBS, exist_ok=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 24
    sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 480, 360
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 85
    sc.world = bpy.data.worlds.new("thumb")
    sc.world.use_nodes = True
    bg = sc.world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.5, 0.6, 0.8, 1)
    bg.inputs[1].default_value = 1.2
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3.5
    sun.rotation_euler = (math.radians(52), 0, math.radians(-35))
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.lens = 35
    sc.collection.objects.link(cam)
    sc.camera = cam
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.hide_render = True
    for n in exports:
        n.hide_render = False
        bb = [Vector(c) for c in n.bound_box]
        c = sum(bb, Vector()) / 8
        r = max((b - c).length for b in bb)
        p = c + Vector((-0.62 * r * 2.2, -0.78 * r * 2.2, r * 0.75))
        cam.location = p
        cam.rotation_euler = (c - p).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(THUMBS, n.name + ".jpg")
        bpy.ops.render.render(write_still=True)
        n.hide_render = True


def main():
    kit = bpy.data.collections["kit"]
    srcs = sorted([o for o in kit.objects if o.type == "MESH" and not re.search(r"_col\d+$", o.name)], key=lambda o: o.name)
    cells = pack(srcs)
    exports, info = [], {}
    for o in srcs:
        n = evaluated(o)
        n.name = o.name + "__x"
        n.data.name = o.name
        unwrap(n, cells[o.name])
        exports.append(n)
    if "--no-bake" not in argv:
        bake(exports)
    os.makedirs(OUT, exist_ok=True)
    for o, n in zip(srcs, exports):
        piece = o.name
        o.name = piece + "__src"
        n.name = piece
        extra = []
        mode = str(o.get("col", "hull"))
        if mode == "hull":
            extra.append(hull("%s_col0-convcolonly" % piece, n.data))
        elif mode == "parts":
            for i, c in enumerate(sorted([c for c in o.children if c.type == "MESH"], key=lambda c: c.name)):
                d = bpy.data.objects.new("%s_col%d-convcolonly" % (piece, i), c.data.copy())
                bpy.context.scene.collection.objects.link(d)
                extra.append(d)
        ncol = len(extra)
        socks = {}
        for c in o.children:
            if c.type == "EMPTY":
                e = bpy.data.objects.new(c.name, None)
                e.location = c.location
                bpy.context.scene.collection.objects.link(e)
                extra.append(e)
                socks[c.name.rsplit("_socket_", 1)[1]] = [round(v, 3) for v in c.location]
        bpy.ops.object.select_all(action="DESELECT")
        for x in [n] + extra:
            x.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, piece + ".glb"), export_format="GLB", use_selection=True,
                                  export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False,
                                  export_normals=True, export_texcoords=True, export_animations=False, export_extras=False)
        l1 = evaluated(o, bevel=False)
        l2 = evaluated(o, bevel=False, decimate=0.5)
        vs = [v.co for v in n.data.vertices]
        mn = [round(min(v[i] for v in vs), 3) for i in range(3)]
        mx = [round(max(v[i] for v in vs), 3) for i in range(3)]
        info[piece] = {"env": o.get("env", ""), "what": o.get("what", ""), "tris": len(n.data.polygons), "lod1": len(l1.data.polygons), "lod2": len(l2.data.polygons),
                       "min": mn, "max": mx, "collision": ncol, "sockets": socks, "materials": [m.name for m in n.data.materials if m], "atlas": list(cells[piece])}
        if UNREAL:
            os.makedirs(UNREAL, exist_ok=True)
            grp = bpy.data.objects.new(piece + "_grp", None)
            grp["fbx_type"] = "LodGroup"
            bpy.context.scene.collection.objects.link(grp)
            n.name, l1.name, l2.name = piece + "_LOD0", piece + "_LOD1", piece + "_LOD2"
            for x in (n, l1, l2):
                x.parent = grp
            k = 0
            for x in extra:
                if x.type == "MESH":
                    x.name = "UCX_%s_%02d" % (piece, k)
                    k += 1
            bpy.ops.object.select_all(action="DESELECT")
            for x in [grp, n, l1, l2] + extra:
                x.select_set(True)
            bpy.ops.export_scene.fbx(filepath=os.path.join(UNREAL, "SM_" + piece + ".fbx"), use_selection=True, axis_forward="-Y", axis_up="Z",
                                     global_scale=1.0, apply_unit_scale=True, mesh_smooth_type="FACE", use_custom_props=True, bake_anim=False)
            n.parent = None
            bpy.data.objects.remove(grp)
            n.name = piece
        for x in [l1, l2] + extra:
            bpy.data.objects.remove(x)
        print("PIECE %-26s tris %5d / %5d / %5d  col %d  sockets %d" % (piece, info[piece]["tris"], info[piece]["lod1"], info[piece]["lod2"], ncol, len(socks)))
    json.dump(info, open(INFO, "w"), indent=1, sort_keys=True)
    if "--thumbs" in argv:
        for o in srcs:
            o.hide_render = True
        thumbs(exports)


main()
