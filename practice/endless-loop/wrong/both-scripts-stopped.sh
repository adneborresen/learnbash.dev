pkill -f '[.]sh'
sed -i 's/^    continue /    number=$((number + 1)); continue /' make-labels.sh
