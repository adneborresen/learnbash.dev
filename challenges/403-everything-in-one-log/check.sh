# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged new-products.sh || fail "~/new-products.sh was changed. Press Reset to get the original back; the task needs only the way you run it."
log=new-products.log
[ -e "$log" ] || fail "There is no ~/new-products.log yet."
[ -f "$log" ] || fail "~/new-products.log should be a file."
[ -s "$log" ] || fail "~/new-products.log is empty."
same_text "$log" "$EXPECTED/log" && pass "Everything is in the log: Casa Verde's file is missing, and Okafor Textiles' file can't be read."

# How many of the 11 results and the 2 error messages are there?
mapfile -t wanted < "$EXPECTED/log"
mapfile -t saved < "$log"
results=0
errors=0
for line in "${wanted[@]}"; do
  for other in "${saved[@]}"; do
    [ "$line" = "$other" ] || continue
    if [[ $line == grep:* ]]; then errors=$((errors + 1)); else results=$((results + 1)); fi
    break
  done
done
if ((results == 11 && errors == 0)) && [ -s 1 ]; then
  fail "All the results are in the log, but the error messages landed in a new file named 1. An & says that you mean stream 1, not a file."
fi
((results == 11 && errors == 0)) && fail "All the results are in the log, but the 2 error messages are not. Did they appear on your screen instead?"
((results == 0 && errors == 2)) && fail "Only the 2 error messages are in the log. The results are missing."
((results == 11 && errors == 2 && ${#saved[@]} == 13)) && fail "All 13 lines are in the log, but not in the order of the screen: each error message belongs directly below its supplier."
((results == 11 && errors == 2)) && fail "The log should have the 13 lines of one run. It has ${#saved[@]}. A single > replaces what is in the file."
((results + errors == 0)) && fail "~/new-products.log has nothing in it that the script prints. It starts with: ${saved[0]}"
grep -qvxFf "$EXPECTED/log" "$log" || fail "~/new-products.log has only $((results + errors)) of the 13 lines that the script prints."
fail "The log is damaged: only $((results + errors)) of the 13 lines are complete. That happens when two streams write into the same file independently."
