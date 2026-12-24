printf '%-24s %6s %9s\n' Page Visits Bytes > ~/traffic.txt
awk '$9 == 200 && !/[Bb]ot\// { sub(/\?.*/, "", $7); n[$7]++; b[$7] += $10 } END { for (p in n) printf "%-24s %6d %9d\n", p, n[p], b[p] }' ~/access.log | sort -k 2,2nr >> ~/traffic.txt
