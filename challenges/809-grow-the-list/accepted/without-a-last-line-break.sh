cat > ~/photo-check.sh <<'EOF'
#!/bin/bash
missing=()
while IFS= read -r product; do
  [ -f "photos/$product.jpg" ] || missing+=("$product")
done < new-products.txt
printf 'Photos missing: %d' "${#missing[@]}"
if (( ${#missing[@]} > 0 )); then
  printf '\n- %s' "${missing[@]}"
fi
EOF
