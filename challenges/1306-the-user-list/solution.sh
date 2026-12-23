sort -t : -k 3 -n /etc/passwd
awk -F : '$3 >= 1000 && $3 <= 60000' /etc/passwd | wc -l
