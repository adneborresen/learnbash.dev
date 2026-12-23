awk '{ count[$9]++ } END { for (code in count) print code, count[code] }' access.log | sort -k 2 -nr > status.txt
