"""Character Builder: skin texture sets (albedo, normal, RSA) for a head or a body mesh.

Base colour comes from a CC0 MakeHuman skin; everything else is ours and procedural in 3D head space, driven by the
character's parameters: age (wrinkle depth, blotching, age spots), ruddiness, freckles, beard shadow, hair paint,
reconstruction seams. RSA = R roughness, G thickness (thin skin scatters more: ears, nose, lids), B cavity/occlusion.
"""
import numpy as np
import cb_tex as T


class Face:
    """Landmarks in object space and the head frame: origin between the eyes, unit = eye distance, y forward, z up."""
    def __init__(self, leye, reye, pts):
        self.mid = (np.array(leye) + np.array(reye)) * 0.5
        self.d = float(np.linalg.norm(np.array(leye) - np.array(reye)))
        self.pts = {k: self.to(np.array(v, dtype=np.float32)) for k, v in pts.items()}

    def to(self, P):
        h = (P - self.mid) / self.d
        return np.stack([h[..., 0], -h[..., 1], h[..., 2]], -1)


def line_dist(h, a, b):
    """Distance (head units) from points h to the segment a-b."""
    a, b = np.array(a, dtype=np.float32), np.array(b, dtype=np.float32)
    ab = b - a
    t = np.clip(((h - a) @ ab) / float(ab @ ab), 0, 1)
    return np.linalg.norm(h - (a + t[..., None] * ab), axis=-1)


def poly_dist(h, pts):
    d = None
    for i in range(len(pts) - 1):
        e = line_dist(h, pts[i], pts[i + 1])
        d = e if d is None else np.minimum(d, e)
    return d


