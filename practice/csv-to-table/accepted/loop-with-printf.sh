while IFS=, read -r product colour stock shelf; do printf '%-30s%-15s%-8s%s\n' "$product" "$colour" "$stock" "$shelf"; done < stock.csv > stock.txt
