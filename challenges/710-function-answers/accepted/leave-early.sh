cat > ~/freight.sh <<'EOF'
#!/bin/bash
price_to() {
  local line
  while IFS= read -r line; do
    if [[ $line == "$1;"* ]]; then
      echo "$line" | cut -d ";" -f 2
      return
    fi
  done < ~/freight.txt
}
needs_customs() {
  local state
  state=$(grep "^$1;" ~/freight.txt | cut -d ";" -f 3)
  [[ $state == customs ]] && return 0
  return 1
}
price=$(price_to "$1")
echo "A pallet to $1 costs $price EUR."
if needs_customs "$1"; then echo "Add the customs papers."; fi
exit 0
EOF
