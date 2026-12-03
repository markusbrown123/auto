"""Normalises a rigged humanoid (FBX, glTF/GLB or .blend) into the GLB form the game reads, in Blender, headless.

    blender -b --python tools/import_character.py -- --in=<file> --out=<file.glb> [--tex=2048] [--keep_all]
        [--report=<file.json>]

What it does:
1. Bones: renames the skeleton to the bare Mixamo names `SkinDriver.attach` looks up (Hips, Spine, ..., LeftHand,
   LeftHandIndex1, ...). Understood sources: Mixamo (with or without the `mixamorig:` prefix), Unreal-style names
   (MPFB's "game_engine" rig, the UE4/UE5 mannequin body), and Godot's humanoid profile names. A bone it does not
   know keeps its name (a jaw or eye bone is carried along and ignored by the driver). It fails if any bone the
   driver requires is missing, with the list.
2. Face shapes: renames shape keys to Apple's ARKit names (eyeBlinkLeft, jawOpen, ...). Understood sources: ARKit
   names in any letter case, with `_L`/`_R`/`.L`/`.R` suffix variants, and MakeHuman's expression units (a
   symmetric unit is split into Left and Right halves at the mid-line).
3. Visemes: builds `viseme_A` ... `viseme_H` (Rhubarb Lip Sync's mouth shapes A-H; X is the rest pose, all zero) as
   fixed mixes of the ARKit mouth shapes, in `VISEMES`. A mix uses only the shapes the model has; a viseme with
   none of its shapes is reported missing.
4. Keeps the game set (`KEEP`, about 20 shapes; docs/CHARACTER_DEVELOPMENT_PLAN.md 1.1) unless --keep_all.
5. Scales images larger than --tex down to it, and exports a GLB with skin and morph targets, no animation.
6. Prints, and writes to --report, the triangles per mesh, the bones it renamed, the shapes it found and built.

Licensed sources: write --out outside this public repository, or under assets/private/ (git-ignored).
"""
import json
import os
import sys

import bpy

ARGS = dict(a.lstrip("-").split("=", 1) if "=" in a else (a.lstrip("-"), "1")
            for a in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []))

# what SkinDriver.attach rejects a model without, and what it uses when present
REQUIRED = ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftArm", "LeftForeArm", "LeftHand", "RightArm",
            "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
USED = ["LeftShoulder", "RightShoulder", "LeftToeBase", "RightToeBase", "LeftHandIndex1", "LeftHandMiddle1",
        "LeftHandPinky1", "RightHandIndex1", "RightHandMiddle1", "RightHandPinky1"]

FINGERS = {"thumb": "Thumb", "index": "Index", "middle": "Middle", "ring": "Ring", "pinky": "Pinky"}


def _unreal_names() -> dict:
    m = {"pelvis": "Hips", "spine_01": "Spine", "spine_02": "Spine1", "spine_03": "Spine2", "neck_01": "Neck",
         "head": "Head"}
    for s, side in (("l", "Left"), ("r", "Right")):
        m.update({"clavicle_" + s: side + "Shoulder", "upperarm_" + s: side + "Arm", "lowerarm_" + s: side + "ForeArm",
                  "hand_" + s: side + "Hand", "thigh_" + s: side + "UpLeg", "calf_" + s: side + "Leg",
                  "foot_" + s: side + "Foot", "ball_" + s: side + "ToeBase"})
        for f, F in FINGERS.items():
            for i in (1, 2, 3):
                m["%s_0%d_%s" % (f, i, s)] = "%sHand%s%d" % (side, F, i)
    return m


def _godot_names() -> dict:
    m = {"Hips": "Hips", "Spine": "Spine", "Chest": "Spine1", "UpperChest": "Spine2", "Neck": "Neck", "Head": "Head"}
    for side in ("Left", "Right"):
        m.update({side + "Shoulder": side + "Shoulder", side + "UpperArm": side + "Arm",
                  side + "LowerArm": side + "ForeArm", side + "Hand": side + "Hand", side + "UpperLeg": side + "UpLeg",
                  side + "LowerLeg": side + "Leg", side + "Foot": side + "Foot", side + "Toes": side + "ToeBase"})
        for F, n in (("Thumb", ("Metacarpal", "Proximal", "Distal")), ("Index", ("Proximal", "Intermediate", "Distal")),
                     ("Middle", ("Proximal", "Intermediate", "Distal")), ("Ring", ("Proximal", "Intermediate", "Distal")),
                     ("Little", ("Proximal", "Intermediate", "Distal"))):
            for i, part in enumerate(n):
                m["%s%s%s" % (side, F, part)] = "%sHand%s%d" % (side, "Pinky" if F == "Little" else F, i + 1)
    return m


