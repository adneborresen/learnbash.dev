# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged routine.txt orders.txt || fail "~/routine.txt or ~/orders.txt has changed. Press Reset to get them back; your script goes into a new file, ~/evening.sh."
[ -f "$LEARNER_HOME/evening.sh" ] && grep -qx 'Still waiting:' "$LEARNER_HOME/evening.sh" &&
  fail "~/evening.sh contains what the commands print. It should contain the commands themselves."
need_script evening.sh executable

run_script evening.sh
case $err in *"cannot execute"*)
  fail "./evening.sh doesn't start: its first line names a program that doesn't exist. It should be exactly #!/bin/bash" ;;
esac
first=$(head -n 1 "$LEARNER_HOME/evening.sh")
[[ $first == *bash* ]] || fail "The first line of ~/evening.sh starts another program than Bash: $first  It should be #!/bin/bash"
want=$'Still waiting:\n3\nFirst in line:\n4402 Haddad    1 teapot         waiting'
if [ "$out" != "$want" ]; then
  [ -n "$out" ] || fail "./evening.sh starts, but prints nothing. Are the four commands from ~/routine.txt in it?"
  lines=$(grep -c '' <<<"$out")
  [ "$lines" = 4 ] || fail "The four commands print 4 lines together, but ./evening.sh prints $lines. Compare it with: cat ~/routine.txt"
  fail "./evening.sh prints 4 lines, but not the same ones as the commands in ~/routine.txt, in the same order."
fi

# Another evening: the script must look at the orders, not repeat today's text.
prepare='printf "4501 Banda 1 mug waiting\n4502 Yilmaz 2 cups packed\n" > orders.txt' run_script evening.sh
[ "$out" = $'Still waiting:\n1\nFirst in line:\n4501 Banda 1 mug waiting' ] ||
  fail "It's right for today's orders, but with other orders in ~/orders.txt it isn't. Use the commands from ~/routine.txt, not their results."
pass "Four commands, now one: ./evening.sh does the whole routine."
