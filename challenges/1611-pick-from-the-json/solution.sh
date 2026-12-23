jq . ~/returns.json | head -n 20
jq -r '.[] | select(.value > 100) | .customer' ~/returns.json > ~/to-approve.txt
cat ~/to-approve.txt
