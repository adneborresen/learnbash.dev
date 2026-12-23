cut -d , -f 2 purchases.txt > names.txt
sort -u names.txt > suppliers.txt
truncate -s -1 suppliers.txt
