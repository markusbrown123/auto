#!/bin/sh
# rows = cameras (road, overview, far), columns = current Highland | Terrain3D; 640x360 tiles.
D="${1:-/tmp/bench}"; OUT="${2:-contact_sheet.jpg}"
ffmpeg -y -loglevel error \
  -i "$D/highland_road.png" -i "$D/terrain3d_road.png" -i "$D/highland_overview.png" -i "$D/terrain3d_overview.png" -i "$D/highland_far.png" -i "$D/terrain3d_far.png" \
  -filter_complex "[0]scale=640:360[a];[1]scale=640:360[b];[2]scale=640:360[c];[3]scale=640:360[d];[4]scale=640:360[e];[5]scale=640:360[f];[a][b][c][d][e][f]xstack=inputs=6:layout=0_0|640_0|0_360|640_360|0_720|640_720" \
  -frames:v 1 -q:v 3 "$OUT"
