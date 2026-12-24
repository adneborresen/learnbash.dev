./refunds.sh < requests.txt 2> refunds.txt > problems.txt
{ echo "--- 17 October ---"; ./refunds.sh < requests.txt; } >> night.log 2>&1
