"""World Builder v3 (Blender, headless): one cliff run from the kit's scanned cliffs.

  blender -b --factory-startup --python tools/worldkit/build_cliff_run.py

The four cliffs of the atlas kit_rocks_a (already decimated and unwrapped into their cells by export_rocks.py) are
each turned so that their face looks the same way, brought to one height, and set side by side with their ends
overlapping, so that the join of two scans lies inside the other's rock. The result is one piece, `cliff_run_a`: a
face about 36 m long and 9 m high that continues, with one material (the atlas), three explicit levels of detail and
a hull for collision. It looks along -Y in Blender (+Z in the engine): place it with its back to the hill.
Writes assets/world/kit/meshes/cliff_run_a.glb and art/world_kit/rock_cliff_run_a.json.
"""
import bpy, bmesh, os, json, math, random, sys
from mathutils import Vector, Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MESH = os.path.join(ROOT, "assets", "world", "kit", "meshes")
# (v4) `-- --variant b|c`: other runs of the same four scans, in another order, at other heights, turns and steps, so
# that two lengths of cliff side by side are not one cliff twice (cliff_run_b, cliff_run_c)
VARIANT = sys.argv[sys.argv.index("--variant") + 1] if "--variant" in sys.argv else "a"
ORDER, H, OVERLAP, SEED, TURN, TALL, STEP = {
    "a": (["cliff_nama_a", "cliff_mountain", "rock_face_a", "rock_face_b"], 9.0, 0.38, 5, (-7.0, 6.0, -5.0, 8.0), (0.9, 1.18, 0.98, 1.1), (0.0, 0.9, -0.2, 0.8)),
    "b": (["rock_face_b", "cliff_nama_a", "rock_face_a", "cliff_mountain"], 8.2, 0.42, 23, (9.0, -4.0, 11.0, -8.0), (1.2, 0.86, 1.08, 0.94), (0.6, -0.3, 1.1, 0.0)),
    "c": (["cliff_mountain", "rock_face_a", "rock_face_b", "cliff_nama_a"], 10.0, 0.34, 41, (-10.0, 5.0, 3.0, -9.0), (1.0, 1.22, 0.84, 1.12), (0.2, 1.2, 0.5, -0.4)),
}[VARIANT]
NAME = "cliff_run_" + VARIANT
LODS = (("tris", 9000, ""), ("lod1", 3000, "_lod1"), ("lod2", 900, "_lod2"))

bpy.ops.wm.read_factory_settings(use_empty=True)
rng = random.Random(SEED)
bm = bmesh.new()
x = 0.0
mat = None
for k, piece in enumerate(ORDER):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MESH, piece + ".glb"))
    o = [n for n in bpy.data.objects if n not in before and n.type == "MESH" and n.name == piece][0]
    me = o.data
    me.transform(o.matrix_world)
    mat = mat or me.materials[0]
    n = Vector()
    for p in me.polygons:
        n += p.normal * p.area
    yaw = math.atan2(n.x, -n.y)                       # turn the mean normal to -Y
    me.transform(Matrix.Rotation(-yaw + math.radians(TURN[k]), 4, "Z"))
    vs = [v.co for v in me.vertices]
    s = H / (max(v.z for v in vs) - min(v.z for v in vs)) * TALL[k]
    me.transform(Matrix.Scale(s, 4))
    vs = [v.co for v in me.vertices]
    w = max(v.x for v in vs) - min(v.x for v in vs)
    # the front faces on one line (the median of the nearest fifth, so a single spur does not set it), give or take
    ys = sorted(v.y for v in vs)
    front = ys[len(ys) // 10]
    me.transform(Matrix.Translation((x - min(v.x for v in vs), -front + STEP[k], -min(v.z for v in vs) - rng.uniform(0.0, 0.5))))
    bm.from_mesh(me)
    x += w * (1.0 - OVERLAP)
    for n2 in [n3 for n3 in bpy.data.objects if n3 not in before]:
        bpy.data.objects.remove(n2)
full = bpy.data.meshes.new(NAME)
bm.to_mesh(full); bm.free()
vs = [v.co for v in full.vertices]
mn = Vector((min(v.x for v in vs), min(v.y for v in vs), 0.0)); mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
full.transform(Matrix.Translation((-(mn.x + mx.x) * 0.5, 0, 0)))       # pivot: the middle of the run's length, on the front line, at its foot
full.materials.append(mat)
base = bpy.data.objects.new("base", full)
bpy.context.scene.collection.objects.link(base)
out, objs = {}, []
count = len(full.polygons)
for tag, t, suffix in LODS:
    md = base.modifiers.new("d", "DECIMATE"); md.ratio = min(1.0, t / count)
    dg = bpy.context.evaluated_depsgraph_get()
    m2 = bpy.data.meshes.new_from_object(base.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    base.modifiers.clear()
    for p in m2.polygons:
        p.use_smooth = True
    m2.name = NAME + suffix
    o = bpy.data.objects.new(NAME + suffix, m2)
    bpy.context.scene.collection.objects.link(o)
    objs.append(o); out[tag] = len(m2.polygons)
hb = bmesh.new()
for v in objs[2].data.vertices:
    hb.verts.new(v.co)
bmesh.ops.convex_hull(hb, input=hb.verts[:])
bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context="VERTS")
hm = bpy.data.meshes.new(NAME + "_col"); hb.to_mesh(hm); hb.free()
h = bpy.data.objects.new(NAME + "_col0-convcolonly", hm)
bpy.context.scene.collection.objects.link(h)
md = h.modifiers.new("d", "DECIMATE"); md.ratio = min(1.0, 60.0 / max(len(hm.polygons), 1))
dg = bpy.context.evaluated_depsgraph_get()
h.data = bpy.data.meshes.new_from_object(h.evaluated_get(dg)); h.modifiers.clear()
bpy.data.objects.remove(base)
bpy.ops.object.select_all(action="DESELECT")
for o in objs + [h]:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(MESH, NAME + ".glb"), export_format="GLB", use_selection=True,
                          export_image_format="NONE", export_yup=True, export_apply=False, export_tangents=False, export_animations=False)
half = (mx.x - mn.x) * 0.5
out.update({"source": "+".join(ORDER), "source_tris": count, "min": [round(-half, 3), round(mn.y, 3), 0.0], "max": [round(half, 3), round(mx.y, 3), round(mx.z, 3)],
            "collision": 1, "materials": [mat.name], "env": "fortress, forest, underground",
            "what": "A cliff run: the four scanned cliffs of kit_rocks_a turned one way, brought to one height and overlapped end to end (v3); faces +Z in the engine"})
json.dump(out, open(os.path.join(ROOT, "art", "world_kit", "rock_%s.json" % NAME), "w"), indent=1, sort_keys=True)
print("RUN", NAME, out)
