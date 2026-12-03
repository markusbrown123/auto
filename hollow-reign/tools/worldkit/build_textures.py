#!/usr/bin/env python3
"""World Builder, step 2: the mobile texture variants of the material library (assets/world/kit/materials.json).

  python3 -B tools/worldkit/build_textures.py [material ...]

From the untouched CC0 originals (art/world_src/, restored by tools/fetch_polyhaven.py) to assets/world/kit/tex/:
  <mat>_albedo_<1k|2k>.jpg   colour (sRGB)
  <mat>_normal_<1k|2k>.jpg   tangent-space normal, OpenGL (+Y) convention
  <mat>_orm_<1k|2k>.jpg      R ambient occlusion, G roughness, B metalness (glTF and Unreal ORM order)
  kit_fort_mask_1k.png       RGB Poly Haven's unique mask (leaks, stains, moss), A the baked occlusion
  kit_custom_mask_1k.png     the same four channels for our own pieces (baked by tools/worldkit/export_custom.py)
Only the tiers a material lists are written. EXR maps are converted first by tools/worldkit/exr_to_png.py (Blender).
Import settings (normal-map flag, mipmaps, the phone's formats) are set by tools/worldkit/import_kit.gd, through the
editor's importer, never by editing .import files.
"""
import json, os, sys
import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LIB = json.load(open(os.path.join(ROOT, "assets", "world", "kit", "materials.json")))
SRC = os.path.join(ROOT, "art", "world_src")
OUT = os.path.join(ROOT, "assets", "world", "kit", "tex")
TAG = {512: "512", 1024: "1k", 2048: "2k"}


def src_path(m, rel):
    p = os.path.join(SRC, m["lib"], m["asset"], rel)
    if rel.endswith(".exr"):
        p = os.path.join(SRC, "work", "exr", os.path.basename(rel)[:-4] + ".png")
    return p


def load(m, key, mode):
    return Image.open(src_path(m, m["src"][key])).convert(mode)


def save(img, name, size, q):
    im = img if img.size[0] == size else img.resize((size, size), Image.LANCZOS)
    p = os.path.join(OUT, "%s_%s.jpg" % (name, TAG[size]))
    im.save(p, quality=q, subsampling=0 if "normal" in name else 2)
    return os.path.getsize(p)


