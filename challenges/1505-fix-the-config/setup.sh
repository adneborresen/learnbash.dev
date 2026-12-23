# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
rm /usr/bin/nano   # on this machine there is only vi
mkdir -p /etc/shop "$EXPECTED"
# db1.internal is there 7 times on 6 lines. db11 is another server, and two more lines contain 300.
cat > /etc/shop/shop.conf <<'EOF'
# Settings of the web shop. It reads them when it starts.
# Lines that begin with # are notes.

[site]
name = Tidewater Goods
address = https://shop.example
language = en
debug = on
maintenance = off

[database]
host = db1.internal
port = 5432
user = shop
timeout = 300
copies = db1.internal:5433, db1.internal:5434

[orders]
store = postgres://shop@db1.internal/orders
first_number = 10300
keep_days = 3650

[stock]
store = postgres://shop@db1.internal/stock
warn_below = 3

[reports]
# They have their own server, so that they don't slow down the shop.
store = postgres://reports@db11.internal/reports
every = 300

[pictures]
folder = /srv/shop/pictures
largest = 2000x2000

[mail]
host = mail.internal
from = orders@shop.example
debug = off
timeout = 60

[sessions]
store = postgres://shop@db1.internal/sessions
end_after = 1800

[backup]
source = db1.internal
folder = /srv/backup/shop
every_night_at = 03:10
EOF
note="# 2027-02-08 Minh: the database is on db2 now"
awk -v note="$note" -v stay="$EXPECTED/stay.txt" '
  BEGIN { print note }
  /^debug = on$/ { next }
  gsub(/db1\.internal/, "db2.internal") || sub(/^timeout = 300$/, "timeout = 30") { print; next }
  { print; print > stay }
' /etc/shop/shop.conf > "$EXPECTED/after.txt"
cp /etc/shop/shop.conf "$EXPECTED/before.txt"
