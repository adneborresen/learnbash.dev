sed -E 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\1-\2/g' ~/orders.txt > ~/orders-iso.txt
cat ~/orders-iso.txt
