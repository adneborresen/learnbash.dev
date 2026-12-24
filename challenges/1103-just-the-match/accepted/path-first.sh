grep -oE '/[^/"]+[.]jpg' ~/page.html | cut -d / -f 2 | sort | uniq > ~/photos.txt
