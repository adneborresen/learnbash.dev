cat > ~/closing-round.sh <<'EOF'
#!/bin/bash
rooms=(Kitchen 'Cold store' Loading\ bay Office)
count=${#rooms[*]}
echo "Rooms to check: $count"
for ((i = 0; i < count; i++)); do
  echo "[ ] ${rooms[$i]}"
done
EOF
