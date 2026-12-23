tr -cs 'A-Za-z' '\n' < ~/reviews.txt | sort | uniq -c | sort -nr | head -n 1
