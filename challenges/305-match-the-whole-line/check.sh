# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged helpdesk.txt || fail "~/helpdesk.txt has changed. Press Reset to get it back, and save the results in new files."

# check_result FILE WHAT_THE_LINES_DO
check_result() {
  local file=$LEARNER_HOME/$1 wanted=$EXPECTED/$1 other found total
  [ -e "$file" ] || fail "There is no ~/$1 yet."
  [ -f "$file" ] || fail "~/$1 should be a file."
  [ -s "$file" ] || fail "~/$1 is empty: no line matched the search."
  same_text "$file" "$wanted" && return
  other=$(grep -vxFf "$wanted" "$file" | head -n 1)
  if [ -n "$other" ]; then
    grep -qxFe "$other" "$LEARNER_HOME/helpdesk.txt" || fail "~/$1 should have complete lines of ~/helpdesk.txt. This one is different: $other"
    fail "~/$1 has a line that doesn't $2: $other"
  fi
  total=$(grep -c . "$wanted") found=$(sort -u "$file" | grep -c .)
  [ "$found" = "$total" ] || fail "~/$1 has $found of the $total lines that $2."
  fail "~/$1 should have each line once, in the order of the log, and no empty lines."
}
check_result returns.txt "start with RETURN"
check_result open.txt "end with OPEN"
pass "9 returns and 8 open cases, whatever the customers wrote in between."
