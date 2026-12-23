awk '{ print NF, NR }' ~/descriptions.txt | sort -n | tail -n 1
