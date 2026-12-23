jq '.orders | map(select(.status == "unpaid"))' orders.json > unpaid.json
paste <(jq -r '.[].customer.name' unpaid.json) <(jq '.[].total' unpaid.json) > unpaid.tsv
