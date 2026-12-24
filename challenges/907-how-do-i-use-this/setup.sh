# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > refunds.txt <<'EOF'
1012 | 24.00 | wrong colour
1025 | 8.50 | arrived broken
 |  | 
1031 | 39.00 | too
EOF
cat > refund.sh <<'EOF'
#!/bin/bash
# Adds a refund to the list for the bank: ./refund.sh ORDER AMOUNT REASON
echo "$1 | $2 | $3" >> ~/refunds.txt
echo "Refund noted: $2 EUR for order $1"
EOF
chmod 755 refund.sh
fix_owner
