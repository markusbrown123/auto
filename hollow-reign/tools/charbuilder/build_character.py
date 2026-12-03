"""Hollow Reign Character Builder: one character (and one age variant) from a parameter file to a Godot-ready GLB.

    blender -b --python tools/charbuilder/build_character.py -- --spec art/characters/orren/orren.json [--variant 40]
            [--size 2048] [--notex] [--noblend]

Writes   art/characters/<name>/<id>.blend            the editable source (all 67 face shapes, helpers, MPFB data)
         assets/chars/<id>/<id>.glb, <id>_lod1.glb   LOD0 (face rig, cards) and LOD1 (no shapes, decimated)
         assets/chars/<id>/*.png                      texture sets
         assets/chars/<id>/<id>.json                  manifest read by src/chars/char_model.gd
See docs/CHARACTER_BUILDER.md.
"""
import bpy, bmesh, sys, os, json, math, shutil, argparse, time
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

# The face shapes kept in the game file (the source .blend keeps the full ARKit 52 + 15 visemes).
EXPORT_SHAPES = ["eyeBlinkLeft", "eyeBlinkRight", "eyeSquintLeft", "eyeSquintRight", "eyeWideLeft", "eyeWideRight",
                 "browDownLeft", "browDownRight", "browInnerUp", "browOuterUpLeft", "browOuterUpRight",
                 "jawOpen", "mouthSmileLeft", "mouthSmileRight", "mouthFrownLeft", "mouthFrownRight", "mouthPressLeft", "mouthPressRight",
                 "cheekSquintLeft", "cheekSquintRight", "noseSneerLeft", "noseSneerRight",
                 "viseme_PP", "viseme_FF", "viseme_TH", "viseme_DD", "viseme_kk", "viseme_CH", "viseme_SS", "viseme_nn", "viseme_RR",
                 "viseme_aa", "viseme_E", "viseme_I", "viseme_O", "viseme_U"]


def deep_merge(a, b):
    out = dict(a)
    for k, v in b.items():
        out[k] = deep_merge(out[k], v) if isinstance(v, dict) and isinstance(out.get(k), dict) else v
    return out


