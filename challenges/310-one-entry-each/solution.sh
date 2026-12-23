cut -d "," -f 2 ~/purchases.txt | sort -u > ~/suppliers.txt
cat ~/suppliers.txt
