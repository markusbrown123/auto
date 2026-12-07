"""Blender (headless, CPU Cycles): studio renders of a GLB. Views for a review sheet, or a turntable.

    blender -b --python tools/asset_kit/blender_render.py -- --in=<file.glb> --out=<dir>/<name>
        [--views=front,three_quarter,side,back,top] [--turntable=<frames>] [--res=1024x1024] [--samples=32]
        [--bg=#d4d7dc | transparent] [--front=<degrees, default 90>] [--sheet]

Writes <out>_<view>.png per view (or <out>_####.png for a turntable). With --sheet it tiles the views into
<out>_sheet.jpg with ffmpeg, numbered left to right in the order given.
The set-up is the one tested on the game's Tripo models: three-point studio light sized to the model, a 50 mm camera
that frames the model's bounding sphere with 12% margin, a soft floor that catches the shadow, AgX view transform,
Cycles on the CPU (works without a GPU or display), the denoiser on, 32 samples. Units are metres.
"""
import bpy, sys, os, math, subprocess, shutil
from mathutils import Vector

A = dict(a.lstrip("-").split("=", 1) if "=" in a else (a.lstrip("-"), "1") for a in sys.argv[sys.argv.index("--") + 1:])
SRC, OUT = A["in"], A["out"]
VIEWS = A.get("views", "front,three_quarter,side,back").split(",")
RES = [int(v) for v in A.get("res", "1024x1024").split("x")]
BG = A.get("bg", "#d4d7dc")
FRONT = float(A.get("front", 90))       # Tripo's GLBs face +X once Blender has imported them (measured on two: a rigged character and a sword; check a new kind of asset with --views=front,side first): the camera for "front" sits on +X
YAW = {"front": 0, "three_quarter": 35, "side": 90, "back": 180, "top": 0}      # degrees round the model from its front
os.makedirs(os.path.dirname(os.path.abspath(OUT)), exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
for o in [o for o in bpy.data.objects if o.type == "MESH" and not o.data.materials]:     # the importer's 2 m bone-shape "Icosphere" on rigged files
    bpy.data.objects.remove(o, do_unlink=True)
objs = [o for o in bpy.data.objects if o.type == "MESH"]
pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
mid = (lo + hi) / 2
radius = max((hi - lo).length / 2, 0.01)

sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.device = "CPU"; sc.cycles.samples = int(A.get("samples", 32))
sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = RES
sc.render.resolution_percentage = 100
sc.view_settings.view_transform = "AgX"
transparent = BG == "transparent"
sc.render.film_transparent = transparent
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGBA" if transparent else "RGB"

def srgb(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return [(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4) for v in c] + [1.0]

w = bpy.data.worlds.new("studio"); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes["Background"]
bg.inputs[0].default_value = srgb("#808592" if transparent else BG); bg.inputs[1].default_value = 0.8

def light(name, energy, size, loc, color=(1, 1, 1)):
    d = bpy.data.lights.new(name, "AREA"); d.energy = energy; d.size = size; d.color = color
    o = bpy.data.objects.new(name, d); sc.collection.objects.link(o); o.location = loc
    aim = o.constraints.new("TRACK_TO"); aim.target = target; aim.track_axis = "TRACK_NEGATIVE_Z"; aim.up_axis = "UP_Y"
    return o

target = bpy.data.objects.new("target", None); sc.collection.objects.link(target); target.location = mid
k = radius * radius * 55.0           # light power grows with the distance squared so exposure is the same for a sword and a tower
# key: front, left, high, warm;  fill: front, right, low, cool, a third of the key;  rim: behind, high, strong, to separate the edge
light("key", k * 9.0, radius * 3.0, mid + Vector((-3.2, -3.4, 3.0)) * radius, (1.0, 0.95, 0.88))
light("fill", k * 3.0, radius * 4.0, mid + Vector((3.6, -2.6, 0.6)) * radius, (0.88, 0.93, 1.0))
light("rim", k * 8.0, radius * 2.0, mid + Vector((0.8, 3.6, 2.4)) * radius, (1.0, 1.0, 1.0))

floor = bpy.data.objects.new("floor", bpy.data.meshes.new("floor"))
floor.data.from_pydata([(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [], [(0, 1, 2, 3)]); sc.collection.objects.link(floor)
floor.scale = (radius * 3000, radius * 3000, 1); floor.location = (mid.x, mid.y, lo.z)
if transparent:
    floor.is_shadow_catcher = True
else:
    m = bpy.data.materials.new("floor"); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = srgb(BG)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    floor.data.materials.append(m)

cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 50
fov = 2 * math.atan(cam.data.sensor_width / (2 * cam.data.lens))
dist = radius / math.sin(min(fov, 2 * math.atan(cam.data.sensor_width * (RES[1] / RES[0]) / (2 * cam.data.lens))) / 2) * 1.12
aim = cam.constraints.new("TRACK_TO"); aim.target = target; aim.track_axis = "TRACK_NEGATIVE_Z"; aim.up_axis = "UP_Y"

def place(yaw_deg, pitch_deg):
    y, p = math.radians(yaw_deg), math.radians(pitch_deg)
    cam.location = mid + Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p))) * dist
    bpy.context.view_layer.update()

if "turntable" in A:
    n = int(A["turntable"])
    for i in range(n):
        place(360.0 * i / n + FRONT, 12); sc.render.filepath = "%s_%04d.png" % (OUT, i); bpy.ops.render.render(write_still=True)
else:
    files = []
    for v in VIEWS:
        place(YAW.get(v, 0) + FRONT, 78 if v == "top" else 10); sc.render.filepath = "%s_%s.png" % (OUT, v)
        bpy.ops.render.render(write_still=True); files.append(sc.render.filepath)
    if "sheet" in A and shutil.which("ffmpeg"):
        cmd = ["ffmpeg", "-y", "-loglevel", "error"]
        for f in files:
            cmd += ["-i", f]
        cmd += ["-filter_complex", "hstack=inputs=%d" % len(files), "-q:v", "3", OUT + "_sheet.jpg"]
        subprocess.run(cmd)
print("RENDER ok", OUT)
