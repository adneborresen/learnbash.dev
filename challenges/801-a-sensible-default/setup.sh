# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > label.sh <<'EOF'
#!/bin/bash
# Prints address labels: label.sh ORDER COPIES PRINTER
order=$1
copies=$2
printer=$3
echo "Order $order: copies $copies, printer $printer"
EOF
chmod 755 label.sh
fix_owner
