#!/usr/bin/env python3
"""World Builder: every stone of the paving its own number (v5).

  python3 -B tools/worldkit/build_pave_ids.py [--out DIR]

The paving's scan (kit_pave: cobbles set in earth) has no map that tells one stone from the next, so a yard could
not give each stone its own tone or let water lie round the stones. Its metalness channel (ORM blue) is empty: this
writes a number there instead. 0 is the bed between the stones; a stone is one value all over, 64 to 255, by chance.
kit_surface.gdshader's `yard` layer reads it (tone, and how high the stone stands in standing water); WorldKit
draws the paving with metalness off.

Works on the shipped maps (assets/world/kit/tex/kit_pave_{albedo,orm}_*.jpg), not on the 4K originals: the stones
are found on the 2K set (grey and unoccluded is stone; warm and saturated is earth), joined across the tile's edges,
and the same picture is reduced for the 1K and 512 sets. Running it again on its own output finds the same stones
(it reads red and green of the ORM and the albedo only) but numbers them from the same seed, so it is repeatable.
"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEX = os.path.join(ROOT, "assets", "world", "kit", "tex")
out = sys.argv[sys.argv.index("--out") + 1] if "--out" in sys.argv else TEX
os.makedirs(out, exist_ok=True)

alb = np.asarray(Image.open(os.path.join(TEX, "kit_pave_albedo_2k.jpg")).convert("RGB")).astype(np.float32) / 255.0
orm = np.asarray(Image.open(os.path.join(TEX, "kit_pave_orm_2k.jpg")).convert("RGB")).astype(np.float32) / 255.0
n = alb.shape[0]
mx, mn = alb.max(axis=2), alb.min(axis=2)
sat = (mx - mn) / np.maximum(mx, 1e-3)
# (smoothed, wrapped: a stone's own speckle must not cut it up)
sat = ndi.gaussian_filter(sat, 3.0, mode="wrap")
ao = ndi.gaussian_filter(orm[:, :, 0], 2.0, mode="wrap")
stone = (sat < 0.34) & (ao > 0.33)
# (the scan's weeds are green, not grey; the test above leaves them out. Open the mask so that stones that touch part.)
k = ndi.generate_binary_structure(2, 1)
core = ndi.binary_erosion(np.tile(stone, (3, 3)), k, iterations=5)[n:2 * n, n:2 * n]
lab, cnt = ndi.label(core)
# join what runs over the tile's edge
parent = list(range(cnt + 1))
def find(a):
    while parent[a] != a:
        parent[a] = parent[parent[a]]
        a = parent[a]
    return a
for a, b in list(zip(lab[0, :], lab[-1, :])) + list(zip(lab[:, 0], lab[:, -1])):
    if a and b:
        parent[find(int(a))] = find(int(b))
root = np.array([find(i) for i in range(cnt + 1)])
lab = root[lab]
sizes = np.bincount(lab.ravel(), minlength=cnt + 1)
rng = np.random.default_rng(5207)
val = rng.integers(64, 256, cnt + 1).astype(np.uint8)
val[0] = 0
val[sizes < 120] = 0          # chips and pebbles stay bed
ids = val[lab]
# grow each stone back to its edge (the mask before it was opened), taking the nearest stone's number
grown = ndi.grey_dilation(np.tile(ids, (3, 3)), footprint=ndi.iterate_structure(k, 6))[n:2 * n, n:2 * n]
ids = np.where(stone, grown, 0).astype(np.uint8)
print("stones: %d, of the tile %.0f%%" % (len(set(root[1:][sizes[1:] >= 120])), 100.0 * (ids > 0).mean()))
for size, tag in ((2048, "2k"), (1024, "1k"), (512, "512")):
    src = Image.open(os.path.join(TEX, "kit_pave_orm_%s.jpg" % tag)).convert("RGB")
    r, g, _ = src.split()
    b = Image.fromarray(ids).resize((size, size), Image.BOX)
    p = os.path.join(out, "kit_pave_orm_%s.jpg" % tag)
    # (4:4:4: the numbers must not bleed into the roughness beside them)
    Image.merge("RGB", (r, g, b)).save(p, quality=90, subsampling=0)
    print(p, os.path.getsize(p))
