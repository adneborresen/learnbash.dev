# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged call-terminal.sh || fail "~/call-terminal.sh has changed. Press Reset to get it back; only ~/wake-terminal.sh needs a change."
need_script wake-terminal.sh executable

# The check brings a terminal of its own. It answers at the call whose number
# is in .wakes, counts the calls in .calls, and answers the 20th in any case,
# which ends a loop without a limit. A pause (sleep) between the calls takes no time.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='cat > .terminal <<"END"
#!/bin/sh
read -r n < ~/.calls
n=$((n + 1))
echo "$n" > ~/.calls
read -r wakes < ~/.wakes
[ "$n" -eq "$wakes" ] || [ "$n" -ge 20 ]
END
  chmod 755 .terminal; mv -f .terminal call-terminal.sh
  sleep() { :; }; export -f sleep
  for n in 2 5; do
    echo $n > .wakes; echo 0 > .calls
    ./wake-terminal.sh > .$n.out 2> .$n.err; echo $? > .$n.status; mv .calls .$n.calls
  done
  echo 99 > .wakes; echo 0 > .calls' seconds=20 run_script wake-terminal.sh

times() { if [ "$1" = 1 ]; then echo "once"; else echo "$1 times"; fi; }

answers() { # answers CALL: the results for a terminal that answers at this call
  local n=$1 made said complaint state
  made=$(<"$sandbox/.$n.calls") said=$(tail -n 1 "$sandbox/.$n.out") complaint=$(head -n 1 "$sandbox/.$n.err")
  state=$(<"$sandbox/.$n.status")
  complaint=${complaint:+  On the error output: ${complaint#*wake-terminal.sh: }}
  ((made >= n)) || fail "With a terminal that answers at call $n, the script gives up too early. It called $(times "$made").$complaint"
  ((made == n)) || fail "With a terminal that answers at call $n, the script called $(times "$made"). It should stop calling as soon as there is an answer."
  [ "$said" = "Answered at call $n." ] || fail "With a terminal that answers at call $n, the last line should be: Answered at call $n.  It is: ${said:-empty}$complaint"
  [ "$state" = 0 ] || fail "The terminal answered at call $n, but the script ended with exit status $state. It should be 0."
}
answers 2

made=$(<"$sandbox/.calls")
((made < 20)) || fail "With a terminal that never answers, the script goes on calling: 20 times, and no end in sight. It should give up after 5 calls."
answers 5
((made == 5)) || fail "With a terminal that never answers, the script called $(times "$made"). It should give up after 5 calls."
[[ $out != *"No answer"* ]] || fail "The message after 5 calls belongs on the error output, but it came out on the normal output."
[[ $out != *Answered* ]] || fail "The terminal never answered, but at the end the script prints: ${out##*$'\n'}"
[[ $err == *"No answer after 5 calls."* ]] || fail "After 5 calls without an answer, the error output should say: No answer after 5 calls.  It says: ${err:-nothing}"
[ "$status" = 1 ] || fail "After 5 calls without an answer, the exit status should be 1. It was $status."
pass "It calls until there is an answer, and it knows when to give up."
