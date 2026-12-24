jq -r '.orders | map(select(.status == "unpaid")) | unique_by(.customer.name)[] | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
