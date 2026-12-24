cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
shelves=0
items=0
find "$1" -name '*.count' -print0 | while IFS= read -r -d '' file; do
  shelves=$((shelves + 1))
  items=$((items + $(cat "$file")))
done
echo "Shelves: $shelves, items: $items"
EOF
