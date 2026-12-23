{ printf '%-24s %6s %9s\n' Page Visits Bytes; grep -vE '[Bb]ot/[0-9]' ~/access.log | sed -E 's/\?[^ ]*//' | awk '$9 == 200 { visits[$7]++; bytes[$7] += $10 } END { for (page in visits) printf "%-24s %6d %9d\n", page, visits[page], bytes[page] }' | sort -k 2 -nr; } > ~/traffic.txt
cat ~/traffic.txt
