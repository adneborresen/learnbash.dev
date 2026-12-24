awk -F ';' '$1 == "RETURN"' helpdesk.txt > returns.txt
awk -F ';' '$NF == "OPEN"' helpdesk.txt > open.txt
