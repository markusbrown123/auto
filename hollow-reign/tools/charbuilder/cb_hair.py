"""Character Builder: hair and beard as alpha cards grown on the head mesh (our own generator; nothing licensed).

Each card is one quad rooted on a head triangle inside the beard or scalp mask (the same masks that paint the hair
into the skin's albedo, so the cards thicken a painted base and LOD1 simply drops them). Cards copy the skin weights
of the triangle they grow from and follow its face shapes, so a beard opens with the jaw.
Spec:  "beard_cards": {"count": 900, "length": 0.016, "width": 0.008, "lift": 35, "color": [..]}
       "hair_cards":  {"count": 1400, "length": 0.012, ...}
"""
import bpy, bmesh, math, os
import numpy as np
import cb_tex as T
import cb_skin as S


def strand_texture(path, size=256, cols=4, seed=1, strands=11):
    """RGBA: R shade, A coverage. `cols` clumps side by side; v = 0 at the root (bottom row of the array)."""
    rng = np.random.default_rng(seed)
    img = np.zeros((size, size, 4), dtype=np.float32)
    cw = size // cols
    v = np.linspace(0, 1, size)[:, None]
    x = np.arange(cw)[None, :]
    for c in range(cols):
        a = np.zeros((size, cw), dtype=np.float32)
        r = np.zeros((size, cw), dtype=np.float32)
        for s in range(strands):
            x0 = rng.uniform(0.18, 0.82) * cw
            lean = rng.uniform(-0.22, 0.22) * cw
            curl = rng.uniform(-0.10, 0.10) * cw
            ln = rng.uniform(0.6, 1.0)
            w = rng.uniform(1.6, 2.6) * size / 256
            cx = x0 + lean * v + curl * np.sin(v * rng.uniform(2, 5))
            d = np.abs(x - cx)
            cov = np.exp(-(d / w) ** 2) * (1 - T.smooth(v, ln * 0.7, ln)) * (0.75 + 0.25 * T.smooth(v, 0.0, 0.08))
            shade = rng.uniform(0.35, 1.0)
            gval = rng.uniform(0.0, 1.0)
            if s == 0:
                gk = np.full_like(a, gval)
            r = np.where(cov > a, shade, r)
            gk = np.where(cov > a, gval, gk) if s else np.full_like(a, gval)
            a = np.maximum(a, cov)
        img[:, c * cw:(c + 1) * cw, 0] = r
        img[:, c * cw:(c + 1) * cw, 3] = np.clip(a * 1.5, 0, 1)
        img[:, c * cw:(c + 1) * cw, 1] = gk          # G: each strand's own number; strands under the material's `grey` are grey
    img[..., 2] = img[..., 0]
    T.save(path, img)


