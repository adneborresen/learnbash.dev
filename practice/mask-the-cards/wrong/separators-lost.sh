sed -E 's/\b([0-9]{4}[ -]?){3}([0-9]{4})\b/************\2/g' ~/support.txt > ~/support-masked.txt
