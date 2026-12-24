# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Amounts with no, one or two decimals. One supplier has two invoices; both belong in the report.
cat > invoices.csv <<'EOF'
supplier,invoice,due,amount
Ito Ceramics,2044,8 Jan,1240.5
Nordic Paper,88312,8 Jan,89.9
100% Wool Ltd,71,11 Jan,3300
Bakker & Zoon,10455,11 Jan,17.25
Lakeshore Lighting,5120,12 Jan,12480.75
Osei Woodwork,309,13 Jan,642.1
Nordic Paper,88340,15 Jan,112.05
Taller Herrera,26-114,15 Jan,955
Green Van Rental,7781,15 Jan,420.6
Phan Textiles,1902,18 Jan,2075.4
Harbour Bakery,55,18 Jan,8.75
Wi-Fi & Phone,99120,20 Jan,64
EOF
keep invoices.csv
awk -F , 'BEGIN { printf "%-18s %9s\n", "Supplier", "Amount" }
  NR > 1 { printf "%-18s %9.2f\n", $1, $4 }' invoices.csv > "$EXPECTED/report.txt"
fix_owner
