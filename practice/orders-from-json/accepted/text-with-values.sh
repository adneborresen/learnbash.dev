jq -r '.orders[] | select(.status == "unpaid") | "\(.customer.name)\t\(.total)"' ~/orders.json > ~/unpaid.tsv
