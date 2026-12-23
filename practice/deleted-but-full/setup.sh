# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p bin /srv/shop /run/shop
mount -t tmpfs -o size=4M,mode=755 shop-disk /srv/shop
mkdir -p /srv/shop/data /srv/shop/log
awk 'BEGIN {
  srand(21)
  split("mug lamp vase blanket teapot tray candle", product, " ")
  for (i = 1; i <= 400; i++)
    printf "%d,%s,%d.%02d\n", 40000 + i, product[1 + int(rand() * 7)], 4 + rand() * 90, rand() * 100
  list = "ada@example.com\n"
  while (length(list) < 60000) list = list list
  printf "%s", list > "/srv/shop/data/customers.txt"
}' > /srv/shop/data/orders.csv
(cd /srv/shop && sha256sum data/* > /run/learnbash/needed.sha256)

cat > bin/shopctl <<'EOF'
#!/bin/bash
# The three services of the shop.
# Usage: shopctl status
#        shopctl start | stop | restart  orders | mailer | pictures

services=(orders mailer pictures)
log=/srv/shop/log
name=${2-}

running() { pid=$(cat "/run/shop/$1.pid" 2> /dev/null) && kill -0 "$pid" 2> /dev/null; }

start() {
  if running "$1"; then echo "$1: already running (process $pid)"; return 0; fi
  setsid "$0" run "$1" >> "$log/$1.log" 2>&1 < /dev/null &
  echo $! > "/run/shop/$1.pid"
  sleep 1
  if running "$1"; then echo "$1: running (process $pid)"; else echo "$1: could not start" >&2; return 1; fi
}

stop() {
  if ! running "$1"; then echo "$1: not running"; return 0; fi
  kill -- "-$pid" && rm -f "/run/shop/$1.pid" && echo "$1: stopped"
}

if [ "${1-}" = status ]; then
  for name in "${services[@]}"; do
    if running "$name"; then echo "$name: running (process $pid)"; else echo "$name: NOT running"; bad=1; fi
  done
  exit "${bad-0}"
fi
[[ " ${services[*]} " = *" $name "* && -n $name ]] || { sed -n '2,4s/^# //p' "$0" >&2; exit 2; }
case $1 in
  start) start "$name" ;;
  stop) stop "$name" ;;
  restart) stop "$name"; start "$name" ;;
  run) while true; do printf '%(%F %T)T nothing to do\n' -1; sleep 120 > /dev/null 2>&1; done ;;
esac
EOF
chmod 755 bin/shopctl
fix_owner
chown -R learner:learner /srv/shop /run/shop

# The three services have been running for a while. The mailer has written a lot, and
# yesterday somebody deleted its log without telling it.
# shellcheck disable=SC2016 # runs as the learner
su -s /bin/bash learner -c '
for name in orders mailer pictures; do
  setsid ~/bin/shopctl run "$name" >> "/srv/shop/log/$name.log" 2>&1 < /dev/null &
  echo $! > "/run/shop/$name.pid"
done'
awk 'BEGIN {
  text = "2026-12-21 23:10:04 connection refused, trying again\n"
  while (length(text) < 100000) text = text text
  for (i = 0; i < 31; i++) printf "%s", text
}' >> /srv/shop/log/mailer.log
rm /srv/shop/log/mailer.log
