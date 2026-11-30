#!/usr/bin/env python3
"""The launch mark for the iPhone's launch screen and the engine's boot screen, cut from the game's own startup screen.

  RES=2868x1320 tools/shoot.sh <dir> 0.25 --screen=launch      (iPhone 17 Pro Max, landscape, in pixels)
  python3 tools/launch_mark.py <dir>/<shot>.png
writes assets/ui/launch_mark@3x.png (and @2x): the mark cropped symmetrically about the screen's centre on pure black,
so shown centred (storyboard Center mode, boot_splash fullsize=false) it sits exactly where the game draws it.
"""
import sys
from PIL import Image
src = Image.open(sys.argv[1]).convert("RGB")
W, H = src.size
px = src.load()
xs, ys = [], []
for y in range(0, H, 2):
    for x in range(0, W, 2):
        r, g, b = px[x, y]
        if r + g + b > 30:
            xs.append(x); ys.append(y)
cx, cy = W // 2, H // 2
hw = max(cx - min(xs), max(xs) - cx) + 24
hh = max(cy - min(ys), max(ys) - cy) + 24
box = (cx - hw, cy - hh, cx + hw, cy + hh)
mark = src.crop(box)
# pure black under the mark (the render's black is the game's; make sure no grey creeps in)
mark = Image.eval(mark, lambda v: 0 if v < 4 else v)
mark.save("assets/ui/launch_mark@3x.png")
mark.resize((round(mark.width * 2 / 3), round(mark.height * 2 / 3)), Image.LANCZOS).save("assets/ui/launch_mark@2x.png")
print("mark", mark.size, "from", (W, H), "box", box)
