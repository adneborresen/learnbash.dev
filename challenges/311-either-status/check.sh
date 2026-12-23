# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  19) pass "19 parcels to follow up: 13 are late and 6 are lost." ;;
  13) fail "13 parcels are late. The lost ones have to be counted too." ;;
  6) fail "6 parcels are lost. The late ones have to be counted too." ;;
  56 | 60) fail "$given includes lines where only the product matches, such as CHOCOLATE BOX. The status is at the end of the line." ;;
  42 | 33) fail "$given includes lines where only the product matches. Each of the two words needs its own \$." ;;
  0) fail "There are such parcels. Did the search have -E, capital letters, and no spaces around the |?" ;;
  31) fail "31 includes the returned parcels. Count only LATE and LOST." ;;
esac
fail "$given is not the number of lines with the status LATE or LOST. Read the lines your search finds."
