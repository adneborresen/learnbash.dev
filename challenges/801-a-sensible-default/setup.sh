# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > reserve.sh <<'EOF'
#!/bin/bash
# Prints the slip for something put aside: reserve.sh PRODUCT PIECES DAYS
product=$1
pieces=$2
days=$3
echo "Reserved: $pieces x $product, for $days days"
EOF
chmod 755 reserve.sh
fix_owner
