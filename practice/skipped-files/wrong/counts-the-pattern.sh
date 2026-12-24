cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
cd ~/inbox || exit 1
count=0
for file in ./*.pdf; do
  [ -d "$file" ] && continue
  mv "$file" ~/archive/
  count=$((count + 1))
done
echo "Archived: $count"
EOF
