"""World Builder v10: the gatehouse's rubble (its jambs, its soffit and the face over the arch) read Poly Haven's wall
mask (kit_fort_mask) through this piece's own atlas cells, as the gate tower's did before v9: leaks and baked
occlusion that belong to another mesh, seen as dark mismatched patches on the arch's soffit.

  python3 -B tools/worldkit/patch_gatehouse_mask.py [piece ...]     (default: hr_fort_gatehouse)

(v13) The vault bays had the same: square rust-brown and dark blotches on the barbican's and the gate passage's rubble
panels at walking height, `hr_fort_vault_bay hr_fort_vault_bay_door`.

Rests UV1 of the kit_wall surface in assets/world/kit/meshes/hr_fort_gatehouse.glb on the clean spot of that mask
tools/worldkit/patch_tower_uv.py uses (no leak, stain or moss; full occlusion). Runs once (it does nothing when the
mesh already has it). There is no Blender on the machine this was written on: art/world_kit/hr_kit_custom.blend still
has the old unwrap, so an export from it (tools/worldkit/export_custom.py) needs this run again.
"""
import json, os, struct, sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CLEAN = (0.7188, 0.8438)


def patch(PATH):
    b = bytearray(open(PATH, "rb").read())
    jl = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    bin0 = 20 + jl + 8
    done = 0
    for m in j["meshes"]:
        for p in m["primitives"]:
            if "material" not in p or j["materials"][p["material"]]["name"] != "kit_wall" or "TEXCOORD_1" not in p["attributes"]:
                continue
            a = j["accessors"][p["attributes"]["TEXCOORD_1"]]
            bv = j["bufferViews"][a["bufferView"]]
            assert a["componentType"] == 5126 and bv.get("byteStride", 0) in (0, 8)
            off = bin0 + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
            uv = np.frombuffer(bytes(b[off:off + a["count"] * 8]), dtype="<f4").reshape(-1, 2).copy()
            if abs(float(uv[:, 0].max()) - float(uv[:, 0].min())) < 1e-4:
                print("mask already rested"); continue
            uv[:, 0] = CLEAN[0]
            uv[:, 1] = CLEAN[1]
            b[off:off + a["count"] * 8] = uv.astype("<f4").tobytes()
            if "min" in a:
                a["min"] = [CLEAN[0], CLEAN[1]]; a["max"] = [CLEAN[0], CLEAN[1]]
            done += 1
    if done:
        js = json.dumps(j, separators=(",", ":")).encode()
        js += b" " * ((4 - len(js) % 4) % 4)
        tail = bytes(b[20 + jl:])
        out = bytearray(b[:12]) + struct.pack("<I", len(js)) + b"JSON" + js + tail
        out[8:12] = struct.pack("<I", len(out))
        open(PATH, "wb").write(out)
    print("surfaces patched:", done)


for piece in (sys.argv[1:] or ["hr_fort_gatehouse"]):
    print(piece)
    patch(os.path.join(ROOT, "assets", "world", "kit", "meshes", piece + ".glb"))
