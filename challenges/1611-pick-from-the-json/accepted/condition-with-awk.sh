jq -r '.[] | "\(.value) \(.customer)"' returns.json | awk '$1 > 100' | cut -d ' ' -f 2- > to-approve.txt
