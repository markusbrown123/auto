"""Blender (headless): inspect, clean and size a generated GLB so a game or a render can use it.

    blender -b --python tools/asset_kit/blender_prep.py -- --in=<file.glb> --out=<file.glb>
        [--height=<metres>] [--tris=<target triangles>] [--tex=<max texture px>] [--origin=bottom|center|none]
        [--report=<file.json>]

What it does, in order (a static prop; a rigged character is only inspected and re-exported, see below):
 1. imports the GLB (glTF is Y-up; Blender is Z-up, the exporter converts back);
 2. merges vertices closer than 0.01 mm, deletes loose vertices and edges, recalculates normals to face outward;
 3. counts non-manifold edges (reported, not repaired: a repair that closes a hole can swallow a detail);
 4. decimates to --tris with the Collapse modifier (planar, keeps UVs and sharp edges as far as it can) if above it;
 5. scales uniformly so the model is --height metres tall, and puts the pivot at the bottom centre (or centre);
 6. shrinks any texture larger than --tex px (never enlarges);
 7. exports a GLB (positions, normals, UVs, materials, textures) and writes a JSON report: triangles before and after,
    bounds before and after, materials, texture sizes, non-manifold edges, whether it has UVs and an armature.
A model with an armature is NOT cleaned, decimated or scaled (the weights would break): it is re-exported as it is and
the report says `armature: true`. Fix those in the rig's own tool (see docs/ASSET_PIPELINE_HANDOFF.md section 6).
"""
import bpy, bmesh, sys, os, json, math
from mathutils import Vector

A = dict(a.lstrip("-").split("=", 1) if "=" in a else (a.lstrip("-"), "1") for a in sys.argv[sys.argv.index("--") + 1:])
SRC, OUT = A["in"], A["out"]
HEIGHT = float(A["height"]) if "height" in A else None
TRIS = int(A["tris"]) if "tris" in A else None
TEX = int(A["tex"]) if "tex" in A else None
ORIGIN = A.get("origin", "bottom")

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
# Blender 4.2's glTF importer adds a 2 m "Icosphere" (a bone display shape, no material) to rigged files: drop it.
for o in [o for o in bpy.data.objects if o.type == "MESH" and not o.data.materials]:
    bpy.data.objects.remove(o, do_unlink=True)
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
rigged = any(o.type == "ARMATURE" for o in bpy.data.objects)

def tris(objs):
    return sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons)

def bounds(objs):
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi

rep = {"file": os.path.basename(SRC), "meshes": len(meshes), "armature": rigged, "tris_before": tris(meshes)}
lo, hi = bounds(meshes)
rep["size_before_m"] = [round(v, 4) for v in (hi - lo)]          # x, y (depth), z (up in Blender)
rep["has_uv"] = all(len(o.data.uv_layers) > 0 for o in meshes)
rep["materials"] = sorted({m.name for o in meshes for m in o.data.materials if m})

if not rigged:
    bpy.ops.object.select_all(action="DESELECT")
    for o in meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    loose = 0
    nonman = 0
    for o in meshes:
        bm = bmesh.new(); bm.from_mesh(o.data)
        before = len(bm.verts)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        dead = [v for v in bm.verts if not v.link_faces]
        loose += len(dead)
        bmesh.ops.delete(bm, geom=dead, context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        nonman += sum(1 for e in bm.edges if not e.is_manifold)
        bm.to_mesh(o.data); bm.free()
    rep["loose_verts_removed"] = loose
    rep["non_manifold_edges"] = nonman
    if TRIS and tris(meshes) > TRIS:
        ratio = TRIS / float(tris(meshes))
        for o in meshes:
            bpy.context.view_layer.objects.active = o
            m = o.modifiers.new("decimate", "DECIMATE"); m.decimate_type = "COLLAPSE"; m.ratio = ratio
            bpy.ops.object.modifier_apply(modifier=m.name)
    lo, hi = bounds(meshes)
    if HEIGHT:
        k = HEIGHT / max(hi.z - lo.z, 1e-9)
        for o in meshes:
            o.scale = (k, k, k)
        bpy.context.view_layer.update()
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        lo, hi = bounds(meshes)
    if ORIGIN != "none":
        c = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z if ORIGIN == "bottom" else (lo.z + hi.z) / 2))
        for o in meshes:
            o.location -= c
        bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
        lo, hi = bounds(meshes)

rep["tris_after"] = tris(meshes)
rep["size_after_m"] = [round(v, 4) for v in (hi - lo)]
tex = []
for im in bpy.data.images:
    if im.size[0] == 0 or im.name == "Render Result":
        continue
    w, h = im.size
    if TEX and max(w, h) > TEX:
        k = TEX / float(max(w, h))
        im.scale(max(1, int(w * k)), max(1, int(h * k)))
    tex.append({"name": im.name, "px": [im.size[0], im.size[1]], "was": [w, h]})
rep["textures"] = tex
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_apply=True, export_yup=True)
rep["out"] = os.path.basename(OUT)
rep["out_bytes"] = os.path.getsize(OUT)
if "report" in A:
    json.dump(rep, open(A["report"], "w"), indent=1)
print("PREP " + json.dumps(rep))
