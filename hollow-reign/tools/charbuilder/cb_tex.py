"""Character Builder: texture baking without a renderer.

A small numpy rasteriser writes, for every texel of a UV layout, the interpolated object-space position, normal and any
per-vertex masks. Procedural layers (pores, wrinkles, redness, beard shadow, seams, cloth weave) are then functions of
3D position, so they have no UV seams and stay put when the face shape or the age changes.
All arrays are [row, col] with row 0 = v 0 (bottom); save() flips them for the image file.
"""
import numpy as np
from PIL import Image


def mesh_arrays(obj, uv_name=None, src_uv_name=None, groups=()):
    """Triangle soup of a Blender mesh: positions, normals, uvs (per corner) and vertex-group weights."""
    me = obj.data
    me.calc_loop_triangles()
    nt = len(me.loop_triangles)
    tri_v = np.zeros(nt * 3, dtype=np.int32)
    tri_l = np.zeros(nt * 3, dtype=np.int32)
    me.loop_triangles.foreach_get("vertices", tri_v)
    me.loop_triangles.foreach_get("loops", tri_l)
    nv = len(me.vertices)
    co = np.zeros(nv * 3, dtype=np.float32)
    me.vertices.foreach_get("co", co)
    co = co.reshape(nv, 3)
    no = np.zeros(nv * 3, dtype=np.float32)
    me.vertices.foreach_get("normal", no)
    no = no.reshape(nv, 3)
    def uvs(name):
        layer = me.uv_layers[name] if name else me.uv_layers.active
        a = np.zeros(len(me.loops) * 2, dtype=np.float32)
        layer.data.foreach_get("uv", a)
        return a.reshape(-1, 2)[tri_l].reshape(nt, 3, 2)
    out = {"P": co[tri_v].reshape(nt, 3, 3), "N": no[tri_v].reshape(nt, 3, 3), "uv": uvs(uv_name), "tri_v": tri_v.reshape(nt, 3), "co": co, "no": no}
    if src_uv_name:
        out["src_uv"] = uvs(src_uv_name)
    for g in groups:
        w = np.zeros(nv, dtype=np.float32)
        if g in obj.vertex_groups:
            gi = obj.vertex_groups[g].index
            for v in me.vertices:
                for e in v.groups:
                    if e.group == gi:
                        w[v.index] = e.weight
        out["g_" + g] = w[tri_v].reshape(nt, 3)
    return out


def raster(arr, size, attrs):
    """Rasterise the triangles of `arr` into a size x size map. attrs: names of per-corner arrays in `arr` to
    interpolate (each [nt,3] or [nt,3,k]). Returns {"mask": bool, name: float32 [size,size,k]}."""
    uv = arr["uv"] * size - 0.5
    nt = uv.shape[0]
    out = {"mask": np.zeros((size, size), dtype=bool)}
    data = {}
    for a in attrs:
        d = arr[a]
        if d.ndim == 2:
            d = d[:, :, None]
        data[a] = d
        out[a] = np.zeros((size, size, d.shape[2]), dtype=np.float32)
    x0 = np.clip(np.floor(uv[:, :, 0].min(1)).astype(int) - 1, 0, size - 1)
    x1 = np.clip(np.ceil(uv[:, :, 0].max(1)).astype(int) + 1, 0, size - 1)
    y0 = np.clip(np.floor(uv[:, :, 1].min(1)).astype(int) - 1, 0, size - 1)
    y1 = np.clip(np.ceil(uv[:, :, 1].max(1)).astype(int) + 1, 0, size - 1)
    a, b, c = uv[:, 0], uv[:, 1], uv[:, 2]
    den = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1])
    for t in range(nt):
        if abs(den[t]) < 1e-12:
            continue
        xs = np.arange(x0[t], x1[t] + 1)
        ys = np.arange(y0[t], y1[t] + 1)
        gx, gy = np.meshgrid(xs, ys)
        w0 = ((b[t, 1] - c[t, 1]) * (gx - c[t, 0]) + (c[t, 0] - b[t, 0]) * (gy - c[t, 1])) / den[t]
        w1 = ((c[t, 1] - a[t, 1]) * (gx - c[t, 0]) + (a[t, 0] - c[t, 0]) * (gy - c[t, 1])) / den[t]
        w2 = 1.0 - w0 - w1
        e = -0.02          # a little over the edge so neighbouring triangles leave no gaps
        inside = (w0 >= e) & (w1 >= e) & (w2 >= e)
        if not inside.any():
            continue
        yy, xx = gy[inside], gx[inside]
        out["mask"][yy, xx] = True
        ww = np.stack([w0[inside], w1[inside], w2[inside]], 1)
        for n, d in data.items():
            out[n][yy, xx] = ww @ d[t]
    return out


