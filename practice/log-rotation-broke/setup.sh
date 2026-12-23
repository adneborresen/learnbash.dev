# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p bin /var/log/shop /run/shop
cat > bin/orders <<'EOF'
#!/bin/bash
# The service that takes the shop's orders. It notes each one in
# /var/log/shop/orders.log.
# Usage: orders start | stop | restart | reopen | status
#        reopen: close the log and open it again, without a break

log=/var/log/shop/orders.log
pidfile=/run/shop/orders.pid

running() { pid=$(cat "$pidfile" 2> /dev/null) && kill -0 "$pid" 2> /dev/null; }

start() {
  if running; then echo "orders: already running (process $pid)"; return 0; fi
  setsid "$0" run > /dev/null 2>&1 < /dev/null &
  echo $! > "$pidfile"
  sleep 1
  if running; then echo "orders: running (process $pid)"; else echo "orders: could not start" >&2; return 1; fi
}

stop() {
  if ! running; then echo "orders: not running"; return 0; fi
  kill -- "-$pid" && rm -f "$pidfile" && echo "orders: stopped"
}

run() {
  exec >> "$log"
  trap 'exec >> "$log"' HUP
  number=4711
  while true; do
    printf '%(%F %T)T order %d received\n' -1 "$number"
    number=$((number + 1))
    sleep 2
  done
}

case ${1-} in
  start) start ;;
  stop) stop ;;
  restart) stop; start ;;
  reopen) if running; then kill -HUP "$pid"; else echo "orders: not running" >&2; exit 1; fi ;;
  status) if running; then echo "orders: running (process $pid)"; else echo "orders: not running"; exit 3; fi ;;
  run) run ;;
  *) sed -n '2,5s/^# //p' "$0" >&2; exit 2 ;;
esac
EOF
cat > bin/rotate-logs <<'EOF'
#!/bin/bash
# Starts a new orders.log every night, and keeps the last three:
# orders.log.1 (from yesterday), orders.log.2 and orders.log.3

cd /var/log/shop || exit 1
for n in 2 1; do
  [ -e "orders.log.$n" ] && mv "orders.log.$n" "orders.log.$((n + 1))"
done
mv orders.log orders.log.1
touch orders.log
EOF
chmod 755 bin/orders bin/rotate-logs
fix_owner
awk -v first="$(date -d yesterday '+%F 22:')" 'BEGIN {
  for (i = 0; i < 400; i++) printf "%s%02d:%02d order %d received\n", first, i / 10, i % 10 * 6, 4311 + i
}' > /var/log/shop/orders.log
chown -R learner:learner /var/log/shop /run/shop
# shellcheck disable=SC2016 # runs as the learner
su -s /bin/bash learner -c 'cd
setsid bin/orders run > /dev/null 2>&1 < /dev/null &
echo $! > /run/shop/orders.pid'
# The first rotation, last night: the service has had its log open since before that.
until grep -q "order 4711 " /var/log/shop/orders.log; do sleep 0.2; done
su -s /bin/bash learner -c "$LEARNER_HOME/bin/rotate-logs"
echo "0 0 * * *  $LEARNER_HOME/bin/rotate-logs" | crontab -u learner -
start_cron
