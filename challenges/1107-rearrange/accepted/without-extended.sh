sed 's/\([0-9][0-9]\)-\([0-9][0-9]\)-\([0-9][0-9][0-9][0-9]\)/\3-\1-\2/g' orders.txt > orders-iso.txt
truncate -s -1 orders-iso.txt
