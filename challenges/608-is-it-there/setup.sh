# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir invoices-2025
echo "Invoice 0288, Baltic Tea Import, 310.00, paid" > invoices-2025/invoice-0288.txt
echo "Invoice 0317, Nordic Ceramics, 1240.00, paid" > invoice-0317.txt
echo "Invoice 0318, Atelier Rossi, 86.50, paid" > "invoice 0318.txt"
echo "Invoice 0321, Van Dijk Transport, 415.00, paid" > invoice-0321.txt
cat > archive.sh <<'EOF'
#!/bin/bash
cp "$1" ~/archive
echo "Archived: $1"
EOF
chmod 755 archive.sh
fix_owner
