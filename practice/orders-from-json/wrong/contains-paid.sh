jq -r '.orders[] | select(.status | contains("paid")) | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
