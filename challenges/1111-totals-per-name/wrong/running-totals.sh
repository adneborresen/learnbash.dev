awk '{ cups[$3] += $4; print $3, cups[$3] }' ~/coffee.txt | sort > ~/cups.txt
