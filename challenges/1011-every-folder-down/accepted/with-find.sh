cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
shelves=0 items=0
while IFS= read -r -d '' file; do
  shelves=$((shelves + 1))
  items=$((items + $(cat "$file")))
done < <(find "$1" -type f -name '*.count' -print0)
echo "Shelves: $shelves, items: $items"
EOF
