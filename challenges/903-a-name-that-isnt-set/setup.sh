# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p customers/takeda customers/olsen "customers/cafe luna" customers/okafor
printf 'Takeda Design, Osaka\n' > customers/takeda/address.txt
printf '1018 desk lamp\n1033 oak tray\n' > customers/takeda/orders.txt
printf 'Olsen, Kirkegata 4, Bergen\n' > customers/olsen/address.txt
printf 'Cafe Luna, Rua das Flores 12, Porto\n' > "customers/cafe luna/address.txt"
printf '1027 forty mugs\n' > "customers/cafe luna/orders.txt"
printf 'Ngozi Okafor, Marina Road 8, Lagos\n' > customers/okafor/address.txt
cat > forget.sh <<'EOF'
#!/bin/bash
# Deletes everything we keep about one customer: ./forget.sh takeda
customer=$1
rm -rf ~/customers/"$costumer"
echo "Forgotten: $customer"
EOF
chmod 755 forget.sh
fix_owner
