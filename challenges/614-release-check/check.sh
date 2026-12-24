# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script release-check.sh executable

# One run for six cases. The outputs of each go into files: .1.out, .1.err, .1.status, ...
# The error output goes through a pipe, so that a script can also write to /dev/stderr.
# The last run is a folder that is ready.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf "good one" many one-missing no-status; mkdir -p "good one" many/index.html one-missing no-status
  ten="a 1\nb 1\nc 1\nd 1\ne 1\nf 1\ng 1\nh 1\ni 1\nj 1\n"
  echo page > "good one/index.html"; printf "$ten" > "good one/prices.txt"; echo approved > "good one/status.txt"
  printf "a 1\nb 1\nc 1\n" > many/prices.txt; echo "nearly approved" > many/status.txt
  echo page > one-missing/index.html; echo approved > one-missing/status.txt; echo file > notes.txt
  cp "good one/index.html" "good one/prices.txt" no-status
  n=0
  try() { n=$((n + 1)); e=$(./release-check.sh "$@" 2>&1 > ".$n.out"); echo $? > ".$n.status"; echo "$e" > ".$n.err"; }
  try many; try one-missing; try no-status; try notes.txt; try' seconds=20 run_script release-check.sh "good one"

# load N: the results of the Nth folder in $out, $err and $status.
load() {
  IFS= read -r -d '' out < "$sandbox/.$1.out"
  IFS= read -r -d '' err < "$sandbox/.$1.err"
  read -r status < "$sandbox/.$1.status"
  out=${out%$'\n'} err=${err%$'\n'}
}
says() { [[ $'\n'$err$'\n' == *$'\n'"$1"$'\n'* ]]; }
first=""

[ "$out" = "Ready: good one" ] || {
  first=${err%%$'\n'*}
  fail "A folder \"good one\" with everything in it, and exactly 10 prices, should give: Ready: good one  The output was: ${out:-empty}${first:+  On the error output: ${first#*release-check.sh: }}"
}
[ "$status" = 0 ] || fail "For a folder that is ready, the exit status should be 0. It was $status."

load 1
[[ $out != *Ready* ]] || fail "The script calls a folder ready that has three problems: no file index.html (only a folder with that name), 3 prices, and the status \"nearly approved\"."
found=0
for problem in "Missing: index.html" "Too few prices: 3" "Not approved"; do
  if says "$problem"; then found=$((found + 1)); else first=${first:-$problem}; fi
done
[ "$found" = 3 ] || {
  [[ $out != *"${first%%:*}"* ]] || fail "Problems belong on the error output. This one came out on the normal output: $first"
  fail "$found of 3 problems reported for a folder with no file index.html (only a folder with that name), 3 prices and the status \"nearly approved\". Not reported: $first"
}
[ -z "$out" ] || fail "If there are problems, nothing should come out on the normal output. This did: ${out%%$'\n'*}"
[ "$status" = 1 ] || fail "All problems are reported, but the exit status is $status. It should be 1."

load 2
says "Missing: prices.txt" || fail "In a folder where only prices.txt is missing, the error output should say: Missing: prices.txt  It says: ${err:-nothing}"
if says "Missing: index.html" || says "Not approved" || [[ $err == *"Too few prices"* ]]; then
  fail "In a folder where only prices.txt is missing, the script reports more than that: ${err//$'\n'/, }"
fi
if [ "$status" != 1 ] || [ -n "$out" ]; then
  fail "In a folder where only prices.txt is missing, the script ends with status $status${out:+ and prints: ${out%%$'\n'*}}. One problem is enough for status 1."
fi

load 3
if ! says "Not approved" || [ "$status" != 1 ]; then
  fail "In a folder where only status.txt is missing, the error output should say Not approved, and the exit status should be 1. It says: ${err:-nothing}  The status is $status."
fi

load 4
says "Not a folder: notes.txt" || fail "notes.txt is a file, so the error output should say: Not a folder: notes.txt  It says: ${err:-nothing}"
[[ $err != *Missing* ]] || fail "notes.txt isn't a folder. After saying so, the script should end, not look for files in it."
if [ "$status" != 1 ] || [ -n "$out" ]; then
  fail "For notes.txt, which isn't a folder, the script ends with status $status${out:+ and prints: ${out%%$'\n'*}}. The status should be 1, with nothing on the normal output."
fi

load 5
[[ $err == *"Not a folder:"* ]] || fail "Without an argument, the error output should say: Not a folder:  It says: ${err:-nothing}"
if [ "$status" != 1 ] || [ -n "$out" ]; then
  fail "Without an argument, the script ends with status $status. It should be 1, with nothing on the normal output."
fi
pass "Every problem reported, and a status other scripts can rely on. Soraya can stop looking for gaps."
