#!/usr/bin/env python3
"""Texture tiers for Character Builder sets: rewrites the .import files under assets/chars/<id>/.

The project's importer default caps textures at 1024. A character's sets are raised (or lowered) here by tier:
    hero    head 2048, body 2048, cloth/armour as built, small maps (eye, brow, lash, cards) 512
    phone   head 2048, body 1024, cloth 1024
    low     everything 1024, small maps 256
Normal maps are flagged as such (RG compression). Run after the first import, then import again (tools/check.sh).
    tools/charbuilder/import_settings.py [--tier hero|phone|low] [ids...]
"""
import os, re, sys, glob

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TIERS = {"hero": {"head": 2048, "body": 2048, "cloth": 2048, "small": 512},
         "phone": {"head": 2048, "body": 1024, "cloth": 1024, "small": 512},
         "low": {"head": 1024, "body": 1024, "cloth": 1024, "small": 256}}


def kind(name):
    if "_head_" in name:
        return "head"
    if "_body_" in name:
        return "body"
    if any(k in name for k in ("_eye", "_brow", "_lash", "_teeth", "_tongue", "_cards", "_strand")):
        return "small"
    return "cloth"


def main():
    args = sys.argv[1:]
    tier = "hero"
    if "--tier" in args:
        tier = args[args.index("--tier") + 1]
        args = [a for a in args if a not in ("--tier", tier)]
    ids = args or [os.path.basename(d) for d in glob.glob(os.path.join(ROOT, "assets", "chars", "*")) if os.path.isdir(d)]
    n = 0
    for cid in ids:
        for imp in glob.glob(os.path.join(ROOT, "assets", "chars", cid, "*.png.import")):
            s = open(imp).read()
            name = os.path.basename(imp)
            lim = TIERS[tier][kind(name)]
            s2 = re.sub(r"process/size_limit=\d+", "process/size_limit=%d" % lim, s)
            if "_normal" in name:
                s2 = re.sub(r"compress/normal_map=\d+", "compress/normal_map=1", s2)
            if s2 != s:
                open(imp, "w").write(s2)
                n += 1
    print("import settings: tier %s, %d files changed (re-import with tools/check.sh)" % (tier, n))


main()
