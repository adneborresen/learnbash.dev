find ~/documents -type f -exec sha256sum {} + | sort | uniq -w 64 -d | cut -c 67- > ~/twins.txt
