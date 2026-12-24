jq -r '.products | map(select(.available)) | group_by(.category)[] | min_by(.price) | [.category, .name, .price] | @tsv' ~/products.json > ~/cheapest.tsv
