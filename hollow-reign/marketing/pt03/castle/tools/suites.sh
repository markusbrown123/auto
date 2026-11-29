#!/bin/sh
# PT03 castle pass: the headless suites that touch the road, one Godot at a time. Usage: suites.sh <tag> [suites]
cd "$(dirname "$0")/../../../.." || exit 1
TAG="$1"; shift
OUT=marketing/pt03/castle/tests
mkdir -p $OUT
for s in ${*:-tests fix_pass integration campaign}; do
  XDG_DATA_HOME=/tmp/hr_pt03_castle_t_$s flock -o /tmp/hr_render.lock timeout 2400 .tools/Godot_v4.6-stable_linux.x86_64 --headless --path . res://tests/$s.tscn > $OUT/${TAG}_$s.log 2>&1
  echo "$s rc=$? $(grep -c -E '^ *FAIL' $OUT/${TAG}_$s.log) FAIL lines, $(grep -c 'SCRIPT ERROR' $OUT/${TAG}_$s.log) script errors" >> $OUT/${TAG}_summary.txt
done
if [ -z "$*" ] || echo "$*" | grep -q touch; then :; fi
