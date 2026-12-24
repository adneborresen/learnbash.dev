tail -n +2 ~/parcels.txt | awk '{ total += $3 } END { print total }'
