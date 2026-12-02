"""World Builder (Blender, headless): catalogue thumbnails of Modular Fort 01's pieces, rendered from the untouched
source file with its own 4K materials (Cycles, CPU).
  blender -b art/world_src/polyhaven/modular_fort_01/modular_fort_01_4k.blend --python tools/worldkit/fort_thumbs.py
Writes art/world_kit/thumbs/fort_<piece>.jpg (480 px wide). Our own pieces' thumbnails come from export_custom.py --thumbs."""
import bpy, os, math
from mathutils import Vector
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "art", "world_kit", "thumbs")
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = "CYCLES"; sc.cycles.samples = 12; sc.cycles.device = "CPU"; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = 480, 315
sc.render.image_settings.file_format = "JPEG"; sc.render.image_settings.quality = 85
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
bg = sc.world.node_tree.nodes["Background"]; bg.inputs[0].default_value = (0.55, 0.65, 0.85, 1); bg.inputs[1].default_value = 1.0
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.5; sc.collection.objects.link(sun)
sun.rotation_euler = (math.radians(55), 0, math.radians(40))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 32
objs = [o for o in bpy.data.objects if o.type == "MESH"]
for o in objs:
    o.hide_render = True
for o in objs:
    o.hide_render = False
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    c = sum(bb, Vector()) / 8
    r = max((b - c).length for b in bb)
    a = math.radians(-55)
    p = c + Vector((math.sin(a) * r * 2.1, -math.cos(a) * r * 2.1, r * 0.9))
    cam.location = p
    cam.rotation_euler = (c - p).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(OUT, "fort_" + o.name.replace("modular_fort_01_", "").replace("wall_", "") + ".jpg")
    bpy.ops.render.render(write_still=True)
    o.hide_render = True
