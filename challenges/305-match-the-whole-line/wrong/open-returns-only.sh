grep "^RETURN" helpdesk.txt > returns.txt
grep "^RETURN" helpdesk.txt | grep "OPEN$" > open.txt
