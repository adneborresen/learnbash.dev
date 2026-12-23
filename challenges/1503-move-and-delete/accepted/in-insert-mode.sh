# Without x and dd: go behind the second comma, and take it away with Backspace.
{ printf '010li\177\033'; sleep 2; printf ':w\n10GddGdd:wq\n'; } | vi ~/labels.txt
