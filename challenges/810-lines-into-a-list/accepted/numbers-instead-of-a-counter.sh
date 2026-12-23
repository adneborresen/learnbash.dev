cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
readarray -t boxes <<< "$(cat "$1")"
for ((i = 0; i < ${#boxes[@]}; i++)); do
  echo "Box $((i + 1)) of ${#boxes[@]}: ${boxes[i]}"
done
EOF
