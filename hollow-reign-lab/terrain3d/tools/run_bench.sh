#!/bin/sh
# Renders and measures both terrains at the three fixed cameras, serialised with the other renders.
# Usage: tools/run_bench.sh <outdir> [renderer: compat|mobile]   (software GL/Vulkan here: numbers are relative only)
# Terrain3D's shader crashes lavapipe (Mobile/Vulkan) on OpDPdxCoarse in this container, so the comparison runs in
# Compatibility (llvmpipe GL) for both; Mobile is run for Highland only.
LAB="$(cd "$(dirname "$0")/.." && pwd)"
GAME="$LAB/../../hollow-reign"
G="$GAME/.tools/Godot_v4.6-stable_linux.x86_64"
OUT="${1:-/tmp/bench}"; R="${2:-compat}"
if [ "$R" = compat ]; then ARGS="--rendering-method gl_compatibility --rendering-driver opengl3"; else ARGS="--rendering-method mobile"; export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json; fi
mkdir -p "$OUT"
if [ "$R" = compat ]; then
  flock -o /tmp/hr_render.lock xvfb-run -a -s "-screen 0 1280x720x24" "$G" --path "$LAB" $ARGS --resolution 1280x720 -- --out="$OUT" > "$OUT/terrain3d.log" 2>&1
fi
flock -o /tmp/hr_render.lock xvfb-run -a -s "-screen 0 1280x720x24" "$G" --path "$GAME" $ARGS --resolution 1280x720 "$LAB/tools/highland_bench.tscn" -- --out="$OUT" > "$OUT/highland_$R.log" 2>&1
grep -h "BENCH" "$OUT"/*.log
