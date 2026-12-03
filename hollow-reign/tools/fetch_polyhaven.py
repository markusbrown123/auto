#!/usr/bin/env python3
"""Restores the untouched CC0 source assets of the World Builder (docs/WORLD_BUILDER.md) exactly.

The 4K originals are never committed (art/world_src/polyhaven/ is git-ignored and under art/.gdignore). This script
and tools/polyhaven_sources.json are how they are preserved: every file has its URL, size and md5 from Poly Haven's
API, and a file that does not match its md5 is refused.

  python3 -B tools/fetch_polyhaven.py                fetch whatever is missing, verify everything
  python3 -B tools/fetch_polyhaven.py --verify       verify only (no network)
  python3 -B tools/fetch_polyhaven.py --add ID [--res 4k] [--model] [--maps diff,nor_gl,arm] [--fmt jpg]
        add an asset to the manifest from https://api.polyhaven.com/files/ID (a model: the .blend and every texture
        it includes; a texture: the named maps), then fetch it

  python3 -B tools/fetch_polyhaven.py --add-acg ID [--res 2K-JPG]     add an ambientCG zip (unpacked beside itself)

An asset with "lib": "ambientcg" in the manifest is an ambientCG zip (CC0 too, https://docs.ambientcg.com/license/);
it lands in art/world_src/ambientcg/ and its md5 is the one of our own first download.

Everything on Poly Haven is CC0 (https://polyhaven.com/license). No account, no key, no payment.
"""
import argparse, hashlib, json, os, sys, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "tools", "polyhaven_sources.json")
DEST = os.path.join(ROOT, "art", "world_src", "polyhaven")
UA = {"User-Agent": "asset-fetch/1.0"}


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def get(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120)


def load():
    if not os.path.exists(MANIFEST):
        return {"licence": "CC0 1.0 (https://polyhaven.com/license)", "assets": {}}
    return json.load(open(MANIFEST))


def add(m, asset, res, model, maps, fmt):
    d = json.load(get("https://api.polyhaven.com/files/" + asset))
    info = json.load(get("https://api.polyhaven.com/info/" + asset))
    files = []
    if model:
        b = d["blend"][res]["blend"]
        files.append({"path": os.path.basename(b["url"]), "url": b["url"], "size": b["size"], "md5": b["md5"]})
        for rel, f in sorted(b["include"].items()):
            files.append({"path": rel, "url": f["url"], "size": f["size"], "md5": f["md5"]})
    for mp in maps:
        key = mp if mp in d else {"diff": "Diffuse", "nor_gl": "nor_gl", "arm": "arm", "rough": "Rough", "ao": "AO", "disp": "Displacement"}.get(mp, mp)
        f = d[key][res][fmt]
        rel = "textures/" + os.path.basename(f["url"])
        if not any(x["path"] == rel for x in files):
            files.append({"path": rel, "url": f["url"], "size": f["size"], "md5": f["md5"]})
    m["assets"][asset] = {"name": info.get("name", asset), "page": "https://polyhaven.com/a/" + asset,
                          "authors": sorted(info.get("authors", {}).keys()), "licence": "CC0 1.0", "res": res, "files": files}
    json.dump(m, open(MANIFEST, "w"), indent=1, sort_keys=True)
    print("added %s: %d files, %.1f MB" % (asset, len(files), sum(f["size"] for f in files) / 1e6))


def add_acg(m, asset, res):
    """An ambientCG asset: the zip is downloaded once, its md5 recorded as ours, and unpacked beside itself."""
    import zipfile
    name = "%s_%s.zip" % (asset, res)
    url = "https://ambientcg.com/get?file=" + name
    d = os.path.join(os.path.dirname(DEST), "ambientcg", asset)
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, name)
    if not os.path.exists(p):
        with get(url) as r, open(p, "wb") as o:
            for chunk in iter(lambda: r.read(1 << 20), b""):
                o.write(chunk)
    zipfile.ZipFile(p).extractall(d)
    m["assets"][asset] = {"name": asset, "page": "https://ambientcg.com/a/" + asset, "authors": ["ambientCG (Lennart Demes)"], "licence": "CC0 1.0",
                          "lib": "ambientcg", "res": res.split("-")[0].lower(), "files": [{"path": name, "url": url, "size": os.path.getsize(p), "md5": md5(p)}]}
    json.dump(m, open(MANIFEST, "w"), indent=1, sort_keys=True)
    print("added %s (ambientCG): %.1f MB" % (asset, os.path.getsize(p) / 1e6))


def fetch(m, verify_only):
    bad = 0
    for asset, a in sorted(m["assets"].items()):
        for f in a["files"]:
            p = os.path.join(os.path.dirname(DEST), a.get("lib", "polyhaven"), asset, f["path"])
            if not os.path.exists(p):
                if verify_only:
                    print("MISSING", p); bad += 1; continue
                os.makedirs(os.path.dirname(p), exist_ok=True)
                tmp = p + ".part"
                with get(f["url"]) as r, open(tmp, "wb") as o:
                    for chunk in iter(lambda: r.read(1 << 20), b""):
                        o.write(chunk)
                os.replace(tmp, p)
            if md5(p) != f["md5"]:
                print("MD5 MISMATCH", p); bad += 1
            else:
                print("ok  %-70s %8.1f MB" % (asset + "/" + f["path"], f["size"] / 1e6))
    print("%d problem(s)" % bad if bad else "all files present and verified")
    return bad


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--add")
    ap.add_argument("--add-acg")
    ap.add_argument("--res", default="4k")
    ap.add_argument("--model", action="store_true")
    ap.add_argument("--maps", default="")
    ap.add_argument("--fmt", default="jpg")
    a = ap.parse_args()
    m = load()
    if a.add_acg:
        add_acg(m, a.add_acg, a.res if "-" in a.res else "2K-JPG")
    if a.add:
        add(m, a.add, a.res, a.model, [x for x in a.maps.split(",") if x], a.fmt)
    sys.exit(1 if fetch(m, a.verify) else 0)
