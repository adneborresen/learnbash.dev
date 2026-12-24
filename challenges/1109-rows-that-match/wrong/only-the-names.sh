awk -F ';' '$4 >= 1500 && $2 == "Hall A" { print $1 }' ~/inventory.txt > ~/damage.txt
