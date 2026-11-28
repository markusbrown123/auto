#!/bin/sh
# Stage 3C: the remaining measurements and recordings, one Godot at a time.
cd "$(dirname "$0")/../../.." || exit 1
STOPS="0 2 3 4 5 6" marketing/stage3c/tools/stops.sh after
LIMIT=5400 marketing/stage3c/tools/walk.sh before --nodress --until=4
LIMIT=3600 marketing/stage3c/tools/walk.sh after_tail --from=4
LIMIT=3600 marketing/stage3c/tools/walk.sh before_tail --from=4 --nodress
echo "all done $(date)" >> marketing/stage3c/walk_done.txt