def atlas(name, m):
    """Four scans, each with its own unwrap, in a 2 x 2 sheet (cells left to right, top row first: the cell numbers of
    tools/worldkit/rocks.json). Each scan's colour is pulled toward `match` so rocks from different places sit together."""
    total = 0
    for size in m["tiers"]:
        c = size // 2
        sheets = {"albedo": Image.new("RGB", (size, size)), "normal": Image.new("RGB", (size, size), (128, 128, 255)), "orm": Image.new("RGB", (size, size))}
        for i, asset in enumerate(m["atlas"]):
            base = os.path.join(SRC, "polyhaven", asset, "textures", asset)
            alb = Image.open(base + "_diff_4k.jpg").convert("RGB").resize((c, c), Image.LANCZOS)
            a = np.asarray(alb, np.float32) / 255.0
            lit = a[a.sum(2) > 0.06]                    # (the unwrap's empty space is black: not part of the mean)
            mean = lit.mean(0) if len(lit) else np.array([0.3, 0.3, 0.3])
            gain = np.array(m["match"], np.float32) / np.maximum(mean, 1e-3)
            a = a * (1.0 + (gain - 1.0) * 0.75)
            alb = Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB")
            nor = Image.open(os.path.join(SRC, "work", "exr", asset + "_nor_gl_4k.png")).convert("RGB").resize((c, c), Image.LANCZOS)
            r = Image.open(os.path.join(SRC, "work", "exr", asset + "_rough_4k.png")).convert("L").resize((c, c), Image.LANCZOS)
            orm = Image.merge("RGB", [Image.new("L", r.size, 255), r, Image.new("L", r.size, 0)])
            at = ((i % 2) * c, (i // 2) * c)
            sheets["albedo"].paste(alb, at); sheets["normal"].paste(nor, at); sheets["orm"].paste(orm, at)
        for kind, img in sheets.items():
            total += save(img, "%s_%s" % (name, kind), size, 92 if kind == "normal" else 88)
    print("%-12s atlas of %d, tiers %-8s %6.2f MB on disk" % (name, len(m["atlas"]), ",".join(TAG[s] for s in m["tiers"]), total / 1e6))


def build(name, m):
    if m.get("kind") == "foliage":
        return          # (the card atlases are composed by tools/worldkit/build_veg_atlas.py)
    if "atlas" in m:
        return atlas(name, m)
    total = 0
    alb = load(m, "albedo", "RGB")
    if "tint" in m:
        a = np.asarray(alb, np.float32) / 255.0
        lum = a.mean(2, keepdims=True)
        t = np.array(m["tint"], np.float32) * (lum / max(float(lum.mean()), 1e-3))
        a = a * (1.0 - m["tint_mix"]) + t * m["tint_mix"]
        alb = Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB")
    nor = load(m, "normal", "RGB")
    if "orm" in m["src"]:
        orm = load(m, "orm", "RGB")
    else:
        r = load(m, "rough", "L")
        mt = load(m, "metal", "L") if "metal" in m["src"] else Image.new("L", r.size, 0)
        orm = Image.merge("RGB", [Image.new("L", r.size, 255), r, mt])
    for size in m["tiers"]:
        total += save(alb, name + "_albedo", size, 88)
        total += save(nor, name + "_normal", size, 92)
        total += save(orm, name + "_orm", size, 88)
    print("%-12s tiers %-12s %6.2f MB on disk" % (name, ",".join(TAG[s] for s in m["tiers"]), total / 1e6))


def fort_mask():
    rgb = Image.open(os.path.join(SRC, "polyhaven", "modular_fort_01", "textures", "modular_fort_01_unique_mask_4k.png")).convert("RGB")
    ao_p = os.path.join(SRC, "work", "fort_ao.png")
    for size in LIB["masks"]["kit_fort_mask"]["tiers"]:
        c = rgb.resize((size, size), Image.LANCZOS)
        a = Image.open(ao_p).convert("L").resize((size, size), Image.LANCZOS) if os.path.exists(ao_p) else Image.new("L", (size, size), 255)
        Image.merge("RGBA", list(c.split()) + [a]).save(os.path.join(OUT, "kit_fort_mask_%s.png" % TAG[size]), optimize=True)
    print("kit_fort_mask  (occlusion %s)" % ("baked" if os.path.exists(ao_p) else "MISSING: run export_fort.py --bake-ao"))


def custom_mask():
    rgb_p, ao_p = os.path.join(SRC, "work", "custom_mask.png"), os.path.join(SRC, "work", "custom_ao.png")
    if not os.path.exists(rgb_p):
        print("kit_custom_mask  MISSING: run export_custom.py")
        return
    for size in LIB["masks"]["kit_custom_mask"]["tiers"]:
        c = Image.open(rgb_p).convert("RGB").resize((size, size), Image.LANCZOS)
        a = Image.open(ao_p).convert("L").resize((size, size), Image.LANCZOS)
        Image.merge("RGBA", list(c.split()) + [a]).save(os.path.join(OUT, "kit_custom_mask_%s.png" % TAG[size]), optimize=True)
    print("kit_custom_mask  built")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    want = sys.argv[1:]
    for name, m in LIB["materials"].items():
        if m.get("kind") == "made" or "maps" in m:
            continue          # (made by its own script, or drawn with another surface's maps)
        if not want or name in want:
            build(name, m)
    if not want or "kit_fort_mask" in want:
        fort_mask()
    if not want or "kit_custom_mask" in want:
        custom_mask()
