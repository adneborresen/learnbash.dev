# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p documents/{invoices,mail,old/2024,.drafts} "documents/for the website"
cd documents || exit 1
printf 'Rental contract\nWarehouse, Harbour Road 7\nFrom 1 March 2024\n' > contract.txt
cp contract.txt "old/2024/contract final.txt"
cp contract.txt "mail/attachment (1).txt"
printf 'Rental contract\nWarehouse, Harbour Road 7\nFrom 1 March 2025\n' > "contract new.txt"
printf 'product,price\nmug,12.50\nbowl,14.00\n' > "prices 2026.csv"
cp "prices 2026.csv" "for the website/prices.csv"
printf 'product,price\nmug,11.50\nbowl,14.00\n' > old/prices.csv
printf 'Dear suppliers,\nwe are moving in January.\n' > "letter to suppliers.txt"
cp "letter to suppliers.txt" .drafts/letter.txt
printf 'Order the boxes.\nCall the printer.\n' > notes.txt
printf 'Order the boxes.\nCall the printer.' > "notes copy.txt"
printf 'order the boxes.\ncall the printer.\n' > old/notes.txt
printf 'Invoice 1041\nTotal: 84.50\n' > "invoices/invoice 1041.txt"
printf 'Invoice 1042\nTotal: 48.50\n' > "invoices/invoice 1042.txt"
printf 'Invoice 1043\nTotal: 84.50\n' > "invoices/invoice 1043.txt"
printf 'Where is my parcel?\n' > "mail/attachment (2).txt"
printf '<h1>About us</h1>\n' > "for the website/about.html"
printf '<h1>Contact</h1>\n' > "for the website/contact.html"
cd "$LEARNER_HOME" || exit 1
keep documents
cat > "$EXPECTED/groups" <<'EOF'
1 documents/contract.txt
1 documents/mail/attachment (1).txt
1 documents/old/2024/contract final.txt
2 documents/for the website/prices.csv
2 documents/prices 2026.csv
3 documents/.drafts/letter.txt
3 documents/letter to suppliers.txt
EOF
fix_owner
