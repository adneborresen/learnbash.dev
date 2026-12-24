sort -k 4 -nr requests.log | head -n 5 | cut -d ' ' -f 4,5 > slowest.txt
