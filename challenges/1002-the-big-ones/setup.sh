# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p receipts/{01-january,02-february,03-march/travel,04-april} "$EXPECTED"
cd receipts || exit 1
# Empty space instead of real scans: only their size matters, and they take no room on the disk.
while read -r size files; do
  # shellcheck disable=SC2086 # several names without spaces
  truncate -s "$size" $files
  if ((size > 1024 * 1024)); then list=too-big; else list=ready; fi
  # shellcheck disable=SC2086
  printf '%s\n' $files >> "$EXPECTED/$list.txt"
done <<'EOF'
2300000 03-march/travel/trade-fair.pdf
2100000 02-february/shelves.pdf
1900000 01-january/printer-ink.pdf 04-april/lawyer.pdf
1400000 03-march/courier.pdf
1150000 03-march/travel/train-porto.pdf
1060000 01-january/courier.pdf
1040000 02-february/electricity.pdf
1000000 03-march/travel/hotel-porto.pdf 04-april/courier.pdf
700000 02-february/coffee.pdf 02-february/window-cleaner.pdf
512000 03-march/tape.pdf 04-april/coffee.pdf
350000 03-march/travel/taxi-porto.pdf 04-april/stamps.pdf
212000 01-january/bubble-wrap.pdf 01-january/paper-bags.pdf
94000 01-january/electricity.pdf 03-march/electricity.pdf 04-april/electricity.pdf
61000 01-january/stamps.pdf 02-february/stamps.pdf
8200 03-march/parking.pdf
EOF
fix_owner
