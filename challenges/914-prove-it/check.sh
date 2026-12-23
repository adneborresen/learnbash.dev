# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script test-discount.sh executable
need_script discount.sh

# One run for six versions of discount.sh: a right one, four with a mistake
# at one of the limits, and the learner's own.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='own=$(<discount.sh)
  version() { printf "discount() {\n  if (( \$1 >= %s )); then echo 10; elif (( \$1 >= %s )); then echo 5; else echo 0; fi\n}\n" "$2" "$3" > discount.sh
    ./test-discount.sh > $1.out 2> $1.err; echo $? > $1.status; }
  version right 50 10; version ten 50 11; version nine 50 9; version fortynine 49 10; version fifty 51 10
  printf "%s\n" "$own" "discount \$1" > ask.sh
  { bash ask.sh 9; bash ask.sh 10; bash ask.sh 49; bash ask.sh 50; bash ask.sh 51; } > own.txt 2>&1
  printf "%s\n" "$own" > discount.sh' seconds=20 run_script test-discount.sh
own_status=$status own_out=$out own_err=${err%%$'\n'*}

# load NAME: what the test said about that version.
load() {
  out=$(<"$sandbox/$1.out") err=$(<"$sandbox/$1.err") status=$(<"$sandbox/$1.status")
  err=${err%%$'\n'*}
}

load right
said=${out//$'\n'/ / }
if [ "$status" != 0 ] || [[ $out != *"All tests passed"* ]]; then
  fail "With a discount.sh that is right, your test should print All tests passed and end with 0. It ended with $status and printed: ${said:-nothing}${err:+  On the error output: ${err#*test-discount.sh: }}"
fi

caught=0
for version in ten:"10 pieces give 0 percent" fortynine:"49 pieces give 10 percent" nine:"9 pieces give 5 percent" fifty:"50 pieces give 5 percent"; do
  load "${version%%:*}"
  if [ "$status" = 0 ] || [[ $out == *"All tests passed"* ]]; then
    missed=${missed:-${version#*:}}
    [[ $out == *"All tests passed"* ]] || silent=yes
  else
    caught=$((caught + 1))
    [ -n "$err" ] || mute=yes
  fi
done
if ((caught < 4)); then
  [ -z "${silent-}" ] || fail "The check gives your test a broken discount.sh, where $missed. The test doesn't say that all is well, but it ends with status 0."
  [ "$caught" != 0 ] || fail "The check gives your test a broken discount.sh, where $missed. The test still says All tests passed. Does it compare every answer with the table, and does it ask about the numbers at the limits?"
  fail "The check tries your test on 4 versions of discount.sh with a mistake. It finds $caught of them, but not the one where $missed."
fi
[ -z "${mute-}" ] || fail "Your test finds the mistakes, but doesn't say what is wrong. Print the quantity and what came out on the error output."

if [ "$(<"$sandbox/own.txt")" != $'0\n5\n5\n10\n10' ]; then
  fail "Your test finds every mistake. The last step: there is one in ~/discount.sh itself.${own_err:+ Your test says: $own_err}"
fi
if [ "$own_status" != 0 ] || [[ $own_out != *"All tests passed"* ]]; then
  fail "~/discount.sh gives the right discounts now, but your test doesn't pass it.${own_err:+ It says: $own_err}"
fi
pass "Your test finds every mistake the check could think of, and the discount is right."
