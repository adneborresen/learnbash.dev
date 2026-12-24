jq -r '.orders[] | select(.status != "paid") | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
