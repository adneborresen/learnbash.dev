cat > ~/cards.sh <<'EOF'
#!/bin/bash
n=0
while IFS= read -r guest || [[ -n $guest ]]; do
  ~/card-sheet.sh "$guest"
  n=$((n + 1))
done < ~/guests.txt
echo "Guests: $n"
EOF
