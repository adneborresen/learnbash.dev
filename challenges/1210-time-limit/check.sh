# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged ask-supplier.sh || fail "~/ask-supplier.sh has changed. Press Reset to get it back; only ~/delivery-times.sh needs a change."
need_script delivery-times.sh executable

# Two mornings in one run. On the first, lund hangs, rossi fails, and okafor needs a second. The hanging
# one notes when it was given more than 4 seconds. On the second morning, everybody answers at once.
# (Reading from a pipe that nobody writes to is a pause without starting a process. sh starts faster.)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkfifo .pause
cat > ask-supplier.sh <<"END"
#!/bin/sh
echo "$1" >> ~/.asked
if [ ! -e ~/.good ]; then
  case $1 in
    lund) read -r -t 4.3 <> ~/.pause; echo > ~/.too-long; exit 0 ;;
    rossi) exit 9 ;;
    okafor) read -r -t 1 <> ~/.pause ;;
  esac
fi
echo "$1: 4 days"
END
  ./delivery-times.sh > .bad.out 2> .bad.err; echo $? > .bad.status
  mv .asked .bad.asked 2> /dev/null; echo > .good
  if [ -e .too-long ]; then echo exit > delivery-times.sh; fi' seconds=25 run_script delivery-times.sh

[ ! -e "$sandbox/.too-long" ] || fail "A supplier that never answers still gets more than 4 seconds. After 3 seconds, the script should give up on it."
err=${err%%$'\n'*}
[ -e "$sandbox/.asked" ] || [ -e "$sandbox/.bad.asked" ] || fail "The script doesn't ask anybody any more. It should run ~/ask-supplier.sh for each of the four suppliers.${err:+  Bash says: ${err#*delivery-times.sh: }}"
# (In any order: a script may ask all of them at the same time.)
if [ "$(sort <<< "$out")" != $'lund: 4 days\nokafor: 4 days\nrossi: 4 days\ntanaka: 4 days' ]; then
  fail "On a morning when all four suppliers answer at once, the script should print their four answers and nothing else. It printed: ${out//$'\n'/ / }${err:+  Bash says: ${err#*delivery-times.sh: }}"
fi
good_status=$status
out=$(<"$sandbox/.bad.out") err=$(<"$sandbox/.bad.err") status=$(<"$sandbox/.bad.status")
asked=" $(tr '\n' ' ' < "$sandbox/.bad.asked" 2> /dev/null)"
for supplier in lund rossi tanaka okafor; do
  [[ $asked == *" $supplier "* ]] || fail "When a supplier takes too long or fails, $supplier isn't asked any more. All four should get their turn."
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
