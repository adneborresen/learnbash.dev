# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script add-share.sh executable

# First in a terminal of its own, to see the question, then with the answer as input.
old='\\warehouse\Pictures' first='\\depot\new\table' second='\\office\Scans  2026'
prepare="printf '%s\n' '$old' > shares.txt; printf '%s\n' '$first' > .answer
  script -qec ./add-share.sh /dev/null < .answer; rm .answer; echo @" \
  stdin=$second$'\n' seconds=10 run_script add-share.sh
complaint=${err%%$'\n'*} complaint=${complaint#*add-share.sh: }
out+=$'\n' terminal=${out%%@$'\n'*}
out=${out#*@$'\n'} out=${out%$'\n'}
[[ $complaint != *"not a valid identifier"* ]] || fail "read doesn't understand its line. The text of the question must come directly after -p. Bash says: $complaint"
[[ $terminal == *"Shared folder:"* ]] || fail "./add-share.sh should ask: Shared folder:  It doesn't show this question."

mapfile -t lines < "$sandbox/shares.txt"
[ "${lines[0]-}" = "$old" ] || fail "A new share should be added at the end of ~/shares.txt, but the lines that were there before have changed."
saved=${lines[2]-}
if [ "$saved" != "$second" ] || [ "${lines[1]-}" != "$first" ]; then
  [ "$saved" != "${second//  / }" ] || fail "Two spaces in a row became one: \"$second\" was saved as \"$saved\". Keep the whole answer in one variable, and use it in double quotes."
  [ -n "$saved" ] || fail "It asks, but the answer doesn't get into ~/shares.txt.${complaint:+  Bash says: $complaint}"
  [[ $saved == *\\* && $saved == *2026* ]] && fail "Backslashes got lost: \"$second\" was saved as \"$saved\"."
  fail "The answer \"$second\" should be saved as it is, on a line of its own. The last line is: ${lines[-1]}"
fi
[ "${#lines[@]}" = 3 ] || fail "After two answers, ~/shares.txt should have two more lines. It has $((${#lines[@]} - 1)) more."
[[ $out == *"Saved: $second" ]] || fail "The answer is saved correctly. The last line on the screen should be: Saved: $second  It was: ${out:-empty}"
pass "It asks, and saves the answer exactly as it was typed."
