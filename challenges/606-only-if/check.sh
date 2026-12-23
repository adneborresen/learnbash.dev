# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged badges.txt || fail "~/badges.txt has changed. Press Reset to get it back; only ~/door.sh needs a change."
need_script door.sh executable

# 204 is not in the list, and it is the beginning of 2041, which is.
prepare='echo start > door-log.txt' run_script door.sh 204
log=$(<"$sandbox/door-log.txt")
[[ $out != *"Door open"* ]] || fail "The door opens for badge 204. That badge isn't in ~/badges.txt; only 2041 and 2043 begin with these digits."
[ "$log" = start ] || fail "The door stays closed for badge 204, which isn't in the list, but the log still gets a line for it."

prepare='echo start > door-log.txt' run_script door.sh 3318
log=$(<"$sandbox/door-log.txt")
if [[ $out != *"Door open."* ]]; then
  err=${err%%$'\n'*}
  fail "Badge 3318 is in ~/badges.txt, but the door stays closed for it.${err:+ Bash says: ${err#*door.sh: }}"
fi
[ "$log" != 3318 ] || fail "The door opens for badge 3318, but the earlier lines in ~/door-log.txt are gone. Add the number to them with >>, as the script did before."
[ "$log" = $'start\n3318' ] || fail "The door opens for badge 3318, but its number isn't added to ~/door-log.txt."
pass "The door only opens, and the log only gets a line, for badges on the list."
