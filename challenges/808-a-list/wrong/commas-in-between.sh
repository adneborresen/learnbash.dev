cat > ~/closing-round.sh <<'EOF'
#!/bin/bash
rooms=("Kitchen", "Cold store", "Loading bay", "Office")
echo "Rooms to check: ${#rooms[@]}"
for room in "${rooms[@]}"; do
  echo "[ ] $room"
done
EOF
