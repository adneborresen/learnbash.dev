# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# (Only a shell that runs the script counts, not an editor with the file open.)
pgrep -u learner -f '^[^ ]*sh .*print-queue\.sh' > /dev/null || fail "~/print-queue.sh isn't running any more, so nothing gets printed. It wasn't the problem. Press Reset to get it back."
# It has the lowest priority, so a process that was just told to stop may still be waiting for the
# turn in which it ends: then a signal is pending.
runaway=
for pid in $(pgrep -u learner -f '^[^ ]*sh .*make-labels\.sh'); do
  grep -q '^S[hi][dg]Pnd:.*[1-9a-f]' "/proc/$pid/status" 2> /dev/null || [ ! -d "/proc/$pid" ] || runaway=$pid
done
[ -z "$runaway" ] || fail "The old ~/make-labels.sh is still there, as process $runaway."

need_script make-labels.sh executable
# same FILE FILE: same text, whether or not the last line ends properly. (There are many labels, and
# this starts no process for them.)
same() {
  local a b
  IFS= read -r -d '' a < "$1"
  IFS= read -r -d '' b < "$2"
  [ "${a%$'\n'}" = "${b%$'\n'}" ]
}
# try FIRST LAST: every order in between gets its label, and nothing else does.
try() {
  local n label
  # shellcheck disable=SC2016 # runs in the copy
  seconds=10 prepare='rm -f labels/*' run_script make-labels.sh "$1" "$2"
  for ((n = 1000; n <= 1041; n++)); do
    label=labels/$n.txt
    if [ "$n" -lt "$1" ] || [ "$n" -gt "$2" ]; then
      [ ! -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 also wrote a label for $n."
    elif [ ! -e "$EXPECTED/$label" ]; then
      [ ! -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 wrote a label for $n, but there is no such order. It was cancelled."
    else
      [ -e "$sandbox/$label" ] || fail "./make-labels.sh $1 $2 ends now, but there is no label for order $n."
      same "$sandbox/$label" "$EXPECTED/$label" || fail "./make-labels.sh $1 $2 writes a label for order $n, but it doesn't look as before."
    fi
  done
  [[ $out == *"The labels for $1 to $2 are ready."* ]] || fail "./make-labels.sh $1 $2 writes the labels, but no longer says that they are ready."
}
try 1001 1040
try 1017 1019
pass "The machine is quiet again, and every order gets its label."
