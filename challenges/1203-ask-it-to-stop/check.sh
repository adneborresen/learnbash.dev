# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# still_running NAME: the process that setup started is still there.
# One that has just been killed isn't: it keeps its name until it's cleared away, but not its command line.
# And before it gets its turn to end, the KILL is waiting: that's an odd digit in the third place from the end.
still_running() {
  local pid
  read -r pid < "$EXPECTED/$1"
  [[ $(ps -o pending=,args= -p "$pid") =~ ^[0-9a-f]*[02468ace]..\ .*/$1$ ]]
}
still_running newsletter-form || fail "newsletter-form isn't running any more, so nobody can subscribe on the website. Press Reset to get it back, and stop only newsletter-send."

# After the request it finishes a mail first, which takes a second.
for ((i = 0; i < 8; i++)); do
  still_running newsletter-send || break
  sleep 0.25
done
cd "$LEARNER_HOME/newsletter" || fail "The folder ~/newsletter is gone. Press Reset to get it back."
# Also one that was started again.
if pgrep -f '^[^ ]*sh .*newsletter-send$' > /dev/null; then
  [ -e sending.lock ] || fail "The lock file is gone, but newsletter-send is still running and sends one mail after the other."
  fail "newsletter-send is still running and sends one mail after the other."
fi
if [ ! -s continue-at.txt ]; then
  fail "newsletter-send has stopped, but nobody knows where to continue: there is no ~/newsletter/continue-at.txt. It was ended by force and had no chance to write it. Press Reset and ask it to stop."
fi
[ ! -e sending.lock ] || fail "newsletter-send has stopped, but ~/newsletter/sending.lock is still there."
read -r address < continue-at.txt
# After the last mail in the log, the next address in the list has to follow.
mapfile -t sent < /var/log/newsletter.log
next=$(tail -n "+$((${#sent[@]} + 1))" "$EXPECTED/subscribers.txt" | head -n 1)
[ "$address" = "$next" ] || fail "~/newsletter/continue-at.txt says ${address:-nothing}, but that isn't the one that comes next. newsletter-send writes down the right one if you ask it to stop. Press Reset and try it like that."
pass "The newsletter has stopped properly. It can go on later with ${address%%@*}."
