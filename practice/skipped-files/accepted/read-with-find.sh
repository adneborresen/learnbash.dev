cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
count=0
while IFS= read -r -d '' file; do
  mv -- "$file" ~/archive/ && count=$((count + 1))
done < <(find ~/inbox -maxdepth 1 -type f -name '*.pdf' -print0)
echo "Archived: $count"
EOF
