#!/usr/bin/env python3
"""World Builder v4: Hollow Reign's own trim sheet, one 512 map set made from the kit's dressed ashlar (Poly Haven
marble_01, CC0) and four moulding profiles drawn here.

  python3 -B tools/worldkit/build_trim.py

The sheet tiles along U (2.4 m a repeat, `tile_m` in materials.json) and is cut in four bands along V (BANDS below;
tools/worldkit/build_custom.py lays every narrow dressed face of our own pieces on the band of its width):
  slab     a flat dressed face with worn arrises (the tops of copings, sills, steps)
  cornice  a fillet, a cyma and a bead (bands, lintels and copings 0.34 to 0.62 m high)
  string   a torus between two fillets (string courses and jambs 0.16 to 0.34 m)
  fillet   a plain narrow member, chamfered (under 0.16 m)
Each band is a course of stones (its own joints along U). The profile is a height field: the normal map is its slope,
the occlusion its hollows, the albedo the ashlar darkened in the hollows and joints and worn pale on the arrises.
Writes assets/world/kit/tex/kit_hrtrim_{albedo,normal,orm}_512.jpg.
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEX = os.path.join(ROOT, "assets", "world", "kit", "tex")
N = 512
# band: (v0, v1) from the sheet's bottom, joints along U (how many stones in the 2.4 m repeat, where the first starts)
BANDS = {"slab": (0.0, 0.30, 3, 0.11), "cornice": (0.30, 0.62, 2, 0.37), "string": (0.62, 0.84, 3, 0.52), "fillet": (0.84, 1.0, 4, 0.2)}


def profile(name, t):
    """Height (0 back .. 1 proud) across a band, t = 0 at its bottom edge .. 1 at its top."""
    def ramp(a, b):
        return np.clip((t - a) / (b - a), 0.0, 1.0)
    def smooth(a, b):
        x = ramp(a, b)
        return x * x * (3 - 2 * x)
    if name == "slab":
        return 0.9 * smooth(0.0, 0.07) * (1.0 - smooth(0.93, 1.0))
    if name == "fillet":
        return 0.85 * ramp(0.0, 0.2) * (1.0 - ramp(0.8, 1.0))
    if name == "string":
        torus = np.sqrt(np.clip(1.0 - ((t - 0.5) / 0.24) ** 2, 0.0, 1.0))
        return 0.3 * smooth(0.02, 0.07) * (1.0 - smooth(0.93, 0.98)) + 0.7 * torus
    # cornice, from the bottom: a bead, a hollow, a cyma swelling out to a fillet at the top
    bead = 0.32 * np.sqrt(np.clip(1.0 - ((t - 0.12) / 0.07) ** 2, 0.0, 1.0))
    cyma = 0.15 + 0.6 * smooth(0.24, 0.74) + 0.08 * np.sin(np.clip((t - 0.24) / 0.5, 0, 1) * np.pi * 2.0)
    fillet = 1.0 * smooth(0.76, 0.8) * (1.0 - smooth(0.96, 1.0))
    return np.maximum(np.maximum(bead, np.where(t > 0.2, cyma, 0.12) * (1.0 - smooth(0.96, 1.0))), fillet)


def main():
    base = np.asarray(Image.open(os.path.join(TEX, "kit_ashlar_albedo_1k.jpg")).convert("RGB").resize((N, N), Image.LANCZOS)).astype(np.float32) / 255.0
    lum = base.mean(axis=2)
    grain = lum - ndimage.gaussian_filter(lum, 6, mode="wrap")
    h = np.zeros((N, N), np.float32)
    joint = np.zeros((N, N), np.float32)
    u = (np.arange(N) + 0.5) / N
    rng = np.random.default_rng(7)
    shade = np.ones((N, N), np.float32)
    for name, (v0, v1, stones, start) in BANDS.items():
        r0, r1 = int(round(v0 * N)), int(round(v1 * N))
        t = (np.arange(r1 - r0) + 0.5) / (r1 - r0)
        p = profile(name, t)[:, None] * np.ones((1, N), np.float32)
        # the course's joints: a groove 3 px wide across the band, each stone its own shade and a little set
        d = np.abs(((u - start) * stones + 0.5) % 1.0 - 0.5) / stones * N
        g = np.clip(1.0 - d / 1.6, 0.0, 1.0)[None, :]
        idx = np.floor((u - start) * stones).astype(int) % stones
        tone = rng.uniform(0.9, 1.08, stones)[idx][None, :]
        sett = rng.uniform(-0.04, 0.04, stones)[idx][None, :]
        h[r0:r1] = np.clip(p + sett, 0.0, 1.0) * (1.0 - 0.5 * g)
        joint[r0:r1] = g * (p > 0.05)
        shade[r0:r1] = tone
        # the band's own edges are the back of the moulding (they meet the wall): two dark pixels
        h[r0:r0 + 1] = 0.0
        h[r1 - 1:r1] = 0.0
    # rows run top to bottom in the file: v = 0 is the last row
    h, joint, shade = h[::-1], joint[::-1], shade[::-1]
    h = h + grain * 0.25
    # chips out of the arrises: where the profile turns sharply, the stone's own grain bites deeper
    turn = np.abs(ndimage.laplace(ndimage.gaussian_filter(h, 1.2, mode="wrap")))
    h -= np.clip(turn * 6.0, 0, 1) * np.clip(-grain * 8.0, 0, 1) * 0.25
    hs = ndimage.gaussian_filter(h, 0.7, mode=("nearest", "wrap"))
    depth = 14.0
    gx = (np.roll(hs, -1, 1) - np.roll(hs, 1, 1)) * 0.5 * depth
    gy = np.gradient(hs, axis=0) * depth           # (down the file)
    nz = 1.0 / np.sqrt(gx * gx + gy * gy + 1.0)
    nor = np.stack([0.5 - gx * nz * 0.5, 0.5 + gy * nz * 0.5, 0.5 + nz * 0.5], axis=2)      # OpenGL: +Y up the sheet
    # occlusion: how far a texel lies under its surroundings
    occ = np.clip(1.0 - np.clip(ndimage.gaussian_filter(hs, 7, mode=("nearest", "wrap")) - hs, 0, 1) * 2.4, 0.25, 1.0)
    # worn arrises: convex turns of the profile, paler and smoother
    curv = -ndimage.laplace(ndimage.gaussian_filter(hs, 1.6, mode=("nearest", "wrap")))
    worn = np.clip(curv * 22.0, 0.0, 1.0)
    alb = base * shade[..., None] * (0.72 + 0.28 * occ[..., None])
    alb = alb * (1.0 - 0.45 * joint[..., None])
    alb = alb + (np.array([0.78, 0.76, 0.71], np.float32) - alb) * (worn * 0.25)[..., None]
    rough = np.clip(0.88 - worn * 0.1 + joint * 0.1 + grain * 0.6, 0.3, 1.0)
    orm = np.stack([occ, rough, np.zeros_like(occ)], axis=2)
    for kind, a in (("albedo", alb), ("normal", nor), ("orm", orm)):
        Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB").save(os.path.join(TEX, "kit_hrtrim_%s_512.jpg" % kind), quality=92)
    print("wrote kit_hrtrim_{albedo,normal,orm}_512.jpg", alb.mean(), occ.mean())


main()
