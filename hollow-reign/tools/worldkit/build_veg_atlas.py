#!/usr/bin/env python3
"""World Builder, vegetation (v3): two 1K card atlases composed from ambientCG's CC0 leaf and grass scans.

  python3 -B tools/worldkit/build_veg_atlas.py [--preview FILE]

  assets/world/kit/tex/kit_veg_a_albedo_1k.png   RGBA, four 512 cells: ivy_a (dense), ivy_b (ragged), ivy_c (hanging), twigs
  assets/world/kit/tex/kit_veg_b_albedo_1k.png   RGBA, four 512 cells: grass_a, grass_b, grass_dry (with seed heads), weed
Cells are numbered left to right, top row first (the same numbers as tools/worldkit/build_veg.py's cards).
Sources (art/world_src/ambientcg/, restored by tools/fetch_polyhaven.py): LeafSet017 (ivy leaves), Foliage001 (grass
blades), Foliage002 (seed heads), Foliage003 (grass plants). The single scanned leaves and blades are cut out by their
opacity maps and laid into whole cards here: ivy leaves along drawn stems, back layers darker; blades fanned from a foot.
The twig cell is drawn (a branching walk), not scanned. Colour under the transparent parts is the cards' mean colour, so
mipmaps do not darken the edges.
"""
import os, sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "world_src", "ambientcg")
OUT = os.path.join(ROOT, "assets", "world", "kit", "tex")
C = 1024          # a cell is composed at 1024 and stored at 512


def cutouts(asset, min_px=3000):
    """Every separate leaf or blade of an ambientCG atlas as an RGBA image, cropped."""
    col = Image.open(os.path.join(SRC, asset, asset + "_2K-JPG_Color.jpg")).convert("RGB")
    op = Image.open(os.path.join(SRC, asset, asset + "_2K-JPG_Opacity.jpg")).convert("L")
    lab, n = ndimage.label(np.asarray(op) > 110)
    out = []
    for sl in ndimage.find_objects(lab):
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if h * w < min_px:
            continue
        box = (sl[1].start, sl[0].start, sl[1].stop, sl[0].stop)
        im = col.crop(box).convert("RGBA")
        im.putalpha(op.crop(box))
        out.append(im)
    return out


def shade(im, k, tint=(1, 1, 1)):
    a = np.asarray(im, np.float32).copy()
    a[..., :3] *= np.array(tint, np.float32) * k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def paste(cell, im, cx, cy, angle, size, foot=False):
    """`im` scaled so its longer side is `size`, turned by `angle` (degrees), its middle (or its foot) at (cx, cy)."""
    s = size / max(im.size)
    im = im.resize((max(1, int(im.size[0] * s)), max(1, int(im.size[1] * s))), Image.LANCZOS)
    if foot:
        # turn about the middle of the bottom edge: pad so that point is the image's middle
        w, h = im.size
        pad = Image.new("RGBA", (w, h * 2), (0, 0, 0, 0))
        pad.paste(im, (0, 0))
        im = pad
    im = im.rotate(angle, expand=True, resample=Image.BICUBIC)
    cell.alpha_composite(im, (int(cx - im.size[0] / 2), int(cy - im.size[1] / 2))) if 0 <= int(cx - im.size[0] / 2) and int(cx - im.size[0] / 2) + im.size[0] <= C and 0 <= int(cy - im.size[1] / 2) and int(cy - im.size[1] / 2) + im.size[1] <= C else _clip_paste(cell, im, int(cx - im.size[0] / 2), int(cy - im.size[1] / 2))


def _clip_paste(cell, im, x, y):
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + im.size[0], C), min(y + im.size[1], C)
    if x1 <= x0 or y1 <= y0:
        return
    cell.alpha_composite(im.crop((x0 - x, y0 - y, x1 - x, y1 - y)), (x0, y0))


def stem_walk(rng, x, y, ang, steps, step, wobble):
    pts = [(x, y)]
    for _ in range(steps):
        ang += rng.uniform(-wobble, wobble)
        x += math.cos(ang) * step; y += math.sin(ang) * step
        pts.append((x, y))
    return pts


