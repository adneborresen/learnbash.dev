cat addresses.txt | tail -n+2 > labels.txt
truncate -s -1 labels.txt
