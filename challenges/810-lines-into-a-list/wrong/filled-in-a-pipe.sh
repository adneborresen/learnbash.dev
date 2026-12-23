cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
cat "$1" | mapfile -t boxes
n=0
for box in "${boxes[@]}"; do
  n=$((n + 1))
  echo "Box $n of ${#boxes[@]}: $box"
done
EOF
