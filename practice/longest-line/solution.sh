awk '{ print length, NR }' ~/descriptions.txt | sort -n | tail -n 1