def ivy(leaves, seed, kind):
    rng = random.Random(seed)
    cell = Image.new("RGBA", (C, C), (0, 0, 0, 0))
    d = ImageDraw.Draw(cell)
    stems = []
    if kind == "hang":
        for i in range(7):
            x = rng.uniform(0.1, 0.9) * C
            stems.append(stem_walk(rng, x, 0, math.pi / 2, rng.randint(9, 22), 46, 0.22))
    else:
        n = 15 if kind == "dense" else 9
        for i in range(n):
            x, y = rng.uniform(0.15, 0.85) * C, rng.uniform(0.5, 1.0) * C
            stems.append(stem_walk(rng, x, y, -math.pi / 2 + rng.uniform(-0.7, 0.7), rng.randint(8, 16), 52, 0.42))
        if kind == "ragged":
            for i in range(4):
                stems.append(stem_walk(rng, rng.uniform(0.2, 0.8) * C, 0.45 * C, math.pi / 2, rng.randint(6, 10), 46, 0.2))
    for pts in stems:
        d.line(pts, fill=(58, 44, 30, 255), width=6, joint="curve")
    spots = []
    for pts in stems:
        for (x, y) in pts:
            for _ in range(3 if kind == "dense" else 2):
                spots.append((x + rng.uniform(-70, 70), y + rng.uniform(-70, 70)))
    rng.shuffle(spots)
    margin = 70
    k = len(spots)
    for i, (x, y) in enumerate(spots):
        if not (margin < x < C - margin and (kind == "hang" or margin < y) and y < C - margin):
            continue
        depth = i / max(k - 1, 1)               # the first laid are at the back: darker and bluer
        im = shade(rng.choice(leaves), 0.42 + 0.5 * depth, (0.92, 1.0, 0.9))
        paste(cell, im, x, y, rng.uniform(0, 360), rng.uniform(105, 175))
    return cell


def grass(blades, heads, seed, kind):
    rng = random.Random(seed)
    cell = Image.new("RGBA", (C, C), (0, 0, 0, 0))
    n = {"a": 46, "b": 60, "dry": 34}[kind]
    order = sorted(range(n), key=lambda i: rng.random())
    for j, i in enumerate(order):
        depth = j / (n - 1)
        spread = 0.16 if kind != "b" else 0.26
        x = C * (0.5 + rng.gauss(0, spread * 0.5))
        ang = rng.gauss(0, 13 if kind != "b" else 22) + (x / C - 0.5) * -70
        hgt = C * (rng.uniform(0.5, 0.94) if kind != "b" else rng.uniform(0.3, 0.62))
        tint = (1.0, 1.0, 0.85) if kind != "dry" else (1.5, 1.25, 0.7)
        im = shade(rng.choice(blades), 0.5 + 0.55 * depth, tint)
        # (a blade is thin: widened a little so it survives the 512 cell and its mipmaps)
        im = im.resize((int(im.size[0] * 1.8), im.size[1]), Image.LANCZOS)
        paste(cell, im, x, C - 6, ang, hgt, foot=True)
    if kind == "dry":
        for i in range(7):
            x = C * (0.5 + rng.gauss(0, 0.1))
            paste(cell, shade(rng.choice(heads), 1.0, (1.1, 1.05, 0.9)), x, C - 6, rng.gauss(0, 9) + (x / C - 0.5) * -50, C * rng.uniform(0.8, 0.97), foot=True)
    return cell


def weed(plants, blades, seed):
    rng = random.Random(seed)
    cell = Image.new("RGBA", (C, C), (0, 0, 0, 0))
    for i in range(9):
        x = C * (0.5 + rng.gauss(0, 0.12))
        im = rng.choice(plants)
        im = im.resize((int(im.size[0] * 1.5), im.size[1]), Image.LANCZOS)
        paste(cell, shade(im, 0.7 + 0.04 * i, (0.95, 1.0, 0.8)), x, C - 6, rng.gauss(0, 10) + (x / C - 0.5) * -60, C * rng.uniform(0.6, 0.95), foot=True)
    for i in range(18):
        x = C * (0.5 + rng.gauss(0, 0.14))
        im = rng.choice(blades)
        im = im.resize((int(im.size[0] * 1.8), im.size[1]), Image.LANCZOS)
        paste(cell, shade(im, 0.6 + 0.02 * i, (1.0, 1.0, 0.8)), x, C - 6, rng.gauss(0, 20) + (x / C - 0.5) * -70, C * rng.uniform(0.25, 0.45), foot=True)
    return cell


