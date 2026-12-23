awk 'NR == FNR { ordered[$0]; next } $0 in ordered' orders.txt newsletter.txt > both.txt
