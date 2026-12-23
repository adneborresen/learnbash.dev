find share -type f -size +1048576c -mtime +30 -exec stat -c '%s %n' {} + | sort -rn > clean-up.txt
