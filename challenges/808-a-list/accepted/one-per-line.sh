cat > ~/closing-round.sh <<'EOF'
#!/bin/bash
declare -a rooms=(
  "Kitchen"
  "Cold store"    # check the temperature, too
  "Loading bay"
  "Office"
)
echo "Rooms to check: ${#rooms[@]}"
printf '[ ] %s\n' "${rooms[@]}"
EOF
