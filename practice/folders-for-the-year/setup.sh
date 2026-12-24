# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p 2026/{01..12}/{invoices,receipts}
number=961
for month in {01..12}; do
  for _ in 1 2 3; do
    printf 'Invoice %d, %s/2026\n' $((number += 1)) "$month" > "2026/$month/invoices/$number.txt"
  done
  printf 'Packing tape, %s/2026\n' "$month" > "2026/$month/receipts/packing-tape.txt"
done
keep 2026
fix_owner
