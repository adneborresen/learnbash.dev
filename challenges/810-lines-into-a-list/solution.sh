cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
# Prints a label for every box of a delivery: box-labels.sh LIST
mapfile -t boxes < "$1"

n=0
for box in "${boxes[@]}"; do
  n=$((n + 1))
  echo "Box $n of ${#boxes[@]}: $box"
done
EOF
./box-labels.sh sideboard.txt