def twigs(seed):
    """Dead twigs, drawn: a branch from the bottom middle, forking; pale grey-brown bark."""
    rng = random.Random(seed)
    cell = Image.new("RGBA", (C, C), (0, 0, 0, 0))
    d = ImageDraw.Draw(cell)
    def grow(x, y, ang, length, width, depth):
        steps = max(2, int(length / 40))
        pts = [(x, y)]
        for _ in range(steps):
            ang += rng.uniform(-0.2, 0.2)
            x += math.cos(ang) * 40; y += math.sin(ang) * 40
            pts.append((x, y))
            if depth < 5 and rng.random() < 0.5:
                grow(x, y, ang + rng.choice((-1, 1)) * rng.uniform(0.35, 0.9), length * rng.uniform(0.45, 0.7), max(2, width * 0.6), depth + 1)
        g = rng.randint(70, 105)
        d.line(pts, fill=(g, int(g * 0.9), int(g * 0.78), 255), width=int(max(2, width)), joint="curve")
        if depth < 5 and length > 90:
            for s in (-1, 1):
                grow(x, y, ang + s * rng.uniform(0.2, 0.6), length * 0.6, max(2, width * 0.6), depth + 1)
    for x0, a0 in ((0.5, -1.57), (0.42, -1.9), (0.58, -1.25)):
        grow(C * x0, C - 4, a0, 330, 16, 0)
    return cell


def finish(cells, name):
    sheet = Image.new("RGBA", (C * 2, C * 2), (0, 0, 0, 0))
    for i, c in enumerate(cells):
        sheet.alpha_composite(c, ((i % 2) * C, (i // 2) * C))
    sheet = sheet.resize((1024, 1024), Image.LANCZOS)
    a = np.asarray(sheet, np.float32)
    al = a[..., 3:4] / 255.0
    out = a.copy()
    for i in range(4):                               # each cell bled with its own mean colour
        ys, xs = slice((i // 2) * 512, (i // 2) * 512 + 512), slice((i % 2) * 512, (i % 2) * 512 + 512)
        w = al[ys, xs]
        mean = (a[ys, xs, :3] * w).sum((0, 1)) / max(float(w.sum()), 1.0)
        out[ys, xs, :3] = a[ys, xs, :3] * w + mean * (1.0 - w)
    img = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")
    p = os.path.join(OUT, name + "_albedo_1k.png")
    img.save(p, optimize=True)
    print("%s  %.2f MB, coverage per cell %s" % (name, os.path.getsize(p) / 1e6, ["%.0f%%" % (100 * al[(i // 2) * 512:(i // 2) * 512 + 512, (i % 2) * 512:(i % 2) * 512 + 512].mean()) for i in range(4)]))
    return img


if __name__ == "__main__":
    leaves = cutouts("LeafSet017", 20000)
    blades = [b for b in cutouts("Foliage001") if b.size[1] > b.size[0] * 3]
    heads = [b for b in cutouts("Foliage002") if b.size[1] > 1000]
    plants = [b for b in cutouts("Foliage003") if b.size[1] > 400]
    print("cut out: %d ivy leaves, %d blades, %d seed heads, %d plants" % (len(leaves), len(blades), len(heads), len(plants)))
    a = finish([ivy(leaves, 3, "dense"), ivy(leaves, 8, "ragged"), ivy(leaves, 5, "hang"), twigs(2)], "kit_veg_a")
    b = finish([grass(blades, heads, 1, "a"), grass(blades, heads, 4, "b"), grass(blades, heads, 6, "dry"), weed(plants, blades, 9)], "kit_veg_b")
    if "--preview" in sys.argv:
        pv = Image.new("RGB", (2048, 1024), (70, 30, 70))
        pv.paste(a, (0, 0), a.split()[3]); pv.paste(b, (1024, 0), b.split()[3])
        pv.save(sys.argv[sys.argv.index("--preview") + 1], quality=88)
