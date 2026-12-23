./refunds.sh < requests.txt > refunds.txt 2> problems.txt
{ echo "--- 17 October ---"; cat refunds.txt problems.txt; } >> night.log
