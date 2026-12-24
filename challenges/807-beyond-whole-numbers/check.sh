# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script unit-price.sh executable

# One run for all prices: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='call() { ./unit-price.sh "$@" 2>&1; echo @; }
  call 28.80 12; call 18 4; call 200 3; call 4.50 12' seconds=20 run_script unit-price.sh 49.90 6
says=$out$'\n'${err:+$err$'\n'}
try() { # try ARGUMENTS CUT_OFF ROUNDED
  local said=${says%%@*} price
  said=${said%$'\n'} says=${says#*@$'\n'} price=${said% EUR each}
  [ "$price" != "$said" ] || price=""
  case ${price/#./0.} in
    "$2" | "$3") return ;;
    "${2%.*}") fail "./unit-price.sh $1 says $said. The cents are missing: it should be $2." ;;
    "${2%?}") fail "./unit-price.sh $1 says $said. It should show two decimals: $2 EUR each" ;;
  esac
  [ "${said#"$2 EUR each"$'\n'}" = "$said" ] ||
    fail "The first line of ./unit-price.sh $1 is right, but it should be the only one. After it comes: ${said#*$'\n'}"
  fail "./unit-price.sh $1 should print: $2 EUR each  It printed: ${said:-nothing}"
}
try "28.80 12" 2.40 2.40
try "18 4" 4.50 4.50
try "200 3" 66.66 66.67
try "4.50 12" 0.37 0.38
try "49.90 6" 8.31 8.32
pass "Euros and cents: the shelf labels are right."
