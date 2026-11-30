#!/bin/sh
# First import on a Mac, without opening the editor window. Run this once after cloning or pulling, then open the
# project in Godot as usual. It is the same headless import that tools/clone_test.sh proves on every build commit.
# Usage: tools/mac_import.sh [path to Godot.app]      (default /Applications/Godot.app)
HERE="$(cd "$(dirname "$0")/.." && pwd)"; APP="${1:-/Applications/Godot.app}"; G="$APP/Contents/MacOS/Godot"
[ -x "$G" ] || { echo "Godot not found at $APP. Pass its path: tools/mac_import.sh /path/to/Godot.app"; exit 1; }
cd "$HERE" || exit 1
for pass in 1 2; do
  echo "Import pass $pass of 2 (several minutes, no window appears)..."
  "$G" --headless --path "$HERE" --import > "$HERE/import_pass_$pass.log" 2>&1 || echo "pass $pass ended with an error code; see import_pass_$pass.log"
done
# Texture import settings that cannot live in the repository: the textures Godot extracts from the model files are
# not committed, so their settings are set here, through the editor's own importer (tools/texture_import.gd:
# normal maps flagged, large textures and the high quality format for the figures the camera is close to).
echo "Texture import settings (a few minutes the first time, seconds afterwards)..."
"$G" --headless --editor --path "$HERE" --script tools/texture_import.gd > "$HERE/import_pass_3.log" 2>&1 || echo "texture settings ended with an error code; see import_pass_3.log"
grep "TEXIMPORT [0-9]" "$HERE/import_pass_3.log" || echo "texture settings did not report; see import_pass_3.log"
CHANGED="$(git status --short | grep -c '\.import$')"
echo "Done. Import files changed by this Mac: $CHANGED (should be 0). Logs: import_pass_1.log, import_pass_2.log"
