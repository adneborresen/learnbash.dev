cat > ~/cards.sh <<'EOF'
#!/bin/bash
readarray -t guests <<< "$(cat ~/guests.txt)"
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
