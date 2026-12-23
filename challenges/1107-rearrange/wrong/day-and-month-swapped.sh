sed -E 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\2-\1/g' ~/orders.txt > ~/orders-iso.txt
