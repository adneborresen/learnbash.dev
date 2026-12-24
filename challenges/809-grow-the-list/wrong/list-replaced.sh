cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
missing=()
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    missing=("$product")
  fi
done < ~/new-products.txt
echo "Photos missing: ${#missing[@]}"
for product in "${missing[@]}"; do
  echo "- $product"
done
EOF
