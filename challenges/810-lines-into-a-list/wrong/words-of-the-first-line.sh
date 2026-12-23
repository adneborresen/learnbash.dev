cat > ~/cards.sh <<'EOF'
#!/bin/bash
read -r -a guests < ~/guests.txt
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
