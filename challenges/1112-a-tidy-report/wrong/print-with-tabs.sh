awk -F , 'BEGIN { print "Supplier\tAmount" } NR > 1 { print $1 "\t" $4 }' ~/invoices.csv > ~/report.txt
