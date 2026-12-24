cut -d ";" -f 3 deliveries.txt | grep -E "LATE|LOST" | wc -l
