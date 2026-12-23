jq '.[] | select(.value > 100) | .customer' ~/returns.json > ~/to-approve.txt
