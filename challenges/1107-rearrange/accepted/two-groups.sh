cat orders.txt | sed -E "s|([0-9]{2}-[0-9]{2})-(20[0-9]{2})|\2-\1|g" > orders-iso.txt
