find ~/documents -type f -exec sha256sum {} + | sort | uniq -w 64 -D > ~/twins.txt
