find ~/share -type f -size +1M -mtime +30 -printf '%s %p\n' | sort -nr > ~/clean-up.txt
cat ~/clean-up.txt
