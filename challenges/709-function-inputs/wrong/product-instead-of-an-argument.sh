cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  local number
  number=$(grep "^$product;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$product: shelf $number"
}
number=1
for product in "$@"; do
  echo "Step $number"
  show_shelf
  number=$((number + 1))
done
EOF
