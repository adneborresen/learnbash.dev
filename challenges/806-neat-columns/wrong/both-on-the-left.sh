cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
printf '%-20s %-5s\n' Product Stock
while read -r count name; do
  printf '%-20s %-5d\n' "$name" "$count"
done < ~/stock.txt
EOF
