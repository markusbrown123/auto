#!/bin/sh
# PT03 castle pass: still views from a fixed dev camera (--dresscam=x,y,z,yaw,pitch) at a stop, 1280x720.
# Usage: stills.sh <outdir> <name> <stop> <dresscam> [game args]
cd "$(dirname "$0")/../../../.." || exit 1
OUT="$1"; NAME="$2"; STOP="$3"; CAM="$4"; shift 4
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json XDG_DATA_HOME=/tmp/hr_pt03_castle_stills
mkdir -p $XDG_DATA_HOME $OUT
flock -o /tmp/hr_render.lock timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" .tools/Godot_v4.6-stable_linux.x86_64 --path . \
  --rendering-method mobile --resolution 1280x720 --fixed-fps 30 -- --shots=$OUT --at=${AT:-6} --screen=routewalk \
  --from=$STOP --name=$NAME --dresscam=$CAM "$@" 2>&1 | grep -a -E "render t=|SCRIPT ERROR" > $OUT/$NAME.log
