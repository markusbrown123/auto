#!/bin/sh
# PT03 castle pass: each stop of the continuous Courtyard on arrival (2.5 s) and walking on (11 s), render cost and
# the heaviest meshes. One Godot at a time (flock per run). Usage: stops.sh before|after [game args]  (STOPS="0 1")
cd "$(dirname "$0")/../../../.." || exit 1
WHICH="$1"; shift
OUT=marketing/pt03/castle/$WHICH
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json XDG_DATA_HOME=/tmp/hr_pt03_castle_stops
mkdir -p $XDG_DATA_HOME $OUT
for n in ${STOPS:-0 1 2 3 4 5 6}; do
  flock -o /tmp/hr_render.lock timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" .tools/Godot_v4.6-stable_linux.x86_64 --path . \
    --rendering-method mobile --resolution 1280x720 --fixed-fps 30 -- --shots=$OUT --at=${AT:-2.5,11} --screen=routewalk \
    --from=$n --name=stop$n --routecost --meshes "$@" 2>&1 | grep -a -E "ROUTECOST|render t=|meshes:|^  +[0-9]+  |memory|SCRIPT ERROR|ERROR" > $OUT/stop$n.log
done
echo "stops $WHICH $(date)" >> marketing/pt03/castle/done.txt
