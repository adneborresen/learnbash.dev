cut -d ';' -f 1 ~/invoices.txt | sort -n | awk 'NR > 1 && $1 > last + 1 { print last + 1 } { last = $1 }'
