awk '{ print length, NR }' ~/descriptions.txt | sort | tail -n 1
