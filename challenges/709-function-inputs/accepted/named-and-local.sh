cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  local product=$1 shelf=""
  shelf=$(grep "^$product;" ~/shelves.txt)
  echo "$product: shelf ${shelf#*;}"
}
for ((number = 1; number <= $#; number++)); do
  echo "Step $number"
  show_shelf "${!number}"
done
exit 0
EOF
