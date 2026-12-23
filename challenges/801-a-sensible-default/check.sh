# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script label.sh executable

# One run for all calls: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='call() { ./label.sh "$@" 2>&1; echo @; }
  call 2093 4 cellar; call 2093; call 2093 4; call 2093 "" cellar; call 2093 "" ""' \
  seconds=8 run_script label.sh 2093 2 "old stock room"
says=$out$'\n'${err:+$err$'\n'}
try() { # try CALL EXPECTED [NOTE]
  local said=${says%%@*}
  said=${said%$'\n'} says=${says#*@$'\n'}
  [ "$said" = "$2" ] || fail "$1 should print: $2  It printed: ${said:-nothing}${3:+  $3}"
}
try './label.sh 2093 4 cellar' "Order 2093: copies 4, printer cellar" "Words that are given come before the defaults."
try './label.sh 2093' "Order 2093: copies 1, printer packing-table"
try './label.sh 2093 4' "Order 2093: copies 4, printer packing-table"
try './label.sh 2093 "" cellar' "Order 2093: copies 1, printer cellar" "An empty word should count as left out."
try './label.sh 2093 "" ""' "Order 2093: copies 1, printer packing-table" "An empty word should count as left out."
try './label.sh 2093 2 "old stock room"' "Order 2093: copies 2, printer old stock room"
pass "One label at the packing table, unless Ingrid says otherwise."
