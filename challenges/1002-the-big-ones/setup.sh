# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p receipts/{01-january,02-february,03-march/travel,04-april}
cd receipts || exit 1
mkdir -p "$EXPECTED"
# Empty space instead of real scans: only their size matters, and they take no room on the disk.
while read -r size file; do
  truncate -s "$size" "$file"
  if ((size > 1024 * 1024)); then echo "$file" >&3; else echo "$file" >&4; fi
done 3> "$EXPECTED/too-big.txt" 4> "$EXPECTED/ready.txt" <<'EOF'
212000 01-january/bubble-wrap.pdf
1060000 01-january/courier.pdf
94000 01-january/electricity.pdf
480000 01-january/paper-bags.pdf
1900000 01-january/printer-ink.pdf
61000 01-january/stamps.pdf
700000 02-february/coffee.pdf
1040000 02-february/electricity.pdf
2100000 02-february/shelves.pdf
260000 02-february/stamps.pdf
930000 02-february/window-cleaner.pdf
1400000 03-march/courier.pdf
97000 03-march/electricity.pdf
8200 03-march/parking.pdf
512000 03-march/tape.pdf
1000000 03-march/travel/hotel-porto.pdf
350000 03-march/travel/taxi-porto.pdf
2300000 03-march/travel/trade-fair.pdf
1150000 03-march/travel/train-porto.pdf
640000 04-april/coffee.pdf
1012000 04-april/courier.pdf
99000 04-april/electricity.pdf
1700000 04-april/lawyer.pdf
385000 04-april/stamps.pdf
EOF
fix_owner
