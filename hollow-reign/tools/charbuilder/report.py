#!/usr/bin/env python3
"""Character Builder: cost table from the built files (markdown on stdout).
    python3 tools/charbuilder/report.py [ids...]
Triangles and draw calls come from the manifest; texture memory is computed per tier (import_settings.py) at
8 bits per texel plus mipmaps (ASTC 4x4 or ETC2 on a phone), counting each file once. Nothing here was measured on
a device."""
import os, sys, json, glob
from PIL import Image
import importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
spec = importlib.util.spec_from_file_location("imps", os.path.join(HERE, "import_settings.py"))
imps = importlib.util.module_from_spec(spec); spec.loader.exec_module(imps)


def tex_files(cid, info):
    out = {}
    for m in info["materials"].values():
        for k in ("albedo", "normal", "orm", "rsa"):
            f = m.get(k, "")
            if f:
                p = os.path.join(ROOT, f[6:]) if f.startswith("res://") else os.path.join(ROOT, "assets", "chars", cid, f)
                if os.path.exists(p):
                    out[p] = f.startswith("res://")
    return out


def main():
    ids = sys.argv[1:] or sorted(os.path.basename(d) for d in glob.glob(os.path.join(ROOT, "assets", "chars", "*")) if os.path.isdir(d))
    print("| Character | LOD0 tris | LOD1 tris | Meshes (draw calls) LOD0 / LOD1 | Face shapes | Shape data | Textures | Texture memory hero / phone / low | Of which shared with an existing suit | GLB LOD0 / LOD1 | Texture files |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for cid in ids:
        info = json.load(open(os.path.join(ROOT, "assets", "chars", cid, cid + ".json")))
        files = tex_files(cid, info)
        mem = {}
        shared = 0.0
        for tier, lim in imps.TIERS.items():
            tot = 0.0
            for p, ext in files.items():
                w, h = Image.open(p).size
                cap = 1024 if ext else lim[imps.kind(os.path.basename(p))]      # the suits' own files stay at the project default
                s = min(1.0, cap / max(w, h))
                b = w * s * h * s * 1.3333 / 1048576.0
                tot += b
                if ext and tier == "hero":
                    shared += b
            mem[tier] = tot
        drop = ("Beard", "Hair_cards", "eyelashes", "eyebrows", "tongue")
        n0 = len(info["meshes"])
        n1 = len([n for n in info["meshes"] if not n.startswith(drop)])
        shape_mb = sum(m["verts"] * m["shapes"] * 24 for m in info["meshes"].values()) / 1048576.0
        d = os.path.join(ROOT, "assets", "chars", cid)
        g0 = os.path.getsize(os.path.join(d, cid + ".glb")) / 1048576.0
        g1 = os.path.getsize(os.path.join(d, cid + "_lod1.glb")) / 1048576.0
        png = sum(os.path.getsize(p) for p in glob.glob(os.path.join(d, "*.png"))) / 1048576.0
        print("| %s | %d | %d | %d / %d | %d | %.1f MB | %d | %.0f / %.0f / %.0f MB | %.0f MB | %.1f / %.1f MB | %.0f MB |" % (
            cid, info["tris"], info["lod1_tris"], n0, n1, len(info["shapes"]), shape_mb, len(files), mem["hero"], mem["phone"], mem["low"], shared, g0, g1, png))


main()
