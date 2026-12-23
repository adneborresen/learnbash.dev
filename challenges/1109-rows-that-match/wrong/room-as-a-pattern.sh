awk -F ';' '$4 >= 1500 && /Hall A/' ~/inventory.txt > ~/damage.txt
