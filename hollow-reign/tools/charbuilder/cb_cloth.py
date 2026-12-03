"""Character Builder: clothes made from the body itself (ours; nothing licensed).

A garment is a copy of a region of the skin, pushed out, smoothed and (for legs and sleeves) drawn towards a tube so it
hangs like cloth and not like paint. It keeps the body's skin weights, so every animation that moves the body moves
the garment the same way, and the body faces it covers are deleted, so clothes cost almost no triangles. An apron is
a flat panel hung from the chest and hips. Textures are baked by cb_tex from 3D patterns: weave, folds at the joints,
quilting, cracked leather, soot.

Spec:  "clothes": [{"type": "shirt", "sleeve": 0.3, "style": {...}}, {"type": "trousers"}, {"type": "boots"},
                   {"type": "waistcoat"}, {"type": "belt"}, {"type": "cap"}, {"type": "apron"}]
"""
import bpy, bmesh, os, math
import numpy as np
import cb_tex as T

STYLES = {
    "linen": {"color": [0.74, 0.69, 0.58], "weave": 1.0, "weave_f": 1700.0, "fold": 1.0, "rough": 0.88, "dirt": 0.5},
    "wool": {"color": [0.22, 0.20, 0.17], "weave": 0.7, "weave_f": 900.0, "fold": 0.8, "rough": 0.95, "dirt": 0.4, "fuzz": 1.0},
    "leather": {"color": [0.20, 0.13, 0.085], "crack": 1.0, "fold": 0.4, "rough": 0.55, "dirt": 0.6, "scuff": 1.0},
    "quilt": {"color": [0.20, 0.165, 0.135], "weave": 0.5, "weave_f": 1300.0, "quilt": 1.0, "fold": 0.3, "rough": 0.9, "dirt": 0.5},
    "apron": {"color": [0.30, 0.185, 0.11], "crack": 0.8, "fold": 0.5, "rough": 0.6, "dirt": 1.0, "scuff": 1.0, "soot": 1.0},
    "boot": {"color": [0.13, 0.095, 0.07], "crack": 0.9, "fold": 0.6, "rough": 0.5, "dirt": 0.9, "scuff": 1.0},
    "gambeson": {"color": [0.16, 0.17, 0.20], "weave": 0.6, "weave_f": 1200.0, "quilt_v": 1.0, "fold": 0.4, "rough": 0.92, "dirt": 0.3},
    "gold": {"color": [0.86, 0.62, 0.24], "rough": 0.32, "metal": 1.0, "scuff": 0.3, "dirt": 0.2},
    "mantle": {"color": [0.07, 0.085, 0.16], "weave": 0.6, "weave_f": 1100.0, "fold": 1.2, "rough": 0.9, "dirt": 0.2, "fuzz": 0.6},
}
TORSO = ["Hips", "Spine", "Spine1", "Spine2", "LeftShoulder", "RightShoulder", "Neck"]


class Body:
    def __init__(self, obj, arm):
        self.obj = obj
        me = obj.data
        nv = len(me.vertices)
        self.co = np.array([v.co[:] for v in me.vertices], dtype=np.float32)
        self.no = np.array([v.normal[:] for v in me.vertices], dtype=np.float32)
        names = [g.name for g in obj.vertex_groups]
        best = np.zeros(nv, dtype=np.float32)
        self.dom = np.array([""] * nv, dtype=object)
        for v in me.vertices:
            for g in v.groups:
                n = names[g.group]
                if n.startswith("mixamorig:") and g.weight > best[v.index]:
                    best[v.index] = g.weight
                    self.dom[v.index] = n[10:]
        self.J = {b.name[10:]: np.array(b.head_local[:], dtype=np.float32) for b in arm.data.bones}
        self.T = {b.name[10:]: np.array(b.tail_local[:], dtype=np.float32) for b in arm.data.bones}

    def along(self, bone):
        a, b = self.J[bone], self.T[bone]
        ab = b - a
        return ((self.co - a) @ ab) / float(ab @ ab)

    def isin(self, names):
        return np.isin(self.dom, names)


