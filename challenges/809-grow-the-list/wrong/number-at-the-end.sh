cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
missing=()
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    missing+=("$product")
    echo "- $product"
  fi
done < ~/new-products.txt
echo "Photos missing: ${#missing[@]}"
EOF
