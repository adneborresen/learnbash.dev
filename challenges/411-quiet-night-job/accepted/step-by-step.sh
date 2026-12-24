cat requests.txt | ./refunds.sh > refunds.txt
cat requests.txt | ./refunds.sh 2> problems.txt
echo "--- 17 October ---" >> night.log
cat requests.txt | ./refunds.sh >> night.log 2>&1
