find ~/documents -type f -exec sha256sum {} + | uniq -w 64 -D | cut -c 67- > ~/twins.txt
