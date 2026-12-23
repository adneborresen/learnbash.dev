# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/support-masked.txt wanted=$EXPECTED/support-masked.txt
unchanged support.txt || fail "~/support.txt has changed. Press Reset to get it back, and save the result as ~/support-masked.txt."
[ -e "$file" ] || fail "There is no ~/support-masked.txt yet."
[ -f "$file" ] || fail "~/support-masked.txt should be a file."
[ -s "$file" ] || fail "~/support-masked.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "All nine card numbers are masked, and nothing else has changed."

cmp -s "$file" "$EXPECTED/support.txt" && fail "~/support-masked.txt is the same as the original: nothing was replaced."
lines=$(grep -c . "$file")
[ "$lines" = 15 ] || fail "~/support-masked.txt has $lines lines, the original has 15."

# Line by line: the first one that isn't as it should be, without the time.
wrong=$(awk 'NR == FNR { want[FNR] = $0; next } $0 != want[FNR] { print FNR; exit }' "$wanted" "$file")
[ -n "$wrong" ] || fail "The text is right, but there are empty lines after it. The original has none."
line=$(sed -n "${wrong}p" "$file") want=$(sed -n "${wrong}p" "$wanted") original=$(sed -n "${wrong}p" "$EXPECTED/support.txt")
[ "$want" != "$original" ] || fail "There is no card number on line $wrong, but it has changed: ${line#* * }"
[ "$line" != "$original" ] || fail "There is still a whole card number on line $wrong: ${line#* * }"
fail "Line $wrong isn't right yet. Only the last four digits stay, every other digit becomes one *, and the rest is as before: ${line#* * }"
