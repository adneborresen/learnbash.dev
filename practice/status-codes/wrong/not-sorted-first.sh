awk '{ print $9 }' access.log | uniq -c | sort -nr > status.txt