def region(B, typ, cfg):
    co, dom = B.co, B.dom
    z = co[:, 2]
    waist = float(B.J["Spine"][2]) + float(cfg.get("waist", 0.0))
    neck = float(B.J["Neck"][2])
    sides = ("Left", "Right")
    if typ in ("shirt", "gambeson"):
        m = B.isin(["Spine", "Spine1", "Spine2", "LeftShoulder", "RightShoulder", "LeftArm", "RightArm"]) & (z > waist - 0.05)
        m |= B.isin(["Hips"]) & (z > waist - 0.05)
        m |= B.isin(["Neck"]) & (z < neck + float(cfg.get("collar", 0.02)))
        sl = float(cfg.get("sleeve", 0.3))
        for s in sides:
            m |= (dom == s + "ForeArm") & (B.along(s + "ForeArm") < sl)
        if "above" in cfg:              # only a collar and yoke (the rest is under armour)
            m &= z > neck - float(cfg["above"])
        v = float(cfg.get("vneck", 0.0))
        if v > 0:
            front = B.no[:, 1] < -0.2
            m &= ~(front & (np.abs(co[:, 0]) < (z - (neck - v)) * 0.55) & (z > neck - v))
        return m
    if typ == "trousers":
        m = B.isin(["Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]) & (z < waist + 0.02)
        m |= B.isin(["Spine"]) & (z < waist + 0.02)
        return m
    if typ == "boots":
        m = B.isin(["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"])
        top = float(cfg.get("top", 0.5))
        for s in sides:
            m |= (dom == s + "Leg") & (B.along(s + "Leg") > top)
        return m
    if typ == "waistcoat":
        sh = abs(float(B.J["LeftArm"][0]))
        m = B.isin(["Spine", "Spine1", "Spine2", "LeftShoulder", "RightShoulder", "Hips"]) & (z > waist - 0.09) & (np.abs(co[:, 0]) < sh - 0.012) & (z < neck - 0.05)
        front = B.no[:, 1] < -0.1
        return m
    if typ == "belt":
        zb = waist - 0.035 + float(cfg.get("drop", 0.0))
        return B.isin(["Hips", "Spine", "Spine1"]) & (np.abs(z - zb) < float(cfg.get("width", 0.03)))
    if typ == "gloves":
        m = np.zeros(len(co), dtype=bool)
        for s in sides:
            m |= np.array([str(d).startswith(s + "Hand") for d in dom])
            m |= (dom == s + "ForeArm") & (B.along(s + "ForeArm") > float(cfg.get("cuff", 0.75)))
        return m
    raise ValueError(typ)


def copy_faces(src, vmask, name, uv_name="UVMap"):
    """A new object from the faces of `src` whose vertices are all in vmask; keeps UVs and mixamorig weights."""
    me = src.data
    faces = [p for p in me.polygons if all(vmask[i] for i in p.vertices)]
    used = sorted({i for p in faces for i in p.vertices})
    remap = {o: n for n, o in enumerate(used)}
    nm = bpy.data.meshes.new(name)
    nm.from_pydata([me.vertices[i].co[:] for i in used], [], [[remap[i] for i in p.vertices] for p in faces])
    uvs = me.uv_layers[uv_name].data
    nm.uv_layers.new(name="UVMap")
    flat = []
    for p in faces:
        for li in p.loop_indices:
            flat.extend(uvs[li].uv[:])
    nm.uv_layers[0].data.foreach_set("uv", flat)
    for p in nm.polygons:
        p.use_smooth = True
    obj = bpy.data.objects.new(name, nm)
    bpy.context.scene.collection.objects.link(obj)
    groups = {}
    for o in used:
        for g in me.vertices[o].groups:
            gn = src.vertex_groups[g.group].name
            if gn.startswith("mixamorig") and g.weight > 0.01:
                if gn not in groups:
                    groups[gn] = obj.vertex_groups.new(name=gn)
                groups[gn].add([remap[o]], g.weight, "REPLACE")
    return obj, np.array(used)


def shape(obj, base_co, base_no, cfg, B=None, used=None):
    """Offset, smooth and tube the garment."""
    me = obj.data
    nv = len(me.vertices)
    off = float(cfg.get("offset", 0.007))
    pos = base_co + base_no * off
    edges = np.array([e.vertices[:] for e in me.edges], dtype=np.int32)
    deg = np.zeros(nv, dtype=np.float32)
    np.add.at(deg, edges[:, 0], 1)
    np.add.at(deg, edges[:, 1], 1)
    for _ in range(int(cfg.get("smooth", 6))):
        acc = np.zeros_like(pos)
        np.add.at(acc, edges[:, 0], pos[edges[:, 1]])
        np.add.at(acc, edges[:, 1], pos[edges[:, 0]])
        avg = acc / np.maximum(deg, 1)[:, None]
        pos = pos * 0.5 + avg * 0.5
    tube = float(cfg.get("tube", 0.0))
    if tube > 0 and B is not None:
        for bone in cfg.get("tube_bones", []):
            sel = B.dom[used] == bone
            if sel.sum() < 8:
                continue
            a, b = B.J[bone], B.T[bone]
            ab = b - a
            t = ((pos[sel] - a) @ ab) / float(ab @ ab)
            ax = a + t[:, None] * ab
            r = pos[sel] - ax
            rl = np.linalg.norm(r, axis=1)
            tt = np.clip(t, 0, 1)
            r_top = np.percentile(rl[tt < 0.35], 80) if (tt < 0.35).any() else rl.max()
            r_bot = (np.percentile(rl[tt > 0.65], 80) if (tt > 0.65).any() else rl.min()) * float(cfg.get("flare", 1.15))
            want = r_top + (r_bot - r_top) * tt
            new = np.maximum(rl, rl + (want - rl) * tube)
            pos[sel] = ax + r * (new / np.maximum(rl, 1e-5))[:, None]
    # hems: a region cut per vertex leaves a sawtooth edge; relax the open border along itself
    from collections import defaultdict
    cnt = defaultdict(int)
    for pl in me.polygons:
        for k in pl.edge_keys:
            cnt[k] += 1
    bn = defaultdict(list)
    for (a_, b_), c_ in cnt.items():
        if c_ == 1:
            bn[a_].append(b_); bn[b_].append(a_)
    if bn:
        idx = np.array([i for i, l in bn.items() if len(l) == 2], dtype=np.int32)
        n0 = np.array([bn[i][0] for i in idx], dtype=np.int32)
        n1 = np.array([bn[i][1] for i in idx], dtype=np.int32)
        for _ in range(int(cfg.get("hem", 12))):
            pos[idx] = pos[idx] * 0.4 + (pos[n0] + pos[n1]) * 0.3
    d = np.sum((pos - base_co) * base_no, axis=1)
    pos += base_no * np.maximum(0.0, float(cfg.get("min", off * 0.7)) - d)[:, None]
    me.vertices.foreach_set("co", pos.reshape(-1).astype(np.float32))
    me.update()


def apron(ctx, B, cfg):
    """A leather panel: bib on the chest, skirt to the knees, hung from the chest and hips.
    As type "cloak" the same panel hangs down the back from the shoulders (sign = +1)."""
    back = cfg["type"] == "cloak"
    sg = 1.0 if back else -1.0
    body = ctx["body"]
    co, no = B.co, B.no
    neck, hips = float(B.J["Neck"][2]), float(B.J["Hips"][2])
    knee = float(B.J["LeftLeg"][2])
    top = neck - float(cfg.get("top", 0.13))
    bottom = knee + float(cfg.get("bottom", 0.02))
    waist = float(B.J["Spine"][2])
    half_w = abs(float(B.J["LeftUpLeg"][0])) + float(cfg.get("width", 0.11))
    bib_w = float(cfg.get("bib", 0.13))
    nx, nz = 13, 30
    front = (no[:, 1] * sg) > 0.15
    torso = B.isin(["Hips", "Spine", "Spine1", "Spine2", "LeftUpLeg", "RightUpLeg", "LeftShoulder", "RightShoulder"]) & front
    verts, cols = [], []
    crotch = hips - 0.06
    for iz in range(nz):
        z = top + (bottom - top) * iz / (nz - 1)
        w = bib_w if z > waist + 0.03 else half_w
        if waist + 0.03 >= z > waist - 0.02:
            w = bib_w + (half_w - bib_w) * (waist + 0.03 - z) / 0.05
        row = []
        for ix in range(nx):
            x = -w + 2 * w * ix / (nx - 1)
            zz = max(z, crotch)
            near = torso & (np.abs(co[:, 0] - x) < 0.03) & (np.abs(co[:, 2] - zz) < 0.03)
            y = float((co[near, 1] * sg).max()) * sg if near.any() else None
            row.append([x, y, z])
        ys = [r[1] for r in row if r[1] is not None]
        fill = (max(ys) if back else min(ys)) if ys else 0.15 * sg
        for r in row:
            if r[1] is None:
                r[1] = fill
            r[1] += sg * float(cfg.get("offset", 0.022))
        verts.append(row)
    V = np.array(verts, dtype=np.float32)            # [nz, nx, 3]
    # below the hips the leather hangs straight: no row may sit behind the row above it, and it flattens across
    for iz in range(1, nz):
        if V[iz, 0, 2] < hips:
            if back:
                V[iz, :, 1] = np.maximum(V[iz, :, 1], V[iz - 1, :, 1] - 0.004)
                V[iz, :, 1] = V[iz, :, 1] * 0.4 + V[iz, :, 1].max() * 0.6
            else:
                V[iz, :, 1] = np.minimum(V[iz, :, 1], V[iz - 1, :, 1] + 0.004)
                V[iz, :, 1] = V[iz, :, 1] * 0.4 + V[iz, :, 1].min() * 0.6
    for _ in range(3):
        V[1:-1, 1:-1, 1] = (V[1:-1, 1:-1, 1] * 2 + V[:-2, 1:-1, 1] + V[2:, 1:-1, 1] + V[1:-1, :-2, 1] + V[1:-1, 2:, 1]) / 6
    flat = V.reshape(-1, 3)
    faces = [(iz * nx + ix, iz * nx + ix + 1, (iz + 1) * nx + ix + 1, (iz + 1) * nx + ix) for iz in range(nz - 1) for ix in range(nx - 1)]
    if back:      # folds: the cloth is gathered into shallow vertical pleats that deepen towards the hem
        k = np.linspace(0, 1, nz)[:, None]
        V[:, :, 1] += np.cos(np.linspace(0, np.pi * 6, nx))[None, :] * 0.018 * (0.25 + 0.75 * k)
        V[:, :, 0] *= (1.0 + 0.25 * k)
        xr = V[:, :, 0] / np.maximum(np.abs(V[:, :, 0]).max(1, keepdims=True), 1e-4)
        V[:, :, 1] -= xr ** 2 * 0.09 * (1 - 0.5 * k)          # the edges come round the shoulders
    me = bpy.data.meshes.new("Cloak" if back else "Apron")
    me.from_pydata(flat.tolist(), [], faces)
    me.uv_layers.new(name="UVMap")
    u = (flat[:, 0] + half_w) / (2 * half_w)
    v = (flat[:, 2] - bottom) / (top - bottom)
    uvflat = []
    for p in me.polygons:
        for vi in p.vertices:
            uvflat.extend([0.02 + 0.96 * float(u[vi]) * 0.6, 0.02 + 0.96 * float(v[vi])])
    me.uv_layers[0].data.foreach_set("uv", uvflat)
    for p in me.polygons:
        p.use_smooth = True
    obj = bpy.data.objects.new("Cloak" if back else "Apron", me)
    bpy.context.scene.collection.objects.link(obj)
    g = {n: obj.vertex_groups.new(name="mixamorig:" + n) for n in ["Hips", "Spine", "Spine1", "Spine2", "LeftUpLeg", "RightUpLeg"]}
    s1, s2 = float(B.J["Spine1"][2]), float(B.J["Spine2"][2])
    for i, p in enumerate(flat):
        z = float(p[2])
        if z > s2:
            g["Spine2"].add([i], 1.0, "REPLACE")
        elif z > s1:
            t = (z - s1) / (s2 - s1)
            g["Spine2"].add([i], t, "REPLACE"); g["Spine1"].add([i], 1 - t, "REPLACE")
        elif z > waist:
            t = (z - waist) / (s1 - waist)
            g["Spine1"].add([i], t, "REPLACE"); g["Spine"].add([i], 1 - t, "REPLACE")
        elif z > hips:
            t = (z - hips) / (waist - hips)
            g["Spine"].add([i], t, "REPLACE"); g["Hips"].add([i], 1 - t, "REPLACE")
        else:
            # the skirt: mostly the hips, a share of the thigh on its side so a stride pushes it
            k = min(1.0, (hips - z) / max(hips - bottom, 1e-3)) * 0.45
            side = "LeftUpLeg" if p[0] > 0 else "RightUpLeg"
            g["Hips"].add([i], 1 - k, "REPLACE"); g[side].add([i], k, "REPLACE")
    return obj


def bake(ctx, items, name, size):
    """items: [(object, style dict)] sharing one UV space -> <cid>_<name>_{albedo,normal,orm}.png"""
    alb = np.zeros((size, size, 3), dtype=np.float32)
    H = np.zeros((size, size), dtype=np.float32)
    rough = np.ones((size, size), dtype=np.float32)
    ao = np.ones((size, size), dtype=np.float32)
    metal = np.zeros((size, size), dtype=np.float32)
    mask = np.zeros((size, size), dtype=bool)
    Pm = np.zeros((size, size, 3), dtype=np.float32)
    joints = ctx["joints"]
    for obj, st in items:
        arr = T.mesh_arrays(obj, "UVMap")
        r = T.raster(arr, size, ["P", "N"])
        m, P = r["mask"], r["P"]
        col = np.array(st.get("color", [0.5, 0.5, 0.5]), dtype=np.float32) ** 2.2
        large = T.fbm(P, 9.0, 4, seed=3)
        mid = T.fbm(P, 70.0, 3, seed=5)
        c = col * (0.72 + 0.56 * large[..., None]) * (0.9 + 0.2 * mid[..., None])
        h = np.zeros(m.shape, dtype=np.float32)
        rg = np.full(m.shape, float(st.get("rough", 0.85)), dtype=np.float32)
        occ = np.ones(m.shape, dtype=np.float32)
        if st.get("weave", 0) > 0:
            f = float(st.get("weave_f", 1500.0))
            w = np.sin(P[..., 0] * f + P[..., 1] * f * 0.7) * np.sin(P[..., 2] * f)
            h += w * 0.00010 * st["weave"]
            c *= (1.0 + w[..., None] * 0.07 * st["weave"])
        if st.get("fuzz", 0) > 0:
            h += (T.fbm(P, 1500.0, 2, seed=9) - 0.5) * 0.0003 * st["fuzz"]
        if st.get("fold", 0) > 0:
            near = np.zeros(m.shape, dtype=np.float32)
            for j in joints:
                near = np.maximum(near, np.exp(-(np.linalg.norm(P - j, axis=-1) / 0.13) ** 2))
            fd = T.fbm(P * np.array([0.6, 0.6, 2.6], dtype=np.float32), 22.0, 3, seed=11)
            ridge = 1 - np.abs(fd * 2 - 1)
            h += (ridge - 0.5) * (0.0012 + 0.004 * near) * st["fold"]
            occ *= 1 - np.clip(0.55 - ridge, 0, 1) * (0.35 + 0.5 * near) * st["fold"]
        if st.get("quilt", 0) > 0:
            q = 0.045
            a = np.abs(((P[..., 0] + P[..., 2]) / q) % 1.0 - 0.5)
            b = np.abs(((P[..., 0] - P[..., 2]) / q) % 1.0 - 0.5)
            groove = np.exp(-(np.minimum(a, b) / 0.07) ** 2)
            h -= groove * 0.0022 * st["quilt"]
            h += (1 - groove) * np.minimum(a, b) * 0.004 * st["quilt"]
            occ *= 1 - groove * 0.5
        if st.get("quilt_v", 0) > 0:
            q = 0.028
            a = np.abs((np.arctan2(P[..., 0], -P[..., 1] + 0.3) * 0.22 / q) % 1.0 - 0.5)
            groove = np.exp(-(a / 0.09) ** 2)
            h -= groove * 0.0018 * st["quilt_v"]
            h += (1 - groove) * a * 0.003
            occ *= 1 - groove * 0.45
        if st.get("crack", 0) > 0:
            ce = T.cells(P, 260.0, seed=13)
            ce2 = T.cells(P, 90.0, seed=14)
            crack = np.exp(-((ce - 0.48) / 0.05) ** 2) * 0.6 + np.exp(-((ce2 - 0.5) / 0.035) ** 2)
            h -= crack * 0.00025 * st["crack"]
            c *= 1 - crack[..., None] * 0.25 * st["crack"]
            rg += (T.fbm(P, 120.0, 3, seed=15) - 0.5) * 0.35
        if st.get("scuff", 0) > 0:
            sc = T.smooth(T.fbm(P * np.array([3.0, 1.0, 1.0], dtype=np.float32), 60.0, 4, seed=17), 0.58, 0.72)
            c = c * (1 - sc[..., None] * 0.5) + (col * 2.2 + 0.03) * sc[..., None] * 0.5
            rg += sc * 0.2
        if st.get("soot", 0) > 0:
            so = T.smooth(T.fbm(P, 14.0, 4, seed=19), 0.45, 0.7)
            c *= 1 - so[..., None] * 0.65 * st["soot"]
            rg += so * 0.15
        d = float(st.get("dirt", 0))
        if d > 0:
            low = 1 - T.smooth(P[..., 2], 0.0, float(st.get("dirt_h", 0.6)))
            grime = T.smooth(T.fbm(P, 30.0, 4, seed=21), 0.4, 0.75)
            c *= 1 - (grime * (0.25 + 0.5 * low) * d)[..., None] * np.array([0.5, 0.56, 0.62])
        alb[m] = c[m]
        H[m] = h[m]
        rough[m] = rg[m]
        ao[m] = occ[m]
        metal[m] = float(st.get("metal", 0.0))
        Pm[m] = P[m]
        mask |= m
    texel = T.texel_size(Pm, mask)
    nrm = T.normal_from_height(H, mask, texel, strength=1.5)
    pre = os.path.join(ctx["out"], "%s_%s" % (ctx["cid"], name))
    T.save(pre + "_albedo.png", T.dilate(np.clip(alb, 0, 1) ** (1 / 2.2), mask, 10))
    T.save(pre + "_normal.png", T.dilate(nrm, mask, 10))
    orm = np.stack([np.clip(ao, 0, 1), np.clip(rough, 0.25, 1), metal], -1)
    T.save(pre + "_orm.png", T.dilate(orm, mask, 10))
    ctx["log"]("cloth set", name, size, "coverage %.0f%%" % (100 * mask.mean()))
    return {"kind": "cloth", "albedo": "%s_%s_albedo.png" % (ctx["cid"], name), "normal": "%s_%s_normal.png" % (ctx["cid"], name),
            "orm": "%s_%s_orm.png" % (ctx["cid"], name), "metal": 1.0, "spec": 0.3, "two_sided": True}


def hide_covered(body, covered, rings=2):
    """Delete the skin faces that lie wholly under clothing, keeping `rings` rings of skin under every hem."""
    me = body.data
    edges = np.array([e.vertices[:] for e in me.edges], dtype=np.int32)
    keep = covered.copy()
    for _ in range(rings):
        bad = np.zeros(len(keep), dtype=bool)
        e0, e1 = keep[edges[:, 0]], keep[edges[:, 1]]
        bad[edges[:, 0][e0 & ~e1]] = True
        bad[edges[:, 1][e1 & ~e0]] = True
        keep &= ~bad
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    doomed = [f for f in bm.faces if all(keep[v.index] for v in f.verts)]
    bmesh.ops.delete(bm, geom=doomed, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(me)
    bm.free()
    me.update()
    return len(doomed)


def build(ctx):
    spec = ctx["spec"]
    items = spec.get("clothes", [])
    if not items:
        return []
    body, head, arm, log = ctx["body"], ctx["head"], ctx["arm"], ctx["log"]
    B = Body(body, arm)
    ctx["joints"] = [B.J[n] for n in ("LeftForeArm", "RightForeArm", "LeftLeg", "RightLeg", "LeftArm", "RightArm", "LeftUpLeg", "RightUpLeg", "LeftFoot", "RightFoot") if n in B.J]
    covered = np.zeros(len(B.co), dtype=bool)
    out, sets = [], {}
    for cfg in items:
        typ = cfg["type"]
        style = dict(STYLES[cfg.get("style", {"shirt": "linen", "trousers": "wool", "boots": "boot", "waistcoat": "quilt", "belt": "leather", "cap": "leather", "circlet": "gold",
                                                 "apron": "apron", "cloak": "mantle", "gambeson": "gambeson", "gloves": "leather"}[typ])])
        style.update(cfg.get("look", {}))
        if typ in ("apron", "cloak"):
            obj = apron(ctx, B, cfg)
            atlas = typ
        elif typ in ("cap", "circlet"):
            face = ctx["face"]
            hco = np.array([v.co[:] for v in head.data.vertices], dtype=np.float32)
            hno = np.array([v.normal[:] for v in head.data.vertices], dtype=np.float32)
            hh = face.to(hco)
            line = float(cfg.get("line", 0.82)) - float(cfg.get("tilt", 0.28)) * (0.9 - hh[:, 1])      # lower at the back
            m = (hh[:, 2] > line) & ~((hh[:, 1] > 0.4) & (hh[:, 2] < float(cfg.get("brow", 1.0))))
            if typ == "circlet":       # a band round the brow, a little higher at the back
                line = float(cfg.get("line", 1.02)) + 0.12 * (0.9 - hh[:, 1])
                m = np.abs(hh[:, 2] - line) < float(cfg.get("band", 0.3))
                cfg = dict(cfg); cfg.setdefault("peak", 0.0); cfg.setdefault("crown", 0.0); cfg.setdefault("offset", 0.006); cfg.setdefault("min", 0.005)
                cfg.setdefault("smooth", 3); cfg.setdefault("atlas", "circlet")
            obj, used = copy_faces(head, m, "Cap" if typ == "cap" else "Circlet", "UVMap")
            c = dict(cfg); c.setdefault("offset", 0.015); c.setdefault("smooth", 10); c.setdefault("min", 0.007)
            shape(obj, hco[used], hno[used], c)
            # a short peak over the brow
            pos = np.array([v.co[:] for v in obj.data.vertices], dtype=np.float32)
            ph = face.to(pos)
            k = T.smooth(ph[:, 1], 0.35, 0.95) * (1 - T.smooth(ph[:, 2], line[used] + 0.02, line[used] + 0.42))
            pos[:, 1] -= k * float(cfg.get("peak", 0.035))
            pos[:, 2] -= k * 0.006
            pos[:, 2] += (1 - k) * T.smooth(ph[:, 2], 1.2, 1.9) * float(cfg.get("crown", 0.008))
            obj.data.vertices.foreach_set("co", pos.reshape(-1))
            atlas = cfg.get("atlas", "cap")
        else:
            m = region(B, typ, cfg)
            obj, used = copy_faces(body, m, typ.capitalize(), "UVMap")
            c = dict(cfg)
            defaults = {"shirt": {"offset": 0.008, "smooth": 7},
                        "gambeson": {"offset": 0.012, "smooth": 8, "tube": 0.5, "tube_bones": ["LeftArm", "RightArm"], "flare": 1.1},
                        "trousers": {"offset": 0.010, "smooth": 9, "tube": 0.75, "tube_bones": ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"], "flare": 1.3},
                        "boots": {"offset": 0.012, "smooth": 5, "min": 0.008}, "waistcoat": {"offset": 0.019, "smooth": 9, "min": 0.015},
                        "belt": {"offset": 0.026, "smooth": 4, "min": 0.022}, "gloves": {"offset": 0.004, "smooth": 1}}[typ]
            for k_, v_ in defaults.items():
                c.setdefault(k_, v_)
            shape(obj, B.co[used], B.no[used], c, B, used)
            if typ == "boots":
                pos = np.array([v.co[:] for v in obj.data.vertices], dtype=np.float32)
                # a toe cap: the bare toes are pressed onto one rounded shell
                for s in ("Left", "Right"):
                    foot = np.isin(B.dom[used], [s + "Foot", s + "ToeBase"])
                    fy = pos[foot, 1]
                    by = float(fy.max() - 0.58 * (fy.max() - fy.min()))       # the ball of the foot (the figure faces -y)
                    t = by - pos[:, 1]
                    toe = foot & (t > 0)
                    if toe.sum() < 8:
                        continue
                    near = foot & (np.abs(t) < 0.02)
                    cx = float(pos[near, 0].mean())
                    rx = float(np.abs(pos[near, 0] - cx).max()) * 1.04
                    hz = float(pos[near, 2].max()) * 1.05
                    L = float(t[toe].max()) * 1.06
                    c0 = np.array([cx, by, 0.0], dtype=np.float32)
                    rad = np.array([rx, L, hz], dtype=np.float32)
                    dd = (pos[toe] - c0) / rad
                    dd[:, 2] = np.maximum(dd[:, 2], 0.0)
                    nn = (np.abs(dd) ** 2.6).sum(1) ** (1 / 2.6)
                    tgt = c0 + dd / np.maximum(nn, 1e-4)[:, None] * rad
                    w = T.smooth(t[toe], 0.0, 0.025)[:, None]
                    pos[toe] = pos[toe] * (1 - w) + tgt * w
                sole = pos[:, 2] < 0.02
                pos[sole, 2] = 0.0
                obj.data.vertices.foreach_set("co", pos.reshape(-1))
            if typ in ("shirt", "trousers", "boots", "gambeson", "gloves"):
                covered |= m
            atlas = cfg.get("atlas", "a" if typ in ("shirt", "trousers", "boots", "gambeson", "gloves") else "b")
        mat = "cloth_" + atlas
        obj.data.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
        sets.setdefault(atlas, []).append((obj, style))
        out.append(obj)
        log("garment %s: %d tris" % (obj.name, sum(len(p.vertices) - 2 for p in obj.data.polygons)))
    n = hide_covered(body, covered)
    log("skin faces hidden under clothes:", n)
    sizes = spec.get("cloth_sizes", {"a": 2048, "b": 1024, "apron": 1024, "cap": 512, "circlet": 256, "cloak": 1024})
    for atlas, lst in sets.items():
        if ctx["notex"]:
            ctx["manifest"]["materials"]["cloth_" + atlas] = {"kind": "cloth"}
        else:
            ctx["manifest"]["materials"]["cloth_" + atlas] = bake(ctx, lst, "cloth_" + atlas, int(sizes.get(atlas, 1024)))
    return out
