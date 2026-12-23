jq -r '.products | map(select(.available) | .price |= tonumber) | group_by(.category)[] | min_by(.price) | [.category, .name, (.price * 1)] | @tsv' ~/products.json > ~/cheapest.tsv
