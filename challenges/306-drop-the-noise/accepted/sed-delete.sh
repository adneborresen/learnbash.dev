sed '/^#/d' stock-count.txt > stock.txt
truncate -s -1 stock.txt
