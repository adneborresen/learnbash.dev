# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
status=$LEARNER_HOME/status.txt
unchanged version.txt orders.txt || fail "version.txt or orders.txt changed. Press Reset, then write only to ~/status.txt."
[ -f "$status" ] || fail "There is no ~/status.txt yet."
[ -s "$status" ] || fail "~/status.txt is empty."
line=$(cat "$status")
want="Version 4.12.7: 17 of 96 orders open"
[ "$line" = "$want" ] && pass "The next team knows: $want."

[[ $line =~ [0-9]{5}" "[A-Z][a-z]+" "(open|sent) ]] && fail "The orders themselves got into ~/status.txt instead of their number. Let wc -l count them."
# shellcheck disable=SC2016 # looking for the literal text
case $line in
  *'$('* | *'`'* | *'$'*) fail "~/status.txt contains the command itself, not its result: single quotes switch \$( ) off. Use double quotes." ;;
  *orders.txt*wc* | *wc*orders.txt* | *'cat '*) fail "~/status.txt contains the text of a command, not its result. Bash only runs it inside \$( )." ;;
  *orders.txt*) fail "A file name got into the line. wc -l FILE prints the name too; wc -l < FILE prints only the number." ;;
  *$'\n'*) fail "~/status.txt has $(wc -l < "$status") lines. It should have just one; > replaces what an earlier attempt wrote." ;;
esac
# The form is right: say which of the three isn't.
if [[ $line =~ ^"Version "(.*)": "([0-9]+)" of "([0-9]+)" orders open"$ ]]; then
  version=${BASH_REMATCH[1]} open=${BASH_REMATCH[2]} all=${BASH_REMATCH[3]}
  [ -n "$version" ] || fail "The version is missing: nothing was put between \"Version\" and the colon. Use the output of cat ~/version.txt there."
  [ "$version" = 4.12.7 ] || fail "~/version.txt says 4.12.7, but the line says: $version"
  [ "$open" = 17 ] || fail "The line says $open orders are open. That isn't the number of lines with the word open in ~/orders.txt."
  fail "The line says there are $all orders. That isn't the number of all lines in ~/orders.txt."
fi
fail "The form should be: Version V: N of M orders open  ~/status.txt says: ${line:0:100}"
