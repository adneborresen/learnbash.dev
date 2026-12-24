# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged stocktake.sh || fail "~/stocktake.sh was changed. Press Reset to get the original back; the task needs only the way you run it."
[ -f stocktake.log ] || fail "~/stocktake.log is missing. Press Reset to get the earlier evenings back."
running=$(running_command) # asked before reading the log: the script may end during this check
before=$(< "$EXPECTED/stocktake.log")
tonight=$(< "$EXPECTED/tonight")
log=$(< stocktake.log)

if [ "$log" = "$before" ]; then
  [ ! -s tee ] || fail "Your output is in a new file named \"tee\": the > sent it there. ~/stocktake.log has nothing new."
  fail "~/stocktake.log ends with 15 October. Tonight's stocktake hasn't been added yet."
fi
[[ $log == *"Stocktake of 14 October"* && $log == *"Stocktake of 15 October"* ]] ||
  fail "The earlier evenings are gone: ~/stocktake.log starts with \"${log%%$'\n'*}\". Press Reset to get the old log back."
[[ $log == "$before"$'\n'* ]] || fail "The entries of 14 and 15 October should stay exactly as they were, with tonight's below them."

# Everything after the old entries: the output of one run, or of several.
added=${log#"$before"}
while [[ $added == $'\n'"$tonight"* ]]; do added=${added#$'\n'"$tonight"}; done
[ -z "$added" ] && pass "Watched and kept: the log has all three evenings."
if [[ $'\n'$tonight == "$added"* ]]; then
  [ -z "$running" ] || fail "Tonight's stocktake isn't complete in ~/stocktake.log yet: the script is still running. It takes a few seconds."
  fail "~/stocktake.log has only the beginning of tonight's stocktake. Press Reset to get the old log back, and let the script run to its end."
fi
fail "Below 15 October, the log should have the 6 lines that ~/stocktake.sh prints, and nothing else. Reset brings the old log back."
