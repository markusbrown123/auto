#!/usr/bin/env python3
"""Packs the CC0 detail sources (art/detail_src/, see SOURCES.md there) into one small tiling texture per material
family for the character, prop and masonry shaders: assets/textures/detail/detail_<family>.png, 512 x 512,
  R, G  the tangent-space normal's x and y (OpenGL convention, 0.5 = flat), strength normalised per family
  B     roughness about the family's own mean (0.5 = the base material's roughness, unchanged)
  A     brightness of the colour about its own mean (0.5 = the base colour, unchanged)
so a shader adds it to whatever the model's own maps say, and at a distance its mip levels average to "no change".
    python3 tools/make_detail.py
"""
import os
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art", "detail_src")
OUT = os.path.join(ROOT, "assets", "textures", "detail")
SIZE = 512
# family: (normal gain, roughness gain, brightness gain)
FAMILY = {"steel": (2.2, 1.6, 1.0), "leather": (1.0, 1.0, 0.8), "cloth": (2.5, 1.2, 2.5), "stone": (1.0, 1.0, 0.8)}

def load(name, mode):
    return np.asarray(Image.open(os.path.join(SRC, name)).convert(mode).resize((SIZE, SIZE), Image.LANCZOS), np.float32) / 255.0

for fam, (gn, gr, gb) in FAMILY.items():
    n = load(fam + "_normal.jpg", "RGB")
    r = load(fam + "_rough.jpg", "L")
    c = load(fam + "_color.jpg", "L")
    xy = (n[..., :2] - 0.5) * gn
    xy -= xy.mean((0, 1))
    rr = (r - r.mean()) * gr
    cc = (c / max(c.mean(), 1e-3) - 1.0) * 0.5 * gb
    out = np.dstack([xy + 0.5, rr[..., None] + 0.5, cc[..., None] + 0.5])
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, "detail_%s.png" % fam))
    print("%-8s normal rms %.3f  roughness sd %.3f  brightness sd %.3f" % (fam, float(np.sqrt((xy ** 2).mean())), float(rr.std()), float(cc.std())))
