#!/bin/sh
# Read-only status of this Mac for Hollow Reign: repository, Godot, import, saves, hardware, storage, Xcode, Ollama.
# Changes nothing (one `git fetch`, which only updates the remote-tracking refs). Paste the output into chat.
# Usage: tools/mac_status.sh            env: GODOT=<binary> (default /Applications/Godot.app/Contents/MacOS/Godot)
HERE="$(cd "$(dirname "$0")/.." && pwd)"; cd "$HERE" || exit 1
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
BRANCH=claude/hollow-reign-game-dev-srhrwr
echo "== repository"
echo "branch: $(git rev-parse --abbrev-ref HEAD)   (expected $BRANCH)"
git fetch -q origin "$BRANCH" 2>/dev/null && echo "behind origin by $(git rev-list --count HEAD..FETCH_HEAD) commits, ahead by $(git rev-list --count FETCH_HEAD..HEAD)" || echo "git fetch failed (offline?)"
git log --oneline -5
echo "uncommitted files: $(git status --short | wc -l | tr -d ' ')"
echo "== godot"
if [ -x "$GODOT" ]; then echo "$GODOT: $("$GODOT" --version 2>/dev/null)"; else echo "Godot not found at $GODOT (set GODOT=...)"; fi
T="$HOME/Library/Application Support/Godot/export_templates"; echo "export templates: $(ls "$T" 2>/dev/null | tr '\n' ' ')"
if [ -d .godot/imported ]; then echo "imported: yes, $(ls .godot/imported | wc -l | tr -d ' ') files"; else echo "imported: no (play_mac.command imports on first start)"; fi
echo "== saves (listed, not touched)"
for d in "$HOME/Library/Application Support/Godot/app_userdata/Hollow Reign" "$HOME/Library/Application Support/Hollow Reign"; do
  [ -d "$d" ] && { echo "$d"; du -sh "$d" 2>/dev/null; ls "$d" | head -20; }
done
echo "== hardware"
sysctl -n machdep.cpu.brand_string 2>/dev/null
echo "memory: $(( $(sysctl -n hw.memsize) / 1073741824 )) GB unified"
echo "cores: $(sysctl -n hw.perflevel0.physicalcpu 2>/dev/null) performance + $(sysctl -n hw.perflevel1.physicalcpu 2>/dev/null) efficiency"
system_profiler SPDisplaysDataType 2>/dev/null | grep -E "Chipset Model|Total Number of Cores|Metal" | sed 's/^ *//'
sw_vers 2>/dev/null | tr '\n' ' '; echo
echo "== storage"
df -h "$HOME" | tail -1
du -sh "$HERE" "$HERE/.godot" 2>/dev/null
echo "== xcode / iPhone"
xcodebuild -version 2>/dev/null | head -1 || echo "Xcode not installed or not selected"
xcrun devicectl list devices 2>/dev/null | tail -n +3 | head -5
echo "== local AI"
if command -v ollama >/dev/null 2>&1; then ollama list 2>/dev/null; else echo "ollama not installed"; fi
