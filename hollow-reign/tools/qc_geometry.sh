#!/bin/sh
# Geometry QC in numbers (src/dev/qc_check.gd): chain ends, floating and buried props, props through walls, held
# items. Headless, about a minute and a half. Writes docs/qc_geometry.md.   tools/qc_geometry.sh [stages, default "1 3 5"]
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-.tools/Godot_v4.6-stable_linux.x86_64}"
OUT="${QC_TMP:-${TMPDIR:-/tmp}/hr_qc}"
mkdir -p "$OUT"
TSV="$OUT/qc.tsv"
: > "$TSV"
for st in ${1:-1 3 5}; do
	timeout 240 "$GODOT" --headless --path . -- --screen=explore --stage="$st" --body=f --qccheck --qcall --qcout="$TSV" --savedir=qc 2>&1 | grep -E "^QC |SCRIPT ERROR"
done
timeout 240 "$GODOT" --headless --path . -- --demo=hollow_soldier --bot=3 --skip_intro --body=f --qccheck --qcsecs=25 --qcout="$TSV" --savedir=qc 2>&1 | grep -E "^QC |SCRIPT ERROR"
python3 tools/qc_report.py "$TSV" docs/qc_geometry.md
