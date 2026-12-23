cat ~/notes/*.txt | grep -oE '[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+\.[A-Za-z]+' | tr 'A-Z' 'a-z' | sort -u > ~/addresses.txt
