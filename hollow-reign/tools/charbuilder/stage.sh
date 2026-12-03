#!/bin/sh
# Renders the Character Builder dev stage (src/dev/char_stage.gd) with software Vulkan, one render at a time.
#   tools/charbuilder/stage.sh shots <outdir> <times> [stage args...]         stills (png per time)
#   tools/charbuilder/stage.sh clip  <out.mp4> <seconds> [stage args...]      a clip with the stage's sound
# RES=1280x720 by default.
cd "$(dirname "$0")/../.." || exit 1
GODOT="${GODOT:-.tools/Godot_v4.6-stable_linux.x86_64}"
export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}"
RES="${RES:-1280x720}"
KIND="$1"; OUT="$2"; N="$3"; shift 3
if [ "$KIND" = "shots" ]; then
	flock -o /tmp/hr_render.lock timeout 600 xvfb-run -a -s "-screen 0 ${RES}x24" "$GODOT" --path . --rendering-method mobile --resolution "$RES" --fixed-fps 30 \
		res://src/dev/char_stage.tscn -- --shots="$OUT" --at="$N" "$@" 2>&1 | grep -v -E "ALSA|audio|^$|Godot Engine|Vulkan|lavapipe" | tail -n 20
else
	TMP="${OUT%.mp4}.avi"
	FRAMES=$(awk "BEGIN{print int($N*30)}")
	flock -o /tmp/hr_render.lock xvfb-run -a -s "-screen 0 ${RES}x24" "$GODOT" --path . --rendering-method mobile --resolution "$RES" --fixed-fps 30 \
		--write-movie "$TMP" --quit-after "$FRAMES" res://src/dev/char_stage.tscn -- "$@" 2>&1 | grep -v -E "ALSA|audio|^$|Godot Engine|Vulkan|lavapipe" | tail -n 20
	ffmpeg -y -loglevel error -i "$TMP" -c:v libx264 -pix_fmt yuv420p -crf 20 -c:a aac -b:a 128k "$OUT" && rm -f "$TMP"
fi
