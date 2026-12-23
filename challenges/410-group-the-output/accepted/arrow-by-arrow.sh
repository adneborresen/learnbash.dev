echo "EXPRESS TODAY" > briefing.txt
grep express orders.txt >> briefing.txt
echo "ALL ORDERS" >> briefing.txt
wc -l orders.txt >> briefing.txt
