# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged orders.txt || fail "~/orders.txt was changed. Press Reset to get it back, and save the briefing in ~/briefing.txt."
[ -e briefing.txt ] || fail "There is no ~/briefing.txt yet."
[ -f briefing.txt ] || fail "~/briefing.txt should be a file."

mapfile -t wanted < "$EXPECTED/start"
mapfile -t lines < briefing.txt
[ ${#lines[@]} -gt 0 ] || fail "~/briefing.txt is empty."
last=${lines[-1]}
is_count() { [[ $1 =~ ^11( .*orders\.txt)?$ ]]; } # wc -l with or without the file's name

if [ ${#lines[@]} = 6 ] && is_count "$last" && [ "$(printf '%s\n' "${lines[@]:0:5}")" = "$(< "$EXPECTED/start")" ]; then
  pass "Six lines from four commands, all in one file."
fi
[ ${#lines[@]} = 1 ] && is_count "$last" && fail "~/briefing.txt has only the output of the last command, the number. The other parts went to your screen or were overwritten."
[ "${#lines[@]}" = 1 ] && [ "${lines[0]}" = "${wanted[0]}" ] && fail "~/briefing.txt has only the first line. The other parts went to your screen."
for i in "${!wanted[@]}"; do
  [ "${lines[i]-}" = "${wanted[i]}" ] && continue
  ((i < ${#lines[@]})) || fail "~/briefing.txt ends after ${#lines[@]} lines. The next one should be \"${wanted[i]}\"."
  fail "Line $((i + 1)) of ~/briefing.txt should be \"${wanted[i]}\", but it is \"${lines[i]}\"."
done
[ ${#lines[@]} -gt 5 ] || fail "The number of all orders is missing at the end of ~/briefing.txt."
is_count "${lines[5]}" || fail "Below ALL ORDERS there should be the number of lines in ~/orders.txt. It says \"${lines[5]}\"."
fail "~/briefing.txt goes on after the number of orders: it has ${#lines[@]} lines instead of 6."
