awk '{ print $9 }' ~/access.log | sort | uniq -c | sort -nr > ~/status.txt
cat ~/status.txt
