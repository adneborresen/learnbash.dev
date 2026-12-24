sed '/bot\//d; /Bot\//d' access.log > people.log
awk '$9 == 200 { print $7, $10 }' people.log | sed 's/?.* / /' > pages.txt
awk '{ n[$1]++; b[$1] += $2 } END { for (p in n) print p, n[p], b[p] }' pages.txt | sort -k 2 -nr > totals.txt
awk 'BEGIN { printf "%-24s %6s %9s\n", "Page", "Visits", "Bytes" } { printf "%-24s %6d %9d\n", $1, $2, $3 }' totals.txt > traffic.txt
truncate -s -1 traffic.txt
