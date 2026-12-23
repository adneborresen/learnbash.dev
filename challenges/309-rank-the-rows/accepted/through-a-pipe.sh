cat sales.txt | sort -n -k 3 -r -t ':' > ranking.txt
truncate -s -1 ranking.txt
