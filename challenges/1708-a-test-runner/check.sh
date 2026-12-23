# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script run-tests.sh executable

# One run for all calls, with test files of the check's own.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p .t; cat > "stock tests.sh" <<"END"
test_price=5
# test_not_written_yet() {
prepare_test_data() {
  echo mug
}
here=$PWD
test_first_gives_up() {
  echo "No stock file" >&2
  exit 4
}
test_changes_everything() {
  test_price=99
  PATH=/nowhere
  echo "price is $test_price"
  echo "careful" >&2
  cd /
}
test_price_is_still_5() {
  echo "price $test_price in $PWD"
  [ "$test_price" = 5 ] && [ "$PWD" = "$here" ]
}
test_is_wrong() {
  echo "expected   0"
  echo "but got 3"
  return 3
}
test_reads_its_input() {
  local line
  read -r line
  [ -z "$line" ]
}
test_last_one() {
  [ "$(prepare_test_data)" = mug ]
}
END
  cat > prices.sh <<"END"
test_a() {
  true
}
test_b2() {
  [ 1 = 1 ]
}
END
  echo "helper() { true; }" > no-tests.sh
  n=0
  try() { ./run-tests.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status; n=$((n + 1)); }
  try prices.sh "stock tests.sh"; try prices.sh; try nothing-here.sh; try no-tests.sh' seconds=20 run_script run-tests.sh

last_out=$out last_err=$err last_status=$status
load() { # load N: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  complaint=${err%%$'\n'*}
  complaint=${complaint:+  On the error output: ${complaint#*run-tests.sh: }}
}
prints() { [[ $'\n'$out$'\n' == *$'\n'"$1"$'\n'* ]]; } # prints LINES: they are in the output, together

load 0
total=$'\n'"$out"
total=${total##*$'\n'}
if prints "ok: test_b2" && [[ $out != *test_changes_everything* && $out != *test_last_one* ]]; then
  # The second file is missing, or a test has ended the runner.
  [[ $total != Tests:* ]] || fail "./run-tests.sh was called with two files, and one has a space in its name. The tests of the first file were run, those of the second weren't.$complaint"
  fail "The first test in the second file ends with \"exit 4\", and after that no other test is run. An exit in a test should only end that test. The last line of the output is: $total$complaint"
fi
for name in test_a test_b2 test_changes_everything test_price_is_still_5 test_reads_its_input test_last_one; do
  prints "ok: $name" && continue
  if prints "FAILED: $name"; then
    case $name in
      test_price_is_still_5) fail "The test before this one changes a variable and the folder, and now test_price_is_still_5 fails. Each test should start as if it were the only one." ;;
      test_reads_its_input) fail "The test test_reads_its_input reads one line of input. There is no input, but it gets something. Is it the list of the other tests?" ;;
      *) fail "$name should pass, because the function ends with status 0. The script says: FAILED: $name$complaint" ;;
    esac
  fi
  fail "The output should have the line: ok: $name  It isn't there. The last line is: ${total:-empty}$complaint"
done
for name in test_first_gives_up:4 test_is_wrong:3; do
  prints "FAILED: ${name%:*}" || fail "The function ${name%:*} ends with status ${name#*:}, so the output should have the line: FAILED: ${name%:*}  It isn't there. The last line is: ${total:-empty}$complaint"
done
[[ $out != *test_not_written_yet* && $out != *prepare_test_data* ]] || fail "The script also runs something that isn't a test: a comment, or a function whose name doesn't begin with test_."
[[ $out$err != *"ok: test_price"$'\n'* && $out$err != *"FAILED: test_price"$'\n'* ]] || fail "In the test file, there is a line test_price=5. That is a variable and not a test, but the script runs it."
[[ $out$err != *"price is 99"* && $out$err != *careful* ]] || fail "test_changes_everything passes, but what it printed is shown. That should only happen if a test fails."
prints $'FAILED: test_is_wrong\nexpected   0\nbut got 3' || fail "test_is_wrong prints two lines before it fails: \"expected   0\" and \"but got 3\". They should stand directly below the line FAILED: test_is_wrong, exactly as they are."
prints $'FAILED: test_first_gives_up\nNo stock file' || fail "test_first_gives_up prints a message on the error output before it fails. It should stand below the line FAILED: test_first_gives_up as well."
[ "$total" = "Tests: 8, failed: 2" ] || fail "Two files with 2 and 6 tests, and 2 of them fail. The last line should be: Tests: 8, failed: 2  It is: ${total:-empty}"
[ "$status" = 1 ] || fail "2 of 8 tests failed, but the exit status is $status. It should be 1, even if the last test passed."

load 1
[ "$out" = $'ok: test_a\nok: test_b2\nTests: 2, failed: 0' ] || [ "$out" = $'ok: test_b2\nok: test_a\nTests: 2, failed: 0' ] ||
  fail "With one file and 2 tests that pass, there should be two lines with ok: and then: Tests: 2, failed: 0  There is: ${out//$'\n'/, }$complaint"
[ "$status" = 0 ] || fail "All tests passed, but the exit status is $status. It should be 0."

# nothing_to_run CALL WHY: that call can't test anything.
nothing_to_run() {
  [ "$status" != 0 ] || fail "$2, but $1 ends with status 0, as if all tests had passed. It should be 2."
  [ "$status" = 2 ] || fail "$2, so $1 should end with status 2. It was $status."
  [ -n "$err" ] || fail "$2, but $1 has no message about it on the error output."
  [[ $out != *Tests:* ]] || fail "$2, but $1 prints a result: ${out##*$'\n'}"
}
load 2
nothing_to_run "./run-tests.sh nothing-here.sh" "There is no file nothing-here.sh"
load 3
nothing_to_run "./run-tests.sh no-tests.sh" "There is no test in no-tests.sh"
out=$last_out err=$last_err status=$last_status
nothing_to_run "./run-tests.sh" "Without a file there is nothing to test"
pass "Every test has its chance, none disturbs another, and the last line tells the truth."
