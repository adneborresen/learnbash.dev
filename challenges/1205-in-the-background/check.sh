# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged previews.sh || fail "~/previews.sh has changed. Press Reset to get it back; it doesn't need a change."

# Every process that carries out the script: its state (T is paused), whether it is in front, its output.
count=0 front="" paused="" output="" job=""
for process in /proc/[0-9]*; do
  mapfile -d "" -t args < "$process/cmdline"
  [[ ${args[0]-} == *bash && ${args[1]-} == *previews.sh ]] || continue
  read -r _ _ state _ group _ _ in_front _ < "$process/stat" || continue
  count=$((count + 1)) output=$(readlink "$process/fd/1") job=$group
  [ "$group" != "$in_front" ] || front=1
  [ "$state" != T ] || paused=1
done 2> /dev/null

if ((count == 0)); then
  [ -e previews.log ] || fail "~/previews.sh isn't running."
  fail "~/previews.sh isn't running any more. It should still be at work, in the background, when you press Check."
fi
[ -z "$front" ] || fail "~/previews.sh is running, but in front: the terminal waits for it, and you have no prompt. Stop it with Ctrl+C and start it in the background."
[ -z "$paused" ] || fail "~/previews.sh is only paused, it doesn't make any previews. The next challenge is about that. For now, end it with kill %1 and start it again."
((count == 1)) || fail "~/previews.sh is running $count times. jobs shows them all; stop the ones you don't need with kill and the job number, such as kill %1."
# The file could be there from an earlier try, so look where the output goes now.
elsewhere="~/previews.sh is running in the background. But what it prints doesn't go into ~/previews.log."
[ -s previews.log ] || fail "$elsewhere"
case $output in
  "$LEARNER_HOME/previews.log") ;;
  pipe:*) # through another command, such as tee, which may print it on the screen as well
    for process in $(pgrep -g "$job"); do
      [[ $(readlink "/proc/$process/fd/1") != /dev/ttyS0 ]] || fail "~/previews.sh is running in the background, and ~/previews.log fills up. But the output still comes onto your screen as well."
    done ;;
  *) fail "$elsewhere" ;;
esac
grep -q "Making 900 previews" previews.log || fail "~/previews.sh is running in the background, but ~/previews.log contains something else than its output."

[ -e running.txt ] || fail "~/previews.sh is running in the background. There is no list of the jobs in ~/running.txt yet."
[ -s running.txt ] || fail "~/running.txt is empty. When you saved the list, no job was running in the background."
grep previews.sh running.txt | grep -q Running || fail "~/running.txt should contain the shell's list of background jobs, with a line that says: Running … previews.sh"
pass "The previews are in the making, the prompt is yours, and Sunita knows what is going on."
