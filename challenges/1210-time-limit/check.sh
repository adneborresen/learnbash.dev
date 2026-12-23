# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged ask-supplier.sh || fail "~/ask-supplier.sh has changed. Press Reset to get it back; only ~/delivery-times.sh needs a change."
need_script delivery-times.sh executable

# Two mornings in one run. On the first, everybody answers at once. On the second, lund hangs, rossi
# fails, okafor needs a second, and the hanging one notes when it was given more than 5 seconds.
# (Reading from a pipe that nobody writes to is a pause without starting a process.)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkfifo .pause
cat > ask-supplier.sh <<"END"
#!/bin/bash
echo "$1" >> ~/.asked
if [ -e ~/.trouble ]; then
  case $1 in
    lund) read -r -t 5 <> ~/.pause; echo > ~/.too-long; exit 0 ;;
    rossi) exit 9 ;;
    okafor) read -r -t 1 <> ~/.pause ;;
  esac
fi
echo "$1: 4 days"
END
  ./delivery-times.sh > .good.out 2> .good.err; echo $? > .good.status
  rm .asked; echo > .trouble' seconds=20 run_script delivery-times.sh

good=$(<"$sandbox/.good.out") good_status=$(<"$sandbox/.good.status") good_err=$(head -n 1 "$sandbox/.good.err")
asked=" $(tr '\n' ' ' < "$sandbox/.asked" 2> /dev/null)"
if [ "$good" != $'lund: 4 days\nrossi: 4 days\ntanaka: 4 days\nokafor: 4 days' ]; then
  fail "On a morning when all four suppliers answer at once, the script should print their four answers and nothing else. It printed: ${good//$'\n'/ / }${good_err:+  Bash says: ${good_err#*delivery-times.sh: }}"
fi
[ ! -e "$sandbox/.too-long" ] || fail "A supplier that never answers still gets more than 5 seconds. After 3 seconds, the script should give up on it."
for supplier in lund rossi tanaka okafor; do
  [[ $asked == *" $supplier "* ]] || fail "When lund doesn't answer and rossi fails, $supplier isn't asked any more. All four should get their turn."
done
[[ $out == *"okafor: 4 days"* ]] || fail "A supplier that needs a second for its answer should still be heard, but its answer is missing. Is the limit shorter than 3 seconds?"
all=$out$'\n'$err
[[ $all == *"lund: no answer"* ]] || fail "The script gives up on a supplier that takes too long. But it should also say so: lund: no answer  It printed: ${out//$'\n'/ / }"
[[ $all != *"lund: failed"* ]] || fail "A supplier that takes too long is reported twice, as \"no answer\" and as \"failed\"."
[[ $all != *"rossi: no answer"* ]] || fail "A supplier that fails at once with status 9 is reported as \"no answer\". That is only for those that take too long."
[[ $all == *"rossi: failed"* ]] || fail "When asking fails with status 9, the script should say: rossi: failed  It printed: ${out//$'\n'/ / }"
[[ $out == *"tanaka: 4 days"* ]] || fail "The answer of tanaka is missing, after lund took too long and rossi failed."
[ "$good_status" = 0 ] || fail "When all suppliers have answered, the script should end with status 0. It ended with $good_status."
[ "$status" != 0 ] || fail "One supplier took too long, and one failed. But the script ends with status 0, as if all had answered."
[ "$status" = 1 ] || fail "When a supplier hasn't answered, the script should end with status 1. It ended with $status."
pass "Nobody can hold up the others any more, and you hear about it when somebody tries."
