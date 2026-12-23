cat > ~/cards.sh <<'EOF'
#!/bin/bash
xargs -d '\n' ~/card-sheet.sh < ~/guests.txt
echo "Guests: $(grep -c '' ~/guests.txt)"
EOF
