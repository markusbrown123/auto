"""World Builder (Blender, headless): a Poly Haven scanned rock or cliff (CC0) -> a mobile piece with explicit LODs.

  blender -b art/world_src/polyhaven/<asset>/<asset>_4k.blend --python tools/worldkit/export_rocks.py -- <name> <tris> <atlas> <cell>

The whole list is in tools/worldkit/rocks.json (tools/worldkit/build_rocks.sh runs it). The scan keeps its own unwrap,
squeezed into one cell of a 2 x 2 atlas (`atlas`: kit_rocks_a or kit_rocks_b; `cell` 0..3, left to right, top row
first): four scans share one 1K set of maps (tools/worldkit/build_textures.py), so four different rocks cost the texture
memory of one. The mesh is decimated to `tris` (LOD0), a third of it (LOD1) and a tenth (LOD2); all three are in the GLB
as <name>, <name>_lod1, <name>_lod2 (src/world/world_kit.gd swaps them by distance; `--unreal` users take the same three
as a LodGroup). It stands on the ground with its pivot under the middle of its foot and has one convex collision proxy.
Writes assets/world/kit/meshes/<name>.glb and art/world_kit/rock_<name>.json. The source file is not saved.
"""
import bpy, bmesh, sys, os, json
from mathutils import Vector, Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
argv = sys.argv[sys.argv.index("--") + 1:]
name, want, atlas, cell = argv[0], int(argv[1]), argv[2], int(argv[3])
src = max([o for o in bpy.data.objects if o.type == "MESH"], key=lambda o: len(o.data.polygons))
dg = bpy.context.evaluated_depsgraph_get()
me = bpy.data.meshes.new_from_object(src.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
me.transform(src.matrix_world)
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
full = len(me.polygons)
vs = [v.co for v in me.vertices]
mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
me.transform(Matrix.Translation((-(mn.x + mx.x) * 0.5, -(mn.y + mx.y) * 0.5, -mn.z)))
# the scan's unwrap into its cell of the atlas (a little inside the cell: the mipmaps of neighbours do not bleed in)
uv = me.uv_layers[0]
us = [d.uv[0] for d in uv.data]; vv = [d.uv[1] for d in uv.data]
if min(us) < -0.001 or max(us) > 1.001 or min(vv) < -0.001 or max(vv) > 1.001:
    print("ROCK WARNING: UVs outside 0..1", name, min(us), max(us), min(vv), max(vv))
cx, cy = cell % 2, 1 - cell // 2
for d in uv.data:
    d.uv = ((min(max(d.uv[0], 0.0), 1.0) * 0.98 + 0.01 + cx) * 0.5, (min(max(d.uv[1], 0.0), 1.0) * 0.98 + 0.01 + cy) * 0.5)
mat = bpy.data.materials.new(atlas)
me.materials.clear(); me.materials.append(mat)
base = bpy.data.objects.new(name + "_src", me)
bpy.context.scene.collection.objects.link(base)
out, objs = {}, []
for tag, t, suffix in (("tris", want, ""), ("lod1", want // 3, "_lod1"), ("lod2", want // 10, "_lod2")):
    md = base.modifiers.new("d", "DECIMATE")
    md.ratio = min(1.0, t / full)
    dg = bpy.context.evaluated_depsgraph_get()
    m2 = bpy.data.meshes.new_from_object(base.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    base.modifiers.clear()
    for p in m2.polygons:
        p.material_index = 0
        p.use_smooth = True
    m2.name = name + suffix
    o = bpy.data.objects.new(name + suffix, m2)
    bpy.context.scene.collection.objects.link(o)
    objs.append(o)
    out[tag] = len(m2.polygons)
hb = bmesh.new()
for v in objs[2].data.vertices:
    hb.verts.new(v.co)
bmesh.ops.convex_hull(hb, input=hb.verts[:])
bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context="VERTS")
hm = bpy.data.meshes.new(name + "_col")
hb.to_mesh(hm); hb.free()
h = bpy.data.objects.new(name + "_col0-convcolonly", hm)
bpy.context.scene.collection.objects.link(h)
md = h.modifiers.new("d", "DECIMATE"); md.ratio = min(1.0, 60.0 / max(len(hm.polygons), 1))
dg = bpy.context.evaluated_depsgraph_get()
h.data = bpy.data.meshes.new_from_object(h.evaluated_get(dg)); h.modifiers.clear()
bpy.ops.object.select_all(action="DESELECT")
for o in objs + [h]:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, "assets", "world", "kit", "meshes", name + ".glb"), export_format="GLB", use_selection=True,
                          export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False, export_animations=False)
half = Vector(((mx.x - mn.x) * 0.5, (mx.y - mn.y) * 0.5, 0))
out.update({"source": src.name, "source_tris": full, "min": [round(-half.x, 3), round(-half.y, 3), 0.0],
            "max": [round(half.x, 3), round(half.y, 3), round(mx.z - mn.z, 3)], "collision": 1, "materials": [atlas], "atlas_cell": cell,
            "env": "fortress, forest, underground",
            "what": "Scanned %s (Poly Haven %s), decimated, explicit LODs" % ("cliff" if max(mx.x - mn.x, mx.z - mn.z) > 4.0 else "boulder", os.path.basename(bpy.data.filepath).replace("_4k.blend", ""))})
json.dump(out, open(os.path.join(ROOT, "art", "world_kit", "rock_%s.json" % name), "w"), indent=1, sort_keys=True)
print("ROCK", name, out)
