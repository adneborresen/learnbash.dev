# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p invoices contracts backups/contracts
echo "Nordic Ceramics, 1240.00, paid" > invoices/0412.txt
echo "Baltic Tea Import, 310.00, open" > "invoices/0413 second copy.txt"
echo "Atelier Rossi, ?" > invoices/-draft-.txt
echo "Van Dijk Transport, from 2027 on" > contracts/transport.txt
echo "Harbour Street 4, until 2031" > contracts/lease.txt
echo "Telephone, 24 months" > contracts/phone.txt
echo "Harbour Street 4, until 2028" > backups/contracts/lease.txt
echo "Telephone, 24 months" > backups/contracts/phone.txt
fix_owner
chmod 000 contracts/phone.txt
