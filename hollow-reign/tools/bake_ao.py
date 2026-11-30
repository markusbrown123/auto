#!/usr/bin/env python3
"""Bakes ambient occlusion from a model's own mesh into the red channel of its packed ORM texture
(occlusion, roughness, metal), on the model's own UVs. Roughness and metal are not touched.

    python3 tools/bake_ao.py                      # the default set (knights, foes, weapons, shields, Courtyard props)
    python3 tools/bake_ao.py knight_m_v4 cls_giant
    python3 tools/bake_ao.py --hilts              # the gear hilts (assets/models/gear/hilts, meshes in art/gear_hilts_src/)

The texture Godot extracted beside the model (assets/models/<model>_ORM_<id>.jpg) is replaced in place, so its
import settings stay as they are. The ORIGINAL file is first copied, once, to art/textures_original/ and every bake
starts from that copy: running the tool again does not stack bakes, and the originals stay available (Unreal).

Method: random points on the surface in proportion to their UV area, 64 cosine-weighted rays from each over the
hemisphere of the (smooth) normal, reaching 9% of the model's size (plate overlaps, creases, the armpit; not the other
leg), each hit weighted by how near it is. Rays by Embree (pip install trimesh embreex). The result is averaged per
texel at 1024, softened a little, spread past the edges of the UV islands, and enlarged to the texture's size.
"""
import glob, os, shutil, sys, time
import numpy as np
from PIL import Image
from scipy import ndimage
import trimesh
from embreex import rtcore_scene as rtcs
from embreex.mesh_construction import TriangleMesh

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODELS = os.path.join(ROOT, "assets", "models")
KEEP = os.path.join(ROOT, "art", "textures_original")
RES = 1024
RAYS = 64
REACH = 0.09        # of the bounding box's diagonal
DEFAULT = ["knight_*", "ashen_sentinel", "cls_*", "cathedral_beast", "crimson_widow", "devourer", "forgotten_monarch",
           "frostbound_king", "gravewarden", "hollow_executioner", "pale_huntsman", "merchant_v1", "witness_relic",
           "w_*", "s_*", "env_gate", "env_statue", "env_statue_head", "env_rubble", "env_banner", "env_brazier",
           "env_wall", "env_tower", "env_pillar", "env_chest", "env_tree", "env_obelisk", "env_road_dead_tree",
           "env_road_gatehouse", "env_th_*", "env_bw_cart"]


def load_mesh(path):
    """Vertices (world), faces, UVs (v down, as the image) and vertex normals of every textured mesh in the file."""
    sc = trimesh.load(path, force="scene", process=False)
    vs, fs, uvs, ns, off = [], [], [], [], 0
    for name in sc.graph.nodes_geometry:
        tf, gname = sc.graph[name]
        g = sc.geometry[gname]
        uv = getattr(g.visual, "uv", None)
        if uv is None or len(uv) != len(g.vertices):
            continue
        v = trimesh.transformations.transform_points(g.vertices, tf)
        n = np.asarray(g.vertex_normals) @ np.linalg.inv(tf[:3, :3])
        vs.append(v); fs.append(np.asarray(g.faces) + off); ns.append(n)
        uvs.append(np.column_stack([uv[:, 0], 1.0 - uv[:, 1]]))      # (trimesh turns v up on load)
        off += len(v)
    if not vs:
        return None
    n = np.vstack(ns)
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    return np.vstack(vs).astype(np.float64), np.vstack(fs), np.vstack(uvs) % 1.0001, n


def bake(v, f, uv, n, res=RES, rays=RAYS, seed=1):
    rng = np.random.default_rng(seed)
    tri_uv = uv[f]
    e1, e2 = tri_uv[:, 1] - tri_uv[:, 0], tri_uv[:, 2] - tri_uv[:, 0]
    area = 0.5 * np.abs(e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0])
    # about 2.5 points a texel, and at least 3 a triangle so that slivers are not left empty
    want = np.maximum(3, np.ceil(area * res * res * 2.5)).astype(np.int64)
    want = np.minimum(want, 4000)
    tri = np.repeat(np.arange(len(f)), want)
    r1, r2 = np.sqrt(rng.random(len(tri))), rng.random(len(tri))
    b = np.column_stack([1 - r1, r1 * (1 - r2), r1 * r2])
    P = np.einsum("ij,ijk->ik", b, v[f[tri]])
    N = np.einsum("ij,ijk->ik", b, n[f[tri]])
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    T = np.einsum("ij,ijk->ik", b, uv[f[tri]])
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12)
    G = fn[tri]
    G *= np.where(np.einsum("ij,ij->i", G, N) < 0.0, -1.0, 1.0)[:, None]
    diag = float(np.linalg.norm(v.max(0) - v.min(0)))
    reach = REACH * diag
    O = (P + G * diag * 4e-4).astype(np.float32)
    # a frame round each normal
    a = np.where(np.abs(N[:, [0]]) < 0.9, [[1.0, 0, 0]], [[0, 1.0, 0]])
    U = np.cross(N, a); U /= np.linalg.norm(U, axis=1, keepdims=True)
    W = np.cross(N, U)
    scene = rtcs.EmbreeScene()
    TriangleMesh(scene, v.astype(np.float32), f.astype(np.int32))
    occ = np.zeros(len(P), np.float32)
    for k in range(rays):
        u1 = (k + rng.random(len(P))) / rays          # stratified in the polar angle
        u2 = rng.random(len(P))
        r, ph = np.sqrt(u1), 2 * np.pi * u2
        D = (U * (r * np.cos(ph))[:, None] + W * (r * np.sin(ph))[:, None] + N * np.sqrt(1 - u1)[:, None]).astype(np.float32)
        d = scene.run(O, D, dists=np.full(len(P), reach, np.float32), query="DISTANCE")
        occ += np.where(d < reach, 1.0 - (d / reach) ** 2, 0.0).astype(np.float32)
    ao = 1.0 - occ / rays
    x = np.clip((T[:, 0] * res).astype(np.int64), 0, res - 1)
    y = np.clip((T[:, 1] * res).astype(np.int64), 0, res - 1)
    s = np.zeros((res, res)); w = np.zeros((res, res))
    np.add.at(s, (y, x), ao); np.add.at(w, (y, x), 1.0)
    # soften within the islands only, then carry the edge values outward
    sb, wb = ndimage.gaussian_filter(s, 0.9), ndimage.gaussian_filter(w, 0.9)
    have = w > 0
    img = np.where(have, sb / np.maximum(wb, 1e-9), 0.0)
    idx = ndimage.distance_transform_edt(~have, return_distances=False, return_indices=True)
    img = img[idx[0], idx[1]]
    return np.clip(img, 0.0, 1.0), have.mean(), len(P)


