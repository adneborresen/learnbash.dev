awk -F : '$3 >= 1000' /etc/passwd | wc -l
