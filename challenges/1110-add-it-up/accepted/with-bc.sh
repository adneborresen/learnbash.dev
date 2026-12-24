cut -d ";" -f 3 parcels.txt | tail -n +2 | paste -s -d + | bc
