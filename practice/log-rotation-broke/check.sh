# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
log=/var/log/shop/orders.log
need_script bin/orders executable
need_script bin/rotate-logs executable
as_learner bin/orders status > /dev/null || fail "The orders service isn't running, so no orders come in at all: ~/bin/orders start"

# grows FILE: a new line arrives within a few seconds (there is an order every two seconds).
# Limits are in seconds, not in rounds: a round takes long on a slow phone.
# shellcheck disable=SC2016 # runs in two places
grows='grows() {
  local before end=$((SECONDS + 5))
  before=$(wc -l < "$1")
  while [ "$SECONDS" -lt "$end" ]; do
    sleep 0.5
    [ "$(wc -l < "$1")" -le "$before" ] || return 0
  done
  return 1
}'
eval "$grows"
[ -f "$log" ] || fail "There is no $log."
grows "$log" || fail "Orders are coming in, but no new line has arrived in $log for five seconds."

# The next night, tried out in a world of its own: the learner's scripts run with other processes,
# another /var/log/shop and another /run/shop. Prints what went wrong.
# shellcheck disable=SC2016 # runs in there
night=$grows'
log=/var/log/shop/orders.log
cd
bin/orders start > /dev/null
timeout 15 bin/rotate-logs > /run/shop/said 2>&1 < /dev/null
[ $? != 124 ] || { echo "the script was still running after 15 seconds."; exit; }
said=$(head -n 1 /run/shop/said)
[[ $(head -n 1 "$log.1" 2> /dev/null) == *"order 4711 received" ]] || {
  echo "the lines from before the rotation are not in orders.log.1.${said:+ The script said: $said}"
  exit
}
bin/orders status > /dev/null || { echo "the orders service is not running any more."; exit; }
[ -f "$log" ] || sleep 1
[ -f "$log" ] || { echo "there is no orders.log at all."; exit; }
sleep 0.5       # a line that arrived during the rotation itself does not count
if grows "$log"; then echo fine; else echo "no new line arrives in orders.log.${said:+ The script said: $said}"; fi'
# (Not on the command line: a script with `pkill -f bin/orders` would find it there and end this shell.)
# shellcheck disable=SC2016
problem=$(night=$night busybox unshare -m -p -f --mount-proc /bin/sh -c '
  mount -t tmpfs log /var/log/shop && mount -t tmpfs run /run/shop && chown learner:learner /var/log/shop /run/shop || exit
  timeout 40 su -s /bin/bash learner -c '\''code=$night; unset night; eval "$code"'\''
' 2>&1 | head -n 1)
[ "$problem" = fine ] || fail "New orders arrive in the log now. But after the next rotation (~/bin/rotate-logs), ${problem:-nothing works any more.}"
pass "New orders are in the log, tonight's rotation included."
