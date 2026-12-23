while IFS= read -r note; do cat "$note"; done < route.txt > print.txt
