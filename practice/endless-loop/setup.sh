# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p orders labels "$EXPECTED/labels"
# Orders 1001 to 1040. The missing numbers were cancelled.
awk -v dir="$EXPECTED/labels" 'BEGIN {
  srand(12)
  split("Ada Lovelace,Tomasz Nowak,Priya Nair,Nikos Pappas,Sam Berg,Mia Olsen,Jan de Wit", name, ",")
  split("Harbour Street,Mill Lane,North Road,Station Square", street, ",")
  for (n = 1001; n <= 1040; n++) {
    if (n == 1004 || n == 1017 || n == 1018 || n == 1040) continue
    who = name[1 + int(rand() * 7)]
    where = street[1 + int(rand() * 4)] " " 1 + int(rand() * 90)
    file = "orders/" n ".txt"
    printf "%s\n%s\n%d parcels\n", who, where, 1 + int(rand() * 3) > file
    close(file)
    file = dir "/" n ".txt"
    printf "Order %d\n\n  %s\n  %s\n", n, who, where > file
    close(file)
  }
}'
cat > make-labels.sh <<'EOF'
#!/bin/bash
# Writes an address label into ~/labels for every order from FIRST to LAST.
# Usage: ./make-labels.sh FIRST LAST

cd ~ || exit 1
number=$1
while [ "$number" -le "$2" ]; do
  if [ ! -f "orders/$number.txt" ]; then
    continue                      # a cancelled order: no label
  fi
  { read -r name; read -r street; } < "orders/$number.txt"
  printf 'Order %s\n\n  %s\n  %s\n' "$number" "$name" "$street" > "labels/$number.txt"
  number=$((number + 1))
done
echo "The labels for $1 to $2 are ready."
EOF
cat > print-queue.sh <<'EOF'
#!/bin/bash
# Waits for finished labels and hands them to the printer.
while true; do
  sleep 30
done
EOF
chmod 755 make-labels.sh print-queue.sh
# A paused page would look like a hanging processor to the kernel, which then complains in the terminal.
echo 0 > /proc/sys/kernel/watchdog
# The labels it wrote before it got stuck. (It writes the same ones again in a moment.)
cp "$EXPECTED"/labels/100[123].txt labels/
: > make-labels.log
fix_owner
# The learner's own commands go first. The kernel shares the processor between sessions, so "nice"
# would do nothing here: /proc/self/autogroup has the nice value of the whole session.
su -s /bin/bash learner -c '
cd
setsid ./print-queue.sh > /dev/null 2>&1 < /dev/null &
setsid sh -c "printf 19 > /proc/self/autogroup; exec ./make-labels.sh 1001 1040" >> make-labels.log 2>&1 < /dev/null &'
