cat orders.txt | sed -E "s|\b(..)-([0-3][0-9])-(202.)\b|\3-\1-\2|g" > orders-iso.txt
