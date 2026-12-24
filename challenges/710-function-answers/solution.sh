cat > ~/freight.sh <<'EOF'
#!/bin/bash
# ./freight.sh COUNTRY

# What does a pallet to this country cost?
price_to() {
  local price
  price=$(grep "^$1;" ~/freight.txt | cut -d ";" -f 2)
  echo "$price"
}

# Does it need customs papers?
needs_customs() {
  if grep "^$1;.*;customs$" ~/freight.txt > /dev/null; then
    return 0
  else
    return 1
  fi
}

price=$(price_to "$1")
echo "A pallet to $1 costs $price EUR."
if needs_customs "$1"; then
  echo "Add the customs papers."
fi
EOF
./freight.sh Japan
./freight.sh France
