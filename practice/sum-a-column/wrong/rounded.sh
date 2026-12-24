awk -F , '{ sum += $4 } END { print sum }' ~/payments.csv
