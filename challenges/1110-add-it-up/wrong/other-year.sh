tail -n +2 ~/parcels.txt | awk -F ';' '{ total += $2 } END { print total }'
