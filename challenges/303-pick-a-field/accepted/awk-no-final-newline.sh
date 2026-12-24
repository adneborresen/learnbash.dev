awk -F ';' '{ print $4 }' shipments.txt > tracking.txt
truncate -s -1 tracking.txt
