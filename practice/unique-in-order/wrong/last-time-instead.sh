tac scans.txt | awk '!seen[$0]++' | tac > parcels.txt
