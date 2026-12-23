# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p /opt/shop
printf 'Every program in /opt/shop runs once. Before you start one, look if it is already running.\n' > notes.txt
printf '07:02 waiting for the bell\n07:48 ring: gate\n08:15 ring: gate\n09:31 ring: gate\n' > /var/log/gate-bell.log
cat > /opt/shop/gate-bell <<'EOF'
#!/bin/bash
# Waits for the bell at the warehouse gate and sends a message to the screens.
while sleep 600; do :; done
EOF
cat > /opt/shop/stock-sync <<'EOF'
#!/bin/bash
# Copies the stock figures to the website, twice an hour.
while sleep 1800; do :; done
EOF
chmod 755 /opt/shop/*
fix_owner

# service USER PID COMMAND...: runs a program without a terminal, with this process ID.
service() {
  local user=$1 pid=$2
  shift 2
  echo $((pid - 1)) > /proc/sys/kernel/ns_last_pid
  setsid chroot --userspec="$user:$user" --skip-chdir / "$@" < /dev/null > /dev/null 2>&1 &
}
service root 871 /opt/shop/gate-bell
service root 904 /opt/shop/stock-sync
service learner 1402 /opt/shop/gate-bell
service learner 1866 /opt/shop/gate-bell
service learner 2213 /opt/shop/gate-bell
service learner 2290 tail -f /var/log/gate-bell.log
