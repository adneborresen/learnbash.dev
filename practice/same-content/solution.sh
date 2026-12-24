find ~/documents -type f -exec sha256sum {} + | sort | uniq -w 64 -D | cut -c 67- > ~/twins.txt
cat ~/twins.txt