def bake_skin(arr, size, face, skin, base_img, out_prefix, is_head, log=print):
    r = T.raster(arr, size, ["P", "N", "src_uv"] + [k for k in arr if k.startswith("g_")])
    mask, P, N = r["mask"], r["P"], r["N"]
    N = N / np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-6)
    h = face.to(P)
    hx, hy, hz = h[..., 0], h[..., 1], h[..., 2]
    ax = np.abs(hx)
    texel = T.texel_size(P, mask)
    age = float(skin.get("age", 0.4))               # 0 = 18, 0.5 = 40, 1 = 70
    lm = face.pts
    zm, zn, zc = lm["mouth"][2], lm["nose"][2], lm["chin"][2]
    lips = r.get("g_lips", np.zeros(mask.shape + (1,)))[..., 0]
    ears = r.get("g_ears", np.zeros(mask.shape + (1,)))[..., 0]
    scalp = r.get("g_scalp", np.zeros(mask.shape + (1,)))[..., 0]
    front = T.smooth(-N[..., 1], 0.0, 0.6)           # facing forward (-Y in object space)
    headz = T.smooth(hz, zc - 1.6, zc - 0.6) if is_head else np.zeros_like(hz)   # 1 on the head, 0 down the neck
    onface = (headz if is_head else 0.0)

    # ---- albedo ---------------------------------------------------------------------------------------------
    alb = T.sample(base_img[..., :3], r["src_uv"])
    alb = alb ** 2.2                                   # work in linear
    tone = np.array(skin.get("tone", [1, 1, 1]), dtype=np.float32)
    alb = alb * tone
    sat = float(skin.get("saturation", 1.0))
    lum = alb @ np.array([0.3, 0.59, 0.11], dtype=np.float32)
    alb = lum[..., None] + (alb - lum[..., None]) * sat
    # blotching: large soft mottle (more with age), fine speckle
    mott = T.fbm(P, 45.0, 4, seed=3) - 0.5
    fine = T.fbm(P, 420.0, 3, seed=9) - 0.5
    blot = float(skin.get("blotch", 0.35)) * (0.6 + 0.8 * age)
    alb = alb * (1.0 + mott[..., None] * np.array([0.18, -0.10, -0.14]) * blot * 2.0)
    alb = alb * (1.0 + fine[..., None] * 0.10)
    # redness: cheeks, nose, ears, knuckles; yellow forehead; blue-grey under the eyes
    ruddy = float(skin.get("ruddy", 0.3))
    if is_head:
        cheek = np.exp(-(((ax - 0.75) / 0.42) ** 2 + ((hz - (zn + 0.05)) / 0.42) ** 2)) * front
        nose = np.exp(-((ax / 0.33) ** 2 + ((hz - (zn + 0.12)) / 0.38) ** 2)) * T.smooth(hy, 0.9, 1.4)
        red = np.clip(cheek * 0.9 + nose * 1.0 + ears * 0.8, 0, 1) * ruddy
        alb = alb * (1.0 + red[..., None] * np.array([0.25, -0.22, -0.20]))
        under = np.exp(-(((ax - 0.52) / 0.3) ** 2 + ((hz + 0.26) / 0.13) ** 2)) * front * (0.25 + 0.5 * age) * float(skin.get("eyebags", 1.0))
        alb = alb * (1.0 - under[..., None] * np.array([0.30, 0.34, 0.26]))
        lipc = np.array(skin.get("lip_color", [0.62, 0.30, 0.28]), dtype=np.float32) ** 2.2
        la = np.clip(lips * 1.3, 0, 1)[..., None] * float(skin.get("lip_tint", 0.55))
        alb = alb * (1 - la) + (lipc * (0.6 + 0.4 * lum[..., None] / 0.5)) * la
    # freckles and age spots
    fr = float(skin.get("freckles", 0.0))
    if fr > 0:
        c1 = T.cells(P, 900.0, seed=5)
        gate = T.smooth(T.fbm(P, 60.0, 3, seed=21), 0.42, 0.62)
        zone = (np.exp(-((hz - zn - 0.1) / 0.7) ** 2) * front * headz) if is_head else 0.6
        f = (1 - T.smooth(c1, 0.10, 0.34)) * gate * zone * fr
        alb = alb * (1.0 - f[..., None] * np.array([0.38, 0.55, 0.62]))
    if age > 0.55:
        c2 = T.cells(P, 220.0, seed=41)
        gate = T.smooth(T.fbm(P, 30.0, 3, seed=22), 0.5, 0.7)
        f = (1 - T.smooth(c2, 0.12, 0.36)) * gate * (age - 0.55) * 1.6
        alb = alb * (1.0 - f[..., None] * np.array([0.25, 0.36, 0.40]))

    # ---- height (metres) ------------------------------------------------------------------------------------
    H = np.zeros(mask.shape, dtype=np.float32)
    pore = T.cells(P, 2600.0, seed=7)
    pscale = (0.7 + 0.6 * age) * float(skin.get("pores", 1.0))
    H -= (1 - T.smooth(pore, 0.0, 0.5)) * 0.00006 * pscale
    H += (T.fbm(P, 900.0, 3, seed=13) - 0.5) * 0.00008 * pscale          # fine surface
    H += (T.fbm(P, 180.0, 3, seed=14) - 0.5) * 0.00018 * (0.4 + age)       # soft unevenness
    cav = np.zeros(mask.shape, dtype=np.float32)
    if is_head:
        wr = float(skin.get("wrinkles", age))
        warp = (T.fbm(P, 28.0, 3, seed=31) - 0.5)
        # forehead: 4-5 wavering horizontal lines
        fh = T.smooth(hz, 0.45, 0.62) * (1 - T.smooth(hz, 1.25, 1.5)) * (1 - T.smooth(ax, 0.95, 1.35)) * front
        ph = (hz + warp * 0.20) * (2 * np.pi / 0.19)
        g = np.maximum(0, np.sin(ph)) ** 6
        g *= 0.55 + 0.45 * T.smooth(T.fbm(P, 22.0, 2, seed=33), 0.3, 0.6)     # lines break up
        H -= g * fh * 0.00030 * wr * wr * 1.6
        cav += g * fh * wr * wr
        # glabella: two verticals between the brows
        for sx in (-0.13, 0.13):
            dd = np.abs(hx - sx - warp * 0.05)
            gl = np.exp(-(dd / 0.022) ** 2) * T.smooth(hz, 0.18, 0.3) * (1 - T.smooth(hz, 0.52, 0.72)) * front
            H -= gl * 0.0004 * wr * wr * 1.6
            cav += gl * wr * wr
        # crow's feet: a fan from each outer eye corner
        for s in (-1, 1):
            cx, cz = s * 0.93, 0.0
            dx, dz = (hx - cx) * s, hz - cz
            rad = np.sqrt(dx * dx + dz * dz)
            ang = np.arctan2(dz, np.maximum(dx, 1e-4))
            fan = np.maximum(0, np.cos(ang * 9.0 + warp * 2.5)) ** 5
            m = T.smooth(dx, 0.03, 0.12) * (1 - T.smooth(rad, 0.38, 0.6)) * (np.abs(ang) < 1.0) * T.smooth(hy, -0.6, 0.2)
            H -= fan * m * 0.00028 * wr
            cav += fan * m * wr
            # under-eye creases
            ue = np.maximum(0, np.sin((hz + 0.02 * np.cos(dx * 6) + warp * 0.05) * (2 * np.pi / 0.085))) ** 5
            um = np.exp(-(((ax - 0.5) / 0.34) ** 2)) * T.smooth(-hz, 0.16, 0.22) * (1 - T.smooth(-hz, 0.36, 0.5)) * front * (s * hx > 0)
            H -= ue * um * 0.0003 * wr
            cav += ue * um * wr * 0.6
            # nasolabial fold: nose wing to beside the mouth corner
            nw = [s * 0.36, lm["nose"][1] - 0.55, zn + 0.02]
            mc = [s * (abs(lm["mouth_l"][0]) + 0.20), lm["mouth_l"][1] - 0.02, zm - 0.12]
            mid = [(nw[0] + mc[0]) * 0.5 + s * 0.07, (nw[1] + mc[1]) * 0.5 + 0.05, (nw[2] + mc[2]) * 0.5]
            dd = poly_dist(h, [nw, mid, mc])
            nf = np.exp(-(dd / 0.045) ** 2)
            H -= nf * 0.0006 * (0.2 + wr)
            cav += nf * (0.25 + wr) * 0.8
            # marionette: mouth corner down to the jaw
            a = [s * (abs(lm["mouth_l"][0]) + 0.06), lm["mouth_l"][1], zm - 0.06]
            b = [s * (abs(lm["mouth_l"][0]) + 0.16), lm["mouth_l"][1] - 0.12, zm - 0.5]
            mf = np.exp(-(line_dist(h, a, b) / 0.035) ** 2)
            H -= mf * 0.0006 * max(wr - 0.3, 0) * 1.4
            cav += mf * max(wr - 0.3, 0)
        # lips: vertical creases
        lc = np.maximum(0, np.sin(hx * (2 * np.pi / 0.045) + warp * 6)) ** 3
        H -= lc * np.clip(lips, 0, 1) * 0.00018
        # neck: horizontal rings
        nk = (1 - headz) * T.smooth(hy, -1.2, -0.2)
        nr = np.maximum(0, np.sin((hz + warp * 0.3) * (2 * np.pi / 0.32))) ** 8
        H -= nr * nk * 0.0005 * wr
        cav += nr * nk * wr * 0.6
    # ---- beard shadow / painted hair ------------------------------------------------------------------------------
    rough = np.full(mask.shape, 0.58 if is_head else 0.7, dtype=np.float32)
    beard_m = np.zeros(mask.shape, dtype=np.float32)
    hair_m = np.zeros(mask.shape, dtype=np.float32)
    if is_head:
        b = skin.get("beard")
        inside = (ax < abs(lm["mouth_l"][0]) * 1.15) * (hy < lm["mouth"][1] - 0.22) * (np.abs(hz - zm) < 0.6)
        if b:
            beard_m = beard_mask(h, lm, N, b) * (1 - np.clip(lips * 3, 0, 1)) * (1 - inside)
        hp = skin.get("hair_paint")
        if hp:
            hair_m = hair_mask(h, lm, scalp, hp)
        for m_, spec in ((beard_m, b), (hair_m, hp)):
            if spec is None or not spec:
                continue
            col = np.array(spec.get("color", [0.3, 0.16, 0.09]), dtype=np.float32) ** 2.2
            grey = float(spec.get("grey", 0.0))
            dens = float(spec.get("paint", 0.6))
            # streaks along the growth direction: noise stretched down the face
            st = T.fbm(P * np.array([1.0, 1.0, 0.22], dtype=np.float32), 2400.0, 3, seed=51)
            clump = T.fbm(P, 160.0, 3, seed=53)
            hc = col * (0.45 + 0.9 * st[..., None]) * (0.8 + 0.4 * clump[..., None])
            if grey > 0:
                gn = T.fbm(P * np.array([1.0, 1.0, 0.3], dtype=np.float32), 1500.0, 2, seed=52)
                thr = 0.5 + 0.156 * (1 - 2 * grey)
                gmix = T.smooth(gn, thr - 0.03, thr + 0.03)[..., None]
                hc = hc * (1 - gmix) + np.array([0.30, 0.29, 0.27]) * (0.5 + 0.7 * st[..., None]) * gmix
            a = (m_ * dens * (0.72 + 0.28 * T.smooth(clump, 0.3, 0.6)))[..., None]
            alb = alb * (1 - a) + hc * a
            H += (st - 0.5) * m_ * 0.00035
            rough = rough + m_ * 0.22
        sh = float(skin.get("stubble", 0.0))
        if sh > 0:
            sm = beard_mask(h, lm, N, {"line": 0.0, "neck": 0.5, "soft": 0.2}) * (1 - np.clip(lips * 3, 0, 1)) * (1 - beard_m) * (1 - inside)
            dots = 1 - T.smooth(T.cells(P, 1700.0, seed=61), 0.12, 0.4)
            alb = alb * (1 - (sm * sh * 0.30)[..., None] * np.array([1.0, 0.9, 0.8])) * (1 - (dots * sm * sh * 0.5)[..., None])
            H += dots * sm * 0.00008 * sh
            rough = rough + sm * sh * 0.08
    # ---- seams (the Monarch's reconstruction) ---------------------------------------------------------------------
    for seam in skin.get("seams", []):
        pts = [np.array(p, dtype=np.float32) for p in seam["points"]]
        dd = poly_dist(h, pts) if is_head or seam.get("body") else None
        if dd is None:
            continue
        w = float(seam.get("width", 0.012))
        g = np.exp(-(dd / w) ** 2)
        lip_ = np.exp(-((dd - w * 2.2) / (w * 1.2)) ** 2)
        H -= g * 0.0005 * float(seam.get("depth", 1.0))
        H += lip_ * 0.00012 * float(seam.get("depth", 1.0))
        alb = alb * (1 - (g * 0.45)[..., None]) * (1 + (lip_ * 0.10)[..., None])
        if seam.get("even"):       # the skin beyond the seam is a shade too even: flatten its mottle
            side = T.smooth(dd, 0.0, 0.15)
        st_ = seam.get("stitch", 0.0)
        if st_:
            along = np.zeros_like(dd)
            acc = 0.0
            for i in range(len(pts) - 1):
                ab = pts[i + 1] - pts[i]
                t = np.clip(((h - pts[i]) @ ab) / float(ab @ ab), 0, 1)
                near = line_dist(h, pts[i], pts[i + 1]) <= dd + 1e-5
                along = np.where(near, acc + t * np.linalg.norm(ab), along)
                acc += float(np.linalg.norm(ab))
            dots = (np.maximum(0, np.cos(along * (2 * np.pi / st_))) ** 12) * np.exp(-(dd / (w * 2.5)) ** 2)
            H -= dots * 0.0004
            alb = alb * (1 - (dots * 0.5)[..., None])
    # ---- roughness / thickness / cavity -----------------------------------------------------------------------------
    if is_head:
        tz = np.exp(-((ax / 0.45) ** 2)) * T.smooth(hz, zn - 0.2, zn + 0.1) * front      # T-zone: nose and forehead shine
        rough = rough - tz * 0.14 - np.clip(lips, 0, 1) * 0.22 + (1 - front) * 0.05
    rough = rough + (T.fbm(P, 300.0, 2, seed=71) - 0.5) * 0.10 - age * 0.02
    thick = np.clip(0.25 + ears * 0.75 + (0.35 * np.exp(-((ax / 0.3) ** 2 + ((hz - zn) / 0.3) ** 2)) if is_head else 0), 0, 1)
    cav = np.clip(cav, 0, 1)
    alb = alb * (1 - cav[..., None] * 0.32 * np.array([0.8, 1.0, 1.0]))
    occ = np.clip(1.0 - cav * 0.55, 0, 1)

    nrm = T.normal_from_height(H, mask, texel, strength=float(skin.get("normal_strength", 1.6)))
    alb = np.clip(alb, 0, 1) ** (1 / 2.2)
    rsa = np.stack([np.clip(rough, 0.2, 1.0), thick, occ], -1)
    import os
    if os.environ.get("CB_DEBUG"):
        dbg = np.stack([beard_m, hair_m, scalp], -1)
        T.save(out_prefix + "_dbg.png", dbg)
    T.save(out_prefix + "_albedo.png", T.dilate(alb, mask, 12))
    T.save(out_prefix + "_normal.png", T.dilate(nrm, mask, 12))
    T.save(out_prefix + "_rsa.png", T.dilate(rsa, mask, 12))
    log("skin set", out_prefix, size, "coverage %.0f%%" % (100.0 * mask.mean()), "texel %.2f mm" % (1000 * float(np.median(texel[mask]))))
    return {"beard": beard_m, "hair": hair_m, "mask": mask, "P": P, "N": N}


