cat > ~/cards.sh <<'EOF'
#!/bin/bash
mapfile guests < ~/guests.txt
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
