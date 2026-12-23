# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  127) pass "Line 127 is the longest, with 102 characters." ;;
  102) fail "102 is how long the longest line is. Which line is it?" ;;
  121) fail "Very close. Do you count the empty lines too?" ;;
  38) fail "Line 38 has 99 characters and a lot of words, but another line has more characters." ;;
esac
length=$(awk -v n="$given" 'NR == n { print length }' "$LEARNER_HOME/descriptions.txt")
[ -n "$length" ] || fail "~/descriptions.txt has no line $given. It has 160 lines."
fail "Line $given has $length characters. Another line is longer."
