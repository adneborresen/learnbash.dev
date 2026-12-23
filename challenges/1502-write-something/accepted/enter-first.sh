# First an empty line, then back up to it with the arrow key (\033[A).
{ printf '0i\n\033[A2027-01-14 Door does not close, Omar has been told\033'; sleep 2; printf ':wq\n'; } | vi ~/cold-room.txt
