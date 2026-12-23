find ~/share -type f -size +1M -atime +30 -printf '%s %p\n' | sort -nr > ~/clean-up.txt
