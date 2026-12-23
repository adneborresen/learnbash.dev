grep ';Hall A;' ~/inventory.txt | awk -F ";" '{ if ($4 >= 1500) print }' > ~/damage.txt
truncate -s -1 ~/damage.txt
