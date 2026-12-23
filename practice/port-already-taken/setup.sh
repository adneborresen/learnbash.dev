# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p bin shop/november shop/december warehouse
page() { printf '<!doctype html>\n<title>%s</title>\n<h1>%s</h1>\n<p>%s</p>\n' "$1" "$1" "$2"; }
page "The shop: November" "Blanket 59, tea lights 6, lamp 45." > shop/november/index.html
page "The shop: December" "Blanket 39, tea lights 4, lamp 45." > shop/december/index.html
page "Warehouse" "Parcels to pack: 17." > warehouse/index.html
cat > bin/shop <<'EOF'
#!/bin/bash
# Starts and stops the website of the shop.
# Usage: shop start | stop | restart | status

port=8080
pages=~/shop/december
log=~/shop/shop.log
pidfile=~/shop/shop.pid        # the process id, while the shop is running

running() {
  pid=$(cat "$pidfile" 2> /dev/null) && kill -0 "$pid" 2> /dev/null
}

start() {
  if running; then echo "shop: already running (process $pid)"; return 0; fi
  setsid httpd -f -p "127.0.0.1:$port" -h "$pages" > "$log" 2>&1 < /dev/null &
  echo $! > "$pidfile"
  sleep 1
  if running; then echo "shop: running on port $port (process $pid)"; return 0; fi
  rm -f "$pidfile"
  echo "shop: could not start on port $port: $(cat "$log")" >&2
  return 1
}

stop() {
  if ! running; then echo "shop: not running"; return 0; fi
  kill "$pid" && rm -f "$pidfile" && echo "shop: stopped"
}

case ${1-} in
  start) start ;;
  stop) stop ;;
  restart) stop; sleep 1; start ;;
  status)
    if running; then echo "shop: running (process $pid)"; else echo "shop: not running"; exit 3; fi ;;
  *) echo "Usage: shop start | stop | restart | status" >&2; exit 2 ;;
esac
EOF
chmod 755 bin/shop
keep shop/december/index.html warehouse/index.html
fix_owner
# Somebody once started November's pages by hand, so the shop command knows nothing about it.
su -s /bin/bash learner -c "httpd -p 127.0.0.1:8080 -h $LEARNER_HOME/shop/november
httpd -p 127.0.0.1:8081 -h $LEARNER_HOME/warehouse"
