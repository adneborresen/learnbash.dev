head -n 4 ~/parcels.txt
tail -n +2 ~/parcels.txt | awk -F ';' '{ total += $3 } END { print total }'
