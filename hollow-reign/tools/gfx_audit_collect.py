#!/usr/bin/env python3
"""Graphics audit (docs/GRAPHICS_AUDIT.md): collects the comparison renders the RTX worker sends back and lays them
out for review in marketing/graphics_audit/.

    tools/gfx_audit_collect.py            # fetch the ga_* results from the queue, then build
    tools/gfx_audit_collect.py DIR        # build from a folder that already holds <job>/<name>_<t>.png (and .mp4)

For every job named ga_<set>: stills are copied as JPEG to marketing/graphics_audit/<set>/, films to
marketing/graphics_audit/<set>.mp4. For every moment that several sets share: `sheet_<t>.jpg` (the whole frames, each
1280 wide, labelled) and `crop_<t>.jpg` (the same part of the picture from each, at that set's own pixels: the
region 30% of the frame wide left of the middle, where the knight is on the road, enlarged without smoothing, so a
1440p still shows more pixels than a 720p one, as it would on a screen of that size). Needs ffmpeg."""
import json, re, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
OUT = HERE / "marketing" / "graphics_audit"
ORDER = ["a720", "a1080", "phone_q0", "phone_q2", "b1440", "c_max1440", "c_plain1080", "c_taa1440", "b4k", "a1080_hardshadow"]
LABEL = {"a720": "A  Mobile as shipped (Balanced) 1280x720", "a1080": "A  Mobile as shipped (Balanced) 1920x1080",
         "a1080_hardshadow": "A  Mobile 1080p with the phone's hard shadow filter", "phone_q0": "Phone first launch  Performance at 2868x1320",
         "phone_q2": "Phone High preset at 2868x1320", "b4k": "B  Mobile maxed MSAA 8x at the largest window", "b1440": "B  Mobile maxed 2560x1440 MSAA 4x",
         "c_plain1080": "C  Forward+ with the shipped settings 1920x1080", "c_max1440": "C  Forward+ maxed 2560x1440 (SSAO SSIL SSR SDFGI fog)",
         "c_taa1440": "C  Forward+ maxed 2560x1440 with TAA", "cost": "cost"}


def ff(*a):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error"] + list(a), check=True)


def main():
    if len(sys.argv) > 1:
        src = Path(sys.argv[1])
    else:
        src = Path(tempfile.mkdtemp(prefix="ga_"))
        subprocess.run([sys.executable, str(HERE / "tools" / "hr_jobs.py"), "fetch", "--to", str(src)], check=True)
    OUT.mkdir(parents=True, exist_ok=True)
    by_t = {}
    rows = []
    for d in sorted(src.iterdir()):
        m = re.search(r"_g[ac]_(.+)$", d.name)
        if not m or not d.is_dir():
            continue
        name = ("c_" if "_gc_" in d.name else "") + m.group(1)
        meta = json.loads((d / "meta.json").read_text()) if (d / "meta.json").exists() else {}
        rows.append("%-22s %-5s %-12s %-10s render %6s s  frames %-5s x%s realtime  %s" % (name, "ok" if meta.get("ok", True) else "FAIL", meta.get("method", "?"),
                    meta.get("res", ""), meta.get("render_s", ""), meta.get("frames", ""), meta.get("realtime_factor", "-"), str(meta.get("error", ""))[:80]))
        for mp4 in d.glob("*.mp4"):
            if mp4.stat().st_size > 0:
                (OUT / ("%s.mp4" % name)).write_bytes(mp4.read_bytes())
        if name.endswith("_film") or name == "cost":
            continue
        for png in sorted(d.glob("*.png")):
            t = png.stem.rsplit("_", 1)[-1]
            (OUT / name).mkdir(exist_ok=True)
            jpg = OUT / name / ("%s_%s.jpg" % (name, t))
            ff("-i", str(png), "-q:v", "3", str(jpg))
            by_t.setdefault(t, {})[name] = png
        if (d / "log.txt").exists():
            (OUT / name).mkdir(exist_ok=True)
            keep = [l for l in (d / "log.txt").read_text(errors="replace").splitlines() if l.startswith(("render t=", "GFX", "meshes:", "texture memory", "scene textures", "ROUTEWALK"))]
            (OUT / name / "log.txt").write_text("\n".join(keep) + "\n")
    print("\n".join(rows))
    (OUT / "jobs.txt").write_text("\n".join(rows) + "\n")
    for t, sets in sorted(by_t.items()):
        names = [n for n in ORDER if n in sets] + sorted(n for n in sets if n not in ORDER)
        if len(names) < 2:
            continue
        tmp = Path(tempfile.mkdtemp(prefix="ga_s_"))
        whole, crops = [], []
        for n in names:
            lab = LABEL.get(n, n).replace(":", " ").replace("'", "").replace(",", " ")
            draw = "drawbox=0:0:iw:34:color=black@0.6:t=fill,drawtext=text='%s':x=10:y=8:fontsize=20:fontcolor=white" % lab
            w = tmp / ("w_%s.png" % n)
            ff("-i", str(sets[n]), "-vf", "scale=1280:720:force_original_aspect_ratio=decrease:flags=lanczos,pad=1280:720:(ow-iw)/2:(oh-ih)/2," + draw, str(w))
            whole.append(w)
            c = tmp / ("c_%s.png" % n)
            # the same quarter-width region of the scene from each, shown at one size: a 4K source keeps its own pixels
            ff("-i", str(sets[n]), "-vf", "crop=iw*0.3:ih*0.45:iw*0.3:ih*0.42,scale=960:816:force_original_aspect_ratio=decrease:flags=neighbor,pad=960:816:(ow-iw)/2:(oh-ih)/2," + draw, str(c))
            crops.append(c)
        for kind, files in (("sheet", whole), ("crop", crops)):
            cols = 2 if len(files) > 1 else 1
            ins = []
            for f in files:
                ins += ["-i", str(f)]
            ff(*ins, "-filter_complex", "%sxstack=inputs=%d:layout=%s:fill=black" % ("".join("[%d]" % i for i in range(len(files))), len(files),
               "|".join("%s_%s" % ("0" if i % cols == 0 else "w0", "+".join(["h0"] * (i // cols)) if i // cols else "0") for i in range(len(files)))),
               "-q:v", "3", str(OUT / ("%s_%s.jpg" % (kind, t))))
    print("written to", OUT)


if __name__ == "__main__":
    main()