BONE_MAPS = {"unreal": _unreal_names(), "godot": _godot_names()}

ARKIT = ["eyeBlinkLeft", "eyeLookDownLeft", "eyeLookInLeft", "eyeLookOutLeft", "eyeLookUpLeft", "eyeSquintLeft",
         "eyeWideLeft", "eyeBlinkRight", "eyeLookDownRight", "eyeLookInRight", "eyeLookOutRight", "eyeLookUpRight",
         "eyeSquintRight", "eyeWideRight", "jawForward", "jawLeft", "jawRight", "jawOpen", "mouthClose", "mouthFunnel",
         "mouthPucker", "mouthLeft", "mouthRight", "mouthSmileLeft", "mouthSmileRight", "mouthFrownLeft",
         "mouthFrownRight", "mouthDimpleLeft", "mouthDimpleRight", "mouthStretchLeft", "mouthStretchRight",
         "mouthRollLower", "mouthRollUpper", "mouthShrugLower", "mouthShrugUpper", "mouthPressLeft", "mouthPressRight",
         "mouthLowerDownLeft", "mouthLowerDownRight", "mouthUpperUpLeft", "mouthUpperUpRight", "browDownLeft",
         "browDownRight", "browInnerUp", "browOuterUpLeft", "browOuterUpRight", "cheekPuff", "cheekSquintLeft",
         "cheekSquintRight", "noseSneerLeft", "noseSneerRight", "tongueOut"]

# MakeHuman expression units -> ARKit. A list of two splits a symmetric unit into left and right halves;
# "browInnerUp" is ARKit's single inner-brow shape, made from both of MakeHuman's halves.
MAKEHUMAN = {"eye-left-closure": "eyeBlinkLeft", "eye-right-closure": "eyeBlinkRight",
             "eye-left-slit": "eyeSquintLeft", "eye-right-slit": "eyeSquintRight",
             "eye-left-opened-up": "eyeWideLeft", "eye-right-opened-up": "eyeWideRight",
             "eyebrows-left-down": "browDownLeft", "eyebrows-right-down": "browDownRight",
             "eyebrows-left-extern-up": "browOuterUpLeft", "eyebrows-right-extern-up": "browOuterUpRight",
             "eyebrows-left-inner-up": "browInnerUp", "eyebrows-right-inner-up": "browInnerUp",
             "mouth-open": "jawOpen", "mouth-pursing": "mouthPucker", "mouth-protusion": "mouthFunnel",
             "mouth-corner-puller": ["mouthSmileLeft", "mouthSmileRight"],
             "mouth-depression": ["mouthFrownLeft", "mouthFrownRight"],
             "mouth-compression": ["mouthPressLeft", "mouthPressRight"],
             "mouth-retraction": ["mouthStretchLeft", "mouthStretchRight"],
             "mouth-upward-retraction": ["mouthUpperUpLeft", "mouthUpperUpRight"],
             "nose-left-elevation": "noseSneerLeft", "nose-right-elevation": "noseSneerRight"}

# Rhubarb Lip Sync's mouth shapes as mixes of ARKit shapes (A: M B P; B: K S T EE; C: EH AE; D: AA; E: AO ER;
# F: UW OW W; G: F V; H: L). First guesses, to be tuned by eye on the first real head.
VISEMES = {
    "viseme_A": {"mouthPressLeft": 0.6, "mouthPressRight": 0.6, "mouthClose": 0.3},
    "viseme_B": {"jawOpen": 0.12, "mouthStretchLeft": 0.35, "mouthStretchRight": 0.35},
    "viseme_C": {"jawOpen": 0.35, "mouthStretchLeft": 0.2, "mouthStretchRight": 0.2},
    "viseme_D": {"jawOpen": 0.75},
    "viseme_E": {"jawOpen": 0.3, "mouthFunnel": 0.55},
    "viseme_F": {"mouthPucker": 0.85, "jawOpen": 0.06},
    "viseme_G": {"jawOpen": 0.06, "mouthRollLower": 0.6, "mouthUpperUpLeft": 0.25, "mouthUpperUpRight": 0.25},
    "viseme_H": {"jawOpen": 0.4, "tongueOut": 0.2},
}

