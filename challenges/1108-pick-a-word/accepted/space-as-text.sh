cat clock.txt | awk '{print $3 " " $2}' > arrivals.txt
truncate -s -1 arrivals.txt
