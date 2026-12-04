#!/bin/sh
# tools/test.sh with only what needs reading: failures, script errors, and one JSON summary line.
# Full output stays in /tmp/hr_test_full.log. Usage: flock -o /tmp/hr_test.lock tools/test_brief.sh
cd "$(dirname "$0")/.." || exit 1
start=$(date +%s)
tools/test.sh "$@" > /tmp/hr_test_full.log 2>&1
rc=$?
grep -n -E "FAIL|SCRIPT ERROR|ERROR:|Parse Error|^feel:" /tmp/hr_test_full.log | head -40
fails=$(grep -c -E "FAIL|SCRIPT ERROR" /tmp/hr_test_full.log)
echo "{\"rc\":$rc,\"fail_lines\":$fails,\"secs\":$(( $(date +%s) - start )),\"log\":\"/tmp/hr_test_full.log\"}"
exit $rc
