# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
[[ $(answer_trimmed) != 955[.,]* ]] || fail "That is one hour short of a whole number of days. Does every day have 24 hours here?"
given=$(number_answer) || fail "$given"
case $given in
  956) pass "956 days, with the leap day and in spite of summer time." ;;
  955) fail "One day too few. Does it count 29 February 2024? And does every day have 24 hours here?" ;;
  957) fail "One day too many. From 1 January to 3 January it is 2 days, not 3." ;;
esac
fail "$given isn't the number of days from 17 November 2023 to 30 June 2026."
