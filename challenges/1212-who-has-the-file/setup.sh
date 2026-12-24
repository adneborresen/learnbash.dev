# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /opt/shop /srv/shop
cat > /srv/shop/orders.csv <<'EOF'
number,item,pieces
8101,enamel mug,4
8102,tea tray,1
TEST,coffee,0
8103,desk lamp,2
TEST,coffee,0
8104,linen towel,6
8105,oak stool,1
TEST,coffee,0
EOF
cat > /srv/shop/orders-by-phone.csv <<'EOF'
number,item,pieces
P211,oak stool,2
P212,desk lamp,1
EOF
printf '%s\n' "06:02:11 Opened /srv/shop/orders.csv for reading." "06:02:12 Read all orders, closed the file." \
  "06:02:12 Waiting until tomorrow." > /var/log/order-import.log

cat > /opt/shop/order-import <<'EOF'
#!/bin/bash
# Takes the orders into the accounts, once a day. Usage: order-import --from FILE
mapfile -t orders < "$2"
read -r tomorrow < /run/tomorrow
echo "$tomorrow: ${#orders[@]} lines yesterday"
EOF
cat > /opt/shop/till-main <<'EOF'
#!/bin/bash
# The till in the shop. It also takes the orders by telephone.
exec 5>> /srv/shop/orders-by-phone.csv
while read -r order < /run/phone; do echo "$order" >&5; done
EOF
cat > /opt/shop/till-demo <<'EOF'
#!/bin/bash
# A till to practise on. It makes up an order every 20 seconds.
exec 5>> /srv/shop/orders.csv
while ! read -r -t 20 <> /run/practice; do echo "TEST,coffee,0" >&5; done
EOF
chmod 755 /opt/shop/*
chown learner:learner /srv/shop/*
# Nobody writes into these pipes. Waiting for them costs neither processor time nor a process.
mkfifo -m 666 /run/tomorrow /run/phone /run/practice

# service PID COMMAND...: runs a program of the learner without a terminal, with this process ID.
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  shift
  setsid chroot --userspec=learner:learner --skip-chdir / "$@" < /dev/null > /dev/null 2>&1 &
}
service 1033 /opt/shop/order-import --from /srv/shop/orders.csv
service 1290 tail -n 1 -f /srv/shop/orders.csv
service 1562 /opt/shop/till-main
service 1874 /opt/shop/till-demo
until [ -e "/proc/$!/fd/5" ] && [ -e /proc/1562/fd/5 ] && [ -e /proc/1290/fd/3 ]; do sleep 0.1; done
