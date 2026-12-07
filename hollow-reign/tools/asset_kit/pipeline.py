#!/usr/bin/env python3
"""Written instruction -> concept -> (review gate) -> Tripo model -> Blender prep -> Blender renders. One asset per run.

    python3 tools/asset_kit/pipeline.py <kind> <name> "<subject line>" [--work work/] [--max-credits 160] [--approve] [--dry]
      kind: character | weapon | shield | environment | creature
      stage 1 (always):  concept image   -> <work>/<name>/concept.png            (0.75-1.25 credits, priced first)
      REVIEW GATE:       stops here unless --approve is given AFTER someone looked at concept.png
      stage 2:           Tripo model     -> <work>/<name>/model.glb               (30 credits prop, 135 character)
      stage 3:           Blender prep    -> <work>/<name>/prep.glb + prep.json    (free)
      stage 4:           Blender renders -> <work>/<name>/render_sheet.jpg        (free, ~1 min on a CPU)
Guards: never re-runs a stage whose output exists; refuses a stage whose price would take the running total over --max-credits;
writes <work>/<name>/run.json with every price and task id. Needs `higgsfield`, TRIPO_API_KEY in the environment, Blender (BLENDER=...).
"""
import json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import concept
A = sys.argv[1:]
kind, name, subject = A[0], A[1], A[2]
opt = lambda k, d=None: A[A.index(k) + 1] if k in A else d
work = os.path.join(opt("--work", "work"), name); os.makedirs(work, exist_ok=True)
cap = float(opt("--max-credits", 160)); dry = "--dry" in A
BLENDER = os.environ.get("BLENDER", "blender")
run = json.load(open(work + "/run.json")) if os.path.exists(work + "/run.json") else {"kind": kind, "subject": subject, "credits": 0.0}
save = lambda: json.dump(run, open(work + "/run.json", "w"), indent=1)
is_char = kind in ("character", "creature")          # rigged routes
if kind == "creature":
    os.environ["RIG_TYPE"] = "quadruped"
cost_model = 135.0 if is_char else 30.0

img = work + "/concept.png"
print("concept:", concept.run(kind, img, subject, dry=dry)); save()
if dry:
    print("model stage would cost %.0f credits; total plan %.2f of %.0f" % (cost_model, cost_model + 1.25, cap)); sys.exit(0)
if "--approve" not in A:
    sys.exit("REVIEW GATE: look at %s (proportions, A-pose or upright object, plain background, nothing held), then re-run with --approve" % img)
if not os.path.exists(work + "/model.glb"):
    if run["credits"] + cost_model > cap:
        sys.exit("stage 2 would take the total over --max-credits")
    import tripo_model
    (tripo_model.character if is_char else tripo_model.prop)(img, work, "model", 30000 if is_char else 6000)
    run["model"] = json.load(open(work + "/model.json")); run["credits"] += cost_model; save()
tris = None if is_char else ("--tris=6000" if kind != "environment" else None)
height = {"character": "", "weapon": "--height=1.0", "shield": "--height=0.9", "environment": "", "creature": ""}[kind]
cmd = [BLENDER, "-b", "--python", HERE + "/blender_prep.py", "--", "--in=%s/model.glb" % work, "--out=%s/prep.glb" % work, "--tex=1024", "--report=%s/prep.json" % work]
subprocess.run(cmd + [x for x in (tris, height) if x], check=True, stdout=subprocess.DEVNULL)
subprocess.run([BLENDER, "-b", "--python", HERE + "/blender_render.py", "--", "--in=%s/prep.glb" % work, "--out=%s/render" % work, "--views=front,three_quarter,side,back", "--res=400x600", "--sheet"], check=True, stdout=subprocess.DEVNULL)
print("done:", work, json.dumps(run))
