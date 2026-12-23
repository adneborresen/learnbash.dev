for name in $(awk '{ print $3 }' ~/coffee.txt | sort -u); do grep -w "$name" ~/coffee.txt | awk '{ n += $4 } END { print $3, n }'; done > ~/cups.txt
