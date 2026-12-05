#!/bin/sh
# Delegate one task to the PC's local model and wait (no AI polling): submit, wait, fetch, one log line.
#   tools/llm_run.sh tools/llm_tasks/<task>.json        -> prints result.json; appends to LOCAL_AI_LOG.jsonl
# The task runs at the pushed head of the development branch: push first.
cd "$(dirname "$0")/.." || exit 1
id=$(python3 -B tools/hr_jobs.py llm "$1" --tag rtx | tail -1)
python3 -B tools/hr_jobs.py wait "$id" --timeout=7200 >/dev/null
out=/tmp/hr_llm/$id
python3 -B tools/hr_jobs.py fetch "$id" --to /tmp/hr_llm >/dev/null 2>&1
python3 -B - "$out" "$id" <<'PY'
import json, sys, time
out, jid = sys.argv[1], sys.argv[2]
try:
    r = json.load(open(out + "/result.json"))
except OSError:
    r = {"error": "no result.json (job failed: see %s/log.txt)" % out}
line = {"utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "job": jid, "id": r.get("id"), "mode": r.get("mode"),
        "pass": r.get("pass"), "attempts": len(r.get("attempts", [])), "seconds": r.get("seconds"),
        "local_tokens": r.get("local_tokens"), "graded": None, "error": r.get("error")}
open("LOCAL_AI_LOG.jsonl", "a").write(json.dumps(line) + "\n")
print(json.dumps(r, indent=1)[:3000]); print("files:", out)
PY
