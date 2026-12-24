cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
count=0
list=""
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    count=$((count + 1))
    list+="- $product"$'\n'
  fi
done < ~/new-products.txt
echo "Photos missing: $count"
printf '%s' "$list"
EOF
