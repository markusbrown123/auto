#!/bin/sh
# Capture-speed benchmark for a Mac with a real GPU. Films the two benchmark scenes with --write-movie at 640x360
# and 1280x720 (Mobile renderer, whichever driver Godot picks on macOS), times each run, prints seconds per frame
# and the realtime factor, writes docs/mac_bench.txt and commits and pushes only that file.
# Usage: tools/mac_bench.sh          env: GODOT=<binary> FRAMES=<n, default 600> NOPUSH=1 (measure only)
# Safe: movies go to a mktemp directory that is removed on exit; nothing is installed; nothing else is deleted.
# (The game keeps two small dev save folders, hollow_reign_dev_bench*, in ~/Library/Caches; a Godot window opens
# for each run and closes by itself. Leave the Mac alone while it runs: about two minutes.)
HERE="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
FRAMES="${FRAMES:-600}"
BRANCH=claude/hollow-reign-game-dev-srhrwr
OUT="$HERE/docs/mac_bench.txt"
[ -x "$GODOT" ] || { echo "Godot not found at $GODOT. Run again with GODOT=/path/to/Godot.app/Contents/MacOS/Godot"; exit 1; }
cd "$HERE" || exit 1
[ -z "$NOPUSH" ] && { git pull --rebase --autostash || echo "git pull failed; benchmarking the checkout as it is"; }
if [ ! -d .godot/imported ]; then
	echo "First import of the project (several minutes, no window)..."
	"$GODOT" --headless --path "$HERE" --import > /dev/null 2>&1
	"$GODOT" --headless --path "$HERE" --import > /dev/null 2>&1
fi
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hr_bench.XXXXXX")" || exit 1
trap 'rm -rf "$TMP"' EXIT INT TERM
now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }

# run <label> <frames> <resolution> <game args...>  ->  sets T (seconds of wall time), leaves the log in $TMP/<label>.log
run() {
	label=$1; fr=$2; res=$3; shift 3
	s=$(now)
	"$GODOT" --path "$HERE" --rendering-method mobile --resolution "$res" --fixed-fps 30 --quit-after "$fr" \
		--write-movie "$TMP/$label.avi" -- "$@" > "$TMP/$label.log" 2>&1
	rc=$?
	e=$(now)
	T=$(echo "$e - $s" | bc -l)
	[ -s "$TMP/$label.avi" ] || echo "WARNING: $label wrote no movie (exit code $rc); its numbers mean nothing" | tee -a "$OUT.tmp"
	rm -f "$TMP/$label.avi" "$TMP/$label.wav"
}

: > "$OUT.tmp"
{
	echo "Hollow Reign capture benchmark (tools/mac_bench.sh)"
	echo "date:    $(date -u '+%Y-%m-%d %H:%M UTC')"
	echo "commit:  $(git rev-parse --short HEAD)"
	echo "machine: $(sysctl -n hw.model 2>/dev/null), $(sysctl -n machdep.cpu.brand_string 2>/dev/null), $(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 )) GB, macOS $(sw_vers -productVersion 2>/dev/null)"
	echo "godot:   $("$GODOT" --version 2>/dev/null | head -n 1)"
} | tee -a "$OUT.tmp"

A="--savedir=_bench --screen=awakening --from=witness --auto --body=f"
B="--savedir=_bench2 --screen=explore --stage=3 --body=f"
# One warm-up run per scene (compiles and caches shaders), then a 2-frame run to time start-up and loading alone.
run warm_a 30 640x360 $A; run warm_b 30 640x360 $B
grep -m 1 -i -E "metal|vulkan" "$TMP/warm_a.log" | sed 's/^/driver:  /' | tee -a "$OUT.tmp"
run start_a 2 640x360 $A; SA=$T
run start_b 2 640x360 $B; SB=$T
{
	echo "frames per run: $FRAMES at 30 fps of game time ($(echo "$FRAMES / 30" | bc) s). start-up+load: chamber ${SA}s, courtyard ${SB}s"
	echo "(s/frame and realtime factor exclude start-up; realtime factor = seconds of game filmed per second of wall time)"
	printf '%-10s %-9s %9s %9s %9s\n' scene res "wall s" "s/frame" "x realtime"
} | tee -a "$OUT.tmp"
for res in 640x360 1280x720; do
	for sc in chamber courtyard; do
		if [ $sc = chamber ]; then args=$A; st=$SA; else args=$B; st=$SB; fi
		run "${sc}_$res" "$FRAMES" "$res" $args
		spf=$(echo "x = ($T - $st) / ($FRAMES - 2); if (x < 0.0001) x = 0.0001; x" | bc -l)
		printf '%-10s %-9s %9.2f %9.4f %9.1f\n' $sc $res "$T" "$spf" "$(echo "1 / (30 * $spf)" | bc -l)" | tee -a "$OUT.tmp"
	done
done
echo "cloud box for comparison (4 cores, software Vulkan, 640x360): 0.24 s/frame, 0.14x realtime (500 s of game in 3549 s); 0.55 s/frame when other jobs share the cores" | tee -a "$OUT.tmp"
mv "$OUT.tmp" "$OUT"
echo; echo "Written: $OUT"
[ -n "$NOPUSH" ] && exit 0
if [ "$(git rev-parse --abbrev-ref HEAD)" != "$BRANCH" ]; then
	echo "Not on $BRANCH: result not committed. Send docs/mac_bench.txt by hand."; exit 0
fi
git add docs/mac_bench.txt && git commit -q --only docs/mac_bench.txt -m "Mac capture benchmark result" \
	&& git pull -q --rebase --autostash && git push -q origin "HEAD:$BRANCH" && echo "Committed and pushed docs/mac_bench.txt" \
	|| echo "Could not commit or push; docs/mac_bench.txt is on disk, send it by hand."
