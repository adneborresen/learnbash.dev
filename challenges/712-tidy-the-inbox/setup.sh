# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir inbox documents pictures
cat > fill-inbox.sh <<'EOF'
#!/bin/bash
# Puts ~/inbox, ~/documents and ~/pictures back to how they were at the beginning.
rm -rf ~/inbox/* ~/documents/* ~/pictures/*

echo "Nordic Ceramics, 40 bowls, 248.00 EUR" > ~/inbox/invoice.pdf
echo "Contract for the van, signed" > ~/inbox/"van contract.pdf"
echo "The dent in the van" > ~/inbox/"van 2.jpg"
echo "Plan of the new shelves" > ~/inbox/"new shelves.png"
echo "Ask Mirela about the shelves" > ~/inbox/"to do.txt"
echo "How to send a .pdf from the scanner" > ~/inbox/pdf-help.md

echo "Baltic Tea Import, 20 kg, 310.00 EUR" > ~/documents/invoice.pdf
echo "Atelier Rossi, 12 vases, 516.00 EUR" > ~/documents/invoice-2.pdf
echo "The van when it was new" > ~/pictures/"van 2.jpg"
EOF
chmod 755 fill-inbox.sh
HOME=$LEARNER_HOME bash fill-inbox.sh
fix_owner
