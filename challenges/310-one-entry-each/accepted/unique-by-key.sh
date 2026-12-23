sort -t , -k 2,2 -u purchases.txt | cut -d , -f 2 > suppliers.txt
