# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/excerpt.txt
unchanged server.log || fail "~/server.log has changed. Press Reset to get it back, and save the lines as ~/excerpt.txt."
[ -e "$file" ] || fail "There is no ~/excerpt.txt yet."
[ -f "$file" ] || fail "~/excerpt.txt should be a file."
[ -s "$file" ] || fail "~/excerpt.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$EXPECTED/excerpt.txt" && pass "Lines 120 to 140, all 21 of them."

lines=$(awk 'END { print NR }' "$file")
[ "$lines" -le 260 ] || fail "~/excerpt.txt has $lines lines. That is more than the whole log."
# Which lines of the log are its first and its last one?
place() { grep -nxF -m 1 -- "$1" "$LEARNER_HOME/server.log" | cut -d : -f 1; }
first=$(head -n 1 "$file")
last=$(tail -n 1 "$file")
if [ -z "$first" ] || [ -z "$last" ]; then
  fail "~/excerpt.txt has $lines lines and starts or ends with an empty one. Lines 120 and 140 of the log both have text in them."
fi
from=$(place "$first") to=$(place "$last")
[ -n "$from" ] || fail "~/excerpt.txt starts with something that isn't a line of the log: $first"
[ -n "$to" ] || fail "~/excerpt.txt ends with something that isn't a line of the log: $last"
[ "$from" = 120 ] || fail "~/excerpt.txt starts with line $from of the log. It should start with line 120."
[ "$to" = 140 ] || fail "~/excerpt.txt ends with line $to of the log. It should end with line 140."
fail "The first and last line are right, but there are $lines lines and not all of them are as in the log. Are the empty lines still there?"
