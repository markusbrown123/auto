"""Character Builder: refit one of the game's existing armour suits onto a builder body.

The knights' suits (assets/models/knight_*.glb) are single skinned meshes on the same mixamo-named skeleton the
builder uses, but each stands in its own proportions. Refit:
  1. the suit is laid over the body by the best rigid fit of its joints to the body's joints (rotation, one scale);
  2. every bone gets a transform that carries the suit's segment onto the body's segment: swing to its direction,
     stretch to its length, and a girth factor across it. The suit is skinned by those transforms with its own
     weights, so plates travel with the limb they are strapped to;
  3. the suit then stands in the body's rest pose, so it binds to the body's skeleton with the weights it came with;
  4. the helm (and anything else listed in "remove") is cut off, and the skin the suit covers is deleted.
The suit keeps its own texture set (the manifest points at the files in assets/models, so nothing is duplicated),
or gets a recoloured albedo ("recolor") written next to the character.

Spec:  "armor": {"suit": "assets/models/knight_f_garrison.glb", "remove": ["Head"], "remove_w": 0.5, "girth": 1.0,
                 "girth_bones": {"LeftArm": 0.95}, "skin_above": -0.05, "keep_hands": false, "boots_top": 0.4,
                 "recolor": {"cloth": [..], "metal": [..], "metal_from": 0.5}}
"""
import bpy, bmesh, os, glob
import numpy as np
import cb_tex as T

CHAIN = {"Hips": "Spine", "Spine": "Spine1", "Spine1": "Spine2", "Spine2": "Neck", "Neck": "Head",
         "Shoulder": "Arm", "Arm": "ForeArm", "ForeArm": "Hand", "Hand": "HandMiddle1", "UpLeg": "Leg", "Leg": "Foot", "Foot": "ToeBase"}


def short(n):
    return n.split(":")[-1]


def child_of(name):
    for side in ("Left", "Right"):
        if name.startswith(side):
            c = CHAIN.get(name[len(side):])
            return side + c if c else None
    return CHAIN.get(name)


def kabsch(A, B):
    """Rotation about z, uniform scale and offset taking points A onto B (least squares)."""
    ca, cb = A.mean(0), B.mean(0)
    a, b = A - ca, B - cb
    ang = np.arctan2((a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]).sum(), (a[:, 0] * b[:, 0] + a[:, 1] * b[:, 1]).sum())
    c, s = np.cos(ang), np.sin(ang)
    R = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]], dtype=np.float64)
    ar = a @ R.T
    k = (ar * b).sum() / (ar * ar).sum()
    return R, k, ca, cb


def swing(u, v):
    """The smallest rotation taking unit u to unit v."""
    c = float(u @ v)
    ax = np.cross(u, v)
    s = np.linalg.norm(ax)
    if s < 1e-6:
        return np.eye(3)
    ax /= s
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + s * K + (1 - c) * K @ K


