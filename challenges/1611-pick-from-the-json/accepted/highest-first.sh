jq -r 'map(select(100 < .value)) | sort_by(-.value) | .[].customer' returns.json > to-approve.txt
