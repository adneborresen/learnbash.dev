cd ~/documents
find . -type f -print0 | xargs -0 md5sum | sort | uniq -w32 --all-repeated=separate | cut -c35- > ~/twins.txt
