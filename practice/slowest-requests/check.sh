# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/slowest.txt wanted=$EXPECTED/slowest.txt
unchanged requests.log || fail "~/requests.log has changed. Press Reset to get it back, and save the result as ~/slowest.txt."
[ -e "$file" ] || fail "There is no ~/slowest.txt yet."
[ -f "$file" ] || fail "~/slowest.txt should be a file."
[ -s "$file" ] || fail "~/slowest.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "The five slowest, from 31.207 down to 9.6 seconds."

grep -q '^$' "$file" && fail "~/slowest.txt has an empty line in it."
other=$(grep -vxFf "$LEARNER_HOME/requests.log" "$file" | head -n 1)
[ -z "$other" ] || fail "~/slowest.txt should have complete lines of the log, unchanged. This one is different: $other"
lines=$(grep -c . "$file")
found=$(grep -cxFf "$wanted" "$file")
if [ "$lines" = 5 ] && [ "$found" = 5 ]; then
  twice=$(sort "$file" | uniq -d | head -n 1)
  [ -z "$twice" ] || fail "This request is in ~/slowest.txt more than once: $twice"
  problem=$(awk 'NR > 1 && $4 + 0 > before + 0 { print before " seconds is listed above " $4 " seconds."; exit } { before = $4 }' "$file")
  fail "These are the five slowest, but the slowest should be first: $problem"
fi
[ "$lines" = 5 ] || fail "~/slowest.txt has $lines lines. It should have the five slowest requests."
other=$(grep -m 1 -vxFf "$wanted" "$file")
fail "$found of the 5 lines are right. This request isn't among the five slowest: $other"
