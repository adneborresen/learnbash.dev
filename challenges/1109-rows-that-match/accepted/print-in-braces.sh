awk -F\; '($2 == "Hall A") && ($4 > 1499) { print $0 }' inventory.txt > damage.txt
