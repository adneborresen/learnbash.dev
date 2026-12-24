./refunds.sh < requests.txt > refunds.txt 2> problems.txt
./refunds.sh < requests.txt > all.txt 2>&1
cat - all.txt >> night.log <<EOF
--- 17 October ---
EOF
