cat stock-count.txt | grep -v "^# " > no-remarks.txt
grep -v "^#" no-remarks.txt > stock.txt
rm no-remarks.txt
