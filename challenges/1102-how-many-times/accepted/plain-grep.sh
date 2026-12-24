cat typed.txt | grep '^[A-Z][A-Z]*-\{0,1\}[0-9][0-9][0-9][0-9][0-9][0-9]$' > cards.txt
truncate -s -1 cards.txt
