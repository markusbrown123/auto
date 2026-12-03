#!/usr/bin/env python3
"""World Builder v3: the rocks' close-up layer, one 512 RGBA map from a tiling CC0 rock (Poly Haven rock_face_03).

  python3 -B tools/worldkit/build_rock_detail.py

R, G: the normal's x and y (OpenGL), about 0.5; B: roughness about 0.5; A: the albedo's fine light and dark about 0.5
(its broad colour taken out, so the layer changes no rock's own colour). The same channels as the materials pass's
detail maps (tools/make_detail.py), so src/world/kit_surface.gdshader reads it with the same code, three times, from
the world's axes (`detail_tri`): it does not follow a scan's unwrap, so it is as sharp on a stretched face as on a
boulder and runs unbroken from one rock to the next.
Writes assets/world/kit/tex/kit_rock_detail_512.png.
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "world_src", "polyhaven", "rock_face_03", "textures", "rock_face_03_%s_2k.jpg")
OUT = os.path.join(ROOT, "assets", "world", "kit", "tex", "kit_rock_detail_512.png")


def load(kind):
    return np.asarray(Image.open(SRC % kind).convert("RGB").resize((512, 512), Image.LANCZOS)).astype(np.float32) / 255.0


def highpass(a, sigma):
    return a - ndimage.gaussian_filter(a, sigma, mode="wrap")


nor = load("nor_gl")
arm = load("arm")
lum = load("diff").mean(axis=2)
out = np.zeros((512, 512, 4), np.float32)
out[..., 0] = 0.5 + (nor[..., 0] - nor[..., 0].mean())
out[..., 1] = 0.5 + (nor[..., 1] - nor[..., 1].mean())
out[..., 2] = 0.5 + highpass(arm[..., 1], 24) * 0.8
out[..., 3] = 0.5 + highpass(lum, 32) / max(lum.mean(), 0.05) * 0.5
Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT)
print("wrote", OUT, out.reshape(-1, 4).mean(0), out.reshape(-1, 4).std(0))
