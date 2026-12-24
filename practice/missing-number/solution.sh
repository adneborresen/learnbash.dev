cut -d ';' -f 1 ~/invoices.txt | sort -n | sed -n '1p;$p'
comm -13 <(cut -d ';' -f 1 ~/invoices.txt | sort) <(seq 987 1043 | sort)
