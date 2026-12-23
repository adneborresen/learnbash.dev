grep ^RETURN helpdesk.txt > returns.txt
grep OPEN$ helpdesk.txt > open.txt
truncate -s -1 open.txt
