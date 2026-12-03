"""Quick grey preview of a built GLB without Godot (geometry and fit only, flat colours; Cycles on the CPU):
    blender -b --python tools/charbuilder/preview.py -- <model.glb> <out.png> [yaw degrees ...]
One image, the views side by side."""
import bpy, sys, math, os
from mathutils import Vector
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
yaws = [float(x) for x in a[2:]] or [0, 90, 180]
sc = bpy.context.scene
sc.render.engine = "CYCLES"          # CPU: works headless where there is no display for the workbench
sc.cycles.samples = 12
sc.cycles.use_denoising = False
w = bpy.data.worlds.new("w"); sc.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.57, 0.6, 1)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 3.0; sun.rotation_euler = (0.9, 0.2, 0.6)
sc.render.resolution_x, sc.render.resolution_y = 520, 900
cols = {"suit": (0.45, 0.47, 0.5, 1), "skin_head": (0.8, 0.6, 0.5, 1), "skin_body": (0.8, 0.6, 0.5, 1), "hairmesh": (0.25, 0.12, 0.08, 1), "cloth_a": (0.2, 0.2, 0.25, 1)}
for m in bpy.data.materials:
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = cols.get(m.name, (0.6, 0.55, 0.5, 1))
zs = [(o.matrix_world @ Vector(c)).z for o in bpy.data.objects if o.type == "MESH" for c in o.bound_box]
h = max(zs)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.lens = 70
outs = []
for i, y in enumerate(yaws):
    r = math.radians(y)
    d = h * 2.9
    cam.location = (math.sin(r) * d, -math.cos(r) * d, h * 0.52)
    cam.rotation_euler = (math.radians(90), 0, r)
    p = a[1] + ".%d.png" % i
    sc.render.filepath = p
    bpy.ops.render.render(write_still=True)
    outs.append(p)
from PIL import Image
ims = [Image.open(p) for p in outs]
sheet = Image.new("RGB", (sum(i.width for i in ims), ims[0].height), (60, 60, 60))
x = 0
for im in ims:
    sheet.paste(im.convert("RGB"), (x, 0)); x += im.width
sheet.save(a[1])
for p in outs:
    os.remove(p)
