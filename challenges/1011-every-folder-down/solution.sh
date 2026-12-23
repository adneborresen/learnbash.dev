./count-stock.sh stock
./count-stock.sh stock/hall-d
cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
# Adds up what the scanner counted on the shelves in a folder, and in all folders below it.
shopt -s globstar nullglob
shelves=0
items=0
for file in "$1"/**/*.count; do
  shelves=$((shelves + 1))
  items=$((items + $(cat "$file")))
done
echo "Shelves: $shelves, items: $items"
EOF
./count-stock.sh stock
./count-stock.sh stock/hall-d
