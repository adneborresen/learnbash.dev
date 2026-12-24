# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script refund.sh executable

# One run for five calls: with 0, 1, 2 and 4 arguments, and then with 3.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='echo start > refunds.txt
  try() { local n=$#; ./refund.sh "$@" > $n.out 2> $n.err; echo $? > $n.status; }
  try; try 1041; try 1041 12.50; try 1041 12.50 broken handle
  cp refunds.txt before.txt' seconds=15 run_script refund.sh 1041 12.50 "broken  handle"

good=$out good_status=$status complaint=${err%%$'\n'*}
for n in 0 1 2 4; do
  calls=("./refund.sh without arguments" "./refund.sh 1041" "./refund.sh 1041 12.50" "" "./refund.sh 1041 12.50 broken handle, which are four arguments,")
  call=${calls[n]}
  out=$(<"$sandbox/$n.out") err=$(<"$sandbox/$n.err") status=$(<"$sandbox/$n.status")
  [[ $out != *noted* ]] || fail "$call still notes a refund. It should only show how the script is used."
  if [[ $err != *[Uu]sage:*"refund.sh ORDER AMOUNT REASON"* ]]; then
    [[ $out != *[Uu]sage:* ]] || fail "$call shows how the script is used, but on the normal output. It belongs on the error output."
    err=${err%%$'\n'*}
    fail "$call should print on the error output: Usage: ./refund.sh ORDER AMOUNT REASON  It printed: ${err:-nothing}"
  fi
  [ -z "$out" ] || fail "$call shows how the script is used, but then it goes on. It printed: ${out%%$'\n'*}"
  [ "$status" = 2 ] || fail "$call shows how the script is used, but it ends with status $status. By custom it is 2 for \"you called me the wrong way\"."
done
[ "$(<"$sandbox/before.txt")" = start ] || fail "The script explains itself, but ~/refunds.txt still gets a line from a wrong call."

if [ "$(<"$sandbox/refunds.txt")" != $'start\n1041 | 12.50 | broken  handle' ]; then
  line=$(tail -n +2 "$sandbox/refunds.txt")
  fail "./refund.sh 1041 12.50 \"broken  handle\" should add the line 1041 | 12.50 | broken  handle  It added: ${line:-nothing}${complaint:+  Bash says: ${complaint#*refund.sh: }}"
fi
if [ "$good" != "Refund noted: 12.50 EUR for order 1041" ] || [ "$good_status" != 0 ]; then
  fail "With three arguments, the script should print Refund noted: 12.50 EUR for order 1041 and end with 0. It printed: ${good:-nothing}  It ended with $good_status."
fi
pass "Three arguments, one refund. Anything else, and the script explains itself."
