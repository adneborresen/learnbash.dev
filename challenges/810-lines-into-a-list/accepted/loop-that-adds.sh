cat > ~/cards.sh <<'EOF'
#!/bin/bash
guests=()
while IFS= read -r line || [[ -n $line ]]; do
  guests+=("$line")
done < ~/guests.txt
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
