#!/bin/sh
# Films a dev screen at 30 fps of game time (normal speed in the video) with software Vulkan, one render at a time.
# Usage: tools/film.sh <name> <frames at 30 fps> [game args...]      ->  $FILM_DIR/<name>.mp4 and <name>.log
#   default      full quality, 640x360: what the shipped game draws. Use for anything about look, light or material.
#   PREVIEW=1    composition and motion checks only: the Performance graphics preset (--quality=0: no MSAA, no
#                spot/omni shadows, 3D at 0.75 scale) at 480x270 and 15 fps. Same game time, same length of video.
# env: FILM_DIR (output directory), RES, FPS, GODOT, KEEP_WAV=1 (also write <name>.wav)
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-.tools/Godot_v4.6-stable_linux.x86_64}"
DIR="${FILM_DIR:-/tmp/claude-0/-home-user/5115f220-93df-583d-ba87-f4512b27fb27/scratchpad}"
[ $# -ge 2 ] || { echo "usage: tools/film.sh <name> <frames> [game args...]"; exit 1; }
n=$1; fr=$2; shift 2
if [ -n "$PREVIEW" ]; then
	RES="${RES:-480x270}"; FPS="${FPS:-15}"; set -- "$@" --quality=0
else
	RES="${RES:-640x360}"; FPS="${FPS:-30}"
fi
export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}"
mkdir -p "$DIR"
rm -rf "$HOME/.cache/hollow_reign_dev_$n"
exec 9> /tmp/hr_render.lock; flock 9        # one render at a time on this box; released before the encode
s=$(date +%s)
xvfb-run -a -s "-screen 0 ${RES}x24" "$GODOT" --path . --rendering-method mobile \
	--resolution "$RES" --fixed-fps "$FPS" --quit-after $((fr * FPS / 30)) --write-movie "$DIR/$n.avi" \
	-- --savedir="_$n" "$@" > "$DIR/$n.log" 2>&1 9>&-
rc=$?; t=$(( $(date +%s) - s )); flock -u 9
[ -s "$DIR/$n.avi" ] || { echo "$n: no movie written (godot rc=$rc), see $DIR/$n.log"; exit 1; }
[ -n "$KEEP_WAV" ] && ffmpeg -y -loglevel error -i "$DIR/$n.avi" -vn -c:a pcm_s16le "$DIR/$n.wav"
ffmpeg -y -loglevel error -i "$DIR/$n.avi" -c:v libx264 -crf 30 -preset medium -pix_fmt yuv420p -c:a aac -b:a 80k \
	"$DIR/$n.mp4" && rm -f "$DIR/$n.avi"
echo "$n: $((fr / 30)) s of game filmed in $t s of rendering (${RES} at ${FPS} fps), godot rc=$rc -> $DIR/$n.mp4"
exit $rc
