# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/events.txt expected=$EXPECTED/events.txt original=$EXPECTED/original.txt
[ -f "$file" ] || fail "~/events.txt is gone. Press Reset to get it back."
[ -s "$file" ] || fail "~/events.txt is empty now. Press Reset to get it back."
same_text "$file" "$expected" && pass "Fourteen dates turned round, and everything else as before."
cmp -s "$file" "$original" && fail "~/events.txt still has the old dates. The file itself should change."

# The first line that isn't as it should be.
wrong=$(awk 'NR == FNR { want[FNR] = $0; next } $0 != want[FNR] { print FNR; exit }' "$expected" "$file")
[ -n "$wrong" ] || fail "~/events.txt has $(grep -c '' "$file") lines, the original has $(grep -c '' "$original")."
line=$(sed -n "${wrong}p" "$file") want=$(sed -n "${wrong}p" "$expected")
[ "$want" != "$(sed -n "${wrong}p" "$original")" ] || fail "Line $wrong had nothing to change, but now it says: ${line:-nothing}"
left=$(grep -oE '\b[0-9]{2}/[0-9]{2}/[0-9]{4}' <<<"$line" | head -n 1)
[ -z "$left" ] || fail "Line $wrong still has a date with the day first, $left: $line"
fail "Line $wrong isn't right yet. Dates should be year, month, day, and the rest as before. It says: ${line:-nothing}"
