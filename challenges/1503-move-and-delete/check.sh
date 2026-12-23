# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/labels.txt old=$EXPECTED/labels.txt after=$EXPECTED/after.txt
[ -f "$file" ] || fail "~/labels.txt is gone. Press Reset to get it back."
same_text "$file" "$after" && pass "41 lines, 41 labels, and not one for the bin."

if cmp -s "$file" "$old"; then
  pgrep -x vi > /dev/null && fail "~/labels.txt on the disk is still the old one. What you have done so far exists only in vi: it isn't saved yet."
  fail "~/labels.txt hasn't changed. If you have corrected it in vi, it wasn't saved."
fi

cup="Cup, blue, 0.2 l" bowl="Bowl, white, 16 cm"
grep -qxF "$bowl" "$file" || fail "The label \"$bowl\" is gone altogether. It was there twice, and one of them should stay."
if ! grep -qxF "$cup" "$file" && ! grep -qxF "Cup, blue,, 0.2 l" "$file"; then
  line=$(head -n 1 "$file")
  grep -qxF -- "$line" "$old" && fail "The label \"$cup\" is gone altogether. Only one of the commas in that line was too many."
  fail "The first label should be: $cup  Now it is: ${line:-an empty line}"
fi
line=$(grep -vxFf "$file" "$after" | grep -vxF "$cup" | head -n 1)
[ -z "$line" ] || fail "This label is missing now: $line  It should have stayed."
line=$(grep -vxFf "$old" "$file" | grep -vxF "$cup" | grep -m 1 .)
[ -z "$line" ] || fail "This line wasn't in the list before: $line"
grep -q '^$' "$file" && fail "There is an empty line in the list now. The printer would make an empty label from it."

grep -qxF "Teapot, green, 0.6 l" "$file" && fail "\"Teapot, green, 0.6 l\", the last line, is still in the list."
grep -qxF "$cup" "$file" || fail "The first line still has two commas in a row: Cup, blue,, 0.2 l"
[ "$(grep -cxF "$bowl" "$file")" = 1 ] || fail "\"$bowl\" is still in the list twice."
fail "All the right labels are in the list, but one is there twice, or the order has changed."
