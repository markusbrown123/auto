#!/bin/sh
# PT03 castle pass: the recordings, one after another (record.sh each; each takes the Godot lock for itself).
cd "$(dirname "$0")/../../../.." || exit 1
R=marketing/pt03/castle/tools/record.sh
for c in ${CLIPS:-sentinel door_out breach seated barricade}; do
  case $c in
    sentinel) $R enc6_sentinel 70 --screen=routewalk --from=6 --fight --bot=1 ;;
    door_out) $R walk_out 75 --screen=awakening --from=door --auto ;;
    door_out_long) $R walk_out_long 150 --screen=awakening --from=door --auto ;;
    breach) $R enc0_breach 150 --screen=routewalk --from=0 --fight --bot=1 --until=1 ;;
    seated) $R enc1_seated 55 --screen=routewalk --from=1 --fight --bot=1 --until=2 ;;
    barricade) $R enc4_barricade 60 --screen=routewalk --from=4 --want=4:rampart_brute --fight --bot=1 --until=5 ;;
    colossus) $R enc4_colossus 60 --screen=routewalk --from=4 --want=4:gate_colossus --fight --bot=1 --until=5 ;;
    banner) $R enc2_banner 50 --screen=routewalk --from=2 --fight --bot=1 --until=3 ;;
  esac
done
