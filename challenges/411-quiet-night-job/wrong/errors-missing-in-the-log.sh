# shellcheck disable=SC2069
./refunds.sh < requests.txt > refunds.txt 2> problems.txt
{ echo "--- 17 October ---"; ./refunds.sh < requests.txt; } 2>&1 >> night.log
