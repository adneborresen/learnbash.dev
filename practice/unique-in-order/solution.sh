awk '!seen[$0]++' ~/scans.txt > ~/parcels.txt
