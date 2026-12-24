total=0
while IFS=";" read -r _ _ n; do (( total += n )); done < <(tail -n +2 parcels.txt)
echo $total