def make_cards(ctx, cfg, name, kind, material):
    head, face, spec = ctx["head"], ctx["face"], ctx["spec"]
    rng = np.random.default_rng(int(cfg.get("seed", 7)))
    arr = T.mesh_arrays(head, None, None, ["scalp", "lips"])
    P, Nn, tv = arr["P"], arr["N"], arr["tri_v"]
    cen = P.mean(1)
    ncen = Nn.mean(1)
    ncen /= np.maximum(np.linalg.norm(ncen, axis=1, keepdims=True), 1e-6)
    h = face.to(cen)
    skin = spec.get("skin", {})
    if kind == "beard":
        m = S.beard_mask(h, face.pts, ncen, skin.get("beard", {})) * (1 - np.clip(arr["g_lips"].mean(1) * 3, 0, 1))
        inside = (np.abs(h[:, 0]) < abs(face.pts["mouth_l"][0]) * 1.15) * (h[:, 1] < face.pts["mouth"][1] - 0.22) * (np.abs(h[:, 2] - face.pts["mouth"][2]) < 0.6)
        m = m * (1 - inside)
    else:
        m = S.hair_mask(h, face.pts, arr["g_scalp"].mean(1), skin.get("hair_paint", {}))
    area = 0.5 * np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1)
    prob = area * np.clip(m, 0, 1) ** 1.5
    if prob.sum() <= 0:
        return None
    n = int(cfg.get("count", 800))
    pick = rng.choice(len(prob), size=n, p=prob / prob.sum())
    bary = rng.dirichlet([1, 1, 1], size=n).astype(np.float32)
    p = np.einsum("nk,nkd->nd", bary, P[pick])
    nn = np.einsum("nk,nkd->nd", bary, Nn[pick])
    nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-6)
    hp = face.to(p)
    # growth direction on the surface
    if kind == "beard":
        flow = np.tile(np.array([0.0, -0.25, -1.0], dtype=np.float32), (n, 1))
        flow[:, 0] = np.sign(hp[:, 0]) * 0.25 * np.clip(np.abs(hp[:, 0]), 0, 1)        # fans out from the chin a little
    else:
        # combed back and down from the forehead
        flow = np.stack([np.sign(hp[:, 0]) * 0.35, np.full(n, 0.9), -0.55 * np.ones(n)], 1).astype(np.float32)
    flow += rng.normal(0, float(cfg.get("mess", 0.22)), size=(n, 3)).astype(np.float32)
    g = flow - nn * np.sum(flow * nn, axis=1, keepdims=True)
    g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-6)
    lift = math.radians(float(cfg.get("lift", 32))) * rng.uniform(0.6, 1.3, size=(n, 1)).astype(np.float32)
    d = g * np.cos(lift) + nn * np.sin(lift)
    length = float(cfg.get("length", 0.015)) * rng.uniform(0.7, 1.25, size=(n, 1)).astype(np.float32)
    length = length * np.clip(m[pick], 0.35, 1)[:, None]                               # shorter at the edge of the mask
    side = np.cross(d, nn)
    side /= np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-6)
    roll = rng.uniform(-0.7, 0.7, size=(n, 1)).astype(np.float32)
    side = side * np.cos(roll) + nn * np.sin(roll)
    wdt = float(cfg.get("width", 0.008)) * 0.5 * rng.uniform(0.8, 1.2, size=(n, 1)).astype(np.float32)
    root = p - nn * 0.0008
    tip = root + d * length
    verts = np.stack([root - side * wdt, root + side * wdt, tip + side * wdt * 0.85, tip - side * wdt * 0.85], 1)     # [n,4,3]
    cols = 4
    col = rng.integers(0, cols, size=n)
    u0, u1 = col / cols + 0.004, (col + 1) / cols - 0.004
    uv = np.stack([np.stack([u0, np.zeros(n)], 1), np.stack([u1, np.zeros(n)], 1), np.stack([u1, np.ones(n)], 1), np.stack([u0, np.ones(n)], 1)], 1)

    me = bpy.data.meshes.new(name)
    me.from_pydata(verts.reshape(-1, 3).tolist(), [], [(i * 4, i * 4 + 1, i * 4 + 2, i * 4 + 3) for i in range(n)])
    me.uv_layers.new(name="UVMap")
    me.uv_layers[0].data.foreach_set("uv", uv.reshape(-1).astype(np.float32))
    for poly in me.polygons:
        poly.use_smooth = True
    # shade like the skin underneath, leaning a little along the strand
    vn = np.repeat(nn * 0.85 + d * 0.15, 4, axis=0)
    vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-6)
    me.normals_split_custom_set_from_vertices(vn.tolist())
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    # weights: those of the strongest corner of the triangle each card grows from
    src = tv[pick, np.argmax(bary, axis=1)]
    hv = head.data.vertices
    groups = {}
    for i in range(n):
        for ge in hv[src[i]].groups:
            if ge.weight < 0.02:
                continue
            gname = head.vertex_groups[ge.group].name
            if not gname.startswith("mixamorig"):
                continue
            grp = groups.get(gname) or obj.vertex_groups.new(name=gname)
            groups[gname] = grp
            grp.add([i * 4, i * 4 + 1, i * 4 + 2, i * 4 + 3], ge.weight, "REPLACE")
    # face shapes: each card moves with the point it grows from
    sk = head.data.shape_keys
    if sk:
        basis = np.zeros(len(hv) * 3, dtype=np.float32)
        sk.key_blocks[0].data.foreach_get("co", basis)
        basis = basis.reshape(-1, 3)
        made = False
        for kb in sk.key_blocks[1:]:
            co = np.zeros(len(hv) * 3, dtype=np.float32)
            kb.data.foreach_get("co", co)
            dl = (co.reshape(-1, 3) - basis)[tv[pick]]                 # [n,3,3]
            dp = np.einsum("nk,nkd->nd", bary, dl)
            if np.abs(dp).max() < 0.0003:
                continue
            if not made:
                obj.shape_key_add(name="Basis", from_mix=False)
                made = True
            nk = obj.shape_key_add(name=kb.name, from_mix=False)
            nk.data.foreach_set("co", (verts + dp[:, None, :]).reshape(-1).astype(np.float32))
    mat = bpy.data.materials.get(material) or bpy.data.materials.new(material)
    me.materials.append(mat)
    ctx["log"]("%s: %d cards, %d tris, %d shapes" % (name, n, n * 2, len(obj.data.shape_keys.key_blocks) - 1 if obj.data.shape_keys else 0))
    return obj


def build(ctx):
    spec, out, cid = ctx["spec"], [], ctx["cid"]
    mats = ctx["manifest"]["materials"]
    tex = cid + "_strands.png"
    made = False
    for key, name, mat in (("beard_cards", "Beard", "beard"), ("hair_cards", "Hair_cards", "hair")):
        cfg = spec.get(key)
        if not cfg:
            continue
        obj = make_cards(ctx, cfg, name, "beard" if key == "beard_cards" else "hair", mat)
        if obj is None:
            continue
        out.append(obj)
        if not made and not ctx["notex"]:
            strand_texture(os.path.join(ctx["out"], tex), 256)
        made = True
        mats[mat] = {"kind": "cards", "albedo": tex, "tint": cfg.get("color", spec.get("hair_color", [0.3, 0.16, 0.09])),
                     "grey": cfg.get("grey", 0.0), "alpha_cut": cfg.get("alpha_cut", 0.3), "rough": cfg.get("rough", 0.6), "shine": cfg.get("shine", 0.18)}
    return out