def fix_sentinel(a, color_path):
    """The Ashen Sentinel's generated maps say glossy non-metal (roughness 0.17..0.39, metal 0.11..0.34, the two maps
    nearly the same picture): wet plastic. It is burnt, rusted iron: rough (0.5..0.9, keeping the map's own light and
    dark), not a metal except where the map's brightest few per cent say the iron is worn bare; the ember cracks
    (bright, saturated in the colour map) are neither smooth nor metal."""
    g = a[..., 1].astype(np.float32) / 255.0
    b = a[..., 2].astype(np.float32) / 255.0
    rough = np.clip(0.6 + 1.2 * (g - np.median(g)), 0.5, 0.9)
    lo, hi = np.percentile(b, 88), np.percentile(b, 97)
    metal = np.clip((b - lo) / max(hi - lo, 1e-3), 0.0, 1.0)
    if color_path:
        c = np.asarray(Image.open(color_path).convert("RGB").resize(a.shape[1::-1], Image.BILINEAR), np.float32) / 255.0
        ember = np.clip((c.max(2) - c.min(2) - 0.35) * 6.0, 0, 1) * np.clip((c.max(2) - 0.45) * 6.0, 0, 1)
        rough = rough * (1 - ember) + 0.9 * ember
        metal *= 1 - ember
    a[..., 1] = (rough * 255 + 0.5).astype(np.uint8)
    a[..., 2] = (metal * 255 + 0.5).astype(np.uint8)

## Models whose roughness and metal maps are corrected as well (from the preserved original, like the occlusion).
FIX = {"ashen_sentinel": fix_sentinel}


def write(orm_path, ao):
    os.makedirs(KEEP, exist_ok=True)
    keep = os.path.join(KEEP, os.path.basename(orm_path))
    if not os.path.exists(keep):
        shutil.copy2(orm_path, keep)
    src = Image.open(keep).convert("RGB")
    a = np.asarray(src).copy()
    big = np.asarray(Image.fromarray((ao * 255).astype(np.uint8)).resize(src.size, Image.BICUBIC), np.float32) / 255.0
    a[..., 0] = np.clip(a[..., 0].astype(np.float32) * big, 0, 255).astype(np.uint8)
    for model, fix in FIX.items():
        if os.path.basename(orm_path).startswith(model + "_ORM_"):
            col = [c for c in glob.glob(os.path.join(os.path.dirname(orm_path), model + "_Color_*")) if not c.endswith(".import")]
            fix(a, col[0] if col else None)
    ext = os.path.splitext(orm_path)[1].lower()
    if ext in (".jpg", ".jpeg"):
        Image.fromarray(a).save(orm_path, quality=90, subsampling=2)     # (4:2:0, as the originals: the textures are imported at half size anyway)
    else:
        Image.fromarray(a).save(orm_path)
    return a[..., 0]


def one(glb, orm):
    t0 = time.time()
    m = load_mesh(glb)
    if m is None:
        print("  no textured mesh in", glb); return
    ao, cover, pts = bake(*m)
    red = write(orm, ao)
    print("%-28s %6dk tris  %5.1fM rays  UV cover %2.0f%%  AO 5%%..50%%..95%% = %.2f %.2f %.2f  %.0f s" % (
        os.path.basename(glb)[:-4], len(m[1]) // 1000, pts * RAYS / 1e6, cover * 100,
        *(np.percentile(red, [5, 50, 95]) / 255.0), time.time() - t0), flush=True)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "--hilts" in sys.argv:
        for orm in sorted(glob.glob(os.path.join(MODELS, "gear", "hilts", "hilt_*_orm.jpg"))):
            name = os.path.basename(orm)[:-len("_orm.jpg")]
            glb = os.path.join(ROOT, "art", "gear_hilts_src", name + ".glb")
            if os.path.exists(glb) and (not args or name in args):
                one(glb, orm)
        return
    done = set()
    for pat in (args or DEFAULT):
        for glb in sorted(glob.glob(os.path.join(MODELS, pat + ".glb"))):
            stem = glb[:-4]
            orms = glob.glob(stem + "_ORM_*.jpg") + glob.glob(stem + "_ORM_*.png")
            if glb in done or len(orms) != 1:
                if len(orms) != 1 and glb not in done:
                    print("  skipped (ORM textures found: %d)" % len(orms), os.path.basename(glb))
                continue
            done.add(glb)
            one(glb, orms[0])


if __name__ == "__main__":
    main()
