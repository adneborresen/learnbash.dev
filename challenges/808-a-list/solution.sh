cat > ~/closing-round.sh <<'EOF'
#!/bin/bash
# Prints the checklist for the closing round.
rooms=(Kitchen "Cold store" "Loading bay" Office)

echo "Rooms to check: ${#rooms[@]}"
for room in "${rooms[@]}"; do
  echo "[ ] $room"
done
EOF
./closing-round.sh
