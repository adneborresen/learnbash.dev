echo "--- 17 October ---" | tee -a night.log
./refunds.sh < requests.txt 2>&1 | tee -a night.log
./refunds.sh < requests.txt 2> /dev/null > refunds.txt
./refunds.sh < requests.txt 2> problems.txt > /dev/null
