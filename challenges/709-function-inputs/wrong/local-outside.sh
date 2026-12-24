cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
show_shelf() {
  number=$(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$1: shelf $number"
}
local number=1
for product in "$@"; do
  echo "Step $number"
  show_shelf "$product"
  number=$((number + 1))
done
EOF
