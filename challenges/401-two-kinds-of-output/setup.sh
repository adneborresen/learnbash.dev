# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p orders
# One line per order. Two of the files the script asks for don't exist, and one can't be read.
awk 'BEGIN {
  split("norway 14 japan 31 ghana 9 canada 22 payment-errors 4 ireland 17", c, " ")
  for (i = 1; i in c; i += 2)
    for (n = 1; n <= c[i + 1]; n++) printf "order %d%03d\n", i, n > ("orders/" c[i] ".txt")
}'
chmod 000 orders/canada.txt

cat > nightly.sh <<'EOF'
#!/bin/bash
# Counts yesterday's orders. One file per country, one line per order.
cd ~/orders || exit 1
echo "Orders of 14 October"
wc -l norway.txt
wc -l portugal.txt
wc -l japan.txt
wc -l canada.txt
wc -l ghana.txt
wc -l payment-errors.txt
wc -l chile.txt
wc -l ireland.txt
echo "End of the count"
EOF
chmod 755 nightly.sh
keep nightly.sh

cat > "$EXPECTED/results" <<'EOF'
Orders of 14 October
14 norway.txt
31 japan.txt
9 ghana.txt
4 payment-errors.txt
17 ireland.txt
End of the count
EOF
cat > "$EXPECTED/errors" <<'EOF'
wc: portugal.txt: No such file or directory
wc: canada.txt: Permission denied
wc: chile.txt: No such file or directory
EOF
fix_owner
