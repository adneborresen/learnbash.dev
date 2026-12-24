# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /opt/shop
printf '07:02 waiting for the bell\n07:48 ring: gate\n08:15 ring: gate\n09:31 ring: gate\n' > /var/log/gate-bell.log
cat > /opt/shop/gate-bell <<'EOF'
#!/bin/bash
# Waits for the bell at the warehouse gate and sends a message to the screens.
while read -r place < /run/gate-bell; do
  echo "Somebody is waiting: $place" | wall
done
EOF
chmod 755 /opt/shop/gate-bell
# Nobody rings, so every copy waits here: without a process of its own for that, and without work.
mkfifo -m 644 /run/gate-bell

# service USER PID COMMAND...: runs a program without a terminal, with this process ID.
service() {
  local user=$1
  echo $(($2 - 1)) > /proc/sys/kernel/ns_last_pid
  shift 2
  setsid chroot --userspec="$user:$user" --skip-chdir / "$@" < /dev/null > /dev/null 2>&1 &
}
service root 871 /opt/shop/gate-bell
service learner 1402 /opt/shop/gate-bell
service learner 1866 /opt/shop/gate-bell
service learner 2213 /opt/shop/gate-bell
service learner 2290 tail -f /var/log/gate-bell.log
# Go on when all of them have really started.
for pid in $(jobs -p); do
  until read -r name < "/proc/$pid/comm" && [[ $name == gate-bell || $name == tail ]]; do sleep 0.1; done
done
