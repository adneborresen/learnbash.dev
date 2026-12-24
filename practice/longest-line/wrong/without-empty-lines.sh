grep . ~/descriptions.txt | awk '{ print length, NR }' | sort -n | tail -n 1