def beard_mask(h, lm, N, b):
    """1 where a beard grows. b: line (0 low on the cheek .. 1 high), neck (how far under the jaw), moustache."""
    hx, hy, hz = h[..., 0], h[..., 1], h[..., 2]
    ax = np.abs(hx)
    zm, zn, zc = lm["mouth"][2], lm["nose"][2], lm["chin"][2]
    mw = abs(lm["mouth_l"][0])
    soft = float(b.get("soft", 0.10))
    line = float(b.get("line", 0.5))
    # the cheek line runs from beside the mouth corner up to the sideburn in front of the ear
    top_c = zm + 0.18 + line * 0.25
    top_e = zn + 0.55 + line * 0.25
    t = np.clip((ax - mw) / (1.25 - mw), 0, 1)
    top = top_c + (top_e - top_c) * t ** 1.6
    cheek = (1 - T.smooth(hz, top - soft, top + soft)) * T.smooth(ax, mw * 0.6, mw * 1.1)
    chin = (1 - T.smooth(hz, zm - 0.30, zm - 0.16)) * (1 - T.smooth(ax, mw * 0.9, mw * 1.4))
    mous = 0.0
    if b.get("moustache", 1.0) > 0:
        mous = (1 - T.smooth(hz, zn - 0.10, zn - 0.02)) * T.smooth(hz, zm - 0.02, zm + 0.08) * (1 - T.smooth(ax, mw * 1.05, mw * 1.35)) * float(b.get("moustache", 1.0))
        mous = mous * T.smooth(ax, 0.0, 0.04) ** 0.3
    side = T.smooth(hy, -1.25, -0.85)          # not behind the ear
    neck = float(b.get("neck", 0.4))
    low = T.smooth(hz, zc - 0.25 - neck * 0.9 - 0.15, zc - 0.25 - neck * 0.9 + 0.2)
    under = np.clip(-N[..., 2], 0, 1)            # the underside of the jaw
    m = np.clip(np.maximum(np.maximum(cheek, chin), mous), 0, 1) * side * low
    return m * (1 - 0.0 * under)