def only(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def weights_of(obj, names):
    nv = len(obj.data.vertices)
    out = {n: np.zeros(nv, dtype=np.float32) for n in names}
    idx = {obj.vertex_groups[n].index: n for n in names if n in obj.vertex_groups}
    for v in obj.data.vertices:
        for g in v.groups:
            if g.group in idx:
                out[idx[g.group]][v.index] = g.weight
    return out


def set_material(obj, name):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def rigid_to(obj, bone_for_vertex):
    """Replace all weights: vertex i follows bone_for_vertex[i] alone."""
    obj.vertex_groups.clear()
    groups = {}
    for i, b in enumerate(bone_for_vertex):
        if b not in groups:
            groups[b] = obj.vertex_groups.new(name=b)
        groups[b].add([i], 1.0, "REPLACE")


def tri_count(obj):
    return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", required=True)
    ap.add_argument("--variant", default="")
    ap.add_argument("--size", type=int, default=2048)
    ap.add_argument("--notex", action="store_true")
    ap.add_argument("--noblend", action="store_true")
    ap.add_argument("--out", default=os.path.join(ROOT, "assets", "chars"))
    a = ap.parse_args(sys.argv[sys.argv.index("--") + 1:])
    spec = json.load(open(a.spec))
    if a.variant:
        spec = deep_merge(spec, spec["variants"][a.variant])
    cid = spec["name"] + ("_" + a.variant if a.variant else "")
    out = os.path.join(a.out, cid)
    os.makedirs(out, exist_ok=True)
    t0 = time.time()

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
    import cb_human as H, cb_tex as T, cb_skin as S, cb_hair, cb_cloth, cb_armor
    log = H.log

    # ---- 1. the human ------------------------------------------------------------------------------------------
    bm = H.make_human(spec)
    bm.name = "Human"
    H.add_face_shapes(bm)
    arm = H.add_rig(bm)
    arm.name = "Armature"
    joints = H.add_face_bones(bm, arm)
    parts = {}
    for kind, name in spec.get("parts", {}).items():
        if name:
            parts[kind] = H.add_part(bm, kind, name)
    H.FaceService.interpolate_targets(bm)
    if not a.noblend:
        src = os.path.join(os.path.dirname(os.path.abspath(a.spec)), cid + ".blend")
        bpy.ops.wm.save_as_mainfile(filepath=src, compress=True)
        log("source", src, "%.1f MB" % (os.path.getsize(src) / 1e6))

    # ---- 2. landmarks, jaw coefficients -------------------------------------------------------------------------
    me = bm.data
    nv = len(me.vertices)
    co = np.array([v.co[:] for v in me.vertices], dtype=np.float32)
    w = weights_of(bm, ["body", "lips", "ears", "scalp", "mixamorig:Head", "mixamorig:Neck"])
    body = w["body"] > 0.5
    le, re = np.array(joints["leye"]), np.array(joints["reye"])
    d = float(np.linalg.norm(le - re))
    mid = (le + re) * 0.5
    lipv = np.where((w["lips"] > 0.5) & body)[0]
    mouth = co[lipv].mean(0)
    mouth_l = co[lipv[np.argmax(co[lipv, 0])]]
    headv = body & (w["mixamorig:Head"] > 0.5)
    cand = np.where(headv & (np.abs(co[:, 0]) < 0.3 * d) & (co[:, 2] > mouth[2]) & (co[:, 2] < mid[2]))[0]
    nose = co[cand[np.argmin(co[cand, 1])]]
    cand = np.where(headv & (np.abs(co[:, 0]) < 0.12 * d) & (co[:, 1] < mouth[1] + 0.6 * d) & (co[:, 2] < mouth[2]))[0]
    chin_i = int(cand[np.argmin(co[cand, 2] + co[cand, 1] * 0.5)])
    chin = co[chin_i]
    face = S.Face(le, re, {"mouth": mouth, "mouth_l": mouth_l, "nose": nose, "chin": chin, "jaw": np.array(joints["jaw"])})
    log("landmarks (head units):", {k: [round(float(x), 2) for x in v] for k, v in face.pts.items()}, "eye distance %.1f mm" % (d * 1000))
    keys = me.shape_keys.key_blocks
    jaw = np.array(joints["jaw"])
    jaw_deg = {}
    r0 = chin - jaw
    for n in EXPORT_SHAPES:
        if n in keys:
            r1 = np.array(keys[n].data[chin_i].co[:]) - jaw
            ang = math.degrees(math.atan2(r1[2], -r1[1]) - math.atan2(r0[2], -r0[1]))
            if abs(ang) > 0.2:
                jaw_deg[n] = round(-ang, 2)          # positive = open
    log("jaw degrees per shape:", jaw_deg)

    # ---- 3. clean the meshes for the game ------------------------------------------------------------------------
    for o in [bm] + [p[0] for p in parts.values()]:
        if o.data.shape_keys:
            keep = EXPORT_SHAPES if o is bm or o.name.startswith(("eyelashes", "eyebrows")) else []
            for k in list(o.data.shape_keys.key_blocks):
                if k.name != "Basis" and k.name not in keep:
                    o.shape_key_remove(k)
            if len(o.data.shape_keys.key_blocks) == 1:
                o.shape_key_remove(o.data.shape_keys.key_blocks[0])
        for m in list(o.modifiers):
            if m.type != "ARMATURE":
                o.modifiers.remove(m)
    only(bm)
    bpy.ops.object.mode_set(mode="EDIT")
    b = bmesh.from_edit_mesh(me)
    b.verts.ensure_lookup_table()
    bmesh.ops.delete(b, geom=[v for v in b.verts if not body[v.index]], context="VERTS")
    bmesh.update_edit_mesh(me)
    bpy.ops.object.mode_set(mode="OBJECT")
    for g in list(bm.vertex_groups):
        if g.name.startswith(("joint-", "helper-", "Delete.")) or g.name in ("HelperGeometry", "JointCubes", "Left", "Right", "Mid"):
            bm.vertex_groups.remove(g)
    # eyes follow the eye bones, lower teeth and tongue the jaw
    if "eyes" in parts:
        eo = parts["eyes"][0]
        rigid_to(eo, ["mixamorig:LeftEye" if v.co.x > 0 else "mixamorig:RightEye" for v in eo.data.vertices])
        set_material(eo, "eye")
    if "teeth" in parts:
        to = parts["teeth"][0]
        m = to.modifiers.new("dec", "DECIMATE")
        m.ratio = float(spec.get("teeth_ratio", 0.22))
        only(to)
        bpy.ops.object.modifier_apply(modifier="dec")
        zs = np.array([v.co.z for v in to.data.vertices])
        zmid = (zs.min() + zs.max()) * 0.5
        rigid_to(to, ["mixamorig:Jaw" if v.co.z < zmid else "mixamorig:Head" for v in to.data.vertices])
        set_material(to, "teeth")
    if "tongue" in parts:
        go = parts["tongue"][0]
        rigid_to(go, ["mixamorig:Jaw"] * len(go.data.vertices))
        set_material(go, "tongue")
    for kind, mat in (("eyebrows", "brow"), ("eyelashes", "lash")):
        if kind in parts:
            set_material(parts[kind][0], mat)

    # ---- 4. head / body split, head UVs ----------------------------------------------------------------------------
    me.normals_split_custom_set_from_vertices([v.normal[:] for v in me.vertices])
    w = weights_of(bm, ["mixamorig:Head", "mixamorig:Neck", "mixamorig:Jaw"])
    hw = w["mixamorig:Head"] + w["mixamorig:Neck"]
    cut = float(spec.get("neck_cut", 0.6))
    only(bm)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="DESELECT")
    bpy.ops.object.mode_set(mode="OBJECT")
    for p in me.polygons:
        p.select = all(hw[i] >= cut for i in p.vertices)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.separate(type="SELECTED")
    bpy.ops.object.mode_set(mode="OBJECT")
    head = [o for o in bpy.context.selected_objects if o is not bm][0]
    head.name, bm.name = "Head", "Body"
    if bm.data.shape_keys:
        for k in list(bm.data.shape_keys.key_blocks)[::-1]:
            bm.shape_key_remove(k)
    only(head)
    head.data.uv_layers.new(name="UVHead")
    head.data.uv_layers.active = head.data.uv_layers["UVHead"]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=False, margin=0.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    set_material(head, "skin_head")
    set_material(bm, "skin_body")
    log("head %d tris, body %d tris" % (tri_count(head), tri_count(bm)))

    manifest = {"id": cid, "name": spec.get("display", spec["name"]), "height": spec.get("height_m", 1.8), "jaw_deg": jaw_deg,
                "shapes": [k for k in EXPORT_SHAPES if head.data.shape_keys and k in head.data.shape_keys.key_blocks],
                "eye_distance": d, "materials": {}, "meshes": {}, "sources": spec.get("sources", {})}
    mats = manifest["materials"]

    # ---- 5. hair, beard, clothes, armour (each returns the objects it adds and may hide body faces) -----------------
    extra = []
    ctx = {"spec": spec, "head": head, "body": bm, "arm": arm, "face": face, "out": out, "cid": cid, "size": a.size, "notex": a.notex,
           "manifest": manifest, "log": log, "root": ROOT, "shapes": manifest["shapes"]}
    extra += cb_cloth.build(ctx)
    extra += cb_armor.build(ctx)
    extra += cb_hair.build(ctx)

    # ---- 6. textures -----------------------------------------------------------------------------------------------
    skin = spec.get("skin", {})
    if not a.notex:
        tex = H.find_skin(skin.get("base", "middleage_caucasian_male"))
        base = T.load(tex["diffuseTexture"])
        ha = T.mesh_arrays(head, "UVHead", "UVMap", ["lips", "ears", "scalp"])
        S.bake_skin(ha, a.size, face, skin, base, os.path.join(out, cid + "_head"), True, log)
        if tri_count(bm) > 0:
            ba = T.mesh_arrays(bm, "UVMap", "UVMap", [])
            S.bake_skin(ba, int(spec.get("body_size", a.size)), face, skin, base, os.path.join(out, cid + "_body"), False, log)
    mats["skin_head"] = {"kind": "skin", "albedo": cid + "_head_albedo.png", "normal": cid + "_head_normal.png", "rsa": cid + "_head_rsa.png"}
    if tri_count(bm) > 0:
        mats["skin_body"] = {"kind": "skin", "albedo": cid + "_body_albedo.png", "normal": cid + "_body_normal.png", "rsa": cid + "_body_rsa.png"}
    U = H.USER_DATA
    def cp(srcp, name):
        if os.path.isfile(srcp):
            shutil.copyfile(srcp, os.path.join(out, name))
        return name
    eyes = spec.get("eyes", {})
    mats["eye"] = {"kind": "eye", "albedo": cp(os.path.join(U, "eyes", "materials", eyes.get("color", "brown") + "_eye.png"), cid + "_eye.png"), "tint": eyes.get("tint", [1, 1, 1])}
    if "teeth" in parts:
        mats["teeth"] = {"kind": "teeth", "albedo": cp(os.path.join(os.path.dirname(parts["teeth"][1]), "teeth.png"), cid + "_teeth.png")}
    if "tongue" in parts:
        mats["tongue"] = {"kind": "teeth", "albedo": cp(os.path.join(os.path.dirname(parts["tongue"][1]), "tongue01_diffuse.png"), cid + "_tongue.png")}
    hair_col = spec.get("hair_color", [0.25, 0.14, 0.08])
    for kind, mat in (("eyebrows", "brow"), ("eyelashes", "lash")):
        if kind in parts:
            ddir = os.path.dirname(parts[kind][1])
            pngs = [f for f in os.listdir(ddir) if f.endswith(".png")]
            mats[mat] = {"kind": "alpha", "albedo": cp(os.path.join(ddir, pngs[0]), cid + "_" + mat + ".png") if pngs else "",
                         "tint": spec.get("brow_color", hair_col) if mat == "brow" else [0.05, 0.04, 0.04], "tex_color": -1.0, "alpha_cut": 0.3, "shine": 0.08}

    if "hair" in parts:
        ho, hpath = parts["hair"]
        want = int(spec.get("hair_tris", 5000))
        if tri_count(ho) > want:
            only(ho)
            m = ho.modifiers.new("dec", "DECIMATE")
            m.ratio = want / tri_count(ho)
            bpy.ops.object.modifier_move_to_index(modifier="dec", index=0)
            bpy.ops.object.modifier_apply(modifier="dec")
        set_material(ho, "hairmesh")
        ddir = os.path.dirname(hpath)
        pngs = sorted(f for f in os.listdir(ddir) if f.endswith("_diffuse.png"))
        mats["hairmesh"] = {"kind": "alpha", "albedo": cp(os.path.join(ddir, pngs[0]), cid + "_hair.png") if pngs else "",
                            "tint": spec.get("hair_tint", [1, 1, 1]), "tex_color": 1.0, "alpha_cut": float(spec.get("hair_cut", 0.35)), "shine": float(spec.get("hair_shine", 0.05)), "rough": 0.7}

    # ---- 7. export ---------------------------------------------------------------------------------------------------
    if tri_count(bm) == 0:
        bpy.data.objects.remove(bm)
        bm = None
    if "UVMap" in head.data.uv_layers:
        head.data.uv_layers.remove(head.data.uv_layers["UVMap"])
    objs = [o for o in [head, bm] + [p[0] for p in parts.values()] + extra if o is not None]
    for o in objs:
        o.parent = arm
        if not any(m.type == "ARMATURE" for m in o.modifiers):
            o.modifiers.new("Armature", "ARMATURE").object = arm
        manifest["meshes"][o.name] = {"tris": tri_count(o), "verts": len(o.data.vertices), "material": o.data.materials[0].name if o.data.materials else "",
                                      "shapes": len(o.data.shape_keys.key_blocks) - 1 if o.data.shape_keys else 0}
    manifest["tris"] = sum(m["tris"] for m in manifest["meshes"].values())

    def export(path, sel):
        bpy.ops.object.select_all(action="DESELECT")
        for o in sel + [arm]:
            o.hide_set(False)
            o.select_set(True)
        bpy.context.view_layer.objects.active = arm
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=False, export_skins=True, export_morph=True,
                                  export_morph_normal=True, export_morph_tangent=False, export_tangents=True, export_materials="EXPORT", export_image_format="NONE",
                                  export_yup=True, export_animations=False, export_all_influences=False, export_def_bones=False, export_normals=True, export_texcoords=True)
    export(os.path.join(out, cid + ".glb"), objs)

    # ---- 8. LOD1: one decimated skin, no face shapes, no cards -------------------------------------------------------
    lod_objs = []
    drop = ("Beard", "Hair_cards", "eyelashes", "eyebrows", "tongue")
    target = int(spec.get("lod1_tris", 10000))
    keepers = [o for o in objs if not o.name.startswith(drop)]
    total = sum(tri_count(o) for o in keepers)
    ratio = min(1.0, target / max(total, 1))
    for o in keepers:
        only(o)
        if o.data.shape_keys:
            for k in list(o.data.shape_keys.key_blocks)[::-1]:
                o.shape_key_remove(k)
        if tri_count(o) > 150:
            m = o.modifiers.new("dec", "DECIMATE")
            m.ratio = max(ratio, 0.05)
            bpy.ops.object.modifier_move_to_index(modifier="dec", index=0)
            bpy.ops.object.modifier_apply(modifier="dec")
        lod_objs.append(o)
    manifest["lod1_tris"] = sum(tri_count(o) for o in lod_objs)
    export(os.path.join(out, cid + "_lod1.glb"), lod_objs)
    json.dump(manifest, open(os.path.join(out, cid + ".json"), "w"), indent=1)
    log("done %s: LOD0 %d tris, LOD1 %d tris, %.0f s" % (cid, manifest["tris"], manifest["lod1_tris"], time.time() - t0))
    for n, m in manifest["meshes"].items():
        log("   %-22s %6d tris %6d verts %2d shapes  %s" % (n, m["tris"], m["verts"], m["shapes"], m["material"]))


main()
