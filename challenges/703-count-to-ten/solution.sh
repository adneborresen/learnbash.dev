cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
# ./box-labels.sh ORDER BOXES
for (( box = 1; box <= $2; box++ )); do
  echo "Order $1, box $box of $2"
done
EOF
./box-labels.sh 4711 3
./box-labels.sh 4720 12
