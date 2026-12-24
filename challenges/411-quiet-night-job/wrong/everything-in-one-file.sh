./refunds.sh < requests.txt > refunds.txt 2>&1
{ echo "--- 17 October ---"; ./refunds.sh < requests.txt; } >> night.log 2>&1
touch problems.txt
