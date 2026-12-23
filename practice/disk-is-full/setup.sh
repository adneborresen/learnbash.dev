# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p bin /srv/shop
# Small enough that the log below also fits into the home folder, for those who move it there.
mount -t tmpfs -o size=1800K,mode=755 shop-disk /srv/shop
mkdir -p /srv/shop/orders /srv/shop/pictures /srv/shop/.import

# What the shop needs: not even half a MB of orders and pictures. One awk makes it all, and most of the
# text for the log below. (LC_ALL=C: long strings are much faster when awk needn't count characters.)
debug=$(LC_ALL=C awk 'BEGIN {
  srand(20)
  split("mug lamp vase blanket teapot tray candle", product, " ")
  for (month = 9; month <= 12; month++) {
    file = sprintf("/srv/shop/orders/2026-%02d.csv", month)
    for (i = 1; i <= 60; i++)
      printf "%d,2026-%02d-%02d,%s,%.2f\n", month * 10000 + i, month, 1 + i / 2.3, product[1 + int(rand() * 7)], 4 + rand() * 90 > file
  }
  split("blue mug,lamp,tea towels,vase", picture, ",")
  for (i in picture) {
    dots = "picture of: " picture[i] "\n"
    while (length(dots) < 75000) dots = dots dots
    printf "%s", dots > "/srv/shop/pictures/" picture[i] ".jpg"
  }
  for (i = 0; i < 60; i++)
    printf "2026-10-02 14:%02d:%02d DEBUG import: row %d read, nothing to do\n", i / 60, i % 60, 30001 + i
}')
(cd /srv/shop && md5sum orders/* pictures/* > /run/learnbash/needed.md5)

# A log from October that nobody needs takes the rest, until the disk is full.
yes "$debug" > /srv/shop/.import/debug.log 2> /dev/null || true
touch -d "2026-10-02 18:04" /srv/shop/.import/debug.log

cat > bin/orders <<'EOF'
#!/bin/bash
# The service that takes the shop's orders.
# Usage: orders start | stop | status

data=/srv/shop
log=~/orders.log
pidfile=~/orders.pid

running() { pid=$(cat "$pidfile" 2> /dev/null) && kill -0 "$pid" 2> /dev/null; }

case ${1-} in
  start)
    if running; then echo "orders: already running (process $pid)"; exit 0; fi
    setsid "$0" run > "$log" 2>&1 < /dev/null &
    sleep 1
    if running; then echo "orders: running (process $pid)"; exit 0; fi
    echo "orders: could not start. The end of $log:" >&2
    tail -n 3 "$log" >&2
    exit 1 ;;
  run)
    # 300 KB are set aside first, so that no order is lost when the disk gets full.
    if ! head -c 300000 /dev/zero > "$data/journal"; then
      rm -f "$data/journal"
      echo "orders: can't write $data/journal, giving up"
      exit 1
    fi
    echo $$ > "$pidfile"
    echo "orders: ready"
    while sleep 60; do printf '%(%F %T)T still here\n' -1; done ;;
  stop)
    if ! running; then echo "orders: not running"; exit 0; fi
    kill -- "-$pid" && rm -f "$pidfile" "$data/journal" && echo "orders: stopped" ;;
  status)
    if running; then echo "orders: running (process $pid)"; else echo "orders: not running"; exit 3; fi ;;
  *) echo "Usage: orders start | stop | status" >&2; exit 2 ;;
esac
EOF
chmod 755 bin/orders
fix_owner
chown -R learner:learner /srv/shop
