tr -d '[:punct:]' < ~/reviews.txt | tr -s ' ' '\n' | tr 'A-Z' 'a-z' | sort | uniq -c | sort -nr | head -n 1
