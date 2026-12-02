"""World Builder (Blender, headless): a Poly Haven scanned rock (CC0) -> a mobile cliff piece.

  blender -b art/world_src/polyhaven/rock_face_01/rock_face_01_4k.blend --python tools/worldkit/export_rocks.py -- rock_face_a [tris]

The scan keeps its own unwrap (its 4K maps become the kit_rock set in tools/worldkit/build_textures.py); the mesh is
decimated to `tris` (default 6000), stood on the ground with its pivot under the middle of its foot, given the kit's
material name and one convex collision proxy. Writes assets/world/kit/meshes/<name>.glb and
art/world_kit/rock_<name>.json. The source file is not saved.
"""
import bpy, bmesh, sys, os, json
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
argv = sys.argv[sys.argv.index("--") + 1:]
name = argv[0]
want = int(argv[1]) if len(argv) > 1 else 6000
src = max([o for o in bpy.data.objects if o.type == "MESH"], key=lambda o: len(o.data.polygons))
dg = bpy.context.evaluated_depsgraph_get()
me = bpy.data.meshes.new_from_object(src.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
me.transform(src.matrix_world)
n = bpy.data.objects.new(name, me)
bpy.context.scene.collection.objects.link(n)
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
full = len(me.polygons)
out = {}
for tag, t in (("tris", want), ("lod1", want // 3), ("lod2", want // 10)):
    md = n.modifiers.new("d", "DECIMATE")
    md.ratio = min(1.0, t / full)
    dg = bpy.context.evaluated_depsgraph_get()
    m2 = bpy.data.meshes.new_from_object(n.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    n.modifiers.clear()
    out[tag] = len(m2.polygons)
    if tag == "tris":
        keep = m2
n.data = keep
vs = [v.co for v in keep.vertices]
mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
keep.transform(__import__("mathutils").Matrix.Translation((-(mn.x + mx.x) * 0.5, -(mn.y + mx.y) * 0.5, -mn.z)))
keep.materials.clear()
keep.materials.append(bpy.data.materials.new("kit_rock"))
for p in keep.polygons:
    p.material_index = 0
    p.use_smooth = True
keep.name = name
hb = bmesh.new()
for v in keep.vertices:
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
n.select_set(True); h.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, "assets", "world", "kit", "meshes", name + ".glb"), export_format="GLB", use_selection=True,
                          export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False, export_animations=False)
out.update({"source": src.name, "source_tris": full, "min": [round(c, 3) for c in (mn - Vector(((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, mn.z)))],
            "max": [round(c, 3) for c in (mx - Vector(((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, mn.z)))], "collision": 1, "materials": ["kit_rock"], "env": "fortress, forest, underground",
            "what": "Scanned rock face (Poly Haven %s), decimated; scale it up for cliffs" % src.name})
json.dump(out, open(os.path.join(ROOT, "art", "world_kit", "rock_%s.json" % name), "w"), indent=1, sort_keys=True)
print("ROCK", name, out)
