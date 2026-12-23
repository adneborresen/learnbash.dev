cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
line='%-20s%6s\n'
printf "$line" "Product" "Stock"
while IFS= read -r entry; do
  printf "$line" "${entry#* }" "${entry%% *}"
done < ~/stock.txt
EOF
