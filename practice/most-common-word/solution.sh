tr -cs 'A-Za-z' '\n' < ~/reviews.txt | tr 'A-Z' 'a-z' | sort | uniq -c | sort -nr | head -n 1
