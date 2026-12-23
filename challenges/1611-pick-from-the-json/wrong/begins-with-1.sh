jq -r '.[] | select(.value | tostring | startswith("1")) | .customer' ~/returns.json > ~/to-approve.txt
