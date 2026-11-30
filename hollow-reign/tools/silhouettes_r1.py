#!/usr/bin/env python3
"""Silhouette strips for concept round 1 (free, local): each character's current in-game silhouette beside the
silhouettes of the concept variants' full-body figures.

    tools/silhouettes_r1.py <game_sil_dir> <masters_dir> <out_dir>

<game_sil_dir> holds <who>_front.png / <who>_side.png rendered from the game (black figure on white, see
marketing/concepts_r1/README.md for the capture). <masters_dir> holds the concept PNGs (tools/concepts_r1.py).
Concept figures are found by flood-filling the plain studio background from the image border; a figure is a
connected shape at least 55% of the image tall that does not touch the bottom edge and is not a portrait panel. Everything is scaled to one figure height, so relative build and proportion can be compared."""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage

H = 300            # figure height in the strip
PAD = 14

def concept_mask(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    h, w, _ = im.shape
    border = np.concatenate([im[:8].reshape(-1, 3), im[-8:].reshape(-1, 3), im[:, :8].reshape(-1, 3), im[:, -8:].reshape(-1, 3)])
    bg = np.median(border, axis=0)
    # background-like: close to the studio grey in colour and in brightness (soft shadows on the floor count as background)
    d = np.sqrt(((im - bg) ** 2).sum(axis=2))
    like = d < 26
    lab, _ = ndimage.label(like)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bgm = np.isin(lab, list(edge))
    fig = ~bgm
    fig = ndimage.binary_opening(fig, iterations=2)
    fig = ndimage.binary_fill_holes(fig)
    return fig

def figures(mask):
    """Full-body figures, left to right: connected shapes at least 55% of the image tall that do not touch the bottom
    edge or the sides, are at least 1.3 times as tall as wide, and are not a portrait panel (a panel has a straight vertical side over its whole lower half)."""
    h, w = mask.shape
    lab, n = ndimage.label(mask)
    out = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        fig = lab[sl] == i
        fh, fw = fig.shape
        if fh < 0.55 * h or sl[0].stop >= h - 4 or sl[1].stop >= w - 4 or sl[1].start <= 4 or fw < 30 or fh < 1.3 * fw:
            continue
        low = fig[fh // 2:]
        left = np.argmax(low, axis=1)
        right = fw - 1 - np.argmax(low[:, ::-1], axis=1)
        straight = max((left <= 2).mean(), (right >= fw - 3).mean())
        if straight > 0.6:
            continue
        out.append((sl[1].start, fig))
    return [f for _, f in sorted(out, key=lambda t: t[0])]

def game_mask(path):
    a = np.asarray(Image.open(path).convert("L"))
    m = a < 128
    rows, cols = np.where(m.any(axis=1))[0], np.where(m.any(axis=0))[0]
    return m[rows[0]:rows[-1] + 1, cols[0]:cols[-1] + 1]

def to_img(m, col):
    s = H / m.shape[0]
    im = Image.fromarray((~m * 255).astype(np.uint8)).resize((max(1, int(m.shape[1] * s)), H), Image.LANCZOS)
    rgb = Image.new("RGB", im.size, (255, 255, 255))
    rgb.paste(Image.new("RGB", im.size, col), mask=Image.eval(im, lambda v: 255 - v))
    return rgb

def strip(groups):
    """groups: [(label, [masks], colour)]; returns one image with a thin gap between groups."""
    tiles = []
    for _, ms, col in groups:
        tiles.append([to_img(m, col) for m in ms])
    w = sum(sum(t.width + PAD for t in g) + 3 * PAD for g in tiles) + PAD
    out = Image.new("RGB", (w, H + 2 * PAD), (255, 255, 255))
    x = PAD
    for g in tiles:
        for t in g:
            out.paste(t, (x, PAD))
            x += t.width + PAD
        x += 3 * PAD
    return out

ROWS = {
    # row: (game silhouettes [file stems], concept ids)
    "monarch": (["monarch_side", "monarch_front"], ["c1_monarch_a", "c1_monarch_b", "c1_monarch_c"]),
    "orren": (["orren_side", "orren_front"], ["c6_orren_a", "c6_orren_b", "c6_orren_c"]),
    "family": (["knight_m_front", "knight_m_side"], ["c3_family_a", "c3_family_b", "c3_family_c"]),
    "elin": (["knight_f_front", "knight_f_side"], ["c4_elin_a", "c4_elin_b", "c4_elin_c"]),
    "sentinel": (["sentinel_side", "sentinel_front"], ["c8_sentinel_a", "c8_sentinel_b"]),
}

if __name__ == "__main__":
    gdir, mdir, odir = sys.argv[1:4]
    os.makedirs(odir, exist_ok=True)
    for row, (gs, cs) in ROWS.items():
        groups = [("game", [game_mask(os.path.join(gdir, g + ".png")) for g in gs], (150, 30, 30))]
        for c in cs:
            p = os.path.join(mdir, c + ".png")
            if os.path.exists(p):
                f = figures(concept_mask(p))
                print(row, c, "figures:", len(f))
                groups.append((c, f, (20, 20, 20)))
        strip(groups).save(os.path.join(odir, "sil_%s.png" % row), optimize=True)
