#!/usr/bin/env python3
"""Concept image -> GLB through the Tripo API. Two routes, the ones the game used.

    python3 tools/asset_kit/tripo_model.py prop      <concept.png> <out_dir> <name> [faces=6000]      # static prop, 30 credits ($0.30)
    python3 tools/asset_kit/tripo_model.py character <concept.png> <out_dir> <name> [faces=30000]     # model + rig check + Mixamo biped rig, 110+25 credits ($1.35)
    python3 tools/asset_kit/tripo_model.py fetch     <task_id>    <out_dir> <name>                    # re-download a finished task (links expire; never regenerate)

Writes <out_dir>/<name>.glb and <out_dir>/<name>.json (task ids and credits, written BEFORE the rig step so a failed
step never loses the paid model). The API key comes ONLY from the environment (TRIPO_API_KEY): never put it in a file.
Models: image-to-model v3.1-20260211 (props), P2-20260801 (characters, low-poly mode with delighting), rig v3.0-20260909.
Model ids change: if the API refuses one, read the current list from Tripo's docs and update the constants.
Not run in the 2026-12-07 handoff (nothing is spent while testing); the calls are tools/tripo.py's, which made 100+ assets.
"""
import json, os, subprocess, sys, time

API = "https://openapi.tripo3d.ai/v3"
KEY = os.environ.get("TRIPO_API_KEY") or sys.exit("set TRIPO_API_KEY in the environment (never in a file)")
PROP_MODEL, CHAR_MODEL, RIG_MODEL = "v3.1-20260211", "P2-20260801", "v3.0-20260909"

def call(method, path, body=None, form=None):
    cmd = ["curl", "-sS", "-m", "120", "-X", method, API + path, "-H", "Authorization: Bearer " + KEY]
    if body is not None:
        cmd += ["-H", "Content-Type: application/json", "-d", json.dumps(body)]
    if form:
        cmd += ["-F", form]
    out = json.loads(subprocess.run(cmd, capture_output=True, text=True, check=True).stdout)
    if out.get("code") != 0:
        sys.exit("Tripo error on %s: %s" % (path, out))
    return out["data"]

def wait(task_id):
    while True:
        d = call("GET", "/tasks/" + task_id)
        if d["status"] in ("success", "failed", "cancelled", "banned", "expired", "unknown"):
            if d["status"] != "success":
                sys.exit("task %s ended as %s: %s" % (task_id, d["status"], d))
            return d
        time.sleep(6)

def download(task, path):
    url = task["output"].get("model_url") or task["output"].get("pbr_model_url") or next(v for v in task["output"].values() if isinstance(v, str) and ".glb" in v)
    for _ in range(4):
        if subprocess.run(["curl", "-sS", "-L", "-m", "300", "-o", path, url]).returncode == 0:
            return
        time.sleep(4)
        url = wait(task["task_id"])["output"].get("model_url", url)       # links expire: ask for a fresh one

def prop(image, out_dir, name, faces=6000):
    os.makedirs(out_dir, exist_ok=True)
    token = call("POST", "/files", form="file=@" + image)["file_token"]
    gen = call("POST", "/generation/image-to-model", {"input": token, "model": PROP_MODEL, "face_limit": faces, "texture": True, "pbr": True})
    g = wait(gen["task_id"])
    json.dump({"image": image, "model": {"task_id": gen["task_id"], "credits": g.get("credits_consumed")}}, open("%s/%s.json" % (out_dir, name), "w"), indent=1)
    download(g, "%s/%s.glb" % (out_dir, name))
    return g.get("credits_consumed")

def character(image, out_dir, name, faces=30000):
    os.makedirs(out_dir, exist_ok=True)
    log = {"image": image}
    token = call("POST", "/files", form="file=@" + image)["file_token"]
    gen = call("POST", "/generation/image-to-model", {"input": token, "model": CHAR_MODEL, "face_limit": faces, "texture": True, "pbr": True, "delight": True, "texture_alignment": "original_image"})
    g = wait(gen["task_id"]); log["model"] = {"task_id": gen["task_id"], "credits": g.get("credits_consumed")}
    chk = wait(call("POST", "/animations/rig-check", {"input": gen["task_id"]})["task_id"])      # free: is the figure riggable (A-pose, limbs apart)?
    log["rig_check"] = chk.get("output")
    json.dump(log, open("%s/%s.json" % (out_dir, name), "w"), indent=1)                           # keep the paid model's id before the next step
    if not (chk.get("output") or {}).get("riggable", True):
        sys.exit("not riggable: regenerate the CONCEPT (A-pose, legs apart, empty hands), not the model: %s" % log)
    rig_type = os.environ.get("RIG_TYPE", "biped")          # "quadruped" for the dragons (the call tools/tripo.py made)
    body = {"input": gen["task_id"], "model": RIG_MODEL, "rig_type": "biped", "spec": "mixamo", "out_format": "glb"}
    if rig_type != "biped":
        body = {"input": gen["task_id"], "model": "v2.5-20260210", "rig_type": rig_type, "out_format": "glb"}
    rig = call("POST", "/animations/rig", body)
    r = wait(rig["task_id"]); log["rig"] = {"task_id": rig["task_id"], "credits": r.get("credits_consumed")}
    download(r, "%s/%s.glb" % (out_dir, name))
    json.dump(log, open("%s/%s.json" % (out_dir, name), "w"), indent=1)
    return log

if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "prop":
        print("prop credits:", prop(a[1], a[2], a[3], int(a[4]) if len(a) > 4 else 6000))
    elif a[0] == "character":
        print(character(a[1], a[2], a[3], int(a[4]) if len(a) > 4 else 30000))
    elif a[0] == "fetch":
        os.makedirs(a[2], exist_ok=True); download(wait(a[1]), "%s/%s.glb" % (a[2], a[3])); print("fetched")
