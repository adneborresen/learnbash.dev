cat > ~/add-returns.sh <<'EOF'
#!/bin/bash
for file in ~/new-products/*.txt; do
  echo "Free returns within 30 days." >> "$file"
done
EOF
