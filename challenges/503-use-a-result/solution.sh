echo "Version $(cat ~/version.txt): $(grep open ~/orders.txt | wc -l) of $(wc -l < ~/orders.txt) orders open" > ~/status.txt
cat ~/status.txt
