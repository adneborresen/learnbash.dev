cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
shopt -s nullglob globstar
cd "$1" || exit 1
files=(**/*.count)
total=0
for file in "${files[@]}"; do total=$((total + $(cat "$file"))); done
echo "Shelves: ${#files[@]}, items: $total"
EOF
