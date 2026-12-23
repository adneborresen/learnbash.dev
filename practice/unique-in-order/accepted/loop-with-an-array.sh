declare -A seen; while read -r p; do [ -n "${seen[$p]}" ] || echo "$p"; seen[$p]=1; done < scans.txt > parcels.txt
