awk -F ';' '{ total += $3 } END { print total }' ~/parcels.txt
