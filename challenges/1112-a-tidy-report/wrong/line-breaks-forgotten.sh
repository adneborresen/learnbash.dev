awk -F , 'BEGIN { printf "%-18s %9s", "Supplier", "Amount" } NR > 1 { printf "%-18s %9.2f", $1, $4 }' ~/invoices.csv > ~/report.txt
