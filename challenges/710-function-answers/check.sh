# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged freight.txt || fail "~/freight.txt has changed. Press Reset to get it back; only ~/freight.sh needs a change."
need_script freight.sh executable

# One run for all countries; each output ends with a line "@". In the end the
# functions are tried out on their own: output and exit status. (An "exit" at the
# end of the script doesn't count there.)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for c in Japan France Portugal; do ./freight.sh "$c" 2>&1; echo @; done
  (
    exit() { :; }; . ./freight.sh France > /dev/null 2>&1; unset -f exit
    s=$(price_to Norway 2>&1); echo "${s#bash: line *: }"
    s=$(needs_customs Norway 2>&1); echo "$?${s:+ and prints $s}"
    s=$(needs_customs Spain 2>&1); echo "$?${s:+ and prints $s}"
  ) > .functions 2>&1' seconds=20 run_script freight.sh "New Zealand"
rest=$out$'\n@\n'

next() { # next COUNTRY PRICE [customs]: compares the next output with the right one
  local said=${rest%%$'@\n'*} price="A pallet to $1 costs $2 EUR." papers="Add the customs papers." want shown tried="./freight.sh $1"
  rest=${rest#*$'@\n'} said=${said%$'\n'}
  want=$price${3:+$'\n'$papers}
  shown=${said//$'\n'/ | }
  [[ $1 != *" "* ]] || tried="./freight.sh \"$1\""
  [ "$said" != "$want" ] || return 0
  [[ $said == *"$price"* ]] || fail "$tried should say: $price  It says: ${shown:-nothing}"
  [[ $'\n'$said$'\n' != *$'\n'yes$'\n'* && $'\n'$said$'\n' != *$'\n'no$'\n'* ]] || fail "For $1, the price is right. But the word \"yes\" or \"no\" is still on the screen: $shown"
  if [ "${3-}" ]; then
    [[ $said == *"$papers"* ]] || fail "$1 needs customs papers, but $tried only says: ${shown:-nothing}"
  else
    [[ $said != *"$papers"* ]] || fail "$1 needs no customs papers, but $tried says: $shown"
  fi
  fail "$tried should print $([ "${3-}" ] && echo two lines || echo one line): ${want//$'\n'/ | }  It prints: $shown"
}
next Japan 640 customs
next France 120
next Portugal 256
next "New Zealand" 985 customs

mapfile -t answers < "$sandbox/.functions"
[ "${answers[0]-}" = 210 ] || fail "The script is right for every country. But price_to Norway, used on its own, should print 210. It prints: ${answers[0]:-nothing}"
[ "${answers[1]-}" = 0 ] || fail "The script is right for every country. But needs_customs Norway, used on its own, should only end with exit status 0 (yes). It ends with ${answers[1]:-nothing}"
[ "${answers[2]-}" = 1 ] || fail "The script is right for every country. But needs_customs Spain, used on its own, should only end with exit status 1 (no). It ends with ${answers[2]:-nothing}"
pass "Prices as text, yes or no as a status: both answers arrive."
