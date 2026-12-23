cat > ~/cards.sh <<'EOF'
#!/bin/bash
cat ~/guests.txt | mapfile -t guests
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
