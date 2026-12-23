cat > ~/count-stock.sh <<'EOF'
#!/bin/bash
shopt -s globstar
shelves=0
items=0
for file in "$1"/**; do
  if [[ -f $file && $file == *.count ]]; then
    (( shelves += 1 ))
    (( items += $(< "$file") ))
  fi
done
echo "Shelves: $shelves, items: $items"
EOF
