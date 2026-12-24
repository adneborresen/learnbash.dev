# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  45) pass "45 seconds: that is what worked last time, and now somebody has written it down." ;;
  1) fail "A pause of 1 second was for the test group. Look for the command with customers.txt." ;;
  30) fail "30 seconds was the spring sale of 2026. Look for the one of 2027." ;;
  20) fail "20 seconds was the winter sale. Look for the command with \"Spring sale 2027\"." ;;
  5) fail "5 seconds was a test about the opening hours. Look for the command with \"Spring sale 2027\"." ;;
esac
fail "No newsletter was sent with a pause of $given. Look for the command with \"Spring sale 2027\" and customers.txt."
