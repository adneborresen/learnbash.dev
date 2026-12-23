tr 'A-Z' 'a-z' < ~/reviews.txt | tr -s ' ' '\n' | sort | uniq -c | sort -nr | head -n 1
