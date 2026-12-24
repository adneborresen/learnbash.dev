sed -E 's/\b[0-9]{4}([ -]?)[0-9]{4}([ -]?)[0-9]{4}([ -]?)([0-9]{4})\b/****\1****\2****\3\4/g' ~/support.txt > ~/support-masked.txt
cat ~/support-masked.txt
