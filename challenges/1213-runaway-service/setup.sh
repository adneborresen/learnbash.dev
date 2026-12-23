# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /opt/shop /srv/mail/{newsletter,orders,returns} "$EXPECTED"
printf 'To: tala.reyes@example.com\nWe have received your parcel.\n' > /srv/mail/returns/3301.mail
printf 'To: emeka.obi@example.com\nYour money is on its way.\n' > /srv/mail/returns/3302.mail
printf 'To: signe.dahl@example.com\nWe have received your parcel.\n' > /srv/mail/returns/3303.mail

# The old program. It stumbles over the first mail and tries it again and again. It calculates for
# 0.4 seconds and then rests for 0.2 seconds, however fast the machine is, so that the terminal stays usable.
cat > /opt/shop/mail-worker <<'EOF'
#!/bin/bash
trap '' TERM INT HUP
echo $$ > "/srv/mail/$1.lock"
while true; do
  end=$((${EPOCHREALTIME/./} + 400000))
  while ((${EPOCHREALTIME/./} < end)); do :; done
  read -r -t 0.2 <> /run/quiet
done
EOF
cat > /opt/shop/mail-worker.new <<'EOF'
#!/bin/bash
# Sends all mails of one queue, and waits for new ones.
# Usage: mail-worker QUEUE        (the queues are the folders in /srv/mail)
queue=$1
lock=/srv/mail/$queue.lock
if [ -z "$queue" ] || [ ! -d "/srv/mail/$queue" ]; then
  echo "mail-worker: there is no queue \"$queue\". The queues are the folders in /srv/mail." >&2
  exit 2
fi
if [ -e "$lock" ]; then
  echo "mail-worker: $lock exists. Is another worker busy with this queue? Then I won't start." >&2
  exit 1
fi
echo $$ > "$lock"
trap 'rm -f "$lock"; echo "Asked to stop. Tidied up."; exit' TERM INT HUP
echo "Working on the queue \"$queue\"."
shopt -s nullglob
while true; do
  for mail in "/srv/mail/$queue"/*.mail; do
    read -r _ address < "$mail"
    rm "$mail"
    echo "Sent ${mail##*/} to $address."
  done
  read -r -t 5 <> /run/quiet        # a pause of 5 seconds
done
EOF
chmod 755 /opt/shop/mail-worker*
chown -R learner:learner /srv/mail
# Nobody writes into this pipe. Waiting for it costs neither processor time nor a process.
mkfifo -m 666 /run/quiet

cat > /usr/local/bin/close-terminal <<'EOF'
#!/bin/bash
# What happens when a window is closed or a connection breaks: the shell receives the signal HUP,
# passes it on to all its jobs, and ends.
kill -HUP "$(pgrep -o -t ttyS0 -x bash)"
EOF
chmod 755 /usr/local/bin/close-terminal
echo "This is a new terminal." > /etc/motd

# service PID QUEUE COMMAND...: runs a program of the learner without a terminal, with this process ID,
# and waits until it works.
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  setsid chroot --userspec=learner:learner --skip-chdir / "${@:3}" "$2" < /dev/null > /dev/null 2>&1 &
  echo $! > "$EXPECTED/$2"
  until [ -s "/srv/mail/$2.lock" ]; do sleep 0.1; done
}
# "nice" leaves the processor to the learner's own commands.
service 1733 returns nice -n 19 /opt/shop/mail-worker
mv /opt/shop/mail-worker.new /opt/shop/mail-worker
service 2051 newsletter /opt/shop/mail-worker
service 2318 orders /opt/shop/mail-worker
