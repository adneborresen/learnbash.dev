# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
total=515
given=$(number_answer) || fail "$given"
case $((given - total)) in
  0) pass "$total orders in twelve files, and not one header among them." ;;
  12) fail "$given is every line of the twelve files. Their headers are not orders." ;;
  11) fail "Very close, but only one of the twelve headers has been left out." ;;
  23) fail "Too many. Look at what you are counting: there are titles and empty lines between the files." ;;
esac
[ "$given" -gt "$total" ] && fail "$given is too many. Do you count only the orders, and only the files that end in .csv?"
fail "$given is too few. Are all twelve files counted?"
