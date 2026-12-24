cat > ~/cards.sh <<'EOF'
#!/bin/bash
# Prints a place card for every guest.
mapfile -t guests < ~/guests.txt
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
./cards.sh
