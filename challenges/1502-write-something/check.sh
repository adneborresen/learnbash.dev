# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/cold-room.txt old=$EXPECTED/cold-room.txt new="2027-01-14 Door does not close, Omar has been told"
[ -f "$file" ] || fail "~/cold-room.txt is gone. Press Reset to get it back."
same_text "$file" "$EXPECTED/after.txt" && pass "Your entry is at the top of the log, and the older ones follow below."

if cmp -s "$file" "$old"; then
  pgrep -x vi > /dev/null && fail "~/cold-room.txt on the disk is still the old one. What you have typed so far exists only in vi: it isn't saved yet."
  fail "~/cold-room.txt hasn't changed. If you have written your entry in vi, it wasn't saved."
fi
number=0
while IFS= read -r line; do
  number=$((number + 1))
  if [[ $line =~ (:(wq|w|q|x)!?)($|20) ]]; then
    fail "Line $number of ~/cold-room.txt contains \"${BASH_REMATCH[1]}\". That was meant as a command, but vi was still writing text. Take it out again."
  fi
  if ((${#line} > 9)) && [ "$line" != "$new" ] && [[ $new == *"$line" ]]; then
    grep -vxFf "$file" "$old" > /dev/null || fail "Only the end of your entry is in the log: \"$line\". It should be: $new"
    fail "Only the end of your entry is in the log: \"$line\". vi wasn't in insert mode yet, so it took the letters before that for commands. Press Reset to get the log back."
  fi
done < "$file"
first=$(head -n 1 "$file")
if [ "$first" = "$new$(head -n 1 "$old")" ]; then
  fail "Your entry and the one of 12 January are on the same line now. Each entry needs its own line."
fi
line=$(grep -vxFf "$file" "$old" | head -n 1)
[ -z "$line" ] || fail "An older entry has changed or is missing: $line"
if ! grep -qxF -- "$new" "$file"; then
  [ -n "$first" ] || fail "The first line of ~/cold-room.txt is empty. Your entry belongs there."
  line=$(grep -vxFf "$old" "$file" | grep -m 1 .) || fail "~/cold-room.txt has been saved, but without a new entry."
  [ "$(sed 's/^ *//; s/ *$//' <<< "$line")" = "$new" ] && fail "There is a space too many before or after your entry."
  fail "The new line should be exactly: $new  But it is: $line"
fi
[ "$first" = "$new" ] || fail "Your entry is in the log, but it isn't the first line."
[ "$(grep -cxF -- "$new" "$file")" = 1 ] || fail "Your entry is in the log more than once."
grep -q '^$' "$file" && fail "Your entry is at the top. But there is an empty line in the log now, which wasn't there before."
fail "Your entry is at the top, but below it there should be the five older entries in their old order, and nothing else."
