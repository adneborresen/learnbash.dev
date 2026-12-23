awk -F ';' '$4 >= 1500 && $2 == "Hall A"' ~/inventory.txt > ~/damage.txt
cat ~/damage.txt
