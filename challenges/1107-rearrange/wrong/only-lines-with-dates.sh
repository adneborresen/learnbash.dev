sed -nE 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\1-\2/gp' ~/orders.txt > ~/orders-iso.txt
