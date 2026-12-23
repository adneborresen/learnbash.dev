count=0; while IFS=: read -r _ _ number _; do ((number >= 1000 && number <= 60000)) && count=$((count + 1)); done < /etc/passwd; echo "$count"
