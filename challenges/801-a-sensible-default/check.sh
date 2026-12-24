# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script reserve.sh executable

# One run for all calls: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='call() { ./reserve.sh "$@" 2>&1; echo @; }
  call bench 4 10; call bench; call bench 4; call bench "" 10; call bench "" ""' \
  seconds=20 run_script reserve.sh "big blue vase" 2
says=$out$'\n'${err:+$err$'\n'}
try() { # try CALL EXPECTED [NOTE]
  local said=${says%%@*}
  said=${said%$'\n'} says=${says#*@$'\n'}
  [ "$said" != "$2" ] || return 0
  [ "${said%%$'\n'*}" != "$2" ] || fail "The first line of $1 is right, but it should be the only one. After it comes: ${said#*$'\n'}"
  fail "$1 should print: $2  It printed: ${said:-nothing}${3:+  $3}"
}
try './reserve.sh bench 4 10' "Reserved: 4 x bench, for 10 days" "Numbers that are given come before the defaults."
try './reserve.sh bench' "Reserved: 1 x bench, for 7 days"
try './reserve.sh bench 4' "Reserved: 4 x bench, for 7 days"
try './reserve.sh bench "" 10' "Reserved: 1 x bench, for 10 days" "An empty word should count as left out."
try './reserve.sh bench "" ""' "Reserved: 1 x bench, for 7 days" "An empty word should count as left out."
try './reserve.sh "big blue vase" 2' "Reserved: 2 x big blue vase, for 7 days"
pass "One piece for seven days, unless Hana says otherwise."
