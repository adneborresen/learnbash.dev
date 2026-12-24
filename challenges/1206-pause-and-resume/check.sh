# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged print-labels.sh || fail "~/print-labels.sh has changed. Press Reset to get it back; it doesn't need a change."

# Every process that carries out the script: its state (T is paused) and whether it is in front.
count=0 front="" paused=""
for process in /proc/[0-9]*; do
  mapfile -d "" -t args < "$process/cmdline"
  [[ ${args[0]-} == *bash && ${args[1]-} == *print-labels.sh ]] || continue
  read -r _ _ state _ group _ _ in_front _ < "$process/stat" || continue
  count=$((count + 1))
  [ "$group" != "$in_front" ] || front=1
  [ "$state" != T ] || paused=1
done 2> /dev/null

if ((count == 0)); then
  [ -e labels.log ] || fail "~/print-labels.sh isn't running."
  fail "~/print-labels.sh isn't running any more. It should still be printing, in the background, when you press Check."
fi
((count == 1)) || fail "~/print-labels.sh is running $count times. jobs shows them all. Bring the ones you don't need to the front and end them with Ctrl+C."
if [ ! -s labels.log ]; then
  [ -z "$front" ] || fail "~/print-labels.sh is in front now and has a question for you. Answer it."
  fail "~/print-labels.sh is there, but paused. It has a question, and in the background it can't read your answer."
fi
[ -z "$paused" ] || fail "~/print-labels.sh has your answer, but it is paused now, so no labels come out. Let it go on."
[ -z "$front" ] || fail "~/print-labels.sh is printing, but in front: the terminal waits for it, and you have no prompt."
if grep -q "printer: office" labels.log; then
  fail "~/print-labels.sh is printing in the background, but in the office. The labels are needed in the warehouse: end it and start it again."
fi
grep -q "printer: warehouse" labels.log || fail "~/print-labels.sh is running in the background, but ~/labels.log isn't its log any more."
pass "The labels are coming out in the warehouse, and your prompt is free."
