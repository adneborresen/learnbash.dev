awk -F , 'BEGIN { printf "%-18s %9s\n", "Supplier", "Amount" } NR > 1 { printf "%-18s %9.2f\n", $1, $4 }' ~/invoices.csv > ~/report.txt
cat ~/report.txt
