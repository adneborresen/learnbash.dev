awk -F , 'BEGIN { printf "%-18s %9s\n", "Supplier", "Amount" } { printf "%-18s %9.2f\n", $1, $4 }' ~/invoices.csv > ~/report.txt
