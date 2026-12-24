awk -F , '{ printf "%-26s %-12s %-6s %s\n", $1, $2, $3, $4 }' ~/stock.csv > ~/stock.txt