def dilate(img, mask, n=8):
    """Bleed covered texels outwards over the UV gutters."""
    img = img.copy()
    m = mask.copy()
    for _ in range(n):
        acc = np.zeros_like(img)
        cnt = np.zeros(m.shape, dtype=np.float32)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            sm = np.roll(m, (dy, dx), (0, 1))
            si = np.roll(img, (dy, dx), (0, 1))
            acc += si * sm[..., None] if img.ndim == 3 else si * sm
            cnt += sm
        grow = (~m) & (cnt > 0)
        if img.ndim == 3:
            img[grow] = acc[grow] / cnt[grow][:, None]
        else:
            img[grow] = acc[grow] / cnt[grow]
        m |= grow
    return img


def _hash(ix, iy, iz, seed):
    h = (ix * 374761393 + iy * 668265263 + iz * 2147483647 + seed * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF).astype(np.float32) / 65535.0


def noise3(p, freq, seed=0):
    """Value noise in 0..1 on points p [...,3] (metres) at `freq` cells per metre."""
    q = p.astype(np.float64) * freq + 1000.0
    i = np.floor(q).astype(np.int64)
    f = (q - i).astype(np.float32)
    f = f * f * (3 - 2 * f)
    r = 0
    for dz in (0, 1):
        for dy in (0, 1):
            for dx in (0, 1):
                w = (f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1]) * (f[..., 2] if dz else 1 - f[..., 2])
                r = r + w * _hash(i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz, seed)
    return r


def fbm(p, freq, octaves=4, seed=0, gain=0.5):
    r, a, tot = 0, 1.0, 0
    for o in range(octaves):
        r = r + a * noise3(p, freq * (2 ** o), seed + o * 17)
        tot += a
        a *= gain
    return r / tot


def cells(p, freq, seed=0):
    """Distance to the nearest of one jittered point per cell (0 at a point .. ~1): pores, freckles, stubble dots."""
    q = p.astype(np.float64) * freq + 1000.0
    i = np.floor(q).astype(np.int64)
    f = (q - i).astype(np.float32)
    best = np.full(p.shape[:-1], 9.0, dtype=np.float32)
    for dz in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                cx, cy, cz = i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz
                jx = _hash(cx, cy, cz, seed) + dx - f[..., 0]
                jy = _hash(cx, cy, cz, seed + 1) + dy - f[..., 1]
                jz = _hash(cx, cy, cz, seed + 2) + dz - f[..., 2]
                best = np.minimum(best, jx * jx + jy * jy + jz * jz)
    return np.sqrt(best)


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a + 1e-9), 0, 1)
    return t * t * (3 - 2 * t)


def sample(img, uv):
    """Bilinear sample of img [h,w,c] (row 0 = bottom) at uv [...,2]."""
    h, w = img.shape[:2]
    x = np.clip(uv[..., 0] * w - 0.5, 0, w - 1.001)
    y = np.clip(uv[..., 1] * h - 0.5, 0, h - 1.001)
    x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    return (img[y0, x0] * (1 - fx) * (1 - fy) + img[y0, x0 + 1] * fx * (1 - fy) + img[y0 + 1, x0] * (1 - fx) * fy + img[y0 + 1, x0 + 1] * fx * fy)


def load(path, size=None):
    im = Image.open(path).convert("RGBA")
    if size:
        im = im.resize((size, size), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32)[::-1] / 255.0


def save(path, img, size=None):
    a = np.clip(img[::-1] * 255.0 + 0.5, 0, 255).astype(np.uint8)
    im = Image.fromarray(a)
    if size and size != a.shape[0]:
        im = im.resize((size, size), Image.LANCZOS)
    im.save(path, optimize=True)


def normal_from_height(height, mask, texel_m, strength=1.0):
    """Tangent-space normal map (OpenGL, +Y up) from a height map in metres. texel_m: metres per texel [h,w]."""
    hpad = dilate(height, mask, 2)
    du = (np.roll(hpad, -1, 1) - np.roll(hpad, 1, 1)) * 0.5
    dv = (np.roll(hpad, -1, 0) - np.roll(hpad, 1, 0)) * 0.5
    s = np.maximum(texel_m, 1e-6)
    nx, ny = -du / s * strength, -dv / s * strength
    nz = np.ones_like(nx)
    l = np.sqrt(nx * nx + ny * ny + nz * nz)
    return np.stack([nx / l * 0.5 + 0.5, ny / l * 0.5 + 0.5, nz / l * 0.5 + 0.5], -1)


def texel_size(P, mask):
    """Metres per texel from the position map."""
    du = np.linalg.norm(np.roll(P, -1, 1) - P, axis=-1)
    dv = np.linalg.norm(np.roll(P, -1, 0) - P, axis=-1)
    s = (du + dv) * 0.5
    ok = mask & np.roll(mask, -1, 1) & np.roll(mask, -1, 0) & (s > 1e-7) & (s < 0.01)
    med = float(np.median(s[ok])) if ok.any() else 0.0005
    s = np.where(ok, s, med)
    return np.clip(s, med * 0.4, med * 2.5)
