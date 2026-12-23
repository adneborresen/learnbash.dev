cut -d ' ' -f 9 access.log | sort | uniq -c | sort -rnk 1 > status.txt
