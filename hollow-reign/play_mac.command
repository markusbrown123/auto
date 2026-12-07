#!/bin/sh
# Hollow Reign on this Mac. Double-click in Finder (or drag to the Dock). Updates the game if your copy has no local
# changes, imports the game's files on first start (a few minutes, no window), then opens the game.
# Saves are never touched. Godot: /Applications/Godot.app, or set GODOT to another binary.
cd "$(dirname "$0")" || exit 1
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
[ -x "$GODOT" ] || { echo "Godot 4.6 not found at /Applications/Godot.app. Install it there, or set GODOT."; read -r _; exit 1; }
if [ -z "$(git status --short --untracked-files=no)" ]; then
  git pull --ff-only -q || echo "Could not update (offline or diverged); playing the copy you have."
else
  echo "Local changes present: not updating, playing the copy you have."
fi
if [ ! -d .godot/imported ]; then
  echo "First start: importing the game's files (a few minutes, no window)..."
  tools/mac_import.sh "${GODOT%/Contents/MacOS/*}"
fi
exec "$GODOT" --path . "$@"
