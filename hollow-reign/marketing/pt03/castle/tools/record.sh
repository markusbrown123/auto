#!/bin/sh
# PT03 castle pass: one capture at normal speed (software Vulkan, offline at a fixed 30 fps, 960x540), two-pass to at
# most 2.9 MB with a contact sheet, and the Witness's trace beside it (witness_trace.py reads it). One Godot at a time.
# Usage: record.sh <name> <seconds> [game args]   (RES=960x540 by default)
cd "$(dirname "$0")/../../../.." || exit 1
NAME="$1"; SECS="$2"; shift 2
RES="${RES:-960x540}"
OUT=marketing/pt03/castle/clips
mkdir -p $OUT
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json XDG_DATA_HOME=/tmp/hr_pt03_castle_rec_$NAME HR_WITNESS_TRACE=$OUT/$NAME.trace
rm -rf $XDG_DATA_HOME; mkdir -p $XDG_DATA_HOME
TMP=/tmp/hr_pt03_castle_$NAME.avi
flock -o /tmp/hr_render.lock xvfb-run -a -s "-screen 0 ${RES}x24" .tools/Godot_v4.6-stable_linux.x86_64 --path . --rendering-method mobile --resolution $RES --fixed-fps 30 \
  --write-movie "$TMP" --quit-after $((SECS * 30)) -- "$@" 2>&1 | grep -a -E "ROUTEWALK|ROUTE NOTE|SCRIPT ERROR|ERROR:|ROUTECOST" > $OUT/$NAME.log
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$TMP")
KB=$(python3 -c "print(int(2.85e6 * 8 / float('$DUR') / 1000))")
P=/tmp/hr_pt03_pass_$NAME
ffmpeg -y -loglevel error -i "$TMP" -c:v libx264 -b:v ${KB}k -preset slow -pix_fmt yuv420p -an -pass 1 -passlogfile $P -f mp4 /dev/null
ffmpeg -y -loglevel error -i "$TMP" -c:v libx264 -b:v ${KB}k -preset slow -pix_fmt yuv420p -an -pass 2 -passlogfile $P "$OUT/$NAME.mp4"
rm -f $P-0.log $P-0.log.mbtree
R=$(python3 -c "print(max(0.1, 16.0 / max(float('$DUR'), 1.0)))")
ffmpeg -y -loglevel error -i "$OUT/$NAME.mp4" -vf "fps=$R,scale=320:-1,tile=4x4" -frames:v 1 "$OUT/${NAME}_sheet.jpg"
rm -f "$TMP"
echo "recorded $NAME $(date) $(stat -c %s $OUT/$NAME.mp4) bytes ${DUR}s" >> marketing/pt03/castle/done.txt
