cut -d ';' -f 1 ~/invoices.txt | sort -n | uniq -d
