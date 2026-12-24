tail -n +2 ~/parcels.txt | awk -F ';' '{ total += $3; print total }' | head -n 1
