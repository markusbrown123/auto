#!/bin/sh
# Optional: the seven local-model benchmarks (tools/llm_tasks/b0-b6) on this Mac, in a throwaway git worktree so your
# copy is never edited. Needs Ollama running with qwen2.5-coder:14b pulled (free; about 9 GB). Local only, never a paid
# API (tools/hr_llm.py talks only to 127.0.0.1:11434). Quit the game first: the model shares unified memory.
# Usage: tools/mac_llm_bench.sh        Results: /tmp/hr_llm_mac/<task>/result.json, one summary line each.
HERE="$(cd "$(dirname "$0")/.." && pwd)"; ROOT="$(git -C "$HERE" rev-parse --show-toplevel)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
WT="$(mktemp -d "${TMPDIR:-/tmp}/hr_llm_wt.XXXXXX")" || exit 1; rmdir "$WT"
git -C "$ROOT" worktree add -q --detach "$WT" HEAD || exit 1
trap 'git -C "$ROOT" worktree remove --force "$WT"' EXIT INT TERM
OUT=/tmp/hr_llm_mac; mkdir -p "$OUT"
for t in "$HERE"/tools/llm_tasks/b*.json; do
  n=$(basename "$t" .json); ( cd "$WT/hollow-reign" && git checkout -q -- . && python3 -B tools/hr_llm.py "$t" "$OUT/$n" "$GODOT" > "$OUT/$n.log" 2>&1 )
  python3 -B -c "import json,sys; r=json.load(open(sys.argv[1])); print(sys.argv[2], 'PASS' if r.get('pass') else 'FAIL', 'attempts', r.get('attempts'), 'secs', r.get('seconds'))" "$OUT/$n/result.json" "$n" 2>/dev/null || echo "$n: no result (see $OUT/$n.log)"
done
