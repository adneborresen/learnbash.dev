# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
log=/var/log/shop/orders.log
need_script bin/orders executable
need_script bin/rotate-logs executable
as_learner bin/orders status > /dev/null || fail "The orders service isn't running, so no orders come in at all: ~/bin/orders start"

# grows FILE: a new line arrives within a few seconds (there is an order every two seconds).
grows() {
  local before i
  before=$(stat -c %s "$1" 2> /dev/null) || before=0
  for ((i = 0; i < 12; i++)); do
    sleep 0.5
    [ "$(stat -c %s "$1" 2> /dev/null || echo 0)" -le "$before" ] || return 0
  done
  return 1
}
grows "$log" || fail "Orders are coming in, but no new line has arrived in $log for six seconds."

# The next night, tried out in a world of its own: the learner's scripts run with other processes,
# another /var/log/shop and another /run/shop. Prints what went wrong.
# shellcheck disable=SC2016 # runs in there
night='
arrives() { for ((i = 0; i < 12; i++)); do grep -q received "$log" 2> /dev/null && return; sleep 0.5; done; return 1; }
log=/var/log/shop/orders.log
cd
bin/orders start > /dev/null
arrives || { echo "the service writes no log."; exit; }
said=$(bin/rotate-logs 2>&1)
first=$(head -n 1 "$log.1" 2> /dev/null)
[[ $first == *"order 4711 received" ]] || { echo "the lines from before the rotation are not in orders.log.1.${said:+ The script said: ${said%%$'\''\n'\''*}}"; exit; }
bin/orders status > /dev/null || { echo "the orders service is not running any more."; exit; }
# Lines that came in during the rotation itself do not count.
sleep 1
size=$(wc -l < "$log")
for ((i = 0; i < 12; i++)); do sleep 0.5; [ "$(wc -l < "$log")" -le "$size" ] || exit 0; done
echo "no new line arrives in orders.log."'
# shellcheck disable=SC2016
problem=$(busybox unshare -m -p -f --mount-proc /bin/sh -c '
  mount -t tmpfs log /var/log/shop && mount -t tmpfs run /run/shop && chown learner:learner /var/log/shop /run/shop || exit
  timeout 25 su -s /bin/bash learner -c "$1"
' sh "$night" 2>&1 | head -n 1)
[ -z "$problem" ] || fail "New orders arrive in the log now. But after the next rotation (~/bin/rotate-logs), $problem"
pass "New orders are in the log, tonight's rotation included."
