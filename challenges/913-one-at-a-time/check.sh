# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged import-stock || fail "~/import-stock has changed. Press Reset to get it back; only ~/update-stock.sh needs a change."
need_script update-stock.sh executable

# An import that needs no time. While it runs, it presses the button itself,
# or (MODE=crash) everything is killed at once, as when the power fails.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -f stock.log; cat > import-stock <<"END"
#!/bin/bash
echo run >> ~/runs.txt
case $MODE in
  twice)
    # (A clean environment: somebody else presses it, in another terminal.)
    env -i HOME="$HOME" PATH="$PATH" MODE=alone timeout 5 ~/update-stock.sh > ~/second.out 2> ~/second.err
    echo "$? $(wc -l < ~/runs.txt)" > ~/second.result
    ;;
  crash) kill -KILL 0 ;;
esac
END
  export MODE=twice; ./update-stock.sh > first.out 2> first.err; echo "$?" > first.status
  export MODE=alone; ./update-stock.sh > again.out 2> again.err; echo "$? $(wc -l < runs.txt)" > again.result
  export MODE=crash; setsid -w ./update-stock.sh > /dev/null 2>&1
  export MODE=alone; echo "$(wc -l < runs.txt)" > before.txt' seconds=20 run_script update-stock.sh
last_status=$status

[ -f "$sandbox/second.result" ] || {
  read -r err < "$sandbox/first.err" || true
  fail "./update-stock.sh doesn't start ~/import-stock any more.${err:+ Bash says: ${err#*update-stock.sh: }}"
}
read -r status runs < "$sandbox/second.result"
[ "$status" != 124 ] || fail "While one import is running, a second press waits until it is over. Then it would import the same delivery again. It should give up at once."
[ "$runs" = 1 ] || fail "While one import is running, a second press starts another one. The delivery is booked twice."
[ "$status" != 0 ] || fail "While one import is running, a second press doesn't start another. But it ends with status 0, as if it had done its work."
[ -s "$sandbox/second.err" ] || fail "While one import is running, a second press is turned away, but without a word. Say something on the error output, so that people know why nothing happens."

read -r status runs < "$sandbox/again.result"
[ "$runs" = 2 ] || fail "A second press at the same time is turned away. But when the first import is over, the button doesn't work any more."
read -r first < "$sandbox/first.status"
if [ "$first" != 0 ] || [ "$status" != 0 ]; then
  fail "The import itself worked, but ./update-stock.sh ended with a status other than 0."
fi
[ ! -s "$sandbox/again.err" ] || fail "Nobody else is importing, but the script still says: $(head -n 1 "$sandbox/again.err")"

read -r before < "$sandbox/before.txt"
runs=$(wc -l < "$sandbox/runs.txt")
if [ "$runs" -le "$before" ] || [ "$last_status" != 0 ]; then
  fail "The machine loses power during an import. Afterwards the button is dead: the script believes that the old import is still running. Something it left behind has to be removed by hand."
fi
pass "One import at a time, and the lock goes away by itself, even after a crash."
