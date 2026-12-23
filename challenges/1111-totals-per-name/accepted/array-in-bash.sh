declare -A cups
while read -r _ _ name n; do (( cups[$name] += n )); done < ~/coffee.txt
for name in "${!cups[@]}"; do echo "$name ${cups[$name]}"; done | sort > ~/cups.txt