def hair_mask(h, lm, scalp, hp):
    """1 where scalp hair grows: the scalp group cut by a hairline (recede 0..1 pulls the temples and crown back)."""
    hx, hy, hz = h[..., 0], h[..., 1], h[..., 2]
    ax = np.abs(hx)
    rec = float(hp.get("recede", 0.0))
    line = 1.28 + rec * 0.35 - 0.10 * np.exp(-((ax - 0.0) / 0.5) ** 2) * (1 - rec) + rec * 0.30 * np.exp(-((ax - 0.75) / 0.3) ** 2)
    frontal = T.smooth(hz, line - 0.06, line + 0.10) + (1 - T.smooth(hy, 0.0, 0.55))     # above the hairline or behind the forehead
    temple = T.smooth(hz, 0.25, 0.5) + (1 - T.smooth(hy, -0.5, -0.1))
    m = np.clip(scalp * 1.5, 0, 1) * np.clip(frontal, 0, 1) * np.clip(temple, 0, 1)
    if hp.get("crown", 0) > 0:          # a thinning crown
        cr = np.exp(-((hx / 0.75) ** 2 + ((hy + 0.75) / 0.8) ** 2)) * T.smooth(hz, 1.3, 1.7)
        m = m * (1 - cr * float(hp["crown"]))
    return m
