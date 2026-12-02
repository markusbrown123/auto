"""World Builder: converts the EXR maps of a Poly Haven model (normal, roughness) to 8-bit PNG work files, so that
tools/worldkit/build_textures.py (PIL) can read them.  blender -b --python tools/worldkit/exr_to_png.py
Writes art/world_src/work/exr/<name>.png (git-ignored). Data maps: saved without a colour transform."""
import bpy, os, glob
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "art", "world_src", "work", "exr")
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
sc.view_settings.view_transform = "Raw"
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGB"
sc.render.image_settings.color_depth = "8"
for p in sorted(glob.glob(os.path.join(ROOT, "art", "world_src", "polyhaven", "*", "textures", "*.exr"))):
    dst = os.path.join(OUT, os.path.basename(p)[:-4] + ".png")
    if os.path.exists(dst):
        continue
    img = bpy.data.images.load(p)
    img.colorspace_settings.name = "Non-Color"
    img.save_render(dst, scene=sc)
    print("converted", os.path.basename(p))
