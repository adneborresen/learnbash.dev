awk '{ print $3, $2 }' ~/clock.txt > ~/arrivals.txt
head ~/arrivals.txt
