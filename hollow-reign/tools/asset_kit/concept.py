#!/usr/bin/env python3
"""One concept image through the Higgsfield CLI (GPT Image 2.6): prices it first, then generates, then downloads.

    python3 tools/asset_kit/concept.py <kind> <out.png> "<subject line>" [--ref approved.png] [--style "..."] [--dry]

kinds: character, weapon, shield, environment, creature (tools/asset_kit/prompts.py). Prints the price (free:
`higgsfield generate cost`); with --dry it stops there. The run is skipped if <out.png> exists (never pays twice).
Needs the `higgsfield` CLI logged in. stdin must be closed (DEVNULL) or the CLI hangs when run from a script.
Not run in the 2026-12-07 handoff (nothing is spent while testing); the call is the one tools/concepts.py has used for 100+ images.
"""
import os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prompts import build, VARIANT_FRAME, KINDS

def run(kind, out, subject, ref=None, style=None, dry=False):
    prompt, aspect, res = build(kind, subject, style)
    if ref:                                   # a variation of an approved image: the variant frame replaces the standard one
        prompt = (style or KINDS[kind][0]) + subject + VARIANT_FRAME
    args = ["--prompt", prompt, "--aspect_ratio", aspect, "--resolution", res] + (["--image-references", ref] if ref else [])
    if os.path.exists(out):
        return "exists"
    price = subprocess.run(["higgsfield", "generate", "cost", "gpt_image_2_6"] + args, capture_output=True, text=True, stdin=subprocess.DEVNULL).stdout.strip()
    print("price:", price, flush=True)
    if dry:
        return "dry: " + price
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    r = subprocess.run(["higgsfield", "generate", "create", "gpt_image_2_6"] + args + ["--wait", "--wait-timeout", "10m"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    url = r.stdout.strip().splitlines()[-1] if r.stdout.strip() else ""
    if not url.startswith("http"):
        return "FAILED: " + (r.stderr or r.stdout)[-300:]        # a content-filter refusal lands here and is refunded; reword and retry once
    subprocess.run(["curl", "-sS", "-m", "180", "-o", out, url], check=True)
    return "ok"

if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda k: a[a.index(k) + 1] if k in a else None
    print(run(a[0], a[1], a[2], opt("--ref"), opt("--style"), "--dry" in a))
