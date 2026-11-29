#!/bin/bash
# Run on the owner's Mac (macOS only: uses the built-in `afinfo`). Lists every sound file in the purchased packs in
# art/sfx_src/ (git-ignored, never committed) with its format and length, writes docs/sfx_catalog.tsv, and commits and
# pushes ONLY that list. No audio leaves the Mac.
#   cd ~/Developer/auto && git pull && bash hollow-reign/tools/sfx_catalog.sh
set -u
cd "$(dirname "$0")/.." || exit 1
SRC="art/sfx_src"
OUT="docs/sfx_catalog.tsv"
BRANCH="claude/hollow-reign-game-dev-srhrwr"
[ -d "$SRC" ] || { echo "No $SRC folder here ($(pwd))."; exit 1; }
command -v afinfo >/dev/null || { echo "afinfo not found: run this on the Mac."; exit 1; }
git check-ignore -q "$SRC/x.wav" || { echo "Stopping: $SRC is not git-ignored here."; exit 1; }

printf "path\tseconds\tformat\tbytes\n" > "$OUT"
n=0
while IFS= read -r -d '' f; do
	rel="${f#$SRC/}"
	case "$(printf %s "$f" | tr '[:upper:]' '[:lower:]')" in
		*.wav|*.aif|*.aiff|*.flac|*.mp3|*.ogg|*.m4a|*.caf)
			info="$(afinfo "$f" 2>/dev/null)"
			dur="$(printf %s "$info" | awk -F': *' '/estimated duration/ {split($2,a," "); print a[1]; exit}')"
			fmt="$(printf %s "$info" | awk -F': *' '/Data format/ {print $2; exit}' | tr -s ' \t' ' ')"
			;;
		*.pdf|*.txt|*.rtf|*.md|*.html|*.htm|*.docx)
			dur=""; fmt="document" ;;
		*) continue ;;
	esac
	bytes="$(stat -f %z "$f" 2>/dev/null)"
	printf "%s\t%s\t%s\t%s\n" "$rel" "${dur:-}" "${fmt:-unknown}" "${bytes:-}" >> "$OUT"
	n=$((n + 1))
	[ $((n % 250)) -eq 0 ] && echo "  $n files..."
done < <(find "$SRC" -type f ! -name '.*' -print0 | sort -z)
echo "Listed $n files in $OUT"

now="$(git rev-parse --abbrev-ref HEAD)"
if [ "$now" != "$BRANCH" ]; then
	echo "Not pushed: this checkout is on '$now', not '$BRANCH'. Send Claude the file $(pwd)/$OUT another way, or switch branch."
	exit 0
fi
git add "$OUT" && git commit -q -m "Sound pack catalogue (file names and lengths only; the audio stays on the Mac)" -- "$OUT" && git push -q origin "$BRANCH" && echo "Pushed. Tell Claude it is done."
