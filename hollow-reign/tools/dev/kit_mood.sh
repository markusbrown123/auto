#!/bin/sh
# World Builder: the citadel and facility mood scenes built from the kit (src/dev/kit_mood.gd).
# Usage: tools/dev/kit_mood.sh --out=<dir> [--views=citadel,facility,...]
cd "$(dirname "$0")/../.." || exit 1
GODOT="${GODOT:-.tools/Godot_v4.6-stable_linux.x86_64}"
export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}"
RES="${RES:-1920x1080}"
xvfb-run -a -s "-screen 0 ${RES}x24" "$GODOT" --path . --rendering-method mobile --resolution "$RES" res://src/dev/kit_mood.tscn -- "$@" 2>&1 | grep -v -E "ALSA|audio|^$|Godot Engine|Vulkan|lavapipe" | head -40
