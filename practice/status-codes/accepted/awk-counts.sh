awk '{ count[$9]++ } END { for (code in count) print count[code], code }' access.log | sort -nr > status.txt
