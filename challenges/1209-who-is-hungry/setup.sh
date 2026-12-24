# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /opt/shop
cat > /opt/shop/price-import <<'EOF'
#!/bin/bash
# Compares the new prices with the old ones, over and over again. It calculates for 0.4 seconds and
# then rests for 0.2 seconds, however fast the machine is, so that the terminal stays usable.
while true; do
  end=$((${EPOCHREALTIME/./} + 400000))
  while ((${EPOCHREALTIME/./} < end)); do :; done
  read -r -t 0.2 <> /run/quiet
done
EOF
cat > /opt/shop/mail-queue <<'EOF'
#!/bin/bash
# Looks for new mail to send, again and again.
while true; do
  end=$((${EPOCHREALTIME/./} + 30000))
  while ((${EPOCHREALTIME/./} < end)); do :; done
  read -r -t 0.5 <> /run/quiet
done
EOF
cat > /opt/shop/search-index <<'EOF'
#!/bin/bash
# Keeps the texts of all products in memory, so that the search is fast.
printf -v texts '%*s' 8000000 ''
# The part that answers the questions goes on alone from here.
{
  read -r question < /run/questions
  echo "${#texts} characters for: $question"
} &
EOF
cat > /opt/shop/chat-server <<'EOF'
#!/bin/bash
# Waits for questions from customers. It is quiet today.
read -r question < /run/questions
echo "A customer asks: $question"
EOF
chmod 755 /opt/shop/*
# Nobody writes into these pipes. Waiting for them costs neither processor time nor a process.
mkfifo -m 666 /run/quiet /run/questions

# service PID COMMAND...: runs a program of the learner without a terminal, with this process ID.
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  shift
  setsid chroot --userspec=learner:learner --skip-chdir / "$@" < /dev/null > /dev/null 2>&1 &
}
# Reading the texts takes processor time, which would count for ever in the average that ps shows.
# So another process does that, and the one that stays has only the memory.
service 911 /opt/shop/search-index
wait $!
service 733 /opt/shop/chat-server
service 1204 /opt/shop/mail-queue
# "nice" leaves the processor to the learner's own commands.
service 1528 nice -n 19 /opt/shop/price-import
until read -r name < "/proc/$!/comm" && [[ $name == price-import ]]; do sleep 0.1; done
