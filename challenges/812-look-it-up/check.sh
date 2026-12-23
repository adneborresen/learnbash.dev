# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script dial.sh executable

# One run for all countries: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for c in Norway Kenya Japan Peru "New Zealand" "South Africa"; do ./dial.sh "$c" 2>&1; echo @; done' \
  seconds=20 run_script dial.sh "Costa Rica"
says=$out$'\n'
for test in Norway:47 Kenya:254 Japan:81 Peru:51 "New Zealand:64" "South Africa:27"; do
  country=${test%:*} code=${test#*:}
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'}
  [ "$said" != "+$code" ] || continue
  call="./dial.sh $country"
  [[ $country != *" "* ]] || call="./dial.sh \"$country\""
  [ "${said%%$'\n'*}" != "+$code" ] ||
    fail "The first line of $call is right, but it should be the only one. After it comes: ${said#*$'\n'}"
  fail "$call should print: +$code  It printed: ${said:-nothing}"
done
says=${says%$'\n'}
[ -z "$says" ] || fail "Costa Rica isn't in the table, so ./dial.sh \"Costa Rica\" should print nothing on the normal output. It printed: $says"
[ "$err" = "No code for Costa Rica" ] || fail "The six countries are right. For ./dial.sh \"Costa Rica\", the error output should say: No code for Costa Rica  It says: ${err:-nothing}"
[ "$status" = 1 ] || fail "The message for Costa Rica is right, but the exit status is $status. It should be 1."
pass "Every country has its own code, and Atlantis has none."
