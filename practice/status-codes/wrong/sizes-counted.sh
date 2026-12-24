awk '{ print $10 }' access.log | sort | uniq -c | sort -nr > status.txt
