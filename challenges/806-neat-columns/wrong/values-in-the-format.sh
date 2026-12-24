cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
printf '%-20s %5s\n' Product Stock
while read -r count name; do
  line=$(printf '%-20s %5d' "$name" "$count")
  printf "$line\n"
done < ~/stock.txt
EOF
