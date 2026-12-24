jq '.[] | select(.value > 100)' ~/returns.json > ~/to-approve.txt
