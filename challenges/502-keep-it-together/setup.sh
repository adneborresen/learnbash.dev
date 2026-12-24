# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "customers/Tomasz Nowak" "customers/Amara Okafor" customers/Maria customers/da customers/Silva
cat > contract.txt <<'EOF'
Contract for business customers

1. Orders placed before 14:00 leave the warehouse the same day.
2. Invoices are paid within 30 days.
3. Damaged goods are replaced free of charge.
EOF
cp contract.txt "customers/Tomasz Nowak/"
cp contract.txt "customers/Amara Okafor/"
keep contract.txt
fix_owner
