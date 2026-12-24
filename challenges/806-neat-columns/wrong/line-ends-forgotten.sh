cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
printf '%-20s %5s' Product Stock
while read -r count name; do
  printf '%-20s %5d' "$name" "$count"
done < ~/stock.txt
EOF
