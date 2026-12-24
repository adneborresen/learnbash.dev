cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
shopt -s nullglob
shelves=0
items=0
for file in "$1"/*.count "$1"/*/*.count; do
  shelves=$((shelves + 1))
  items=$((items + $(cat "$file")))
done
echo "Shelves: $shelves, items: $items"
EOF
