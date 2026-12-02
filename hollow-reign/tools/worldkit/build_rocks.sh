#!/bin/sh
# World Builder: exports every scanned rock in tools/worldkit/rocks.json (tools/worldkit/export_rocks.py).
#   tools/worldkit/build_rocks.sh [name ...]
cd "$(dirname "$0")/../.."
BLENDER=${BLENDER:-/opt/blender/blender-4.2.9-linux-x64/blender}
python3 -c "
import json,sys
for r in json.load(open('tools/worldkit/rocks.json'))['rocks']:
    if len(sys.argv) < 2 or r['name'] in sys.argv[1:]:
        print(r['asset'], r['name'], r['tris'], r['atlas'], r['cell'])
" "$@" | while read asset name tris atlas cell; do
  "$BLENDER" -b "art/world_src/polyhaven/$asset/${asset}_4k.blend" --python tools/worldkit/export_rocks.py -- "$name" "$tris" "$atlas" "$cell" 2>&1 | grep -E "^ROCK|Error|Traceback"
done
