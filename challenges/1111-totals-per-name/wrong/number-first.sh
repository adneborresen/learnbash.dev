awk '{ cups[$3] += $4 } END { for (name in cups) print cups[name], name }' ~/coffee.txt | sort -k 2 > ~/cups.txt
