# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged read-till || fail "~/read-till has changed. Press Reset to get it back; only ~/sales.sh needs a change."
need_script sales.sh executable

# Three tills: 7 works, 8 breaks off, 9 doesn't answer at all.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='cat > read-till <<"END"
#!/bin/bash
case $1 in
  7) printf "%s\n" "9.00 ladle" "100.00 stool" "12.50 vase" ;;
  8) printf "%s\n" "3.00 sponge" "20.00 pan"; echo "read-till: connection lost" >&2; exit 5 ;;
  *) echo "read-till: no answer" >&2; exit 1 ;;
esac
END
  for n in 8 9; do ./sales.sh $n > $n.out 2> $n.err; echo $? > $n.status; done' seconds=15 run_script sales.sh 7
good=$out good_status=$status good_err=${err%%$'\n'*}

for till in 8 9; do
  [ "$till" = 8 ] && story="The check's till 8 breaks off in the middle" || story="The check's till 9 doesn't answer at all"
  said=$(<"$sandbox/$till.out") err=$(<"$sandbox/$till.err") status=$(<"$sandbox/$till.status")
  [[ $said != *complete* ]] || fail "$story: read-till says so with its exit status, but the script still prints: ${said%%$'\n'*}"
  [ "$status" != 0 ] || fail "$story: the script doesn't call it complete any more, but it ends with status 0, which means success."
  [[ $said != *"something is missing"* ]] || fail "$story: the script says that something is missing, but on the normal output. It belongs on the error output."
  [[ $err == *"something is missing"* ]] || fail "$story: the script should say on the error output: Till $till: something is missing.  It ended with status $status before it could."
done

[ "$good_status" = 0 ] || fail "The check's till 7 works: the script should end with status 0. It ended with $good_status.${good_err:+ On the error output: ${good_err#*sales.sh: }}"
[ "$good" = "Till 7: complete." ] || fail "The check's till 7 works: the script should print Till 7: complete.  It printed: ${good:-nothing}"
[ "$(<"$sandbox/sales-7.txt")" = $'100.00 stool\n12.50 vase\n9.00 ladle' ] || fail "The check's till 7 works: ~/sales-7.txt should hold all its sales, highest first. It holds something else."
pass "Only a till that was read to the end is called complete."
