"""Character Builder, stage 1: a scripted MPFB 2 human from a parameter file.

Used by build_character.py (inside Blender 4.2 with the MPFB 2 extension enabled). Everything here is orchestration
of MPFB's own services: macro targets (sex, age, muscle, weight, proportions, height, ethnicity mix), detail targets
(nose, chin, cheeks ...), the Mixamo-named rig, the CC0 body parts (eyes, teeth, tongue, brows, lashes) and the CC0
ARKit face units and Meta visemes as shape keys.
"""
import bpy, os, glob, gzip, math
import numpy as np
from mathutils import Vector

from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.services.faceservice import FaceService, META_VISEMES, ARKIT_FACEUNITS
from bl_ext.user_default.mpfb.services.objectservice import ObjectService

SYS_TARGETS = LocationService.get_mpfb_data("targets")
USER_DATA = LocationService.get_user_data()


def log(*a):
    print("[charbuilder]", *a, flush=True)


def find_target(name):
    """'nose/nose-hump-incr' or 'elvs_jowls_1' -> absolute path of the .target(.gz)."""
    for root in (SYS_TARGETS, os.path.join(USER_DATA, "targets")):
        for ext in (".target.gz", ".target"):
            p = os.path.join(root, name + ext)
            if os.path.isfile(p):
                return p
        hits = glob.glob(os.path.join(root, "**", os.path.basename(name) + ".target*"), recursive=True)
        hits = [h for h in hits if not h.endswith(".thumb")]
        if hits:
            return hits[0]
    raise FileNotFoundError("target " + name)


def find_asset(kind, name):
    """kind: eyes, teeth, tongue, eyebrows, eyelashes, hair, clothes -> the .mhclo (or .proxy) path."""
    for root in (USER_DATA, LocationService.get_mpfb_data("")):
        for ext in ("mhclo", "proxy"):
            hits = glob.glob(os.path.join(root, kind, name, "*." + ext)) + glob.glob(os.path.join(root, kind, "*", name, "*." + ext))
            if hits:
                return hits[0]
    raise FileNotFoundError("%s/%s" % (kind, name))


def find_skin(name):
    hits = glob.glob(os.path.join(USER_DATA, "skins", name, "*.mhmat"))
    if not hits:
        raise FileNotFoundError("skin " + name)
    tex = {}
    for line in open(hits[0], encoding="utf-8", errors="ignore"):
        p = line.split()
        if len(p) >= 2 and p[0] in ("diffuseTexture", "normalmapTexture", "specularmapTexture"):
            tex[p[0]] = os.path.join(os.path.dirname(hits[0]), p[1])
    return tex


def make_human(spec):
    """The base mesh with macro and detail targets applied and baked. Returns the basemesh object (metres, Z up)."""
    macro = TargetService.get_default_macro_info_dict()
    for k, v in spec.get("macros", {}).items():
        if k == "race":
            macro["race"].update(v)
        else:
            macro[k] = v
    bm = HumanService.create_human(scale=0.1, macro_detail_dict=macro, mask_helpers=False)
    for name, w in spec.get("targets", {}).items():
        if abs(w) < 1e-4:
            continue
        # symmetric shorthand: "cheek/cheek-bones-incr" loads the l- and r- targets
        names = [name]
        d, b = os.path.split(name)
        try:
            find_target(name)
        except FileNotFoundError:
            names = [os.path.join(d, "l-" + b), os.path.join(d, "r-" + b)]
        for n in names:
            TargetService.load_target(bm, find_target(n), weight=w, name=os.path.basename(n))
    TargetService.bake_targets(bm)
    return bm


def add_face_shapes(bm):
    """ARKit 52 face units and the 15 Meta visemes as shape keys on the base mesh (CC0 packs by Mika Suominen)."""
    FaceService.load_targets(bm, load_microsoft_visemes=False, load_meta_visemes=True, load_arkit_faceunits=True)
    keys = [k.name for k in bm.data.shape_keys.key_blocks if k.name != "Basis"]
    log("face shapes:", len(keys))
    return keys


def add_rig(bm):
    arm = HumanService.add_builtin_rig(bm, "mixamo")
    return arm


def joint_pos(bm, group):
    """Centre of one of MakeHuman's joint helper cubes (e.g. 'joint-l-eye'), in object space."""
    gi = bm.vertex_groups[group].index
    pts = [v.co for v in bm.data.vertices if any(g.group == gi and g.weight > 0.5 for g in v.groups)]
    c = Vector((0, 0, 0))
    for p in pts:
        c += p
    return c / max(len(pts), 1)


def add_face_bones(bm, arm):
    """Jaw, LeftEye and RightEye bones under Head, at MakeHuman's own joint positions."""
    jaw = joint_pos(bm, "joint-jaw")
    chin = joint_pos(bm, "joint-mouth") if "joint-mouth" in bm.vertex_groups else jaw + Vector((0, -0.08, -0.05))
    le, re = joint_pos(bm, "joint-l-eye"), joint_pos(bm, "joint-r-eye")
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    head = eb["mixamorig:Head"]
    for name, h, t in (("mixamorig:Jaw", jaw, chin), ("mixamorig:LeftEye", le, le + Vector((0, -0.03, 0))), ("mixamorig:RightEye", re, re + Vector((0, -0.03, 0)))):
        b = eb.new(name)
        b.head, b.tail = h, t
        b.parent = head
        b.use_deform = True
    bpy.ops.object.mode_set(mode="OBJECT")
    return {"jaw": jaw, "leye": le, "reye": re}


def add_part(bm, kind, name):
    path = find_asset(kind, name)
    obj = HumanService.add_mhclo_asset(path, bm, asset_type=kind.capitalize(), subdiv_levels=0, material_type="NONE",
                                       set_up_rigging=True, interpolate_weights=True, import_subrig=False, import_weights=False)
    obj.name = kind + "_" + name
    for m in list(obj.modifiers):
        if m.type == "SUBSURF":
            obj.modifiers.remove(m)
    return obj, path
