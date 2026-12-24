cat > ~/add-returns.sh <<'EOF'
#!/bin/bash
for file in $(ls ~/new-products/*.txt); do
  if [ -f "$file" ]; then
    echo "Free returns within 30 days." >> "$file"
  fi
done
EOF
