cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
printf '%-20s %5s\n' Product Stock
while read -r count name; do
  printf "%-20s" "$name"
  printf " $count\n"
done < ~/stock.txt
EOF
