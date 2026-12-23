# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
year=$LEARNER_HOME/accounts/2027
[ -d "$year" ] || fail "~/accounts/2027 is gone. Make it again with mkdir, then put the months in it."
cd "$year" || exit 1
shopt -s nullglob dotglob

declare -A wanted=()
months=0 inner=0
for month in {01..12}; do
  wanted[$month]=1
  [ -d "$month" ] && months=$((months + 1))
  for kind in invoices receipts; do [ -d "$month/$kind" ] && inner=$((inner + 1)); done
done

space="There is a space inside the braces, so Bash didn't see a list."
strange=()
for name in *; do [ -n "${wanted[$name]-}" ] || strange+=("$name"); done
if ((${#strange[@]} > 0)); then
  case ${strange[0]} in
    '{'*'}') fail "~/accounts/2027 has a folder named ${strange[0]}  Bash took the braces as part of the name. Leave out any quotes, and write two dots between the numbers." ;;
    '{'* | *'}') fail "~/accounts/2027 has a folder named ${strange[0]}  $space" ;;
    [0-9]) fail "There is a folder ${strange[0]} in ~/accounts/2027, but the accountant wants two digits: 0${strange[0]}" ;;
    invoices | receipts) fail "There is a folder ${strange[0]} directly in ~/accounts/2027. Those two belong inside every month." ;;
  esac
  fail "~/accounts/2027 has something that doesn't belong there: ${strange[0]}"
fi
if ((months == 0)); then
  [ -d "$LEARNER_HOME/01" ] && fail "The month folders are in your home folder. They belong in ~/accounts/2027."
  [ -d "$LEARNER_HOME/accounts/01" ] && fail "The month folders are in ~/accounts. They belong one folder further down, in ~/accounts/2027."
  fail "~/accounts/2027 is still empty."
fi
((months == 2)) && [ -d 01 ] && [ -d 12 ] && fail "Only the folders 01 and 12 are there. A comma lists single words; two dots mean all the numbers in between."
((months == 12)) || fail "$months of 12 month folders are there."
for month in {01..12}; do
  for name in "$month"/*; do
    case $name in
      */invoices | */receipts) ;;
      */'{'* | *'}') fail "The month folder $month has a folder named ${name#*/}  $space" ;;
      *) fail "The month folder $month has something that doesn't belong there: ${name#*/}" ;;
    esac
  done
done
((inner > 0)) || fail "All 12 months are there. They still need the folders invoices and receipts inside."
((inner == 24)) || fail "All 12 months are there, but only $inner of the 24 folders inside them."
pass "12 months with 2 folders in each: the whole year is ready."
