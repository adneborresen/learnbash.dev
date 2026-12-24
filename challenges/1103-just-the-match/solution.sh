grep -oE '[a-z0-9-]+\.jpg' ~/page.html | sort -u > ~/photos.txt
cat ~/photos.txt
