grep -oE '[-0-9a-z]{1,}\.jpg' page.html | awk '!seen[$0]++' > photos.txt
