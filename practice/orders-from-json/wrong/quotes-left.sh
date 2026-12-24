jq '.orders[] | select(.status == "unpaid") | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
