cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
box=1
while [ "$box" -le "$2" ]; do
  echo "Order $1, box $box of $2"
  box=$((box + 1))
done
EOF
