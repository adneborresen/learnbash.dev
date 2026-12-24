sort -k 3 coffee.txt | awk '{ t[$3] = t[$3] + $4 } END { for (p in t) printf "%-8s %3d\n", p, t[p] }' | sort > cups.txt
truncate -s -1 cups.txt