# the shapes played in the game (CHARACTER_DEVELOPMENT_PLAN.md 1.1); the rest stay in the source file
KEEP = ["eyeBlinkLeft", "eyeBlinkRight", "jawOpen", "browDownLeft", "browDownRight", "browInnerUp", "browOuterUpLeft",
        "browOuterUpRight", "mouthSmileLeft", "mouthSmileRight", "mouthFrownLeft", "mouthFrownRight", "eyeSquintLeft",
        "eyeSquintRight"] + list(VISEMES)


def load(path: str) -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ext = os.path.splitext(path)[1].lower()
    if ext == ".blend":
        bpy.ops.wm.open_mainfile(filepath=path)
    elif ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=path, automatic_bone_orientation=False, ignore_leaf_bones=False)
    elif ext in (".glb", ".gltf"):
        bpy.ops.import_scene.gltf(filepath=path)
    else:
        raise SystemExit("import_character: unknown input type " + ext)


def rename_bones(arm: bpy.types.Object, rep: dict) -> None:
    names = [b.name for b in arm.data.bones]
    short = {n: n.split(":")[-1].removeprefix("mixamorig_").removeprefix("mixamorig") for n in names}
    best, best_hits = None, 0
    for key, m in BONE_MAPS.items():
        hits = sum(1 for n in names if short[n] in m or short[n].lower() in m)
        if hits > best_hits:
            best, best_hits = key, hits
    mixamo_hits = sum(1 for n in names if short[n] in REQUIRED)
    renamed = {}
    if best is not None and best_hits > mixamo_hits:
        m = BONE_MAPS[best]
        for b in arm.data.bones:
            to = m.get(short[b.name], m.get(short[b.name].lower()))
            if to and to != b.name:
                renamed[b.name] = to
    else:
        best = "mixamo"
        for b in arm.data.bones:
            if short[b.name] != b.name and short[b.name] in REQUIRED + USED:
                renamed[b.name] = short[b.name]
    # vertex groups follow bone names in Blender's own rename; rename through the data so weights stay bound
    for old, new in renamed.items():
        arm.data.bones[old].name = new
    have = {b.name for b in arm.data.bones}
    rep["skeleton_source"] = best
    rep["bones"] = len(have)
    rep["bones_renamed"] = len(renamed)
    rep["bones_missing_required"] = [n for n in REQUIRED if n not in have]
    rep["bones_missing_used"] = [n for n in USED if n not in have]
    rep["bones_extra"] = sorted(n for n in have if n not in REQUIRED + USED and not n.startswith(("Left", "Right")))
    # SkinDriver reads heights in the skeleton's own space with the floor at 0 (it scales by the head's height):
    # a skeleton whose origin is at the hips makes the character twice as tall
    if "LeftFoot" in have and "Head" in have:
        foot = arm.data.bones["LeftFoot"].head_local.z
        head = arm.data.bones["Head"].head_local.z
        rep["skeleton_floor_check"] = "ok" if abs(foot) < 0.25 * abs(head - foot) else (
            "the skeleton's origin is not at the floor (ankle at %.2f, head at %.2f in its own space)" % (foot, head))


def _key_delta(obj, kb):
    basis = obj.data.shape_keys.reference_key
    return [kb.data[i].co - basis.data[i].co for i in range(len(basis.data))]


def _side_weights(obj, left_sign: float):
    """Per vertex, how much of a symmetric shape belongs to the character's left (1) or right (0), blended over
    1 cm at the mid-line."""
    w = []
    for v in obj.data.vertices:
        x = v.co.x * left_sign
        t = max(0.0, min(1.0, (x + 0.005) / 0.01))
        w.append(t * t * (3 - 2 * t))
    return w


def _add_key(obj, name: str, deltas) -> None:
    basis = obj.data.shape_keys.reference_key
    kb = obj.shape_key_add(name=name, from_mix=False)
    kb.relative_key = basis
    for i, d in enumerate(deltas):
        kb.data[i].co = basis.data[i].co + d


