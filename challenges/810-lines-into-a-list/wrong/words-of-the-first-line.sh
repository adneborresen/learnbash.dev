cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
read -r -a boxes < "$1"
n=0
for box in "${boxes[@]}"; do
  n=$((n + 1))
  echo "Box $n of ${#boxes[@]}: $box"
done
EOF
