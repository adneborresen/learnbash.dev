cat > ~/add-returns.sh <<'EOF'
#!/bin/bash
for file in ~/new-products/*; do
  if [ -f "$file" ]; then
    echo "Free returns within 30 days." >> "$file"
  fi
done
EOF
