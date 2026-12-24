awk -F , -v f='%-18s %9' 'NR == 1 { printf f "s\n", "Supplier", "Amount"; next } { printf(f ".2f\n", $1, $4) }' invoices.csv > report.txt
truncate -s -1 report.txt