def build(ctx):
    spec = ctx["spec"]
    cfg = spec.get("armor")
    if not cfg:
        return []
    log, arm, body = ctx["log"], ctx["arm"], ctx["body"]
    path = os.path.join(ctx["root"], cfg["suit"])
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path, merge_vertices=True)
    new = [o for o in bpy.data.objects if o not in before]
    meshes = [o for o in new if o.type == "MESH" and len(o.vertex_groups) > 0]
    suit = max(meshes, key=lambda o: len(o.data.vertices))
    sarm = [o for o in new if o.type == "ARMATURE"][0]
    me = suit.data
    nv = len(me.vertices)
    mw = np.array(suit.matrix_world, dtype=np.float64)
    V = np.array([v.co[:] for v in me.vertices], dtype=np.float64) @ mw[:3, :3].T + mw[:3, 3]
    aw = np.array(sarm.matrix_world, dtype=np.float64)
    Js = {short(b.name): np.array(b.head_local[:], dtype=np.float64) @ aw[:3, :3].T + aw[:3, 3] for b in sarm.data.bones}
    par_s = {short(b.name): (short(b.parent.name) if b.parent else None) for b in sarm.data.bones}
    Jm = {short(b.name): np.array(b.head_local[:], dtype=np.float64) for b in arm.data.bones}
    Tm = {short(b.name): np.array(b.tail_local[:], dtype=np.float64) for b in arm.data.bones}

    # 1. rigid fit on the big joints
    keys = [k for k in ("Hips", "Spine2", "Neck", "Head", "LeftArm", "RightArm", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot",
                        "LeftForeArm", "RightForeArm", "LeftHand", "RightHand") if k in Js and k in Jm]
    R, k, ca, cb = kabsch(np.array([Js[n] for n in keys]), np.array([Jm[n] for n in keys]))
    fit = lambda P: ((P - ca) @ R.T) * k + cb
    V = fit(V)
    Js = {n: fit(p[None])[0] for n, p in Js.items()}
    log("armour %s: rigid fit scale %.3f, turn %.0f deg" % (os.path.basename(path), k, np.degrees(np.arctan2(R[1, 0], R[0, 0]))))

    # 2. per-bone carry
    girth = float(cfg.get("girth", 1.0))
    gb = cfg.get("girth_bones", {})
    Tb = {}
    floor_s = float(V[:, 2].min())
    def carry(n):
        if n in Tb:
            return Tb[n]
        c = child_of(n)
        if n in ("LeftFoot", "RightFoot") and n in Jm:
            # a foot keeps the shin's swing (suits stand on heels of their own height) and is pressed to the floor
            hs, M, hm = carry(par_s[n])
            Rz = M / max(np.linalg.norm(M[:, 2]), 1e-6)
            Tb[n] = (Js[n], Rz @ np.diag([girth, girth, Jm[n][2] / max(Js[n][2] - floor_s, 1e-3)]), Jm[n])
        elif n in Jm and c and c in Js and c in Jm and not n.endswith("ToeBase"):
            ds, dm = Js[c] - Js[n], Jm[c] - Jm[n]
            ls, lm = np.linalg.norm(ds), np.linalg.norm(dm)
            ds, dm = ds / ls, dm / lm
            g = float(gb.get(n, gb.get(n.replace("Left", "").replace("Right", ""), girth)))
            A = g * np.eye(3) + (lm / ls - g) * np.outer(ds, ds)
            Tb[n] = (Js[n], swing(ds, dm) @ A, Jm[n])
        else:
            p = par_s.get(n)
            if p is None:
                Tb[n] = (Js[n], np.eye(3), Jm.get(n, Js[n]))
            else:
                hs, M, hm = carry(p)
                Tb[n] = (Js[n], M, hm + M @ (Js[n] - hs))       # rides its parent rigidly
        return Tb[n]
    for n in Js:
        carry(n)

    names = [g.name for g in suit.vertex_groups]
    W = np.zeros((nv, len(names)), dtype=np.float32)
    for v in me.vertices:
        for g in v.groups:
            W[v.index, g.group] = g.weight
    W /= np.maximum(W.sum(1, keepdims=True), 1e-6)
    out = np.zeros_like(V)
    for gi, gn in enumerate(names):
        n = short(gn)
        if n not in Tb or not W[:, gi].any():
            continue
        hs, M, hm = Tb[n]
        sel = W[:, gi] > 0
        out[sel] += W[sel, gi:gi + 1] * ((V[sel] - hs) @ M.T + hm)
    V = out

    # 3. onto the body's skeleton: the mesh now lives in the body's space
    suit.parent = None
    for m in list(suit.modifiers):
        suit.modifiers.remove(m)
    suit.matrix_world = np.eye(4).tolist()
    me.vertices.foreach_set("co", V.reshape(-1).astype(np.float32))
    have = {b.name for b in arm.data.bones}
    wn = {short(n): W[:, i].copy() for i, n in enumerate(names)}
    for n in list(wn):          # bones the builder skeleton lacks hand their weight to the nearest ancestor it has
        if "mixamorig:" + n not in have:
            p = par_s.get(n)
            while p and "mixamorig:" + p not in have:
                p = par_s.get(p)
            if p:
                wn[p] = wn.get(p, 0) + wn[n]
            del wn[n]
    for g in list(suit.vertex_groups):
        suit.vertex_groups.remove(g)
    for n, w in wn.items():
        g = suit.vertex_groups.new(name="mixamorig:" + n)
        for i in np.nonzero(w > 0.004)[0]:
            g.add([int(i)], float(w[i]), "REPLACE")
    for o in new:
        if o is not suit:
            bpy.data.objects.remove(o, do_unlink=True)
    for c in list(suit.users_collection):
        c.objects.unlink(suit)
    bpy.context.scene.collection.objects.link(suit)
    suit.name = "Armor"

    # 4. cut the helm (and feet, when the character wears the builder's own flat boots)
    rem = np.zeros(nv, dtype=np.float32)
    for n in cfg.get("remove", ["Head"]):
        for k_, w in wn.items():
            if k_ == n or k_.startswith(n):
                rem += w
    doomed = rem >= float(cfg.get("remove_w", 0.5))
    cut_planes = []
    top = cfg.get("boots_top")
    if top is not None:
        for s in ("Left", "Right"):
            a_, b_ = Jm[s + "Leg"], Jm[s + "Foot"]
            ab = b_ - a_
            t = ((V - a_) @ ab) / float(ab @ ab)
            leg = (wn.get(s + "Leg", 0) + wn.get(s + "Foot", 0) + wn.get(s + "ToeBase", 0)) > 0.5
            doomed |= leg & (t > float(top))
            cut_planes.append((a_, ab, float(top), leg))
    bm_ = bmesh.new()
    bm_.from_mesh(me)
    bm_.verts.ensure_lookup_table()
    kill = [f for f in bm_.faces if sum(1 for v in f.verts if doomed[v.index]) * 2 > len(f.verts)]
    bmesh.ops.delete(bm_, geom=kill, context="FACES")
    bmesh.ops.delete(bm_, geom=[v for v in bm_.verts if not v.link_faces], context="VERTS")
    for a_, ab, top_, _ in cut_planes:        # border vertices left past the cut are pulled back onto its plane
        for v in bm_.verts:
            if v.is_boundary:
                p = np.array(v.co[:])
                t = float((p - a_) @ ab) / float(ab @ ab)
                if top_ - 0.12 < t < top_ + 0.3 and np.linalg.norm(p - (a_ + t * ab)) < 0.16:
                    v.co = (p - (t - top_) * ab).tolist()
    bm_.to_mesh(me)
    bm_.free()
    if me.has_custom_normals:
        bpy.context.view_layer.objects.active = suit
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    for p in me.polygons:
        p.use_smooth = True
    me.update()
    log("armour: %d tris after the cut (%d faces removed)" % (sum(len(p.vertices) - 2 for p in me.polygons), len(kill)))

    # skin under the suit goes: the neck stays (and the hands, if asked)
    bco = np.array([v.co[:] for v in body.data.vertices], dtype=np.float32)
    keep = bco[:, 2] > float(Jm["Neck"][2]) + float(cfg.get("skin_above", -0.05))
    if cfg.get("keep_hands"):
        names_b = [g.name for g in body.vertex_groups]
        for v in body.data.vertices:
            if sum(g.weight for g in v.groups if "Hand" in names_b[g.group]) > 0.5:
                keep[v.index] = True
    b2 = bmesh.new()
    b2.from_mesh(body.data)
    b2.verts.ensure_lookup_table()
    gone = [f for f in b2.faces if not all(keep[v.index] for v in f.verts)]
    bmesh.ops.delete(b2, geom=gone, context="FACES")
    bmesh.ops.delete(b2, geom=[v for v in b2.verts if not v.link_faces], context="VERTS")
    b2.to_mesh(body.data)
    b2.free()
    body.data.update()

    # material
    suit.data.materials.clear()
    suit.data.materials.append(bpy.data.materials.get("suit") or bpy.data.materials.new("suit"))
    base = os.path.splitext(path)[0]
    def tex(tag):
        hits = glob.glob(base + "_" + tag + "_*")
        hits = [h for h in hits if not h.endswith(".import")]
        return hits[0] if hits else ""
    col, nrm, orm = tex("Color"), tex("NormalGL"), tex("ORM")
    res = lambda p: "res://" + os.path.relpath(p, ctx["root"]).replace(os.sep, "/") if p else ""
    mat = {"kind": "pbr", "albedo": res(col), "normal": res(nrm), "orm": res(orm), "metal": float(cfg.get("metal", 1.0)), "source": cfg["suit"]}
    if "tint" in cfg:
        mat["tint"] = cfg["tint"]
    rc = cfg.get("recolor")
    if rc and col and not ctx["notex"]:
        a = T.load(col)[..., :3]
        o = T.load(orm)[..., :3] if orm else np.zeros_like(a)
        lum = (a ** 2.2) @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
        metal = T.smooth(o[..., 2], float(rc.get("metal_from", 0.35)), float(rc.get("metal_from", 0.35)) + 0.25)
        sat = a.max(-1) - a.min(-1)
        gold = metal * T.smooth(sat, float(rc.get("gold_sat", 0.10)), float(rc.get("gold_sat", 0.10)) + 0.12) if rc.get("gold_keeps_trim", True) else metal
        l = np.clip(lum * float(rc.get("gain", 1.6)), 0, 1)[..., None]
        cloth = np.array(rc.get("cloth", [0.82, 0.78, 0.68]), dtype=np.float32) ** 2.2
        plate = np.array(rc.get("plate", [0.86, 0.83, 0.74]), dtype=np.float32) ** 2.2
        trim = np.array(rc.get("gold", [0.95, 0.72, 0.30]), dtype=np.float32) ** 2.2
        lift = float(rc.get("lift", 0.25))
        c = (cloth * (lift + (1 - lift) * l)) * (1 - metal[..., None]) + (plate * (lift + (1 - lift) * l)) * metal[..., None]
        c = c * (1 - gold[..., None]) + trim * (0.15 + l * 1.3) * gold[..., None]
        keep_ = float(rc.get("keep", 0.0))
        c = np.clip(c, 0, 1) ** (1 / 2.2) * (1 - keep_) + a * keep_
        name = "%s_suit_albedo.png" % ctx["cid"]
        T.save(os.path.join(ctx["out"], name), np.clip(c, 0, 1))
        mat["albedo"] = name
    ctx["manifest"]["materials"]["suit"] = mat
    return [suit]
