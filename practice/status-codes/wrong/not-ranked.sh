awk '{ print $9 }' access.log | sort | uniq -c > status.txt
