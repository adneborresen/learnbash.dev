# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p accounts/2026/{10,11,12}/{invoices,receipts} accounts/2027
printf 'Invoice 10-0031, paper bags, 84.50\n' > accounts/2026/10/invoices/10-0031.txt
printf 'Invoice 12-0007, bubble wrap, 121.00\n' > accounts/2026/12/invoices/12-0007.txt
fix_owner
