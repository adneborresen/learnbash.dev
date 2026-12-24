# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
script=$LEARNER_HOME/low-stock.sh
unchanged stock.csv || fail "~/stock.csv has changed. Press Reset to get it back: only the script needs a repair."
[ -f "$script" ] || fail "There is no ~/low-stock.sh any more. Press Reset to get it back."
[ -s "$script" ] || fail "~/low-stock.sh is empty now. Press Reset to get it back."
as_learner test -x "$script" || fail "./low-stock.sh can't be started yet: it still says \"Permission denied\"."

# try LIMIT [ARGUMENT]: runs the script and compares.
try() {
  local limit=$1 command problem
  shift
  command="./low-stock.sh${1:+ $1}"
  run_script low-stock.sh "$@"
  [ "$out" = "$(cat "$EXPECTED/$limit.txt")" ] && return
  problem=${err%%$'\n'*}
  problem=${problem##*low-stock.sh: }
  [ -z "$problem" ] || fail "$command still doesn't work. The first error message: ${problem//$'\r'/}"
  [ "${out//$'\r'/}" = "$(cat "$EXPECTED/$limit.txt")" ] && fail "$command prints an invisible character at the end of each line."
  fail "$command starts, but doesn't print what it used to. It printed $(grep -c . <<<"$out") lines instead of $(grep -c . "$EXPECTED/$limit.txt")."
}
try 10
try 3 3
try 100 100
pass "It starts again, and it lists what is running out."
