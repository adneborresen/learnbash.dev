grep "^RETURN" helpdesk.txt > returns.txt
cut -d ";" -f 4 helpdesk.txt | grep "OPEN" > open.txt
