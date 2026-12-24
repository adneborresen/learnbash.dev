tail -n +3 ~/parcels.txt | awk -F ';' '{ total += $3 } END { print total }'
