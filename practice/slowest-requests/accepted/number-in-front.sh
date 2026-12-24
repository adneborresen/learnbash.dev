awk '{ print $4, $0 }' requests.log | sort -rn | head -n 5 | cut -d ' ' -f 2- > slowest.txt
