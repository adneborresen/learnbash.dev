cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
declare -a missing
mapfile -t products < ~/new-products.txt
for product in "${products[@]}"; do
  [[ -f ~/photos/$product.jpg ]] || missing[${#missing[@]}]=$product
done
echo "Photos missing: ${#missing[@]}"
for product in "${missing[@]}"; do echo "- $product"; done
EOF
