# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the pick-up code into the answer box first."
if [[ $given == *\"* ]]; then
  [[ $given == *K7*22*B* ]] && fail "That's the right place, but the quotes belong to JSON and not to the code. jq can leave them out."
fi
bare=${given//\"/}
case ${bare^^} in
  K7/22/B) pass "K7/22/B: Olga can collect her blanket until 19 February." ;;
  'K7\/22\/B') fail "Nearly: in JSON a / may be written as \\/. The code itself has no backslashes. jq prints it as it really is." ;;
  R7/22/B | 'R7\/22\/B') fail "$bare is the code for sending the parcel back. Olga wants to pick it up." ;;
  D1/19/A | 'D1\/19\/A') fail "$bare was the first try, when nobody was at home. Look into the part called pickup." ;;
  "753 21") fail "753 21 is Olga's postcode. Look into the part called pickup." ;;
  SH/04/12 | 'SH\/04\/12') fail "$bare belongs to the sender. Look into the part called pickup." ;;
  7315) fail "7315 is the number of the parcel. Look into the part called pickup." ;;
  NULL) fail "null means that there is no such name at this place. Look at the path again, name by name." ;;
esac
jq -e --arg code "$bare" 'any(.events[]; .code == $code)' /srv/parcels/7315.json > /dev/null &&
  fail "$bare was the code at a stop on the way. Look into the part called pickup, not into events."
fail "This isn't the pick-up code. It is the value of \"code\" inside \"pickup\"."
