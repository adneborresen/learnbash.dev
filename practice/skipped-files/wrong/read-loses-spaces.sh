cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
cd ~/inbox || exit 1
count=0
while read file; do
  [ -f "./$file" ] && mv "./$file" ~/archive/ && count=$((count + 1))
done < <(ls | grep '\.pdf$')
echo "Archived: $count"
EOF
