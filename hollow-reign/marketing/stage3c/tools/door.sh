#!/bin/sh
# Stage 3C: the hillside door from the causeway (a still camera; the road's camera never turns back to it) (after only: the dev camera lives in the dressing, so --nodress has none).
cd "$(dirname "$0")/../../.." || exit 1
export RES=1280x720 XDG_DATA_HOME=/tmp/hr_stage3c_stops
timeout 1200 tools/shoot.sh marketing/stage3c/after 5 --screen=routewalk --name=door --dresscam=1.5,2.4,44,172,4 > /dev/null 2>&1
