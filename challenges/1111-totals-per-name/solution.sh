awk '{ cups[$3] += $4 } END { for (name in cups) print name, cups[name] }' ~/coffee.txt | sort > ~/cups.txt
cat ~/cups.txt
