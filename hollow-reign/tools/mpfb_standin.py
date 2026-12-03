"""Builds a CC0 stand-in human with MPFB 2 (MakeHuman for Blender), to exercise tools/import_character.py and the
Godot test scene before real character files exist.

The stand-in is deliberately *not* in our naming: it carries MPFB's "game_engine" skeleton (Unreal-style names:
pelvis, spine_01, upperarm_l, ...) and shape keys named after MakeHuman's own expression units (eye-left-closure,
mouth-open, ...). The importer has to rename both, which is the point of the test. Nothing it writes is committed.

Licences: MakeHuman's base mesh and targets (inside MPFB's data folder) are CC0; MPFB's code is GPL-3.0 and is only
run here as a tool. No asset pack (skins, eyes, hair) is used, so the stand-in has no eyes, hair or skin texture.

MPFB is not part of Blender. Install it once into a private Blender user folder (extensions.blender.org, v2.0.18):
    export BLENDER_USER_RESOURCES=<scratch>/bl_user
    blender -b --factory-startup --command extension install-file -r user_default -e add-on-mpfb-v2.0.18.zip
Then, with the same BLENDER_USER_RESOURCES:
    blender -b --python tools/mpfb_standin.py -- --out=<dir>/standin.fbx [--age=40] [--glb]
"""
import os
import sys

import bpy

ARGS = dict(a.lstrip("-").split("=", 1) if "=" in a else (a.lstrip("-"), "1")
            for a in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []))

# MakeHuman expression units used as face shapes, under their MakeHuman names (the importer maps them to ARKit)
UNITS = ["eye-left-closure", "eye-right-closure", "eye-left-slit", "eye-right-slit", "eye-left-opened-up",
         "eye-right-opened-up", "eyebrows-left-down", "eyebrows-right-down", "eyebrows-left-inner-up",
         "eyebrows-right-inner-up", "eyebrows-left-extern-up", "eyebrows-right-extern-up", "mouth-open",
         "mouth-corner-puller", "mouth-depression", "mouth-pursing", "mouth-protusion", "mouth-compression",
         "mouth-retraction", "mouth-upward-retraction", "mouth-eversion", "nose-left-elevation",
         "nose-right-elevation"]


def mh_age(years: float) -> float:
    """MakeHuman's age slider: 0 = 1 year, 0.1875 = 11, 0.5 = 25, 1 = 90 (piecewise linear)."""
    if years < 11.0:
        return (years - 1.0) / 10.0 * 0.1875
    if years < 25.0:
        return 0.1875 + (years - 11.0) / 14.0 * (0.5 - 0.1875)
    return min(1.0, 0.5 + (years - 25.0) / 65.0 * 0.5)


def main() -> None:
    from bl_ext.user_default.mpfb.services.humanservice import HumanService
    from bl_ext.user_default.mpfb.services.targetservice import TargetService
    from bl_ext.user_default.mpfb.services.locationservice import LocationService

    out = os.path.abspath(ARGS.get("out", "standin.fbx"))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)

    macro = TargetService.get_default_macro_info_dict()
    macro.update({"gender": 1.0, "age": mh_age(float(ARGS.get("age", "40"))), "muscle": 0.65, "weight": 0.7,
                  "height": 0.55})
    macro["race"] = {"asian": 0.0, "caucasian": 1.0, "african": 0.0}
    body = HumanService.create_human(mask_helpers=False, detailed_helpers=True, extra_vertex_groups=True,
                                     feet_on_ground=True, scale=0.1, macro_detail_dict=macro)
    TargetService.bake_targets(body)
    body.name = body.data.name = "standin_body"

    # the face units as relative shape keys on the baked mesh (targets are deltas from the base mesh's vertices)
    units_dir = os.path.join(LocationService.get_mpfb_data("targets"), "expression", "units", "caucasian")
    body.shape_key_add(name="Basis", from_mix=False)
    for u in UNITS:
        path = os.path.join(units_dir, u + ".target.gz")
        if os.path.isfile(path):
            TargetService.load_target(body, path, weight=0.0, name=u)
        else:
            print("standin: no unit", u)

    rig = HumanService.add_builtin_rig(body, "game_engine", import_weights=True)
    rig.name = rig.data.name = "standin_rig"

    # drop the helper geometry (MakeHuman's clothing/hair fitting proxies): shape keys survive a vertex delete,
    # a Mask modifier would not survive export
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="DESELECT")
    bpy.ops.object.mode_set(mode="OBJECT")
    gi = body.vertex_groups["body"].index
    keep = {v.index for v in body.data.vertices if any(g.group == gi and g.weight > 0.5 for g in v.groups)}
    for v in body.data.vertices:
        v.select = v.index not in keep
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.delete(type="VERT")
    bpy.ops.object.mode_set(mode="OBJECT")
    for m in list(body.modifiers):
        if m.type != "ARMATURE":
            body.modifiers.remove(m)

    tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
    print("standin: %d vertices, %d triangles, %d bones, %d shape keys" % (
        len(body.data.vertices), tris, len(rig.data.bones), len(body.data.shape_keys.key_blocks) - 1))
    bpy.ops.object.select_all(action="SELECT")
    if out.endswith(".glb"):
        bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_morph=True, export_skins=True,
                                  export_animations=False)
    else:
        bpy.ops.export_scene.fbx(filepath=out, use_selection=True, add_leaf_bones=False, bake_anim=False,
                                 use_mesh_modifiers=False, mesh_smooth_type="FACE")
    print("standin: wrote", out)


main()