def rename_shapes(obj, left_sign: float, rep: dict) -> None:
    keys = obj.data.shape_keys.key_blocks
    lower = {a.lower(): a for a in ARKIT}
    for suffix_l, suffix_r in (("_l", "_r"), (".l", ".r"), ("_left", "_right")):
        for a in ARKIT:
            if a.endswith("Left"):
                lower[(a[:-4] + suffix_l).lower()] = a
            if a.endswith("Right"):
                lower[(a[:-5] + suffix_r).lower()] = a
    combine = {}
    for kb in list(keys)[1:]:
        n = kb.name
        if n in ARKIT:
            continue
        if n.lower() in lower:
            kb.name = lower[n.lower()]
            continue
        to = MAKEHUMAN.get(n)
        if to is None:
            continue
        if isinstance(to, list):
            d = _key_delta(obj, kb)
            w = _side_weights(obj, left_sign)
            _add_key(obj, to[0], [d[i] * w[i] for i in range(len(d))])
            _add_key(obj, to[1], [d[i] * (1.0 - w[i]) for i in range(len(d))])
            obj.shape_key_remove(kb)
        elif sum(1 for v in MAKEHUMAN.values() if v == to) > 1:
            combine.setdefault(to, []).append(kb)
        else:
            kb.name = to
    for to, kbs in combine.items():
        ds = [_key_delta(obj, kb) for kb in kbs]
        _add_key(obj, to, [sum((d[i] for d in ds), ds[0][i] * 0) for i in range(len(ds[0]))])
        for kb in kbs:
            obj.shape_key_remove(kb)


def build_visemes(obj, rep: dict) -> None:
    keys = obj.data.shape_keys.key_blocks
    for vis, mix in VISEMES.items():
        parts = [(keys[n], w) for n, w in mix.items() if n in keys]
        if not parts:
            rep.setdefault("visemes_missing", {})[obj.name] = rep.get("visemes_missing", {}).get(obj.name, []) + [vis]
            continue
        ds = [(_key_delta(obj, kb), w) for kb, w in parts]
        n = len(ds[0][0])
        _add_key(obj, vis, [sum((d[i] * w for d, w in ds), ds[0][0][i] * 0) for i in range(n)])
        rep.setdefault("visemes_from", {})[vis] = [kb.name for kb, _ in parts]


def prune(obj) -> None:
    keys = obj.data.shape_keys.key_blocks
    for kb in list(keys)[1:]:
        if kb.name not in KEEP:
            obj.shape_key_remove(kb)


def shrink_images(limit: int, rep: dict) -> None:
    for img in bpy.data.images:
        if img.size[0] > limit or img.size[1] > limit:
            s = limit / max(img.size[0], img.size[1])
            before = tuple(img.size)
            img.scale(max(1, int(img.size[0] * s)), max(1, int(img.size[1] * s)))
            rep.setdefault("textures_scaled", []).append("%s %dx%d -> %dx%d" % (img.name, *before, *img.size))


def main() -> None:
    src = os.path.abspath(ARGS["in"])
    out = os.path.abspath(ARGS.get("out", os.path.splitext(src)[0] + ".glb"))
    rep = {"in": os.path.basename(src)}
    load(src)
    arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    if len(arms) != 1:
        raise SystemExit("import_character: expected one armature, found %d" % len(arms))
    arm = arms[0]
    rename_bones(arm, rep)
    # the character's left, in the armature's object space (shape keys are split with it)
    lh = arm.data.bones.get("LeftHand")
    left_sign = 1.0 if lh is None or lh.head_local.x >= 0 else -1.0
    meshes = [o for o in bpy.data.objects if o.type == "MESH" and any(m.type == "ARMATURE" for m in o.modifiers)]
    rep["meshes"] = {}
    for o in meshes:
        info = {"triangles": sum(len(p.vertices) - 2 for p in o.data.polygons), "vertices": len(o.data.vertices)}
        if o.data.shape_keys:
            rename_shapes(o, left_sign, rep)
            build_visemes(o, rep)
            if ARGS.get("keep_all") != "1":
                prune(o)
            info["shapes"] = [kb.name for kb in list(o.data.shape_keys.key_blocks)[1:]]
        rep["meshes"][o.name] = info
    rep["triangles"] = sum(m["triangles"] for m in rep["meshes"].values())
    shrink_images(int(ARGS.get("tex", "2048")), rep)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in [arm] + meshes:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_skins=True,
                              export_morph=True, export_morph_normal=True, export_animations=False,
                              export_yup=True)
    rep["out"] = out
    text = json.dumps(rep, indent=1)
    print("import_character:", text)
    if "report" in ARGS:
        with open(ARGS["report"], "w") as f:
            f.write(text)
    if rep["bones_missing_required"]:
        raise SystemExit("import_character: SkinDriver would reject this skeleton; missing " +
                         ", ".join(rep["bones_missing_required"]))


main()
