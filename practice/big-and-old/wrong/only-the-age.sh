find ~/share -type f -mtime +30 -printf '%s %p\n' | sort -nr > ~/clean-up.txt
