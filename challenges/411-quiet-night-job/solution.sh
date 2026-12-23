./refunds.sh < ~/requests.txt > ~/refunds.txt 2> ~/problems.txt
{ echo "--- 17 October ---"; ./refunds.sh < ~/requests.txt; } >> ~/night.log 2>&1
cat ~/night.log
