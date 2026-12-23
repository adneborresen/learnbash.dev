# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/tracking.txt
unchanged shipments.txt || fail "~/shipments.txt has changed. Press Reset to get it back, and save the result as ~/tracking.txt."
[ -e "$file" ] || fail "There is no ~/tracking.txt yet."
[ -f "$file" ] || fail "~/tracking.txt should be a file."
[ -s "$file" ] || fail "~/tracking.txt is empty. Was there an error message in the terminal? A ; without quotes ends a command."
same_text "$file" "$EXPECTED/field4" && pass "24 tracking numbers, one per line, and nothing else."

cmp -s "$file" "$LEARNER_HOME/shipments.txt" && fail "~/tracking.txt still has the complete lines. Which character separates the fields?"
same_text "$file" "$EXPECTED/field1" && fail "~/tracking.txt has the order numbers. The tracking number is another field."
same_text "$file" "$EXPECTED/field2" && fail "~/tracking.txt has the companies. The tracking number is another field."
same_text "$file" "$EXPECTED/field3" && fail "~/tracking.txt has the customers' names. An empty company is a field too, so count the separators."
same_text "$file" "$EXPECTED/field5" && fail "~/tracking.txt has the weights. The tracking number is the field before."
grep -q ';' "$file" && fail "The lines in ~/tracking.txt still contain a ; and other fields. Keep only the tracking number."
found=$(grep -cxFf "$EXPECTED/field4" "$file")
[ "$found" -ge 24 ] || fail "$found of the 24 tracking numbers are in ~/tracking.txt on a line of their own."
fail "All tracking numbers are there, but ~/tracking.txt should have each one once, in the order of the export, and nothing else."
