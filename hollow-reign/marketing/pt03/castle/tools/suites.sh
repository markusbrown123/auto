#!/bin/sh
# PT03 castle pass: the headless suites that touch the road, one Godot at a time. Usage: suites.sh <tag> [suites]
cd "$(dirname "$0")/../../../.." || exit 1
TAG="$1"; shift
OUT=marketing/pt03/castle/tests
mkdir -p $OUT
for s in $(echo ${*:-tests fix_pass integration campaign} | sed "s/touch_x//"); do
  XDG_DATA_HOME=/tmp/hr_pt03_castle_t_$s flock -o /tmp/hr_render.lock timeout 2400 .tools/Godot_v4.6-stable_linux.x86_64 --headless --path . res://tests/$s.tscn > $OUT/${TAG}_$s.log 2>&1
  echo "$s rc=$? $(grep -c -E '^ *FAIL' $OUT/${TAG}_$s.log) FAIL lines, $(grep -c 'SCRIPT ERROR' $OUT/${TAG}_$s.log) script errors" >> $OUT/${TAG}_summary.txt
done
# touch (needs a window): suites.sh <tag> touch_x
if [ "$1" = "touch_x" ] || echo "$*" | grep -q touch_x; then
  XDG_DATA_HOME=/tmp/hr_pt03_castle_t_touch VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json flock -o /tmp/hr_render.lock timeout 2400 xvfb-run -a -s "-screen 0 1280x720x24" .tools/Godot_v4.6-stable_linux.x86_64 --path . --rendering-method mobile --resolution 1280x720 --fixed-fps 30 res://tests/touch.tscn > $OUT/${TAG}_touch.log 2>&1
  echo "touch rc=$? $(grep -c -E '^ *FAIL' $OUT/${TAG}_touch.log) FAIL lines" >> $OUT/${TAG}_summary.txt
fi
