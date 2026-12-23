# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/website/delivery.txt old=$EXPECTED/website/delivery.txt after=$EXPECTED/after.txt
[ -f "$file" ] || fail "~/website/delivery.txt is gone. The website needs a file with exactly this name."
same_text "$file" "$after" && pass "15 times Lark Parcels, and the street and the kite have kept their names."

if cmp -s "$file" "$old"; then
  pgrep -x vi > /dev/null && fail "~/website/delivery.txt on the disk is still the old one. What you have done so far exists only in vi: it isn't saved yet."
  fail "~/website/delivery.txt hasn't changed. If you have corrected it in vi, it wasn't saved."
fi

line=$(grep -nEm 1 ':(%?s/|wq)' "$file") && fail "Line ${line%%:*} of the page contains a command for vi: ${line#*:}  It was typed in insert mode, so it became text. Take it out again."
grep -q "Lark Street" "$file" && fail "The page sends returns to 14 Lark Street now. The street is still called Comet Street."
grep -q "Lark 2" "$file" && fail "The kite is called Lark 2 now. Only the parcel service has a new name, the kite is still the Comet 2."
left=$(grep -o "Comet Parcels" "$file" | wc -l)
if ((left > 0)); then
  line=$(grep -m 1 "Comet Parcels" "$file")
  ((left == 1)) && fail "Comet Parcels is still there once: $line"
  fail "Comet Parcels is still there $left times, for example here: $line"
fi
line=$(grep -vxFf "$after" "$file" | head -n 1)
[ -z "$line" ] || fail "The old name is gone, but this line isn't what it should be: $line"
line=$(grep -vxFf "$file" "$after" | head -n 1)
[ -z "$line" ] || fail "The old name is gone, but this line is missing now: $line"
fail "The old name is gone, but there is a line too many or too few, or the order has changed."
