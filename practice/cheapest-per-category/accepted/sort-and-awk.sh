jq -r '.products[] | select(.available) | [.category, .name, .price] | @tsv' ~/products.json | sort -t $'\t' -k 1,1 -k 3,3n | awk -F '\t' '!seen[$1]++' > ~/cheapest.tsv
