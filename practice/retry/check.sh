# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script retry executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# ./flaky NAME N STATUS fails with STATUS until its Nth attempt, and writes the time of each to NAME.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf work; mkdir work
  printf "%s\n" "#!/bin/bash" "echo \"\${EPOCHREALTIME/./}\" >> work/\$1" "mapfile -t times < work/\$1" \
    "echo \"output \${#times[@]}\"" "((\${#times[@]} >= \$2)) || exit \$3" > work/flaky
  printf "%s\n" "#!/bin/bash" "echo run >> work/shown" "printf \"[%s]\" \"\$@\"" > work/show
  chmod 755 work/flaky work/show
  n=0
  try() { n=$((n + 1)); ./retry "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; echo "${EPOCHREALTIME/./}" > ".$n.end"; }
  try 5 work/flaky third 3 9
  try 2 work/flaky never 99 7
  try 4 work/show "price list.csv" "*" "" "a  b" "\$HOME"
  try many work/show no' seconds=25 run_script retry 3
none=$status none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status") end=$(< "$sandbox/.$1.end"); }
attempts() { times=(); [ ! -f "$sandbox/work/$1" ] || mapfile -t times < "$sandbox/work/$1"; }
pause() { echo $(((times[$1] - times[$1 - 1]) / 1000)); } # milliseconds before attempt $1 (from 0)
seconds_of() { printf '%d.%d' $(($1 / 1000)) $(($1 % 1000 / 100)); }

load 1; attempts third
how="With ./retry 5 and a command that works the third time"
[ ${#times[@]} -gt 0 ] || fail "$how, the command wasn't run at all.${err:+  On the error output: ${err%%$'\n'*}}"
[ ${#times[@]} = 3 ] || fail "$how, there should be 3 attempts. There were ${#times[@]}."
[ "$out" = $'output 1\noutput 2\noutput 3' ] || fail "$how, the normal output should only have what the command prints, one line per attempt. It has: ${out//$'\n'/, }"
[ "$status" = 0 ] || fail "$how, the exit status should be 0. It was $status."
[ -n "$err" ] || fail "$how, there should be a message on the error output after each failure. There is none."
first=$(pause 1) second=$(pause 2)
((first >= 900)) || fail "There should be a pause of 1 second after the first failure. The next attempt came after $(seconds_of "$first")."
((second >= 1900)) || fail "After the second failure, the pause should be 2 seconds, twice as long as the first. It was $(seconds_of "$second")."

load 2; attempts never
how="With ./retry 2 and a command that always fails with exit status 7"
[ ${#times[@]} = 2 ] || fail "$how, there should be 2 attempts. There were ${#times[@]}."
[ "$status" = 7 ] || fail "$how, the exit status should be 7 as well. It was $status."
((end - times[1] < 1900000)) || fail "$how, the script waits after the last attempt, although no other follows."

load 3
# shellcheck disable=SC2016 # the command should get the text $HOME
want='[price list.csv][*][][a  b][$HOME]'
[ "$out" = "$want" ] || fail "The arguments don't arrive as they were given. The command should get: $want  It got: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
[ "$(wc -l < "$sandbox/work/shown")" = 1 ] || {
  [[ $(< "$sandbox/.4.out") != "[no]" ]] || fail "\"many\" isn't a number of attempts, but the script ran the command."
  fail "A command that works the first time should only run once."
}
[ "$status" = 0 ] || fail "If the command works the first time, the exit status should be 0. It was $status."
[ -z "$err" ] || fail "If the command works the first time, there is nothing to report. The error output says: ${err%%$'\n'*}"

load 4
if [ -z "$err" ] || [ "$status" != 2 ]; then
  fail "With \"many\" instead of a number, there should be a message on the error output, and exit status 2. The status was $status${err:+, the message: ${err%%$'\n'*}}"
fi
if [ -z "$none_err" ] || [ "$none" != 2 ]; then
  fail "With ./retry 3 and no command, there should be a message on the error output, and exit status 2. The status was $none${none_err:+, the message: ${none_err%%$'\n'*}}"
fi
pass "Patient, but not forever, and honest about how it ended."
