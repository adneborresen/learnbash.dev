awk -F , '{ sum += $4 } END { printf "%.2f\n", sum }' ~/payments.csv
