# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > orders.txt <<'EOF'
customer;product;pieces;price
Osei Transport;Enamel mug;24;8.50
Smith & Sons;Candle, white;60;1.30
Osei Transport;Tea tray;2;14.00
Bar/Cafe Luna;Wine glass;120;4.25
Smith & Sons;Desk lamp;1;47.50
Garden Hotel;Bed linen;18;39.90
Bar/Cafe Luna;Ashtray;15;2.95
Osei Transport;Wool blanket;3;54.00
EOF
cat > template.txt <<'EOF'
The Little Shop, Harbour Street 4

Invoice no. {NUMBER}
To: {CUSTOMER}

{ITEMS}
                                 ---------
    Total: {TOTAL} EUR

Please pay within 14 days. So that we know the money
is from {CUSTOMER}, write the number {NUMBER} on it.
EOF
fix_owner
