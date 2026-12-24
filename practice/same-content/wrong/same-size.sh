find ~/documents -type f -printf '%10s %p\n' | sort | uniq -w 10 -D | cut -c 12- > ~/twins.txt
