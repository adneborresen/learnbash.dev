echo "Version $(cat ~/version.txt): $(grep open ~/orders.txt) of $(wc -l < ~/orders.txt) orders open" > ~/status.txt
