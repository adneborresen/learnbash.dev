awk '{ cups += $4 } END { print cups }' ~/coffee.txt > ~/cups.txt
