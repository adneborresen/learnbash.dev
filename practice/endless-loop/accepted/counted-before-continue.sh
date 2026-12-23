kill -9 $(pgrep -f make-labels)
sed -i 's/^    continue /    number=$((number + 1)); continue /' make-labels.sh
