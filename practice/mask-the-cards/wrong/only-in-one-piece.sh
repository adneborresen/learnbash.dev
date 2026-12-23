sed -E 's/\b[0-9]{12}([0-9]{4})\b/************\1/g' ~/support.txt > ~/support-masked.txt
