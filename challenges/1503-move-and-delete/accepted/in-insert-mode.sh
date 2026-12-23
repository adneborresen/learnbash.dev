# Without x and dd: go behind the second comma, and take it away with Backspace.
{ sleep 1; printf '10li\177\033'; sleep 1; printf ':w\n10GddGdd:wq\n'; } | vi ~/labels.txt
