"""World Builder v8: the round gate tower's masonry courses were drawn tall and narrow (its wall UV wrapped 6 times
round 21.4 m and once every 5.45 m of height, where the curtain wall's stones are 3.3 m a repeat both ways).

  python3 -B tools/worldkit/patch_tower_uv.py

Rewrites UV0 of the kit_wall surface in assets/world/kit/meshes/hr_fort_gate_tower.glb in place: 7 repeats round
(3.06 m) and 3.06 m a repeat up. Runs once (it does nothing when the mesh already has it). There is no Blender on
the machine this was written on: art/world_kit/hr_kit_custom.blend still has the old unwrap, so an export from it
(tools/worldkit/export_custom.py) needs this run again, or the same change made in the .blend.
"""
import json, os, struct
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PATH = os.path.join(ROOT, "assets", "world", "kit", "meshes", "hr_fort_gate_tower.glb")
AROUND, UP = 7.0 / 6.0, 5.45 / (21.36 / 7.0)

b = bytearray(open(PATH, "rb").read())
jl = struct.unpack("<I", b[12:16])[0]
j = json.loads(b[20:20 + jl])
bin0 = 20 + jl + 8
done = 0
for m in j["meshes"]:
    for p in m["primitives"]:
        if "material" not in p or j["materials"][p["material"]]["name"] != "kit_wall":
            continue
        a = j["accessors"][p["attributes"]["TEXCOORD_0"]]
        bv = j["bufferViews"][a["bufferView"]]
        assert a["componentType"] == 5126 and bv.get("byteStride", 0) in (0, 8)
        off = bin0 + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        uv = np.frombuffer(bytes(b[off:off + a["count"] * 8]), dtype="<f4").reshape(-1, 2).copy()
        if uv[:, 0].max() > 3.2:
            print("already patched"); continue
        uv[:, 0] *= AROUND
        uv[:, 1] *= UP
        b[off:off + a["count"] * 8] = uv.astype("<f4").tobytes()
        if "min" in a:
            a["min"] = [float(x) for x in uv.min(0)]; a["max"] = [float(x) for x in uv.max(0)]
        done += 1
# (v9) the same surface read Poly Haven's wall mask through this piece's own atlas cells: a soot blob, rings and a
# seam that belong to another mesh. Its mask UV now rests on a clean spot of that mask (no leak, stain or moss).
CLEAN = (0.7188, 0.8438)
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
