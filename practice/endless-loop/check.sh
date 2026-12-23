# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
pgrep -u learner -f print-queue.sh > /dev/null || fail "~/print-queue.sh isn't running any more, so nothing gets printed. It wasn't the problem. Press Reset to get it back."
runaway=$(pgrep -u learner -f make-labels.sh | head -n 1)
[ -z "$runaway" ] || fail "~/make-labels.sh is still running, as process $runaway."

need_script make-labels.sh executable
# try FIRST LAST: every order in between gets its label, and nothing else does.
try() {
  local n label
  # shellcheck disable=SC2016 # runs in the copy
  seconds=10 prepare='rm -f labels/*' run_script make-labels.sh "$1" "$2"
  for ((n = $1 - 1; n <= $2 + 1; n++)); do
    label=labels/$n.txt
    if [ "$n" -lt "$1" ] || [ "$n" -gt "$2" ]; then
      [ ! -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 also wrote a label for $n."
    elif [ ! -e "$EXPECTED/$label" ]; then
      [ ! -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 wrote a label for $n, but there is no such order. It was cancelled."
    else
      [ -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 ends now, but there is no label for order $n."
      same_text "$sandbox/$label" "$EXPECTED/$label" || fail "./make-labels.sh $1 $2 writes a label for order $n, but it doesn't look as before."
    fi
  done
  [[ $out == *"The labels for $1 to $2 are ready."* ]] || fail "./make-labels.sh $1 $2 writes the labels, but no longer says that they are ready."
}
try 1001 1040
try 1017 1019
try 1021 1022
pass "The machine is quiet again, and every order gets its label."
