jq -r '.orders[] | select(.status == "unpaid") | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
cat ~/unpaid.tsv
