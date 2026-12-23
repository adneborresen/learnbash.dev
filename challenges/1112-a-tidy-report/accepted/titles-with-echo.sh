echo "Supplier              Amount" > ~/report.txt
tail -n +2 ~/invoices.csv | awk -F , '{ printf "%-18s %9.2f\n", $1, $4 }' >> ~/report.txt
