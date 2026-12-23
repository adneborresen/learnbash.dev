# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/orders-iso.txt wanted=$EXPECTED/orders-iso.txt
unchanged orders.txt || fail "~/orders.txt has changed. Press Reset to get it back, and save the result as ~/orders-iso.txt."
[ -e "$file" ] || fail "There is no ~/orders-iso.txt yet."
[ -f "$file" ] || fail "~/orders-iso.txt should be a file."
[ -s "$file" ] || fail "~/orders-iso.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "23 dates, year first, and every order number is still the same. Nobody will miss a truck again."
cmp -s "$file" "$EXPECTED/orders.txt" && fail "~/orders-iso.txt is the same as the original. The pattern didn't fit any date."

mapfile -t got < "$file"
mapfile -t want < "$wanted"
mapfile -t swapped < "$EXPECTED/swapped.txt"
[ "${#got[@]}" = "${#want[@]}" ] || fail "The list has ${#want[@]} lines, and all of them belong in the copy, with or without a date. In ~/orders-iso.txt there are ${#got[@]}."
for i in "${!want[@]}"; do
  line=${got[i]}
  [ "$line" != "${want[i]}" ] || continue
  [ "$line" = "${swapped[i]}" ] && fail "The year comes first now, but then the day and the month are the wrong way round. 12-08-2026 is the 8th of December, so it should be 2026-12-08."
  if [[ $line =~ (^|[^0-9-])([0-9]{2}-[0-9]{2}-[0-9]{4}) ]]; then
    fail "${BASH_REMATCH[2]} is still in the old order. There may be more than one date on a line: $line"
  fi
  fail "Line $((i + 1)) should be \"${want[i]}\". It is \"$line\"."
done
fail "~/orders-iso.txt should have the lines of the original and nothing after them."
