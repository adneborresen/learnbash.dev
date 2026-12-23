cat > ~/closing-round.sh <<'EOF'
#!/bin/bash
print_list() {
  local rooms=(
    Kitchen "Cold store"
    'Loading bay' Office
  )
  echo "Rooms to check: ${#rooms[@]}"
  for room in "${rooms[@]}"; do
    echo "[ ] $room"
  done
}
print_list
EOF
