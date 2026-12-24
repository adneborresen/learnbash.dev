# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script retry executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status, and in .N.log
# a line "attempt TIME" for each attempt and "sleep SECONDS" for each use of sleep.
# flaky N STATUS fails with STATUS until its Nth attempt. A sleep of more than 2 seconds is only noted down.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf work; mkdir -p work/bin
  printf "%s\n" "#!/bin/bash" "echo \"attempt \${EPOCHREALTIME/./}\" >> \"\$LOG\"" "n=\$(grep -c attempt \"\$LOG\")" \
    "echo \"output \$n\"" "((n >= \$1)) || exit \$2" > work/flaky
  printf "%s\n" "#!/bin/bash" "echo run >> work/shown" "printf \"[%s]\" \"\$@\"" > work/show
  printf "%s\n" "#!/bin/sh" "for time; do echo \"sleep \$time\" >> \"\$LOG\"; done" \
    "[ \"\${1%%[.s]*}\" -gt 2 ] 2> /dev/null || exec /bin/sleep \"\$@\"" > work/bin/sleep
  chmod 755 work/flaky work/show work/bin/sleep
  export PATH=$PWD/work/bin:$PATH
  n=0
  try() { n=$((n + 1)); export LOG=$PWD/.$n.log; ./retry "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; echo "end ${EPOCHREALTIME/./}" >> "$LOG"; }
  try 6 work/flaky 4 9
  try 2 work/flaky 99 7
  try 4 work/show "price list.csv" "*" "" "a  b" "\$HOME"
  try many work/show many
  try 0 work/show 0' seconds=25 run_script retry 3
none=$status none_err=$err
load() {
  log=$sandbox/.$1.log out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status")
  attempts=$(grep -c attempt "$log")
}
# pauses: what lies between two attempts, "TAKEN SLEPT" in milliseconds: by the clock, and as told to sleep.
pauses() { awk '$1 == "sleep" { slept += $2; next } { if (last) printf "%d %d\n", ($2 - last) / 1000, slept * 1000; last = $2; slept = 0 }' "$log"; }
seconds_of() { printf '%d.%d' $(($1 / 1000)) $(($1 % 1000 / 100)); }

load 1
how="With ./retry 6 and a command that works the fourth time"
[ "$attempts" -gt 0 ] || fail "$how, the command wasn't run at all.${err:+  On the error output: ${err%%$'\n'*}}"
[ "$attempts" = 4 ] || fail "$how, there should be 4 attempts. There were $attempts."
[ "$out" = $'output 1\noutput 2\noutput 3\noutput 4' ] || fail "$how, the normal output should only have what the command prints, one line per attempt. It has: ${out//$'\n'/, }"
[ "$status" = 0 ] || fail "$how, the exit status should be 0. It was $status."
[ -n "$err" ] || fail "$how, there should be a message on the error output after each failure. There is none."
[ "$(grep -c . <<<"$err")" -ge 3 ] || fail "$how, there should be a message after each of the three failures. The error output only has: ${err//$'\n'/, }"
mapfile -t pause < <(pauses)
seconds=(1 2 4) after=(first second third)
for i in 0 1 2; do
  read -r taken slept <<<"${pause[i]}"
  ((slept == 0)) || taken=$slept
  ((taken >= seconds[i] * 1000 - 100 && slept <= seconds[i] * 1000 + 500)) ||
    fail "The pause after the ${after[i]} failure should be ${seconds[i]} s. It was $(seconds_of "$taken") s. It begins with 1 second and is twice as long each time: 1, 2, 4, 8 and so on."
done

load 2
how="With ./retry 2 and a command that always fails with exit status 7"
[ "$attempts" = 2 ] || fail "$how, there should be 2 attempts. There were $attempts."
[ "$status" = 7 ] || fail "$how, the exit status should be 7 as well. It was $status."
mapfile -t pause < <(pauses)
read -r taken slept <<<"${pause[1]}"
((slept == 0 && taken < 1900)) || fail "$how, the script waits after the last attempt, although no other follows."

load 3
# shellcheck disable=SC2016 # the command should get the text $HOME
want='[price list.csv][*][][a  b][$HOME]'
[ "$out" = "$want" ] || fail "The arguments don't arrive as they were given. The command should get: $want  It got: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
[ "$status" = 0 ] || fail "If the command works the first time, the exit status should be 0. It was $status."

refuses() { # refuses HOW STATUS ERR
  [ -n "$3" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 2 ] || fail "$1, the exit status should be 2. It was $2."
}
load 4
[[ $out != *"[many]"* ]] || fail "\"many\" isn't a number of attempts, but the script ran the command."
refuses "With \"many\" instead of a number" "$status" "$err"
load 5
[[ $out != *"[0]"* ]] || fail "With 0 as the number of attempts, the script ran the command. The number should be 1 or more."
refuses "With 0 as the number of attempts" "$status" "$err"
[ "$(wc -l < "$sandbox/work/shown")" = 1 ] || fail "A command that works the first time should only run once."
refuses "With ./retry 3 and no command" "$none" "$none_err"
pass "Patient, but not forever, and honest about how it ended."
