cat > ~/picking-list.sh <<'EOF'
#!/bin/bash
# ./picking-list.sh PRODUCT ...

# Prints the shelf of a product.
show_shelf() {
  local number
  number=$(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$1: shelf $number"
}

number=1
for product in "$@"; do
  echo "Step $number"
  show_shelf "$product"
  number=$((number + 1))
done
EOF
./picking-list.sh mug teapot "tea set"
