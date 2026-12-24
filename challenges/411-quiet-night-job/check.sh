# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged refunds.sh requests.txt || fail "~/refunds.sh or ~/requests.txt was changed. Press Reset to get the originals back."

# has PATTERN FILE: how many lines of FILE contain PATTERN
has() { grep -c -- "$1" "$2"; }

for file in refunds.txt problems.txt; do
  [ -e "$file" ] || fail "There is no ~/$file yet."
  [ -f "$file" ] || fail "~/$file should be a file."
done
if ! same_text refunds.txt "$EXPECTED/results"; then
  [ -s refunds.txt ] || fail "~/refunds.txt is empty. It should have the normal output of the job."
  [ "$(has 'nothing paid' refunds.txt)" = 0 ] || fail "~/refunds.txt contains error messages. It should have only the normal output."
  fail "~/refunds.txt should have the 6 lines of normal output from one run. It has $(has '' refunds.txt)."
fi
if ! same_text problems.txt "$EXPECTED/errors"; then
  [ -s problems.txt ] || fail "~/refunds.txt is right, but ~/problems.txt is empty. It should have the error messages."
  [ "$(has 'paid back' problems.txt)" = 0 ] || fail "~/problems.txt contains normal output. It should have only the error messages."
  fail "~/problems.txt should have the 3 error messages from one run. It has $(has '' problems.txt) lines."
fi

both="~/refunds.txt and ~/problems.txt are right."
[ -f night.log ] || fail "$both But ~/night.log is missing. Press Reset to get the earlier nights back."
before=$(< "$EXPECTED/night.log")
tonight=$(< "$EXPECTED/tonight")
log=$(< night.log)
[ "$log" = "$before"$'\n'"$tonight" ] && pass "The job can run alone now: results, problems and the full log are where people look for them."
[ "$log" = "$before" ] && fail "$both ~/night.log still ends with 16 October: tonight is missing."
[[ $log == "$before"* ]] || fail "$both But in ~/night.log the earlier nights are gone or changed. Press Reset to get them back."
added=${log#"$before"}
added=${added#$'\n'}
first=${added%%$'\n'*}
[ "$first" = "--- 17 October ---" ] || fail "$both In ~/night.log, tonight should start with the line --- 17 October ---. It starts with: ${first:-an empty line}"
[ "$added" != "$first" ] || fail "$both But in ~/night.log there is nothing below tonight's title. Everything the job prints belongs there."
[ "$(has 'October' night.log)" = 3 ] || fail "$both But ~/night.log has the title of 17 October more than once. Press Reset, or remove the lines you don't need."
errors=$(tail -n +10 night.log | grep -c 'nothing paid')
[ "$errors" != 0 ] || fail "$both But tonight's error messages are missing in ~/night.log."
[ "$errors" -ge 3 ] || fail "$both But ~/night.log has only $errors of tonight's 3 error messages."
[ "$(has '' night.log)" = 18 ] || fail "$both Tonight's part of ~/night.log should be the title and the 9 lines of one run. It has $(($(has '' night.log) - 8)) lines."
fail "$both In ~/night.log, tonight's lines aren't in the order of the screen: every message belongs where it happened."
