jq -r '.products | group_by(.category)[] | min_by(.price | tonumber) | [.category, .name, .price] | @tsv' ~/products.json > ~/cheapest.tsv
