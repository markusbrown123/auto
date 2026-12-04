#!/bin/sh
# tools/check.sh (which exits 0 even on parse errors) turned into a real pass/fail with only the error lines.
cd "$(dirname "$0")/.." || exit 1
tools/check.sh "$@" > /tmp/hr_check_full.log 2>&1
n=$(grep -c -E "ERROR|Parse Error|error" /tmp/hr_check_full.log)
grep -E "ERROR|Parse Error|error" /tmp/hr_check_full.log | head -20
echo "{\"errors\":$n,\"log\":\"/tmp/hr_check_full.log\"}"
[ "$n" -eq 0 ]
