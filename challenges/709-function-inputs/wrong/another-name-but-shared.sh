cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  shelf=$(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$1: shelf $shelf"
}
number=1
for product in "$@"; do
  echo "Step $number"
  show_shelf "$product"
  number=$((number + 1))
done
EOF
