jq -r '.orders[] | select(.status == "unpaid") | "\(.customer.name) \(.total)"' ~/orders.json > ~/unpaid.tsv
