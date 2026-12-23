# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /opt/shop
cat > /opt/shop/stock-sync <<'EOF'
#!/bin/bash
# Keeps the stock figures of one branch up to date.
# Usage: stock-sync --branch NAME
while read -r sale < /run/sales; do
  echo "$2: $sale"
done
EOF
cat > /opt/shop/stock-sync-demo <<'EOF'
#!/bin/bash
# The same with invented figures, to practise with.
while read -r sale < /run/sales; do
  echo "practice for $2: $sale"
done
EOF
cat > /opt/shop/price-tags <<'EOF'
#!/bin/bash
# Prints new price tags for one branch when a price changes.
while read -r sale < /run/sales; do
  echo "new price tag for $2: $sale"
done
EOF
chmod 755 /opt/shop/*
# Nothing is sold, so all of them wait here: without a process of their own for that, and without work.
mkfifo -m 644 /run/sales

# service PID COMMAND...: runs a program of the learner without a terminal, with this process ID.
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  shift
  setsid chroot --userspec=learner:learner --skip-chdir / "$@" < /dev/null > /dev/null 2>&1 &
}
service 1187 /opt/shop/stock-sync --branch oslo
service 1433 /opt/shop/price-tags --branch lisbon
service 1790 /opt/shop/stock-sync-demo --branch lisbon
service 2164 /opt/shop/stock-sync --branch lisbon
service 2305 /opt/shop/stock-sync --branch riga
# Go on when all of them have really started.
for pid in $(jobs -p); do
  until read -r name < "/proc/$pid/comm" && [[ $name == stock-sync* || $name == price-tags ]]; do sleep 0.1; done
done
