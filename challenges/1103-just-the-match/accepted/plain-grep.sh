cat page.html | grep -o '[a-z0-9-][a-z0-9-]*\.jpg' > all.txt
sort -u all.txt > photos.txt
truncate -s -1 photos.txt
