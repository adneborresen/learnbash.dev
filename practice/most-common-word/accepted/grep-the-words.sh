grep -oiE '[a-z]+' ~/reviews.txt | sort -f | uniq -ci | sort -nr | head -n 1
