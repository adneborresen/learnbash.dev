cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
missing=()
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    missing+=("$product")
    echo "Photos missing: ${#missing[@]}"
    echo "- $product"
  fi
done < ~/new-products.txt
EOF
