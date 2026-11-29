#!/usr/bin/env python3
"""Video memory of a scene, measured here and estimated for a phone. Nothing has run on a device: this is arithmetic.
Input: the log of a capture made with `--shots=DIR --at=T --meshes` (src/main.gd prints `texture memory`, and one
`tex <bytes> <w>x<h> <format> mips=<n> <path>` line per texture the scene refers to).
Usage: tools/vram_estimate.py LOG [--screen 2556x1179] [--scale 1.0] [--msaa 2] [--captured 1280x720]

How the estimate is made
- Scene textures: the phone loads the ETC2/ASTC copy of each compressed texture; it is the same size as the S3TC/BPTC
  copy the desktop loads (4 bits a pixel opaque, 8 with alpha or for a two-channel normal map). 24-bit uncompressed
  textures become 32-bit (Metal has no 24-bit format). Everything else is unchanged.
- Render targets (Mobile renderer): 3D colour 4 B + depth 4 B a pixel at screen x scale, the same again per MSAA sample,
  and a 4 B canvas at screen size. Counted for the captured size and for the phone; the difference is added.
- The rest of texture memory (shadow maps, sky, caches, textures loaded but not on screen) and all buffer memory
  (meshes) are taken as measured. The driver's own overhead (video - texture - buffer) is shown but not carried over."""
import re, sys, argparse
ap = argparse.ArgumentParser()
ap.add_argument("log"); ap.add_argument("--screen", default="2556x1179"); ap.add_argument("--scale", type=float, default=1.0)
ap.add_argument("--msaa", type=int, default=2); ap.add_argument("--captured", default="1280x720")
a = ap.parse_args()
MB = 1048576.0
def targets(size, scale, msaa):
    w, h = (int(v) for v in size.split("x"))
    px3 = w * scale * h * scale
    return (px3 * 8 * (1 + (msaa if msaa > 1 else 0)) + w * h * 4) / MB
scene = phone = 0.0; n = 0; tex = buf = vid = None; by = {}
for line in open(a.log, errors="replace"):
    if line.startswith("meshes:"):          # a log with several screenshots: the last one counts
        scene = phone = 0.0; n = 0; by = {}
    m = re.match(r"tex (\d+) (\d+)x(\d+) (\S+) mips=(\d) (.*)", line)
    if m:
        b = int(m.group(1)); f = m.group(4); n += 1
        scene += b; pb = b * 4 / 3 if f == "RGB8" else b; phone += pb
        k = "uncompressed" if f in ("RGB8", "RGBA8", "L8", "R8", "RG8", "RF", "RH", "RGBAH", "RGBAF") else "compressed"
        by[k] = by.get(k, 0) + b
    m = re.match(r"texture memory ([\d.]+) MB, buffer memory ([\d.]+) MB, video memory ([\d.]+) MB", line)
    if m:
        tex, buf, vid = (float(v) for v in m.groups())
if tex is None:
    sys.exit("no `texture memory` line: capture with --meshes")
scene /= MB; phone /= MB
rt_here = targets(a.captured, 1.0, a.msaa); rt_phone = targets(a.screen, a.scale, a.msaa)
other = tex - scene
print("measured here : video %.1f MB = textures %.1f + buffers %.1f + driver overhead %.1f" % (vid, tex, buf, vid - tex - buf))
print("  textures    : scene %.1f (%d: %s) + everything else %.1f (of it render targets ~%.1f at %s)" % (scene, n,
    ", ".join("%s %.1f" % (k, v / MB) for k, v in sorted(by.items())), other, rt_here, a.captured))
est = phone + other - rt_here + rt_phone + buf
print("phone estimate: %.1f MB at %s, 3D scale %.2f, MSAA %dx = scene textures %.1f + render targets %.1f + other textures %.1f + buffers %.1f"
    % (est, a.screen, a.scale, a.msaa, phone, rt_phone, other - rt_here, buf))
